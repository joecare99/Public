unit tst_AHW52_PersonDraftTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52PersonDraft = class(TTestCase)
  private
    FPlausMeldungen: string;
    FPlausZeilen, FPlausFortschritte: Integer;
    FPlausLetzteBearbeitet, FPlausLetzteGesamt: Integer;
    procedure PlausFortschritt(ABearbeitet, AGesamt: Integer);
    function PlausZeile(ANummer: Integer; const AText: string): Integer;
  published
    procedure TestDraftDefaultsAndMemoryPostCancel;
    procedure TestDraftRejectsEmptyNameAndKeepsDraft;
    procedure TestDraftRejectsInvalidRelationInputs;
    procedure TestFreeDraftAndWriterCreateUnlinkedPerson;
    procedure TestWriterCreatesFatherAndUpdatesCurrentPerson;
    procedure TestWriterRejectsOccupiedParentSlot;
    procedure TestWriterCreatesSiblingWithParents;
    procedure TestWriterCreatesChildWithBothParents;
    procedure TestWriterCreatesCanonicalMarriageRowsWithLowerOwner;
    procedure TestWriterRollsBackPersonWhenMarriageInsertFails;
    procedure TestAdapterRefusesDraftWithoutWritableTenant;
    procedure TestAdapterDraftParallelCursorCancelAndCommit;
    procedure TestAdapterDeletePersonWithRelationsSplit;
    procedure TestDeletePersonCompensatesMarriageRowsOnPublishFailure;
    procedure TestAdapterPlausibilityCheckReadsConfiguredTenant;
    procedure TestMainWindowPlausibilityMenuAndFrameRows;
    procedure TestAdapterPersonListScanReadsConfiguredTenant;
    procedure TestMainWindowPersonListMenusAndFrameRows;
    procedure TestAdapterFilterAndNonLinkedRelationshipsReadConfiguredTenant;
    procedure TestMainWindowFilterMenusAndNonLinkedRelationships;
    procedure TestAdapterPrivacyFilterReadsConfiguredTenant;
    procedure TestMainWindowPrivacyModeMenus;
    procedure TestAdapterOrtslisteReadsConfiguredTenant;
    procedure TestMainWindowOrtslisteMenus;
    procedure TestMainWindowDraftEditsFieldsAndConfirms;
    procedure TestMainWindowFamilyDraftsAndRelations;
  end;

implementation

uses
  Classes, SysUtils, DB, BufDataset, SQLDB, SQLite3Conn, Forms, Graphics,
  GenealogyDataModuleAccess, AHNPersonenDaten, AHW52PersonDraft,
  AHW52PersonDraftWriter, AHW52FamilyRelationWriter,
  AHNFamilienVerknuepfungVertrag, AHNPersonenlisteVertrag,
  AHNPersonenlisteDruckVM, AHNAnzeigeVM, PrivacyModeState,
  AHW52HauptfensterViewModel, AHNDatenmodul, AHNDetails,
  AHNBearbeiten, DBCtrls, Menus,
  ComCtrls, StdCtrls, AHNHauptfenster, AHNAuswahl,
  DBParadoxRecordEncoder, DBParadoxTableFileBuilder, DBParadoxConnection,
  DBParadoxFamilyPublisher,
  tst_AHW52_MarriagePairDataModuleAdapterTests, AHW52BufDataset;
type
  TPersonenlistenFortschrittProbe = class(TInterfacedObject,
    IPersonenlistenFortschritt)
  public
    Nummern: string;
    Count: Integer;
    procedure Fortschritt(ANummer: Integer);
  end;

  TBeziehungsZeilenProbe = class
  public
    Anzahl: Integer;
    Nummern: string;
    function Hinzufuegen(ANummer: Integer;
      const AName, AVornamen: string): Integer;
  end;

  TCommitProbe = class
  public
    Calls: Integer;
    LastData: TPersonenEntwurfDaten;
    NextNumber: LongInt;
    function Commit(const AEntwurf: IPersonenEntwurf;
      const ADaten: TPersonenEntwurfDaten): LongInt;
  end;

procedure TPersonenlistenFortschrittProbe.Fortschritt(ANummer: Integer);
begin
  Inc(Count);
  Nummern := Nummern + IntToStr(ANummer) + ';';
end;

function TBeziehungsZeilenProbe.Hinzufuegen(ANummer: Integer;
  const AName, AVornamen: string): Integer;
begin
  Inc(Anzahl);
  Nummern := Nummern + IntToStr(ANummer) + ':' + AName + ' ' + AVornamen + ';';
  Result := Anzahl;
end;

function TCommitProbe.Commit(const AEntwurf: IPersonenEntwurf;
  const ADaten: TPersonenEntwurfDaten): LongInt;
begin
  if AEntwurf = nil then ;
  Inc(Calls);
  LastData := ADaten;
  Result := NextNumber;
end;

function CreateDraftSchema: TBufDataset;
const
  TextFields: array[0..5] of string =
    ('Name', 'Vornamen', 'Religion', 'Beruf', 'Gebort', 'Lebensort');
var
  I: Integer;
begin
  Result := TAHW52BufDataset.Create(nil);
  Result.FieldDefs.Add('Nummer', ftInteger);
  Result.FieldDefs.Add('Vater', ftInteger);
  Result.FieldDefs.Add('Mutter', ftInteger);
  for I := Low(TextFields) to High(TextFields) do
    Result.FieldDefs.Add(TextFields[I], ftString, 45);
  Result.FieldDefs.Add('Geschlecht', ftString, 1);
  Result.FieldDefs.Add('Lebt', ftString, 1);
  Result.FieldDefs.Add('Kommentar', ftMemo);
  Result.CreateDataset;
  Result.Open;
  Result.Append;
  Result.Post;
end;

function NewDraftWithProbe(ASchema: TDataSet; ANumber: LongInt;
  ABeziehung: TNeuePersonBeziehung; const AGender, AName: string;
  AVater, AMutter, APartner: Integer; AProbe: TCommitProbe;
  AVaterSurname: Boolean = True): TPersonenEntwurf;
begin
  if AProbe = nil then ;
  Result := TPersonenEntwurf.Create(ASchema, ANumber, ABeziehung,
    AGender, AName, AVater, AMutter, APartner, AVaterSurname,
    @AProbe.Commit);
end;

function SqliteConnection: TSQLite3Connection;
begin
  Result := TSQLite3Connection.Create(nil);
  Result.DatabaseName := ':memory:';
  Result.OpenFlags := [sofReadWrite, sofCreate, sofMemory];
  Result.Connected := True;
end;

procedure ExecSql(AConnection: TSQLConnection; const ASQL: string);
var
  Query: TSQLQuery;
  Transaction: TSQLTransaction;
begin
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Transaction.SQLConnection := AConnection;
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := Transaction;
    Transaction.StartTransaction;
    Query.SQL.Text := ASQL;
    Query.ExecSQL;
    Transaction.Commit;
  finally
    Query.Free;
    Transaction.Free;
  end;
end;

procedure CreatePersonSchema(AConnection: TSQLConnection);
begin
  ExecSql(AConnection,
    'create table persons (' +
    'Nummer integer primary key, Vater integer, Mutter integer, ' +
    'Name varchar(45), Vornamen varchar(45), Geschlecht varchar(1), ' +
    'Religion varchar(2), Beruf varchar(70), Gebtag varchar(2), ' +
    'Gebmonat varchar(2), Gebjahr varchar(4), Gebort varchar(40), ' +
    'Tauftag varchar(2), Taufmonat varchar(2), Taufjahr varchar(4), ' +
    'Taufort varchar(40), Taufpat varchar(120), Lebensort varchar(80), ' +
    'Sttag varchar(2), Stmonat varchar(2), Stjahr varchar(4), ' +
    'Stort varchar(40), Todesurs varchar(40), Begtag varchar(2), ' +
    'Begmonat varchar(2), Begjahr varchar(4), Begort varchar(40), ' +
    'Quelleg varchar(150), Quellet varchar(150), Quelles varchar(150), ' +
    'Quelleb varchar(150), Quelle varchar(150), Lebt varchar(1), ' +
    'Namex varchar(60), IDNR varchar(10), Kistat varchar(2), ' +
    'Hausname varchar(70), Rufname varchar(40), Kommentar text)');
end;

procedure CreateMarriageSchema(AConnection: TSQLConnection);
begin
  ExecSql(AConnection,
    'create table marriages (' +
    'Numr integer primary key autoincrement, ' +
    'Nummer integer not null, Epnum integer not null, ' +
    'Htag varchar(2), Hmonat varchar(2), Hjahr varchar(4), ' +
    'Hort varchar(40), Trauz varchar(120), ' +
    'Satag varchar(2), Samonat varchar(2), Sajahr varchar(4), ' +
    'Saort varchar(40), Satrauz varchar(120), Verbind varchar(20), ' +
    'Schtag varchar(2), Schmonat varchar(2), Schjahr varchar(4), ' +
    'Schort varchar(40), Hqu varchar(150), Saqu varchar(150), ' +
    'Schqu varchar(150), Indj varchar(4), Indm varchar(2))');
end;

procedure InsertPerson(AConnection: TSQLConnection; ANumber: Integer;
  const AName, AGiven, AGender: string; AVater: Integer = 0;
  AMutter: Integer = 0);
begin
  ExecSql(AConnection, Format(
    'insert into persons (Nummer, Vater, Mutter, Name, Vornamen, Geschlecht, Lebt) ' +
    'values (%d, %d, %d, %s, %s, %s, ''n'')',
    [ANumber, AVater, AMutter, QuotedStr(AName), QuotedStr(AGiven),
     QuotedStr(AGender)]));
end;

function ScalarInt(AConnection: TSQLConnection; const ASQL: string): Integer;
var
  Query: TSQLQuery;
  Transaction: TSQLTransaction;
begin
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Transaction.SQLConnection := AConnection;
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := Transaction;
    Transaction.StartTransaction;
    Query.SQL.Text := ASQL;
    Query.Open;
    if Query.IsEmpty then Result := -1 else Result := Query.Fields[0].AsInteger;
    Query.Close;
    Transaction.Commit;
  finally
    Query.Free;
    Transaction.Free;
  end;
end;

function ScalarText(AConnection: TSQLConnection; const ASQL: string): string;
var
  Query: TSQLQuery;
  Transaction: TSQLTransaction;
begin
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Transaction.SQLConnection := AConnection;
    Query.SQLConnection := AConnection;
    Query.SQLTransaction := Transaction;
    Transaction.StartTransaction;
    Query.SQL.Text := ASQL;
    Query.Open;
    if Query.IsEmpty then Result := '' else Result := Query.Fields[0].AsString;
    Query.Close;
    Transaction.Commit;
  finally
    Query.Free;
    Transaction.Free;
  end;
end;

procedure TTestAHW52PersonDraft.TestDraftDefaultsAndMemoryPostCancel;
var
  Schema: TBufDataset;
  Probe: TCommitProbe;
  Draft: TPersonenEntwurf;
  Data: TPersonenEntwurfDaten;
  Number: LongInt;
begin
  Schema := CreateDraftSchema;
  Probe := TCommitProbe.Create;
  try
    Probe.NextNumber := 99;

    Draft := NewDraftWithProbe(Schema, 42, npbVater, 'W', 'Müller', 0, 0, 0,
      Probe);
    try
      AssertEquals('m', Draft.Dataset.FieldByName('Geschlecht').AsString);
      AssertEquals('Müller', Draft.Dataset.FieldByName('Name').AsString);
      AssertEquals(0, Draft.Dataset.FieldByName('Vater').AsInteger);
      AssertTrue(Draft.DataSource.DataSet = Draft.Dataset);
    finally
      Draft.Free;
      Draft := nil;
    end;

    Draft := NewDraftWithProbe(Schema, 42, npbVater, 'W', 'Müller', 0, 0, 0,
      Probe, False);
    try
      AssertEquals('', Draft.Dataset.FieldByName('Name').AsString);
    finally
      Draft.Free;
      Draft := nil;
    end;

    Draft := NewDraftWithProbe(Schema, 42, npbMutter, 'M', 'Müller', 0, 0, 0,
      Probe);
    try
      AssertEquals('w', Draft.Dataset.FieldByName('Geschlecht').AsString);
      AssertEquals('(Müller)', Draft.Dataset.FieldByName('Name').AsString);
    finally
      Draft.Free;
      Draft := nil;
    end;

    Draft := NewDraftWithProbe(Schema, 42, npbPartnerFrau, 'M', 'Müller',
      0, 0, 0, Probe);
    try
      AssertEquals('w', Draft.Dataset.FieldByName('Geschlecht').AsString);
      AssertEquals('(Müller)', Draft.Dataset.FieldByName('Name').AsString);
    finally
      Draft.Free;
      Draft := nil;
    end;

    Draft := NewDraftWithProbe(Schema, 42, npbKind, 'W', 'Müller', 10, 11, 77,
      Probe);
    try
      AssertEquals(77, Draft.Dataset.FieldByName('Vater').AsInteger);
      AssertEquals(42, Draft.Dataset.FieldByName('Mutter').AsInteger);
      AssertEquals('Müller', Draft.Dataset.FieldByName('Name').AsString);
    finally
      Draft.Free;
      Draft := nil;
    end;

    Draft := NewDraftWithProbe(Schema, 42, npbGeschwister, 'W', 'Müller',
      10, 11, 0, Probe);
    try
      AssertEquals(10, Draft.Dataset.FieldByName('Vater').AsInteger);
      AssertEquals(11, Draft.Dataset.FieldByName('Mutter').AsInteger);
      AssertEquals('Müller', Draft.Dataset.FieldByName('Name').AsString);
    finally
      Draft.Free;
      Draft := nil;
    end;

    Draft := NewDraftWithProbe(Schema, 42, npbVater, 'W', 'Müller', 0, 0, 0,
      Probe);
    try
      Draft.Dataset.Edit;
      Draft.Dataset.FieldByName('Name').AsString := 'PostOnly';
      Draft.Dataset.Post;
      AssertEquals(0, Probe.Calls);
      AssertEquals('PostOnly', Draft.Dataset.FieldByName('Name').AsString);
      Draft.Dataset.Edit;
      Draft.Dataset.FieldByName('Name').AsString := 'CancelOnly';
      Draft.Dataset.Cancel;
      AssertEquals('PostOnly', Draft.Dataset.FieldByName('Name').AsString);
      Draft.Dataset.Edit;
      Draft.Dataset.FieldByName('Name').AsString := 'Müller';
      Draft.Dataset.FieldByName('Vornamen').AsString := 'Hans';
      Draft.Dataset.Post;
      Number := Draft.Bestaetigen;
      AssertEquals(99, Number);
      AssertEquals(1, Probe.Calls);
      Data := Probe.LastData;
      AssertEquals('Müller', Data.Name);
      AssertEquals('Hans', Data.Vornamen);
      AssertEquals('m', Data.Geschlecht);
      AssertFalse('Draft must be inactive after commit.', Draft.Aktiv);
      AssertEquals(0, Draft.Dataset.RecordCount);
    finally
      Draft.Free;
      Draft := nil;
    end;
  finally
    Probe.Free;
    Schema.Free;
  end;
