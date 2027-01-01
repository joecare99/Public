unit TestHelpers;

interface

uses
  TestFramework, Windows, SysUtils, Classes, DateUtils, AHNHelpers, AHNGlobals, AHNOFBOrte,
  AHNAdressenExport, AHNAdressenVertrag, AHNRegisterModell, AHNOFBRegister,
  AHNOFBLebenslinien, AHNOFBLebensvertrag,
  AHNGedcomFamilienModell, AHNGedcomExportSchreiber, AHNGedcomExportModell,
  AHNGedcomExportVertrag,
  AHNOFBFilterModell, AHNOFBArbeitsmodell, AHNOFBArbeitsvertrag,
  AHNAdoptionVertrag, AHNAdoptionKandidaten, AHNZeichenHelfer;

type
  THelperTests = class(TTestCase)
  published
    procedure TestZahl6Klein;
    procedure TestZahl6Null;
    procedure TestZahl6Lang;
    procedure TestZahlRechts6;
    procedure TestRoemischeZahl;
    procedure TestAhnenSoundex;
    procedure TestGedcomDatumMonat;
    procedure TestGedcomDatumLeererMonat;
    procedure TestGedcomDatumUnbekannterMonat;
    procedure TestGedcomDatumPraefixLeererMonat;
    procedure TestGedcomDatumGeschaetztUndErrechnet;
    procedure TestGedcomImportModifikatoren;
    procedure TestGedcomImportZeitraeume;
    procedure TestGedcomImportTeilUndUnbekannteDaten;
    procedure TestGregorianKalenderPosition;
    procedure TestGregorianKalenderSchaltjahr;
    procedure TestJahrFilterText;
    procedure TestDatumUnit1Leer;
    procedure TestDatumUnit1HK;
    procedure TestDatumUnit1Normal;
    procedure TestOFBDatumNormalisieren;
    procedure TestOFBOrtFormatierung;
    procedure TestAdressenExportZeile;
    procedure TestRegisterEintrag;
    procedure TestOFBRegisterName;
    procedure TestOFBLebenslinien;
    procedure TestGedcomFamilienAuswahlUndPaare;
    procedure TestGedcomAbsender;
    procedure TestGedcomKopf;
    procedure TestGedcomPerson;
    procedure TestGedcomExportVornamen;
    procedure TestGedcomExportNameUndSonderzeichen;
    procedure TestGedcomPersonZusatzNotizen;
    procedure TestGedcomKommentar;
    procedure TestGedcomQuellenBemerkung;
    procedure TestGedcomQuelle;
    procedure TestGedcomOrt;
    procedure TestGedcomEreignisOrtMitKomma;
    procedure TestGedcomWohnsitz;
    procedure TestGedcomVorfahrenFamilienverweise;
    procedure TestGedcomFamilienkoepfe;
    procedure TestGedcomPersonEreigniskopf;
    procedure TestGedcomPersonEreignisZusatzfelder;
    procedure TestGedcomVorfahrenFamilienereignis;
    procedure TestGedcomPaarEreigniskopf;
    procedure TestGedcomVerlobungsstatus;
    procedure TestOFBFilter;
    procedure TestOFBPersonSortierwert;
    procedure TestOFBEheSortierwertUndHeimatkennung;
    procedure TestAdoptionKandidatenOhneDatasets;
    procedure TestDatumUnit19Leer;
    procedure TestDatumUnit19HK;
    procedure TestUmlautObercase;
    procedure TestTastenkurzzeichenMaskieren;
    procedure TestAltersTextCa;
    procedure TestAltersTextGenau;
  end;

implementation

procedure THelperTests.TestTastenkurzzeichenMaskieren;
begin
  CheckEquals('', MaskiereTastenkurzzeichen(''));
  CheckEquals('Ohne Sonderzeichen', MaskiereTastenkurzzeichen('Ohne Sonderzeichen'));
  CheckEquals('&&A && B&&&&C&&', MaskiereTastenkurzzeichen('&A & B&&C&'));
end;

procedure THelperTests.TestGedcomVerlobungsstatus;
var
  Dateiname: array[0..MAX_PATH - 1] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
