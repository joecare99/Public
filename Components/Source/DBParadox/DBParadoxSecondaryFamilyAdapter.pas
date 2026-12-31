unit DBParadoxSecondaryFamilyAdapter;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, DBParadoxFamilyPublisher, DBParadoxRecordEncoder,
  DBParadoxTableFileBuilder, DBParadoxSecondaryIndexBuilder, DBParadoxComparator;

type
  EDBParadoxSecondaryFamilyValidationError = class(Exception);

  TDBParadoxIndexFieldIndexes = array of SizeInt;

  TDBParadoxSecondaryFamilyIndex = record
    DataExtension: string;
    IndexExtension: string;
    DataTemplate: TBytes;
    IndexTemplate: TBytes;
    KeyFieldIndexes: TDBParadoxIndexFieldIndexes;
  end;

  TDBParadoxSecondaryFamilyIndexes = array of
    TDBParadoxSecondaryFamilyIndex;

  TDBParadoxSecondaryFamilyStageBuilder = class(TInterfacedObject,
    IDBParadoxFamilyStageBuilder, IDBParadoxMemoFamilyStageBuilder)
  private
    FDatabaseTemplate: TBytes;
    FPrimaryIndexTemplate: TBytes;
    FFields: TDBParadoxRecordFields;
    FPrimaryKeyFieldIndex: SizeInt;
    FAlphaCodePage: Word;
    FRows: TDBParadoxTableRows;
    FIndexes: TDBParadoxSecondaryFamilyIndexes;
    FComparatorFactory: TDBParadoxComparatorFactory;
    FDatabaseEncryption: Cardinal;
    FDatabaseFile: TBytes;
    FPrimaryIndexFile: TBytes;
    FMemoTemplate: TBytes;
    FMemoFile: TBytes;
    FSecondaryFiles: array of TDBParadoxBuiltSecondaryIndex;
    FBuildActive: Boolean;
    FWrittenMembers: array of Boolean;
    procedure BuildFiles;
  public
    function IncludesMemoMember: Boolean;
    constructor Create(const ADatabaseTemplate, APrimaryIndexTemplate: TBytes;
      const AFields: TDBParadoxRecordFields; APrimaryKeyFieldIndex: SizeInt;
      const ARows: TDBParadoxTableRows;
      const AIndexes: TDBParadoxSecondaryFamilyIndexes;
      const AMemoFile: TBytes = nil; AAlphaCodePage: Word = 0;
      AComparatorFactory: TDBParadoxComparatorFactory = nil);
    destructor Destroy; override;
    procedure BeginBuild(const AStageDirectory, ATableBaseName: string;
      const AMembers: TDBParadoxFamilyMembers);
    procedure BuildMember(const AStageDirectory, ATableBaseName,
      AMember: string);
    procedure EndBuild;
    procedure AbortBuild;
  end;

  TDBParadoxSecondaryFamilyValidator = class(TInterfacedObject,
    IDBParadoxFamilyValidator)
  private
    FDatabaseTemplate: TBytes;
    FDatabaseEncryption: Cardinal;
    FPrimaryIndexTemplate: TBytes;
    FMemoTemplate: TBytes;
    FFields: TDBParadoxRecordFields;
    FPrimaryKeyFieldIndex: SizeInt;
    FAlphaCodePage: Word;
    FRows: TDBParadoxTableRows;
    FIndexes: TDBParadoxSecondaryFamilyIndexes;
    FComparatorFactory: TDBParadoxComparatorFactory;
  public
    constructor Create(const ADatabaseTemplate, APrimaryIndexTemplate: TBytes;
      const AFields: TDBParadoxRecordFields; APrimaryKeyFieldIndex: SizeInt;
      const ARows: TDBParadoxTableRows;
      const AIndexes: TDBParadoxSecondaryFamilyIndexes;
      const AMemoFile: TBytes = nil; AAlphaCodePage: Word = 0;
      AComparatorFactory: TDBParadoxComparatorFactory = nil);
    destructor Destroy; override;
    procedure Validate(const AStageDirectory, ATableBaseName: string;
      const AMembers: TDBParadoxFamilyMembers);
  end;

procedure DiscoverDBParadoxSecondaryFamilyIndex(const DataFile,
  IndexFile: TBytes; const DataExtension, IndexExtension: string;
  const AFields: TDBParadoxRecordFields; APrimaryIndexRevision,
  ATableDataBlockCount: Integer; ADatabaseEncryption: Cardinal;
  out AIndex: TDBParadoxSecondaryFamilyIndex;
  AComparatorFactory: TDBParadoxComparatorFactory = nil;
  APrimaryKeyFieldIndex: SizeInt = -1);

implementation

uses
  Classes, DBParadoxFileReader, DBParadoxMemo,
  DBParadoxSecondaryIndexValidator, DBParadoxFamilyShape,
  DBParadoxSecondaryKeyComparator;

procedure WriteUInt32LE(var AData: TBytes; AOffset: SizeInt;
  AValue: Cardinal); forward;

type
  TEncodedSourceRow = record
    Data: TBytes;
    PrimaryKey: TBytes;
    SourceBlock: Integer;
  end;
  TEncodedSourceRows = array of TEncodedSourceRow;

function CopyBytes(const ASource: TBytes): TBytes;
begin
  Result := Copy(ASource, 0, Length(ASource));
end;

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
  Index: SizeInt;
begin
  Result := Copy(ASource, 0, Length(ASource));
  for Index := 0 to High(Result) do
    Result[Index] := Copy(ASource[Index], 0, Length(ASource[Index]));
end;

function CopyIndexes(const ASource: TDBParadoxSecondaryFamilyIndexes):
  TDBParadoxSecondaryFamilyIndexes;
var
  Index: SizeInt;