end;

procedure TTestAHW52PersonDraft.TestDraftRejectsEmptyNameAndKeepsDraft;
var
  Schema: TBufDataset;
  Probe: TCommitProbe;
  Draft: TPersonenEntwurf;
  Rejected: Boolean;
begin
  Schema := CreateDraftSchema;
  Probe := TCommitProbe.Create;
  try
    Probe.NextNumber := 7;
    Draft := NewDraftWithProbe(Schema, 42, npbVater, 'W', '', 0, 0, 0,
      Probe, False);
    try
      Draft.Dataset.Edit;
      Draft.Dataset.FieldByName('Name').AsString := '';
      Draft.Dataset.FieldByName('Vornamen').AsString := '';
      Draft.Dataset.Post;
      Rejected := False;
      try
        Draft.Bestaetigen;
      except
        on E: EDataModuleWriteRequestInvalid do Rejected := True;
      end;
      AssertTrue('Empty name and given name must be rejected.', Rejected);
      AssertEquals(0, Probe.Calls);
      AssertTrue('Failed commit must keep draft active.', Draft.Aktiv);
      AssertEquals(1, Draft.Dataset.RecordCount);
    finally
      Draft.Free;
      Draft := nil;
    end;
  finally
    Probe.Free;
    Schema.Free;
  end;
end;

procedure TTestAHW52PersonDraft.TestDraftRejectsInvalidRelationInputs;
var
  Schema: TBufDataset;
  Probe: TCommitProbe;
  Rejected: Boolean;
begin
  Schema := CreateDraftSchema;
  Probe := TCommitProbe.Create;
  try
    Rejected := False;
    try
      TPersonenEntwurf.Create(Schema, 42, npbGeschwister, 'W', 'Müller',
        0, 0, 0, True, @Probe.Commit);
    except
      on E: EDataModuleWriteRequestInvalid do Rejected := True;
    end;
    AssertTrue('Sibling without a parent must be rejected.', Rejected);

    Rejected := False;
    try
      TPersonenEntwurf.Create(Schema, 42, npbKind, '', 'Müller',
        0, 0, 0, True, @Probe.Commit);
    except
      on E: EDataModuleWriteRequestInvalid do Rejected := True;
    end;
    AssertTrue('Child with unknown reference gender must be rejected.', Rejected);

    Rejected := False;
    try
      TPersonenEntwurf.Create(Schema, 0, npbVater, 'W', 'Müller',
        0, 0, 0, True, @Probe.Commit);
    except
      on E: EDataModuleWriteRequestInvalid do Rejected := True;
    end;
    AssertTrue('Draft without current person must be rejected.', Rejected);
  finally
    Probe.Free;
    Schema.Free;
  end;
end;

procedure TTestAHW52PersonDraft.TestFreeDraftAndWriterCreateUnlinkedPerson;
var
  Schema: TBufDataset;
  Probe: TCommitProbe;
  Draft: TPersonenEntwurf;
  Connection: TSQLite3Connection;
  Data: TPersonenEntwurfDaten;
  NewNumber: LongInt;
begin
  Schema := CreateDraftSchema;
  Probe := TCommitProbe.Create;
  Connection := SqliteConnection;
  try
    Probe.NextNumber := 12;
    Draft := NewDraftWithProbe(Schema, 0, npbAllgemein, '', '', 0, 0, 0,
      Probe);
    try
      AssertTrue('A free draft must be active.', Draft.Aktiv);
      AssertEquals('', Draft.Dataset.FieldByName('Name').AsString);
      AssertEquals('', Draft.Dataset.FieldByName('Geschlecht').AsString);
      AssertEquals(0, Draft.Dataset.FieldByName('Vater').AsInteger);
      AssertEquals(0, Draft.Dataset.FieldByName('Mutter').AsInteger);
      Draft.Dataset.Edit;
      Draft.Dataset.FieldByName('Name').AsString := 'Frei';
      Draft.Dataset.FieldByName('Vornamen').AsString := 'Neu';
      Draft.Dataset.Post;
      AssertEquals(12, Draft.Bestaetigen);
      AssertEquals('Frei', Probe.LastData.Name);
    finally
      Draft.Free;
    end;

    CreatePersonSchema(Connection);
    CreateMarriageSchema(Connection);
    InsertPerson(Connection, 10, 'Mueller', 'Anna', 'W');
    Data := Default(TPersonenEntwurfDaten);
    Data.Name := 'Frei';
    Data.Vornamen := 'Neu';
    Data.Geschlecht := 'w';
    NewNumber := CommitPersonDraft(Connection, 'persons', '', '', 0,
      npbAllgemein, '', 0, 0, 0, Data);
    AssertEquals(11, NewNumber);
    AssertEquals('Frei', ScalarText(Connection,
      'select Name from persons where Nummer = 11'));
    AssertEquals(0, ScalarInt(Connection,
      'select Vater from persons where Nummer = 11'));
    AssertEquals(0, ScalarInt(Connection,
      'select Mutter from persons where Nummer = 11'));
    AssertEquals(0, ScalarInt(Connection,
      'select Vater from persons where Nummer = 10'));
  finally
    Connection.Free;
    Probe.Free;
    Schema.Free;
  end;
end;

procedure TTestAHW52PersonDraft.TestWriterCreatesFatherAndUpdatesCurrentPerson;
var
  Connection: TSQLite3Connection;
  Data: TPersonenEntwurfDaten;
  NewNumber: LongInt;
begin
  Connection := SqliteConnection;
  try
    CreatePersonSchema(Connection);
    CreateMarriageSchema(Connection);
    InsertPerson(Connection, 10, 'Müller', 'Anna', 'W');
    Data := Default(TPersonenEntwurfDaten);
    Data.Name := 'Müller';
    Data.Vornamen := 'Hans';
    Data.Geschlecht := 'm';
    Data.Beruf := 'Lehrer';
    Data.Gebjahr := '1900';
    Data.Kommentar := 'Synthetisch';
    NewNumber := CommitPersonDraft(Connection, 'persons', '', '', 10,
      npbVater, 'W', 0, 0, 0, Data);
    AssertEquals(11, NewNumber);
    AssertEquals(11, ScalarInt(Connection,
      'select Vater from persons where Nummer = 10'));
    AssertEquals('Müller', ScalarText(Connection,
      'select Name from persons where Nummer = 11'));
    AssertEquals('Hans', ScalarText(Connection,
      'select Vornamen from persons where Nummer = 11'));
    AssertEquals('m', ScalarText(Connection,
      'select Geschlecht from persons where Nummer = 11'));
    AssertEquals('Lehrer', ScalarText(Connection,
      'select Beruf from persons where Nummer = 11'));
    AssertEquals('1900', ScalarText(Connection,
      'select Gebjahr from persons where Nummer = 11'));
    AssertEquals('Synthetisch', ScalarText(Connection,
      'select Kommentar from persons where Nummer = 11'));
    AssertEquals(0, ScalarInt(Connection,
      'select count(*) from marriages'));
  finally
    Connection.Free;
  end;
end;

procedure TTestAHW52PersonDraft.TestWriterRejectsOccupiedParentSlot;
var
  Connection: TSQLite3Connection;
  Data: TPersonenEntwurfDaten;
  Rejected: Boolean;
begin
  Connection := SqliteConnection;
  try
    CreatePersonSchema(Connection);
    CreateMarriageSchema(Connection);
    InsertPerson(Connection, 10, 'Müller', 'Anna', 'W', 5, 0);
    Data := Default(TPersonenEntwurfDaten);
    Data.Name := 'Müller';
    Data.Vornamen := 'Hans';
    Data.Geschlecht := 'm';
    Rejected := False;
    try
      CommitPersonDraft(Connection, 'persons', '', '', 10, npbVater,
        'W', 5, 0, 0, Data);
    except
      on E: EPersonDraftConflict do Rejected := True;
    end;
    AssertTrue('Occupied parent slot must be rejected.', Rejected);
    AssertEquals(1, ScalarInt(Connection,
      'select count(*) from persons'));
    AssertEquals(5, ScalarInt(Connection,
      'select Vater from persons where Nummer = 10'));
  finally
    Connection.Free;
  end;
end;

procedure TTestAHW52PersonDraft.TestWriterCreatesSiblingWithParents;
var
  Connection: TSQLite3Connection;
  Data: TPersonenEntwurfDaten;
  NewNumber: LongInt;
begin
  Connection := SqliteConnection;
  try
    CreatePersonSchema(Connection);
    CreateMarriageSchema(Connection);
    InsertPerson(Connection, 10, 'Müller', 'Anna', 'W', 5, 6);
    Data := Default(TPersonenEntwurfDaten);
    Data.Name := 'Müller';
    Data.Vornamen := 'Lena';
    Data.Geschlecht := 'w';
    Data.Vater := 99;
    Data.Mutter := 98;
    NewNumber := CommitPersonDraft(Connection, 'persons', '', '', 10,
      npbGeschwister, 'W', 5, 6, 0, Data);
    AssertEquals(11, NewNumber);
    AssertEquals(5, ScalarInt(Connection,
      'select Vater from persons where Nummer = 11'));
    AssertEquals(6, ScalarInt(Connection,
      'select Mutter from persons where Nummer = 11'));
  finally
    Connection.Free;
  end;
end;

procedure TTestAHW52PersonDraft.TestWriterCreatesChildWithBothParents;
var
  Connection: TSQLite3Connection;
  Data: TPersonenEntwurfDaten;
  NewNumber: LongInt;
begin
  Connection := SqliteConnection;
  try
    CreatePersonSchema(Connection);
    CreateMarriageSchema(Connection);
    InsertPerson(Connection, 10, 'Müller', 'Anna', 'W');
    InsertPerson(Connection, 20, 'Schmidt', 'Paul', 'M');
    Data := Default(TPersonenEntwurfDaten);
    Data.Name := 'Müller';
    Data.Vornamen := 'Kind';
    Data.Geschlecht := 'w';
    NewNumber := CommitPersonDraft(Connection, 'persons', '', '', 10,
      npbKind, 'W', 0, 0, 20, Data);
    AssertEquals(21, NewNumber);
    AssertEquals(20, ScalarInt(Connection,
      'select Vater from persons where Nummer = 21'));
    AssertEquals(10, ScalarInt(Connection,
      'select Mutter from persons where Nummer = 21'));
  finally
    Connection.Free;
  end;
end;

procedure TTestAHW52PersonDraft.TestWriterCreatesCanonicalMarriageRowsWithLowerOwner;
var
  Connection: TSQLite3Connection;
  Data: TPersonenEntwurfDaten;
  NewNumber: LongInt;
begin
  Connection := SqliteConnection;
  try
    CreatePersonSchema(Connection);
    CreateMarriageSchema(Connection);
    InsertPerson(Connection, 10, 'Müller', 'Anna', 'W');
    ExecSql(Connection, 'create table reservations (Num integer)');
    ExecSql(Connection, 'insert into reservations (Num) values (5)');
    Data := Default(TPersonenEntwurfDaten);
    Data.Name := '(Müller)';
    Data.Vornamen := 'Paul';
    Data.Geschlecht := 'm';
    NewNumber := CommitPersonDraft(Connection, 'persons', 'marriages',
      'reservations', 10, npbPartnerMann, 'W', 0, 0, 0, Data);
    AssertEquals(5, NewNumber);
    AssertEquals(0, ScalarInt(Connection,
      'select count(*) from reservations'));
    AssertEquals(2, ScalarInt(Connection,
      'select count(*) from marriages'));
    AssertEquals(1, ScalarInt(Connection,
      'select count(*) from marriages where Nummer = 5 and Epnum = 10'));
    AssertEquals(1, ScalarInt(Connection,
      'select count(*) from marriages where Nummer = 10 and Epnum = 5'));
    AssertEquals('Eheschliessung', ScalarText(Connection,
      'select Verbind from marriages where Nummer = 5 and Epnum = 10'));
  finally
    Connection.Free;
  end;
end;

procedure TTestAHW52PersonDraft.TestWriterRollsBackPersonWhenMarriageInsertFails;
var
  Connection: TSQLite3Connection;
  Data: TPersonenEntwurfDaten;
  Rejected: Boolean;
begin
  Connection := SqliteConnection;
  try
    CreatePersonSchema(Connection);
    CreateMarriageSchema(Connection);
    InsertPerson(Connection, 10, 'Müller', 'Anna', 'W');
    ExecSql(Connection,
      'create trigger fail_marriage before insert on marriages ' +
      'begin select raise(fail, ''synthetic failure''); end');
    Data := Default(TPersonenEntwurfDaten);
    Data.Name := '(Müller)';
    Data.Vornamen := 'Paul';
    Data.Geschlecht := 'm';
    Rejected := False;
    try
      CommitPersonDraft(Connection, 'persons', 'marriages', '', 10,
        npbPartnerMann, 'W', 0, 0, 0, Data);
    except
      on E: Exception do Rejected := True;
    end;
    AssertTrue('Marriage failure must abort the draft commit.', Rejected);
    AssertEquals(1, ScalarInt(Connection,
      'select count(*) from persons'));
    AssertEquals(0, ScalarInt(Connection,
      'select count(*) from marriages'));
  finally
    Connection.Free;
  end;
end;

procedure WriteSyntheticDraftPersonTable(const FileName: string);
const
  FieldCount = 6;
  FieldNames: array[0..FieldCount - 1] of string =
    ('Nummer', 'Vater', 'Mutter', 'Name', 'Vornamen', 'Geschlecht');
  FieldTypes: array[0..FieldCount - 1] of Byte =
    ($04, $04, $04, $01, $01, $01);
  FieldWidths: array[0..FieldCount - 1] of Byte = (4, 4, 4, 45, 45, 1);
var
  Template, IndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Built: TDBParadoxBuiltFiles;
  Stream: TFileStream;
  I, RecordSize, TableNameOffset, FieldNamesOffset: SizeInt;
