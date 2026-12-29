unit tst_AHW52_MarriagePairDataModuleAdapterTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  fpcunit, testregistry, AHNDatenmodul, GenealogyDataModuleAccess,
  DBParadoxConnection, SQLite3Conn, SQLDB;

type
  TTestAHW52MarriagePairDataModuleAdapter = class(TTestCase)
  private
    FConnection: TSQLite3Connection;
    FDataModule: TDataModule2;
    FDataModuleInterface: IGenealogyDataModule;
    FSetupQuery: TSQLQuery;
    FTransaction: TSQLTransaction;
    FParadoxConnection: TDBParadoxConnection;
    FParadoxTransaction: TSQLTransaction;
    FParadoxDirectory: string;
    function CountPersistedRows: Integer;
    procedure CreateTableSchema;
    procedure PrepareSyntheticParadoxDataModule;
    procedure CloseSyntheticParadoxDataModule;
    procedure CallListOperation(const OperationIndex: Integer;
      const OldValue, NewValue: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestCommitsTwoReciprocalRowsWithAllDetails;
    procedure TestParadoxOperationPreservesOpenTableAndTransaction;
    procedure TestParadoxOperationFailurePreservesSourceTransaction;
    procedure TestSecondInsertFailureRollsBackFirstRow;
    procedure TestRejectsActiveTransactionWithoutEndingIt;
    procedure TestRejectsOpenTableWithoutEndingTransaction;
    procedure TestRejectsNonBrowseTableState;
    procedure TestRejectsSelfPairBeforeStartingTransaction;
    procedure TestRejectsMissingRequiredField;
    procedure TestRejectsReadOnlyTableWithoutEndingTransaction;
    procedure TestListOperationsRefuseWithoutChangingData;
    procedure TestListOperationsRejectBlankValues;
    procedure TestMergeRejectsSameValue;
    procedure TestRenameSameValuePassesArgumentValidation;
    procedure TestMarriageEditMirrorsAndRejectsStaleData;
    procedure TestMarriageEditRejectsAmbiguousPair;
    procedure TestMarriageEditRollsBackWhenReverseUpdateFails;
    procedure TestMarriageEditCreatesCanonicalMainRowFromLegacyMirror;
  end;

procedure CreateSyntheticMarriageFamily(const DirectoryName: string;
  const APersonNumber: string = '303'; const APartnerNumber: string = '404');
procedure WriteSyntheticEmptyMarriageFamily(const DirectoryName: string);

implementation

uses
  Classes, cmp_SQLTable, DB, DBParadoxRecordEncoder, DBParadoxTableFileBuilder,
  Forms, SysUtils, Variants, AHW52MarriageWriter, DBParadoxDMLExecutor;

const
  MarriageFieldCount = 23;
  MarriageFieldNames: array[0..MarriageFieldCount - 1] of string =
    ('Numr', 'Nummer', 'Epnum', 'Htag', 'Hmonat', 'Hjahr', 'Hort', 'Trauz',
     'Satag', 'Samonat', 'Sajahr', 'Saort', 'Satrauz', 'Verbind', 'Schtag',
     'Schmonat', 'Schjahr', 'Schort', 'Hqu', 'Saqu', 'Schqu', 'Indj', 'Indm');
  MarriageFieldTypes: array[0..MarriageFieldCount - 1] of Byte =
    ($16, $04, $04, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01,
     $01, $01, $01, $01, $01, $01, $01, $01, $01);
  MarriageFieldWidths: array[0..MarriageFieldCount - 1] of Byte =
    (4, 4, 4, 2, 2, 4, 40, 120, 2, 2, 4, 40, 120, 20, 2, 2, 4, 40, 150,
     150, 150, 4, 2);

function EmptyMarriageDatabaseTemplate: TBytes;
var
  I: Integer;
  RecordSize, TableNameOffset, FieldNamesOffset: SizeInt;
begin
  RecordSize := 0;
  for I := 0 to MarriageFieldCount - 1 do
    Inc(RecordSize, MarriageFieldWidths[I]);
  Result := nil;
  SetLength(Result, $800);
  FillChar(Result[0], Length(Result), 0);
  Result[0] := Byte(RecordSize);
  Result[1] := Byte(RecordSize shr 8);
  Result[3] := 8;
  Result[5] := 2;
  Result[$21] := MarriageFieldCount;
  Result[$23] := 1;
  Result[$39] := $0C;
  TableNameOffset := $78 + MarriageFieldCount * 2 + 4 +
    MarriageFieldCount * 4;
  Move('SyntheticMarriage'#0, Result[TableNameOffset],
    Length('SyntheticMarriage') + 1);
  FieldNamesOffset := TableNameOffset + 261;
  for I := 0 to MarriageFieldCount - 1 do
  begin
    Result[$78 + I * 2] := MarriageFieldTypes[I];
    Result[$79 + I * 2] := MarriageFieldWidths[I];
    Move(MarriageFieldNames[I][1], Result[FieldNamesOffset],
      Length(MarriageFieldNames[I]));
    Inc(FieldNamesOffset, Length(MarriageFieldNames[I]) + 1);
  end;
  Inc(FieldNamesOffset, MarriageFieldCount * SizeOf(Word));
  Move('intl850', Result[FieldNamesOffset], Length('intl850'));
end;

function EmptyMarriagePrimaryIndexTemplate: TBytes;
begin
  Result := nil;
  SetLength(Result, $800);
  FillChar(Result[0], Length(Result), 0);
  Result[0] := 10;
  Result[3] := 8;
  Result[4] := 1;
  Result[5] := 2;
  Result[$21] := 1;
  Result[$58] := $16;
  Result[$59] := 4;
end;

function SyntheticMarriageFields: TDBParadoxRecordFields;
var
  I: Integer;
begin
  Result := nil;
  SetLength(Result, MarriageFieldCount);
  for I := 0 to MarriageFieldCount - 1 do
  begin
    Result[I].Name := MarriageFieldNames[I];
    Result[I].TypeCode := MarriageFieldTypes[I];
    Result[I].Length := MarriageFieldWidths[I];
  end;
end;

procedure WriteSyntheticMarriageFile(const FileName: string;
  const Data: TBytes);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    if Length(Data) > 0 then
      Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure CreateSyntheticMarriageFamily(const DirectoryName: string;
  const APersonNumber, APartnerNumber: string);
var
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Values: TDBParadoxRecordValues;
  Built: TDBParadoxBuiltFiles;
  I: Integer;
begin
  Fields := SyntheticMarriageFields;
  Values := nil;
  SetLength(Values, MarriageFieldCount);
  for I := 0 to MarriageFieldCount - 1 do
    Values[I] := '';
  Values[1] := UTF8Decode(APersonNumber);
  Values[2] := UTF8Decode(APartnerNumber);
  Rows := nil;
  SetLength(Rows, 1);
  Rows[0] := Values;
  Built := BuildDBParadoxTableFiles(EmptyMarriageDatabaseTemplate,
    EmptyMarriagePrimaryIndexTemplate, Fields, 0, Rows);
  WriteSyntheticMarriageFile(
    IncludeTrailingPathDelimiter(DirectoryName) + 'MRG.DB',
    Built.DatabaseFile);
  WriteSyntheticMarriageFile(
    IncludeTrailingPathDelimiter(DirectoryName) + 'MRG.PX',
    Built.PrimaryIndexFile);
end;

procedure WriteSyntheticEmptyMarriageFamily(const DirectoryName: string);
begin
  WriteSyntheticMarriageFile(
    IncludeTrailingPathDelimiter(DirectoryName) + 'MRG.DB',
    EmptyMarriageDatabaseTemplate);
  WriteSyntheticMarriageFile(
    IncludeTrailingPathDelimiter(DirectoryName) + 'MRG.PX',
    EmptyMarriagePrimaryIndexTemplate);
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  CallListOperation(const OperationIndex: Integer;
  const OldValue, NewValue: string);
begin
  case OperationIndex of
    0: FDataModuleInterface.RenameVorname(OldValue, NewValue);
    1: FDataModuleInterface.MergeVorname(OldValue, NewValue);
    2: FDataModuleInterface.RenameNachname(OldValue, NewValue);
    3: FDataModuleInterface.MergeNachname(OldValue, NewValue);
    4: FDataModuleInterface.RenameOrt(OldValue, NewValue);
    5: FDataModuleInterface.MergeOrt(OldValue, NewValue);
    6: FDataModuleInterface.RenameQuelle(OldValue, NewValue);
    7: FDataModuleInterface.MergeQuelle(OldValue, NewValue);
    8: FDataModuleInterface.RenameBeruf(OldValue, NewValue);
    9: FDataModuleInterface.MergeBeruf(OldValue, NewValue);
  else
    Fail('Unknown list operation index.');
  end;
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestListOperationsRefuseWithoutChangingData;
var
  I: Integer;
  Refused: Boolean;
begin
  for I := 0 to 9 do
  begin
    Refused := False;
    try
      CallListOperation(I, 'old', 'new');
    except
      on E: EDataModuleWriteUnavailable do
        Refused := True;
    end;
    AssertTrue('List operation must be unavailable: ' + IntToStr(I), Refused);
    AssertFalse('Refusal must not start a transaction', FTransaction.Active);
  end;
  AssertEquals(0, CountPersistedRows);
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestListOperationsRejectBlankValues;
var
  I, EmptyCase: Integer;
  Rejected: Boolean;
  EmptyValue: string;
begin
  for I := 0 to 9 do
    for EmptyCase := 0 to 1 do
    begin
      if EmptyCase = 0 then
        EmptyValue := ''
      else
        EmptyValue := '   ';
      Rejected := False;
      try
        CallListOperation(I, EmptyValue, 'new');
      except
        on E: EDataModuleWriteRequestInvalid do
          Rejected := True;
      end;
      AssertTrue('Blank old value must be rejected: ' + IntToStr(I), Rejected);

      Rejected := False;
      try
        CallListOperation(I, 'old', EmptyValue);
      except
        on E: EDataModuleWriteRequestInvalid do
          Rejected := True;
      end;
      AssertTrue('Blank new value must be rejected: ' + IntToStr(I), Rejected);
    end;
  AssertFalse('Invalid requests must not start a transaction',
    FTransaction.Active);
  AssertEquals(0, CountPersistedRows);
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestMergeRejectsSameValue;
var
  I: Integer;
  Rejected: Boolean;
begin
  for I := 1 to 9 do
    if Odd(I) then
    begin
      Rejected := False;
      try
        CallListOperation(I, 'same', 'same');
      except
        on E: EDataModuleWriteRequestInvalid do
          Rejected := True;
      end;
      AssertTrue('Merge to itself must be rejected: ' + IntToStr(I), Rejected);
    end;
  AssertFalse('Invalid requests must not start a transaction',
    FTransaction.Active);
  AssertEquals(0, CountPersistedRows);
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestRenameSameValuePassesArgumentValidation;
var
  I: Integer;
  Unavailable: Boolean;
begin
  for I := 0 to 8 do
    if not Odd(I) then
    begin
      Unavailable := False;
      try
        CallListOperation(I, 'same', 'same');
      except
        on E: EDataModuleWriteUnavailable do
          Unavailable := True;
        on E: EDataModuleWriteRequestInvalid do
          Fail('Same-value rename must not be rejected as invalid.');
      end;
      AssertTrue('Valid same-value rename still needs supported lookup: ' +
        IntToStr(I), Unavailable);
    end;
  AssertFalse('Same-value rename must not start a transaction',
    FTransaction.Active);
  AssertEquals(0, CountPersistedRows);
end;

function CreateTestDetails: TMarriageDetails;
begin
  Result.Htag := '01';
  Result.Hmonat := '02';
  Result.Hjahr := '1900';
  Result.Hort := 'Hochzeitsort';
  Result.Trauz := 'Kirche';
  Result.Satag := '03';
  Result.Samonat := '04';
  Result.Sajahr := '1901';
  Result.Saort := 'Standesamt';
  Result.Satrauz := 'Register';
  Result.Verbind := 'Eheschliessung';
  Result.Schtag := '05';
  Result.Schmonat := '06';
  Result.Schjahr := '1902';
  Result.Schort := 'Scheidungsort';
  Result.Hqu := 'Hochzeitsquelle';
  Result.Saqu := 'Standesamtquelle';
  Result.Schqu := 'Scheidungsquelle';
end;

procedure AssertRecordDetails(const DataSet: TDataSet;
  const Details: TMarriageDetails; const TestCase: TTestCase);
begin
  TestCase.AssertEquals(Details.Htag, DataSet.FieldByName('Htag').AsString);
  TestCase.AssertEquals(Details.Hmonat,
    DataSet.FieldByName('Hmonat').AsString);
  TestCase.AssertEquals(Details.Hjahr, DataSet.FieldByName('Hjahr').AsString);
  TestCase.AssertEquals(Details.Hort, DataSet.FieldByName('Hort').AsString);
  TestCase.AssertEquals(Details.Trauz, DataSet.FieldByName('Trauz').AsString);
  TestCase.AssertEquals(Details.Satag, DataSet.FieldByName('Satag').AsString);
  TestCase.AssertEquals(Details.Samonat,
    DataSet.FieldByName('Samonat').AsString);
  TestCase.AssertEquals(Details.Sajahr, DataSet.FieldByName('Sajahr').AsString);
  TestCase.AssertEquals(Details.Saort, DataSet.FieldByName('Saort').AsString);
  TestCase.AssertEquals(Details.Satrauz,
    DataSet.FieldByName('Satrauz').AsString);
  TestCase.AssertEquals(Details.Verbind,
    DataSet.FieldByName('Verbind').AsString);
  TestCase.AssertEquals(Details.Schtag, DataSet.FieldByName('Schtag').AsString);
  TestCase.AssertEquals(Details.Schmonat,
    DataSet.FieldByName('Schmonat').AsString);
  TestCase.AssertEquals(Details.Schjahr, DataSet.FieldByName('Schjahr').AsString);
  TestCase.AssertEquals(Details.Schort, DataSet.FieldByName('Schort').AsString);
  TestCase.AssertEquals(Details.Hqu, DataSet.FieldByName('Hqu').AsString);
  TestCase.AssertEquals(Details.Saqu, DataSet.FieldByName('Saqu').AsString);
  TestCase.AssertEquals(Details.Schqu, DataSet.FieldByName('Schqu').AsString);
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FConnection := TSQLite3Connection.Create(nil);
  FTransaction := TSQLTransaction.Create(nil);
  FSetupQuery := TSQLQuery.Create(nil);
  FDataModule := TDataModule2.Create(nil);
  try
    FConnection.DatabaseName := ':memory:';
    FConnection.OpenFlags := [sofReadWrite, sofCreate, sofMemory];
    FConnection.Transaction := FTransaction;
    FTransaction.Database := FConnection;
    FConnection.Connected := True;

    FSetupQuery.Database := FConnection;
    FSetupQuery.Transaction := FTransaction;
    CreateTableSchema;

    FDataModule.Table5.MasterSource := nil;
    FDataModule.Table5.MasterFields := '';
    FDataModule.Table5.Database := FConnection;
    FDataModule.Table5.Transaction := FTransaction;
    FDataModule.Table5.TableName := 'marriages';
    FDataModule.Table5.ReadOnly := False;
    FDataModule.Table5.Open;
    FDataModule.Table5.Close;
    if FTransaction.Active then
      FTransaction.Rollback;

    FDataModuleInterface := CreateGenealogyDataModuleAdapter(FDataModule);
  except
    TearDown;
    raise;
  end;
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.TearDown;
begin
  if Assigned(FParadoxConnection) or Assigned(FParadoxTransaction) or
    (FParadoxDirectory <> '') then
    CloseSyntheticParadoxDataModule;
  FDataModuleInterface := nil;
  if Assigned(FDataModule) then
  begin
    if FDataModule.Table5.Active then
      FDataModule.Table5.Close;
    FDataModule.Table5.Transaction := nil;
    FDataModule.Table5.Database := nil;
    FDataModule.Free;
  end;
  if Assigned(FSetupQuery) then
    FSetupQuery.Free;
  if Assigned(FTransaction) then
  begin
    if FTransaction.Active then
      FTransaction.Rollback;
    FTransaction.Free;
  end;
  if Assigned(FConnection) then
  begin
    FConnection.Close;
    FConnection.Free;
  end;
  FDataModule := nil;
  FSetupQuery := nil;
  FTransaction := nil;
  FConnection := nil;
  inherited TearDown;
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.CreateTableSchema;
var
  Query: TSQLQuery;
begin
  Query := TSQLQuery(FSetupQuery);
  Query.SQL.Text :=
    'create table marriages (' +
    'Numr integer primary key autoincrement, ' +
    'Nummer integer not null, Epnum integer not null, ' +
    'Htag varchar(2), Hmonat varchar(2), Hjahr varchar(4), ' +
    'Hort varchar(40), Trauz varchar(120), ' +
    'Satag varchar(2), Samonat varchar(2), Sajahr varchar(4), ' +
    'Saort varchar(40), Satrauz varchar(120), Verbind varchar(20), ' +
    'Schtag varchar(2), Schmonat varchar(2), Schjahr varchar(4), ' +
    'Schort varchar(40), Hqu varchar(150), Saqu varchar(150), ' +
    'Schqu varchar(150), Indj varchar(4), Indm varchar(2))';
  Query.ExecSQL;
  Query.SQL.Text := 'create table unrelated_work (value integer not null)';
  Query.ExecSQL;
  TSQLTransaction(FTransaction).Commit;
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  PrepareSyntheticParadoxDataModule;
begin
  FDataModuleInterface := nil;
  FDataModule.Table5.Close;
  FDataModule.Table5.Transaction := nil;
  FDataModule.Table5.Database := nil;
  FDataModule.Free;

  FDataModule := TDataModule2.Create(nil);
  FParadoxDirectory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52MarriagePair-' + IntToStr(GetTickCount64);
  if not ForceDirectories(FParadoxDirectory) then
    raise Exception.CreateFmt('Could not create fixture directory "%s".',
      [FParadoxDirectory]);
  CreateSyntheticMarriageFamily(FParadoxDirectory);

  FParadoxConnection := TDBParadoxConnection.Create(nil);
  FParadoxConnection.DatabaseName := FParadoxDirectory;
  FParadoxConnection.ReadOnlyAccess := False;
  FParadoxTransaction := TSQLTransaction.Create(nil);
  FParadoxTransaction.Options := [stoExplicitStart];
  FParadoxTransaction.SQLConnection := FParadoxConnection;
  FParadoxConnection.Transaction := FParadoxTransaction;

  FDataModule.Table5.MasterSource := nil;
  FDataModule.Table5.MasterFields := '';
  FDataModule.Table5.Database := FParadoxConnection;
  FDataModule.Table5.Transaction := FParadoxTransaction;
  FDataModule.Table5.TableName := 'MRG.DB';
  FDataModule.Table5.IndexName := '';
  FDataModule.Table5.IndexFieldNames := '';
  FDataModule.Table5.ReadOnly := False;
  FDataModuleInterface := CreateGenealogyDataModuleAdapter(FDataModule);
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  CloseSyntheticParadoxDataModule;
var
  FileName: string;
begin
  FDataModuleInterface := nil;
  if Assigned(FDataModule) then
  begin
    if FDataModule.Table5.Active then
      FDataModule.Table5.Close;
    if Assigned(FParadoxTransaction) then
    begin
      if FParadoxTransaction.Active then
        FParadoxTransaction.Rollback;
      FDataModule.Table5.Transaction := nil;
    end;
    FDataModule.Table5.Database := nil;
    FDataModule.Free;
    FDataModule := nil;
  end;
  if Assigned(FParadoxTransaction) then
  begin
    if FParadoxTransaction.Active then
      FParadoxTransaction.Rollback;
    FParadoxTransaction.Free;
    FParadoxTransaction := nil;
  end;
  if Assigned(FParadoxConnection) then
  begin
    FParadoxConnection.Connected := False;
    FParadoxConnection.Free;
    FParadoxConnection := nil;
  end;
  if FParadoxDirectory = '' then
    Exit;
  FileName := IncludeTrailingPathDelimiter(FParadoxDirectory) + 'MRG.DB';
  DeleteFile(FileName);
  FileName := ChangeFileExt(FileName, '.PX');
  DeleteFile(FileName);
  FileName := IncludeTrailingPathDelimiter(FParadoxDirectory) +
    'MRG.DB.dbparadox.lock';
  DeleteFile(FileName);
  RemoveDir(FParadoxDirectory);
  FParadoxDirectory := '';
end;

function TTestAHW52MarriagePairDataModuleAdapter.CountPersistedRows: Integer;
var
  Query: TSQLQuery;
  Transaction: TSQLTransaction;
begin
  Query := TSQLQuery(FSetupQuery);
  Transaction := TSQLTransaction(FTransaction);
  if Query.Active then
    Query.Close;
  if not Transaction.Active then
    Transaction.StartTransaction;
  Query.SQL.Text := 'select count(*) as row_count from marriages';
  Query.Open;
  Result := Query.FieldByName('row_count').AsInteger;
  Query.Close;
  Transaction.Rollback;
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestMarriageEditMirrorsAndRejectsStaleData;
var
  Details, Changed: TMarriageDetails;
  RecordNumber, Count: Integer;
  Rejected: Boolean;
begin
  try
    PrepareSyntheticParadoxDataModule;
    FParadoxConnection.StrictAlphaCodePageWrites := True;
    FParadoxTransaction.StartTransaction;
    FDataModule.Table5.Open;
    RecordNumber := FDataModule.Table5.FieldByName('Numr').AsInteger;
    FDataModule.Table5.Close;
    FParadoxTransaction.Rollback;
    Details := CreateTestDetails;
    SaveMarriageDetails(FParadoxConnection, 'MRG.DB', RecordNumber, 303, 404,
      Default(TMarriageDetails), Details);

    Changed := Details;
    Changed.Hjahr := '1911';
    SaveMarriageDetails(FParadoxConnection, 'MRG.DB', RecordNumber, 303, 404,
      Details, Changed);

    Rejected := False;
    try
      SaveMarriageDetails(FParadoxConnection, 'MRG.DB', RecordNumber, 303, 404,
        Details, Details);
    except
      on E: EMarriageConflict do Rejected := True;
    end;
    AssertTrue('A stale edit must be rejected.', Rejected);
    Details := Changed;
    Details.Hort := 'Euro €';
    Rejected := False;
    try
      SaveMarriageDetails(FParadoxConnection, 'MRG.DB', RecordNumber, 303, 404,
        Changed, Details);
    except
      on E: EDBParadoxDMLValidationError do Rejected := True;
    end;
    AssertTrue('Unrepresentable data must be rejected.', Rejected);
    FParadoxTransaction.StartTransaction;
    FDataModule.Table5.Open;
    Count := 0;
    while not FDataModule.Table5.EOF do
    begin
      AssertRecordDetails(FDataModule.Table5, Changed, Self);
      Inc(Count);
      FDataModule.Table5.Next;
    end;
    AssertEquals('Both reciprocal records must be present.', 2, Count);
  finally
    CloseSyntheticParadoxDataModule;
  end;
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestMarriageEditRejectsAmbiguousPair;
var
  Details: TMarriageDetails;
  Rejected: Boolean;
begin
  try
    PrepareSyntheticParadoxDataModule;
    Details := CreateTestDetails;
    FDataModule.WriteMarriagePair(303, 404, Details);
    Rejected := False;
    try
      SaveMarriageDetails(FParadoxConnection, 'MRG.DB', 1, 303, 404,
        Default(TMarriageDetails), Details);
    except
      on E: EMarriageConflict do Rejected := True;
    end;
    AssertTrue('Duplicate forward records must be rejected.', Rejected);
  finally
    CloseSyntheticParadoxDataModule;
  end;
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestMarriageEditCreatesCanonicalMainRowFromLegacyMirror;
var
  Details: TMarriageDetails;
  RecordNumber: Integer;
begin
  Details := CreateTestDetails;
  FSetupQuery.SQL.Text :=
    'insert into marriages (Nummer, Epnum) values (404, 303)';
  FSetupQuery.ExecSQL;
  FTransaction.Commit;
  FSetupQuery.SQL.Text :=
    'select Numr from marriages where Nummer = 404 and Epnum = 303';
  FSetupQuery.Open;
  RecordNumber := FSetupQuery.Fields[0].AsInteger;
  FSetupQuery.Close;
  if FTransaction.Active then
    FTransaction.Rollback;

  SaveMarriageDetails(FConnection, 'marriages', RecordNumber, 404, 303,
    Default(TMarriageDetails), Details);

  FTransaction.StartTransaction;
  FSetupQuery.SQL.Text := 'select count(*) as row_count from marriages';
  FSetupQuery.Open;
  AssertEquals('Exactly two reciprocal rows may exist.',
    2, FSetupQuery.FieldByName('row_count').AsInteger);
  FSetupQuery.Close;
  FSetupQuery.SQL.Text :=
    'select Nummer, Epnum from marriages order by Nummer';
  FSetupQuery.Open;
  AssertEquals('The canonical main row must have the lower owner number.',
    303, FSetupQuery.FieldByName('Nummer').AsInteger);
  AssertEquals(404, FSetupQuery.FieldByName('Epnum').AsInteger);
  FSetupQuery.Next;
  AssertEquals('The legacy mirror row must remain present.',
    404, FSetupQuery.FieldByName('Nummer').AsInteger);
  AssertEquals(303, FSetupQuery.FieldByName('Epnum').AsInteger);
  FSetupQuery.Next;
  AssertTrue('Only the canonical pair may exist.', FSetupQuery.EOF);
  FSetupQuery.Close;

  FSetupQuery.SQL.Text :=
    'select * from marriages where Nummer = 303 and Epnum = 404';
  FSetupQuery.Open;
  AssertRecordDetails(FSetupQuery, Details, Self);
  FSetupQuery.Close;
  FSetupQuery.SQL.Text :=
    'select * from marriages where Nummer = 404 and Epnum = 303';
  FSetupQuery.Open;
  AssertRecordDetails(FSetupQuery, Details, Self);
  FSetupQuery.Close;
  FTransaction.Rollback;
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestMarriageEditRollsBackWhenReverseUpdateFails;
var
  Details, Changed: TMarriageDetails;
  Number: Integer;
  Rejected: Boolean;
begin
  Details := CreateTestDetails;
  FDataModule.WriteMarriagePair(101, 202, Details);
  FSetupQuery.SQL.Text := 'select Numr from marriages where Nummer = 101';
  FSetupQuery.Open;
  Number := FSetupQuery.Fields[0].AsInteger;
  FSetupQuery.Close;
  FSetupQuery.SQL.Text :=
    'create trigger fail_reverse before update on marriages ' +
    'when old.Nummer = 202 begin select raise(fail, ''reverse failure''); end';
  FSetupQuery.ExecSQL;
  FTransaction.Commit;
  Changed := Details;
  Changed.Hjahr := '1911';
  Rejected := False;
  try
    SaveMarriageDetails(FConnection, 'marriages', Number, 101, 202,
      Details, Changed);
  except
    on E: EDatabaseError do Rejected := True;
  end;
  AssertTrue('The second update must fail.', Rejected);
  FSetupQuery.SQL.Text := 'select Hjahr from marriages order by Nummer';
  FSetupQuery.Open;
  AssertEquals('1900', FSetupQuery.Fields[0].AsString);
  FSetupQuery.Next;
  AssertEquals('1900', FSetupQuery.Fields[0].AsString);
  FSetupQuery.Close;
  FTransaction.Rollback;
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestRejectsReadOnlyTableWithoutEndingTransaction;
var
  Rejected: Boolean;
begin
  FDataModule.Table5.Close;
  FDataModule.Table5.ReadOnly := True;
  if not FTransaction.Active then
    FTransaction.StartTransaction;
  Rejected := False;
  try
    FDataModule.WriteMarriagePair(101, 202, CreateTestDetails);
  except
    on E: EDataModuleWriteUnavailable do
      Rejected := True;
  end;
  AssertTrue('A read-only table must reject marriage writes.', Rejected);
  AssertTrue('The existing transaction must remain active.',
    FTransaction.Active);
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestCommitsTwoReciprocalRowsWithAllDetails;
var
  DataSet: TSQLTable;
  Details: TMarriageDetails;
begin
  Details := CreateTestDetails;
  FDataModule.WriteMarriagePair(101, 202, Details);

  AssertFalse('The operation leaves Table5 closed after committing.',
    FDataModule.Table5.Active);
  AssertEquals(2, CountPersistedRows);
  DataSet := TDataModule2(FDataModule).Table5;
  DataSet.Close;
  DataSet.Open;
  AssertTrue(DataSet.Locate('Nummer;Epnum', VarArrayOf([101, 202]), []));
  AssertRecordDetails(DataSet, Details, Self);
  AssertTrue(DataSet.Locate('Nummer;Epnum', VarArrayOf([202, 101]), []));
  AssertRecordDetails(DataSet, Details, Self);
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestParadoxOperationPreservesOpenTableAndTransaction;
var
  Details: TMarriageDetails;
  SeenAutoNumbers: array[0..2] of Integer;
  SeenCount, I: Integer;
  HasOriginal, HasForward, HasReverse: Boolean;
begin
  try
    SeenAutoNumbers[0] := 0;
    FillChar(SeenAutoNumbers, SizeOf(SeenAutoNumbers), 0);
    PrepareSyntheticParadoxDataModule;
    Details := CreateTestDetails;
    FParadoxTransaction.StartTransaction;
    FDataModule.Table5.Open;
    FDataModule.Table5.First;
    AssertEquals(1, FDataModule.Table5.RecordCount);
    AssertEquals(303, FDataModule.Table5.FieldByName('Nummer').AsInteger);

    FDataModule.WriteMarriagePair(101, 202, Details);

    AssertTrue('The source transaction remains active.',
      FParadoxTransaction.Active);
    AssertTrue('The original Table5 cursor remains open.',
      FDataModule.Table5.Active);
    AssertEquals('The original cursor retains its current row.', 303,
      FDataModule.Table5.FieldByName('Nummer').AsInteger);
    AssertEquals('The open source query retains its original snapshot.', 1,
      FDataModule.Table5.RecordCount);

    FDataModule.Table5.Close;
    FParadoxTransaction.Rollback;
    FParadoxTransaction.StartTransaction;
    FDataModule.Table5.Open;
    AssertEquals('The independent operation published both rows.', 3,
      FDataModule.Table5.RecordCount);

    HasOriginal := False;
    HasForward := False;
    HasReverse := False;
    SeenCount := 0;
    FDataModule.Table5.First;
    while not FDataModule.Table5.EOF do
    begin
      AssertTrue('The generated marriage key must be positive.',
        FDataModule.Table5.FieldByName('Numr').AsInteger > 0);
      for I := 0 to SeenCount - 1 do
        AssertTrue('The generated marriage keys must be unique.',
          SeenAutoNumbers[I] <>
            FDataModule.Table5.FieldByName('Numr').AsInteger);
      SeenAutoNumbers[SeenCount] :=
        FDataModule.Table5.FieldByName('Numr').AsInteger;
      Inc(SeenCount);
      if (FDataModule.Table5.FieldByName('Nummer').AsInteger = 303) and
        (FDataModule.Table5.FieldByName('Epnum').AsInteger = 404) then
        HasOriginal := True
      else if (FDataModule.Table5.FieldByName('Nummer').AsInteger = 101) and
        (FDataModule.Table5.FieldByName('Epnum').AsInteger = 202) then
      begin
        HasForward := True;
        AssertRecordDetails(FDataModule.Table5, Details, Self);
      end
      else if (FDataModule.Table5.FieldByName('Nummer').AsInteger = 202) and
        (FDataModule.Table5.FieldByName('Epnum').AsInteger = 101) then
      begin
        HasReverse := True;
        AssertRecordDetails(FDataModule.Table5, Details, Self);
      end;
      FDataModule.Table5.Next;
    end;
    AssertEquals(3, SeenCount);
    AssertTrue(HasOriginal);
    AssertTrue(HasForward);
    AssertTrue(HasReverse);
  finally
    CloseSyntheticParadoxDataModule;
  end;
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestParadoxOperationFailurePreservesSourceTransaction;
var
  OriginalTableName: string;
  RaisedFailure: Boolean;
  FailureMessage: string;
begin
  try
    PrepareSyntheticParadoxDataModule;
    OriginalTableName := FDataModule.Table5.TableName;
    FParadoxTransaction.StartTransaction;
    FDataModule.Table5.Open;
    FDataModule.Table5.First;
    AssertEquals(303, FDataModule.Table5.FieldByName('Nummer').AsInteger);
    FDataModule.Table5.Close;
    AssertTrue('Closing the source dataset leaves its transaction active.',
      FParadoxTransaction.Active);

    FDataModule.Table5.TableName := 'MissingMarriage.DB';
    RaisedFailure := False;
    try
      FDataModule.WriteMarriagePair(101, 202, CreateTestDetails);
    except
      on E: Exception do
      begin
        RaisedFailure := True;
        FailureMessage := E.Message;
      end;
    end;
    AssertTrue('The missing operation table must fail after transaction start.',
      RaisedFailure);
    AssertTrue('The failure must identify the missing synthetic table.',
      Pos('MissingMarriage', FailureMessage) > 0);
    AssertTrue('The caller-owned source transaction remains active.',
      FParadoxTransaction.Active);

    FDataModule.Table5.TableName := OriginalTableName;
    FParadoxTransaction.Rollback;
    FParadoxTransaction.StartTransaction;
    FDataModule.Table5.Open;
    AssertEquals('The original family remains readable after failure.', 1,
      FDataModule.Table5.RecordCount);
    AssertEquals(303, FDataModule.Table5.FieldByName('Nummer').AsInteger);
  finally
    CloseSyntheticParadoxDataModule;
  end;
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestSecondInsertFailureRollsBackFirstRow;
var
  RaisedFailure: Boolean;
  Query: TSQLQuery;
begin
  Query := TSQLQuery(FSetupQuery);
  Query.SQL.Text :=
    'create trigger fail_second_pair_row before insert on marriages ' +
    'when new.Nummer = 202 and new.Epnum = 101 begin ' +
    'select raise(abort, ''synthetic second-row failure''); end';
  Query.ExecSQL;
  TSQLTransaction(FTransaction).Commit;
  RaisedFailure := False;
  try
    FDataModule.WriteMarriagePair(101, 202, CreateTestDetails);
  except
    on E: EDataModuleTransactionRollbackFailure do
      raise Exception.CreateFmt(
        'SQLDB rollback unexpectedly failed after trigger error: %s',
        [E.Message]);
    on E: Exception do
    begin
      RaisedFailure := True;
      AssertTrue(
        'The failure must come from the injected second-row trigger; received: ' +
        E.Message,
        Pos('synthetic second-row failure', LowerCase(E.Message)) > 0);
    end;
  end;
  AssertTrue('The trigger must fail the second SQLDB row insertion.',
    RaisedFailure);
  AssertFalse('The DataModule should finish with no active transaction.',
    TSQLTransaction(FTransaction).Active);
  AssertFalse('The failed operation must close its Table5 dataset.',
    FDataModule.Table5.Active);
  AssertEquals('The first post must be rolled back with the failed second row.',
    0, CountPersistedRows);
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestRejectsActiveTransactionWithoutEndingIt;
var
  Query: TSQLQuery;
  Rejected: Boolean;
begin
  Query := TSQLQuery(FSetupQuery);
  Query.SQL.Text := 'insert into unrelated_work (value) values (7)';
  Query.ExecSQL;
  AssertTrue('The unrelated write must be in an active transaction.',
    FTransaction.Active);

  Rejected := False;
  try
    FDataModule.WriteMarriagePair(101, 202, CreateTestDetails);
  except
    on EDataModuleTransactionUnavailable do
      Rejected := True;
  end;
  AssertTrue('The DataModule must refuse an already-active transaction.',
    Rejected);
  AssertTrue('Refusal must preserve the unrelated active transaction.',
    FTransaction.Active);

  Query.SQL.Text := 'select count(*) as row_count from unrelated_work';
  Query.Open;
  AssertEquals('The unrelated pending write remains visible in its transaction.',
    1, Query.FieldByName('row_count').AsInteger);
  Query.Close;
  FTransaction.Rollback;
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestRejectsOpenTableWithoutEndingTransaction;
var
  Rejected: Boolean;
begin
  FDataModule.Table5.Open;
  AssertTrue('Opening Table5 activates its SQLDB transaction.',
    FTransaction.Active);
  Rejected := False;
  try
    FDataModule.WriteMarriagePair(101, 202, CreateTestDetails);
  except
    on EDataModuleTransactionUnavailable do
      Rejected := True;
  end;
  AssertTrue('The DataModule must not commandeer the dataset transaction.',
    Rejected);
  AssertTrue('Refusal must preserve the transaction.', FTransaction.Active);
  AssertTrue('Refusal must preserve the open dataset.',
    FDataModule.Table5.Active);
  FDataModule.Table5.Close;
  FTransaction.Rollback;
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestRejectsNonBrowseTableState;
var
  RaisedExpectedError: Boolean;
  DataSet: TSQLTable;
begin
  DataSet := TSQLTable(TDataModule2(FDataModule).Table5);
  DataSet.Open;
  DataSet.Edit;
  RaisedExpectedError := False;
  try
    FDataModule.WriteMarriagePair(101, 202, CreateTestDetails);
  except
    on EDataModuleWriteState do
      RaisedExpectedError := True;
  end;
  AssertTrue('Writes must reject a Table5 dataset already being edited.',
    RaisedExpectedError);
  DataSet.Cancel;
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestRejectsSelfPairBeforeStartingTransaction;
var
  RaisedExpectedError: Boolean;
begin
  RaisedExpectedError := False;
  try
    FDataModule.WriteMarriagePair(101, 101, CreateTestDetails);
  except
    on EDataModuleWriteRequestInvalid do
      RaisedExpectedError := True;
  end;
  AssertTrue('The DataModule must reject a self-pair before starting.',
    RaisedExpectedError);
  AssertFalse('Invalid requests must not start a transaction.',
    FTransaction.Active);
end;

procedure TTestAHW52MarriagePairDataModuleAdapter.
  TestRejectsMissingRequiredField;
var
  RaisedExpectedError: Boolean;
  Query: TSQLQuery;
begin
  Query := TSQLQuery(FSetupQuery);
  Query.SQL.Text := 'drop table marriages';
  Query.ExecSQL;
  Query.SQL.Text :=
    'create table marriages (Nummer integer not null, Epnum integer not null)';
  Query.ExecSQL;
  TSQLTransaction(FTransaction).Commit;

  RaisedExpectedError := False;
  try
    FDataModule.WriteMarriagePair(101, 202, CreateTestDetails);
  except
    on EDatabaseError do
      RaisedExpectedError := True;
  end;
  AssertTrue('An incomplete Table5 schema must reject the pair operation.',
    RaisedExpectedError);
  AssertFalse('The operation must roll back its own failed transaction.',
    FTransaction.Active);
  AssertEquals(0, CountPersistedRows);
end;

initialization
  RegisterTest(TTestAHW52MarriagePairDataModuleAdapter);

end.