begin
  Result := Copy(ASource, 0, Length(ASource));
  for Index := 0 to High(Result) do
  begin
    Result[Index].DataTemplate := CopyBytes(ASource[Index].DataTemplate);
    Result[Index].IndexTemplate := CopyBytes(ASource[Index].IndexTemplate);
    Result[Index].KeyFieldIndexes :=
      Copy(ASource[Index].KeyFieldIndexes, 0,
        Length(ASource[Index].KeyFieldIndexes));
  end;
end;

procedure DiscoverDBParadoxSecondaryFamilyIndex(const DataFile,
  IndexFile: TBytes; const DataExtension, IndexExtension: string;
  const AFields: TDBParadoxRecordFields; APrimaryIndexRevision,
  ATableDataBlockCount: Integer; ADatabaseEncryption: Cardinal;
  out AIndex: TDBParadoxSecondaryFamilyIndex;
  AComparatorFactory: TDBParadoxComparatorFactory;
  APrimaryKeyFieldIndex: SizeInt);
var
  KeyFields: TDBParadoxSecondaryIndexFields;
  FieldIndex, KeyFieldIndex, OtherIndex: SizeInt;
  DiscoveredIndex: TDBParadoxSecondaryFamilyIndex;
begin
  AIndex.DataExtension := '';
  AIndex.IndexExtension := '';
  AIndex.DataTemplate := nil;
  AIndex.IndexTemplate := nil;
  AIndex.KeyFieldIndexes := nil;
  DiscoveredIndex.DataExtension := UpperCase(DataExtension);
  DiscoveredIndex.IndexExtension := UpperCase(IndexExtension);
  if (Length(DiscoveredIndex.DataExtension) = 4) and
    SameText(Copy(DiscoveredIndex.DataExtension, 1, 3), '.XG') and
    (DiscoveredIndex.DataExtension[4] >= '0') and
    (DiscoveredIndex.DataExtension[4] <= '7') then
  begin
    if not SameText(DiscoveredIndex.IndexExtension,
      StringReplace(DiscoveredIndex.DataExtension, '.XG', '.YG', [])) then
      raise EDBParadoxSecondaryFamilyValidationError.Create(
        'An XG data member must be paired with its matching YG member.');
    if (Length(DataFile) <= 4) or
      (DataFile[4] <> $08) then
      raise EDBParadoxSecondaryFamilyValidationError.Create(
        'The XG extension does not match its stored file type.');
  end
  else if SameText(DiscoveredIndex.DataExtension, '.X02') then
  begin
    if not SameText(DiscoveredIndex.IndexExtension, '.Y02') then
      raise EDBParadoxSecondaryFamilyValidationError.Create(
        'The classic .X02 member must be paired with .Y02.');
    if (Length(DataFile) <= 4) or
      (DataFile[4] <> $05) then
      raise EDBParadoxSecondaryFamilyValidationError.Create(
        'The .X02 extension does not match its stored file type.');
  end
  else
    raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
      'Secondary data extension "%s" is not supported.',
      [DataExtension]);

  try
    DiscoverDBParadoxSecondaryIndexTemplates(DataFile, IndexFile,
      DiscoveredIndex.DataTemplate, DiscoveredIndex.IndexTemplate,
      KeyFields, AComparatorFactory);
    SetLength(DiscoveredIndex.KeyFieldIndexes, Length(KeyFields));
    for FieldIndex := 0 to High(KeyFields) do
    begin
      KeyFieldIndex := -1;
      for OtherIndex := 0 to High(AFields) do
        if SameText(AFields[OtherIndex].Name, KeyFields[FieldIndex].Name) then
        begin
          if KeyFieldIndex >= 0 then
            raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
              'Table schema contains ambiguous field name "%s".',
              [KeyFields[FieldIndex].Name]);
          KeyFieldIndex := OtherIndex;
        end;
      if KeyFieldIndex < 0 then
        raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
          'Secondary index refers to unknown table field "%s".',
          [KeyFields[FieldIndex].Name]);
      if (AFields[KeyFieldIndex].TypeCode <> KeyFields[FieldIndex].TypeCode) or
        (AFields[KeyFieldIndex].Length <> KeyFields[FieldIndex].FieldLength) then
        raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
          'Secondary index metadata does not match table field "%s".',
          [AFields[KeyFieldIndex].Name]);
      for OtherIndex := 0 to FieldIndex - 1 do
        if DiscoveredIndex.KeyFieldIndexes[OtherIndex] = KeyFieldIndex then
          if (AComparatorFactory = nil) or
            (KeyFieldIndex <> APrimaryKeyFieldIndex) then
            raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
              'Secondary index repeats table field "%s".',
              [AFields[KeyFieldIndex].Name]);
      DiscoveredIndex.KeyFieldIndexes[FieldIndex] := KeyFieldIndex;
    end;
    if AComparatorFactory = nil then
      ValidateDBParadoxSecondaryIndexFiles(DiscoveredIndex.DataTemplate,
        DiscoveredIndex.IndexTemplate, DataFile, IndexFile,
        APrimaryIndexRevision, ATableDataBlockCount)
    else
      ValidateDBParadoxSecondaryIndexFilesWithComparators(
        DiscoveredIndex.DataTemplate, DiscoveredIndex.IndexTemplate,
        DataFile, IndexFile, APrimaryIndexRevision, ATableDataBlockCount,
        AComparatorFactory);
  except
    on E: EDBParadoxSecondaryFamilyValidationError do
      raise;
    on E: Exception do
      raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
        'Cannot discover secondary index %s/%s: %s: %s',
        [DiscoveredIndex.DataExtension, DiscoveredIndex.IndexExtension,
         E.ClassName, E.Message]);
  end;
  AIndex := DiscoveredIndex;
end;

function ReadUInt16LE(const AData: TBytes; AOffset: SizeInt): Word;
begin
  if (AOffset < 0) or (AOffset + 1 >= Length(AData)) then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'A Paradox header field is truncated.');
  Result := Word(AData[AOffset]) or (Word(AData[AOffset + 1]) shl 8);
