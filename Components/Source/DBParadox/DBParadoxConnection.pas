unit DBParadoxConnection;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, Types, Classes, DB, BufDataset, SQLDB, DBParadoxFamilyPublisher,
  DBParadoxComparator, DBParadoxFileReader, DBParadoxRecordEncoder,
  DBParadoxTableFileBuilder;

type
  EDBParadoxProviderError = class(EDatabaseError);
  EDBParadoxNotImplemented = class(EDBParadoxProviderError);
  EDBParadoxUnsupportedFeature = class(EDBParadoxProviderError);

  TDBParadoxCachedTable = class
  public
    FileName: string;
    FileSize: Int64;
    FileWriteTime: Int64;
    MemoFileSize: Int64;
    MemoFileWriteTime: Int64;
    Fields: TDBParadoxFileFields;
    Rows: TDBParadoxFileRows;
    RecordSize: Integer;
    PrimaryKeyFieldCount: Integer;
    SortOrder: string;
    AlphaCodePage: Word;
    MemoData: TBytes;
  end;

  TDBParadoxConnection = class(TSQLConnection)
  private
    FOpenDocumentCount: Integer;
    FReadOnlyAccess: Boolean;
    FMemoReadCodePage: Word;
    FStrictAlphaCodePageWrites: Boolean;
    FSecondaryComparatorFactory: TDBParadoxComparatorFactory;
    FCachedTables: TList;
    procedure CursorOpened;
    procedure CursorClosed;
    procedure SetReadOnlyAccess(AValue: Boolean);
    procedure SetMemoReadCodePage(AValue: Word);
    procedure SetStrictAlphaCodePageWrites(AValue: Boolean);
    function FindCachedTable(const AFileName: string): TDBParadoxCachedTable;
    procedure StoreCachedTable(ATable: TDBParadoxCachedTable);
    procedure ClearTableCache;
  protected
    procedure DoInternalConnect; override;
    procedure DoInternalDisconnect; override;

    function AllocateCursorHandle: TSQLCursor; override;
    procedure DeAllocateCursorHandle(var Cursor: TSQLCursor); override;
    function AllocateTransactionHandle: TSQLHandle; override;

    procedure PrepareStatement(Cursor: TSQLCursor;
      ATransaction: TSQLTransaction; SQL: string;
      AParams: TParams); override;
    procedure UnPrepareStatement(Cursor: TSQLCursor); override;
    procedure Execute(Cursor: TSQLCursor; ATransaction: TSQLTransaction;
      AParams: TParams); override;
    function Fetch(Cursor: TSQLCursor): Boolean; override;
    procedure AddFieldDefs(Cursor: TSQLCursor;
      FieldDefs: TFieldDefs); override;
    function LoadField(Cursor: TSQLCursor; FieldDef: TFieldDef;
      Buffer: Pointer; out CreateBlob: Boolean): Boolean; override;
    procedure LoadBlobIntoBuffer(FieldDef: TFieldDef;
      ABlobBuf: PBufBlobField; Cursor: TSQLCursor;
      ATransaction: TSQLTransaction); override;
    procedure FreeFldBuffers(Cursor: TSQLCursor); override;

    function GetTransactionHandle(AHandle: TSQLHandle): Pointer; override;
    function RowsAffected(Cursor: TSQLCursor): TRowsCount; override;
    function Commit(AHandle: TSQLHandle): Boolean; override;
    function RollBack(AHandle: TSQLHandle): Boolean; override;
    procedure PublishFamily(const ATableFileName: string;
      const ABuilder: IDBParadoxFamilyStageBuilder;
      const AValidator: IDBParadoxFamilyValidator;
      const AExpectedMembers: TDBParadoxExpectedFamilyMembers); virtual;
    function StartDBTransaction(AHandle: TSQLHandle;
      AParams: string): Boolean; override;
    procedure CommitRetaining(AHandle: TSQLHandle); override;
    procedure RollBackRetaining(AHandle: TSQLHandle); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SetSecondaryComparatorFactory(
      AFactory: TDBParadoxComparatorFactory);
    { Replaces all rows of one existing table family in a single publication.
      AColumnNames selects the supplied columns; omitted fields stay empty.
      An autoincrement primary key is assigned sequentially (1..n) and must
      be omitted or empty in ARows. The connection must be writable and have
      no active SQLDB transaction. }
    procedure ReplaceTableData(const ATableName: string;
      const AColumnNames: array of string;
      const ARows: TDBParadoxTableRows);
    { Releases parsed read-only table images kept in memory. Open cursors are
      not affected; subsequent statements read the files again. }
    procedure ReleaseTableCache;
    property OpenCursorCount: Integer read FOpenDocumentCount;
  published
    // Callers must exclude writers that do not use DBParadox family locks.
    property ReadOnlyAccess: Boolean read FReadOnlyAccess
      write SetReadOnlyAccess default False;
    property MemoReadCodePage: Word read FMemoReadCodePage
      write SetMemoReadCodePage default 1252;
    property StrictAlphaCodePageWrites: Boolean read FStrictAlphaCodePageWrites
      write SetStrictAlphaCodePageWrites default False;
  end;

implementation

uses
  {$IFDEF MSWINDOWS}Windows, {$ENDIF}
  {$IFDEF LINUX}BaseUnix, {$ENDIF}
  DBParadoxSQLParser, DBParadoxMemo,
  DBParadoxFamilyJournal, DBParadoxFamilyLock, DBParadoxFamilySnapshot,
  DBParadoxStagedTable, DBParadoxDMLExecutor,
  DBParadoxPrimaryFamilyAdapter,
  DBParadoxSecondaryFamilyAdapter, charset, cp437, cp850, cp1252;

const
  pxfAlpha = $01;
  pxfDate = $02;    { Date: 4-Byte-Tagesnummer seit dem 1.1.1 }
  pxfLong = $04;
  pxfNumber = $06;  { Number: 8-Byte IEEE-Gleitkommazahl }
  pxfMemo = $0C;
  pxfBlob = $0D;
  pxfFormattedMemo = $0E;
  pxfOle = $0F;
  pxfGraphic = $10;
  pxfAutoIncrement = $16;
  { Differenz der Epochen: Paradox zaehlt Tage ab 1.1.0001, Delphi (TDateTime)
    ab 30.12.1899. }
  ParadoxDateOffset = 693594;

type
  TDBParadoxCommitOutcome = (
    dcoReady,
    dcoPublishedCleanupPending,
    dcoUncertain
  );

  TDBParadoxField = TDBParadoxFileField;

  TDBParadoxFieldArray = TDBParadoxFileFields;

  TDBParadoxValue = record
    FieldType: Byte;
    IsNull: Boolean;
    IntegerValue: Int64;
    DoubleValue: Double;   { fuer pxfNumber }
    StringValue: UnicodeString;
    BinaryValue: TBytes;
  end;

  TDBParadoxValueArray = array of TDBParadoxValue;

  TDBParadoxResultRow = record
    RecordNumber: Integer;
    Values: TDBParadoxValueArray;
  end;

  TDBParadoxResultRows = array of TDBParadoxResultRow;

  TDBParadoxCursor = class(TSQLCursor)
  private
    FConnection: TDBParadoxConnection;
    FAlphaCodePage: Word;
    FMemoData: TBytes;
    FRecordSize: Integer;
    FRecordCount: Integer;
    FNextRecord: Integer;
    FCurrentRecord: Integer;
    FCurrentRowIndex: Integer;
    FFields: TDBParadoxFieldArray;
    FTableRows: TDBParadoxFileRows;
    FResultFields: array of Integer;
    FRequiredFields: array of Boolean;
    FRows: TDBParadoxResultRows;
    FPlan: TDBParadoxSelectPlan;
    FDMLPlan: TDBParadoxDMLPlan;
    FDMLStatement: Boolean;
    FAffectedRows: Integer;
    FCursorRegistered: Boolean;
    function FindFieldIndex(const AName: string): Integer;
    procedure ResolvePlanFields;
    procedure BuildResultRows(AParams: TParams);
    function CompareRows(const LeftRow, RightRow: TDBParadoxResultRow): Integer;
    procedure SortRows;
    procedure QuickSortRows(LeftIndex, RightIndex: Integer);
    procedure OpenTable(const ATableName: string);
    procedure CloseTable;
  public
    destructor Destroy; override;
  end;

  TDBParadoxTransactionHandle = class(TSQLHandle)
  public
    Active: Boolean;
    CommitOutcome: TDBParadoxCommitOutcome;
    Snapshot: TDBParadoxFamilySnapshot;
    StagedTable: TDBParadoxStagedTable;
    HasMutations: Boolean;
    Encryption: Cardinal;
    MemoCodePage: Word;
    AlphaCodePage: Word;
    WriteAlphaCodePage: Word;
    RowsAffected: Integer;
    destructor Destroy; override;
    procedure ClearStagedState;
  end;

procedure RaiseUnsupported(const AFeature: string);
begin
  raise EDBParadoxUnsupportedFeature.CreateFmt(
    'DBParadox does not support %s.', [AFeature]);
end;

function RequireCursor(ACursor: TSQLCursor): TDBParadoxCursor;
begin
  if not (ACursor is TDBParadoxCursor) then
    raise EDBParadoxProviderError.Create(
      'The SQLDB cursor does not belong to DBParadox.');
  Result := TDBParadoxCursor(ACursor);
end;

function RequireTransaction(AHandle: TSQLHandle): TDBParadoxTransactionHandle;
begin
  if not (AHandle is TDBParadoxTransactionHandle) then
    raise EDBParadoxProviderError.Create(
      'The SQLDB transaction handle does not belong to DBParadox.');
  Result := TDBParadoxTransactionHandle(AHandle);
end;

procedure CheckTransactionCommitOutcome(
  ATransaction: TDBParadoxTransactionHandle);
begin
  case ATransaction.CommitOutcome of
    dcoPublishedCleanupPending:
      raise EDBParadoxProviderError.Create(
        'The DBParadox family was published, but cleanup is pending. Retry Commit to recover and finalize it; Rollback is not valid.');
    dcoUncertain:
      raise EDBParadoxProviderError.Create(
        'The DBParadox publication outcome is uncertain. Stop using this transaction and reopen the table so journal recovery can resolve it.');
  end;
end;

destructor TDBParadoxTransactionHandle.Destroy;
begin
  ClearStagedState;
  inherited Destroy;
end;

procedure TDBParadoxTransactionHandle.ClearStagedState;
begin
  FreeAndNil(StagedTable);
  FreeAndNil(Snapshot);
  HasMutations := False;
  Encryption := 0;
  MemoCodePage := 1252;
  AlphaCodePage := 1252;
  WriteAlphaCodePage := 0;
  RowsAffected := 0;
  CommitOutcome := dcoReady;
end;

function DecodeFieldValue(const AMemoData: TBytes;
  const Field: TDBParadoxFileField;
  const RecordData: TBytes; RecordNumber: Integer;
  AlphaCodePage: Word = 0): TDBParadoxValue; forward;
function ParameterValue(AParam: TParam; const Field: TDBParadoxField;
  const ParameterName: string; AlphaCodePage: Word = 0): TDBParadoxValue; forward;
function CompareValues(const LeftValue, RightValue: TDBParadoxValue;
  NullsFirst: Boolean): Integer; forward;

function ResolveTableFileName(AConnection: TDBParadoxConnection;
  const ATableName: string): string;
var
  TableExtension: string;
begin
  Result := ATableName;
  TableExtension := ExtractFileExt(Result);
  if TableExtension = '' then
    Result := Result + '.DB'
  else if not SameText(TableExtension, '.DB') then
    raise EDBParadoxUnsupportedFeature.CreateFmt(
      'Only .DB Paradox table names are supported, not "%s".',
      [TableExtension]);
  if ExtractFileName(Result) <> Result then
    raise EDBParadoxUnsupportedFeature.Create(
      'Table paths are not allowed in DBParadox statements.');
  Result := ExpandFileName(
    IncludeTrailingPathDelimiter(AConnection.DatabaseName) + Result);
end;

function SortOrderCodePage(const SortOrder: string): Word;
begin
  if SortOrder = 'intl850' then Exit(850);
  if (SortOrder = 'ascii') or (SortOrder = 'intl') then Exit(437);
  if SortOrder = 'ANSIINTL' then Exit(1252);
  Result := 0;
end;

