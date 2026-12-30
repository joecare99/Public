unit TestOrtVorschlaege;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, AHNOrtVorschlaege, fpcunit, testregistry;

type
  TTestOrtVorschlaege = class(TTestCase)
  private
    FIndex: TOrtVorschlaege;
    FErgebnis: TStringList;
    FVerwendet: TStringList;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestHaeufigkeitUndVerwendeteOrte;
    procedure TestSucheNormalisiertOhneOriginalwerteZuAendern;
    procedure TestSnapshotBleibtUnabhaengig;
    procedure TestScanInTeilSchritten;
    procedure TestEingabemodellBeruecksichtigtKontext;
    procedure TestEingabemodellVergisstQuellen;
    procedure TestTaufortkorrekturLiestBedingtAktuelleWerte;
    procedure TestOrtEingabeKonstruktor;
  end;

implementation

uses SysUtils, DB, AHNOrtScan, AHNWinModel, AHNOrtskorrektur, AHNOrtEingabe,
  AHW52BufDataset;

type
  TTaufortProbe = class
    Wert: string;
    Anzahl: Integer;
    NachErstemLesen: string;
    function Lesen: string;
  end;

function TTaufortProbe.Lesen: string;
begin
  Result := Wert;
  Inc(Anzahl);
  if (Anzahl = 1) and (NachErstemLesen <> '') then
    Wert := NachErstemLesen;
end;

procedure TTestOrtVorschlaege.TestOrtEingabeKonstruktor;
var
  Eingabe: TOrtEingabe;
begin
  Eingabe := TOrtEingabe.Create(nil, nil, nil, nil);
  try
    AssertNotNull(Eingabe);
  finally
    Eingabe.Free;
  end;
end;

procedure TTestOrtVorschlaege.TestTaufortkorrekturLiestBedingtAktuelleWerte;
var
  Probe: TTaufortProbe;
  Ort: string;
begin
  Probe := TTaufortProbe.Create;
  try
    Probe.Wert := ' Arzbach ';
    AssertTrue(TaufortKorrigieren(@Probe.Lesen, Ort));
    AssertEquals(string('Tölz'), Ort);
    AssertEquals(1, Probe.Anzahl);
    Probe.Anzahl := 0;
    Probe.Wert := 'Anders';
    Probe.NachErstemLesen := ' Wackersberg ';
    AssertTrue(TaufortKorrigieren(@Probe.Lesen, Ort));
    AssertEquals(2, Probe.Anzahl);
    AssertEquals(string('Tölz'), Ort);
    Probe.Anzahl := 0;
    Probe.Wert := 'arzbach';
    Probe.NachErstemLesen := '';
    AssertFalse(TaufortKorrigieren(@Probe.Lesen, Ort));
    AssertEquals(2, Probe.Anzahl);
  finally
    Probe.Free;
  end;
end;

procedure TTestOrtVorschlaege.TestEingabemodellBeruecksichtigtKontext;
var
  Modell: TOrtEingabeModel;
  Quelle, Andere: TObject;
begin
  Modell := TOrtEingabeModel.Create;
  Quelle := TObject.Create;
  Andere := TObject.Create;
  try
    Modell.Merken(Quelle, 'Bonn', 1, 2);
    AssertTrue(Modell.GleicheEingabe(Quelle, 1, 2));
    AssertFalse(Modell.GleicheEingabe(Quelle, 1, 3));
    AssertFalse(Modell.Abschliessen(Quelle, 'Berlin', 1, 2, True));
    AssertTrue(Modell.Abschliessen(Quelle, 'Berlin', 1, 2, True));
    Modell.Merken(Quelle, 'Bonn', 1, 2);
    AssertTrue(Modell.Abschliessen(Quelle, 'Bonn', 1, 2, True));
    Modell.Merken(Quelle, 'Bonn', 1, 2);
    AssertTrue(Modell.Abschliessen(Andere, 'Berlin', 1, 2, True));
    Modell.Merken(Quelle, 'Bonn', 1, 2);
    AssertTrue(Modell.Abschliessen(Quelle, 'Berlin', 3, 2, False));
    Modell.Merken(Quelle, 'Bonn', 1, 2);
    AssertTrue(Modell.Abschliessen(Quelle, 'Berlin', 1, 3, True));
    Modell.Merken(Quelle, 'Bonn', 1, 2);
    AssertFalse(Modell.Abschliessen(Quelle, 'Berlin', 1, 3, False));
  finally
    Andere.Free;
    Quelle.Free;
    Modell.Free;
  end;
end;

procedure TTestOrtVorschlaege.TestEingabemodellVergisstQuellen;
var
  Modell: TOrtEingabeModel;
  Quelle, Andere: TObject;
begin
  Modell := TOrtEingabeModel.Create;
  Quelle := TObject.Create;
  Andere := TObject.Create;
  try
    Modell.Merken(Quelle, 'Bonn', 1, 2);
    Modell.Vergessen(Andere);
    AssertTrue(Modell.GleicheEingabe(Quelle, 1, 2));
    Modell.Vergessen(Quelle);
    AssertFalse(Modell.GleicheEingabe(Quelle, 1, 2));
  finally
    Andere.Free;
    Quelle.Free;
    Modell.Free;
  end;
