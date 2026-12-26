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
    procedure PreparedConfiguredTenantPreservesExistingModule;
    procedure CheckedConfiguredCandidateRejectsInvalidTables;
    procedure TenantSwitchReadsOnlyTheSelectedDirectory;
    procedure ReinitializationKeepsTableIdentityAcrossTransitions;
    procedure FailedCloseCanLeavePartiallyUnboundTables;
    procedure SameConnectionCanChangeDataDirectory;
    procedure SamePathParadoxTableReplacementDuringSave;
    procedure CharacterizeOpenParadoxTableReplacement;
    procedure CharacterizeMultiBlockParadoxReplacement;
    procedure CharacterizeCrossTableReplacementBetweenOpens;
    procedure TenantPathSupportsSpacesUnicodeAndUnrelatedWorkingDirectory;
    procedure DataModuleReadsEncryptedTableWithoutCreatingSidecars;
    procedure DataModuleReadsIntl850Text;
    procedure DataModuleReadsIntlText;
    procedure DataModuleReadsAnsiIntlText;
    procedure DataModuleReadsPersistentAutoIncrementField;
    procedure DataModuleReadsAsciiLocTextUsingSortOrder;
    procedure CharacterizePlaceLookupComparisonAndDatasetState;
    procedure CharacterizePlaceIndexWriterConstraints;
    procedure PrototypeExplicitPlaceIndexRoles;
    procedure CompareIndexRolesWithoutBlockHints;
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
  DBParadoxBlockCipher, DBParadoxMemo, DBParadoxFileReader, GenealogyDataModule,
  DBParadoxSecondaryIndexBuilder, DBParadoxSecondaryFamilyAdapter,
  DBParadoxRecordEncoder, AHW52IndexRoleComparison,
  GenealogyDataModuleAccess, Unit18ExportWorkflow,
  Unit18GlobalDataSetExportSource, Unit18DataSetExportSource,
  Unit18SaveDialogWorkflow, Unit18SaveWorkflow;

type
  ETestPlaceRoleContract = class(Exception);

  TFailingDataSetClose = class
    Calls: Integer;
    procedure BeforeClose(DataSet: TDataSet);
  end;

  TParadoxReplacementDialog = class(TInterfacedObject, IUnit18SaveDialog)
    DataSet: TSQLTable;
    Connection: TDBParadoxConnection;
    Transaction: TSQLTransaction;
    TargetFile, ReplacementFile, OriginalFile, FileName: string;
    Accepted: Boolean;
    procedure SetFilterIndex(Value: Integer);
    function Execute: Boolean;
    procedure SetDefaultExt(const Value: string);
    function GetFileName: string;
    procedure SetFileName(const Value: string);
  end;

  TParadoxCollectingWriter = class(TInterfacedObject, IUnit18TextWriter,
    IUnit18TextWriterFactory)
    Lines: TStringList;
    CreateCount: Integer;
    constructor Create;
    destructor Destroy; override;
    function CreateWriter(const FileName: string): IUnit18TextWriter;
    procedure WriteLine(const LineText: string);
    procedure Close;
  end;

procedure TParadoxReplacementDialog.SetFilterIndex(Value: Integer);
begin
end;

function TParadoxReplacementDialog.Execute: Boolean;
begin
  DataSet.Close;
  if Transaction.Active then Transaction.Commit;
  Connection.Connected := False;
  if not RenameFile(TargetFile, OriginalFile) then
    raise Exception.Create('Could not retain synthetic Paradox table.');
  if not RenameFile(ReplacementFile, TargetFile) then
    raise Exception.Create('Could not move synthetic Paradox replacement.');
  Connection.Connected := True;
  DataSet.Open;
  Result := Accepted;
end;

procedure TParadoxReplacementDialog.SetDefaultExt(const Value: string);
begin
end;

function TParadoxReplacementDialog.GetFileName: string;
begin
  Result := FileName;
end;

procedure TParadoxReplacementDialog.SetFileName(const Value: string);
begin
  FileName := Value;
end;

constructor TParadoxCollectingWriter.Create;
begin
  inherited Create;
  Lines := TStringList.Create;
end;

destructor TParadoxCollectingWriter.Destroy;
begin
  Lines.Free;
  inherited Destroy;
end;

function TParadoxCollectingWriter.CreateWriter(
  const FileName: string): IUnit18TextWriter;
begin
  Inc(CreateCount);
  Result := Self;
end;

procedure TParadoxCollectingWriter.WriteLine(const LineText: string);
begin
  Lines.Add(LineText);
end;

procedure TParadoxCollectingWriter.Close;
begin
end;

procedure PreserveSyntheticExportDate(InputText: AnsiString;
  var OutputText: AnsiString);
begin
  OutputText := InputText;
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

procedure WriteSyntheticExportTable(const FileName, Number, Name: string);
const
  HeaderSize = $800;
  BlockSize = $800;
  FieldCount = 15;
  FieldWidth = 30;
  FieldNames: array[0..FieldCount - 1] of string =
    ('Nummer', 'Name', 'Gebtag', 'Gebmonat', 'Gebjahr', 'Gebort',
     'Sttag', 'Stmonat', 'Stjahr', 'Stort', 'Htag', 'Hmonat', 'Hjahr',
     'Hort', 'Hname');
var
  Data: TBytes;
  Stream: TFileStream;
  Index, Offset: Integer;
begin
  SetLength(Data, HeaderSize + BlockSize);
  WriteUInt16LE(Data, 0, FieldCount * FieldWidth);
  WriteUInt16LE(Data, 2, HeaderSize);
  Data[5] := 2;
  Data[6] := 1;
  WriteUInt16LE(Data, $0C, 1);
  WriteUInt16LE(Data, $0E, 1);
  WriteUInt16LE(Data, $10, 1);
  WriteUInt16LE(Data, $21, FieldCount);
  Data[$39] := $0C;
  Offset := $78 + FieldCount * 6 + 4 + 261;
  for Index := 0 to FieldCount - 1 do
  begin
    Data[$78 + Index * 2] := $01;
    Data[$79 + Index * 2] := FieldWidth;
    Move(FieldNames[Index][1], Data[Offset], Length(FieldNames[Index]));
    Inc(Offset, Length(FieldNames[Index]) + 1);
  end;
  Move(Number[1], Data[HeaderSize + 6], Length(Number));
  Move(Name[1], Data[HeaderSize + 6 + FieldWidth], Length(Name));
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

procedure WriteSyntheticLocValues(const FileName: string;
  const Values: array of RawByteString);
const
  HeaderSize = $800;
  BlockSize = $800;
  RecordSize = 470;
var
  Data: TBytes;
  Stream: TFileStream;
  I: Integer;
begin
  if (Length(Values) < 1) or
    (Length(Values) * RecordSize > BlockSize - 6) then
    raise Exception.Create('Invalid synthetic place row count.');
  WriteSyntheticLocTable(FileName);
  Data := ReadBytes(FileName);
  FillChar(Data[HeaderSize], BlockSize, 0);
  WriteUInt16LE(Data, 6, Length(Values));
  WriteUInt16LE(Data, HeaderSize + 4, (Length(Values) - 1) * RecordSize);
  for I := 0 to High(Values) do
  begin
    if Length(Values[I]) > 40 then
      raise Exception.Create('Synthetic place value is too long.');
    if Length(Values[I]) > 0 then
      Move(Values[I][1], Data[HeaderSize + 6 + I * RecordSize],
        Length(Values[I]));
  end;
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticMultiBlockExportTable(const FileName, Prefix: string);
const
  HeaderSize = $800;
  BlockSize = $800;
  RecordSize = 15 * 30;
  BlockCount = 3;
  RecordsPerBlock = 4;
var
  Data: TBytes;
  Stream: TFileStream;
  BlockIndex, RecordIndex, BlockOffset, RecordOffset, RowNumber: Integer;
  Number, Name: string;