end;

function ReadUInt32LE(const AData: TBytes; AOffset: SizeInt): Cardinal;
begin
  if (AOffset < 0) or (AOffset + 3 >= Length(AData)) then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'A Paradox header field is truncated.');
  Result := Cardinal(AData[AOffset]) or
    (Cardinal(AData[AOffset + 1]) shl 8) or
    (Cardinal(AData[AOffset + 2]) shl 16) or
    (Cardinal(AData[AOffset + 3]) shl 24);
end;

function ReadEncryption(const AData: TBytes): Cardinal;
begin
  Result := ReadUInt32LE(AData, $25);
  if Result = $FF00FF00 then
    Result := ReadUInt32LE(AData, $5C);
end;

procedure WriteUInt32LE(var AData: TBytes; AOffset: SizeInt; AValue: Cardinal);
begin
  if (AOffset < 0) or (AOffset + 3 >= Length(AData)) then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'A secondary family encryption field is truncated.');
  AData[AOffset] := Byte(AValue);
  AData[AOffset + 1] := Byte(AValue shr 8);
  AData[AOffset + 2] := Byte(AValue shr 16);
  AData[AOffset + 3] := Byte(AValue shr 24);
end;

function SameBytes(const ALeft, ARight: TBytes): Boolean;
begin
  Result := (Length(ALeft) = Length(ARight)) and
    ((Length(ALeft) = 0) or
     (CompareByte(ALeft[0], ARight[0], Length(ALeft)) = 0));
end;

function ReadFileBytes(const AFileName: string): TBytes;
var
  Stream: TFileStream;
begin
  Result := nil;
  Stream := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
  try
    {$IFDEF CPU32}
    if Stream.Size > High(SizeInt) then
      raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
        'File "%s" is too large to validate.', [AFileName]);
    {$ENDIF}
    SetLength(Result, SizeInt(Stream.Size));
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[0], Stream.Size);
  finally
    Stream.Free;
  end;
end;

procedure WriteFileBytes(const AFileName: string; const AData: TBytes);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(AFileName, fmCreate);
  try
    if Length(AData) > 0 then
      Stream.WriteBuffer(AData[0], Length(AData));
  finally
    Stream.Free;
  end;
end;

function SameSchema(const AExpected: TDBParadoxRecordFields;
  const AActual: TDBParadoxFileFields): Boolean;
var
  Index: SizeInt;
begin
  if Length(AExpected) <> Length(AActual) then
    Exit(False);
  for Index := 0 to High(AExpected) do
    if not SameText(AExpected[Index].Name, AActual[Index].Name) or
      (AExpected[Index].TypeCode <> AActual[Index].FieldType) or
      (AExpected[Index].Length <> AActual[Index].FieldLength) then
      Exit(False);
  Result := True;
end;

function ExpectedMembers(const AIndexes: TDBParadoxSecondaryFamilyIndexes;
  HasMemo: Boolean): TDBParadoxFamilyMembers;
var
  Index, Start, XCount: SizeInt;
  Extensions: TDBParadoxFamilyExtensions;
begin
  if Length(AIndexes) < 1 then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'At least one XG/YG pair is required.');
  Extensions := nil;
  SetLength(Extensions, 2 + Ord(HasMemo) + Length(AIndexes) * 2);
  Extensions[0] := '.DB';
  Extensions[1] := '.PX';
  Start := 2;
  if HasMemo then
  begin
    Extensions[Start] := '.MB';
    Inc(Start);
  end;
  XCount := 0;
  for Index := 0 to High(AIndexes) do
  begin
    Extensions[Start + Index * 2] := AIndexes[Index].DataExtension;
    Extensions[Start + Index * 2 + 1] := AIndexes[Index].IndexExtension;
    if SameText(AIndexes[Index].DataExtension, '.X02') then
    begin
      if (Index <> High(AIndexes)) or
        not SameText(AIndexes[Index].IndexExtension, '.Y02') then
        raise EDBParadoxSecondaryFamilyValidationError.Create(
          'The optional classic .X02/.Y02 index must be last.');
    end
    else
    begin
      if not SameText(AIndexes[Index].DataExtension,
        '.XG' + IntToStr(XCount)) or
        not SameText(AIndexes[Index].IndexExtension,
        '.YG' + IntToStr(XCount)) then
        raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
          'Expected the matching .XG%d/.YG%d index pair.', [XCount, XCount]);
      Inc(XCount);
    end;
  end;
  if XCount < 1 then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'At least one XG/YG pair is required.');
  try
    Extensions := CanonicalDBParadoxFamily(Extensions);
  except
    on E: EDBParadoxFamilyShapeError do
      raise EDBParadoxSecondaryFamilyValidationError.Create(E.Message);
  end;
  SetLength(Result, Length(Extensions));
  for Index := 0 to High(Extensions) do
    Result[Index] := Extensions[Index];
end;

function SameMembers(const ALeft, ARight: TDBParadoxFamilyMembers): Boolean;
var
  LeftIndex, RightIndex: SizeInt;
  Found: Boolean;
begin
  if Length(ALeft) <> Length(ARight) then
    Exit(False);
  for LeftIndex := 0 to High(ALeft) do
  begin
    Found := False;
    for RightIndex := 0 to High(ARight) do
      if SameText(ALeft[LeftIndex], ARight[RightIndex]) then
      begin
        Found := True;
        Break;
      end;
    if not Found then
      Exit(False);
  end;
  Result := True;
end;

function CompareBytes(const ALeft, ARight: TBytes): Integer;
var
  Index, CommonLength: SizeInt;
