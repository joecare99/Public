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
    procedure TestFamilienNummerierung;
    procedure TestKinderzeile;
    procedure TestKinderzeilenMitAdoptionUndVerbindung;
    procedure TestPlausibilitaetsGrunddaten;
    procedure TestPlausibilitaetsLebensdaten;
    procedure TestPlausibilitaetsElternteil;
    procedure TestPlausibilitaetsEhe;
    procedure TestPlausibilitaetsPartnergeschlecht;
    procedure TestPlausibilitaetsElternLebenszeit;
    procedure TestErgebnislistenModelUndViewModel;
    procedure TestBeziehungslisteBehaeltHistorischeDeduplizierung;
  end;

implementation

uses
  SysUtils, AHNDatenmodul, AHNAnzeigeVM, AHNWinModel,
  AHNPlausibilitaetsVertrag, AHNErgebnislisteVM;

type
  TPlausibilitaetsTest = class
    Meldungen: string;
    Anzahl: Integer;
    function Melden(ANummer: Integer; const AText: string): Integer;
  end;

  TBeziehungsZeilenTest = class
  public
    Anzahl: Integer;
    Nummern: string;
    function Hinzufuegen(ANummer: Integer;
      const AName, AVornamen: string): Integer;
  end;

function TPlausibilitaetsTest.Melden(ANummer: Integer;
  const AText: string): Integer;
begin
  Inc(Anzahl);
  Meldungen := Meldungen + IntToStr(ANummer) + ':' + AText + ';';
  Result := Anzahl;
end;

function TBeziehungsZeilenTest.Hinzufuegen(ANummer: Integer;
  const AName, AVornamen: string): Integer;
begin
  Inc(Anzahl);
  Nummern := Nummern + IntToStr(ANummer) + ':' + AName + ' ' + AVornamen + ';';
  Result := Anzahl;
end;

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
  Daten[0].Familienname := 'Schmidt';
  Daten[0].Beruf := 'Lehrerin';
  Daten[0].Lebensort := 'Leipzig';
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
  AssertEquals('Muster, Anna v: Schmidt Lehrerin in Leipzig',
    Zeilen[0].Spalte[2]);
  AssertEquals('1900', Zeilen[0].Spalte[3]);
  AssertEquals('1980', Zeilen[0].Spalte[4]);
  AssertEquals('ooS1940K1920', Zeilen[0].Spalte[5]);
  AssertEquals('', Zeilen[1].Spalte[2]);
  AssertEquals('o-o 1910', Zeilen[1].Spalte[5]);
  AssertEquals('1905', Zeilen[2].Spalte[3]);
  AssertEquals('1990', Zeilen[2].Spalte[4]);
end;

procedure TAnzeigeViewModelTests.TestFamilienNummerierung;
var
  Nummerierung: TFamilienNummerierung;
  I: Integer;
begin
  Nummerierung := TFamilienNummerierung.Create;
  try
    Nummerierung.Beginne(12);
    AssertEquals('01', Nummerierung.NaechsteNummer(12));
    AssertEquals('02', Nummerierung.NaechsteNummer(12));
    AssertEquals('01', Nummerierung.NaechsteNummer(13));
    for I := 2 to 99 do Nummerierung.NaechsteNummer(13);
    AssertEquals('00', Nummerierung.NaechsteNummer(13));
    AssertEquals('01', Nummerierung.NaechsteNummer(12));
    AssertEquals('1902', TFamilienNummerierung.Indexjahr('1900', '1902'));
    AssertEquals('1902', TFamilienNummerierung.Indexjahr('1902', '1900'));
    AssertEquals('', TFamilienNummerierung.Indexjahr('', ''));
  finally
    Nummerierung.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestKinderzeile;
var
  Kind: TConfiguredChild;
  Zeile: TAnzeigeKinderzeile;
