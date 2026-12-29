unit AHW52NameListTests;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses fpcunit, testregistry;

type
  TTestAHW52NameList = class(TTestCase)
  published
    procedure TestFormAndSelection;
    procedure TestDoubleClickAndEnterRenameSelectedName;
    procedure TestRenameDialogCancellationPreservesName;
    procedure TestRefreshFailureClearsNames;
    procedure TestCopySurnames;
    procedure TestMissingNameField;
    procedure TestInactiveSession;
    procedure TestRenameNotifiesAllForms;
    procedure TestChangeWithReadFailureClearsForm;
    procedure TestSharedViewModelSubscriptions;
    procedure TestModuleChangeForwardingAndLifetime;
    procedure TestSQLRenameAndPersonRollback;
    procedure TestDerivedListsRebuild;
    procedure TestSurnameCacheUpdatedIncrementally;
    procedure TestProfessionAndHouseNameChangesAreIncremental;
    procedure TestDerivedListFormAndConfiguredRepository;
    procedure TestDerivedListsAreTenantScoped;
    procedure TestFailedRebuildDoesNotReturnStaleNames;
    procedure TestFailedCacheUpdateAfterPersonCommit;
    procedure TestRenameUpdatesConfiguredForm;
    procedure TestSQLRenameUTF8;
    procedure TestSQLRejectsAmbientTransactionAndInvalidInput;
    procedure TestSQLRejectsActiveTableEdit;
  end;

implementation

uses Classes, SysUtils, Forms, DB, BufDataset, AHNDatenmodul,
  ConfiguredTenantSession, TenantSessionContracts, AHW52NameListContracts,
  AHW52ConfiguredNameListRepository, AHW52NameListViewModel, AHNNamensliste,
  AHW52ChangeEvents, AHW52DerivedListContracts,
  AHW52ConfiguredDerivedListRepository, AHW52DerivedListForm,
  SQLite3Conn, SQLDB, cmp_SQLTable, GenealogyDataModuleAccess, AHW52BufDataset;
type
  TNamesStub = class(TInterfacedObject, IAHW52NameListRepository)
    Values: TAHW52Names;
    Fail: Boolean;
    Changes: TAHW52ChangeEvents;
    constructor Create;
    destructor Destroy; override;
    function ReadNames: TAHW52Names;
    function CanRename: Boolean;
    procedure RenameName(const AOldName, ANewName: string);
    procedure SubscribeChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeChanged(AHandler: TNotifyEvent);
  end;

  TTestNameListForm = class(TForm28)
  public
    AcceptRename: Boolean;
    RequestedName: string;
    InitialName: string;
    DialogCalls: Integer;
  protected
    function RequestNewName(var ANewName: string): Boolean; override;
  end;

  TInactiveSession = class(TInterfacedObject, IConfiguredTenantSession)
    function ActiveModule: TDataModule2;
    function ActiveDirectory: string;
    function Capabilities: TTenantSessionCapabilities;
  end;

  TTestModule = class(TDataModule2)
    procedure EmitChange;
  end;

  TModuleSession = class(TInterfacedObject, IConfiguredTenantSession)
    Module: TDataModule2;
    Editable: Boolean;
    function ActiveModule: TDataModule2;
    function ActiveDirectory: string;
    function Capabilities: TTenantSessionCapabilities;
  end;

  TChangeCounter = class
    Count: Integer;
    procedure Changed(Sender: TObject);
  end;

  TFailingDelete = class
    procedure BeforeDelete(DataSet: TDataSet);
  end;

  TSQLRenameFixture = class
    Connection: TSQLite3Connection;
    Transaction: TSQLTransaction;
    Query: TSQLQuery;
    Module: TDataModule2;
    Counter: TChangeCounter;
    constructor Create;
    destructor Destroy; override;
    procedure Exec(const SQL: string);
    function PersonName(ANumber: Integer): string;
    function NameExists(const AName: string): Boolean;
  end;

constructor TSQLRenameFixture.Create;
begin
  inherited Create;
  Connection := TSQLite3Connection.Create(nil);
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  Module := TDataModule2.Create(nil);
  Counter := TChangeCounter.Create;
  Connection.DatabaseName := ':memory:';
  Connection.OpenFlags := [sofReadWrite, sofCreate, sofMemory];
  Connection.Transaction := Transaction;
  Transaction.Database := Connection;
  Connection.Connected := True;
  Query.Database := Connection;
  Query.Transaction := Transaction;
  Exec('CREATE TABLE personen (Nummer INTEGER PRIMARY KEY, Name VARCHAR(50), ' +
    'Beruf VARCHAR(70), Hausname VARCHAR(100))');
  Exec('INSERT INTO personen (Nummer, Name) VALUES (11, ''Alpha'')');
  Exec('INSERT INTO personen (Nummer, Name) VALUES (12, ''Alpha'')');
  Exec('INSERT INTO personen (Nummer, Name) VALUES (13, ''AlphaX'')');
  Transaction.Commit;
  Module.Table17.Database := Connection;
  Module.Table17.Transaction := Transaction;
  Module.Table17.TableName := 'personen';
  Module.Table17.ReadOnly := False;
  Module.SubscribeSurnamesChanged(@Counter.Changed);
end;