begin
  WriteSyntheticExportTable(FileName, '1', 'Initial');
  Data := ReadBytes(FileName);
  SetLength(Data, HeaderSize + BlockCount * BlockSize);
  FillChar(Data[HeaderSize], BlockCount * BlockSize, 0);
  WriteUInt16LE(Data, 6, BlockCount * RecordsPerBlock);
  WriteUInt16LE(Data, $0A, BlockCount);
  WriteUInt16LE(Data, $0C, BlockCount);
  WriteUInt16LE(Data, $10, BlockCount);
  WriteUInt16LE(Data, $3A, BlockCount);
  for BlockIndex := 0 to BlockCount - 1 do
  begin
    BlockOffset := HeaderSize + BlockIndex * BlockSize;
    if BlockIndex < BlockCount - 1 then
      WriteUInt16LE(Data, BlockOffset, BlockIndex + 2);
    WriteUInt16LE(Data, BlockOffset + 2, BlockIndex);
    WriteUInt16LE(Data, BlockOffset + 4, (RecordsPerBlock - 1) * RecordSize);
    for RecordIndex := 0 to RecordsPerBlock - 1 do
    begin
      RowNumber := BlockIndex * RecordsPerBlock + RecordIndex + 1;
      Number := IntToStr(RowNumber);
      Name := Prefix + Format('%.2d', [RowNumber]);
      RecordOffset := BlockOffset + 6 + RecordIndex * RecordSize;
      Move(Number[1], Data[RecordOffset], Length(Number));
      Move(Name[1], Data[RecordOffset + 30], Length(Name));
    end;
  end;
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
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
  Details: TMarriageDetails;

  procedure ExpectRejected;
  begin
    Rejected := False;
    try
      Adapter.WriteMarriagePair(1, 2, Details);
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
    Details := Default(TMarriageDetails);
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
  CharacterizePlaceIndexWriterConstraints;
var
  Xg, Yg, DataTemplate, IndexTemplate: TBytes;
  Fields: TDBParadoxSecondaryIndexFields;
  TableFields: TDBParadoxRecordFields;
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  FamilyIndex: TDBParadoxSecondaryFamilyIndex;
  Offset, SortOffset, I, J: Integer;
  Rejected: Boolean;

  procedure PutName(const Value: AnsiString);
  begin
    if Length(Value) > 0 then
      Move(Value[1], Xg[Offset], Length(Value));
    Inc(Offset, Length(Value) + 1);
  end;

  procedure SetRecord(Index: Integer; const Value: AnsiString;
    BlockNumber: Integer);
  var
    K: Integer;
  begin
    SetLength(Records[Index].Key, 80);
    for K := 1 to Length(Value) do
    begin
      Records[Index].Key[K - 1] := Ord(Value[K]);
      Records[Index].Key[40 + K - 1] := Ord(Value[K]);
    end;
    Records[Index].DataBlockNumber := BlockNumber;
  end;

begin
  SetLength(Xg, $800);
  SetLength(Yg, $800);
  WriteUInt16LE(Xg, 0, 82);
  WriteUInt16LE(Xg, 2, $800);
  Xg[4] := 8;
  Xg[5] := 2;
  WriteUInt16LE(Xg, $21, 3);
  WriteUInt16LE(Xg, $23, 2);
  Xg[$39] := $0B;
  Xg[$55] := 1;
  Xg[$78] := 1; Xg[$79] := 40;
  Xg[$7A] := 1; Xg[$7B] := 40;
  Xg[$7C] := 3; Xg[$7D] := 2;
  Offset := $78 + 3 * 2 + 4 + 3 * 4 + 79;
  PutName('Ort');
  PutName('Ort');
  PutName('Blk Num');
  Inc(Offset, 3 * 2);
  SortOffset := Offset;
  PutName('ascii');
  PutName('Ort_');
  WriteUInt16LE(Yg, 0, 86);
  WriteUInt16LE(Yg, 2, $800);
  Yg[4] := 7;
  Yg[5] := 2;
  WriteUInt16LE(Yg, $21, 2);
  Yg[$58] := 1; Yg[$59] := 40;
  Yg[$5A] := 1; Yg[$5B] := 40;

  SetLength(Records, 4);
  SetRecord(0, 'Bonn', 1);
  SetRecord(1, 'bonn', 2);
  SetRecord(2, 'Bonn ', 3);
  SetRecord(3, '', 4);
  Rejected := False;
  try
    BuildDBParadoxSecondaryIndexFiles(Xg, Yg, 1, Records);
  except
    on E: EDBParadoxUnsupportedSecondaryIndexFeature do
      Rejected := Pos('ascii', E.Message) > 0;
  end;
  AssertTrue('The writer must refuse the ascii sort order', Rejected);

  FillChar(Xg[SortOffset], 32, 0);
  Offset := SortOffset;
  PutName('DBWINUS0');
  PutName('Ort_');
  Built := BuildDBParadoxSecondaryIndexFiles(Xg, Yg, 1, Records);
  Offset := $800 + 6;
  AssertEquals('Empty key sorts first', 4, Built.DataFile[Offset + 81]);
  for I := 1 to 3 do
  begin
    Inc(Offset, 82);
    AssertEquals('Stable block order', I, Built.DataFile[Offset + 81]);
    for J := 0 to 39 do
      AssertEquals('Both physical components are folded equally',
        Built.DataFile[Offset + J], Built.DataFile[Offset + 40 + J]);
    AssertEquals(Ord('B'), Built.DataFile[Offset]);
    AssertEquals(Ord('O'), Built.DataFile[Offset + 1]);
    AssertEquals(Ord('N'), Built.DataFile[Offset + 2]);
    AssertEquals(Ord('N'), Built.DataFile[Offset + 3]);
  end;
  AssertEquals('A trailing space remains distinct', Ord(' '),
    Built.DataFile[Offset + 4]);
  AssertTrue('Case variants have equal composite keys',
    CompareMem(@Built.DataFile[$800 + 6 + 82],
      @Built.DataFile[$800 + 6 + 2 * 82], 80));
  AssertFalse('The control folds rather than preserving the primary key',
    CompareMem(@Built.DataFile[$800 + 6 + 82 + 40],
      @Records[0].Key[40], 40));
  AssertFalse('A second case variant also loses its primary spelling',
    CompareMem(@Built.DataFile[$800 + 6 + 2 * 82 + 40],
      @Records[1].Key[40], 40));
  DiscoverDBParadoxSecondaryIndexTemplates(Built.DataFile, Built.IndexFile,
    DataTemplate, IndexTemplate, Fields);
  AssertEquals(2, Length(Fields));
  AssertEquals('Ort', Fields[0].Name);
  AssertEquals('Ort', Fields[1].Name);
  SetLength(TableFields, 1);
  TableFields[0].Name := 'Ort';
  TableFields[0].TypeCode := 1;
  TableFields[0].Length := 40;
  Rejected := False;
  try
    DiscoverDBParadoxSecondaryFamilyIndex(Built.DataFile, Built.IndexFile,
      '.XG0', '.YG0', TableFields, 1, 4, 0, FamilyIndex);
  except
    on E: EDBParadoxSecondaryFamilyValidationError do
      Rejected := Pos('repeats table field', E.Message) > 0;
  end;
  AssertTrue('The family adapter must refuse a repeated physical field',
    Rejected);

  Records[0].Key[0] := $94;
  Rejected := False;
  try
    BuildDBParadoxSecondaryIndexFiles(Xg, Yg, 1, Records);
  except
    on E: EDBParadoxUnsupportedSecondaryIndexFeature do
      Rejected := Pos('Non-ASCII', E.Message) > 0;
  end;
  AssertTrue('The control writer must refuse non-ASCII case folding',
    Rejected);
end;

procedure TTestAHW52DataAccessInitialization.
  CompareIndexRolesWithoutBlockHints;
var
  Rows: TIndexRoleRows;
  Entries: TIndexRoleEntries;
  Counts: TIndexRoleCounts;
  Components: TIndexRoleComponents;
  Key, Primary: TBytes;
  Refused: Boolean;
