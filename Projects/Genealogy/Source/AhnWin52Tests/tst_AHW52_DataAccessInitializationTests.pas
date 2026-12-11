unit tst_AHW52_DataAccessInitializationTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry, Forms;

type
  TTestAHW52DataAccessInitialization = class(TTestCase)
  private
    procedure VerifyDataModuleReadsAlphaCodePage(const SortOrder: string;
      AlphaByte: Byte; ExpectedCharacter: WideChar);
  published
    procedure DataModuleStreamsAndConnectsNativeReadOnlyDatasets;
    procedure MissingRequiredTableDoesNotPartiallyConnect;
    procedure TenantSwitchReadsOnlyTheSelectedDirectory;
    procedure ReinitializationKeepsTableIdentityAcrossTransitions;
    procedure FailedCloseCanLeavePartiallyUnboundTables;
    procedure SameConnectionCanChangeDataDirectory;
    procedure TenantPathSupportsSpacesUnicodeAndUnrelatedWorkingDirectory;
    procedure DataModuleReadsEncryptedTableWithoutCreatingSidecars;
    procedure DataModuleReadsIntl850Text;
    procedure DataModuleReadsIntlText;
    procedure DataModuleReadsAnsiIntlText;
    procedure DataModuleReadsPersistentAutoIncrementField;
    procedure DataModuleReadsAsciiLocTextUsingSortOrder;
    procedure DataModuleReadsCP850MemoAndPreservesBlobBytes;
    procedure DataModuleReadsProtectedMemoFromSidecarWithoutMutation;
    procedure ReadOnlyMarriageWriteDoesNotTouchTransactions;
    {$IFDEF UNIX}
    procedure ReadOnlyTenantDirectoryCanBeReadWithoutSidecars;
    procedure AmbiguousTableCaseDoesNotReplaceCurrentTenant;
    {$ENDIF}
  end;

implementation

uses
  {$IFDEF UNIX}
  BaseUnix,
  {$ENDIF}
  Classes, SysUtils, DB, SQLDB, cmp_SQLTable, DBParadoxConnection,
  DBParadoxBlockCipher, DBParadoxMemo, GenealogyDataModule,
  GenealogyDataModuleAccess, Unit18ExportWorkflow,
  Unit18GlobalDataSetExportSource, Unit18DataSetExportSource;

type
  TFailingDataSetClose = class
    Calls: Integer;
    procedure BeforeClose(DataSet: TDataSet);
  end;

procedure TFailingDataSetClose.BeforeClose(DataSet: TDataSet);
begin
  Inc(Calls);
  raise Exception.Create('Synthetic close failure');
end;

{$IFDEF UNIX}
procedure SetUnixMode(const FileName: string; Mode: mode_t);
begin
  if fpchmod(PChar(FileName), Mode) <> 0 then
    RaiseLastOSError;
end;
{$ENDIF}

procedure WriteUInt16LE(var Data: TBytes; Offset: SizeInt; Value: Word);
begin
  Data[Offset] := Byte(Value);
  Data[Offset + 1] := Byte(Value shr 8);
end;

procedure WriteSyntheticTable(const FileName, Value: string;
  ProtectedTable: Boolean = False);
const
  HeaderSize = $800;
  BlockSize = $800;
  RecordSize = 100;
  FieldNamesOffset = $78 + 2 + 4 + 4 + 261;
var
  Data, Block: TBytes;
  Stream: TFileStream;