begin
  Template := nil;
  IndexTemplate := nil;
  Fields := nil;
  Rows := nil;
  RecordSize := 0;
  for I := 0 to FieldCount - 1 do
    Inc(RecordSize, FieldWidths[I]);
  SetLength(Template, $800);
  FillChar(Template[0], Length(Template), 0);
  Template[0] := Byte(RecordSize);
  Template[1] := Byte(RecordSize shr 8);
  Template[3] := 8;
  Template[5] := 2;
  Template[$21] := FieldCount;
  Template[$23] := 1;
  Template[$39] := $0C;
  TableNameOffset := $78 + FieldCount * 2 + 4 + FieldCount * 4;
  Move('SyntheticPerson'#0, Template[TableNameOffset],
    Length('SyntheticPerson') + 1);
  FieldNamesOffset := TableNameOffset + 261;
  for I := 0 to FieldCount - 1 do
  begin
    Template[$78 + I * 2] := FieldTypes[I];
    Template[$79 + I * 2] := FieldWidths[I];
    Move(FieldNames[I][1], Template[FieldNamesOffset],
      Length(FieldNames[I]));
    Inc(FieldNamesOffset, Length(FieldNames[I]) + 1);
  end;
  Inc(FieldNamesOffset, FieldCount * SizeOf(Word));
  Move('intl850', Template[FieldNamesOffset], Length('intl850'));

  SetLength(IndexTemplate, $800);
  FillChar(IndexTemplate[0], Length(IndexTemplate), 0);
  IndexTemplate[0] := 10;
  IndexTemplate[3] := 8;
  IndexTemplate[4] := 1;
  IndexTemplate[5] := 2;
  IndexTemplate[$21] := 1;
  IndexTemplate[$58] := $04;
  IndexTemplate[$59] := 4;

  SetLength(Fields, FieldCount);
  for I := 0 to FieldCount - 1 do
  begin
    Fields[I].Name := FieldNames[I];
    Fields[I].TypeCode := FieldTypes[I];
    Fields[I].Length := FieldWidths[I];
  end;
  SetLength(Rows, 2);
  SetLength(Rows[0], FieldCount);
  Rows[0][0] := '10';
  Rows[0][1] := '0';
  Rows[0][2] := '0';
  Rows[0][3] := 'Mueller';
  Rows[0][4] := 'Anna';
  Rows[0][5] := 'W';
  SetLength(Rows[1], FieldCount);
  Rows[1][0] := '20';
  Rows[1][1] := '0';
  Rows[1][2] := '0';
  Rows[1][3] := 'Schmidt';
  Rows[1][4] := 'Paul';
  Rows[1][5] := 'M';
  Built := BuildDBParadoxTableFiles(Template, IndexTemplate, Fields, 0, Rows);

  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Built.DatabaseFile[0], Length(Built.DatabaseFile));
  finally
    Stream.Free;
  end;
  Stream := TFileStream.Create(ChangeFileExt(FileName, '.PX'), fmCreate);
  try
    Stream.WriteBuffer(Built.PrimaryIndexFile[0],
      Length(Built.PrimaryIndexFile));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticFullDraftPersonTable(const FileName: string;
  IncludeChild: Boolean = False);
const
  FieldCount = 39;
  FieldNames: array[0..FieldCount - 1] of string = (
    'Nummer', 'Vater', 'Mutter', 'Name', 'Vornamen', 'Geschlecht',
    'Religion', 'Beruf', 'Gebtag', 'Gebmonat', 'Gebjahr', 'Gebort',
    'Tauftag', 'Taufmonat', 'Taufjahr', 'Taufort', 'Taufpat', 'Lebensort',
    'Sttag', 'Stmonat', 'Stjahr', 'Stort', 'Todesurs', 'Begtag', 'Begmonat',
    'Begjahr', 'Begort', 'Quelleg', 'Quellet', 'Quelles', 'Quelleb',
    'Quelle', 'Lebt', 'Namex', 'IDNR', 'Kistat', 'Hausname', 'Rufname',
    'Kommentar');
  FieldWidths: array[0..FieldCount - 1] of Byte = (
    4, 4, 4, 15, 15, 1, 2, 20, 2, 2, 4, 20,
    2, 2, 4, 20, 20, 20, 2, 2, 4, 20, 20, 2, 2, 4, 20,
    20, 20, 20, 20, 20, 1, 20, 10, 2, 20, 20, 80);
var
  Template, IndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Built: TDBParadoxBuiltFiles;
  Stream: TFileStream;
  I, RecordSize, TableNameOffset, FieldNamesOffset: SizeInt;
begin
  Template := nil;
  IndexTemplate := nil;
  Fields := nil;
  Rows := nil;
  RecordSize := 0;
  for I := 0 to FieldCount - 1 do
    Inc(RecordSize, FieldWidths[I]);
  SetLength(Template, $800);
  FillChar(Template[0], Length(Template), 0);
  Template[0] := Byte(RecordSize);
  Template[1] := Byte(RecordSize shr 8);
  Template[3] := 8;
  Template[5] := 2;
  Template[$21] := FieldCount;
  Template[$23] := 1;
  Template[$39] := $0C;
  TableNameOffset := $78 + FieldCount * 2 + 4 + FieldCount * 4;
  Move('SyntheticPerson'#0, Template[TableNameOffset],
    Length('SyntheticPerson') + 1);
  FieldNamesOffset := TableNameOffset + 261;
  for I := 0 to FieldCount - 1 do
  begin
    if I < 3 then Template[$78 + I * 2] := $04
    else Template[$78 + I * 2] := $01;
    Template[$79 + I * 2] := FieldWidths[I];
    Move(FieldNames[I][1], Template[FieldNamesOffset],
      Length(FieldNames[I]));
    Inc(FieldNamesOffset, Length(FieldNames[I]) + 1);
  end;
  Inc(FieldNamesOffset, FieldCount * SizeOf(Word));
  Move('intl850', Template[FieldNamesOffset], Length('intl850'));

  SetLength(IndexTemplate, $800);
  FillChar(IndexTemplate[0], Length(IndexTemplate), 0);
  IndexTemplate[0] := 10;
  IndexTemplate[3] := 8;
  IndexTemplate[4] := 1;
  IndexTemplate[5] := 2;
  IndexTemplate[$21] := 1;
  IndexTemplate[$58] := $04;
  IndexTemplate[$59] := 4;

  SetLength(Fields, FieldCount);
  for I := 0 to FieldCount - 1 do
  begin
    Fields[I].Name := FieldNames[I];
    if I < 3 then Fields[I].TypeCode := $04 else Fields[I].TypeCode := $01;
    Fields[I].Length := FieldWidths[I];
  end;
  if IncludeChild then SetLength(Rows, 3) else SetLength(Rows, 2);
  SetLength(Rows[0], FieldCount);
  for I := 0 to FieldCount - 1 do Rows[0][I] := '';
  Rows[0][0] := '10';
  Rows[0][3] := 'Mueller';
  Rows[0][4] := 'Anna';
  Rows[0][5] := 'W';
  SetLength(Rows[1], FieldCount);
  for I := 0 to FieldCount - 1 do Rows[1][I] := '';
  Rows[1][0] := '20';
  Rows[1][3] := 'Schmidt';
  Rows[1][4] := 'Paul';
  Rows[1][5] := 'M';
  if IncludeChild then
  begin
    SetLength(Rows[2], FieldCount);
    for I := 0 to FieldCount - 1 do Rows[2][I] := '';
    Rows[2][0] := '30';
    Rows[2][1] := '10';
    Rows[2][2] := '20';
    Rows[2][3] := 'Kind';
    Rows[2][4] := 'Lena';
    Rows[2][5] := 'W';
  end;
  Built := BuildDBParadoxTableFiles(Template, IndexTemplate, Fields, 0, Rows);

  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Built.DatabaseFile[0], Length(Built.DatabaseFile));
  finally
    Stream.Free;
  end;
  Stream := TFileStream.Create(ChangeFileExt(FileName, '.PX'), fmCreate);
  try
    Stream.WriteBuffer(Built.PrimaryIndexFile[0],
      Length(Built.PrimaryIndexFile));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticFilterPersonTable(const FileName: string);
const
  FieldCount = 39;
  FieldNames: array[0..FieldCount - 1] of string = (
    'Nummer', 'Vater', 'Mutter', 'Name', 'Vornamen', 'Geschlecht',
    'Religion', 'Beruf', 'Gebtag', 'Gebmonat', 'Gebjahr', 'Gebort',
    'Tauftag', 'Taufmonat', 'Taufjahr', 'Taufort', 'Taufpat', 'Lebensort',
    'Sttag', 'Stmonat', 'Stjahr', 'Stort', 'Todesurs', 'Begtag', 'Begmonat',
    'Begjahr', 'Begort', 'Quelleg', 'Quellet', 'Quelles', 'Quelleb',
    'Quelle', 'Lebt', 'Namex', 'IDNR', 'Kistat', 'Hausname', 'Rufname',
    'Kommentar');
  FieldWidths: array[0..FieldCount - 1] of Byte = (
    4, 4, 4, 15, 15, 1, 2, 20, 2, 2, 4, 20,
    2, 2, 4, 20, 20, 20, 2, 2, 4, 20, 20, 2, 2, 4, 20,
    20, 20, 20, 20, 20, 1, 20, 10, 2, 20, 20, 80);
var
  Template, IndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Built: TDBParadoxBuiltFiles;
  Stream: TFileStream;
  I, J, RecordSize, TableNameOffset, FieldNamesOffset: SizeInt;
begin
  Template := nil;
  IndexTemplate := nil;
  Fields := nil;
  Rows := nil;
  RecordSize := 0;
  for I := 0 to FieldCount - 1 do
    Inc(RecordSize, FieldWidths[I]);
  SetLength(Template, $800);
  FillChar(Template[0], Length(Template), 0);
  Template[0] := Byte(RecordSize);
  Template[1] := Byte(RecordSize shr 8);
  Template[3] := 8;
  Template[5] := 2;
  Template[$21] := FieldCount;
  Template[$23] := 1;
  Template[$39] := $0C;
  TableNameOffset := $78 + FieldCount * 2 + 4 + FieldCount * 4;
  Move('SyntheticFilter'#0, Template[TableNameOffset],
    Length('SyntheticFilter') + 1);
  FieldNamesOffset := TableNameOffset + 261;
  for I := 0 to FieldCount - 1 do
  begin
    if I < 3 then Template[$78 + I * 2] := $04
    else Template[$78 + I * 2] := $01;
    Template[$79 + I * 2] := FieldWidths[I];
    Move(FieldNames[I][1], Template[FieldNamesOffset],
      Length(FieldNames[I]));
    Inc(FieldNamesOffset, Length(FieldNames[I]) + 1);
  end;
  Inc(FieldNamesOffset, FieldCount * SizeOf(Word));
  Move('intl850', Template[FieldNamesOffset], Length('intl850'));

  SetLength(IndexTemplate, $800);
  FillChar(IndexTemplate[0], Length(IndexTemplate), 0);
  IndexTemplate[0] := 10;
  IndexTemplate[3] := 8;
  IndexTemplate[4] := 1;
  IndexTemplate[5] := 2;
  IndexTemplate[$21] := 1;
  IndexTemplate[$58] := $04;
  IndexTemplate[$59] := 4;

  SetLength(Fields, FieldCount);
  for I := 0 to FieldCount - 1 do
  begin
    Fields[I].Name := FieldNames[I];
    if I < 3 then Fields[I].TypeCode := $04 else Fields[I].TypeCode := $01;
    Fields[I].Length := FieldWidths[I];
  end;
  SetLength(Rows, 5);
  for I := 0 to High(Rows) do
  begin
    SetLength(Rows[I], FieldCount);
    for J := 0 to FieldCount - 1 do
      Rows[I][J] := '';
  end;
  Rows[0][0] := '10';
  Rows[0][3] := 'Mueller';
  Rows[0][4] := 'Anna';
  Rows[0][5] := 'W';
  Rows[0][10] := '1900';
  Rows[0][11] := 'Bonn';
  Rows[0][14] := '1901';
  Rows[0][15] := 'Koeln';
  Rows[0][17] := 'Bonn';
  Rows[0][33] := 'AKA verh. Familie';
  Rows[0][34] := 'A-1';
  Rows[0][36] := 'Lindenhof';
  Rows[0][38] := 'Kommentar Anna';
  Rows[1][0] := '20';
  Rows[1][3] := 'Schmidt';
  Rows[1][4] := 'Paul';
  Rows[1][5] := 'M';
  Rows[1][10] := '1960';
  Rows[1][11] := 'Berlin';
  Rows[1][14] := '1961';
  Rows[1][15] := 'Hamburg';
  Rows[1][17] := 'Hamburg';
  Rows[1][21] := 'Muenchen';
  Rows[1][34] := 'B-2';
  Rows[1][36] := 'Eichenhof';
  Rows[2][0] := '30';
  Rows[2][3] := 'Mueller';
  Rows[2][4] := 'Anna';
  Rows[2][5] := 'W';
  Rows[2][10] := '1940';
  Rows[2][11] := 'Bonn';
  Rows[2][14] := '1941';
  Rows[2][34] := 'A-2';
  Rows[2][36] := 'Lindenhof';
  Rows[3][0] := '40';
  Rows[3][1] := '10';
  Rows[3][2] := '20';
  Rows[3][3] := 'Kind';
  Rows[3][4] := 'Lena';
  Rows[3][5] := 'W';
  Rows[3][10] := '1930';
  Rows[3][11] := 'Wien';
  Rows[3][14] := '1931';
  Rows[4][0] := '50';
  Rows[4][1] := '10';
  Rows[4][2] := '30';
  Rows[4][3] := 'Kind';
  Rows[4][4] := 'Zwei';
  Rows[4][5] := 'W';
  Rows[4][10] := '1950';
  Rows[4][11] := 'Bonn';
  Rows[4][14] := '1950';
  Rows[4][15] := 'Koeln';
  Rows[4][17] := 'Berlin';
  Built := BuildDBParadoxTableFiles(Template, IndexTemplate, Fields, 0, Rows);

  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Built.DatabaseFile[0], Length(Built.DatabaseFile));
  finally
    Stream.Free;
  end;
  Stream := TFileStream.Create(ChangeFileExt(FileName, '.PX'), fmCreate);
  try
    Stream.WriteBuffer(Built.PrimaryIndexFile[0],
      Length(Built.PrimaryIndexFile));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticDraftPlaceTable(const FileName: string);
const
  HeaderSize = $800;
  BlockSize = $800;
  FieldCount = 13;
  FieldNames: array[0..FieldCount - 1] of string = (
    'Ort', 'PLZ', 'Land', 'RegBez', 'Gov', 'Bland', 'Gde', 'Pfr', 'Lkr',
    'Abk', 'Lg', 'Bg', 'Maid');
  FieldWidths: array[0..FieldCount - 1] of Byte = (
    40, 10, 50, 50, 30, 50, 50, 50, 50, 30, 30, 30, 10);
