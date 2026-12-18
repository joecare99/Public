unit TestHelpers;

interface

uses
  TestFramework, SysUtils, DateUtils, AHNHelpers, AHNGlobals;

type
  THelperTests = class(TTestCase)
  published
    procedure TestZahl6Klein;
    procedure TestZahl6Null;
    procedure TestZahl6Lang;
    procedure TestGedcomDatumMonat;
    procedure TestGedcomDatumLeererMonat;
    procedure TestGedcomDatumUnbekannterMonat;
    procedure TestGedcomDatumPraefixLeererMonat;
    procedure TestGedcomDatumGeschaetztUndErrechnet;
    procedure TestGregorianKalenderPosition;
    procedure TestGregorianKalenderSchaltjahr;
    procedure TestJahrFilterText;
    procedure TestDatumUnit1Leer;
    procedure TestDatumUnit1HK;
    procedure TestDatumUnit1Normal;
    procedure TestDatumUnit19Leer;
    procedure TestDatumUnit19HK;
    procedure TestUmlautObercase;
    procedure TestAltersTextCa;
    procedure TestAltersTextGenau;
  end;

implementation

procedure THelperTests.TestZahl6Klein;
begin
  CheckEquals('000042', AHNHelpers.Zahl6(42));
end;

procedure THelperTests.TestZahl6Null;
begin
  CheckEquals('000000', AHNHelpers.Zahl6(0));
end;

procedure THelperTests.TestZahl6Lang;
begin
  { Sieben Ziffern werden links abgeschnitten. }
  CheckEquals('234567', AHNHelpers.Zahl6(1234567));
end;

procedure THelperTests.TestGedcomDatumMonat;
begin
  CheckEquals('21 JAN 1971', AHNHelpers.GedcomDatum('21', '1', '1971'));
  CheckEquals('ABT MAR 1971', AHNHelpers.GedcomDatum('um 21', '3', '1971'));
end;

procedure THelperTests.TestGedcomDatumLeererMonat;
begin
  CheckEquals('21.  .1971', AHNHelpers.GedcomDatum('21', '', '1971'));
  CheckEquals('1971', AHNHelpers.GedcomDatum('', '', '1971'));
end;

procedure THelperTests.TestGedcomDatumUnbekannterMonat;
begin
  CheckEquals('21.13.1971', AHNHelpers.GedcomDatum('21', '13', '1971'));
end;

procedure THelperTests.TestGedcomDatumPraefixLeererMonat;
begin
  CheckEquals('ABT 1971', AHNHelpers.GedcomDatum('ca 21', '', '1971'));
end;

procedure THelperTests.TestGedcomDatumGeschaetztUndErrechnet;
begin
  CheckEquals('EST 1971', AHNHelpers.GedcomDatum('gs', '', '1971'));
  CheckEquals('EST MAR 1971', AHNHelpers.GedcomDatum('gs', '03', '1971'));
  CheckEquals('CAL 1971', AHNHelpers.GedcomDatum('er', '', '1971'));
  CheckEquals('ABT 1971', AHNHelpers.GedcomDatum('um', '', '1971'));
end;

procedure THelperTests.TestGregorianKalenderPosition;
var
  Spalte, Zeile: Integer;
begin
  GregorianKalenderPosition(2026, 1, 1, Spalte, Zeile);
  CheckEquals(3, Spalte);
  CheckEquals(4, Zeile);
  GregorianKalenderPosition(2026, 1, 4, Spalte, Zeile);
  CheckEquals(4, Spalte);
  CheckEquals(0, Zeile);
  GregorianKalenderPosition(2026, 1, 31, Spalte, Zeile);
  CheckEquals(7, Spalte);
  CheckEquals(6, Zeile);
  GregorianKalenderPosition(2026, 4, 30, Spalte, Zeile);
  CheckEquals(26, Spalte);
  CheckEquals(4, Zeile);
end;

procedure THelperTests.TestGregorianKalenderSchaltjahr;
var
  Spalte, Zeile: Integer;
begin
  GregorianKalenderPosition(2024, 2, 29, Spalte, Zeile);
  CheckEquals(13, Spalte);
  CheckEquals(4, Zeile);
end;

procedure THelperTests.TestJahrFilterText;
begin
  CheckEquals('gebjahr<=1950 and taufjahr<=1950', jahrFilterText(1950));
end;

procedure THelperTests.TestDatumUnit1Leer;
begin
  CheckEquals('', AHNHelpers.DatumNormalisiertUnit1('..'));
end;

procedure THelperTests.TestDatumUnit1HK;
var
  s: AnsiString;
begin
  s := 'HK 12.1990';
  CheckEquals('HK 12.1990', AHNHelpers.DatumNormalisiertUnit1(s));
end;

procedure THelperTests.TestDatumUnit1Normal;
begin
  CheckEquals('01.02.1990', AHNHelpers.DatumNormalisiertUnit1('01.02.1990'));
end;

procedure THelperTests.TestDatumUnit19Leer;
begin
  CheckEquals('', AHNHelpers.DatumNormalisiertUnit19('..'));
end;

procedure THelperTests.TestDatumUnit19HK;
var
  s: AnsiString;
begin
  s := 'HK 12.1990';
  CheckEquals('HK 12.1990', AHNHelpers.DatumNormalisiertUnit19(s));
end;

procedure THelperTests.TestUmlautObercase;
begin
  CheckEquals('M' + #$C4 + 'LLER', AHNHelpers.UmlautObercase('m' + #$E4 + 'ller'));
end;

procedure THelperTests.TestAltersTextCa;
begin
  { Wie im Hauptdialog: Sterbemonat fehlt -> nur Jahr, mit "ca.". }
  CheckEquals('ca. 98 J', AHNHelpers.AltersText(
    '21', '01', '1971', '2069', '', '03', '', '', ''));
end;

procedure THelperTests.TestAltersTextGenau;
begin
  CheckEquals('13 T1 M 98 J ', AHNHelpers.AltersText(
    '21', '01', '1971', '2069', '03', '03', '', '', ''));
end;

initialization
  RegisterTest(THelperTests.Suite);
end.