destructor TSQLRenameFixture.Destroy;
begin
  if Module <> nil then
  begin
    Module.UnsubscribeSurnamesChanged(@Counter.Changed);
    Module.Table17.Transaction := nil;
    Module.Table17.Database := nil;
  end;
  Module.Free;
  Counter.Free;
  Query.Free;
  if (Transaction <> nil) and Transaction.Active then Transaction.Rollback;
  Transaction.Free;
  Connection.Free;
  inherited Destroy;
end;

procedure TSQLRenameFixture.Exec(const SQL: string);
begin
  Query.Close;
  Query.SQL.Text := SQL;
  Query.ExecSQL;
end;

function TSQLRenameFixture.PersonName(ANumber: Integer): string;
begin
  Query.Close;
  Query.SQL.Text := 'SELECT Name FROM personen WHERE Nummer = :nummer';
  Query.ParamByName('nummer').AsInteger := ANumber;
  Query.Open;
  Result := Query.FieldByName('Name').AsString;
  Query.Close;
  Transaction.Rollback;
end;

function TSQLRenameFixture.NameExists(const AName: string): Boolean;
var Values: TStringList;
begin
  Values := TStringList.Create;
  try
    Module.ReadConfiguredSurnames(Values);
    Result := Values.IndexOf(AName) >= 0;
  finally
    Values.Free;
  end;
end;

constructor TNamesStub.Create;
begin
  inherited Create;
  Changes := TAHW52ChangeEvents.Create;
end;

destructor TNamesStub.Destroy;
begin
  Changes.Free;
  inherited Destroy;
end;

function TNamesStub.ReadNames: TAHW52Names;
begin
  if Fail then raise Exception.Create('Testfehler');
  Result := Copy(Values, 0, Length(Values));
end;

function TNamesStub.CanRename: Boolean;
begin Result := True; end;

procedure TNamesStub.RenameName(const AOldName, ANewName: string);
var I: Integer;
begin
  if Fail then raise Exception.Create('Testfehler');
  for I := 0 to High(Values) do
    if Values[I] = AOldName then
    begin
      Values[I] := ANewName;
      Changes.Notify(Self);
      Exit;
    end;
  raise Exception.Create('Name fehlt');
end;

procedure TNamesStub.SubscribeChanged(AHandler: TNotifyEvent);
begin Changes.Subscribe(AHandler); end;

procedure TNamesStub.UnsubscribeChanged(AHandler: TNotifyEvent);
begin Changes.Unsubscribe(AHandler); end;

function TTestNameListForm.RequestNewName(var ANewName: string): Boolean;
begin
  Inc(DialogCalls);
  InitialName := ANewName;
  if AcceptRename then ANewName := RequestedName;
  Result := AcceptRename;
end;

function TInactiveSession.ActiveModule: TDataModule2;
begin Result := nil; end;

function TInactiveSession.ActiveDirectory: string;
begin Result := ''; end;

function TInactiveSession.Capabilities: TTenantSessionCapabilities;
begin Result := Default(TTenantSessionCapabilities); end;

procedure TTestModule.EmitChange;
begin NotifySurnamesChanged; end;

function TModuleSession.ActiveModule: TDataModule2;
begin Result := Module; end;

function TModuleSession.ActiveDirectory: string;
begin Result := ''; end;

function TModuleSession.Capabilities: TTenantSessionCapabilities;
begin
  Result := Default(TTenantSessionCapabilities);
  Result.CanEdit := Editable;
end;

procedure TChangeCounter.Changed(Sender: TObject);
begin Inc(Count); end;

procedure TFailingDelete.BeforeDelete(DataSet: TDataSet);
begin
  if DataSet = DataSet then ;
  raise EDatabaseError.Create('Listenfehler');
end;

procedure TTestAHW52NameList.TestFormAndSelection;
var
  Stub: TNamesStub;
  Repository: IAHW52NameListRepository;
  Model: IAHW52NameListViewModel;
  Form: TForm28;
  Names: TAHW52Names;
begin
  Application.Initialize;
  Stub := TNamesStub.Create;
  Repository := Stub;
  SetLength(Stub.Values, 2);
  Stub.Values[0] := 'Meier';
  Stub.Values[1] := 'Änder';
  Model := CreateAHW52NameListViewModel(Repository);
  Form := TForm28.Create(nil);
  try
    Form.SetViewModel(Model);
    AssertEquals('Namens-Verwaltung', Form.Caption);
    AssertEquals(395, Form.ClientWidth);
    AssertEquals(501, Form.ClientHeight);
    AssertEquals(2, Form.lstNamen.Count);
    AssertFalse(Form.btnSuchen.Enabled);
    AssertFalse(Form.btnSpeichern.Enabled);
    AssertFalse(Form.chkGenau.Enabled);
    Form.lstNamen.ItemIndex := Form.lstNamen.Items.IndexOf('Änder');
    Form.lstNamenClick(Form.lstNamen);
    AssertEquals('Änder', Model.SelectedName);
    Names := Model.Names;
    Names[1] := 'verändert';
    Form.RefreshNames;
    AssertEquals('Änder', Model.SelectedName);
    AssertEquals('Änder', Form.lstNamen.Items[Form.lstNamen.ItemIndex]);
    SetLength(Stub.Values, 1);
    Form.RefreshNames;
    AssertEquals('', Model.SelectedName);
    AssertEquals(-1, Form.lstNamen.ItemIndex);
  finally
    Form.Free;
  end;