begin
  SetLength(Data, HeaderSize + BlockSize);
  WriteUInt16LE(Data, 0, RecordSize);
  WriteUInt16LE(Data, 2, HeaderSize);
  Data[5] := 2;
  Data[6] := 1;
  WriteUInt16LE(Data, $0C, 1);
  WriteUInt16LE(Data, $0E, 1);
  WriteUInt16LE(Data, $10, 1);
  WriteUInt16LE(Data, $21, 1);
  Data[$39] := $0C;
  Data[$78] := $01;
  Data[$79] := RecordSize;
  Move('Hofname'#0, Data[FieldNamesOffset], Length('Hofname') + 1);
  if Value <> '' then
    Move(Value[1], Data[HeaderSize + 6], Length(Value));
  if ProtectedTable then
  begin
    Data[$25] := 1;
    Block := Copy(Data, HeaderSize, BlockSize);
    TBlockCipher.EncryptDatabaseBlock(Block, 1, 1);
    Move(Block[0], Data[HeaderSize], Length(Block));
  end;
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticAutoIncrementTable(const FileName: string);
const
  HeaderSize = $800;
  BlockSize = $800;
  RecordSize = 80;
  FieldNamesOffset = $78 + 5 * 2 + 4 + 5 * 4 + 261;
  AutoOffset = HeaderSize + 6 + 30 + 40 + 4;
var
  Data: TBytes;
  Stream: TFileStream;
begin
  SetLength(Data, HeaderSize + BlockSize);
  WriteUInt16LE(Data, 0, RecordSize);
  WriteUInt16LE(Data, 2, HeaderSize);
  Data[5] := 2;
  Data[6] := 1;
  WriteUInt16LE(Data, $0C, 1);
  WriteUInt16LE(Data, $0E, 1);
  WriteUInt16LE(Data, $10, 1);
  WriteUInt16LE(Data, $21, 5);
  Data[$39] := $0C;
  Data[$78] := $01;
  Data[$79] := 30;
  Data[$7A] := $01;
  Data[$7B] := 40;
  Data[$7C] := $01;
  Data[$7D] := 4;
  Data[$7E] := $16;
  Data[$7F] := 4;
  Data[$80] := $01;
  Data[$81] := 2;
  Move('Name'#0'Ort'#0'Zeit'#0'N'#0'Bekenn'#0, Data[FieldNamesOffset], 23);
  Move('Synthetic', Data[HeaderSize + 6], 9);
  Data[AutoOffset] := $80;
  Data[AutoOffset + 3] := 42;
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticLocTable(const FileName: string);
const
  HeaderSize = $800;
  BlockSize = $800;
  FieldCount = 13;
  FieldNames: array[0..FieldCount - 1] of string =
    ('Ort', 'PLZ', 'Land', 'RegBez', 'Gov', 'Bland', 'Gde', 'Pfr',
     'Lkr', 'Abk', 'Lg', 'Bg', 'Maid');
  FieldWidths: array[0..FieldCount - 1] of Byte =
    (40, 10, 50, 50, 30, 50, 50, 50, 50, 20, 30, 30, 10);
var
  Data: TBytes;
  Stream: TFileStream;
  Index, Offset, RecordSize: Integer;
begin
  SetLength(Data, HeaderSize + BlockSize);
  RecordSize := 0;
  for Index := 0 to FieldCount - 1 do
  begin
    Data[$78 + Index * 2] := $01;
    Data[$79 + Index * 2] := FieldWidths[Index];
    Inc(RecordSize, FieldWidths[Index]);
  end;
  WriteUInt16LE(Data, 0, RecordSize);
  WriteUInt16LE(Data, 2, HeaderSize);
  Data[5] := 2;
  Data[6] := 1;
  WriteUInt16LE(Data, $0C, 1);
  WriteUInt16LE(Data, $0E, 1);
  WriteUInt16LE(Data, $10, 1);
  WriteUInt16LE(Data, $21, FieldCount);
  WriteUInt16LE(Data, $6A, 850);
  Data[$39] := $0C;
  Offset := $78 + FieldCount * 6 + 4 + 261;
  for Index := 0 to FieldCount - 1 do
  begin
    Move(FieldNames[Index][1], Data[Offset], Length(FieldNames[Index]));
    Inc(Offset, Length(FieldNames[Index]) + 1);
  end;
  Inc(Offset, FieldCount * 2);
  Move('ascii'#0, Data[Offset], 6);
  Move('Bonn', Data[HeaderSize + 6], 4);
  Move('S'#$9B'olloden',
    Data[HeaderSize + 6 + 40 + 10 + 50 + 50 + 30], 9);
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

function ReadBytes(const FileName: string): TBytes;
var
  Stream: TFileStream;
begin
  Result := nil;
  Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Stream.Size);
    if Length(Result) > 0 then
      Stream.ReadBuffer(Result[0], Length(Result));
  finally
    Stream.Free;
  end;
end;

function CreateDataDirectoryFixture(const Value: string;
  const PathSuffix: string = ''): string;
var
  Stream: TFileStream;
begin
  Result := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin52 data access-' + PathSuffix + IntToStr(GetTickCount64) + '-' +
    IntToStr(Random(MaxInt));
  if not CreateDir(Result) then
    raise EFOpenError.CreateFmt('Could not create fixture directory "%s".',
      [Result]);
  Stream := TFileStream.Create(IncludeTrailingPathDelimiter(Result) +
    'awd.db', fmCreate);
  Stream.Free;
  Stream := TFileStream.Create(IncludeTrailingPathDelimiter(Result) +
    'MRG.DB', fmCreate);
  Stream.Free;
  WriteSyntheticTable(IncludeTrailingPathDelimiter(Result) + 'ndh.db', Value);
end;

procedure RemoveDataDirectoryFixture(const DataDirectory: string);
begin
  SysUtils.DeleteFile(IncludeTrailingPathDelimiter(DataDirectory) + 'awd.db');
  SysUtils.DeleteFile(IncludeTrailingPathDelimiter(DataDirectory) + 'MRG.DB');
  SysUtils.DeleteFile(IncludeTrailingPathDelimiter(DataDirectory) + 'ndh.db');
  SysUtils.DeleteFile(IncludeTrailingPathDelimiter(DataDirectory) + 'FKHF.DB');
  SysUtils.DeleteFile(IncludeTrailingPathDelimiter(DataDirectory) + 'LOC.db');
  SysUtils.DeleteFile(IncludeTrailingPathDelimiter(DataDirectory) + 'blob.db');
  SysUtils.DeleteFile(IncludeTrailingPathDelimiter(DataDirectory) + 'empty.db');
  SysUtils.DeleteFile(IncludeTrailingPathDelimiter(DataDirectory) +
    'awd.db.dbparadox.lock');
  SysUtils.DeleteFile(IncludeTrailingPathDelimiter(DataDirectory) +
    'ndh.db.dbparadox.lock');
  if not SysUtils.RemoveDir(DataDirectory) then
    raise Exception.CreateFmt('Could not remove fixture directory "%s".',
      [DataDirectory]);
end;

procedure TTestAHW52DataAccessInitialization.
  DataModuleReadsCP850MemoAndPreservesBlobBytes;
const
  HeaderSize = $800;
  RecordSize = 100;
var
  DataModule: TGenealogyDataModule;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  DirectoryName, MemoFile, BlobFile, EmptyFile: string;
  Bytes, BeforeMemo, BeforeBlob, AfterData: TBytes;
  Stream: TFileStream;
  BlobStream: TStream;
  B: Byte;
  Rejected: Boolean;

  procedure WriteInlineValue(const FileName: string; FieldType: Byte);
  begin
    WriteSyntheticTable(FileName, '');
    Bytes := ReadBytes(FileName);
    Bytes[$78] := FieldType;
    Bytes[HeaderSize + 6] := $BD;
    Bytes[HeaderSize + 6 + RecordSize - 6] := 1;
    Stream := TFileStream.Create(FileName, fmCreate);
    try
      Stream.WriteBuffer(Bytes[0], Length(Bytes));
    finally
      Stream.Free;
    end;
  end;
begin
  Application.Initialize;
  DirectoryName := CreateDataDirectoryFixture('TenantOne');
  MemoFile := IncludeTrailingPathDelimiter(DirectoryName) + 'ndh.db';
  BlobFile := IncludeTrailingPathDelimiter(DirectoryName) + 'blob.db';
  EmptyFile := IncludeTrailingPathDelimiter(DirectoryName) + 'empty.db';
  DataModule := nil;
  Connection := nil;
  Transaction := nil;
  Query := nil;
  try
    WriteInlineValue(MemoFile, $0C);
    WriteInlineValue(BlobFile, $0D);
    WriteInlineValue(EmptyFile, $0C);
    Bytes := ReadBytes(EmptyFile);
    Bytes[6] := 0;
    WriteUInt16LE(Bytes, $0C, 0);
    WriteUInt16LE(Bytes, $0E, 0);
    WriteUInt16LE(Bytes, $10, 0);
    Stream := TFileStream.Create(EmptyFile, fmCreate);
    try
      Stream.WriteBuffer(Bytes[0], HeaderSize);
    finally
      Stream.Free;
    end;
    BeforeMemo := ReadBytes(MemoFile);
    BeforeBlob := ReadBytes(BlobFile);
    DataModule := TGenealogyDataModule.Create(nil);
    DataModule.InitializeDataAccess(DirectoryName);
    DataModule.Query1.SQL.Text := 'SELECT Hofname FROM ndh.db';
    DataModule.Query1.Open;
    AssertTrue(DataModule.Query1.FieldByName('Hofname').AsUnicodeString =
      UnicodeString(WideChar($00A2)));
    AssertEquals(string(UTF8Encode(UnicodeString(WideChar($00A2)))),
      DataModule.Query1.FieldByName('Hofname').AsString);
    DataModule.Query1.Close;
    DataModule.Query1.SQL.Text := 'SELECT Hofname FROM blob.db';
    DataModule.Query1.Open;
    BlobStream := DataModule.Query1.CreateBlobStream(
      DataModule.Query1.FieldByName('Hofname'), bmRead);
    try
      AssertEquals(1, BlobStream.Size);
      BlobStream.ReadBuffer(B, 1);
      AssertEquals($BD, B);
    finally
      BlobStream.Free;
    end;
    DataModule.Query1.Close;
    DataModule.Query1.SQL.Text := 'SELECT Hofname FROM ndh.db ORDER BY Hofname';
    Rejected := False;
    try
      DataModule.Query1.Open;
    except
      on E: EDBParadoxUnsupportedFeature do
        Rejected := True;
    end;
    AssertTrue('CP850 memo ordering must fail closed.', Rejected);
    DataModule.Query1.SQL.Text :=
      'SELECT Hofname FROM ndh.db WHERE Hofname = :value';
    DataModule.Query1.Params.ParamByName('value').AsString := 'x';
    Rejected := False;
    try
      DataModule.Query1.Open;
    except
      on E: EDBParadoxUnsupportedFeature do
        Rejected := True;
    end;
    AssertTrue('CP850 memo comparison must fail closed.', Rejected);
    DataModule.Query1.SQL.Text :=
      'SELECT Hofname FROM empty.db ORDER BY Hofname';
    Rejected := False;
    try
      DataModule.Query1.Open;
    except
      on E: EDBParadoxUnsupportedFeature do
        Rejected := True;
    end;
    AssertTrue('CP850 memo ordering on an empty table must fail closed.',
      Rejected);
    DataModule.CloseDataAccess;

    Connection := TDBParadoxConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Connection.ReadOnlyAccess := True;
    Connection.DatabaseName := DirectoryName;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Rejected := False;
    try
      Connection.MemoReadCodePage := 1251;
    except
      on E: EDBParadoxUnsupportedFeature do
        Rejected := True;
    end;
    AssertTrue('Unsupported memo read code pages must be rejected.', Rejected);
    Query.SQL.Text := 'SELECT Hofname FROM ndh.db';
    Query.Open;
    AssertTrue('The provider default must remain CP1252.',
      Query.FieldByName('Hofname').AsUnicodeString =
        UnicodeString(WideChar($00BD)));
    Rejected := False;
    try
      Connection.MemoReadCodePage := 850;
    except
      on E: EDBParadoxProviderError do
        Rejected := True;
    end;
    AssertTrue('Memo read code page cannot change while connected.', Rejected);
    Query.Close;
    AfterData := ReadBytes(MemoFile);
    AssertEquals(Length(BeforeMemo), Length(AfterData));
    AssertTrue(CompareMem(@BeforeMemo[0], @AfterData[0], Length(BeforeMemo)));
    AfterData := ReadBytes(BlobFile);
    AssertEquals(Length(BeforeBlob), Length(AfterData));
    AssertTrue(CompareMem(@BeforeBlob[0], @AfterData[0], Length(BeforeBlob)));
  finally
    Query.Free;
    Transaction.Free;
    Connection.Free;
    DataModule.Free;
    RemoveDataDirectoryFixture(DirectoryName);
  end;
end;

procedure TTestAHW52DataAccessInitialization.
  DataModuleReadsProtectedMemoFromSidecarWithoutMutation;
const
  HeaderSize = $800;
  BlockSize = $800;
  RecordSize = 100;
  FieldNamesOffset = $78 + 2 + 4 + 4 + 261;
  MemoText =
    'Known protected memo fixture value that exceeds inline capacity and ' +
    'must be loaded from the encrypted MB sidecar.';
var
  DataModule: TGenealogyDataModule;
  DataDirectory, DatabaseFileName, MemoFileName, LockFileName: string;
  Data, Block, MemoBytes, FieldData, MemoImage, BeforeDatabase, BeforeMemo,
    AfterData: TBytes;
  MemoWriter: TDBParadoxMemoWriter;
  Stream: TFileStream;
  ExpectedText: UnicodeString;
begin
  Application.Initialize;
  DataDirectory := CreateDataDirectoryFixture('ProtectedMemo');
  DatabaseFileName := IncludeTrailingPathDelimiter(DataDirectory) + 'awd.db';
  MemoFileName := ChangeFileExt(DatabaseFileName, '.MB');
  LockFileName := DatabaseFileName + '.dbparadox.lock';
  DataModule := nil;
  MemoWriter := nil;
  try
    SetLength(Data, HeaderSize + BlockSize);
    WriteUInt16LE(Data, 0, RecordSize);
    WriteUInt16LE(Data, 2, HeaderSize);
    Data[5] := 2;
    Data[6] := 1;
    WriteUInt16LE(Data, $0C, 1);
    WriteUInt16LE(Data, $0E, 1);
    WriteUInt16LE(Data, $10, 1);
    WriteUInt16LE(Data, $21, 1);
    Data[$39] := $0C;
    Data[$78] := $0C;
    Data[$79] := RecordSize;
    Data[$25] := 1;
    Move('Kommentar'#0, Data[FieldNamesOffset], Length('Kommentar') + 1);

    MemoWriter := TDBParadoxMemoWriter.Create(NewDBParadoxMemoImage(1), 1);
    SetLength(MemoBytes, Length(MemoText) + 1);
    Move(MemoText[1], MemoBytes[0], Length(MemoText));
    MemoBytes[High(MemoBytes)] := $BD;
    FieldData := MemoWriter.EncodeBinary(MemoBytes, RecordSize, 'Kommentar');
    Move(FieldData[0], Data[HeaderSize + 6], Length(FieldData));
    Block := Copy(Data, HeaderSize, BlockSize);
    TBlockCipher.EncryptDatabaseBlock(Block, 1, 1);
    Move(Block[0], Data[HeaderSize], Length(Block));
    MemoImage := MemoWriter.CopyMemoFile;
    Stream := TFileStream.Create(DatabaseFileName, fmCreate);
    try
      Stream.WriteBuffer(Data[0], Length(Data));
    finally
      Stream.Free;
    end;
    Stream := TFileStream.Create(MemoFileName, fmCreate);
    try
      Stream.WriteBuffer(MemoImage[0], Length(MemoImage));
    finally
      Stream.Free;
    end;
    MemoWriter.Free;
    MemoWriter := nil;

    BeforeDatabase := ReadBytes(DatabaseFileName);
    BeforeMemo := ReadBytes(MemoFileName);
    DataModule := TGenealogyDataModule.Create(nil);
    DataModule.InitializeDataAccess(DataDirectory);
    DataModule.Query1.SQL.Text := 'SELECT Kommentar FROM awd.db';
    DataModule.Query1.Open;
    ExpectedText := UnicodeString(MemoText) + WideChar($00A2);
    AssertTrue(DataModule.Query1.FieldByName('Kommentar').AsUnicodeString =
      ExpectedText);
    AssertEquals(string(UTF8Encode(ExpectedText)),
      DataModule.Query1.FieldByName('Kommentar').AsString);
    DataModule.Query1.Close;
    DataModule.CloseDataAccess;

    AfterData := ReadBytes(DatabaseFileName);
    AssertEquals(Length(BeforeDatabase), Length(AfterData));
    AssertTrue(CompareMem(@BeforeDatabase[0], @AfterData[0],
      Length(BeforeDatabase)));
    AfterData := ReadBytes(MemoFileName);
    AssertEquals(Length(BeforeMemo), Length(AfterData));
    AssertTrue(CompareMem(@BeforeMemo[0], @AfterData[0],
      Length(BeforeMemo)));
    AssertFalse(FileExists(LockFileName));
  finally
    MemoWriter.Free;
    DataModule.Free;
    SysUtils.DeleteFile(MemoFileName);
    RemoveDataDirectoryFixture(DataDirectory);
  end;
end;

procedure TTestAHW52DataAccessInitialization.
  ReadOnlyMarriageWriteDoesNotTouchTransactions;
var
  DataModule: TGenealogyDataModule;
  Adapter: IGenealogyDataModule;
  Transaction: TSQLTransaction;
  DataDirectory: string;
  Rejected: Boolean;

  procedure ExpectRejected;
  begin
    Rejected := False;
    try
      Adapter.BeginTransaction;
    except
      on E: EDataModuleWriteUnavailable do
        Rejected := True;
    end;
    AssertTrue('A read-only marriage write must be rejected.', Rejected);
  end;
begin
  Application.Initialize;
  DataDirectory := CreateDataDirectoryFixture('TenantOne');
  DataModule := TGenealogyDataModule.Create(nil);
  Adapter := nil;
  try
    DataModule.InitializeDataAccess(DataDirectory);
    Adapter := CreateGenealogyDataModuleAdapter(DataModule);
    Transaction := TSQLTransaction(DataModule.Table5.Transaction);
    AssertFalse(Transaction.Active);
    ExpectRejected;
    AssertFalse('A rejected write must not start a transaction.',
      Transaction.Active);
    DataModule.Table5.ReadOnly := False;
    ExpectRejected;
    AssertFalse('A read-only provider must reject writes even if the table flag changes.',
      Transaction.Active);
    DataModule.Table5.ReadOnly := True;
    Transaction.StartTransaction;
    ExpectRejected;
    AssertTrue('A rejected write must preserve an existing transaction.',
      Transaction.Active);
    Transaction.Rollback;
  finally
    Adapter := nil;
    DataModule.Free;
    RemoveDataDirectoryFixture(DataDirectory);
  end;
end;

procedure TTestAHW52DataAccessInitialization.DataModuleReadsAsciiLocTextUsingSortOrder;
var
  DataModule: TGenealogyDataModule;
  DataDirectory, TableFile: string;
  BeforeData, AfterData: TBytes;
  ExpectedPlace: UnicodeString;
begin
  Application.Initialize;
  DataDirectory := CreateDataDirectoryFixture('TenantOne');
  DataModule := nil;
  try
    TableFile := IncludeTrailingPathDelimiter(DataDirectory) + 'LOC.db';
    WriteSyntheticLocTable(TableFile);
    BeforeData := ReadBytes(TableFile);
    ExpectedPlace := 'S' + WideChar($00A2) + 'olloden';
    DataModule := TGenealogyDataModule.Create(nil);
    DataModule.InitializeDataAccess(DataDirectory);
    DataModule.Query1.SQL.Text := 'SELECT Ort FROM LOC.db';
    DataModule.Query1.Open;
    AssertEquals('Bonn', DataModule.Query1.FieldByName('Ort').AsString);
    DataModule.Query1.Close;
    DataModule.Query1.SQL.Text := 'SELECT Bland FROM LOC.db';
    DataModule.Query1.Open;
    AssertTrue(DataModule.Query1.FieldByName('Bland').AsUnicodeString =
      ExpectedPlace);
    AssertEquals(string(UTF8Encode(ExpectedPlace)),
      DataModule.Query1.FieldByName('Bland').AsString);
    DataModule.Query1.Close;
    DataModule.Table13.Open;
    AssertTrue(DataModule.Table13.FieldByName('Bland').AsUnicodeString =
      ExpectedPlace);
    AssertEquals(string(UTF8Encode(ExpectedPlace)),
      DataModule.Table13.FieldByName('Bland').AsString);
    DataModule.CloseDataAccess;
    AfterData := ReadBytes(TableFile);
    AssertEquals(Length(BeforeData), Length(AfterData));
    AssertTrue(CompareMem(@BeforeData[0], @AfterData[0], Length(BeforeData)));
    AssertFalse(FileExists(TableFile + '.dbparadox.lock'));
  finally
    DataModule.Free;
    RemoveDataDirectoryFixture(DataDirectory);
  end;
end;

procedure TTestAHW52DataAccessInitialization.
  VerifyDataModuleReadsAlphaCodePage(const SortOrder: string;
  AlphaByte: Byte; ExpectedCharacter: WideChar);
const
  HeaderSize = $800;
  SortOffset = $78 + 2 + 4 + 4 + 261 + 8 + 2;
var
  DataModule: TGenealogyDataModule;
  DataDirectory, TableFile: string;
  Data, AfterData: TBytes;
  Stream: TFileStream;
  ExpectedText: UnicodeString;
begin
  Application.Initialize;
  DataDirectory := CreateDataDirectoryFixture('TenantOne');
  DataModule := nil;
  try
    TableFile := IncludeTrailingPathDelimiter(DataDirectory) + 'ndh.db';
    Data := ReadBytes(TableFile);
    Move(SortOrder[1], Data[SortOffset], Length(SortOrder));
    Data[SortOffset + Length(SortOrder)] := 0;
    FillChar(Data[HeaderSize + 6], 100, 0);
    Data[HeaderSize + 6] := Ord('M');
    Data[HeaderSize + 7] := AlphaByte;
    Move('ller', Data[HeaderSize + 8], 4);
    Stream := TFileStream.Create(TableFile, fmCreate);
    try
      Stream.WriteBuffer(Data[0], Length(Data));
    finally
      Stream.Free;
    end;

    ExpectedText := 'M' + ExpectedCharacter + 'ller';
    DataModule := TGenealogyDataModule.Create(nil);
    DataModule.InitializeDataAccess(DataDirectory);
    DataModule.Table37.Open;
    AssertTrue(DataModule.Table37Hofname.AsUnicodeString = ExpectedText);
    AssertEquals(string(UTF8Encode(ExpectedText)),
      DataModule.Table37Hofname.AsString);
    DataModule.CloseDataAccess;
    AssertFalse(FileExists(TableFile + '.dbparadox.lock'));
    AfterData := ReadBytes(TableFile);
    AssertEquals(Length(Data), Length(AfterData));
    AssertTrue(CompareMem(@Data[0], @AfterData[0], Length(Data)));
  finally
    DataModule.Free;
    RemoveDataDirectoryFixture(DataDirectory);
  end;
end;

procedure TTestAHW52DataAccessInitialization.
  DataModuleReadsPersistentAutoIncrementField;
var
  DataModule: TGenealogyDataModule;
  DataDirectory, TableFileName: string;
  BeforeData, AfterData: TBytes;
begin
  Application.Initialize;
  DataDirectory := CreateDataDirectoryFixture('TenantOne');
  TableFileName := IncludeTrailingPathDelimiter(DataDirectory) + 'FKHF.DB';
  WriteSyntheticAutoIncrementTable(TableFileName);
  BeforeData := ReadBytes(TableFileName);
  DataModule := TGenealogyDataModule.Create(nil);
  try
    DataModule.InitializeDataAccess(DataDirectory);
    DataModule.Table21.Open;
    AssertEquals('Synthetic', DataModule.Table21Name.AsString);
    AssertEquals(42, DataModule.Table21N.AsInteger);
    DataModule.CloseDataAccess;
    AfterData := ReadBytes(TableFileName);
    AssertEquals(Length(BeforeData), Length(AfterData));
    AssertTrue(CompareMem(@BeforeData[0], @AfterData[0], Length(BeforeData)));
    AssertFalse(FileExists(TableFileName + '.dbparadox.lock'));
  finally
    DataModule.Free;
    RemoveDataDirectoryFixture(DataDirectory);
  end;
end;

procedure TTestAHW52DataAccessInitialization.
  DataModuleStreamsAndConnectsNativeReadOnlyDatasets;
var
  DataModule: TGenealogyDataModule;
  DataDirectory: string;
  Connection: TDBParadoxConnection;
  Index: Integer;
begin
  Application.Initialize;
  DataDirectory := CreateDataDirectoryFixture('TenantOne');
  DataModule := TGenealogyDataModule.Create(nil);
  try
    DataModule.InitializeDataAccess(DataDirectory);
    AssertTrue(DataModule.Table17.Database is TDBParadoxConnection);
    Connection := TDBParadoxConnection(DataModule.Table17.Database);
    AssertTrue(Connection.ReadOnlyAccess);
    AssertEquals(ExpandFileName(DataDirectory), Connection.DatabaseName);
    AssertEquals('awd.db', DataModule.Table17.TableName);
    AssertEquals('MRG.DB', DataModule.Table18.TableName);
    AssertTrue(DataModule.DataSource17.DataSet = DataModule.Table17);
    AssertTrue(DataModule.DataSource18.DataSet = DataModule.Table18);
    AssertTrue(DataModule.Table17.FindField('Nummer') <> nil);
    AssertTrue(DataModule.Table18.FindField('Nummer') <> nil);
    for Index := 0 to DataModule.ComponentCount - 1 do
      if DataModule.Components[Index] is TSQLTable then
      begin
        AssertTrue(TSQLTable(DataModule.Components[Index]).Database =
          Connection);
        AssertTrue(TSQLTable(DataModule.Components[Index]).Transaction =
          Connection.Transaction);
        AssertTrue(TSQLTable(DataModule.Components[Index]).ReadOnly);
      end;
    AssertTrue(DataModule.Query1.SQLConnection = Connection);
    AssertTrue(DataModule.Query1.SQLTransaction = Connection.Transaction);
    AssertTrue(DataModule.Query1.ReadOnly);
    AssertFalse(DataModule.Table37.Active);
  finally
    DataModule.Free;
    RemoveDataDirectoryFixture(DataDirectory);
  end;
end;

procedure TTestAHW52DataAccessInitialization.
  MissingRequiredTableDoesNotPartiallyConnect;
var
  DataModule: TGenealogyDataModule;
  DataDirectory, ErrorMessage: string;
begin
  Application.Initialize;
  DataDirectory := CreateDataDirectoryFixture('TenantOne');
  DataModule := TGenealogyDataModule.Create(nil);
  try
    AssertTrue(SysUtils.DeleteFile(
      IncludeTrailingPathDelimiter(DataDirectory) + 'MRG.DB'));
    ErrorMessage := '';
    try
      DataModule.InitializeDataAccess(DataDirectory);
    except
      on E: EFOpenError do
        ErrorMessage := E.Message;
    end;
    AssertTrue(Pos('MRG.DB', ErrorMessage) > 0);
    AssertTrue(DataModule.Table17.Database = nil);
    AssertEquals('AWD.DB', DataModule.Table17.TableName);
    AssertEquals('MRG.DB', DataModule.Table18.TableName);
  finally
    DataModule.Free;
    RemoveDataDirectoryFixture(DataDirectory);
  end;
end;

procedure TTestAHW52DataAccessInitialization.
  TenantSwitchReadsOnlyTheSelectedDirectory;
var
  DataModule: TGenealogyDataModule;
  FirstDirectory, SecondDirectory, FirstFile, SecondFile: string;
  FirstBefore, SecondBefore, AfterData: TBytes;
  Rejected: Boolean;
begin
  Application.Initialize;
  FirstDirectory := CreateDataDirectoryFixture('TenantOne');
  SecondDirectory := CreateDataDirectoryFixture('TenantTwo');
  FirstFile := IncludeTrailingPathDelimiter(FirstDirectory) + 'ndh.db';
  SecondFile := IncludeTrailingPathDelimiter(SecondDirectory) + 'ndh.db';
  FirstBefore := ReadBytes(FirstFile);
  SecondBefore := ReadBytes(SecondFile);
  DataModule := TGenealogyDataModule.Create(nil);
  try
    DataModule.InitializeDataAccess(FirstDirectory);
    DataModule.Table37.Open;
    AssertEquals('TenantOne', DataModule.Table37Hofname.AsString);
    Rejected := False;
    try
      DataModule.InitializeDataAccess('');
    except
      on E: EFOpenError do
        Rejected := True;
    end;
    AssertTrue('An empty tenant directory must be rejected.', Rejected);
    AssertTrue(DataModule.Table37.Active);
    AssertEquals('TenantOne', DataModule.Table37Hofname.AsString);

    DataModule.InitializeDataAccess(SecondDirectory);
    AssertFalse(DataModule.Table37.Active);
    DataModule.Table37.Open;
    AssertEquals('TenantTwo', DataModule.Table37Hofname.AsString);
    DataModule.CloseDataAccess;
    AssertFalse(DataModule.Table37.Active);
    AssertTrue(DataModule.Table37.Database = nil);

    AfterData := ReadBytes(FirstFile);
    AssertEquals(Length(FirstBefore), Length(AfterData));
    AssertTrue(CompareMem(@FirstBefore[0], @AfterData[0], Length(FirstBefore)));
    AfterData := ReadBytes(SecondFile);
    AssertEquals(Length(SecondBefore), Length(AfterData));
    AssertTrue(CompareMem(@SecondBefore[0], @AfterData[0], Length(SecondBefore)));
    AssertFalse(FileExists(FirstFile + '.dbparadox.lock'));
    AssertFalse(FileExists(SecondFile + '.dbparadox.lock'));
  finally
    DataModule.Free;
    RemoveDataDirectoryFixture(FirstDirectory);
    RemoveDataDirectoryFixture(SecondDirectory);
  end;
end;

function CreateReinitializationTestModule: TGenealogyDataModule;
begin
  Result := TGenealogyDataModule.CreateNew(nil);
  try
    Result.Table16 := TSQLTable.Create(Result);
    Result.Table16.TableName := 'ndh.db';
    Result.Table37 := TSQLTable.Create(Result);
    Result.Table37.TableName := 'ndh.db';
    Result.Table17 := TSQLTable.Create(Result);
    Result.Table17.TableName := 'AWD.DB';
    Result.Table18 := TSQLTable.Create(Result);
    Result.Table18.TableName := 'MRG.DB';
  except
    Result.Free;
    raise;
  end;
end;

procedure TTestAHW52DataAccessInitialization.
  ReinitializationKeepsTableIdentityAcrossTransitions;
var
  DataModule, PreviousModule: TGenealogyDataModule;
  OriginalTable: TSQLTable;
  OriginalConnection: TDataBase;
  Factory: IUnit18ExportSourceFactory;
  Source: IUnit18ExportSource;
  FirstDirectory, SecondDirectory, InvalidDirectory: string;
  FirstFile, SecondFile: string;
  FirstBefore, SecondBefore, AfterData: TBytes;
  Rejected: Boolean;
begin
  Application.Initialize;
  FirstDirectory := CreateDataDirectoryFixture('TenantOne');
  SecondDirectory := CreateDataDirectoryFixture('TenantTwo');
  InvalidDirectory := CreateDataDirectoryFixture('Invalid');
  DataModule := nil;
  Factory := nil;
  Source := nil;
  PreviousModule := DataModule2;
  try
    AssertTrue(DeleteFile(IncludeTrailingPathDelimiter(InvalidDirectory) +
      'MRG.DB'));
    FirstFile := IncludeTrailingPathDelimiter(FirstDirectory) + 'ndh.db';
    SecondFile := IncludeTrailingPathDelimiter(SecondDirectory) + 'ndh.db';
    FirstBefore := ReadBytes(FirstFile);
    SecondBefore := ReadBytes(SecondFile);
    DataModule := CreateReinitializationTestModule;
    DataModule.InitializeDataAccess(FirstDirectory);
    OriginalTable := DataModule.Table16;
    OriginalConnection := OriginalTable.Database;
    OriginalTable.Open;
    AssertEquals('TenantOne', OriginalTable.FieldByName('Hofname').AsString);
    DataModule2 := DataModule;
    Factory := TUnit18GlobalDataSetExportSourceFactory.Create;

    Rejected := False;
    try
      DataModule.InitializeDataAccess(InvalidDirectory);
    except
      on EFOpenError do Rejected := True;
    end;
    AssertTrue('Missing required table must fail preflight.', Rejected);
    AssertTrue(OriginalTable.Active);
    AssertTrue(OriginalTable.Database = OriginalConnection);
    AssertEquals('TenantOne', OriginalTable.FieldByName('Hofname').AsString);
    Source := Factory.CreateSource;
    AssertTrue(Source <> nil);
    Source := nil;

    DataModule.InitializeDataAccess(SecondDirectory);
    AssertTrue(DataModule.Table16 = OriginalTable);
    AssertFalse(OriginalTable.Active);
    AssertEquals(ExpandFileName(SecondDirectory),
      OriginalTable.Database.DatabaseName);
    OriginalTable.Open;
    AssertEquals('TenantTwo', OriginalTable.FieldByName('Hofname').AsString);
    Rejected := False;
    try
      Source := Factory.CreateSource;
    except
      on EUnit18ExportSourceUnavailable do Rejected := True;
    end;
    AssertTrue('A new connection must be rejected.', Rejected);

    DataModule.InitializeDataAccess(FirstDirectory);
    AssertTrue(DataModule.Table16 = OriginalTable);
    OriginalTable.Open;
    AssertEquals('TenantOne', OriginalTable.FieldByName('Hofname').AsString);
    Rejected := False;
    try
      Source := Factory.CreateSource;
    except
      on EUnit18ExportSourceUnavailable do Rejected := True;
    end;
    AssertTrue('The destroyed original binding must stay invalid.', Rejected);
    DataModule.CloseDataAccess;
    AssertFalse(OriginalTable.Active);
    AssertTrue(OriginalTable.Database = nil);
    Rejected := False;
    try
      Source := Factory.CreateSource;
    except
      on EUnit18ExportSourceUnavailable do Rejected := True;
    end;
    AssertTrue('The unbound dataset must be rejected.', Rejected);

    AfterData := ReadBytes(FirstFile);
    AssertEquals(Length(FirstBefore), Length(AfterData));
    AssertTrue(CompareMem(@FirstBefore[0], @AfterData[0], Length(FirstBefore)));
    AfterData := ReadBytes(SecondFile);
    AssertEquals(Length(SecondBefore), Length(AfterData));
    AssertTrue(CompareMem(@SecondBefore[0], @AfterData[0], Length(SecondBefore)));
    AssertFalse(FileExists(FirstFile + '.dbparadox.lock'));
    AssertFalse(FileExists(SecondFile + '.dbparadox.lock'));
  finally
    DataModule2 := PreviousModule;
    Source := nil;
    Factory := nil;
    DataModule.Free;
    RemoveDataDirectoryFixture(InvalidDirectory);
    RemoveDataDirectoryFixture(SecondDirectory);
    RemoveDataDirectoryFixture(FirstDirectory);
  end;
end;

procedure TTestAHW52DataAccessInitialization.
  FailedCloseCanLeavePartiallyUnboundTables;
var
  DataModule: TGenealogyDataModule;
  OriginalConnection: TDataBase;
  CloseFailure: TFailingDataSetClose;
  FirstDirectory, SecondDirectory: string;
  Failed: Boolean;
begin
  Application.Initialize;
  FirstDirectory := CreateDataDirectoryFixture('TenantOne');
  SecondDirectory := CreateDataDirectoryFixture('TenantTwo');
  DataModule := nil;
  CloseFailure := nil;
  try
    DataModule := CreateReinitializationTestModule;
    DataModule.InitializeDataAccess(FirstDirectory);
    DataModule.Table16.Open;
    DataModule.Table37.Open;
    OriginalConnection := DataModule.Table37.Database;
    CloseFailure := TFailingDataSetClose.Create;
    DataModule.Table37.BeforeClose := @CloseFailure.BeforeClose;
    Failed := False;
    try
      DataModule.InitializeDataAccess(SecondDirectory);
    except
      on E: Exception do
      begin
        if E.Message <> 'Synthetic close failure' then raise;
        Failed := True;
      end;
    end;
    AssertTrue('The injected close failure must propagate.', Failed);
    AssertEquals(1, CloseFailure.Calls);
    AssertFalse(DataModule.Table16.Active);
    AssertTrue('The first table has already been unbound.',
      DataModule.Table16.Database = nil);
    AssertTrue('The failing table remains active on the original connection.',
      DataModule.Table37.Active and
      (DataModule.Table37.Database = OriginalConnection));
    AssertEquals('TenantOne', DataModule.Table37.FieldByName('Hofname').AsString);
    DataModule.Table37.BeforeClose := nil;
    DataModule.CloseDataAccess;
    AssertFalse(DataModule.Table37.Active);
    AssertTrue(DataModule.Table37.Database = nil);
  finally
    if DataModule <> nil then DataModule.Table37.BeforeClose := nil;
    DataModule.Free;
    CloseFailure.Free;
    RemoveDataDirectoryFixture(SecondDirectory);
    RemoveDataDirectoryFixture(FirstDirectory);
  end;
end;

procedure TTestAHW52DataAccessInitialization.SameConnectionCanChangeDataDirectory;
var
  DataModule, PreviousModule: TGenealogyDataModule;
  OriginalTable: TSQLTable;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Factory: IUnit18ExportSourceFactory;
  Source: IUnit18ExportSource;
  Rejected: Boolean;
  FirstDirectory, SecondDirectory, FirstFile, SecondFile: string;
  FirstBefore, SecondBefore, AfterData: TBytes;

  procedure Retarget(const Directory: string);
  begin
    OriginalTable.Close;
    if Transaction.Active then Transaction.Commit;
    Connection.Connected := False;
    Connection.DatabaseName := Directory;
    Connection.Connected := True;
    OriginalTable.Open;
  end;
begin
  Application.Initialize;
  FirstDirectory := CreateDataDirectoryFixture('TenantOne');
  SecondDirectory := CreateDataDirectoryFixture('TenantTwo');
  DataModule := nil;
  Factory := nil;
  Source := nil;
  PreviousModule := DataModule2;
  try
    FirstFile := IncludeTrailingPathDelimiter(FirstDirectory) + 'ndh.db';
    SecondFile := IncludeTrailingPathDelimiter(SecondDirectory) + 'ndh.db';
    FirstBefore := ReadBytes(FirstFile);
    SecondBefore := ReadBytes(SecondFile);
    DataModule := CreateReinitializationTestModule;
    DataModule.InitializeDataAccess(FirstDirectory);
    OriginalTable := DataModule.Table16;
    Connection := TDBParadoxConnection(OriginalTable.Database);
    Transaction := TSQLTransaction(OriginalTable.Transaction);
    OriginalTable.Open;
    AssertEquals('TenantOne', OriginalTable.FieldByName('Hofname').AsString);
    DataModule2 := DataModule;
    Factory := TUnit18GlobalDataSetExportSourceFactory.Create;
    Retarget(SecondDirectory);
    AssertTrue((DataModule.Table16 = OriginalTable) and
      (OriginalTable.Database = Connection) and
      (OriginalTable.Transaction = Transaction));
    AssertEquals('TenantTwo', OriginalTable.FieldByName('Hofname').AsString);
    Rejected := False;
    try
      Source := Factory.CreateSource;
    except
      on EUnit18ExportSourceUnavailable do Rejected := True;
    end;
    AssertTrue('The changed provider target must be rejected.', Rejected);
    Retarget(FirstDirectory);
    AssertEquals('TenantOne', OriginalTable.FieldByName('Hofname').AsString);
    Source := Factory.CreateSource;
    AssertTrue('A return to the original target is not detected.', Source <> nil);
    Source := nil;
    DataModule.CloseDataAccess;
    AfterData := ReadBytes(FirstFile);
    AssertEquals(Length(FirstBefore), Length(AfterData));
    AssertTrue(CompareMem(@FirstBefore[0], @AfterData[0], Length(FirstBefore)));
    AfterData := ReadBytes(SecondFile);
    AssertEquals(Length(SecondBefore), Length(AfterData));
    AssertTrue(CompareMem(@SecondBefore[0], @AfterData[0], Length(SecondBefore)));
    AssertFalse(FileExists(FirstFile + '.dbparadox.lock'));
    AssertFalse(FileExists(SecondFile + '.dbparadox.lock'));
  finally
    DataModule2 := PreviousModule;
    Source := nil;
    Factory := nil;
    DataModule.Free;
    RemoveDataDirectoryFixture(SecondDirectory);
    RemoveDataDirectoryFixture(FirstDirectory);
  end;
end;

procedure TTestAHW52DataAccessInitialization.
  TenantPathSupportsSpacesUnicodeAndUnrelatedWorkingDirectory;
const
  UnicodeSuffix = #$E4#$B8#$AD + '-';
var
  DataModule: TGenealogyDataModule;
  DataDirectory, PreviousDirectory: string;
begin
  Application.Initialize;
  DataDirectory := CreateDataDirectoryFixture('TenantOne', UnicodeSuffix);
  PreviousDirectory := GetCurrentDir;
  DataModule := TGenealogyDataModule.Create(nil);
  try
    AssertTrue(SetCurrentDir(GetTempDir(False)));
    DataModule.InitializeDataAccess(DataDirectory);
    DataModule.Table37.Open;
    AssertEquals('TenantOne', DataModule.Table37Hofname.AsString);
    AssertFalse(FileExists(
      IncludeTrailingPathDelimiter(DataDirectory) + 'ndh.db.dbparadox.lock'));
  finally
    SetCurrentDir(PreviousDirectory);
    DataModule.Free;
    RemoveDataDirectoryFixture(DataDirectory);
  end;
end;

{$IFDEF UNIX}
procedure TTestAHW52DataAccessInitialization.
  ReadOnlyTenantDirectoryCanBeReadWithoutSidecars;
var
  DataModule: TGenealogyDataModule;
  DataDirectory, TableFile, WriteProbe: string;
  BeforeData, AfterData: TBytes;
  Handle: cint;
begin
  if fpgetuid = 0 then
    Ignore('Requires an unprivileged user to verify directory write denial.');
  Application.Initialize;
  DataDirectory := CreateDataDirectoryFixture('TenantOne');
  TableFile := IncludeTrailingPathDelimiter(DataDirectory) + 'ndh.db';
  BeforeData := ReadBytes(TableFile);
  DataModule := TGenealogyDataModule.Create(nil);
  try
    SetUnixMode(IncludeTrailingPathDelimiter(DataDirectory) + 'awd.db',
      &0444);
    SetUnixMode(IncludeTrailingPathDelimiter(DataDirectory) + 'MRG.DB',
      &0444);
    SetUnixMode(TableFile, &0444);
    SetUnixMode(DataDirectory, &0555);
    WriteProbe := IncludeTrailingPathDelimiter(DataDirectory) +
      'write-permission-probe';
    Handle := fpOpen(PChar(WriteProbe), O_WRONLY or O_CREAT or O_EXCL, &0600);
    if Handle >= 0 then
    begin
      fpClose(Handle);
      DeleteFile(WriteProbe);
      Fail('The tenant directory must reject file creation.');
    end;
    AssertFalse(FileExists(WriteProbe));

    DataModule.InitializeDataAccess(DataDirectory);
    DataModule.Table37.Open;
    AssertEquals('TenantOne', DataModule.Table37Hofname.AsString);
    DataModule.CloseDataAccess;
    AssertFalse(FileExists(IncludeTrailingPathDelimiter(DataDirectory) +
      'awd.db.dbparadox.lock'));
    AssertFalse(FileExists(TableFile + '.dbparadox.lock'));
    AfterData := ReadBytes(TableFile);
    AssertEquals(Length(BeforeData), Length(AfterData));
    AssertTrue(CompareMem(@BeforeData[0], @AfterData[0], Length(BeforeData)));
  finally
    DataModule.Free;
    SetUnixMode(IncludeTrailingPathDelimiter(DataDirectory) + 'awd.db',
      &0644);
    SetUnixMode(IncludeTrailingPathDelimiter(DataDirectory) + 'MRG.DB',
      &0644);
    SetUnixMode(TableFile, &0644);
    SetUnixMode(DataDirectory, &0755);
    RemoveDataDirectoryFixture(DataDirectory);
  end;
end;

procedure TTestAHW52DataAccessInitialization.
  AmbiguousTableCaseDoesNotReplaceCurrentTenant;
var
  DataModule: TGenealogyDataModule;
  FirstDirectory, SecondDirectory, DuplicateFile: string;
  Stream: TFileStream;
  Rejected: Boolean;
begin
  Application.Initialize;
  FirstDirectory := CreateDataDirectoryFixture('TenantOne');
  SecondDirectory := CreateDataDirectoryFixture('TenantTwo');
  DuplicateFile := IncludeTrailingPathDelimiter(SecondDirectory) + 'AWD.DB';
  DataModule := TGenealogyDataModule.Create(nil);
  try
    Stream := TFileStream.Create(DuplicateFile, fmCreate);
    Stream.Free;
    DataModule.InitializeDataAccess(FirstDirectory);
    DataModule.Table37.Open;
    Rejected := False;
    try
      DataModule.InitializeDataAccess(SecondDirectory);
    except
      on E: EFOpenError do
        Rejected := Pos('Ambiguous', E.Message) > 0;
    end;
    AssertTrue('Ambiguous table names must be rejected.', Rejected);
    AssertTrue(DataModule.Table37.Active);
    AssertEquals('TenantOne', DataModule.Table37Hofname.AsString);
  finally
    DataModule.Free;
    DeleteFile(DuplicateFile);
    RemoveDataDirectoryFixture(FirstDirectory);
    RemoveDataDirectoryFixture(SecondDirectory);
  end;
end;
{$ENDIF}

procedure TTestAHW52DataAccessInitialization.
  DataModuleReadsEncryptedTableWithoutCreatingSidecars;
var
  DataModule: TGenealogyDataModule;
  DataDirectory, TableFile: string;
  BeforeData, AfterData: TBytes;
begin
  Application.Initialize;
  DataDirectory := CreateDataDirectoryFixture('TenantOne');
  TableFile := IncludeTrailingPathDelimiter(DataDirectory) + 'ndh.db';
  WriteSyntheticTable(TableFile, 'Synthetic', True);
  BeforeData := ReadBytes(TableFile);
  DataModule := TGenealogyDataModule.Create(nil);
  try
    DataModule.InitializeDataAccess(DataDirectory);
    DataModule.Table37.Open;
    AssertEquals('Synthetic', DataModule.Table37Hofname.AsString);
    DataModule.CloseDataAccess;
    AssertFalse(FileExists(TableFile + '.dbparadox.lock'));
    AfterData := ReadBytes(TableFile);
    AssertEquals(Length(BeforeData), Length(AfterData));
    AssertTrue(CompareMem(@BeforeData[0], @AfterData[0], Length(BeforeData)));
  finally
    DataModule.Free;
    RemoveDataDirectoryFixture(DataDirectory);
  end;
end;

procedure TTestAHW52DataAccessInitialization.DataModuleReadsIntl850Text;
begin
  VerifyDataModuleReadsAlphaCodePage('intl850', $81, WideChar($00FC));
end;

procedure TTestAHW52DataAccessInitialization.DataModuleReadsIntlText;
begin
  VerifyDataModuleReadsAlphaCodePage('intl', $9B, WideChar($00A2));
end;

procedure TTestAHW52DataAccessInitialization.DataModuleReadsAnsiIntlText;
begin
  VerifyDataModuleReadsAlphaCodePage('ANSIINTL', $E9, WideChar($00E9));
end;

initialization
  RegisterTest(TTestAHW52DataAccessInitialization);

end.
