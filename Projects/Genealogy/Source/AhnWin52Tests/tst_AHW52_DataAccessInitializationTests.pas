unit tst_AHW52_DataAccessInitializationTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry, Forms;

type
  TTestAHW52DataAccessInitialization = class(TTestCase)
  published
    procedure DataModuleStreamsAndConnectsNativeReadOnlyDatasets;
    procedure MissingRequiredTableDoesNotPartiallyConnect;
    procedure TenantSwitchReadsOnlyTheSelectedDirectory;
    procedure TenantPathSupportsSpacesUnicodeAndUnrelatedWorkingDirectory;
    procedure DataModuleReadsEncryptedTableWithoutCreatingSidecars;
    procedure DataModuleReadsPersistentAutoIncrementField;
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
  Classes, SysUtils, SQLDB, cmp_SQLTable, DBParadoxConnection,
  DBParadoxBlockCipher, GenealogyDataModule;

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
  SysUtils.DeleteFile(IncludeTrailingPathDelimiter(DataDirectory) +
    'awd.db.dbparadox.lock');
  SysUtils.DeleteFile(IncludeTrailingPathDelimiter(DataDirectory) +
    'ndh.db.dbparadox.lock');
  if not SysUtils.RemoveDir(DataDirectory) then
    raise Exception.CreateFmt('Could not remove fixture directory "%s".',
      [DataDirectory]);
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

initialization
  RegisterTest(TTestAHW52DataAccessInitialization);

end.
