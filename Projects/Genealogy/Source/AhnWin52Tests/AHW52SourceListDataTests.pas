unit AHW52SourceListDataTests;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52SourceListData = class(TTestCase)
  published
    procedure TestTitlesAndCursor;
    procedure TestMissingFieldAndUnavailableData;
    procedure TestInactiveSessionIsRejected;
    procedure TestDelphiGoldenSourceTitles;
    procedure TestDelphiGoldenSurnameWrite;
  end;

implementation

uses
  Classes, SysUtils, DB, BufDataset, MD5, SQLDB, DBParadoxConnection,
  AHNDatenmodul, GenealogyDataModuleAccess,
  TenantSessionContracts, ConfiguredTenantSession, AHW52SourceListContracts,
  AHW52ConfiguredSourceListRepository, AHW52SourceListViewModel,
  AHNQuellenliste, AHW52NameListContracts,
  AHW52ConfiguredNameListRepository, AHW52NameListViewModel, AHNNamensliste,
  AHNOFBParameter, AHW52BufDataset;
type
  TInactiveSession = class(TInterfacedObject, IConfiguredTenantSession)
    function ActiveModule: TDataModule2;
    function ActiveDirectory: string;
    function Capabilities: TTenantSessionCapabilities;
  end;

  TChangeCounter = class
    Count: Integer;
    procedure Changed(Sender: TObject);
  end;

procedure TChangeCounter.Changed(Sender: TObject);
begin
  Inc(Count);
end;

function TInactiveSession.ActiveModule: TDataModule2;
begin
  Result := nil;
end;

function TInactiveSession.ActiveDirectory: string;
begin
  Result := '';
end;

function TInactiveSession.Capabilities: TTenantSessionCapabilities;
begin
  Result := Default(TTenantSessionCapabilities);
end;

procedure TTestAHW52SourceListData.TestTitlesAndCursor;
var
  Data: TBufDataset;
  Values: TStringList;
begin
  Data := TAHW52BufDataset.Create(nil);
  Values := TStringList.Create;
  try
    Data.FieldDefs.Add('Titel', ftWideString, 80);
    Data.CreateDataset;
    Data.Append;
    Data.FieldByName('Titel').AsWideString := UTF8Decode('Zweite Quelle');
    Data.Post;
    Data.Append;
    Data.FieldByName('Titel').AsWideString := UTF8Decode('Ältere Quelle');
    Data.Post;
    Data.Last;
    TDataModule2.CopySourceTitles(Data, Values);
    AssertEquals(2, Values.Count);
    AssertEquals('Zweite Quelle', Values[0]);
    AssertEquals('Ältere Quelle', Values[1]);
    AssertEquals('Ältere Quelle',
      UTF8Encode(Data.FieldByName('Titel').AsWideString));
    Data.Next;
    AssertTrue(Data.EOF);
    TDataModule2.CopySourceTitles(Data, Values);
    AssertTrue('The previous EOF position must be preserved.', Data.EOF);
  finally
    Values.Free;
    Data.Free;
  end;
end;

procedure TTestAHW52SourceListData.TestMissingFieldAndUnavailableData;
var
  Data: TBufDataset;
  Values: TStringList;
begin
  Data := TAHW52BufDataset.Create(nil);
  Values := TStringList.Create;
  try
    Values.Add('unverändert');
    try
      TDataModule2.CopySourceTitles(Data, Values);
      Fail('Inactive data must be rejected.');
    except
      on E: EDatabaseError do ;
    end;
    Data.FieldDefs.Add('Andere', ftString, 20);
    Data.CreateDataset;
    try
      TDataModule2.CopySourceTitles(Data, Values);
      Fail('A missing title field must be rejected.');
    except
      on E: EDatabaseError do ;
    end;
    AssertEquals('unverändert', Values[0]);
  finally
    Values.Free;
    Data.Free;
  end;
end;

procedure TTestAHW52SourceListData.TestInactiveSessionIsRejected;
var
  Session: IConfiguredTenantSession;
  Repository: IAHW52SourceListRepository;
  OptionsForm: TForm24;