begin
  SetLength(Rows, 5);
  Rows[0].PrimaryBytes := [1]; Rows[0].LogicalBytes := [$41,$62,0,$20];
  Rows[1].PrimaryBytes := [2]; Rows[1].LogicalBytes := [$E4,0,0,0];
  Rows[2].PrimaryBytes := [3]; Rows[2].LogicalBytes := [$41,0,0,0];
  Rows[3].PrimaryBytes := [3]; Rows[3].LogicalBytes := [$42,0,0,0];
  Rows[4].PrimaryBytes := [4]; Rows[4].LogicalBytes := [$63,$61,$74,$20];
  SetLength(Entries, 6);
  Entries[0].PrimaryBytes := [1]; Entries[0].LogicalBytes := [$41,$42,0,$20];
  Entries[1].PrimaryBytes := [1]; Entries[1].LogicalBytes := [$41,$62,0,$20];
  Entries[2].PrimaryBytes := [2]; Entries[2].LogicalBytes := [$E4,0,0,0];
  Entries[3].PrimaryBytes := [3]; Entries[3].LogicalBytes := [$41,0,0,0];
  Entries[4].PrimaryBytes := [9]; Entries[4].LogicalBytes := [0,0,0,0];
  Entries[5].PrimaryBytes := [4]; Entries[5].LogicalBytes := [$44,$4F,$47,$20];
  CompareIndexRoleEntries(Rows, Entries, 1, 4, Counts);
  AssertEquals(6, Counts.Entries);
  AssertEquals(1, Counts.Unmatched);
  AssertEquals(1, Counts.Ambiguous);
  AssertEquals(4, Counts.UniqueMatches);
  AssertEquals(1, Counts.DuplicateMatches);
  AssertEquals(3, Counts.SeenRows);
  AssertEquals(2, Counts.LogicalExact);
  AssertEquals(3, Counts.AsciiEligible);
  AssertEquals(1, Counts.AsciiFoldEqual);
  AssertEquals(1, Counts.NonAscii);

  SetLength(Entries[5].LogicalBytes, 3);
  Refused := False;
  try
    CompareIndexRoleEntries(Rows, Entries, 1, 4, Counts);
  except
    on E: EIndexRoleComparison do Refused := True;
  end;
  AssertTrue('Invalid widths are refused', Refused);
  AssertEquals('No partial counts on refusal', 0, Counts.Entries);

  Key := [$80,$00,$00,$07, Ord('a'),$E4,0,$20, Ord('x'),0,
    $80,$00,$00,$09];
  SplitCompositeIndexKey(Key, [4,4,2], 4, Components, Primary);
  AssertEquals(3, Length(Components));
  AssertTrue(CompareMem(@Components[0][0], @Key[0], 4));
  AssertTrue(CompareMem(@Components[1][0], @Key[4], 4));
  AssertTrue(CompareMem(@Components[2][0], @Key[8], 2));
  AssertTrue(CompareMem(@Primary[0], @Key[10], 4));
  Refused := False;
  try
    SplitCompositeIndexKey(Key, [4,4,1], 4, Components, Primary);
  except
    on E: EIndexRoleComparison do Refused := True;
  end;
  AssertTrue('Incomplete component widths are refused', Refused);
  AssertEquals(0, Length(Components));
  AssertEquals(0, Length(Primary));
  Refused := False;
  try
    SplitCompositeIndexKey(Key, [4,0,6], 4, Components, Primary);
  except
    on E: EIndexRoleComparison do Refused := True;
  end;
  AssertTrue('Zero-width components are refused', Refused);
  AssertEquals(0, Length(Components));
  AssertEquals(0, Length(Primary));
end;

procedure TTestAHW52DataAccessInitialization.
  PrototypeExplicitPlaceIndexRoles;
type
  TRole = (roleUnknown, roleLogical, rolePrimary);
  TTestCollation = (collationUnknown, collationTestAsciiFold);
  TField = record
    TypeCode: Byte;
    Data: TBytes;
  end;
  TFields = array of TField;
  TComponent = record
    FieldIndex: Integer;
    Width: Integer;
    Role: TRole;
    HasEvidence: Boolean;
  end;
  TComponents = array of TComponent;
var
  Fields: TFields;
  Components: TComponents;
  Key: TBytes;
  Collation: TTestCollation;
  PrimaryField: Integer;

  procedure BuildTestKey(const Source: TFields; const Parts: TComponents;
    Primary: Integer; Mode: TTestCollation; out Output: TBytes);
  var
    I, J, K, Total, PrimaryCount, LogicalCount, Offset: Integer;
    B: Byte;
  begin
    Output := nil;
    if (Mode <> collationTestAsciiFold) or (Primary < 0) or
      (Primary >= Length(Source)) or (Length(Parts) < 2) or
      (Length(Parts) > 8) then
      raise ETestPlaceRoleContract.Create('Unsupported test layout.');
    Total := 0;
    PrimaryCount := 0;
    LogicalCount := 0;
    for I := 0 to High(Parts) do
    begin
      if not Parts[I].HasEvidence then
        raise ETestPlaceRoleContract.Create('Missing role evidence.');
      if (Parts[I].FieldIndex < 0) or
        (Parts[I].FieldIndex >= Length(Source)) then
        raise ETestPlaceRoleContract.Create('Invalid field.');
      if (Parts[I].Width < 1) or (Parts[I].Width > 255) or
        (Length(Source[Parts[I].FieldIndex].Data) <> Parts[I].Width) or
        (Source[Parts[I].FieldIndex].TypeCode <> 1) then
        raise ETestPlaceRoleContract.Create('Unsupported field width or type.');
      case Parts[I].Role of
        roleLogical: Inc(LogicalCount);
        rolePrimary:
          begin
            if Parts[I].FieldIndex <> Primary then
              raise ETestPlaceRoleContract.Create('Conflicting primary field.');
            Inc(PrimaryCount);
          end;
        else
          raise ETestPlaceRoleContract.Create('Unknown role.');
      end;
      for J := 0 to I - 1 do
        if (Parts[J].FieldIndex = Parts[I].FieldIndex) and
          (Parts[J].Role = Parts[I].Role) then
          raise ETestPlaceRoleContract.Create('Repeated role and field.');
      for K := 0 to Parts[I].Width - 1 do
        if Source[Parts[I].FieldIndex].Data[K] > $7F then
          raise ETestPlaceRoleContract.Create('Unsupported non-ASCII byte.');
      Inc(Total, Parts[I].Width);
    end;
    if (PrimaryCount <> 1) or (LogicalCount = 0) then
      raise ETestPlaceRoleContract.Create('Incomplete roles.');
    SetLength(Output, Total);
    Offset := 0;
    for I := 0 to High(Parts) do
      for K := 0 to Parts[I].Width - 1 do
      begin
        B := Source[Parts[I].FieldIndex].Data[K];
        if (Parts[I].Role = roleLogical) and (B >= Ord('a')) and
          (B <= Ord('z')) then
          Dec(B, Ord('a') - Ord('A'));
        Output[Offset] := B;
        Inc(Offset);
      end;
  end;

  procedure SetSource(const Value: array of Byte);
  var
    I: Integer;
  begin
    SetLength(Fields[0].Data, Length(Value));
    for I := 0 to High(Value) do
      Fields[0].Data[I] := Value[I];
  end;

  procedure CheckKey(const Expected: array of Byte);
  var
    I: Integer;
  begin
    BuildTestKey(Fields, Components, PrimaryField, Collation, Key);
    AssertEquals('Complete key width', Length(Expected), Length(Key));
    for I := 0 to High(Expected) do
      AssertEquals('Physical byte ' + IntToStr(I), Expected[I], Key[I]);
  end;

  procedure ExpectRefusal(const Reason: string);
  var
    Refused: Boolean;
  begin
    Refused := False;
    Key := [$FF, $FF];
    try
      BuildTestKey(Fields, Components, PrimaryField, Collation, Key);
    except
      on E: ETestPlaceRoleContract do Refused := True;
    end;
    AssertTrue(Reason, Refused);
    AssertEquals('No partial key after ' + Reason, 0, Length(Key));
  end;

  procedure ResetLayout;
  begin
    SetLength(Fields, 1);
    Fields[0].TypeCode := 1;
    SetSource([Ord('B'), Ord('o'), Ord('n'), Ord('n'), 0, 0]);
    SetLength(Components, 2);
    Components[0].FieldIndex := 0;
    Components[0].Width := 6;
    Components[0].Role := roleLogical;
    Components[0].HasEvidence := True;
    Components[1] := Components[0];
    Components[1].Role := rolePrimary;
    PrimaryField := 0;
    Collation := collationTestAsciiFold;
  end;

begin
  ResetLayout;
  CheckKey([$42,$4F,$4E,$4E,0,0,$42,$6F,$6E,$6E,0,0]);
  SetSource([$62,$6F,$6E,$6E,0,0]);
  CheckKey([$42,$4F,$4E,$4E,0,0,$62,$6F,$6E,$6E,0,0]);
  SetSource([$42,$6F,$6E,$6E,$20,0]);
  CheckKey([$42,$4F,$4E,$4E,$20,0,$42,$6F,$6E,$6E,$20,0]);
  SetSource([0,0,0,0,0,0]);
  CheckKey([0,0,0,0,0,0,0,0,0,0,0,0]);
  ResetLayout;
  Components[0].Role := rolePrimary;
  Components[1].Role := roleLogical;
  CheckKey([$42,$6F,$6E,$6E,0,0,$42,$4F,$4E,$4E,0,0]);
  ResetLayout;
  SetLength(Fields, 2);
  Fields[1].TypeCode := 1;
  Fields[1].Data := Copy(Fields[0].Data, 0, 6);
  Fields[1].Data[0] := Ord('z');
  SetLength(Components, 3);
  Components[2] := Components[1];
  Components[1] := Components[0];
  Components[1].FieldIndex := 1;
  CheckKey([$42,$4F,$4E,$4E,0,0,$5A,$4F,$4E,$4E,0,0,
    $42,$6F,$6E,$6E,0,0]);

  ResetLayout; Components[0].HasEvidence := False;
  ExpectRefusal('missing evidence');
  ResetLayout; Components[0].Role := roleUnknown;
  ExpectRefusal('unknown role');
  ResetLayout; SetLength(Components, 3); Components[2] := Components[0];
  ExpectRefusal('duplicate logical component');
  ResetLayout; SetLength(Components, 1);
  ExpectRefusal('incomplete component list');
  ResetLayout; Components[1].Role := roleLogical;
  ExpectRefusal('missing primary');
  ResetLayout; SetLength(Components, 3); Components[2] := Components[1];
  ExpectRefusal('multiple primary components');
  ResetLayout; Components[0].Role := rolePrimary;
  ExpectRefusal('multiple primaries without logical component');
  ResetLayout; PrimaryField := -1;
  ExpectRefusal('invalid primary field');
  ResetLayout; Components[0].FieldIndex := 1;
  ExpectRefusal('invalid source field');
  ResetLayout; Components[0].Width := 5;
  ExpectRefusal('inconsistent width');
  ResetLayout; Components[0].Width := 0;
  ExpectRefusal('zero width');
  ResetLayout; Fields[0].TypeCode := 4;
  ExpectRefusal('unsupported field type');
  ResetLayout; Collation := collationUnknown;
  ExpectRefusal('unsupported collation');
  ResetLayout; Fields[0].Data[1] := $94;
  ExpectRefusal('non-ASCII logical and primary bytes');
  ResetLayout;
  SetLength(Fields, 2);
  Fields[1].TypeCode := 1;
  Fields[1].Data := Copy(Fields[0].Data, 0, 6);
  Components[1].FieldIndex := 1;
  ExpectRefusal('primary role conflicts with selected field');
  PrimaryField := 1;
  Fields[1].Data[1] := $94;
  ExpectRefusal('non-ASCII primary byte');