function SnapshotFieldsAsRecordFields(
  const AFields: TDBParadoxFileFields): TDBParadoxRecordFields;
var
  Index: SizeInt;
begin
  SetLength(Result, Length(AFields));
  for Index := 0 to High(AFields) do
  begin
    Result[Index].Name := AFields[Index].Name;
    Result[Index].TypeCode := AFields[Index].FieldType;
    Result[Index].Length := AFields[Index].FieldLength;
  end;
end;

function SnapshotRowsAsValues(const AMemoData: TBytes;
  const AFields: TDBParadoxFileFields;
  const ARows: TDBParadoxFileRows; PrimaryKeyFieldIndex: SizeInt;
  AlphaCodePage, MemoCodePage, WriteAlphaCodePage: Word): TDBParadoxTableRows;
var
  RowIndex, FieldIndex, AutoIncrementFieldIndex: SizeInt;
  Value: TDBParadoxValue;
  RecordField: TDBParadoxRecordField;
  Encoded: TBytes;
begin
  AutoIncrementFieldIndex := -1;
  for FieldIndex := 0 to High(AFields) do
    if AFields[FieldIndex].FieldType = pxfAutoIncrement then
    begin
      if AutoIncrementFieldIndex >= 0 then
        RaiseUnsupported('tables with multiple autoincrement fields');
      AutoIncrementFieldIndex := FieldIndex;
      if FieldIndex <> PrimaryKeyFieldIndex then
        RaiseUnsupported('tables with a non-primary autoincrement field');
    end
    else if AFields[FieldIndex].FieldType in [$09, $17] then
      RaiseUnsupported('writes to tables with unverified logical or BCD fields');
  SetLength(Result, Length(ARows));
  for RowIndex := 0 to High(ARows) do
  begin
    SetLength(Result[RowIndex], Length(AFields));
    for FieldIndex := 0 to High(AFields) do
    begin
      Value := DecodeFieldValue(AMemoData, AFields[FieldIndex],
        ARows[RowIndex].Data, ARows[RowIndex].RecordNumber, AlphaCodePage);
      if (AFields[FieldIndex].FieldType in [pxfMemo, pxfFormattedMemo]) and
        not Value.IsNull then
        Value.StringValue := DecodeDBParadoxMemoTextCodePage(
          Value.BinaryValue, MemoCodePage);
      if Value.IsNull then
        Result[RowIndex][FieldIndex] := ''
      else if Value.FieldType in [pxfAlpha, pxfMemo, pxfFormattedMemo] then
        Result[RowIndex][FieldIndex] := Value.StringValue
      else if Value.FieldType in [pxfBlob, pxfOle, pxfGraphic] then
        Result[RowIndex][FieldIndex] := EncodeDBParadoxBinaryValue(Value.BinaryValue)
      else if Value.FieldType = $03 then
        Result[RowIndex][FieldIndex] := UnicodeString(IntToStr(Value.IntegerValue))
      else if Value.FieldType = $09 then
        if Value.IntegerValue <> 0 then Result[RowIndex][FieldIndex] := 'TRUE'
        else Result[RowIndex][FieldIndex] := 'FALSE'
      else if Value.FieldType = $17 then
        Result[RowIndex][FieldIndex] := Value.StringValue
      else if (Value.FieldType = pxfNumber) or (Value.FieldType = pxfDate) then
        Result[RowIndex][FieldIndex] := UnicodeString(FloatToStr(Value.DoubleValue))
      else
        Result[RowIndex][FieldIndex] := UnicodeString(IntToStr(Value.IntegerValue));
      if Value.FieldType in [pxfMemo, pxfFormattedMemo] then
      begin
        if not Value.IsNull then
        begin
          Encoded := EncodeDBParadoxMemoText(Value.StringValue);
          if (Length(Encoded) <> Length(Value.BinaryValue)) or
            ((Length(Encoded) > 0) and
             not CompareMem(@Encoded[0], @Value.BinaryValue[0], Length(Encoded))) then
            RaiseUnsupported('memo text that cannot be rebuilt losslessly');
        end;
      end
      else if not (Value.FieldType in [pxfBlob, pxfOle, pxfGraphic]) then
      begin
        RecordField.Name := AFields[FieldIndex].Name;
        RecordField.TypeCode := AFields[FieldIndex].FieldType;
        RecordField.Length := AFields[FieldIndex].FieldLength;
        Encoded := EncodeDBParadoxRecord([RecordField],
          [Result[RowIndex][FieldIndex]], nil, WriteAlphaCodePage);
        if (Length(Encoded) <> AFields[FieldIndex].FieldLength) or
          not CompareMem(@Encoded[0],
            @ARows[RowIndex].Data[AFields[FieldIndex].Offset], Length(Encoded)) then
          RaiseUnsupported('field values that cannot be rebuilt losslessly');
      end;
    end;
  end;
end;

function ExistingRowValues(const AFields: TDBParadoxFileFields;
  APrimaryKeyFieldIndex: SizeInt;
  const ARows: TDBParadoxTableRows; AParam: TParam;
  AlphaCodePage: Word): TDBParadoxRecordValues;
var
  KeyValue, RowValue: TDBParadoxValue;
  RowIndex: SizeInt;
begin
  SetLength(Result, Length(AFields));
  if not Assigned(AParam) then
    Exit;
  KeyValue := ParameterValue(AParam, AFields[APrimaryKeyFieldIndex],
    AParam.Name, AlphaCodePage);
  if KeyValue.IsNull then
    Exit;
  for RowIndex := 0 to High(ARows) do
  begin
    if AFields[APrimaryKeyFieldIndex].FieldType = pxfAlpha then
    begin
      RowValue.FieldType := pxfAlpha;
      RowValue.IsNull := ARows[RowIndex][APrimaryKeyFieldIndex] = '';
      RowValue.IntegerValue := 0;
      RowValue.DoubleValue := 0;
      RowValue.StringValue :=
        AnsiString(ARows[RowIndex][APrimaryKeyFieldIndex]);
    end
    else if AFields[APrimaryKeyFieldIndex].FieldType = pxfNumber then
    begin
      RowValue.FieldType := pxfNumber;
      RowValue.IsNull := ARows[RowIndex][APrimaryKeyFieldIndex] = '';
      RowValue.IntegerValue := 0;
      RowValue.DoubleValue := 0;
      if not RowValue.IsNull then
        RowValue.DoubleValue := StrToFloat(
          ARows[RowIndex][APrimaryKeyFieldIndex]);
      RowValue.StringValue := '';
    end
    else
    begin
      RowValue.FieldType :=
        AFields[APrimaryKeyFieldIndex].FieldType;
      RowValue.IsNull := ARows[RowIndex][APrimaryKeyFieldIndex] = '';
      RowValue.IntegerValue := 0;
      RowValue.DoubleValue := 0;
      if not RowValue.IsNull then
        RowValue.IntegerValue := StrToInt64(
          ARows[RowIndex][APrimaryKeyFieldIndex]);
      RowValue.StringValue := '';
    end;
    if CompareValues(RowValue, KeyValue, True) = 0 then
      Exit(Copy(ARows[RowIndex], 0, Length(ARows[RowIndex])));
  end;
end;

function SnapshotRowsAsFileRows(const AFields: TDBParadoxRecordFields;
  const ARows: TDBParadoxTableRows;
  AMemoWriter: TDBParadoxMemoWriter; WriteAlphaCodePage: Word): TDBParadoxFileRows;
var
  RowIndex: SizeInt;
begin
  SetLength(Result, Length(ARows));
  for RowIndex := 0 to High(ARows) do
  begin
    Result[RowIndex].RecordNumber := RowIndex;
    Result[RowIndex].BlockNumber := 0;
    Result[RowIndex].RecordInBlock := RowIndex;
    Result[RowIndex].Data := EncodeDBParadoxRecord(AFields, ARows[RowIndex],
      AMemoWriter, WriteAlphaCodePage);
  end;
end;

function NeedsMemoSidecar(const Fields: TDBParadoxRecordFields;
  const Rows: TDBParadoxTableRows): Boolean;
var
  FieldIndex, RowIndex, InlineLimit: SizeInt;