begin
  Kind.Number := 12;
  Kind.Surname := 'Muster';
  Kind.GivenNames := 'Anna';
  Kind.Familienname := 'Schmidt';
  Kind.Beruf := 'Lehrerin';
  Kind.Lebensort := 'Leipzig';
  Kind.BirthYear := '1900';
  Kind.BaptismYear := '1901';
  Kind.DeathYear := '1980';
  Kind.BurialYear := '1981';
  Zeile := TAnzeigeViewModel.Kinderzeile(Kind, '   II');
  AssertEquals('    12', Zeile.Spalte[1]);
  AssertEquals('Muster, Anna v: Schmidt Lehrerin in Leipzig',
    Zeile.Spalte[2]);
  AssertEquals('1900', Zeile.Spalte[3]);
  AssertEquals('1980', Zeile.Spalte[4]);
  AssertEquals('   II', Zeile.Spalte[5]);
  Kind.BirthYear := '';
  Kind.DeathYear := '';
  Zeile := TAnzeigeViewModel.Kinderzeile(Kind, '');
  AssertEquals('1901', Zeile.Spalte[3]);
  AssertEquals('1981', Zeile.Spalte[4]);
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

procedure TAnzeigeViewModelTests.TestPlausibilitaetsGrunddaten;
var
  Daten: TPlausibilitaetsGrunddaten;
  Ergebnis: TPlausibilitaetsTest;
  Anzahl: Integer;
begin
  Ergebnis := TPlausibilitaetsTest.Create;
  try
    Daten := Default(TPlausibilitaetsGrunddaten);
    Daten.Name := 'A/B,C';
    Daten.Vornamen := 'Max';
    Daten.Geburtsort := 'A,B';
    Daten.Taufort := '';
    Daten.Sterbeort := '';
    Daten.Bestattungsort := '';
    Daten.Geschlecht := 'd';
    Daten.Rufname := 'Anna';
    Anzahl := 0;
    TPlausibilitaetsModel.PruefeGrunddaten(42, Daten, Anzahl,
      @Ergebnis.Melden);
    AssertEquals(5, Anzahl);
    AssertEquals('42:/ in Name;42:, in Name;42:, in Geburtsort;' +
      '42:Geschlecht fehlend oder falsch;' +
      '42:Rufname nicht in Vornamen enthalten;', Ergebnis.Meldungen);
    Daten.Name := 'Muster';
    Daten.Geburtsort := '';
    Daten.Geschlecht := '';
    Daten.Rufname := ' ';
    Anzahl := 10;
    Ergebnis.Meldungen := '';
    TPlausibilitaetsModel.PruefeGrunddaten(42, Daten, Anzahl,
      @Ergebnis.Melden);
    AssertEquals(6, Anzahl);
    AssertEquals('42:Geschlecht fehlend oder falsch;', Ergebnis.Meldungen);
    Daten.Geschlecht := 'm';
    Anzahl := 10;
    Ergebnis.Meldungen := '';
    TPlausibilitaetsModel.PruefeGrunddaten(42, Daten, Anzahl,
      @Ergebnis.Melden);
    AssertEquals(10, Anzahl);
    AssertEquals('', Ergebnis.Meldungen);
  finally
    Ergebnis.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestPlausibilitaetsLebensdaten;
var
  Daten: TPlausibilitaetsLebensdaten;
  Ergebnis: TPlausibilitaetsTest;
  Anzahl: Integer;
  DatumFormat: string;
  Trenner: Char;