end;

procedure TTestAHW52DataAccessInitialization.
  CharacterizePlaceLookupComparisonAndDatasetState;
const
  Names: array[0..3] of string = ('awd.db', 'MRG.DB', 'ndh.db', 'LOC.db');
var
  DataModule: TGenealogyDataModule;
  Query: TSQLQuery;
  Transaction: TSQLTransaction;
  DirectoryName, TableFile: string;
  BeforeData: array[0..3] of TBytes;
  AfterData: TBytes;
  Inventory: TStringList;
  Search: TSearchRec;
  Rejected: Boolean;

  function MatchCount(const Value: string): Integer;
  begin
    Query.Close;
    Query.Params.ParamByName('place').AsString := Value;
    Query.Open;
    Result := 0;
    while not Query.EOF do
    begin
      Inc(Result);
      Query.Next;
    end;
    Query.Close;
  end;

  procedure CheckPreservedState;
  begin
    AssertTrue('The existing place dataset must remain open',
      DataModule.Table13.Active);
    AssertEquals('bonn', DataModule.Table13Ort.AsString);
    AssertTrue('The existing SQLDB transaction must remain active',
      Transaction.Active);
  end;

  procedure RunCase(WithNonAscii: Boolean);
  var
    I: Integer;
    Adapter: IGenealogyDataModule;
  begin
    DirectoryName := CreateDataDirectoryFixture('TenantOne');
    DataModule := nil;
    Query := nil;
    Inventory := TStringList.Create;
    try
      TableFile := IncludeTrailingPathDelimiter(DirectoryName) + 'LOC.db';
      if WithNonAscii then
        WriteSyntheticLocValues(TableFile, ['Bonn', 'bonn', 'K'#$94'ln'])
      else
        WriteSyntheticLocValues(TableFile, ['Bonn', 'bonn', 'Bonn']);
      for I := Low(Names) to High(Names) do
        BeforeData[I] := ReadBytes(IncludeTrailingPathDelimiter(DirectoryName) +
          Names[I]);
      DataModule := TGenealogyDataModule.Create(nil);
      DataModule.InitializeDataAccess(DirectoryName);
      DataModule.Table13.Open;
      DataModule.Table13.Next;
      Transaction := TSQLTransaction(DataModule.Table13.Transaction);
      CheckPreservedState;
      Query := TSQLQuery.Create(nil);
      Query.SQLConnection := TSQLConnection(DataModule.Table13.Database);
      Query.SQLTransaction := Transaction;
      Query.ReadOnly := True;
      Query.SQL.Text := 'SELECT Ort FROM LOC.db WHERE Ort = :place';

      if WithNonAscii then
      begin
        Rejected := False;
        try
          MatchCount('Bonn');
        except
          on E: EDBParadoxUnsupportedFeature do
            Rejected := True;
        end;
        AssertTrue('A non-ASCII row must refuse the comparison', Rejected);
        CheckPreservedState;
      end
      else
      begin
        AssertEquals('Exact duplicates', 2, MatchCount('Bonn'));
        CheckPreservedState;
        AssertEquals('Different case', 1, MatchCount('bonn'));
        CheckPreservedState;
        AssertEquals('No exact match', 0, MatchCount('BONN'));
        CheckPreservedState;
        Rejected := False;
        try
          MatchCount(string(UTF8Encode(
            UnicodeString('K') + WideChar($00F6) + 'ln')));
        except
          on E: EDBParadoxUnsupportedFeature do
            Rejected := True;
        end;
        AssertTrue('A non-ASCII parameter must refuse the comparison', Rejected);
        CheckPreservedState;
        AssertEquals('ASCII lookup still works after refusal', 2,
          MatchCount('Bonn'));
        CheckPreservedState;
      end;
      FreeAndNil(Query);
      Adapter := CreateGenealogyDataModuleAdapter(DataModule);
      try
        Rejected := False;
        try
          Adapter.RenameOrt('Bonn', 'Bonn');
        except
          on E: EDataModuleWriteUnavailable do
          begin
            Rejected := Pos('ort_', E.Message) > 0;
          end;
        end;
        AssertTrue('Rename must explain the unavailable place key', Rejected);
        CheckPreservedState;
        Rejected := False;
        try
          Adapter.MergeOrt('Bonn', 'bonn');
        except
          on E: EDataModuleWriteUnavailable do
          begin
            Rejected := Pos('ort_', E.Message) > 0;
          end;
        end;
        AssertTrue('Merge must explain the unavailable place key', Rejected);
        CheckPreservedState;
      finally
        Adapter := nil;
      end;
      DataModule.CloseDataAccess;
      for I := Low(Names) to High(Names) do
      begin
        AfterData := ReadBytes(IncludeTrailingPathDelimiter(DirectoryName) +
          Names[I]);
        AssertEquals('File size: ' + Names[I], Length(BeforeData[I]),
          Length(AfterData));
        if Length(AfterData) > 0 then
          AssertTrue('File bytes: ' + Names[I],
            CompareMem(@BeforeData[I][0], @AfterData[0], Length(AfterData)));
      end;
      if FindFirst(IncludeTrailingPathDelimiter(DirectoryName) + '*',
        faAnyFile, Search) = 0 then
      try
        repeat
          if (Search.Name <> '.') and (Search.Name <> '..') then
            Inventory.Add(Search.Name);
        until FindNext(Search) <> 0;
      finally
        FindClose(Search);
      end;
      AssertEquals('Fixture inventory count', Length(Names), Inventory.Count);
      for I := Low(Names) to High(Names) do
        AssertTrue('Missing fixture entry: ' + Names[I],
          Inventory.IndexOf(Names[I]) >= 0);
    finally
      Query.Free;
      DataModule.Free;
      Inventory.Free;
      RemoveDataDirectoryFixture(DirectoryName);
    end;
  end;

begin
  Application.Initialize;
  RunCase(False);
  RunCase(True);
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
    AssertEquals(CP_UTF8, DataModule.Table37Hofname.CodePage);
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
  PreparedConfiguredTenantPreservesExistingModule;
var
  Existing, Candidate: TGenealogyDataModule;
  Owner: TComponent;
  FirstDirectory, SecondDirectory: string;
  Rejected: Boolean;
begin
  Application.Initialize;
  FirstDirectory := CreateDataDirectoryFixture('TenantOne');
  SecondDirectory := CreateDataDirectoryFixture('TenantTwo');
  Owner := TComponent.Create(nil);
  Existing := nil;
  Candidate := nil;
  try
    Existing := TGenealogyDataModule.PrepareConfiguredTenant(Owner, FirstDirectory);
    Existing.Table37.Open;
    AssertEquals('TenantOne', Existing.Table37Hofname.AsString);
    AssertTrue(DeleteFile(IncludeTrailingPathDelimiter(SecondDirectory) + 'MRG.DB'));
    Rejected := False;
    try
      Candidate := TGenealogyDataModule.PrepareConfiguredTenant(Owner, SecondDirectory);
    except
      on E: EFOpenError do Rejected := True;
    end;
    AssertTrue('Missing required table must reject the candidate.', Rejected);
    AssertTrue(Candidate = nil);
    AssertEquals('A failed candidate must be released.', 1, Owner.ComponentCount);
    AssertTrue(Existing.Table37.Active);
    AssertEquals('TenantOne', Existing.Table37Hofname.AsString);
    WriteSyntheticTable(IncludeTrailingPathDelimiter(SecondDirectory) + 'MRG.DB', '');
    Candidate := TGenealogyDataModule.PrepareConfiguredTenant(Owner, SecondDirectory);
    Candidate.Table37.Open;
    AssertEquals('TenantTwo', Candidate.Table37Hofname.AsString);
    AssertEquals('TenantOne', Existing.Table37Hofname.AsString);
    AssertTrue(Candidate.Table37.ReadOnly);
  finally
    Candidate.Free;
    Existing.Free;
    Owner.Free;
    RemoveDataDirectoryFixture(FirstDirectory);
    RemoveDataDirectoryFixture(SecondDirectory);
  end;
end;

procedure TTestAHW52DataAccessInitialization.
  CheckedConfiguredCandidateRejectsInvalidTables;
var
  Existing, Candidate: TGenealogyDataModule;
  Owner: TComponent;
  FirstDirectory, SecondDirectory, AwdFile, MrgFile: string;
  AwdBefore, MrgBefore, AfterData: TBytes;
  Rejected: Boolean;
begin
  Application.Initialize;
  FirstDirectory := CreateDataDirectoryFixture('TenantOne');
  SecondDirectory := CreateDataDirectoryFixture('TenantTwo');
  AwdFile := IncludeTrailingPathDelimiter(SecondDirectory) + 'awd.db';
  MrgFile := IncludeTrailingPathDelimiter(SecondDirectory) + 'MRG.DB';
  Owner := TComponent.Create(nil);
  Existing := nil;
  Candidate := nil;
  try
    Existing := TGenealogyDataModule.PrepareConfiguredTenant(Owner, FirstDirectory);
    Existing.Table37.Open;
    Rejected := False;
    try
      Candidate := TGenealogyDataModule.PrepareConfiguredTenantWithTableCheck(
        Owner, SecondDirectory);
    except
      on E: EDBParadoxFileReadError do Rejected := True;
    end;
    AssertTrue('The empty person table must be rejected.', Rejected);
    AssertTrue(Candidate = nil);
    AssertEquals('The failed candidate must be released.', 1, Owner.ComponentCount);
    AssertEquals('TenantOne', Existing.Table37Hofname.AsString);
    WriteSyntheticTable(AwdFile, 'Person');
    AwdBefore := ReadBytes(AwdFile);
    Rejected := False;
    try
      Candidate := TGenealogyDataModule.PrepareConfiguredTenantWithTableCheck(
        Owner, SecondDirectory);
    except
      on E: EDBParadoxFileReadError do Rejected := True;
    end;
    AssertTrue('The empty marriage table must be rejected.', Rejected);
    AssertTrue(Candidate = nil);
    AssertEquals('The failed candidate must be released.', 1, Owner.ComponentCount);
    AssertTrue(Existing.Table37.Active);
    AssertEquals('TenantOne', Existing.Table37Hofname.AsString);
    AfterData := ReadBytes(AwdFile);
    AssertEquals(Length(AwdBefore), Length(AfterData));
    AssertTrue(CompareMem(@AwdBefore[0], @AfterData[0], Length(AwdBefore)));

    WriteSyntheticTable(MrgFile, 'Marriage');
    MrgBefore := ReadBytes(MrgFile);
    Candidate := TGenealogyDataModule.PrepareConfiguredTenantWithTableCheck(
      Owner, SecondDirectory);
    AssertFalse(Candidate.Table17.Active);
    AssertFalse(Candidate.Table18.Active);
    AssertTrue(Candidate.Table17.ReadOnly);
    AssertFalse(Candidate.Table17.Transaction.Active);
    AssertFalse(Candidate.Table17.Database.Connected);
    Candidate.Table37.Open;
    AssertEquals('TenantTwo', Candidate.Table37Hofname.AsString);
    AssertEquals('TenantOne', Existing.Table37Hofname.AsString);
    Candidate.Free;
    Candidate := nil;
    AfterData := ReadBytes(AwdFile);
    AssertEquals(Length(AwdBefore), Length(AfterData));
    AssertTrue(CompareMem(@AwdBefore[0], @AfterData[0], Length(AwdBefore)));
    AfterData := ReadBytes(MrgFile);
    AssertEquals(Length(MrgBefore), Length(AfterData));
    AssertTrue(CompareMem(@MrgBefore[0], @AfterData[0], Length(MrgBefore)));
    AssertFalse(FileExists(AwdFile + '.dbparadox.lock'));
    AssertFalse(FileExists(MrgFile + '.dbparadox.lock'));
  finally
    Candidate.Free;
    Existing.Free;
    Owner.Free;
    RemoveDataDirectoryFixture(FirstDirectory);
    RemoveDataDirectoryFixture(SecondDirectory);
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
    Source.First;
    AssertFalse(Source.EOF);

    DataModule.InitializeDataAccess(SecondDirectory);
    AssertTrue(DataModule.Table16 = OriginalTable);
    AssertFalse(OriginalTable.Active);
    AssertEquals(ExpandFileName(SecondDirectory),
      OriginalTable.Database.DatabaseName);
    OriginalTable.Open;
    AssertEquals('TenantTwo', OriginalTable.FieldByName('Hofname').AsString);
    Rejected := False;
    try
      Source.EOF;
    except
      on EUnit18ExportSourceUnavailable do Rejected := True;
    end;
    AssertTrue('An in-flight export must reject a reinitialized data module.',
      Rejected);
    Source := nil;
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
  SamePathParadoxTableReplacementDuringSave;
const
  Names: array[0..2] of string = ('MRG.DB', 'awd.db', 'ndh.db');
var
  DataModule, PreviousModule: TGenealogyDataModule;
  OriginalTable: TSQLTable;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Factory: IUnit18ExportSourceFactory;
  Dialog: TParadoxReplacementDialog;
  DialogInterface: IUnit18SaveDialog;
  Writer: TParadoxCollectingWriter;
  WriterInterface: IUnit18TextWriterFactory;
  Directories: array[0..1] of string;
  BeforeData: array[0..1, 0..2] of TBytes;
  AfterData: TBytes;
  Search: TSearchRec;
  Inventory: TStringList;
  OriginalFile: string;
  I, J, Scenario: Integer;

  procedure CheckBytes(const Expected: TBytes; const FileName: string);
  begin
    AfterData := ReadBytes(FileName);
    AssertEquals('Synthetic file size changed.', Length(Expected),
      Length(AfterData));
    if Length(Expected) > 0 then
      AssertTrue('Synthetic file bytes changed.',
        CompareMem(@Expected[0], @AfterData[0], Length(Expected)));
  end;

  procedure CheckInventory(const Directory: string);
  var
    Entry: Integer;
  begin
    Inventory.Clear;
    if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
      Search) = 0 then
    try
      repeat
        if (Search.Name <> '.') and (Search.Name <> '..') then
          Inventory.Add(Search.Name);
      until FindNext(Search) <> 0;
    finally
      FindClose(Search);
    end;
    AssertEquals('Unexpected files or locks in synthetic directory.', 3,
      Inventory.Count);
    for Entry := 0 to 2 do
      AssertTrue('Missing synthetic file ' + Names[Entry],
        Inventory.IndexOf(Names[Entry]) >= 0);
  end;

begin
  Application.Initialize;
  Directories[0] := CreateDataDirectoryFixture('TenantOne');
  Directories[1] := CreateDataDirectoryFixture('TenantTwo');
  OriginalFile := IncludeTrailingPathDelimiter(Directories[0]) + 'original.db';
  DataModule := nil;
  Factory := nil;
  DialogInterface := nil;
  WriterInterface := nil;
  Inventory := TStringList.Create;
  PreviousModule := DataModule2;
  try
    WriteSyntheticExportTable(
      IncludeTrailingPathDelimiter(Directories[0]) + 'ndh.db', '101', 'Original');
    WriteSyntheticExportTable(
      IncludeTrailingPathDelimiter(Directories[1]) + 'ndh.db', '202', 'Replacement');
    for I := 0 to 1 do
    begin
      CheckInventory(Directories[I]);
      for J := 0 to 2 do
        BeforeData[I, J] := ReadBytes(
          IncludeTrailingPathDelimiter(Directories[I]) + Names[J]);
    end;
    DataModule := CreateReinitializationTestModule;
    DataModule.InitializeDataAccess(Directories[0]);
    OriginalTable := DataModule.Table16;
    Connection := TDBParadoxConnection(OriginalTable.Database);
    Transaction := TSQLTransaction(OriginalTable.Transaction);
    OriginalTable.Open;
    AssertEquals('Original', OriginalTable.FieldByName('Name').AsString);
    DataModule2 := DataModule;
    for Scenario := 0 to 1 do
    begin
      Factory := TUnit18GlobalDataSetExportSourceFactory.Create;
      Dialog := TParadoxReplacementDialog.Create;
      DialogInterface := Dialog;
      Dialog.DataSet := OriginalTable;
      Dialog.Connection := Connection;
      Dialog.Transaction := Transaction;
      Dialog.TargetFile := IncludeTrailingPathDelimiter(Directories[0]) + 'ndh.db';
      Dialog.ReplacementFile := IncludeTrailingPathDelimiter(Directories[1]) + 'ndh.db';
      Dialog.OriginalFile := OriginalFile;
      Dialog.FileName := 'synthetic.txt';
      Dialog.Accepted := Scenario = 0;
      Writer := TParadoxCollectingWriter.Create;
      WriterInterface := Writer;
      if Scenario = 0 then
      begin
        AssertTrue(RunUnit18SaveWorkflow(DialogInterface, Factory,
          WriterInterface, @PreserveSyntheticExportDate));
        AssertEquals(1, Writer.CreateCount);
        AssertEquals(3, Writer.Lines.Count);
        AssertTrue('The replacement row was exported.',
          Pos('Replacement', Writer.Lines[2]) > 0);
      end
      else
      begin
        AssertFalse(RunUnit18SaveWorkflow(DialogInterface, Factory,
          WriterInterface, @PreserveSyntheticExportDate));
        AssertEquals(0, Writer.CreateCount);
        AssertEquals('Replacement', OriginalTable.FieldByName('Name').AsString);
      end;
      AssertTrue((DataModule2 = DataModule) and
        (DataModule.Table16 = OriginalTable) and
        (OriginalTable.Database = Connection) and
        (OriginalTable.Transaction = Transaction));
      AssertEquals(ExpandFileName(Directories[0]), Connection.DatabaseName);
      WriterInterface := nil;
      DialogInterface := nil;
      Factory := nil;
      OriginalTable.Close;
      if Transaction.Active then Transaction.Commit;
      Connection.Connected := False;
      CheckBytes(BeforeData[0, 2], OriginalFile);
      CheckBytes(BeforeData[1, 2],
        IncludeTrailingPathDelimiter(Directories[0]) + 'ndh.db');
      AssertFalse(FileExists(IncludeTrailingPathDelimiter(Directories[0]) +
        'ndh.db.dbparadox.lock'));
      AssertTrue(RenameFile(IncludeTrailingPathDelimiter(Directories[0]) +
        'ndh.db', IncludeTrailingPathDelimiter(Directories[1]) + 'ndh.db'));
      AssertTrue(RenameFile(OriginalFile,
        IncludeTrailingPathDelimiter(Directories[0]) + 'ndh.db'));
      for I := 0 to 1 do
      begin
        CheckInventory(Directories[I]);
        for J := 0 to 2 do
          CheckBytes(BeforeData[I, J],
            IncludeTrailingPathDelimiter(Directories[I]) + Names[J]);
      end;
      Connection.Connected := True;
      OriginalTable.Open;
      AssertEquals('Original', OriginalTable.FieldByName('Name').AsString);
    end;
    DataModule.CloseDataAccess;
    for I := 0 to 1 do
    begin
      CheckInventory(Directories[I]);
      for J := 0 to 2 do
        CheckBytes(BeforeData[I, J],
          IncludeTrailingPathDelimiter(Directories[I]) + Names[J]);
    end;
  finally
    DataModule2 := PreviousModule;
    WriterInterface := nil;
    DialogInterface := nil;
    Factory := nil;
    DataModule.Free;
    Inventory.Free;
    if FileExists(OriginalFile) and not DeleteFile(OriginalFile) then
      raise Exception.Create('Could not remove retained synthetic table.');
    RemoveDataDirectoryFixture(Directories[1]);
    RemoveDataDirectoryFixture(Directories[0]);
  end;
end;

procedure TTestAHW52DataAccessInitialization.
  CharacterizeOpenParadoxTableReplacement;
const
  Names: array[0..2] of string = ('MRG.DB', 'awd.db', 'ndh.db');
var
  DataModule, PreviousModule: TGenealogyDataModule;
  OriginalTable, FreshTable: TSQLTable;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Factory: IUnit18ExportSourceFactory;
  Source: IUnit18ExportSource;
  Directories: array[0..1] of string;
  BeforeData: array[0..1, 0..2] of TBytes;
  AfterData: TBytes;
  TargetFile, ReplacementFile, OriginalFile: string;
  OriginalMoved, ReplacementMoved: Boolean;
  FirstError, SecondError, I, J: Integer;
  ActiveName, SourceName, FreshName, FreshError: string;
  Search: TSearchRec;
  Inventory: TStringList;

  procedure CheckInventoryAndBytes(const Directory: string; Index: Integer);
  var
    Entry: Integer;
  begin
    Inventory.Clear;
    if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
      Search) = 0 then
    try
      repeat
        if (Search.Name <> '.') and (Search.Name <> '..') then
          Inventory.Add(Search.Name);
      until FindNext(Search) <> 0;
    finally
      FindClose(Search);
    end;
    AssertEquals('Unexpected files or locks in synthetic directory.', 3,
      Inventory.Count);
    for Entry := 0 to 2 do
    begin
      AssertTrue('Missing synthetic file ' + Names[Entry],
        Inventory.IndexOf(Names[Entry]) >= 0);
      AfterData := ReadBytes(IncludeTrailingPathDelimiter(Directory) +
        Names[Entry]);
      AssertEquals('Synthetic file size changed.',
        Length(BeforeData[Index, Entry]), Length(AfterData));
      if Length(AfterData) > 0 then
        AssertTrue('Synthetic file bytes changed.',
          CompareMem(@BeforeData[Index, Entry][0], @AfterData[0],
            Length(AfterData)));
    end;
  end;

