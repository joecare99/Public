unit tst_DBParadoxTableFileBuilder;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SysUtils, DBParadoxRecordEncoder, DBParadoxTableFileBuilder,
  fpcunit, testregistry;

type
  TTestDBParadoxTableFileBuilder = class(TTestCase)
  private
    function EmptyDatabaseTemplate(RecordSize, FieldCount,
      PrimaryKeyFieldCount: Word; const FirstFieldName: string;
      FirstFieldType: Byte): TBytes;
    function EmptyPrimaryIndexTemplate(KeyFieldType: Byte;
      KeyFieldLength: Byte): TBytes;
    function MakeFields: TDBParadoxRecordFields;
  published
    procedure BuildsSortedSingleBlockDatabaseAndPrimaryIndex;
    procedure BuildsExplicitCodePageWithNumericPrimaryKey;
    procedure BuildsAlphaPrimaryKeyWithRegisteredComparator;
    procedure RejectsAlphaPrimaryKeyWithoutComparator;
    procedure BuildsLinkedMultipleDataBlocks;
    procedure AllocatesMissingAutoIncrementValues;
    procedure WritesEncryptedDatabaseAndPrimaryIndexBlocks;
    procedure RejectsDuplicateKeysAndInvalidTemplates;
  end;

implementation

uses
  Classes, DBParadoxBlockCipher, DBParadoxFileReader,
  DBParadoxPrimaryKeyDiscovery, DBParadoxComparator,
  DBParadoxIntl850Comparator;

function TTestDBParadoxTableFileBuilder.EmptyDatabaseTemplate(
  RecordSize, FieldCount, PrimaryKeyFieldCount: Word;
  const FirstFieldName: string; FirstFieldType: Byte): TBytes;
var
  TableNameOffset, FieldNamesOffset: SizeInt;
