unit TestAuswahlVM;

{ Reine Regeln der bewussten Abweichung vom Auswahl-Dialog (2026-12-13).
  Kein Form, keine BDE, keine Produktivdaten: nur Suchauftrag, Felder und
  Abonnement/Abbestellung der neutralen Listen. }

interface

uses
  TestFramework, SysUtils, AHNAuswahlSignale, AHNAuswahlVM;

type
  TAuswahlVMTests = class(TTestCase)
  private
    FAuftragRufe: Integer;
    FAuftrag: TAuswahlSuchauftrag;
    FFelderRufe: Integer;
    FFName: AnsiString;
    FFVorname: AnsiString;
    FFokusRufe: Integer;
    FGridRufe: Integer;
    FEscapeRufe: Integer;
    procedure AuftragMelder(Sender: TObject; const AAuftrag: TAuswahlSuchauftrag);
    procedure FelderMelder(Sender: TObject; const AName, AVorname: AnsiString);
    procedure AktivMelder(Sender: TObject);
  protected
    procedure SetUp; override;
  published
    procedure TestLeereFelder;
    procedure TestNummer;
    procedure TestNummerExitSetztKennung;
    procedure TestNameExitIgnoriertNichtZahl;
    procedure TestNameNormalisierung;
    procedure TestUmlautImNamen;
    procedure TestNullIstKeineSuche;
    procedure TestAktivMeldetFelderFokusUndGrid;
    procedure TestSucheKette;
    procedure TestEscapeKette;
    procedure TestAbbestellung;
  end;

implementation

procedure TAuswahlVMTests.AuftragMelder(Sender: TObject;
  const AAuftrag: TAuswahlSuchauftrag);
begin
  Inc(FAuftragRufe);
  FAuftrag := AAuftrag;
end;

procedure TAuswahlVMTests.FelderMelder(Sender: TObject;
  const AName, AVorname: AnsiString);
begin
  Inc(FFelderRufe);
  FFName := AName;
  FFVorname := AVorname;
end;

procedure TAuswahlVMTests.AktivMelder(Sender: TObject);
begin
  Inc(FFokusRufe);
end;

procedure TAuswahlVMTests.SetUp;
begin
  inherited SetUp;
  FAuftragRufe := 0;
  FFelderRufe := 0;
  FFName := 'x';
  FFVorname := 'x';
  FFokusRufe := 0;
  FGridRufe := 0;
  FEscapeRufe := 0;
end;

procedure TAuswahlVMTests.TestLeereFelder;
var
  b: TAuswahlSuchbegriff;
begin
  b.Quelle := asqButton;
  b.NameOderNummer := '';
  b.Vorname := '';
  Check(TAuswahlViewModel.SuchauftragAus(b).Art = asaKein,
    'Leere Felder loesen keine Suche aus');
end;

procedure TAuswahlVMTests.TestNummer;
var
  b: TAuswahlSuchbegriff;
  a: TAuswahlSuchauftrag;
begin
  b.Quelle := asqButton;
  b.NameOderNummer := '007';
  b.Vorname := '';
  a := TAuswahlViewModel.SuchauftragAus(b);
  Check(a.Art = asaNummer, 'Zahl fuehrt zum FindKey-Pfad');
  CheckEquals(7, a.Nummer, 'Fuehrende Nullen werden ignoriert');
  Check(not a.SetzeNummer, 'Nur der erste EditExit schreibt gIntWert14');
end;

procedure TAuswahlVMTests.TestNummerExitSetztKennung;
var
  b: TAuswahlSuchbegriff;
  a: TAuswahlSuchauftrag;
begin
  b.Quelle := asqNameExit;
  b.NameOderNummer := '1';
  b.Vorname := '';
  a := TAuswahlViewModel.SuchauftragAus(b);
  Check(a.Art = asaNummer, 'Numerischer Exit sucht ebenfalls');
  CheckEquals(1, a.Nummer, 'Nummer steht im Auftrag');
  Check(a.SetzeNummer, 'edtNameOderNummerExit setzt gIntWert14');
end;

procedure TAuswahlVMTests.TestNameExitIgnoriertNichtZahl;
var
  b: TAuswahlSuchbegriff;
begin
  b.Quelle := asqNameExit;
  b.NameOderNummer := 'Müller';
  b.Vorname := '';
  Check(TAuswahlViewModel.SuchauftragAus(b).Art = asaKein,
    'Nicht-Zahl im ersten EditExit hat im Original keine Wirkung');
end;

procedure TAuswahlVMTests.TestNameNormalisierung;
var
  b: TAuswahlSuchbegriff;
  a: TAuswahlSuchauftrag;
begin
  b.Quelle := asqButton;
  b.NameOderNummer := 'm' + #$E4 + 'ller';
  b.Vorname := 'ute';
  a := TAuswahlViewModel.SuchauftragAus(b);
  Check(a.Art = asaName, 'Name fuehrt zum FindNearest-Pfad');
  CheckEquals('M' + #$E4 + 'ller', a.Name,
    'Erster Buchstabe gross; LowerCase laesst den Umlaut stehen (wie Original)');
  CheckEquals('Ute', a.Vorname, 'Auch der Vorname wird normalisiert');