begin
  Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
    'ahn', 0, Dateiname) <> 0);
  try
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeGedcomEheStatus(Datei, ' Verlobung ');
      SchreibeGedcomEheStatus(Datei, 'Verwandtschaft');
      SchreibeGedcomPaarVerlobung(Datei, GedcomPaarVerlobung);
      SchreibeGedcomPaarVerlobung(Datei, 'V');
    finally
      CloseFile(Datei);
    end;
    Zeilen := TStringList.Create;
    try
      Zeilen.LoadFromFile(Dateiname);
      CheckEquals('1 ENGA'#13#10'1 _STAT NOT MARRIED'#13#10 +
        '1 ENGA'#13#10, Zeilen.Text);
    finally
      Zeilen.Free;
    end;
  finally
    SysUtils.DeleteFile(Dateiname);
  end;
end;

procedure THelperTests.TestAdoptionKandidatenOhneDatasets;
var
  Personen: TAdoptionsPersonen;
  Ehen: TAdoptionsEhen;
  Kandidaten: TAdoptionsKandidaten;
begin
  SetLength(Personen, 3);
  Personen[0].Nummer := 1;
  Personen[0].Gebjahr := '1980';
  Personen[1].Nummer := 3;
  Personen[1].Stjahr := '1979';
  Personen[2].Nummer := 2;
  SetLength(Ehen, 1);
  Ehen[0].Nummer := 2;
  Ehen[0].Partner := 3;
  Kandidaten := BerechneAdoptionKandidaten(Personen, Ehen, 1, 0, 2, '', False);
  CheckEquals(2, Length(Kandidaten));
  CheckEquals(3, Kandidaten[0].Person.Nummer);
  Check(Kandidaten[0].Beziehung = abPartner);
  CheckEquals(0, Kandidaten[0].Rang);
  CheckEquals(1, Kandidaten[0].Reihenfolge);
  Kandidaten := BerechneAdoptionKandidaten(Personen, Ehen, 1, 0, 2, '', True);
  CheckEquals(1, Length(Kandidaten));
  CheckEquals(2, Kandidaten[0].Person.Nummer);
  Check(Kandidaten[0].Beziehung = abKeine);
end;

procedure THelperTests.TestOFBEheSortierwertUndHeimatkennung;
var
  Ehe: TOFBSortierEhe;
  Wert: AnsiString;
begin
  Ehe.Sajahr := '1900';
  Ehe.Samonat := '01';
  Ehe.Satag := '02';
  Ehe.Hjahr := '1901';
  Ehe.Hmonat := '03';
  Ehe.Htag := '04';
  Check(OFBEheSortierwert(Ehe, True, Wert));
  CheckEquals('19000102', string(Wert));
  Ehe.Sajahr := '';
  Check(OFBEheSortierwert(Ehe, True, Wert));
  CheckEquals('19010304', string(Wert));
  Ehe.Hjahr := '';
  CheckFalse(OFBEheSortierwert(Ehe, True, Wert));
  Check(OFBEheSortierwert(Ehe, False, Wert));
  CheckEquals('0304', string(Wert));
  Check(OFBHeimatkennung('!UID: xyz'#13#10 + 'Text '#$92'N=ABCD', Wert));
  CheckEquals('ABCD', string(Wert));
  CheckFalse(OFBHeimatkennung('!UID: '#$92'N=ABCD'#13#10'Text', Wert));
end;

procedure THelperTests.TestOFBPersonSortierwert;
var
  Person: TOFBSortierPerson;
  Wert: AnsiString;
begin
  Person.Vornamen := 'Max';
  Person.Gebjahr := '1900';
  Person.Gebmonat := '01';
  Person.Gebtag := '21';
  Person.Taufjahr := '1901';
  Person.Taufmonat := '02';
  Person.Tauftag := '03';
  Check(OFBPersonSortierwert(Person, True, False, False, Wert));
  CheckEquals('Max19001901', string(Wert));
  Check(OFBPersonSortierwert(Person, True, False, True, Wert));
  CheckEquals('Max', string(Wert));
  Check(OFBPersonSortierwert(Person, True, True, False, Wert));
  CheckEquals('19000121', string(Wert));
  Person.Gebjahr := ' ';
  Check(OFBPersonSortierwert(Person, False, True, False, Wert));
  CheckEquals('19010203', string(Wert));
  CheckFalse(OFBPersonSortierwert(Person, False, False, False, Wert));
end;

procedure THelperTests.TestOFBFilter;
var
  Namen, Orte, Hoefe: TStringList;
  Filter: TOFBFilter;
begin
  Namen := TStringList.Create;
  Orte := TStringList.Create;
  Hoefe := TStringList.Create;
  try
    Filter := ErstelleOFBFilter(Namen, Orte, Hoefe);
    Check(OFBFilterAuswahl(Filter, False, False, False));
    Namen.Add('Meier');
    Orte.Add('Berlin');
    Filter := ErstelleOFBFilter(Namen, Orte, Hoefe);
    Check(OFBFilterTreffer(Filter.Namen, 'Meier'));
    CheckFalse(OFBFilterTreffer(Filter.Namen, 'meier'));
    Check(OFBOrtsfilterTreffer(Filter.Orte, '', 'Berlin', '', ''));
    Check(OFBFilterAuswahl(Filter, True, True, False));
    CheckFalse(OFBFilterAuswahl(Filter, True, False, True));
    Hoefe.Add('Hof');
    Filter := ErstelleOFBFilter(Namen, Orte, Hoefe);
    Check(Filter.NurHofnamen);
    Check(OFBFilterAuswahl(Filter, False, False,
      OFBFilterTreffer(Filter.Hofnamen, 'Hof')));
    CheckFalse(OFBFilterAuswahl(Filter, True, True, False));
  finally
    Hoefe.Free;
    Orte.Free;
    Namen.Free;
  end;
end;

procedure THelperTests.TestGedcomPaarEreigniskopf;
var
  Paar: TGedcomExportPaar;
  Dateiname: array[0..MAX_PATH - 1] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
begin
  Zeilen := TStringList.Create;
  try
    Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Dateiname) <> 0);
    try
      AssignFile(Datei, Dateiname);
      Rewrite(Datei);
      try
        Paar.Verbindung := ' E ';
        Paar.Kirche.Datum := '.  .';
        Paar.Kirche.Ort := '';
        Check(SchreibeGedcomPaarEreigniskopf(Datei, Paar, Paar.Kirche, gfeKirche));
        CheckFalse(SchreibeGedcomPaarEreigniskopf(Datei, Paar, Paar.Kirche, gfeStandesamt));
        Paar.Kirche.Ort := 'Ort';
        Check(SchreibeGedcomPaarEreigniskopf(Datei, Paar, Paar.Kirche, gfeKirche));
        Paar.Verbindung := ' A ';
        Paar.Vater := '000001';
        Paar.Mutter := '000002';
        SchreibeGedcomPaarEheNotiz(Datei, Paar);
      finally
        CloseFile(Datei);
      end;
      Zeilen.LoadFromFile(Dateiname);
      CheckEquals('1 MARR'#13#10'2 DATE .  .'#13#10 +
        '1 MARR'#13#10'2 TYPE RELI'#13#10'2 DATE .  .'#13#10, Zeilen.Text);
    finally
      SysUtils.DeleteFile(Dateiname);
    end;
  finally
    Zeilen.Free;
  end;
end;

procedure THelperTests.TestGedcomVorfahrenFamilienereignis;
var
  Ereignis: TGedcomFamilienEreignis;
  Dateiname: array[0..MAX_PATH - 1] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
begin
  Zeilen := TStringList.Create;
  try
    Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Dateiname) <> 0);
    try
      AssignFile(Datei, Dateiname);
      Rewrite(Datei);
      try
        Ereignis.Jahr := '..';
        Ereignis.Ort := '';
        CheckFalse(SchreibeGedcomVorfahrenFamilienEreignis(Datei, Ereignis, gfeKirche));
        Ereignis.Jahr := '';
        Ereignis.Ort := 'Ort';
        Check(SchreibeGedcomVorfahrenFamilienEreignis(Datei, Ereignis, gfeKirche));
        Ereignis.Ort := '';
        Ereignis.Jahr := '1900';
        Ereignis.Tag := '';
        Ereignis.Monat := '';
        Check(SchreibeGedcomVorfahrenFamilienEreignis(Datei, Ereignis, gfeScheidung));
        SchreibeGedcomVorfahrenEheNotiz(Datei, 'and', '      000002');
        SchreibeGedcomTrauzeugen(Datei, '  ', True);
      finally
        CloseFile(Datei);
      end;
      Zeilen.LoadFromFile(Dateiname);
      CheckEquals('1 MARR'#13#10'2 TYPE RELI'#13#10 +
        '1 DIV'#13#10'2 DATE 1900'#13#10, Zeilen.Text);
    finally
      SysUtils.DeleteFile(Dateiname);
    end;
  finally
    Zeilen.Free;
  end;
end;

procedure THelperTests.TestGedcomPersonEreignisZusatzfelder;
var
  Person: TGedcomExportPerson;
  Dateiname: array[0..MAX_PATH - 1] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
begin
  Zeilen := TStringList.Create;
  try
    Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Dateiname) <> 0);
    try
      AssignFile(Datei, Dateiname);
      Rewrite(Datei);
      try
        Person.Taufpaten := ' M'#$FC'ller ';
        Person.Todesursache := ' Fieber ';
        SchreibeGedcomTaufpaten(Datei, Person, False);
        SchreibeGedcomTodesursache(Datei, Person, False);
        SchreibeGedcomTaufpaten(Datei, Person, True);
        Person.Taufpaten := '  ';
        Person.Todesursache := '';
        SchreibeGedcomTaufpaten(Datei, Person, False);
        SchreibeGedcomTodesursache(Datei, Person, True);
      finally
        CloseFile(Datei);
      end;
      Zeilen.LoadFromFile(Dateiname);
      CheckEquals('2 _GODP  M'#$FC'ller '#13#10 +
        '2 CAUS  Fieber '#13#10 +
        '2 _GODP  M'#$C3#$BC'ller '#13#10, Zeilen.Text);
    finally
      SysUtils.DeleteFile(Dateiname);
    end;
  finally
    Zeilen.Free;
  end;
end;

procedure THelperTests.TestGedcomPersonEreigniskopf;
var
  Ereignis: TGedcomPersonEreignis;
  Dateiname: array[0..MAX_PATH - 1] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
begin
  Zeilen := TStringList.Create;
  try
    Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Dateiname) <> 0);
    try
      AssignFile(Datei, Dateiname);
      Rewrite(Datei);
      try
        Ereignis.Art := gpeGeburt;
        Ereignis.Tag := '21';
        Ereignis.Monat := '1';
        Ereignis.Jahr := '1971';
        Ereignis.Ort := '';
        Check(SchreibeGedcomPersonEreigniskopf(Datei, Ereignis));
        Ereignis.Art := gpeTaufe;
        Ereignis.Jahr := '';
        Ereignis.Ort := 'Ort';
        Check(SchreibeGedcomPersonEreigniskopf(Datei, Ereignis));
        Ereignis.Art := gpeTod;
        Ereignis.Ort := ' ';
        CheckFalse(SchreibeGedcomPersonEreigniskopf(Datei, Ereignis));
        Ereignis.Jahr := '1980';
        Ereignis.Tag := '';
        Ereignis.Monat := '';
        Check(SchreibeGedcomPersonEreigniskopf(Datei, Ereignis));
        Ereignis.Art := gpeBestattung;
        Check(SchreibeGedcomPersonEreigniskopf(Datei, Ereignis));
      finally
        CloseFile(Datei);
      end;
      Zeilen.LoadFromFile(Dateiname);
      CheckEquals('1 BIRT'#13#10'2 DATE 21 JAN 1971'#13#10'1 CHR'#13#10 +
        '1 DEAT'#13#10'2 DATE 1980'#13#10'1 BURI'#13#10'2 DATE 1980'#13#10,
        Zeilen.Text);
    finally
      SysUtils.DeleteFile(Dateiname);
    end;
  finally
    Zeilen.Free;
  end;
end;

procedure THelperTests.TestGedcomFamilienkoepfe;
var
  Paar: TGedcomExportPaar;
  Dateiname: array[0..MAX_PATH - 1] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