begin
  Result := nil;
  SetLength(Result, $800);
  Result[0] := Byte(RecordSize);
  Result[1] := Byte(RecordSize shr 8);
  Result[2] := 0;
  Result[3] := 8;
  Result[4] := 0;
  Result[5] := 2;
  Result[$21] := Byte(FieldCount);
  Result[$22] := Byte(FieldCount shr 8);
  Result[$23] := Byte(PrimaryKeyFieldCount);
  Result[$24] := Byte(PrimaryKeyFieldCount shr 8);
  Result[$39] := $0C;
  TableNameOffset := $78 + FieldCount * 2 + 4 + FieldCount * 4;
  Move('Synthetic'#0, Result[TableNameOffset], Length('Synthetic') + 1);
  FieldNamesOffset := TableNameOffset + 261;
  if FieldCount = 2 then
  begin
    Result[$78] := FirstFieldType;
    Result[$79] := 4;
    Result[$7A] := $01;
    Result[$7B] := 4;
    Move(FirstFieldName[1], Result[FieldNamesOffset],
      Length(FirstFieldName));
    Result[FieldNamesOffset + Length(FirstFieldName)] := 0;
    Move('Label'#0, Result[FieldNamesOffset + Length(FirstFieldName) + 1],
      Length('Label') + 1);
  end;
end;

function TTestDBParadoxTableFileBuilder.EmptyPrimaryIndexTemplate(
  KeyFieldType, KeyFieldLength: Byte): TBytes;
var
  RecordSize: Word;
begin
  Result := nil;
  SetLength(Result, $800);
  RecordSize := KeyFieldLength + 6;
  Result[0] := Byte(RecordSize);
  Result[1] := Byte(RecordSize shr 8);
  Result[2] := 0;
  Result[3] := 8;
  Result[4] := 1;
  Result[5] := 2;
  Result[$21] := 1;
  Result[$58] := KeyFieldType;
  Result[$59] := KeyFieldLength;
end;

function TTestDBParadoxTableFileBuilder.MakeFields:
  TDBParadoxRecordFields;
begin
  Result := nil;
  SetLength(Result, 2);
  Result[0].Name := 'ID';
  Result[0].TypeCode := $04;
  Result[0].Length := 4;
  Result[1].Name := 'Label';
  Result[1].TypeCode := $01;
  Result[1].Length := 4;
end;

procedure TTestDBParadoxTableFileBuilder.
  BuildsExplicitCodePageWithNumericPrimaryKey;
var
  DatabaseTemplate, PrimaryIndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Built: TDBParadoxBuiltFiles;
begin
  Fields := MakeFields;
  DatabaseTemplate := EmptyDatabaseTemplate(8, 2, 1, 'ID', $04);
  PrimaryIndexTemplate := EmptyPrimaryIndexTemplate($04, 4);
  Rows := [['2', UnicodeString('Müll')], ['1', UnicodeString('Ä')]];
  Built := BuildDBParadoxTableFiles(DatabaseTemplate, PrimaryIndexTemplate,
    Fields, 0, Rows, nil, 850);
  CheckEquals($8E, Built.DatabaseFile[$800 + 6 + 4]);
  CheckEquals(0, Built.DatabaseFile[$800 + 6 + 5]);
  CheckEquals(Ord('M'), Built.DatabaseFile[$800 + 14 + 4]);
  CheckEquals($81, Built.DatabaseFile[$800 + 14 + 5]);

  Rows[1][1] := WideChar($20AC);
  try
    BuildDBParadoxTableFiles(DatabaseTemplate, PrimaryIndexTemplate,
      Fields, 0, Rows, nil, 850);
    Fail('Unrepresentable characters must not be substituted.');
  except
    on E: EDBParadoxRecordEncodingError do ;
  end;
  Fields[0].TypeCode := $01;
  DatabaseTemplate := EmptyDatabaseTemplate(8, 2, 1, 'ID', $01);
  PrimaryIndexTemplate := EmptyPrimaryIndexTemplate($01, 4);
  Rows[1][1] := 'OK';
  try
    BuildDBParadoxTableFiles(DatabaseTemplate, PrimaryIndexTemplate,
      Fields, 0, Rows, nil, 850);
    Fail('Unverified alpha primary-key ordering must be rejected.');
  except
    on E: EDBParadoxUnsupportedTableFeature do ;
  end;
end;

procedure TTestDBParadoxTableFileBuilder.BuildsAlphaPrimaryKeyWithRegisteredComparator;
const
  SortOrder = 'intl850';
var
  DatabaseTemplate, PrimaryIndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Built: TDBParadoxBuiltFiles;
  Factory: TDBParadoxComparatorFactory;
  SortOffset: SizeInt;
  ExpectedKeys: array[0..3] of TBytes;
  KeyOffset: SizeInt;
  I: Integer;
begin
  Fields := MakeFields;
  Fields[0].TypeCode := $01;
  Fields[0].Length := 8;
  Fields[1].TypeCode := $01;
  Fields[1].Length := 255;
  DatabaseTemplate := EmptyDatabaseTemplate(263, 2, 1, 'ID', $01);
  DatabaseTemplate[5] := 1;
  DatabaseTemplate[$79] := 8;
  DatabaseTemplate[$7B] := 255;
  PrimaryIndexTemplate := EmptyPrimaryIndexTemplate($01, 8);
  SortOffset := $78 + 2 * 6 + 4 + 261 + Length('ID') + 1 +
    Length('Label') + 1 + 2 * SizeOf(Word);
  FillChar(DatabaseTemplate[SortOffset], Length(SortOrder) + 1, 0);
  Move(SortOrder[1], DatabaseTemplate[SortOffset], Length(SortOrder));
  Rows := [['Kulmbach', 'd'], ['Koln', 'c'],
    [UnicodeString('K') + WideChar($00F6) + 'ln', 'b'], ['Koblenz', 'a']];
  Factory := TDBParadoxComparatorFactory.Create;
  try
    Factory.RegisterComparatorForSortOrder('intl850',
      TDBParadoxIntl850Comparator.Create);
    Built := BuildDBParadoxTableFiles(DatabaseTemplate, PrimaryIndexTemplate,
      Fields, 0, Rows, nil, 850, Factory);
    CheckEquals(SortOrder, ReadDBParadoxTableSortOrder(DatabaseTemplate));
    ExpectedKeys[0] := EncodeDBParadoxRecord([Fields[0]], ['Koblenz'], nil, 850);
    ExpectedKeys[1] := EncodeDBParadoxRecord([Fields[0]],
      [UnicodeString('K') + WideChar($00F6) + 'ln'], nil, 850);
    ExpectedKeys[2] := EncodeDBParadoxRecord([Fields[0]], ['Koln'], nil, 850);
    ExpectedKeys[3] := EncodeDBParadoxRecord([Fields[0]], ['Kulmbach'], nil, 850);
    KeyOffset := $800 + 6;
    for I := 0 to 1 do
      CheckEquals(0, CompareByte(ExpectedKeys[I][0],
        Built.DatabaseFile[KeyOffset + I * 263], 8),
        'Database rows must be ordered by the registered comparator.');
    KeyOffset := $800 + 1024 + 6;
    for I := 2 to 3 do
      CheckEquals(0, CompareByte(ExpectedKeys[I][0],
        Built.DatabaseFile[KeyOffset + (I - 2) * 263], 8),
        'Database rows must be ordered by the registered comparator.');
    CheckEquals(0, CompareByte(ExpectedKeys[0][0],
      Built.PrimaryIndexFile[$800 + 6], 8));
    CheckEquals(0, CompareByte(ExpectedKeys[2][0],
      Built.PrimaryIndexFile[$800 + 6 + 14], 8),
      'The primary-index block entries must follow the comparator order.');
  finally
    Factory.Free;
  end;
end;

procedure TTestDBParadoxTableFileBuilder.RejectsAlphaPrimaryKeyWithoutComparator;
var
  DatabaseTemplate, PrimaryIndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Factory: TDBParadoxComparatorFactory;
  SortOffset: SizeInt;
  Rejected: Boolean;
begin
  Fields := MakeFields;
  Fields[0].TypeCode := $01;
  DatabaseTemplate := EmptyDatabaseTemplate(8, 2, 1, 'ID', $01);
  PrimaryIndexTemplate := EmptyPrimaryIndexTemplate($01, 4);
  Rows := [['A', 'a']];
  try
    BuildDBParadoxTableFiles(DatabaseTemplate, PrimaryIndexTemplate, Fields,
      0, Rows, nil, 850);
    Fail('An alpha primary key with an explicit code page needs a comparator.');
  except
    on E: EDBParadoxUnsupportedTableFeature do ;
  end;
  Factory := TDBParadoxComparatorFactory.Create;
  try
    Rejected := False;
    try
      BuildDBParadoxTableFiles(DatabaseTemplate, PrimaryIndexTemplate, Fields,
        0, Rows, nil, 850, Factory);
    except
      on E: EDBParadoxUnsupportedTableFeature do Rejected := True;
    end;
    CheckTrue(Rejected, 'A missing sort order must not fall back to byte order.');
    SortOffset := $78 + 2 * 6 + 4 + 261 + Length('ID') + 1 +
      Length('Label') + 1 + 2 * SizeOf(Word);
    Move('unknown'#0, DatabaseTemplate[SortOffset], 8);
    Rejected := False;
    try
      BuildDBParadoxTableFiles(DatabaseTemplate, PrimaryIndexTemplate, Fields,
        0, Rows, nil, 850, Factory);
    except
      on E: EDBParadoxComparatorNotFound do Rejected := True;
    end;
    CheckTrue(Rejected, 'An unregistered sort order must fail closed.');
  finally
    Factory.Free;
  end;
end;

procedure TTestDBParadoxTableFileBuilder.
  BuildsSortedSingleBlockDatabaseAndPrimaryIndex;
var
  DatabaseTemplate, PrimaryIndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Built: TDBParadoxBuiltFiles;
  BlockOffset: SizeInt;
const
  FirstDatabaseRecord: array[0..7] of Byte =
    ($80, $00, $00, $01, Ord('A'), 0, 0, 0);
  SecondDatabaseRecord: array[0..7] of Byte =
    ($80, $00, $00, $02, Ord('B'), 0, 0, 0);
  FirstIndexRecord: array[0..9] of Byte =
    ($80, $00, $00, $01, $80, $01, $80, $02, $80, $00);
begin
  Fields := MakeFields;
  DatabaseTemplate := EmptyDatabaseTemplate(8, 2, 1, 'ID', $04);
  PrimaryIndexTemplate := EmptyPrimaryIndexTemplate($04, 4);
  Rows := nil;
  SetLength(Rows, 2);
  Rows[0] := ['2', 'B'];
  Rows[1] := ['1', 'A'];

  Built := BuildDBParadoxTableFiles(
    DatabaseTemplate, PrimaryIndexTemplate, Fields, 0, Rows);

  CheckEquals($1000, Length(Built.DatabaseFile));
  CheckEquals(2, Built.DatabaseFile[6]);
  CheckEquals(1, Built.DatabaseFile[$0C]);
  BlockOffset := $800;
  CheckEquals(0, Built.DatabaseFile[BlockOffset]);
  CheckEquals(0, Built.DatabaseFile[BlockOffset + 1]);
  CheckEquals(8, Built.DatabaseFile[BlockOffset + 4]);
  CheckEquals(0, CompareByte(
    Built.DatabaseFile[BlockOffset + 6],
    FirstDatabaseRecord[0],
    SizeOf(FirstDatabaseRecord)));
  CheckEquals(0, CompareByte(
    Built.DatabaseFile[BlockOffset + 14],
    SecondDatabaseRecord[0],
    SizeOf(SecondDatabaseRecord)));

  CheckEquals($1000, Length(Built.PrimaryIndexFile));
  CheckEquals(1, Built.PrimaryIndexFile[6]);
  CheckEquals(1, Built.PrimaryIndexFile[$1E]);
  CheckEquals(1, Built.PrimaryIndexFile[$20]);
  CheckEquals(0, CompareByte(
    Built.PrimaryIndexFile[$800 + 6],
    FirstIndexRecord[0],
    SizeOf(FirstIndexRecord)));
end;

procedure TTestDBParadoxTableFileBuilder.BuildsLinkedMultipleDataBlocks;
var
  DatabaseTemplate, PrimaryIndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Built: TDBParadoxBuiltFiles;
  RowIndex: Integer;
  Value: Integer;
begin
  Fields := MakeFields;
  DatabaseTemplate := EmptyDatabaseTemplate(8, 2, 1, 'ID', $04);
  PrimaryIndexTemplate := EmptyPrimaryIndexTemplate($04, 4);
  Rows := nil;
  SetLength(Rows, 255);
  for RowIndex := 0 to High(Rows) do
  begin
    Value := High(Rows) - RowIndex + 1;
    Rows[RowIndex] := [UnicodeString(IntToStr(Value)), 'X'];
  end;

  Built := BuildDBParadoxTableFiles(
    DatabaseTemplate, PrimaryIndexTemplate, Fields, 0, Rows);

  CheckEquals($1800, Length(Built.DatabaseFile));
  CheckEquals(2, Built.DatabaseFile[$0C]);
  CheckEquals(2, Built.DatabaseFile[$10]);
  CheckEquals(2, Built.DatabaseFile[$800]);
  CheckEquals(0, Built.DatabaseFile[$801]);
  CheckEquals(0, Built.DatabaseFile[$802]);
  CheckEquals(0, Built.DatabaseFile[$803]);
  CheckEquals((254 - 1) * 8, Built.DatabaseFile[$804] +
    (Built.DatabaseFile[$805] shl 8));
  CheckEquals(0, Built.DatabaseFile[$1000]);
  CheckEquals(0, Built.DatabaseFile[$1001]);
  CheckEquals(1, Built.DatabaseFile[$1002]);
  CheckEquals(0, Built.DatabaseFile[$1003]);
  CheckEquals(0, Built.DatabaseFile[$1004]);
  CheckEquals(0, Built.DatabaseFile[$1005]);
end;

procedure TTestDBParadoxTableFileBuilder.AllocatesMissingAutoIncrementValues;
var
  DatabaseTemplate, PrimaryIndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Built: TDBParadoxBuiltFiles;
begin
  Fields := MakeFields;
  Fields[0].Name := 'Auto';
  Fields[0].TypeCode := $16;
  DatabaseTemplate := EmptyDatabaseTemplate(8, 2, 1, 'Auto', $16);
  DatabaseTemplate[$49] := 10;
  PrimaryIndexTemplate := EmptyPrimaryIndexTemplate($16, 4);
  Rows := nil;
  SetLength(Rows, 2);
  Rows[0] := ['', 'A'];
  Rows[1] := ['11', 'B'];

  Built := BuildDBParadoxTableFiles(
    DatabaseTemplate, PrimaryIndexTemplate, Fields, 0, Rows);

  CheckEquals(12, Built.DatabaseFile[$49]);
  CheckEquals(12, ReadDBParadoxAutoIncrementCounter(Built.DatabaseFile));
  CheckEquals($80, Built.DatabaseFile[$800 + 6]);
  CheckEquals(11, Built.DatabaseFile[$800 + 9]);
  CheckEquals(12, Built.DatabaseFile[$800 + 17]);
end;

procedure TTestDBParadoxTableFileBuilder.
  WritesEncryptedDatabaseAndPrimaryIndexBlocks;
const
  EncryptionKey: Cardinal = $37A75081;
var
  DatabaseTemplate, PrimaryIndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Built: TDBParadoxBuiltFiles;
  Block: TBytes;
  FileFields: TDBParadoxFileFields;
  FileRows: TDBParadoxFileRows;
  RecordSize, PrimaryKeyFieldCount, KeyFieldIndex: Integer;
  BlockOffset, IndexBlockOffset: SizeInt;
  DatabaseFileName, IndexFileName: string;
  Stream: TFileStream;
  procedure WriteFixture(const FileName: string; const Data: TBytes);
  begin
    Stream := TFileStream.Create(FileName, fmCreate);
    try
      Stream.WriteBuffer(Data[0], Length(Data));
    finally
      Stream.Free;
    end;
  end;
begin
  Fields := MakeFields;
  DatabaseTemplate := EmptyDatabaseTemplate(8, 2, 1, 'ID', $04);
  PrimaryIndexTemplate := EmptyPrimaryIndexTemplate($04, 4);
  DatabaseTemplate[$25] := 0;
  DatabaseTemplate[$26] := $FF;
  DatabaseTemplate[$27] := 0;
  DatabaseTemplate[$28] := $FF;
  DatabaseTemplate[$5C] := Byte(EncryptionKey and $FF);
  DatabaseTemplate[$5D] := Byte((EncryptionKey shr 8) and $FF);
  DatabaseTemplate[$5E] := Byte((EncryptionKey shr 16) and $FF);
  DatabaseTemplate[$5F] := Byte((EncryptionKey shr 24) and $FF);
  PrimaryIndexTemplate[$25] := 0;
  PrimaryIndexTemplate[$26] := $FF;
  PrimaryIndexTemplate[$27] := 0;
  PrimaryIndexTemplate[$28] := $FF;
  PrimaryIndexTemplate[$5C] := Byte(EncryptionKey and $FF);
  PrimaryIndexTemplate[$5D] := Byte((EncryptionKey shr 8) and $FF);
  PrimaryIndexTemplate[$5E] := Byte((EncryptionKey shr 16) and $FF);
  PrimaryIndexTemplate[$5F] := Byte((EncryptionKey shr 24) and $FF);
  Rows := nil;
  SetLength(Rows, 2);
  Rows[0] := ['2', 'B'];
  Rows[1] := ['1', 'A'];

  Built := BuildDBParadoxTableFiles(
    DatabaseTemplate, PrimaryIndexTemplate, Fields, 0, Rows);

  BlockOffset := $800;
  SetLength(Block, $800);
  Move(Built.DatabaseFile[BlockOffset], Block[0], Length(Block));
  TBlockCipher.DecryptDatabaseBlock(Block, EncryptionKey, 1);
  CheckEquals(8, Block[4] + (Block[5] shl 8));
  CheckEquals($80, Block[6]);
  CheckEquals(1, Block[9]);
  CheckEquals(Ord('A'), Block[10]);

  IndexBlockOffset := $800;
  Move(Built.PrimaryIndexFile[IndexBlockOffset], Block[0], Length(Block));
  TBlockCipher.DecryptDatabaseBlock(Block, EncryptionKey, 1);
  CheckEquals(0, Block[4] + (Block[5] shl 8));
  CheckEquals($80, Block[6]);

  DatabaseFileName := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'DBParadoxEncryptedBuild-' + IntToStr(GetTickCount64) + '.DB';
  IndexFileName := ChangeFileExt(DatabaseFileName, '.PX');
  WriteFixture(DatabaseFileName, Built.DatabaseFile);
  WriteFixture(IndexFileName, Built.PrimaryIndexFile);
  try
    ReadDBParadoxTable(DatabaseFileName, FileFields, FileRows, RecordSize,
      PrimaryKeyFieldCount);
    CheckEquals(2, Length(FileRows));
    CheckEquals(1, FileRows[0].Data[3]);
    CheckEquals(Ord('A'), FileRows[0].Data[4]);
    CheckEquals(2, FileRows[1].Data[3]);
    CheckEquals(Ord('B'), FileRows[1].Data[4]);
    KeyFieldIndex := DiscoverDBParadoxPrimaryKeyFieldIndex(FileFields,
      FileRows, PrimaryKeyFieldCount, IndexFileName);
    CheckEquals(0, KeyFieldIndex);
  finally
    DeleteFile(DatabaseFileName);
    DeleteFile(IndexFileName);
  end;
end;

procedure TTestDBParadoxTableFileBuilder.
  RejectsDuplicateKeysAndInvalidTemplates;
var
  DatabaseTemplate, PrimaryIndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
begin
  Fields := MakeFields;
  DatabaseTemplate := EmptyDatabaseTemplate(8, 2, 1, 'ID', $04);
  PrimaryIndexTemplate := EmptyPrimaryIndexTemplate($04, 4);
  Rows := nil;
  SetLength(Rows, 2);
  Rows[0] := ['1', 'A'];
  Rows[1] := ['1', 'B'];
  try
    BuildDBParadoxTableFiles(
      DatabaseTemplate, PrimaryIndexTemplate, Fields, 0, Rows);
    Fail('Expected duplicate primary-key values to be rejected.');
  except
    on E: EDBParadoxTableBuildError do ;
  end;

  DatabaseTemplate[6] := 1;
  Rows := nil;
  SetLength(Rows, 1);
  Rows[0] := ['1', 'A'];
  try
    BuildDBParadoxTableFiles(
      DatabaseTemplate, PrimaryIndexTemplate, Fields, 0, Rows);
    Fail('Expected a nonempty database template to be rejected.');
  except
    on E: EDBParadoxTableBuildError do ;
  end;

  DatabaseTemplate := EmptyDatabaseTemplate(8, 2, 1, 'ID', $04);
  Rows[0] := ['1'];
  try
    BuildDBParadoxTableFiles(
      DatabaseTemplate, PrimaryIndexTemplate, Fields, 0, Rows);
    Fail('Expected a mismatched row value count to be rejected.');
  except
    on E: EDBParadoxRecordEncodingError do ;
  end;
end;

initialization
  RegisterTest(TTestDBParadoxTableFileBuilder);

end.
