unit TestViewModel;

interface

uses
  TestFramework, SysUtils, Classes, Windows, Graphics, AHNGlobals, AHNListenParameterVM, AHNFamiliengrafikVM, AHNVerwandtschaftsgrafikVM, AHNBrowserOsternVM,
  AHNWinModel, AHNErgebnislisteVM, AHNFamilienMenueVM, AHNListenfilter,
  AHNFamilienVerknuepfungVertrag, AHNVorfahrenVertrag,
  AHNVerwandtschaftsLayout, AHNVerwandtschaftsFormat,
  AHNVerwandtschaftsTextModell, AHNGrafikTextumbruch, AHNVerwandtschaftsLinien,
  AHNVerwandtschaftsPruefung, AHNVerwandtschaftsRaster,
  AHNGrafikPersonenQuelle, AHNNachfahrenZeichnen, AHNVorfahrenZeichnen,
  AHNGrafikTextQuelle, AHNGrafikTextVorbereitung, AHNVorfahrenGrafikQuelle,
  AHNVorfahrenGrafikModell, AHNNachfahrenGrafikQuelle, AHNNachfahrenGrafikModell,
  AHNVorfahrenSpiegelQuelle, AHNVorfahrenSpiegelModell,
  AHNNachfahrenSpiegelQuelle, AHNNachfahrenSpiegelModell,
  AHNGrafikVorbereitungModell, AHNGrafikVorbereitungDienst, AHNGrafikErmittlungDienst,
  AHNGrafikZeichnenSitzung, AHNGrafikLayoutSitzung, AHNGrafikErmittlungSitzung,
  AHNGrafikAltzustand, AHNGrafikSpiegelSitzung, AHNGrafikExportDienst,
  AHNFaecherQuelle, AHNFaecherModell, AHNFaecherZeichnen;

type
  TTestFaecherQuelle = class(TFaecherQuelle)
  public
    procedure Oeffne; override;
    function LesePerson(ANummer: Integer;
      out APerson: TFaecherPerson): Boolean; override;
  end;

  TTestNachfahrenSpiegelQuelle = class(TNachfahrenSpiegelQuelle)
  public
    Aktuell, FehlerBei: Integer;
    Geschlossen: Boolean;
    procedure Oeffne(ANummer: Integer); override;
    function LesePerson(ANummer: Integer): TGrafikPersonStammdaten; override;
    function LeseVerbindungen(ANummer: Integer): TNachfSpiegelVerbindungen; override;
    function LeseKinder(ANummer: Integer;
      const AGeschlecht: AnsiString): TGrafikKinder; override;
    procedure Schliesse(ANummer: Integer); override;
  end;

  TTestVorfahrenSpiegelQuelle = class(TVorfahrenSpiegelQuelle)
  public
    Aktuell, FehlerBei: Integer;
    procedure Oeffne(ANummer: Integer); override;
    function LesePerson(ANummer: Integer): TSpiegelPerson; override;
    function LeseVerbindung(ANummer, APartner: Integer;
      out AVerbindung: TSpiegelVerbindung): Boolean; override;
    procedure Positioniere(ANummer: Integer); override;
  end;

  TTestNachfahrenGrafikQuelle = class(TNachfahrenGrafikQuelle)
  public
    Aktuell, Verbindung: Integer;
    function PruefeStart(ANummer, AJahresfilter: Integer): Boolean; override;
    procedure Standardindex; override;
    function Positioniere(ANummer: Integer): Boolean; override;
    function AktuellePerson: TGrafikPersonStammdaten; override;
    function StarteVerbindungen(ANummer: Integer): Boolean; override;
    function VerbindungAktiv(ANummer: Integer): Boolean; override;
    function Partnernummer: Integer; override;
    procedure NaechsteVerbindung; override;
    function KinderZuPartner(ANummer: Integer;
      const APartnerGeschlecht: AnsiString): TGrafikKinder; override;
    function DirekteKinder(ANummer: Integer): TGrafikKindListe; override;
    function Bildpfad(ANummer: Integer): AnsiString; override;
  end;

  TTestVorfahrenGrafikQuelle = class(TVorfahrenGrafikQuelle)
  public
    Aktuell: Integer;
    FehlerBeiOeffnen: Boolean;
    Aufrufe: TStringList;
    procedure Oeffne; override;
    procedure Positioniere(ANummer: Integer); override;
    function AktuellePerson: TGrafikPersonStammdaten; override;
    function Bildpfad(ANummer: Integer): AnsiString; override;
  end;

  TTestGrafikTextQuelle = class(TGrafikTextQuelle)
  public
    Aufrufe: TStringList;
    Aktuell: Integer;
    TextZeile: AnsiString;
    procedure Standardindex; override;
    procedure Positioniere(ANummer: Integer); override;
    procedure ErstelleTexte(APartner: Integer; const AModus: AnsiString;
      AReligion, ABeruf, AHausname: Boolean; AZeilen: TStrings); override;
  end;

  TTestGrafikPersonenQuelle = class(TGrafikPersonenQuelle)
  public
    Positionen: TStringList;
    procedure Positioniere(ANummer: Integer); override;
    function Name: AnsiString; override;
    function Vornamen: AnsiString; override;
  end;

  TTestVerwandtschaftsQuelle = class(TVerwandtschaftsQuelle)
  public
    procedure Oeffne; override;
    function SuchePerson(ANummer: Integer;
      out APerson: TVerwandtschaftPerson): Boolean; override;
    function SucheVerbindungen(ANummer: Integer): Boolean; override;
    function VerbindungVerfuegbar: Boolean; override;
    function VerbindungsPerson: Integer; override;
    function VerbindungsPartner: Integer; override;
    procedure NaechsteVerbindung; override;
  end;

  TViewModelTests = class(TTestCase)
  private
    FVM: TForm19ViewModel;
    function LeseTestEltern(ANummer: Integer;
      out AVater, AMutter: Integer): Boolean;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestFilterText;
    procedure TestFormatierteNummer;
    procedure TestDatumsZeile;
    procedure TestNamensZeile;
    procedure TestNamensZeileVersalien;
    procedure TestListenArtAlphabetisch;
    procedure TestListenArtChronologisch;
    procedure TestErgebnislistenModelUndViewModel;
    procedure TestFamilienmenueModellUndViewModel;
    procedure TestFamilienaktionenModelUndViewModel;
    procedure TestFamilienVerknuepfungModel;
    procedure TestFamilienVerknuepfungRegeln;
    procedure TestFamilienKreispruefung;
    procedure TestVorfahrenlaufRegeln;
    procedure TestSpitzVorfahrenlaufRegeln;
    procedure TestBerufsfilter;
  end;

  TForm11ViewModelTests = class(TTestCase)
  private
    FVM: TForm11ViewModel;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestJahrX;
    procedure TestPunktYOberhalb;
    procedure TestPunktYUnterhalb;
    procedure TestFilterText;
  end;

  TForm13ViewModelTests = class(TTestCase)
  private
    FLinien: TStringList;
    FExportErgebnis, FExportFehler: Boolean;
    FExportAufrufe: Integer;
    function ZeichneExportTest(ACanvas: TCanvas): Boolean;
    function MesseGrafiktext(const AText: AnsiString; AFett: Boolean): Integer;
    procedure MerkeGrafiklinie(X1, Y1, X2, Y2: Integer);
  published
    procedure TestPowerIndex;
    procedure TestFlatIndex;
    procedure TestVerdoppelIndex;
    procedure TestPropagationsIndex;
    procedure TestBekenntnisFormatUndSchriftmarker;
    procedure TestNameOhneBekenntnis;
    procedure TestGrafikEreignisdatumEinheitlich;
    procedure TestNachfahrenlayoutUnabhaengigesRaster;
    procedure TestNachfahrenLayoutoptionenBeideAusrichtungen;
    procedure TestVorfahrenNormalisierungUnabhaengigesRaster;
    procedure TestVorfahrenLueckenfuellungHalbspalten;
    procedure TestVorfahrenZentriertHalbspalten;
    procedure TestRasterVerschieben;
    procedure TestGrafikPersonentexte;
    procedure TestGrafikTextumbruch;
    procedure TestBekenntnisUmbruch;
    procedure TestBekenntnisUmbruchZeichnen;
    procedure TestNachfahrenLinien;
    procedure TestVorfahrenLinien;
    procedure TestNachfahrenRasterVorbereitung;
    procedure TestNachfahrenRasterInitialisierung;
    procedure TestVorfahrenRasterGrenzen;
    procedure TestVorfahrenKoordinaten;
    procedure TestVorfahrenErmittlungNormalisieren;
    procedure TestVorfahrenGrafikErmitteln;
    procedure TestFaecherGeometrieUndPersonen;
    procedure TestFaecherZeichnenUndAeussersterRing;
    procedure TestFaecherDIBEntsprichtVorschau;
    procedure TestFaecherTextWinkelUndUTF8;
    procedure TestFaecherExportGroesseLesbar;
    procedure TestVorfahrenSpiegel;
    procedure TestVorfahrenSpiegelStelltPositionWiederHer;
    procedure TestNachfahrenSpiegel;
    procedure TestNachfahrenSpiegelSchliesstBeiFehler;
    procedure TestGrafikVorbereitungMasse;
    procedure TestGrafikVorbereitungDruckcanvas;
    procedure TestGrafikBitmapMasse;
    procedure TestNachfahrenGrafikErmitteln;
    procedure TestNachfahrenSitzungOhneStart;
    procedure TestNachfahrenReferenzen;
    procedure TestNachfahrenElternzeilen;
    procedure TestNachfahrenPersonZeichnen;
    procedure TestNachfahrenPersonFoto;
    procedure TestNachfahrenGrafikEngine;
    procedure TestGrafikZeichnenSitzung;
    procedure TestGrafikLayoutSitzung;
    procedure TestGrafikErmittlungSitzung;
    procedure TestGrafikAltzustandSchreibtNurErgebnisse;
    procedure TestGrafikExportDienst;
    procedure TestVorfahrenPersonenZeichnen;
    procedure TestVorfahrenGrafikEngine;
    procedure TestVorfahrenTextVorbereitung;
    procedure TestNachfahrenTextVorbereitung;
    procedure TestVerwandtschaftsPruefung;
    procedure TestVerwandtschaftsPersonFormat;
    procedure TestGrafikFormatierung;
  end;

  TForm10ViewModelTests = class(TTestCase)
  published
    procedure TestOsterDatumNachMarch;
    procedure TestErsterSonntagAbstand;
    procedure TestSonntagsNamen;
    procedure TestOster2026;
  end;

implementation

uses Types, JPEG, AHNVerwandtschaftsPersonZeichner;

procedure TForm13ViewModelTests.TestGrafikBitmapMasse;
type
  PChartRows = ^TChartRows;
var
  Raster: PChartRows;
  Masse: TGrafikRasterMasse;
  Ergebnis: TGrafikBitmapMasse;
  ScrollGrenzen: TGrafikScrollGrenzen;