var
  Data: TBytes;
  Stream: TFileStream;
  I, Offset, RecordSize, TableNameOffset: Integer;
begin
  Data := nil;
  RecordSize := 0;
  for I := 0 to FieldCount - 1 do
    Inc(RecordSize, FieldWidths[I]);
  SetLength(Data, HeaderSize + BlockSize);
  FillChar(Data[0], Length(Data), 0);
  Data[0] := Byte(RecordSize);
  Data[1] := Byte(RecordSize shr 8);
  Data[3] := HeaderSize shr 8;
  Data[5] := 2;
  Data[6] := 2;
  Data[$0C] := 1;
  Data[$0E] := 1;
  Data[$10] := 1;
  Data[$21] := FieldCount;
  Data[$39] := $0C;
  for I := 0 to FieldCount - 1 do
  begin
    Data[$78 + I * 2] := $01;
    Data[$79 + I * 2] := FieldWidths[I];
  end;
  TableNameOffset := $78 + FieldCount * 2 + 4 + FieldCount * 4;
  Move('SyntheticPlace'#0, Data[TableNameOffset],
    Length('SyntheticPlace') + 1);
  Offset := TableNameOffset + 261;
  for I := 0 to FieldCount - 1 do
  begin
    Move(FieldNames[I][1], Data[Offset], Length(FieldNames[I]));
    Inc(Offset, Length(FieldNames[I]) + 1);
  end;
  Inc(Offset, FieldCount * SizeOf(Word));
  Move('intl850', Data[Offset], 7);
  Data[HeaderSize + 4] := Byte(RecordSize and $FF);
  Data[HeaderSize + 5] := Byte(RecordSize shr 8);
  Move('Bonn', Data[HeaderSize + 6], 4);
  Move('Koeln', Data[HeaderSize + 6 + RecordSize], 5);
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure TTestAHW52PersonDraft.TestAdapterDraftParallelCursorCancelAndCommit;
var
  Root: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Selection: TDataSource;
  Draft: IPersonenEntwurf;
  Rejected: Boolean;
  NewNumber: LongInt;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52DraftTenant-' + IntToStr(GetTickCount64);
  if not ForceDirectories(Root) then
    raise Exception.Create('Could not create synthetic draft tenant.');
  Module := nil;
  Adapter := nil;
  Draft := nil;
  try
    WriteSyntheticDraftPersonTable(
      IncludeTrailingPathDelimiter(Root) + 'AWD.DB');
    CreateSyntheticMarriageFamily(Root, '10', '20');
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Root);
    Selection := Module.OpenConfiguredPersonSelection;
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    AssertEquals(10, Selection.DataSet.FieldByName('Nummer').AsInteger);

    Draft := Adapter.BeginnePersonenEntwurf(10, npbVater, 'W', 0, 0);
    AssertTrue('Draft must be active.', Draft.Aktiv);
    AssertEquals('Mueller',
      Draft.DataSource.DataSet.FieldByName('Name').AsString);
    AssertEquals('m',
      Draft.DataSource.DataSet.FieldByName('Geschlecht').AsString);

    Rejected := False;
    try
      Adapter.BeginnePersonenEntwurf(10, npbMutter, 'W', 0, 0);
    except
      on E: EDataModuleWriteState do Rejected := True;
    end;
    AssertTrue('A second parallel draft must be rejected.', Rejected);

    Selection.DataSet.Locate('Nummer', 20, []);
    AssertFalse('A person cursor change must cancel the draft.',
      Draft.Aktiv);
    AssertEquals(0, Draft.DataSource.DataSet.RecordCount);

    Draft := nil;
    Draft := Adapter.BeginnePersonenEntwurf(20, npbVater, 'M', 0, 0);
    Draft.DataSource.DataSet.Edit;
    Draft.DataSource.DataSet.FieldByName('Name').AsString := 'Schmidt';
    Draft.DataSource.DataSet.FieldByName('Vornamen').AsString := 'Neu';
    Draft.DataSource.DataSet.Post;
    NewNumber := Draft.Bestaetigen;
    AssertEquals(21, NewNumber);
    AssertFalse(Draft.Aktiv);
    AssertEquals(21, Selection.DataSet.FieldByName('Vater').AsInteger);
    Draft := nil;

    Draft := Adapter.BeginnePersonenEntwurf(0, npbAllgemein, '', 0, 0);
    Draft.DataSource.DataSet.Edit;
    Draft.DataSource.DataSet.FieldByName('Name').AsString := 'Frei';
    Draft.DataSource.DataSet.FieldByName('Vornamen').AsString := 'Neu';
    Draft.DataSource.DataSet.FieldByName('Geschlecht').AsString := 'w';
    Draft.DataSource.DataSet.Post;
    NewNumber := Draft.Bestaetigen;
    AssertEquals(22, NewNumber);
    AssertEquals('The new free person becomes selected.', 22,
      Selection.DataSet.FieldByName('Nummer').AsInteger);
    Draft := nil;
  finally
    Draft := nil;
    Adapter := nil;
    if Module <> nil then Module.Free;
    DeleteFile(IncludeTrailingPathDelimiter(Root) + 'AWD.DB');
    DeleteFile(IncludeTrailingPathDelimiter(Root) + 'AWD.PX');
    DeleteFile(IncludeTrailingPathDelimiter(Root) + 'MRG.DB');
    DeleteFile(IncludeTrailingPathDelimiter(Root) + 'MRG.PX');
    DeleteFile(IncludeTrailingPathDelimiter(Root) + 'AWD.DB.dbparadox.lock');
    DeleteFile(IncludeTrailingPathDelimiter(Root) + 'MRG.DB.dbparadox.lock');
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PersonDraft.TestAdapterDeletePersonWithRelationsSplit;
var
  Root, Tenant, PersonFile, MarriageFile: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Selection: TDataSource;
  Writer: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Rejected: Boolean;
  RowCount: Integer;
  Pair: string;
  Pairs: TStringList;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52DeleteTenant-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  if not ForceDirectories(Tenant) then
    raise Exception.Create('Could not create synthetic delete tenant.');
  Module := nil;
  Adapter := nil;
  Writer := nil;
  Transaction := nil;
  Query := nil;
  Pairs := nil;
  try
    WriteSyntheticFullDraftPersonTable(PersonFile, True);
    CreateSyntheticMarriageFamily(Tenant, '10', '20');
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Selection := Module.OpenConfiguredPersonSelection;
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    Adapter.VerbindeFamilienperson(20, 30, fvPartner);
    Selection.DataSet.First;
    RowCount := 0;
    while not Selection.DataSet.EOF do
    begin
      Inc(RowCount);
      Selection.DataSet.Next;
    end;
    AssertEquals(3, RowCount);

    Adapter.LoeschePerson(10);

    Selection.DataSet.First;
    RowCount := 0;
    while not Selection.DataSet.EOF do
    begin
      Inc(RowCount);
      Selection.DataSet.Next;
    end;
    AssertEquals(2, RowCount);
    AssertFalse('The deleted person must be gone from the selection.',
      Selection.DataSet.Locate('Nummer', 10, []));
    AssertTrue('The child must remain.',
      Selection.DataSet.Locate('Nummer', 30, []));
    AssertEquals('The deleted father reference must be cleared.', 0,
      Selection.DataSet.FieldByName('Vater').AsInteger);
    AssertEquals('The mother reference must remain.', 20,
      Selection.DataSet.FieldByName('Mutter').AsInteger);

    Writer := TDBParadoxConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Writer.DatabaseName := Tenant;
    Writer.Transaction := Transaction;
    Transaction.Database := Writer;
    Transaction.Options := [stoExplicitStart];
    Query.SQLConnection := Writer;
    Query.SQLTransaction := Transaction;
    Writer.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text := 'SELECT * FROM MRG';
    Query.Open;
    Pairs := TStringList.Create;
    Pairs.Sorted := True;
    RowCount := 0;
    while not Query.EOF do
    begin
      Inc(RowCount);
      Pair := IntToStr(Query.FieldByName('Nummer').AsInteger) + ':' +
        IntToStr(Query.FieldByName('Epnum').AsInteger);
      Pairs.Add(Pair);
      Query.Next;
    end;
    Query.Close;
    AssertEquals('Only the deleted person''s partnership row may be removed.',
      2, RowCount);
    AssertEquals('20:30', Pairs[0]);
    AssertEquals('30:20', Pairs[1]);
    Query.SQL.Text := 'SELECT * FROM AWD WHERE Nummer = :nummer';
    Query.ParamByName('nummer').AsInteger := 10;
    Query.Open;
    AssertTrue('The deleted person must be gone from the table.', Query.EOF);
    Query.Close;
    Transaction.Rollback;

    Rejected := False;
    try
      Adapter.LoeschePerson(10);
    except
      on E: EFamilyRelationConflict do Rejected := True;
    end;
    AssertTrue('Deleting a missing person must conflict.', Rejected);
  finally
    Pairs.Free;
    Query.Free;
    Transaction.Free;
    Writer.Free;
    Adapter := nil;
    if Module <> nil then Module.Free;
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(MarriageFile);
    DeleteFile(ChangeFileExt(MarriageFile, '.PX'));
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(MarriageFile + '.dbparadox.lock');
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

type
  TFailingPublishConnection = class(TDBParadoxConnection)
  public
    FailArmed: Boolean;
    FailTableFileName: string;
  protected
    procedure PublishFamily(const ATableFileName: string;
      const ABuilder: IDBParadoxFamilyStageBuilder;
      const AValidator: IDBParadoxFamilyValidator;
      const AExpectedMembers: TDBParadoxExpectedFamilyMembers); override;
  end;

procedure TFailingPublishConnection.PublishFamily(const ATableFileName: string;
  const ABuilder: IDBParadoxFamilyStageBuilder;
  const AValidator: IDBParadoxFamilyValidator;
  const AExpectedMembers: TDBParadoxExpectedFamilyMembers);
begin
  if FailArmed and SameText(ExtractFileName(ATableFileName),
    FailTableFileName) then
  begin
    FailArmed := False;
    raise EDBParadoxPublicationError.Create(
      'Injected publication failure for compensation test.');
  end;
  inherited PublishFamily(ATableFileName, ABuilder, AValidator,
    AExpectedMembers);
end;

procedure TTestAHW52PersonDraft.
  TestDeletePersonCompensatesMarriageRowsOnPublishFailure;
var
  Root, Tenant, PersonFile, MarriageFile: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Connection: TFailingPublishConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Rejected: Boolean;
  RowCount: Integer;
  Pairs: TStringList;
  Pair: string;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52DeleteCompensate-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  if not ForceDirectories(Tenant) then
    raise Exception.Create('Could not create synthetic delete tenant.');
  Module := nil;
  Adapter := nil;
  Connection := nil;
  Transaction := nil;
  Query := nil;
  Pairs := nil;
  try
    WriteSyntheticFullDraftPersonTable(PersonFile, True);
    CreateSyntheticMarriageFamily(Tenant, '10', '20');
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    Adapter.VerbindeFamilienperson(20, 30, fvPartner);
    Adapter := nil;
    Module.Free;
    Module := nil;

    Connection := TFailingPublishConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Connection.DatabaseName := Tenant;
    Connection.StrictAlphaCodePageWrites := True;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Transaction.Options := [stoExplicitStart];
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Connection.Connected := True;
    Connection.FailTableFileName := 'AWD.DB';
    Connection.FailArmed := True;

    Rejected := False;
    try
      DeletePersonWithRelations(Connection, 'AWD', 'MRG', 10);
    except
      on E: EDBParadoxPublicationError do
        Rejected := Pos('Injected publication failure', E.Message) > 0;
    end;
    AssertTrue('The injected publication failure must propagate.', Rejected);

    Transaction.StartTransaction;
    Query.SQL.Text := 'SELECT * FROM AWD';
    Query.Open;
    RowCount := 0;
    while not Query.EOF do
    begin
      Inc(RowCount);
      if Query.FieldByName('Nummer').AsInteger = 30 then
        AssertEquals('The child''s father must remain unchanged.', 10,
          Query.FieldByName('Vater').AsInteger);
      Query.Next;
    end;
    Query.Close;
    AssertEquals('All persons must remain after compensation.', 3, RowCount);

    Query.SQL.Text := 'SELECT * FROM MRG';
    Query.Open;
    Pairs := TStringList.Create;
    Pairs.Sorted := True;
    while not Query.EOF do
    begin
      Pair := IntToStr(Query.FieldByName('Nummer').AsInteger) + ':' +
        IntToStr(Query.FieldByName('Epnum').AsInteger);
      Pairs.Add(Pair);
      Query.Next;
    end;
    Query.Close;
    Transaction.Rollback;
    AssertEquals('All partnership rows must be restored.', 3, Pairs.Count);
    AssertEquals('10:20', Pairs[0]);
    AssertEquals('20:30', Pairs[1]);
    AssertEquals('30:20', Pairs[2]);
  finally
    Pairs.Free;
    Query.Free;
    Transaction.Free;
    Connection.Free;
    Adapter := nil;
    if Module <> nil then Module.Free;
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(MarriageFile);
    DeleteFile(ChangeFileExt(MarriageFile, '.PX'));
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(MarriageFile + '.dbparadox.lock');
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PersonDraft.TestAdapterRefusesDraftWithoutWritableTenant;
var
  DataModule: TDataModule2;
  Adapter: IGenealogyDataModule;
  Rejected: Boolean;
begin
  Application.Initialize;
  DataModule := TDataModule2.Create(nil);
  try
    Adapter := CreateGenealogyDataModuleAdapter(DataModule);
    Rejected := False;
    try
      Adapter.BeginnePersonenEntwurf(1, npbVater, 'M', 0, 0);
    except
      on E: EDataModuleWriteUnavailable do Rejected := True;
    end;
    AssertTrue('A non-writable/unconfigured tenant must refuse drafts.',
      Rejected);
    Adapter := nil;
  finally
    DataModule.Free;
  end;
end;

