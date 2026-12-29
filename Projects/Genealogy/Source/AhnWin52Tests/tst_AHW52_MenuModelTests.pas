unit tst_AHW52_MenuModelTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52MenuModel = class(TTestCase)
  published
    procedure TestFamilienMenueModelAndViewModel;
    procedure TestBuildActionsCreatesGeheZuAndTrennenEntries;
    procedure TestUnlinkFamilyRelation;
    procedure TestDeletePersonWithRelations;
    procedure TestLinkFamilyRelation;
    procedure TestClearBiologicalParents;
    procedure TestGrafikPruefung;
  end;

implementation

uses
  SysUtils, DB, SQLDB, SQLite3Conn,
  AHNFamilienVerknuepfungVertrag, AHNWinModel, AHNFamilienMenueVM,
  AHW52HauptfensterModel, GenealogyDataModuleAccess, AHW52FamilyRelationWriter;

procedure TTestAHW52MenuModel.TestFamilienMenueModelAndViewModel;
var
  Eingabe: TFamilienMenueEingabe;
  Zustand: TFamilienMenueZustand;
  Anzeige: TFamilienMenueAnzeige;
  Aktion: TFamilienMenueAktion;
  AktionsAnzeige: TFamilienMenueAktionAnzeige;
begin
  Eingabe := Default(TFamilienMenueEingabe);
  Zustand := TFamilienMenueModel.Berechne(Eingabe);
  AssertTrue('Free new person is possible without a person.',
    Zustand.NeuAllgemein);
  AssertFalse('Family drafts require a person.', Zustand.NeuVater);

  Eingabe.DatensatzAktiv := True;
  Eingabe.PersonNummer := 42;
  Eingabe.Geschlecht := 'W';
  Zustand := TFamilienMenueModel.Berechne(Eingabe);
  AssertTrue(Zustand.NeuVater);
  AssertTrue(Zustand.NeuMutter);
  AssertTrue(Zustand.NeuKind);
  AssertTrue(Zustand.NeuPartner);
  AssertFalse('Sibling needs a known parent.', Zustand.NeuGeschwister);

  Eingabe.VaterNummer := 10;
  Eingabe.MutterNummer := 11;
  Zustand := TFamilienMenueModel.Berechne(Eingabe);
  AssertFalse(Zustand.NeuVater);
  AssertFalse(Zustand.NeuMutter);
  AssertTrue(Zustand.NeuGeschwister);
  AssertTrue(Zustand.VaterEntfernen);
  AssertTrue(Zustand.MutterEntfernen);

  Eingabe.PersonenEntwurfAktiv := True;
  Zustand := TFamilienMenueModel.Berechne(Eingabe);
  AssertFalse(Zustand.NeuAllgemein);
  AssertFalse(Zustand.NeuPartner);
  AssertFalse(Zustand.Verbinden);

  Eingabe.PersonenEntwurfAktiv := False;
  Eingabe.Geschlecht := '';
  Zustand := TFamilienMenueModel.Berechne(Eingabe);
  AssertFalse('Kind needs a known gender.', Zustand.NeuKind);

  Anzeige := TFamilienMenueViewModel.BereiteVor(Eingabe);
  AssertEquals('Neuer Vater', Anzeige.VaterNeu);
  AssertEquals('Mutter wählen', Anzeige.MutterWaehlen);
  Eingabe.NeutraleEltern := True;
  Anzeige := TFamilienMenueViewModel.BereiteVor(Eingabe);
  AssertEquals('Neue Bezugsperson 2', Anzeige.VaterNeu);
  AssertEquals('Bezugsperson 1 entfernen', Anzeige.MutterEntfernen);

  Aktion := Default(TFamilienMenueAktion);
  Aktion.Bezug := 10;
  Aktion.Ziel := 20;
  Aktion.Art := fmPartner;
  Aktion.Trennen := True;
  Aktion.Praefix := 'P';
  Aktion.Name := 'Müller & Co';
  AktionsAnzeige := TFamilienMenueViewModel.BereiteAktionVor(Aktion);
  AssertEquals(10, AktionsAnzeige.Bezug);
  AssertEquals(20, AktionsAnzeige.Ziel);
  AssertTrue(AktionsAnzeige.Trennen);
  AssertEquals('P: Müller && Co (20)', AktionsAnzeige.Caption);
end;