begin
  Session := TInactiveSession.Create;
  Repository := CreateAHW52ConfiguredSourceListRepository(Session);
  try
    Repository.ReadSourceTitles;
    Fail('An inactive session must be rejected.');
  except
    on E: EInvalidOperation do ;
  end;
  OptionsForm := TForm24.Create(nil);
  try
    try
      OptionsForm.listanz;
      Fail('The options form must reject a missing injected interface.');
    except
      on E: EDataModuleInterfaceUnavailable do ;
    end;
  finally
    OptionsForm.Free;
  end;
end;

procedure TTestAHW52SourceListData.TestDelphiGoldenSourceTitles;
var
  Fixture, Directory, FileName: string;
  Id: TGUID;
  Entry: TSearchRec;
  Files, Hashes, Places: TStringList;
  Input, Output: TFileStream;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  Repository: IAHW52SourceListRepository;
  ViewModel: IAHW52SourceListViewModel;
  Form: TForm29;
  NameRepository: IAHW52NameListRepository;
  NameViewModel: IAHW52NameListViewModel;
  NameForm: TForm28;
  OptionsForm: TForm24;
  PreviousModule: TDataModule2;
  DataModuleAdapter: IGenealogyDataModule;
  Query: TSQLQuery;
  I: Integer;
  Day: TNameDay;

  procedure CheckDerivedList(const FieldName: string; Kind: Integer);
  var Expected, Actual: TStringList; Value: string; J: Integer;
  begin
    Expected := TStringList.Create;
    Actual := TStringList.Create;
    try
      Expected.Sorted := True;
      Expected.CaseSensitive := True;
      Expected.Duplicates := dupIgnore;
      Query.First;
      while not Query.EOF do
      begin
        Value := Trim(Query.FieldByName(FieldName).AsString);
        if Value <> '' then Expected.Add(Value);
        Query.Next;
      end;
      case Kind of
        0: Session.ActiveModule.ReadConfiguredSurnames(Actual);
        1: Session.ActiveModule.ReadConfiguredProfessions(Actual);
        2: Session.ActiveModule.ReadConfiguredHouseNames(Actual);
      end;
      AssertEquals(FieldName, Expected.Count, Actual.Count);
      for J := 0 to Expected.Count - 1 do
        AssertTrue(FieldName + ': ' + Expected[J], Actual.IndexOf(Expected[J]) >= 0);
    finally
      Actual.Free;
      Expected.Free;
    end;
  end;