end;

procedure TTestOrtVorschlaege.SetUp;
begin
  FIndex := TOrtVorschlaege.Create;
  FErgebnis := TStringList.Create;
  FVerwendet := TStringList.Create;
end;

procedure TTestOrtVorschlaege.TearDown;
begin
  FVerwendet.Free;
  FErgebnis.Free;
  FIndex.Free;
end;

procedure TTestOrtVorschlaege.TestHaeufigkeitUndVerwendeteOrte;
begin
  FIndex.Erfasse('Bonn');
  FIndex.Erfasse('Berlin');
  FIndex.Erfasse('Bonn');
  FIndex.Erfasse(' ');
  FVerwendet.Add('Bonn');
  FVerwendet.Add('Rostock');
  FIndex.Snapshot('', FVerwendet, FErgebnis, 1);
  AssertEquals(2, FErgebnis.Count);
  AssertEquals('Bonn', FErgebnis[0]);
  AssertEquals('Rostock', FErgebnis[1]);
end;

procedure TTestOrtVorschlaege.TestSucheNormalisiertOhneOriginalwerteZuAendern;
begin
  FIndex.Erfasse(string('Köln'));
  FIndex.Erfasse(string('Großenüder'));
  FIndex.Erfasse('Berlin');
  FVerwendet.Add('Berlin');
  FIndex.Snapshot('KOEL', FVerwendet, FErgebnis, 20);
  AssertEquals(1, FErgebnis.Count);
  AssertEquals(string('Köln'), FErgebnis[0]);
  FIndex.Snapshot('SSENUE', FVerwendet, FErgebnis, 20);
  AssertEquals(1, FErgebnis.Count);
  AssertEquals(string('Großenüder'), FErgebnis[0]);
end;

procedure TTestOrtVorschlaege.TestSnapshotBleibtUnabhaengig;
begin
  FIndex.Erfasse('Bonn');
  FIndex.Snapshot('', nil, FErgebnis, 1);
  FIndex.Erfasse('Berlin');
  FIndex.Erfasse('Berlin');
  AssertEquals('Bonn', FErgebnis[0]);
  FIndex.Snapshot('', nil, FErgebnis, 1);
  AssertEquals('Berlin', FErgebnis[0]);
  FIndex.Leeren;
  AssertEquals('Berlin', FErgebnis[0]);
end;

procedure TTestOrtVorschlaege.TestScanInTeilSchritten;
var
  Personen, Ehen, Quellen, Orte: TAHW52BufDataset;
  Scan: TOrtScan;
begin
  Personen := TAHW52BufDataset.Create(nil);
  Ehen := TAHW52BufDataset.Create(nil);
  Quellen := TAHW52BufDataset.Create(nil);
  Orte := TAHW52BufDataset.Create(nil);
  Scan := nil;
  try
    Personen.FieldDefs.Add('Gebort', ftString, 40);
    Personen.FieldDefs.Add('Taufort', ftString, 40);
    Personen.FieldDefs.Add('Stort', ftString, 40);
    Personen.FieldDefs.Add('Begort', ftString, 40);
    Personen.FieldDefs.Add('Ort', ftString, 40);
    Personen.CreateDataSet;
    Personen.Append;
    Personen.FieldByName('Gebort').AsString := 'Bonn';
    Personen.Post;
    Ehen.FieldDefs.Add('Hort', ftString, 40);
    Ehen.FieldDefs.Add('Saort', ftString, 40);
    Ehen.FieldDefs.Add('Schort', ftString, 40);
    Ehen.CreateDataSet;
    Ehen.Append;
    Ehen.FieldByName('Hort').AsString := 'Berlin';
    Ehen.Post;
    Quellen.FieldDefs.Add('Standort', ftString, 40);
    Quellen.CreateDataSet;
    Quellen.Append;
    Quellen.FieldByName('Standort').AsString := 'Berlin';
    Quellen.Post;
    Orte.FieldDefs.Add('Ort', ftString, 40);
    Orte.CreateDataSet;
    Orte.Append;
    Orte.FieldByName('Ort').AsString := 'Aachen';
    Orte.Post;

    Scan := TOrtScan.Create(FIndex, Personen, Ehen, Quellen, Orte);
    AssertEquals(0, Integer(Scan.Schritt(0, 1000)));
    AssertEquals(1, Integer(Scan.Schritt(1, 1000)));
    FIndex.Snapshot('', nil, FErgebnis, 20);
    AssertEquals(1, FErgebnis.Count);
    AssertEquals('Bonn', FErgebnis[0]);
    while not Scan.Fertig do
      Scan.Schritt(1, 1000);
    FIndex.Snapshot('', nil, FErgebnis, 20);
    AssertEquals(3, FErgebnis.Count);
    AssertEquals('Berlin', FErgebnis[0]);
    AssertEquals('Bonn', FErgebnis[1]);
    AssertEquals('Aachen', FErgebnis[2]);
  finally
    Scan.Free;
    Orte.Free;
    Quellen.Free;
    Ehen.Free;
    Personen.Free;
  end;
end;

initialization
  RegisterTest(TTestOrtVorschlaege);
end.