begin
  Application.Initialize;
  Directories[0] := CreateDataDirectoryFixture('TenantOne');
  Directories[1] := CreateDataDirectoryFixture('TenantTwo');
  TargetFile := IncludeTrailingPathDelimiter(Directories[0]) + 'ndh.db';
  ReplacementFile := IncludeTrailingPathDelimiter(Directories[1]) + 'ndh.db';
  OriginalFile := IncludeTrailingPathDelimiter(Directories[0]) + 'original.db';
  DataModule := nil;
  FreshTable := nil;
  Factory := nil;
  Source := nil;
  Inventory := TStringList.Create;
  PreviousModule := DataModule2;
  OriginalMoved := False;
  ReplacementMoved := False;
  FirstError := 0;
  SecondError := 0;
  try
    WriteSyntheticExportTable(TargetFile, '101', 'Original');
    WriteSyntheticExportTable(ReplacementFile, '202', 'Replacement');
    for I := 0 to 1 do
      for J := 0 to 2 do
        BeforeData[I, J] := ReadBytes(
          IncludeTrailingPathDelimiter(Directories[I]) + Names[J]);
    for I := 0 to 1 do
      CheckInventoryAndBytes(Directories[I], I);
    DataModule := CreateReinitializationTestModule;
    DataModule.InitializeDataAccess(Directories[0]);
    OriginalTable := DataModule.Table16;
    Connection := TDBParadoxConnection(OriginalTable.Database);
    Transaction := TSQLTransaction(OriginalTable.Transaction);
    OriginalTable.Open;
    AssertEquals('Original', OriginalTable.FieldByName('Name').AsString);
    DataModule2 := DataModule;
    Factory := TUnit18GlobalDataSetExportSourceFactory.Create;

    OriginalMoved := RenameFile(TargetFile, OriginalFile);
    if not OriginalMoved then
      FirstError := GetLastOSError
    else
    begin
      ReplacementMoved := RenameFile(ReplacementFile, TargetFile);
      if not ReplacementMoved then
        SecondError := GetLastOSError;
    end;

    OriginalTable.First;
    ActiveName := OriginalTable.FieldByName('Name').AsString;
    AssertTrue('Unexpected active dataset row.',
      (ActiveName = 'Original') or (ActiveName = 'Replacement'));
    Source := Factory.CreateSource;
    Source.First;
    SourceName := Source.CurrentRow.Name;
    AssertEquals('The factory source follows the active dataset.',
      ActiveName, SourceName);
    Source := nil;
    FreshName := '';
    FreshError := '';
    if FileExists(TargetFile) then
    begin
      FreshTable := TSQLTable.Create(nil);
      try
        FreshTable.Database := Connection;
        FreshTable.Transaction := Transaction;
        FreshTable.TableName := 'ndh.db';
        try
          FreshTable.Open;
          FreshName := FreshTable.FieldByName('Name').AsString;
          AssertTrue('Unexpected fresh dataset row.',
            (FreshName = 'Original') or (FreshName = 'Replacement'));
        except
          on E: EDatabaseError do FreshError := E.ClassName;
        end;
      finally
        FreeAndNil(FreshTable);
      end;
    end;
    WriteLn(StdErr, 'Open Paradox replacement: original_moved=', OriginalMoved,
      ' first_error=', FirstError, ' replacement_moved=', ReplacementMoved,
      ' second_error=', SecondError, ' active=', ActiveName,
      ' source=', SourceName, ' fresh=', FreshName, ' fresh_error=', FreshError);
    AssertTrue((DataModule2 = DataModule) and (DataModule.Table16 = OriginalTable)
      and (OriginalTable.Database = Connection) and
      (OriginalTable.Transaction = Transaction) and OriginalTable.Active);
    AssertEquals(ExpandFileName(Directories[0]), Connection.DatabaseName);

    Factory := nil;
    DataModule.CloseDataAccess;
    if ReplacementMoved then
      AssertTrue('Could not restore synthetic replacement.',
        RenameFile(TargetFile, ReplacementFile));
    if OriginalMoved then
      AssertTrue('Could not restore synthetic original.',
        RenameFile(OriginalFile, TargetFile));
    for I := 0 to 1 do
      CheckInventoryAndBytes(Directories[I], I);
  finally
    DataModule2 := PreviousModule;
    Source := nil;
    Factory := nil;
    FreshTable.Free;
    DataModule.Free;
    Inventory.Free;
    if FileExists(OriginalFile) and not DeleteFile(OriginalFile) then
      raise Exception.Create('Could not remove retained synthetic table.');
    RemoveDataDirectoryFixture(Directories[1]);
    RemoveDataDirectoryFixture(Directories[0]);
  end;