begin
  Ergebnis := TPlausibilitaetsTest.Create;
  DatumFormat := DefaultFormatSettings.ShortDateFormat;
  Trenner := DefaultFormatSettings.DateSeparator;
  try
    DefaultFormatSettings.ShortDateFormat := 'dd.mm.yyyy';
    DefaultFormatSettings.DateSeparator := '.';
    Daten := Default(TPlausibilitaetsLebensdaten);
    Daten.Lebt := 'j';
    Daten.Geburtsjahr := '2000';
    Daten.Taufjahr := '2001';
    Daten.Sterbejahr := '1900';
    Daten.Sterbemonat := '01';
    Daten.Sterbetag := '02';
    Daten.Bestattungsjahr := '1900';
    Daten.Bestattungsmonat := '01';
    Daten.Bestattungstag := '01';
    Anzahl := 0;
    TPlausibilitaetsModel.PruefeLebensdaten(42, Daten, Anzahl,
      @Ergebnis.Melden);
    AssertEquals(6, Anzahl);
    AssertEquals(
      '42:lebt ? ; Sterbe-/Begr.-Daten überprüfen;' +
      '42:Geburts-/Sterbedaten überprüfen;' +
      '42:Geburts-/Bestatt.-Daten überprüfen;' +
      '42:Tauf-/Sterbedaten überprüfen;' +
      '42:Tauf-/Bestatt.-Daten überprüfen;' +
      '42:Sterbe-/Bestattungsdaten überprüfen;', Ergebnis.Meldungen);
    Daten.Lebt := '';
    Daten.Geburtsjahr := '1900';
    Daten.Taufjahr := '';
    Daten.Sterbejahr := '2010';
    Daten.Bestattungsjahr := '2010';
    Daten.Bestattungstag := 'ungueltig';
    Ergebnis.Meldungen := '';
    Anzahl := 99;
    TPlausibilitaetsModel.PruefeLebensdaten(42, Daten, Anzahl,
      @Ergebnis.Melden);
    AssertEquals(99, Anzahl);
    AssertEquals('', Ergebnis.Meldungen);
    Daten.Sterbejahr := '2011';
    Daten.Bestattungsjahr := '';
    TPlausibilitaetsModel.PruefeLebensdaten(42, Daten, Anzahl,
      @Ergebnis.Melden);
    AssertEquals('42:Geburts-/Sterbedaten überprüfen (Alter);',
      Ergebnis.Meldungen);
  finally
    DefaultFormatSettings.ShortDateFormat := DatumFormat;
    DefaultFormatSettings.DateSeparator := Trenner;
    Ergebnis.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestPlausibilitaetsElternteil;
var
  Daten: TPlausibilitaetsElternteil;
  Ergebnis: TPlausibilitaetsTest;
  Anzahl: Integer;
begin
  Ergebnis := TPlausibilitaetsTest.Create;
  try
    Daten := Default(TPlausibilitaetsElternteil);
    Anzahl := 7;
    Daten.Verweis := 0;
    Daten.Nummer := 99;
    Daten.Geschlecht := '';
    TPlausibilitaetsModel.PruefeElternteil(42, True, Daten, Anzahl,
      @Ergebnis.Melden);
    AssertEquals(7, Anzahl);
    Daten.Verweis := 42;
    Daten.Nummer := 42;
    Daten.Geschlecht := 'w';
    TPlausibilitaetsModel.PruefeElternteil(42, True, Daten, Anzahl,
      @Ergebnis.Melden);
    AssertEquals('42:Vater identisch mit Kind;' +
      '42:Geschlecht des Vaters [ = 42] fehlend oder falsch;',
      Ergebnis.Meldungen);
    Ergebnis.Meldungen := '';
    Daten.Verweis := 51;
    Daten.Nummer := 99;
    Daten.Geschlecht := 'm';
    TPlausibilitaetsModel.PruefeElternteil(42, False, Daten, Anzahl,
      @Ergebnis.Melden);
    AssertEquals('42:Geschlecht der Mutter [ = 99] fehlend oder falsch;',
      Ergebnis.Meldungen);
    Ergebnis.Meldungen := '';
    Daten.Geschlecht := 'w';
    TPlausibilitaetsModel.PruefeElternteil(42, False, Daten, Anzahl,
      @Ergebnis.Melden);
    AssertEquals('', Ergebnis.Meldungen);
  finally
    Ergebnis.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestPlausibilitaetsEhe;
var
  Daten: TPlausibilitaetsEhe;
  Ergebnis: TPlausibilitaetsTest;
  Anzahl: Integer;
  Fehler: Boolean;
