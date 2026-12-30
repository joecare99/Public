unit DBParadoxStagedTable;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, DBParadoxRecordEncoder, DBParadoxTableFileBuilder,
  DBParadoxComparator, DBParadoxSecondaryKeyComparator;

type
  EDBParadoxStagedTableError = class(Exception);
  TDBParadoxStagedTableState = (dpstActive, dpstCommitted, dpstRolledBack);

  TDBParadoxStagedTable = class
  private
    FTableName: string;
    FFields: TDBParadoxRecordFields;
    FPrimaryKeyFieldIndex: SizeInt;
    FAlphaCodePage: Word;
    FLastAutoIncrementValue: Cardinal;
    FOriginalRows: TDBParadoxTableRows;
    FRows: TDBParadoxTableRows;
    FState: TDBParadoxStagedTableState;
    FPrimaryKeyComparator: TDBParadoxSecondaryKeyComparator;
    procedure RequireActive;
    procedure ValidateRow(const AValues: TDBParadoxRecordValues;
      AllowAutoIncrementValue: Boolean = False);
    procedure ValidateKey(const AKey: TBytes);
    function EncodeKey(const AValues: TDBParadoxRecordValues): TBytes;
    function KeysEqual(const ALeft, ARight: TBytes): Boolean;
    function FindRowByKey(const AKey: TBytes): SizeInt;
    procedure ValidateUniqueKeys(const ARows: TDBParadoxTableRows);
    function GetRowCount: SizeInt;
  public
    constructor Create(const ATableName: string;
      const AFields: TDBParadoxRecordFields;
      APrimaryKeyFieldIndex: SizeInt; const ARows: TDBParadoxTableRows;
      AInitialAutoIncrementValue: Cardinal = 0; AAlphaCodePage: Word = 0;
      AComparatorFactory: TDBParadoxComparatorFactory = nil;
      const ASortOrder: string = '');
    destructor Destroy; override;
    function Insert(const AValues: TDBParadoxRecordValues): Integer;
    function UpdateByPrimaryKey(const AKey: TBytes;
      const AValues: TDBParadoxRecordValues): Integer;
    function DeleteByPrimaryKey(const AKey: TBytes): Integer;
    function Rows: TDBParadoxTableRows;
    procedure Commit;
    procedure Rollback;
    property TableName: string read FTableName;
    property State: TDBParadoxStagedTableState read FState;
    property RowCount: SizeInt read GetRowCount;
    property LastAutoIncrementValue: Cardinal read FLastAutoIncrementValue;
  end;

implementation

const
  ParadoxAlpha = $01;
  ParadoxLong = $04;
  ParadoxAutoIncrement = $16;
  ParadoxShort = $03;
  ParadoxDate = $02;
  ParadoxNumber = $06;
  ParadoxLogical = $09;
  ParadoxBcd = $17;
  ParadoxMemo = $0C;
  ParadoxBlob = $0D;
  ParadoxFormattedMemo = $0E;
  ParadoxOle = $0F;
  ParadoxGraphic = $10;

function CopyFields(const ASource: TDBParadoxRecordFields):
  TDBParadoxRecordFields;
var
  Index: SizeInt;
begin
  Result := Copy(ASource, 0, Length(ASource));
  for Index := 0 to High(Result) do
    Result[Index].Name := ASource[Index].Name;
end;

function CopyRows(const ASource: TDBParadoxTableRows): TDBParadoxTableRows;
var
  RowIndex: SizeInt;
begin
  Result := Copy(ASource, 0, Length(ASource));
  for RowIndex := 0 to High(Result) do
    Result[RowIndex] := Copy(ASource[RowIndex], 0,
      Length(ASource[RowIndex]));
end;

constructor TDBParadoxStagedTable.Create(const ATableName: string;
  const AFields: TDBParadoxRecordFields; APrimaryKeyFieldIndex: SizeInt;
  const ARows: TDBParadoxTableRows; AInitialAutoIncrementValue: Cardinal;
  AAlphaCodePage: Word; AComparatorFactory: TDBParadoxComparatorFactory;
  const ASortOrder: string);
var
  FieldIndex, RowIndex, AutoIncrementFieldIndex: SizeInt;
  ExistingAutoIncrementValue: Int64;
  TextComparator: IComparator;
  KeyFields: TDBParadoxSecondaryKeyFields;