procedure TTestAHW52PersonDraft.TestMainWindowDraftEditsFieldsAndConfirms;
var
  Root, Tenant, PersonFile, MarriageFile, PlaceFile: string;
  Main: TAHNHauptfenster;
  Selection: TAuswahlFrame;
  EditFrame: TBearbeitenFrame;
  Details: TDetailsFrame;
  NewItem: TMenuItem;
  Data, MainData: TDataSet;
  CommentEdit: TDBEdit;
  StoredComment: string;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52DraftMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  PlaceFile := IncludeTrailingPathDelimiter(Tenant) + 'LOC.db';
  if not ForceDirectories(Tenant) then
    raise Exception.Create('Could not create synthetic draft tenant.');
  Main := nil;
  try
    WriteSyntheticFullDraftPersonTable(PersonFile);
    CreateSyntheticMarriageFamily(Tenant, '10', '20');
    WriteSyntheticDraftPlaceTable(PlaceFile);
    Main := TAHNHauptfenster.Create(nil);
    Main.SwitchTenant(Tenant);
    Selection := Main.FindComponent('AuswahlFrame') as TAuswahlFrame;
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    Details := Main.FindComponent('DetailsFrame') as TDetailsFrame;
    AssertNotNull(Selection);
    AssertNotNull(EditFrame);
    AssertNotNull(Details);
    MainData := EditFrame.dbeVornamen.DataSource.DataSet;
    AssertEquals(10, MainData.FieldByName('Nummer').AsInteger);
    AssertTrue('Surname choices must be loaded through the data module.',
      Details.cmbWert10.Items.IndexOf('Mueller') >= 0);
    AssertTrue('Place choices must be loaded through the data module.',
      Details.cmbWert16.Items.IndexOf('Bonn') >= 0);
    AssertTrue('Place choices must contain every synthetic place.',
      Details.cmbWert16.Items.IndexOf('Koeln') >= 0);

    NewItem := Main.FindComponent('mniNeuAllgemein') as TMenuItem;
    AssertNotNull(NewItem);
    NewItem.OnClick(NewItem);
    AssertTrue('New free person opens a draft in details.',
      Details.PersonenEntwurfAktiv);
    AssertTrue('The draft name field must be visible in the main window.',
      Details.cmbWert10.Visible);
    Data := Details.cmbWert10.DataSource.DataSet;
    AssertNotNull(Data);

    Data.Edit;
    Data.FieldByName('Name').AsString := 'Frei';
    Data.FieldByName('Vornamen').AsString := 'Neu';
    Data.FieldByName('Geschlecht').AsString := 'w';
    Data.FieldByName('Gebtag').AsString := '01';
    Data.FieldByName('Gebmonat').AsString := '01';
    Data.FieldByName('Gebjahr').AsString := '2024';
    Data.FieldByName('Gebort').AsString := 'Bonn';
    Data.FieldByName('Quelle').AsString := 'Kirchenbuch';
    Data.FieldByName('Kommentar').AsString :=
      '!Titel: Dr. Test'#13#10'Notiz';
    Data.Post;

    CommentEdit := Details.FindComponent('dbeTitel') as TDBEdit;
    AssertNotNull('The title edit must be available in the draft.',
      CommentEdit);
    AssertTrue('The title edit must use the draft DataSource.',
      CommentEdit.DataSource.DataSet = Data);
    AssertEquals('Dr. Test', CommentEdit.Text);
    Data.Edit;
    CommentEdit.Text := 'Prof. Test';
    Data.CheckBrowseMode;
    StoredComment := Data.FieldByName('Kommentar').AsString;
    AssertTrue('Changing the title must update the virtual title line.',
      Pos('!Titel: Prof. Test', StoredComment) > 0);
    AssertTrue('Changing the title must preserve the visible comment.',
      Pos('Notiz', StoredComment) > 0);

    Details.PersonenDatumJahrVerlassen(Details.dbeGebjahr);
    AssertEquals('Mo', Details.lblWochentagGeburt.Caption);
    AssertFalse('Source fields stay read-only in the first draft slice.',
      Details.cmbWert11.Enabled);

    Details.BeendePersonenEntwurf(True);
    AssertFalse('Confirm must end the draft.',
      Details.PersonenEntwurfAktiv);
    AssertEquals('The new free person must be selected.', 21,
      MainData.FieldByName('Nummer').AsInteger);
    AssertEquals('Frei', MainData.FieldByName('Name').AsString);
    AssertEquals('Neu', MainData.FieldByName('Vornamen').AsString);
    AssertEquals('2024', MainData.FieldByName('Gebjahr').AsString);
    AssertEquals('Bonn', MainData.FieldByName('Gebort').AsString);
    AssertEquals('Kirchenbuch', MainData.FieldByName('Quelle').AsString);
    AssertTrue(Pos('!Titel: Prof. Test',
      MainData.FieldByName('Kommentar').AsString) > 0);
  finally
    if Main <> nil then
    begin
      Main.CloseTenant;
      Main.Free;
    end;
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(MarriageFile);
    DeleteFile(ChangeFileExt(MarriageFile, '.PX'));
    DeleteFile(PlaceFile);
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(MarriageFile + '.dbparadox.lock');
    DeleteFile(PlaceFile + '.dbparadox.lock');
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PersonDraft.TestMainWindowFamilyDraftsAndRelations;
var
  Root, Tenant, PersonFile, MarriageFile, PlaceFile: string;
  Main: TAHNHauptfenster;
  Selection: TAuswahlFrame;
  EditFrame: TBearbeitenFrame;
  Details: TDetailsFrame;
  NewVater, NewMutter, NewKind, NewPartner, NewGeschwister,
    GeheZu: TMenuItem;
  Data, DraftData: TDataSet;
  I: Integer;
  FoundPartnerTarget: Boolean;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52FamilyDraftMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  PlaceFile := IncludeTrailingPathDelimiter(Tenant) + 'LOC.db';
  if not ForceDirectories(Tenant) then
    raise Exception.Create('Could not create synthetic family draft tenant.');
  Main := nil;
  try
    WriteSyntheticFullDraftPersonTable(PersonFile, True);
    CreateSyntheticMarriageFamily(Tenant, '10', '20');
    WriteSyntheticDraftPlaceTable(PlaceFile);
    Main := TAHNHauptfenster.Create(nil);
    Main.SwitchTenant(Tenant);
    Selection := Main.FindComponent('AuswahlFrame') as TAuswahlFrame;
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    Details := Main.FindComponent('DetailsFrame') as TDetailsFrame;
    NewVater := Main.FindComponent('mniNeuVater') as TMenuItem;
    NewMutter := Main.FindComponent('mniNeuMutter') as TMenuItem;
    NewKind := Main.FindComponent('mniNeuKind') as TMenuItem;
    NewPartner := Main.FindComponent('mniNeuPartner') as TMenuItem;
    NewGeschwister := Main.FindComponent('mniNeuGeschwister') as TMenuItem;
    GeheZu := Main.FindComponent('mniGeheZu') as TMenuItem;
    AssertNotNull(Selection);
    AssertNotNull(EditFrame);
    AssertNotNull(Details);
    AssertNotNull(NewVater);
    AssertNotNull(NewMutter);
    AssertNotNull(NewKind);
    AssertNotNull(NewPartner);
    AssertNotNull(NewGeschwister);
    AssertNotNull(GeheZu);
    Data := EditFrame.dbeVornamen.DataSource.DataSet;
    AssertEquals('The first person must be selected.', 10,
      Data.FieldByName('Nummer').AsInteger);
    AssertTrue('Father draft must be available.', NewVater.Enabled);
    AssertTrue('Mother draft must be available.', NewMutter.Enabled);
    AssertTrue('Child draft must be available.', NewKind.Enabled);
    AssertTrue('Partner draft must be available.', NewPartner.Enabled);
    AssertFalse('Person 10 has no parents for a sibling draft.',
      NewGeschwister.Enabled);

    { Vater }
    NewVater.OnClick(NewVater);
    AssertTrue(Details.PersonenEntwurfAktiv);
    DraftData := Details.cmbWert10.DataSource.DataSet;
    AssertEquals('Mueller', DraftData.FieldByName('Name').AsString);
    AssertEquals('m', DraftData.FieldByName('Geschlecht').AsString);
    DraftData.Edit;
    DraftData.FieldByName('Vornamen').AsString := 'Vater';
    DraftData.Post;
    Details.BeendePersonenEntwurf(True);
    AssertEquals('The reference person stays selected after a father draft.',
      10, Data.FieldByName('Nummer').AsInteger);
    AssertEquals('The new father must be linked.', 31,
      Data.FieldByName('Vater').AsInteger);
    AssertFalse('Father draft must be disabled after linking.', NewVater.Enabled);
    AssertTrue('Mother draft must stay available.', NewMutter.Enabled);
    AssertTrue('The new father must be in the selection.',
      Selection.dbgPersonen.DataSource.DataSet.Locate('Nummer', 31, []));
    AssertEquals('Vater', Selection.dbgPersonen.DataSource.DataSet.
      FieldByName('Vornamen').AsString);
    AssertTrue('The new father must be in the main selection.',
      Data.Locate('Nummer', 31, []));
    AssertEquals('Vater', Data.FieldByName('Vornamen').AsString);
    AssertTrue(Data.Locate('Nummer', 10, []));

    { Mutter }
    NewMutter.OnClick(NewMutter);
    DraftData := Details.cmbWert10.DataSource.DataSet;
    AssertEquals('(Mueller)', DraftData.FieldByName('Name').AsString);
    AssertEquals('w', DraftData.FieldByName('Geschlecht').AsString);
    DraftData.Edit;
    DraftData.FieldByName('Vornamen').AsString := 'Mutter';
    DraftData.Post;
    Details.BeendePersonenEntwurf(True);
    AssertEquals(10, Data.FieldByName('Nummer').AsInteger);
    AssertEquals('The new mother must be linked.', 32,
      Data.FieldByName('Mutter').AsInteger);
    AssertFalse('Mother draft must be disabled after linking.',
      NewMutter.Enabled);
    AssertTrue('Sibling draft must now be available.', NewGeschwister.Enabled);
    AssertTrue(Data.Locate('Nummer', 32, []));
    AssertEquals('Mutter', Data.FieldByName('Vornamen').AsString);
    AssertTrue(Data.Locate('Nummer', 10, []));

    { Kind mit eindeutiger Partnerschaft 10/20 }
    NewKind.OnClick(NewKind);
    DraftData := Details.cmbWert10.DataSource.DataSet;
    AssertEquals('Mueller', DraftData.FieldByName('Name').AsString);
    AssertEquals('The known partner must become the father.', 20,
      DraftData.FieldByName('Vater').AsInteger);
    AssertEquals('The reference mother must be entered.', 10,
      DraftData.FieldByName('Mutter').AsInteger);
    AssertEquals('', DraftData.FieldByName('Geschlecht').AsString);
    DraftData.Edit;
    DraftData.FieldByName('Vornamen').AsString := 'Kind';
    DraftData.FieldByName('Geschlecht').AsString := 'w';
    DraftData.Post;
    Details.BeendePersonenEntwurf(True);
    AssertEquals(10, Data.FieldByName('Nummer').AsInteger);
    AssertTrue('The new child must be in the selection.',
      Data.Locate('Nummer', 33, []));
    AssertEquals('Mueller', Data.FieldByName('Name').AsString);
    AssertEquals('Kind', Data.FieldByName('Vornamen').AsString);
    AssertEquals(20, Data.FieldByName('Vater').AsInteger);
    AssertEquals(10, Data.FieldByName('Mutter').AsInteger);
    AssertTrue(Data.Locate('Nummer', 10, []));

    { Partner }
    NewPartner.OnClick(NewPartner);
    DraftData := Details.cmbWert10.DataSource.DataSet;
    AssertEquals('(Mueller)', DraftData.FieldByName('Name').AsString);
    AssertEquals('m', DraftData.FieldByName('Geschlecht').AsString);
    DraftData.Edit;
    DraftData.FieldByName('Vornamen').AsString := 'Partner';
    DraftData.Post;
    Details.BeendePersonenEntwurf(True);
    AssertEquals(10, Data.FieldByName('Nummer').AsInteger);
    AssertTrue('The new partner must be in the selection.',
      Data.Locate('Nummer', 34, []));
    AssertEquals('Partner', Data.FieldByName('Vornamen').AsString);
    AssertTrue(Data.Locate('Nummer', 10, []));
    FoundPartnerTarget := False;
    for I := 0 to GeheZu.Count - 1 do
      if Pos('(34)', GeheZu.Items[I].Caption) > 0 then
        FoundPartnerTarget := True;
    AssertTrue('The new partner must appear in the dynamic Gehe zu menu.',
      FoundPartnerTarget);

    { Geschwister der Person 30 mit Eltern 10/20 }
    AssertTrue(Data.Locate('Nummer', 30, []));
    AssertTrue('Sibling draft must be available for person 30.',
      NewGeschwister.Enabled);
    NewGeschwister.OnClick(NewGeschwister);
    DraftData := Details.cmbWert10.DataSource.DataSet;
    AssertEquals('Kind', DraftData.FieldByName('Name').AsString);
    AssertEquals(10, DraftData.FieldByName('Vater').AsInteger);
    AssertEquals(20, DraftData.FieldByName('Mutter').AsInteger);
    DraftData.Edit;
    DraftData.FieldByName('Vornamen').AsString := 'Geschwister';
    DraftData.FieldByName('Geschlecht').AsString := 'w';
    DraftData.Post;
    Details.BeendePersonenEntwurf(True);
    AssertEquals(30, Data.FieldByName('Nummer').AsInteger);
    AssertTrue('The new sibling must be in the selection.',
      Data.Locate('Nummer', 35, []));
    AssertEquals('Kind', Data.FieldByName('Name').AsString);
    AssertEquals('Geschwister', Data.FieldByName('Vornamen').AsString);
    AssertEquals(10, Data.FieldByName('Vater').AsInteger);
    AssertEquals(20, Data.FieldByName('Mutter').AsInteger);
  finally
    if Main <> nil then
    begin
      Main.CloseTenant;
      Main.Free;
    end;
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(MarriageFile);
    DeleteFile(ChangeFileExt(MarriageFile, '.PX'));
    DeleteFile(PlaceFile);
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(MarriageFile + '.dbparadox.lock');
    DeleteFile(PlaceFile + '.dbparadox.lock');
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PersonDraft.PlausFortschritt(ABearbeitet,
  AGesamt: Integer);
begin
  Inc(FPlausFortschritte);
  FPlausLetzteBearbeitet := ABearbeitet;
  FPlausLetzteGesamt := AGesamt;
end;

function TTestAHW52PersonDraft.PlausZeile(ANummer: Integer;
  const AText: string): Integer;
begin
  Inc(FPlausZeilen);
  FPlausMeldungen := FPlausMeldungen + IntToStr(ANummer) + ':' + AText + ';';
  Result := FPlausZeilen;
end;

