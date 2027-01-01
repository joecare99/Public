unit AHW52VerwandtschaftsTextModellTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TVerwandtschaftsTextModellTests = class(TTestCase)
  published
    procedure PersonenereignisseUndOptionen;
    procedure VerbindungenNachGrafikmodus;
    procedure EreignisdatumEinheitlichFormatiert;
  end;

implementation

uses Classes, SysUtils, AHNVerwandtschaftsTextModell, AHNVerwandtschaftsFormat;

procedure TVerwandtschaftsTextModellTests.PersonenereignisseUndOptionen;
var
  Person: TGrafikPerson;
  Optionen: TGrafikTextOptionen;
  Verbindungen: TGrafikVerbindungen;
  Zeilen: TStringList;
begin
  Person := Default(TGrafikPerson);
  Optionen := Default(TGrafikTextOptionen);
  Verbindungen := nil;
  Person.Name := 'Müller';
  Person.Vornamen := 'Anna';
  Person.Religion := 'ev';
  Person.Beruf := 'Bäckerin';
  Person.Hausname := 'Sonne';
  Person.Geburt.Jahr := '1900';
  Person.Geburt.Ort := 'Köln';
  Person.Taufe.Jahr := '1901';
  Person.Begraebnis.Jahr := '1980';
  Optionen.Religion := True;
  Optionen.Beruf := True;
  Optionen.Hausname := True;
  Zeilen := TStringList.Create;
  try
    ErzeugeGrafiktexte(Person, Verbindungen, Optionen, Zeilen);
    AssertEquals(4, Zeilen.Count);
    AssertEquals('Müller, Anna (ev)', string(GrafikSichtbarerName(Zeilen[0])));
    AssertEquals('Bäckerin Sonne', Zeilen[1]);
    AssertTrue(Pos('1900', Zeilen[2]) > 0);
    AssertTrue(Pos('Köln', Zeilen[2]) > 0);
    AssertTrue(Pos('1980', Zeilen[3]) > 0);
    AssertEquals('#', Copy(Zeilen[3], 1, 1));
    Optionen.Religion := False;
    Optionen.Beruf := False;
    Optionen.Hausname := False;
    ErzeugeGrafiktexte(Person, Verbindungen, Optionen, Zeilen);
    AssertEquals(3, Zeilen.Count);
    AssertEquals('Müller Anna', Zeilen[0]);
  finally
    Zeilen.Free;
  end;
end;

procedure TVerwandtschaftsTextModellTests.VerbindungenNachGrafikmodus;
var
  Person: TGrafikPerson;
  Optionen: TGrafikTextOptionen;
  Verbindungen: TGrafikVerbindungen;
  Zeilen: TStringList;
begin
  Person := Default(TGrafikPerson);
  Optionen := Default(TGrafikTextOptionen);
  Person.Name := 'Test';
  Verbindungen := nil;
  SetLength(Verbindungen, 1);
  Verbindungen[0].Art := 'Ehe';
  Verbindungen[0].Standesamt.Jahr := '1920';
  Verbindungen[0].Kirche.Jahr := '1921';
  Optionen.Nachfahren := True;
  Optionen.MitVerbindungen := True;
  Zeilen := TStringList.Create;
  try
    ErzeugeGrafiktexte(Person, Verbindungen, Optionen, Zeilen);
    AssertEquals(3, Zeilen.Count);
    AssertEquals('--------', Zeilen[1]);
    AssertTrue(Pos('(S)', Zeilen[2]) > 0);
    AssertTrue(Pos('1920', Zeilen[2]) > 0);
    AssertEquals(0, Pos('1921', Zeilen[2]));
    Optionen.MitVerbindungen := False;
    ErzeugeGrafiktexte(Person, Verbindungen, Optionen, Zeilen);
    AssertEquals(1, Zeilen.Count);
  finally
    Zeilen.Free;
  end;
end;

procedure TVerwandtschaftsTextModellTests.EreignisdatumEinheitlichFormatiert;
var
  Person: TGrafikPerson;
  Optionen: TGrafikTextOptionen;
  Verbindungen: TGrafikVerbindungen;
  Zeilen: TStringList;
begin
  AssertEquals('14.03.1850',
    FormatiereGrafikEreignisdatum('14', '03', '1850'));
  AssertEquals('Dez 1901',
    FormatiereGrafikEreignisdatum('', '12', '1901'));
  AssertEquals('vor Jun 1820',
    FormatiereGrafikEreignisdatum('vor', 'Jun', '1820'));
  AssertEquals('1820',
    FormatiereGrafikEreignisdatum('..', '..', '1820'));
  AssertEquals('',
    FormatiereGrafikEreignisdatum('..', '..', '..'));

  Person := Default(TGrafikPerson);
  Person.Name := 'Test';
  Person.Geburt.Monat := 'Jun';
  Person.Geburt.Jahr := 'vor 1820';
  Verbindungen := nil;
  SetLength(Verbindungen, 1);
  Verbindungen[0].Art := 'Ehe';
  Verbindungen[0].Standesamt.Tag := '14';
  Verbindungen[0].Standesamt.Monat := '03';
  Verbindungen[0].Standesamt.Jahr := '1850';
  Optionen := Default(TGrafikTextOptionen);
  Optionen.Vorfahren := True;
  Optionen.MitVerbindungen := True;
  Zeilen := TStringList.Create;
  try
    ErzeugeGrafiktexte(Person, Verbindungen, Optionen, Zeilen);
    AssertEquals('* vor Jun 1820', Zeilen[1]);
    AssertEquals('oo 14.03.1850', Zeilen[3]);
  finally
    Zeilen.Free;
  end;
end;

initialization
  RegisterTest(TVerwandtschaftsTextModellTests);
end.