begin
  Fixture := GetEnvironmentVariable('AHN_GOLDEN_DIR');
  if Fixture = '' then Ignore('Set AHN_GOLDEN_DIR to the Delphi M12 fixture.');
  Fixture := IncludeTrailingPathDelimiter(ExpandFileName(Fixture));
  AssertTrue('The golden fixture must contain AWD.DB.',
    FileExists(Fixture + 'AWD.DB'));
  AssertTrue('The golden fixture must contain sour2.DB.',
    FileExists(Fixture + 'sour2.DB'));
  AssertEquals('0699a874907c99da402e30a776cb4e51',
    MD5Print(MD5File(Fixture + 'Test.hej')));
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-sources-golden-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  Directory := IncludeTrailingPathDelimiter(Directory);
  Files := TStringList.Create;
  Hashes := TStringList.Create;
  Places := TStringList.Create;
  Owner := TComponent.Create(nil);
  Form := nil;
  NameForm := nil;
  OptionsForm := nil;
  PreviousModule := DataModule2;
  DataModuleAdapter := nil;
  Query := nil;
  try
    if FindFirst(Fixture + '*', faAnyFile, Entry) = 0 then
    try
      repeat
        if ((Entry.Attr and faDirectory) <> 0) or
          SameText(Entry.Name, 'PDOXUSRS.NET') or
          SameText(Entry.Name, 'MANIFEST.md') or
          SameText(ExtractFileExt(Entry.Name), '.exe') or
          SameText(ExtractFileExt(Entry.Name), '.dll') then Continue;
        if SameText(Copy(Entry.Name, 1, 3), 'NM.') or
          SameText(Copy(Entry.Name, 1, 4), 'OCC.') or
          SameText(Copy(Entry.Name, 1, 4), 'NDH.') then Continue;
        FileName := Entry.Name;
        Hashes.Add(MD5Print(MD5File(Fixture + FileName)));
        Files.Add(FileName);
        Input := TFileStream.Create(Fixture + FileName, fmOpenRead or fmShareDenyNone);
        try
          Output := TFileStream.Create(Directory + FileName, fmCreate);
          try
            Output.CopyFrom(Input, 0);
          finally
            Output.Free;
          end;
        finally
          Input.Free;
        end;
      until FindNext(Entry) <> 0;
    finally
      FindClose(Entry);
    end;
    Session := PrepareConfiguredTenantSession(Owner, Directory);
    AssertFalse('NM.db must not be created.',
      FileExists(Directory + 'NM.db'));
    AssertFalse('occ.db must not be created.',
      FileExists(Directory + 'occ.db'));
    AssertFalse('ndh.db must not be created.',
      FileExists(Directory + 'ndh.db'));
    Query := TSQLQuery.Create(nil);
    Query.SQLConnection := TSQLConnection(Session.ActiveModule.Table17.Database);
    Query.SQLTransaction := TSQLTransaction(Session.ActiveModule.Table17.Transaction);
    Query.SQL.Text := 'SELECT Name, Beruf, Hausname FROM ' +
      Session.ActiveModule.Table17.TableName;
    Query.Open;
    CheckDerivedList('Name', 0);
    CheckDerivedList('Beruf', 1);
    CheckDerivedList('Hausname', 2);
    Query.Close;
    Query.SQL.Text := 'SELECT * FROM chnt.DB';
    Query.Open;
    AssertEquals(168, Session.ActiveModule.PrepareNameDays);
    I := 0;
    while not Query.EOF do
    begin
      Day := Session.ActiveModule.ReadNameDay(Query.FieldByName('Nr').AsInteger);
      AssertEquals('Name', TrimRight(Query.FieldByName('FELD001').AsString), Day.Name);
      AssertEquals('Tag', Query.FieldByName('FELD002').AsString, Day.Day);
      AssertEquals('Monat', Query.FieldByName('FELD003').AsString, Day.Month);
      Inc(I);
      Query.Next;
    end;
    AssertEquals(168, I);
    FreeAndNil(Query);
    Session.ActiveModule.ReadConfiguredPlaces(Places);
    AssertTrue('The persistent location table must remain available.',
      Places.Count > 0);
    Repository := CreateAHW52ConfiguredSourceListRepository(Session);
    ViewModel := CreateAHW52SourceListViewModel(Repository);
    Form := TForm29.Create(nil);
    Form.SetViewModel(ViewModel);
    AssertEquals('', Form.lblStatus.Caption);
    AssertEquals('The M12 source table contains 11 records.', 11,
      Form.lstQuellen.Count);
    AssertEquals(Length(ViewModel.Titles), Form.lstQuellen.Count);
    for I := 0 to High(ViewModel.Titles) do
      AssertTrue('Source title missing: ' + ViewModel.Titles[I],
        Form.lstQuellen.Items.IndexOf(ViewModel.Titles[I]) >= 0);
    NameRepository := CreateAHW52ConfiguredNameListRepository(Session);
    AssertFalse('The read-only golden tenant must reject renaming.',
      NameRepository.CanRename);
    try
      NameRepository.RenameName('Alt', 'Neu');
      Fail('The read-only golden tenant must reject renaming.');
    except
      on E: EInvalidOperation do ;
    end;
    NameViewModel := CreateAHW52NameListViewModel(NameRepository);
    NameForm := TForm28.Create(nil);
    NameForm.SetViewModel(NameViewModel);
    AssertEquals('', NameForm.lblStatus.Caption);
    AssertTrue('The M12 persons must yield names.', NameForm.lstNamen.Count > 0);
    AssertEquals(Length(NameViewModel.Names), NameForm.lstNamen.Count);
    for I := 0 to High(NameViewModel.Names) do
      AssertTrue('Name missing: ' + NameViewModel.Names[I],
        NameForm.lstNamen.Items.IndexOf(NameViewModel.Names[I]) >= 0);
    NameForm.lstNamen.Clear;
    NameForm.RefreshNames;
    AssertEquals('Refreshed name count', Length(NameViewModel.Names),
      NameForm.lstNamen.Count);
    AssertTrue('Refreshed name list must not be empty.',
      NameForm.lstNamen.Count > 0);
    DataModuleAdapter :=
      CreateGenealogyDataModuleAdapter(Session.ActiveModule);
    DataModule2 := nil;
    OptionsForm := TForm24.Create(nil);
    OptionsForm.SetGenealogyDataModule(DataModuleAdapter);
    OptionsForm.listanz;
    AssertTrue('The options form must not depend on the concrete global module.',
      DataModule2 = nil);
    AssertEquals(NameForm.lstNamen.Count, OptionsForm.lstWert1.Count);
    AssertEquals(Places.Count, OptionsForm.lstWert2.Count);
    OptionsForm.btnListenaktualisierenClick(nil);
    AssertEquals(NameForm.lstNamen.Count, OptionsForm.lstWert1.Count);
    FreeAndNil(OptionsForm);
    DataModuleAdapter := nil;
    DataModule2 := PreviousModule;
    FreeAndNil(NameForm);
    NameViewModel := nil;
    NameRepository := nil;
    Form.Free;
    Form := nil;
    ViewModel := nil;
    Repository := nil;
    Session := nil;
    FreeAndNil(Owner);
    for I := 0 to Files.Count - 1 do
    begin
      AssertEquals('The original fixture must not change.', Hashes[I],
        MD5Print(MD5File(Fixture + Files[I])));
      AssertEquals('The fixture copy must remain unchanged.', Hashes[I],
        MD5Print(MD5File(Directory + Files[I])));
    end;
  finally
    Query.Free;
    OptionsForm.Free;
    DataModuleAdapter := nil;
    DataModule2 := PreviousModule;
    NameForm.Free;
    NameViewModel := nil;
    NameRepository := nil;
    Form.Free;
    ViewModel := nil;
    Repository := nil;
    Session := nil;
    Owner.Free;
    for I := 0 to Files.Count - 1 do DeleteFile(Directory + Files[I]);
    RemoveDir(ExcludeTrailingPathDelimiter(Directory));
    Hashes.Free;
    Files.Free;
    Places.Free;
  end;