begin
  inherited Create;
  if Trim(ATableName) = '' then
    raise EDBParadoxStagedTableError.Create(
      'A table name is required for staged writes.');
  if (APrimaryKeyFieldIndex < 0) or
    (APrimaryKeyFieldIndex >= Length(AFields)) then
    raise EDBParadoxStagedTableError.Create(
      'The primary-key field index is outside the table schema.');

  FTableName := ExpandFileName(ATableName);
  FFields := CopyFields(AFields);
  FPrimaryKeyFieldIndex := APrimaryKeyFieldIndex;
  FAlphaCodePage := AAlphaCodePage;
  if (FAlphaCodePage <> 0) and (FAlphaCodePage <> 437) and
    (FAlphaCodePage <> 850) and (FAlphaCodePage <> 1252) then
    raise EDBParadoxStagedTableError.Create('Unsupported alpha code page.');
  for FieldIndex := 0 to High(FFields) do
    if not (FFields[FieldIndex].TypeCode in
      [ParadoxAlpha, ParadoxLong, ParadoxShort, ParadoxDate, ParadoxNumber,
       ParadoxLogical, ParadoxAutoIncrement, ParadoxMemo, ParadoxBlob,
       ParadoxFormattedMemo, ParadoxOle, ParadoxGraphic]) then
      raise EDBParadoxStagedTableError.CreateFmt(
        'Field "%s" has an unsupported type for staging.',
        [FFields[FieldIndex].Name]);

  if not (FFields[FPrimaryKeyFieldIndex].TypeCode in
    [ParadoxAlpha, ParadoxLong, ParadoxAutoIncrement]) then
    raise EDBParadoxStagedTableError.Create(
      'The primary key must be Alpha, Long or autoincrement.');
  if FFields[FPrimaryKeyFieldIndex].TypeCode = ParadoxAlpha then
  begin
    if AComparatorFactory <> nil then
    begin
      if Trim(ASortOrder) = '' then
        raise EDBParadoxStagedTableError.Create(
          'An alpha primary key requires the table sort order.');
      TextComparator := AComparatorFactory.GetComparatorForSortOrder(ASortOrder);
      SetLength(KeyFields, 1);
      KeyFields[0].TypeCode := ParadoxAlpha;
      KeyFields[0].Width := FFields[FPrimaryKeyFieldIndex].Length;
      FPrimaryKeyComparator := TDBParadoxSecondaryKeyComparator.Create(
        KeyFields, TextComparator, False);
    end
    else if FAlphaCodePage <> 0 then
      raise EDBParadoxStagedTableError.Create(
        'Explicit alpha code pages require a registered comparator for the primary key.');
  end;

  AutoIncrementFieldIndex := -1;
  for FieldIndex := 0 to High(FFields) do
    if FFields[FieldIndex].TypeCode = ParadoxAutoIncrement then
    begin
      if AutoIncrementFieldIndex >= 0 then
        raise EDBParadoxStagedTableError.Create(
          'Only one autoincrement field per table can be staged.');
      AutoIncrementFieldIndex := FieldIndex;
    end;
  if (AutoIncrementFieldIndex >= 0) and
    (AutoIncrementFieldIndex <> FPrimaryKeyFieldIndex) then
    raise EDBParadoxStagedTableError.Create(
      'Only an autoincrement primary key can be staged.');
  FLastAutoIncrementValue := AInitialAutoIncrementValue;
  if (AutoIncrementFieldIndex >= 0) and
    (FLastAutoIncrementValue > High(LongInt)) then
    raise EDBParadoxStagedTableError.Create(
      'The autoincrement counter exceeds the supported range.');

  FOriginalRows := CopyRows(ARows);
  for RowIndex := 0 to High(FOriginalRows) do
  begin
    ValidateRow(FOriginalRows[RowIndex], AutoIncrementFieldIndex >= 0);
    if AutoIncrementFieldIndex >= 0 then
    begin
      ExistingAutoIncrementValue :=
        StrToInt64Def(Trim(FOriginalRows[RowIndex][AutoIncrementFieldIndex]), -1);
      if (ExistingAutoIncrementValue <= 0) or
        (ExistingAutoIncrementValue > High(LongInt)) then
        raise EDBParadoxStagedTableError.Create(
          'An existing autoincrement key is outside the supported range.');
      if ExistingAutoIncrementValue > FLastAutoIncrementValue then
        FLastAutoIncrementValue := ExistingAutoIncrementValue;
    end;
  end;
  ValidateUniqueKeys(FOriginalRows);
  FRows := CopyRows(FOriginalRows);
  FState := dpstActive;