begin
  CommonLength := Length(ALeft);
  if Length(ARight) < CommonLength then
    CommonLength := Length(ARight);
  for Index := 0 to CommonLength - 1 do
    if ALeft[Index] <> ARight[Index] then
      Exit(Integer(ALeft[Index]) - Integer(ARight[Index]));
  Result := Length(ALeft) - Length(ARight);
end;

function ComparePrimaryKeys(const ALeft, ARight: TBytes;
  AComparator: TDBParadoxSecondaryKeyComparator): Integer;
begin
  if AComparator <> nil then
    Result := AComparator.Compare(ALeft, ARight)
  else
    Result := CompareBytes(ALeft, ARight);
end;

procedure ValidateIndexDefinitions(const AFields: TDBParadoxRecordFields;
  APrimaryKeyFieldIndex: SizeInt;
  const AIndexes: TDBParadoxSecondaryFamilyIndexes;
  AComparatorFactory: TDBParadoxComparatorFactory);
var
  Index, FieldIndex, OtherFieldIndex, KeyLength, HeaderFieldCount,
    HeaderKeyFieldCount, FieldOffset, KeyFieldCount, IndexFieldCount: SizeInt;
  DataTemplate, IndexTemplate: TBytes;
  Encryption: Cardinal;
begin
  ExpectedMembers(AIndexes, False);
  for Index := 0 to High(AIndexes) do
  begin
    DataTemplate := AIndexes[Index].DataTemplate;
    IndexTemplate := AIndexes[Index].IndexTemplate;
    if (Length(DataTemplate) < $80) or
      (Length(IndexTemplate) < $58) then
      raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
        'Index template pair %s/%s is truncated.',
        [AIndexes[Index].DataExtension, AIndexes[Index].IndexExtension]);
    Encryption := ReadUInt32LE(DataTemplate, $25);
    if (Encryption = $FF00FF00) and (Length(DataTemplate) < $60) then
      raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
        'Encrypted index template %s has a truncated key header.',
        [AIndexes[Index].DataExtension]);
    Encryption := ReadUInt32LE(IndexTemplate, $25);
    if (Encryption = $FF00FF00) and (Length(IndexTemplate) < $60) then
      raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
        'Encrypted index template %s has a truncated key header.',
        [AIndexes[Index].IndexExtension]);
    HeaderFieldCount := ReadUInt16LE(DataTemplate, $21);
    HeaderKeyFieldCount := ReadUInt16LE(DataTemplate, $23);
    KeyFieldCount := Length(AIndexes[Index].KeyFieldIndexes);
    if (HeaderFieldCount <> KeyFieldCount + 1) or
      (HeaderKeyFieldCount <> KeyFieldCount) then
      raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
        'Index template %s has a different key-field count.',
        [AIndexes[Index].DataExtension]);
    if (Int64($78) + Int64(KeyFieldCount) * 2 > Length(DataTemplate)) or
      (Int64($78) + Int64(KeyFieldCount) * 2 >
        ReadUInt16LE(DataTemplate, 2)) then
      raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
        'Index template %s has truncated key descriptors.',
        [AIndexes[Index].DataExtension]);
    if (DataTemplate[4] = 5) <> SameText(AIndexes[Index].DataExtension, '.X02') or
      ((DataTemplate[4] = 5) and (AIndexes[Index].IndexTemplate[4] <> 4)) or
      ((DataTemplate[4] = 8) and (AIndexes[Index].IndexTemplate[4] <> 7)) or
      ((DataTemplate[4] <> 5) and (DataTemplate[4] <> 8)) then
      raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
        'Index template %s/%s has an unsupported file-type pair.',
        [AIndexes[Index].DataExtension, AIndexes[Index].IndexExtension]);

    KeyLength := 0;
    FieldOffset := $78;
    for FieldIndex := 0 to KeyFieldCount - 1 do
    begin
       if (AIndexes[Index].KeyFieldIndexes[FieldIndex] < 0) or
        (AIndexes[Index].KeyFieldIndexes[FieldIndex] >= Length(AFields)) then
        raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
          'Index %s references an out-of-range table field.',
           [AIndexes[Index].DataExtension]);
       if AFields[AIndexes[Index].KeyFieldIndexes[FieldIndex]].TypeCode in [$0C..$10] then
         raise EDBParadoxSecondaryFamilyValidationError.Create(
           'Memo/blob fields cannot be secondary index keys.');
      for OtherFieldIndex := 0 to FieldIndex - 1 do
        if AIndexes[Index].KeyFieldIndexes[FieldIndex] =
          AIndexes[Index].KeyFieldIndexes[OtherFieldIndex] then
          if (AComparatorFactory = nil) or
            (AIndexes[Index].KeyFieldIndexes[FieldIndex] <>
              APrimaryKeyFieldIndex) then
            raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
              'Index %s repeats a key field.',
              [AIndexes[Index].DataExtension]);
      if (DataTemplate[FieldOffset + FieldIndex * 2] <>
        AFields[AIndexes[Index].KeyFieldIndexes[FieldIndex]].TypeCode) or
        (DataTemplate[FieldOffset + FieldIndex * 2 + 1] <>
        AFields[AIndexes[Index].KeyFieldIndexes[FieldIndex]].Length) then
        raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
          'Index %s key metadata does not match table field %s.',
          [AIndexes[Index].DataExtension,
           AFields[AIndexes[Index].KeyFieldIndexes[FieldIndex]].Name]);
      Inc(KeyLength, AFields[
        AIndexes[Index].KeyFieldIndexes[FieldIndex]].Length);
    end;
    if ReadUInt16LE(IndexTemplate, 0) <>
      KeyLength + 6 then
      raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
        'Index %s YG record width does not match its XG key.',
        [AIndexes[Index].DataExtension]);
    IndexFieldCount := ReadUInt16LE(IndexTemplate, $21);
    if (IndexFieldCount <> KeyFieldCount) or
      (SizeInt($58) + KeyFieldCount * 2 > Length(IndexTemplate)) then
      raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
        'Index %s YG field count does not match its XG key.',
        [AIndexes[Index].DataExtension]);
    FieldOffset := $58;
    for FieldIndex := 0 to KeyFieldCount - 1 do
    begin
      if (IndexTemplate[FieldOffset] <>
        AFields[AIndexes[Index].KeyFieldIndexes[FieldIndex]].TypeCode) or
        (IndexTemplate[FieldOffset + 1] <>
        AFields[AIndexes[Index].KeyFieldIndexes[FieldIndex]].Length) then
        raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
          'Index %s YG field %d does not match its XG key.',
          [AIndexes[Index].DataExtension, FieldIndex]);
      Inc(FieldOffset, 2);
    end;
    if (AComparatorFactory = nil) and (DataTemplate[4] = 8) and
      (DataTemplate[$55] = 1) then
      for FieldIndex := 0 to KeyFieldCount - 1 do
        if (AIndexes[Index].KeyFieldIndexes[FieldIndex] =
          APrimaryKeyFieldIndex) and
          (AFields[AIndexes[Index].KeyFieldIndexes[FieldIndex]].TypeCode = $01) then
          raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
            'Index %s cannot safely case-fold an alpha primary-key field.',
            [AIndexes[Index].DataExtension]);
  end;