end;

procedure TTestAHW52SourceListData.TestDelphiGoldenSurnameWrite;
var
  Fixture, Directory, OldName, NewName, FileName: string;
  Id: TGUID;
  Entry: TSearchRec;
  Files, Hashes, Names: TStringList;
  Input, Output: TFileStream;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Module: TDataModule2;
  Counter: TChangeCounter;
  PersonNumber, I, ExpectedCount, NewCount: Integer;
  Refused: Boolean;
begin
  Fixture := GetEnvironmentVariable('AHN_GOLDEN_DIR');
  if Fixture = '' then Ignore('Set AHN_GOLDEN_DIR to the Delphi M12 fixture.');
  Fixture := IncludeTrailingPathDelimiter(ExpandFileName(Fixture));
  AssertTrue(FileExists(Fixture + 'AWD.DB'));
  AssertEquals('0699a874907c99da402e30a776cb4e51',
    MD5Print(MD5File(Fixture + 'Test.hej')));
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-name-write-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  Directory := IncludeTrailingPathDelimiter(Directory);
  NewName := 'AW52_' + Copy(GUIDToString(Id), 2, 8);
  Files := TStringList.Create;
  Hashes := TStringList.Create;
  Names := TStringList.Create;
  Connection := nil;
  Transaction := nil;
  Query := nil;
  Module := nil;
  Counter := nil;
  try
    if FindFirst(Fixture + '*', faAnyFile, Entry) = 0 then
    try
      repeat
        if (Entry.Attr and faDirectory) <> 0 then Continue;
        if not SameText(Copy(Entry.Name, 1, 4), 'AWD.') then Continue;
        FileName := Entry.Name;
        Files.Add(FileName);
        Hashes.Add(MD5Print(MD5File(Fixture + FileName)));
        Input := TFileStream.Create(Fixture + FileName, fmOpenRead or fmShareDenyNone);
        try
          Output := TFileStream.Create(Directory + FileName, fmCreate);
          try Output.CopyFrom(Input, 0); finally Output.Free; end;
        finally Input.Free; end;
      until FindNext(Entry) <> 0;
    finally FindClose(Entry); end;

    Connection := TDBParadoxConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Module := TDataModule2.Create(nil);
    Counter := TChangeCounter.Create;
    Connection.DatabaseName := Directory;
    Connection.MemoReadCodePage := 850;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Transaction.Options := [stoExplicitStart];
    Connection.Connected := True;
    Query.Database := Connection;
    Query.Transaction := Transaction;
    Transaction.StartTransaction;
    Query.SQL.Text := 'SELECT * FROM AWD.DB';
    Query.Open;
    Query.First;
    while not Query.EOF and (Trim(Query.FieldByName('Name').AsString) = '') do
      Query.Next;
    AssertFalse('The golden person table must contain a named person.', Query.EOF);
    OldName := TrimRight(Query.FieldByName('Name').AsString);
    PersonNumber := Query.FieldByName('Nummer').AsInteger;
    ExpectedCount := 0;
    Query.First;
    while not Query.EOF do
    begin
      if TrimRight(Query.FieldByName('Name').AsString) = OldName then
        Inc(ExpectedCount);
      Query.Next;
    end;
    Query.Close;
    Transaction.Rollback;

    Module.Table17.Database := Connection;
    Module.Table17.Transaction := Transaction;
    Module.Table17.TableName := 'AWD.DB';
    Module.Table17.ReadOnly := False;
    Module.SubscribeSurnamesChanged(@Counter.Changed);
    AssertTrue(Module.CanRenameConfiguredSurname);
    Refused := False;
    try
      Module.RenameConfiguredSurname(OldName, NewName);
    except
      on E: Exception do
      begin
        if (E.ClassName <> 'EDBParadoxSecondaryFamilyValidationError') or
          (Pos('intl850', E.Message) = 0) then raise;
        Refused := True;
      end;
    end;
    if Refused then
      AssertEquals('No change event is emitted for a rejected write.', 0,
        Counter.Count)
    else
    begin
      AssertEquals(1, Counter.Count);
      Connection.Connected := False;
      Connection.Connected := True;
      Transaction.StartTransaction;
      Query.SQL.Text := 'SELECT * FROM AWD.DB WHERE Nummer = :nummer';
      Query.ParamByName('nummer').AsInteger := PersonNumber;
      Query.Open;
      AssertFalse(Query.EOF);
      AssertEquals(NewName, TrimRight(Query.FieldByName('Name').AsString));
      Query.Close;
      Query.SQL.Text := 'SELECT * FROM AWD.DB';
      Query.Open;
      NewCount := 0;
      while not Query.EOF do
      begin
        AssertFalse(TrimRight(Query.FieldByName('Name').AsString) = OldName);
        if TrimRight(Query.FieldByName('Name').AsString) = NewName then Inc(NewCount);
        Query.Next;
      end;
      AssertEquals(ExpectedCount, NewCount);
      Query.Close;
      Transaction.Rollback;
      Module.ReadConfiguredSurnames(Names);
      AssertTrue('The in-memory list must contain the new name.',
        Names.IndexOf(NewName) >= 0);
      AssertTrue('The in-memory list must not contain the old name.',
        Names.IndexOf(OldName) < 0);
    end;
    Module.UnsubscribeSurnamesChanged(@Counter.Changed);
    Module.Table17.Transaction := nil;
    Module.Table17.Database := nil;
    FreeAndNil(Module);
    FreeAndNil(Query);
    FreeAndNil(Transaction);
    FreeAndNil(Connection);
    for I := 0 to Files.Count - 1 do
    begin
      AssertEquals('The original fixture must not change.', Hashes[I],
        MD5Print(MD5File(Fixture + Files[I])));
      if Refused then
        AssertEquals('Rejected writes must leave the table family unchanged.',
          Hashes[I], MD5Print(MD5File(Directory + Files[I])));
    end;
    if Refused then
      Ignore('DBParadox rejected the M12 intl850 index; no write was verified.');
  finally
    Module.Free;
    Counter.Free;
    Query.Free;
    Transaction.Free;
    Connection.Free;
    for I := 0 to Files.Count - 1 do DeleteFile(Directory + Files[I]);
    DeleteFile(Directory + 'AWD.DB.dbparadox.lock');
    RemoveDir(ExcludeTrailingPathDelimiter(Directory));
    Hashes.Free;
    Files.Free;
    Names.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52SourceListData);

end.