procedure TTestAHW52MenuModel.TestBuildActionsCreatesGeheZuAndTrennenEntries;
var
  Model: TAHW52HauptfensterModel;
  Context: TAHW52MenuContext;
  Aktionen: TFamilienAktionenModel;
  I: Integer;
  Action: TFamilienMenueAktion;
  FoundFather, FoundMother, FoundPartner, FoundChild: Boolean;
begin
  Model := TAHW52HauptfensterModel.Create;
  Aktionen := TFamilienAktionenModel.Create;
  try
    Context := Default(TAHW52MenuContext);
    Context.MandantOffen := True;
    Context.Schreibbar := True;
    Context.PersonAktiv := True;
    Context.PersonNummer := 10;
    Context.VaterNummer := 20;
    Context.VaterName := 'Vater Name';
    Context.MutterNummer := 30;
    Context.MutterName := 'Mutter Name';
    SetLength(Context.Relationen, 3);
    Context.Relationen[0].ZielNummer := 40;
    Context.Relationen[0].Name := 'Partner';
    Context.Relationen[0].Vornamen := 'Paul';
    Context.Relationen[0].Art := fmPartner;
    Context.Relationen[0].Verbunden := True;
    Context.Relationen[1].ZielNummer := 50;
    Context.Relationen[1].Name := 'Kind';
    Context.Relationen[1].Vornamen := 'Lena';
    Context.Relationen[1].Art := fmKindBiologisch;
    Context.Relationen[1].Verbunden := True;
    Context.Relationen[2] := Context.Relationen[1]; // duplicate must be ignored

    Model.BuildActions(Context, Aktionen);
    AssertEquals('Each relation produces Gehe-zu and Trennen actions.', 8,
      Aktionen.Anzahl);
    FoundFather := False;
    FoundMother := False;
    FoundPartner := False;
    FoundChild := False;
    for I := 0 to Aktionen.Anzahl - 1 do
    begin
      Action := Aktionen.Aktion(I);
      AssertEquals(10, Action.Bezug);
      if (Action.Art = fmVater) and (Action.Ziel = 20) then
      begin
        FoundFather := True;
        AssertEquals('Vater Name', Action.Name);
      end;
      if (Action.Art = fmMutter) and (Action.Ziel = 30) then
        FoundMother := True;
      if (Action.Art = fmPartner) and (Action.Ziel = 40) then
      begin
        FoundPartner := True;
        AssertEquals('Partner Paul', Action.Name);
      end;
      if (Action.Art = fmKindBiologisch) and (Action.Ziel = 50) then
      begin
        FoundChild := True;
        AssertEquals('Kind Lena', Action.Name);
      end;
    end;
    AssertTrue(FoundFather);
    AssertTrue(FoundMother);
    AssertTrue(FoundPartner);
    AssertTrue(FoundChild);
  finally
    Aktionen.Free;
    Model.Free;
  end;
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

function NewSqliteConnection: TSQLite3Connection;
begin
  Result := TSQLite3Connection.Create(nil);
  Result.DatabaseName := ':memory:';
  Result.OpenFlags := [sofReadWrite, sofCreate, sofMemory];
  Result.Connected := True;
  ExecSql(Result,
    'create table persons (Nummer integer primary key, Vater integer, ' +
    'Mutter integer, Name text, Geschlecht text)');
  ExecSql(Result,
    'create table marriages (Numr integer primary key autoincrement, ' +
    'Nummer integer not null, Epnum integer not null, Verbind text)');
end;

procedure TTestAHW52MenuModel.TestUnlinkFamilyRelation;
var
  Connection: TSQLite3Connection;
  Rejected: Boolean;