end;

procedure TTestAHW52DataAccessInitialization.
  CharacterizeMultiBlockParadoxReplacement;
const
  Names: array[0..2] of string = ('MRG.DB', 'awd.db', 'ndh.db');
  RowCount = 12;
var
  DataModule, BaselineModule, PreviousModule: TGenealogyDataModule;
  OriginalTable, FreshTable: TSQLTable;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Factory: IUnit18ExportSourceFactory;
  Source: IUnit18ExportSource;
  Directories: array[0..1] of string;
  BeforeData: array[0..1, 0..2] of TBytes;
  AfterData: TBytes;
  TargetFile, ReplacementFile, OriginalFile: string;
  OriginalMoved, ReplacementMoved: Boolean;
  FirstError, SecondError, I, J: Integer;
  ActiveError, SourceError, FreshError: string;
  Search: TSearchRec;
  Inventory, ActiveRows, SourceRows, FreshRows: TStringList;

  procedure CheckInventoryAndBytes(const Directory: string; Index: Integer);
  var
    Entry: Integer;
  begin
    Inventory.Clear;
    if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
      Search) = 0 then
    try
      repeat
        if (Search.Name <> '.') and (Search.Name <> '..') then
          Inventory.Add(Search.Name);
      until FindNext(Search) <> 0;
    finally
      FindClose(Search);
    end;
    AssertEquals('Unexpected files or locks in synthetic directory.', 3,
      Inventory.Count);
    for Entry := 0 to 2 do
    begin
      AssertTrue('Missing synthetic file ' + Names[Entry],
        Inventory.IndexOf(Names[Entry]) >= 0);
      AfterData := ReadBytes(IncludeTrailingPathDelimiter(Directory) +
        Names[Entry]);
      AssertEquals('Synthetic file size changed.',
        Length(BeforeData[Index, Entry]), Length(AfterData));
      if Length(AfterData) > 0 then
        AssertTrue('Synthetic file bytes changed.',
          CompareMem(@BeforeData[Index, Entry][0], @AfterData[0],
            Length(AfterData)));
    end;
  end;

  procedure CheckBaseline(const Directory, Prefix: string);
  var
    RowIndex: Integer;
  begin
    BaselineModule := CreateReinitializationTestModule;
    try
      BaselineModule.InitializeDataAccess(Directory);
      BaselineModule.Table16.Open;
      RowIndex := 0;
      while not BaselineModule.Table16.EOF do
      begin
        Inc(RowIndex);
        AssertTrue('Too many baseline rows.', RowIndex <= RowCount);
        AssertEquals(Prefix + Format('%.2d', [RowIndex]),
          BaselineModule.Table16.FieldByName('Name').AsString);
        BaselineModule.Table16.Next;
      end;
      AssertEquals(RowCount, RowIndex);
    finally
      FreeAndNil(BaselineModule);
    end;
  end;

  procedure CheckRows(Rows: TStringList; const ErrorName: string);
  var
    RowIndex: Integer;
    Suffix: string;
  begin
    AssertTrue('Too many synthetic rows.', Rows.Count <= RowCount);
    for RowIndex := 0 to Rows.Count - 1 do
    begin
      Suffix := Format('%.2d', [RowIndex + 1]);
      AssertTrue('Unexpected synthetic row at position ' + Suffix,
        (Rows[RowIndex] = 'A' + Suffix) or (Rows[RowIndex] = 'B' + Suffix));
    end;
    if ErrorName = '' then AssertEquals(RowCount, Rows.Count);
  end;