end;

destructor TDBParadoxStagedTable.Destroy;
begin
  FPrimaryKeyComparator.Free;
  inherited Destroy;
end;

procedure TDBParadoxStagedTable.RequireActive;
begin
  if FState <> dpstActive then
    raise EDBParadoxStagedTableError.CreateFmt(
      'The staged table is not active (state %d).', [Ord(FState)]);
end;

procedure TDBParadoxStagedTable.ValidateRow(
  const AValues: TDBParadoxRecordValues; AllowAutoIncrementValue: Boolean);
var
  FieldIndex, CharIndex: SizeInt;
  ScalarValues: TDBParadoxRecordValues;
begin
  if Length(AValues) <> Length(FFields) then
    raise EDBParadoxStagedTableError.Create(
      'The value count must match the table schema.');

  ScalarValues := Copy(AValues);
  for FieldIndex := 0 to High(FFields) do
  begin
    if FFields[FieldIndex].TypeCode in
      [ParadoxMemo, ParadoxFormattedMemo, ParadoxBlob, ParadoxOle, ParadoxGraphic] then
      ScalarValues[FieldIndex] := '';
    if FFields[FieldIndex].TypeCode = ParadoxAutoIncrement then
      ScalarValues[FieldIndex] := '';
    if FFields[FieldIndex].TypeCode = ParadoxAlpha then
    begin
      if Length(AValues[FieldIndex]) > FFields[FieldIndex].Length then
        raise EDBParadoxStagedTableError.CreateFmt(
          'Value for field "%s" exceeds its physical width.',
          [FFields[FieldIndex].Name]);
      if (Length(AValues[FieldIndex]) > 0) and
        (AValues[FieldIndex][Length(AValues[FieldIndex])] = ' ') then
        raise EDBParadoxStagedTableError.CreateFmt(
          'Value for field "%s" ends with spaces and cannot be round-tripped.',
          [FFields[FieldIndex].Name]);
      for CharIndex := 1 to Length(AValues[FieldIndex]) do
        if (Ord(AValues[FieldIndex][CharIndex]) = 0) or
          ((FAlphaCodePage = 0) and
           (Ord(AValues[FieldIndex][CharIndex]) > $FF)) then
          raise EDBParadoxStagedTableError.CreateFmt(
            'Field "%s" contains a character outside the supported byte range.',
            [FFields[FieldIndex].Name]);
    end;
  end;

  for FieldIndex := 0 to High(FFields) do
    if FFields[FieldIndex].TypeCode = ParadoxBcd then
      raise EDBParadoxStagedTableError.CreateFmt(
        'BCD field "%s" cannot be staged losslessly yet.', [FFields[FieldIndex].Name]);
  try
    EncodeDBParadoxRecord(FFields, ScalarValues, nil, FAlphaCodePage);
  except
    on E: EDBParadoxRecordEncodingError do
      raise EDBParadoxStagedTableError.CreateFmt(
        'The row cannot be encoded: %s: %s', [E.ClassName, E.Message]);
  end;

  if (FFields[FPrimaryKeyFieldIndex].TypeCode <> ParadoxAutoIncrement) and
    (AValues[FPrimaryKeyFieldIndex] = '') then
    raise EDBParadoxStagedTableError.Create(
      'The primary key cannot be NULL or empty.');
  if not AllowAutoIncrementValue and
    (FFields[FPrimaryKeyFieldIndex].TypeCode = ParadoxAutoIncrement) and
    (Trim(AValues[FPrimaryKeyFieldIndex]) <> '') and
    (Trim(AValues[FPrimaryKeyFieldIndex]) <> '0') then
    raise EDBParadoxStagedTableError.Create(
      'Autoincrement keys are assigned by the table writer.');
end;

procedure TDBParadoxStagedTable.ValidateKey(const AKey: TBytes);
var
  Index: SizeInt;
  IsNullKey: Boolean;
  KeyTerminated: Boolean;