procedure TTestAHW52PersonDraft.TestAdapterPlausibilityCheckReadsConfiguredTenant;
var
  Root, Tenant, PersonFile, MarriageFile: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  ViewModel: TAHW52HauptfensterViewModel;
  Writer: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Anzahl: Integer;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52PlausTenant-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  if not ForceDirectories(Tenant) then
    raise Exception.Create('Could not create synthetic plausibility tenant.');
  Module := nil;
  Adapter := nil;
  ViewModel := nil;
  Writer := nil;
  Transaction := nil;
  Query := nil;
  try
    WriteSyntheticFullDraftPersonTable(PersonFile, True);
    CreateSyntheticMarriageFamily(Tenant, '10', '20');
    Writer := TDBParadoxConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Writer.DatabaseName := Tenant;
    Writer.StrictAlphaCodePageWrites := True;
    Writer.Transaction := Transaction;
    Transaction.Database := Writer;
    Transaction.Options := [stoExplicitStart];
    Query.SQLConnection := Writer;
    Query.SQLTransaction := Transaction;
    Writer.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text := 'UPDATE AWD SET Name = :name, ' +
      'Geschlecht = :geschlecht, Gebjahr = :gebjahr, Stjahr = :stjahr, ' +
      'Lebt = :lebt, Rufname = :rufname WHERE Nummer = :nummer';
    Query.ParamByName('name').AsUnicodeString := 'Nach/Test';
    Query.ParamByName('geschlecht').AsUnicodeString := 'd';
    Query.ParamByName('gebjahr').AsUnicodeString := '1900';
    Query.ParamByName('stjahr').AsUnicodeString := '1899';
    Query.ParamByName('lebt').AsUnicodeString := 'J';
    Query.ParamByName('rufname').AsUnicodeString := 'Fritz';
    Query.ParamByName('nummer').AsInteger := 10;
    Query.ExecSQL;
    Query.SQL.Text := 'UPDATE AWD SET Gebjahr = :gebjahr, ' +
      'Vornamen = :vornamen WHERE Nummer = :nummer';
    Query.ParamByName('gebjahr').AsUnicodeString := '1890';
    Query.ParamByName('vornamen').AsUnicodeString := 'Le/na';
    Query.ParamByName('nummer').AsInteger := 30;
    Query.ExecSQL;
    Query.SQL.Text := 'UPDATE AWD SET Gebjahr = :gebjahr, ' +
      'Stjahr = :stjahr WHERE Nummer = :nummer';
    Query.ParamByName('gebjahr').AsUnicodeString := '1900';
    Query.ParamByName('stjahr').AsUnicodeString := '19xx';
    Query.ParamByName('nummer').AsInteger := 20;
    Query.ExecSQL;
    Transaction.Commit;
    Writer.Connected := False;
    Query.Free;
    Query := nil;
    Transaction.Free;
    Transaction := nil;
    Writer.Free;
    Writer := nil;

    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    ViewModel := TAHW52HauptfensterViewModel.Create;
    ViewModel.SetDataModule(Adapter);
    FPlausMeldungen := '';
    FPlausZeilen := 0;
    FPlausFortschritte := 0;
    FPlausLetzteBearbeitet := 0;
    FPlausLetzteGesamt := 0;
    Anzahl := ViewModel.PruefePlausibilitaet(@PlausFortschritt, @PlausZeile);
    AssertEquals(3, FPlausFortschritte);
    AssertEquals(3, FPlausLetzteBearbeitet);
    AssertEquals(3, FPlausLetzteGesamt);
    AssertEquals(FPlausZeilen, Anzahl);
    AssertTrue('Name separator must be reported.',
      Pos('10:/ in Name;', FPlausMeldungen) > 0);
    AssertTrue('Invalid gender must be reported.',
      Pos('10:Geschlecht fehlend oder falsch;', FPlausMeldungen) > 0);
    AssertTrue('Rufname mismatch must be reported.',
      Pos('10:Rufname nicht in Vornamen enthalten;', FPlausMeldungen) > 0);
    AssertTrue('Living person with death data must be reported.',
      Pos('10:lebt ? ; Sterbe-/Begr.-Daten überprüfen;',
        FPlausMeldungen) > 0);
    AssertTrue('Birth/death order must be reported.',
      Pos('10:Geburts-/Sterbedaten überprüfen;', FPlausMeldungen) > 0);
    AssertTrue('Child born before father must be reported.',
      Pos('30:Kind vor Vater geboren;', FPlausMeldungen) > 0);
    AssertTrue('Invalid date must be reported for the current person.',
      Pos('20:Schreibfehler in Datum o.ä.;', FPlausMeldungen) > 0);
    AssertTrue('Checking must continue after a date error.',
      Pos('30:/ in Vorname;', FPlausMeldungen) > 0);
  finally
    ViewModel.Free;
    Adapter := nil;
    if Module <> nil then Module.Free;
    Query.Free;
    Transaction.Free;
    Writer.Free;
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(MarriageFile);
    DeleteFile(ChangeFileExt(MarriageFile, '.PX'));
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(MarriageFile + '.dbparadox.lock');
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PersonDraft.TestMainWindowPlausibilityMenuAndFrameRows;
var
  Root, Tenant, PersonFile, MarriageFile: string;
  Main: TAHNHauptfenster;
  EditFrame: TBearbeitenFrame;
  Prfen1: TMenuItem;
  Data: TDataSet;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52PlausMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  if not ForceDirectories(Tenant) then
    raise Exception.Create('Could not create synthetic plausibility tenant.');
  Main := nil;
  try
    WriteSyntheticFullDraftPersonTable(PersonFile, True);
    CreateSyntheticMarriageFamily(Tenant, '10', '20');
    Main := TAHNHauptfenster.Create(nil);
    Prfen1 := Main.FindComponent('Prfen1') as TMenuItem;
    AssertNotNull(Prfen1);
    AssertTrue(Assigned(Prfen1.OnClick));
    AssertFalse('Plausibility check is disabled without tenant.',
      Prfen1.Enabled);
    Main.SwitchTenant(Tenant);
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    AssertNotNull(EditFrame);
    AssertTrue('Plausibility check is enabled with tenant and person.',
      Prfen1.Enabled);
    Data := EditFrame.dbeVornamen.DataSource.DataSet;
    AssertEquals(10, Data.FieldByName('Nummer').AsInteger);
    EditFrame.VerwerfeListenSprungdaten;
    EditFrame.grdListe.RowCount := 1;
    EditFrame.grdListe.Cells[0, 0] := 'Plausibilität';
    EditFrame.grdListe.Cells[1, 0] := ' ';
    AssertEquals(1,
      EditFrame.FuegeBeziehungszeileHinzu(20, 'Schmidt', 'Paul'));
    AssertEquals(2, EditFrame.FuegePlausibilitaetszeileHinzu(30, 'Fehler'));
    AssertEquals(3, EditFrame.grdListe.RowCount);
    AssertEquals('Schmidt Paul', EditFrame.grdListe.Cells[0, 1]);
    AssertEquals('20', EditFrame.grdListe.Cells[1, 1]);
    AssertEquals('30', EditFrame.grdListe.Cells[0, 2]);
    AssertEquals('Fehler', EditFrame.grdListe.Cells[1, 2]);
    EditFrame.grdListe.Row := 2;
    EditFrame.OeffneMarkierteEinzelperson;
    AssertEquals('Plausibility row must select its person.', 30,
      Data.FieldByName('Nummer').AsInteger);
    EditFrame.VerwerfeListenSprungdaten;
    EditFrame.grdListe.RowCount := 1;
    EditFrame.FuegePlausibilitaetszeileHinzu(0, 'Ohne Person');
    EditFrame.grdListe.Row := 1;
    EditFrame.OeffneMarkierteEinzelperson;
    AssertEquals('Zero person rows must not move the selection.', 30,
      Data.FieldByName('Nummer').AsInteger);
  finally
    if Main <> nil then
    begin
      Main.CloseTenant;
      Main.Free;
    end;
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(MarriageFile);
    DeleteFile(ChangeFileExt(MarriageFile, '.PX'));
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(MarriageFile + '.dbparadox.lock');
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PersonDraft.TestAdapterPersonListScanReadsConfiguredTenant;
var
  Root1, Tenant1, PersonFile1, MarriageFile1, Root2, Tenant2, PersonFile2,
    MarriageFile2: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  ViewModel: TAHW52HauptfensterViewModel;
  Progress: TPersonenlistenFortschrittProbe;
  ProgressIntf: IPersonenlistenFortschritt;
  Duplikate: IPersonenlistenDuplikatVerarbeitung;
  Raster: TPersonenlistenRaster;
  Lines: TStringList;
  Writer: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  StartNummer: Integer;
begin
  Application.Initialize;
  Root1 := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52ListEinzel-' + IntToStr(GetTickCount64);
  Tenant1 := IncludeTrailingPathDelimiter(Root1) + 'Mandant';
  PersonFile1 := IncludeTrailingPathDelimiter(Tenant1) + 'AWD.DB';
  MarriageFile1 := IncludeTrailingPathDelimiter(Tenant1) + 'MRG.DB';
  Root2 := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52ListDopp-' + IntToStr(GetTickCount64 + 1);
  Tenant2 := IncludeTrailingPathDelimiter(Root2) + 'Mandant';
  PersonFile2 := IncludeTrailingPathDelimiter(Tenant2) + 'AWD.DB';
  MarriageFile2 := IncludeTrailingPathDelimiter(Tenant2) + 'MRG.DB';
  if not ForceDirectories(Tenant1) or not ForceDirectories(Tenant2) then
    raise Exception.Create('Could not create synthetic person-list tenants.');
  Module := nil;
  Adapter := nil;
  ViewModel := nil;
  Lines := nil;
  Writer := nil;
  Transaction := nil;
  Query := nil;
  try
    WriteSyntheticFullDraftPersonTable(PersonFile1, True);
    WriteSyntheticEmptyMarriageFamily(Tenant1);
    Module := TDataModule2.PrepareConfiguredTenant(nil, Tenant1);
    try
      Module.OpenConfiguredPersonSelection;
      Adapter := CreateGenealogyDataModuleAdapter(Module);
      ViewModel := TAHW52HauptfensterViewModel.Create;
      ViewModel.SetDataModule(Adapter);
      AssertEquals(3, ViewModel.PersonenlistenAnzahl);
      StartNummer := ViewModel.BereitePersonenlistenScanVor;
      AssertTrue('A current person number must be available.', StartNummer > 0);
      Progress := TPersonenlistenFortschrittProbe.Create;
      ProgressIntf := Progress;
      ViewModel.ScannePersonenliste(plaEinzelpersonen, [], ProgressIntf,
        @PersonenlistenOptionenText, @EinzelpersonenText, nil, Raster);
      AssertEquals(3, Progress.Count);
      AssertEquals('1;2;3;', Progress.Nummern);
      AssertEquals(2, Length(Raster));
      AssertEquals(10, Raster[0].Nummer);
      AssertEquals('MUELLER Anna,  ', Raster[0].Name);
      AssertEquals(20, Raster[1].Nummer);
      AssertEquals('SCHMIDT Paul,  ', Raster[1].Name);
      ViewModel.SchliessePersonenlistenScan(StartNummer);
    finally
      ViewModel.Free;
      ViewModel := nil;
      Adapter := nil;
      Module.Free;
      Module := nil;
    end;

    WriteSyntheticFullDraftPersonTable(PersonFile2, False);
    WriteSyntheticEmptyMarriageFamily(Tenant2);
    Writer := TDBParadoxConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Writer.DatabaseName := Tenant2;
    Writer.StrictAlphaCodePageWrites := True;
    Writer.Transaction := Transaction;
    Transaction.Database := Writer;
    Transaction.Options := [stoExplicitStart];
    Query.SQLConnection := Writer;
    Query.SQLTransaction := Transaction;
    Writer.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text := 'UPDATE AWD SET Name = :name, Vornamen = :vornamen, ' +
      'Gebjahr = :gebjahr WHERE Nummer = :nummer';
    Query.ParamByName('name').AsUnicodeString := 'Mueller';
    Query.ParamByName('vornamen').AsUnicodeString := 'Anna';
    Query.ParamByName('gebjahr').AsUnicodeString := '1900';
    Query.ParamByName('nummer').AsInteger := 20;
    Query.ExecSQL;
    Query.ParamByName('nummer').AsInteger := 10;
    Query.ExecSQL;
    Transaction.Commit;
    Writer.Connected := False;
    Query.Free;
    Query := nil;
    Transaction.Free;
    Transaction := nil;
    Writer.Free;
    Writer := nil;

    Module := TDataModule2.PrepareConfiguredTenant(nil, Tenant2);
    try
      Module.OpenConfiguredPersonSelection;
      Adapter := CreateGenealogyDataModuleAdapter(Module);
      ViewModel := TAHW52HauptfensterViewModel.Create;
      ViewModel.SetDataModule(Adapter);
      Progress := TPersonenlistenFortschrittProbe.Create;
      ProgressIntf := Progress;
      Duplikate := TPersonenlistenDuplikatVerarbeitung.Create;
      ViewModel.ScannePersonenliste(plaMehrfachEintraege, [ploGeburtsjahr],
        ProgressIntf, @PersonenlistenOptionenText, @EinzelpersonenText,
        Duplikate, Raster);
      AssertEquals(0, Length(Raster));
      AssertEquals(2, Progress.Count);
      AssertEquals(2, ViewModel.BerichtZeilenAnzahl);
      Lines := TStringList.Create;
      ViewModel.LeseBerichtZeilen(Lines);
      AssertEquals(2, Lines.Count);
      AssertEquals('(10) MUELLER Anna * 1900', Lines[0]);
      AssertEquals('(20) MUELLER Anna * 1900', Lines[1]);
    finally
      Lines.Free;
      Lines := nil;
      ViewModel.Free;
      ViewModel := nil;
      Adapter := nil;
      Module.Free;
      Module := nil;
    end;
  finally
    ViewModel.Free;
    Adapter := nil;
    if Module <> nil then Module.Free;
    Lines.Free;
    Query.Free;
    Transaction.Free;
    Writer.Free;
    DeleteFile(PersonFile1);
    DeleteFile(ChangeFileExt(PersonFile1, '.PX'));
    DeleteFile(PersonFile1 + '.dbparadox.lock');
    DeleteFile(MarriageFile1);
    DeleteFile(ChangeFileExt(MarriageFile1, '.PX'));
    DeleteFile(MarriageFile1 + '.dbparadox.lock');
    DeleteFile(PersonFile2);
    DeleteFile(ChangeFileExt(PersonFile2, '.PX'));
    DeleteFile(PersonFile2 + '.dbparadox.lock');
    DeleteFile(MarriageFile2);
    DeleteFile(ChangeFileExt(MarriageFile2, '.PX'));
    DeleteFile(MarriageFile2 + '.dbparadox.lock');
    RemoveDir(Tenant1);
    RemoveDir(Root1);
    RemoveDir(Tenant2);
    RemoveDir(Root2);
  end;