begin
  Application.Initialize;
  Directories[0] := CreateDataDirectoryFixture('TenantOne');
  Directories[1] := CreateDataDirectoryFixture('TenantTwo');
  TargetFile := IncludeTrailingPathDelimiter(Directories[0]) + 'ndh.db';
  ReplacementFile := IncludeTrailingPathDelimiter(Directories[1]) + 'ndh.db';
  OriginalFile := IncludeTrailingPathDelimiter(Directories[0]) + 'original.db';
  DataModule := nil;
  BaselineModule := nil;
  FreshTable := nil;
  Factory := nil;
  Source := nil;
  Inventory := TStringList.Create;
  ActiveRows := TStringList.Create;
  SourceRows := TStringList.Create;
  FreshRows := TStringList.Create;
  PreviousModule := DataModule2;
  OriginalMoved := False;
  ReplacementMoved := False;
  FirstError := 0;
  SecondError := 0;
  ActiveError := '';
  SourceError := '';
  FreshError := '';
  try
    WriteSyntheticMultiBlockExportTable(TargetFile, 'A');
    WriteSyntheticMultiBlockExportTable(ReplacementFile, 'B');
    for I := 0 to 1 do
      for J := 0 to 2 do
        BeforeData[I, J] := ReadBytes(
          IncludeTrailingPathDelimiter(Directories[I]) + Names[J]);
    for I := 0 to 1 do
      CheckInventoryAndBytes(Directories[I], I);
    CheckBaseline(Directories[0], 'A');
    CheckBaseline(Directories[1], 'B');
    DataModule := CreateReinitializationTestModule;
    DataModule.InitializeDataAccess(Directories[0]);
    OriginalTable := DataModule.Table16;
    Connection := TDBParadoxConnection(OriginalTable.Database);
    Transaction := TSQLTransaction(OriginalTable.Transaction);
    OriginalTable.Open;
    AssertEquals('A01', OriginalTable.FieldByName('Name').AsString);
    ActiveRows.Add(OriginalTable.FieldByName('Name').AsString);
    DataModule2 := DataModule;
    Factory := TUnit18GlobalDataSetExportSourceFactory.Create;

    OriginalMoved := RenameFile(TargetFile, OriginalFile);
    if not OriginalMoved then
      FirstError := GetLastOSError
    else
    begin
      ReplacementMoved := RenameFile(ReplacementFile, TargetFile);
      if not ReplacementMoved then
        SecondError := GetLastOSError;
    end;
    try
      OriginalTable.Next;
      while not OriginalTable.EOF do
      begin
        AssertTrue('Active dataset did not terminate.', ActiveRows.Count < RowCount);
        ActiveRows.Add(OriginalTable.FieldByName('Name').AsString);
        OriginalTable.Next;
      end;
    except
      on E: EDatabaseError do ActiveError := E.ClassName;
    end;
    try
      Source := Factory.CreateSource;
      Source.First;
      while not Source.EOF do
      begin
        AssertTrue('Export source did not terminate.', SourceRows.Count < RowCount);
        SourceRows.Add(Source.CurrentRow.Name);
        Source.Next;
      end;
    except
      on E: EDatabaseError do SourceError := E.ClassName;
    end;
    Source := nil;
    if FileExists(TargetFile) then
    begin
      FreshTable := TSQLTable.Create(nil);
      try
        FreshTable.Database := Connection;
        FreshTable.Transaction := Transaction;
        FreshTable.TableName := 'ndh.db';
        try
          FreshTable.Open;
          while not FreshTable.EOF do
          begin
            AssertTrue('Fresh dataset did not terminate.', FreshRows.Count < RowCount);
            FreshRows.Add(FreshTable.FieldByName('Name').AsString);
            FreshTable.Next;
          end;
        except
          on E: EDatabaseError do FreshError := E.ClassName;
        end;
      finally
        FreeAndNil(FreshTable);
      end;
    end
    else
      FreshError := 'NoTarget';
    CheckRows(ActiveRows, ActiveError);
    CheckRows(SourceRows, SourceError);
    CheckRows(FreshRows, FreshError);
    WriteLn(StdErr, 'Multi-block replacement: original_moved=', OriginalMoved,
      ' first_error=', FirstError, ' replacement_moved=', ReplacementMoved,
      ' second_error=', SecondError, ' active=', ActiveRows.CommaText,
      ' active_error=', ActiveError, ' source=', SourceRows.CommaText,
      ' source_error=', SourceError, ' fresh=', FreshRows.CommaText,
      ' fresh_error=', FreshError);
    AssertTrue((DataModule2 = DataModule) and (DataModule.Table16 = OriginalTable)
      and (OriginalTable.Database = Connection) and
      (OriginalTable.Transaction = Transaction) and OriginalTable.Active);
    AssertEquals(ExpandFileName(Directories[0]), Connection.DatabaseName);

    Factory := nil;
    DataModule.CloseDataAccess;
    if ReplacementMoved then
      AssertTrue('Could not restore synthetic replacement.',
        RenameFile(TargetFile, ReplacementFile));
    if OriginalMoved then
      AssertTrue('Could not restore synthetic original.',
        RenameFile(OriginalFile, TargetFile));
    for I := 0 to 1 do
      CheckInventoryAndBytes(Directories[I], I);
  finally
    DataModule2 := PreviousModule;
    Source := nil;
    Factory := nil;
    FreshTable.Free;
    BaselineModule.Free;
    DataModule.Free;
    Inventory.Free;
    ActiveRows.Free;
    SourceRows.Free;
    FreshRows.Free;
    if FileExists(OriginalFile) and not DeleteFile(OriginalFile) then
      raise Exception.Create('Could not remove retained synthetic table.');
    RemoveDataDirectoryFixture(Directories[1]);
    RemoveDataDirectoryFixture(Directories[0]);
  end;
