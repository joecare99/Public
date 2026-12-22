unit TestOrtVorschlaege;

interface

uses
  Classes, SysUtils, DB, DBClient, TestFramework, AHNOrtVorschlaege,
  AHNOrtScan, AHNWinModel, AHNOrtskorrektur;

type
  TOrtVorschlaegeTests = class(TTestCase)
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
  end;

implementation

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

procedure TOrtVorschlaegeTests.TestTaufortkorrekturLiestBedingtAktuelleWerte;
var
  Probe: TTaufortProbe;
  Ort: string;
begin
  Probe := TTaufortProbe.Create;
  try
    Probe.Wert := ' Arzbach ';
    Check(TaufortKorrigieren(Probe.Lesen, Ort));
    CheckEquals('T' + #$F6 + 'lz', Ort);
    CheckEquals(1, Probe.Anzahl);
    Probe.Anzahl := 0;
    Probe.Wert := 'Anders';
    Probe.NachErstemLesen := ' Wackersberg ';
    Check(TaufortKorrigieren(Probe.Lesen, Ort));
    CheckEquals(2, Probe.Anzahl);
    CheckEquals('T' + #$F6 + 'lz', Ort);
    Probe.Anzahl := 0;
    Probe.Wert := 'arzbach';
    Probe.NachErstemLesen := '';
    Check(not TaufortKorrigieren(Probe.Lesen, Ort));
    CheckEquals(2, Probe.Anzahl);
  finally
    Probe.Free;
  end;
end;

procedure TOrtVorschlaegeTests.TestEingabemodellBeruecksichtigtKontext;
var
  Modell: TOrtEingabeModel;
  Quelle, Andere: TObject;
begin
  Modell := TOrtEingabeModel.Create;
  Quelle := TObject.Create;
  Andere := TObject.Create;
  try
    Modell.Merken(Quelle, 'Bonn', 1, 2);
    Check(Modell.GleicheEingabe(Quelle, 1, 2));
    Check(not Modell.GleicheEingabe(Quelle, 1, 3));
    Check(not Modell.Abschliessen(Quelle, 'Berlin', 1, 2, True));
    Check(Modell.Abschliessen(Quelle, 'Berlin', 1, 2, True),
      'Abschluss verwirft den alten Eingabezustand');
    Modell.Merken(Quelle, 'Bonn', 1, 2);
    Check(Modell.Abschliessen(Quelle, 'Bonn', 1, 2, True));
    Modell.Merken(Quelle, 'Bonn', 1, 2);
    Check(Modell.Abschliessen(Andere, 'Berlin', 1, 2, True));
    Modell.Merken(Quelle, 'Bonn', 1, 2);
    Check(Modell.Abschliessen(Quelle, 'Berlin', 3, 2, False));
    Modell.Merken(Quelle, 'Bonn', 1, 2);
    Check(Modell.Abschliessen(Quelle, 'Berlin', 1, 3, True));
    Modell.Merken(Quelle, 'Bonn', 1, 2);
    Check(not Modell.Abschliessen(Quelle, 'Berlin', 1, 3, False),
      'Personenorte beachten keinen Partnerwechsel');
  finally
    Andere.Free;
    Quelle.Free;
    Modell.Free;
  end;
end;

procedure TOrtVorschlaegeTests.TestEingabemodellVergisstQuellen;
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
    Check(Modell.GleicheEingabe(Quelle, 1, 2));
    Modell.Vergessen(Quelle);
    Check(not Modell.GleicheEingabe(Quelle, 1, 2));
  finally
    Andere.Free;
    Quelle.Free;
    Modell.Free;
  end;
end;

procedure TOrtVorschlaegeTests.SetUp;
begin
  FIndex := TOrtVorschlaege.Create;
  FErgebnis := TStringList.Create;
  FVerwendet := TStringList.Create;
end;

procedure TOrtVorschlaegeTests.TearDown;
begin
  FVerwendet.Free;
  FErgebnis.Free;
  FIndex.Free;
end;

procedure TOrtVorschlaegeTests.TestHaeufigkeitUndVerwendeteOrte;
begin
  FIndex.Erfasse('Bonn');
  FIndex.Erfasse('Berlin');
  FIndex.Erfasse('Bonn');
  FIndex.Erfasse(' ');
  FVerwendet.Add('Bonn');
  FVerwendet.Add('Rostock');
  FIndex.Snapshot('', FVerwendet, FErgebnis, 1);
  CheckEquals(2, FErgebnis.Count);
  CheckEquals('Bonn', FErgebnis[0]);
  CheckEquals('Rostock', FErgebnis[1]);
end;

procedure TOrtVorschlaegeTests.TestSucheNormalisiertOhneOriginalwerteZuAendern;
begin
  FIndex.Erfasse('K' + #$F6 + 'ln');
  FIndex.Erfasse('Gro' + #$DF + 'en' + #$FC + 'der');
  FIndex.Erfasse('Berlin');
  FVerwendet.Add('Berlin');
  FIndex.Snapshot('KOEL', FVerwendet, FErgebnis, 20);
  CheckEquals(1, FErgebnis.Count);
  CheckEquals('K' + #$F6 + 'ln', FErgebnis[0]);
  FIndex.Snapshot('SSENUE', FVerwendet, FErgebnis, 20);
  CheckEquals(1, FErgebnis.Count);
  CheckEquals('Gro' + #$DF + 'en' + #$FC + 'der', FErgebnis[0]);
end;

procedure TOrtVorschlaegeTests.TestSnapshotBleibtUnabhaengig;
begin
  FIndex.Erfasse('Bonn');
  FIndex.Snapshot('', nil, FErgebnis, 1);
  FIndex.Erfasse('Berlin');
  FIndex.Erfasse('Berlin');
  CheckEquals('Bonn', FErgebnis[0]);
  FIndex.Snapshot('', nil, FErgebnis, 1);
  CheckEquals('Berlin', FErgebnis[0]);
  FIndex.Leeren;
  CheckEquals('Berlin', FErgebnis[0]);
end;

procedure TOrtVorschlaegeTests.TestScanInTeilSchritten;
var
  Personen, Ehen, Quellen, Orte: TClientDataSet;
  Scan: TOrtScan;
begin
  Personen := TClientDataSet.Create(nil);
  Ehen := TClientDataSet.Create(nil);
  Quellen := TClientDataSet.Create(nil);
  Orte := TClientDataSet.Create(nil);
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
    CheckEquals(0, Integer(Scan.Schritt(0, 1000)));
    CheckEquals(1, Integer(Scan.Schritt(1, 1000)));
    FIndex.Snapshot('', nil, FErgebnis, 20);
    CheckEquals(1, FErgebnis.Count);
    CheckEquals('Bonn', FErgebnis[0]);
    while not Scan.Fertig do
      Scan.Schritt(1, 1000);
    FIndex.Snapshot('', nil, FErgebnis, 20);
    CheckEquals(3, FErgebnis.Count);
    CheckEquals('Berlin', FErgebnis[0]);
    CheckEquals('Bonn', FErgebnis[1]);
    CheckEquals('Aachen', FErgebnis[2]);
  finally
    Scan.Free;
    Orte.Free;
    Quellen.Free;
    Ehen.Free;
    Personen.Free;
  end;
end;

initialization
  RegisterTest(TOrtVorschlaegeTests.Suite);

end.
