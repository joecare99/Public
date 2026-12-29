unit TestAnzeige;

{ Portierter Ausschnitt der Referenz-Tests/TestAnzeige.pas fuer die
  Zeilenaufbereitung der Personenanzeige. }

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  fpcunit, testregistry;

type
  TAnzeigeViewModelTests = class(TTestCase)
  published
    procedure TestVerbindungenText;
    procedure TestVerbindungsKennung;
    procedure TestGeburtsMarker;
    procedure TestTodesMarker;
    procedure TestVerbindungszeilen;
    procedure TestKinderzeile;
    procedure TestKinderzeilenMitAdoptionUndVerbindung;
  end;

implementation

uses
  SysUtils, AHNDatenmodul, AHNAnzeigeVM;

procedure TAnzeigeViewModelTests.TestVerbindungenText;
begin
  AssertEquals('Keine Verbindung',
    TAnzeigeViewModel.VerbindungenText(0));
  AssertEquals('1 Verbindung', TAnzeigeViewModel.VerbindungenText(1));
  AssertEquals('3 Verbindungen', TAnzeigeViewModel.VerbindungenText(3));
end;

procedure TAnzeigeViewModelTests.TestVerbindungsKennung;
begin
  AssertEquals('o-o',
    TAnzeigeViewModel.VerbindungsKennung('lebzeitl. Gemeinschaft'));
  AssertEquals('oo', TAnzeigeViewModel.VerbindungsKennung('Ehes. 1890'));
end;

procedure TAnzeigeViewModelTests.TestGeburtsMarker;
begin
  AssertEquals('* 1884', TAnzeigeViewModel.GeburtsMarker('1884', ''));
  AssertEquals('~ 1879', TAnzeigeViewModel.GeburtsMarker('', '1879'));
  AssertEquals('', TAnzeigeViewModel.GeburtsMarker('', ''));
end;

procedure TAnzeigeViewModelTests.TestTodesMarker;
begin
  AssertEquals('1963+ ',
    TAnzeigeViewModel.TodesMarker('02', '02', '1963', '', '', ''));
  AssertEquals('# 1963',
    TAnzeigeViewModel.TodesMarker('', '', '', '02', '02', '1963'));
  AssertEquals('', TAnzeigeViewModel.TodesMarker('', '', '', '', '', ''));
end;

procedure TAnzeigeViewModelTests.TestVerbindungszeilen;
var
  Daten: TConfiguredPartnerships;
  Zeilen: TAnzeigeVerbindungszeilen;
begin
  Daten := nil;
  SetLength(Daten, 3);
  Daten[0].PartnerNumber := 42;
  Daten[0].PartnerStatus := cprFound;
  Daten[0].Surname := 'Muster';
  Daten[0].GivenNames := 'Anna';
  Daten[0].PartnerBirthYear := '';
  Daten[0].PartnerBaptismYear := '1900';
  Daten[0].PartnerDeathYear := '1980';
  Daten[0].PartnerHasDeathEvent := True;
  Daten[0].Kind := 'Ehes';
  Daten[0].CivilYear := '1940';
  Daten[0].Year := '1920';
  Daten[1].PartnerNumber := 0;
  Daten[1].Surname := 'Nicht anzeigen';
  Daten[1].Year := '1910';
  Daten[2].PartnerNumber := 17;
  Daten[2].PartnerStatus := cprFound;
  Daten[2].PartnerBirthYear := '1905';
  Daten[2].PartnerBurialYear := '1990';
  Daten[2].PartnerHasBurialEvent := True;
  Zeilen := TAnzeigeViewModel.Verbindungszeilen(Daten);
  AssertEquals(3, Length(Zeilen));
  AssertEquals('    42', Zeilen[0].Spalte[1]);
  AssertEquals('Muster Anna', Zeilen[0].Spalte[2]);
  AssertEquals('~ 1900', Zeilen[0].Spalte[3]);
  AssertEquals('1980+ ', Zeilen[0].Spalte[4]);
  AssertEquals('ooS1940K1920', Zeilen[0].Spalte[5]);
  AssertEquals('', Zeilen[1].Spalte[2]);
  AssertEquals('o-o 1910', Zeilen[1].Spalte[5]);
  AssertEquals('* 1905', Zeilen[2].Spalte[3]);
  AssertEquals('# 1990', Zeilen[2].Spalte[4]);
end;

procedure TAnzeigeViewModelTests.TestKinderzeile;
var
  Kind: TConfiguredChild;
  Zeile: TAnzeigeKinderzeile;
begin
  Kind.Number := 12;
  Kind.Surname := 'Muster';
  Kind.GivenNames := 'Anna';
  Kind.BirthYear := '1900';
  Kind.BaptismYear := '1901';
  Kind.DeathYear := '1980';
  Kind.BurialYear := '1981';
  Zeile := TAnzeigeViewModel.Kinderzeile(Kind, '   II');
  AssertEquals('    12', Zeile.Spalte[1]);
  AssertEquals('Muster Anna', Zeile.Spalte[2]);
  AssertEquals('* 1900', Zeile.Spalte[3]);
  AssertEquals('+ 1980', Zeile.Spalte[4]);
  AssertEquals('   II', Zeile.Spalte[5]);
  Kind.BirthYear := '';
  Kind.DeathYear := '';
  Zeile := TAnzeigeViewModel.Kinderzeile(Kind, '');
  AssertEquals('~ 1901', Zeile.Spalte[3]);
  AssertEquals('# 1981', Zeile.Spalte[4]);
  AssertEquals('', Zeile.Spalte[5]);
end;

procedure TAnzeigeViewModelTests.TestKinderzeilenMitAdoptionUndVerbindung;
var
  Kinder: TConfiguredChildren;
  Partner: TConfiguredPartnerships;
  Zeilen: TAnzeigeKinderzeilen;
begin
  Partner := nil;
  SetLength(Partner, 2);
  Partner[0].PartnerNumber := 20;
  Partner[1].PartnerNumber := 17;
  Kinder := nil;
  SetLength(Kinder, 2);
  Kinder[0].Number := 6;
  Kinder[0].Surname := 'Muster';
  Kinder[0].GivenNames := 'Kind';
  Kinder[0].PartnerNumber := 17;
  Kinder[0].IsAdoptive := True;
  Kinder[1].Number := 11;
  Kinder[1].Surname := 'Muster';
  Kinder[1].GivenNames := 'Sohn';
  Zeilen := TAnzeigeViewModel.Kinderzeilen(Kinder, Partner);
  AssertEquals(2, Length(Zeilen));
  AssertEquals('A', Zeilen[0].Spalte[0]);
  AssertEquals('     6', Zeilen[0].Spalte[1]);
  AssertEquals('   II', Zeilen[0].Spalte[5]);
  AssertEquals('', Zeilen[1].Spalte[0]);
  AssertEquals('    11', Zeilen[1].Spalte[1]);
  AssertEquals('', Zeilen[1].Spalte[5]);
end;

initialization
  RegisterTest(TAnzeigeViewModelTests);

end.