begin
  Ergebnis := TPlausibilitaetsTest.Create;
  try
    Daten := Default(TPlausibilitaetsEhe);
    Daten.Heiratsort := 'A,B';
    Daten.Standesamtsort := 'C,D';
    Daten.Scheidungsort := 'E,F';
    Daten.Geburtsjahr := '2000';
    Daten.Taufjahr := '2001';
    Daten.Sterbejahr := '2002';
    Daten.Bestattungsjahr := '2002';
    Daten.Heiratsjahr := '2011';
    Daten.Standesamtsjahr := '2011';
    Daten.Scheidungsjahr := '2011';
    Anzahl := 0;
    TPlausibilitaetsModel.PruefeEhe(42, Daten, Anzahl, @Ergebnis.Melden);
    AssertEquals(15, Anzahl);
    AssertEquals(
      '42:, in k.Heiratsort;42:, in s.Heiratsort;' +
      '42:, in Scheidungsort;' +
      '42:Geburts-/k.Heirats-Daten überprüfen;' +
      '42:Geburts-/st.Heirats-Daten überprüfen;' +
      '42:Geburts-/Scheidungs-Daten überprüfen;' +
      '42:Tauf-/k.Heirats-Daten überprüfen;' +
      '42:Tauf-/st.Heirats-Daten überprüfen;' +
      '42:Tauf-/Scheidungs-Daten überprüfen;' +
      '42:k.Heirats-/Sterbe-Daten überprüfen;' +
      '42:st.Heirats-/Sterbe-Daten überprüfen;' +
      '42:Scheidungs-/Sterbe-Daten überprüfen;' +
      '42:k.Heirats-/Bestatt.-Daten überprüfen;' +
      '42:st.Heirats-/Bestatt.-Daten überprüfen;' +
      '42:Scheidungs-/Bestatt.-Daten überprüfen;', Ergebnis.Meldungen);
    Daten.Heiratsort := '';
    Daten.Standesamtsort := '';
    Daten.Scheidungsort := '';
    Daten.Taufjahr := '';
    Daten.Sterbejahr := '2012';
    Daten.Bestattungsjahr := '2012';
    Daten.Heiratsjahr := '2012';
    Daten.Standesamtsjahr := '';
    Daten.Scheidungsjahr := '';
    Ergebnis.Meldungen := '';
    Anzahl := 99;
    TPlausibilitaetsModel.PruefeEhe(42, Daten, Anzahl, @Ergebnis.Melden);
    AssertEquals('', Ergebnis.Meldungen);
    AssertEquals(99, Anzahl);
    Daten.Heiratsort := 'A,B';
    Daten.Heiratsjahr := 'ungueltig';
    Fehler := False;
    try
      TPlausibilitaetsModel.PruefeEhe(42, Daten, Anzahl, @Ergebnis.Melden);
    except
      on E: EConvertError do Fehler := True;
    end;
    AssertTrue('Ungueltige Jahreszahl wird an den Aufrufer weitergegeben',
      Fehler);
    AssertEquals('42:, in k.Heiratsort;', Ergebnis.Meldungen);
  finally
    Ergebnis.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestPlausibilitaetsPartnergeschlecht;
var
  Ergebnis: TPlausibilitaetsTest;
  Anzahl: Integer;
begin
  Ergebnis := TPlausibilitaetsTest.Create;
  try
    Anzahl := 5;
    TPlausibilitaetsModel.PruefePartnergeschlecht(42, 'm', 'W', Anzahl,
      @Ergebnis.Melden);
    AssertEquals(5, Anzahl);
    TPlausibilitaetsModel.PruefePartnergeschlecht(42, 'm', 'M', Anzahl,
      @Ergebnis.Melden);
    TPlausibilitaetsModel.PruefePartnergeschlecht(42, '', '', Anzahl,
      @Ergebnis.Melden);
    AssertEquals(2, Anzahl);
    AssertEquals('42:Warnung: EP gleichgeschlechtlich;' +
      '42:Warnung: EP gleichgeschlechtlich;', Ergebnis.Meldungen);
  finally
    Ergebnis.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestPlausibilitaetsElternLebenszeit;
var
  Ergebnis: TPlausibilitaetsTest;
  Anzahl, Elternmonate: Integer;
