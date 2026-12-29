unit tst_AHW52_VirtuelleFelderTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TVirtuelleFelderTests = class(TTestCase)
  published
    procedure TestGeschuetzteZeilenNurAmKommentarAnfang;
    procedure TestKommentartextAendernErhaeltVirtuelleZeilen;
    procedure TestKommentarzeilenMitAusrufezeichenBleibenSichtbar;
    procedure TestUIDBleibtStabilUndWirdErgaenzt;
    procedure TestCHANWirdErsetztUndBewahrtAndereZeilen;
    procedure TestTitelBearbeitungBewahrtUnterfelder;
    procedure TestAngefuegteMetadatenBleibenGetrennt;
    procedure TestNeutralisierungBewahrtDatenUndZeilenenden;
    procedure TestCHANErkenntNurVorhandeneZeitwerte;
    procedure TestSichtbarerKommentarFiltertNurDenKopf;
    procedure TestAusgabePersonenfelderMitOptionen;
  end;

implementation

uses SysUtils, AHNVirtuelleFelder;

procedure TVirtuelleFelderTests.TestGeschuetzteZeilenNurAmKommentarAnfang;
var
  Virtuell, Sichtbar: string;
begin
  TrenneKommentar('!GEDCOM UID: abc'#13#10'!GEDCOM TITL: Sir'#13#10 +
    'Eigener Kommentar'#13#10'!Diese spaetere Zeile ist sichtbar',
    Virtuell, Sichtbar);
  AssertEquals('!GEDCOM UID: abc'#13#10'!GEDCOM TITL: Sir'#13#10, Virtuell);
  AssertEquals('Eigener Kommentar'#13#10'!Diese spaetere Zeile ist sichtbar',
    Sichtbar);
end;

procedure TVirtuelleFelderTests.TestKommentartextAendernErhaeltVirtuelleZeilen;
begin
  AssertEquals('!GEDCOM UID: abc'#13#10'!GEDCOM TITL: Sir'#13#10 +
    'Neuer Kommentar', KommentarMitText(
    '!GEDCOM UID: abc'#13#10'!GEDCOM TITL: Sir'#13#10'Alter Kommentar',
    'Neuer Kommentar'#13#10));
end;

procedure TVirtuelleFelderTests.TestKommentarzeilenMitAusrufezeichenBleibenSichtbar;
var
  S, Virtuell, Sichtbar: string;
begin
  S := KommentarMitText('!GEDCOM UID: abc'#13#10'Alt',
    '!Kommentar'#13#10'\!Literaler Backslash');
  TrenneKommentar(S, Virtuell, Sichtbar);
  AssertEquals('!GEDCOM UID: abc'#13#10, Virtuell);
  AssertEquals('!Kommentar'#13#10'\!Literaler Backslash', Sichtbar);
end;

procedure TVirtuelleFelderTests.TestUIDBleibtStabilUndWirdErgaenzt;
var
  A, B: string;
begin
  AssertEquals('abc', PersonenUID('!GEDCOM _UID: abc'#13#10'Kommentar'));
  AssertEquals('xyz', PersonenUID('!GEDCOM UID:'#13#10'!GEDCOM _UID: xyz'));
  AssertEquals('', PersonenUID('Kommentar'#13#10'!GEDCOM UID: fremd'));
  A := PersonenUIDErgaenzen('Kommentar');
  AssertTrue(HatPersonenUID(A));
  B := PersonenUIDErgaenzen(A);
  AssertEquals('Eine vorhandene UID darf nicht ersetzt werden', A, B);
end;

procedure TVirtuelleFelderTests.TestCHANWirdErsetztUndBewahrtAndereZeilen;
var
  S: string;
begin
  S := PersonenCHANSetzen('!GEDCOM UID: abc'#13#10 +
    '!GEDCOM CHAN:'#13#10'!  DATE: 01 JAN 1900'#13#10 +
    '!GEDCOM TITL: Sir'#13#10'Kommentar', EncodeDate(2020, 2, 3));
  AssertTrue(HatPersonenCHAN(S));
  AssertTrue(Pos('01 JAN 1900', S) = 0);
  AssertTrue(Pos('!GEDCOM UID: abc', S) > 0);
  AssertTrue(Pos('!GEDCOM TITL: Sir', S) > 0);
  AssertTrue(Pos('Kommentar', S) > 0);
end;

procedure TVirtuelleFelderTests.TestTitelBearbeitungBewahrtUnterfelder;
var
  S: string;
begin
  S := TitelImKommentarSetzen(
    '!GEDCOM UID: abc'#13#10'!GEDCOM TITL: Sir'#13#10 +
    '!  DATE: 1900'#13#10'!GEDCOM TITL: Baron'#13#10'Notiz',
    'Dr.\; med.; Lord');
  AssertEquals('Dr.\; med.; Lord', TitelFuerBearbeitung(S));
  AssertTrue(Pos('!Titel: Dr.; med.', S) > 0);
  AssertTrue(Pos('!  DATE: 1900', S) > 0);
  AssertTrue(Pos('!GEDCOM UID: abc', S) > 0);
  AssertTrue(Pos('Notiz', S) > 0);
end;

procedure TVirtuelleFelderTests.TestNeutralisierungBewahrtDatenUndZeilenenden;
var
  Alt, Neu: string;
begin
  Alt := '!GEDCOM _UID: abc'#10'!GEDCOM TITL: Dr.'#13#10 +
    '!  DATE: 1998'#10'!GEDCOM TITL: Baron'#13 +
    '!GEDCOM CHAN:'#10'!  DATE: 23 JUN 2012'#13#10 +
    '!    TIME: 19:30:10'#10'!  NOTE: Zusatz'#13#10 +
    '\!Sichtbar'#13#10'Ende'#13#10;
  Neu := '!UID: abc'#10'!Titel: Dr.'#13#10 +
    '!  DATE: 1998'#10'!Titel: Baron'#13 +
    '!Letzte Aenderung: 23 JUN 2012 19:30:10'#10 +
    '!  DATE: 23 JUN 2012'#13#10'!    TIME: 19:30:10'#10 +
    '!  NOTE: Zusatz'#13#10'\!Sichtbar'#13#10'Ende'#13#10;
  AssertEquals(Neu, NormalisiereVirtuelleFelder(Alt));
  AssertEquals(Neu, NormalisiereVirtuelleFelder(Neu));
  AssertEquals('abc', PersonenUID(Neu));
  AssertEquals('Dr.; Baron', TitelFuerBearbeitung(Neu));
  AssertEquals('Nur Text'#13#10, NormalisiereVirtuelleFelder('Nur Text'#13#10));
end;

procedure TVirtuelleFelderTests.TestCHANErkenntNurVorhandeneZeitwerte;
var
  S: string;
begin
  AssertTrue(not HatPersonenCHAN('!GEDCOM CHAN:'#13#10'!  DATE:'#13#10 +
    '!    TIME: '#13#10'Text'));
  AssertTrue(HatPersonenCHAN('!GEDCOM CHAN:'#13#10'!  DATE: 2000'));
  AssertTrue(HatPersonenCHAN('!GEDCOM CHAN:'#13#10'!  DATE:'#13#10 +
    '!    TIME: 08:04:03'));
  S := PersonenCHANSetzen('!UID: abc'#13#10 +
    '!Letzte Aenderung: alt'#13#10'!  DATE: alt'#13#10 +
    '!    TIME: alt'#13#10'!  NOTE: Zusatz'#13#10 +
    '!Titel: Sir'#13#10'!Letzte Aenderung: doppelt'#13#10 +
    '!  DATE: doppelt'#13#10'!UID: xyz'#13#10'\!Text'#13#10,
    EncodeDate(2020, 2, 3));
  AssertTrue(Pos('!Letzte Aenderung: 2020-02-03 00:00:00', S) > 0);
  AssertTrue(Pos('doppelt', S) = 0);
  AssertTrue(Pos('!  NOTE: Zusatz', S) > 0);
  AssertTrue(Pos('!Titel: Sir', S) > 0);
  AssertTrue(Pos('!UID: xyz', S) > 0);
  AssertEquals('!Text'#13#10, SichtbarerKommentar(S));
end;

procedure TVirtuelleFelderTests.TestSichtbarerKommentarFiltertNurDenKopf;
begin
  AssertEquals('', SichtbarerKommentar('!UID: abc'#13#10'!Titel: Dr.'));
  AssertEquals('!Sichtbar'#13#10'!auch sichtbar'#13#10,
    SichtbarerKommentar('!UID: abc'#13#10'\!Sichtbar'#13#10 +
      '!auch sichtbar'#13#10));
  AssertEquals('\!Text', SichtbarerKommentar('\\!Text'));
end;

procedure TVirtuelleFelderTests.TestAusgabePersonenfelderMitOptionen;
const
  Daten = '!GEDCOM TITL: Dr.'#13#10'!Titel: Lord'#13#10 +
    '!GEDCOM _UID: uid-123'#13#10'!GEDCOM CHAN:'#13#10 +
    '!  DATE: 23 JUN 2012'#13#10'!    TIME: 19:30:10'#13#10 +
    '!GEDCOM SOURCE: geheim'#13#10'\!Sichtbar';
begin
  AssertEquals('Titel: Dr.; Lord', PersonenfelderFuerAusgabe(Daten, False, False));
  AssertEquals('Titel: Dr.; Lord'#13#10'UID: uid-123',
    PersonenfelderFuerAusgabe(Daten, True, False));
  AssertEquals('Titel: Dr.; Lord'#13#10'Letzte Änderung: 23 JUN 2012 19:30:10',
    PersonenfelderFuerAusgabe(Daten, False, True));
  AssertEquals('UID: uid-123'#13#10'Letzte Änderung: 08:04:03',
    PersonenfelderFuerAusgabe('!UID: uid-123'#13#10 +
      '!Letzte Aenderung: 08:04:03', True, True));
  AssertEquals('', PersonenfelderFuerAusgabe('!Titel:'#13#10 +
    '!GEDCOM CHAN:'#13#10'!  DATE:'#13#10'!  NOTE: geheim', True, True));
end;

procedure TVirtuelleFelderTests.TestAngefuegteMetadatenBleibenGetrennt;
var
  S: string;
begin
  S := KommentarVirtuellErgaenzen('', 'GEDCOM TITL: Dr.');
  S := KommentarVirtuellErgaenzen(S, 'GEDCOM _UID: abc');
  S := KommentarVirtuellErgaenzen(S, 'GEDCOM TITL: Sir');
  AssertEquals('Dr.; Sir', TitelFuerBearbeitung(S));
  AssertTrue(HatPersonenUID(S));
  AssertEquals('!GEDCOM TITL: Dr.'#13#10'!GEDCOM _UID: abc'#13#10 +
    '!GEDCOM TITL: Sir', S);
end;

initialization
  RegisterTest(TVirtuelleFelderTests);
end.
