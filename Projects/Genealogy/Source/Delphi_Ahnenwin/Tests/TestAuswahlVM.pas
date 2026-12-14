unit TestAuswahlVM;

{ Reine Regeln der bewussten Inline-Auswahl; keine Form, BDE oder Events. }

interface

uses
  TestFramework, SysUtils, AHNAuswahlAktionen, AHNAuswahlVM;

type
  TAuswahlVMTests = class(TTestCase)
  published
    procedure TestLeereFelder;
    procedure TestNummer;
    procedure TestNummerExitSetztKennung;
    procedure TestNameExitIgnoriertNichtZahl;
    procedure TestNameNormalisierung;
    procedure TestUmlautImNamen;
    procedure TestNullIstKeineSuche;
  end;

implementation

procedure TAuswahlVMTests.TestLeereFelder;
var
  b: TAuswahlSuchbegriff;
begin
  b.Quelle := asqButton;
  b.NameOderNummer := '';
  b.Vorname := '';
  Check(TAuswahlViewModel.SuchauftragAus(b).Art = asaKein);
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
  Check(a.Art = asaNummer);
  CheckEquals(7, a.Nummer);
  Check(not a.SetzeNummer);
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
  Check(a.Art = asaNummer);
  CheckEquals(1, a.Nummer);
  Check(a.SetzeNummer);
end;

procedure TAuswahlVMTests.TestNameExitIgnoriertNichtZahl;
var
  b: TAuswahlSuchbegriff;
begin
  b.Quelle := asqNameExit;
  b.NameOderNummer := 'Müller';
  b.Vorname := '';
  Check(TAuswahlViewModel.SuchauftragAus(b).Art = asaKein);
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
  Check(a.Art = asaName);
  CheckEquals('M' + #$E4 + 'ller', a.Name);
  CheckEquals('Ute', a.Vorname);
end;

procedure TAuswahlVMTests.TestUmlautImNamen;
begin
  CheckEquals(#$C4 + 'bel', TAuswahlViewModel.Namensteil(#$E4 + 'bel'));
  CheckEquals(#$C4 + 'bel', TAuswahlViewModel.Namensteil(#$E4 + 'BEL'));
end;

procedure TAuswahlVMTests.TestNullIstKeineSuche;
var
  b: TAuswahlSuchbegriff;
begin
  b.Quelle := asqButton;
  b.NameOderNummer := '0';
  b.Vorname := '';
  Check(TAuswahlViewModel.SuchauftragAus(b).Art = asaKein);
end;

initialization
  RegisterTest(TAuswahlVMTests.Suite);
end.