begin
  if FFields[FPrimaryKeyFieldIndex].TypeCode = ParadoxAutoIncrement then
    Exit;
  if Length(AKey) <> FFields[FPrimaryKeyFieldIndex].Length then
    raise EDBParadoxStagedTableError.Create(
      'The primary-key value has an invalid encoded width.');
  IsNullKey := True;
  KeyTerminated := False;
  for Index := 0 to High(AKey) do
    if AKey[Index] <> 0 then
    begin
      IsNullKey := False;
      if (FFields[FPrimaryKeyFieldIndex].TypeCode = ParadoxAlpha) and
        KeyTerminated then
        raise EDBParadoxStagedTableError.Create(
          'An Alpha primary key contains data after its terminator.');
    end
    else if FFields[FPrimaryKeyFieldIndex].TypeCode = ParadoxAlpha then
      KeyTerminated := True;
  if IsNullKey then
    raise EDBParadoxStagedTableError.Create(
      'The NULL primary-key value cannot identify a row.');
end;

function TDBParadoxStagedTable.EncodeKey(
  const AValues: TDBParadoxRecordValues): TBytes;
var
  Index: SizeInt;
begin
  if FFields[FPrimaryKeyFieldIndex].TypeCode = ParadoxAutoIncrement then
  begin
    SetLength(Result, 4);
    for Index := 0 to 3 do
      Result[Index] := Byte(StrToInt64Def(AValues[FPrimaryKeyFieldIndex], 0) shr
        ((3 - Index) * 8));
    Result[0] := Result[0] or $80;
    Exit;
  end;
  Result := EncodeDBParadoxRecord([FFields[FPrimaryKeyFieldIndex]],
    [AValues[FPrimaryKeyFieldIndex]], nil, FAlphaCodePage);
end;

function TDBParadoxStagedTable.KeysEqual(const ALeft, ARight: TBytes): Boolean;
begin
  if Length(ALeft) <> Length(ARight) then
    Exit(False);
  if FPrimaryKeyComparator <> nil then
    Result := FPrimaryKeyComparator.Compare(ALeft, ARight) = 0
  else
    Result := (Length(ALeft) = 0) or
      (CompareByte(ALeft[0], ARight[0], Length(ALeft)) = 0);
end;

function TDBParadoxStagedTable.FindRowByKey(const AKey: TBytes): SizeInt;
var
  RowIndex: SizeInt;
  CandidateKey: TBytes;
begin
  for RowIndex := 0 to High(FRows) do
  begin
    CandidateKey := EncodeKey(FRows[RowIndex]);
    if KeysEqual(CandidateKey, AKey) then
      Exit(RowIndex);
  end;
  Result := -1;
end;

procedure TDBParadoxStagedTable.ValidateUniqueKeys(
  const ARows: TDBParadoxTableRows);
var
  RowIndex, OtherIndex: SizeInt;
  Key, OtherKey: TBytes;
begin
  for RowIndex := 0 to High(ARows) do
  begin
    Key := EncodeKey(ARows[RowIndex]);
    for OtherIndex := 0 to RowIndex - 1 do
    begin
      OtherKey := EncodeKey(ARows[OtherIndex]);
      if KeysEqual(Key, OtherKey) then
        raise EDBParadoxStagedTableError.Create(
          'Primary-key values must be unique.');
    end;
  end;
end;

function TDBParadoxStagedTable.Insert(
  const AValues: TDBParadoxRecordValues): Integer;
var
  Key: TBytes;
  NewRowIndex, FieldIndex: SizeInt;
  NewValues: TDBParadoxRecordValues;
  HighestValue: Int64;
  HasGeneratedAutoIncrementValue: Boolean;