end;

procedure TTestAHW52PersonDraft.TestMainWindowPersonListMenusAndFrameRows;
var
  Root, Tenant, PersonFile, MarriageFile: string;
  Main: TAHNHauptfenster;
  EditFrame: TBearbeitenFrame;
  Einzelpersonen1, DoppelteEintrge1: TMenuItem;
  Data: TDataSet;
  Rows: TPersonenlistenRaster;
  Ziel: Integer;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52ListMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  if not ForceDirectories(Tenant) then
    raise Exception.Create('Could not create synthetic person-list tenant.');
  Main := nil;
  try
    WriteSyntheticFullDraftPersonTable(PersonFile, True);
    CreateSyntheticMarriageFamily(Tenant, '10', '20');
    Main := TAHNHauptfenster.Create(nil);
    Einzelpersonen1 := Main.FindComponent('Einzelpersonen1') as TMenuItem;
    DoppelteEintrge1 := Main.FindComponent('DoppelteEintrge1') as TMenuItem;
    AssertNotNull(Einzelpersonen1);
    AssertNotNull(DoppelteEintrge1);
    AssertTrue(Assigned(Einzelpersonen1.OnClick));
    AssertTrue(Assigned(DoppelteEintrge1.OnClick));
    AssertFalse('Einzelpersonen is disabled without tenant.',
      Einzelpersonen1.Enabled);
    AssertFalse('Mehrfach-Eintraege is disabled without tenant.',
      DoppelteEintrge1.Enabled);
    Main.SwitchTenant(Tenant);
    AssertTrue('Einzelpersonen is enabled with tenant.',
      Einzelpersonen1.Enabled);
    AssertTrue('Mehrfach-Eintraege is enabled with tenant.',
      DoppelteEintrge1.Enabled);
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    AssertNotNull(EditFrame);
    Data := EditFrame.dbeVornamen.DataSource.DataSet;
    AssertEquals(10, Data.FieldByName('Nummer').AsInteger);

    EditFrame.VerwerfeListenSprungdaten;
    EditFrame.grdListe.RowCount := 2;
    EditFrame.grdListe.Cells[0, 0] := 'Bestehender Kopf';
    EditFrame.grdListe.Cells[2, 0] := 'Unveraendert';
    EditFrame.BereitePersonenlistenRasterVor;
    AssertEquals(1, EditFrame.grdListe.RowCount);
    AssertEquals('Bestehender Kopf', EditFrame.grdListe.Cells[0, 0]);
    AssertEquals('Einzelpersonen', EditFrame.grdListe.Cells[1, 0]);
    AssertEquals('Unveraendert', EditFrame.grdListe.Cells[2, 0]);
    Rows := nil;
    SetLength(Rows, 2);
    Rows[0].Name := 'Erste Person';
    Rows[0].Nummer := 12;
    Rows[1].Name := 'Zweite Person';
    Rows[1].Nummer := 34;
    EditFrame.ZeigeEinzelpersonen(Rows);
    AssertEquals(3, EditFrame.grdListe.RowCount);
    AssertEquals('Erste Person', EditFrame.grdListe.Cells[0, 1]);
    AssertEquals('12', EditFrame.grdListe.Cells[1, 1]);
    AssertTrue(EditFrame.ListenSprungnummer(1, Ziel));
    AssertEquals(12, Ziel);
    AssertTrue(EditFrame.ListenSprungnummer(2, Ziel));
    AssertEquals(34, Ziel);
    AssertFalse(EditFrame.ListenSprungnummer(0, Ziel));
    AssertTrue(EditFrame.grdListe.Visible);

    Einzelpersonen1.OnClick(Einzelpersonen1);
    AssertEquals('Header remains after the real list scan.',
      1, EditFrame.grdListe.RowCount);
    AssertEquals('Einzelpersonen', EditFrame.grdListe.Cells[1, 0]);
    AssertTrue(EditFrame.grdListe.Visible);
    AssertEquals('The scan must keep the current person.',
      10, Data.FieldByName('Nummer').AsInteger);
  finally
    if Main <> nil then
    begin
      Main.CloseTenant;
      Main.Free;
    end;
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(MarriageFile);
    DeleteFile(ChangeFileExt(MarriageFile, '.PX'));
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(MarriageFile + '.dbparadox.lock');
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PersonDraft.TestAdapterFilterAndNonLinkedRelationshipsReadConfiguredTenant;
var
  Root, Tenant, PersonFile, MarriageFile: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  ViewModel: TAHW52HauptfensterViewModel;
  Source, ListSource: TDataSource;
  Zeilen: TBeziehungsZeilenProbe;
  Liste: TBeziehungsListeViewModel;
  Nummer, StartNummer: Integer;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52Filter-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  if not ForceDirectories(Tenant) then
    raise Exception.Create('Could not create synthetic filter tenant.');
  Module := nil;
  Adapter := nil;
  ViewModel := nil;
  Liste := nil;
  try
    WriteSyntheticFilterPersonTable(PersonFile);
    CreateSyntheticMarriageFamily(Tenant, '10', '30');
    Module := TDataModule2.PrepareConfiguredTenant(nil, Tenant);
    try
      Source := Module.OpenConfiguredPersonSelection;
      AssertEquals(5, Source.DataSet.RecordCount);
      AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger);
      ListSource := Module.OpenConfiguredPersonList;
      AssertEquals(5, ListSource.DataSet.RecordCount);
      AssertEquals(Ord(cpnFound),
        Ord(Module.SelectConfiguredPersonNumber(ListSource, 10)));
      AssertEquals('Familie',
        ListSource.DataSet.FieldByName('Familienname').AsString);
      AssertEquals('AKA', ListSource.DataSet.FieldByName('AKA').AsString);
      AssertEquals(Ord(cnsFound),
        Ord(Module.SelectConfiguredPersonName(ListSource, 'Fami', '', False)));
      AssertEquals('A family name in the selection list is searchable.',
        10, ListSource.DataSet.FieldByName('Nummer').AsInteger);
      AssertEquals(Ord(cnsFound),
        Ord(Module.SelectConfiguredPersonName(ListSource, '', 'AKA', False)));
      AssertEquals('An AKA in the selection list is searchable.',
        10, ListSource.DataSet.FieldByName('Nummer').AsInteger);
      AssertEquals(Ord(cnsFound),
        Ord(Module.SelectConfiguredPersonName(ListSource, 'Paul', '', False)));
      AssertEquals('A name entered in the surname field also matches given names.',
        20, ListSource.DataSet.FieldByName('Nummer').AsInteger);
      Adapter := CreateGenealogyDataModuleAdapter(Module);
      ViewModel := TAHW52HauptfensterViewModel.Create;
      ViewModel.SetDataModule(Adapter);

      AssertTrue(ViewModel.SuchePersonFuerFilter(pfaID, 'A-2'));
      AssertEquals('The filter search must restore the current person.',
        10, Source.DataSet.FieldByName('Nummer').AsInteger);
      AssertTrue(ViewModel.AktivePersonenfilterArt = pfaKein);

      ViewModel.SetzePersonenfilter(pfaID, 'A-2');
      AssertTrue(ViewModel.AktivePersonenfilterArt = pfaID);
      AssertEquals('A-2', ViewModel.AktivePersonenfilterWert);
      AssertEquals(1, Source.DataSet.RecordCount);
      AssertEquals(30, Source.DataSet.FieldByName('Nummer').AsInteger);
      AssertEquals('Mueller', Source.DataSet.FieldByName('Name').AsString);
      AssertEquals('The independent selection list is filtered too.',
        1, ListSource.DataSet.RecordCount);
      AssertEquals('Mueller', ListSource.DataSet.FieldByName('Name').AsString);
      AssertFalse('Filter search only scans the visible filtered set.',
        ViewModel.SuchePersonFuerFilter(pfaName, 'Schmidt'));
      AssertEquals(30, Source.DataSet.FieldByName('Nummer').AsInteger);

      ViewModel.FilterAus;
      AssertTrue(ViewModel.AktivePersonenfilterArt = pfaKein);
      AssertEquals(5, Source.DataSet.RecordCount);
      AssertEquals(5, ListSource.DataSet.RecordCount);
      AssertEquals('Filter clear keeps the current person.',
        30, Source.DataSet.FieldByName('Nummer').AsInteger);

      AssertTrue(ViewModel.SuchePersonFuerFilter(pfaName, 'Schmidt'));
      AssertEquals(30, Source.DataSet.FieldByName('Nummer').AsInteger);
      ViewModel.SetzePersonenfilter(pfaName, 'Schmidt');
      AssertEquals(1, Source.DataSet.RecordCount);
      AssertEquals(20, Source.DataSet.FieldByName('Nummer').AsInteger);

      ViewModel.FilterAus;
      AssertTrue(ViewModel.SuchePersonFuerFilter(pfaHausname, 'Lindenhof'));
      ViewModel.SetzePersonenfilter(pfaHausname, 'Lindenhof');
      AssertEquals(2, Source.DataSet.RecordCount);
      AssertEquals('A non-matching current person moves to the first match.',
        10, Source.DataSet.FieldByName('Nummer').AsInteger);
      AssertFalse(ViewModel.SuchePersonFuerFilter(pfaHausname, 'Eichenhof'));
      AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger);

      ViewModel.FilterAus;
      AssertTrue(Adapter.SucheHausnamen(' Lindenhof '));
      AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger);
      Adapter.PositionierePerson(30);
      AssertEquals(30, Source.DataSet.FieldByName('Nummer').AsInteger);
      Adapter.SetzeHausnamenfilter('Lindenhof');
      AssertEquals(2, Source.DataSet.RecordCount);
      AssertEquals(30, Source.DataSet.FieldByName('Nummer').AsInteger);
      Adapter.FilterAus;
      AssertEquals(5, Source.DataSet.RecordCount);

      StartNummer := ViewModel.BereiteNichtverknuepfteBeziehungenVor;
      AssertEquals(30, StartNummer);
      ViewModel.PositionierePersonenFuerBeziehungssuche;
      AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger);
      Nummer := StartNummer;
      Zeilen := TBeziehungsZeilenProbe.Create;
      Liste := TBeziehungsListeViewModel.Create(@Zeilen.Hinzufuegen);
      try
        ViewModel.SucheNichtverknuepfteBeziehungen(Nummer,
          @Liste.EmpfangePerson);
        AssertEquals(2, Liste.Anzahl);
        AssertEquals('10:Mueller Anna;20:Schmidt Paul;', Zeilen.Nummern);
        AssertEquals(40, Nummer);
      finally
        Liste.Free;
        Liste := nil;
        Zeilen.Free;
      end;
      ViewModel.StellePersonNachBeziehungssucheWieder(Nummer);
      AssertEquals(40, Source.DataSet.FieldByName('Nummer').AsInteger);

      ViewModel.SetzePersonenfilter(pfaID, 'B-2');
      Nummer := ViewModel.BereiteNichtverknuepfteBeziehungenVor;
      AssertEquals(20, Nummer);
      Zeilen := TBeziehungsZeilenProbe.Create;
      Liste := TBeziehungsListeViewModel.Create(@Zeilen.Hinzufuegen);
      try
        ViewModel.SucheNichtverknuepfteBeziehungen(Nummer,
          @Liste.EmpfangePerson);
        AssertEquals(0, Liste.Anzahl);
        AssertEquals('', Zeilen.Nummern);
      finally
        Liste.Free;
        Liste := nil;
        Zeilen.Free;
      end;
      ViewModel.StellePersonNachBeziehungssucheWieder(Nummer);
      AssertEquals(20, Source.DataSet.FieldByName('Nummer').AsInteger);
    finally
      Liste.Free;
      ViewModel.Free;
      ViewModel := nil;
      Adapter := nil;
      Module.Free;
      Module := nil;
    end;
  finally
    Liste.Free;
    ViewModel.Free;
    Adapter := nil;
    if Module <> nil then Module.Free;
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(MarriageFile);
    DeleteFile(ChangeFileExt(MarriageFile, '.PX'));
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(MarriageFile + '.dbparadox.lock');
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PersonDraft.TestMainWindowFilterMenusAndNonLinkedRelationships;
var
  Root, Tenant, PersonFile, MarriageFile: string;
  Main: TAHNHauptfenster;
  EditFrame: TBearbeitenFrame;
  Filter1, ID1, Name1, Hausname1, aus1, Nichtverkn: TMenuItem;
  Data: TDataSet;
  Ziel: Integer;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52FilterMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  if not ForceDirectories(Tenant) then
    raise Exception.Create('Could not create synthetic filter main tenant.');
  Main := nil;
  try
    WriteSyntheticFilterPersonTable(PersonFile);
    CreateSyntheticMarriageFamily(Tenant, '10', '30');
    Main := TAHNHauptfenster.Create(nil);
    Filter1 := Main.FindComponent('Filter1') as TMenuItem;
    ID1 := Main.FindComponent('ID1') as TMenuItem;
    Name1 := Main.FindComponent('Name1') as TMenuItem;
    Hausname1 := Main.FindComponent('Hausname1') as TMenuItem;
    aus1 := Main.FindComponent('aus1') as TMenuItem;
    Nichtverkn := Main.FindComponent('nichtverknpfteBeziehungen1') as TMenuItem;
    AssertNotNull(Filter1);
    AssertNotNull(ID1);
    AssertNotNull(Name1);
    AssertNotNull(Hausname1);
    AssertNotNull(aus1);
    AssertNotNull(Nichtverkn);
    AssertTrue(Assigned(ID1.OnClick));
    AssertTrue(Assigned(Name1.OnClick));
    AssertTrue(Assigned(Hausname1.OnClick));
    AssertTrue(Assigned(aus1.OnClick));
    AssertTrue(Assigned(Nichtverkn.OnClick));
    AssertFalse('Filter menu is disabled without tenant.', Filter1.Enabled);
    AssertFalse('Unlinked relations are disabled without tenant.',
      Nichtverkn.Enabled);
    Main.SwitchTenant(Tenant);
    AssertTrue('Filter menu is enabled with tenant.', Filter1.Enabled);
    AssertTrue('Unlinked relations are enabled with tenant.',
      Nichtverkn.Enabled);
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    AssertNotNull(EditFrame);
    Data := EditFrame.dbeVornamen.DataSource.DataSet;
    AssertEquals(10, Data.FieldByName('Nummer').AsInteger);

    Nichtverkn.OnClick(Nichtverkn);
    AssertEquals('nicht verknüpfte Beziehungen',
      EditFrame.grdListe.Cells[1, 0]);
    AssertEquals(3, EditFrame.grdListe.RowCount);
    AssertEquals('Mueller Anna', EditFrame.grdListe.Cells[0, 1]);
    AssertEquals('10', EditFrame.grdListe.Cells[1, 1]);
    AssertEquals('Schmidt Paul', EditFrame.grdListe.Cells[0, 2]);
    AssertEquals('20', EditFrame.grdListe.Cells[1, 2]);
    AssertTrue(EditFrame.ListenSprungnummer(1, Ziel));
    AssertEquals(10, Ziel);
    AssertTrue(EditFrame.ListenSprungnummer(2, Ziel));
    AssertEquals(20, Ziel);
    AssertTrue(EditFrame.grdListe.Visible);
    AssertEquals('The search restores the last unlinked child.',
      40, Data.FieldByName('Nummer').AsInteger);

    ID1.Checked := True;
    Name1.Checked := True;
    Hausname1.Checked := True;
    EditFrame.dbtNummer.Color := clRed;
    aus1.OnClick(aus1);
    AssertFalse(EditFrame.grdListe.Visible);
    AssertEquals(Ord(clSilver), Ord(EditFrame.dbtNummer.Color));
    AssertFalse(ID1.Checked);
    AssertFalse(Name1.Checked);
    AssertFalse(Hausname1.Checked);
  finally
    if Main <> nil then
    begin
      Main.CloseTenant;
      Main.Free;
    end;
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(MarriageFile);
    DeleteFile(ChangeFileExt(MarriageFile, '.PX'));
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(MarriageFile + '.dbparadox.lock');
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PersonDraft.TestAdapterPrivacyFilterReadsConfiguredTenant;
var
  Root, Tenant, PersonFile, MarriageFile: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  ViewModel: TAHW52HauptfensterViewModel;
  Source, ListSource: TDataSource;
  Numbers: string;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52Privacy-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  if not ForceDirectories(Tenant) then
    raise Exception.Create('Could not create synthetic privacy tenant.');
  Module := nil;
  Adapter := nil;
  ViewModel := nil;
  PrivacyModeState.SetPrivacyBirthYearLimit(0);
  try
    WriteSyntheticFilterPersonTable(PersonFile);
    WriteSyntheticEmptyMarriageFamily(Tenant);
    Module := TDataModule2.PrepareConfiguredTenant(nil, Tenant);
    try
      Source := Module.OpenConfiguredPersonSelection;
      ListSource := Module.OpenConfiguredPersonList;
      Adapter := CreateGenealogyDataModuleAdapter(Module);
      ViewModel := TAHW52HauptfensterViewModel.Create;
      ViewModel.SetDataModule(Adapter);

      ViewModel.SetzeDatenschutz(1950);
      AssertTrue(ViewModel.AktivePersonenfilterArt = pfaDatenschutz);
      AssertEquals('1950', ViewModel.AktivePersonenfilterWert);
      AssertEquals(1950, PrivacyModeState.GetPrivacyBirthYearLimit);
      AssertEquals(4, Source.DataSet.RecordCount);
      AssertEquals(4, ListSource.DataSet.RecordCount);
      AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger);
      Numbers := '';
      Source.DataSet.First;
      while not Source.DataSet.EOF do
      begin
        Numbers := Numbers + Source.DataSet.FieldByName('Nummer').AsString + ',';
        Source.DataSet.Next;
      end;
      AssertEquals('10,30,40,50,', Numbers);
      Source.DataSet.First;

      ViewModel.DatenschutzAus;
      AssertTrue(ViewModel.AktivePersonenfilterArt = pfaKein);
      AssertEquals(0, PrivacyModeState.GetPrivacyBirthYearLimit);
      AssertEquals(5, Source.DataSet.RecordCount);
      AssertEquals(5, ListSource.DataSet.RecordCount);
      AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger);

      ViewModel.SetzeDatenschutz(1940);
      AssertEquals(2, Source.DataSet.RecordCount);
      AssertEquals(2, ListSource.DataSet.RecordCount);
      AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger);
      Numbers := '';
      Source.DataSet.First;
      while not Source.DataSet.EOF do
      begin
        Numbers := Numbers + Source.DataSet.FieldByName('Nummer').AsString + ',';
        Source.DataSet.Next;
      end;
      AssertEquals('10,40,', Numbers);

      ViewModel.SetzePersonenfilter(pfaID, 'B-2');
      AssertTrue(ViewModel.AktivePersonenfilterArt = pfaID);
      AssertEquals(0, PrivacyModeState.GetPrivacyBirthYearLimit);
      AssertEquals(1, Source.DataSet.RecordCount);
      AssertEquals(20, Source.DataSet.FieldByName('Nummer').AsInteger);
      AssertEquals(1, ListSource.DataSet.RecordCount);

      ViewModel.FilterAus;
      Adapter.SetzeDatenschutzfilter(1940);
      AssertEquals(2, Source.DataSet.RecordCount);
      Adapter.FilterAus;
      AssertEquals(5, Source.DataSet.RecordCount);
    finally
      ViewModel.Free;
      ViewModel := nil;
      Adapter := nil;
      Module.Free;
      Module := nil;
    end;
  finally
    ViewModel.Free;
    Adapter := nil;
    if Module <> nil then Module.Free;
    PrivacyModeState.SetPrivacyBirthYearLimit(0);
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(MarriageFile);
    DeleteFile(ChangeFileExt(MarriageFile, '.PX'));
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(MarriageFile + '.dbparadox.lock');
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PersonDraft.TestMainWindowPrivacyModeMenus;
var
  Root, Tenant, PersonFile, MarriageFile: string;
  Main: TAHNHauptfenster;
  EditFrame: TBearbeitenFrame;
  EinItem, AusItem: TMenuItem;
  Data: TDataSet;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52PrivacyMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  if not ForceDirectories(Tenant) then
    raise Exception.Create('Could not create synthetic privacy main tenant.');
  Main := nil;
  PrivacyModeState.SetPrivacyBirthYearLimit(0);
  try
    WriteSyntheticFilterPersonTable(PersonFile);
    CreateSyntheticMarriageFamily(Tenant, '10', '30');
    Main := TAHNHauptfenster.Create(nil);
    EinItem := Main.FindComponent('Datenschutzein1') as TMenuItem;
    AusItem := Main.FindComponent('Datenschutzaus1') as TMenuItem;
    AssertNotNull(EinItem);
    AssertNotNull(AusItem);
    AssertTrue(Assigned(EinItem.OnClick));
    AssertTrue(Assigned(AusItem.OnClick));
    AssertFalse('Privacy enable is disabled without tenant.',
      EinItem.Enabled);
    AssertFalse('Privacy disable is disabled without tenant.',
      AusItem.Enabled);
    Main.SwitchTenant(Tenant);
    AssertTrue('Privacy enable is enabled with tenant.', EinItem.Enabled);
    AssertTrue('Privacy disable is enabled with tenant.', AusItem.Enabled);
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    AssertNotNull(EditFrame);
    Data := EditFrame.dbeVornamen.DataSource.DataSet;
    AssertEquals(5, Data.RecordCount);
    AssertEquals(10, Data.FieldByName('Nummer').AsInteger);

    Main.DatenschutzEin(1950);
    Data := EditFrame.dbeVornamen.DataSource.DataSet;
    AssertEquals(4, Data.RecordCount);
    AssertEquals(10, Data.FieldByName('Nummer').AsInteger);
    AssertEquals(Ord(clYellow), Ord(EditFrame.dbtNummer.Color));
    AssertTrue(Pos('(Datenschutz: geb. max. 1950)', Main.Caption) > 0);
    AssertEquals(1950, PrivacyModeState.GetPrivacyBirthYearLimit);

    AusItem.OnClick(AusItem);
    Data := EditFrame.dbeVornamen.DataSource.DataSet;
    AssertEquals(5, Data.RecordCount);
    AssertEquals(10, Data.FieldByName('Nummer').AsInteger);
    AssertEquals(Ord(clSilver), Ord(EditFrame.dbtNummer.Color));
    AssertTrue(Pos('Datenschutz', Main.Caption) = 0);
    AssertEquals(0, PrivacyModeState.GetPrivacyBirthYearLimit);
  finally
    if Main <> nil then
    begin
      Main.CloseTenant;
      Main.Free;
    end;
    PrivacyModeState.SetPrivacyBirthYearLimit(0);
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(MarriageFile);
    DeleteFile(ChangeFileExt(MarriageFile, '.PX'));
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(MarriageFile + '.dbparadox.lock');
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PersonDraft.TestAdapterOrtslisteReadsConfiguredTenant;
var
  Root, Tenant, PersonFile, MarriageFile, PlaceFile: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  ViewModel: TAHW52HauptfensterViewModel;
  Liste, Lines: TStringList;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52Ortsliste-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  PlaceFile := IncludeTrailingPathDelimiter(Tenant) + 'LOC.db';
  if not ForceDirectories(Tenant) then
    raise Exception.Create('Could not create synthetic place-list tenant.');
  Module := nil;
  Adapter := nil;
  ViewModel := nil;
  Liste := nil;
  Lines := nil;
  try
    WriteSyntheticFilterPersonTable(PersonFile);
    CreateSyntheticMarriageFamily(Tenant, '10', '30');
    WriteSyntheticDraftPlaceTable(PlaceFile);
    Module := TDataModule2.PrepareConfiguredTenant(nil, Tenant);
    try
      Module.OpenConfiguredPersonSelection;
      Adapter := CreateGenealogyDataModuleAdapter(Module);
      ViewModel := TAHW52HauptfensterViewModel.Create;
      ViewModel.SetDataModule(Adapter);

      AssertEquals(5, Adapter.OrtslistenPersonenAnzahl);
      AssertEquals(5, ViewModel.OrtslistenPersonenAnzahl);

      Liste := Adapter.SammleOrtsliste('', True, True);
      try
        AssertEquals(2, Liste.Count);
        AssertEquals('Bonn', Liste[0]);
        AssertEquals('Koeln', Liste[1]);
      finally
        Liste.Free;
        Liste := nil;
      end;

      Liste := Adapter.SammleOrtsliste('Mueller', False, True);
      try
        AssertEquals(2, Liste.Count);
        AssertEquals('Bonn', Liste[0]);
        AssertEquals('Koeln', Liste[1]);
      finally
        Liste.Free;
        Liste := nil;
      end;

      Liste := ViewModel.SammleOrtsliste('', True, False);
      try
        AssertEquals(3, Liste.Count);
        AssertEquals('Kind', Liste[0]);
        AssertEquals('Mueller', Liste[1]);
        AssertEquals('Schmidt', Liste[2]);
      finally
        Liste.Free;
        Liste := nil;
      end;

      Liste := Adapter.SammleOrtsliste('Bonn', False, False);
      try
        AssertEquals(2, Liste.Count);
        AssertEquals('Kind', Liste[0]);
        AssertEquals('Mueller', Liste[1]);
      finally
        Liste.Free;
        Liste := nil;
      end;

      Liste := Adapter.SammleOrtsliste('Hamburg', False, False);
      try
        AssertEquals(1, Liste.Count);
        AssertEquals('Schmidt', Liste[0]);
      finally
        Liste.Free;
        Liste := nil;
      end;

      Lines := TStringList.Create;
      Lines.Add('Bonn');
      Lines.Add('Koeln');
      ViewModel.SchreibeOrtsliste(Lines);
      AssertEquals(2, Adapter.BerichtZeilenAnzahl);
      Lines.Clear;
      Adapter.LeseBerichtZeilen(Lines);
      AssertEquals(2, Lines.Count);
      AssertEquals('Bonn', Lines[0]);
      AssertEquals('Koeln', Lines[1]);
    finally
      Lines.Free;
      Lines := nil;
      Liste.Free;
      Liste := nil;
      ViewModel.Free;
      ViewModel := nil;
      Adapter := nil;
      Module.Free;
      Module := nil;
    end;
  finally
    Lines.Free;
    Liste.Free;
    ViewModel.Free;
    Adapter := nil;
    if Module <> nil then Module.Free;
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(MarriageFile);
    DeleteFile(ChangeFileExt(MarriageFile, '.PX'));
    DeleteFile(PlaceFile);
    DeleteFile(ChangeFileExt(PlaceFile, '.PX'));
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(MarriageFile + '.dbparadox.lock');
    DeleteFile(PlaceFile + '.dbparadox.lock');
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PersonDraft.TestMainWindowOrtslisteMenus;
var
  Root, Tenant, PersonFile, MarriageFile, PlaceFile: string;
  Main: TAHNHauptfenster;
  AlleItem, ProbandItem: TMenuItem;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52OrtslisteMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  PlaceFile := IncludeTrailingPathDelimiter(Tenant) + 'LOC.db';
  if not ForceDirectories(Tenant) then
    raise Exception.Create('Could not create synthetic place-list main tenant.');
  Main := nil;
  try
    WriteSyntheticFilterPersonTable(PersonFile);
    CreateSyntheticMarriageFamily(Tenant, '10', '30');
    WriteSyntheticDraftPlaceTable(PlaceFile);
    Main := TAHNHauptfenster.Create(nil);
    AlleItem := Main.FindComponent('allePersonen2') as TMenuItem;
    ProbandItem := Main.FindComponent('Probandenname1') as TMenuItem;
    AssertNotNull(AlleItem);
    AssertNotNull(ProbandItem);
    AssertTrue(Assigned(AlleItem.OnClick));
    AssertTrue(Assigned(ProbandItem.OnClick));
    AssertFalse('Ortsliste alle Personen is disabled without tenant.',
      AlleItem.Enabled);
    AssertFalse('Ortsliste Probandenname is disabled without tenant.',
      ProbandItem.Enabled);
    Main.SwitchTenant(Tenant);
    AssertTrue('Ortsliste alle Personen is enabled with tenant.',
      AlleItem.Enabled);
    AssertTrue('Ortsliste Probandenname is enabled with tenant.',
      ProbandItem.Enabled);
  finally
    if Main <> nil then
    begin
      Main.CloseTenant;
      Main.Free;
    end;
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(MarriageFile);
    DeleteFile(ChangeFileExt(MarriageFile, '.PX'));
    DeleteFile(PlaceFile);
    DeleteFile(ChangeFileExt(PlaceFile, '.PX'));
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(MarriageFile + '.dbparadox.lock');
    DeleteFile(PlaceFile + '.dbparadox.lock');
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

initialization
  RegisterTest(TTestAHW52PersonDraft);

end.