end;

procedure TAuswahlVMTests.TestUmlautImNamen;
begin
  CheckEquals(#$C4 + 'bel', TAuswahlViewModel.Namensteil(#$E4 + 'bel'),
    'ae/oe/ue werden wie im Original grossgeschrieben');
  CheckEquals(#$C4 + 'bel', TAuswahlViewModel.Namensteil(#$E4 + 'BEL'),
    'Namensteil entspricht TForm1.ucase + LowerCase');
end;

procedure TAuswahlVMTests.TestNullIstKeineSuche;
var
  b: TAuswahlSuchbegriff;
begin
  b.Quelle := asqButton;
  b.NameOderNummer := '0';
  b.Vorname := '';
  Check(TAuswahlViewModel.SuchauftragAus(b).Art = asaKein,
    'StrToInt erfolgreich, n=0: Original verlaesst ohne Suche');
end;

procedure TAuswahlVMTests.TestAktivMeldetFelderFokusUndGrid;
var
  vm: TAuswahlViewModel;
begin
  vm := TAuswahlViewModel.Create(0);
  try
    vm.AktionFelder.Abonnieren(FelderMelder);
    vm.AktionFokus.Abonnieren(AktivMelder);
    vm.AktionGrid.Abonnieren(AktivMelder);
    vm.AktivEingetroffen(nil);
    CheckEquals(1, FFelderRufe, 'Genau eine Felder-Aktion');
    CheckEquals('', FFName, 'Name wird geleert');
    CheckEquals('', FFVorname, 'Vorname wird geleert');
    CheckEquals(2, FFokusRufe, 'Fokus und Grid-Refresh gemeldet');
  finally
    vm.Free;
  end;
end;

procedure TAuswahlVMTests.TestSucheKette;
var
  vm: TAuswahlViewModel;
  liste: TAuswahlSuchListe;
  b: TAuswahlSuchbegriff;
  such: TAuswahlSuchEreignis;
begin
  vm := TAuswahlViewModel.Create(0);
  liste := TAuswahlSuchListe.Create;
  try
    vm.AbonniereSuche(liste);
    vm.AktionSuchauftraege.Abonnieren(AuftragMelder);
    b.Quelle := asqButton;
    b.NameOderNummer := '12';
    b.Vorname := '';
    liste.Melden(nil, b);
    CheckEquals(1, FAuftragRufe, 'Der Suchauftrag erreicht die Aktionsliste');
    Check(FAuftrag.Art = asaNummer, 'Auftrag ist numerisch');
    CheckEquals(12, FAuftrag.Nummer, 'Nummer ist unveraendert');
    such := vm.SucheEingetroffen;
    Check(liste.Enthaelt(such), 'Das VM abonniert die Frame-Liste');
  finally
    { Das VM bestellt sich in Destroy von der Liste ab - also zuerst frei geben. }
    vm.Free;
    liste.Free;
  end;
end;

procedure TAuswahlVMTests.TestEscapeKette;
var
  vm: TAuswahlViewModel;
  liste: TAuswahlAktivListe;
  h, escape: TAuswahlAktivEreignis;
begin
  vm := TAuswahlViewModel.Create(0);
  liste := TAuswahlAktivListe.Create;
  try
    vm.AbonniereEscape(liste);
    vm.AktionEscape.Abonnieren(AktivMelder);
    h := AktivMelder;
    liste.Melden(nil);
    CheckEquals(1, FFokusRufe, 'Escape erreicht die Host-Aktionsliste');
    escape := vm.EscapeEingetroffen;
    Check(liste.Enthaelt(escape), 'VM steht in der Escape-Liste');
    Check(vm.AktionEscape.Enthaelt(h), 'Handler steht in der VM-Aktion');
  finally
    vm.Free;
    liste.Free;
  end;
end;

procedure TAuswahlVMTests.TestAbbestellung;
var
  vm: TAuswahlViewModel;
  liste: TAuswahlSuchListe;
  b: TAuswahlSuchbegriff;
begin
  vm := TAuswahlViewModel.Create(0);
  liste := TAuswahlSuchListe.Create;
  try
    vm.AbonniereSuche(liste);
    vm.AktionSuchauftraege.Abonnieren(AuftragMelder);
    b.Quelle := asqButton;
    b.NameOderNummer := '3';
    b.Vorname := '';
    liste.Melden(nil, b);
    CheckEquals(1, FAuftragRufe, 'Ein Auftrag vor der Abbestellung');
    vm.AktionSuchauftraege.Abbestellen(AuftragMelder);
    liste.Melden(nil, b);
    CheckEquals(1, FAuftragRufe, 'Abbestellter Host wird nicht mehr gerufen');
    CheckEquals(0, vm.AktionSuchauftraege.Anzahl, 'Liste ist leer');
  finally
    vm.Free;
    liste.Free;
  end;
end;

initialization
  RegisterTest(TAuswahlVMTests.Suite);
end.