begin
  GetMem(Raster, SizeOf(TChartRows));
  try
    FillChar(Raster^, SizeOf(TChartRows), 0);
    Raster^[1][0] := 2;
    Raster^[1][1] := 4;
    Raster^[1][2] := 1;
    Raster^[2][0] := 3;
    Raster^[2][1] := 1;
    Raster^[2][2] := 1;
    Masse.BoxBreite := 100;
    Masse.AbstandX := 20;
    Masse.AbstandY := 10;
    Masse.Textzeilen := 3;
    Masse.Zeilenhoehe := 12;
    Masse.Einzug := 4;
    Masse.RandX := 6;
    Masse.RandY := 8;
    Ergebnis := BerechneGrafikBitmapMasse(Raster^, Masse);
    CheckEquals(3, Ergebnis.MaximumX);
    CheckEquals(4, Ergebnis.MaximumY);
    CheckEquals(368, Ergebnis.Breite);
    CheckEquals(254, Ergebnis.Hoehe);
    ScrollGrenzen := BerechneGrafikScrollGrenzen(Masse, 3, 4);
    CheckEquals(366, ScrollGrenzen.X);
    CheckEquals(256, ScrollGrenzen.Y);
    Raster^[2][2] := 0;
    Ergebnis := BerechneGrafikBitmapMasse(Raster^, Masse);
    CheckEquals(2, Ergebnis.MaximumX);
  finally
    FreeMem(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestVerwandtschaftsPersonFormat;
var
  Person: TVerwandtschaftAnzeigePerson;
begin
  Person.Nummer := 42;
  Person.Name := 'Mueller';
  Person.Vornamen := 'Anna';
  Person.Geburtsjahr := '1900';
  Person.Taufjahr := '1901';
  CheckEquals('Mueller Anna * 1900 [DS: 42]', string(FormatiereVerwandtschaftsperson(Person)));
  Person.Geburtsjahr := ' ';
  CheckEquals('Mueller Anna ~ 1901 [DS: 42]', string(FormatiereVerwandtschaftsperson(Person)));
  Person.Taufjahr := '';
  CheckEquals('Mueller Anna [DS: 42]', string(FormatiereVerwandtschaftsperson(Person)));
end;

procedure TForm13ViewModelTests.TestGrafikVorbereitungMasse;
var
  Optionen: TGrafikVorbereitungOptionen;
  Masse: TGrafikVorbereitungMasse;
  StartMasse: TNachfahrenStartMasse;
  Initialwerte: TGrafikInitialwerte;
begin
  Optionen.Skala := 1;
  Optionen.Zusatzbreite := 12;
  Optionen.MitBild := True;
  Optionen.Vorfahren := True;
  Optionen.Vertikal := True;
  Optionen.Vorschau := True;
  Masse := BerechneGrafikVorbereitung(Optionen);
  CheckEquals(45, Masse.SchrittX);
  CheckEquals(20, Masse.AbstandX);
  CheckEquals(30, Masse.AbstandY);
  CheckEquals(142, Masse.Kastenbreite);
  Optionen.Vertikal := False;
  Optionen.Vorschau := False;
  Masse := BerechneGrafikVorbereitung(Optionen);
  CheckEquals(51, Masse.SchrittX);
  CheckEquals(34, Masse.AbstandX);
  CheckEquals(23, Masse.AbstandY);
  CheckEquals(158, Masse.Kastenbreite);
  Optionen.Vorfahren := False;
  Masse := BerechneGrafikVorbereitung(Optionen);
  CheckEquals(30, Masse.SchrittX);
  CheckEquals(45, Masse.SchrittY);
  CheckEquals(90, Masse.AbstandX);
  CheckEquals(20, Masse.AbstandY);
  CheckEquals(132, Masse.Kastenbreite);
  Optionen.Vertikal := True;
  Masse := BerechneGrafikVorbereitung(Optionen);
  CheckEquals(45, Masse.SchrittX);
  CheckEquals(30, Masse.SchrittY);
  CheckEquals(30, Masse.AbstandX);
  CheckEquals(75, Masse.AbstandY);
  CheckEquals(38, BerechneGrafikBildhoehe(3, 12, True));
  CheckEquals(0, BerechneGrafikBildhoehe(3, 12, False));
  StartMasse := BerechneNachfahrenStartMasse(1, 120, True);
  CheckEquals(130, StartMasse.Kastenbreite);
  CheckEquals(45, StartMasse.SchrittX);
  CheckEquals(20, StartMasse.SchrittY);
  CheckEquals(20, StartMasse.AbstandX);
  CheckEquals(30, StartMasse.AbstandY);
  CheckEquals(120, BerechneGrafikStartbreite(120, False));
  Initialwerte := BerechneGrafikInitialwerte;
  CheckEquals(4, Initialwerte.Schriftgroesse);
  CheckEquals(76, Initialwerte.Kastenbreite);
  CheckEquals(20, Initialwerte.Zusatzbreite);
end;

procedure TForm13ViewModelTests.TestGrafikVorbereitungDruckcanvas;
var
  Vorschau, Ausgabe: TBitmap;
  Optionen: TGrafikVorbereitungOptionen;
  Masse: TGrafikVorbereitungMasse;
  Zeilenhoehe: Integer;
begin
  Vorschau := TBitmap.Create;
  Ausgabe := TBitmap.Create;
  try
    Vorschau.Canvas.Pen.Width := 2;
    Optionen.Skala := 1;
    Optionen.Zusatzbreite := 0;
    Optionen.MitBild := False;
    Optionen.Vorfahren := True;
    Optionen.Vertikal := True;
    Optionen.Vorschau := False;
    BereiteGrafikCanvas(Ausgabe.Canvas, Vorschau.Canvas, Ausgabe.Canvas,
      Optionen, Masse, Zeilenhoehe);
    CheckEquals(12, Ausgabe.Canvas.Pen.Width);
    CheckEquals(9, Ausgabe.Canvas.Font.Size);
    Check(Abs(Masse.Faktor - 1.13) < 0.0001);
    Optionen.Vorfahren := False;
    BereiteGrafikCanvas(Ausgabe.Canvas, Vorschau.Canvas, Ausgabe.Canvas,
      Optionen, Masse, Zeilenhoehe);
    CheckEquals(1, Ausgabe.Canvas.Pen.Width);
    CheckEquals(2 - Vorschau.Canvas.Font.Height, Zeilenhoehe);
  finally
    Ausgabe.Free;
    Vorschau.Free;
  end;
end;

procedure TTestNachfahrenSpiegelQuelle.Oeffne(ANummer: Integer);
begin
  Aktuell := ANummer;
  Geschlossen := False;
end;

procedure TTestNachfahrenSpiegelQuelle.Schliesse(ANummer: Integer);
begin
  Aktuell := ANummer;
  Geschlossen := True;
end;

function TTestNachfahrenSpiegelQuelle.LesePerson(
  ANummer: Integer): TGrafikPersonStammdaten;
begin
  Aktuell := ANummer;
  if ANummer = FehlerBei then raise Exception.Create('Testfehler');
  Result.Nummer := ANummer;
  Result.Vater := 0;
  Result.Mutter := 0;
  Result.ID := '';
  if (ANummer = 2) or (ANummer = 3) or (ANummer = 8) then
    Result.Geschlecht := 'w'
  else Result.Geschlecht := 'm';
end;

function TTestNachfahrenSpiegelQuelle.LeseVerbindungen(
  ANummer: Integer): TNachfSpiegelVerbindungen;
begin
  SetLength(Result, 0);
  if ANummer = 1 then
  begin
    SetLength(Result, 2);
    Result[0].Partner := 2;
    Result[0].Ereignis.SaTag := '05';
    Result[0].Ereignis.SaMonat := '06';
    Result[0].Ereignis.SaJahr := '1900';
    Result[0].Ereignis.SaOrt := 'Bonn';
    Result[1].Partner := 3;
    Result[1].Ereignis.Art := 'and';
    Result[1].Ereignis.HJahr := '1910';
  end
  else if ANummer = 4 then
  begin
    SetLength(Result, 1);
    Result[0].Partner := 8;
    Result[0].Ereignis.Art := 'Ehesch';
    Result[0].Ereignis.HTag := '11';
    Result[0].Ereignis.HMonat := '02';
    Result[0].Ereignis.HJahr := '1920';
    Result[0].Ereignis.HOrt := 'Berlin';
  end;
end;

function TTestNachfahrenSpiegelQuelle.LeseKinder(ANummer: Integer;
  const AGeschlecht: AnsiString): TGrafikKinder;
begin
  SetLength(Result, 0);
  if ANummer = 1 then
  begin
    SetLength(Result, 3);
    Result[0].Nummer := 4;
    Result[0].AndererElternteil := 2;
    Result[1].Nummer := 5;
    Result[1].AndererElternteil := 3;
    Result[2].Nummer := 6;
    Result[2].AndererElternteil := 0;
  end
  else if ANummer = 4 then
  begin
    SetLength(Result, 1);
    Result[0].Nummer := 7;
    Result[0].AndererElternteil := 8;
  end;
end;

procedure TForm13ViewModelTests.TestNachfahrenSpiegel;
type
  PNachfNodes = ^TNachfNodes;
var
  Quelle: TTestNachfahrenSpiegelQuelle;
  Knoten: PNachfNodes;
  Texte: array[0..50] of AnsiString;
  Generationen, Personen: Integer;
  Zustand: TGrafikSpiegelZustand;
begin
  Quelle := TTestNachfahrenSpiegelQuelle.Create;
  GetMem(Knoten, SizeOf(TNachfNodes));
  try
    ErmittleNachfahrenspiegel(Quelle, Knoten^, Texte, 1, 4, Generationen, Personen);
    Check(Quelle.Geschlossen);
    CheckEquals(1, Quelle.Aktuell);
    CheckEquals(3, Generationen);
    CheckEquals(8, Personen);
    CheckEquals(1, Knoten^[1].Nummer);
    CheckEquals(2, Knoten^[2].Nummer);
    CheckEquals(3, Knoten^[3].Nummer);
    CheckEquals('ooS 05.1900 Bonn', string(PShortString(@Knoten^[2].Raw[51])^));
    CheckEquals('o-o 1910', string(PShortString(@Knoten^[3].Raw[51])^));
    CheckEquals(4, Knoten^[4].Nummer);
    CheckEquals(1, Knoten^[4].Ref1);
    CheckEquals(2, Knoten^[4].Ref2);
    CheckEquals(8, Knoten^[5].Nummer);
    CheckEquals('ooK  11021920 Berlin', string(PShortString(@Knoten^[5].Raw[51])^));
    CheckEquals(5, Knoten^[6].Nummer);
    CheckEquals(3, Knoten^[6].Ref2);
    CheckEquals(6, Knoten^[7].Nummer);
    CheckEquals(3, Knoten^[7].Ref2);
    CheckEquals(7, Knoten^[8].Nummer);
    CheckEquals(4, Knoten^[8].Ref1);
    CheckEquals(5, Knoten^[8].Ref2);
    CheckEquals(0, Knoten^[9].Order);
    Quelle.Geschlossen := False;
    Zustand.Knoten := AHNGrafikSpiegelSitzung.PNachfNodes(Knoten);
    Zustand.Generationstexte := @Texte;
    ErmittleNachfahrenSpiegelInSitzung(Quelle, Zustand, 1, 4,
      Generationen, Personen);
    Check(Quelle.Geschlossen);
    CheckEquals(4, Zustand.WunschGenerationen);
    CheckEquals(80, Zustand.Zeilenhoehe);
    CheckEquals(3, Generationen);
    CheckEquals(8, Personen);
  finally
    FreeMem(Knoten);
    Quelle.Free;
  end;
end;

procedure TForm13ViewModelTests.TestNachfahrenSpiegelSchliesstBeiFehler;
type
  PNachfNodes = ^TNachfNodes;
var
  Quelle: TTestNachfahrenSpiegelQuelle;
  Knoten: PNachfNodes;
  Texte: array[0..50] of AnsiString;
  Generationen, Personen: Integer;
begin
  Quelle := TTestNachfahrenSpiegelQuelle.Create;
  GetMem(Knoten, SizeOf(TNachfNodes));
  try
    Quelle.FehlerBei := 4;
    try
      ErmittleNachfahrenspiegel(Quelle, Knoten^, Texte, 1, 4, Generationen, Personen);
      Fail('Die Ausnahme der Datenquelle muss weitergereicht werden.');
    except
      on E: Exception do CheckEquals('Testfehler', E.Message);
    end;
    Check(Quelle.Geschlossen);
    CheckEquals(1, Quelle.Aktuell);
  finally
    FreeMem(Knoten);
    Quelle.Free;
  end;
end;

procedure TTestVorfahrenSpiegelQuelle.Oeffne(ANummer: Integer);
begin
  Aktuell := ANummer;
end;

procedure TTestVorfahrenSpiegelQuelle.Positioniere(ANummer: Integer);
begin
  Aktuell := ANummer;
end;

function TTestVorfahrenSpiegelQuelle.LesePerson(ANummer: Integer): TSpiegelPerson;
begin
  Aktuell := ANummer;
  if ANummer = FehlerBei then raise Exception.Create('Testfehler');
  Result.Nummer := ANummer;
  Result.Vater := 0;
  Result.Mutter := 0;
  if ANummer = 1 then
  begin
    Result.Vater := 2;
    Result.Mutter := 3;
  end;
  if ANummer = 2 then Result.Vater := 4;
  if ANummer = 3 then Result.Geschlecht := ' w '
  else Result.Geschlecht := 'm';
  Result.ID := 'P' + IntToStr(ANummer);
  Result.Religion := 'ev';
end;

function TTestVorfahrenSpiegelQuelle.LeseVerbindung(ANummer, APartner: Integer;
  out AVerbindung: TSpiegelVerbindung): Boolean;
begin
  Result := (ANummer = 3) and (APartner = 2);
  if Result then
  begin
    AVerbindung.Art := 'Ehes';
    AVerbindung.SaTag := '12';
    AVerbindung.SaMonat := '03';
    AVerbindung.SaJahr := '1900';
    AVerbindung.SaOrt := 'Bonn';
  end;
end;

procedure TForm13ViewModelTests.TestVorfahrenSpiegel;
type
  PPersonRecs = ^TPersonRecs;
var
  Quelle: TTestVorfahrenSpiegelQuelle;
  Spiegel: PPersonRecs;
begin
  Quelle := TTestVorfahrenSpiegelQuelle.Create;
  GetMem(Spiegel, SizeOf(TPersonRecs));
  try
    FillChar(Spiegel^, SizeOf(TPersonRecs), 0);
    Check(ErmittleVorfahrenspiegel(Quelle, Spiegel^, 1, 4, 2));
    CheckEquals(1, Quelle.Aktuell);
    CheckEquals(1, PInteger(@Spiegel^[0][0])^);
    CheckEquals(2, PInteger(@Spiegel^[1][0])^);
    CheckEquals(3, PInteger(@Spiegel^[2][0])^);
    CheckEquals(4, PInteger(@Spiegel^[3][0])^);
    CheckEquals(4, PInteger(@Spiegel^[1][$10])^);
    CheckEquals(5, PInteger(@Spiegel^[2][$10])^);
    CheckEquals('W', string(PShortString(@Spiegel^[2][$137])^));
    CheckEquals('P3', string(PShortString(@Spiegel^[2][$10E])^));
    CheckEquals('ev', string(PShortString(@Spiegel^[2][$160])^));
    CheckEquals('ooS 12.03.1900 Bonn',
      string(PShortString(@Spiegel^[1][$189])^));
  finally
    FreeMem(Spiegel);
    Quelle.Free;
  end;
end;

procedure TForm13ViewModelTests.TestVorfahrenSpiegelStelltPositionWiederHer;
type
  PPersonRecs = ^TPersonRecs;
var
  Quelle: TTestVorfahrenSpiegelQuelle;
  Spiegel: PPersonRecs;
begin
  Quelle := TTestVorfahrenSpiegelQuelle.Create;
  GetMem(Spiegel, SizeOf(TPersonRecs));
  try
    Quelle.FehlerBei := 2;
    try
      ErmittleVorfahrenspiegel(Quelle, Spiegel^, 1, 4, 1);
      Fail('Die Ausnahme der Datenquelle muss weitergereicht werden.');
    except
      on E: Exception do CheckEquals('Testfehler', E.Message);
    end;
    CheckEquals(1, Quelle.Aktuell);
  finally
    FreeMem(Spiegel);
    Quelle.Free;
  end;
end;

function TTestNachfahrenGrafikQuelle.PruefeStart(ANummer, AJahresfilter: Integer): Boolean;
begin
  Result := ANummer = 1;
end;

procedure TTestNachfahrenGrafikQuelle.Standardindex;
begin
end;

function TTestNachfahrenGrafikQuelle.Positioniere(ANummer: Integer): Boolean;
begin
  Result := (ANummer >= 1) and (ANummer <= 7);
  if Result then Aktuell := ANummer;
end;

function TTestNachfahrenGrafikQuelle.AktuellePerson: TGrafikPersonStammdaten;
begin
  Result.Nummer := Aktuell;
  Result.Vater := 0;
  Result.Mutter := 0;
  if Aktuell >= 4 then Result.Vater := 1;
  if Aktuell = 4 then Result.Mutter := 2;
  if Aktuell = 6 then Result.Mutter := 3;
  Result.ID := 'P' + IntToStr(Aktuell);
  if (Aktuell = 2) or (Aktuell = 3) then Result.Geschlecht := 'w'
  else Result.Geschlecht := 'm';
end;

function TTestNachfahrenGrafikQuelle.StarteVerbindungen(ANummer: Integer): Boolean;
begin
  Verbindung := 0;
  Result := ANummer = 1;
end;

function TTestNachfahrenGrafikQuelle.VerbindungAktiv(ANummer: Integer): Boolean;
begin
  Result := (ANummer = 1) and (Verbindung < 3);
end;

function TTestNachfahrenGrafikQuelle.Partnernummer: Integer;
begin
  case Verbindung of
    0: Result := 2;
    1: Result := 3;
  else
    Result := 99;
  end;
end;

procedure TTestNachfahrenGrafikQuelle.NaechsteVerbindung;
begin
  Inc(Verbindung);
end;

function TTestNachfahrenGrafikQuelle.KinderZuPartner(ANummer: Integer;
  const APartnerGeschlecht: AnsiString): TGrafikKinder;
begin
  SetLength(Result, 2);
  if Aktuell = 2 then
  begin
    Result[0].Nummer := 4;
    Result[0].AndererElternteil := 2;
    Result[1].Nummer := 5;
    Result[1].AndererElternteil := 0;
  end
  else
  begin
    Result[0].Nummer := 5;
    Result[0].AndererElternteil := 0;
    Result[1].Nummer := 6;
    Result[1].AndererElternteil := 3;
  end;
end;

function TTestNachfahrenGrafikQuelle.DirekteKinder(ANummer: Integer): TGrafikKindListe;
var
  I: Integer;
begin
  if ANummer = 1 then
  begin
    SetLength(Result, 4);
    for I := 0 to 3 do Result[I] := I + 4;
  end
  else SetLength(Result, 0);
end;

function TTestNachfahrenGrafikQuelle.Bildpfad(ANummer: Integer): AnsiString;
begin
  if ANummer = 2 then Result := 'B2.jpg' else Result := '';
end;

procedure TForm13ViewModelTests.TestNachfahrenGrafikErmitteln;
var
  RasterA, RasterB: ^TChartRows;
  Quelle: TTestNachfahrenGrafikQuelle;
  Slots: array[0..19] of AnsiString;
  Optionen: TNachfahrenGrafikOptionen;
  Ergebnis: TNachfahrenGrafikErgebnis;
begin
  New(RasterA);
  New(RasterB);
  FillChar(RasterA^, SizeOf(RasterA^), 0);
  FillChar(RasterB^, SizeOf(RasterB^), 0);
  Quelle := TTestNachfahrenGrafikQuelle.Create;
  try
    InitialisiereNachfahrenRaster(RasterA^, RasterB^);
    Optionen.Proband := 1;
    Optionen.Generationen := 2;
    Optionen.Modus := 'Nachgr1';
    Optionen.MitBild := True;
    ErmittleNachfahrenGrafik(RasterA^, Slots, Quelle, Optionen, Ergebnis);
    CheckEquals(8, Ergebnis.NaechsteZeile);
    CheckEquals(5, Ergebnis.MaxSpalte);
    CheckEquals(3, Ergebnis.Generation);
    CheckEquals(1, RasterA^[1][3]);
    CheckEquals(2, RasterA^[2][3]);
    CheckEquals(3, RasterA^[3][3]);
    CheckEquals(4, RasterA^[4][3]);
    CheckEquals(7, RasterA^[7][3]);
    CheckEquals(1, RasterA^[2][10]);
    CheckEquals(1, RasterA^[2][11]);
    CheckEquals(2, RasterA^[3][12]);
    CheckEquals(1, RasterA^[4][7]);
    CheckEquals(2, RasterA^[4][8]);
    CheckEquals(3, RasterA^[6][8]);
    CheckEquals('B2.jpg', string(PShortString(PAnsiChar(RasterA) + 2 * 408 + 322)^));
    CheckEquals(2, RasterA^[4][0]);
    CheckEquals(1, RasterA^[4][1]);
    InitialisiereNachfahrenRaster(RasterA^, RasterB^);
    Optionen.Modus := 'Nachgr2';
    ErmittleNachfahrenGrafik(RasterA^, Slots, Quelle, Optionen, Ergebnis);
    CheckEquals(1, RasterA^[4][0]);
    CheckEquals(2, RasterA^[4][1]);
  finally
    Quelle.Free;
    Dispose(RasterB);
    Dispose(RasterA);
  end;
end;

procedure TForm13ViewModelTests.TestNachfahrenSitzungOhneStart;
var
  RasterA, RasterB: ^TChartRows;
  Quelle: TTestNachfahrenGrafikQuelle;
  Bitmap: TBitmap;
  X, Y: array of Integer;
  Slots: array[0..19] of AnsiString;
  Optionen: TNachfahrenGrafikOptionen;
  Ergebnis: TNachfahrenSitzungErgebnis;
begin
  New(RasterA);
  New(RasterB);
  Quelle := TTestNachfahrenGrafikQuelle.Create;
  Bitmap := TBitmap.Create;
  try
    FillChar(RasterA^, SizeOf(RasterA^), 0);
    FillChar(RasterB^, SizeOf(RasterB^), 0);
    RasterA^[1][2] := 1;
    RasterB^[1][2] := 1;
    SetLength(X, 10000);
    SetLength(Y, 10000);
    Optionen.Proband := 0;
    Optionen.Generationen := 2;
    Optionen.Modus := 'Nachgr1';
    Optionen.MitBild := False;
    Bitmap.Canvas.Font.Size := 15;
    ErmittleNachfahrenSitzung(RasterA^, RasterB^, X, Y, Slots, Quelle,
      Bitmap.Canvas, Optionen, 0, 1, 100, Ergebnis);
    CheckFalse(Ergebnis.Gefunden);
    CheckEquals(100, Ergebnis.Kastenbreite);
    CheckEquals(20, Ergebnis.AbstandX);
    CheckEquals(30, Ergebnis.AbstandY);
    CheckEquals(0, RasterA^[1][2]);
    CheckEquals(0, RasterB^[1][2]);
    CheckEquals(15, Bitmap.Canvas.Font.Size);
  finally
    Bitmap.Free;
    Quelle.Free;
    Dispose(RasterB);
    Dispose(RasterA);
  end;
end;

procedure TTestFaecherQuelle.Oeffne;
begin
end;

function TTestFaecherQuelle.LesePerson(ANummer: Integer;
  out APerson: TFaecherPerson): Boolean;
begin
  Result := ANummer in [10, 20, 30, 40];
  if not Result then Exit;
  APerson.Nummer := ANummer;
  APerson.Vater := 0;
  APerson.Mutter := 0;
  APerson.Name := 'Name' + IntToStr(ANummer);
  APerson.Vornamen := 'Anna';
  APerson.Geburtsjahr := '1920';
  APerson.Sterbejahr := '1995';
  case ANummer of
    10: begin APerson.Vater := 20; APerson.Mutter := 30; end;
    20: begin APerson.Vater := 40; APerson.Mutter := 99; end;
    30: APerson.Vater := 40;
  end;
end;

procedure TForm13ViewModelTests.TestFaecherGeometrieUndPersonen;
var
  Quelle: TTestFaecherQuelle;
  Personen: TFaecherPersonen;
  G, Anzahl: Integer;
  Innen, Aussen, Flaeche, Erwartet: Double;
begin
  Quelle := TTestFaecherQuelle.Create;
  try
    Personen := ErmittleFaecher(Quelle, 10, 4);
    CheckEquals(16, Length(Personen));
    CheckEquals(10, Personen[1].Nummer);
    CheckEquals(20, Personen[2].Nummer);
    CheckEquals(30, Personen[3].Nummer);
    CheckEquals(40, Personen[4].Nummer);
    CheckEquals(0, Personen[5].Nummer);
    CheckEquals(40, Personen[6].Nummer);
    CheckEquals(0, Personen[7].Nummer);
    CheckEquals(0, Personen[10].Nummer);
    CheckEquals('Name20, Anna', string(FaecherName(Personen[2])));
    CheckEquals('1920-1995', string(FaecherJahre(Personen[2], True)));
    CheckEquals('', string(FaecherJahre(Personen[2], False)));
    Personen[2].Sterbejahr := '';
    CheckEquals('1920-', string(FaecherJahre(Personen[2], True)));
    Personen[2].Geburtsjahr := '';
    CheckEquals('', string(FaecherJahre(Personen[2], True)));
    try
      Personen := ErmittleFaecher(Quelle, 10, FaecherMaxGenerationen + 1);
      Fail('Zu viele Generationen muessen abgewiesen werden');
    except
      on E: Exception do
        Check(Pos('Ungueltige Faecherdiagramm-Parameter', E.Message) > 0);
    end;
    try
      Personen := ErmittleFaecher(Quelle, 99, 2);
      Fail('Fehlender Proband muss abgewiesen werden');
    except
      on E: Exception do
        Check(Pos('Proband wurde nicht gefunden', E.Message) > 0);
    end;
  finally
    Quelle.Free;
  end;
  for Anzahl := 2 to FaecherMaxGenerationen do
  begin
    Erwartet := 0;
    for G := 1 to Anzahl - 1 do
    begin
      Innen := FaecherRadius(G - 1, Anzahl, 100, 1000);
      Aussen := FaecherRadius(G, Anzahl, 100, 1000);
      Flaeche := (Sqr(Aussen) - Sqr(Innen)) / (1 shl G);
      if G = 1 then Erwartet := Flaeche;
      Check(Abs(Flaeche - Erwartet) < 0.000001,
        'Alle Ahnenfelder haben gleiche Flaeche');
      Check(Abs(FaecherWinkel(G, 0) + 112) < 0.000001);
      Check(Abs(FaecherWinkel(G, 1 shl G) - 112) < 0.000001);
      Check(Abs(FaecherWinkel(G, 1 shl (G - 1))) < 0.000001);
    end;
    Check(Abs(FaecherRadius(Anzahl - 1, Anzahl, 100, 1000) - 1000) < 0.000001);
  end;
  Check(Abs(FaecherBogenZeichenwinkel(-56, -100 * Pi / 12, 100) + 71) < 0.000001);
  Check(Abs(FaecherBogenZeichenwinkel(-56, 100 * Pi / 12, 100) + 41) < 0.000001);
  Check(Abs(FaecherBogenZeichenwinkel(28, 0, 100) - 28) < 0.000001);
end;

procedure TForm13ViewModelTests.TestFaecherZeichnenUndAeussersterRing;
var
  Quelle: TTestFaecherQuelle;
  Personen: TFaecherPersonen;
  Erstes, Zweites: TBitmap;
  X, Y, Unterschiede: Integer;
begin
  Quelle := TTestFaecherQuelle.Create;
  Erstes := TBitmap.Create;
  Zweites := TBitmap.Create;
  try
    Personen := ErmittleFaecher(Quelle, 10, 3);
    Erstes.Width := 900;
    Erstes.Height := 640;
    Zweites.Width := Erstes.Width;
    Zweites.Height := Erstes.Height;
    ZeichneFaecher(Erstes.Canvas, Erstes.Width, Erstes.Height, Personen, 3, 'Arial');
    Personen[4].Geburtsjahr := '1800';
    Personen[4].Sterbejahr := '1890';
    ZeichneFaecher(Zweites.Canvas, Zweites.Width, Zweites.Height, Personen, 3, 'Arial');
    Unterschiede := 0;
    for Y := 0 to Erstes.Height - 1 do
      for X := 0 to Erstes.Width - 1 do
        if Erstes.Canvas.Pixels[X, Y] <> Zweites.Canvas.Pixels[X, Y] then
          Inc(Unterschiede);
    CheckEquals(0, Unterschiede, 'Aeusserster Ring zeigt keine Jahreszahlen');
    Personen[2].Name := '';
    Personen[2].Vornamen := '';
    Personen[2].Geburtsjahr := '';
    Personen[2].Sterbejahr := '';
    ZeichneFaecher(Zweites.Canvas, Zweites.Width, Zweites.Height, Personen, 3, 'Arial');
    Unterschiede := 0;
    for Y := 0 to Erstes.Height - 1 do
      for X := 0 to Erstes.Width - 1 do
        if Erstes.Canvas.Pixels[X, Y] <> Zweites.Canvas.Pixels[X, Y] then
          Inc(Unterschiede);
    Check(Unterschiede > 0, 'Personentext muss sichtbar gezeichnet werden');
  finally
    Zweites.Free;
    Erstes.Free;
    Quelle.Free;
  end;
end;

procedure TForm13ViewModelTests.TestFaecherDIBEntsprichtVorschau;
var
  Quelle: TTestFaecherQuelle;
  Personen: TFaecherPersonen;
  Direkt, DIB: TBitmap;
  Y: Integer;
begin
  Quelle := TTestFaecherQuelle.Create;
  Direkt := TBitmap.Create;
  DIB := TBitmap.Create;
  try
    Personen := ErmittleFaecher(Quelle, 10, 4);
    Direkt.PixelFormat := pf24bit;
    DIB.PixelFormat := pf24bit;
    Direkt.Width := FaecherExportBreite;
    Direkt.Height := FaecherExportHoehe;
    DIB.Width := Direkt.Width;
    DIB.Height := Direkt.Height;
    ZeichneFaecher(Direkt.Canvas, Direkt.Width, Direkt.Height, Personen, 4, 'Arial');
    ZeichneFaecherAlsDIB(DIB.Canvas, Personen, 4, 'Arial');
    for Y := 0 to Direkt.Height - 1 do
      Check(CompareMem(Direkt.ScanLine[Y], DIB.ScanLine[Y], Direkt.Width * 3),
        'DIB-Ausgabe muss der Vorschau entsprechen, Zeile ' + IntToStr(Y));
  finally
    DIB.Free;
    Direkt.Free;
    Quelle.Free;
  end;
end;

procedure TForm13ViewModelTests.TestFaecherTextWinkelUndUTF8;
var
  Cluster: TFaecherCluster;
  Text: AnsiString;
begin
  CheckEquals(84.0, FaecherTextWinkel(84, 300, 100, 300, 500));
  CheckEquals(0.0, FaecherTextWinkel(0, 300, 100, 300, 500));
  CheckEquals(15.0, FaecherTextWinkel(195, 300, 100, 300, 500),
    'Winkel 195 wird kanonisch -165 und zeigt nach unten');
  CheckEquals(-15.0, FaecherTextWinkel(-195, 300, 100, 300, 500),
    'Winkel -195 wird kanonisch 165 und zeigt nach unten');
  CheckEquals(8.0, FaecherTextWinkel(188, 100, 300, 300, 500),
    'Radialtext links unten wird zur unteren Seitenmitte gedreht');
  CheckEquals(-8.0, FaecherTextWinkel(-8, 500, 300, 300, 500),
    'Radialtext rechts unten bleibt zur unteren Seitenmitte gedreht');
  CheckEquals(90.0, FaecherTextWinkel(90, 300, 100, 300, 500),
    'Radialtext oben bleibt bei gleichem Abstand senkrecht');
  CheckEquals(-83.0, FaecherTextWinkel(97, 1113.3, 494.0, 1200, 1700),
    'Radialtext links oben liest nach innen statt auf dem Kopf');
  CheckEquals(83.0, FaecherTextWinkel(83, 1286.7, 494.0, 1200, 1700),
    'Radialtext rechts oben bleibt nach aussen lesbar');
  CheckEquals(98.0, FaecherTextWinkel(98, 713.66, 1268.35, 1200, 1700),
    'Tangentialtext links unten wird nicht auf -82 gefaltet');
  CheckEquals(-98.0, FaecherTextWinkel(-98, 1686.34, 1268.35, 1200, 1700),
    'Tangentialtext rechts unten wird nicht auf 82 gefaltet');
  Text := 'M'#195#188'ller';
  Cluster := FaecherTextCluster(Text);
  CheckEquals(6, Length(Cluster), 'UTF-8-Name hat sechs Zeichencluster');
  CheckEquals(252, Integer(Cluster[1][1]), 'UTF-8-u ist ein Zeichen');
  CheckEquals(string(#252), string(FaecherClusterText(Cluster[1])),
    'UTF-8-u wird als ANSI-Zeichen gezeichnet');
  CheckEquals('M'#252'ller', string(FaecherAnzeigeText(Text)),
    'UTF-8 wird in die ANSI-Codepage ueberfuehrt');
  Text := 'M'#252'ller';
  Cluster := FaecherTextCluster(Text);
  CheckEquals(6, Length(Cluster), 'ANSI-Name bleibt unveraendert teilbar');
  CheckEquals(252, Integer(Cluster[1][1]));
  CheckEquals(Text, string(FaecherAnzeigeText(Text)),
    'Ungueltiges UTF-8 faellt auf die Rohbytes zurueck');
  Text := 'e'#204#129'x';
  Cluster := FaecherTextCluster(Text);
  CheckEquals(2, Length(Cluster), 'Kombinationszeichen bleibt am Buchstaben');
  CheckEquals(2, Length(Cluster[0]));
end;

procedure TForm13ViewModelTests.TestFaecherExportGroesseLesbar;
var
  Personen: TFaecherPersonen;
  Bild: TBitmap;
  I, Anzahl, MinY, MaxY: Integer;
  Farbe: TColor;

  function DunkelInRegion(AX1, AX2: Integer): Integer;
  var
    RX, RY: Integer;
  begin
    Result := 0;
    MinY := MaxInt;
    MaxY := -MaxInt;
    for RY := 600 to 1650 do
      for RX := AX1 to AX2 do
      begin
        Farbe := Bild.Canvas.Pixels[RX, RY];
        if (GetRValue(Farbe) + GetGValue(Farbe) + GetBValue(Farbe)) < 200 then
        begin
          Inc(Result);
          if RY < MinY then MinY := RY;
          if RY > MaxY then MaxY := RY;
        end;
      end;
  end;

begin
  SetLength(Personen, 16);
  for I := 1 to 15 do
  begin
    Personen[I].Nummer := I;
    Personen[I].Name := 'GrossvaterLang' + IntToStr(I);
    Personen[I].Vornamen := 'Vorname';
    Personen[I].Geburtsjahr := '1800';
    Personen[I].Sterbejahr := '1890';
  end;
  Personen[2].Name := 'M'#195#188'llerLang';
  Bild := TBitmap.Create;
  try
    Bild.PixelFormat := pf24bit;
    Bild.Width := FaecherExportBreite;
    Bild.Height := FaecherExportHoehe;
    ZeichneFaecher(Bild.Canvas, Bild.Width, Bild.Height, Personen, 4, 'Arial');
    Anzahl := DunkelInRegion(150, 700);
    Check(Anzahl > 2000, 'FF-Beschriftung muss in Exportgroesse vorhanden sein');
    Check((MaxY - MinY) > 400,
      'FF-Beschriftung muss sich entlang des Bogens erstrecken statt zu kleckern');
    Anzahl := DunkelInRegion(1700, 2250);
    Check(Anzahl > 2000, 'MM-Beschriftung muss in Exportgroesse vorhanden sein');
    Check((MaxY - MinY) > 400,
      'MM-Beschriftung muss sich entlang des Bogens erstrecken statt zu kleckern');
  finally
    Bild.Free;
  end;
end;

procedure TTestVorfahrenGrafikQuelle.Oeffne;
begin
  if FehlerBeiOeffnen then raise Exception.Create('Testfehler Grafikquelle');
  Aktuell := 1;
  Aufrufe.Add('Open');
end;

procedure TTestVorfahrenGrafikQuelle.Positioniere(ANummer: Integer);
begin
  Aufrufe.Add(IntToStr(ANummer));
  if (ANummer >= 1) and (ANummer <= 4) then Aktuell := ANummer;
end;

function TTestVorfahrenGrafikQuelle.AktuellePerson: TGrafikPersonStammdaten;
begin
  Result.Nummer := Aktuell;
  Result.Vater := 0;
  Result.Mutter := 0;
  case Aktuell of
    1: begin Result.Vater := 2; Result.Mutter := 3; end;
    2, 3: Result.Vater := 4;
  end;
  Result.ID := 'P' + IntToStr(Aktuell);
  if Aktuell = 3 then Result.Geschlecht := 'w'
  else Result.Geschlecht := 'm';
end;

function TTestVorfahrenGrafikQuelle.Bildpfad(ANummer: Integer): AnsiString;
begin
  if ANummer = 4 then Result := 'B4.jpg' else Result := '';
end;

procedure TForm13ViewModelTests.TestVorfahrenGrafikErmitteln;
var
  RasterA, RasterB: ^TChartRows;
  Quelle: TTestVorfahrenGrafikQuelle;
  Koordinaten: array of Integer;
  Optionen: TVorfahrenGrafikOptionen;
  Ergebnis: TVorfahrenGrafikErgebnis;
begin
  New(RasterA);
  New(RasterB);
  FillChar(RasterA^, SizeOf(RasterA^), 0);
  FillChar(RasterB^, SizeOf(RasterB^), 0);
  SetLength(Koordinaten, 102 * 10000);
  Quelle := TTestVorfahrenGrafikQuelle.Create;
  Quelle.Aufrufe := TStringList.Create;
  try
    Optionen.Proband := 1;
    Optionen.Generationen := 4;
    Optionen.Verschiebung := 1;
    Optionen.Modus := 'Vorgr1';
    Optionen.MitBild := True;
    ErmittleVorfahrenGrafik(RasterA^, RasterB^, Koordinaten, Quelle, Optionen, Ergebnis);
    CheckEquals('Open,1,2,3,4,4', StringReplace(
      Trim(Quelle.Aufrufe.Text), #13#10, ',', [rfReplaceAll]));
    CheckEquals(3, Ergebnis.Generation);
    CheckEquals(5, Ergebnis.Anzahl);
    CheckEquals(4, Ergebnis.Verschiedene);
    Check(not Ergebnis.LetzteGenerationHatEltern);
    CheckEquals(2, RasterA^[1][7]);
    CheckEquals(3, RasterA^[1][8]);
    CheckEquals(4, RasterA^[2][7]);
    CheckEquals(0, RasterA^[2][8]);
    CheckEquals(4, RasterA^[4][3]);
    CheckEquals(0, RasterA^[5][3]);
    CheckEquals(4, RasterA^[6][3]);
    CheckEquals(3, RasterA^[1][0]);
    CheckEquals(1, RasterA^[1][1]);
    CheckEquals('P3', string(PShortString(PAnsiChar(RasterA) + 3 * 408 + 152)^));
    CheckEquals('W', string(PShortString(PAnsiChar(RasterA) + 3 * 408 + 193)^));
    CheckEquals('B4.jpg', string(PShortString(PAnsiChar(RasterA) + 4 * 408 + 322)^));
    CheckEquals(3, Koordinaten[0]);
    Optionen.Modus := 'Vorgr2';
    Optionen.Generationen := 2;
    Quelle.Aufrufe.Clear;
    ErmittleVorfahrenGrafik(RasterA^, RasterB^, Koordinaten, Quelle, Optionen, Ergebnis);
    CheckEquals(3, Ergebnis.Anzahl);
    Check(Ergebnis.LetzteGenerationHatEltern);
    CheckEquals(1, RasterA^[1][0]);
    CheckEquals(2, RasterA^[1][1]);
    CheckEquals(0, RasterA^[4][2]);
    CheckEquals('', string(PShortString(PAnsiChar(RasterA) + 4 * 408 + 322)^));
  finally
    Quelle.Aufrufe.Free;
    Quelle.Free;
    Dispose(RasterB);
    Dispose(RasterA);
  end;
end;

procedure TTestGrafikTextQuelle.Standardindex;
begin
  Aufrufe.Add('Index');
end;

procedure TTestGrafikTextQuelle.Positioniere(ANummer: Integer);
begin
  Aktuell := ANummer;
end;

procedure TTestGrafikTextQuelle.ErstelleTexte(APartner: Integer;
  const AModus: AnsiString; AReligion, ABeruf, AHausname: Boolean;
  AZeilen: TStrings);
var
  I: Integer;
begin
  Aufrufe.Add(IntToStr(Aktuell) + ':' + IntToStr(APartner) + ':' + AModus +
    ':' + IntToStr(Ord(AReligion)) + IntToStr(Ord(ABeruf)) +
    IntToStr(Ord(AHausname)));
  AZeilen.Clear;
  if TextZeile <> '' then
  begin
    AZeilen.Add(TextZeile);
    Exit;
  end;
  for I := 0 to 15 do AZeilen.Add(' Z' + IntToStr(I) + ' ');
end;

procedure TForm13ViewModelTests.TestNachfahrenTextVorbereitung;
var
  Raster: ^TChartRows;
  Quelle: TTestGrafikTextQuelle;
  Bild: TBitmap;
  Optionen: TGrafikTextVorbereitungsOptionen;
  Slots: array[0..19] of AnsiString;
  X, Y: array[0..3] of Integer;
  I, Zeile, Anzahl, Maximum: Integer;
  Verarbeitet: AnsiString;
begin
  New(Raster);
  FillChar(Raster^, SizeOf(Raster^), 0);
  Quelle := TTestGrafikTextQuelle.Create;
  Quelle.Aufrufe := TStringList.Create;
  Bild := TBitmap.Create;
  try
    Bild.Width := 400;
    Bild.Height := 200;
    Optionen.Modus := 'Nachgr';
    Optionen.Schrift := 'Arial';
    Optionen.Religion := True;
    Optionen.Beruf := False;
    Optionen.Hausname := True;
    Optionen.Breite := 500;
    Optionen.Skala := 1;
    Optionen.Folgezeilen := 0;
    Raster^[1][2] := 1;
    Raster^[1][3] := 10;
    Raster^[1][5] := 1;
    Raster^[1][11] := 5;
    Raster^[2][2] := 1;
    Raster^[2][3] := 10;
    Raster^[2][5] := 2;
    Raster^[2][11] := 7;
    X[1] := 2;
    X[2] := 3;
    Y[1] := 4;
    Y[2] := 5;
    Maximum := 0;
    BereiteNachfahrenTexteVor(Raster^, X, Y, True, Quelle, Bild.Canvas,
      Optionen, Slots, Anzahl, Maximum, Verarbeitet);
    CheckEquals('Index,10:5:Nachgr:101,10:7:Nachgr:101', StringReplace(
      Trim(Quelle.Aufrufe.Text), #13#10, ',', [rfReplaceAll]));
    CheckEquals('000010*', string(Verarbeitet));
    CheckEquals(3, Raster^[2][0]);
    CheckEquals(5, Raster^[2][1]);
    CheckEquals('***', string(PAnsiString(PAnsiChar(Raster) + 2 * 408 + 72 + 16 * 4)^));
    CheckEquals('s.a. Gen. 1 Pos. 1',
      string(PAnsiString(PAnsiChar(Raster) + 2 * 408 + 72 + 17 * 4)^));
    CheckEquals(18, Anzahl);
    Quelle.Aufrufe.Clear;
    Raster^[2][0] := 99;
    BereiteNachfahrenTexteVor(Raster^, X, Y, False, Quelle, Bild.Canvas,
      Optionen, Slots, Anzahl, Maximum, Verarbeitet);
    CheckEquals('', string(Verarbeitet));
    CheckEquals(99, Raster^[2][0]);
    CheckEquals('', string(PAnsiString(PAnsiChar(Raster) + 2 * 408 + 72 + 16 * 4)^));
  finally
    for Zeile := 1 to 2 do
      for I := 0 to 19 do
        PAnsiString(PAnsiChar(Raster) + 408 * Zeile + 72 + 4 * I)^ := '';
    Bild.Free;
    Quelle.Aufrufe.Free;
    Quelle.Free;
    Dispose(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestVorfahrenTextVorbereitung;
var
  Raster: ^TChartRows;
  Quelle: TTestGrafikTextQuelle;
  Bild: TBitmap;
  Optionen: TGrafikTextVorbereitungsOptionen;
  Slots: array[0..19] of AnsiString;
  I, Zeile, Anzahl, Maximum: Integer;
begin
  New(Raster);
  FillChar(Raster^, SizeOf(Raster^), 0);
  Quelle := TTestGrafikTextQuelle.Create;
  Quelle.Aufrufe := TStringList.Create;
  Bild := TBitmap.Create;
  try
    Bild.Width := 300;
    Bild.Height := 200;
    Optionen.Modus := 'Vorgr';
    Optionen.Schrift := 'Arial';
    Optionen.Religion := True;
    Optionen.Beruf := False;
    Optionen.Hausname := True;
    Optionen.Breite := 500;
    Optionen.Skala := 1;
    Optionen.Folgezeilen := 13;
    Raster^[0][3] := 5;
    Raster^[1][2] := 1;
    Raster^[1][3] := 10;
    Raster^[2][2] := 1;
    Raster^[2][3] := 20;
    Maximum := 0;
    BereiteVorfahrenTexteVor(Raster^, Quelle, Bild.Canvas, Optionen,
      Slots, Anzahl, Maximum);
    CheckEquals('10:5:Vorgr:101,20:10:Vorgr:101', StringReplace(
      Trim(Quelle.Aufrufe.Text), #13#10, ',', [rfReplaceAll]));
    CheckEquals(' Z0 ', string(PAnsiString(PAnsiChar(Raster) + 408 + 72)^));
    CheckEquals('Z13', string(PAnsiString(PAnsiChar(Raster) + 408 + 72 + 13 * 4)^));
    CheckEquals('', string(PAnsiString(PAnsiChar(Raster) + 408 + 72 + 14 * 4)^));
    CheckEquals(16, Anzahl);
    CheckEquals(16, Maximum);
    Optionen.Folgezeilen := 19;
    BereiteVorfahrenTexteVor(Raster^, Quelle, Bild.Canvas, Optionen,
      Slots, Anzahl, Maximum);
    CheckEquals('Z15', string(PAnsiString(PAnsiChar(Raster) + 408 + 72 + 15 * 4)^));
  finally
    for Zeile := 1 to 2 do
      for I := 0 to 19 do
        PAnsiString(PAnsiChar(Raster) + 408 * Zeile + 72 + 4 * I)^ := '';
    Bild.Free;
    Quelle.Aufrufe.Free;
    Quelle.Free;
    Dispose(Raster);
  end;
end;

procedure TTestGrafikPersonenQuelle.Positioniere(ANummer: Integer);
begin
  Positionen.Add(IntToStr(ANummer));
end;

function TTestGrafikPersonenQuelle.Name: AnsiString;
begin
  Result := 'Muster';
end;

function TTestGrafikPersonenQuelle.Vornamen: AnsiString;
begin
  Result := 'Anna';
end;

procedure TForm13ViewModelTests.TestVorfahrenGrafikEngine;
var
  Original, Ziel: ^TChartRows;
  Quelle: TTestGrafikPersonenQuelle;
  Bild: TBitmap;
  Optionen: TVorfahrenZeichenOptionen;
  MaxX, MaxY: Integer;
begin
  New(Original);
  New(Ziel);
  FillChar(Original^, SizeOf(Original^), 0);
  FillChar(Ziel^, SizeOf(Ziel^), 0);
  Quelle := TTestGrafikPersonenQuelle.Create;
  Quelle.Positionen := TStringList.Create;
  Bild := TBitmap.Create;
  try
    Bild.Width := 300;
    Bild.Height := 200;
    FillChar(Optionen, SizeOf(Optionen), 0);
    Optionen.Personen.RasterMasse.BoxBreite := 80;
    Optionen.Personen.RasterMasse.Textzeilen := 2;
    Optionen.Personen.RasterMasse.Zeilenhoehe := 10;
    Optionen.Personen.RasterMasse.AbstandX := 20;
    Optionen.Personen.RasterMasse.AbstandY := 20;
    Optionen.Personen.RasterMasse.RandX := 10;
    Optionen.Personen.RasterMasse.RandY := 10;
    Optionen.Personen.GrafikSkala := 1;
    Optionen.Personen.Skala := 1;
    Optionen.Proband := 7;
    Optionen.Generationen := 2;
    Original^[1][0] := 3;
    Original^[1][1] := 2;
    Original^[1][2] := 1;
    Original^[1][3] := 10;
    Original^[1][5] := 1;
    Original^[2][2] := 1;
    PShortString(PAnsiChar(Original) + 408 + 193)^ := 'M';
    PAnsiString(PAnsiChar(Original) + 408 + 72)^ := 'Muster';
    ZeichneVorfahrenGrafik(Bild.Canvas, Original^, Ziel^, Quelle,
      Optionen, MaxX, MaxY);
    CheckEquals('7,10,0', StringReplace(Trim(Quelle.Positionen.Text), #13#10,
      ',', [rfReplaceAll]));
    CheckEquals(10, Ziel^[1][0]);
    CheckEquals(1, MaxX);
    CheckEquals(1, MaxY);
    Optionen.Personen.Vertikal := True;
    Optionen.Vorschau := True;
    Quelle.Positionen.Clear;
    ZeichneVorfahrenGrafik(Bild.Canvas, Original^, Ziel^, Quelle,
      Optionen, MaxX, MaxY);
    CheckEquals('7,10,0', StringReplace(Trim(Quelle.Positionen.Text), #13#10,
      ',', [rfReplaceAll]));
    CheckEquals(10, Ziel^[1][0]);
    CheckEquals(0, MaxX);
    CheckEquals(1, MaxY);
  finally
    PAnsiString(PAnsiChar(Original) + 408 + 72)^ := '';
    PAnsiString(PAnsiChar(Ziel) + 408 + 72)^ := '';
    Bild.Free;
    Quelle.Positionen.Free;
    Quelle.Free;
    Dispose(Ziel);
    Dispose(Original);
  end;
end;

procedure TForm13ViewModelTests.TestVorfahrenPersonenZeichnen;
var
  Raster: ^TChartRows;
  Quelle: TTestGrafikPersonenQuelle;
  Bild: TBitmap;
  Optionen: TVorfahrenPersonenOptionen;
  MaxX, MaxY: Integer;
begin
  New(Raster);
  FillChar(Raster^, SizeOf(Raster^), 0);
  Quelle := TTestGrafikPersonenQuelle.Create;
  Quelle.Positionen := TStringList.Create;
  Bild := TBitmap.Create;
  try
    Bild.Width := 300;
    Bild.Height := 200;
    FillChar(Optionen, SizeOf(Optionen), 0);
    Optionen.RasterMasse.BoxBreite := 80;
    Optionen.RasterMasse.Textzeilen := 2;
    Optionen.RasterMasse.Zeilenhoehe := 10;
    Optionen.RasterMasse.AbstandY := 20;
    Optionen.GrafikSkala := 1;
    Optionen.Skala := 1;
    Optionen.MitNummer := True;
    Raster^[1][2] := 1;
    Raster^[1][3] := 10;
    Raster^[1][5] := 2;
    Raster^[1][1] := 100;
    Raster^[2][2] := 1;
    Raster^[2][3] := 0;
    PShortString(PAnsiChar(Raster) + 408 + 193)^ := 'M';
    PAnsiString(PAnsiChar(Raster) + 408 + 72)^ := 'Muster#';
    MaxX := 0;
    MaxY := 0;
    ZeichneVorfahrenPersonen(Bild.Canvas, Raster^, Quelle, Optionen, MaxX, MaxY);
    CheckEquals('10,0', StringReplace(Trim(Quelle.Positionen.Text), #13#10,
      ',', [rfReplaceAll]));
    CheckEquals(2, MaxX);
    CheckEquals(2, MaxY);
    CheckEquals('Muster', string(PAnsiString(PAnsiChar(Raster) + 408 + 72)^));
    Optionen.Vertikal := True;
    Raster^[1][0] := 200;
    Quelle.Positionen.Clear;
    MaxX := 0;
    MaxY := 0;
    ZeichneVorfahrenPersonen(Bild.Canvas, Raster^, Quelle, Optionen, MaxX, MaxY);
    CheckEquals(2, MaxX);
    CheckEquals(2, MaxY);
    CheckEquals(2, Quelle.Positionen.Count);
  finally
    PAnsiString(PAnsiChar(Raster) + 408 + 72)^ := '';
    Bild.Free;
    Quelle.Positionen.Free;
    Quelle.Free;
    Dispose(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestNachfahrenGrafikEngine;
var
  Original, Ziel: ^TChartRows;
  Quelle: TTestGrafikPersonenQuelle;
  Bild: TBitmap;
  Optionen: TNachfahrenZeichenOptionen;
  RasterMax, MaxX, MaxY: Integer;
begin
  New(Original);
  New(Ziel);
  FillChar(Original^, SizeOf(Original^), 0);
  FillChar(Ziel^, SizeOf(Ziel^), 0);
  Quelle := TTestGrafikPersonenQuelle.Create;
  Quelle.Positionen := TStringList.Create;
  Bild := TBitmap.Create;
  try
    Bild.Width := 300;
    Bild.Height := 200;
    Bild.Canvas.Brush.Color := clWhite;
    Bild.Canvas.FillRect(Rect(0, 0, Bild.Width, Bild.Height));
    FillChar(Optionen, SizeOf(Optionen), 0);
    Optionen.RasterMasse.BoxBreite := 80;
    Optionen.RasterMasse.Textzeilen := 2;
    Optionen.RasterMasse.Zeilenhoehe := 10;
    Optionen.RasterMasse.AbstandX := 20;
    Optionen.RasterMasse.AbstandY := 20;
    Optionen.RasterMasse.RandX := 10;
    Optionen.RasterMasse.RandY := 10;
    Optionen.GrafikSkala := 1;
    Optionen.Skala := 1;
    Optionen.Anzahl := 3;
    Optionen.MitID := True;
    Optionen.MitNummer := True;
    Original^[1][0] := 1;
    Original^[1][1] := 1;
    Original^[1][2] := 1;
    Original^[1][3] := 10;
    Original^[1][5] := 1;
    Original^[2][0] := 2;
    Original^[2][1] := 2;
    Original^[2][2] := 1;
    Original^[2][3] := 20;
    Original^[2][5] := 2;
    PShortString(PAnsiChar(Original) + 408 + 193)^ := 'M';
    PAnsiString(PAnsiChar(Original) + 408 + 72)^ := 'Muster';
    RasterMax := 0;
    ZeichneNachfahrenGrafik(Bild.Canvas, Original^, Ziel^, Quelle,
      Optionen, RasterMax, MaxX, MaxY);
    CheckEquals(2, RasterMax);
    CheckEquals(1, MaxX);
    CheckEquals(1, MaxY);
    CheckEquals('10,20,10,10,20', StringReplace(
      Trim(Quelle.Positionen.Text), #13#10, ',', [rfReplaceAll]));
    CheckEquals('Muster', string(PAnsiString(PAnsiChar(Ziel) + 408 + 72)^));
    Optionen.Vertikal := True;
    Quelle.Positionen.Clear;
    ZeichneNachfahrenGrafik(Bild.Canvas, Original^, Ziel^, Quelle,
      Optionen, RasterMax, MaxX, MaxY);
    CheckEquals(2, MaxY);
    CheckEquals('DS: 10 ID: A', string(GrafikNachfahrenKennung(10, 'A', True, True)));
    CheckEquals('ID: A', string(GrafikNachfahrenKennung(10, 'A', False, True)));
    CheckEquals('DS: 10', string(GrafikNachfahrenKennung(10, '', True, True)));
  finally
    PAnsiString(PAnsiChar(Original) + 408 + 72)^ := '';
    PAnsiString(PAnsiChar(Ziel) + 408 + 72)^ := '';
    Bild.Free;
    Quelle.Positionen.Free;
    Quelle.Free;
    Dispose(Ziel);
    Dispose(Original);
  end;
end;

procedure TForm13ViewModelTests.TestGrafikZeichnenSitzung;
var
  Original, Ziel: PChartRows;
  Quelle: TTestGrafikPersonenQuelle;
  Bild: TBitmap;
  Zustand: TGrafikZeichnenZustand;
  Grenzen: TGrafikScrollGrenzen;
  Modus: Integer;
begin
  New(Original);
  New(Ziel);
  FillChar(Original^, SizeOf(Original^), 0);
  FillChar(Ziel^, SizeOf(Ziel^), 0);
  Quelle := TTestGrafikPersonenQuelle.Create;
  Quelle.Positionen := TStringList.Create;
  Bild := TBitmap.Create;
  try
    Bild.Width := 300;
    Bild.Height := 200;
    FillChar(Zustand, SizeOf(Zustand), 0);
    Zustand.RasterA := Original;
    Zustand.RasterB := Ziel;
    Zustand.Masse.BoxBreite := 80;
    Zustand.Masse.Textzeilen := 2;
    Zustand.Masse.Zeilenhoehe := 10;
    Zustand.Masse.AbstandX := 20;
    Zustand.Masse.AbstandY := 20;
    Zustand.Masse.RandX := 10;
    Zustand.Masse.RandY := 10;
    Zustand.GrafikSkala := 1;
    Zustand.Skala := 1;
    Zustand.Proband := 7;
    Zustand.Generationen := 2;
    Zustand.Anzahl := 3;
    Original^[1][0] := 1;
    Original^[1][1] := 1;
    Original^[1][2] := 1;
    Original^[1][3] := 10;
    Original^[1][5] := 1;
    Original^[2][2] := 1;
    PAnsiString(PAnsiChar(Original) + 408 + 72)^ := 'Muster';
    for Modus := 0 to 3 do
    begin
      Quelle.Positionen.Clear;
      ZeichneGrafikSitzung(Bild.Canvas, Quelle, Modus < 2,
        Odd(Modus), True, Zustand, Grenzen);
      if Modus < 2 then
        CheckEquals('7,10,0', StringReplace(Trim(Quelle.Positionen.Text),
          #13#10, ',', [rfReplaceAll]))
      else
        CheckEquals('10,0,10,10', StringReplace(Trim(Quelle.Positionen.Text),
          #13#10, ',', [rfReplaceAll]));
      if Modus = 0 then CheckEquals(210, Grenzen.X)
      else CheckEquals((Zustand.MaxX + 1) * 100 + 10, Grenzen.X);
      CheckEquals(Zustand.MaxY * 50 + 10, Grenzen.Y);
    end;
  finally
    PAnsiString(PAnsiChar(Original) + 408 + 72)^ := '';
    PAnsiString(PAnsiChar(Ziel) + 408 + 72)^ := '';
    Bild.Free;
    Quelle.Positionen.Free;
    Quelle.Free;
    Dispose(Ziel);
    Dispose(Original);
  end;
end;

procedure TForm13ViewModelTests.TestGrafikLayoutSitzung;
var
  Raster: PChartRows;
  Koordinaten: PGrafikVorfahrenKoordinaten;
  Slots: TGrafikTextSlots;
  Quelle: TTestGrafikTextQuelle;
  Vorschau, Ausgabe, Druck: TBitmap;
  Zustand: TGrafikLayoutZustand;
  I, VorherigeBreite: Integer;
begin
  New(Raster);
  New(Koordinaten);
  FillChar(Raster^, SizeOf(Raster^), 0);
  FillChar(Koordinaten^, SizeOf(Koordinaten^), 0);
  FillChar(Zustand, SizeOf(Zustand), 0);
  Quelle := TTestGrafikTextQuelle.Create;
  Quelle.Aufrufe := TStringList.Create;
  Vorschau := TBitmap.Create;
  Ausgabe := TBitmap.Create;
  Druck := TBitmap.Create;
  try
    Zustand.Zeichnen.RasterA := Raster;
    Zustand.Zeichnen.GrafikSkala := 1;
    Zustand.Zeichnen.Generationen := 2;
    Zustand.Zeichnen.Anzahl := 2;
    Zustand.VorfahrenKoordinaten := Koordinaten;
    Zustand.TextSlots := @Slots;
    Zustand.Modus := 'Vorgr';
    Zustand.Schrift := 'Arial';
    Zustand.Religion := True;
    Zustand.Hausname := True;
    Zustand.Zusatzbreite := 20;
    Raster^[1][2] := 1;
    Raster^[1][3] := 10;
    Raster^[1][5] := 1;
    Koordinaten^[2] := 1;
    VorherigeBreite := gIntWert1311;
    BereiteGrafikSitzungVor(Vorschau.Canvas, Vorschau.Canvas, Druck.Canvas,
      Quelle, True, True, True, 23, 31, Zustand);
    CheckEquals('10:0:Vorgr:101', Trim(Quelle.Aufrufe.Text));
    CheckEquals(23, Zustand.Zeichnen.Masse.ScrollX);
    CheckEquals(31, Zustand.Zeichnen.Masse.ScrollY);
    CheckEquals('', string(PAnsiString(PAnsiChar(Raster) + 408 + 72 + 14 * 4)^));
    CheckEquals(VorherigeBreite, gIntWert1311);
    Quelle.Aufrufe.Clear;
    BereiteGrafikSitzungVor(Ausgabe.Canvas, Vorschau.Canvas, Druck.Canvas,
      Quelle, True, False, False, 23, 31, Zustand);
    CheckEquals('10:0:Vorgr:101', Trim(Quelle.Aufrufe.Text));
    CheckEquals(0, Zustand.Zeichnen.Masse.ScrollX);
    CheckEquals(0, Zustand.Zeichnen.Masse.ScrollY);
    CheckEquals('Z14', string(PAnsiString(PAnsiChar(Raster) + 408 + 72 + 14 * 4)^));
    CheckEquals(VorherigeBreite, gIntWert1311);
  finally
    for I := 0 to 19 do
      PAnsiString(PAnsiChar(Raster) + 408 + 72 + 4 * I)^ := '';
    Druck.Free;
    Ausgabe.Free;
    Vorschau.Free;
    Quelle.Aufrufe.Free;
    Quelle.Free;
    Dispose(Koordinaten);
    Dispose(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestGrafikErmittlungSitzung;
var
  RasterA, RasterB: PChartRows;
  Koordinaten: PGrafikVorfahrenKoordinaten;
  X, Y: PGrafikQuellKoordinaten;
  Slots: TGrafikTextSlots;
  NachQuelle: TTestNachfahrenGrafikQuelle;
  VorQuelle: TTestVorfahrenGrafikQuelle;
  Bild: TBitmap;
  Zustand: TGrafikErmittlungZustand;
  VorherigeBreite: Integer;
begin
  New(RasterA);
  New(RasterB);
  New(Koordinaten);
  New(X);
  New(Y);
  FillChar(RasterA^, SizeOf(RasterA^), 0);
  FillChar(RasterB^, SizeOf(RasterB^), 0);
  FillChar(Koordinaten^, SizeOf(Koordinaten^), 0);
  FillChar(X^, SizeOf(X^), 0);
  FillChar(Y^, SizeOf(Y^), 0);
  FillChar(Zustand, SizeOf(Zustand), 0);
  NachQuelle := TTestNachfahrenGrafikQuelle.Create;
  VorQuelle := TTestVorfahrenGrafikQuelle.Create;
  VorQuelle.Aufrufe := TStringList.Create;
  Bild := TBitmap.Create;
  try
    Zustand.Layout.Zeichnen.RasterA := RasterA;
    Zustand.Layout.Zeichnen.RasterB := RasterB;
    Zustand.Layout.Zeichnen.GrafikSkala := 1;
    Zustand.Layout.Zeichnen.Masse.BoxBreite := 100;
    Zustand.Layout.Zeichnen.MitBild := True;
    Zustand.Layout.QuellX := X;
    Zustand.Layout.QuellY := Y;
    Zustand.Layout.VorfahrenKoordinaten := Koordinaten;
    Zustand.Layout.TextSlots := @Slots;
    Zustand.Layout.Modus := 'Nachgr1';
    Zustand.WunschGenerationen := 4;
    RasterA^[1][2] := 1;
    VorherigeBreite := gIntWert1311;
    ErmittleNachfahrenInSitzung(Bild.Canvas, NachQuelle, Zustand);
    CheckFalse(Zustand.Gefunden);
    CheckEquals(0, RasterA^[1][2]);
    CheckEquals(110, Zustand.Layout.Zeichnen.Masse.BoxBreite);
    CheckEquals(20, Zustand.Layout.Zeichnen.Masse.AbstandX);
    CheckEquals(VorherigeBreite, gIntWert1311);
    Zustand.Layout.Zeichnen.Proband := 1;
    Zustand.Layout.Modus := 'Vorgr1';
    Zustand.Verschiebung := 1;
    ErmittleVorfahrenInSitzung(VorQuelle, True, Zustand);
    CheckEquals(3, Zustand.Generation);
    CheckEquals(5, Zustand.Layout.Zeichnen.Anzahl);
    CheckEquals(4, Zustand.Verschiedene);
    CheckEquals(120, Zustand.Layout.Zeichnen.Masse.BoxBreite);
    CheckEquals(VorherigeBreite, gIntWert1311);
    Check(Zustand.Erfolgreich);
    VorQuelle.FehlerBeiOeffnen := True;
    try
      ErmittleVorfahrenInSitzung(VorQuelle, True, Zustand);
      Fail('Ein Quellenfehler muss weitergereicht werden');
    except
      on E: Exception do CheckEquals('Testfehler Grafikquelle', E.Message);
    end;
    CheckFalse(Zustand.Erfolgreich);
  finally
    Bild.Free;
    VorQuelle.Aufrufe.Free;
    VorQuelle.Free;
    NachQuelle.Free;
    Dispose(Y);
    Dispose(X);
    Dispose(Koordinaten);
    Dispose(RasterB);
    Dispose(RasterA);
  end;
end;

procedure TForm13ViewModelTests.TestGrafikAltzustandSchreibtNurErgebnisse;
var
  Layout: TGrafikLayoutZustand;
  Zeichnen: TGrafikZeichnenZustand;
  Ermittlung: TGrafikErmittlungZustand;
  Alt136, Alt137, Alt138: Integer;
  AltVerschiebung: Extended;
begin
  Alt136 := gIntWert136;
  Alt137 := gIntWert137;
  Alt138 := gIntWert138;
  AltVerschiebung := gNumWert13;
  try
    Layout := LeseGrafikLayoutAltzustand;
    Layout.Zeichnen.MaxX := Alt136 + 10;
    Layout.Zeichnen.MaxY := Alt138 + 20;
    Layout.Zeichnen.RasterMaximum := Alt137 + 30;
    SchreibeGrafikLayoutAltzustand(Layout, True);
    CheckEquals(Alt136, gIntWert136);
    CheckEquals(Alt138, gIntWert138);
    CheckEquals(Alt137 + 30, gIntWert137);
    Zeichnen := LeseGrafikZeichnenAltzustand;
    Zeichnen.RasterMaximum := Alt137 + 40;
    SchreibeGrafikZeichnenAltzustand(Zeichnen, True);
    CheckEquals(Alt137 + 30, gIntWert137);
    Ermittlung := LeseGrafikErmittlungAltzustand;
    Ermittlung.Verschiebung := AltVerschiebung + 1;
    Ermittlung.Layout.Zeichnen.MaxY := Alt138 + 50;
    SchreibeGrafikErmittlungAltzustand(Ermittlung, False);
    Check(gNumWert13 = AltVerschiebung);
    CheckEquals(Alt138, gIntWert138);
  finally
    gIntWert136 := Alt136;
    gIntWert137 := Alt137;
    gIntWert138 := Alt138;
    gNumWert13 := AltVerschiebung;
  end;
end;

function TForm13ViewModelTests.ZeichneExportTest(ACanvas: TCanvas): Boolean;
begin
  Inc(FExportAufrufe);
  if FExportFehler then raise Exception.Create('Zeichenfehler');
  ACanvas.TextOut(1, 1, 'Test');
  Result := FExportErgebnis;
end;

procedure TForm13ViewModelTests.TestGrafikExportDienst;
var
  Jpeg: TJPEGImage;
  Metadatei: TMetafile;
begin
  FExportAufrufe := 0;
  FExportFehler := False;
  FExportErgebnis := True;
  Jpeg := ErzeugeGrafikJpeg(64, 48, 1, ZeichneExportTest);
  try
    CheckEquals(64, Jpeg.Width);
    CheckEquals(48, Jpeg.Height);
    CheckEquals(1, FExportAufrufe);
  finally
    Jpeg.Free;
  end;
  Metadatei := ErzeugeGrafikMetadatei(ZeichneExportTest);
  try
    Check(Metadatei.Width > 0);
    Check(Metadatei.Height > 0);
    CheckEquals(2, FExportAufrufe);
  finally
    Metadatei.Free;
  end;
  Metadatei := ErzeugeGrafikMetadateiMitGroesse(ZeichneExportTest, 2400, 1700);
  try
    Check((Metadatei.Width > 0) and (Metadatei.Width < 10000),
      'Bemessene Metadatei darf nicht auf die 32760-Vorgabe zurueckfallen');
    Check((Metadatei.Height > 0) and (Metadatei.Height < 10000),
      'Bemessene Metadatei darf nicht auf die 32760-Vorgabe zurueckfallen');
  finally
    Metadatei.Free;
  end;
  FExportErgebnis := False;
  try
    Metadatei := ErzeugeGrafikMetadatei(ZeichneExportTest);
    Metadatei.Free;
    Fail('Unbekannter Grafikmodus muss abgewiesen werden');
  except
    on E: Exception do CheckEquals('Unbekannter Grafikmodus.', E.Message);
  end;
  FExportFehler := True;
  try
    Jpeg := ErzeugeGrafikJpeg(64, 48, 1, ZeichneExportTest);
    Jpeg.Free;
    Fail('Zeichenfehler muss weitergereicht werden');
  except
    on E: Exception do CheckEquals('Zeichenfehler', E.Message);
  end;
end;

procedure TForm13ViewModelTests.TestNachfahrenElternzeilen;
var
  Raster: ^TChartRows;
begin
  New(Raster);
  FillChar(Raster^, SizeOf(Raster^), 0);
  try
    Raster^[1][3] := 100;
    Raster^[2][3] := 200;
    Raster^[3][3] := 100;
    Raster^[1][5] := 1;
    Raster^[2][5] := 1;
    Raster^[3][5] := 1;
    Raster^[2][10] := 1;
    Raster^[2][11] := 1;
    Raster^[4][3] := 300;
    Raster^[4][5] := 2;
    Raster^[4][7] := 100;
    Raster^[4][8] := 200;
    Raster^[5][3] := 301;
    Raster^[5][5] := 2;
    Raster^[5][7] := 100;
    Raster^[6][3] := 302;
    Raster^[6][5] := 2;
    Raster^[6][8] := 200;
    LoeseNachfahrenElternzeilenAuf(Raster^, 7);
    CheckEquals(1, Raster^[4][7], 'Eindeutiges Paar bestimmt den Vater');
    CheckEquals(2, Raster^[4][8], 'Eindeutiges Paar bestimmt die Mutter');
    CheckEquals(0, Raster^[5][7], 'Mehrfach vorkommender Vater bleibt offen');
    CheckEquals(2, Raster^[6][8], 'Einzeln eindeutige Mutter wird zugeordnet');
    Raster^[3][10] := 2;
    Raster^[3][11] := 1;
    Raster^[4][7] := 100;
    Raster^[4][8] := 200;
    LoeseNachfahrenElternzeilenAuf(Raster^, 7);
    CheckEquals(0, Raster^[4][7], 'Mehrdeutige Paare bleiben offen');
    CheckEquals(0, Raster^[4][8], 'Mehrdeutige Paare bleiben offen');
  finally
    Dispose(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestNachfahrenPersonFoto;
var
  Raster: ^TChartRows;
  Bild, Foto: TBitmap;
  JpegBild: TJPEGImage;
  Masse: TGrafikPersonMasse;
  TempPfad, TempDatei: array[0..MAX_PATH] of Char;
  JpegPfad: string;
  DateiHandle: THandle;
  Fehler: Boolean;
  Farbe: TColor;
begin
  Check(GetTempPath(SizeOf(TempPfad), TempPfad) > 0);
  Check(GetTempFileName(TempPfad, 'ahn', 0, TempDatei) <> 0);
  JpegPfad := string(TempDatei) + '.jpg';
  DateiHandle := CreateFile(PChar(JpegPfad), GENERIC_WRITE, 0, nil,
    CREATE_NEW, FILE_ATTRIBUTE_TEMPORARY, 0);
  if DateiHandle = INVALID_HANDLE_VALUE then
  begin
    DeleteFile(TempDatei);
    Fail('Testdatei konnte nicht exklusiv angelegt werden');
  end;
  CloseHandle(DateiHandle);
  New(Raster);
  FillChar(Raster^, SizeOf(Raster^), 0);
  Bild := TBitmap.Create;
  Foto := TBitmap.Create;
  JpegBild := TJPEGImage.Create;
  try
    Bild.Width := 200;
    Bild.Height := 100;
    Bild.Canvas.Brush.Color := clWhite;
    Bild.Canvas.FillRect(Rect(0, 0, 200, 100));
    Foto.Width := 80;
    Foto.Height := 40;
    Foto.Canvas.Brush.Color := clRed;
    Foto.Canvas.FillRect(Rect(0, 0, 80, 40));
    JpegBild.Assign(Foto);
    JpegBild.SaveToFile(JpegPfad);
    FillChar(Masse, SizeOf(Masse), 0);
    Masse.BoxBreite := 120;
    Masse.Textzeilen := 2;
    Masse.Zeilenhoehe := 10;
    Masse.Skala := 1;
    Masse.MitBild := True;
    Raster^[1][0] := 20;
    Raster^[1][1] := 20;
    PShortString(PAnsiChar(Raster) + 408 + 322)^ := JpegPfad;
    ZeichneNachfahrenPerson(Bild.Canvas, Raster^, 1, Masse);
    Farbe := ColorToRGB(Bild.Canvas.Pixels[30, 25]);
    Check(GetRValue(Farbe) > 200, 'JPEG wird in die Personenbox gezeichnet');
    Check(GetGValue(Farbe) < 40, 'JPEG behalt seine Farbe');
    Bild.Canvas.Brush.Style := bsSolid;
    Bild.Canvas.Brush.Color := clWhite;
    Bild.Canvas.FillRect(Rect(0, 0, 200, 100));
    ZeichneVorfahrenPerson(Bild.Canvas, Raster^, 1, Masse);
    Farbe := ColorToRGB(Bild.Canvas.Pixels[30, 25]);
    Check(GetRValue(Farbe) > 200, 'Auch Vorfahrenbilder werden gezeichnet');
    Check(GetGValue(Farbe) < 40);
    PShortString(PAnsiChar(Raster) + 408 + 322)^ := string(TempDatei) + '-fehlt.jpg';
    Fehler := False;
    try
      ZeichneNachfahrenPerson(Bild.Canvas, Raster^, 1, Masse);
    except
      on E: Exception do Fehler := True;
    end;
    Check(Fehler, 'Fehlende Bilder melden weiterhin einen Fehler');
  finally
    JpegBild.Free;
    Foto.Free;
    Bild.Free;
    Dispose(Raster);
    DeleteFile(PChar(JpegPfad));
    DeleteFile(TempDatei);
  end;
end;

procedure TForm13ViewModelTests.TestNachfahrenPersonZeichnen;
var
  Raster: ^TChartRows;
  Bild: TBitmap;
  Masse: TGrafikPersonMasse;
begin
  New(Raster);
  FillChar(Raster^, SizeOf(Raster^), 0);
  Bild := TBitmap.Create;
  try
    Bild.Width := 250;
    Bild.Height := 160;
    Bild.Canvas.Brush.Color := clWhite;
    Bild.Canvas.FillRect(Rect(0, 0, Bild.Width, Bild.Height));
    FillChar(Masse, SizeOf(Masse), 0);
    Masse.BoxBreite := 120;
    Masse.Textzeilen := 5;
    Masse.Zeilenhoehe := 15;
    Masse.Skala := 1;
    Raster^[1][0] := 20;
    Raster^[1][1] := 20;
    PShortString(PAnsiChar(Raster) + 408 + 193)^ := 'M';
    PAnsiString(PAnsiChar(Raster) + 408 + 72)^ := 'Name#';
    PAnsiString(PAnsiChar(Raster) + 408 + 84)^ := 'Ende#';
    PAnsiString(PAnsiChar(Raster) + 408 + 88)^ := 'Fuenfte#';
    ZeichneNachfahrenPerson(Bild.Canvas, Raster^, 1, Masse);
    CheckEquals('Name', string(PAnsiString(PAnsiChar(Raster) + 408 + 72)^));
    CheckEquals('Ende', string(PAnsiString(PAnsiChar(Raster) + 408 + 84)^));
    CheckEquals('Fuenfte#', string(PAnsiString(PAnsiChar(Raster) + 408 + 88)^));
    CheckEquals(Integer(clBlack), Integer(Bild.Canvas.Pixels[20, 20]),
      'Maennliche Personenbox hat eine rechteckige Ecke');
    Bild.Canvas.Brush.Style := bsSolid;
    Bild.Canvas.Brush.Color := clWhite;
    Bild.Canvas.FillRect(Rect(0, 0, Bild.Width, Bild.Height));
    PShortString(PAnsiChar(Raster) + 408 + 193)^ := 'W';
    ZeichneNachfahrenPerson(Bild.Canvas, Raster^, 1, Masse);
    CheckEquals(Integer(clWhite), Integer(Bild.Canvas.Pixels[20, 20]),
      'Weibliche Personenbox hat eine abgerundete Ecke');
    Bild.Canvas.Brush.Style := bsSolid;
    Bild.Canvas.Brush.Color := clWhite;
    Bild.Canvas.FillRect(Rect(0, 0, Bild.Width, Bild.Height));
    PShortString(PAnsiChar(Raster) + 408 + 193)^ := 'X';
    PAnsiString(PAnsiChar(Raster) + 408 + 72)^ := 'Vorfahre#';
    ZeichneVorfahrenPerson(Bild.Canvas, Raster^, 1, Masse);
    CheckEquals('Vorfahre', string(PAnsiString(PAnsiChar(Raster) + 408 + 72)^));
    CheckEquals(Integer(clWhite), Integer(Bild.Canvas.Pixels[20, 20]),
      'Vorfahren mit Geschlecht X erhalten historisch keinen Rahmen');
  finally
    PAnsiString(PAnsiChar(Raster) + 408 + 72)^ := '';
    PAnsiString(PAnsiChar(Raster) + 408 + 84)^ := '';
    PAnsiString(PAnsiChar(Raster) + 408 + 88)^ := '';
    Bild.Free;
    Dispose(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestNachfahrenReferenzen;
var
  Raster: ^TChartRows;
  I: Integer;
begin
  New(Raster);
  FillChar(Raster^, SizeOf(Raster^), 0);
  try
    for I := 1 to 4 do
      Raster^[I][2] := 1;
    Raster^[1][3] := 100;
    Raster^[2][3] := 200;
    Raster^[3][3] := 1;
    Raster^[4][3] := 2;
    Raster^[3][7] := 100;
    Raster^[3][8] := 200;
    Raster^[3][10] := 100;
    Raster^[4][7] := 999;
    for I := 1 to 4 do
      OrdneNachfahrenElternZu(Raster^, I);
    for I := 1 to 4 do
      OrdneNachfahrenPartnerZu(Raster^, I);
    CheckEquals(1, Raster^[3][7]);
    CheckEquals(2, Raster^[3][8]);
    CheckEquals(2, Raster^[3][10]);
    CheckEquals(999, Raster^[4][7]);
    CheckEquals(0, Raster^[4][8]);
    CheckEquals('*', string(PShortString(PAnsiChar(Raster) + 3 * 408 + 316)^));
    CheckEquals('*', string(PShortString(PAnsiChar(Raster) + 3 * 408 + 318)^));
    CheckEquals('*', string(PShortString(PAnsiChar(Raster) + 3 * 408 + 320)^));
  finally
    Dispose(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestVorfahrenErmittlungNormalisieren;
var
  Raster: ^TChartRows;
  Quelle: array[0..305] of Integer;
  MaxY: Integer;
begin
  New(Raster);
  FillChar(Raster^, SizeOf(Raster^), 0);
  FillChar(Quelle, SizeOf(Quelle), 0);
  try
    Raster^[1][2] := 1;
    Raster^[1][1] := 3;
    Raster^[1][5] := 1;
    Raster^[2][2] := 2;
    Raster^[2][1] := 5;
    Raster^[2][5] := 3;
    MaxY := 99;
    NormalisiereVorfahrenErmittlung(Raster^, Quelle, 'Vorgr1', 4, 2, 5, MaxY);
    CheckEquals(5, Raster^[1][1]);
    CheckEquals(7, Raster^[2][1]);
    CheckEquals(7, MaxY);
    CheckEquals(0, Quelle[1]);
    Raster^[1][1] := 3;
    Raster^[2][1] := 5;
    NormalisiereVorfahrenErmittlung(Raster^, Quelle, 'Vorgr2', 4, 2, 5, MaxY);
    CheckEquals(2, Raster^[1][1]);
    CheckEquals(5, Raster^[2][1]);
    CheckEquals(2, Quelle[1]);
    CheckEquals(0, Quelle[103]);
    CheckEquals(2, MaxY);
    MaxY := 77;
    NormalisiereVorfahrenErmittlung(Raster^, Quelle, 'Vorgr2', 3, 2, 5, MaxY);
    CheckEquals(77, MaxY);
    CheckEquals(2, Raster^[1][1]);
  finally
    Dispose(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestVorfahrenKoordinaten;
type
  TRasterMitNachbar = record
    Raster: TChartRows;
    Nachbar: array[0..2] of Integer;
  end;
var
  Ziel: ^TRasterMitNachbar;
  Quelle: array of Integer;
begin
  New(Ziel);
  FillChar(Ziel^, SizeOf(Ziel^), 0);
  SetLength(Quelle, 102 * 9999);
  try
    Quelle[0] := 4;
    Quelle[1] := 5;
    Quelle[2] := 1;
    Quelle[102] := 8;
    Quelle[103] := 3;
    Quelle[104] := 2;
    Quelle[102 * 9998] := 11;
    Quelle[102 * 9998 + 1] := 12;
    Quelle[102 * 9998 + 2] := 13;
    Ziel^.Nachbar[0] := 42;
    Ziel^.Nachbar[1] := 43;
    Ziel^.Nachbar[2] := 44;
    UebertrageVorfahrenKoordinaten(Ziel^.Raster, Quelle);
    CheckEquals(4, Ziel^.Raster[1][0]);
    CheckEquals(5, Ziel^.Raster[1][1]);
    CheckEquals(1, Ziel^.Raster[1][2]);
    CheckEquals(11, Ziel^.Raster[9999][0]);
    CheckEquals(12, Ziel^.Raster[9999][1]);
    CheckEquals(13, Ziel^.Raster[9999][2]);
    CheckEquals(42, Ziel^.Nachbar[0]);
    CheckEquals(43, Ziel^.Nachbar[1]);
    CheckEquals(44, Ziel^.Nachbar[2]);
    CheckEquals(7, VorfahrenRasterMaximum(Ziel^.Raster, 0));
    CheckEquals(4, VorfahrenRasterMaximum(Ziel^.Raster, 1));
    Ziel^.Raster[1][2] := 0;
    CheckEquals(-1, VorfahrenRasterMaximum(Ziel^.Raster, 0));
  finally
    Dispose(Ziel);
  end;
end;

procedure TForm13ViewModelTests.TestVorfahrenRasterGrenzen;
var
  Raster: ^TChartRows;
  Masse: TGrafikRasterMasse;
  MaxX, MaxY: Integer;
begin
  New(Raster);
  FillChar(Raster^, SizeOf(Raster^), 0);
  FillChar(Masse, SizeOf(Masse), 0);
  try
    Masse.BoxBreite := 100;
    Masse.Textzeilen := 2;
    Masse.Zeilenhoehe := 10;
    Masse.AbstandX := 20;
    Masse.AbstandY := 30;
    Masse.Einzug := 5;
    Masse.RandX := 10;
    Masse.RandY := 7;
    Masse.ScrollX := 4;
    Masse.ScrollY := 3;
    Raster^[1][2] := 1;
    Raster^[1][3] := 42;
    Raster^[1][0] := 250;
    Raster^[1][1] := 134;
    Raster^[1][5] := 3;
    Raster^[2][2] := 1;
    Raster^[2][0] := -100;
    VerschiebeVorfahrenRaster(Raster^, Masse);
    CheckEquals(6, Raster^[1][0]);
    CheckEquals(-100, Raster^[2][0], 'Leere Zeilen bleiben unveraendert');
    MaxX := 0;
    MaxY := 0;
    AktualisiereVorfahrenGrenzen(Raster^, 1, Masse, False, MaxX, MaxY);
    CheckEquals(3, MaxX);
    CheckEquals(2, MaxY);
    Raster^[1][0] := 266;
    MaxX := 0;
    MaxY := 0;
    AktualisiereVorfahrenGrenzen(Raster^, 1, Masse, True, MaxX, MaxY);
    CheckEquals(2, MaxX);
    CheckEquals(3, MaxY);
    Raster^[1][0] := 5;
    VerschiebeVorfahrenRaster(Raster^, Masse);
    CheckEquals(5, Raster^[1][0], 'Keine Verschiebung links vom Rand');
  finally
    Dispose(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestNachfahrenRasterInitialisierung;
type
  TRasterMitNachbar = record
    Raster: TChartRows;
    Nachbar: array[0..12] of Integer;
  end;
var
  A, B: ^TRasterMitNachbar;
  X, Y: array[0..3] of Integer;
begin
  New(A);
  New(B);
  FillChar(A^, SizeOf(A^), 0);
  FillChar(B^, SizeOf(B^), 0);
  try
    A^.Nachbar[0] := 111;
    B^.Nachbar[0] := 222;
    A^.Raster[9999][2] := 9;
    B^.Raster[1][9] := 7;
    PShortString(PAnsiChar(@A^.Raster) + 408 + 316)^ := '*';
    InitialisiereNachfahrenRaster(A^.Raster, B^.Raster);
    CheckEquals(111, A^.Nachbar[0]);
    CheckEquals(222, B^.Nachbar[0]);
    CheckEquals(0, A^.Raster[9999][2]);
    CheckEquals(0, B^.Raster[1][9]);
    CheckEquals(#0, string(PShortString(PAnsiChar(@A^.Raster) + 408 + 316)^));
    A^.Raster[1][2] := 1;
    A^.Raster[1][0] := 4;
    A^.Raster[1][1] := 5;
    A^.Raster[1][5] := 2;
    A^.Raster[2][2] := 2;
    A^.Raster[2][0] := 6;
    A^.Raster[2][1] := 7;
    A^.Raster[2][5] := 3;
    CheckEquals(3, SchliesseNachfahrenRasterAb(A^.Raster, X, Y));
    CheckEquals(4, X[1]);
    CheckEquals(5, Y[1]);
    CheckEquals(6, X[2]);
    CheckEquals(7, Y[2]);
  finally
    Dispose(B);
    Dispose(A);
  end;
end;

procedure TForm13ViewModelTests.TestNachfahrenRasterVorbereitung;
var
  Quelle, Ziel: ^TChartRows;
  Masse: TGrafikRasterMasse;
  MaxX: Integer;
begin
  New(Quelle);
  New(Ziel);
  FillChar(Quelle^, SizeOf(Quelle^), 0);
  FillChar(Ziel^, SizeOf(Ziel^), 0);
  try
    FillChar(Masse, SizeOf(Masse), 0);
    Masse.BoxBreite := 100;
    Masse.Textzeilen := 2;
    Masse.Zeilenhoehe := 10;
    Masse.AbstandX := 20;
    Masse.AbstandY := 30;
    Masse.Einzug := 5;
    Masse.RandX := 10;
    Masse.RandY := 7;
    Masse.ScrollX := 4;
    Masse.ScrollY := 3;
    Quelle^[1][0] := 3;
    Quelle^[1][1] := 2;
    Quelle^[1][2] := 1;
    Quelle^[1][3] := 42;
    PShortString(PAnsiChar(Quelle) + 408 + 193)^ := 'w';
    PAnsiString(PAnsiChar(Quelle) + 408 + 72)^ := 'Grafiktext';
    MaxX := 0;
    BereiteNachfahrenZeileVor(Quelle^, Ziel^, 1, Masse, MaxX);
    CheckEquals(246, Ziel^[1][0]);
    CheckEquals(69, Ziel^[1][1]);
    CheckEquals(42, Ziel^[1][3]);
    CheckEquals(3, MaxX);
    CheckEquals('W', string(PShortString(PAnsiChar(Ziel) + 408 + 193)^));
    CheckEquals('Grafiktext', string(PAnsiString(PAnsiChar(Ziel) + 408 + 72)^));
    Quelle^[1][16] := $00005678;
    Ziel^[1][16] := $12340000;
    BereiteVorfahrenZeileVor(Quelle^, Ziel^, 1, 3, Masse);
    CheckEquals(6, Ziel^[1][0]);
    CheckEquals(69, Ziel^[1][1]);
    CheckEquals($12345678, Ziel^[1][16], 'Nur das untere Wort wird kopiert');
    CheckEquals('w', string(PShortString(PAnsiChar(Ziel) + 408 + 193)^));
    CheckEquals('Grafiktext', string(PAnsiString(PAnsiChar(Ziel) + 408 + 72)^));
    BereiteVorfahrenZeileVor(Quelle^, Ziel^, 1, 1, Masse);
    CheckEquals(246, Ziel^[1][0]);
    Quelle^[1][0] := 6;
    BereiteVorfahrenZeileVor(Quelle^, Ziel^, 1, 1, Masse, True);
    CheckEquals(246, Ziel^[1][0],
      'Halbspaltenposition wird auf dieselbe Pixelposition abgebildet');
  finally
    PAnsiString(PAnsiChar(Quelle) + 408 + 72)^ := '';
    PAnsiString(PAnsiChar(Ziel) + 408 + 72)^ := '';
    Dispose(Ziel);
    Dispose(Quelle);
  end;
end;

procedure TTestVerwandtschaftsQuelle.Oeffne;
begin
end;

function TTestVerwandtschaftsQuelle.SuchePerson(ANummer: Integer;
  out APerson: TVerwandtschaftPerson): Boolean;
begin
  Result := (ANummer >= 1) and (ANummer <= 4);
  APerson.Nummer := ANummer;
  APerson.Vater := 0;
  APerson.Mutter := 0;
  if ANummer = 1 then APerson.Vater := 3;
  if ANummer = 2 then APerson.Mutter := 3;
end;

function TTestVerwandtschaftsQuelle.SucheVerbindungen(ANummer: Integer): Boolean;
begin
  Result := False;
end;

function TTestVerwandtschaftsQuelle.VerbindungVerfuegbar: Boolean;
begin
  Result := False;
end;

function TTestVerwandtschaftsQuelle.VerbindungsPerson: Integer;
begin
  Result := 0;
end;

function TTestVerwandtschaftsQuelle.VerbindungsPartner: Integer;
begin
  Result := 0;
end;

procedure TTestVerwandtschaftsQuelle.NaechsteVerbindung;
begin
end;

procedure TForm13ViewModelTests.TestVerwandtschaftsPruefung;
var
  Quelle: TTestVerwandtschaftsQuelle;
begin
  Quelle := TTestVerwandtschaftsQuelle.Create;
  try
    Check(HabenGemeinsameVorfahren(Quelle, 1, 2));
    Check(HabenGemeinsameVorfahren(Quelle, 1, 3));
    Check(not HabenGemeinsameVorfahren(Quelle, 1, 4));
    Check(not HabenGemeinsameVorfahren(Quelle, 1, 99));
  finally
    Quelle.Free;
  end;
end;

procedure TForm13ViewModelTests.MerkeGrafiklinie(X1, Y1, X2, Y2: Integer);
begin
  FLinien.Add(Format('%d,%d-%d,%d', [X1, Y1, X2, Y2]));
end;

procedure TForm13ViewModelTests.TestVorfahrenLinien;
var
  Raster: ^TChartRows;
begin
  New(Raster);
  FillChar(Raster^, SizeOf(Raster^), 0);
  FLinien := TStringList.Create;
  try
    Raster^[1][0] := 10;
    Raster^[1][1] := 20;
    Raster^[1][2] := 1;
    Raster^[1][3] := 10;
    Raster^[1][5] := 1;
    Raster^[1][7] := 2;
    Raster^[1][8] := 3;
    Raster^[2][0] := 110;
    Raster^[2][1] := 80;
    Raster^[2][2] := 1;
    Raster^[2][3] := 20;
    Raster^[2][5] := 2;
    Raster^[3][0] := 110;
    Raster^[3][1] := 120;
    Raster^[3][2] := 1;
    Raster^[3][3] := 30;
    Raster^[3][5] := 2;
    PShortString(PAnsiChar(Raster) + 3 * 408 + 193)^ := 'W';
    ErzeugeVorfahrenLinien(Raster^, 2, 40, 20, 4, 20, 40, 1,
      False, True, MerkeGrafiklinie);
    CheckEquals(6, FLinien.Count);
    CheckEquals('50,32-60,32', FLinien[0]);
    CheckEquals('60,32-60,92', FLinien[1]);
    CheckEquals('60,92-110,92', FLinien[2]);
    CheckEquals('60,132-110,132', FLinien[5]);
    FLinien.Clear;
    ErzeugeVorfahrenLinien(Raster^, 2, 40, 20, 4, 20, 40, 1,
      True, False, MerkeGrafiklinie);
    CheckEquals(6, FLinien.Count);
    CheckEquals('30,20-30,0', FLinien[0]);
    CheckEquals('130,143-130,164', FLinien[1]);
    CheckEquals('30,0-130,124', FLinien[2]);
    CheckEquals('130,124-130,103', FLinien[3]);
    CheckEquals('130,164-130,144', FLinien[5]);
  finally
    FLinien.Free;
    FLinien := nil;
    Dispose(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestNachfahrenLinien;
var
  Raster: ^TChartRows;
begin
  New(Raster);
  FLinien := TStringList.Create;
  try
    FillChar(Raster^, SizeOf(Raster^), 0);
    Raster^[1][3] := 10;
    Raster^[1][5] := 1;
    Raster^[2][0] := 100;
    Raster^[2][3] := 20;
    Raster^[2][5] := 1;
    Raster^[2][10] := 1;
    Raster^[2][11] := 10;
    Raster^[3][0] := 50;
    Raster^[3][1] := 100;
    Raster^[3][3] := 30;
    Raster^[3][5] := 2;
    Raster^[3][7] := 1;
    Raster^[3][8] := 2;
    ErzeugeNachfahrenLinien(Raster^, 4, 40, 20, 40, 40, True,
      MerkeGrafiklinie);
    CheckEquals(4, FLinien.Count);
    CheckEquals('40,10-100,10', FLinien[0]);
    CheckEquals('70,10-70,80', FLinien[1]);
    CheckEquals('70,80-70,80', FLinien[2]);
    CheckEquals('70,80-70,100', FLinien[3]);
  finally
    FLinien.Free;
    FLinien := nil;
    Dispose(Raster);
  end;
end;

function TForm13ViewModelTests.MesseGrafiktext(const AText: AnsiString;
  AFett: Boolean): Integer;
begin
  Result := Length(AText) * 5;
end;

procedure TForm13ViewModelTests.TestGrafikTextumbruch;
var
  Eingang, Ausgabe: TStringList;
begin
  Eingang := TStringList.Create;
  Ausgabe := TStringList.Create;
  try
    Eingang.Add('Anna Maria');
    Eingang.Add('Ort');
    Eingang.Add('UntrennbaresWort');
    ZerlegeGrafikzeilen(Eingang, Ausgabe, 31, MesseGrafiktext);
    CheckEquals(3, Ausgabe.Count);
    CheckEquals('Anna ', Ausgabe[0]);
    CheckEquals('Maria#', Ausgabe[1]);
    CheckEquals('Ort', Ausgabe[2]);
    Eingang.Clear;
    Eingang.Add('a bbbbbbbb');
    ZerlegeGrafikzeilen(Eingang, Ausgabe, 16, MesseGrafiktext);
    CheckEquals('bb#', Ausgabe[1]);
    Eingang.Clear;
    Eingang.Add('abcdefgh ij');
    ZerlegeGrafikzeilen(Eingang, Ausgabe, 6, MesseGrafiktext);
    Check(Ausgabe.Count > 1, 'Auch bei sehr kleinen Breiten wird beendet');
  finally
    Ausgabe.Free;
    Eingang.Free;
  end;
end;

procedure TForm13ViewModelTests.TestBekenntnisUmbruch;
var
  Eingang, Ausgabe: TStringList;
  I, Anfang, Ende, MarkierteZeilen: Integer;
  Teil, Bekenntnis: AnsiString;
begin
  Eingang := TStringList.Create;
  Ausgabe := TStringList.Create;
  try
    Eingang.Add('Anna' + #1 + ' (evangelisch-katholisch)' + #2);
    ZerlegeGrafikzeilen(Eingang, Ausgabe, 46, MesseGrafiktext);
    Bekenntnis := '';
    MarkierteZeilen := 0;
    for I := 0 to Ausgabe.Count - 1 do
    begin
      Teil := Ausgabe[I];
      Anfang := Pos(#1, Teil);
      Ende := Pos(#2, Teil);
      Check((Anfang = 0) = (Ende = 0), 'Marker bleiben paarweise erhalten');
      if Anfang > 0 then
      begin
        Check(Ende > Anfang, 'Markierung hat eine gueltige Reihenfolge');
        Inc(MarkierteZeilen);
        Bekenntnis := Bekenntnis + Copy(Teil, Anfang + 1, Ende - Anfang - 1);
      end;
    end;
    Check(MarkierteZeilen > 1, 'Bekenntnis wird ueber Zeilen umgebrochen');
    CheckEquals('(evangelisch-katholisch)',
      StringReplace(string(Bekenntnis), ' ', '', [rfReplaceAll]));
  finally
    Ausgabe.Free;
    Eingang.Free;
  end;
end;

procedure TForm13ViewModelTests.TestBekenntnisUmbruchZeichnen;
var
  Raster: ^TChartRows;
  Quelle: TTestGrafikTextQuelle;
  Bild, Normalbild, Fettbild: TBitmap;
  Optionen: TGrafikTextVorbereitungsOptionen;
  Masse: TGrafikPersonMasse;
  Slots: array[0..19] of AnsiString;
  X, Y: array[0..3] of Integer;
  I, J, Anzahl, Maximum, Zeile, Anfang, Ende, StartX, StartY,
    Breite, Hoehe, PixelX, PixelY, FettAbweichungen: Integer;
  Text, Name, Bekenntnis, Verarbeitet: AnsiString;
  Vorfahren: Boolean;
begin
  New(Raster);
  FillChar(Raster^, SizeOf(Raster^), 0);
  Quelle := TTestGrafikTextQuelle.Create;
  Quelle.Aufrufe := TStringList.Create;
  Quelle.TextZeile := 'Maier, Eva' + #1 +
    ' (evangelisch-katholisch)' + #2;
  Bild := TBitmap.Create;
  Normalbild := TBitmap.Create;
  Fettbild := TBitmap.Create;
  try
    Bild.Width := 300;
    Bild.Height := 250;
    Normalbild.Width := Bild.Width;
    Normalbild.Height := Bild.Height;
    Fettbild.Width := Bild.Width;
    Fettbild.Height := Bild.Height;
    Bild.Canvas.Font.Name := 'Arial';
    Bild.Canvas.Font.Size := 10;
    Normalbild.Canvas.Font.Assign(Bild.Canvas.Font);
    Fettbild.Canvas.Font.Assign(Bild.Canvas.Font);
    FillChar(Optionen, SizeOf(Optionen), 0);
    Optionen.Schrift := 'Arial';
    Optionen.Breite := 85;
    Optionen.Folgezeilen := 19;
    Optionen.Skala := 1;
    FillChar(Masse, SizeOf(Masse), 0);
    Masse.Textzeilen := 10;
    Masse.Zeilenhoehe := 22;
    Masse.Skala := 1;
    Raster^[1][0] := 60;
    Raster^[1][1] := 20;
    Raster^[1][2] := 1;
    Raster^[1][3] := 1;
    for J := 0 to 3 do
    begin
      Vorfahren := (J mod 2) = 1;
      if J < 2 then Optionen.Breite := 85
      else Optionen.Breite := 280;
      Masse.BoxBreite := Optionen.Breite;
      Maximum := 0;
      if Vorfahren then
        BereiteVorfahrenTexteVor(Raster^, Quelle, Bild.Canvas, Optionen,
          Slots, Anzahl, Maximum)
      else
        BereiteNachfahrenTexteVor(Raster^, X, Y, False, Quelle, Bild.Canvas,
          Optionen, Slots, Anzahl, Maximum, Verarbeitet);
      Zeile := -1;
      Anfang := 0;
      Ende := 0;
      Text := '';
      for I := 0 to 3 do
      begin
        if (J < 2) and (I = 0) then Continue;
        Text := PAnsiString(PAnsiChar(Raster) + 408 + 72 + 4 * I)^;
        Anfang := Pos(#1, Text);
        Ende := Pos(#2, Text);
        if (Anfang > 0) and (Ende > Anfang) and
          (Trim(Copy(Text, Anfang + 1, Ende - Anfang - 1)) <> '') then
        begin
          Zeile := I;
          Break;
        end;
      end;
      Check(Zeile >= 0, 'Bekenntnis fehlt in der erwarteten Zeile: ' +
        IntToStr(Anzahl) + ' ' + string(Slots[0]) + ' | ' +
        string(Slots[1]) + ' | ' + string(Slots[2]) + ' | ' + string(Slots[3]));
      if J >= 2 then CheckEquals(0, Zeile, 'Ungebrochene Namenszeile');
      Name := Copy(Text, 1, Anfang - 1);
      Bekenntnis := Copy(Text, Anfang + 1, Ende - Anfang - 1);
      if Copy(Text, Length(Text), 1) = '#' then
        Delete(Text, Length(Text), 1);
      Bild.Canvas.Font.Style := [fsBold];
      StartX := Raster^[1][0] +
        Round((Masse.BoxBreite - Bild.Canvas.TextWidth(
          GrafikSichtbarerName(Text))) / 2) +
        Bild.Canvas.TextWidth(Name) + 2;
      StartY := Raster^[1][1] + Zeile * Masse.Zeilenhoehe + 3;
      Bild.Canvas.Brush.Color := clWhite;
      Bild.Canvas.FillRect(Rect(0, 0, Bild.Width, Bild.Height));
      Normalbild.Canvas.Brush.Color := clWhite;
      Normalbild.Canvas.FillRect(Rect(0, 0, Bild.Width, Bild.Height));
      Fettbild.Canvas.Brush.Color := clWhite;
      Fettbild.Canvas.FillRect(Rect(0, 0, Bild.Width, Bild.Height));
      Normalbild.Canvas.Font.Style := [];
      Normalbild.Canvas.TextOut(StartX, StartY, Bekenntnis);
      Fettbild.Canvas.Font.Style := [fsBold];
      Fettbild.Canvas.TextOut(StartX, StartY, Bekenntnis);
      Breite := Fettbild.Canvas.TextWidth(Bekenntnis) + 2;
      Hoehe := Fettbild.Canvas.TextHeight(Bekenntnis);
      if Vorfahren then ZeichneVorfahrenPerson(Bild.Canvas, Raster^, 1, Masse)
      else ZeichneNachfahrenPerson(Bild.Canvas, Raster^, 1, Masse);
      FettAbweichungen := 0;
      for PixelY := StartY to StartY + Hoehe - 1 do
        for PixelX := StartX to StartX + Breite - 1 do
        begin
          if Normalbild.Canvas.Pixels[PixelX, PixelY] <>
            Fettbild.Canvas.Pixels[PixelX, PixelY] then Inc(FettAbweichungen);
          CheckEquals(Integer(Normalbild.Canvas.Pixels[PixelX, PixelY]),
            Integer(Bild.Canvas.Pixels[PixelX, PixelY]),
            'Bekenntnis wird normal statt fett gezeichnet');
        end;
      Check(FettAbweichungen > 0, 'Testschrift unterscheidet fett und normal');
    end;
  finally
    for I := 0 to 19 do
      PAnsiString(PAnsiChar(Raster) + 408 + 72 + 4 * I)^ := '';
    Fettbild.Free;
    Normalbild.Free;
    Bild.Free;
    Quelle.Aufrufe.Free;
    Quelle.Free;
    Dispose(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestGrafikPersonentexte;
var
  Person: TGrafikPerson;
  Verbindungen: TGrafikVerbindungen;
  Optionen: TGrafikTextOptionen;
  Zeilen: TStringList;
begin
  Person.Name := 'Muster';
  Person.Vornamen := 'Anna';
  Person.Religion := 'ev';
  Person.Beruf := 'Lehrerin';
  Person.Hausname := 'Hof';
  Person.Geburt.Tag := '01';
  Person.Geburt.Monat := '02';
  Person.Geburt.Jahr := '1900';
  Person.Geburt.Ort := 'Ort';
  Person.Taufe.Jahr := '1901';
  SetLength(Verbindungen, 1);
  Verbindungen[0].Art := 'Ehe';
  Verbindungen[0].Standesamt.Jahr := '1920';
  Verbindungen[0].Standesamt.Ort := 'Stadt';
  FillChar(Optionen, SizeOf(Optionen), 0);
  Optionen.Religion := True;
  Optionen.Beruf := True;
  Optionen.Hausname := True;
  Optionen.Nachfahren := True;
  Optionen.MitVerbindungen := True;
  Zeilen := TStringList.Create;
  try
    ErzeugeGrafiktexte(Person, Verbindungen, Optionen, Zeilen);
    CheckEquals(5, Zeilen.Count);
    CheckEquals('Muster, Anna' + #1 + ' (ev)' + #2, Zeilen[0]);
    CheckEquals('Lehrerin Hof', Zeilen[1]);
    CheckEquals('* 01.02.1900 Ort', Zeilen[2]);
    CheckEquals('--------', Zeilen[3]);
    Check(Pos('(S)', Zeilen[4]) > 0);
    Check(Pos('Stadt', Zeilen[4]) > 0);
    Optionen.MitVerbindungen := False;
    Optionen.Religion := False;
    ErzeugeGrafiktexte(Person, Verbindungen, Optionen, Zeilen);
    CheckEquals(3, Zeilen.Count);
    CheckEquals('Muster Anna', Zeilen[0]);
  finally
    Zeilen.Free;
  end;
end;

procedure TForm13ViewModelTests.TestRasterVerschieben;
var
  Raster: ^TChartRows;
begin
  New(Raster);
  try
    FillChar(Raster^, SizeOf(Raster^), 0);
    Raster^[1][5] := 2;
    Raster^[2][5] := 2;
    Raster^[1][0] := 3;
    Raster^[2][0] := 3;
    Raster^[3][5] := 1;
    Raster^[3][0] := 2;
    VerschiebeUeberlappendeNachfahren(Raster^, 3, 3);
    CheckEquals(3, Raster^[1][0]);
    CheckEquals(4, Raster^[2][0]);
    CheckEquals(2, Raster^[3][0]);

    FillChar(Raster^, SizeOf(Raster^), 0);
    Raster^[1][3] := 1;
    Raster^[1][5] := 1;
    Raster^[1][6] := 2;
    Raster^[2][3] := 2;
    Raster^[2][5] := 2;
    Raster^[2][0] := 7;
    Raster^[3][3] := 3;
    Raster^[3][5] := 2;
    VerschiebeVorfahrenHorizontal(Raster^, 3, 3, 10, 2);
    CheckEquals(7, Raster^[1][0]);
    CheckEquals(7, Raster^[2][0]);
    CheckEquals(19, Raster^[3][0]);
  finally
    Dispose(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestVorfahrenNormalisierungUnabhaengigesRaster;
var
  Raster: ^TChartRows;
begin
  New(Raster);
  try
    FillChar(Raster^, SizeOf(Raster^), 0);
    Raster^[1][0] := 1;
    Raster^[1][2] := 1;
    Raster^[1][5] := 1;
    Raster^[2][0] := 4;
    Raster^[2][2] := 1;
    Raster^[2][5] := 2;
    NormalisiereHorizontaleVorfahren(Raster^);
    CheckEquals(4, Raster^[1][0]);
    CheckEquals(4, Raster^[2][0]);

    FillChar(Raster^, SizeOf(Raster^), 0);
    Raster^[1][1] := 1;
    Raster^[1][2] := 1;
    Raster^[1][5] := 1;
    Raster^[1][31] := 7;
    Raster^[2][1] := 4;
    Raster^[2][2] := 1;
    Raster^[2][5] := 2;
    NormalisiereVertikaleVorfahren(Raster^);
    CheckEquals(7, Raster^[1][1]);
    CheckEquals(4, Raster^[2][1]);
  finally
    Dispose(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestVorfahrenLueckenfuellungHalbspalten;
var
  Raster: ^TChartRows;
  I: Integer;

  procedure Initialisiere;
  var
    J: Integer;
  begin
    FillChar(Raster^, SizeOf(Raster^), 0);
    for J := 1 to 7 do
    begin
      Raster^[J][2] := J;
      Raster^[J][3] := J;
      if J = 1 then
        Raster^[J][5] := 1
      else if J <= 3 then
        Raster^[J][5] := 2
      else
        Raster^[J][5] := 3;
    end;
    Raster^[1][7] := 2;
    Raster^[1][8] := 3;
    Raster^[2][7] := 4;
    Raster^[2][8] := 5;
    Raster^[3][7] := 6;
    Raster^[3][8] := 7;
    Raster^[1][0] := 1;
    Raster^[2][0] := 1;
    Raster^[3][0] := 4;
    Raster^[4][0] := 1;
    Raster^[5][0] := 2;
    Raster^[6][0] := 4;
    Raster^[7][0] := 5;
  end;

  procedure PruefeInvarianten(AHalbspalten: Integer);
  var
    Z, J, Gen: Integer;
  begin
    for Z := 1 to 7 do
    begin
      if Raster^[Z][7] > 0 then
      begin
        Check(Raster^[Raster^[Z][7]][0] <= Raster^[Z][0],
          'Vater steht nicht rechts vom Kind');
        Check(Raster^[Z][0] - Raster^[Raster^[Z][7]][0] <= AHalbspalten,
          'Vater steht hoechstens k Halbspalten links vom Kind');
        Check(Raster^[Raster^[Z][8]][0] >= Raster^[Z][0],
          'Mutter steht nicht links vom Kind');
        Check(Raster^[Raster^[Z][8]][0] - Raster^[Raster^[Z][7]][0] >= 2,
          'Eltern ueberlappen nicht');
      end;
    end;
    for Gen := 1 to 3 do
      for Z := 1 to 7 do
        if (Raster^[Z][3] > 0) and (Raster^[Z][5] = Gen) then
          for J := Z + 1 to 7 do
            if (Raster^[J][3] > 0) and (Raster^[J][5] = Gen) then
              Check(Abs(Raster^[Z][0] - Raster^[J][0]) >= 2,
                'Personen derselben Generation ueberlappen nicht');
  end;

begin
  New(Raster);
  try
    Initialisiere;
    NormalisiereHorizontaleVorfahren(Raster^);
    CheckEquals(1, Raster^[2][0]);
    CheckEquals(4, Raster^[3][0]);
    CheckEquals(1, Raster^[4][0]);
    CheckEquals(2, Raster^[5][0]);
    CheckEquals(4, Raster^[6][0]);
    CheckEquals(5, Raster^[7][0]);
    OrdneVorfahrenLueckenfuellung(Raster^, 1);
    CheckEquals(7, Raster^[3][0], 'Mutter rueckt um 0,5 Spalte nach links');
    CheckEquals(6, Raster^[6][0], 'Grossvater fuellt die Luecke');
    CheckEquals(8, Raster^[7][0]);
    PruefeInvarianten(1);
    Initialisiere;
    OrdneVorfahrenLueckenfuellung(Raster^, 2);
    CheckEquals(6, Raster^[3][0], 'Mutter rueckt um 1 Spalte nach links');
    CheckEquals(6, Raster^[6][0]);
    CheckEquals(8, Raster^[7][0]);
    PruefeInvarianten(2);
  finally
    Dispose(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestVorfahrenZentriertHalbspalten;
var
  Raster: ^TChartRows;
  I, J, Gen: Integer;
begin
  New(Raster);
  try
    FillChar(Raster^, SizeOf(Raster^), 0);
    for I := 1 to 15 do
    begin
      Raster^[I][2] := I;
      Raster^[I][3] := I;
      if I = 1 then
        Raster^[I][5] := 1
      else if I <= 3 then
        Raster^[I][5] := 2
      else if I <= 7 then
        Raster^[I][5] := 3
      else
        Raster^[I][5] := 4;
    end;
    for I := 1 to 7 do
    begin
      Raster^[I][7] := I * 2;
      Raster^[I][8] := I * 2 + 1;
    end;
    OrdneVorfahrenZentriert(Raster^);
    for I := 1 to 7 do
      CheckEquals(Raster^[I][0] * 2,
        Raster^[I * 2][0] + Raster^[I * 2 + 1][0],
        'Kind exakt mittig zwischen Vater und Mutter');
    for Gen := 1 to 4 do
      for I := 1 to 15 do
        if Raster^[I][5] = Gen then
          for J := I + 1 to 15 do
            if Raster^[J][5] = Gen then
              Check(Abs(Raster^[I][0] - Raster^[J][0]) >= 2,
                'Personen derselben Generation ueberlappen nicht');
  finally
    Dispose(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestGrafikFormatierung;
var
  Text: AnsiString;
begin
  FormatiereGrafikNummer(42, Text);
  CheckEquals('000042', string(Text));
  FormatiereGrafikNummer(1234567, Text);
  CheckEquals('234567', string(Text));
  GrafikGrossbuchstaben('a' + #$E4 + #$F6 + #$FC, Text);
  CheckEquals('A' + #$C4 + #$D6 + #$DC, string(Text));
  FormatiereGrafikDatum('..', Text);
  CheckEquals('', string(Text));
  FormatiereGrafikDatum('HK 1234567', Text);
  CheckEquals('HK 1234567', string(Text));
  FormatiereGrafikDatum('vo.r1870', Text);
  CheckEquals('vor 1870', string(Text));
  FormatiereGrafikDatum('na.ch1870', Text);
  CheckEquals('nach 1870', string(Text));
  FormatiereGrafikDatum('..12.03.1900', Text);
  CheckEquals('12.03.19', string(Text));
  CheckEquals('K: 1 DS: 42 ID: A',
    string(GrafikVorfahrenKennung(42, 'A', 0, $80000000, $3FFF,
      True, True, True)));
  CheckEquals('DS: 42',
    string(GrafikVorfahrenKennung(42, ' ', $FFFFFFFF, $FFFFFFFF, $FFFF,
      False, True, True)));
  CheckEquals('ID: ' + StringOfChar('x', 40),
    string(GrafikVorfahrenKennung(42, ShortString(StringOfChar('x', 60)),
      0, 0, 0, False, False, True)));
  CheckEquals('DS: 42 ID: ' + StringOfChar('x', 60),
    string(GrafikVorfahrenKennung(42, ShortString(StringOfChar('x', 60)),
      0, 0, 0, False, True, True)));
end;

procedure TForm13ViewModelTests.TestGrafikEreignisdatumEinheitlich;
begin
  CheckEquals('14.03.1850',
    FormatiereGrafikEreignisdatum('14', '03', '1850'));
  CheckEquals('Dez 1901',
    FormatiereGrafikEreignisdatum('', '12', '1901'));
  CheckEquals('vor Jun 1820',
    FormatiereGrafikEreignisdatum('vor', 'Jun', '1820'));
  CheckEquals('nach 1820',
    FormatiereGrafikEreignisdatum('', '', 'nach 1820'));
  CheckEquals('1820',
    FormatiereGrafikEreignisdatum('..', '..', '1820'));
  CheckEquals('',
    FormatiereGrafikEreignisdatum('..', '..', '..'));
end;

procedure TForm13ViewModelTests.TestNachfahrenlayoutUnabhaengigesRaster;
var
  Raster: ^TChartRows;
  Vertikal: Boolean;
  I, MaxX, MaxY: Integer;
  QuellX, QuellY: array[0..4] of Integer;
begin
  New(Raster);
  try
    for I := 0 to 1 do
    begin
      FillChar(Raster^, SizeOf(Raster^), 0);
      Raster^[1][3] := 10;
      Raster^[1][5] := 1;
      Raster^[2][3] := 20;
      Raster^[2][5] := 1;
      Raster^[2][10] := 1;
      Raster^[2][11] := 10;
      Raster^[3][3] := 30;
      Raster^[3][5] := 2;
      Raster^[3][7] := 1;
      Raster^[3][8] := 2;
      Vertikal := I = 0;
      OrdneNachfahren(Raster^, 4, Vertikal);
      if Vertikal then
      begin
        CheckEquals(1, Raster^[1][0]);
        CheckEquals(2, Raster^[2][0]);
        CheckEquals(1, Raster^[3][0]);
        CheckEquals(2, Raster^[3][1]);
      end
      else
      begin
        CheckEquals(1, Raster^[1][1]);
        CheckEquals(2, Raster^[2][1]);
        CheckEquals(1, Raster^[3][1]);
        CheckEquals(2, Raster^[3][0]);
      end;
    end;
    FillChar(Raster^, SizeOf(Raster^), 0);
    Raster^[1][2] := 1;
    Raster^[1][3] := 10;
    Raster^[1][5] := 1;
    Raster^[2][2] := 1;
    Raster^[2][3] := 20;
    Raster^[2][5] := 1;
    Raster^[2][10] := 10;
    Raster^[2][11] := 10;
    Raster^[3][2] := 1;
    Raster^[3][3] := 30;
    Raster^[3][5] := 2;
    Raster^[3][7] := 10;
    Raster^[3][8] := 20;
    OrdneHistorischeNachfahrenHorizontal(Raster^, 2, 4, MaxX, MaxY);
    CheckEquals(1, Raster^[3][7]);
    CheckEquals(2, Raster^[3][8]);
    CheckEquals(1, Raster^[3][1]);
    CheckEquals(1, MaxX);
    CheckEquals(2, MaxY);
    FillChar(Raster^, SizeOf(Raster^), 0);
    FillChar(QuellX, SizeOf(QuellX), 0);
    FillChar(QuellY, SizeOf(QuellY), 0);
    Raster^[1][0] := 17;
    Raster^[1][1] := 6;
    Raster^[1][2] := 1;
    Raster^[1][3] := 10;
    Raster^[1][5] := 1;
    Raster^[2][0] := 18;
    Raster^[2][1] := 6;
    Raster^[2][2] := 1;
    Raster^[2][3] := 20;
    Raster^[2][5] := 1;
    Raster^[2][10] := 10;
    Raster^[2][11] := 10;
    Raster^[3][0] := 19;
    Raster^[3][1] := 7;
    Raster^[3][2] := 1;
    Raster^[3][3] := 30;
    Raster^[3][5] := 2;
    Raster^[3][7] := 10;
    Raster^[3][8] := 20;
    OrdneHistorischeNachfahrenVertikal(Raster^, QuellX, QuellY, 2, 4,
      '', MaxX, MaxY);
    CheckEquals(1, Raster^[3][7]);
    CheckEquals(2, Raster^[3][8]);
    CheckEquals(2, MaxX);
    CheckEquals(2, MaxY);
    CheckEquals(17, QuellX[1]);
    CheckEquals(7, QuellY[3]);
  finally
    Dispose(Raster);
  end;
end;

procedure TForm13ViewModelTests.TestNachfahrenLayoutoptionenBeideAusrichtungen;
var
  Raster: ^TChartRows;
  Vertikal, Zentriert: Boolean;
  Orientierung, J, I, Generation, Minimum, Maximum,
    Zielmitte, Mitte: Integer;
  Standardpositionen: array[1..10] of Integer;

  procedure Fuellen;
  begin
    FillChar(Raster^, SizeOf(Raster^), 0);
    Raster^[1][3] := 100; Raster^[1][5] := 1;
    Raster^[2][3] := 200; Raster^[2][5] := 1;
    Raster^[2][10] := 1; Raster^[2][11] := 100;
    Raster^[3][3] := 300; Raster^[3][5] := 2;
    Raster^[3][7] := 1; Raster^[3][8] := 2;
    Raster^[4][3] := 400; Raster^[4][5] := 2;
    Raster^[4][7] := 1; Raster^[4][8] := 2;
    Raster^[5][3] := 500; Raster^[5][5] := 2;
    Raster^[5][10] := 3; Raster^[5][11] := 300;
    Raster^[6][3] := 600; Raster^[6][5] := 2;
    Raster^[6][10] := 4; Raster^[6][11] := 400;
    Raster^[7][3] := 700; Raster^[7][5] := 3;
    Raster^[7][7] := 3; Raster^[7][8] := 5;
    Raster^[8][3] := 800; Raster^[8][5] := 3;
    Raster^[8][7] := 3; Raster^[8][8] := 5;
    Raster^[9][3] := 900; Raster^[9][5] := 3;
    Raster^[9][7] := 4; Raster^[9][8] := 6;
    Raster^[10][3] := 1000; Raster^[10][5] := 3;
    Raster^[10][7] := 4; Raster^[10][8] := 6;
  end;

  function Position(AZeile: Integer): Integer;
  begin
    if Vertikal then Result := Raster^[AZeile][0]
    else Result := Raster^[AZeile][1];
  end;

begin
  New(Raster);
  try
    for Orientierung := 0 to 1 do
    begin
      Vertikal := Orientierung = 0;
      Fuellen;
      OrdneNachfahren(Raster^, 11, Vertikal);
      for I := 1 to 10 do
        if Vertikal then Standardpositionen[I] := Raster^[I][0]
        else Standardpositionen[I] := Raster^[I][1];

      Fuellen;
      OrdneNachfahren(Raster^, 11, Vertikal, False, 2);
      for Generation := 1 to 3 do
      begin
        Minimum := MaxInt;
        Maximum := -MaxInt;
        for J := 1 to 10 do
          if (Raster^[J][3] > 0) and
             (Raster^[J][5] = Generation) then
          begin
            if Position(J) < Minimum then Minimum := Position(J);
            if Position(J) > Maximum then Maximum := Position(J);
            Check(Position(J) <= 2 * Standardpositionen[J],
              'Spaltenreduktion vergroessert keine Generation');
            for I := 1 to J - 1 do
              if (Raster^[I][3] > 0) and
                 (Raster^[I][5] = Generation) then
                Check(Abs(Position(J) - Position(I)) >= 2,
                  'Halbspalten ueberlappen keine Personenboxen');
          end;
        Check(Minimum >= 2, 'Halbspalten beginnen im sichtbaren Raster');
      end;

      Fuellen;
      Zentriert := True;
      OrdneNachfahren(Raster^, 11, Vertikal, Zentriert, 2);
      for Generation := 1 to 3 do
      begin
        Minimum := MaxInt;
        Maximum := -MaxInt;
        for J := 1 to 10 do
          if (Raster^[J][3] > 0) and
             (Raster^[J][5] = Generation) then
          begin
            if Position(J) < Minimum then Minimum := Position(J);
            if Position(J) > Maximum then Maximum := Position(J);
            for I := 1 to J - 1 do
              if (Raster^[I][3] > 0) and
                 (Raster^[I][5] = Generation) then
                Check(Abs(Position(J) - Position(I)) >= 2,
                  'Zentrierte Halbspalten ueberlappen keine Boxen');
          end;
        Check(Minimum >= 2, 'Zentrierte Halbspalten liegen im Raster');
        Mitte := Minimum + Maximum;
        if Generation = 3 then Zielmitte := Mitte;
      end;
      for Generation := 1 to 3 do
      begin
        Minimum := MaxInt;
        Maximum := -MaxInt;
        for J := 1 to 10 do
          if (Raster^[J][3] > 0) and
             (Raster^[J][5] = Generation) then
          begin
            if Position(J) < Minimum then Minimum := Position(J);
            if Position(J) > Maximum then Maximum := Position(J);
          end;
        Check(Abs((Minimum + Maximum) - Zielmitte) <= 1,
          'Generationen teilen dieselbe Mittelachse');
      end;
      CheckEquals(300, Raster^[3][3], 'Eingabedaten bleiben erhalten');
    end;
  finally
    Dispose(Raster);
  end;
end;

procedure TViewModelTests.TestBerufsfilter;
var
  Filter: TListenfilter;
begin
  Filter := TListenfilter.Create('OBERMEIER', False);
  try
    Check(Filter.Passt('Meier'), 'Teiltreffer');
    Check(not Filter.Passt(''), 'Leeres Feld');
  finally
    Filter.Free;
  end;
  Filter := TListenfilter.Create('MEIER', False);
  try
    Check(not Filter.Passt('Obermeier'), 'Suchrichtung');
  finally
    Filter.Free;
  end;
  Filter := TListenfilter.Create('Meier', True);
  try
    Check(Filter.Passt('Meier'), 'Exakter Treffer');
    Check(not Filter.Passt('meier'), 'Exakte Grossschreibung');
  finally
    Filter.Free;
  end;
  Filter := TListenfilter.Create('M' + #$DC + 'LLER', False);
  try
    Check(Filter.Passt('m' + #$FC + 'ller'), 'Umlaut');
  finally
    Filter.Free;
  end;
end;

function TViewModelTests.LeseTestEltern(ANummer: Integer;
  out AVater, AMutter: Integer): Boolean;
begin
  AVater := 0;
  AMutter := 0;
  Result := True;
  case ANummer of
    1: begin AVater := 2; AMutter := 3; end;
    2: AVater := 4;
    3: AMutter := 5;
    5: AVater := 3;
    4: ;
  else
    Result := False;
  end;
end;

procedure TViewModelTests.TestFamilienKreispruefung;
begin
  Check(TFamilienVerknuepfungModel.FuehrtZuKreis(1, 4, LeseTestEltern));
  Check(TFamilienVerknuepfungModel.FuehrtZuKreis(1, 5, LeseTestEltern));
  Check(TFamilienVerknuepfungModel.FuehrtZuKreis(1, 1, LeseTestEltern));
  Check(not TFamilienVerknuepfungModel.FuehrtZuKreis(1, 6, LeseTestEltern));
  Check(not TFamilienVerknuepfungModel.FuehrtZuKreis(9, 6, LeseTestEltern));
end;

procedure TViewModelTests.TestFamilienVerknuepfungModel;
var
  Fehler: Boolean;
begin
  CheckEquals('Vater', TFamilienVerknuepfungModel.Elternfeld(fvKind, ' m '));
  CheckEquals('', TFamilienVerknuepfungModel.Elternfeld(fvKind, 'd'));
  CheckEquals('Mutter', TFamilienVerknuepfungModel.WaehleElternfeld(
    fvKind, 10, 20, 0, 0, ''));
  CheckEquals('Vater', TFamilienVerknuepfungModel.WaehleElternfeld(
    fvKind, 10, 20, 0, 30, ''));
  Fehler := False;
  try
    TFamilienVerknuepfungModel.WaehleElternfeld(fvKind, 10, 20, 30, 40, '');
  except
    on E: Exception do
      Fehler := Pos('Elternstelle ist bereits belegt', E.Message) > 0;
  end;
  Check(Fehler, 'Belegte Elternstelle wird nicht ueberschrieben');
  Fehler := False;
  try
    TFamilienVerknuepfungModel.WaehleElternfeld(fvKind, 10, 20, 10, 0, '');
  except
    on E: Exception do
      Fehler := Pos('bereits als Bezugsperson', E.Message) > 0;
  end;
  Check(Fehler, 'Doppelte Bezugsperson wird abgelehnt');
  Fehler := False;
  try
    TFamilienVerknuepfungModel.Elternfeld(fvKind, '');
  except
    on E: Exception do
      Fehler := Pos('Geschlecht', E.Message) > 0;
  end;
  Check(Fehler, 'Unbekanntes Geschlecht wird abgelehnt');
end;

procedure TViewModelTests.TestFamilienVerknuepfungRegeln;
var
  Regeln: TFamilienVerknuepfungRegeln;
begin
  Regeln := StandardFamilienVerknuepfungRegeln;
  Regeln.PruefeAuswahl(fvKind, 10, 20);
  CheckEquals('Vater', Regeln.Elternfeld(fvKind, ' m '));
  CheckEquals('Mutter', Regeln.WaehleElternfeld(fvKind, 10, 20, 0, 0, ''));
  Check(Regeln.FuehrtZuKreis(1, 4, LeseTestEltern));
end;

procedure TViewModelTests.TestVorfahrenlaufRegeln;
var
  Lauf: TVorfahrenlaufModel;
  Regeln: TVorfahrenlaufRegeln;
begin
  Lauf := TVorfahrenlaufModel.Create(1, 3, 1);
  try
    Regeln := ErzeugeVorfahrenlaufRegeln(Lauf);
    Check(Regeln.InnerhalbGrenze(1));
    Regeln.MerkeElternteil(2);
    Check(Regeln.Weiter(2));
    CheckEquals(1, Regeln.Generation(2));
    CheckEquals(2, Regeln.PersonenAnzahl);
  finally
    Lauf.Free;
  end;
end;

procedure TViewModelTests.TestSpitzVorfahrenlaufRegeln;
var
  Lauf: TSpitzVorfahrenlaufModel;
  Regeln: TSpitzVorfahrenlaufRegeln;
begin
  Lauf := TSpitzVorfahrenlaufModel.Create(2);
  try
    Regeln := ErzeugeSpitzVorfahrenlaufRegeln(Lauf);
    CheckEquals(1, Regeln.Laufnummer);
    CheckEquals(1, Regeln.Personen);
    CheckEquals(1, Regeln.Suchindex);
    Check(Regeln.BeginneZeile(1));
    Check(Regeln.ReserviereElternteil(7));
    Regeln.MerkeElternteil(7);
    CheckEquals(2, Regeln.Laufnummer);
    CheckEquals(2, Regeln.Personen);
    Check(Regeln.NeueHoechsteGeneration);
    CheckEquals(1, Regeln.Generation);
  finally
    Lauf.Free;
  end;
end;

procedure TViewModelTests.TestErgebnislistenModelUndViewModel;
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
    CheckEquals(0, Index);
    Roh := Model.Zeile(Index);
    Check(Roh.Art = ezaBeziehung);
    CheckEquals(42, Roh.Nummer);
    CheckEquals('Muster', Roh.Name);
    CheckEquals('Anna', Roh.Vornamen);
    Index := Model.FuegePlausibilitaetHinzu(42, 'Fehler');
    Roh := Model.Zeile(Index);
    Check(Roh.Art = ezaPlausibilitaet);
    CheckEquals('Fehler', Roh.Meldung);
    Model.Leeren;
    CheckEquals(0, Model.FuegeBeziehungHinzu(7, '', ''));

    Zeile := VM.FuegeBeziehungHinzu(42, 'Muster', 'Anna');
    CheckEquals(1, Zeile.Index);
    CheckEquals(42, Zeile.Nummer);
    CheckEquals('Muster Anna', Zeile.Spalte0);
    CheckEquals('42', Zeile.Spalte1);
    Zeile := VM.FuegePlausibilitaetHinzu(42, 'Fehler');
    CheckEquals(2, Zeile.Index);
    CheckEquals('42', Zeile.Spalte0);
    CheckEquals('Fehler', Zeile.Spalte1);
    VM.Leeren;
    Zeile := VM.FuegeBeziehungHinzu(0, '', '');
    CheckEquals(1, Zeile.Index);
    CheckEquals(' ', Zeile.Spalte0);
    CheckEquals('0', Zeile.Spalte1);
  finally
    VM.Free;
    Model.Free;
  end;
end;

procedure TViewModelTests.TestFamilienmenueModellUndViewModel;
var
  Eingabe: TFamilienMenueEingabe;
  Zustand: TFamilienMenueZustand;
  Anzeige: TFamilienMenueAnzeige;
begin
  Eingabe.DatensatzAktiv := False;
  Eingabe.PersonenEntwurfAktiv := False;
  Eingabe.NeutraleEltern := False;
  Eingabe.KindSprungziel := False;
  Eingabe.KindAdoptiert := False;
  Eingabe.VerbindungsSprungziel := False;
  Eingabe.PersonNummer := 0;
  Eingabe.VaterNummer := 0;
  Eingabe.MutterNummer := 0;
  Eingabe.Geschlecht := '';
  Zustand := TFamilienMenueModel.Berechne(Eingabe);
  Check(Zustand.NeuAllgemein);
  Check(not Zustand.NeuVater);
  Check(not Zustand.NeuKind);
  Check(not Zustand.Verbinden);

  Eingabe.DatensatzAktiv := True;
  Eingabe.PersonNummer := 42;
  Eingabe.Geschlecht := ' m ';
  Eingabe.KindSprungziel := True;
  Eingabe.VerbindungsSprungziel := True;
  Zustand := TFamilienMenueModel.Berechne(Eingabe);
  Check(Zustand.NeuVater);
  Check(Zustand.NeuMutter);
  Check(Zustand.NeuKind);
  Check(not Zustand.NeuGeschwister);
  Check(Zustand.KindEntfernen);
  Check(Zustand.PartnerEntfernen);

  Eingabe.VaterNummer := 7;
  Eingabe.MutterNummer := 8;
  Eingabe.KindAdoptiert := True;
  Eingabe.Geschlecht := 'D';
  Zustand := TFamilienMenueModel.Berechne(Eingabe);
  Check(not Zustand.NeuVater);
  Check(not Zustand.NeuMutter);
  Check(Zustand.NeuGeschwister);
  Check(Zustand.VaterEntfernen);
  Check(Zustand.MutterEntfernen);
  Check(not Zustand.KindEntfernen);

  Eingabe.Geschlecht := 'X';
  Check(not TFamilienMenueModel.Berechne(Eingabe).NeuKind);
  Eingabe.PersonenEntwurfAktiv := True;
  Zustand := TFamilienMenueModel.Berechne(Eingabe);
  Check(not Zustand.NeuAllgemein);
  Check(not Zustand.Verbinden);

  Eingabe.PersonenEntwurfAktiv := False;
  Eingabe.NeutraleEltern := False;
  Anzeige := TFamilienMenueViewModel.BereiteVor(Eingabe);
  CheckEquals('Neuer Vater', Anzeige.VaterNeu);
  CheckEquals('Mutter w' + #228 + 'hlen', Anzeige.MutterWaehlen);
  Eingabe.NeutraleEltern := True;
  Anzeige := TFamilienMenueViewModel.BereiteVor(Eingabe);
  CheckEquals('Neue Bezugsperson 2', Anzeige.VaterNeu);
  CheckEquals('Bezugsperson 1 entfernen', Anzeige.MutterEntfernen);
end;

procedure TViewModelTests.TestFamilienaktionenModelUndViewModel;
var
  Model: TFamilienAktionenModel;
  Aktion: TFamilienMenueAktion;
  Anzeige: TFamilienMenueAktionAnzeige;
begin
  Model := TFamilienAktionenModel.Create;
  try
    Model.Paar(10, 20, fmVater, 'V', 'M & N');
    CheckEquals(2, Model.Anzahl);
    Aktion := Model.Aktion(0);
    Check(Aktion.Trennen);
    CheckEquals(10, Aktion.Bezug);
    CheckEquals(20, Aktion.Ziel);
    Check(Aktion.Art = fmVater);
    Aktion := Model.Aktion(1);
    Check(not Aktion.Trennen);

    Model.Paar(10, 20, fmVater, 'V', 'anderer Text');
    Model.Paar(10, 0, fmMutter, 'M', 'Ohne Nummer');
    CheckEquals(2, Model.Anzahl);
    Model.Paar(10, 20, fmMutter, 'Bezugsperson 1', 'Name');
    CheckEquals(4, Model.Anzahl);
    Model.Leeren;
    CheckEquals(0, Model.Anzahl);
  finally
    Model.Free;
  end;

  Aktion.Bezug := 10;
  Aktion.Ziel := 20;
  Aktion.Art := fmPartner;
  Aktion.Trennen := True;
  Aktion.Praefix := 'P';
  Aktion.Name := 'A & B';
  Anzeige := TFamilienMenueViewModel.BereiteAktionVor(Aktion);
  CheckEquals(10, Anzeige.Bezug);
  CheckEquals(20, Anzeige.Ziel);
  Check(Anzeige.Trennen);
  Check(Anzeige.Art = fmPartner);
  CheckEquals('P: A && B (20)', Anzeige.Caption);
end;

procedure TViewModelTests.SetUp;
begin
  FVM := TForm19ViewModel.Create(1950, 3, 'alphabetisch');
end;

procedure TViewModelTests.TearDown;
begin
  FVM.Free;
end;

procedure TViewModelTests.TestFilterText;
begin
  CheckEquals('gebjahr<=1950 and taufjahr<=1950', FVM.FilterText);
end;

procedure TViewModelTests.TestFormatierteNummer;
begin
  CheckEquals('000007', FVM.FormatierteNummer(7));
end;

procedure TViewModelTests.TestDatumsZeile;
begin
  CheckEquals('01.02.1990', FVM.DatumsZeile('01', '02', '1990'));
end;

procedure TViewModelTests.TestNamensZeile;
begin
  CheckEquals('Mustermann Max', FVM.NamensZeile('Mustermann', 'Max', '', False));
end;

procedure TViewModelTests.TestNamensZeileVersalien;
begin
  CheckEquals('M' + #$C4 + 'LLER Hans',
    FVM.NamensZeile('m' + #$E4 + 'ller', 'Hans', '', True));
end;

procedure TViewModelTests.TestListenArtAlphabetisch;
begin
  Check(FVM.IstAlphabetisch, 'alphabetisch erwartet');
end;

procedure TViewModelTests.TestListenArtChronologisch;
var
  vm: TForm19ViewModel;
begin
  vm := TForm19ViewModel.Create(1950, 3, 'chronologisch');
  try
    Check(False = vm.IstAlphabetisch, 'chronologisch ist nicht alphabetisch');
  finally
    vm.Free;
  end;
end;

procedure TForm11ViewModelTests.SetUp;
begin
  FVM := TForm11ViewModel.Create(1950);
end;

procedure TForm11ViewModelTests.TearDown;
begin
  FVM.Free;
end;

procedure TForm11ViewModelTests.TestJahrX;
begin
  CheckEquals(14, TForm11ViewModel.JahrX(1990, 1990, 0, 1.0));
  CheckEquals(19, TForm11ViewModel.JahrX(1995, 1990, 0, 1.0));
end;

procedure TForm11ViewModelTests.TestPunktYOberhalb;
begin
  CheckEquals(95, TForm11ViewModel.PunktY(100, 5, True, 1.0));
end;

procedure TForm11ViewModelTests.TestPunktYUnterhalb;
begin
  CheckEquals(105, TForm11ViewModel.PunktY(100, 5, False, 1.0));
end;

procedure TForm11ViewModelTests.TestFilterText;
begin
  CheckEquals('gebjahr<=1950 and taufjahr<=1950', FVM.FilterText);
end;

procedure TForm13ViewModelTests.TestPowerIndex;
begin
  CheckEquals(1, TForm13ViewModel.PowerIndex(1));
  CheckEquals(2, TForm13ViewModel.PowerIndex(2));
  CheckEquals(8, TForm13ViewModel.PowerIndex(4));
end;

procedure TForm13ViewModelTests.TestFlatIndex;
begin
  CheckEquals(103, TForm13ViewModel.FlatIndex(1, 1));
end;

procedure TForm13ViewModelTests.TestVerdoppelIndex;
begin
  CheckEquals(133, TForm13ViewModel.VerdoppelIndex(1, 1));
end;

procedure TForm13ViewModelTests.TestPropagationsIndex;
begin
  CheckEquals(67, TForm13ViewModel.PropagationsIndex(1, 1));
end;

procedure TForm13ViewModelTests.TestBekenntnisFormatUndSchriftmarker;
var
  text: AnsiString;
begin
  text := TForm13ViewModel.NameMitBekenntnis('CARE', 'Lutheran', 'Jack');
  CheckEquals('CARE, Jack' + #1 + ' (Lutheran)' + #2 + '', text,
    'Bekenntnis hat Abstand/Klammern und eigene Font-Marker');
  CheckEquals('CARE, Jack (Lutheran)',
    TForm13ViewModel.SichtbarerNameText(text),
    'Steuerzeichen sind nicht sichtbar');
end;

procedure TForm13ViewModelTests.TestNameOhneBekenntnis;
begin
  CheckEquals('CARE, Jack',
    TForm13ViewModel.NameMitBekenntnis('CARE', '', 'Jack'));
  CheckEquals('CARE Jack',
    TForm13ViewModel.SichtbarerNameText('CARE Jack'));
end;

procedure TForm10ViewModelTests.TestOsterDatumNachMarch;
begin
  Check(TForm10ViewModel.OsterDatum(1990) > EncodeDate(1990, 3, 21),
    'Ostern liegt nach dem 21. März');
  Check(TForm10ViewModel.OsterDatum(1990) < EncodeDate(1990, 5, 1),
    'Ostern liegt vor Mai');
end;

procedure TForm10ViewModelTests.TestErsterSonntagAbstand;
begin
  CheckEquals(63.0, TForm10ViewModel.OsterDatum(1990) -
    TForm10ViewModel.ErsterSonntag(1990), 0.000001);
end;

procedure TForm10ViewModelTests.TestSonntagsNamen;
begin
  CheckEquals('Septuagesima', TForm10ViewModel.SonntagsName(1));
  CheckEquals('Ostern', TForm10ViewModel.SonntagsName(10));
  CheckEquals('Pfingsten', TForm10ViewModel.SonntagsName(17));
  CheckEquals('Trinitatis', TForm10ViewModel.SonntagsName(18));
  CheckEquals('', TForm10ViewModel.SonntagsName(19));
end;

procedure TForm10ViewModelTests.TestOster2026;
begin
  CheckEquals(EncodeDate(2026, 2, 1), TForm10ViewModel.ErsterSonntag(2026), 0.000001);
  CheckEquals(EncodeDate(2026, 4, 5), TForm10ViewModel.OsterDatum(2026), 0.000001);
  CheckEquals(EncodeDate(2026, 5, 31),
    TForm10ViewModel.ErsterSonntag(2026) + 17 * 7.0, 0.000001);
end;

initialization
  RegisterTest(TViewModelTests.Suite);
  RegisterTest(TForm11ViewModelTests.Suite);
  RegisterTest(TForm13ViewModelTests.Suite);
  RegisterTest(TForm10ViewModelTests.Suite);
end.