begin
  Connection := NewSqliteConnection;
  try
    ExecSql(Connection,
      'insert into persons (Nummer, Vater, Mutter, Name, Geschlecht) values ' +
      '(10, 20, 30, ''Anna'', ''W''), (20, 0, 0, ''Vater'', ''M''), ' +
      '(30, 0, 0, ''Mutter'', ''W''), (40, 0, 0, ''Partner'', ''M''), ' +
      '(50, 10, 30, ''Kind'', ''W'')');
    ExecSql(Connection,
      'insert into marriages (Nummer, Epnum, Verbind) values ' +
      '(10, 40, ''Eheschliessung''), (40, 10, ''Eheschliessung'')');
    UnlinkFamilyRelation(Connection, 'persons', '', 10, 20, fmVater);
    AssertEquals(0, ScalarInt(Connection,
      'select Vater from persons where Nummer = 10'));
    UnlinkFamilyRelation(Connection, 'persons', '', 10, 30, fmMutter);
    AssertEquals(0, ScalarInt(Connection,
      'select Mutter from persons where Nummer = 10'));
    UnlinkFamilyRelation(Connection, 'persons', '', 10, 50,
      fmKindBiologisch);
    AssertEquals(0, ScalarInt(Connection,
      'select Vater from persons where Nummer = 50'));
    AssertEquals(30, ScalarInt(Connection,
      'select Mutter from persons where Nummer = 50'));
    UnlinkFamilyRelation(Connection, 'persons', 'marriages', 10, 40,
      fmPartner);
    AssertEquals(0, ScalarInt(Connection,
      'select count(*) from marriages'));

    Rejected := False;
    try
      UnlinkFamilyRelation(Connection, 'persons', 'marriages', 10, 40,
        fmPartner);
    except
      on E: EFamilyRelationConflict do Rejected := True;
    end;
    AssertTrue('Removing an already removed partnership must conflict.',
      Rejected);
  finally
    Connection.Free;
  end;
end;

procedure TTestAHW52MenuModel.TestDeletePersonWithRelations;
var
  Connection: TSQLite3Connection;
begin
  Connection := NewSqliteConnection;
  try
    ExecSql(Connection,
      'insert into persons (Nummer, Vater, Mutter, Name, Geschlecht) values ' +
      '(10, 20, 30, ''Anna'', ''W''), (20, 0, 0, ''Vater'', ''M''), ' +
      '(30, 0, 0, ''Mutter'', ''W''), (40, 0, 0, ''Partner'', ''M''), ' +
      '(50, 10, 30, ''Kind'', ''W'')');
    ExecSql(Connection,
      'insert into marriages (Nummer, Epnum, Verbind) values ' +
      '(10, 40, ''Eheschliessung''), (40, 10, ''Eheschliessung'')');
    DeletePersonWithRelations(Connection, 'persons', 'marriages', 10);
    AssertEquals(0, ScalarInt(Connection,
      'select count(*) from persons where Nummer = 10'));
    AssertEquals(0, ScalarInt(Connection,
      'select Vater from persons where Nummer = 50'));
    AssertEquals(30, ScalarInt(Connection,
      'select Mutter from persons where Nummer = 50'));
    AssertEquals(0, ScalarInt(Connection,
      'select count(*) from marriages'));
    AssertEquals(4, ScalarInt(Connection,
      'select count(*) from persons'));
  finally
    Connection.Free;
  end;
end;

procedure TTestAHW52MenuModel.TestLinkFamilyRelation;
var
  Connection: TSQLite3Connection;
  Rejected: Boolean;
begin
  Connection := NewSqliteConnection;
  try
    ExecSql(Connection,
      'insert into persons (Nummer, Vater, Mutter, Name, Geschlecht) values ' +
      '(10, 0, 0, ''Anna'', ''M''), (20, 0, 0, ''Vater'', ''M''), ' +
      '(30, 0, 0, ''Mutter'', ''W''), (40, 0, 0, ''Kind'', ''W''), ' +
      '(50, 0, 0, ''Partner'', ''M'')');

    LinkFamilyRelation(Connection, 'persons', '', 10, 20, fvVater);
    AssertEquals(20, ScalarInt(Connection,
      'select Vater from persons where Nummer = 10'));
    LinkFamilyRelation(Connection, 'persons', '', 10, 30, fvMutter);
    AssertEquals(30, ScalarInt(Connection,
      'select Mutter from persons where Nummer = 10'));
    LinkFamilyRelation(Connection, 'persons', '', 10, 40, fvKind);
    AssertEquals(10, ScalarInt(Connection,
      'select Vater from persons where Nummer = 40'));
    LinkFamilyRelation(Connection, 'persons', '', 30, 40, fvKind);
    AssertEquals(30, ScalarInt(Connection,
      'select Mutter from persons where Nummer = 40'));
    LinkFamilyRelation(Connection, 'persons', 'marriages', 10, 50,
      fvPartner);
    AssertEquals(2, ScalarInt(Connection,
      'select count(*) from marriages'));
    AssertEquals(1, ScalarInt(Connection,
      'select count(*) from marriages where Nummer = 10 and Epnum = 50'));
    AssertEquals(1, ScalarInt(Connection,
      'select count(*) from marriages where Nummer = 50 and Epnum = 10'));

    Rejected := False;
    try
      LinkFamilyRelation(Connection, 'persons', 'marriages', 10, 50,
        fvPartner);
    except
      on E: EFamilyRelationConflict do Rejected := True;
    end;
    AssertTrue('Duplicate partnership must conflict.', Rejected);

    Rejected := False;
    try
      LinkFamilyRelation(Connection, 'persons', '', 20, 10, fvVater);
    except
      on E: EFamilyRelationConflict do Rejected := True;
    end;
    AssertTrue('Parent-child cycle must conflict.', Rejected);
  finally
    Connection.Free;
  end;