end;

function BuildSortedSourceRows(const ADatabaseTemplate: TBytes;
  const AFields: TDBParadoxRecordFields; APrimaryKeyFieldIndex: SizeInt;
  const ARows: TDBParadoxTableRows; AAlphaCodePage: Word;
  AComparatorFactory: TDBParadoxComparatorFactory): TEncodedSourceRows;
var
  RecordSize, RecordsPerBlock, BlockSize, KeyOffset: SizeInt;
  FieldIndex, RowIndex, InsertAt: SizeInt;
  Encoded: TBytes;
  ScalarValues: TDBParadoxRecordValues;
  Item: TEncodedSourceRow;
  SortOrder: string;
  TextComparator: IComparator;
  KeyComparator: TDBParadoxSecondaryKeyComparator;
  KeyFields: TDBParadoxSecondaryKeyFields;
begin
  if (APrimaryKeyFieldIndex < 0) or
    (APrimaryKeyFieldIndex >= Length(AFields)) then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'The configured primary-key field index is invalid.');
  if Length(ARows) = 0 then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'A secondary family requires at least one table row.');
  if Length(ADatabaseTemplate) < $7A then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'The database template is truncated.');

  TextComparator := nil;
  if AFields[APrimaryKeyFieldIndex].TypeCode = $01 then
  begin
    if AComparatorFactory <> nil then
    begin
      SortOrder := ReadDBParadoxTableSortOrder(ADatabaseTemplate);
      if SortOrder = '' then
        raise EDBParadoxSecondaryFamilyValidationError.Create(
          'An alpha primary key requires a table sort order with a registered comparator.');
      TextComparator := AComparatorFactory.GetComparatorForSortOrder(SortOrder);
    end
    else if AAlphaCodePage <> 0 then
      raise EDBParadoxSecondaryFamilyValidationError.Create(
        'Alpha primary keys with an explicit alpha code page require a registered comparator factory.');
  end;

  RecordSize := ReadUInt16LE(ADatabaseTemplate, 0);
  BlockSize := SizeInt(ADatabaseTemplate[5]) * 1024;
  if (RecordSize <= 0) or (BlockSize <= 6) then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'The database template has invalid block dimensions.');
  RecordsPerBlock := (BlockSize - 6) div RecordSize - 1;
  if RecordsPerBlock <= 0 then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'The database template cannot hold a data record.');
  KeyOffset := 0;
  for FieldIndex := 0 to APrimaryKeyFieldIndex - 1 do
    Inc(KeyOffset, AFields[FieldIndex].Length);

  Result := nil;
  SetLength(Result, Length(ARows));
  for RowIndex := 0 to High(ARows) do
  begin
    // Memo references are not secondary keys; only their physical widths matter.
    ScalarValues := Copy(ARows[RowIndex]);
    for FieldIndex := 0 to High(AFields) do
      if AFields[FieldIndex].TypeCode in [$0C..$10] then
        ScalarValues[FieldIndex] := '';
    Encoded := EncodeDBParadoxRecord(AFields, ScalarValues, nil, AAlphaCodePage);
    if Length(Encoded) <> RecordSize then
      raise EDBParadoxSecondaryFamilyValidationError.Create(
        'Encoded table row width differs from the database template.');
    Result[RowIndex].Data := Encoded;
    Result[RowIndex].PrimaryKey := Copy(Encoded, KeyOffset,
      AFields[APrimaryKeyFieldIndex].Length);
  end;

  KeyComparator := nil;
  try
    if TextComparator <> nil then
    begin
      SetLength(KeyFields, 1);
      KeyFields[0].TypeCode := $01;
      KeyFields[0].Width := AFields[APrimaryKeyFieldIndex].Length;
      KeyComparator := TDBParadoxSecondaryKeyComparator.Create(
        KeyFields, TextComparator, False);
    end;
    for RowIndex := 1 to High(Result) do
    begin
      Item := Result[RowIndex];
      InsertAt := RowIndex;
      while (InsertAt > 0) and
        (ComparePrimaryKeys(Result[InsertAt - 1].PrimaryKey, Item.PrimaryKey,
          KeyComparator) > 0) do
      begin
        Result[InsertAt] := Result[InsertAt - 1];
        Dec(InsertAt);
      end;
      Result[InsertAt] := Item;
    end;
    for RowIndex := 1 to High(Result) do
      if ComparePrimaryKeys(Result[RowIndex - 1].PrimaryKey,
        Result[RowIndex].PrimaryKey, KeyComparator) = 0 then
        raise EDBParadoxSecondaryFamilyValidationError.Create(
          'Primary-key values must be unique.');
  finally
    KeyComparator.Free;
  end;
  for RowIndex := 0 to High(Result) do
    Result[RowIndex].SourceBlock := RowIndex div RecordsPerBlock + 1;