begin
  Ergebnis := TPlausibilitaetsTest.Create;
  try
    Anzahl := 0;
    TPlausibilitaetsModel.PruefeElterngeburt(42, 1900, True, '1900',
      Anzahl, @Ergebnis.Melden);
    TPlausibilitaetsModel.PruefeElterngeburt(42, 1900, False, '1901',
      Anzahl, @Ergebnis.Melden);
    TPlausibilitaetsModel.PruefeElterngeburt(42, 1900, True, '',
      Anzahl, @Ergebnis.Melden);
    Elternmonate := TPlausibilitaetsModel.Monatszahl('1900', '01');
    TPlausibilitaetsModel.PruefeElternsterbemonat(42, Elternmonate + 9,
      Elternmonate, True, Anzahl, @Ergebnis.Melden);
    TPlausibilitaetsModel.PruefeElternsterbemonat(42, Elternmonate + 10,
      Elternmonate, True, Anzahl, @Ergebnis.Melden);
    TPlausibilitaetsModel.PruefeElternsterbemonat(42, Elternmonate,
      Elternmonate, False, Anzahl, @Ergebnis.Melden);
    TPlausibilitaetsModel.PruefeElternsterbemonat(42, Elternmonate + 1,
      Elternmonate, False, Anzahl, @Ergebnis.Melden);
    TPlausibilitaetsModel.PruefeElternsterbejahr(42, 1900, True, '1900',
      Anzahl, @Ergebnis.Melden);
    TPlausibilitaetsModel.PruefeElternsterbejahr(42, 1900, False, '1901',
      Anzahl, @Ergebnis.Melden);
    AssertEquals(5, Anzahl);
    AssertEquals('42:Kind vor Vater geboren;' +
      '42:Kind vor Mutter geboren;' +
      '42:Vater bei Geb.d.Kindes > 9 Mon.tot;' +
      '42:Mutter bei Geb.d.Kindes tot;' +
      '42:Mutter bei Geb.d.Kindes tot ?;', Ergebnis.Meldungen);
  finally
    Ergebnis.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestErgebnislistenModelUndViewModel;
var
  Model: TErgebnislistenModel;
  VM: TErgebnislisteViewModel;
  Roh: TErgebniszeile;
  Zeile: TErgebnisRasterzeile;
  Index: Integer;
begin
  Model := TErgebnislistenModel.Create;
  VM := TErgebnislisteViewModel.Create;
  try
    Index := Model.FuegeBeziehungHinzu(42, 'Muster', 'Anna');
    AssertEquals(0, Index);
    Roh := Model.Zeile(Index);
    AssertTrue(Roh.Art = ezaBeziehung);
    AssertEquals(42, Roh.Nummer);
    AssertEquals('Muster', Roh.Name);
    AssertEquals('Anna', Roh.Vornamen);
    Index := Model.FuegePlausibilitaetHinzu(42, 'Fehler');
    Roh := Model.Zeile(Index);
    AssertTrue(Roh.Art = ezaPlausibilitaet);
    AssertEquals('Fehler', Roh.Meldung);
    Model.Leeren;
    AssertEquals(0, Model.FuegeBeziehungHinzu(7, '', ''));

    Zeile := VM.FuegeBeziehungHinzu(42, 'Muster', 'Anna');
    AssertEquals(1, Zeile.Index);
    AssertEquals(42, Zeile.Nummer);
    AssertEquals('Muster Anna', Zeile.Spalte0);
    AssertEquals('42', Zeile.Spalte1);
    Zeile := VM.FuegePlausibilitaetHinzu(42, 'Fehler');
    AssertEquals(2, Zeile.Index);
    AssertEquals('42', Zeile.Spalte0);
    AssertEquals('Fehler', Zeile.Spalte1);
    VM.Leeren;
    Zeile := VM.FuegeBeziehungHinzu(0, '', '');
    AssertEquals(1, Zeile.Index);
    AssertEquals(' ', Zeile.Spalte0);
    AssertEquals('0', Zeile.Spalte1);
  finally
    VM.Free;
    Model.Free;
  end;
end;

procedure TAnzeigeViewModelTests.TestBeziehungslisteBehaeltHistorischeDeduplizierung;
var
  Zeilen: TBeziehungsZeilenTest;
  Liste: TBeziehungsListeViewModel;
begin
  Zeilen := TBeziehungsZeilenTest.Create;
  Liste := TBeziehungsListeViewModel.Create(@Zeilen.Hinzufuegen);
  try
    Liste.EmpfangePerson(123, 'A', 'B');
    Liste.EmpfangePerson(123, 'Andere', 'Person');
    Liste.EmpfangePerson(23, 'Historischer', 'Teilstring');
    Liste.EmpfangePerson(124, 'C', 'D');
    AssertEquals(2, Liste.Anzahl);
    AssertEquals('123:A B;124:C D;', Zeilen.Nummern);
  finally
    Liste.Free;
    Zeilen.Free;
  end;
end;

initialization
  RegisterTest(TAnzeigeViewModelTests);

end.