end;

procedure TTestAHW52NameList.TestDoubleClickAndEnterRenameSelectedName;
var
  Stub: TNamesStub;
  Repository: IAHW52NameListRepository;
  Model: IAHW52NameListViewModel;
  Form: TTestNameListForm;
  Key: Char;
begin
  Application.Initialize;
  Stub := TNamesStub.Create;
  Repository := Stub;
  SetLength(Stub.Values, 2);
  Stub.Values[0] := 'Alpha';
  Stub.Values[1] := 'Zulu';
  Model := CreateAHW52NameListViewModel(Repository);
  Form := TTestNameListForm.Create(nil);
  try
    Form.SetViewModel(Model);
    Form.AcceptRename := True;
    Form.RequestedName := 'Beta';
    Form.lstNamen.ItemIndex := Form.lstNamen.Items.IndexOf('Alpha');
    Form.lstNamenDblClick(Form.lstNamen);
    AssertEquals('Alpha', Form.InitialName);
    AssertTrue(Form.lstNamen.Items.IndexOf('Beta') >= 0);
    AssertEquals(-1, Form.lstNamen.Items.IndexOf('Alpha'));

    Form.RequestedName := 'Charlie';
    Form.lstNamen.ItemIndex := Form.lstNamen.Items.IndexOf('Zulu');
    Key := #13;
    Form.lstNamenKeyPress(Form.lstNamen, Key);
    AssertEquals(#0, Key);
    AssertEquals('Zulu', Form.InitialName);
    AssertEquals(2, Form.DialogCalls);
    AssertTrue(Form.lstNamen.Items.IndexOf('Charlie') >= 0);
    AssertEquals(-1, Form.lstNamen.Items.IndexOf('Zulu'));
  finally
    Form.Free;
  end;
end;

procedure TTestAHW52NameList.TestRenameDialogCancellationPreservesName;
var
  Stub: TNamesStub;
  Repository: IAHW52NameListRepository;
  Model: IAHW52NameListViewModel;
  Form: TTestNameListForm;
begin
  Stub := TNamesStub.Create;
  Repository := Stub;
  SetLength(Stub.Values, 1);
  Stub.Values[0] := 'Meier';
  Model := CreateAHW52NameListViewModel(Repository);
  Form := TTestNameListForm.Create(nil);
  try
    Form.SetViewModel(Model);
    Form.lstNamen.ItemIndex := 0;
    Form.AcceptRename := False;
    Form.lstNamenDblClick(Form.lstNamen);
    AssertEquals(1, Form.DialogCalls);
    AssertEquals('Meier', Stub.Values[0]);
    AssertEquals('Meier', Form.lstNamen.Items[0]);
  finally
    Form.Free;
  end;
end;

procedure TTestAHW52NameList.TestRefreshFailureClearsNames;
var
  Stub: TNamesStub;
  Repository: IAHW52NameListRepository;
  Model: IAHW52NameListViewModel;
  Form: TForm28;
begin
  Stub := TNamesStub.Create;
  Repository := Stub;
  SetLength(Stub.Values, 1);
  Stub.Values[0] := 'Meier';
  Model := CreateAHW52NameListViewModel(Repository);
  Form := TForm28.Create(nil);
  try
    Form.SetViewModel(Model);
    Model.SelectName('Meier');
    Stub.Fail := True;
    Form.RefreshNames;
    AssertEquals(0, Form.lstNamen.Count);
    AssertEquals(0, Length(Model.Names));
    AssertEquals('', Model.SelectedName);
    AssertTrue(Pos('Testfehler', Form.lblStatus.Caption) > 0);
    Form.SetViewModel(nil);
    AssertEquals('Keine Namensliste verfügbar.', Form.lblStatus.Caption);
  finally
    Form.Free;
  end;
end;

procedure TTestAHW52NameList.TestCopySurnames;
var
  Data: TBufDataset;
  Values: TStringList;
begin
  Data := TAHW52BufDataset.Create(nil);
  Values := TStringList.Create;
  try
    Data.FieldDefs.Add('Name', ftWideString, 50);
    Data.CreateDataset;
    Data.Append;
    Data.FieldByName('Name').AsWideString := UTF8Decode('Müller');
    Data.Post;
    Data.Append;
    Data.FieldByName('Name').AsWideString := UTF8Decode('Meier');
    Data.Post;
    Data.Last;
    TDataModule2.CopySurnames(Data, Values);
    AssertEquals(2, Values.Count);
    AssertEquals('Müller', Values[0]);
    AssertEquals('Meier', Values[1]);
    AssertEquals('Meier', UTF8Encode(Data.FieldByName('Name').AsWideString));
    Data.Next;
    TDataModule2.CopySurnames(Data, Values);
    AssertTrue(Data.EOF);
    Data.Close;
    Values.Text := 'unverändert';
    try
      TDataModule2.CopySurnames(Data, Values);
      Fail('Inactive data must be rejected');
    except
      on E: EDatabaseError do ;
    end;
    AssertEquals('unverändert', Values[0]);
  finally
    Data.Free;
    Values.Free;
  end;
end;

procedure TTestAHW52NameList.TestMissingNameField;
var
  Data: TBufDataset;
  Values: TStringList;
begin
  Data := TAHW52BufDataset.Create(nil);
  Values := TStringList.Create;
  try
    Data.FieldDefs.Add('Andere', ftWideString, 50);
    Data.CreateDataset;
    Values.Add('unverändert');
    try
      TDataModule2.CopySurnames(Data, Values);
      Fail('A missing name field must be rejected');
    except
      on E: EDatabaseError do ;
    end;
    AssertEquals(1, Values.Count);
    AssertEquals('unverändert', Values[0]);
  finally
    Data.Free;
    Values.Free;
  end;
end;

procedure TTestAHW52NameList.TestInactiveSession;
var
  Session: IConfiguredTenantSession;
  Repository: IAHW52NameListRepository;
begin
  Session := TInactiveSession.Create;
  Repository := CreateAHW52ConfiguredNameListRepository(Session);
  try
    Repository.ReadNames;
    Fail('An inactive session must be rejected');
  except
    on E: EInvalidOperation do ;
  end;
end;

procedure TTestAHW52NameList.TestRenameNotifiesAllForms;
var
  Stub: TNamesStub;
  Repository: IAHW52NameListRepository;
  Model1, Model2: IAHW52NameListViewModel;
  Form1, Form2: TForm28;
begin
  Stub := TNamesStub.Create;
  Repository := Stub;
  SetLength(Stub.Values, 1);
  Stub.Values[0] := 'Meier';
  Model1 := CreateAHW52NameListViewModel(Repository);
  Model2 := CreateAHW52NameListViewModel(Repository);
  Form1 := TForm28.Create(nil);
  Form2 := TForm28.Create(nil);
  try
    Form1.SetViewModel(Model1);
    Form2.SetViewModel(Model2);
    Model1.SelectName('Meier');
    Model1.RenameSelected('Müller');
    AssertEquals('Müller', Form1.lstNamen.Items[0]);
    AssertEquals('Müller', Form2.lstNamen.Items[0]);
    AssertEquals('', Model1.SelectedName);
    Model1.SelectName('Müller');
    Stub.Fail := True;
    try
      Model1.RenameSelected('Meier');
      Fail('Rename failure must be propagated');
    except
      on E: Exception do AssertEquals('Testfehler', E.Message);
    end;
    AssertEquals('Müller', Form1.lstNamen.Items[0]);
    Stub.Fail := False;
    Form1.SetViewModel(nil);
    Form2.Free;
    Form2 := nil;
    Model2 := nil;
    Model1.RenameSelected('Meier');
    AssertEquals(0, Form1.lstNamen.Count);
  finally
    Form2.Free;
    Form1.Free;
  end;
end;

procedure TTestAHW52NameList.TestModuleChangeForwardingAndLifetime;
var
  Module: TTestModule;
  SessionObject: TModuleSession;
  Session: IConfiguredTenantSession;
  Repository: IAHW52NameListRepository;
  Counter: TChangeCounter;
begin
  Module := TTestModule.Create(nil);
  SessionObject := TModuleSession.Create;
  SessionObject.Module := Module;
  Session := SessionObject;
  Repository := CreateAHW52ConfiguredNameListRepository(Session);
  Counter := TChangeCounter.Create;
  try
    Repository.SubscribeChanged(@Counter.Changed);
    Module.EmitChange;
    AssertEquals(1, Counter.Count);
    AssertFalse(Repository.CanRename);
    try
      Repository.RenameName('Meier', 'Müller');
      Fail('Read-only session must not rename');
    except
      on E: EInvalidOperation do ;
    end;
    AssertEquals(1, Counter.Count);
    Repository.UnsubscribeChanged(@Counter.Changed);
    Module.EmitChange;
    AssertEquals(1, Counter.Count);
    Module.Free;
    Module := nil;
    SessionObject.Module := nil;
    Repository := nil;
  finally
    Module.Free;
    Repository := nil;
    Counter.Free;
  end;
end;

procedure TTestAHW52NameList.TestChangeWithReadFailureClearsForm;
var
  Stub: TNamesStub;
  Repository: IAHW52NameListRepository;
  Model: IAHW52NameListViewModel;
  Form: TForm28;
begin
  Stub := TNamesStub.Create;
  Repository := Stub;
  SetLength(Stub.Values, 1);
  Stub.Values[0] := 'Meier';
  Model := CreateAHW52NameListViewModel(Repository);
  Form := TForm28.Create(nil);
  try
    Form.SetViewModel(Model);
    Stub.Fail := True;
    Stub.Changes.Notify(nil);
    AssertEquals(0, Form.lstNamen.Count);
    AssertEquals(0, Length(Model.Names));
    AssertTrue(Pos('Testfehler', Form.lblStatus.Caption) > 0);
  finally
    Form.Free;
  end;
end;

procedure TTestAHW52NameList.TestSharedViewModelSubscriptions;
var
  Stub: TNamesStub;
  Repository: IAHW52NameListRepository;
  Model: IAHW52NameListViewModel;
  Form1, Form2: TForm28;
begin
  Stub := TNamesStub.Create;
  Repository := Stub;
  SetLength(Stub.Values, 1);
  Stub.Values[0] := 'Meier';
  Model := CreateAHW52NameListViewModel(Repository);
  Form1 := TForm28.Create(nil);
  Form2 := TForm28.Create(nil);
  try
    Form1.SetViewModel(Model);
    Form2.SetViewModel(Model);
    Model.SelectName('Meier');
    Model.RenameSelected('Müller');
    AssertEquals('Müller', Form1.lstNamen.Items[0]);
    AssertEquals('Müller', Form2.lstNamen.Items[0]);
    FreeAndNil(Form1);
    Model.SelectName('Müller');
    Model.RenameSelected('Meier');
    AssertEquals('Meier', Form2.lstNamen.Items[0]);
  finally
    Form1.Free;
    Form2.Free;
  end;
end;

procedure TTestAHW52NameList.TestSQLRenameAndPersonRollback;
var Fixture: TSQLRenameFixture;
begin
  Fixture := TSQLRenameFixture.Create;
  try
    AssertTrue(Fixture.Module.CanRenameConfiguredSurname);
    Fixture.Exec('CREATE TRIGGER reject_second BEFORE UPDATE ON personen ' +
      'WHEN OLD.Nummer = 12 BEGIN SELECT RAISE(ABORT, ''Testfehler''); END');
    Fixture.Transaction.Commit;
    try
      Fixture.Module.RenameConfiguredSurname('Alpha', 'Beta');
      Fail('The second update must fail');
    except
      on E: EDatabaseError do ;
    end;
    AssertEquals('Alpha', Fixture.PersonName(11));
    AssertEquals('Alpha', Fixture.PersonName(12));
    AssertTrue(Fixture.NameExists('Alpha'));
    AssertEquals(0, Fixture.Counter.Count);
    Fixture.Exec('DROP TRIGGER reject_second');
    Fixture.Transaction.Commit;
    Fixture.Module.RenameConfiguredSurname('Alpha', 'AlphaX');
    AssertEquals('AlphaX', Fixture.PersonName(11));
    AssertEquals('AlphaX', Fixture.PersonName(12));
    AssertEquals('AlphaX', Fixture.PersonName(13));
    AssertFalse(Fixture.NameExists('Alpha'));
    AssertTrue(Fixture.NameExists('AlphaX'));
    AssertEquals(1, Fixture.Counter.Count);
  finally
    Fixture.Free;
  end;
end;

procedure TTestAHW52NameList.TestDerivedListsRebuild;
var Fixture: TSQLRenameFixture; Values: TStringList;
begin
  Fixture := TSQLRenameFixture.Create;
  Values := TStringList.Create;
  try
    Fixture.Exec('UPDATE personen SET Beruf = '' Bäcker '', Hausname = ''Hof'' ' +
      'WHERE Nummer IN (11,12)');
    Fixture.Exec('UPDATE personen SET Beruf = ''  '', Hausname = '' Hof '' ' +
      'WHERE Nummer = 13');
    Fixture.Transaction.Commit;
    Fixture.Module.ReadConfiguredSurnames(Values);
    AssertEquals(2, Values.Count);
    AssertTrue(Values.IndexOf('Alpha') >= 0);
    Fixture.Module.ReadConfiguredProfessions(Values);
    AssertEquals(1, Values.Count);
    AssertEquals('Bäcker', Values[0]);
    Fixture.Module.ReadConfiguredHouseNames(Values);
    AssertEquals(1, Values.Count);
    AssertEquals('Hof', Values[0]);
    Fixture.Exec('UPDATE personen SET Name = ''Neu'', Beruf = ''Lehrer'', ' +
      'Hausname = ''Gut'' WHERE Nummer = 11');
    Fixture.Transaction.Commit;
    Fixture.Module.RefreshConfiguredDerivedLists;
    AssertEquals(1, Fixture.Counter.Count);
    Fixture.Module.ReadConfiguredSurnames(Values);
    AssertTrue(Values.IndexOf('Neu') >= 0);
    Fixture.Module.ReadConfiguredProfessions(Values);
    AssertTrue(Values.IndexOf('Lehrer') >= 0);
    Fixture.Module.ReadConfiguredHouseNames(Values);
    AssertTrue(Values.IndexOf('Gut') >= 0);
  finally
    Values.Free;
    Fixture.Free;
  end;
end;

procedure TTestAHW52NameList.TestSurnameCacheUpdatedIncrementally;
var Fixture: TSQLRenameFixture; Values: TStringList;
begin
  Fixture := TSQLRenameFixture.Create;
  Values := TStringList.Create;
  try
    Fixture.Module.ReadConfiguredSurnames(Values);
    Fixture.Module.Table35.Append;
    Fixture.Module.Table35.FieldByName('Occ').AsString := 'Speicherwert';
    Fixture.Module.Table35.Post;
    Fixture.Module.RenameConfiguredSurname('Alpha', 'AlphaX');
    Fixture.Module.ReadConfiguredSurnames(Values);
    AssertEquals(1, Values.Count);
    AssertEquals('AlphaX', Values[0]);
    Fixture.Module.ReadConfiguredProfessions(Values);
    AssertTrue('The unrelated list must not be rebuilt.',
      Values.IndexOf('Speicherwert') >= 0);
    AssertEquals(1, Fixture.Counter.Count);
    Fixture.Module.RenameConfiguredSurname('AlphaX', '');
    Fixture.Module.ReadConfiguredSurnames(Values);
    AssertEquals(0, Values.Count);
    AssertEquals(2, Fixture.Counter.Count);
  finally
    Values.Free;
    Fixture.Free;
  end;
end;

procedure TTestAHW52NameList.TestProfessionAndHouseNameChangesAreIncremental;
var
  Fixture: TSQLRenameFixture;
  Values: TStringList;
  ProfessionChanges, HouseChanges: TChangeCounter;
  Hook: TFailingDelete;
begin
  Fixture := TSQLRenameFixture.Create;
  Values := TStringList.Create;
  ProfessionChanges := TChangeCounter.Create;
  HouseChanges := TChangeCounter.Create;
  Hook := TFailingDelete.Create;
  try
    Fixture.Exec('UPDATE personen SET Beruf = '' Bäcker '', Hausname = ''Hof'' ' +
      'WHERE Nummer IN (11,12)');
    Fixture.Exec('UPDATE personen SET Beruf = ''Lehrer'', Hausname = ''Gut'' ' +
      'WHERE Nummer = 13');
    Fixture.Transaction.Commit;
    Fixture.Module.SubscribeListChanged(dlProfession, @ProfessionChanges.Changed);
    Fixture.Module.SubscribeListChanged(dlHouseName, @HouseChanges.Changed);
    Fixture.Module.ReadConfiguredSurnames(Values);
    Fixture.Module.Table12.Append;
    Fixture.Module.Table12.FieldByName('Name').AsString := 'Speichername';
    Fixture.Module.Table12.Post;
    Fixture.Module.RenameConfiguredProfession('Bäcker', 'Lehrer');
    Fixture.Module.ReadConfiguredProfessions(Values);
    AssertEquals(1, Values.Count);
    AssertEquals('Lehrer', Values[0]);
    Fixture.Module.ReadConfiguredHouseNames(Values);
    AssertEquals(2, Values.Count);
    AssertEquals(1, ProfessionChanges.Count);
    AssertEquals(0, HouseChanges.Count);
    AssertEquals(0, Fixture.Counter.Count);
    Fixture.Module.RenameConfiguredHouseName('Hof', '');
    Fixture.Module.ReadConfiguredHouseNames(Values);
    AssertEquals(1, Values.Count);
    AssertEquals('Gut', Values[0]);
    Fixture.Module.ReadConfiguredSurnames(Values);
    AssertTrue(Values.IndexOf('Speichername') >= 0);
    AssertEquals(1, ProfessionChanges.Count);
    AssertEquals(1, HouseChanges.Count);
    Fixture.Query.SQL.Text := 'SELECT Beruf, Hausname FROM personen WHERE Nummer=11';
    Fixture.Query.Open;
    AssertEquals('Lehrer', Fixture.Query.FieldByName('Beruf').AsString);
    AssertEquals('', Fixture.Query.FieldByName('Hausname').AsString);
    Fixture.Query.Close;
    Fixture.Transaction.Rollback;
    Fixture.Exec('CREATE TRIGGER reject_profession BEFORE UPDATE ON personen ' +
      'WHEN OLD.Nummer = 12 BEGIN SELECT RAISE(ABORT, ''Testfehler''); END');
    Fixture.Transaction.Commit;
    try
      Fixture.Module.RenameConfiguredProfession('Lehrer', 'Andere');
      Fail('A failed person update must roll back.');
    except
      on E: EDatabaseError do ;
    end;
    Fixture.Module.ReadConfiguredProfessions(Values);
    AssertEquals(1, Values.Count);
    AssertEquals('Lehrer', Values[0]);
    AssertEquals(1, ProfessionChanges.Count);
    AssertEquals(1, HouseChanges.Count);
    Fixture.Query.SQL.Text := 'SELECT Beruf FROM personen WHERE Nummer=11';
    Fixture.Query.Open;
    AssertEquals('Lehrer', Fixture.Query.FieldByName('Beruf').AsString);
    Fixture.Query.Close;
    Fixture.Transaction.Rollback;
    Fixture.Exec('DROP TRIGGER reject_profession');
    Fixture.Transaction.Commit;
    Fixture.Module.Table35.BeforeDelete := @Hook.BeforeDelete;
    try
      Fixture.Module.RenameConfiguredProfession('Lehrer', 'Andere');
      Fail('A failed cache update must report the committed person change.');
    except
      on E: EDataModuleWriteUnavailable do
        AssertTrue(Pos('Personen wurden geändert', E.Message) > 0);
    end;
    Fixture.Module.Table35.BeforeDelete := nil;
    AssertEquals(2, ProfessionChanges.Count);
    AssertEquals(1, HouseChanges.Count);
    Fixture.Module.ReadConfiguredProfessions(Values);
    AssertEquals(1, Values.Count);
    AssertEquals('Andere', Values[0]);
    Fixture.Module.RefreshConfiguredDerivedLists;
    AssertEquals(3, ProfessionChanges.Count);
    AssertEquals(2, HouseChanges.Count);
  finally
    Fixture.Module.Table35.BeforeDelete := nil;
    Fixture.Module.UnsubscribeListChanged(dlProfession, @ProfessionChanges.Changed);
    Fixture.Module.UnsubscribeListChanged(dlHouseName, @HouseChanges.Changed);
    HouseChanges.Free;
    ProfessionChanges.Free;
    Hook.Free;
    Values.Free;
    Fixture.Free;
  end;
end;

procedure TTestAHW52NameList.TestDerivedListFormAndConfiguredRepository;
var
  Fixture: TSQLRenameFixture;
  SessionObject: TModuleSession;
  Session: IConfiguredTenantSession;
  Repository: IAHW52DerivedListRepository;
  ViewModel: IAHW52DerivedListViewModel;
  Form: TAHW52DerivedListForm;
begin
  Application.Initialize;
  Fixture := TSQLRenameFixture.Create;
  SessionObject := TModuleSession.Create;
  SessionObject.Module := Fixture.Module;
  SessionObject.Editable := True;
  Session := SessionObject;
  Fixture.Exec('UPDATE personen SET Beruf = ''Gärtner'' WHERE Nummer IN (11,12)');
  Fixture.Transaction.Commit;
  Repository := CreateAHW52ConfiguredDerivedListRepository(Session, dlProfession);
  ViewModel := CreateAHW52DerivedListViewModel(Repository);
  Form := TAHW52DerivedListForm.Create(nil);
  try
    Form.Caption := 'Berufe-Verwaltung';
    Form.SetViewModel(ViewModel);
    AssertEquals('Berufe-Verwaltung', Form.Caption);
    AssertEquals(1, Form.lstEintraege.Count);
    AssertTrue(Form.lstEintraege.Items.IndexOf('Gärtner') >= 0);
    AssertTrue(ViewModel.CanRename);
    Form.lstEintraege.ItemIndex := Form.lstEintraege.Items.IndexOf('Gärtner');
    Form.lstEintraegeClick(Form.lstEintraege);
    ViewModel.RenameSelected('Landwirt');
    AssertEquals(1, Form.lstEintraege.Count);
    AssertTrue(Form.lstEintraege.Items.IndexOf('Landwirt') >= 0);
    AssertEquals('', ViewModel.SelectedItem);
    SessionObject.Editable := False;
    AssertFalse(ViewModel.CanRename);
    try
      ViewModel.RenameSelected('Andere');
      Fail('A read-only session must reject list changes.');
    except
      on E: EInvalidOperation do ;
    end;
    AssertTrue(Form.lstEintraege.Items.IndexOf('Landwirt') >= 0);
  finally
    Form.Free;
    ViewModel := nil;
    Repository := nil;
    Session := nil;
    Fixture.Free;
  end;
end;

procedure TTestAHW52NameList.TestDerivedListsAreTenantScoped;
var First, Second: TSQLRenameFixture; Values: TStringList;
begin
  First := TSQLRenameFixture.Create;
  Second := TSQLRenameFixture.Create;
  Values := TStringList.Create;
  try
    Second.Exec('UPDATE personen SET Name = ''Zweiter''');
    Second.Transaction.Commit;
    First.Module.ReadConfiguredSurnames(Values);
    AssertTrue(Values.IndexOf('Alpha') >= 0);
    Second.Module.ReadConfiguredSurnames(Values);
    AssertEquals(1, Values.Count);
    AssertEquals('Zweiter', Values[0]);
    First.Exec('CREATE TABLE andere (Nummer INTEGER PRIMARY KEY, ' +
      'Name VARCHAR(50), Beruf VARCHAR(70), Hausname VARCHAR(100))');
    First.Exec('INSERT INTO andere (Nummer, Name) VALUES (1, ''Andere'')');
    First.Transaction.Commit;
    First.Module.Table17.TableName := 'andere';
    First.Module.ReadConfiguredSurnames(Values);
    AssertEquals(1, Values.Count);
    AssertEquals('Andere', Values[0]);
    First.Module.Table17.TableName := 'personen';
    First.Module.ReadConfiguredSurnames(Values);
    AssertTrue(Values.IndexOf('Alpha') >= 0);
    AssertTrue(Values.IndexOf('Zweiter') < 0);
  finally
    Values.Free;
    Second.Free;
    First.Free;
  end;
end;

procedure TTestAHW52NameList.TestFailedCacheUpdateAfterPersonCommit;
var Fixture: TSQLRenameFixture; Hook: TFailingDelete; Values: TStringList;
begin
  Fixture := TSQLRenameFixture.Create;
  Hook := TFailingDelete.Create;
  Values := TStringList.Create;
  try
    Fixture.Module.ReadConfiguredSurnames(Values);
    Fixture.Module.Table12.BeforeDelete := @Hook.BeforeDelete;
    try
      Fixture.Module.RenameConfiguredSurname('Alpha', 'Beta');
      Fail('A failed in-memory update must report the committed persons.');
    except
      on E: EDataModuleWriteUnavailable do
        AssertTrue(Pos('Personen wurden geändert', E.Message) > 0);
    end;
    AssertEquals(1, Fixture.Counter.Count);
    AssertEquals('Beta', Fixture.PersonName(11));
    Fixture.Module.Table12.BeforeDelete := nil;
    Fixture.Module.ReadConfiguredSurnames(Values);
    AssertTrue(Values.IndexOf('Beta') >= 0);
    AssertTrue(Values.IndexOf('Alpha') < 0);
  finally
    Fixture.Module.Table12.BeforeDelete := nil;
    Values.Free;
    Hook.Free;
    Fixture.Free;
  end;
end;

procedure TTestAHW52NameList.TestFailedRebuildDoesNotReturnStaleNames;
var Fixture: TSQLRenameFixture; Values: TStringList;
begin
  Fixture := TSQLRenameFixture.Create;
  Values := TStringList.Create;
  try
    Fixture.Module.ReadConfiguredSurnames(Values);
    Fixture.Exec('CREATE TABLE unvollstaendig (Name VARCHAR(50), Beruf VARCHAR(70))');
    Fixture.Transaction.Commit;
    Fixture.Module.Table17.TableName := 'unvollstaendig';
    Values.Text := 'unverändert';
    try
      Fixture.Module.ReadConfiguredSurnames(Values);
      Fail('A missing source field must not return the previous tenant list.');
    except
      on E: EDatabaseError do ;
    end;
    AssertEquals('unverändert', Values[0]);
    Fixture.Module.Table17.TableName := 'personen';
    Fixture.Module.ReadConfiguredSurnames(Values);
    AssertTrue(Values.IndexOf('Alpha') >= 0);
  finally
    Values.Free;
    Fixture.Free;
  end;
end;

procedure TTestAHW52NameList.TestRenameUpdatesConfiguredForm;
var
  Fixture: TSQLRenameFixture;
  SessionObject: TModuleSession;
  Session: IConfiguredTenantSession;
  Repository: IAHW52NameListRepository;
  Model: IAHW52NameListViewModel;
  Form: TForm28;
begin
  Fixture := TSQLRenameFixture.Create;
  SessionObject := TModuleSession.Create;
  SessionObject.Module := Fixture.Module;
  SessionObject.Editable := True;
  Session := SessionObject;
  Repository := CreateAHW52ConfiguredNameListRepository(Session);
  Model := CreateAHW52NameListViewModel(Repository);
  Form := TForm28.Create(nil);
  try
    Form.SetViewModel(Model);
    Model.SelectName('Alpha');
    Model.RenameSelected('Beta');
    AssertTrue(Form.lstNamen.Items.IndexOf('Beta') >= 0);
    AssertTrue(Form.lstNamen.Items.IndexOf('Alpha') < 0);
    AssertEquals(1, Fixture.Counter.Count);
  finally
    Form.Free;
    Model := nil;
    Repository := nil;
    Session := nil;
    Fixture.Free;
  end;
end;

procedure TTestAHW52NameList.TestSQLRenameUTF8;
var Fixture: TSQLRenameFixture;
begin
  Fixture := TSQLRenameFixture.Create;
  try
    Fixture.Exec('INSERT INTO personen (Nummer, Name) VALUES (14, ''Müller'')');
    Fixture.Transaction.Commit;
    AssertTrue(Fixture.NameExists('Müller'));
    Fixture.Module.RenameConfiguredSurname('Müller', 'Bär');
    AssertEquals('Bär', Fixture.PersonName(14));
    AssertFalse(Fixture.NameExists('Müller'));
    AssertTrue(Fixture.NameExists('Bär'));
    AssertEquals(1, Fixture.Counter.Count);
  finally
    Fixture.Free;
  end;
end;

procedure TTestAHW52NameList.TestSQLRejectsAmbientTransactionAndInvalidInput;
var Fixture: TSQLRenameFixture;
begin
  Fixture := TSQLRenameFixture.Create;
  try
    Fixture.Exec('INSERT INTO personen (Nummer, Name) VALUES (99, ''Uncommitted'')');
    try
      Fixture.Module.RenameConfiguredSurname('Alpha', 'Beta');
      Fail('Ambient transaction must be rejected');
    except
      on E: EDataModuleTransactionUnavailable do ;
    end;
    AssertTrue(Fixture.Transaction.Active);
    Fixture.Transaction.Rollback;
    try
      Fixture.Module.RenameConfiguredSurname('Alpha', StringOfChar('X', 51));
      Fail('Overlong name must be rejected');
    except
      on E: EDataModuleWriteRequestInvalid do ;
    end;
    AssertEquals('Alpha', Fixture.PersonName(11));
    AssertTrue(Fixture.NameExists('Alpha'));
    Fixture.Module.RenameConfiguredSurname('Alpha', 'Alpha');
    AssertEquals(0, Fixture.Counter.Count);
  finally
    Fixture.Free;
  end;
end;

procedure TTestAHW52NameList.TestSQLRejectsActiveTableEdit;
var Fixture: TSQLRenameFixture; Original, Editable: TSQLTable;
begin
  Fixture := TSQLRenameFixture.Create;
  Original := Fixture.Module.Table17;
  Editable := TSQLTable.Create(nil);
  try
    Editable.Database := Fixture.Connection;
    Editable.Transaction := Fixture.Transaction;
    Editable.TableName := 'personen';
    Fixture.Module.Table17 := Editable;
    Editable.Open;
    Editable.Edit;
    try
      Fixture.Module.RenameConfiguredSurname('Alpha', 'Beta');
      Fail('An active edit must be rejected');
    except
      on E: EDataModuleWriteState do ;
    end;
    AssertEquals(Ord(dsEdit), Ord(Editable.State));
    AssertEquals(0, Fixture.Counter.Count);
    Editable.Cancel;
    Editable.Close;
    if Fixture.Transaction.Active then Fixture.Transaction.Rollback;
  finally
    Fixture.Module.Table17 := Original;
    Editable.Free;
    Fixture.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52NameList);

end.