end;

function BuildSecondaryRecords(const AFields: TDBParadoxRecordFields;
  const AIndexes: TDBParadoxSecondaryFamilyIndexes;
  const ASourceRows: TEncodedSourceRows;
  AIndexIndex: SizeInt): TDBParadoxSecondaryRecords;
var
  RowIndex, KeyFieldIndex, FieldOffset, KeyLength, Index,
    DestinationOffset: SizeInt;
begin
  KeyLength := 0;
  for Index := 0 to High(AIndexes[AIndexIndex].KeyFieldIndexes) do
    Inc(KeyLength,
      AFields[AIndexes[AIndexIndex].KeyFieldIndexes[Index]].Length);
  Result := nil;
  SetLength(Result, Length(ASourceRows));
  for RowIndex := 0 to High(ASourceRows) do
  begin
    SetLength(Result[RowIndex].Key, KeyLength);
    DestinationOffset := 0;
    for Index := 0 to High(AIndexes[AIndexIndex].KeyFieldIndexes) do
    begin
      KeyFieldIndex := AIndexes[AIndexIndex].KeyFieldIndexes[Index];
      FieldOffset := 0;
      for KeyFieldIndex := 0 to AIndexes[AIndexIndex].KeyFieldIndexes[Index] - 1 do
        Inc(FieldOffset, AFields[KeyFieldIndex].Length);
      KeyFieldIndex := AIndexes[AIndexIndex].KeyFieldIndexes[Index];
      Move(ASourceRows[RowIndex].Data[FieldOffset],
        Result[RowIndex].Key[DestinationOffset],
        AFields[KeyFieldIndex].Length);
      Inc(DestinationOffset, AFields[KeyFieldIndex].Length);
    end;
    Result[RowIndex].DataBlockNumber := ASourceRows[RowIndex].SourceBlock;
  end;
end;

procedure BuildFamilyFiles(const ADatabaseTemplate, APrimaryIndexTemplate: TBytes;
  const AFields: TDBParadoxRecordFields; APrimaryKeyFieldIndex: SizeInt;
  const ARows: TDBParadoxTableRows;
  const AIndexes: TDBParadoxSecondaryFamilyIndexes;
  const AMemoFile: TBytes; AAlphaCodePage: Word;
  AComparatorFactory: TDBParadoxComparatorFactory;
  out ADatabaseFile, APrimaryIndexFile, AMemoOutput: TBytes;
  out ASecondaryFiles: array of TDBParadoxBuiltSecondaryIndex);
var
  TableFiles: TDBParadoxBuiltFiles;
  SourceRows: TEncodedSourceRows;
  Records: TDBParadoxSecondaryRecords;
  MemoWriter: TDBParadoxMemoWriter;
  Index: SizeInt;
begin
  if Length(ASecondaryFiles) <> Length(AIndexes) then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'Secondary-family output storage has an invalid size.');
  ValidateIndexDefinitions(AFields, APrimaryKeyFieldIndex, AIndexes,
    AComparatorFactory);
  MemoWriter := TDBParadoxMemoWriter.Create(AMemoFile,
    ReadEncryption(ADatabaseTemplate));
  try
    TableFiles := BuildDBParadoxTableFiles(ADatabaseTemplate,
      APrimaryIndexTemplate, AFields, APrimaryKeyFieldIndex, ARows, MemoWriter,
      AAlphaCodePage, AComparatorFactory);
    AMemoOutput := TableFiles.MemoFile;
  finally
    MemoWriter.Free;
  end;
  SourceRows := BuildSortedSourceRows(ADatabaseTemplate, AFields,
    APrimaryKeyFieldIndex, ARows, AAlphaCodePage, AComparatorFactory);
  ADatabaseFile := TableFiles.DatabaseFile;
  APrimaryIndexFile := TableFiles.PrimaryIndexFile;
  if Length(APrimaryIndexFile) <= $2C then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'The generated primary index has no revision marker.');
  for Index := 0 to High(AIndexes) do
  begin
    Records := BuildSecondaryRecords(AFields, AIndexes, SourceRows, Index);
    if AComparatorFactory = nil then
      ASecondaryFiles[Index] := BuildDBParadoxSecondaryIndexFiles(
        AIndexes[Index].DataTemplate, AIndexes[Index].IndexTemplate,
        APrimaryIndexFile[$2C], Records)
    else
      ASecondaryFiles[Index] := BuildDBParadoxSecondaryIndexFilesWithComparators(
        AIndexes[Index].DataTemplate, AIndexes[Index].IndexTemplate,
        APrimaryIndexFile[$2C], Records, AComparatorFactory);
  end;
end;

procedure ValidateDatabaseRows(const AFileName: string;
  const AFields: TDBParadoxRecordFields; const ARows: TDBParadoxTableRows);
var
  ActualFields: TDBParadoxFileFields;
  ActualRows: TDBParadoxFileRows;
  RecordSize: Integer;
begin
  ReadDBParadoxTable(AFileName, ActualFields, ActualRows, RecordSize);
  if not SameSchema(AFields, ActualFields) then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'The staged table schema does not match the expected schema.');
  if Length(ActualRows) <> Length(ARows) then
    raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
      'The staged table contains %d rows; expected %d.',
      [Length(ActualRows), Length(ARows)]);
end;

constructor TDBParadoxSecondaryFamilyStageBuilder.Create(
  const ADatabaseTemplate, APrimaryIndexTemplate: TBytes;
  const AFields: TDBParadoxRecordFields; APrimaryKeyFieldIndex: SizeInt;
  const ARows: TDBParadoxTableRows;
  const AIndexes: TDBParadoxSecondaryFamilyIndexes;
  const AMemoFile: TBytes; AAlphaCodePage: Word;
  AComparatorFactory: TDBParadoxComparatorFactory);