begin
  RequireActive;
  NewValues := Copy(AValues, 0, Length(AValues));
  HasGeneratedAutoIncrementValue := False;
  if FFields[FPrimaryKeyFieldIndex].TypeCode = ParadoxAutoIncrement then
  begin
    ValidateRow(NewValues);
    HighestValue := FLastAutoIncrementValue;
    for FieldIndex := 0 to High(FRows) do
      if StrToInt64Def(FRows[FieldIndex][FPrimaryKeyFieldIndex], 0) > HighestValue then
        HighestValue := StrToInt64Def(FRows[FieldIndex][FPrimaryKeyFieldIndex], 0);
    if HighestValue >= High(LongInt) then
      raise EDBParadoxStagedTableError.Create('Autoincrement range exhausted.');
    Inc(HighestValue);
    NewValues[FPrimaryKeyFieldIndex] := UnicodeString(IntToStr(HighestValue));
    HasGeneratedAutoIncrementValue := True;
  end;
  ValidateRow(NewValues, HasGeneratedAutoIncrementValue);
  Key := EncodeKey(NewValues);
  if FindRowByKey(Key) >= 0 then
    raise EDBParadoxStagedTableError.Create(
      'Primary-key values must be unique.');
  NewRowIndex := Length(FRows);
  SetLength(FRows, NewRowIndex + 1);
  FRows[NewRowIndex] := NewValues;
  if HasGeneratedAutoIncrementValue then
    FLastAutoIncrementValue := HighestValue;
  Result := 1;
end;

function TDBParadoxStagedTable.UpdateByPrimaryKey(const AKey: TBytes;
  const AValues: TDBParadoxRecordValues): Integer;
var
  RowIndex, OtherIndex: SizeInt;
  NewKey, OtherKey: TBytes;
  NewValues: TDBParadoxRecordValues;
begin
  RequireActive;
  ValidateKey(AKey);
  ValidateRow(AValues,
    FFields[FPrimaryKeyFieldIndex].TypeCode = ParadoxAutoIncrement);
  RowIndex := FindRowByKey(AKey);
  if RowIndex < 0 then
    Exit(0);
  if (FFields[FPrimaryKeyFieldIndex].TypeCode = ParadoxAutoIncrement) and
    (AValues[FPrimaryKeyFieldIndex] <>
      FRows[RowIndex][FPrimaryKeyFieldIndex]) then
    raise EDBParadoxStagedTableError.Create(
      'Updating the autoincrement primary key is not supported.');
  NewValues := Copy(AValues, 0, Length(AValues));
  if FFields[FPrimaryKeyFieldIndex].TypeCode = ParadoxAutoIncrement then
    NewValues[FPrimaryKeyFieldIndex] := FRows[RowIndex][FPrimaryKeyFieldIndex];
  ValidateRow(NewValues,
    FFields[FPrimaryKeyFieldIndex].TypeCode = ParadoxAutoIncrement);

  NewKey := EncodeKey(NewValues);
  if (FFields[FPrimaryKeyFieldIndex].TypeCode <> ParadoxAutoIncrement) and
    ((Length(NewKey) <> Length(AKey)) or
     ((Length(AKey) > 0) and
      (CompareByte(NewKey[0], AKey[0], Length(AKey)) <> 0))) then
    raise EDBParadoxStagedTableError.Create(
      'Updating the primary key is not supported.');

  for OtherIndex := 0 to High(FRows) do
    if OtherIndex <> RowIndex then
    begin
      OtherKey := EncodeKey(FRows[OtherIndex]);
      if KeysEqual(NewKey, OtherKey) then
        raise EDBParadoxStagedTableError.Create(
          'Primary-key values must be unique.');
    end;

  FRows[RowIndex] := NewValues;
  Result := 1;
end;

function TDBParadoxStagedTable.DeleteByPrimaryKey(
  const AKey: TBytes): Integer;
var
  RowIndex, LastIndex: SizeInt;
begin
  RequireActive;
  ValidateKey(AKey);
  RowIndex := FindRowByKey(AKey);
  if RowIndex < 0 then
    Exit(0);
  LastIndex := High(FRows);
  while RowIndex < LastIndex do
  begin
    FRows[RowIndex] := FRows[RowIndex + 1];
    Inc(RowIndex);
  end;
  SetLength(FRows, LastIndex);
  Result := 1;
end;

function TDBParadoxStagedTable.Rows: TDBParadoxTableRows;
begin
  Result := CopyRows(FRows);
end;

procedure TDBParadoxStagedTable.Commit;
begin
  RequireActive;
  FOriginalRows := nil;
  FState := dpstCommitted;
end;

procedure TDBParadoxStagedTable.Rollback;
begin
  RequireActive;
  FRows := CopyRows(FOriginalRows);
  FState := dpstRolledBack;
end;

function TDBParadoxStagedTable.GetRowCount: SizeInt;
begin
  Result := Length(FRows);
end;

end.