end;

procedure TTestAHW52DataAccessInitialization.
  CharacterizeCrossTableReplacementBetweenOpens;
const
  Names: array[0..3] of string = ('MRG.DB', 'awd.db', 'ndh.db', 'second.db');
var
  DataModule, BaselineModule: TGenealogyDataModule;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Directories: array[0..1] of string;
  BeforeData: array[0..1, 0..3] of TBytes;
  AfterData: TBytes;
  TargetFile, ReplacementFile, OriginalFile: string;
  OriginalMoved, ReplacementMoved: Boolean;
  FirstError, SecondError, I, J: Integer;
  FirstValue, SecondValue, OpenError: string;
  Search: TSearchRec;
  Inventory: TStringList;

  procedure CheckInventoryAndBytes(const Directory: string; Index: Integer);
  var
    Entry: Integer;
  begin
    Inventory.Clear;
    if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
      Search) = 0 then
    try
      repeat
        if (Search.Name <> '.') and (Search.Name <> '..') then
          Inventory.Add(Search.Name);
      until FindNext(Search) <> 0;
    finally
      FindClose(Search);
    end;
    AssertEquals('Unexpected files or locks in synthetic directory.', 4,
      Inventory.Count);
    for Entry := 0 to 3 do
    begin
      AssertTrue('Missing synthetic file ' + Names[Entry],
        Inventory.IndexOf(Names[Entry]) >= 0);
      AfterData := ReadBytes(IncludeTrailingPathDelimiter(Directory) +
        Names[Entry]);
      AssertEquals('Synthetic file size changed.',
        Length(BeforeData[Index, Entry]), Length(AfterData));
      if Length(AfterData) > 0 then
        AssertTrue('Synthetic file bytes changed.',
          CompareMem(@BeforeData[Index, Entry][0], @AfterData[0],
            Length(AfterData)));
    end;
  end;

  procedure CheckBaseline(const Directory, Prefix: string);
  begin
    BaselineModule := CreateReinitializationTestModule;
    try
      BaselineModule.Table37.TableName := 'second.db';
      BaselineModule.InitializeDataAccess(Directory);
      BaselineModule.Table16.Open;
      BaselineModule.Table37.Open;
      AssertEquals(Prefix + '-first',
        BaselineModule.Table16.FieldByName('Hofname').AsString);
      AssertEquals(Prefix + '-second',
        BaselineModule.Table37.FieldByName('Hofname').AsString);
    finally
      FreeAndNil(BaselineModule);
    end;
  end;

begin
  Application.Initialize;
  Directories[0] := CreateDataDirectoryFixture('A-first');
  Directories[1] := CreateDataDirectoryFixture('B-first');
  TargetFile := IncludeTrailingPathDelimiter(Directories[0]) + 'second.db';
  ReplacementFile := IncludeTrailingPathDelimiter(Directories[1]) + 'second.db';
  OriginalFile := IncludeTrailingPathDelimiter(Directories[0]) + 'original.db';
  DataModule := nil;
  BaselineModule := nil;
  Inventory := TStringList.Create;
  OriginalMoved := False;
  ReplacementMoved := False;
  FirstError := 0;
  SecondError := 0;
  SecondValue := '';
  OpenError := '';
  try
    WriteSyntheticTable(TargetFile, 'A-second');
    WriteSyntheticTable(ReplacementFile, 'B-second');
    for I := 0 to 1 do
      for J := 0 to 3 do
        BeforeData[I, J] := ReadBytes(
          IncludeTrailingPathDelimiter(Directories[I]) + Names[J]);
    for I := 0 to 1 do
      CheckInventoryAndBytes(Directories[I], I);
    CheckBaseline(Directories[0], 'A');
    CheckBaseline(Directories[1], 'B');

    DataModule := CreateReinitializationTestModule;
    DataModule.Table37.TableName := 'second.db';
    DataModule.InitializeDataAccess(Directories[0]);
    DataModule.Table16.Open;
    Connection := TDBParadoxConnection(DataModule.Table16.Database);
    Transaction := TSQLTransaction(DataModule.Table16.Transaction);
    AssertTrue((DataModule.Table37.Database = Connection) and
      (DataModule.Table37.Transaction = Transaction));
    FirstValue := DataModule.Table16.FieldByName('Hofname').AsString;
    AssertEquals('A-first', FirstValue);
    AssertFalse(DataModule.Table37.Active);

    OriginalMoved := RenameFile(TargetFile, OriginalFile);
    if not OriginalMoved then
      FirstError := GetLastOSError
    else
    begin
      ReplacementMoved := RenameFile(ReplacementFile, TargetFile);
      if not ReplacementMoved then
        SecondError := GetLastOSError;
    end;
    if FileExists(TargetFile) then
    begin
      try
        DataModule.Table37.Open;
        SecondValue := DataModule.Table37.FieldByName('Hofname').AsString;
        AssertTrue('Unexpected synthetic second-table value.',
          (SecondValue = 'A-second') or (SecondValue = 'B-second'));
      except
        on E: EDatabaseError do OpenError := E.ClassName;
      end;
    end
    else
      OpenError := 'NoTarget';
    AssertTrue(DataModule.Table16.Active);
    AssertEquals('A-first', DataModule.Table16.FieldByName('Hofname').AsString);
    AssertTrue((DataModule.Table16.Database = Connection) and
      (DataModule.Table16.Transaction = Transaction) and
      (DataModule.Table37.Database = Connection) and
      (DataModule.Table37.Transaction = Transaction));
    AssertEquals(ExpandFileName(Directories[0]), Connection.DatabaseName);
    WriteLn(StdErr, 'Cross-table replacement: original_moved=', OriginalMoved,
      ' first_error=', FirstError, ' replacement_moved=', ReplacementMoved,
      ' second_error=', SecondError, ' first=', FirstValue,
      ' second=', SecondValue, ' open_error=', OpenError);

    DataModule.CloseDataAccess;
    if ReplacementMoved then
      AssertTrue('Could not restore synthetic replacement.',
        RenameFile(TargetFile, ReplacementFile));
    if OriginalMoved then
      AssertTrue('Could not restore synthetic original.',
        RenameFile(OriginalFile, TargetFile));
    for I := 0 to 1 do
      CheckInventoryAndBytes(Directories[I], I);
  finally
    BaselineModule.Free;
    DataModule.Free;
    Inventory.Free;
    if FileExists(OriginalFile) and not DeleteFile(OriginalFile) then
      raise Exception.Create('Could not remove retained synthetic table.');
    for I := 0 to 1 do
    begin
      TargetFile := IncludeTrailingPathDelimiter(Directories[I]) + 'second.db';
      if FileExists(TargetFile) and not DeleteFile(TargetFile) then
        raise Exception.Create('Could not remove synthetic second table.');
      RemoveDataDirectoryFixture(Directories[I]);
    end;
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