begin
  inherited Create;
  FDatabaseTemplate := CopyBytes(ADatabaseTemplate);
  FDatabaseEncryption := ReadDBParadoxEncryption(ADatabaseTemplate);
  FPrimaryIndexTemplate := CopyBytes(APrimaryIndexTemplate);
  FMemoTemplate := CopyBytes(AMemoFile);
  FFields := CopyFields(AFields);
  FPrimaryKeyFieldIndex := APrimaryKeyFieldIndex;
  FAlphaCodePage := AAlphaCodePage;
  FRows := CopyRows(ARows);
  FIndexes := CopyIndexes(AIndexes);
  if AComparatorFactory <> nil then FComparatorFactory := AComparatorFactory.Clone;
end;

destructor TDBParadoxSecondaryFamilyStageBuilder.Destroy;
begin
  FComparatorFactory.Free;
  inherited Destroy;
end;

function TDBParadoxSecondaryFamilyStageBuilder.IncludesMemoMember: Boolean;
begin
  Result := Length(FMemoTemplate) > 0;
end;

procedure TDBParadoxSecondaryFamilyStageBuilder.BuildFiles;
begin
  SetLength(FSecondaryFiles, Length(FIndexes));
  BuildFamilyFiles(FDatabaseTemplate, FPrimaryIndexTemplate, FFields,
    FPrimaryKeyFieldIndex, FRows, FIndexes, FMemoTemplate, FAlphaCodePage,
    FComparatorFactory, FDatabaseFile,
    FPrimaryIndexFile, FMemoFile, FSecondaryFiles);
end;

procedure TDBParadoxSecondaryFamilyStageBuilder.BeginBuild(
  const AStageDirectory, ATableBaseName: string;
  const AMembers: TDBParadoxFamilyMembers);
var
  Members: TDBParadoxFamilyMembers;
  Index: SizeInt;
begin
  if FBuildActive then
    raise EDBParadoxPublicationError.Create(
      'A secondary-family build is already active.');
  if (Trim(AStageDirectory) = '') or (Trim(ATableBaseName) = '') then
    raise EDBParadoxPublicationError.Create(
      'A staging directory and table base name are required.');
  Members := ExpectedMembers(FIndexes, Length(FMemoTemplate) > 0);
  if not SameMembers(Members, AMembers) then
    raise EDBParadoxPublicationError.Create(
      'The requested family does not match the configured secondary indexes.');
  for Index := 0 to High(FIndexes) do
    if not SameText(FIndexes[Index].DataExtension, '.X02') then
      FIndexes[Index].DataTemplate := CopyBytes(FIndexes[Index].DataTemplate);
  SetLength(FWrittenMembers, Length(Members));
  if Length(FWrittenMembers) > 0 then
    FillChar(FWrittenMembers[0], Length(FWrittenMembers) * SizeOf(Boolean), 0);
  BuildFiles;
  FBuildActive := True;
end;

procedure TDBParadoxSecondaryFamilyStageBuilder.BuildMember(
  const AStageDirectory, ATableBaseName, AMember: string);
var
  MemberIndex, Index: SizeInt;
  Data: TBytes;
begin
  if not FBuildActive then
    raise EDBParadoxPublicationError.Create(
      'A secondary-family build is not active.');
  if SameText(AMember, '.DB') then
  begin
    MemberIndex := 0;
    Data := FDatabaseFile;
  end
  else if SameText(AMember, '.PX') then
  begin
    MemberIndex := 1;
    Data := FPrimaryIndexFile;
  end
  else if SameText(AMember, '.MB') and (Length(FMemoFile) > 0) then
  begin
    MemberIndex := 2;
    Data := FMemoFile;
  end
  else
  begin
    MemberIndex := -1;
    for Index := 0 to High(FIndexes) do
      if SameText(AMember, FIndexes[Index].DataExtension) or
        SameText(AMember, FIndexes[Index].IndexExtension) then
      begin
        MemberIndex := 2 + Ord(Length(FMemoTemplate) > 0) + Index * 2;
        if SameText(AMember, FIndexes[Index].IndexExtension) then
          Inc(MemberIndex);
        Data := FSecondaryFiles[Index].DataFile;
        if SameText(AMember, FIndexes[Index].IndexExtension) then
          Data := FSecondaryFiles[Index].IndexFile;
        Break;
      end;
  end;
  if (MemberIndex < 0) or (MemberIndex >= Length(FWrittenMembers)) then
    raise EDBParadoxPublicationError.CreateFmt(
      'The secondary-family builder cannot write member "%s".', [AMember]);
  if FWrittenMembers[MemberIndex] then
    raise EDBParadoxPublicationError.CreateFmt(
      'The secondary-family member "%s" was requested more than once.',
      [AMember]);
  WriteFileBytes(IncludeTrailingPathDelimiter(AStageDirectory) +
    ATableBaseName + AMember, Data);
  FWrittenMembers[MemberIndex] := True;
end;

procedure TDBParadoxSecondaryFamilyStageBuilder.EndBuild;
var
  Index: SizeInt;
begin
  if not FBuildActive then
    raise EDBParadoxPublicationError.Create(
      'A secondary-family build is not active.');
  for Index := 0 to High(FWrittenMembers) do
    if not FWrittenMembers[Index] then
      raise EDBParadoxPublicationError.Create(
        'The secondary-family build did not write every member.');
  FBuildActive := False;
end;

procedure TDBParadoxSecondaryFamilyStageBuilder.AbortBuild;
begin
  FBuildActive := False;
end;