end;

procedure TTestAHW52MenuModel.TestClearBiologicalParents;
var
  Connection: TSQLite3Connection;
begin
  Connection := NewSqliteConnection;
  try
    ExecSql(Connection,
      'insert into persons (Nummer, Vater, Mutter, Name, Geschlecht) values ' +
      '(10, 20, 30, ''Kind'', ''W''), (20, 0, 0, ''Vater'', ''M''), ' +
      '(30, 0, 0, ''Mutter'', ''W'')');
    ClearBiologicalParents(Connection, 'persons', 10);
    AssertEquals(0, ScalarInt(Connection,
      'select Vater from persons where Nummer = 10'));
    AssertEquals(0, ScalarInt(Connection,
      'select Mutter from persons where Nummer = 10'));
    AssertEquals(20, ScalarInt(Connection,
      'select Nummer from persons where Nummer = 20'));
  finally
    Connection.Free;
  end;
end;

procedure TTestAHW52MenuModel.TestGrafikPruefung;
var
  Context: TAHW52MenuContext;
  Pruefung: TAHW52GrafikPruefung;
begin
  Context := Default(TAHW52MenuContext);
  Pruefung := TAHW52HauptfensterModel.PruefeGrafikKontext(Context,
    gaVorfahrenHorizontal);
  AssertFalse(Pruefung.Moeglich);
  AssertEquals('Keine Daten verfügbar.', Pruefung.Hinweis);

  Context.MandantOffen := True;
  Context.PersonAktiv := True;
  Context.PersonNummer := 6;
  Pruefung := TAHW52HauptfensterModel.PruefeGrafikKontext(Context,
    gaVorfahrenHorizontal);
  AssertFalse(Pruefung.Moeglich);
  AssertEquals('Keine Vorfahren gefunden.', Pruefung.Hinweis);
  Pruefung := TAHW52HauptfensterModel.PruefeGrafikKontext(Context,
    gaNachfahrenHorizontal);
  AssertFalse(Pruefung.Moeglich);
  AssertEquals('Keine Nachfahren gefunden.', Pruefung.Hinweis);
  Pruefung := TAHW52HauptfensterModel.PruefeGrafikKontext(Context,
    gaFaecher);
  AssertTrue('Fan chart only needs an active person.',
    Pruefung.Moeglich);

  Context.VaterNummer := 18;
  Context.MutterNummer := 17;
  Pruefung := TAHW52HauptfensterModel.PruefeGrafikKontext(Context,
    gaVorfahrenHorizontal);
  AssertTrue(Pruefung.Moeglich);
  AssertEquals('', Pruefung.Hinweis);
  Pruefung := TAHW52HauptfensterModel.PruefeGrafikKontext(Context,
    gaVorfahrenVertikal);
  AssertTrue(Pruefung.Moeglich);

  SetLength(Context.Relationen, 1);
  Context.Relationen[0] := Default(TAHW52MenuRelation);
  Context.Relationen[0].ZielNummer := 50;
  Context.Relationen[0].Art := fmKindBiologisch;
  Pruefung := TAHW52HauptfensterModel.PruefeGrafikKontext(Context,
    gaNachfahrenHorizontal);
  AssertTrue(Pruefung.Moeglich);
  Pruefung := TAHW52HauptfensterModel.PruefeGrafikKontext(Context,
    gaNachfahrenVertikal);
  AssertTrue(Pruefung.Moeglich);
end;

initialization
  RegisterTest(TTestAHW52MenuModel);

end.