begin
  Zeilen := TStringList.Create;
  try
    Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Dateiname) <> 0);
    try
      AssignFile(Datei, Dateiname);
      Rewrite(Datei);
      try
        SchreibeGedcomVorfahrenFamilienkopf(Datei,
          '000001000002*000003*000004000005');
        Paar.Nummer := '000005';
        Paar.Vater := '000000';
        Paar.Mutter := '000002';
        Paar.Kinder := '000003*000004*';
        SchreibeGedcomPaarFamilienkopf(Datei, Paar);
      finally
        CloseFile(Datei);
      end;
      Zeilen.LoadFromFile(Dateiname);
      CheckEquals('0 @F5@ FAM'#13#10'1 HUSB @I1@'#13#10 +
        '1 WIFE @I2@'#13#10'1 CHIL @I3@'#13#10'1 CHIL @I4@'#13#10 +
        '0 @F000005@ FAM'#13#10'1 WIFE @I2@'#13#10 +
        '1 CHIL @I3@'#13#10'1 CHIL @I4@'#13#10, Zeilen.Text);
    finally
      SysUtils.DeleteFile(Dateiname);
    end;
  finally
    Zeilen.Free;
  end;
end;

procedure THelperTests.TestGedcomVorfahrenFamilienverweise;
var
  Paare, Kinder: TStringList;
  Dateiname: array[0..MAX_PATH - 1] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
begin
  Paare := TStringList.Create;
  Kinder := TStringList.Create;
  Zeilen := TStringList.Create;
  try
    Paare.Add('000001000002000005');
    Paare.Add('000002000001000006');
    Paare.Add('000001000001000007');
    Paare.Add('000003000004000008');
    Kinder.Add('000009*000001000011');
    Kinder.Add('000009*000002000012');
    Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Dateiname) <> 0);
    try
      AssignFile(Datei, Dateiname);
      Rewrite(Datei);
      try
        SchreibeGedcomVorfahrenFamilienverweise(Datei, Paare, Kinder, 1);
      finally
        CloseFile(Datei);
      end;
      Zeilen.LoadFromFile(Dateiname);
      CheckEquals('1 FAMS @F5@'#13#10'1 FAMS @F6@'#13#10 +
        '1 FAMS @F7@'#13#10'1 FAMC @F11@'#13#10, Zeilen.Text);
    finally
      SysUtils.DeleteFile(Dateiname);
    end;
  finally
    Zeilen.Free;
    Kinder.Free;
    Paare.Free;
  end;
end;

procedure THelperTests.TestGedcomWohnsitz;
var
  Person: TGedcomExportPerson;

  function Ausgabe(AUtf8, AVorfahren: Boolean): AnsiString;
  var
    Dateiname: array[0..MAX_PATH - 1] of Char;
    Datei: TextFile;
    Stream: TFileStream;
  begin
    Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Dateiname) <> 0);
    try
      AssignFile(Datei, Dateiname);
      Rewrite(Datei);
      try
        SchreibeGedcomWohnsitz(Datei, Person, AUtf8, AVorfahren);
      finally
        CloseFile(Datei);
      end;
      Stream := TFileStream.Create(Dateiname, fmOpenRead or fmShareDenyNone);
      try
        SetLength(Result, Stream.Size);
        if Stream.Size > 0 then Stream.ReadBuffer(Result[1], Stream.Size);
      finally
        Stream.Free;
      end;
    finally
      SysUtils.DeleteFile(Dateiname);
    end;
  end;

begin
  Person.Lebensort := ' M' + #252 + 'nchen ';
  Person.Adresse1 := ' Weg 1 ';
  Person.Adresse2 := ' Zusatz ';
  Person.Adresszusatz := ' Etage ';
  Person.PLZ := ' 80000 ';
  Person.Ort := ' Ort ';
  Person.Telefon := ' Tel ';
  Person.Email := ' Mail ';
  Person.Webseite := ' Web ';
  CheckEquals(string('1 RESI'#13#10'2 PLAC  M'#$C3#$BC'nchen '#13#10 +
    '2 ADDR'#13#10'3 ADR1  Weg 1 '#13#10'3 ADR2  Zusatz '#13#10 +
    '3 ADR3  Etage '#13#10'3 POST  80000 '#13#10'3 CITY  Ort '#13#10 +
    '2 PHON  Tel '#13#10'2 EMAIL  Mail '#13#10'2 WWW  Web '#13#10),
    string(Ausgabe(True, True)));
  CheckEquals(string('1 RESI'#13#10'2 PLAC M' + #252 + 'nchen'#13#10 +
    '2 ADDR'#13#10'3 ADR1 Weg 1'#13#10'3 ADR2 Zusatz'#13#10 +
    '3 ADR3 Etage'#13#10'3 POST 80000'#13#10'3 CITY Ort'#13#10 +
    '2 PHON Tel'#13#10'2 EMAIL Mail'#13#10'2 WWW Web'#13#10),
    string(Ausgabe(False, False)));
  Person.Lebensort := '';
  Person.Adresse1 := '';
  Person.Adresse2 := '';
  Person.Adresszusatz := '';
  Person.PLZ := '';
  Person.Ort := '';
  Person.Telefon := '';
  Person.Webseite := '';
  CheckEquals('1 RESI'#13#10'2 EMAIL  Mail '#13#10,
    string(Ausgabe(False, True)));
  CheckEquals('1 RESI'#13#10'2 EMAIL Mail'#13#10,
    string(Ausgabe(False, False)));
  { Auch ohne Adresszeile stehen POST/CITY unter einem 2 ADDR. }
  Person.PLZ := ' 80000 ';
  Person.Ort := ' Ort ';
  CheckEquals('1 RESI'#13#10'2 ADDR'#13#10'3 POST 80000'#13#10 +
    '3 CITY Ort'#13#10'2 EMAIL Mail'#13#10,
    string(Ausgabe(False, False)));
end;

procedure THelperTests.TestGedcomOrt;
var
  Ort: TGedcomExportOrt;

  function Ausgabe(AUtf8, AVorfahren: Boolean): AnsiString;
  var
    Dateiname: array[0..MAX_PATH - 1] of Char;
    Datei: TextFile;
    Stream: TFileStream;
  begin
    Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Dateiname) <> 0);
    try
      AssignFile(Datei, Dateiname);
      Rewrite(Datei);
      try
        SchreibeGedcomOrt(Datei, 42, Ort, AUtf8, AVorfahren);
      finally
        CloseFile(Datei);
      end;
      Stream := TFileStream.Create(Dateiname, fmOpenRead or fmShareDenyNone);
      try
        SetLength(Result, Stream.Size);
        if Stream.Size > 0 then Stream.ReadBuffer(Result[1], Stream.Size);
      finally
        Stream.Free;
      end;
    finally
      SysUtils.DeleteFile(Dateiname);
    end;
  end;