begin
  for FieldIndex := 0 to High(Fields) do
    if Fields[FieldIndex].TypeCode in [pxfMemo, pxfFormattedMemo,
      pxfBlob, pxfOle, pxfGraphic] then
    begin
      InlineLimit := Fields[FieldIndex].Length - 10;
      for RowIndex := 0 to High(Rows) do
      begin
        if Length(Rows[RowIndex][FieldIndex]) > InlineLimit then
          Exit(True);
        // Only text normalization can grow a value that otherwise fits.
        if (Fields[FieldIndex].TypeCode in [pxfMemo, pxfFormattedMemo]) and
          ((Pos(#10, Rows[RowIndex][FieldIndex]) > 0) or
           (Pos(#13, Rows[RowIndex][FieldIndex]) > 0)) and
          (Length(EncodeDBParadoxMemoText(Rows[RowIndex][FieldIndex])) > InlineLimit) then
          Exit(True);
      end;
    end;
  Result := False;
end;

function DecodeFieldValue(const AMemoData: TBytes;
  const Field: TDBParadoxFileField;
  const RecordData: TBytes; RecordNumber: Integer;
  AlphaCodePage: Word): TDBParadoxValue;
var
  ValueLength: SizeInt;
  Reference: TBytes;
  Index: SizeInt;
  RawValue: LongInt;
  Bits: QWord;
  Mapping: PUnicodeMap;
begin
  Result.FieldType := Field.FieldType;
  Result.IsNull := True;
  Result.IntegerValue := 0;
  Result.DoubleValue := 0;
  Result.StringValue := '';
  Result.BinaryValue := nil;

  if (Field.Offset < 0) or (Field.FieldLength <= 0) or
    (Field.Offset > Length(RecordData) - Field.FieldLength) then
    raise EDBParadoxProviderError.CreateFmt(
      'Field "%s" has an invalid location in record %d.',
      [Field.Name, RecordNumber]);

  case Field.FieldType of
    pxfAlpha:
      begin
        if RecordData[Field.Offset] = 0 then
          Exit;
        ValueLength := 0;
        while (ValueLength < Field.FieldLength) and
          (RecordData[Field.Offset + ValueLength] <> 0) do
        begin
          if (AlphaCodePage = 0) and
            (RecordData[Field.Offset + ValueLength] > 127) then
            RaiseUnsupported(
              'non-ASCII alpha text until code-page behavior is verified');
          Inc(ValueLength);
        end;
        while (ValueLength > 0) and
          (RecordData[Field.Offset + ValueLength - 1] = Ord(' ')) do
          Dec(ValueLength);
        if AlphaCodePage = 0 then
          Result.StringValue := DecodeDBParadoxMemoText(
            Copy(RecordData, Field.Offset, ValueLength))
        else
        begin
          Mapping := GetMap(AlphaCodePage);
          if Mapping = nil then
            RaiseUnsupported('the selected alpha character mapping');
          SetLength(Result.StringValue, ValueLength);
          for Index := 0 to ValueLength - 1 do
            Result.StringValue[Index + 1] :=
              WideChar(GetUnicode(AnsiChar(RecordData[Field.Offset + Index]), Mapping));
        end;
        Result.IsNull := False;
      end;
    $09:
      RaiseUnsupported('unverified logical field decoding');
    $17:
      RaiseUnsupported('unverified BCD field decoding');
    $03:
      begin
        if Field.FieldLength <> 2 then
          raise EDBParadoxProviderError.CreateFmt(
            'Short field "%s" does not have its required two-byte width.', [Field.Name]);
        if (RecordData[Field.Offset] = 0) and
          (RecordData[Field.Offset + 1] = 0) then Exit;
        RawValue := (LongInt(RecordData[Field.Offset] and $7F) shl 8) or
          LongInt(RecordData[Field.Offset + 1]);
        if (RecordData[Field.Offset] and $80) = 0 then
          RawValue := RawValue or LongInt($FFFF8000);
        Result.IntegerValue := SmallInt(RawValue);
        Result.IsNull := False;
      end;
    pxfDate:
      begin
        if Field.FieldLength <> 4 then
          raise EDBParadoxProviderError.CreateFmt(
            'Date field "%s" does not have its required four-byte width.',
            [Field.Name]);
        { Big-endian mit gekipptem Vorzeichenbit (wie die Long-Felder). }
        RawValue := (LongInt(RecordData[Field.Offset]) shl 24) or
          (LongInt(RecordData[Field.Offset + 1]) shl 16) or
          (LongInt(RecordData[Field.Offset + 2]) shl 8) or
          LongInt(RecordData[Field.Offset + 3]);
        if RawValue = 0 then
          Exit;
        RawValue := LongInt(Cardinal(RawValue) xor $80000000);
        { TDateTime als Double speichern. }
        Result.DoubleValue := RawValue - ParadoxDateOffset;
        Result.IsNull := False;
      end;
    pxfLong, pxfAutoIncrement:
      begin
        if Field.FieldLength <> 4 then
          raise EDBParadoxProviderError.CreateFmt(
            'Integer field "%s" does not have its required four-byte width.',
            [Field.Name]);
        if (RecordData[Field.Offset] = 0) and
          (RecordData[Field.Offset + 1] = 0) and
          (RecordData[Field.Offset + 2] = 0) and
          (RecordData[Field.Offset + 3] = 0) then
          Exit;

        RawValue := (LongInt(RecordData[Field.Offset] and $7F) shl 24) or
          (LongInt(RecordData[Field.Offset + 1]) shl 16) or
          (LongInt(RecordData[Field.Offset + 2]) shl 8) or
          LongInt(RecordData[Field.Offset + 3]);
        if (RecordData[Field.Offset] and $80) = 0 then
          RawValue := RawValue or LongInt($80000000);
        Result.IntegerValue := RawValue;
        Result.IsNull := False;
      end;
    pxfMemo, pxfFormattedMemo, pxfBlob, pxfOle, pxfGraphic:
      begin
        Reference := Copy(RecordData, Field.Offset, Field.FieldLength);
        Result.IsNull := IsDBParadoxMemoNull(Reference);
        Result.BinaryValue := ReadDBParadoxMemoValue(AMemoData, Reference,
          Field.FieldType = pxfGraphic);
        if Field.FieldType in [pxfMemo, pxfFormattedMemo] then
          Result.StringValue := DecodeDBParadoxMemoText(Result.BinaryValue);
      end;
    pxfNumber:
      begin
        if Field.FieldLength <> 8 then
          raise EDBParadoxProviderError.CreateFmt(
            'Number field "%s" does not have its required eight-byte width.',
            [Field.Name]);
        { Alle acht Bytes null bedeutet "leer"; sonst IEEE-Double. }
        if (RecordData[Field.Offset] = 0) and
          (RecordData[Field.Offset + 1] = 0) and
          (RecordData[Field.Offset + 2] = 0) and
          (RecordData[Field.Offset + 3] = 0) and
          (RecordData[Field.Offset + 4] = 0) and
          (RecordData[Field.Offset + 5] = 0) and
          (RecordData[Field.Offset + 6] = 0) and
          (RecordData[Field.Offset + 7] = 0) then
          Exit;
        { Paradox speichert das Double big-endian mit gekipptem
          Vorzeichenbit (wie die Long-Felder). }
        Bits := 0;
        for Index := 0 to 7 do
          Bits := (Bits shl 8) or RecordData[Field.Offset + Index];
        Bits := Bits xor QWord($8000000000000000);
        Move(Bits, Result.DoubleValue, SizeOf(Double));
        Result.IsNull := False;
      end;
  else
    RaiseUnsupported(Format('Paradox field type %d in field "%s"',
      [Field.FieldType, Field.Name]));
  end;
end;

function ParameterValue(AParam: TParam; const Field: TDBParadoxField;
  const ParameterName: string; AlphaCodePage: Word): TDBParadoxValue;
var
  Index: SizeInt;
  IntValue: Int64;
begin
  Result.FieldType := Field.FieldType;
  Result.IsNull := AParam.IsNull;
  Result.IntegerValue := 0;
  Result.DoubleValue := 0;
  Result.StringValue := '';
  Result.BinaryValue := nil;
  if Result.IsNull then
    Exit;

  case Field.FieldType of
    pxfMemo, pxfFormattedMemo:
      begin
        if not (AParam.DataType in [ftMemo, ftFmtMemo, ftWideMemo,
          ftWideString, ftFixedWideChar, ftString, ftFixedChar]) then
          raise EDBParadoxProviderError.CreateFmt(
            'Parameter "%s" must be text for memo field "%s".',
            [ParameterName, Field.Name]);
        Result.StringValue := AParam.AsUnicodeString;
      end;
    pxfAlpha:
      begin
        if AlphaCodePage = 0 then
        begin
          if not (AParam.DataType in [ftString, ftFixedChar]) then
            raise EDBParadoxProviderError.CreateFmt(
              'Parameter "%s" must be an ASCII string for field "%s".',
              [ParameterName, Field.Name]);
          Result.StringValue := UnicodeString(AParam.AsString);
          for Index := 1 to Length(Result.StringValue) do
            if Ord(Result.StringValue[Index]) > 127 then
              RaiseUnsupported(
                'non-ASCII parameter text until code-page behavior is verified');
        end
        else
        begin
          if not (AParam.DataType in [ftString, ftFixedChar, ftWideString,
            ftFixedWideChar]) then
            raise EDBParadoxProviderError.CreateFmt(
              'Parameter "%s" must be text for field "%s".',
              [ParameterName, Field.Name]);
          Result.StringValue := AParam.AsUnicodeString;
        end;
      end;
    pxfDate:
      begin
        if not (AParam.DataType in [ftDate, ftDateTime]) then
          raise EDBParadoxProviderError.CreateFmt(
            'Parameter "%s" must be a date for field "%s".',
            [ParameterName, Field.Name]);
        Result.DoubleValue := AParam.AsFloat;
      end;
    pxfLong, pxfAutoIncrement:
      begin
        if not (AParam.DataType in
          [ftSmallint, ftInteger, ftWord, ftAutoInc, ftLargeInt]) then
          raise EDBParadoxProviderError.CreateFmt(
            'Parameter "%s" must be an integer for field "%s".',
            [ParameterName, Field.Name]);
        IntValue := AParam.AsLargeInt;
        if (IntValue < Low(LongInt)) or (IntValue > High(LongInt)) then
          raise EDBParadoxProviderError.CreateFmt(
            'Parameter "%s" is outside the supported Paradox long range.',
            [ParameterName]);
        Result.IntegerValue := IntValue;
      end;
    pxfNumber:
      begin
        if not (AParam.DataType in
          [ftFloat, ftBCD, ftCurrency, ftFMTBcd]) then
          raise EDBParadoxProviderError.CreateFmt(
            'Parameter "%s" must be a number for field "%s".',
            [ParameterName, Field.Name]);
        Result.DoubleValue := AParam.AsFloat;
      end;
    pxfBlob, pxfOle, pxfGraphic:
      begin
        if not (AParam.DataType in [ftBlob, ftGraphic, ftParadoxOle,
          ftTypedBinary, ftBytes, ftVarBytes]) then
          raise EDBParadoxProviderError.CreateFmt(
            'Parameter "%s" must be binary for field "%s".',
            [ParameterName, Field.Name]);
        Result.BinaryValue := AParam.AsBlob;
      end;
  else
    RaiseUnsupported(Format('parameter comparison for field "%s"',
      [Field.Name]));
  end;
end;

function CompareValues(const LeftValue, RightValue: TDBParadoxValue;
  NullsFirst: Boolean): Integer;
var
  ValueLength: SizeInt;
begin
  if LeftValue.IsNull or RightValue.IsNull then
  begin
    if LeftValue.IsNull and RightValue.IsNull then
      Exit(0);
    if LeftValue.IsNull then
      if NullsFirst then
        Exit(-1)
      else
        Exit(1)
    else if NullsFirst then
      Exit(1)
    else
      Exit(-1);
  end;
  if LeftValue.FieldType <> RightValue.FieldType then
    raise EDBParadoxProviderError.Create(
      'Cannot compare values with different Paradox field types.');
  case LeftValue.FieldType of
    pxfAlpha:
      Result := CompareStr(LeftValue.StringValue, RightValue.StringValue);
    pxfMemo, pxfFormattedMemo:
      Result := CompareStr(LeftValue.StringValue, RightValue.StringValue);
    pxfBlob, pxfOle, pxfGraphic:
      begin
        ValueLength := Length(LeftValue.BinaryValue);
        if Length(RightValue.BinaryValue) < ValueLength then
          ValueLength := Length(RightValue.BinaryValue);
        if ValueLength > 0 then
          Result := CompareByte(LeftValue.BinaryValue[0],
            RightValue.BinaryValue[0], ValueLength)
        else
          Result := 0;
        if (Result = 0) and
          (Length(LeftValue.BinaryValue) <> Length(RightValue.BinaryValue)) then
          if Length(LeftValue.BinaryValue) < Length(RightValue.BinaryValue) then
            Result := -1
          else
            Result := 1;
      end;
    pxfLong, pxfAutoIncrement:
      if LeftValue.IntegerValue < RightValue.IntegerValue then
        Result := -1
      else if LeftValue.IntegerValue > RightValue.IntegerValue then
        Result := 1
      else
        Result := 0;
    $03:
      if LeftValue.IntegerValue < RightValue.IntegerValue then
        Result := -1
      else if LeftValue.IntegerValue > RightValue.IntegerValue then
        Result := 1
      else
        Result := 0;
    $09:
      if LeftValue.IntegerValue < RightValue.IntegerValue then Result := -1
      else if LeftValue.IntegerValue > RightValue.IntegerValue then Result := 1
      else Result := 0;
    pxfDate, pxfNumber:
      if LeftValue.DoubleValue < RightValue.DoubleValue then
        Result := -1
      else if LeftValue.DoubleValue > RightValue.DoubleValue then
        Result := 1
      else
        Result := 0;
  else
    RaiseUnsupported('comparison for this Paradox field type');
    Result := 0;
  end;
end;

constructor TDBParadoxConnection.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FOpenDocumentCount := 0;
  FMemoReadCodePage := 1252;
  FCachedTables := TList.Create;
end;

destructor TDBParadoxConnection.Destroy;
begin
  try
    inherited Destroy;
  finally
    ClearTableCache;
    FreeAndNil(FCachedTables);
    FSecondaryComparatorFactory.Free;
  end;
end;

function GetFileWriteTimeStamp(const AFileName: string): Int64;
{$IFDEF MSWINDOWS}
var
  FindData: TWin32FindDataW;
  Handle: THandle;
  WideName: UnicodeString;
begin
  Result := -1;
  if AFileName = '' then
    Exit;
  WideName := UTF8Decode(AFileName);
  Handle := FindFirstFileW(PWideChar(WideName), @FindData);
  if Handle = INVALID_HANDLE_VALUE then
    Exit;
  Windows.FindClose(Handle);
  Result := (Int64(FindData.ftLastWriteTime.dwHighDateTime) shl 32) or
    Int64(FindData.ftLastWriteTime.dwLowDateTime);
end;
{$ELSE}
  {$IFDEF LINUX}
var
  FileStat: Stat;
begin
  Result := -1;
  if AFileName = '' then
    Exit;
  FileStat := Default(Stat);
  if fpStat(PChar(AFileName), FileStat) <> 0 then
    Exit;
  Result := Int64(FileStat.st_mtime) * 1000000000 +
    Int64(FileStat.st_mtime_nsec);
end;
  {$ELSE}
begin
  Result := FileAge(AFileName);
end;
  {$ENDIF}
{$ENDIF}

function TDBParadoxConnection.FindCachedTable(
  const AFileName: string): TDBParadoxCachedTable;
var
  Index: Integer;
  Entry: TDBParadoxCachedTable;
  WriteTime, MemoWriteTime: Int64;
  Size, MemoSize: Int64;
  MemoFileName: string;
  Stream: TFileStream;
begin
  Result := nil;
  if (FCachedTables = nil) or not FReadOnlyAccess then
    Exit;
  for Index := 0 to FCachedTables.Count - 1 do
  begin
    Entry := TDBParadoxCachedTable(FCachedTables[Index]);
    if not SameText(Entry.FileName, AFileName) then
      Continue;
    if not FileExists(AFileName) then
      Exit;
    WriteTime := GetFileWriteTimeStamp(AFileName);
    Size := -1;
    try
      Stream := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
      try
        Size := Stream.Size;
      finally
        Stream.Free;
      end;
    except
      Exit;
    end;
    MemoFileName := ChangeFileExt(AFileName, '.MB');
    MemoWriteTime := -1;
    MemoSize := -1;
    if FileExists(MemoFileName) then
    begin
      MemoWriteTime := GetFileWriteTimeStamp(MemoFileName);
      try
        Stream := TFileStream.Create(MemoFileName, fmOpenRead or fmShareDenyNone);
        try
          MemoSize := Stream.Size;
        finally
          Stream.Free;
        end;
      except
        MemoWriteTime := -1;
        MemoSize := -1;
      end;
    end;
    if (Entry.FileWriteTime = WriteTime) and (Entry.FileSize = Size) and
       (Entry.MemoFileWriteTime = MemoWriteTime) and
       (Entry.MemoFileSize = MemoSize) then
    begin
      Result := Entry;
      Exit;
    end;
    FCachedTables.Remove(Entry);
    Entry.Free;
    Exit;
  end;
end;

procedure TDBParadoxConnection.StoreCachedTable(ATable: TDBParadoxCachedTable);
begin
  if (FCachedTables = nil) or not FReadOnlyAccess then
  begin
    ATable.Free;
    Exit;
  end;
  FCachedTables.Add(ATable);
end;

procedure TDBParadoxConnection.ClearTableCache;
var
  Index: Integer;
begin
  if FCachedTables = nil then
    Exit;
  for Index := 0 to FCachedTables.Count - 1 do
    TDBParadoxCachedTable(FCachedTables[Index]).Free;
  FCachedTables.Clear;
end;

procedure TDBParadoxConnection.SetSecondaryComparatorFactory(
  AFactory: TDBParadoxComparatorFactory);
var
  NewFactory: TDBParadoxComparatorFactory;
begin
  if Connected then
    raise EDBParadoxProviderError.Create(
      'Secondary comparators cannot change while connected.');
  NewFactory := nil;
  if AFactory <> nil then NewFactory := AFactory.Clone;
  FSecondaryComparatorFactory.Free;
  FSecondaryComparatorFactory := NewFactory;
end;

procedure TDBParadoxConnection.SetMemoReadCodePage(AValue: Word);
begin
  if FMemoReadCodePage = AValue then
    Exit;
  if Connected then
    raise EDBParadoxProviderError.Create(
      'DBParadox memo read code page cannot change while connected.');
  if (AValue <> 437) and (AValue <> 850) and (AValue <> 1252) then
    raise EDBParadoxUnsupportedFeature.Create(
      'Unsupported DBParadox memo read code page.');
  FMemoReadCodePage := AValue;
end;

procedure TDBParadoxConnection.SetReadOnlyAccess(AValue: Boolean);
begin
  if FReadOnlyAccess = AValue then
    Exit;
  if Connected then
    raise EDBParadoxProviderError.Create(
      'DBParadox read-only access cannot change while connected.');
  ClearTableCache;
  FReadOnlyAccess := AValue;
end;

procedure TDBParadoxConnection.SetStrictAlphaCodePageWrites(AValue: Boolean);
begin
  if FStrictAlphaCodePageWrites = AValue then Exit;
  if Connected then
    raise EDBParadoxProviderError.Create(
      'DBParadox alpha write mode cannot change while connected.');
  FStrictAlphaCodePageWrites := AValue;
end;

procedure TDBParadoxConnection.DoInternalConnect;
begin
  inherited DoInternalConnect;
  if not DirectoryExists(DatabaseName) then
    DatabaseErrorFmt('Paradox data directory does not exist: "%s".',
      [DatabaseName], Self);
end;

procedure TDBParadoxConnection.DoInternalDisconnect;
begin
  inherited DoInternalDisconnect;
  if FOpenDocumentCount <> 0 then
    raise EDBParadoxProviderError.CreateFmt(
      'Cannot disconnect while %d Paradox table cursor(s) remain open.',
      [FOpenDocumentCount]);
  ClearTableCache;
end;

procedure TDBParadoxConnection.ReleaseTableCache;
begin
  ClearTableCache;
end;

procedure TDBParadoxConnection.ReplaceTableData(const ATableName: string;
  const AColumnNames: array of string;
  const ARows: TDBParadoxTableRows);
var
  TableFileName: string;
  Snapshot: TDBParadoxFamilySnapshot;
  SnapshotFields: TDBParadoxFileFields;
  RecordFields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  ColumnIndexes: array of SizeInt;
  DatabaseTemplate, PrimaryIndexTemplate, MemoFile: TBytes;
  SecondaryIndexes: TDBParadoxSecondaryFamilyIndexes;
  ExpectedMembers: TDBParadoxExpectedFamilyMembers;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  RowIndex, FieldIndex, ColumnIndex: SizeInt;
  AutoIncrementFieldIndex: SizeInt;
  AlphaCodePage, WriteAlphaCodePage: Word;
  Encryption: Cardinal;
begin
  if ReadOnlyAccess then
    raise EDBParadoxProviderError.Create(
      'DBParadox read-only access does not permit data changes.');
  if Assigned(Transaction) and Transaction.Active then
    raise EDBParadoxProviderError.Create(
      'ReplaceTableData requires an inactive SQLDB transaction.');
  if Length(ARows) = 0 then
    raise EDBParadoxUnsupportedFeature.Create(
      'ReplaceTableData cannot publish an empty table.');

  TableFileName := ResolveTableFileName(Self, ATableName);
  Snapshot := TDBParadoxFamilySnapshot.Capture(TableFileName,
    FSecondaryComparatorFactory);
  try
    if not Snapshot.MatchesCurrentFiles then
      raise EDBParadoxProviderError.Create(
        'The table family changed after the DBParadox snapshot.');
    SnapshotFields := Snapshot.CopyFields;
    RecordFields := SnapshotFieldsAsRecordFields(SnapshotFields);
    AlphaCodePage := SortOrderCodePage(Snapshot.SortOrder);
    WriteAlphaCodePage := 0;
    if StrictAlphaCodePageWrites then
    begin
      if (Snapshot.SortOrder <> 'intl850') and
        (Snapshot.SortOrder <> 'intl') and
        (Snapshot.SortOrder <> 'ANSIINTL') and
        (Snapshot.SortOrder <> 'ascii') then
        RaiseUnsupported('unverified table alpha code page');
      WriteAlphaCodePage := AlphaCodePage;
    end;

    SetLength(ColumnIndexes, Length(AColumnNames));
    for ColumnIndex := 0 to High(AColumnNames) do
    begin
      ColumnIndexes[ColumnIndex] := -1;
      for FieldIndex := 0 to High(RecordFields) do
        if SameText(RecordFields[FieldIndex].Name,
          AColumnNames[ColumnIndex]) then
        begin
          ColumnIndexes[ColumnIndex] := FieldIndex;
          Break;
        end;
      if ColumnIndexes[ColumnIndex] < 0 then
        raise EDBParadoxProviderError.CreateFmt(
          'Column "%s" does not exist in table "%s".',
          [AColumnNames[ColumnIndex], TableFileName]);
      for FieldIndex := 0 to ColumnIndex - 1 do
        if ColumnIndexes[FieldIndex] = ColumnIndexes[ColumnIndex] then
          raise EDBParadoxProviderError.CreateFmt(
            'Column "%s" was supplied more than once.',
            [AColumnNames[ColumnIndex]]);
    end;

    AutoIncrementFieldIndex := -1;
    for FieldIndex := 0 to High(RecordFields) do
      if RecordFields[FieldIndex].TypeCode = pxfAutoIncrement then
      begin
        if AutoIncrementFieldIndex >= 0 then
          RaiseUnsupported('tables with multiple autoincrement fields');
        AutoIncrementFieldIndex := FieldIndex;
        if FieldIndex <> Snapshot.PrimaryKeyFieldIndex then
          RaiseUnsupported('tables with a non-primary autoincrement field');
      end;

    SetLength(Rows, Length(ARows));
    for RowIndex := 0 to High(ARows) do
    begin
      if Length(ARows[RowIndex]) <> Length(AColumnNames) then
        raise EDBParadoxProviderError.CreateFmt(
          'Row %d has %d values; expected %d.',
          [RowIndex + 1, Length(ARows[RowIndex]), Length(AColumnNames)]);
      SetLength(Rows[RowIndex], Length(RecordFields));
      for FieldIndex := 0 to High(RecordFields) do
        Rows[RowIndex][FieldIndex] := '';
      for ColumnIndex := 0 to High(ColumnIndexes) do
        Rows[RowIndex][ColumnIndexes[ColumnIndex]] :=
          ARows[RowIndex][ColumnIndex];
      if AutoIncrementFieldIndex >= 0 then
      begin
        if Trim(Rows[RowIndex][AutoIncrementFieldIndex]) <> '' then
          raise EDBParadoxProviderError.CreateFmt(
            'Autoincrement column "%s" must be omitted or empty.',
            [RecordFields[AutoIncrementFieldIndex].Name]);
        Rows[RowIndex][AutoIncrementFieldIndex] :=
          UnicodeString(IntToStr(RowIndex + 1));
      end;
      for FieldIndex := 0 to High(RecordFields) do
      begin
        if RecordFields[FieldIndex].TypeCode = pxfAlpha then
        begin
          if Length(Rows[RowIndex][FieldIndex]) >
            RecordFields[FieldIndex].Length then
            raise EDBParadoxProviderError.CreateFmt(
              'Value for field "%s" exceeds its physical width (%d > %d) in row %d.',
              [RecordFields[FieldIndex].Name,
               Length(Rows[RowIndex][FieldIndex]),
               RecordFields[FieldIndex].Length, RowIndex + 1]);
          if (Length(Rows[RowIndex][FieldIndex]) > 0) and
            (Rows[RowIndex][FieldIndex][Length(Rows[RowIndex][FieldIndex])] =
              ' ') then
            raise EDBParadoxProviderError.CreateFmt(
              'Value for field "%s" ends with spaces and cannot be round-tripped.',
              [RecordFields[FieldIndex].Name]);
        end;
      end;
      if (RecordFields[Snapshot.PrimaryKeyFieldIndex].TypeCode <>
          pxfAutoIncrement) and
        (Rows[RowIndex][Snapshot.PrimaryKeyFieldIndex] = '') then
        raise EDBParadoxProviderError.Create(
          'The primary key cannot be NULL or empty.');
    end;

    DatabaseTemplate := Snapshot.CopyDatabaseTemplate;
    if AutoIncrementFieldIndex >= 0 then
      AdvanceDBParadoxAutoIncrementCounter(DatabaseTemplate,
        Cardinal(Length(Rows)));
    Encryption := ReadDBParadoxEncryption(DatabaseTemplate);
    PrimaryIndexTemplate := Snapshot.CopyPrimaryIndexTemplate;
    SecondaryIndexes := Snapshot.CopySecondaryIndexes;
    MemoFile := Snapshot.CopyMemoFile;
    if not Snapshot.HasMemoFile and NeedsMemoSidecar(RecordFields, Rows) then
      MemoFile := NewDBParadoxMemoImage(Encryption);
    ExpectedMembers := Snapshot.CopyExpectedFamilyMembers;

    if Length(SecondaryIndexes) = 0 then
    begin
      Builder := TDBParadoxPrimaryFamilyStageBuilder.Create(
        DatabaseTemplate, PrimaryIndexTemplate, RecordFields,
        Snapshot.PrimaryKeyFieldIndex, Rows, MemoFile, WriteAlphaCodePage,
        FSecondaryComparatorFactory);
      Validator := TDBParadoxPrimaryFamilyValidator.Create(RecordFields,
        Snapshot.PrimaryKeyFieldIndex, Rows, MemoFile, WriteAlphaCodePage);
    end
    else
    begin
      Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
        DatabaseTemplate, PrimaryIndexTemplate, RecordFields,
        Snapshot.PrimaryKeyFieldIndex, Rows, SecondaryIndexes, MemoFile,
        WriteAlphaCodePage, FSecondaryComparatorFactory);
      Validator := TDBParadoxSecondaryFamilyValidator.Create(
        DatabaseTemplate, PrimaryIndexTemplate, RecordFields,
        Snapshot.PrimaryKeyFieldIndex, Rows, SecondaryIndexes, MemoFile,
        WriteAlphaCodePage, FSecondaryComparatorFactory);
    end;
    try
      PublishFamily(Snapshot.TableFileName, Builder, Validator,
        ExpectedMembers);
    finally
      Validator := nil;
      Builder := nil;
    end;
  finally
    Snapshot.Free;
  end;
end;

procedure TDBParadoxConnection.CursorOpened;
begin
  Inc(FOpenDocumentCount);
end;

procedure TDBParadoxConnection.CursorClosed;
begin
  if FOpenDocumentCount <= 0 then
    raise EDBParadoxProviderError.Create(
      'Internal open-table cursor count is invalid.');
  Dec(FOpenDocumentCount);
end;

function TDBParadoxConnection.AllocateCursorHandle: TSQLCursor;
begin
  Result := TDBParadoxCursor.Create;
  TDBParadoxCursor(Result).FConnection := Self;
end;

procedure TDBParadoxConnection.DeAllocateCursorHandle(
  var Cursor: TSQLCursor);
begin
  if Assigned(Cursor) then
    Cursor.Free;
  Cursor := nil;
end;

function TDBParadoxConnection.AllocateTransactionHandle: TSQLHandle;
begin
  Result := TDBParadoxTransactionHandle.Create;
end;

procedure TDBParadoxConnection.PrepareStatement(Cursor: TSQLCursor;
  ATransaction: TSQLTransaction; SQL: string; AParams: TParams);
var
  ParadoxCursor: TDBParadoxCursor;
  TransactionHandle: TDBParadoxTransactionHandle;
  TableFileName: string;
  SnapshotFields: TDBParadoxFileFields;
  SnapshotRows: TDBParadoxFileRows;
  RecordFields: TDBParadoxRecordFields;
  RecordValues: TDBParadoxTableRows;
  DatabaseTemplate, MemoData: TBytes;
  InitialAutoIncrementValue: Cardinal;
  HadSnapshot: Boolean;
begin
  ParadoxCursor := RequireCursor(Cursor);
  if not ParadoxCursor.FConnection.Connected then
    raise EDBParadoxProviderError.Create(
      'The DBParadox connection is not initialized.');
  case Cursor.FStatementType of
    stSelect:
      begin
        ParadoxCursor.FDMLStatement := False;
        ParadoxCursor.FPlan := ParseDBParadoxSelect(SQL);
        ParadoxCursor.OpenTable(ParadoxCursor.FPlan.TableName);
        ParadoxCursor.ResolvePlanFields;
      end;
    stInsert, stUpdate, stDelete:
      begin
        if ReadOnlyAccess then
          raise EDBParadoxProviderError.Create(
            'DBParadox read-only access does not permit data changes.');
        if not Assigned(ATransaction) or not ATransaction.Active then
          raise EDBParadoxProviderError.Create(
            'DBParadox DML requires an active explicit SQLDB transaction.');
        if not (stoExplicitStart in ATransaction.Options) then
          raise EDBParadoxProviderError.Create(
            'DBParadox DML requires the SQLDB stoExplicitStart option.');
        TransactionHandle := TDBParadoxTransactionHandle(
          ATransaction.Handle);
        CheckTransactionCommitOutcome(TransactionHandle);
        if not TransactionHandle.Active then
          raise EDBParadoxProviderError.Create(
            'The DBParadox transaction handle is not active.');
        ParadoxCursor.FDMLPlan := ParseDBParadoxDML(SQL);
        case ParadoxCursor.FDMLPlan.StatementType of
          dpdInsert:
            if Cursor.FStatementType <> stInsert then
              raise EDBParadoxProviderError.Create(
                'The SQLDB statement type does not match the parsed INSERT.');
          dpdUpdate:
            if Cursor.FStatementType <> stUpdate then
              raise EDBParadoxProviderError.Create(
                'The SQLDB statement type does not match the parsed UPDATE.');
          dpdDelete:
            if Cursor.FStatementType <> stDelete then
              raise EDBParadoxProviderError.Create(
                'The SQLDB statement type does not match the parsed DELETE.');
        end;
        TableFileName := ResolveTableFileName(Self,
          ParadoxCursor.FDMLPlan.TableName);
        HadSnapshot := Assigned(TransactionHandle.Snapshot);
        try
          if not HadSnapshot then
          begin
            TransactionHandle.Snapshot :=
              TDBParadoxFamilySnapshot.Capture(TableFileName,
                FSecondaryComparatorFactory);
            SnapshotFields := TransactionHandle.Snapshot.CopyFields;
            SnapshotRows := TransactionHandle.Snapshot.CopyRows;
            RecordFields := SnapshotFieldsAsRecordFields(SnapshotFields);
            DatabaseTemplate :=
              TransactionHandle.Snapshot.CopyDatabaseTemplate;
            TransactionHandle.Encryption := ReadDBParadoxEncryption(
              DatabaseTemplate);
            TransactionHandle.AlphaCodePage :=
              SortOrderCodePage(TransactionHandle.Snapshot.SortOrder);
            if StrictAlphaCodePageWrites then
            begin
              if (TransactionHandle.Snapshot.SortOrder <> 'intl850') and
                (TransactionHandle.Snapshot.SortOrder <> 'intl') and
                (TransactionHandle.Snapshot.SortOrder <> 'ANSIINTL') and
                (TransactionHandle.Snapshot.SortOrder <> 'ascii') then
                RaiseUnsupported('unverified table alpha code page');
              TransactionHandle.WriteAlphaCodePage :=
                TransactionHandle.AlphaCodePage;
            end;
            TransactionHandle.MemoCodePage := FMemoReadCodePage;
            ParadoxCursor.FAlphaCodePage := TransactionHandle.AlphaCodePage;
            MemoData := DecryptDBParadoxMemo(
              TransactionHandle.Snapshot.CopyMemoFile,
              TransactionHandle.Encryption);
            RecordValues := SnapshotRowsAsValues(MemoData, SnapshotFields,
              SnapshotRows, TransactionHandle.Snapshot.PrimaryKeyFieldIndex,
              TransactionHandle.AlphaCodePage,
              TransactionHandle.MemoCodePage,
              TransactionHandle.WriteAlphaCodePage);
            InitialAutoIncrementValue :=
              ReadDBParadoxAutoIncrementCounter(DatabaseTemplate);
            TransactionHandle.StagedTable := TDBParadoxStagedTable.Create(
              TableFileName, RecordFields,
              TransactionHandle.Snapshot.PrimaryKeyFieldIndex, RecordValues,
              InitialAutoIncrementValue, TransactionHandle.WriteAlphaCodePage,
              FSecondaryComparatorFactory, TransactionHandle.Snapshot.SortOrder);
          end
          else if not SameText(TransactionHandle.Snapshot.TableFileName,
            TableFileName) then
            raise EDBParadoxUnsupportedFeature.Create(
              'A DBParadox write transaction can modify only one table.');
          if not Assigned(TransactionHandle.StagedTable) then
            raise EDBParadoxProviderError.Create(
              'The DBParadox staged table was not initialized.');
          SnapshotFields := TransactionHandle.Snapshot.CopyFields;
          RecordFields := SnapshotFieldsAsRecordFields(SnapshotFields);
          ValidateDBParadoxDMLPlan(ParadoxCursor.FDMLPlan, RecordFields,
            TransactionHandle.Snapshot.PrimaryKeyFieldIndex, AParams, True,
            TransactionHandle.WriteAlphaCodePage);
        except
          if not HadSnapshot then
            TransactionHandle.ClearStagedState;
          raise;
        end;
        ParadoxCursor.FDMLStatement := True;
        ParadoxCursor.FAffectedRows := 0;
        Cursor.FSelectable := False;
      end;
  else
    raise EDBParadoxUnsupportedFeature.CreateFmt(
      'SQL statement type %d is not supported by DBParadox.',
      [Ord(Cursor.FStatementType)]);
  end;
  Cursor.FPrepared := True;
end;

procedure TDBParadoxConnection.UnPrepareStatement(Cursor: TSQLCursor);
begin
  with RequireCursor(Cursor) do
  begin
    CloseTable;
    FDMLStatement := False;
    FAffectedRows := 0;
  end;
  Cursor.FPrepared := False;
end;

procedure TDBParadoxConnection.Execute(Cursor: TSQLCursor;
  ATransaction: TSQLTransaction; AParams: TParams);
var
  ParadoxCursor: TDBParadoxCursor;
  TransactionHandle: TDBParadoxTransactionHandle;
  RecordFields: TDBParadoxRecordFields;
  StagedRows: TDBParadoxTableRows;
  ExistingValues: TDBParadoxRecordValues;
  SnapshotFields: TDBParadoxFileFields;
  SnapshotFieldIndex: SizeInt;
  Parameter: TParam;
  PreparedDML: TDBParadoxPreparedDML;
  MemoWriter: TDBParadoxMemoWriter;
  MemoData: TBytes;
  MemoBytes: TBytes;
begin
  ParadoxCursor := RequireCursor(Cursor);
  if not Cursor.FPrepared then
    raise EDBParadoxProviderError.Create(
      'Cannot execute an unprepared DBParadox statement.');
  if ParadoxCursor.FDMLStatement then
  begin
    if not Assigned(ATransaction) or not ATransaction.Active then
      raise EDBParadoxProviderError.Create(
        'DBParadox DML requires an active SQLDB transaction.');
    TransactionHandle := TDBParadoxTransactionHandle(
      ATransaction.Handle);
    if not Assigned(TransactionHandle.StagedTable) or
      not Assigned(TransactionHandle.Snapshot) then
      raise EDBParadoxProviderError.Create(
        'The DBParadox staged table was not initialized.');
    if not TransactionHandle.Snapshot.MatchesCurrentFiles then
      raise EDBParadoxProviderError.Create(
        'The table family changed after the DBParadox transaction snapshot.');
    SnapshotFields := TransactionHandle.Snapshot.CopyFields;
    RecordFields := SnapshotFieldsAsRecordFields(SnapshotFields);
    StagedRows := TransactionHandle.StagedTable.Rows;
    ExistingValues := nil;
    if ParadoxCursor.FDMLPlan.StatementType = dpdUpdate then
    begin
      Parameter := AParams.FindParam(ParadoxCursor.FDMLPlan.WhereParameter);
      ExistingValues := ExistingRowValues(SnapshotFields,
        TransactionHandle.Snapshot.PrimaryKeyFieldIndex, StagedRows,
        Parameter, TransactionHandle.WriteAlphaCodePage);
    end;
    PreparedDML := PrepareDBParadoxDML(ParadoxCursor.FDMLPlan,
      RecordFields, TransactionHandle.Snapshot.PrimaryKeyFieldIndex,
      AParams, ExistingValues, True, TransactionHandle.WriteAlphaCodePage);
    if TransactionHandle.MemoCodePage <> 1252 then
      for SnapshotFieldIndex := 0 to High(RecordFields) do
        if (RecordFields[SnapshotFieldIndex].TypeCode in
          [pxfMemo, pxfFormattedMemo]) and
          (PreparedDML.Values[SnapshotFieldIndex] <> '') then
        begin
          MemoBytes := EncodeDBParadoxMemoText(
            PreparedDML.Values[SnapshotFieldIndex]);
          if DecodeDBParadoxMemoText(MemoBytes) <>
            DecodeDBParadoxMemoTextCodePage(MemoBytes,
              TransactionHandle.MemoCodePage) then
            RaiseUnsupported('memo writes incompatible with the configured read code page');
        end;
    if ParadoxCursor.FDMLPlan.StatementType = dpdInsert then
      for SnapshotFieldIndex := 0 to High(RecordFields) do
        if (RecordFields[SnapshotFieldIndex].TypeCode = pxfAutoIncrement) and
          (PreparedDML.Values[SnapshotFieldIndex] = '0') then
          PreparedDML.Values[SnapshotFieldIndex] := '';
    if ParadoxCursor.FDMLPlan.StatementType <> dpdDelete then
    begin
      // Validate the row before changing transaction state. No live files are written.
      if Length(MemoData) = 0 then
        MemoData := NewDBParadoxMemoImage(TransactionHandle.Encryption);
      MemoWriter := TDBParadoxMemoWriter.Create(MemoData,
        TransactionHandle.Encryption);
      try
        EncodeDBParadoxRecord(RecordFields, PreparedDML.Values, MemoWriter,
          TransactionHandle.WriteAlphaCodePage);
      finally
        MemoWriter.Free;
      end;
    end;
    case ParadoxCursor.FDMLPlan.StatementType of
      dpdInsert:
        ParadoxCursor.FAffectedRows :=
          TransactionHandle.StagedTable.Insert(PreparedDML.Values);
      dpdUpdate:
        ParadoxCursor.FAffectedRows :=
          TransactionHandle.StagedTable.UpdateByPrimaryKey(
            PreparedDML.PrimaryKey, PreparedDML.Values);
      dpdDelete:
        ParadoxCursor.FAffectedRows :=
          TransactionHandle.StagedTable.DeleteByPrimaryKey(
            PreparedDML.PrimaryKey);
    end;
    if ParadoxCursor.FAffectedRows > 0 then
      TransactionHandle.HasMutations := True;
    TransactionHandle.RowsAffected := ParadoxCursor.FAffectedRows;
  end
  else
  begin
    if Assigned(ATransaction) and ATransaction.Active then
    begin
      TransactionHandle := TDBParadoxTransactionHandle(
        ATransaction.Handle);
      CheckTransactionCommitOutcome(TransactionHandle);
      if Assigned(TransactionHandle.StagedTable) and
        Assigned(TransactionHandle.Snapshot) and
        SameText(TransactionHandle.Snapshot.TableFileName,
          ResolveTableFileName(Self, ParadoxCursor.FPlan.TableName)) then
      begin
        if not TransactionHandle.Snapshot.MatchesCurrentFiles then
          raise EDBParadoxProviderError.Create(
            'The table family changed after the DBParadox transaction snapshot.');
        SnapshotFields := TransactionHandle.Snapshot.CopyFields;
        ParadoxCursor.FFields := SnapshotFields;
        RecordFields := SnapshotFieldsAsRecordFields(SnapshotFields);
        StagedRows := TransactionHandle.StagedTable.Rows;
        MemoData := TransactionHandle.Snapshot.CopyMemoFile;
        if Length(MemoData) = 0 then
          MemoData := NewDBParadoxMemoImage(TransactionHandle.Encryption);
        MemoWriter := TDBParadoxMemoWriter.Create(MemoData,
          TransactionHandle.Encryption);
        try
          ParadoxCursor.FTableRows := SnapshotRowsAsFileRows(RecordFields,
            StagedRows, MemoWriter, TransactionHandle.WriteAlphaCodePage);
          ParadoxCursor.FMemoData := DecryptDBParadoxMemo(
            MemoWriter.CopyMemoFile, TransactionHandle.Encryption);
        finally
          MemoWriter.Free;
        end;
        ParadoxCursor.FRecordSize := TransactionHandle.Snapshot.RecordSize;
        ParadoxCursor.FRecordCount := Length(ParadoxCursor.FTableRows);
      end;
    end;
    ParadoxCursor.BuildResultRows(AParams);
    ParadoxCursor.FCurrentRecord := -1;
    ParadoxCursor.FCurrentRowIndex := -1;
  end;
end;

function TDBParadoxConnection.Fetch(Cursor: TSQLCursor): Boolean;
var
  ParadoxCursor: TDBParadoxCursor;
begin
  ParadoxCursor := RequireCursor(Cursor);
  while ParadoxCursor.FNextRecord < Length(ParadoxCursor.FRows) do
  begin
    ParadoxCursor.FCurrentRowIndex := ParadoxCursor.FNextRecord;
    ParadoxCursor.FCurrentRecord :=
      ParadoxCursor.FRows[ParadoxCursor.FCurrentRowIndex].RecordNumber;
    Inc(ParadoxCursor.FNextRecord);
    Exit(True);
  end;
  ParadoxCursor.FCurrentRecord := -1;
  ParadoxCursor.FCurrentRowIndex := -1;
  Result := False;
end;

procedure TDBParadoxConnection.AddFieldDefs(Cursor: TSQLCursor;
  FieldDefs: TFieldDefs);
var
  ParadoxCursor: TDBParadoxCursor;
  Index: Integer;
  FieldType: TFieldType;
  Size: Integer;
  FieldCodePage: TSystemCodePage;
begin
  ParadoxCursor := RequireCursor(Cursor);
  for Index := 0 to High(ParadoxCursor.FResultFields) do
  begin
    case ParadoxCursor.FFields[ParadoxCursor.FResultFields[Index]].FieldType of
      pxfAlpha:
        FieldType := ftString;
      pxfMemo, pxfFormattedMemo:
        FieldType := ftMemo;
      pxfBlob, pxfOle:
        FieldType := ftBlob;
      pxfGraphic:
        FieldType := ftGraphic;
      pxfDate:
        FieldType := ftDate;
      $03:
        FieldType := ftSmallint;
      $09:
        RaiseUnsupported('unverified logical field decoding');
      $17:
        RaiseUnsupported('unverified BCD field decoding');
      pxfLong:
        FieldType := ftInteger;
      pxfAutoIncrement:
        FieldType := ftAutoInc;
      pxfNumber:
        FieldType := ftFloat;
    else
      RaiseUnsupported(Format('Paradox field type %d in field "%s"',
        [ParadoxCursor.FFields[ParadoxCursor.FResultFields[Index]].FieldType,
         ParadoxCursor.FFields[ParadoxCursor.FResultFields[Index]].Name]));
    end;
    { ftString nutzt die physische Breite; bei Datum/Fliesskomma/Integer
      bestimmt SQLDB die Groesse selbst (Breite 0). }
    if FieldType = ftString then
      Size := ParadoxCursor.FFields[ParadoxCursor.FResultFields[Index]].FieldLength
    else
      Size := 0;
    if (FieldType = ftString) and (ParadoxCursor.FAlphaCodePage <> 0) then
      FieldCodePage := CP_UTF8
    else if FieldType = ftMemo then
    begin
      if ReadOnlyAccess then
        FieldCodePage := FMemoReadCodePage
      else
        FieldCodePage := 1252;
    end
    else
      FieldCodePage := 0;
    FieldDefs.Add(
      ParadoxCursor.FFields[ParadoxCursor.FResultFields[Index]].Name,
      FieldType, Size, 0, False, ReadOnlyAccess, Index + 1, FieldCodePage);
  end;
end;

function TDBParadoxConnection.LoadField(Cursor: TSQLCursor;
  FieldDef: TFieldDef; Buffer: Pointer; out CreateBlob: Boolean): Boolean;
var
  ParadoxCursor: TDBParadoxCursor;
  FieldIndex: Integer;
  Field: TDBParadoxField;
  Value: TDBParadoxValue;
  ValueLength: SizeInt;
  EncodedValue: UTF8String;
begin
  ParadoxCursor := RequireCursor(Cursor);
  CreateBlob := False;
  if (ParadoxCursor.FCurrentRecord < 0) or
    (ParadoxCursor.FCurrentRowIndex < 0) then
    raise EDBParadoxProviderError.Create(
      'No current Paradox record is available.');
  FieldIndex := FieldDef.FieldNo - 1;
  if (FieldIndex < 0) or
    (FieldIndex >= Length(ParadoxCursor.FResultFields)) then
    raise EDBParadoxProviderError.CreateFmt(
      'SQLDB field number %d is outside the Paradox row.',
      [FieldDef.FieldNo]);
  Field := ParadoxCursor.FFields[
    ParadoxCursor.FResultFields[FieldIndex]];
  Value := ParadoxCursor.FRows[
    ParadoxCursor.FCurrentRowIndex].Values[
      ParadoxCursor.FResultFields[FieldIndex]];
  if Value.IsNull then
    Exit(False);
  if Field.FieldType in [pxfMemo, pxfFormattedMemo, pxfBlob, pxfOle,
    pxfGraphic] then
  begin
    Result := True;
    CreateBlob := True;
    Exit;
  end;
  case Field.FieldType of
    pxfAlpha:
      begin
        if ParadoxCursor.FAlphaCodePage <> 0 then
        begin
          EncodedValue := UTF8Encode(Value.StringValue);
          ValueLength := Length(EncodedValue);
          if ValueLength > FieldDef.Size * 4 then
            raise EDBParadoxProviderError.Create('Alpha field encoding exceeds its buffer.');
          if ValueLength > 0 then
            Move(EncodedValue[1], Buffer^, ValueLength);
        end
        else
        begin
          ValueLength := Length(Value.StringValue);
          if ValueLength > FieldDef.Size then
            ValueLength := FieldDef.Size;
          for FieldIndex := 1 to ValueLength do
            PAnsiChar(Buffer)[FieldIndex - 1] := AnsiChar(Value.StringValue[FieldIndex]);
        end;
        PAnsiChar(Buffer)[ValueLength] := #0;
        Result := True;
      end;
    $03:
      begin
        PSmallInt(Buffer)^ := SmallInt(Value.IntegerValue);
        Result := True;
      end;
    $09:
      begin
        PWordBool(Buffer)^ := Value.IntegerValue <> 0;
        Result := True;
      end;
    pxfLong, pxfAutoIncrement:
      begin
        PLongInt(Buffer)^ := Value.IntegerValue;
        Result := True;
      end;
    $17:
      begin
        FillChar(Buffer^, FieldDef.Size, 0);
        ValueLength := Length(Value.StringValue);
        if ValueLength > FieldDef.Size then ValueLength := FieldDef.Size;
        if ValueLength > 0 then Move(Value.StringValue[1], Buffer^, ValueLength);
        Result := True;
      end;
    pxfDate, pxfNumber:
      begin
        PDouble(Buffer)^ := Value.DoubleValue;
        Result := True;
      end;
  else
    RaiseUnsupported(Format('Paradox field type %d in field "%s"',
      [Field.FieldType, Field.Name]));
  end;
end;

procedure TDBParadoxConnection.LoadBlobIntoBuffer(FieldDef: TFieldDef;
  ABlobBuf: PBufBlobField; Cursor: TSQLCursor;
  ATransaction: TSQLTransaction);
var
  ParadoxCursor: TDBParadoxCursor;
  FieldIndex, RowIndex, BlobLength: SizeInt;
  Value: TDBParadoxValue;
  BufferBytes: TBytes;
begin
  ParadoxCursor := RequireCursor(Cursor);
  if (ParadoxCursor.FCurrentRowIndex < 0) or
    (ParadoxCursor.FCurrentRowIndex >= Length(ParadoxCursor.FRows)) then
    raise EDBParadoxProviderError.Create(
      'No current Paradox record is available for blob loading.');
  FieldIndex := FieldDef.FieldNo - 1;
  if (FieldIndex < 0) or (FieldIndex >= Length(ParadoxCursor.FResultFields)) then
    raise EDBParadoxProviderError.CreateFmt(
      'SQLDB field number %d is outside the Paradox result.',
      [FieldDef.FieldNo]);
  RowIndex := ParadoxCursor.FResultFields[FieldIndex];
  Value := ParadoxCursor.FRows[ParadoxCursor.FCurrentRowIndex].Values[RowIndex];
  BufferBytes := Value.BinaryValue;
  BlobLength := Length(BufferBytes);
  ReAllocMem(ABlobBuf^.BlobBuffer^.Buffer, BlobLength);
  if BlobLength > 0 then
    Move(BufferBytes[0], ABlobBuf^.BlobBuffer^.Buffer^, BlobLength);
  ABlobBuf^.BlobBuffer^.Size := BlobLength;
end;

procedure TDBParadoxConnection.FreeFldBuffers(Cursor: TSQLCursor);
begin
  RequireCursor(Cursor);
end;

function TDBParadoxConnection.GetTransactionHandle(
  AHandle: TSQLHandle): Pointer;
begin
  Result := Pointer(RequireTransaction(AHandle));
end;

function TDBParadoxConnection.RowsAffected(
  Cursor: TSQLCursor): TRowsCount;
begin
  if RequireCursor(Cursor).FDMLStatement then
    Exit(RequireCursor(Cursor).FAffectedRows);
  Result := inherited RowsAffected(Cursor);
end;

function TDBParadoxConnection.Commit(AHandle: TSQLHandle): Boolean;
var
  TransactionHandle: TDBParadoxTransactionHandle;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  DatabaseTemplate, PrimaryIndexTemplate, MemoFile: TBytes;
  SecondaryIndexes: TDBParadoxSecondaryFamilyIndexes;
  ExpectedMembers: TDBParadoxExpectedFamilyMembers;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
begin
  TransactionHandle := RequireTransaction(AHandle);
  if not TransactionHandle.Active then
    raise EDBParadoxProviderError.Create(
      'Cannot commit an inactive DBParadox SQLDB transaction.');
  if TransactionHandle.CommitOutcome = dcoPublishedCleanupPending then
  begin
    if not Assigned(TransactionHandle.Snapshot) then
      raise EDBParadoxProviderError.Create(
        'The published DBParadox transaction lost its recovery path.');
    TDBParadoxFamilyJournal.Recover(
      TransactionHandle.Snapshot.TableFileName);
    TransactionHandle.ClearStagedState;
    TransactionHandle.Active := False;
    Exit(True);
  end;
  if TransactionHandle.CommitOutcome = dcoUncertain then
    CheckTransactionCommitOutcome(TransactionHandle);
  if TransactionHandle.HasMutations then
  begin
    if not Assigned(TransactionHandle.Snapshot) or
      not Assigned(TransactionHandle.StagedTable) then
      raise EDBParadoxProviderError.Create(
        'The DBParadox transaction lost its snapshot or staged table.');
    if not TransactionHandle.Snapshot.MatchesCurrentFiles then
      raise EDBParadoxProviderError.Create(
        'The table family changed after the DBParadox transaction snapshot.');

    Fields := SnapshotFieldsAsRecordFields(
      TransactionHandle.Snapshot.CopyFields);
    Rows := TransactionHandle.StagedTable.Rows;
    DatabaseTemplate := TransactionHandle.Snapshot.CopyDatabaseTemplate;
    if Fields[TransactionHandle.Snapshot.PrimaryKeyFieldIndex].TypeCode =
      pxfAutoIncrement then
      AdvanceDBParadoxAutoIncrementCounter(DatabaseTemplate,
        TransactionHandle.StagedTable.LastAutoIncrementValue);
    PrimaryIndexTemplate :=
      TransactionHandle.Snapshot.CopyPrimaryIndexTemplate;
    SecondaryIndexes :=
      TransactionHandle.Snapshot.CopySecondaryIndexes;
    MemoFile := TransactionHandle.Snapshot.CopyMemoFile;
    if not TransactionHandle.Snapshot.HasMemoFile and NeedsMemoSidecar(Fields, Rows) then
      MemoFile := NewDBParadoxMemoImage(TransactionHandle.Encryption);
    ExpectedMembers :=
      TransactionHandle.Snapshot.CopyExpectedFamilyMembers;

    if Length(SecondaryIndexes) = 0 then
    begin
      Builder := TDBParadoxPrimaryFamilyStageBuilder.Create(
        DatabaseTemplate, PrimaryIndexTemplate, Fields,
        TransactionHandle.Snapshot.PrimaryKeyFieldIndex, Rows, MemoFile,
        TransactionHandle.WriteAlphaCodePage, FSecondaryComparatorFactory);
      Validator := TDBParadoxPrimaryFamilyValidator.Create(Fields,
        TransactionHandle.Snapshot.PrimaryKeyFieldIndex, Rows, MemoFile,
        TransactionHandle.WriteAlphaCodePage);
    end
    else
    begin
      Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
        DatabaseTemplate, PrimaryIndexTemplate, Fields,
        TransactionHandle.Snapshot.PrimaryKeyFieldIndex, Rows,
        SecondaryIndexes, MemoFile, TransactionHandle.WriteAlphaCodePage,
        FSecondaryComparatorFactory);
      Validator := TDBParadoxSecondaryFamilyValidator.Create(
        DatabaseTemplate, PrimaryIndexTemplate, Fields,
        TransactionHandle.Snapshot.PrimaryKeyFieldIndex, Rows,
        SecondaryIndexes, MemoFile, TransactionHandle.WriteAlphaCodePage,
        FSecondaryComparatorFactory);
    end;
    try
      try
        PublishFamily(
          TransactionHandle.Snapshot.TableFileName, Builder, Validator,
          ExpectedMembers);
      except
        on E: EDBParadoxPublishedCleanupError do
        begin
          TransactionHandle.CommitOutcome := dcoPublishedCleanupPending;
          raise;
        end;
        on E: EDBParadoxUncertainPublicationError do
        begin
          TransactionHandle.CommitOutcome := dcoUncertain;
          raise;
        end;
      end;
    finally
      Validator := nil;
      Builder := nil;
    end;
  end;
  TransactionHandle.ClearStagedState;
  TransactionHandle.Active := False;
  Result := True;
end;

function TDBParadoxConnection.RollBack(AHandle: TSQLHandle): Boolean;
var
  TransactionHandle: TDBParadoxTransactionHandle;
begin
  TransactionHandle := RequireTransaction(AHandle);
  if not TransactionHandle.Active then
    raise EDBParadoxProviderError.Create(
      'Cannot roll back an inactive DBParadox SQLDB transaction.');
  if TransactionHandle.CommitOutcome = dcoUncertain then
  begin
    if not Assigned(TransactionHandle.Snapshot) then
      raise EDBParadoxProviderError.Create(
        'The uncertain DBParadox transaction lost its recovery path.');
    TDBParadoxFamilyJournal.Recover(
      TransactionHandle.Snapshot.TableFileName);
    if not TransactionHandle.Snapshot.MatchesCurrentFiles then
      raise EDBParadoxProviderError.Create(
        'Journal recovery did not restore the transaction snapshot; the uncertain transaction remains active.');
    TransactionHandle.ClearStagedState;
    TransactionHandle.Active := False;
    Exit(True);
  end;
  CheckTransactionCommitOutcome(TransactionHandle);
  TransactionHandle.ClearStagedState;
  TransactionHandle.Active := False;
  Result := True;
end;

procedure TDBParadoxConnection.PublishFamily(const ATableFileName: string;
  const ABuilder: IDBParadoxFamilyStageBuilder;
  const AValidator: IDBParadoxFamilyValidator;
  const AExpectedMembers: TDBParadoxExpectedFamilyMembers);
begin
  TDBParadoxFamilyPublisher.Publish(ATableFileName, ABuilder, AValidator,
    AExpectedMembers);
end;

function TDBParadoxConnection.StartDBTransaction(AHandle: TSQLHandle;
  AParams: string): Boolean;
var
  TransactionHandle: TDBParadoxTransactionHandle;
begin
  TransactionHandle := RequireTransaction(AHandle);
  if TransactionHandle.Active then
    raise EDBParadoxProviderError.Create(
      'The DBParadox SQLDB transaction is already active.');
  TransactionHandle.ClearStagedState;
  TransactionHandle.Active := True;
  Result := True;
end;

procedure TDBParadoxConnection.CommitRetaining(AHandle: TSQLHandle);
var
  TransactionHandle: TDBParadoxTransactionHandle;
begin
  TransactionHandle := RequireTransaction(AHandle);
  if not TransactionHandle.Active then
    raise EDBParadoxProviderError.Create(
      'Cannot commit-retaining an inactive DBParadox transaction.');
  raise EDBParadoxUnsupportedFeature.Create(
    'Commit-retaining is not supported by DBParadox.');
end;

procedure TDBParadoxConnection.RollBackRetaining(AHandle: TSQLHandle);
var
  TransactionHandle: TDBParadoxTransactionHandle;
begin
  TransactionHandle := RequireTransaction(AHandle);
  if not TransactionHandle.Active then
    raise EDBParadoxProviderError.Create(
      'Cannot rollback-retaining an inactive DBParadox transaction.');
  raise EDBParadoxUnsupportedFeature.Create(
    'Rollback-retaining is not supported by DBParadox.');
end;

function TDBParadoxCursor.FindFieldIndex(const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FFields) do
    if SameText(FFields[Index].Name, AName) then
      Exit(Index);
  Result := -1;
end;

procedure TDBParadoxCursor.ResolvePlanFields;
var
  Index: Integer;
  FieldIndex: Integer;
  OtherIndex: Integer;
begin
  SetLength(FResultFields, 0);
  SetLength(FRequiredFields, Length(FFields));
  if FPlan.SelectAll then
  begin
    SetLength(FResultFields, Length(FFields));
    for Index := 0 to High(FFields) do
    begin
      FResultFields[Index] := Index;
      FRequiredFields[Index] := True;
    end;
  end
  else
  begin
    SetLength(FResultFields, Length(FPlan.Fields));
    for Index := 0 to High(FPlan.Fields) do
    begin
      FieldIndex := FindFieldIndex(FPlan.Fields[Index]);
      if FieldIndex < 0 then
        raise EDBParadoxProviderError.CreateFmt(
          'Selected field "%s" does not exist in the Paradox table.',
          [FPlan.Fields[Index]]);
      for OtherIndex := 0 to Index - 1 do
        if FResultFields[OtherIndex] = FieldIndex then
          raise EDBParadoxUnsupportedFeature.CreateFmt(
            'Selecting field "%s" more than once is not supported.',
            [FPlan.Fields[Index]]);
      FResultFields[Index] := FieldIndex;
      FRequiredFields[FieldIndex] := True;
    end;
  end;

  for Index := 0 to High(FPlan.Predicates) do
  begin
    FieldIndex := FindFieldIndex(FPlan.Predicates[Index].FieldName);
    if FieldIndex < 0 then
      raise EDBParadoxProviderError.CreateFmt(
        'Predicate field "%s" does not exist in the Paradox table.',
        [FPlan.Predicates[Index].FieldName]);
    FRequiredFields[FieldIndex] := True;
  end;
  for Index := 0 to High(FPlan.OrderBy) do
  begin
    FieldIndex := FindFieldIndex(FPlan.OrderBy[Index].FieldName);
    if FieldIndex < 0 then
      raise EDBParadoxProviderError.CreateFmt(
        'ORDER BY field "%s" does not exist in the Paradox table.',
        [FPlan.OrderBy[Index].FieldName]);
    FRequiredFields[FieldIndex] := True;
  end;
end;

procedure TDBParadoxCursor.BuildResultRows(AParams: TParams);
var
  RowNumber: Integer;
  FieldIndex: Integer;
  PredicateIndex: Integer;
  ParamIndex: Integer;
  Parameter: TParam;
  PredicateValues: array of TDBParadoxValue;
  PredicateFieldIndexes: array of Integer;
  Values: TDBParadoxValueArray;
  Matches: Boolean;
  Comparison: Integer;
  ParamIsUsed: Boolean;
  ResultIndex: Integer;

  function RequiresTextComparison(AFieldIndex: Integer): Boolean;
  var
    I: Integer;
  begin
    for I := 0 to High(FPlan.Predicates) do
      if SameText(FPlan.Predicates[I].FieldName, FFields[AFieldIndex].Name) then
        Exit(True);
    for I := 0 to High(FPlan.OrderBy) do
      if SameText(FPlan.OrderBy[I].FieldName, FFields[AFieldIndex].Name) then
        Exit(True);
    Result := False;
  end;

  function HasNonASCII(const AValue: UnicodeString): Boolean;
  var
    I: Integer;
  begin
    for I := 1 to Length(AValue) do
      if Ord(AValue[I]) > 127 then Exit(True);
    Result := False;
  end;

begin
  SetLength(FRows, 0);
  FDMLStatement := False;
  FAffectedRows := 0;
  if FConnection.ReadOnlyAccess and (FConnection.MemoReadCodePage <> 1252) then
    for FieldIndex := 0 to High(FFields) do
      if FRequiredFields[FieldIndex] and
        (FFields[FieldIndex].FieldType in [pxfMemo, pxfFormattedMemo]) and
        RequiresTextComparison(FieldIndex) then
        RaiseUnsupported('memo comparison with a non-default read code page');
  PredicateValues := nil;
  SetLength(PredicateValues, Length(FPlan.Predicates));
  PredicateFieldIndexes := nil;
  SetLength(PredicateFieldIndexes, Length(FPlan.Predicates));
  for PredicateIndex := 0 to High(FPlan.Predicates) do
  begin
    if not Assigned(AParams) then
      raise EDBParadoxProviderError.CreateFmt(
        'Parameter "%s" was not supplied.',
        [FPlan.Predicates[PredicateIndex].ParameterName]);
    Parameter := AParams.FindParam(
      FPlan.Predicates[PredicateIndex].ParameterName);
    if not Assigned(Parameter) then
      raise EDBParadoxProviderError.CreateFmt(
        'Parameter "%s" was not supplied.',
        [FPlan.Predicates[PredicateIndex].ParameterName]);
    FieldIndex := FindFieldIndex(
      FPlan.Predicates[PredicateIndex].FieldName);
    PredicateFieldIndexes[PredicateIndex] := FieldIndex;
    PredicateValues[PredicateIndex] := ParameterValue(Parameter,
      FFields[FieldIndex], FPlan.Predicates[PredicateIndex].ParameterName);
  end;

  if Assigned(AParams) then
    for ParamIndex := 0 to AParams.Count - 1 do
    begin
      ParamIsUsed := False;
      for PredicateIndex := 0 to High(FPlan.Predicates) do
        if SameText(AParams[ParamIndex].Name,
          FPlan.Predicates[PredicateIndex].ParameterName) then
          ParamIsUsed := True;
      if not ParamIsUsed then
        raise EDBParadoxProviderError.CreateFmt(
          'Parameter "%s" is not used by the supported SELECT.',
          [AParams[ParamIndex].Name]);
    end;

  Values := nil;
  SetLength(Values, Length(FFields));
  for FieldIndex := 0 to High(FFields) do
    if not FRequiredFields[FieldIndex] then
    begin
      Values[FieldIndex].FieldType := FFields[FieldIndex].FieldType;
      Values[FieldIndex].IsNull := True;
      Values[FieldIndex].IntegerValue := 0;
      Values[FieldIndex].DoubleValue := 0;
      Values[FieldIndex].StringValue := '';
      Values[FieldIndex].BinaryValue := nil;
    end;

  for RowNumber := 0 to Length(FTableRows) - 1 do
  begin
    { Zuerst nur die Praedikatfelder dekodieren; Projektions- und
      Sortierfelder werden erst fuer passende Zeilen ausgewertet. }
    for PredicateIndex := 0 to High(PredicateFieldIndexes) do
    begin
      FieldIndex := PredicateFieldIndexes[PredicateIndex];
      Values[FieldIndex] := DecodeFieldValue(FMemoData,
        FFields[FieldIndex], FTableRows[RowNumber].Data,
        FTableRows[RowNumber].RecordNumber, FAlphaCodePage);
      if (FFields[FieldIndex].FieldType = pxfAlpha) and
        HasNonASCII(Values[FieldIndex].StringValue) and
        RequiresTextComparison(FieldIndex) then
        RaiseUnsupported('non-ASCII alpha comparison or ordering');
    end;

    Matches := True;
    for PredicateIndex := 0 to High(FPlan.Predicates) do
    begin
      FieldIndex := PredicateFieldIndexes[PredicateIndex];
      if Values[FieldIndex].IsNull or
        PredicateValues[PredicateIndex].IsNull then
      begin
        Matches := False;
        Break;
      end;
      Comparison := CompareValues(Values[FieldIndex],
        PredicateValues[PredicateIndex], True);
      case FPlan.Predicates[PredicateIndex].Comparison of
        dpcEqual:
          Matches := Comparison = 0;
        dpcNotEqual:
          Matches := Comparison <> 0;
        dpcLess:
          Matches := Comparison < 0;
        dpcLessOrEqual:
          Matches := Comparison <= 0;
        dpcGreater:
          Matches := Comparison > 0;
        dpcGreaterOrEqual:
          Matches := Comparison >= 0;
      end;
      if not Matches then
        Break;
    end;

    if Matches then
    begin
      for FieldIndex := 0 to High(FFields) do
        if FRequiredFields[FieldIndex] then
        begin
          Values[FieldIndex] := DecodeFieldValue(FMemoData,
            FFields[FieldIndex], FTableRows[RowNumber].Data,
            FTableRows[RowNumber].RecordNumber, FAlphaCodePage);
          if (FFields[FieldIndex].FieldType = pxfAlpha) and
            HasNonASCII(Values[FieldIndex].StringValue) and
            RequiresTextComparison(FieldIndex) then
            RaiseUnsupported('non-ASCII alpha comparison or ordering');
        end;
      ResultIndex := Length(FRows);
      SetLength(FRows, ResultIndex + 1);
      FRows[ResultIndex].RecordNumber := RowNumber;
      FRows[ResultIndex].Values := Copy(Values, 0, Length(Values));
    end;
  end;
  SortRows;
  FNextRecord := 0;
  FCurrentRowIndex := -1;
end;

function TDBParadoxCursor.CompareRows(const LeftRow,
  RightRow: TDBParadoxResultRow): Integer;
var
  OrderIndex: Integer;
  FieldIndex: Integer;
begin
  for OrderIndex := 0 to High(FPlan.OrderBy) do
  begin
    FieldIndex := FindFieldIndex(FPlan.OrderBy[OrderIndex].FieldName);
    Result := CompareValues(LeftRow.Values[FieldIndex],
      RightRow.Values[FieldIndex], True);
    if FPlan.OrderBy[OrderIndex].Descending then
      Result := -Result;
    if Result <> 0 then
      Exit;
  end;
  if LeftRow.RecordNumber < RightRow.RecordNumber then
    Result := -1
  else if LeftRow.RecordNumber > RightRow.RecordNumber then
    Result := 1
  else
    Result := 0;
end;

procedure TDBParadoxCursor.SortRows;
begin
  if (Length(FRows) > 1) and (Length(FPlan.OrderBy) > 0) then
    QuickSortRows(0, High(FRows));
end;

procedure TDBParadoxCursor.QuickSortRows(LeftIndex, RightIndex: Integer);
var
  I: Integer;
  J: Integer;
  Pivot: TDBParadoxResultRow;
  SwapRow: TDBParadoxResultRow;
begin
  I := LeftIndex;
  J := RightIndex;
  Pivot := FRows[(LeftIndex + RightIndex) div 2];
  repeat
    while CompareRows(FRows[I], Pivot) < 0 do
      Inc(I);
    while CompareRows(FRows[J], Pivot) > 0 do
      Dec(J);
    if I <= J then
    begin
      SwapRow := FRows[I];
      FRows[I] := FRows[J];
      FRows[J] := SwapRow;
      Inc(I);
      Dec(J);
    end;
  until I > J;
  if LeftIndex < J then
    QuickSortRows(LeftIndex, J);
  if I < RightIndex then
    QuickSortRows(I, RightIndex);
end;

procedure TDBParadoxCursor.OpenTable(const ATableName: string);
var
  TableFileName: string;
  TableExtension: string;
  FamilyLock: TDBParadoxFamilyLock;
  JournalPath: string;
  Field: TDBParadoxFileField;
  SortOrder: string;
  PrimaryKeyFieldCount: Integer;
  Cached: TDBParadoxCachedTable;
  MemoFileName: string;
  MemoStream: TFileStream;
  MemoWriteTime: Int64;
  MemoSize: Int64;
begin
  if Length(FFields) <> 0 then
    raise EDBParadoxProviderError.Create(
      'A Paradox table is already open on this SQLDB cursor.');
  TableFileName := ATableName;
  TableExtension := ExtractFileExt(TableFileName);
  if TableExtension = '' then
    TableFileName := TableFileName + '.DB'
  else if not SameText(TableExtension, '.DB') then
    raise EDBParadoxUnsupportedFeature.CreateFmt(
      'Only .DB Paradox table names are supported, not "%s".',
      [TableExtension]);
  if ExtractFileName(TableFileName) <> TableFileName then
    raise EDBParadoxUnsupportedFeature.Create(
      'Table paths are not allowed in SELECT statements.');
  TableFileName := ExpandFileName(
    IncludeTrailingPathDelimiter(FConnection.DatabaseName) + TableFileName);
  if not FileExists(TableFileName) then
    raise EDBParadoxProviderError.CreateFmt(
      'Paradox table does not exist: "%s".', [TableFileName]);

  FamilyLock := nil;
  try
    FamilyLock := TDBParadoxFamilyLock.Create(TableFileName,
      FConnection.ReadOnlyAccess);
    try
      JournalPath := TableFileName + '.dbparadox-journal';
      if FConnection.ReadOnlyAccess then
      begin
        if FileExists(JournalPath) or DirectoryExists(JournalPath) then
          raise EDBParadoxProviderError.CreateFmt(
            'The Paradox table has a pending recovery journal: "%s".',
            [JournalPath]);
      end
      else
        TDBParadoxFamilyJournal.RecoverWhileLocked(TableFileName);

      Cached := nil;
      if FConnection.ReadOnlyAccess then
        Cached := FConnection.FindCachedTable(TableFileName);
      if Cached <> nil then
      begin
        FFields := Cached.Fields;
        FTableRows := Cached.Rows;
        FRecordSize := Cached.RecordSize;
        FAlphaCodePage := Cached.AlphaCodePage;
        FMemoData := Cached.MemoData;
      end
      else
      begin
        ReadDBParadoxTable(TableFileName, FFields, FTableRows, FRecordSize,
          PrimaryKeyFieldCount, SortOrder);
        FAlphaCodePage := 0;
        case SortOrder of
          'ascii': FAlphaCodePage := 437;
          'intl': FAlphaCodePage := 437;
          'intl850': FAlphaCodePage := 850;
          'ANSIINTL': FAlphaCodePage := 1252;
        end;
        FMemoData := nil;
        for Field in FFields do
          if Field.FieldType in [pxfMemo, pxfFormattedMemo, pxfBlob, pxfOle,
            pxfGraphic] then
          begin
            FMemoData := LoadDBParadoxMemo(ChangeFileExt(TableFileName, '.MB'),
              ReadDBParadoxEncryption(TableFileName));
            Break;
          end;
        if FConnection.ReadOnlyAccess then
        begin
          Cached := TDBParadoxCachedTable.Create;
          try
            Cached.FileName := TableFileName;
            Cached.FileWriteTime := GetFileWriteTimeStamp(TableFileName);
            Cached.FileSize := -1;
            try
              MemoStream := TFileStream.Create(TableFileName,
                fmOpenRead or fmShareDenyNone);
              try
                Cached.FileSize := MemoStream.Size;
              finally
                MemoStream.Free;
              end;
            except
              Cached.FileSize := -1;
            end;
            MemoFileName := ChangeFileExt(TableFileName, '.MB');
            MemoWriteTime := -1;
            MemoSize := -1;
            if FileExists(MemoFileName) then
            begin
              MemoWriteTime := GetFileWriteTimeStamp(MemoFileName);
              try
                MemoStream := TFileStream.Create(MemoFileName,
                  fmOpenRead or fmShareDenyNone);
                try
                  MemoSize := MemoStream.Size;
                finally
                  MemoStream.Free;
                end;
              except
                MemoWriteTime := -1;
                MemoSize := -1;
              end;
            end;
            Cached.MemoFileWriteTime := MemoWriteTime;
            Cached.MemoFileSize := MemoSize;
            Cached.Fields := FFields;
            Cached.Rows := FTableRows;
            Cached.RecordSize := FRecordSize;
            Cached.PrimaryKeyFieldCount := PrimaryKeyFieldCount;
            Cached.SortOrder := SortOrder;
            Cached.AlphaCodePage := FAlphaCodePage;
            Cached.MemoData := FMemoData;
            FConnection.StoreCachedTable(Cached);
            Cached := nil;
          finally
            Cached.Free;
          end;
        end;
      end;

      if FConnection.ReadOnlyAccess then
      begin
        if FileExists(JournalPath) or DirectoryExists(JournalPath) then
          raise EDBParadoxProviderError.CreateFmt(
            'A recovery journal appeared while reading "%s".',
            [TableFileName]);
        if not FamilyLock.Locked and
          (FileExists(FamilyLock.LockPath) or
           DirectoryExists(FamilyLock.LockPath)) then
          raise EDBParadoxProviderError.CreateFmt(
            'The table lock appeared while reading "%s"; retry the read.',
            [TableFileName]);
      end;
      FRecordCount := Length(FTableRows);
      FConnection.CursorOpened;
      FCursorRegistered := True;
      FNextRecord := 0;
      FCurrentRecord := -1;
      FCurrentRowIndex := -1;
    except
      CloseTable;
      raise;
    end;
  finally
    FamilyLock.Free;
  end;
end;

procedure TDBParadoxCursor.CloseTable;
begin
  if FCursorRegistered then
  begin
    FConnection.CursorClosed;
    FCursorRegistered := False;
  end;
  SetLength(FFields, 0);
  SetLength(FTableRows, 0);
  FMemoData := nil;
  SetLength(FResultFields, 0);
  SetLength(FRequiredFields, 0);
  SetLength(FRows, 0);
  FRecordSize := 0;
  FRecordCount := 0;
  FNextRecord := 0;
  FCurrentRecord := -1;
  FCurrentRowIndex := -1;
end;

destructor TDBParadoxCursor.Destroy;
begin
  CloseTable;
  inherited Destroy;
end;

initialization
end.