constructor TDBParadoxSecondaryFamilyValidator.Create(
  const ADatabaseTemplate, APrimaryIndexTemplate: TBytes;
  const AFields: TDBParadoxRecordFields; APrimaryKeyFieldIndex: SizeInt;
  const ARows: TDBParadoxTableRows;
  const AIndexes: TDBParadoxSecondaryFamilyIndexes;
  const AMemoFile: TBytes; AAlphaCodePage: Word;
  AComparatorFactory: TDBParadoxComparatorFactory);
begin
  inherited Create;
  FDatabaseTemplate := CopyBytes(ADatabaseTemplate);
  FDatabaseEncryption := ReadDBParadoxEncryption(ADatabaseTemplate);
  FMemoTemplate := CopyBytes(AMemoFile);
  FPrimaryIndexTemplate := CopyBytes(APrimaryIndexTemplate);
  FFields := CopyFields(AFields);
  FPrimaryKeyFieldIndex := APrimaryKeyFieldIndex;
  FAlphaCodePage := AAlphaCodePage;
  FRows := CopyRows(ARows);
  FIndexes := CopyIndexes(AIndexes);
  if AComparatorFactory <> nil then FComparatorFactory := AComparatorFactory.Clone;
end;

destructor TDBParadoxSecondaryFamilyValidator.Destroy;
begin
  FComparatorFactory.Free;
  inherited Destroy;
end;

function StagedMemberExtension(const AMembers: TDBParadoxFamilyMembers;
  const ACanonical: string): string;
var
  Index: SizeInt;
begin
  for Index := 0 to High(AMembers) do
    if SameText(AMembers[Index], ACanonical) then
      Exit(AMembers[Index]);
  raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
    'The staged family is missing member "%s".', [ACanonical]);
end;

procedure TDBParadoxSecondaryFamilyValidator.Validate(
  const AStageDirectory, ATableBaseName: string;
  const AMembers: TDBParadoxFamilyMembers);
var
  Expected: TDBParadoxFamilyMembers;
  ExpectedDatabase, ExpectedPrimary, ExpectedMemo: TBytes;
  MemoWriter: TDBParadoxMemoWriter;
  ActualIndex: TBytes;
  ExpectedSecondary: array of TDBParadoxBuiltSecondaryIndex;
  Index: SizeInt;
  BasePath: string;
  Actual: TBytes;
  PrimaryRevision: Byte;
  TableDataBlockCount: Integer;
begin
  Expected := ExpectedMembers(FIndexes, Length(FMemoTemplate) > 0);
  if not SameMembers(Expected, AMembers) then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'The staged member set does not match the configured secondary indexes.');
  ValidateDatabaseRows(IncludeTrailingPathDelimiter(AStageDirectory) +
    ATableBaseName + StagedMemberExtension(AMembers, '.DB'), FFields, FRows);
  SetLength(ExpectedSecondary, Length(FIndexes));
  MemoWriter := TDBParadoxMemoWriter.Create(FMemoTemplate, FDatabaseEncryption);
  try
    BuildFamilyFiles(FDatabaseTemplate, FPrimaryIndexTemplate, FFields,
      FPrimaryKeyFieldIndex, FRows, FIndexes, MemoWriter.CopyMemoFile,
      FAlphaCodePage, FComparatorFactory,
      ExpectedDatabase, ExpectedPrimary, ExpectedMemo, ExpectedSecondary);
  finally
    MemoWriter.Free;
  end;
  if Length(ExpectedPrimary) <= $2C then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'The generated primary index does not contain a revision marker.');
  PrimaryRevision := ExpectedPrimary[$2C];
  TableDataBlockCount := ReadUInt16LE(ExpectedDatabase, $0C);
  BasePath := IncludeTrailingPathDelimiter(AStageDirectory) + ATableBaseName;
  Actual := ReadFileBytes(BasePath + StagedMemberExtension(AMembers, '.DB'));
  if not SameBytes(ExpectedDatabase, Actual) then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'The staged .DB differs from the expected table build.');
  Actual := ReadFileBytes(BasePath + StagedMemberExtension(AMembers, '.PX'));
  if not SameBytes(ExpectedPrimary, Actual) then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'The staged .PX differs from the expected primary-index build.');
  if (Length(ExpectedMemo) > 0) and
    not SameBytes(ExpectedMemo, ReadFileBytes(BasePath +
      StagedMemberExtension(AMembers, '.MB'))) then
    raise EDBParadoxSecondaryFamilyValidationError.Create(
      'The staged .MB differs from the expected memo build.');
  for Index := 0 to High(FIndexes) do
  begin
    Actual := ReadFileBytes(BasePath +
      StagedMemberExtension(AMembers, FIndexes[Index].DataExtension));
    ActualIndex := ReadFileBytes(BasePath +
      StagedMemberExtension(AMembers, FIndexes[Index].IndexExtension));
    if FComparatorFactory = nil then
      ValidateDBParadoxSecondaryIndexFiles(FIndexes[Index].DataTemplate,
        FIndexes[Index].IndexTemplate, Actual, ActualIndex, PrimaryRevision,
        TableDataBlockCount)
    else
      ValidateDBParadoxSecondaryIndexFilesWithComparators(
        FIndexes[Index].DataTemplate, FIndexes[Index].IndexTemplate,
        Actual, ActualIndex, PrimaryRevision, TableDataBlockCount,
        FComparatorFactory);
    if not SameBytes(ExpectedSecondary[Index].DataFile, Actual) then
      raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
        'Staged member %s differs from the expected secondary-index build.',
        [FIndexes[Index].DataExtension]);
    if not SameBytes(ExpectedSecondary[Index].IndexFile, ActualIndex) then
      raise EDBParadoxSecondaryFamilyValidationError.CreateFmt(
        'Staged member %s differs from the expected secondary-index build.',
        [FIndexes[Index].IndexExtension]);
  end;
end;

end.