begin
  Ort.Name := 'M' + #252 + 'nchen';
  Ort.Abkuerzung := 'M';
  Ort.PLZ := '8' + #252;
  Ort.Kreis := 'Kreis';
  Ort.Bundesland := 'Land';
  Ort.Land := 'DE';
  Ort.GOV := 'G' + #252;
  Ort.Maidenhead := 'JN58';
  Ort.Breite := 'N48';
  Ort.Laenge := 'E11';
  CheckEquals(string('0 @P42@ _LOC'#13#10'1 NAME M'#$C3#$BC'nchen'#13#10 +
    '1 _ABBR M'#13#10'1 _FPOST 8' + #252 + #13#10 +
    '1 _FCNTY Kreis'#13#10'1 _FSTAE Land'#13#10'1 _FCTRY DE'#13#10 +
    '1 _GOV G'#$C3#$BC#13#10'1 _MAIDENHEAD JN58'#13#10),
    string(Ausgabe(True, True)));
  CheckEquals(string('0 @P42@ _LOC'#13#10'1 NAME M'#$C3#$BC'nchen'#13#10 +
    '1 _ABBR M'#13#10'1 _FPOST 8' + #252 + #13#10 +
    '1 _FCNTY Kreis'#13#10'1 _FSTAE Land'#13#10'1 _FCTRY DE'#13#10 +
    '1 _GOV G'#$C3#$BC#13#10'1 MAP'#13#10'2 LONG E11'#13#10 +
    '2 LATI N48'#13#10'1 _MAIDENHEAD JN58'#13#10),
    string(Ausgabe(True, False)));
  Ort.Name := '';
  Ort.Abkuerzung := '';
  Ort.PLZ := '';
  Ort.Kreis := '';
  Ort.Bundesland := '';
  Ort.Land := '';
  Ort.GOV := '';
  Ort.Maidenhead := '';
  CheckEquals('0 @P42@ _LOC'#13#10'1 MAP'#13#10'2 LONG E11'#13#10 +
    '2 LATI N48'#13#10, string(Ausgabe(False, False)));
  Ort.Name := 'Ort';
  Ort.Maidenhead := 'JN58';
  CheckEquals('0 @P42@ _LOC'#13#10'1 NAME Ort'#13#10 +
    '1 _MAIDENHEAD JN58'#13#10, string(Ausgabe(False, True)));
end;

procedure THelperTests.TestGedcomEreignisOrtMitKomma;
var
  Dateiname: array[0..MAX_PATH - 1] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
  Ort: TGedcomEreignisOrt;
begin
  Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
    'ahn', 0, Dateiname) <> 0);
  try
    Ort.Kreis := 'Kreis';
    Ort.Bundesland := 'Land';
    Ort.Land := 'DE';
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeGedcomEreignisOrt(Datei, 'Bargen, Asbach', Ort, False);
      SchreibeGedcomEreignisOrt(Datei, 'Testort', Ort, False);
    finally
      CloseFile(Datei);
    end;
    Zeilen := TStringList.Create;
    try
      Zeilen.LoadFromFile(Dateiname);
      CheckEquals('2 PLAC Bargen, Asbach'#13#10 +
        '2 PLAC Testort,Kreis,Land,DE'#13#10, Zeilen.Text);
    finally
      Zeilen.Free;
    end;
  finally
    SysUtils.DeleteFile(Dateiname);
  end;
end;

procedure THelperTests.TestGedcomQuelle;
var
  Quelle: TGedcomExportQuelle;

  function Ausgabe(AUtf8, AVorfahren: Boolean): AnsiString;
  var
    Dateiname: array[0..MAX_PATH - 1] of Char;
    Datei: TextFile;
    Stream: TFileStream;
  begin
    Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Dateiname) <> 0);
    try
      AssignFile(Datei, Dateiname);
      Rewrite(Datei);
      try
        SchreibeGedcomQuelle(Datei, Quelle, AUtf8, AVorfahren);
      finally
        CloseFile(Datei);
      end;
      Stream := TFileStream.Create(Dateiname, fmOpenRead or fmShareDenyNone);
      try
        SetLength(Result, Stream.Size);
        if Stream.Size > 0 then Stream.ReadBuffer(Result[1], Stream.Size);
      finally
        Stream.Free;
      end;
    finally
      SysUtils.DeleteFile(Dateiname);
    end;
  end;

begin
  Quelle.Nummer := 17;
  Quelle.Satznummer := 4;
  Quelle.Titel := 'M' + #252 + 'ller';
  Quelle.Abkuerzung := 'AB';
  Quelle.Ereignis := 'BIRT';
  Quelle.Von := '1900  ';
  Quelle.Bis := '1910';
  Quelle.Standort := 'Ort';
  Quelle.Publikation := 'Verlag';
  Quelle.Bestand := 'Signatur';
  Quelle.Bemerkung := '';
  Quelle.Medium := 'Buch';
  CheckEquals(string('0 @S17@ SOUR'#13#10'1 TITL M'#$C3#$BC'ller'#13#10 +
    '1 ABBR AB'#13#10'1 DATA'#13#10'2 EVEN BIRT'#13#10'3 DATE FROM 1900 TO 1910'#13#10 +
    '3 PLAC Ort'#13#10'1 PUBL Verlag'#13#10 +
    '1 REPO @R17@'#13#10'2 CALN Signatur'#13#10'3 MEDI Buch'#13#10 +
    '0 @R17@ REPO'#13#10'1 NAME Ort'#13#10), string(Ausgabe(True, True)));
  CheckEquals(string('0 @S4@ SOUR'#13#10'1 TITL M' + #252 + 'ller'#13#10 +
    '1 ABBR AB'#13#10'1 DATA'#13#10'2 EVEN BIRT'#13#10'3 DATE FROM 1900   TO 1910'#13#10 +
    '3 PLAC Ort'#13#10'1 PUBL Verlag'#13#10 +
    '1 REPO @R4@'#13#10'2 CALN Signatur'#13#10'3 MEDI Buch'#13#10 +
    '0 @R4@ REPO'#13#10'1 NAME Ort'#13#10), string(Ausgabe(False, False)));
  Quelle.Titel := '';
  Quelle.Abkuerzung := '';
  Quelle.Ereignis := '';
  Quelle.Von := ' ';
  Quelle.Bis := '1910';
  Quelle.Standort := '';
  Quelle.Publikation := '';
  Quelle.Bestand := '';
  Quelle.Medium := '';
  CheckEquals('0 @S4@ SOUR'#13#10'1 DATA'#13#10'2 EVEN'#13#10 +
    '3 DATE  TO 1910'#13#10,
    string(Ausgabe(False, False)));
  Quelle.Bis := ' ';
  CheckEquals('0 @S17@ SOUR'#13#10,
    string(Ausgabe(False, True)));
end;

procedure THelperTests.TestGedcomQuellenBemerkung;

  function Ausgabe(const AText: AnsiString; AUtf8: Boolean): AnsiString;
  var
    Dateiname: array[0..MAX_PATH - 1] of Char;
    Datei: TextFile;
    Stream: TFileStream;
  begin
    Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Dateiname) <> 0);
    try
      AssignFile(Datei, Dateiname);
      Rewrite(Datei);
      try
        SchreibeGedcomQuellenBemerkung(Datei, AText, AUtf8);
      finally
        CloseFile(Datei);
      end;
      Stream := TFileStream.Create(Dateiname, fmOpenRead or fmShareDenyNone);
      try
        SetLength(Result, Stream.Size);
        if Stream.Size > 0 then Stream.ReadBuffer(Result[1], Stream.Size);
      finally
        Stream.Free;
      end;
    finally
      SysUtils.DeleteFile(Dateiname);
    end;
  end;

begin
  CheckEquals('', string(Ausgabe('', False)));
  CheckEquals(string('1 NOTE ' + StringOfChar('a', 245) + #13#10),
    string(Ausgabe(StringOfChar('a', 245), False)));
  CheckEquals(string('1 NOTE ' + StringOfChar('a', 245) + #13#10 +
    '2 CONC '#$C3#$BC#13#10),
    string(Ausgabe(StringOfChar('a', 245) + #252, True)));
  CheckEquals(string('1 NOTE ' + StringOfChar('a', 245) + #13#10 +
    '2 CONC ' + StringOfChar('b', 245) + #13#10),
    string(Ausgabe(StringOfChar('a', 245) + StringOfChar('b', 245), False)));
  CheckEquals(string('1 NOTE ' + StringOfChar('a', 245) + #13#10 +
    '2 CONC ' + StringOfChar('b', 245) + #13#10'2 CONC c'#13#10),
    string(Ausgabe(StringOfChar('a', 245) + StringOfChar('b', 245) + 'c',
      False)));
end;

procedure THelperTests.TestGedcomKommentar;
var
  Zeilen: TStringList;
  Merker, Index: Integer;

  function Ausgabe(AUtf8, AVorfahren: Boolean): AnsiString;
  var
    Dateiname: array[0..MAX_PATH - 1] of Char;
    Datei: TextFile;
    Stream: TFileStream;
  begin
    Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Dateiname) <> 0);
    try
      AssignFile(Datei, Dateiname);
      Rewrite(Datei);
      try
        SchreibeGedcomKommentar(Datei, Zeilen, Merker, Index, AUtf8, AVorfahren);
      finally
        CloseFile(Datei);
      end;
      Stream := TFileStream.Create(Dateiname, fmOpenRead or fmShareDenyNone);
      try
        SetLength(Result, Stream.Size);
        if Stream.Size > 0 then Stream.ReadBuffer(Result[1], Stream.Size);
      finally
        Stream.Free;
      end;
    finally
      SysUtils.DeleteFile(Dateiname);
    end;
  end;

begin
  Zeilen := TStringList.Create;
  try
    Zeilen.Add('M' + #252 + 'ller');
    Zeilen.Add('');
    Zeilen.Add('Ende');
    Merker := 0;
    Index := 99;
    CheckEquals(string('1 NOTE M' + #$C3#$BC + 'ller'#13#10 +
      '2 CONT'#13#10'2 CONT Ende'#13#10), string(Ausgabe(True, True)));
    CheckEquals(0, Merker);
    CheckEquals(3, Index);
    Merker := 1;
    Index := 1;
    CheckEquals(string('2 CONT M' + #252 + 'ller'#13#10 +
      '2 CONT'#13#10'2 CONT Ende'#13#10), string(Ausgabe(False, False)));
    CheckEquals(1, Merker);
    CheckEquals(3, Index);
    Merker := 0;
    Index := 1;
    Check(Pos('1 NOTE ', Ausgabe(False, False)) = 1);
    CheckEquals(1, Merker);
    Zeilen.Clear;
    Merker := 0;
    Index := 1;
    CheckEquals('', string(Ausgabe(False, False)));
    CheckEquals(0, Merker);
    CheckEquals(1, Index);
  finally
    Zeilen.Free;
  end;
end;

procedure THelperTests.TestGedcomPersonZusatzNotizen;
var
  Person: TGedcomExportPerson;
  Merker: Integer;

  function Ausgabe(AUtf8, AVorfahren: Boolean): AnsiString;
  var
    Dateiname: array[0..MAX_PATH - 1] of Char;
    Datei: TextFile;
    Stream: TFileStream;
  begin
    Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Dateiname) <> 0);
    try
      AssignFile(Datei, Dateiname);
      Rewrite(Datei);
      try
        SchreibeGedcomPersonZusatzNotizen(Datei, Person, Merker, AUtf8, AVorfahren);
      finally
        CloseFile(Datei);
      end;
      Stream := TFileStream.Create(Dateiname, fmOpenRead or fmShareDenyNone);
      try
        SetLength(Result, Stream.Size);
        if Stream.Size > 0 then Stream.ReadBuffer(Result[1], Stream.Size);
      finally
        Stream.Free;
      end;
    finally
      SysUtils.DeleteFile(Dateiname);
    end;
  end;

begin
  Person.Namex := 'M' + #252 + 'ller';
  Person.Lebt := 'j';
  Merker := 0;
  CheckEquals(string('1 NOTE Schrw.: M' + #$C3#$BC + 'ller'#13#10 +
    '2 CONT lebt: j'#13#10), string(Ausgabe(True, True)));
  CheckEquals(1, Merker);
  Person.Namex := '';
  Person.Lebt := ' j ';
  Merker := 0;
  CheckEquals('1 NOTE lebt:  j '#13#10, string(Ausgabe(False, True)));
  CheckEquals(1, Merker);
  Merker := 0;
  CheckEquals('1 NOTE lebt:  j '#13#10, string(Ausgabe(False, False)));
  CheckEquals(1, Merker);
  Person.Lebt := 'n';
  Merker := 0;
  CheckEquals('', string(Ausgabe(False, True)));
  CheckEquals(0, Merker);
  Merker := 0;
  CheckEquals('', string(Ausgabe(False, False)));
  CheckEquals(0, Merker);
  Person.Namex := 'Alt';
  Person.Lebt := '';
  Merker := 1;
  CheckEquals('2 CONT Schrw.: Alt'#13#10, string(Ausgabe(False, False)));
  CheckEquals(1, Merker);
end;

procedure THelperTests.TestGedcomPerson;
var
  Person: TGedcomExportPerson;
  AusgabeText: AnsiString;

  function Ausgabe(AUtf8, AVorfahren: Boolean): AnsiString;
  var
    Dateiname: array[0..MAX_PATH - 1] of Char;
    Datei: TextFile;
    Stream: TFileStream;
  begin
    Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Dateiname) <> 0);
    try
      AssignFile(Datei, Dateiname);
      Rewrite(Datei);
      try
        SchreibeGedcomPersonKennung(Datei, 42);
        SchreibeGedcomPersonFelder(Datei, Person, AUtf8, AVorfahren);
      finally
        CloseFile(Datei);
      end;
      Stream := TFileStream.Create(Dateiname, fmOpenRead or fmShareDenyNone);
      try
        SetLength(Result, Stream.Size);
        if Stream.Size > 0 then Stream.ReadBuffer(Result[1], Stream.Size);
      finally
        Stream.Free;
      end;
    finally
      SysUtils.DeleteFile(Dateiname);
    end;
  end;

begin
  Person.Vornamen := '  !Ada';
  Person.Name := ' M' + #252 + 'ller ';
  Person.Namex := 'N' + #228 + ' marr. Meier, Muster';
  Person.Rufname := 'R' + #252;
  Person.Hausname := 'H' + #246;
  Person.Geschlecht := 'w';
  Person.Beruf := 'B' + #252;
  Person.Religion := 'R' + #252;
  Person.ID := '123';
  CheckEquals(string('0 @I42@ INDI'#13#10'1 NAME Ada /M' + #$C3#$BC +
    'ller/'#13#10'2 _RUFNAME R' + #$C3#$BC + #13#10 +
    '1 NAME /N' + #$C3#$A4 + '/'#13#10'2 TYPE aka'#13#10 +
    '1 NAME Ada /Meier/'#13#10'2 TYPE married'#13#10 +
    '1 NAME Ada /Muster/'#13#10'2 TYPE married'#13#10 +
    '1 PROP H' + #$C3#$B6 + #13#10'1 SEX F'#13#10'1 OCCU B' + #$C3#$BC +
    #13#10'1 RELI R' + #$C3#$BC + #13#10'1 IDNO 123'#13#10),
    string(Ausgabe(True, True)));
  AusgabeText := Ausgabe(False, False);
  Check(Pos('1 NAME !Aa /M' + #252 + 'ller/'#13#10, AusgabeText) > 0);
  Check(Pos('1 OCCU B' + #252 + #13#10, AusgabeText) > 0);
  Person.Geschlecht := 'x';
  Check(Pos('1 SEX U'#13#10, Ausgabe(False, False)) > 0);
  Person.Geschlecht := '';
  Check(Pos('1 SEX U'#13#10, Ausgabe(False, True)) > 0);
  Person.Geschlecht := '?';
  Check(Pos('1 SEX ', Ausgabe(False, True)) = 0);
end;

procedure THelperTests.TestGedcomExportVornamen;
begin
  CheckEquals('Max Franz', GedcomVornamenNormalisieren('Max, Franz'));
  CheckEquals('Max Franz', GedcomVornamenNormalisieren(' Max ,  Franz '));
  CheckEquals('Max Franz', GedcomVornamenNormalisieren(',Max,, Franz,'));
  CheckEquals('', GedcomVornamenNormalisieren(', , '));
  CheckEquals('Max  Franz', GedcomVornamenNormalisieren('Max  Franz'));
  CheckEquals('Maria Sabina', GedcomVornamenNormalisieren('Maria /Sabina'));
  CheckEquals('Maria Rosina Sabina verh Pfeiffenberger',
    string(GedcomExportVornamen('Maria Rosina /Sabina verh Pfeiffenberger', True)));
  CheckEquals('Max Franz', string(GedcomExportVornamen(' Max, Franz ', True)));
  CheckEquals('Max Franz', string(GedcomExportVornamen('Max ,  Franz', False)));
  CheckEquals('Ada', string(GedcomExportVornamen('  !Ada', True)));
  CheckEquals('!Aa', string(GedcomExportVornamen('  !Ada', False)));
end;

procedure THelperTests.TestGedcomExportNameUndSonderzeichen;
var
  Feld: string;
  Zeichen: Char;
  Position: Integer;
begin
  CheckEquals('M' + #252 + 'ller Meier',
    string(GedcomExportName('M' + #252 + 'ller/Meier')));
  CheckEquals('Bargen, Asbach', string(GedcomExportName('Bargen, Asbach')));
  Check(not GedcomNamensSonderzeichen('M' + #252 + 'ller', 'Max', '/',
    Feld, Zeichen, Position));
  Check(GedcomNamensSonderzeichen('M' + #252 + 'ller',
    'Maria Rosina /Sabina verh Pfeiffenberger', '/',
    Feld, Zeichen, Position));
  CheckEquals('Vorname', Feld);
  CheckEquals('/', Zeichen);
  CheckEquals(14, Position, 'Erstes Vorkommen im Vornamen');
  Check(GedcomNamensSonderzeichen('A/B', 'Max', '/', Feld, Zeichen, Position));
  CheckEquals('Name', Feld);
  CheckEquals('/', Zeichen);
  CheckEquals(2, Position);
  Check(GedcomNamensSonderzeichen('A,B', 'Max, Franz', ',/',
    Feld, Zeichen, Position));
  CheckEquals('Name', Feld);
  CheckEquals(',', Zeichen);
  CheckEquals(2, Position);
end;

procedure THelperTests.TestGedcomKopf;
var
  AnsiFlag, Utf8Flag, WeiteresFlag: Integer;
  Heute, Datum, FesterRest: AnsiString;

  function Ausgabe(AAnsi, AUtf8, AUnicode: Boolean): AnsiString;
  var
    Dateiname: array[0..MAX_PATH - 1] of Char;
    Datei: TextFile;
    Stream: TFileStream;
  begin
    Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Dateiname) <> 0);
    try
      AssignFile(Datei, Dateiname);
      Rewrite(Datei);
      try
        AnsiFlag := 9;
        Utf8Flag := 9;
        WeiteresFlag := 9;
        SchreibeGedcomKopf(Datei, 'C:\Beispiel\M' + #252 + 'ller.ged',
          AAnsi, AUtf8, AUnicode, AnsiFlag, Utf8Flag, WeiteresFlag);
      finally
        CloseFile(Datei);
      end;
      Stream := TFileStream.Create(Dateiname, fmOpenRead or fmShareDenyNone);
      try
        SetLength(Result, Stream.Size);
        if Stream.Size > 0 then Stream.ReadBuffer(Result[1], Stream.Size);
      finally
        Stream.Free;
      end;
    finally
      SysUtils.DeleteFile(Dateiname);
    end;
  end;

begin
  Heute := DateToStr(Date);
  Datum := '1 DATE ' + GedcomDatum(Copy(Heute, 1, 2),
    Copy(Heute, 4, 2), Copy(Heute, 7, 4)) + #13#10;
  FesterRest := '1 SUBM @S0@'#13#10'1 GEDC'#13#10'2 VERS 5.5.1'#13#10 +
    '2 FORM LINEAGE-LINKED'#13#10'1 PLAC'#13#10 +
    '2 FORM place, county, state, country'#13#10;
  CheckEquals(string('0 HEAD'#13#10'1 CHAR ANSI'#13#10 +
    '1 SOUR AHNENWIN'#13#10'2 VERS 5.1'#13#10'1 DEST OTHER'#13#10 +
    Datum + '1 FILE M' + #252 + 'ller.ged'#13#10 + FesterRest),
    string(Ausgabe(True, False, False)));
  CheckEquals(1, AnsiFlag);
  CheckEquals(0, Utf8Flag);
  CheckEquals(0, WeiteresFlag);
  CheckEquals(string(#$EF#$BB#$BF'0 HEAD'#13#10'1 CHAR UTF-8'#13#10 +
    '1 SOUR AHNENWIN'#13#10'2 VERS 5.1'#13#10'1 DEST OTHER'#13#10 +
    Datum + '1 FILE M' + #$C3#$BC + 'ller.ged'#13#10 + FesterRest),
    string(Ausgabe(False, True, False)));
  CheckEquals(0, AnsiFlag);
  CheckEquals(1, Utf8Flag);
  CheckEquals(0, WeiteresFlag);
  CheckEquals(string('0 HEAD'#13#10'1 CHAR Unicode'#13#10 +
    '1 SOUR AHNENWIN'#13#10'2 VERS 5.1'#13#10'1 DEST OTHER'#13#10 +
    Datum + '1 FILE M' + #$C3#$BC + 'ller.ged'#13#10 + FesterRest),
    string(Ausgabe(False, False, True)));
  CheckEquals(1, Utf8Flag);
  CheckEquals(string(#$EF#$BB#$BF'0 HEAD'#13#10'1 CHAR ANSI'#13#10 +
    '1 SOUR AHNENWIN'#13#10'2 VERS 5.1'#13#10'1 DEST OTHER'#13#10 +
    Datum + '1 FILE M' + #252 + 'ller.ged'#13#10 + FesterRest),
    string(Ausgabe(True, True, False)));
  CheckEquals(1, AnsiFlag);
  CheckEquals(0, Utf8Flag);
  CheckEquals(string('0 HEAD'#13#10 +
    '1 SOUR AHNENWIN'#13#10'2 VERS 5.1'#13#10'1 DEST OTHER'#13#10 +
    Datum + '1 FILE M' + #252 + 'ller.ged'#13#10 + FesterRest),
    string(Ausgabe(False, False, False)));
  CheckEquals(0, AnsiFlag);
  CheckEquals(0, Utf8Flag);
end;

procedure THelperTests.TestGedcomAbsender;
var
  Absender: TGedcomAbsender;
  Basis: AnsiString;

  function Ausgabe(AUtf8: Boolean): AnsiString;
  var
    Dateiname: array[0..MAX_PATH - 1] of Char;
    Datei: TextFile;
    Stream: TFileStream;
  begin
    Check(Windows.GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Dateiname) <> 0);
    try
      AssignFile(Datei, Dateiname);
      Rewrite(Datei);
      try
        SchreibeGedcomAbsender(Datei, Absender, AUtf8);
      finally
        CloseFile(Datei);
      end;
      Stream := TFileStream.Create(Dateiname, fmOpenRead or fmShareDenyNone);
      try
        SetLength(Result, Stream.Size);
        if Stream.Size > 0 then Stream.ReadBuffer(Result[1], Stream.Size);
      finally
        Stream.Free;
      end;
    finally
      SysUtils.DeleteFile(Dateiname);
    end;
  end;

begin
  Absender.Name := ' M' + #252 + 'ller ';
  Absender.Vorname := 'Ada';
  Absender.PLZ := '12345';
  Absender.Ort := 'Bonn';
  Absender.Telefon := ' ';
  Absender.Email := 'a@example.test';
  Basis := '1 LANG German'#13#10'0 @S0@ SUBM'#13#10'1 NAME M';
  CheckEquals(string(Basis + #252 + 'ller Ada'#13#10'1 ADDR M' + #252 +
    'ller Ada'#13#10'2 ADR1  M' + #252 + 'ller '#13#10'2 ADR2 Ada'#13#10 +
    '2 POST 12345'#13#10'2 CITY Bonn'#13#10 +
    '1 EMAIL a@example.test'#13#10), string(Ausgabe(False)));
  CheckEquals(string(Basis + #$C3#$BC + 'ller Ada'#13#10'1 ADDR M' + #$C3#$BC +
    'ller Ada'#13#10'2 ADR1  M' + #$C3#$BC + 'ller '#13#10'2 ADR2 Ada'#13#10 +
    '2 POST 12345'#13#10'2 CITY Bonn'#13#10 +
    '1 EMAIL a@example.test'#13#10), string(Ausgabe(True)));
  Absender.Telefon := '+49';
  Absender.Email := ' ';
  CheckEquals(string(Basis + #252 + 'ller Ada'#13#10'1 ADDR M' + #252 +
    'ller Ada'#13#10'2 ADR1  M' + #252 + 'ller '#13#10'2 ADR2 Ada'#13#10 +
    '2 POST 12345'#13#10'2 CITY Bonn'#13#10'1 PHON +49'#13#10),
    string(Ausgabe(False)));
  Absender.Name := ' ';
  CheckEquals('1 LANG German'#13#10'0 @S0@ SUBM'#13#10 +
    '1 NAME UNKNOWN'#13#10, string(Ausgabe(True)));
end;

procedure THelperTests.TestGedcomFamilienAuswahlUndPaare;
var
  Paare: AnsiString;
begin
  Check(GedcomPersonGewaehlt('000001*000002*', '000002'));
  Check(not GedcomPersonGewaehlt('000001*000002*', '000003'));
  Check(not GedcomPersonGewaehlt('000001', '000001'));
  Paare := '';
  Check(GedcomPaarNeu(Paare, 1, 2));
  CheckEquals('*000001*000002', string(Paare));
  Check(not GedcomPaarNeu(Paare, 1, 2));
  Check(not GedcomPaarNeu(Paare, 2, 1));
  Check(GedcomPaarNeu(Paare, 1, 3));
  CheckEquals('*000001*000002*000001*000003', string(Paare));
end;

type
  TOFBLebensProbe = class
    Personen: array[1..2] of TOFBLebensPerson;
    Vorbereitet, Gelesen, Ortsaufrufe: Integer;
    procedure Vorbereiten;
    procedure Lesen(ANummer: Integer; out APerson: TOFBLebensPerson);
    function Verweis(ANummer: Integer; var AAlterIndex: AnsiString;
      out AVerweis: Integer): Boolean;
    function Ort(const AOrt: AnsiString; out AAbkuerzung: AnsiString;
      out ADatensatz: Integer): Boolean;
  end;

procedure TOFBLebensProbe.Vorbereiten;
begin
  Inc(Vorbereitet);
end;

procedure TOFBLebensProbe.Lesen(ANummer: Integer; out APerson: TOFBLebensPerson);
begin
  Inc(Gelesen);
  APerson := Personen[ANummer];
end;

function TOFBLebensProbe.Verweis(ANummer: Integer; var AAlterIndex: AnsiString;
  out AVerweis: Integer): Boolean;
begin
  AAlterIndex := 'na';
  Result := ANummer = 2;
  if Result then AVerweis := 7;
end;

function TOFBLebensProbe.Ort(const AOrt: AnsiString; out AAbkuerzung: AnsiString;
  out ADatensatz: Integer): Boolean;
begin
  Inc(Ortsaufrufe);
  Result := AOrt = 'Bonn';
  AAbkuerzung := 'BN';
  ADatensatz := 42;
end;

procedure THelperTests.TestOFBLebenslinien;
var
  Probe: TOFBLebensProbe;
  Optionen: TOFBLebensOptionen;
  Namen, Orte: TStringList;
  AlterIndex, Ortstext, Ortsverweise, Ergebnis: AnsiString;
begin
  Probe := TOFBLebensProbe.Create;
  Namen := TStringList.Create;
  Orte := TStringList.Create;
  try
    Probe.Personen[1].Nummer := 1;
    Probe.Personen[1].Name := 'Muster';
    Probe.Personen[1].Vornamen := 'Anna';
    Probe.Personen[1].Religion := 'ev';
    Probe.Personen[1].Beruf := 'Lehrerin';
    Probe.Personen[1].Hausname := 'Haus';
    Probe.Personen[1].Gebjahr := '1900';
    Probe.Personen[1].Gebort := 'Bonn';
    Probe.Personen[1].Taufpat := 'Patin';
    Probe.Personen[1].Stjahr := '1970';
    Probe.Personen[2].Nummer := 2;
    Probe.Personen[2].Name := 'Meyer';
    Probe.Personen[2].Vornamen := 'Bob';
    Optionen.MitVorname := True;
    Optionen.MitGeburtsjahr := True;
    Optionen.MitReligion := True;
    Optionen.MitBeruf := True;
    Optionen.MitOrten := True;
    Optionen.MitTaufpaten := True;
    Ortstext := 'Start';
    Ortsverweise := '';
    ErzeugeOFBLebenslinien('000001*000002*', 9, Optionen, Namen, Orte,
      AlterIndex, Ortstext, Ortsverweise, Ergebnis, Probe.Vorbereiten,
      Probe.Lesen, Probe.Verweis, Probe.Ort);
    CheckEquals('Muster Anna, ev, Lehrerin Haus * 1900 (TP: Patin) + 1970 Meyer Bob [7]',
      string(Ergebnis));
    CheckEquals(1, Probe.Vorbereitet);
    CheckEquals(2, Probe.Gelesen);
    CheckEquals(1, Probe.Ortsaufrufe);
    CheckEquals('na', string(AlterIndex));
    CheckEquals('Start BN', string(Ortstext));
    CheckEquals('000042*', string(Ortsverweise));
    CheckEquals(2, Namen.Count);
    CheckEquals('Muster Anna * 1900     1', Namen[0]);
    CheckEquals('Meyer Bob *      2', Namen[1]);
    CheckEquals(2, Orte.Count);
    CheckEquals('Bonn     9', Orte[0]);
    CheckEquals('     9', Orte[1]);

    Namen.Clear;
    Orte.Clear;
    Optionen.MitOrten := False;
    Optionen.MitVorname := False;
    Optionen.MitReligion := False;
    Optionen.MitBeruf := False;
    Optionen.MitTaufpaten := False;
    Probe.Personen[1].Gebjahr := '';
    Probe.Personen[1].Gebort := '';
    Probe.Personen[1].Taufjahr := '1901';
    Probe.Personen[1].Taufort := 'Bonn';
    Probe.Personen[1].Stjahr := '';
    ErzeugeOFBLebenslinien('000001*', 9, Optionen, Namen, Orte,
      AlterIndex, Ortstext, Ortsverweise, Ergebnis, Probe.Vorbereiten,
      Probe.Lesen, Probe.Verweis, Probe.Ort);
    CheckEquals('Muster Anna ~ 1901', string(Ergebnis));
    CheckEquals('Muster     1', Namen[0]);
    CheckEquals('Bonn     9', Orte[0]);
    CheckEquals(1, Probe.Ortsaufrufe);
    ErzeugeOFBLebenslinien(' ', 9, Optionen, Namen, Orte,
      AlterIndex, Ortstext, Ortsverweise, Ergebnis, Probe.Vorbereiten,
      Probe.Lesen, Probe.Verweis, Probe.Ort);
    CheckEquals('', string(Ergebnis));
    CheckEquals(2, Probe.Vorbereitet);
  finally
    Orte.Free;
    Namen.Free;
    Probe.Free;
  end;
end;

procedure THelperTests.TestOFBRegisterName;
begin
  CheckEquals('', string(OFBRegisterName(' ', 'Max', '1900', True, True, 1)));
  CheckEquals('Test     2', string(OFBRegisterName('Test', 'Max', '1900',
    False, True, 2)));
  CheckEquals('Test Max     2', string(OFBRegisterName('Test', 'Max', '1900',
    True, False, 2)));
  CheckEquals('Test Max * 1900     2', string(OFBRegisterName('Test', 'Max',
    '1900', True, True, 2)));
  CheckEquals(' Test  *      2', string(OFBRegisterName(' Test', '', '',
    True, True, 2)));
  CheckEquals('Test Max     2', string(OFBRegisterPerson('Test', 'Max', ' ',
    True, True, False, 2)));
  CheckEquals('Test Max     2', string(OFBRegisterPerson('Test', 'Max',
    #9'1900', True, True, False, 2)));
  CheckEquals('Test Max * '#9'1900     2', string(OFBRegisterPerson('Test', 'Max',
    #9'1900', True, True, True, 2)));
  CheckEquals('Test     2', string(OFBRegisterPerson('Test', 'Max', '1900',
    False, True, True, 2)));
end;

procedure THelperTests.TestZahlRechts6;
begin
  CheckEquals('     0', string(ZahlRechts6(0)));
  CheckEquals('   -12', string(ZahlRechts6(-12)));
  CheckEquals('123456', string(ZahlRechts6(123456)));
  CheckEquals('234567', string(ZahlRechts6(1234567)));
end;

procedure THelperTests.TestRegisterEintrag;
var
  Name, Zusatz: AnsiString;
begin
  Check(RegisterEintrag('NN'#15'1', '', True, Name, Zusatz) = raIgnorieren);
  Check(RegisterEintrag('NN'#15'1', '', False, Name, Zusatz) = raNeu);
  Check(RegisterEintrag('Ohne Trenner', '', False, Name, Zusatz) = raIgnorieren);
  Check(RegisterEintrag('Name'#15'  ', '', True, Name, Zusatz) = raNurNameMerken);
  Check(RegisterEintrag('Name'#15' x ', 'Name', True, Name, Zusatz) = raAnhaengen);
  CheckEquals('Name', string(Name));
  CheckEquals('x', string(Zusatz));
  Check(RegisterEintrag('Name'#15, '', False, Name, Zusatz) = raNeu);
end;

procedure THelperTests.TestAdressenExportZeile;
var
  Person: TAdressenExportPerson;
begin
  Person.Geschlecht := 'm';
  Person.Vornamen := 'Max';
  Person.Name := 'Test';
  Person.Adresse1 := 'Weg 1';
  Person.Adresse2 := '';
  Person.PLZ := '12345';
  Person.Ort := 'Ort';
  Person.Zusatz := 'Zusatz';
  CheckEquals('Herr'#9'Herrn'#9'Max'#9'Test'#9'Weg 1'#9#9'12345'#9'Ort'#9'Zusatz',
    string(AdressenExportZeile(Person)));
  Person.Geschlecht := 'W';
  CheckEquals('Frau'#9'Frau'#9'Max'#9'Test'#9'Weg 1'#9#9'12345'#9'Ort'#9'Zusatz',
    string(AdressenExportZeile(Person)));
  Person.Geschlecht := 'X';
  CheckEquals(#9#9'Max'#9'Test'#9'Weg 1'#9#9'12345'#9'Ort'#9'Zusatz',
    string(AdressenExportZeile(Person)));
end;

type
  TOFBOrtProbe = class
    Anzahl: Integer;
    Gefunden: Boolean;
    Abkuerzung: AnsiString;
    function Lesen(const AOrt: AnsiString; out AAbkuerzung: AnsiString;
      out ADatensatz: Integer): Boolean;
  end;

function TOFBOrtProbe.Lesen(const AOrt: AnsiString;
  out AAbkuerzung: AnsiString; out ADatensatz: Integer): Boolean;
begin
  Inc(Anzahl);
  Result := Gefunden;
  AAbkuerzung := Abkuerzung;
  ADatensatz := 42;
end;

procedure THelperTests.TestOFBOrtFormatierung;
var
  Probe: TOFBOrtProbe;
  Text, Ergebnis: AnsiString;
begin
  Probe := TOFBOrtProbe.Create;
  try
    Text := 'Start';
    Ergebnis := 'alt';
    ErgaenzeOFBOrt(' ', Text, Ergebnis, Probe.Lesen);
    CheckEquals(0, Probe.Anzahl);
    CheckEquals('', string(Ergebnis));
    ErgaenzeOFBOrt('Fehlt', Text, Ergebnis, Probe.Lesen);
    CheckEquals('Start', string(Text));
    CheckEquals('', string(Ergebnis));
    Probe.Gefunden := True;
    ErgaenzeOFBOrt('Ort', Text, Ergebnis, Probe.Lesen);
    CheckEquals('Start Ort', string(Text));
    CheckEquals('', string(Ergebnis));
    Probe.Abkuerzung := ' Abk ';
    ErgaenzeOFBOrt('Ort', Text, Ergebnis, Probe.Lesen);
    CheckEquals('Start Ort Abk', string(Text));
    CheckEquals('000042*', string(Ergebnis));
  finally
    Probe.Free;
  end;
end;

procedure THelperTests.TestOFBDatumNormalisieren;
var
  Wert: AnsiString;
begin
  OFBDatumNormalisieren('..', Wert);
  CheckEquals('', string(Wert));
  OFBDatumNormalisieren('  ', Wert);
  CheckEquals('  ', string(Wert));
  OFBDatumNormalisieren('HK 1234567', Wert);
  CheckEquals('HK 1234567', string(Wert));
  OFBDatumNormalisieren('vo.r.1900', Wert);
  CheckEquals('vor 1900', string(Wert));
  OFBDatumNormalisieren('na.ch.1900', Wert);
  CheckEquals('nach 1900', string(Wert));
  OFBDatumNormalisieren('..1900', Wert);
  CheckEquals('1900', string(Wert));
  OFBDatumNormalisieren('ca..1900', Wert);
  CheckEquals('ca 1900', string(Wert));
  Wert := '..1900';
  OFBDatumNormalisieren(Wert, Wert);
  CheckEquals('1900', string(Wert));
end;

procedure THelperTests.TestAhnenSoundex;
var
  Wert: AnsiString;
begin
  AhnenSoundex('', Wert);
  CheckEquals('', string(Wert));
  AhnenSoundex('Miller', Wert);
  CheckEquals('M476', string(Wert));
  AhnenSoundex('Schmidt', Wert);
  CheckEquals('S275', string(Wert));
  AhnenSoundex('AAAA', Wert);
  CheckEquals('A000', string(Wert));
end;

procedure THelperTests.TestRoemischeZahl;
var
  Text: AnsiString;
begin
  RoemischeZahl(0, Text);
  CheckEquals(' ', string(Text));
  RoemischeZahl(4, Text);
  CheckEquals('IV', string(Text));
  RoemischeZahl(39, Text);
  CheckEquals('XXXIX', string(Text));
  RoemischeZahl(49, Text);
  CheckEquals('IL', string(Text));
  RoemischeZahl(60, Text);
  CheckEquals('LX', string(Text));
  RoemischeZahl(61, Text);
  CheckEquals('LX', string(Text));
  RoemischeZahl(-1, Text);
  CheckEquals('LX', string(Text));
end;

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

procedure THelperTests.TestGedcomImportModifikatoren;
const
  Quelle: array[0..4] of string = ('BEF', 'AFT', 'ABT', 'CAL', 'EST');
  Kuerzel: array[0..4] of string = ('vo', 'na', 'um', 'er', 'gs');
var
  I: Integer;
  Tag, Monat, Jahr: string;
  Verlust: Boolean;
begin
  for I := 0 to 4 do
  begin
    Check(GedcomDatumAufteilen(Quelle[I] + ' 21 MAR 1971',
      Tag, Monat, Jahr, Verlust), Quelle[I]);
    CheckEquals(Kuerzel[I], Tag);
    CheckEquals('03', Monat);
    CheckEquals('1971', Jahr);
    Check(Verlust, Quelle[I] + ': Tag muss als Verlust erkannt werden');
    CheckEquals(Quelle[I] + ' MAR 1971', string(GedcomDatum(Tag, Monat, Jahr)));
    Check(GedcomDatumAufteilen(Quelle[I] + ' 1971',
      Tag, Monat, Jahr, Verlust), Quelle[I]);
    Check(not Verlust);
    CheckEquals(Quelle[I] + ' 1971', string(GedcomDatum(Tag, Monat, Jahr)));
  end;
end;

procedure THelperTests.TestGedcomImportTeilUndUnbekannteDaten;
const
  Ungueltig: array[0..12] of string = ('BET 1900', 'BET 1900 AND',
    'FROM 1900 TO', 'FROM TO 1901', 'BET ABT 1900 AND 1901',
    'FROM 1900 TO 31 FEB 1901', 'FROM FROM 1900', 'TO 1965',
    'INT 24 OCT 1794 (3. Brumaire III)', '@#DJULIAN@ 1 JAN 1700',
    'ABT 29 FEB 1900', 'ABT', 'ABT 12345');
var
  I: Integer;
  Tag, Monat, Jahr: string;
  Verlust: Boolean;
begin
  Check(GedcomDatumAufteilen('29 FEB 2000', Tag, Monat, Jahr, Verlust));
  CheckEquals('29', Tag);
  CheckEquals('02', Monat);
  CheckEquals('2000', Jahr);
  Check(not Verlust);
  Check(GedcomDatumAufteilen('oct 1936', Tag, Monat, Jahr, Verlust));
  CheckEquals('', Tag);
  CheckEquals('10', Monat);
  CheckEquals('1936', Jahr);
  Check(GedcomDatumAufteilen('900', Tag, Monat, Jahr, Verlust));
  CheckEquals('', Tag);
  CheckEquals('', Monat);
  CheckEquals('900', Jahr);
  for I := 0 to High(Ungueltig) do
  begin
    Check(not GedcomDatumAufteilen(Ungueltig[I], Tag, Monat, Jahr, Verlust),
      Ungueltig[I]);
    CheckEquals('', Tag, Ungueltig[I]);
    CheckEquals('', Monat, Ungueltig[I]);
    CheckEquals('', Jahr, Ungueltig[I]);
  end;
end;

procedure THelperTests.TestGedcomImportZeitraeume;
var
  Tag, Monat, Jahr: string;
  OriginalSichern: Boolean;
begin
  Check(GedcomDatumAufteilen('FROM APR 1958 TO MAR 1961',
    Tag, Monat, Jahr, OriginalSichern));
  CheckEquals('ab', Tag);
  CheckEquals('04', Monat);
  CheckEquals('1958', Jahr);
  Check(OriginalSichern);
  CheckEquals('FROM APR 1958', string(GedcomDatum(Tag, Monat, Jahr)));
  Check(GedcomDatumAufteilen('from 3 oct 1990',
    Tag, Monat, Jahr, OriginalSichern));
  CheckEquals('ab', Tag);
  CheckEquals('10', Monat);
  CheckEquals('1990', Jahr);
  Check(OriginalSichern);
  Check(GedcomDatumAufteilen('FROM 1965', Tag, Monat, Jahr, OriginalSichern));
  CheckEquals('ab', Tag);
  CheckEquals('', Monat);
  CheckEquals('1965', Jahr);
  Check(OriginalSichern);
  CheckEquals('FROM 1965', string(GedcomDatum(Tag, Monat, Jahr)));
  Check(GedcomDatumAufteilen('BET 1 APR 1961 AND MAR 1964',
    Tag, Monat, Jahr, OriginalSichern));
  CheckEquals('na', Tag);
  CheckEquals('04', Monat);
  CheckEquals('1961', Jahr);
  Check(OriginalSichern);
  CheckEquals('AFT APR 1961', string(GedcomDatum(Tag, Monat, Jahr)));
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
