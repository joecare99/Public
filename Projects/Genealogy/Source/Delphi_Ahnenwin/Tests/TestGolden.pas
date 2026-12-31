unit TestGolden;

{ W2 Golden-Integrationstest. Die echte Startsequenz, der echte BDE-Leser
  und der echte .hej-Schreiber laufen im Programm-Rumpf (AHNGoldenTests.dpr)
  auf einer frischen Temp-Kopie der Fixture. Diese DUnit-Faelle pruefen die
  dabei festgehaltenen Ergebnisse: bytegenaue Ausgabe gegen Test.hej,
  erste Abweichungsposition bei Fehler, und das Datenmanifest gegen den
  Start-/Anzeige-Kontrollzustand. Kein Produktivbestand, keine Original-EXE. }

interface

uses
  TestFramework;

type
  TGoldenTests = class(TTestCase)
  published
    procedure TestFixtureVoraussetzungen;
    procedure TestStartAuswahllisten;
    procedure TestBerufsUndHofnamenUmbenennen;
    procedure TestNachnamenUmbenennen;
    procedure TestGedcomPaarpruefung;
    procedure TestTemporaereKinderTabellen;
    procedure TestTabellenLeerlaufSchliessenUndOeffnen;
    procedure TestOrtsUndQuellenlistenDaten;
    procedure TestFokoListenoperationen;
    procedure TestGoldenByteGleich;
    procedure TestDatenmanifest;
    procedure TestFrischeTestordnerUndManifest;
    procedure TestBilderGalerieImHauptformular;
    procedure TestNamensUndOrtslistenOeffnenVorschau;
    procedure TestUnbekannterOrtLiefertKeineNamen;
    procedure TestVorfahrenlisteMitElternUndGrossvater;
    procedure TestNachfahrengrafikenMitZweiPartnerschaften;
    procedure TestFamiliengrafikOeffnetVorschau;
    procedure TestFamiliengrafikVerlaengernLoeschtAlteZeichnung;
    procedure TestFokoErstellenOeffnetBearbeitung;
    procedure TestNachfahrenlisteMitKindern;
    procedure TestRegisterOeffnenGemeinsameVorschau;
    procedure TestOFBDruckmenueOeffnetGemeinsameVorschau;
    procedure TestIDNummernAktualisieren;
    procedure TestSucheNichtverknuepfteBeziehungen;
    procedure TestSicherungsPersonenMitKommentar;
    procedure TestTaufortkorrektur;
    procedure TestNamenstageHTML;
    procedure TestNamenstageOriginalbestand;
    procedure TestDetailsEheorteRegistrieren;
    procedure TestDetailsElternteilGebundenesDataset;
    procedure TestDetailsEheGebundenesDataset;
    procedure TestAdressenExportPerson;
    procedure TestAltImportPositionierung;
    procedure TestOFBPersonenlinie;
    procedure TestGedcomVorfahrenFamilien;
    procedure TestGedcomElternBeziehung;
    procedure TestGedcomExportJahresfilter;
    procedure TestGedcomPaaraufbau;
    procedure TestGedcomOrtsPositionierung;
    procedure TestEinzelpersonenScan;
    procedure TestSpitzbasisScanDaten;
    procedure TestSpitzVorfahrenStandesamtBeschreibung;
    procedure TestPersonennummerVergabeMitReserve;
    procedure TestExcelPersonenformatLiestFelderEinzeln;
    procedure TestExcelEheformatMitUndOhnePartner;
  end;

  TQuellenverwaltungTests = class(TTestCase)
  published
    procedure TestQuellenverwaltungSpeichernAbbrechenUndUmbenennen;
  end;

implementation

uses
  Windows, Messages, SysUtils, Classes, Forms, Controls, ComCtrls, Dialogs, StdCtrls, Buttons, ExtCtrls, Graphics, DB, DBTables, DBCtrls, GoldenKontext,
  AHNHauptfenster, AHNBilderGalerie, AHNDruckvorschau, AHNDatenmodul,
  AHNListenParameter, AHNGedcomSchreiben, AHNGlobals,
  AHNGrafikoptionen, AHNFamiliengrafik, AHNVerwandtschaftsgrafik, AHNVerwandtschaftsTextDienst, AHNVerwandtschaftsPruefDienst, AHNVerwandtschaftsKinderDienst, AHNNamensliste,
  AHNGrafikPersonenQuelle, AHNNachfahrenGrafikQuelle, AHNNachfahrenSpiegelDaten, AHNNachfahrenSpiegelModell,
  AHNVerwandtschaftsPruefung, AHNVerwandtschaftAnzeigeDaten,
  AHNBerufsliste, AHNHofnamenliste, AHNImportExport, AHNFokoErstellen,
  AHNFokoBearbeiten, AHNOFBParameter, AHNQuelleBearbeiten, AHNQuellenliste,
  AHNVirtuelleFelder, AHNWinModel, AHNAnzeigeVM, AHNHelpers, AHNNamenstageHTML, AHNNamenstageVertrag,
  AHNExcelExport, AHNExcelVertrag, AHNFamilienblattHTML, AHNFamilienblattVertrag, AHNAdressenExport, AHNAdressenVertrag,
  AHNOFBLebenslinien, AHNOFBLebensvertrag,
  AHNOFBLebenslinienVM, AHNGedcomExportModell, AHNGedcomExportSchreiber,
  AHNGedcomExportVertrag, AHNDatumsDaten, AHNEheDaten, AHNPersonenDaten, AHNFokoDaten, AHNFokoText,
  AHNGedcomExportDienst, AHNOFBFilterModell, AHNOFBFilterDienst, AHNRegisterDienst,
  AHNTabellenLeerlauf,
  AHNGedcomFamilienModell,
  AHNPersonenlisteVertrag, AHNPersonenlisteDruckVM, AHNDatumsAnzeigeVM,
  AHNSpitzbasisVertrag, AHNSpitzbasisDruckVM, AHNSpitzbasisAuswahl,
  AHNOrtskorrektur, AHNPersonenNummern,
  AHNOFBOrte, AHNImportExportFormatStrings, AHNOFBArbeitsvertrag,
  AHNOFBArbeitsmodell, AHNPlausibilitaetsVertrag, AHNVorfahrenVertrag,
  AHNListenFortschrittVertrag, AHNFamilienVerknuepfungVertrag,
  AHNDatenmodulUIStrings;

type
  TExcelEheProbe = class
    Datei: ^TextFile;
    Partner: Boolean;
    Lesefolge: string;
    GroesseVorHtag: Integer;
    function Lesen(AFeld: TExcelEhefeld): string;
    function PartnerVorhanden: Boolean;
  end;

  TExcelPersonenProbe = class
    Name: string;
    Datei: ^TextFile;
    Leseanzahl: Integer;
    GroesseVorName: Integer;
    function Lesen(AFeld: TExcelPersonenfeld): string;
  end;

  TNummernReserveProbe = class
    Daten: TDataModule2;
    procedure NachPersonenEdit(DataSet: TDataSet);
  end;

  TQuellenDialogAutomation = class(TComponent)
  public
    Timer: TTimer;
    Gesehen: Boolean;
    Fehler: string;
    constructor Create(AOwner: TComponent); override;
    procedure Fertig(Sender: TObject);
    procedure FehlerNachPost(DataSet: TDataSet);
  end;

  TTestSpeicherDialog = class(TSaveDialog)
    function Execute(ParentWnd: HWND): Boolean; override;
  end;
  TTestGrafikSpeicherDialog = class(TSaveDialog)
  public
    FehlerAusloesen: Boolean;
    TestPfad: string;
    function Execute(ParentWnd: HWND): Boolean; override;
  end;

  TAusgabeTabellenSperre = class
    Anzahl: Integer;
    procedure VorOeffnen(DataSet: TDataSet);
  end;

  TIDFortschritt = class
    Anzahl: Integer;
    VorEdit: Boolean;
    procedure Melden(AWert: Integer);
  end;

  TBerufscanFehlerProbe = class
    function Passt(const AWert: string): Boolean;
    procedure Empfangen(const ATreffer: TPersonenSuchtreffer);
  end;
  TBenennungTestFehler = class
    procedure VorEdit(DataSet: TDataSet);
  end;
  TFokoExportProbe = class
    Zeilen: TStrings;
    Fehler: Boolean;
    procedure Empfangen(const AZeile: TFokoExportzeile);
  end;
  TGedcomFortschrittProbe = class
    Anzahl, LetzteNummer: Integer;
    procedure Melden(ANummer: Integer);
  end;
  TGedcomPaarFortschrittProbe = class
    Nummern: string;
    Gesamt: Integer;
    procedure Melden(ANummer, AGesamt: Integer);
  end;
  TSpitzLaufProbe = class
    Gestartet: Integer;
    Fortschritte: string;
    procedure Start(Sender: TObject);
    procedure Fortschritt(AWert: Integer);
  end;

  TBeziehungsSuchErgebnis = class
    Nummern: string;
    procedure Melden(ANummer: Integer; const AName, AVornamen: string);
  end;
  TPlausibilitaetsErgebnis = class
    Meldungen: string;
    Anzahl, Bearbeitet, Gesamt: Integer;
    function Melden(ANummer: Integer; const AText: string): Integer;
    procedure Fortschritt(ABearbeitet, AGesamt: Integer);
  end;
  TVerwandtenErgebnis = class
    Nummern: string;
    procedure Hinzufuegen(const APerson: TVerwandtenPerson);
  end;

  TStartListenWerte = class
    Werte: TStringList;
    procedure Hinzufuegen(const AWert: string);
  end;

  TSicherungsKommentarTest = class
    Zeilen: TStringList;
    Fortschritte: string;
    Vorbereitet, Gelesen: Integer;
    procedure Fortschritt(AWert: Integer);
    procedure Vorbereiten;
    function Kommentar: TStrings;
  end;
  EEheSpiegelTestFehler = class(Exception);
  TEheSpiegelTest = class
    Aufrufe: Integer;
    procedure Lesen(out AWerte: TEheSpiegelwerte);
    procedure StoppePost(DataSet: TDataSet);
  end;
  TPartnersucheTest = class
    Anzahl: Integer;
    Letzte: TPartnersucheDaten;
    procedure Empfangen(const ADaten: TPartnersucheDaten);
  end;
  TElterngeschwisterProbe = class
    Werte: string;
    procedure Empfangen(ANummer, AAusgeschlossen: Integer;
      const AGeschlecht: string; ADuplikatePruefen: Boolean);
  end;
  TVorfahrenDuplikatProbe = class
    Anzahl, Nummer: Integer;
    function Pruefen(ANummer: Integer): Boolean;
  end;

  TNamenstageTest = class
    Anzahl: Integer;
    Aufrufe: string;
    function Vorbereiten: Integer;
    function Lesen(ANummer: Integer): TNamenstag;
  end;

  TRegisterAutomation = class(TComponent)
  public
    Timer: TTimer;
    Titel, Zeilen, Modus: string;
    Spalten: Integer;
    procedure Schliessen(Sender: TObject);
    constructor Create(AOwner: TComponent); override;
  end;

  TOFBMenuAutomation = class(TComponent)
  private
    FParameterBearbeitet: Boolean;
    FTitelBearbeitet: Boolean;
    FTicks: Integer;
    procedure Timer(Sender: TObject);
  public
    TimerKomponente: TTimer;
    Abbrechen: Boolean;
    TimerAufrufe, ParameterDialoge, TitelDialoge: Integer;
    VorschauGesehen: Boolean;
    AusgewaehlterName, Wunschname, Titel, Untertitel, Zeilen, Frage, Fehler: string;
    PersonenfelderPruefen: Boolean;
    constructor Create(AOwner: TComponent); override;
  end;

  TGrafikVorschauAutomation = class(TComponent)
  public
    Timer: TTimer;
    Fehler, PDFText: string;
    Gesehen: Boolean;
    constructor Create(AOwner: TComponent); override;
    procedure Exportieren(Sender: TObject);
  end;

  TFokoAutomation = class(TComponent)
  public
    Timer: TTimer;
    Gesehen, ArbeitstabelleOffen: Boolean;
    Anzahl: Integer;
    constructor Create(AOwner: TComponent); override;
    procedure Schliessen(Sender: TObject);
  end;

  TAncestorDialogAutomation = class(TComponent)
  private
    FTimer: TTimer;
    FParameterErledigt: Boolean;
    FMeldungenGeschlossen: Integer;
    FListenart, FGenerationen: Integer;
    FStartKek: Integer;
    FAhnenschwund: Boolean;
    FMeldung: string;
    procedure Timer(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    property TimerAktiv: Boolean read FParameterErledigt;
    property MeldungenGeschlossen: Integer read FMeldungenGeschlossen;
  end;

  TSpitzDialogAutomation = class(TComponent)
  private
    FTimer: TTimer;
    FEingaben: Integer;
    FMeldungen: Integer;
    FMeldung: string;
    FGenerationen: string;
    FAbbrechen: Boolean;
    procedure Timer(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
  end;

function TBerufscanFehlerProbe.Passt(const AWert: string): Boolean;
begin
  Result := True;
end;

procedure TBerufscanFehlerProbe.Empfangen(const ATreffer: TPersonenSuchtreffer);
begin
  raise Exception.Create('Berufscan-Testfehler');
end;

procedure TIDFortschritt.Melden(AWert: Integer);
begin
  Inc(Anzahl);
  VorEdit := VorEdit and (DataModule2.tblPersonen.State = dsBrowse) and
    (AWert = Anzahl);
end;

procedure TGedcomFortschrittProbe.Melden(ANummer: Integer);
begin
  Inc(Anzahl);
  LetzteNummer := ANummer;
end;

procedure TGedcomPaarFortschrittProbe.Melden(ANummer, AGesamt: Integer);
begin
  Nummern := Nummern + IntToStr(ANummer) + '*';
  Gesamt := AGesamt;
end;

procedure TSpitzLaufProbe.Start(Sender: TObject);
begin
  Inc(Gestartet);
end;

procedure TSpitzLaufProbe.Fortschritt(AWert: Integer);
begin
  Fortschritte := Fortschritte + IntToStr(AWert) + ',';
end;

procedure TBeziehungsSuchErgebnis.Melden(ANummer: Integer;
  const AName, AVornamen: string);
begin
  Nummern := Nummern + IntToStr(ANummer) + ':' + AName + ';';
end;

function TPlausibilitaetsErgebnis.Melden(ANummer: Integer;
  const AText: string): Integer;
begin
  Inc(Anzahl);
  Meldungen := Meldungen + IntToStr(ANummer) + ':' + AText + ';';
  Result := Anzahl;
end;

procedure TVerwandtenErgebnis.Hinzufuegen(const APerson: TVerwandtenPerson);
begin
  Nummern := Nummern + IntToStr(APerson.Nummer) + ';';
end;

procedure TPlausibilitaetsErgebnis.Fortschritt(ABearbeitet, AGesamt: Integer);
begin
  Bearbeitet := ABearbeitet;
  Gesamt := AGesamt;
end;

procedure TStartListenWerte.Hinzufuegen(const AWert: string);
begin
  Werte.Add(AWert);
end;

procedure TSicherungsKommentarTest.Fortschritt(AWert: Integer);
begin
  Fortschritte := Fortschritte + IntToStr(AWert) + ';';
end;

procedure TEheSpiegelTest.StoppePost(DataSet: TDataSet);
begin
  raise EEheSpiegelTestFehler.Create('Postfehler');
end;

procedure TEheSpiegelTest.Lesen(out AWerte: TEheSpiegelwerte);
begin
  Inc(Aufrufe);
  AWerte.Verbindung := 'Verlobung';
  AWerte.HTag := '1'; AWerte.HMonat := '2'; AWerte.HJahr := '1901';
  AWerte.HTrauzeugen := 'HTZ'; AWerte.HQuelle := 'HQ'; AWerte.HOrt := 'HO';
  AWerte.SaTag := '3'; AWerte.SaMonat := '4'; AWerte.SaJahr := '1902';
  AWerte.SaTrauzeugen := 'STZ'; AWerte.SaQuelle := 'SQ'; AWerte.SaOrt := 'SO';
  AWerte.SchTag := '5'; AWerte.SchMonat := '6'; AWerte.SchJahr := '1903';
  AWerte.SchOrt := 'TO'; AWerte.SchQuelle := 'TQ';
end;

procedure TPartnersucheTest.Empfangen(const ADaten: TPartnersucheDaten);
begin
  Inc(Anzahl);
  Letzte := ADaten;
end;

function TNamenstageTest.Vorbereiten: Integer;
begin
  Result := Anzahl;
end;

function TNamenstageTest.Lesen(ANummer: Integer): TNamenstag;
begin
  Aufrufe := Aufrufe + IntToStr(ANummer) + ';';
  Result.Name := 'Name' + IntToStr(ANummer);
  Result.Tag := IntToStr(ANummer);
  Result.Monat := '12';
end;

function KeineGedcomPersonGewaehlt(const AAuswahl,
  ANummerText: AnsiString): Boolean;
begin
  Result := False;
end;

procedure TFokoExportProbe.Empfangen(const AZeile: TFokoExportzeile);
begin
  if Fehler then raise Exception.Create('FOKO-Export-Testfehler');
  Zeilen.Add(FokoTextzeile(AZeile));
end;

function KeinGedcomPaar(var ABisherigePaare: AnsiString;
  APerson, APartner: Integer): Boolean;
begin
  Result := False;
end;

procedure TElterngeschwisterProbe.Empfangen(ANummer, AAusgeschlossen: Integer;
  const AGeschlecht: string; ADuplikatePruefen: Boolean);
begin
  Werte := Werte + IntToStr(ANummer) + ':' + IntToStr(AAusgeschlossen) +
    ':' + AGeschlecht + ':' + IntToStr(Ord(ADuplikatePruefen)) + ';';
end;

function TVorfahrenDuplikatProbe.Pruefen(ANummer: Integer): Boolean;
begin
  Inc(Anzahl);
  Nummer := ANummer;
  Result := True;
end;

function AlternativeVorfahrenGenerationsAktion(AKek: Double; ABasis, AGrenze,
  AGeneration: Integer): TVorfahrenGenerationsAktion;
begin
  Result := vgaWeiter;
end;

function KeineVorfahrenNamensgruppe(const AName: string;
  var ALetzterName: string): Boolean;
begin
  Result := False;
end;

function ProbeOFBPerson(const APerson: TOFBSortierPerson;
  ANachVornamen, ANachGeburt, ANurVornamen: Boolean;
  out AWert: AnsiString): Boolean;
begin
  Result := ANachVornamen and (APerson.Vornamen = 'Max');
  AWert := 'PROBE';
end;

function ProbeOFBEhe(const AEhe: TOFBSortierEhe; AWeiblich: Boolean;
  out AWert: AnsiString): Boolean;
begin
  Result := not AWeiblich and (AEhe.Sajahr = '1905');
  AWert := 'EHE';
end;

function ProbeOFBHeimat(const AKommentar: AnsiString;
  out AWert: AnsiString): Boolean;
begin
  Result := Pos('Ohne Kennung', AKommentar) > 0;
  AWert := 'TEST';
end;

procedure ProbePlausPartner(ANummer: Integer;
  const AGeschlecht, APartnergeschlecht: string; var AAnzahl: Integer;
  AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  if (AGeschlecht = 'w') and (APartnergeschlecht = 'W') then
    Inc(AAnzahl, 100);
end;

function KeinPartnersucheMann(const ASuche, AName, AGeschlecht: string): Boolean;
begin
  Result := False;
end;

function KeinPartnersucheVorname(const ASuche, AVorname: string): Boolean;
begin
  Result := False;
end;

function ProbeSuchtrefferKind(const AGeschlecht: string;
  APerson, APartner: Integer): TKindElternZuordnung;
begin
  Result.Setzen := True;
  Result.Vater := APartner;
  Result.Mutter := APerson;
end;

function ProbeSuchtrefferElternfeld(const AGeschlecht: string): string;
begin
  Result := 'M';
end;

function ProbeNamenskomma(const AText: string): string;
begin
  Result := 'PROBE';
end;

procedure TGoldenTests.TestGedcomPaarpruefung;
var
  Daten: TDataModule2;
  Ordner: string;
  Paare, Kinder: TStringList;

  procedure Person(ANummer, ALaufnummer: Integer);
  begin
    Daten.tblPersonen.Append;
    Daten.tblPersonenNummer.AsInteger := ANummer;
    Daten.tblPersonenGeschlecht.AsString := 'M';
    Daten.tblPersonen.Post;
    Daten.tblVorfahren.Append;
    Daten.tblVorfahrenPp.AsInteger := ANummer;
    Daten.tblVorfahrenNummer.AsInteger := ANummer;
    Daten.tblVorfahrenLfdn.AsInteger := ALaufnummer;
    Daten.tblVorfahren.Post;
  end;
begin
  Ordner := NeuerGoldenOrdner(ExtractFilePath(
    ExcludeTrailingPathDelimiter(TempDatenPfad)) + 'paarfilter_');
  Check(FixtureKopieren(FixturePfad, Ordner));
  Daten := TDataModule2.Create(nil);
  Paare := TStringList.Create;
  Kinder := TStringList.Create;
  try
    Daten.SetzeTabellenDatenbank(ExcludeTrailingPathDelimiter(Ordner));
    Daten.tblPersonen.EmptyTable;
    Daten.tblEhen2.EmptyTable;
    Daten.tblVorfahren.EmptyTable;
    Daten.tblPersonen.Open;
    Daten.tblVorfahren.Open;
    Person(11, 1);
    Person(12, 2);
    Daten.tblEhen2.Open;
    Daten.tblEhen2.Append;
    Daten.tblEhen2Nummer.AsInteger := 11;
    Daten.tblEhen2Epnum.AsInteger := 12;
    Daten.tblEhen2.Post;
    Daten.tblEhen.Open;
    Daten.tblPersonen4.Open;
    Check(Daten.tblPersonen.FindKey([11]));
    Daten.ErstelleGedcomVorfahrenFamilien('000011*000012*', Paare, Kinder,
      GedcomPersonGewaehlt, GedcomPaarNeu);
    CheckEquals(1, Paare.Count, 'Paar ist ohne Sperre enthalten');
    Paare.Clear;
    Kinder.Clear;
    Daten.ErstelleGedcomVorfahrenFamilien('000011*000012*', Paare, Kinder,
      GedcomPersonGewaehlt, KeinGedcomPaar);
    CheckEquals(0, Paare.Count, 'Uebergebene Paarpruefung sperrt das Paar');
  finally
    Kinder.Free;
    Paare.Free;
    Daten.Free;
  end;
end;

procedure TGoldenTests.TestTabellenLeerlaufSchliessenUndOeffnen;
var
  Daten: TDataModule2;
  Ordner: string;
  AktivVorher: TStringList;
  PersonNummer, EheNummer, I: Integer;
  Komponente: TComponent;
begin
  Ordner := NeuerGoldenOrdner(ExtractFilePath(
    ExcludeTrailingPathDelimiter(TempDatenPfad)) + 'leerlauf_');
  Check(FixtureKopieren(FixturePfad, Ordner));
  Daten := TDataModule2.Create(nil);
  AktivVorher := TStringList.Create;
  try
    Daten.SetzeTabellenDatenbank(ExcludeTrailingPathDelimiter(Ordner));
    Daten.tblPersonen.Open;
    Daten.tblEhen.Open;
    Daten.tblPersonen3.Open;
    Daten.tblOrte.Open;
    Daten.tblGedcomQuellenTitel.Open;
    Daten.tblPersonen.Filter := 'Nummer >= 0';
    Daten.tblPersonen.Filtered := True;
    Daten.tblPersonen.First;
    if not Daten.tblPersonen.Eof then
    begin
      Daten.tblPersonen.Next;
      if Daten.tblPersonen.Eof then
        Daten.tblPersonen.First;
    end;
    PersonNummer := Daten.tblPersonenNummer.AsInteger;
    Check(PersonNummer > 0, 'Fixture enthaelt eine Person');
    Daten.tblPersonen.Edit;
    Check(Daten.tblEhen.Active);
    EheNummer := 0;
    if not Daten.tblEhen.IsEmpty then
    begin
      Daten.tblEhen.Edit;
      EheNummer := Daten.tblEhenNummer.AsInteger;
    end;

    for I := 0 to Daten.ComponentCount - 1 do
    begin
      Komponente := Daten.Components[I];
      if ((Komponente is TTable) or (Komponente is TQuery)) and
         TDataSet(Komponente).Active then
        AktivVorher.Add(Komponente.Name);
    end;
    Check(AktivVorher.Count >= 5, 'mehrere BDE-Tabellen sind aktiv');

    Check(Daten.SchliesseTabellenLeerlauf, 'Leerlauf schliesst die Tabellen');
    Check(Daten.TabellenLeerlaufGeschlossen);
    for I := 0 to AktivVorher.Count - 1 do
      Check(not TDataSet(Daten.FindComponent(AktivVorher[I])).Active,
        AktivVorher[I] + ' ist geschlossen');

    Check(Daten.OeffneTabellenLeerlauf, 'Aktivitaet oeffnet die Tabellen');
    Check(not Daten.TabellenLeerlaufGeschlossen);
    for I := 0 to AktivVorher.Count - 1 do
      Check(TDataSet(Daten.FindComponent(AktivVorher[I])).Active,
        AktivVorher[I] + ' ist wieder geoeffnet');
    CheckEquals(PersonNummer, Daten.tblPersonenNummer.AsInteger,
      'Personenposition bleibt erhalten');
    Check(Daten.tblPersonen.State = dsEdit, 'Bearbeitungszustand bleibt erhalten');
    Check(not Daten.tblPersonen.Modified, 'Wiedereroeffnen erzeugt keine Aenderung');
    CheckEquals('Nummer >= 0', Daten.tblPersonen.Filter);
    Check(Daten.tblPersonen.Filtered, 'Filter bleibt erhalten');
    Check(Daten.tblEhen.State = dsEdit, 'Ehe-Bearbeitungszustand bleibt erhalten');
    if EheNummer > 0 then
      CheckEquals(EheNummer, Daten.tblEhenNummer.AsInteger,
        'Eheposition bleibt erhalten');

    { Ungespeicherte Eingaben duerfen das Schliessen verhindern. }
    Daten.tblPersonen.Edit;
    Daten.tblPersonenName.AsString := Daten.tblPersonenName.AsString + 'X';
    Check(Daten.tblPersonen.Modified);
    Check(not Daten.SchliesseTabellenLeerlauf,
      'Geaenderter Datensatz wird nicht geschlossen');
    Check(Daten.tblPersonen.Active);
    Daten.tblPersonen.Cancel;

    { Auch laufende Programmarbeit verhindert das Schliessen. }
    BeginneProgrammarbeit;
    try
      Check(not Daten.SchliesseTabellenLeerlauf,
        'Programmarbeit wird nicht vom Leerlauf unterbrochen');
      Check(Daten.tblPersonen.Active);
    finally
      BeendeProgrammarbeit;
    end;
  finally
    AktivVorher.Free;
    Daten.Free;
  end;
end;

procedure TGoldenTests.TestTemporaereKinderTabellen;
var
  Daten: TDataModule2;
  Ordner: string;
  Kinder: TPersonenKinder;
  Bezug: Integer;
  Probe: TElterngeschwisterProbe;

  procedure Person(ANummer, AVater, AMutter: Integer;
    const AGeschlecht, AName: string);
  begin
    Daten.tblPersonen.Append;
    Daten.tblPersonenNummer.AsInteger := ANummer;
    Daten.tblPersonenVater.AsInteger := AVater;
    Daten.tblPersonenMutter.AsInteger := AMutter;
    Daten.tblPersonenGeschlecht.AsString := AGeschlecht;
    Daten.tblPersonenName.AsString := AName;
    Daten.tblPersonen.Post;
  end;

  procedure Adoption(AKind, AVater, AMutter: Integer);
  begin
    Daten.tblAdoptionen.Append;
    Daten.tblAdoptionenNummer.AsInteger := AKind;
    Daten.tblAdoptionenAv.AsInteger := AVater;
    Daten.tblAdoptionenAm.AsInteger := AMutter;
    Daten.tblAdoptionen.Post;
  end;
begin
  Ordner := NeuerGoldenOrdner(ExtractFilePath(
    ExcludeTrailingPathDelimiter(TempDatenPfad)) + 'kinderfelder_');
  Check(FixtureKopieren(FixturePfad, Ordner));
  Daten := TDataModule2.Create(nil);
  Probe := TElterngeschwisterProbe.Create;
  try
    Daten.SetzeTabellenDatenbank(ExcludeTrailingPathDelimiter(Ordner));
    Daten.tblPersonen.EmptyTable;
    Daten.tblAdoptionen.EmptyTable;
    Daten.tblPersonen.Open;
    Person(11, 0, 0, 'M', 'Bezug');
    Person(13, 0, 11, 'W', 'WeiteresKind');
    Person(14, 11, 0, 'M', 'Primaerkind');
    Person(15, 0, 0, 'W', 'AdoptivkindV');
    Person(16, 0, 0, 'M', 'AdoptivkindM');
    Daten.tblAdoptionen.Open;
    Adoption(15, 11, 0);
    Adoption(16, 0, 11);
    Adoption(17, 11, 0);
    Check(Daten.tblPersonen.FindKey([11]));
    Daten.LeseWeitereKinder(Kinder, Bezug);
    CheckEquals(11, Bezug);
    CheckEquals(1, Length(Kinder));
    CheckEquals(13, Kinder[0].Nummer);
    CheckEquals('WeiteresKind', Kinder[0].Name);
    Daten.LeseAdoptivkinder(Kinder);
    CheckEquals(2, Length(Kinder));
    CheckEquals(15, Kinder[0].Nummer);
    CheckEquals(16, Kinder[1].Nummer);
    Daten.tblPersonen4.Filter := 'Nummer <> 16';
    Daten.tblPersonen4.Filtered := True;
    Daten.LeseAdoptivkinder(Kinder);
    CheckEquals(1, Length(Kinder));
    CheckEquals('AdoptivkindV', Kinder[0].Name);
    CheckEquals(11, Daten.tblPersonenNummer.AsInteger);
    Daten.LeseElterngeschwister(14, 13, Probe.Empfangen);
    CheckEquals('14:14:M:0;13:13:W:1;', Probe.Werte);
  finally
    Probe.Free;
    Daten.Free;
  end;
end;

procedure TGoldenTests.TestOrtsUndQuellenlistenDaten;
var
  Daten: TDataModule2;
  Ordner: string;
  Werte, Namen, Hoefe: TStringList;
begin
  Ordner := NeuerGoldenOrdner(ExtractFilePath(
    ExcludeTrailingPathDelimiter(TempDatenPfad)) + 'ortsquellen_');
  Check(FixtureKopieren(FixturePfad, Ordner));
  Daten := TDataModule2.Create(nil);
  Werte := TStringList.Create;
  Namen := TStringList.Create;
  Hoefe := TStringList.Create;
  try
    Daten.SetzeTabellenDatenbank(ExcludeTrailingPathDelimiter(Ordner));
    Daten.tblOrte.EmptyTable;
    Daten.tblGedcomQuellenTitel.EmptyTable;
    Daten.tblOrte.Open;
    Daten.tblOrte.Append;
    Daten.tblOrteOrt.AsString := 'Zwickau';
    Daten.tblOrte.Post;
    Daten.tblOrte.Append;
    Daten.tblOrteOrt.AsString := 'Aachen';
    Daten.tblOrte.Post;
    Daten.LeseOrtsliste(Werte);
    CheckEquals('ort_', Daten.tblOrte.IndexName);
    CheckEquals(2, Werte.Count);
    CheckEquals('Aachen', Werte[0]);
    CheckEquals('Zwickau', Werte[1]);
    Daten.PositioniereListenort('Zwickau');
    CheckEquals('Zwickau', Daten.tblOrteOrt.AsString);
    Daten.tblNachnamen.EmptyTable;
    Daten.tblNachnamen.Open;
    Daten.tblNachnamen.Append;
    Daten.tblNachnamenName.AsString := ' ';
    Daten.tblNachnamen.Post;
    Daten.tblNachnamen.Append;
    Daten.tblNachnamenName.AsString := 'Meier';
    Daten.tblNachnamen.Post;
    Daten.tblHofnamen.EmptyTable;
    Daten.tblHofnamen.Open;
    Daten.tblHofnamen.Append;
    Daten.tblHofnamenHofname.AsString := 'Hof';
    Daten.tblHofnamen.Post;
    Daten.tblNachnamen.Close;
    Daten.tblHofnamen.Close;
    Werte.Clear;
    Daten.LeseOFBAuswahllisten(Namen, Werte, Hoefe);
    Check(Daten.tblNachnamen.Active);
    Check(Daten.tblOrte.Active);
    Check(Daten.tblHofnamen.Active);
    Check(Daten.tblNachnamen.Eof);
    Check(Daten.tblOrte.Eof);
    Check(Daten.tblHofnamen.Eof);
    CheckEquals('ort_', Daten.tblOrte.IndexName);
    CheckEquals(1, Namen.Count);
    CheckEquals('Meier', Namen[0]);
    CheckEquals(2, Werte.Count);
    CheckEquals('Aachen', Werte[0]);
    CheckEquals(1, Hoefe.Count);
    CheckEquals('Hof', Hoefe[0]);
    Werte.Clear;
    Daten.tblGedcomQuellenTitel.Open;
    Daten.tblGedcomQuellenTitel.Append;
    Daten.tblGedcomQuellenTitelTitel.AsString := 'Zweite Quelle';
    Daten.tblGedcomQuellenTitel.Post;
    Daten.tblGedcomQuellenTitel.Append;
    Daten.tblGedcomQuellenTitelTitel.AsString := 'A Quelle';
    Daten.tblGedcomQuellenTitel.Post;
    Daten.LeseQuellenliste(Werte);
    CheckEquals('tit', Daten.tblGedcomQuellenTitel.IndexName);
    CheckEquals(2, Werte.Count);
    CheckEquals('A Quelle', Werte[0]);
    CheckEquals('Zweite Quelle', Werte[1]);
  finally
    Hoefe.Free;
    Namen.Free;
    Werte.Free;
    Daten.Free;
  end;
end;

procedure TGoldenTests.TestFokoListenoperationen;
var
  Daten: TDataModule2;
  Ordner: string;
  Probe: TFokoExportProbe;
  Fehler: Boolean;

  procedure Eintrag(const AName, AOrt, APLZ: string);
  begin
    Daten.tblFokoMitglieder.Append;
    Daten.tblFokoMitgliederNAME.AsString := AName;
    Daten.tblFokoMitgliederORT.AsString := AOrt;
    Daten.tblFokoMitgliederPLZ_KZ.AsString := APLZ;
    Daten.tblFokoMitgliederBEKENN.AsString := 'ev';
    Daten.tblFokoMitgliederSTAAT.AsString := 'D';
    Daten.tblFokoMitgliederTER.AsString := 'Wes';
    Daten.tblFokoMitgliederMK.AsString := 'M';
    Daten.tblFokoMitgliederVON.AsString := '1800';
    Daten.tblFokoMitgliederBIS.AsString := '1900';
    Daten.tblFokoMitglieder.Post;
  end;
begin
  Ordner := NeuerGoldenOrdner(ExtractFilePath(
    ExcludeTrailingPathDelimiter(TempDatenPfad)) + 'fokoliste_');
  Check(FixtureKopieren(FixturePfad, Ordner));
  Daten := TDataModule2.Create(nil);
  Probe := TFokoExportProbe.Create;
  Probe.Zeilen := TStringList.Create;
  try
    Daten.SetzeTabellenDatenbank(ExcludeTrailingPathDelimiter(Ordner));
    Daten.tblFokoMitglieder.EmptyTable;
    Daten.tblFokoMitglieder.Open;
    Eintrag('Zander', 'Aachen', '52000');
    Eintrag('Adler', 'Zwickau', '');
    Daten.SortiereFokoListe(fsName);
    CheckEquals('nam', Daten.tblFokoMitglieder.IndexName);
    CheckEquals('Adler', Daten.tblFokoMitgliederNAME.AsString);
    CheckEquals(1, Daten.ZaehleFokoOhnePLZ);
    Check(not Daten.tblFokoMitglieder.ControlsDisabled);
    CheckEquals('Adler', Daten.tblFokoMitgliederNAME.AsString);
    CheckEquals('Name'#9'Bekenntnis'#9'Staat'#9'PLZ_KZ'#9'Ort'#9 +
      'Territorium'#9'Beginn'#9'Ende', FokoTextKopf);
    Daten.ScanneFokoExport(Probe.Empfangen);
    CheckEquals(2, Probe.Zeilen.Count);
    CheckEquals('Adler'#9'ev'#9'D'#9#9'Zwickau'#9'Wes'#9'M'#9'18001900',
      Probe.Zeilen[0]);
    CheckEquals('Adler', Daten.tblFokoMitgliederNAME.AsString);
    Probe.Fehler := True;
    Fehler := False;
    try
      Daten.ScanneFokoExport(Probe.Empfangen);
    except
      on E: Exception do Fehler := E.Message = 'FOKO-Export-Testfehler';
    end;
    Check(Fehler);
    Check(not Daten.tblFokoMitglieder.ControlsDisabled);
    CheckEquals('Adler', Daten.tblFokoMitgliederNAME.AsString);
    Daten.SortiereFokoListe(fsOrt);
    CheckEquals('ort', Daten.tblFokoMitglieder.IndexName);
    CheckEquals('Aachen', Daten.tblFokoMitgliederORT.AsString);
    Daten.tblFokoMitglieder.Last;
    Daten.SortiereFokoListe(fsUnveraendert);
    CheckEquals('ort', Daten.tblFokoMitglieder.IndexName);
    CheckEquals('Aachen', Daten.tblFokoMitgliederORT.AsString);
    Daten.LoescheFokoZeile;
    CheckEquals(1, Daten.tblFokoMitglieder.RecordCount);
    CheckEquals(1, Daten.ZaehleFokoOhnePLZ);
  finally
    Probe.Zeilen.Free;
    Probe.Free;
    Daten.Free;
  end;
end;

procedure TBenennungTestFehler.VorEdit(DataSet: TDataSet);
begin
  raise Exception.Create('Benennung-Testfehler');
end;

procedure TGoldenTests.TestBerufsUndHofnamenUmbenennen;
var
  Daten: TDataModule2;
  Ordner: string;
  Fehler: TBenennungTestFehler;
  Fehlermeldung: Boolean;

  procedure Person(ANummer: Integer; const ABeruf, AHof: string);
  begin
    Daten.tblPersonen.Append;
    Daten.tblPersonenNummer.AsInteger := ANummer;
    Daten.tblPersonenBeruf.AsString := ABeruf;
    Daten.tblPersonenHausname.AsString := AHof;
    Daten.tblPersonen.Post;
  end;
begin
  Ordner := NeuerGoldenOrdner(ExtractFilePath(
    ExcludeTrailingPathDelimiter(TempDatenPfad)) + 'benennung_');
  Check(FixtureKopieren(FixturePfad, Ordner));
  Daten := TDataModule2.Create(nil);
  try
    Daten.SetzeTabellenDatenbank(ExcludeTrailingPathDelimiter(Ordner));
    Daten.tblPersonen.EmptyTable;
    Daten.tblBerufe.EmptyTable;
    Daten.tblHofnamen.EmptyTable;
    Daten.tblPersonen.Open;
    Person(11, 'Alt', 'Althof');
    Person(12, 'Alt', 'Althof');
    Person(13, 'Andere', 'Andererhof');
    Daten.tblPersonen2.Open;
    Daten.tblPersonen3.Open;
    Daten.tblPersonen4.Open;
    Daten.tblPersonen5.Open;
    Daten.tblPersonen6.Open;
    Daten.tblBerufe.Open;
    Daten.tblBerufe.Append;
    Daten.tblBerufeOcc.AsString := 'Alt';
    Daten.tblBerufe.Post;
    Daten.tblBerufe.Append;
    Daten.tblBerufeOcc.AsString := 'Neu';
    Daten.tblBerufe.Post;
    Daten.tblHofnamen.Open;
    Daten.tblHofnamen.Append;
    Daten.tblHofnamenHofname.AsString := 'Althof';
    Daten.tblHofnamen.Post;
    Check(Daten.tblPersonen.FindKey([13]));
    Daten.BerufUmbenennen('Alt', 'Neu');
    CheckEquals(13, Daten.tblPersonenNummer.AsInteger);
    Check(not Daten.tblPersonen.ControlsDisabled);
    Check(not Daten.tblBerufe.FindKey(['Alt']));
    Check(Daten.tblBerufe.FindKey(['Neu']));
    CheckEquals(1, Daten.tblBerufe.RecordCount);
    Check(Daten.tblPersonen.FindKey([11]));
    CheckEquals('Neu', Daten.tblPersonenBeruf.AsString);
    Check(Daten.tblPersonen.FindKey([12]));
    CheckEquals('Neu', Daten.tblPersonenBeruf.AsString);
    Daten.HofnameUmbenennen('Althof', 'Neuhof');
    CheckEquals(12, Daten.tblPersonenNummer.AsInteger);
    Check(not Daten.tblPersonen.ControlsDisabled);
    Check(not Daten.tblHofnamen.FindKey(['Althof']));
    Check(Daten.tblHofnamen.FindKey(['Neuhof']));
    Check(Daten.tblPersonen.FindKey([11]));
    CheckEquals('Neuhof', Daten.tblPersonenHausname.AsString);
    Daten.HofnameUmbenennen('Neuhof', 'Neuhof');
    Check(Daten.tblHofnamen.FindKey(['Neuhof']));
    Daten.BerufUmbenennen('Neu', '');
    Check(not Daten.tblBerufe.FindKey(['Neu']));
    CheckEquals(0, Daten.tblBerufe.RecordCount);
    Check(Daten.tblPersonen.FindKey([12]));
    CheckEquals('', Daten.tblPersonenBeruf.AsString);

    Fehler := TBenennungTestFehler.Create;
    try
      Check(Daten.tblPersonen.FindKey([13]));
      Daten.tblPersonen.BeforeEdit := Fehler.VorEdit;
      Fehlermeldung := False;
      try
        Daten.HofnameUmbenennen('Neuhof', 'Fehlerhof');
      except
        on E: Exception do Fehlermeldung := E.Message = 'Benennung-Testfehler';
      end;
      Daten.tblPersonen.BeforeEdit := nil;
      Check(Fehlermeldung);
      CheckEquals(13, Daten.tblPersonenNummer.AsInteger);
      Check(not Daten.tblPersonen.ControlsDisabled);
    finally
      Fehler.Free;
    end;
  finally
    Daten.Free;
  end;
end;

procedure TGoldenTests.TestNachnamenUmbenennen;
var
  Daten: TDataModule2;
  Ordner: string;

  procedure Person(ANummer: Integer; const AName, AJahr: string);
  begin
    Daten.tblPersonen.Append;
    Daten.tblPersonenNummer.AsInteger := ANummer;
    Daten.tblPersonenName.AsString := AName;
    Daten.tblPersonenGebjahr.AsString := AJahr;
    Daten.tblPersonen.Post;
  end;
begin
  Ordner := NeuerGoldenOrdner(ExtractFilePath(
    ExcludeTrailingPathDelimiter(TempDatenPfad)) + 'nachname_');
  Check(FixtureKopieren(FixturePfad, Ordner));
  Daten := TDataModule2.Create(nil);
  try
    Daten.SetzeTabellenDatenbank(ExcludeTrailingPathDelimiter(Ordner));
    Daten.tblPersonen.EmptyTable;
    Daten.tblNachnamen.EmptyTable;
    Daten.tblPersonen.Open;
    Person(11, 'Alpha', '1901');
    Person(12, 'Alpha', '1902');
    Person(13, 'AlphaX', '1903');
    Daten.tblPersonen2.Open;
    Daten.tblPersonen3.Open;
    Daten.tblPersonen4.Open;
    Daten.tblPersonen5.Open;
    Daten.tblPersonen6.Open;
    Daten.tblNachnamen.Open;
    Daten.tblNachnamen.Append;
    Daten.tblNachnamenName.AsString := 'Alpha';
    Daten.tblNachnamen.Post;
    Daten.tblNachnamen.Append;
    Daten.tblNachnamenName.AsString := 'AlphaX';
    Daten.tblNachnamen.Post;
    Check(Daten.tblPersonen.FindKey([13]));
    Daten.NachnameUmbenennen('Alpha', 'Alpha');
    Check(Daten.tblPersonen.FindKey([11]));
    CheckEquals('Alpha', Daten.tblPersonenName.AsString);
    Check(Daten.tblPersonen.FindKey([13]));
    Daten.NachnameUmbenennen('Alpha', 'ALPHA');
    CheckEquals(13, Daten.tblPersonenNummer.AsInteger);
    Check(Daten.tblPersonen.FindKey([11]));
    CheckEquals('ALPHA', Daten.tblPersonenName.AsString);
    Check(Daten.tblPersonen.FindKey([12]));
    CheckEquals('ALPHA', Daten.tblPersonenName.AsString);
    Check(Daten.tblPersonen.FindKey([13]));
    CheckEquals('AlphaX', Daten.tblPersonenName.AsString);
    Check(Daten.tblPersonen.FindKey([11]));
    Daten.NachnameUmbenennen('ALPHA', 'AlphaX');
    CheckEquals(11, Daten.tblPersonenNummer.AsInteger);
    CheckEquals('AlphaX', Daten.tblPersonenName.AsString);
    Check(Daten.tblPersonen.FindKey([11]));
    CheckEquals('AlphaX', Daten.tblPersonenName.AsString);
    Check(Daten.tblPersonen.FindKey([12]));
    CheckEquals('AlphaX', Daten.tblPersonenName.AsString);
    Daten.tblNachnamen.IndexName := 'nam_';
    Check(not Daten.tblNachnamen.FindKey(['ALPHA']));
    Check(Daten.tblNachnamen.FindKey(['AlphaX']));
    CheckEquals(1, Daten.tblNachnamen.RecordCount);
  finally
    Daten.Free;
  end;
end;

procedure TGoldenTests.TestGedcomPaaraufbau;
var
  TestDaten: TDataModule2;
  Fortschritt: TGedcomPaarFortschrittProbe;
  Ordner: string;
  AdoptionsVerweise: AnsiString;
  ExportPerson: TGedcomExportPerson;
  FamilienQuellen: TGedcomFamilienQuellen;
  EheAnzahl: Integer;
  OFBFilter: TOFBFilter;
  FilterDienst: TOFBFilterDienst;
  OFBRegeln: TOFBArbeitsregeln;
  BerufscanProbe: TBerufscanFehlerProbe;
  Suchfeld: TPersonenSuchfeld;
  Listenwerte: TStringList;
  BerufscanFehler: Boolean;
  EhePosition, ElternNummer: Integer;
  Raster: TPersonenlistenRaster;

  procedure Person(ANummer, AVater, AMutter: Integer; const AGeschlecht: string);
  begin
    TestDaten.tblPersonen.Append;
    TestDaten.tblPersonenNummer.AsInteger := ANummer;
    TestDaten.tblPersonenVater.AsInteger := AVater;
    TestDaten.tblPersonenMutter.AsInteger := AMutter;
    TestDaten.tblPersonenGeschlecht.AsString := AGeschlecht;
    if ANummer = 11 then
    begin
      TestDaten.tblPersonenName.AsString := 'Mustermann';
      TestDaten.tblPersonenHausname.AsString := 'Hof';
      TestDaten.tblPersonenVornamen.AsString := 'Max';
      TestDaten.tblPersonenGebjahr.AsString := '1900';
      TestDaten.tblPersonenGebmonat.AsString := '01';
      TestDaten.tblPersonenGebtag.AsString := '21';
      TestDaten.tblPersonenTaufjahr.AsString := '1901';
      TestDaten.tblPersonenTaufpat.AsString := 'Testpate';
      TestDaten.tblPersonenTodesurs.AsString := 'Testursache';
      TestDaten.tblPersonenQuelle.AsString := 'Testquelle';
      TestDaten.tblPersonenQuelleg.AsString := 'Geburtsquelle';
      TestDaten.tblPersonenQuellet.AsString := 'Taufquelle';
      TestDaten.tblPersonenQuelles.AsString := 'Sterbequelle';
      TestDaten.tblPersonenQuelleb.AsString := 'Bestattungsquelle';
    end;
    TestDaten.tblPersonen.Post;
  end;

  procedure Ehe(APerson, APartner: Integer);
  begin
    TestDaten.tblEhen2.Append;
    TestDaten.tblEhen2Nummer.AsInteger := APerson;
    TestDaten.tblEhen2Epnum.AsInteger := APartner;
    TestDaten.tblEhen2Verbind.AsString := 'Eheschliessung';
    if APartner = 12 then
    begin
      TestDaten.tblEhen2Saort.AsString := 'Berlin';
      TestDaten.tblEhen2Sajahr.AsString := '1905';
      TestDaten.tblEhen2Samonat.AsString := '02';
      TestDaten.tblEhen2Satag.AsString := '03';
    end
    else
      TestDaten.tblEhen2Saort.AsString := 'Hamburg';
    TestDaten.tblEhen2Hqu.AsString := 'Kirchenquelle';
    TestDaten.tblEhen2Saqu.AsString := 'Standesquelle';
    TestDaten.tblEhen2Schqu.AsString := 'Scheidungsquelle';
    TestDaten.tblEhen2.Post;
  end;

  procedure Adoption(AKind, AVater, AMutter: Integer);
  begin
    TestDaten.tblAdoptionen.Append;
    TestDaten.tblAdoptionenNummer.AsInteger := AKind;
    TestDaten.tblAdoptionenAv.AsInteger := AVater;
    TestDaten.tblAdoptionenAm.AsInteger := AMutter;
    TestDaten.tblAdoptionen.Post;
  end;

  procedure PruefePaar(const AVater, AMutter, AKinder, ANummer: string);
  var
    ExportPaar: TGedcomExportPaar;
  begin
    TestDaten.tblPaare.IndexName := 'v';
    Check(TestDaten.tblPaare.FindKey([AVater]), 'Vaterindex');
    while not TestDaten.tblPaare.Eof and
      (TestDaten.tblPaareFv.AsString = AVater) and
      (TestDaten.tblPaareFm.AsString <> AMutter) do
      TestDaten.tblPaare.Next;
    Check(not TestDaten.tblPaare.Eof, 'Paar vorhanden');
    CheckEquals(AVater, TestDaten.tblPaareFv.AsString);
    CheckEquals(AMutter, TestDaten.tblPaareFm.AsString);
    CheckEquals(AKinder, TestDaten.tblPaareFk.AsString);
    CheckEquals(ANummer, TestDaten.tblPaareFn.AsString);
    ExportPaar := TestDaten.LeseGedcomExportPaar;
    CheckEquals(AVater, string(ExportPaar.Vater));
    CheckEquals(AMutter, string(ExportPaar.Mutter));
    CheckEquals(AKinder, string(ExportPaar.Kinder));
    CheckEquals(ANummer, string(ExportPaar.Nummer));
    if ANummer = '1' then
    begin
      CheckEquals('Kirchenquelle', string(ExportPaar.Kirche.Quelle));
      CheckEquals('Standesquelle', string(ExportPaar.Standesamt.Quelle));
      CheckEquals('Scheidungsquelle', string(ExportPaar.Scheidung.Quelle));
    end;
  end;

  procedure PruefeFamilienverweise(ANummer: Integer; const AErwartet: string);
  var
    DateiPuffer: array[0..MAX_PATH - 1] of Char;
    Datei: TextFile;
    Zeilen: TStringList;
    Schreiber: TGedcomFamilienverweisSchreiber;
  begin
    TestDaten.tblPersonen.IndexName := '';
    Check(TestDaten.tblPersonen.FindKey([ANummer]));
    Check(GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, DateiPuffer) <> 0);
    try
      AssignFile(Datei, DateiPuffer);
      Rewrite(Datei);
      try
        Schreiber := TGedcomFamilienverweisSchreiber.Create(Datei);
        try
          TestDaten.DurchlaufeGedcomFamilienverweise(Schreiber.Schreibe);
        finally
          Schreiber.Free;
        end;
      finally
        CloseFile(Datei);
      end;
      Zeilen := TStringList.Create;
      try
        Zeilen.LoadFromFile(DateiPuffer);
        CheckEquals(AErwartet, Zeilen.Text);
      finally
        Zeilen.Free;
      end;
    finally
      Windows.DeleteFile(DateiPuffer);
    end;
  end;

  procedure PruefeQuellenverweise;
  var
    DateiPuffer: array[0..MAX_PATH - 1] of Char;
    Datei: TextFile;
    Zeilen: TStringList;
    Quellenliste, Nummer: AnsiString;
  begin
    TestDaten.tblGedcomQuellenTitel.Open;
    TestDaten.tblGedcomQuellenTitel.IndexName := 'tit';
    TestDaten.tblGedcomQuellenTitel.Append;
    TestDaten.tblGedcomQuellenTitelTitel.AsString := 'Testquelle';
    TestDaten.tblGedcomQuellenTitel.Post;
    Nummer := IntToStr(TestDaten.tblGedcomQuellenTitel.RecNo);
    Quellenliste := '';
    Check(GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, DateiPuffer) <> 0);
    try
      AssignFile(Datei, DateiPuffer);
      Rewrite(Datei);
      try
        SchreibeGefundenenGedcomQuellenverweis(TestDaten, Datei,
          'Testquelle', True, @Quellenliste);
        SchreibeGefundenenGedcomQuellenverweis(TestDaten, Datei,
          'FehlendeTestquelle', False, @Quellenliste);
        SchreibeGefundenenGedcomQuellenverweis(TestDaten, Datei,
          'Testquelle', False, @Quellenliste);
        SchreibeGefundenenGedcomQuellenverweis(TestDaten, Datei,
          'Testquelle', False, nil);
      finally
        CloseFile(Datei);
      end;
      Zeilen := TStringList.Create;
      try
        Zeilen.LoadFromFile(DateiPuffer);
        CheckEquals('1 SOUR @S' + string(Nummer) + '@'#13#10 +
          '2 SOUR @S' + string(Nummer) + '@'#13#10 +
          '2 SOUR @S' + string(Nummer) + '@'#13#10, Zeilen.Text);
        CheckEquals(string(Zahl6(StrToInt(Nummer)) + '*' +
          Zahl6(StrToInt(Nummer)) + '*'), string(Quellenliste));
      finally
        Zeilen.Free;
      end;
    finally
      Windows.DeleteFile(DateiPuffer);
    end;
  end;

  procedure PruefeVorfahrenEhe;
  const
    TestOrt = 'ZZEheOrt930998';
  var
    EheDaten: TGedcomExportEhe;
    DateiPuffer: array[0..MAX_PATH - 1] of Char;
    Datei: TextFile;
    Zeilen: TStringList;
    Ortsliste, Quellenliste, Ortsnummer, Quellennummer: AnsiString;
  begin
    EheDaten := TestDaten.LeseGedcomExportEhe;
    CheckEquals('Eheschliessung', string(EheDaten.Verbindung));
    CheckEquals('Kirchenquelle', string(EheDaten.Quellen.Kirche));
    TestDaten.tblOrte.Open;
    TestDaten.tblOrte.IndexName := 'ort_';
    Check(not TestDaten.tblOrte.FindKey([TestOrt]));
    TestDaten.tblOrte.Append;
    TestDaten.tblOrteOrt.AsString := TestOrt;
    TestDaten.tblOrteLand.AsString := 'DE';
    TestDaten.tblOrte.Post;
    Ortsnummer := IntToStr(TestDaten.tblOrte.RecNo);
    Check(TestDaten.tblGedcomQuellenTitel.FindKey(['Testquelle']));
    Quellennummer := IntToStr(TestDaten.tblGedcomQuellenTitel.RecNo);
    EheDaten.Verbindung := 'Eheschliessung und andere Beziehung';
    EheDaten.Kirche.Tag := '21';
    EheDaten.Kirche.Monat := '1';
    EheDaten.Kirche.Jahr := '1900';
    EheDaten.Kirche.Ort := TestOrt;
    EheDaten.Kirche.Zeugen := ' M'#$FC'ller ';
    EheDaten.Quellen.Kirche := 'Testquelle';
    EheDaten.Standesamt.Tag := '';
    EheDaten.Standesamt.Monat := '';
    EheDaten.Standesamt.Jahr := '1901';
    EheDaten.Standesamt.Ort := '';
    EheDaten.Standesamt.Zeugen := 'Nicht ausgeben';
    EheDaten.Quellen.Standesamt := 'Testquelle';
    EheDaten.Scheidung.Jahr := '1902';
    EheDaten.Scheidung.Ort := '';
    EheDaten.Quellen.Scheidung := 'Testquelle';
    Ortsliste := '';
    Quellenliste := '';
    Check(GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, DateiPuffer) <> 0);
    try
      AssignFile(Datei, DateiPuffer);
      Rewrite(Datei);
      try
        SchreibeGedcomVorfahrenEhe(TestDaten, Datei, EheDaten,
          '000001000002', Ortsliste, Quellenliste, True);
      finally
        CloseFile(Datei);
      end;
      Zeilen := TStringList.Create;
      try
        Zeilen.LoadFromFile(DateiPuffer);
        CheckEquals('1 _STAT MARRIED'#13#10'1 _STAT NOT MARRIED'#13#10 +
          '1 MARR'#13#10'2 TYPE RELI'#13#10'2 DATE 21 JAN 1900'#13#10 +
          '2 PLAC ' + TestOrt + ',,,DE'#13#10 +
          '3 _LOC @P' + string(Ortsnummer) + '@'#13#10 +
          '2 _WITN  M'#$C3#$BC'ller '#13#10 +
          '2 SOUR @S' + string(Quellennummer) + '@'#13#10 +
          '1 MARR'#13#10'2 TYPE CIVIL'#13#10'2 DATE 1901'#13#10 +
          '1 DIV'#13#10'2 DATE 1902'#13#10 +
          '2 SOUR @S' + string(Quellennummer) + '@'#13#10 +
          '1 NOTE not marr'#13#10, Zeilen.Text);
        CheckEquals(string(Zahl6(StrToInt(Ortsnummer)) + '*'), string(Ortsliste));
        CheckEquals(string(Zahl6(StrToInt(Quellennummer)) + '*' +
          Zahl6(StrToInt(Quellennummer)) + '*'), string(Quellenliste));
      finally
        Zeilen.Free;
      end;
    finally
      Windows.DeleteFile(DateiPuffer);
    end;
  end;

  procedure PruefePaarEreignisse;
  const
    TestOrt = 'ZZEheOrt930998';
    FehlenderOrt = 'ZZEheFehlt930998';
  var
    PaarDaten: TGedcomExportPaar;
    OrtDaten: TGedcomEreignisOrt;
    DateiPuffer: array[0..MAX_PATH - 1] of Char;
    Datei: TextFile;
    Zeilen: TStringList;
    Ortsliste, Ortsnummer, Quellennummer, FehlenderOrtswert: AnsiString;
  begin
    PaarDaten := TestDaten.LeseGedcomExportPaar;
    PaarDaten.Verbindung := 'A';
    PaarDaten.Kirche.Datum := '.  .';
    PaarDaten.Kirche.Ort := FehlenderOrt;
    PaarDaten.Kirche.Zeugen := 'Zeuge';
    PaarDaten.Kirche.Quelle := 'Testquelle';
    PaarDaten.Standesamt.Datum := '';
    PaarDaten.Standesamt.Ort := TestOrt;
    PaarDaten.Standesamt.Zeugen := '';
    PaarDaten.Standesamt.Quelle := 'Testquelle';
    PaarDaten.Scheidung.Datum := '1902';
    PaarDaten.Scheidung.Ort := FehlenderOrt;
    PaarDaten.Scheidung.Quelle := 'Testquelle';
    Check(TestDaten.tblOrte.FindKey([TestOrt]));
    Ortsnummer := IntToStr(TestDaten.tblOrte.RecNo);
    Check(not TestDaten.SucheGedcomEreignisOrt(FehlenderOrt));
    OrtDaten := TestDaten.LeseGedcomEreignisOrt;
    FehlenderOrtswert := FehlenderOrt + ',' + OrtDaten.Kreis + ',' +
      OrtDaten.Bundesland + ',' + OrtDaten.Land;
    Check(TestDaten.tblOrte.FindKey([TestOrt]));
    Check(TestDaten.tblGedcomQuellenTitel.FindKey(['Testquelle']));
    Quellennummer := IntToStr(TestDaten.tblGedcomQuellenTitel.RecNo);
    Ortsliste := '';
    Check(GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, DateiPuffer) <> 0);
    try
      AssignFile(Datei, DateiPuffer);
      Rewrite(Datei);
      try
        SchreibeGedcomPaarEreignisse(TestDaten, Datei, PaarDaten, Ortsliste, False);
      finally
        CloseFile(Datei);
      end;
      Zeilen := TStringList.Create;
      try
        Zeilen.LoadFromFile(DateiPuffer);
        CheckEquals('1 MARR'#13#10'2 DATE .  .'#13#10 +
          '2 _WITN Zeuge'#13#10'2 SOUR @S' + string(Quellennummer) + '@'#13#10 +
          '1 _STAT NOT MARRIED'#13#10 +
          '1 MARR'#13#10'2 TYPE CIVIL'#13#10 +
          '2 PLAC ' + TestOrt + ',,,DE'#13#10 +
          '3 _LOC @P' + string(Ortsnummer) + '@'#13#10 +
          '2 SOUR @S' + string(Quellennummer) + '@'#13#10 +
          '1 DIV'#13#10'2 DATE 1902'#13#10 +
          '2 PLAC ' + string(FehlenderOrtswert) + #13#10 +
          '2 SOUR @S' + string(Quellennummer) + '@'#13#10 +
          '1 NOTE not marr'#13#10, Zeilen.Text);
        CheckEquals(string(Zahl6(StrToInt(Ortsnummer)) + '*'), string(Ortsliste));
      finally
        Zeilen.Free;
      end;
    finally
      Windows.DeleteFile(DateiPuffer);
    end;
  end;

begin
  Ordner := NeuerGoldenOrdner(ExtractFilePath(
    ExcludeTrailingPathDelimiter(TempDatenPfad)) + 'gedcompaar_');
  Check(FixtureKopieren(FixturePfad, Ordner));
  TestDaten := TDataModule2.Create(nil);
  Fortschritt := TGedcomPaarFortschrittProbe.Create;
  FilterDienst := nil;
  try
    TestDaten.SetzeTabellenDatenbank(ExcludeTrailingPathDelimiter(Ordner));
    TestDaten.tblPersonen.EmptyTable;
    TestDaten.tblEhen2.EmptyTable;
    TestDaten.tblAdoptionen.EmptyTable;
    TestDaten.tblPersonen.Open;
    Person(11, 0, 0, 'M');
    Person(12, 0, 0, 'W');
    Person(13, 11, 12, 'M');
    Person(14, 0, 0, 'W');
    Person(15, 0, 14, 'W');
    Check(TestDaten.tblPersonen.FindKey([11]));
    BerufscanProbe := TBerufscanFehlerProbe.Create;
    try
      for Suchfeld := Low(TPersonenSuchfeld) to High(TPersonenSuchfeld) do
      begin
        BerufscanFehler := False;
        try
          TestDaten.ScannePersonensuchfeld(Suchfeld, BerufscanProbe.Passt,
            BerufscanProbe.Empfangen);
        except
          on E: Exception do BerufscanFehler := E.Message = 'Berufscan-Testfehler';
        end;
        Check(BerufscanFehler, 'Fehler des Trefferempfaengers wird weitergegeben');
        CheckEquals(11, TestDaten.tblPersonenNummer.AsInteger,
          'Listenscan stellt die Person nach Fehler wieder her');
        Check(not TestDaten.tblPersonen.ControlsDisabled,
          'Listenscan gibt die Controls nach Fehler wieder frei');
      end;
    finally
      BerufscanProbe.Free;
    end;
    TestDaten.tblNachnamen.EmptyTable;
    TestDaten.tblNachnamen.Open;
    TestDaten.tblNachnamen.Append;
    TestDaten.tblNachnamenName.AsString := 'Testname';
    TestDaten.tblNachnamen.Post;
    TestDaten.ErgaenzeLeerenNachnamen;
    TestDaten.ErgaenzeLeerenNachnamen;
    Listenwerte := TStringList.Create;
    try
      TestDaten.LeseNachnamenliste(Listenwerte);
      CheckEquals(2, Listenwerte.Count, 'Leerer Nachname wird nur einmal ergaenzt');
      CheckEquals('', Trim(Listenwerte[0]));
      CheckEquals('Testname', Listenwerte[1]);
      TestDaten.tblHofnamen.EmptyTable;
      TestDaten.tblHofnamen.Open;
      TestDaten.tblHofnamen.Append;
      TestDaten.tblHofnamenHofname.AsString := 'Testhof';
      TestDaten.tblHofnamen.Post;
      Listenwerte.Clear;
      TestDaten.LeseHofnamenliste(Listenwerte);
      CheckEquals(1, Listenwerte.Count);
      CheckEquals('Testhof', Listenwerte[0]);
    finally
      Listenwerte.Free;
    end;
    ExportPerson := TestDaten.LeseGedcomExportPerson;
    CheckEquals('Testpate', string(ExportPerson.Taufpaten));
    CheckEquals('Testursache', string(ExportPerson.Todesursache));
    CheckEquals('Testquelle', string(ExportPerson.Quelle));
    CheckEquals('Geburtsquelle', string(ExportPerson.Geburtsquelle));
    CheckEquals('Taufquelle', string(ExportPerson.Taufquelle));
    CheckEquals('Sterbequelle', string(ExportPerson.Sterbequelle));
    CheckEquals('Bestattungsquelle', string(ExportPerson.Bestattungsquelle));
    PruefeQuellenverweise;
    TestDaten.tblEhen2.Open;
    Ehe(11, 12);
    Ehe(12, 11);
    TestDaten.tblEhen2.Close;
    TestDaten.tblAdoptionen.Open;
    Adoption(16, 11, 12);
    Adoption(17, 0, 14);
    Adoption(19, 18, 0);
    TestDaten.tblAdoptionen.Close;
    TestDaten.tblEhen.Open;
    TestDaten.tblEhen.First;
    FamilienQuellen := TestDaten.LeseGedcomEheQuellen;
    CheckEquals('Kirchenquelle', string(FamilienQuellen.Kirche));
    CheckEquals('Standesquelle', string(FamilienQuellen.Standesamt));
    CheckEquals('Scheidungsquelle', string(FamilienQuellen.Scheidung));
    PruefeVorfahrenEhe;
    TestDaten.ErstelleGedcomPaare(AdoptionsVerweise, Fortschritt.Melden);
    CheckEquals(3, TestDaten.tblPaare.RecordCount);
    PruefePaar('000011', '000012', '000013*000016*', '1');
    PruefePaarEreignisse;
    PruefePaar('000000', '000014', '000015*000017*', '2');
    PruefePaar('000018', '000000', '000019*', '3');
    PruefeFamilienverweise(11, '1 FAMS @F1@'#13#10);
    PruefeFamilienverweise(12, '1 FAMS @F1@'#13#10);
    PruefeFamilienverweise(13, '1 FAMC @F1@'#13#10);
    PruefeFamilienverweise(14, '1 FAMS @F2@'#13#10);
    PruefeFamilienverweise(15, '1 FAMC @F2@'#13#10);
    CheckEquals('000016*000001#000017*000002#000019*000003#',
      string(AdoptionsVerweise));
    CheckEquals('11*12*13*14*15*', Fortschritt.Nummern);
    CheckEquals(5, Fortschritt.Gesamt);
    TestDaten.tblVorfahren.EmptyTable;
    TestDaten.tblVorfahren.Open;
    TestDaten.tblVorfahren.Append;
    TestDaten.tblVorfahrenPp.AsInteger := 11;
    TestDaten.tblVorfahrenLfdn.AsInteger := 1;
    TestDaten.tblVorfahrenNummer.AsInteger := 11;
    TestDaten.tblVorfahren.Post;
    TestDaten.tblVorfahren.Append;
    TestDaten.tblVorfahrenPp.AsInteger := 12;
    TestDaten.tblVorfahrenLfdn.AsInteger := 2;
    TestDaten.tblVorfahrenNummer.AsInteger := 12;
    TestDaten.tblVorfahren.Post;
    TestDaten.tblVorfahren.Append;
    TestDaten.tblVorfahrenPp.AsInteger := 14;
    TestDaten.tblVorfahrenLfdn.AsInteger := 3;
    TestDaten.tblVorfahrenNummer.AsInteger := 14;
    TestDaten.tblVorfahren.Post;
    TestDaten.tblVorfahren.IndexName := 'lfn';
    TestDaten.PositioniereGedcomVorfahrenEhe('000001000002', EheAnzahl);
    CheckEquals(1, EheAnzahl);
    CheckEquals(11, TestDaten.tblPersonenNummer.AsInteger);
    CheckEquals(12, TestDaten.tblEhenEpnum.AsInteger);
    CheckEquals(11, TestDaten.tblVorfahrenNummer.AsInteger);
    TestDaten.tblEhen2.Open;
    Ehe(11, 14);
    TestDaten.tblEhen2.Close;
    TestDaten.tblEhen.Refresh;
    TestDaten.PositioniereGedcomVorfahrenEhe('000001000003', EheAnzahl);
    CheckEquals(2, EheAnzahl);
    CheckEquals(14, TestDaten.tblEhenEpnum.AsInteger);
    CheckEquals(14, TestDaten.tblVorfahrenNummer.AsInteger);
    TestDaten.PositioniereGedcomVorfahrenEhe('000003000001', EheAnzahl);
    CheckEquals(0, EheAnzahl);
    Check(TestDaten.tblEhen.Eof);
    CheckEquals(14, TestDaten.tblVorfahrenNummer.AsInteger);
    Check(TestDaten.tblPersonen.FindKey([11]));
    TestDaten.tblEhen4.Open;
    TestDaten.tblEhen4.IndexName := 'num';
    OFBFilter.Namen := '*Mustermann*';
    OFBFilter.Orte := '*Berlin*';
    OFBFilter.Hofnamen := '*';
    OFBFilter.NurHofnamen := False;
    FilterDienst := TOFBFilterDienst.Create(TestDaten, OFBFilter);
    CheckFalse(FilterDienst.Passt);
    Check(TestDaten.tblEhen4.Eof or
      (TestDaten.tblEhen4Nummer.AsInteger <> 11));
    OFBFilter.Orte := '*Hamburg*';
    FilterDienst.Filter := OFBFilter;
    Check(FilterDienst.Passt);
    TestDaten.tblEhen4.First;
    EhePosition := TestDaten.tblEhen4.RecNo;
    OFBFilter.Hofnamen := '*Hof*';
    OFBFilter.NurHofnamen := True;
    FilterDienst.Filter := OFBFilter;
    Check(FilterDienst.Passt);
    CheckEquals(EhePosition, TestDaten.tblEhen4.RecNo);
    OFBFilter.Hofnamen := '*Andere*';
    FilterDienst.Filter := OFBFilter;
    CheckFalse(FilterDienst.Passt);
    OFBFilter.NurHofnamen := False;
    OFBFilter.Hofnamen := '*';
    OFBFilter.Namen := '*';
    OFBFilter.Orte := '*Berlin*';
    FilterDienst.Filter := OFBFilter;
    Check(TestDaten.tblPersonen.FindKey([13]));
    CheckFalse(FilterDienst.Passt, 'Ohne Ehe und Ortsangabe kein Ortstreffer');
    Check(TestDaten.tblPersonen.FindKey([11]));
    TestDaten.tblPersonen.Edit;
    TestDaten.tblPersonenGebort.AsString := 'Berlin';
    TestDaten.tblPersonen.Post;
    TestDaten.tblEhen4.First;
    EhePosition := TestDaten.tblEhen4.RecNo;
    Check(FilterDienst.Passt, 'Geburtsort wird direkt beruecksichtigt');
    CheckEquals(EhePosition, TestDaten.tblEhen4.RecNo,
      'Personenorttreffer positioniert die Ehetabelle nicht');
    TestDaten.tblPersonen.Edit;
    TestDaten.tblPersonenGebort.Clear;
    TestDaten.tblPersonen.Post;
    TestDaten.tblOFBArbeit.FileName := Ordner + 'lfbh2.xml';
    TestDaten.tblOFBArbeit.Open;
    TestDaten.tblOFBArbeit.EmptyDataSet;
    OFBRegeln := StandardOFBArbeitsregeln;
    TestDaten.BeginneOFBArbeitsEintrag(True, False, False, OFBRegeln.PersonSortieren);
    CheckEquals('Mustermann', TestDaten.tblOFBArbeitNam.AsString);
    CheckEquals('000011', TestDaten.tblOFBArbeitProb.AsString);
    CheckEquals('Max19001901', TestDaten.tblOFBArbeitIx.AsString);
    TestDaten.tblOFBArbeit.Cancel;
    TestDaten.BeginneOFBArbeitsEintrag(True, False, True, OFBRegeln.PersonSortieren);
    CheckEquals('Max', TestDaten.tblOFBArbeitIx.AsString);
    TestDaten.tblOFBArbeit.Cancel;
    TestDaten.BeginneOFBArbeitsEintrag(True, True, False, OFBRegeln.PersonSortieren);
    CheckEquals('19000121', TestDaten.tblOFBArbeitIx.AsString);
    TestDaten.tblOFBArbeit.Cancel;
    TestDaten.BeginneOFBArbeitsEintrag(False, False, False, OFBRegeln.PersonSortieren);
    CheckEquals('', TestDaten.tblOFBArbeitIx.AsString);
    Check(TestDaten.tblEhen4.FindKey([11]));
    TestDaten.SetzeOFBEheSortierwert(False, OFBRegeln.EheSortieren);
    CheckEquals('19050203', TestDaten.tblOFBArbeitIx.AsString);
    TestDaten.tblOFBArbeit.Cancel;
    TestDaten.tblPersonen.Edit;
    TestDaten.tblPersonenKommentar.AsString := 'Ohne Kennung';
    TestDaten.tblPersonen.Post;
    TestDaten.BeginneOFBArbeitsEintrag(False, False, False, OFBRegeln.PersonSortieren);
    TestDaten.tblOFBArbeitHei.AsString := 'TEST';
    TestDaten.SetzeOFBHeimatkennung(False, OFBRegeln.HeimatLesen);
    CheckEquals('TEST', TestDaten.tblOFBArbeitHei.AsString);
    TestDaten.SetzeOFBHeimatkennung(True, OFBRegeln.HeimatLesen);
    CheckEquals('', TestDaten.tblOFBArbeitHei.AsString);
    TestDaten.tblOFBArbeit.Cancel;
    TestDaten.BeginneOFBArbeitsEintrag(True, False, False, ProbeOFBPerson);
    CheckEquals('PROBE', TestDaten.tblOFBArbeitIx.AsString);
    TestDaten.SetzeOFBEheSortierwert(False, ProbeOFBEhe);
    CheckEquals('EHE', TestDaten.tblOFBArbeitIx.AsString);
    TestDaten.SetzeOFBHeimatkennung(True, ProbeOFBHeimat);
    CheckEquals('TEST', TestDaten.tblOFBArbeitHei.AsString);
    TestDaten.tblOFBArbeit.Cancel;
    TestDaten.tblOFBArbeit.EmptyDataSet;
    TestDaten.tblEhen3.Open;
    TestDaten.tblEhen3.IndexName := 'num';
    TestDaten.tblPersonen.IndexName := '';
    TestDaten.tblPersonen.First;
    OFBFilter.Namen := '*';
    OFBFilter.Orte := '*';
    OFBFilter.Hofnamen := '*';
    OFBFilter.NurHofnamen := False;
    FilterDienst.Filter := OFBFilter;
    OFBRegeln.PersonSortieren := ProbeOFBPerson;
    OFBRegeln.EheSortieren := ProbeOFBEhe;
    OFBRegeln.HeimatLesen := ProbeOFBHeimat;
    TestDaten.ErstelleOFBMaenner(FilterDienst.Passt, True, True, False, True,
      OFBRegeln);
    TestDaten.tblOFBArbeit.IndexName := 'Pro';
    Check(TestDaten.tblOFBArbeit.FindKey(['000011']));
    CheckEquals('EHE', TestDaten.tblOFBArbeitIx.AsString);
    CheckEquals('TEST', TestDaten.tblOFBArbeitHei.AsString);
    TestDaten.tblOFBArbeit.EmptyDataSet;
    TestDaten.tblOFBArbeit.IndexName := '';
    TestDaten.tblPersonen.First;
    OFBRegeln := StandardOFBArbeitsregeln;
    TestDaten.ErstelleOFBMaenner(FilterDienst.Passt, True, True, False, True,
      OFBRegeln);
    Check(TestDaten.tblPersonen.Eof);
    CheckEquals(2, TestDaten.tblOFBArbeit.RecordCount);
    TestDaten.tblOFBArbeit.IndexName := 'Pro';
    Check(TestDaten.tblOFBArbeit.FindKey(['000011']));
    CheckEquals('000012*000014*000000*', TestDaten.tblOFBArbeitEh.AsString);
    CheckEquals('19050203', TestDaten.tblOFBArbeitIx.AsString);
    Check(TestDaten.tblOFBArbeit.FindKey(['000013']));
    CheckEquals('000000*', TestDaten.tblOFBArbeitEh.AsString);
    TestDaten.tblPersonen.First;
    TestDaten.ErstelleOFBFrauen(FilterDienst.Passt, True, True, False, True,
      OFBRegeln);
    Check(TestDaten.tblPersonen.Eof);
    CheckEquals(4, TestDaten.tblOFBArbeit.RecordCount);
    TestDaten.tblOFBArbeit.IndexName := 'Pro';
    CheckFalse(TestDaten.tblOFBArbeit.FindKey(['000012']));
    Check(TestDaten.tblOFBArbeit.FindKey(['000014']));
    CheckEquals('', TestDaten.tblOFBArbeitEh.AsString);
    Check(TestDaten.tblOFBArbeit.FindKey(['000015']));
    CheckEquals('', TestDaten.tblOFBArbeitEh.AsString);
    TestDaten.BereiteOFBArbeitsdatenVor(False, True);
    CheckEquals(3, TestDaten.tblOFBArbeit.RecordCount);
    TestDaten.tblOFBArbeit.IndexName := 'Pro';
    CheckFalse(TestDaten.tblOFBArbeit.FindKey(['000013']));
    Check(TestDaten.tblOFBArbeit.FindKey(['000014']));
    ElternNummer := TestDaten.tblOFBArbeitNm.AsInteger;
    Check(ElternNummer > 0);
    Check(TestDaten.tblOFBArbeit.FindKey(['000015']));
    CheckEquals(ElternNummer, TestDaten.tblOFBArbeitAus.AsInteger);
    TestDaten.tblOrte.IndexName := 'ort_';
    Check(TestDaten.tblOrte.FindKey(['ZZEheOrt930998']));
    TestDaten.tblOrte.Edit;
    TestDaten.tblOrteAbk.AsString := 'ZZ';
    TestDaten.tblOrte.Post;
    EhePosition := TestDaten.tblOrte.RecNo;
    TestDaten.tblAusgabeZeilen.EmptyTable;
    TestDaten.tblAusgabeZeilen.Open;
    TestDaten.ErgaenzeOFBOrtsverzeichnis('', IEOFBOrtsabkuerzungen,
      OFBOrtsregisterZeile);
    CheckEquals(0, TestDaten.tblAusgabeZeilen.RecordCount);
    TestDaten.ErgaenzeOFBOrtsverzeichnis(Zahl6(EhePosition) + '*',
      IEOFBOrtsabkuerzungen, OFBOrtsregisterZeile);
    CheckEquals(5, TestDaten.tblAusgabeZeilen.RecordCount);
    TestDaten.tblAusgabeZeilen.First;
    TestDaten.tblAusgabeZeilen.Next;
    TestDaten.tblAusgabeZeilen.Next;
    CheckEquals('Orts-Abk' + UTF8Encode(WideChar($00FC)) + 'rzungen:',
      Trim(TestDaten.tblAusgabeZeilenZeile.AsString));
    TestDaten.tblAusgabeZeilen.Last;
    CheckEquals('ZZ: ZZEheOrt930998',
      Trim(TestDaten.tblAusgabeZeilenZeile.AsString));
    TestDaten.tblPersonen.IndexName := '';
    Check(TestDaten.tblPersonen.FindKey([12]));
    TestDaten.tblPersonen.Edit;
    TestDaten.tblPersonenName.AsString := 'Mustermann';
    TestDaten.tblPersonenVornamen.AsString := 'Max';
    TestDaten.tblPersonenGebjahr.AsString := '1900';
    TestDaten.tblPersonen.Post;
    TestDaten.tblAusgabeZeilen.Close;
    TestDaten.tblAusgabeZeilen.EmptyTable;
    TestDaten.tblAusgabeZeilen.Open;
    TestDaten.tblPersonen.IndexName := 'namgeb';
    TestDaten.ScannePersonenliste(plaMehrfachEintraege,
      [ploGeburtsjahr], nil, PersonenlistenOptionenText, EinzelpersonenText,
      TPersonenlistenDuplikatVerarbeitung.Create, Raster);
    CheckEquals(2, TestDaten.tblAusgabeZeilen.RecordCount);
    TestDaten.tblAusgabeZeilen.First;
    CheckEquals('(11) MUSTERMANN Max * 1900',
      Trim(TestDaten.tblAusgabeZeilenZeile.AsString));
    TestDaten.tblAusgabeZeilen.Next;
    CheckEquals('(12) MUSTERMANN Max * 1900',
      Trim(TestDaten.tblAusgabeZeilenZeile.AsString));
  finally
    FilterDienst.Free;
    Fortschritt.Free;
    TestDaten.Free;
  end;
end;

procedure TGoldenTests.TestGedcomOrtsPositionierung;
const
  OrtA = 'ZZPositionsortA930998';
  OrtB = 'ZZPositionsortB930998';
var
  TestDaten: TDataModule2;
  Ordner: string;
  NummerA, NummerB: Integer;
  ExportOrt: TGedcomExportOrt;
begin
  { Der PLAC-Export sammelt die Satznummern der _LOC-Verweise und muss die
    Ortstabelle vor dem Schreiben jedes _LOC-Satzes wieder auf die Nummer
    positionieren (Original: tblOrte.RecNo := StrToInt(Nummer)). }
  Ordner := NeuerGoldenOrdner(ExtractFilePath(
    ExcludeTrailingPathDelimiter(TempDatenPfad)) + 'gedcomort_');
  Check(FixtureKopieren(FixturePfad, Ordner));
  TestDaten := TDataModule2.Create(nil);
  try
    TestDaten.SetzeTabellenDatenbank(ExcludeTrailingPathDelimiter(Ordner));
    TestDaten.tblOrte.EmptyTable;
    TestDaten.tblOrte.Open;
    TestDaten.tblOrte.IndexName := 'ort_';
    TestDaten.tblOrte.Append;
    TestDaten.tblOrteOrt.AsString := OrtA;
    TestDaten.tblOrteLkr.AsString := 'KA';
    TestDaten.tblOrteLand.AsString := 'LA';
    TestDaten.tblOrte.Post;
    NummerA := TestDaten.tblOrte.RecNo;
    TestDaten.tblOrte.Append;
    TestDaten.tblOrteOrt.AsString := OrtB;
    TestDaten.tblOrteLkr.AsString := 'KB';
    TestDaten.tblOrteLand.AsString := 'LB';
    TestDaten.tblOrte.Post;
    NummerB := TestDaten.tblOrte.RecNo;
    Check(NummerA <> NummerB, 'verschiedene Satznummern');
    Check(TestDaten.SucheGedcomEreignisOrt(OrtA));
    CheckEquals(NummerA, TestDaten.GedcomEreignisOrtSatznummer);
    Check(TestDaten.SucheGedcomEreignisOrt(OrtB));
    TestDaten.PositioniereGedcomEreignisOrt(NummerA);
    ExportOrt := TestDaten.LeseGedcomExportOrt;
    CheckEquals(OrtA, string(ExportOrt.Name));
    CheckEquals('KA', string(ExportOrt.Kreis));
    CheckEquals('LA', string(ExportOrt.Land));
    TestDaten.PositioniereGedcomEreignisOrt(NummerB);
    ExportOrt := TestDaten.LeseGedcomExportOrt;
    CheckEquals(OrtB, string(ExportOrt.Name));
    CheckEquals('KB', string(ExportOrt.Kreis));
    CheckEquals('LB', string(ExportOrt.Land));
    TestDaten.BeginneGedcomExport;
    try
      Check(TestDaten.SucheGedcomEreignisOrt(OrtB));
      CheckEquals(NummerB, TestDaten.GedcomEreignisOrtSatznummer);
      TestDaten.PositioniereGedcomEreignisOrt(NummerA);
      ExportOrt := TestDaten.LeseGedcomExportOrt;
      CheckEquals(OrtA, string(ExportOrt.Name));
      CheckEquals('LA', string(ExportOrt.Land));
      TestDaten.PositioniereGedcomEreignisOrt(NummerB);
      ExportOrt := TestDaten.LeseGedcomExportOrt;
      CheckEquals(OrtB, string(ExportOrt.Name));
      CheckEquals('LB', string(ExportOrt.Land));
    finally
      TestDaten.BeendeGedcomExport;
    end;
  finally
    TestDaten.Free;
  end;
end;

type
  TPersonenalterProbe = class
    Daten: TDataModule2;
    Gelesen: TPersonenAltersdaten;
    ImEdit, Ladevorgang, Fehler: Boolean;
    procedure NachEdit(DataSet: TDataSet);
    function Berechnen(const AWerte: TPersonenAltersdaten): string;
  end;

procedure TPersonenalterProbe.NachEdit(DataSet: TDataSet);
begin
  Daten.tblPersonenGebjahr.AsString := '1902';
end;

function TPersonenalterProbe.Berechnen(const AWerte: TPersonenAltersdaten): string;
begin
  Gelesen := AWerte;
  ImEdit := Daten.tblPersonen.State = dsEdit;
  Ladevorgang := Daten.PersonenLadevorgangAktiv;
  if Fehler then
    raise Exception.Create('Altersberechnung-Testfehler');
  Result := 'Testalter';
end;

procedure TGoldenTests.TestEinzelpersonenScan;
var
  Daten: TDataModule2;
  Ordner: string;
  Raster: TPersonenlistenRaster;
  Nummer: Integer;
  Altersprobe: TPersonenalterProbe;
  Anzeige: TDatumsAnzeigeViewModel;
  Fehler: Boolean;

  procedure PruefePersonenDatum(Art: TAHNPersonenDatum;
    const Tag, Monat, Jahr: string);
  var
    Teile: TAHNDatumsTeile;
  begin
    Daten.LesePersonenDatum(Art, Teile);
    CheckEquals(Tag, Teile.Tag);
    CheckEquals(Monat, Teile.Monat);
    CheckEquals(Jahr, Teile.Jahr);
  end;

  procedure PruefeEheDatum(Art: TAHNEheDatum;
    const Tag, Monat, Jahr: string);
  var
    Teile: TAHNDatumsTeile;
  begin
    Daten.LeseEheDatum(Art, Teile);
    CheckEquals(Tag, Teile.Tag);
    CheckEquals(Monat, Teile.Monat);
    CheckEquals(Jahr, Teile.Jahr);
  end;
begin
  Ordner := NeuerGoldenOrdner(ExtractFilePath(
    ExcludeTrailingPathDelimiter(TempDatenPfad)) + 'einzelpersonen_');
  Check(FixtureKopieren(FixturePfad, Ordner));
  Daten := TDataModule2.Create(nil);
  try
    Daten.SetzeTabellenDatenbank(ExcludeTrailingPathDelimiter(Ordner));
    Daten.tblPersonen.EmptyTable;
    Daten.tblEhen.EmptyTable;
    Daten.tblPersonen.Open;
    Daten.tblEhen.Open;
    Daten.tblPersonen.Append;
    Daten.tblPersonenNummer.AsInteger := 11;
    Daten.tblPersonenName.AsString := 'Muster';
    Daten.tblPersonenVornamen.AsString := 'Max';
    Daten.tblPersonenBeruf.AsString := 'Beruf';
    Daten.tblPersonenGeschlecht.AsString := 'M';
    Daten.tblPersonenGebtag.AsString := '1';
    Daten.tblPersonenGebmonat.AsString := '2';
    Daten.tblPersonenGebjahr.AsString := '1900';
    Daten.tblPersonenGebort.AsString := 'Bonn';
    Daten.tblPersonenTauftag.AsString := '5';
    Daten.tblPersonenTaufmonat.AsString := '6';
    Daten.tblPersonenTaufjahr.AsString := '1901';
    Daten.tblPersonenSttag.AsString := '3';
    Daten.tblPersonenStmonat.AsString := '4';
    Daten.tblPersonenStjahr.AsString := '1980';
    Daten.tblPersonenStort.AsString := 'Koeln';
    Daten.tblPersonenBegtag.AsString := '7';
    Daten.tblPersonenBegmonat.AsString := '8';
    Daten.tblPersonenBegjahr.AsString := '1981';
    Daten.tblPersonen.Post;
    Nummer := Daten.BereitePersonenlistenScanVor;
    try
      Daten.ScannePersonenliste(plaEinzelpersonen, [], nil,
        PersonenlistenOptionenText, EinzelpersonenText, nil, Raster);
      CheckEquals(1, Length(Raster));
      CheckEquals(11, Raster[0].Nummer);
      CheckEquals('MUSTER Max, Beruf  * 1.2.1900 Bonn3.4.1980 Koeln',
        Raster[0].Name);
    finally
      Daten.SchliessePersonenlistenScan(Nummer);
    end;
    CheckFalse(Daten.tblPersonen.ControlsDisabled);
    CheckFalse(Daten.tblEhen.ControlsDisabled);
    CheckEquals(11, Daten.tblPersonenNummer.AsInteger);
    PruefePersonenDatum(apdGeburt, '1', '2', '1900');
    PruefePersonenDatum(apdTaufe, '5', '6', '1901');
    PruefePersonenDatum(apdTod, '3', '4', '1980');
    PruefePersonenDatum(apdBeerdigung, '7', '8', '1981');
    Altersprobe := TPersonenalterProbe.Create;
    try
      Altersprobe.Daten := Daten;
      Daten.tblPersonen.AfterEdit := Altersprobe.NachEdit;
      Daten.SpeicherePersonenalter(Altersprobe.Berechnen);
      Check(Altersprobe.ImEdit);
      Check(Altersprobe.Ladevorgang);
      CheckEquals('1902', Altersprobe.Gelesen.Geburt.Jahr);
      CheckEquals('5', Altersprobe.Gelesen.Taufe.Tag);
      CheckEquals('4', Altersprobe.Gelesen.Tod.Monat);
      CheckEquals('Testalter', Daten.tblPersonenAlter.AsString);
      Check(Daten.tblPersonen.State = dsBrowse);
      CheckFalse(Daten.PersonenLadevorgangAktiv);
      Altersprobe.Fehler := True;
      Fehler := False;
      try
        Daten.SpeicherePersonenalter(Altersprobe.Berechnen);
      except
        on E: Exception do
          if E.Message = 'Altersberechnung-Testfehler' then
            Fehler := True
          else
            raise;
      end;
      Check(Fehler);
      CheckFalse(Daten.PersonenLadevorgangAktiv);
      Check(Daten.tblPersonen.State = dsEdit);
      Daten.tblPersonen.Cancel;
    finally
      Daten.tblPersonen.AfterEdit := nil;
      Altersprobe.Free;
    end;
    Anzeige := TDatumsAnzeigeViewModel.Create(Daten.LesePersonenDatum,
      Daten.LeseEheDatum, Daten.SpeicherePersonenalter);
    try
      Anzeige.AktualisierePersonenalter;
      CheckEquals(TrimRight(AHNHelpers.AltersText('1', '2', '1902',
        '1980', '4', '3', '1901', '6', '5')),
        Daten.tblPersonenAlter.AsString);
    finally
      Anzeige.Free;
    end;
    Daten.tblEhen2.Open;
    Daten.tblEhen2.Append;
    Daten.tblEhen2Nummer.AsInteger := 11;
    Daten.tblEhen2Epnum.AsInteger := 12;
    Daten.tblEhen2Htag.AsString := '1';
    Daten.tblEhen2Hmonat.AsString := '2';
    Daten.tblEhen2Hjahr.AsString := '1920';
    Daten.tblEhen2Satag.AsString := '3';
    Daten.tblEhen2Samonat.AsString := '4';
    Daten.tblEhen2Sajahr.AsString := '1921';
    Daten.tblEhen2Schtag.AsString := '5';
    Daten.tblEhen2Schmonat.AsString := '6';
    Daten.tblEhen2Schjahr.AsString := '1922';
    Daten.tblEhen2.Post;
    Daten.tblEhen.Refresh;
    Daten.tblEhen.First;
    PruefeEheDatum(aedKirchlich, '1', '2', '1920');
    PruefeEheDatum(aedStandesamt, '3', '4', '1921');
    PruefeEheDatum(aedTrennung, '5', '6', '1922');
  finally
    Daten.Free;
  end;
end;

function TExcelEheProbe.Lesen(AFeld: TExcelEhefeld): string;
begin
  Lesefolge := Lesefolge + IntToStr(Ord(AFeld)) + ';';
  case AFeld of
    exeVerbindung: Result := 'V';
    exePartnerName: Result := 'Partner';
    exePartnerVornamen: Result := 'Vor';
    exePartnerNummer: Result := '12';
    exeHtag:
      begin
        GroesseVorHtag := Integer(GetFileSize(TTextRec(Datei^).Handle, nil));
        Result := '2';
      end;
  else
    Result := '';
  end;
end;

function TExcelEheProbe.PartnerVorhanden: Boolean;
begin
  Result := Partner;
end;

procedure TGoldenTests.TestExcelEheformatMitUndOhnePartner;
var
  Probe: TExcelEheProbe;
  Datei: TextFile;
  Pfad: string;
  Zeilen: TStringList;
  MitPartner: Boolean;
begin
  Pfad := NeuerGoldenOrdner(ExtractFilePath(
    ExcludeTrailingPathDelimiter(TempDatenPfad)) + 'excelehe_') + 'ehe.txt';
  Probe := TExcelEheProbe.Create;
  Zeilen := TStringList.Create;
  try
    Probe.Datei := @Datei;
    for MitPartner := False to True do
    begin
      Probe.Partner := MitPartner;
      Probe.Lesefolge := '';
      AssignFile(Datei, Pfad);
      Rewrite(Datei);
      try
        SchreibeExcelEhefelder(Datei, Probe.Lesen, Probe.PartnerVorhanden);
      finally
        CloseFile(Datei);
      end;
      Zeilen.LoadFromFile(Pfad);
      CheckEquals(1, Zeilen.Count);
      if MitPartner then
      begin
        Check(Pos(#9'V'#9'Partner Vor (12)'#9'2'#9, Zeilen[0]) = 1);
        Check(Pos('0;1;2;3;4;', Probe.Lesefolge) = 1, 'Partner-Lesefolge');
        CheckEquals(Length(#9'V'#9'Partner Vor (12)'), Probe.GroesseVorHtag);
      end
      else
      begin
        Check(Pos(#9'V'#9'2'#9, Zeilen[0]) = 1);
        Check(Pos('0;4;', Probe.Lesefolge) = 1, 'Kein Partnerfeld gelesen');
        CheckEquals(Length(#9'V'), Probe.GroesseVorHtag);
      end;
    end;
  finally
    if FileExists(Pfad) then SysUtils.DeleteFile(Pfad);
    Zeilen.Free;
    Probe.Free;
  end;
end;

function TExcelPersonenProbe.Lesen(AFeld: TExcelPersonenfeld): string;
begin
  Inc(Leseanzahl);
  case AFeld of
    expNummer: Result := '7';
    expVater:
      begin
        Name := 'Aktuell';
        Result := '1';
      end;
    expName:
      begin
        GroesseVorName := Integer(GetFileSize(TTextRec(Datei^).Handle, nil));
        Result := Name;
      end;
  else
    Result := '';
  end;
end;

procedure TGoldenTests.TestExcelPersonenformatLiestFelderEinzeln;
var
  Probe: TExcelPersonenProbe;
  Datei: TextFile;
  Pfad: string;
  Zeilen: TStringList;
begin
  Pfad := NeuerGoldenOrdner(ExtractFilePath(
    ExcludeTrailingPathDelimiter(TempDatenPfad)) + 'excelformat_') + 'person.txt';
  Probe := TExcelPersonenProbe.Create;
  Zeilen := TStringList.Create;
  try
    Probe.Name := 'Alt';
    Probe.Datei := @Datei;
    AssignFile(Datei, Pfad);
    Rewrite(Datei);
    try
      SchreibeExcelPersonenfelder(Datei, Probe.Lesen);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Pfad);
    CheckEquals(1, Zeilen.Count);
    Check(Pos('7'#9'1'#9#9'Aktuell'#9, Zeilen[0]) = 1);
    CheckEquals(44, Probe.Leseanzahl);
    CheckEquals(4, Probe.GroesseVorName);
  finally
    if FileExists(Pfad) then SysUtils.DeleteFile(Pfad);
    Zeilen.Free;
    Probe.Free;
  end;
end;

procedure TNummernReserveProbe.NachPersonenEdit(DataSet: TDataSet);
begin
  Daten.tblNummernReserve.Edit;
  Daten.tblNummernReserveNum.AsInteger := 11;
  Daten.tblNummernReserve.Post;
end;

procedure TGoldenTests.TestPersonennummerVergabeMitReserve;
var
  Daten: TDataModule2;
  Probe: TNummernReserveProbe;
  Ordner: string;
  AlteMaxNummer: Integer;
begin
  Ordner := NeuerGoldenOrdner(ExtractFilePath(
    ExcludeTrailingPathDelimiter(TempDatenPfad)) + 'personennummer_');
  Check(FixtureKopieren(FixturePfad, Ordner));
  Daten := TDataModule2.Create(nil);
  Probe := TNummernReserveProbe.Create;
  AlteMaxNummer := gIntWert120;
  try
    Probe.Daten := Daten;
    Daten.SetzeTabellenDatenbank(ExcludeTrailingPathDelimiter(Ordner));
    Daten.tblPersonen.EmptyTable;
    Daten.tblNummernReserve.EmptyTable;
    Daten.tblPersonen.Open;
    Daten.tblNummernReserve.Open;
    Daten.tblPersonen.Append;
    Daten.tblPersonenNummer.AsInteger := 0;
    Daten.tblPersonenName.AsString := 'Test';
    Daten.tblPersonen.Post;
    gIntWert120 := 500;
    Daten.AktualisiereDetailsPersonennummer(True, DetailsNummernvergabe);
    CheckEquals(0, Daten.tblPersonenNummer.AsInteger);
    CheckEquals(500, gIntWert120);
    Daten.AktualisiereEintragPersonennummer(True, EintragNummernvergabe);
    CheckEquals(501, Daten.tblPersonenNummer.AsInteger);
    CheckEquals(501, gIntWert120);
    Daten.tblPersonen.CheckBrowseMode;
    Daten.tblPersonen.Edit;
    Daten.tblPersonenNummer.AsInteger := 0;
    Daten.tblPersonen.Post;
    Daten.tblNummernReserve.Append;
    Daten.tblNummernReserveNum.AsInteger := 0;
    Daten.tblNummernReserve.Post;
    Daten.AktualisiereDetailsPersonennummer(True, DetailsNummernvergabe);
    CheckEquals(502, Daten.tblPersonenNummer.AsInteger);
    CheckEquals(502, gIntWert120);
    Daten.tblPersonen.CheckBrowseMode;
    Daten.tblPersonen.Edit;
    Daten.tblPersonenNummer.AsInteger := 0;
    Daten.tblPersonen.Post;
    Daten.AktualisiereEintragPersonennummer(True, EintragNummernvergabe);
    CheckEquals(0, Daten.tblPersonenNummer.AsInteger);
    Check(Daten.tblNummernReserve.IsEmpty);
    Daten.tblNummernReserve.Append;
    Daten.tblNummernReserveNum.AsInteger := 10;
    Daten.tblNummernReserve.Post;
    Daten.tblPersonen.AfterEdit := Probe.NachPersonenEdit;
    try
      Daten.AktualisiereDetailsPersonennummer(True, DetailsNummernvergabe);
    finally
      Daten.tblPersonen.AfterEdit := nil;
    end;
    CheckEquals(11, Daten.tblPersonenNummer.AsInteger);
    Check(Daten.tblNummernReserve.IsEmpty);
  finally
    gIntWert120 := AlteMaxNummer;
    Probe.Free;
    Daten.Free;
  end;
end;

procedure TGoldenTests.TestSpitzVorfahrenStandesamtBeschreibung;
var
  Daten: TDataModule2;
  Lauf: TSpitzVorfahrenlaufModel;
  Ordner: string;
begin
  Ordner := NeuerGoldenOrdner(ExtractFilePath(
    ExcludeTrailingPathDelimiter(TempDatenPfad)) + 'spitzbeschreibung_');
  Check(FixtureKopieren(FixturePfad, Ordner));
  Daten := TDataModule2.Create(nil);
  try
    Daten.SetzeTabellenDatenbank(ExcludeTrailingPathDelimiter(Ordner));
    Daten.tblPersonen.EmptyTable;
    Daten.tblEhen.EmptyTable;
    Daten.tblPersonen.Open;
    Daten.tblPersonen.Append;
    Daten.tblPersonenNummer.AsInteger := 11;
    Daten.tblPersonenName.AsString := 'Vater';
    Daten.tblPersonen.Post;
    Daten.tblPersonen.Append;
    Daten.tblPersonenNummer.AsInteger := 12;
    Daten.tblPersonenVater.AsInteger := 11;
    Daten.tblPersonenName.AsString := 'Kind';
    Daten.tblPersonen.Post;
    Daten.tblEhen2.Open;
    Daten.tblEhen2.Append;
    Daten.tblEhen2Nummer.AsInteger := 11;
    Daten.tblEhen2Epnum.AsInteger := 11;
    Daten.tblEhen2Verbind.AsString := 'Eheschliessung';
    Daten.tblEhen2Satag.AsString := '1';
    Daten.tblEhen2Samonat.AsString := '2';
    Daten.tblEhen2Sajahr.AsString := '1900';
    Daten.tblEhen2Saort.AsString := 'Ort';
    Daten.tblEhen2Hqu.AsString := 'Quelle';
    Daten.tblEhen2Satrauz.AsString := 'Zeuge';
    Daten.tblEhen2.Post;
    Daten.tblEhen2.Close;
    Lauf := TSpitzVorfahrenlaufModel.Create(1);
    try
      Check(Daten.ErzeugeSpitzVorfahren(12, 'm', '1',
        ErzeugeSpitzVorfahrenlaufRegeln(Lauf), True, True,
        SpitzVorfahrenStandesamtFormatieren, nil, nil));
      Check(Daten.tblVorfahren.FindKey([2]));
      CheckEquals(11, Daten.tblVorfahrenNummer.AsInteger);
      CheckEquals('(S) 1.2.1900.Ort [Quelle]; TZ: Zeuge',
        Daten.tblVorfahrenHd.AsString);
    finally
      Lauf.Free;
    end;
  finally
    Daten.Free;
  end;
end;

procedure TGoldenTests.TestSpitzbasisScanDaten;
var
  Daten: TDataModule2;
  Ordner: string;
  Gesamt: Integer;
begin
  Ordner := NeuerGoldenOrdner(ExtractFilePath(
    ExcludeTrailingPathDelimiter(TempDatenPfad)) + 'spitzbasis_');
  Check(FixtureKopieren(FixturePfad, Ordner));
  Daten := TDataModule2.Create(nil);
  try
    Daten.SetzeTabellenDatenbank(ExcludeTrailingPathDelimiter(Ordner));
    Daten.tblPersonen.EmptyTable;
    Daten.tblEhen.EmptyTable;
    Daten.tblPersonen.Open;
    Daten.tblPersonen.Append;
    Daten.tblPersonenNummer.AsInteger := 11;
    Daten.tblPersonenName.AsString := 'Alpha';
    Daten.tblPersonenVornamen.AsString := 'Anna';
    Daten.tblPersonenGeschlecht.AsString := 'W';
    Daten.tblPersonenGebtag.AsString := '1';
    Daten.tblPersonenGebmonat.AsString := '2';
    Daten.tblPersonenGebjahr.AsString := '1900';
    Daten.tblPersonenGebort.AsString := 'Bonn';
    Daten.tblPersonenSttag.AsString := '3';
    Daten.tblPersonenStmonat.AsString := '4';
    Daten.tblPersonenStjahr.AsString := '1980';
    Daten.tblPersonenStort.AsString := 'Koeln';
    Daten.tblPersonen.Post;
    Daten.tblPersonen.Append;
    Daten.tblPersonenNummer.AsInteger := 12;
    Daten.tblPersonenVater.AsInteger := 11;
    Daten.tblPersonenName.AsString := 'Beta';
    Daten.tblPersonenVornamen.AsString := 'Bernd';
    Daten.tblPersonenGeschlecht.AsString := 'M';
    Daten.tblPersonenGebjahr.AsString := '1900';
    Daten.tblPersonenStjahr.AsString := '1970';
    Daten.tblPersonen.Post;
    Daten.tblPersonen.Append;
    Daten.tblPersonenNummer.AsInteger := 13;
    Daten.tblPersonenVater.AsInteger := 12;
    Daten.tblPersonenName.AsString := 'Gamma';
    Daten.tblPersonen.Post;
    Daten.tblEhen2.Open;
    Daten.tblEhen2.Append;
    Daten.tblEhen2Nummer.AsInteger := 11;
    Daten.tblEhen2Epnum.AsInteger := 15;
    Daten.tblEhen2Verbind.AsString := 'Eheschliessung';
    Daten.tblEhen2.Post;
    Daten.tblEhen2.Close;

    Daten.BereiteSpitzbasisScanVor(False, 0, Gesamt);
    try
      CheckEquals(3, Gesamt);
      Daten.ScanneSpitzbasis(sbaAlleSpitzenAhnen, Gesamt, nil,
        SpitzbasisFormatierung, SpitzbasisAuswahlRegeln);
      CheckEquals(1, Daten.tblAlphabetListe.RecordCount);
      Daten.tblAlphabetListe.First;
      CheckEquals('11', Trim(Daten.tblAlphabetListeKn.AsString));
      CheckEquals('Alpha Anna , oo * 1.2.1900 Bonn + 3.4.1980 Koeln',
        Daten.tblAlphabetListeNamvorn.AsString);
    finally
      Daten.StelleSpitzbasisScanIndizesZurueck;
      Daten.SchliesseSpitzbasisScan(True);
    end;

    Daten.tblVorfahren.EmptyTable;
    Daten.tblVorfahren.Open;
    Daten.tblVorfahren.Append;
    Daten.tblVorfahrenPp.AsInteger := 11;
    Daten.tblVorfahrenLfdn.AsInteger := 1;
    Daten.tblVorfahrenNummer.AsInteger := 11;
    Daten.tblVorfahrenKek.AsFloat := 2;
    Daten.tblVorfahren.Post;
    Daten.BereiteSpitzbasisScanVor(True, 0, Gesamt);
    try
      CheckEquals(1, Gesamt);
      Daten.ScanneSpitzbasis(sbaProbandenSpitzenAhnen, Gesamt, nil,
        SpitzbasisFormatierung, SpitzbasisAuswahlRegeln);
      CheckEquals(1, Daten.tblAlphabetListe.RecordCount);
      Daten.tblAlphabetListe.First;
      CheckEquals('11', Trim(Daten.tblAlphabetListeKn.AsString));
      CheckEquals('[2] Alpha Anna , oo * 1.2.1900 Bonn + 3.4.1980 Koeln',
        Daten.tblAlphabetListeNamvorn.AsString);
    finally
      Daten.StelleSpitzbasisScanIndizesZurueck;
      Daten.SchliesseSpitzbasisScan(True);
    end;

    Daten.BereiteSpitzbasisScanVor(False, 0, Gesamt);
    try
      Daten.ScanneSpitzbasis(sbaBasisAhnen, Gesamt, nil,
        SpitzbasisFormatierung, SpitzbasisAuswahlRegeln);
      CheckEquals(1, Daten.tblAlphabetListe.RecordCount);
      Daten.tblAlphabetListe.First;
      CheckEquals('12', Trim(Daten.tblAlphabetListeKn.AsString));
      CheckEquals('Beta Bernd (Nachfahren) * ..1900 + ..1970',
        TrimRight(Daten.tblAlphabetListeNamvorn.AsString));
    finally
      Daten.StelleSpitzbasisScanIndizesZurueck;
      Daten.SchliesseSpitzbasisScan(True);
    end;
  finally
    Daten.Free;
  end;
end;

procedure TGoldenTests.TestGedcomExportJahresfilter;
const
  TestNummer = 930970;
var
  Offen1, Offen6, Gefiltert1, Gefiltert6, Angelegt: Boolean;
  Index1, Index6, Filter1, Filter6: string;
  Marke1, Marke6: TBookmark;
begin
  Offen1 := DataModule2.tblPersonen.Active;
  Offen6 := DataModule2.tblPersonen6.Active;
  Index1 := DataModule2.tblPersonen.IndexName;
  Index6 := DataModule2.tblPersonen6.IndexName;
  Filter1 := DataModule2.tblPersonen.Filter;
  Filter6 := DataModule2.tblPersonen6.Filter;
  Gefiltert1 := DataModule2.tblPersonen.Filtered;
  Gefiltert6 := DataModule2.tblPersonen6.Filtered;
  Marke1 := nil;
  Marke6 := nil;
  Angelegt := False;
  try
    DataModule2.tblPersonen.Open;
    DataModule2.tblPersonen6.Open;
    if Offen1 and not DataModule2.tblPersonen.IsEmpty then
      Marke1 := DataModule2.tblPersonen.GetBookmark;
    if Offen6 and not DataModule2.tblPersonen6.IsEmpty then
      Marke6 := DataModule2.tblPersonen6.GetBookmark;
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen6.Filtered := False;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen6.IndexName := '';
    Check(not DataModule2.tblPersonen.FindKey([TestNummer]));
    DataModule2.tblPersonen.Append;
    DataModule2.tblPersonenNummer.AsInteger := TestNummer;
    DataModule2.tblPersonenGebjahr.AsString := '1800';
    DataModule2.tblPersonenTaufjahr.AsString := '1920';
    DataModule2.tblPersonen.Post;
    Angelegt := True;
    DataModule2.tblPersonen6.Refresh;
    DataModule2.SetzeGedcomExportJahresfilter(1900);
    Check(not DataModule2.tblPersonen.FindKey([TestNummer]));
    Check(not DataModule2.tblPersonen6.FindKey([TestNummer]));
    DataModule2.SetzeGedcomExportJahresfilter(1950);
    Check(DataModule2.tblPersonen.FindKey([TestNummer]));
    Check(DataModule2.tblPersonen6.FindKey([TestNummer]));
  finally
    if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen.Cancel;
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen6.Filtered := False;
    DataModule2.tblPersonen.IndexName := '';
    if Angelegt and DataModule2.tblPersonen.FindKey([TestNummer]) then
      DataModule2.tblPersonen.Delete;
    DataModule2.tblPersonen.IndexName := Index1;
    DataModule2.tblPersonen6.IndexName := Index6;
    DataModule2.tblPersonen.Filter := Filter1;
    DataModule2.tblPersonen6.Filter := Filter6;
    DataModule2.tblPersonen.Filtered := Gefiltert1;
    DataModule2.tblPersonen6.Filtered := Gefiltert6;
    if Marke1 <> nil then
    begin
      if DataModule2.tblPersonen.BookmarkValid(Marke1) then
        DataModule2.tblPersonen.GotoBookmark(Marke1);
      DataModule2.tblPersonen.FreeBookmark(Marke1);
    end;
    if Marke6 <> nil then
    begin
      if DataModule2.tblPersonen6.BookmarkValid(Marke6) then
        DataModule2.tblPersonen6.GotoBookmark(Marke6);
      DataModule2.tblPersonen6.FreeBookmark(Marke6);
    end;
    if not Offen6 then DataModule2.tblPersonen6.Close;
    if not Offen1 then DataModule2.tblPersonen.Close;
  end;
end;

procedure TGoldenTests.TestGedcomElternBeziehung;
const
  Vater = 930971;
  Mutter = 930972;
  Andere = 930973;
  Kind = 930974;
  Kind2 = 930975;
  Kind3 = 930976;
var
  PersonenOffen, EhenOffen, PersonenGefiltert, EhenGefiltert: Boolean;
  PersonenIndex, EhenIndex, PersonenFilter, EhenFilter: string;
  PersonenMarke, EhenMarke: TBookmark;
  KindAngelegt, Kind2Angelegt, Kind3Angelegt, VaterAngelegt, MutterAngelegt,
    EigeneVerbindungen: Boolean;
  Fortschritt: TGedcomFortschrittProbe;
  AdoptionsVerweise: AnsiString;
  PaarAnzahl: Integer;
  Paar, AnderesPaar: TGedcomExportPaar;
  Ortsliste: AnsiString;
  Datei: TextFile;
  DateiPuffer: array[0..MAX_PATH - 1] of Char;
  Zeilen: TStringList;

  function FindeVerbindung(APerson, APartner: Integer): Boolean;
  begin
    Result := False;
    if DataModule2.tblEhen2.FindKey([APerson]) then
      while not DataModule2.tblEhen2.Eof and
        (DataModule2.tblEhen2Nummer.AsInteger = APerson) do
      begin
        if DataModule2.tblEhen2Epnum.AsInteger = APartner then
        begin
          Result := True;
          Exit;
        end;
        DataModule2.tblEhen2.Next;
      end;
  end;

  function AnzahlVerbindungen(APerson, APartner: Integer): Integer;
  begin
    Result := 0;
    if DataModule2.tblEhen2.FindKey([APerson]) then
      while not DataModule2.tblEhen2.Eof and
        (DataModule2.tblEhen2Nummer.AsInteger = APerson) do
      begin
        if DataModule2.tblEhen2Epnum.AsInteger = APartner then Inc(Result);
        DataModule2.tblEhen2.Next;
      end;
  end;

  procedure EntferneVerbindung(APerson, APartner: Integer);
  begin
    while FindeVerbindung(APerson, APartner) do DataModule2.tblEhen2.Delete;
  end;

  function Familienverweise(ANummer: Integer): string;
  var
    Puffer: array[0..MAX_PATH - 1] of Char;
    Ausgabe: TextFile;
    Schreiber: TGedcomFamilienverweisSchreiber;
    Inhalt: TStringList;
  begin
    Check(DataModule2.tblPersonen.FindKey([ANummer]));
    Check(GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, Puffer) <> 0);
    try
      AssignFile(Ausgabe, Puffer);
      Rewrite(Ausgabe);
      try
        Schreiber := TGedcomFamilienverweisSchreiber.Create(Ausgabe);
        try
          DataModule2.DurchlaufeGedcomFamilienverweise(Schreiber.Schreibe);
        finally
          Schreiber.Free;
        end;
      finally
        CloseFile(Ausgabe);
      end;
      Inhalt := TStringList.Create;
      try
        Inhalt.LoadFromFile(Puffer);
        Result := Inhalt.Text;
      finally
        Inhalt.Free;
      end;
    finally
      Windows.DeleteFile(Puffer);
    end;
  end;

  function ExportpaarFuerKind(ANummer: Integer): TGedcomExportPaar;
  var
    KindVerweis: string;
  begin
    KindVerweis := string(Zahl6(ANummer)) + '*';
    DataModule2.tblPaare.First;
    while not DataModule2.tblPaare.Eof and
      (Pos(KindVerweis, DataModule2.tblPaareFk.AsString) = 0) do
      DataModule2.tblPaare.Next;
    Check(not DataModule2.tblPaare.Eof, 'Exportfamilie fuer Kind vorhanden');
    Result := DataModule2.LeseGedcomExportPaar;
  end;

begin
  PersonenOffen := DataModule2.tblPersonen.Active;
  EhenOffen := DataModule2.tblEhen2.Active;
  PersonenIndex := DataModule2.tblPersonen.IndexName;
  EhenIndex := DataModule2.tblEhen2.IndexName;
  PersonenFilter := DataModule2.tblPersonen.Filter;
  EhenFilter := DataModule2.tblEhen2.Filter;
  PersonenGefiltert := DataModule2.tblPersonen.Filtered;
  EhenGefiltert := DataModule2.tblEhen2.Filtered;
  PersonenMarke := nil;
  EhenMarke := nil;
  KindAngelegt := False;
  Kind2Angelegt := False;
  Kind3Angelegt := False;
  VaterAngelegt := False;
  MutterAngelegt := False;
  EigeneVerbindungen := False;
  Fortschritt := TGedcomFortschrittProbe.Create;
  try
    DataModule2.tblPersonen.Open;
    DataModule2.tblEhen2.Open;
    if PersonenOffen and not DataModule2.tblPersonen.IsEmpty then
      PersonenMarke := DataModule2.tblPersonen.GetBookmark;
    if EhenOffen and not DataModule2.tblEhen2.IsEmpty then
      EhenMarke := DataModule2.tblEhen2.GetBookmark;
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblEhen2.Filtered := False;
    DataModule2.tblEhen2.IndexName := 'num';
    Check(not DataModule2.tblPersonen.FindKey([Kind]));
    Check(not DataModule2.tblPersonen.FindKey([Kind2]));
    Check(not DataModule2.tblPersonen.FindKey([Kind3]));
    Check(not DataModule2.tblPersonen.FindKey([Vater]));
    Check(not DataModule2.tblPersonen.FindKey([Mutter]));
    Check(not FindeVerbindung(Vater, Mutter));
    Check(not FindeVerbindung(Mutter, Vater));
    Check(not FindeVerbindung(Vater, Andere));
    EigeneVerbindungen := True;
    DataModule2.tblPersonen.Append;
    DataModule2.tblPersonenNummer.AsInteger := Vater;
    DataModule2.tblPersonen.Post;
    VaterAngelegt := True;
    DataModule2.tblPersonen.Append;
    DataModule2.tblPersonenNummer.AsInteger := Mutter;
    DataModule2.tblPersonen.Post;
    MutterAngelegt := True;
    DataModule2.tblPersonen.Append;
    DataModule2.tblPersonenNummer.AsInteger := Kind;
    DataModule2.tblPersonenVater.AsInteger := Vater;
    DataModule2.tblPersonenMutter.AsInteger := Mutter;
    DataModule2.tblPersonen.Post;
    KindAngelegt := True;
    DataModule2.tblPersonen.Append;
    DataModule2.tblPersonenNummer.AsInteger := Kind2;
    DataModule2.tblPersonenVater.AsInteger := Vater;
    DataModule2.tblPersonenMutter.AsInteger := Mutter;
    DataModule2.tblPersonen.Post;
    Kind2Angelegt := True;

    DataModule2.tblPersonen.Filter := 'Nummer >= 930971 AND Nummer <= 930975';
    DataModule2.tblPersonen.Filtered := True;
    DataModule2.BereiteGedcomElternBeziehungenVor(Fortschritt.Melden);
    CheckEquals(4, Fortschritt.Anzahl);
    CheckEquals(Kind2, Fortschritt.LetzteNummer);
    CheckEquals(0, AnzahlVerbindungen(Vater, Mutter));
    CheckEquals(0, AnzahlVerbindungen(Mutter, Vater));
    AdoptionsVerweise := '';
    DataModule2.ErstelleGedcomPaare(AdoptionsVerweise, nil);
    CheckEquals(0, AnzahlVerbindungen(Vater, Mutter),
      'Export erzeugt keine gespeicherte Partnerschaft');
    CheckEquals(0, AnzahlVerbindungen(Mutter, Vater));
    Check(DataModule2.tblPaare.Locate('Fv', string(Zahl6(Vater)), []));
    CheckEquals(string(Zahl6(Mutter)), DataModule2.tblPaareFm.AsString);
    CheckEquals(string(Zahl6(Kind)) + '*' + string(Zahl6(Kind2)) + '*',
      DataModule2.tblPaareFk.AsString);
    CheckEquals('', Trim(DataModule2.tblPaareVb.AsString),
      'Gemeinsame Eltern sind nicht automatisch verheiratet');
    Paar := DataModule2.LeseGedcomExportPaar;
    CheckEquals('1 FAMS @F' + string(Paar.Nummer) + '@'#13#10,
      Familienverweise(Vater), 'Vater ohne Geschlechtsangabe');
    CheckEquals('1 FAMS @F' + string(Paar.Nummer) + '@'#13#10,
      Familienverweise(Mutter), 'Mutter ohne Geschlechtsangabe');
    CheckEquals('1 FAMC @F' + string(Paar.Nummer) + '@'#13#10,
      Familienverweise(Kind), 'Kind verweist einmal auf die Familie');
    Ortsliste := '';
    Check(GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, DateiPuffer) <> 0);
    try
      AssignFile(Datei, DateiPuffer);
      Rewrite(Datei);
      try
        SchreibeGedcomPaarFamilienkopf(Datei, Paar);
        SchreibeGedcomPaarEreignisse(DataModule2, Datei, Paar, Ortsliste, False);
      finally
        CloseFile(Datei);
      end;
      Zeilen := TStringList.Create;
      try
        Zeilen.LoadFromFile(DateiPuffer);
        Check(Zeilen.IndexOf('1 CHIL @I930974@') >= 0);
        Check(Zeilen.IndexOf('1 CHIL @I930975@') >= 0);
        Check(Zeilen.IndexOf('1 MARR') < 0, 'Keine Hochzeit erfunden');
        Check(Zeilen.IndexOf('1 _STAT NOT MARRIED') < 0,
          'Kein unbekannter Beziehungsstatus erfunden');
      finally
        Zeilen.Free;
      end;
    finally
      Windows.DeleteFile(DateiPuffer);
    end;
    PaarAnzahl := DataModule2.tblPaare.RecordCount;
    Check(DataModule2.tblPersonen.FindKey([Kind]));
    DataModule2.ErstelleGedcomPaare(AdoptionsVerweise, nil);
    Check(DataModule2.tblPaare.Locate('Fv', string(Zahl6(Vater)), []));
    CheckEquals(PaarAnzahl, DataModule2.tblPaare.RecordCount);
    CheckEquals(string(Zahl6(Kind)) + '*' + string(Zahl6(Kind2)) + '*',
      DataModule2.tblPaareFk.AsString,
      'Kind wird nicht doppelt hinzugefuegt');
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.Append;
    DataModule2.tblPersonenNummer.AsInteger := Kind3;
    DataModule2.tblPersonenVater.AsInteger := Vater;
    DataModule2.tblPersonenMutter.AsInteger := Andere;
    DataModule2.tblPersonen.Post;
    Kind3Angelegt := True;
    DataModule2.tblPersonen.Filter :=
      'Nummer = 930971 OR Nummer = 930974 OR Nummer = 930975 OR Nummer = 930976';
    DataModule2.tblPersonen.Filtered := True;
    DataModule2.ErstelleGedcomPaare(AdoptionsVerweise, nil);
    Paar := ExportpaarFuerKind(Kind);
    AnderesPaar := ExportpaarFuerKind(Kind3);
    Check(Paar.Nummer <> AnderesPaar.Nummer,
      'Verschiedene ausgefilterte Elternteile ergeben getrennte Familien');
    CheckEquals('000000', string(Paar.Mutter),
      'Nicht exportierter Elternteil wird nicht referenziert');
    CheckEquals(string(Zahl6(Kind)) + '*' + string(Zahl6(Kind2)) + '*',
      string(Paar.Kinder));
    CheckEquals(string(Zahl6(Kind3)) + '*', string(AnderesPaar.Kinder));
    CheckEquals('1 FAMC @F' + string(Paar.Nummer) + '@'#13#10,
      Familienverweise(Kind), 'Kind verweist auf gefilterte Familie');
    CheckEquals('1 FAMC @F' + string(AnderesPaar.Nummer) + '@'#13#10,
      Familienverweise(Kind3), 'Anderes Kind verweist auf eigene Familie');
    Check(DataModule2.tblPersonen.FindKey([Kind]));
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenMutter.AsInteger := Vater;
    DataModule2.tblPersonen.Post;
    DataModule2.ErstelleGedcomPaare(AdoptionsVerweise, nil);
    Paar := ExportpaarFuerKind(Kind2);
    CheckEquals(string(Zahl6(Kind2)) + '*', string(Paar.Kinder),
      'Eine Person bildet kein Elternpaar mit sich selbst');
    DataModule2.tblPersonen.Filtered := False;
    Check(DataModule2.tblPersonen.FindKey([Kind]));
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenMutter.AsInteger := Mutter;
    DataModule2.tblPersonen.Post;
    Check(DataModule2.tblPersonen.FindKey([Kind3]));
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenVater.AsInteger := Andere;
    DataModule2.tblPersonenMutter.AsInteger := Mutter;
    DataModule2.tblPersonen.Post;
    DataModule2.tblPersonen.Filter :=
      'Nummer = 930972 OR Nummer = 930974 OR Nummer = 930975 OR Nummer = 930976';
    DataModule2.tblPersonen.Filtered := True;
    DataModule2.ErstelleGedcomPaare(AdoptionsVerweise, nil);
    Paar := ExportpaarFuerKind(Kind);
    AnderesPaar := ExportpaarFuerKind(Kind3);
    Check(Paar.Nummer <> AnderesPaar.Nummer,
      'Verschiedene ausgefilterte Vaeter ergeben getrennte Familien');
    CheckEquals('000000', string(Paar.Vater));
    CheckEquals(string(Zahl6(Kind)) + '*' + string(Zahl6(Kind2)) + '*',
      string(Paar.Kinder));
    CheckEquals('1 FAMC @F' + string(AnderesPaar.Nummer) + '@'#13#10,
      Familienverweise(Kind3));
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.Filter := 'Nummer = 930976';
    DataModule2.tblPersonen.Filtered := True;
    DataModule2.ErstelleGedcomPaare(AdoptionsVerweise, nil);
    CheckEquals('', Familienverweise(Kind3),
      'Zwei ausgefilterte Eltern erzeugen keine abgeleitete Familie');
  finally
    Fortschritt.Free;
    if DataModule2.tblEhen2.State in [dsEdit, dsInsert] then
      DataModule2.tblEhen2.Cancel;
    if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen.Cancel;
    if EigeneVerbindungen then
    begin
      EntferneVerbindung(Vater, Mutter);
      EntferneVerbindung(Mutter, Vater);
      EntferneVerbindung(Vater, Andere);
    end;
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.IndexName := '';
    if KindAngelegt and DataModule2.tblPersonen.FindKey([Kind]) then
      DataModule2.tblPersonen.Delete;
    if Kind2Angelegt and DataModule2.tblPersonen.FindKey([Kind2]) then
      DataModule2.tblPersonen.Delete;
    if Kind3Angelegt and DataModule2.tblPersonen.FindKey([Kind3]) then
      DataModule2.tblPersonen.Delete;
    if VaterAngelegt and DataModule2.tblPersonen.FindKey([Vater]) then
      DataModule2.tblPersonen.Delete;
    if MutterAngelegt and DataModule2.tblPersonen.FindKey([Mutter]) then
      DataModule2.tblPersonen.Delete;
    DataModule2.tblPersonen.IndexName := PersonenIndex;
    DataModule2.tblPersonen.Filter := PersonenFilter;
    DataModule2.tblPersonen.Filtered := PersonenGefiltert;
    DataModule2.tblEhen2.IndexName := EhenIndex;
    DataModule2.tblEhen2.Filter := EhenFilter;
    DataModule2.tblEhen2.Filtered := EhenGefiltert;
    if PersonenMarke <> nil then
    begin
      if DataModule2.tblPersonen.BookmarkValid(PersonenMarke) then
        DataModule2.tblPersonen.GotoBookmark(PersonenMarke);
      DataModule2.tblPersonen.FreeBookmark(PersonenMarke);
    end;
    if EhenMarke <> nil then
    begin
      if DataModule2.tblEhen2.BookmarkValid(EhenMarke) then
        DataModule2.tblEhen2.GotoBookmark(EhenMarke);
      DataModule2.tblEhen2.FreeBookmark(EhenMarke);
    end;
    if not EhenOffen then DataModule2.tblEhen2.Close;
    if not PersonenOffen then DataModule2.tblPersonen.Close;
  end;
end;

procedure TGoldenTests.TestGedcomVorfahrenFamilien;
const
  Vater = 930991;
  Kind = 930992;
var
  PersonenOffen, KinderOffen, EhenOffen, VorfahrenOffen: Boolean;
  PersonenGefiltert, EhenGefiltert, VorfahrenGefiltert: Boolean;
  PersonenIndex, KinderIndex, KinderIndexfelder, EhenIndex, VorfahrenIndex: string;
  PersonenFilter, EhenFilter, VorfahrenFilter: string;
  AltePaare, AlteKinder: TStringList;
  AlteAuswahl: AnsiString;
  VaterAngelegt, KindAngelegt, Vorfahre1Angelegt, Vorfahre2Angelegt: Boolean;
  PersonenMarke, KinderMarke, EhenMarke, VorfahrenMarke: TBookmark;
  ExportPerson: TGedcomExportPerson;
  ExportEreignis: TGedcomPersonEreignis;
  Kommentar: TStringList;
  KommentarText: string;
begin
  PersonenOffen := DataModule2.tblPersonen.Active;
  KinderOffen := DataModule2.tblPersonen4.Active;
  EhenOffen := DataModule2.tblEhen.Active;
  VorfahrenOffen := DataModule2.tblVorfahren.Active;
  PersonenIndex := DataModule2.tblPersonen.IndexName;
  KinderIndex := DataModule2.tblPersonen4.IndexName;
  KinderIndexfelder := DataModule2.tblPersonen4.IndexFieldNames;
  EhenIndex := DataModule2.tblEhen.IndexName;
  VorfahrenIndex := DataModule2.tblVorfahren.IndexName;
  PersonenFilter := DataModule2.tblPersonen.Filter;
  EhenFilter := DataModule2.tblEhen.Filter;
  VorfahrenFilter := DataModule2.tblVorfahren.Filter;
  PersonenGefiltert := DataModule2.tblPersonen.Filtered;
  EhenGefiltert := DataModule2.tblEhen.Filtered;
  VorfahrenGefiltert := DataModule2.tblVorfahren.Filtered;
  AltePaare := gStrSortierListe3;
  AlteKinder := gStrSortierListe32;
  AlteAuswahl := gStrTextWert37;
  VaterAngelegt := False;
  KindAngelegt := False;
  Vorfahre1Angelegt := False;
  Vorfahre2Angelegt := False;
  PersonenMarke := nil;
  KinderMarke := nil;
  EhenMarke := nil;
  VorfahrenMarke := nil;
  gStrSortierListe3 := nil;
  gStrSortierListe32 := nil;
  try
    DataModule2.tblPersonen.Open;
    if PersonenOffen and not DataModule2.tblPersonen.IsEmpty then
      PersonenMarke := DataModule2.tblPersonen.GetBookmark;
    if KinderOffen and not DataModule2.tblPersonen4.IsEmpty then
      KinderMarke := DataModule2.tblPersonen4.GetBookmark;
    if EhenOffen and not DataModule2.tblEhen.IsEmpty then
      EhenMarke := DataModule2.tblEhen.GetBookmark;
    if VorfahrenOffen and not DataModule2.tblVorfahren.IsEmpty then
      VorfahrenMarke := DataModule2.tblVorfahren.GetBookmark;
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.IndexName := '';
    Check(not DataModule2.tblPersonen.FindKey([Vater]));
    Check(not DataModule2.tblPersonen.FindKey([Kind]));
    DataModule2.tblPersonen.Append;
    DataModule2.tblPersonenNummer.AsInteger := Vater;
    DataModule2.tblPersonenGeschlecht.AsString := 'M';
    DataModule2.tblPersonenName.AsString := 'Muster';
    DataModule2.tblPersonenVornamen.AsString := 'Max';
    DataModule2.tblPersonenGebjahr.AsString := '1900';
    DataModule2.tblPersonenTaufjahr.AsString := '1901';
    DataModule2.tblPersonenStjahr.AsString := '1980';
    DataModule2.tblPersonenBegjahr.AsString := '1981';
    DataModule2.tblPersonenGebort.AsString := 'Geburtsort';
    DataModule2.tblPersonenLebensort.AsString := 'Wohnort';
    DataModule2.tblPersonenAdr1.AsString := 'Weg 1';
    DataModule2.tblPersonenEma.AsString := 'test@example.invalid';
    DataModule2.tblPersonenKommentar.AsString := 'Erste'#13#10'Zweite';
    DataModule2.tblPersonen.Post;
    VaterAngelegt := True;
    ExportPerson := DataModule2.LeseGedcomExportPerson;
    CheckEquals(Vater, ExportPerson.Nummer);
    CheckEquals('Muster', string(ExportPerson.Name));
    CheckEquals('Max', string(ExportPerson.Vornamen));
    CheckEquals('M', string(ExportPerson.Geschlecht));
    CheckEquals('Wohnort', string(ExportPerson.Lebensort));
    CheckEquals('Weg 1', string(ExportPerson.Adresse1));
    CheckEquals('test@example.invalid', string(ExportPerson.Email));
    ExportEreignis := DataModule2.LeseGedcomPersonEreignis(gpeGeburt);
    CheckEquals('1900', string(ExportEreignis.Jahr));
    CheckEquals('Geburtsort', string(ExportEreignis.Ort));
    ExportEreignis := DataModule2.LeseGedcomPersonEreignis(gpeTaufe);
    CheckEquals('1901', string(ExportEreignis.Jahr));
    ExportEreignis := DataModule2.LeseGedcomPersonEreignis(gpeTod);
    CheckEquals('1980', string(ExportEreignis.Jahr));
    ExportEreignis := DataModule2.LeseGedcomPersonEreignis(gpeBestattung);
    CheckEquals('1981', string(ExportEreignis.Jahr));
    Check(DataModule2.HatGedcomPersonKommentar);
    Kommentar := TStringList.Create;
    try
      DataModule2.LeseGedcomPersonKommentar(Kommentar);
      Check(Kommentar.Count >= 2);
      CheckEquals('Erste', Kommentar[Kommentar.Count - 2]);
      CheckEquals('Zweite', Kommentar[Kommentar.Count - 1]);
      KommentarText := Kommentar.Text;
      DataModule2.LeseGedcomPersonKommentar(Kommentar);
      CheckEquals(KommentarText, Kommentar.Text);
    finally
      Kommentar.Free;
    end;
    DataModule2.tblPersonen.Append;
    DataModule2.tblPersonenNummer.AsInteger := Kind;
    DataModule2.tblPersonenGeschlecht.AsString := 'M';
    DataModule2.tblPersonenVater.AsInteger := Vater;
    DataModule2.tblPersonenMutter.AsInteger := 0;
    DataModule2.tblPersonen.Post;
    KindAngelegt := True;
    DataModule2.tblPersonen4.Open;
    DataModule2.tblPersonen4.Refresh;
    DataModule2.tblEhen.Open;
    DataModule2.tblEhen.Filtered := False;
    DataModule2.tblEhen.Filter := 'Nummer < 0';
    DataModule2.tblEhen.Filtered := True;
    DataModule2.tblVorfahren.Open;
    DataModule2.tblVorfahren.Filtered := False;
    DataModule2.tblVorfahren.IndexName := 'dsn';
    Check(not DataModule2.tblVorfahren.FindKey([Vater]));
    Check(not DataModule2.tblVorfahren.FindKey([Kind]));
    DataModule2.tblVorfahren.IndexName := '';
    Check(not DataModule2.tblVorfahren.FindKey([Vater]));
    Check(not DataModule2.tblVorfahren.FindKey([Kind]));
    DataModule2.tblVorfahren.Append;
    DataModule2.tblVorfahrenPp.AsInteger := Vater;
    DataModule2.tblVorfahrenNummer.AsInteger := Vater;
    DataModule2.tblVorfahrenLfdn.AsInteger := 930991;
    DataModule2.tblVorfahren.Post;
    Vorfahre1Angelegt := True;
    CheckEquals(930991, DataModule2.LeseGedcomVorfahrenLaufnummer);
    DataModule2.tblVorfahren.Append;
    DataModule2.tblVorfahrenPp.AsInteger := Kind;
    DataModule2.tblVorfahrenNummer.AsInteger := Kind;
    DataModule2.tblVorfahrenLfdn.AsInteger := 930992;
    DataModule2.tblVorfahren.Post;
    Vorfahre2Angelegt := True;
    DataModule2.tblVorfahren.Filter := 'Nummer >= 930991 and Nummer <= 930992';
    DataModule2.tblVorfahren.Filtered := True;
    DataModule2.tblVorfahren.IndexName := 'lfn';
    CheckEquals('930991*930992*', string(DataModule2.LeseGedcomVorfahrenAuswahl));
    Check(DataModule2.tblVorfahren.Eof);
    CheckEquals('lfn', DataModule2.tblVorfahren.IndexName);
    DataModule2.tblVorfahren.Filtered := False;
    DataModule2.tblVorfahren.Filter := 'Nummer < 0';
    DataModule2.tblVorfahren.Filtered := True;
    CheckEquals('', string(DataModule2.LeseGedcomVorfahrenAuswahl));
    DataModule2.tblVorfahren.Filtered := False;
    DataModule2.tblVorfahren.Filter := 'Nummer >= 930991 and Nummer <= 930992';
    DataModule2.tblVorfahren.Filtered := True;
    DataModule2.tblPersonen.FindKey([Vater]);
    gStrTextWert37 := '930991*930992*';
    gStrSortierListe3 := TStringList.Create;
    gStrSortierListe32 := TStringList.Create;
    DataModule2.ErstelleGedcomVorfahrenFamilien(gStrTextWert37,
      gStrSortierListe3, gStrSortierListe32, GedcomPersonGewaehlt, GedcomPaarNeu);
    CheckEquals(1, gStrSortierListe3.Count);
    CheckEquals('930991000000*930992000001', gStrSortierListe3[0]);
    CheckEquals(1, gStrSortierListe32.Count);
    CheckEquals('*930992000001', gStrSortierListe32[0]);
    CheckEquals(Vater, DataModule2.tblPersonenNummer.AsInteger);
    CheckEquals('dsn', DataModule2.tblVorfahren.IndexName);

    gStrSortierListe3.Free;
    gStrSortierListe3 := nil;
    gStrSortierListe32.Free;
    gStrSortierListe32 := nil;
    DataModule2.tblPersonen.FindKey([Vater]);
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenGeschlecht.AsString := 'W';
    DataModule2.tblPersonen.Post;
    DataModule2.tblPersonen.FindKey([Kind]);
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenVater.AsInteger := 0;
    DataModule2.tblPersonenMutter.AsInteger := Vater;
    DataModule2.tblPersonen.Post;
    DataModule2.tblPersonen.FindKey([Vater]);
    DataModule2.tblPersonen4.Refresh;
    gStrSortierListe3 := TStringList.Create;
    gStrSortierListe32 := TStringList.Create;
    DataModule2.ErstelleGedcomVorfahrenFamilien(gStrTextWert37,
      gStrSortierListe3, gStrSortierListe32, GedcomPersonGewaehlt, GedcomPaarNeu);
    CheckEquals(1, gStrSortierListe3.Count);
    CheckEquals('000000930991*930992000001', gStrSortierListe3[0]);
    CheckEquals(1, gStrSortierListe32.Count);
    CheckEquals('*930992000001', gStrSortierListe32[0]);
    CheckEquals(Vater, DataModule2.tblPersonenNummer.AsInteger);
    CheckEquals('dsn', DataModule2.tblVorfahren.IndexName);

    gStrSortierListe3.Free;
    gStrSortierListe3 := nil;
    gStrSortierListe32.Free;
    gStrSortierListe32 := nil;
    gStrTextWert37 := '930991*930992*';
    gStrSortierListe3 := TStringList.Create;
    gStrSortierListe32 := TStringList.Create;
    DataModule2.ErstelleGedcomVorfahrenFamilien(gStrTextWert37,
      gStrSortierListe3, gStrSortierListe32, KeineGedcomPersonGewaehlt, GedcomPaarNeu);
    CheckEquals(0, gStrSortierListe3.Count, 'Personauswahl: Paare');
    CheckEquals(0, gStrSortierListe32.Count, 'Personauswahl: Kinder');
    gStrTextWert37 := '930991*';
    DataModule2.ErstelleGedcomVorfahrenFamilien(gStrTextWert37,
      gStrSortierListe3, gStrSortierListe32, GedcomPersonGewaehlt, GedcomPaarNeu);
    CheckEquals(0, gStrSortierListe3.Count, 'Einzelauswahl: Paare');
    CheckEquals(0, gStrSortierListe32.Count, 'Einzelauswahl: Kinder');
  finally
    if DataModule2.tblVorfahren.State in [dsEdit, dsInsert] then
      DataModule2.tblVorfahren.Cancel;
    if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen.Cancel;
    gStrSortierListe3.Free;
    gStrSortierListe32.Free;
    gStrSortierListe3 := AltePaare;
    gStrSortierListe32 := AlteKinder;
    gStrTextWert37 := AlteAuswahl;
    DataModule2.tblVorfahren.Filtered := False;
    DataModule2.tblVorfahren.IndexName := 'dsn';
    if Vorfahre1Angelegt and DataModule2.tblVorfahren.FindKey([Vater]) then
      DataModule2.tblVorfahren.Delete;
    if Vorfahre2Angelegt and DataModule2.tblVorfahren.FindKey([Kind]) then
      DataModule2.tblVorfahren.Delete;
    DataModule2.tblVorfahren.IndexName := VorfahrenIndex;
    DataModule2.tblVorfahren.Filter := VorfahrenFilter;
    DataModule2.tblVorfahren.Filtered := VorfahrenGefiltert;
    DataModule2.tblEhen.Filtered := False;
    DataModule2.tblEhen.IndexName := EhenIndex;
    DataModule2.tblEhen.Filter := EhenFilter;
    DataModule2.tblEhen.Filtered := EhenGefiltert;
    DataModule2.tblPersonen4.IndexFieldNames := KinderIndexfelder;
    if KinderIndexfelder = '' then
      DataModule2.tblPersonen4.IndexName := KinderIndex;
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.IndexName := '';
    if KindAngelegt and DataModule2.tblPersonen.FindKey([Kind]) then
      DataModule2.tblPersonen.Delete;
    if VaterAngelegt and DataModule2.tblPersonen.FindKey([Vater]) then
      DataModule2.tblPersonen.Delete;
    DataModule2.tblPersonen.IndexName := PersonenIndex;
    DataModule2.tblPersonen.Filter := PersonenFilter;
    DataModule2.tblPersonen.Filtered := PersonenGefiltert;
    if PersonenMarke <> nil then
    begin
      if DataModule2.tblPersonen.BookmarkValid(PersonenMarke) then
        DataModule2.tblPersonen.GotoBookmark(PersonenMarke);
      DataModule2.tblPersonen.FreeBookmark(PersonenMarke);
    end;
    if KinderMarke <> nil then
    begin
      if DataModule2.tblPersonen4.BookmarkValid(KinderMarke) then
        DataModule2.tblPersonen4.GotoBookmark(KinderMarke);
      DataModule2.tblPersonen4.FreeBookmark(KinderMarke);
    end;
    if EhenMarke <> nil then
    begin
      if DataModule2.tblEhen.BookmarkValid(EhenMarke) then
        DataModule2.tblEhen.GotoBookmark(EhenMarke);
      DataModule2.tblEhen.FreeBookmark(EhenMarke);
    end;
    if VorfahrenMarke <> nil then
    begin
      if DataModule2.tblVorfahren.BookmarkValid(VorfahrenMarke) then
        DataModule2.tblVorfahren.GotoBookmark(VorfahrenMarke);
      DataModule2.tblVorfahren.FreeBookmark(VorfahrenMarke);
    end;
    if not VorfahrenOffen then DataModule2.tblVorfahren.Close;
    if not EhenOffen then DataModule2.tblEhen.Close;
    if not KinderOffen then DataModule2.tblPersonen4.Close;
    if not PersonenOffen then DataModule2.tblPersonen.Close;
  end;
end;

procedure TGoldenTests.TestOFBPersonenlinie;
const
  TestNummer = 930996;
var
  PersonenOffen, ArbeitOffen, Gefiltert, Angelegt: Boolean;
  PersonenIndex, ArbeitIndex, AlterFilter: string;
  PersonenMarke, ArbeitMarke: TBookmark;
  AlteNamen, AlteOrte: TStringList;
  Alt3, Alt36, Alt39, Ergebnis: AnsiString;
  Alt245, Alt249, Alt2410, Alt2413, Alt2414, Alt2415: Integer;
begin
  PersonenOffen := DataModule2.tblPersonen.Active;
  ArbeitOffen := DataModule2.tblOFBArbeit.Active;
  PersonenIndex := DataModule2.tblPersonen.IndexName;
  ArbeitIndex := DataModule2.tblOFBArbeit.IndexName;
  AlterFilter := DataModule2.tblPersonen.Filter;
  Gefiltert := DataModule2.tblPersonen.Filtered;
  AlteNamen := gStrWert162;
  AlteOrte := gStrWert163;
  Alt3 := gStrWert3;
  Alt36 := gStrTextWert36;
  Alt39 := gStrTextWert39;
  Alt245 := gIntWert245;
  Alt249 := gIntWert249;
  Alt2410 := gIntWert2410;
  Alt2413 := gIntWert2413;
  Alt2414 := gIntWert2414;
  Alt2415 := gIntWert2415;
  PersonenMarke := nil;
  ArbeitMarke := nil;
  Angelegt := False;
  gStrWert162 := TStringList.Create;
  gStrWert163 := TStringList.Create;
  try
    DataModule2.tblPersonen.Open;
    DataModule2.tblOFBArbeit.Open;
    if PersonenOffen and not DataModule2.tblPersonen.IsEmpty then
      PersonenMarke := DataModule2.tblPersonen.GetBookmark;
    if ArbeitOffen and not DataModule2.tblOFBArbeit.IsEmpty then
      ArbeitMarke := DataModule2.tblOFBArbeit.GetBookmark;
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.IndexName := '';
    Check(not DataModule2.tblPersonen.FindKey([TestNummer]));
    DataModule2.tblPersonen.Append;
    DataModule2.tblPersonenNummer.AsInteger := TestNummer;
    DataModule2.tblPersonenName.AsString := 'Test';
    DataModule2.tblPersonenVornamen.AsString := 'Anna';
    DataModule2.tblPersonenGebjahr.AsString := '1900';
    DataModule2.tblPersonen.Post;
    Angelegt := True;
    DataModule2.tblOFBArbeit.IndexName := 'Pro';
    Check(not DataModule2.tblOFBArbeit.FindKey([TestNummer]));
    DataModule2.tblOFBArbeit.IndexName := 'na';
    gIntWert245 := 0;
    gIntWert249 := 0;
    gIntWert2410 := 0;
    gIntWert2413 := 0;
    gIntWert2414 := 1;
    gIntWert2415 := 1;
    gStrTextWert36 := 'vorhanden';
    gStrTextWert39 := '';
    ErzeugeOFBPersonenlinie('930996*', 12, Ergebnis);
    CheckEquals('Test Anna * 1900', string(Ergebnis));
    CheckEquals(1, gStrWert162.Count);
    CheckEquals('Test Anna * 1900     1', gStrWert162[0]);
    CheckEquals(1, gStrWert163.Count);
    CheckEquals('    12', gStrWert163[0]);
    CheckEquals('na', string(gStrWert3));
    CheckEquals('na', DataModule2.tblOFBArbeit.IndexName);
  finally
    gStrWert162.Free;
    gStrWert163.Free;
    gStrWert162 := AlteNamen;
    gStrWert163 := AlteOrte;
    gStrWert3 := Alt3;
    gStrTextWert36 := Alt36;
    gStrTextWert39 := Alt39;
    gIntWert245 := Alt245;
    gIntWert249 := Alt249;
    gIntWert2410 := Alt2410;
    gIntWert2413 := Alt2413;
    gIntWert2414 := Alt2414;
    gIntWert2415 := Alt2415;
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.IndexName := '';
    if Angelegt and DataModule2.tblPersonen.FindKey([TestNummer]) then
      DataModule2.tblPersonen.Delete;
    DataModule2.tblPersonen.IndexName := PersonenIndex;
    DataModule2.tblPersonen.Filter := AlterFilter;
    DataModule2.tblPersonen.Filtered := Gefiltert;
    DataModule2.tblOFBArbeit.IndexName := ArbeitIndex;
    if PersonenMarke <> nil then
    begin
      if DataModule2.tblPersonen.BookmarkValid(PersonenMarke) then
        DataModule2.tblPersonen.GotoBookmark(PersonenMarke);
      DataModule2.tblPersonen.FreeBookmark(PersonenMarke);
    end;
    if ArbeitMarke <> nil then
    begin
      if DataModule2.tblOFBArbeit.BookmarkValid(ArbeitMarke) then
        DataModule2.tblOFBArbeit.GotoBookmark(ArbeitMarke);
      DataModule2.tblOFBArbeit.FreeBookmark(ArbeitMarke);
    end;
    if not PersonenOffen then DataModule2.tblPersonen.Close;
    if not ArbeitOffen then DataModule2.tblOFBArbeit.Close;
  end;
end;

procedure TGoldenTests.TestAltImportPositionierung;
var
  PersonenOffen, QuellenOffen, Gefiltert: Boolean;
  PersonenIndex, QuellenIndex, AlterFilter: string;
  PersonenMarke, QuellenMarke: TBookmark;
  Erwartet, Nummer: Integer;
  Lebensperson: TOFBLebensPerson;
begin
  PersonenOffen := DataModule2.tblPersonen.Active;
  QuellenOffen := DataModule2.tblGedcomQuellen.Active;
  PersonenIndex := DataModule2.tblPersonen.IndexName;
  QuellenIndex := DataModule2.tblGedcomQuellen.IndexName;
  AlterFilter := DataModule2.tblPersonen.Filter;
  Gefiltert := DataModule2.tblPersonen.Filtered;
  PersonenMarke := nil;
  QuellenMarke := nil;
  try
    DataModule2.tblPersonen.Open;
    DataModule2.tblGedcomQuellen.Open;
    if PersonenOffen and not DataModule2.tblPersonen.IsEmpty then
      PersonenMarke := DataModule2.tblPersonen.GetBookmark;
    if QuellenOffen and not DataModule2.tblGedcomQuellen.IsEmpty then
      QuellenMarke := DataModule2.tblGedcomQuellen.GetBookmark;
    DataModule2.OeffneAltImportQuellen;
    CheckEquals('qu', DataModule2.tblGedcomQuellen.IndexName);
    Check(DataModule2.tblGedcomQuellen.Bof);
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.RecordCount > 0);
    DataModule2.tblPersonen.Last;
    Erwartet := DataModule2.tblPersonenNummer.AsInteger;
    DataModule2.tblPersonen.First;
    Nummer := DataModule2.tblPersonenNummer.AsInteger;
    DataModule2.BereiteOFBLebensPersonenVor;
    DataModule2.LeseOFBLebensPerson(Nummer, Lebensperson);
    CheckEquals(Nummer, Lebensperson.Nummer);
    CheckEquals(DataModule2.tblPersonenName.AsString, string(Lebensperson.Name));
    CheckEquals(DataModule2.tblPersonenGebjahr.AsString, string(Lebensperson.Gebjahr));
    Nummer := -1;
    DataModule2.ErmittleAltImportOffset(Nummer);
    CheckEquals(Erwartet, Nummer);
    Nummer := -1;
    DataModule2.PositioniereNachAltImport(Nummer);
    CheckEquals(Erwartet, Nummer);
    Check(DataModule2.tblPersonen.Bof);
    DataModule2.tblPersonen.IndexName := 'namgeb';
    DataModule2.tblPersonen.Filter := 'Nummer < 0';
    DataModule2.tblPersonen.Filtered := True;
    CheckEquals(0, DataModule2.tblPersonen.RecordCount);
    Nummer := 123;
    DataModule2.ErmittleAltImportOffset(Nummer);
    CheckEquals(123, Nummer);
    CheckEquals('namgeb', DataModule2.tblPersonen.IndexName);
  finally
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.IndexName := PersonenIndex;
    DataModule2.tblPersonen.Filter := AlterFilter;
    DataModule2.tblPersonen.Filtered := Gefiltert;
    DataModule2.tblGedcomQuellen.IndexName := QuellenIndex;
    if PersonenMarke <> nil then
    begin
      if DataModule2.tblPersonen.BookmarkValid(PersonenMarke) then
        DataModule2.tblPersonen.GotoBookmark(PersonenMarke);
      DataModule2.tblPersonen.FreeBookmark(PersonenMarke);
    end;
    if QuellenMarke <> nil then
    begin
      if DataModule2.tblGedcomQuellen.BookmarkValid(QuellenMarke) then
        DataModule2.tblGedcomQuellen.GotoBookmark(QuellenMarke);
      DataModule2.tblGedcomQuellen.FreeBookmark(QuellenMarke);
    end;
    if not PersonenOffen then DataModule2.tblPersonen.Close;
    if not QuellenOffen then DataModule2.tblGedcomQuellen.Close;
  end;
end;

procedure TGoldenTests.TestAdressenExportPerson;
const
  TestNummer = 930998;
  TestOrt = 'ZPExport930998';
var
  Person: TAdressenExportPerson;
  ExportOrt: TGedcomExportOrt;
  PersonOffen, OrtOffen, PersonGefiltert, PersonAngelegt, OrtAngelegt: Boolean;
  PersonIndex, OrtIndex, PersonFilter: string;
  PersonMarke, OrtMarke: TBookmark;
  PfadPuffer, DateiPuffer: array[0..MAX_PATH] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
  Schreiber: TAdressenExportSchreiber;
  Fortschritt: TSpitzLaufProbe;
  procedure PruefeAusgabe(const ALebt: string; AErwarteteAnzahl: Integer);
  begin
    DataModule2.tblPersonen7.First;
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Lebt.AsString := ALebt;
    DataModule2.tblPersonen7.Post;
    DataModule2.PositioniereAdressenExport;
    Fortschritt.Fortschritte := '';
    AssignFile(Datei, DateiPuffer);
    Rewrite(Datei);
    try
      Schreiber := TAdressenExportSchreiber.Create(Datei);
      try
        DataModule2.DurchlaufeAdressenExport(Schreiber.Schreibe,
          Fortschritt.Fortschritt);
        CheckEquals(AErwarteteAnzahl, Schreiber.Anzahl);
      finally
        Schreiber.Free;
      end;
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(DateiPuffer);
    CheckEquals(AErwarteteAnzahl + 1, Zeilen.Count);
    CheckEquals('Brf_Anr'#9'Adr_Anr'#9'Vorname'#9'Nachname'#9 +
      'Anschrift1'#9'Anschrift2'#9'PLZ'#9'Ort'#9'Adrzus', Zeilen[0]);
    if AErwarteteAnzahl = 1 then
      CheckEquals('Herr'#9'Herrn'#9'Max'#9'Test'#9'Weg 1'#9#9#9#9, Zeilen[1]);
    CheckEquals('1,', Fortschritt.Fortschritte);
  end;
  procedure PruefeEreignisort;
  const
    Unbekannt = 'ZZNichtVorhanden930998';
  var
    DateiPuffer: array[0..MAX_PATH - 1] of Char;
    Datei: TextFile;
    Ausgabe: TStringList;
    Ortsliste, Nummer, FehlenderOrt: AnsiString;
    OrtDaten: TGedcomEreignisOrt;
  begin
    Check(DataModule2.tblOrte.FindKey([TestOrt]));
    Nummer := IntToStr(DataModule2.tblOrte.RecNo);
    Check(not DataModule2.SucheGedcomEreignisOrt(Unbekannt));
    OrtDaten := DataModule2.LeseGedcomEreignisOrt;
    FehlenderOrt := Unbekannt + ',' + OrtDaten.Kreis + ',' +
      OrtDaten.Bundesland + ',' + OrtDaten.Land;
    Ortsliste := '';
    Check(GetTempFileName(PChar(GetEnvironmentVariable('TEMP')),
      'ahn', 0, DateiPuffer) <> 0);
    try
      AssignFile(Datei, DateiPuffer);
      Rewrite(Datei);
      try
        SchreibeGedcomEreignisOrtMitVerweis(DataModule2, Datei, TestOrt,
          Ortsliste, False);
        SchreibeGedcomEreignisOrtMitVerweis(DataModule2, Datei, TestOrt,
          Ortsliste, False);
        SchreibeGedcomEreignisOrtMitVerweis(DataModule2, Datei, Unbekannt,
          Ortsliste, False);
        SchreibeGedcomGefundenenEreignisOrt(DataModule2, Datei, TestOrt,
          Ortsliste, False);
        SchreibeGedcomGefundenenEreignisOrt(DataModule2, Datei, Unbekannt,
          Ortsliste, False);
        SchreibeGedcomGefundenenEreignisOrt(DataModule2, Datei, ' ',
          Ortsliste, False);
        SchreibeGedcomEreignisOrtMitVerweis(DataModule2, Datei, '',
          Ortsliste, False);
      finally
        CloseFile(Datei);
      end;
      Ausgabe := TStringList.Create;
      try
        Ausgabe.LoadFromFile(DateiPuffer);
        CheckEquals('2 PLAC ' + TestOrt + ',,,DE'#13#10 +
          '3 _LOC @P' + string(Nummer) + '@'#13#10 +
          '2 PLAC ' + TestOrt + ',,,DE'#13#10 +
          '3 _LOC @P' + string(Nummer) + '@'#13#10 +
          '2 PLAC ' + string(FehlenderOrt) + #13#10 +
          '2 PLAC ' + TestOrt + ',,,DE'#13#10 +
          '3 _LOC @P' + string(Nummer) + '@'#13#10, Ausgabe.Text);
        CheckEquals(string(Zahl6(StrToInt(Nummer)) + '*'), string(Ortsliste));
      finally
        Ausgabe.Free;
      end;
    finally
      Windows.DeleteFile(DateiPuffer);
    end;
  end;
begin
  PersonOffen := DataModule2.tblPersonen7.Active;
  OrtOffen := DataModule2.tblOrte.Active;
  PersonIndex := DataModule2.tblPersonen7.IndexName;
  OrtIndex := DataModule2.tblOrte.IndexName;
  PersonGefiltert := DataModule2.tblPersonen7.Filtered;
  PersonFilter := DataModule2.tblPersonen7.Filter;
  PersonMarke := nil;
  OrtMarke := nil;
  PersonAngelegt := False;
  OrtAngelegt := False;
  try
    DataModule2.tblPersonen7.Open;
    DataModule2.tblOrte.Open;
    if PersonOffen and not DataModule2.tblPersonen7.IsEmpty then
      PersonMarke := DataModule2.tblPersonen7.GetBookmark;
    if OrtOffen and not DataModule2.tblOrte.IsEmpty then
      OrtMarke := DataModule2.tblOrte.GetBookmark;
    DataModule2.tblPersonen7.Filtered := False;
    DataModule2.tblPersonen7.IndexName := '';
    DataModule2.tblOrte.IndexName := 'ort_';
    Check(not DataModule2.tblPersonen7.FindKey([TestNummer]));
    Check(not DataModule2.tblOrte.FindKey([TestOrt]));
    DataModule2.tblOrte.Append;
    DataModule2.tblOrteOrt.AsString := TestOrt;
    DataModule2.tblOrteAbk.AsString := 'EX';
    DataModule2.tblOrteLand.AsString := 'DE';
    DataModule2.tblOrte.Post;
    OrtAngelegt := True;
    ExportOrt := DataModule2.LeseGedcomExportOrt;
    CheckEquals(TestOrt, string(ExportOrt.Name));
    CheckEquals('EX', string(ExportOrt.Abkuerzung));
    CheckEquals('DE', string(ExportOrt.Land));
    PruefeEreignisort;
    DataModule2.tblPersonen7.Append;
    DataModule2.tblPersonen7Nummer.AsInteger := TestNummer;
    DataModule2.tblPersonen7Name.AsString := 'Test';
    DataModule2.tblPersonen7Vornamen.AsString := 'Max';
    DataModule2.tblPersonen7Lebt.AsString := 'j';
    DataModule2.tblPersonen7Geschlecht.AsString := 'M';
    DataModule2.tblPersonen7Ort.AsString := TestOrt;
    DataModule2.tblPersonen7.Post;
    PersonAngelegt := True;
    Check(DataModule2.LeseAdressenExportPerson(Person));
    CheckEquals(TestOrt, string(Person.Ort));
    CheckEquals('Max', string(Person.Vornamen));
    CheckEquals('Test', string(Person.Name));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Ort.Clear;
    DataModule2.tblPersonen7.Post;
    Check(not DataModule2.LeseAdressenExportPerson(Person));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Adr1.AsString := 'Weg 1';
    DataModule2.tblPersonen7Lebt.AsString := 'n';
    DataModule2.tblPersonen7.Post;
    Check(not DataModule2.LeseAdressenExportPerson(Person));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Lebt.AsString := 'j';
    DataModule2.tblPersonen7.Post;
    Check(DataModule2.LeseAdressenExportPerson(Person));
    CheckEquals('Weg 1', string(Person.Adresse1));
    CheckEquals('', string(Person.Ort));
    DataModule2.OeffneAdressenExportPersonen;
    CheckEquals('namgeb', DataModule2.tblPersonen7.IndexName);
    DataModule2.SetzeAdressenExportJahresfilter(1950);
    Check(DataModule2.tblPersonen7.Filtered);
    CheckEquals('gebjahr<=1950 and taufjahr<=1950',
      DataModule2.tblPersonen7.Filter);
    DataModule2.tblPersonen7.Filtered := False;
    DataModule2.tblPersonen7.Filter := 'Nummer = ' + IntToStr(TestNummer);
    DataModule2.tblPersonen7.Filtered := True;
    Check(GetTempPath(Length(PfadPuffer), PfadPuffer) > 0);
    Check(GetTempFileName(PfadPuffer, 'adr', 0, DateiPuffer) <> 0);
    Zeilen := TStringList.Create;
    Fortschritt := TSpitzLaufProbe.Create;
    try
      PruefeAusgabe('j', 1);
      PruefeAusgabe('n', 0);
    finally
      Fortschritt.Free;
      Zeilen.Free;
      Windows.DeleteFile(DateiPuffer);
    end;
  finally
    if DataModule2.tblPersonen7.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen7.Cancel;
    if DataModule2.tblOrte.State in [dsEdit, dsInsert] then
      DataModule2.tblOrte.Cancel;
    DataModule2.tblPersonen7.Filtered := False;
    DataModule2.tblPersonen7.IndexName := '';
    if PersonAngelegt and DataModule2.tblPersonen7.FindKey([TestNummer]) then
      DataModule2.tblPersonen7.Delete;
    DataModule2.tblOrte.IndexName := 'ort_';
    if OrtAngelegt and DataModule2.tblOrte.FindKey([TestOrt]) then
      DataModule2.tblOrte.Delete;
    DataModule2.tblPersonen7.IndexName := PersonIndex;
    DataModule2.tblPersonen7.Filter := PersonFilter;
    DataModule2.tblPersonen7.Filtered := PersonGefiltert;
    DataModule2.tblOrte.IndexName := OrtIndex;
    if PersonMarke <> nil then
    begin
      if DataModule2.tblPersonen7.BookmarkValid(PersonMarke) then
        DataModule2.tblPersonen7.GotoBookmark(PersonMarke);
      DataModule2.tblPersonen7.FreeBookmark(PersonMarke);
    end;
    if OrtMarke <> nil then
    begin
      if DataModule2.tblOrte.BookmarkValid(OrtMarke) then
        DataModule2.tblOrte.GotoBookmark(OrtMarke);
      DataModule2.tblOrte.FreeBookmark(OrtMarke);
    end;
    if not PersonOffen then DataModule2.tblPersonen7.Close;
    if not OrtOffen then DataModule2.tblOrte.Close;
  end;
end;

procedure TGoldenTests.TestDetailsEheGebundenesDataset;
const
  Person = 930985;
  Partner = 930986;
var
  Personen, Ehen: TTable;
  Probe: TEheSpiegelTest;
  PersonAngelegt, PartnerAngelegt, PaarFreigegeben, Fehler: Boolean;
  GlobaleNummer, Alt110, Alt111, Alt18: Integer;
  GlobalerStatus: TDataSetState;
  AltQuelle: TDataSet;
  AltVerbindung, AltOrt1, AltOrt2, AltOrt3: string;

  function FindeEhe(AVon, ANach: Integer): Boolean;
  begin
    Result := False;
    Ehen.IndexName := 'num';
    if not Ehen.FindKey([AVon]) then Exit;
    while not Ehen.Eof and (Ehen.FieldByName('Nummer').AsInteger = AVon) do
    begin
      if Ehen.FieldByName('Epnum').AsInteger = ANach then
      begin
        Result := True;
        Exit;
      end;
      Ehen.Next;
    end;
  end;

begin
  Personen := TTable.Create(nil);
  Ehen := TTable.Create(nil);
  Probe := TEheSpiegelTest.Create;
  PersonAngelegt := False;
  PartnerAngelegt := False;
  PaarFreigegeben := False;
  GlobaleNummer := DataModule2.tblPersonenNummer.AsInteger;
  GlobalerStatus := DataModule2.tblPersonen.State;
  AltQuelle := Form1.DetailsFrame.dscDetailsPerson.DataSet;
  Alt110 := gIntWert110;
  Alt111 := gIntWert111;
  Alt18 := gIntWert18;
  AltVerbindung := Form1.DetailsFrame.cmbWert5.Text;
  AltOrt1 := Form1.DetailsFrame.cmbWert1.Text;
  AltOrt2 := Form1.DetailsFrame.cmbWert2.Text;
  AltOrt3 := Form1.DetailsFrame.cmbWert3.Text;
  try
    Personen.SessionName := DataModule2.tblPersonen.SessionName;
    Personen.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Personen.TableName := DataModule2.tblPersonen.TableName;
    Personen.Open;
    Ehen.SessionName := DataModule2.tblEhen.SessionName;
    Ehen.DatabaseName := DataModule2.tblEhen.DatabaseName;
    Ehen.TableName := DataModule2.tblEhen.TableName;
    Ehen.Open;
    Check(not Personen.FindKey([Person]));
    Check(not Personen.FindKey([Partner]));
    Check(not FindeEhe(Person, Partner));
    Check(not FindeEhe(Partner, Person));
    PaarFreigegeben := True;
    Personen.Append;
    Personen.FieldByName('Nummer').AsInteger := Person;
    Personen.FieldByName('Name').AsString := 'Lokale Person';
    Personen.Post;
    PersonAngelegt := True;
    Personen.Append;
    Personen.FieldByName('Nummer').AsInteger := Partner;
    Personen.FieldByName('Name').AsString := 'Lokaler Partner';
    Personen.Post;
    PartnerAngelegt := True;
    Check(Personen.FindKey([Person]));
    DataModule2.SpeichereDetailsEhe(Personen, Partner, Probe.Lesen);
    Ehen.Refresh;
    Check(FindeEhe(Person, Partner), 'Hinverbindung der gebundenen Person');
    CheckEquals('Verlobung', Ehen.FieldByName('Verbind').AsString);
    CheckEquals('HO', Ehen.FieldByName('Hort').AsString);
    Check(FindeEhe(Partner, Person), 'Rueckverbindung der gebundenen Person');
    CheckEquals('Verlobung', Ehen.FieldByName('Verbind').AsString);
    CheckEquals('HO', Ehen.FieldByName('Hort').AsString);
    CheckEquals(GlobaleNummer, DataModule2.tblPersonenNummer.AsInteger);
    Check(DataModule2.tblPersonen.State = GlobalerStatus);
    Fehler := False;
    try
      DataModule2.SpeichereDetailsEhe(Personen, Partner, Probe.Lesen);
    except
      on E: Exception do Fehler := E.Message = DMEheMehrdeutig;
    end;
    Check(Fehler, 'Doppelte Verbindung wird abgelehnt');
    CheckEquals(GlobaleNummer, DataModule2.tblPersonenNummer.AsInteger);

    Ehen.Refresh;
    Check(FindeEhe(Person, Partner));
    Ehen.Delete;
    Check(FindeEhe(Partner, Person));
    Ehen.Delete;
    Check(Personen.FindKey([Person]));
    Check(not Form1.DetailsFrame.PersonenEntwurfAktiv);
    Form1.DetailsFrame.BindePersonenDaten(Personen);
    Form1.DetailsFrame.cmbWert5.Text := 'Verlobung';
    Form1.DetailsFrame.cmbWert1.Text := '';
    Form1.DetailsFrame.cmbWert2.Text := '';
    Form1.DetailsFrame.cmbWert3.Text := '';
    gIntWert110 := 1;
    gIntWert111 := 0;
    gIntWert18 := Partner;
    Personen.BeforePost := Probe.StoppePost;
    Fehler := False;
    try
      Form1.tabDetailsExit(nil);
    except
      on E: EEheSpiegelTestFehler do Fehler := True;
    end;
    Check(Fehler, 'Fehler beim Indexdatum wird gemeldet');
    Personen.BeforePost := nil;
    if Personen.State in [dsEdit, dsInsert] then Personen.Cancel;
    Ehen.Refresh;
    Check(not FindeEhe(Person, Partner),
      'Indexdatumsfehler verhindert die Hinverbindung');
    Check(not FindeEhe(Partner, Person),
      'Indexdatumsfehler verhindert die Rueckverbindung');
    CheckEquals(1, gIntWert110, 'Eheanlage bleibt nach Fehler wiederholbar');
    Form1.tabDetailsExit(nil);
    Ehen.Refresh;
    Check(FindeEhe(Person, Partner), 'Details-Exit erstellt Hinverbindung');
    CheckEquals('Verlobung', Ehen.FieldByName('Verbind').AsString);
    Check(FindeEhe(Partner, Person), 'Details-Exit erstellt Rueckverbindung');
    CheckEquals('Verlobung', Ehen.FieldByName('Verbind').AsString);
    CheckEquals(Partner, Personen.FieldByName('Nummer').AsInteger);
    CheckEquals(GlobaleNummer, DataModule2.tblPersonenNummer.AsInteger);
    Check(DataModule2.tblPersonen.State = GlobalerStatus);
  finally
    Personen.BeforePost := nil;
    Form1.DetailsFrame.BindePersonenDaten(AltQuelle);
    Form1.DetailsFrame.cmbWert5.Text := AltVerbindung;
    Form1.DetailsFrame.cmbWert1.Text := AltOrt1;
    Form1.DetailsFrame.cmbWert2.Text := AltOrt2;
    Form1.DetailsFrame.cmbWert3.Text := AltOrt3;
    gIntWert110 := Alt110;
    gIntWert111 := Alt111;
    gIntWert18 := Alt18;
    if Ehen.Active and PaarFreigegeben then
    begin
      Ehen.Refresh;
      while FindeEhe(Person, Partner) do Ehen.Delete;
      while FindeEhe(Partner, Person) do Ehen.Delete;
    end;
    if Personen.Active then
    begin
      if Personen.State in [dsEdit, dsInsert] then Personen.Cancel;
      Personen.IndexName := '';
      if PersonAngelegt and Personen.FindKey([Person]) then Personen.Delete;
      if PartnerAngelegt and Personen.FindKey([Partner]) then Personen.Delete;
    end;
    Probe.Free;
    Ehen.Free;
    Personen.Free;
  end;
end;

procedure TGoldenTests.TestDetailsElternteilGebundenesDataset;
const
  Kind = 930981;
  Elternteil = 930982;
  Andere = 930983;
  FehlendesKind = 930984;
var
  Personen: TTable;
  Postfehler: TEheSpiegelTest;
  AltIndex: string;
  AltNummer: Integer;
  KindAngelegt, ElternteilAngelegt, AndereAngelegt, Fehler: Boolean;
begin
  Personen := TTable.Create(nil);
  Postfehler := TEheSpiegelTest.Create;
  AltIndex := DataModule2.tblPersonen.IndexName;
  AltNummer := DataModule2.tblPersonenNummer.AsInteger;
  KindAngelegt := False;
  ElternteilAngelegt := False;
  AndereAngelegt := False;
  try
    Personen.SessionName := DataModule2.tblPersonen.SessionName;
    Personen.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Personen.TableName := DataModule2.tblPersonen.TableName;
    Personen.Open;
    Check(not Personen.FindKey([Kind]));
    Check(not Personen.FindKey([Elternteil]));
    Check(not Personen.FindKey([Andere]));
    Check(not Personen.FindKey([FehlendesKind]));
    Personen.Append;
    Personen.FieldByName('Nummer').AsInteger := Kind;
    Personen.FieldByName('Name').AsString := 'Testkind';
    Personen.Post;
    KindAngelegt := True;
    Personen.Append;
    Personen.FieldByName('Nummer').AsInteger := Elternteil;
    Personen.FieldByName('Name').AsString := 'Testelternteil';
    Personen.Post;
    ElternteilAngelegt := True;
    Personen.Append;
    Personen.FieldByName('Nummer').AsInteger := Andere;
    Personen.FieldByName('Name').AsString := 'Unbeteiligt';
    Personen.Post;
    AndereAngelegt := True;

    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([Andere]));
    Check(Personen.FindKey([Elternteil]));
    Personen.Edit;
    Personen.FieldByName('Name').AsString := 'Gespeicherter Elternteil';
    DataModule2.UebernehmeDetailsElternteil(Personen, Kind, Elternteil, fvVater);
    CheckEquals(Kind, Personen.FieldByName('Nummer').AsInteger);
    CheckEquals(Elternteil, Personen.FieldByName('Vater').AsInteger);
    CheckEquals(Andere, DataModule2.tblPersonenNummer.AsInteger,
      'Globale Person wird nicht positioniert');
    Check(Personen.FindKey([Elternteil]));
    CheckEquals('Gespeicherter Elternteil', Personen.FieldByName('Name').AsString,
      'Offene Aenderung der gebundenen Person wird gespeichert');

    Fehler := False;
    try
      DataModule2.UebernehmeDetailsElternteil(Personen, FehlendesKind,
        Elternteil, fvVater);
    except
      on E: Exception do Fehler := E.Message = DMKindFehlt;
    end;
    Check(Fehler, 'Fehlendes Kind wird gemeldet');
    Check(Personen.FindKey([Elternteil]));
    CheckEquals(0, Personen.FieldByName('Vater').AsInteger,
      'Fehlendes Kind darf keinen anderen Datensatz aendern');
    CheckEquals(Andere, DataModule2.tblPersonenNummer.AsInteger);

    Personen.Filter := 'Nummer = 930982';
    Personen.Filtered := True;
    Fehler := False;
    try
      DataModule2.UebernehmeDetailsElternteil(Personen, Kind, Elternteil, fvMutter);
    except
      on E: Exception do Fehler := E.Message = DMKindFehlt;
    end;
    Check(Fehler, 'Ausgefiltertes Kind wird nicht bearbeitet');
    Personen.Filtered := False;
    Personen.Filter := 'Nummer < 0';
    Personen.Filtered := True;
    Fehler := False;
    try
      DataModule2.UebernehmeDetailsElternteil(Personen, Kind, Elternteil, fvMutter);
    except
      on E: Exception do Fehler := E.Message = DMKindFehlt;
    end;
    Check(Fehler, 'Leere Datenquelle wird nicht bearbeitet');
    Personen.Filtered := False;
    Check(Personen.FindKey([Elternteil]));
    Personen.Edit;
    Personen.FieldByName('Name').AsString := 'Nicht gespeichert';
    Personen.BeforePost := Postfehler.StoppePost;
    Fehler := False;
    try
      DataModule2.UebernehmeDetailsElternteil(Personen, Kind, Elternteil, fvMutter);
    except
      on E: EEheSpiegelTestFehler do Fehler := True;
    end;
    Check(Fehler, 'Postfehler beim Verlassen der Person wird gemeldet');
    Personen.BeforePost := nil;
    if Personen.State in [dsEdit, dsInsert] then Personen.Cancel;
    Check(Personen.FindKey([Kind]));
    CheckEquals(0, Personen.FieldByName('Mutter').AsInteger);
    Personen.BeforePost := Postfehler.StoppePost;
    Fehler := False;
    try
      DataModule2.UebernehmeDetailsElternteil(Personen, Kind, Elternteil, fvMutter);
    except
      on E: EEheSpiegelTestFehler do Fehler := True;
    end;
    Check(Fehler, 'Postfehler wird nicht verschluckt');
    Personen.BeforePost := nil;
    if Personen.State in [dsEdit, dsInsert] then Personen.Cancel;
    Check(Personen.FindKey([Kind]));
    CheckEquals(0, Personen.FieldByName('Mutter').AsInteger);
    CheckEquals(Andere, DataModule2.tblPersonenNummer.AsInteger);
  finally
    Personen.BeforePost := nil;
    if Personen.Active then
    begin
      if Personen.State in [dsEdit, dsInsert] then Personen.Cancel;
      Personen.Filtered := False;
      Personen.IndexName := '';
      if KindAngelegt and Personen.FindKey([Kind]) then Personen.Delete;
      if ElternteilAngelegt and Personen.FindKey([Elternteil]) then Personen.Delete;
      if AndereAngelegt and Personen.FindKey([Andere]) then Personen.Delete;
    end;
    Personen.Free;
    Postfehler.Free;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    if AltNummer > 0 then DataModule2.tblPersonen.FindKey([AltNummer]);
    DataModule2.tblPersonen.IndexName := AltIndex;
  end;
end;

procedure TGoldenTests.TestDetailsEheorteRegistrieren;
const
  Bestand = 'ZPTest0091';
  NeuerOrt = 'ZPTest0092 Neu';
  DritterOrt = 'ZPTest0093 Neu';
var
  WarOffen, BestandAngelegt, NeuAngelegt, DritterAngelegt: Boolean;
  AlterIndex: string;
  Marke: TBookmark;
  Anzahl, OFBNr: Integer;
  OFBAbk: AnsiString;
begin
  WarOffen := DataModule2.tblOrte.Active;
  AlterIndex := DataModule2.tblOrte.IndexName;
  Marke := nil;
  BestandAngelegt := False;
  NeuAngelegt := False;
  DritterAngelegt := False;
  try
    DataModule2.tblOrte.Open;
    if WarOffen and not DataModule2.tblOrte.IsEmpty then
      Marke := DataModule2.tblOrte.GetBookmark;
    DataModule2.tblOrte.IndexName := 'ort_';
    Check(not DataModule2.tblOrte.FindKey([Bestand]));
    Check(not DataModule2.tblOrte.FindKey([NeuerOrt]));
    Check(not DataModule2.tblOrte.FindKey([DritterOrt]));
    DataModule2.tblOrte.Append;
    DataModule2.tblOrteOrt.AsString := Bestand;
    DataModule2.tblOrteAbk.AsString := 'ZP';
    DataModule2.tblOrte.Post;
    BestandAngelegt := True;
    Check(DataModule2.LeseOFBOrt(Bestand, OFBAbk, OFBNr));
    CheckEquals('ZP', Trim(string(OFBAbk)));
    CheckEquals(DataModule2.tblOrte.RecNo, OFBNr);
    CheckEquals('ort_', DataModule2.tblOrte.IndexName);
    Check(not DataModule2.LeseOFBOrt('ZPTestFehlt', OFBAbk, OFBNr));
    Anzahl := DataModule2.tblOrte.RecordCount;
    DataModule2.RegistriereDetailsEheorte(Bestand + ' Zusatz', NeuerOrt, '  ');
    NeuAngelegt := True;
    CheckEquals(Anzahl + 1, DataModule2.tblOrte.RecordCount);
    Check(DataModule2.tblOrte.FindKey([NeuerOrt]));
    Check(not DataModule2.tblOrte.FindKey([Bestand + ' Zusatz']),
      'Die Suche verwendet die ersten zehn Zeichen');
    DataModule2.RegistriereDetailsEheorte('', Bestand, DritterOrt);
    DritterAngelegt := True;
    CheckEquals(Anzahl + 2, DataModule2.tblOrte.RecordCount);
    Check(DataModule2.tblOrte.FindKey([DritterOrt]));
  finally
    if DataModule2.tblOrte.State in [dsEdit, dsInsert] then
      DataModule2.tblOrte.Cancel;
    DataModule2.tblOrte.IndexName := 'ort_';
    if DritterAngelegt and DataModule2.tblOrte.FindKey([DritterOrt]) then
      DataModule2.tblOrte.Delete;
    if NeuAngelegt and DataModule2.tblOrte.FindKey([NeuerOrt]) then
      DataModule2.tblOrte.Delete;
    if BestandAngelegt and DataModule2.tblOrte.FindKey([Bestand]) then
      DataModule2.tblOrte.Delete;
    DataModule2.tblOrte.IndexName := AlterIndex;
    if Marke <> nil then
    begin
      if DataModule2.tblOrte.BookmarkValid(Marke) then
        DataModule2.tblOrte.GotoBookmark(Marke);
      DataModule2.tblOrte.FreeBookmark(Marke);
    end;
    if not WarOffen then DataModule2.tblOrte.Close;
  end;
end;

procedure TGoldenTests.TestNamenstageOriginalbestand;
var
  Original: TTable;
  Nummer: Integer;
  Daten: TNamenstag;
begin
  Original := TTable.Create(nil);
  try
    Original.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Original.TableName := 'chnt.db';
    Original.ReadOnly := True;
    Original.Open;
    CheckEquals(168, Original.RecordCount);
    CheckEquals(Original.RecordCount, DataModule2.BereiteNamenstageVor);
    Original.First;
    while not Original.Eof do
    begin
      Nummer := Original.FieldByName('Nr').AsInteger;
      Daten := DataModule2.LeseNamenstag(Nummer);
      CheckEquals(Original.FieldByName('FELD001').AsString, Daten.Name,
        'Name ' + IntToStr(Nummer));
      CheckEquals(Original.FieldByName('FELD002').AsString, Daten.Tag,
        'Tag ' + IntToStr(Nummer));
      CheckEquals(Original.FieldByName('FELD003').AsString, Daten.Monat,
        'Monat ' + IntToStr(Nummer));
      Original.Next;
    end;
  finally
    Original.Free;
  end;
end;

procedure TGoldenTests.TestNamenstageHTML;
var
  Test: TNamenstageTest;
  Ausgabe: TStringList;
  Pfad: string;
  Daten: TNamenstag;
begin
  Test := TNamenstageTest.Create;
  Ausgabe := TStringList.Create;
  Pfad := ZielDatei + '.namenstage-test';
  try
    Test.Anzahl := 7;
    SchreibeNamenstageHTML(Pfad, 'C:\Daten\', Test.Vorbereiten, Test.Lesen);
    Ausgabe.LoadFromFile(Pfad);
    CheckEquals('1;3;5;2;4;6;', Test.Aufrufe);
    CheckEquals('<?xml version="1.0" encoding="ISO-8859-1"?>', Ausgabe[0]);
    CheckEquals('<?xml-StyleSheet type="text/css" href="C:\Daten\style.css" ?>',
      Ausgabe[1]);
    CheckEquals('<tblcnt><tab>Name1</tab>', Ausgabe[6]);
    CheckEquals('<tabcnt>1.12.</tabcnt>', Ausgabe[7]);
    CheckEquals('<tab>Name3</tab>', Ausgabe[8]);
    CheckEquals('<tab>Name5</tab>', Ausgabe[10]);
    CheckEquals('<tblcnt><tab>Name2</tab>', Ausgabe[12]);
    CheckEquals('<tab>Name4</tab>', Ausgabe[14]);
    CheckEquals('<tab>Name6</tab>', Ausgabe[16]);
    CheckEquals('<HR></HR>', Ausgabe[18]);
    CheckEquals('</tbcnt>', Ausgabe[20]);

    Test.Anzahl := 0;
    Test.Aufrufe := '';
    SchreibeNamenstageHTML(Pfad, 'C:\Daten\', Test.Vorbereiten, Test.Lesen);
    Ausgabe.LoadFromFile(Pfad);
    CheckEquals('', Test.Aufrufe);
    CheckEquals(9, Ausgabe.Count);
    if DataModule2.BereiteNamenstageVor > 0 then
    begin
      Daten := DataModule2.LeseNamenstag(1);
      CheckEquals(DataModule2.cdsNamenstageName.AsString, Daten.Name);
      CheckEquals(DataModule2.cdsNamenstageTag.AsString, Daten.Tag);
      CheckEquals(DataModule2.cdsNamenstageMonat.AsString, Daten.Monat);
    end;
  finally
    if FileExists(Pfad) then SysUtils.DeleteFile(Pfad);
    Ausgabe.Free;
    Test.Free;
  end;
end;

procedure TSicherungsKommentarTest.Vorbereiten;
begin
  Inc(Vorbereitet);
end;

function TSicherungsKommentarTest.Kommentar: TStrings;
begin
  Inc(Gelesen);
  Result := Zeilen;
end;

procedure TGoldenTests.TestTaufortkorrektur;
const
  Basis = 1890000300;
  Orte: array[1..4] of string = (' Arzbach ', 'Wackersberg', 'arzbach', 'Anders');
var
  I, Hinzu, Alt: Integer;
  Filter, Index: string;
  Gefiltert: Boolean;
  VorPost: TDataSetNotifyEvent;
  Probe: TSpitzLaufProbe;
begin
  Probe := TSpitzLaufProbe.Create;
  Hinzu := 0;
  Alt := DataModule2.tblPersonenNummer.AsInteger;
  Filter := DataModule2.tblPersonen.Filter;
  Gefiltert := DataModule2.tblPersonen.Filtered;
  Index := DataModule2.tblPersonen.IndexName;
  try
    DataModule2.tblPersonen7.Open;
    DataModule2.tblPersonen7.IndexName := '';
    for I := 1 to 4 do
      Check(not DataModule2.tblPersonen7.FindKey([Basis + I]), 'Testnummer frei');
    VorPost := DataModule2.tblPersonen7.BeforePost;
    DataModule2.tblPersonen7.BeforePost := nil;
    try
      for I := 1 to 4 do
      begin
        DataModule2.tblPersonen7.Append;
        DataModule2.tblPersonen7Nummer.AsInteger := Basis + I;
        DataModule2.tblPersonen7Name.AsString := 'Tauforttest';
        DataModule2.tblPersonen7Taufort.AsString := Orte[I];
        DataModule2.tblPersonen7.Post;
        Inc(Hinzu);
      end;
    finally
      DataModule2.tblPersonen7.BeforePost := VorPost;
    end;
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.Filter := 'Nummer >= ' + IntToStr(Basis + 1) +
      ' AND Nummer <= ' + IntToStr(Basis + 4);
    DataModule2.tblPersonen.Filtered := True;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.KorrigiereTauforte(Probe.Start, TaufortKorrigieren);
    CheckEquals(1, Probe.Gestartet);
    Check(DataModule2.tblPersonen.Eof, 'Der Lauf endet nach dem letzten Satz');
    for I := 1 to 4 do
    begin
      Check(DataModule2.tblPersonen.FindKey([Basis + I]));
      if I <= 2 then
        CheckEquals('T' + #$F6 + 'lz', DataModule2.tblPersonenTaufort.AsString)
      else
        CheckEquals(Orte[I], DataModule2.tblPersonenTaufort.AsString);
    end;
  finally
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.Filter := Filter;
    DataModule2.tblPersonen.Filtered := Gefiltert;
    DataModule2.tblPersonen7.IndexName := '';
    for I := 1 to Hinzu do
      if DataModule2.tblPersonen7.FindKey([Basis + I]) then
        DataModule2.tblPersonen7.Delete;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.FindKey([Alt]);
    DataModule2.tblPersonen.IndexName := Index;
    Probe.Free;
  end;
end;

procedure TGoldenTests.TestSicherungsPersonenMitKommentar;
const
  Basis = 1890000200;
var
  Test: TSicherungsKommentarTest;
  Ausgabe: TStringList;
  Datei: TextFile;
  Pfad, Filter: string;
  Gefiltert: Boolean;
  Alt, I, Hinzu, Laufnummer: Integer;
  VorPost: TDataSetNotifyEvent;
begin
  Test := TSicherungsKommentarTest.Create;
  Test.Zeilen := TStringList.Create;
  Ausgabe := TStringList.Create;
  Pfad := ZielDatei + '.kommentar-test';
  Alt := DataModule2.tblPersonenNummer.AsInteger;
  Filter := DataModule2.tblPersonen.Filter;
  Gefiltert := DataModule2.tblPersonen.Filtered;
  Hinzu := 0;
  try
    Test.Zeilen.Add('Erste Zeile');
    Test.Zeilen.Add('Zweite Zeile');
    DataModule2.tblPersonen7.Open;
    DataModule2.tblPersonen7.IndexName := '';
    for I := 1 to 2 do
      Check(not DataModule2.tblPersonen7.FindKey([Basis + I]), 'Testnummer frei');
    VorPost := DataModule2.tblPersonen7.BeforePost;
    DataModule2.tblPersonen7.BeforePost := nil;
    try
      for I := 1 to 2 do
      begin
        DataModule2.tblPersonen7.Append;
        DataModule2.tblPersonen7Nummer.AsInteger := Basis + I;
        DataModule2.tblPersonen7Name.AsString := 'Kommentar';
        if I = 1 then
          DataModule2.tblPersonen7Kommentar.AsString := 'Ein Kommentar'
        else
          DataModule2.tblPersonen7Kommentar.Clear;
        DataModule2.tblPersonen7.Post;
        Inc(Hinzu);
      end;
    finally
      DataModule2.tblPersonen7.BeforePost := VorPost;
    end;
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.Filter := 'Nummer >= ' + IntToStr(Basis + 1) +
      ' AND Nummer <= ' + IntToStr(Basis + 2);
    DataModule2.tblPersonen.Filtered := True;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([Basis + 2]));
    CheckEquals('', Trim(DataModule2.tblPersonenKommentar.AsString),
      'Zweiter Testdatensatz ohne Kommentar');
    DataModule2.tblPersonen.First;
    AssignFile(Datei, Pfad);
    Rewrite(Datei);
    try
      Laufnummer := 0;
      DataModule2.SchreibeSicherungsPersonen(Datei, Laufnummer,
        Test.Fortschritt, Test.Vorbereiten, Test.Kommentar);
    finally
      CloseFile(Datei);
    end;
    CheckEquals(2, Laufnummer);
    CheckEquals('0;1;', Test.Fortschritte);
    CheckEquals(2, Test.Vorbereitet);
    CheckEquals(1, Test.Gelesen);
    Ausgabe.LoadFromFile(Pfad);
    CheckEquals(2, Ausgabe.Count);
    Check(Pos(#$0F#$10 + 'Erste Zeile' + #$10 + 'Zweite Zeile' + #$10,
      Ausgabe[0]) > 0, 'Mehrzeiliger Kommentar im Sicherungsformat');
    Check(Pos(#$10, Ausgabe[1]) = 0, 'Leerer Kommentar ohne Zeilenmarker');
  finally
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.Filter := Filter;
    DataModule2.tblPersonen.Filtered := Gefiltert;
    DataModule2.tblPersonen7.IndexName := '';
    for I := 1 to Hinzu do
      if DataModule2.tblPersonen7.FindKey([Basis + I]) then
        DataModule2.tblPersonen7.Delete;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.FindKey([Alt]);
    if FileExists(Pfad) then SysUtils.DeleteFile(Pfad);
    Ausgabe.Free;
    Test.Zeilen.Free;
    Test.Free;
  end;
end;

procedure TGoldenTests.TestStartAuswahllisten;
var
  Liste: TStartListenWerte;
  I: Integer;
  SuchName, SuchQuelle: string;
  AltNameText, AltQuellenText: string;
begin
  Liste := TStartListenWerte.Create;
  Liste.Werte := TStringList.Create;
  AltNameText := Form1.BearbeitenFrame.cmbWert4.Text;
  AltQuellenText := Form1.DetailsFrame.cmbWert11.Text;
  try
    { Die Comboboxen bleiben bis zum Aufklappen leer. }
    Form1.BearbeitenFrame.cmbWert4.Text := '';
    Form1.BearbeitenFrame.cmbWert4.OnDropDown(Form1.BearbeitenFrame.cmbWert4);
    Check(Form1.BearbeitenFrame.cmbWert4.Items.Count > 0);
    Check(Form1.BearbeitenFrame.cmbWert4.Items.Count <= 20,
      'hoechstens 20 Namensvorschlaege');
    Form1.DetailsFrame.cmbWert11.Text := '';
    Form1.DetailsFrame.cmbWert11.OnDropDown(Form1.DetailsFrame.cmbWert11);
    Check(Form1.DetailsFrame.cmbWert11.Items.Count > 0);
    Check(Form1.DetailsFrame.cmbWert11.Items.Count <= 20,
      'hoechstens 20 Quellen');
    { Der Combobox-Text dient als Suchtext. }
    DataModule2.LeseStartNamensliste(Liste.Hinzufuegen);
    SuchName := '';
    for I := 0 to Liste.Werte.Count - 1 do
      if Trim(Liste.Werte[I]) <> '' then
      begin
        SuchName := Liste.Werte[I];
        Break;
      end;
    Check(SuchName <> '', 'Namensliste der Fixture nicht leer');
    Form1.DetailsFrame.cmbWert10.Text := SuchName;
    Form1.DetailsFrame.cmbWert10.OnDropDown(Form1.DetailsFrame.cmbWert10);
    Check(Form1.DetailsFrame.cmbWert10.Items.IndexOf(SuchName) >= 0,
      'Suchtext findet den Namen');
    Check(Form1.DetailsFrame.cmbWert10.Items.Count <= 20);
    Liste.Werte.Clear;
    DataModule2.LeseStartQuellenliste(Liste.Hinzufuegen);
    SuchQuelle := '';
    for I := 0 to Liste.Werte.Count - 1 do
      if Trim(Liste.Werte[I]) <> '' then
      begin
        SuchQuelle := Liste.Werte[I];
        Break;
      end;
    Check(SuchQuelle <> '', 'Quellenliste der Fixture nicht leer');
    Form1.EheFrame.cmbWert23.Text := SuchQuelle;
    Form1.EheFrame.cmbWert23.OnDropDown(Form1.EheFrame.cmbWert23);
    Check(Form1.EheFrame.cmbWert23.Items.IndexOf(SuchQuelle) >= 0,
      'Suchtext findet die Quelle');
    Check(Form1.EheFrame.cmbWert23.Items.Count <= 20);
  finally
    Form1.BearbeitenFrame.cmbWert4.Text := AltNameText;
    Form1.DetailsFrame.cmbWert11.Text := AltQuellenText;
    Liste.Werte.Free;
    Liste.Free;
  end;
end;

procedure TGoldenTests.TestSucheNichtverknuepfteBeziehungen;
const
  Basis = 1890000100;
var
  Ergebnis: TBeziehungsSuchErgebnis;
  I, Hinzu, EheNummer, Nummer, Alt: Integer;
  Filter: string;
  Gefiltert: Boolean;
begin
  Ergebnis := TBeziehungsSuchErgebnis.Create;
  Alt := DataModule2.tblPersonenNummer.AsInteger;
  Filter := DataModule2.tblPersonen.Filter;
  Gefiltert := DataModule2.tblPersonen.Filtered;
  Hinzu := 0;
  EheNummer := 0;
  try
    DataModule2.tblPersonen7.Open;
    DataModule2.tblPersonen7.IndexName := '';
    for I := 1 to 8 do
      Check(not DataModule2.tblPersonen7.FindKey([Basis + I]), 'Testnummer frei');
    for I := 1 to 8 do
    begin
      DataModule2.tblPersonen7.Append;
      DataModule2.tblPersonen7Nummer.AsInteger := Basis + I;
      DataModule2.tblPersonen7Name.AsString := 'Person' + IntToStr(I);
      if I = 1 then
      begin
        DataModule2.tblPersonen7Vater.AsInteger := Basis + 7;
        DataModule2.tblPersonen7Mutter.AsInteger := Basis + 8;
      end;
      if I = 2 then
      begin
        DataModule2.tblPersonen7Vater.AsInteger := Basis + 5;
        DataModule2.tblPersonen7Mutter.AsInteger := Basis + 6;
      end;
      DataModule2.tblPersonen7.Post;
      Inc(Hinzu);
    end;
    DataModule2.tblEhen4.Open;
    DataModule2.tblEhen4.Append;
    DataModule2.tblEhen4Nummer.AsInteger := Basis + 7;
    DataModule2.tblEhen4Epnum.AsInteger := Basis + 8;
    DataModule2.tblEhen4.Post;
    EheNummer := DataModule2.tblEhen4Numr.AsInteger;

    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.Filter := 'Nummer >= ' + IntToStr(Basis + 1) +
      ' AND Nummer <= ' + IntToStr(Basis + 8);
    DataModule2.tblPersonen.Filtered := True;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblEhen4.IndexName := 'num';
    Nummer := Basis + 1;
    DataModule2.PositionierePersonenFuerBeziehungssuche;
    DataModule2.SucheNichtverknuepfteBeziehungen(Nummer, Ergebnis.Melden);
    CheckEquals(IntToStr(Basis + 5) + ':Person5;' +
      IntToStr(Basis + 6) + ':Person6;', Ergebnis.Nummern);
    CheckEquals(Basis + 2, Nummer);
    DataModule2.StellePersonNachBeziehungssucheWieder(Nummer);
    CheckEquals(Nummer, DataModule2.tblPersonenNummer.AsInteger);
  finally
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen.Filter := Filter;
    DataModule2.tblPersonen.Filtered := Gefiltert;
    DataModule2.tblEhen4.IndexName := '';
    if (EheNummer <> 0) and DataModule2.tblEhen4.FindKey([EheNummer]) then
      DataModule2.tblEhen4.Delete;
    DataModule2.tblPersonen7.IndexName := '';
    for I := 1 to Hinzu do
      if DataModule2.tblPersonen7.FindKey([Basis + I]) then
        DataModule2.tblPersonen7.Delete;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.FindKey([Alt]);
    Ergebnis.Free;
  end;
end;

procedure TGoldenTests.TestIDNummernAktualisieren;
var
  Alt: TStringList;
  Fortschritt: TIDFortschritt;
  Nummer, i, Ursprungsnummer: Integer;
  AlterIndex: string;
begin
  Alt := TStringList.Create;
  Fortschritt := TIDFortschritt.Create;
  try
    AlterIndex := DataModule2.tblPersonen.IndexName;
    Ursprungsnummer := DataModule2.tblPersonenNummer.AsInteger;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.First;
    while not DataModule2.tblPersonen.Eof do
    begin
      Alt.AddObject(DataModule2.tblPersonenIDNR.AsString,
        TObject(DataModule2.tblPersonenNummer.AsInteger));
      DataModule2.tblPersonen.Next;
    end;
    Check(Alt.Count >= 2, 'Fixture braucht zwei Personen');
    try
      Nummer := Integer(Alt.Objects[0]);
      DataModule2.tblPersonen.FindKey([Nummer]);
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenIDNR.AsString := 'ALT';
      DataModule2.tblPersonen.Post;
      DataModule2.tblPersonen.FindKey([Integer(Alt.Objects[1])]);
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenIDNR.AsString := '';
      DataModule2.tblPersonen.Post;

      Fortschritt.VorEdit := True;
      Nummer := DataModule2.BereiteIDAktualisierungVor;
      DataModule2.AktualisiereIDs(inaErgaenzen, Fortschritt.Melden,
        BerechneAktualisierteID);
      CheckEquals(Alt.Count, Fortschritt.Anzahl);
      Check(Fortschritt.VorEdit, 'Fortschritt vor dem Editieren');
      DataModule2.StellePersonNachIDAktualisierungWieder(Nummer);
      CheckEquals(Nummer, DataModule2.tblPersonenNummer.AsInteger);
      CheckEquals(IntToStr(Nummer), DataModule2.tblPersonenIDNR.AsString);
      DataModule2.tblPersonen.FindKey([Integer(Alt.Objects[0])]);
      CheckEquals('ALT ' + IntToStr(Integer(Alt.Objects[0])),
        DataModule2.tblPersonenIDNR.AsString);

      DataModule2.AktualisiereIDs(inaErsetzen, nil, BerechneAktualisierteID);
      DataModule2.tblPersonen.FindKey([Integer(Alt.Objects[0])]);
      CheckEquals(IntToStr(Integer(Alt.Objects[0])),
        DataModule2.tblPersonenIDNR.AsString);
      DataModule2.AktualisiereIDs(inaLoeschen, nil, BerechneAktualisierteID);
      DataModule2.tblPersonen.FindKey([Integer(Alt.Objects[0])]);
      CheckEquals('', DataModule2.tblPersonenIDNR.AsString);
    finally
      for i := 0 to Alt.Count - 1 do
      begin
        DataModule2.tblPersonen.FindKey([Integer(Alt.Objects[i])]);
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenIDNR.AsString := Alt[i];
        DataModule2.tblPersonen.Post;
      end;
      DataModule2.tblPersonen.IndexName := '';
      DataModule2.tblPersonen.FindKey([Ursprungsnummer]);
      DataModule2.tblPersonen.IndexName := AlterIndex;
    end;
  finally
    Fortschritt.Free;
    Alt.Free;
  end;
end;

constructor TQuellenDialogAutomation.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Timer := TTimer.Create(Self);
  Timer.Enabled := False;
  Timer.Interval := 50;
  Timer.OnTimer := Fertig;
end;

procedure TQuellenDialogAutomation.Fertig(Sender: TObject);
begin
  if not Form30.Visible then Exit;
  Timer.Enabled := False;
  Gesehen := True;
  try
    Form30.bbtFertig.Click;
  except
    on E: Exception do
    begin
      Fehler := E.Message;
      Form30.Close;
    end;
  end;
end;

procedure TQuellenDialogAutomation.FehlerNachPost(DataSet: TDataSet);
begin
  raise Exception.Create('Testfehler nach Quellen-Post');
end;

function TTestSpeicherDialog.Execute(ParentWnd: HWND): Boolean;
begin
  Result := True;
end;

function TTestGrafikSpeicherDialog.Execute(ParentWnd: HWND): Boolean;
begin
  if FehlerAusloesen then raise Exception.Create('Testfehler Grafikdialog');
  Result := TestPfad <> '';
  if Result then FileName := TestPfad;
end;

constructor TFokoAutomation.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Timer := TTimer.Create(Self);
  Timer.Enabled := False;
  Timer.Interval := 50;
  Timer.OnTimer := Schliessen;
end;

procedure TFokoAutomation.Schliessen(Sender: TObject);
begin
  if not Form21.Visible then Exit;
  Timer.Enabled := False;
  Gesehen := True;
  ArbeitstabelleOffen := DataModule2.tblFokoHofdaten.Active;
  Anzahl := DataModule2.tblFokoMitglieder.RecordCount;
  Form21.ModalResult := mrCancel;
end;

procedure TAusgabeTabellenSperre.VorOeffnen(DataSet: TDataSet);
begin
  Inc(Anzahl);
end;

constructor TGrafikVorschauAutomation.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Timer := TTimer.Create(Self);
  Timer.Enabled := False;
  Timer.Interval := 50;
  Timer.OnTimer := Exportieren;
end;

procedure TGrafikVorschauAutomation.Exportieren(Sender: TObject);
var
  Pfad: string;
  Daten: TStringList;
begin
  if not DruckvorschauForm.Visible then Exit;
  Timer.Enabled := False;
  Gesehen := True;
  Pfad := IncludeTrailingPathDelimiter(TempDatenPfad) + 'grafik-vorschau-test.pdf';
  Daten := TStringList.Create;
  try
    try
      DruckvorschauForm.ExportiereFamilienblattPDF(Pfad);
      Daten.LoadFromFile(Pfad);
      PDFText := Daten.Text;
    except
      on E: Exception do Fehler := E.ClassName + ': ' + E.Message;
    end;
  finally
    Daten.Free;
    if FileExists(Pfad) then DeleteFile(Pfad);
    DruckvorschauForm.Close;
  end;
end;

function GrafikPDFUeberHandler(APDFTaste: Boolean;
  AFamilie: Boolean = False): string;
var
  Automation: TGrafikVorschauAutomation;
  AlterModus: string;
  AlterCanvas: TCanvas;
begin
  Automation := TGrafikVorschauAutomation.Create(nil);
  AlterModus := gModus;
  if AFamilie then AlterCanvas := gObjWert11
  else AlterCanvas := gObjTextWert13;
  try
    Automation.Timer.Enabled := True;
    if AFamilie then Form11.sbtDruckenClick(nil)
    else if APDFTaste then Form13.sbtPDFClick(nil)
    else Form13.sbtBoxWenigerClick(nil);
    if not Automation.Gesehen then
      raise Exception.Create('Grafikvorschau wurde nicht angezeigt.');
    if Automation.Fehler <> '' then
      raise Exception.Create(Automation.Fehler);
    if (gModus <> AlterModus) or
      (AFamilie and (gObjWert11 <> AlterCanvas)) or
      (not AFamilie and (gObjTextWert13 <> AlterCanvas)) then
      raise Exception.Create('Grafikzustand wurde nicht wiederhergestellt.');
    Result := Automation.PDFText;
  finally
    Automation.Free;
  end;
end;

procedure TGoldenTests.TestFamiliengrafikOeffnetVorschau;
var
  AlteNummer: Integer;
  AlterIndex, PDFText, Personenname: string;
begin
  CheckEquals('', SetupFehler);
  AlteNummer := DataModule2.tblPersonenNummer.AsInteger;
  AlterIndex := DataModule2.tblPersonen.IndexName;
  try
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.First;
    while not DataModule2.tblPersonen.Eof and
      (Trim(DataModule2.tblPersonenGebjahr.AsString) = '') do
      DataModule2.tblPersonen.Next;
    Check(not DataModule2.tblPersonen.Eof,
      'Fixture benoetigt eine Person mit Geburtsjahr');
    Personenname := DataModule2.tblPersonenName.AsString;
    Form1.anzeigen;
    PDFText := GrafikPDFUeberHandler(False, True);
    Check(Pos('Familien-Grafik', PDFText) > 0, 'Grafiktitel im PDF');
    Check(Pos(Personenname, PDFText) > 0, 'Person in der Familiengrafik');
  finally
    DataModule2.tblPersonen.IndexName := '';
    if AlteNummer > 0 then DataModule2.tblPersonen.FindKey([AlteNummer]);
    DataModule2.tblPersonen.IndexName := AlterIndex;
    Form1.anzeigen;
  end;
end;

procedure TGoldenTests.TestFamiliengrafikVerlaengernLoeschtAlteZeichnung;
var
  AlteNummer, AlterZaehler: Integer;
  AlterIndex: string;
  AlterCanvas: TCanvas;
begin
  CheckEquals('', SetupFehler);
  AlteNummer := DataModule2.tblPersonenNummer.AsInteger;
  AlterIndex := DataModule2.tblPersonen.IndexName;
  AlterZaehler := gIntWert112;
  AlterCanvas := gObjWert11;
  try
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.First;
    while not DataModule2.tblPersonen.Eof and
      (Trim(DataModule2.tblPersonenGebjahr.AsString) = '') do
      DataModule2.tblPersonen.Next;
    Check(not DataModule2.tblPersonen.Eof);
    Form1.anzeigen;
    Form11.Show;
    Application.ProcessMessages;
    Form11.pntGrafik.Canvas.Pixels[2, 2] := clLime;
    CheckEquals(Integer(ColorToRGB(clLime)),
      Integer(Form11.pntGrafik.Canvas.Pixels[2, 2]), 'Testpixel gesetzt');
    Form11.btnJahreVerlaengernClick(nil);
    Application.ProcessMessages;
    CheckEquals(Integer(ColorToRGB(Form11.pntGrafik.Color)),
      Integer(Form11.pntGrafik.Canvas.Pixels[2, 2]),
      'Alte Zeichnung vor dem Neuzeichnen loeschen');
  finally
    Form11.Hide;
    gObjWert11 := AlterCanvas;
    gIntWert112 := AlterZaehler;
    DataModule2.tblPersonen.IndexName := '';
    if AlteNummer > 0 then DataModule2.tblPersonen.FindKey([AlteNummer]);
    DataModule2.tblPersonen.IndexName := AlterIndex;
    Form1.anzeigen;
  end;
end;

procedure TGoldenTests.TestFokoErstellenOeffnetBearbeitung;
var
  Pfad, AlterMitgliederPfad, AlterHofdatenPfad: string;
  MitgliederOffen, HofdatenOffen: Boolean;
  Suche: TSearchRec;
  Automation: TFokoAutomation;

  procedure KopiereFamilie(const Muster: string);
  begin
    if FindFirst(FixturePfad + Muster, faAnyFile, Suche) = 0 then
    try
      repeat
        if (Suche.Attr and faDirectory) = 0 then
          Check(DateiKopieren(FixturePfad + Suche.Name, Pfad + Suche.Name),
            'FOKO-Testdatei kopieren');
      until FindNext(Suche) <> 0;
    finally
      FindClose(Suche);
    end;
  end;

begin
  CheckEquals('', SetupFehler);
  Pfad := TempDatenPfad + 'f\';
  Check(not DirectoryExists(Pfad), 'Testverzeichnis darf nicht existieren');
  Check(ForceDirectories(Pfad));
  AlterMitgliederPfad := DataModule2.tblFokoMitglieder.DatabaseName;
  AlterHofdatenPfad := DataModule2.tblFokoHofdaten.DatabaseName;
  MitgliederOffen := DataModule2.tblFokoMitglieder.Active;
  HofdatenOffen := DataModule2.tblFokoHofdaten.Active;
  Automation := TFokoAutomation.Create(nil);
  try
    KopiereFamilie('FOKO.*');
    KopiereFamilie('FKHF.*');
    DataModule2.tblFokoMitglieder.Close;
    DataModule2.tblFokoHofdaten.Close;
    DataModule2.tblFokoMitglieder.DatabaseName := Pfad;
    DataModule2.tblFokoHofdaten.DatabaseName := Pfad;
    Automation.Timer.Enabled := True;
    Form20.bbtFertigClick(nil);
    Check(Automation.Gesehen, 'FOKO-Bearbeitung wurde geoeffnet');
    Check(Automation.ArbeitstabelleOffen, 'Arbeitstabelle bleibt benutzbar');
    Check(Automation.Anzahl > 0, 'FOKO-Eintraege wurden erstellt');
  finally
    Automation.Free;
    DataModule2.tblFokoMitglieder.Close;
    DataModule2.tblFokoHofdaten.Close;
    DataModule2.tblFokoMitglieder.DatabaseName := AlterMitgliederPfad;
    DataModule2.tblFokoHofdaten.DatabaseName := AlterHofdatenPfad;
    if MitgliederOffen then DataModule2.tblFokoMitglieder.Open;
    if HofdatenOffen then DataModule2.tblFokoHofdaten.Open;
    if FindFirst(Pfad + '*', faAnyFile, Suche) = 0 then
    try
      repeat
        if (Suche.Attr and faDirectory) = 0 then
          DeleteFile(Pfad + Suche.Name);
      until FindNext(Suche) <> 0;
    finally
      FindClose(Suche);
    end;
    RemoveDir(Pfad);
  end;
end;

constructor TRegisterAutomation.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Timer := TTimer.Create(Self);
  Timer.Enabled := False;
  Timer.Interval := 50;
  Timer.OnTimer := Schliessen;
end;

procedure TRegisterAutomation.Schliessen(Sender: TObject);
begin
  if DruckvorschauForm.Visible then
  begin
    Timer.Enabled := False;
    Titel := DruckvorschauForm.ListenTitel;
    Zeilen := DruckvorschauForm.ListenZeilen.Text;
    Spalten := DruckvorschauForm.ListenSpalten;
    Modus := gModus;
    DruckvorschauForm.Close;
  end;
end;

constructor TOFBMenuAutomation.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  TimerKomponente := TTimer.Create(Self);
  TimerKomponente.Enabled := False;
  TimerKomponente.Interval := 50;
  TimerKomponente.OnTimer := Timer;
end;

procedure TOFBMenuAutomation.Timer(Sender: TObject);
var
  i, j: Integer;
  fenster: TCustomForm;
begin
  Inc(TimerAufrufe);
  Inc(FTicks);
  if Form24.Visible and not FParameterBearbeitet then
  begin
    FParameterBearbeitet := True;
    Inc(ParameterDialoge);
    if Abbrechen then
    begin
      Form24.sbtAbbruchClick(nil);
      TimerKomponente.Enabled := False;
      Exit;
    end;
    if Form24.lstWert1.Items.Count = 0 then
    begin
      Fehler := 'Das OFB-Parameterfenster enthaelt keine Namen.';
      Form24.sbtAbbruchClick(nil);
      TimerKomponente.Enabled := False;
      Exit;
    end;
    if Wunschname <> '' then
      Form24.lstWert1.ItemIndex := Form24.lstWert1.Items.IndexOf(Wunschname)
    else
      Form24.lstWert1.ItemIndex := 0;
    if Form24.lstWert1.ItemIndex < 0 then
    begin
      Fehler := 'Der Testname fehlt im OFB-Parameterfenster.';
      Form24.sbtAbbruchClick(nil);
      TimerKomponente.Enabled := False;
      Exit;
    end;
    AusgewaehlterName := Form24.lstWert1.Items[Form24.lstWert1.ItemIndex];
    if PersonenfelderPruefen then
    begin
      Form24.chkText.Checked := True;
      Form24.chkUID.Checked := True;
      Form24.chkLetzteAenderung.Checked := True;
      Form24.chkAuchEinzelpersonen.Checked := True;
    end;
    Form24.lstWert1DblClick(nil);
    Form24.sbtOFBDruckClick(nil);
    Exit;
  end;

  if not Abbrechen and not FTitelBearbeitet then
    for i := 0 to Screen.FormCount - 1 do
    begin
      fenster := Screen.Forms[i];
      if (fenster <> Form24) and fenster.Visible and
        (fenster.Caption = 'OFB') then
      begin
        for j := 0 to fenster.ComponentCount - 1 do
          if (fenster.Components[j] is TLabel) and
            (Pos('berschrift', TLabel(fenster.Components[j]).Caption) > 0) then
            Frage := TLabel(fenster.Components[j]).Caption;
        for j := 0 to fenster.ComponentCount - 1 do
          if fenster.Components[j] is TEdit then
          begin
            FTitelBearbeitet := True;
            Inc(TitelDialoge);
            TEdit(fenster.Components[j]).Text := 'Golden OFB';
            fenster.ModalResult := mrOk;
            Exit;
          end;
      end;
    end;

  if DruckvorschauForm.Visible then
  begin
    VorschauGesehen := True;
    Titel := DruckvorschauForm.ListenTitel;
    Untertitel := DruckvorschauForm.ListenUntertitel;
    Zeilen := DruckvorschauForm.ListenZeilen.Text;
    TimerKomponente.Enabled := False;
    DruckvorschauForm.Close;
    Exit;
  end;

  if FTicks > 200 then
  begin
    Fehler := 'Der OFB-Menuepfad erreichte die gemeinsame Vorschau nicht.';
    if Form24.Visible then
      Form24.sbtAbbruchClick(nil);
    for i := 0 to Screen.FormCount - 1 do
      if Screen.Forms[i].Visible and
        (Screen.Forms[i].Caption = 'OFB') then
        Screen.Forms[i].ModalResult := mrCancel;
    if DruckvorschauForm.Visible then
      DruckvorschauForm.Close;
    TimerKomponente.Enabled := False;
  end;
end;

procedure TGoldenTests.TestRegisterOeffnenGemeinsameVorschau;
var
  Automation: TRegisterAutomation;
  AlteNamen, AlteOrte, Eintraege, Zeilen: TStringList;
  AlterModus, AlterBezug: string;
begin
  CheckEquals('', SetupFehler);
  AlteNamen := gStrWert162;
  AlteOrte := gStrWert163;
  AlterModus := gModus;
  AlterBezug := gStrWert16;
  Automation := TRegisterAutomation.Create(nil);
  try
    gModus := 'Vorf';
    gStrWert162 := TStringList.Create;
    gStrWert162.Add('Muster'#15'1');
    gStrWert162.Add('Muster'#15'2');
    gStrWert162.Add('Muster'#15'  3  ');
    gStrWert162.Add('NN'#15'3');
    gStrWert162.Add(' '#15'4');
    Automation.Timer.Enabled := True;
    Form3.NList;
    CheckEquals('Namens-Register', Automation.Titel);
    Check(Pos('Muster  1, 2, 3', Automation.Zeilen) > 0);
    Check(Pos('NN', Automation.Zeilen) = 0);
    CheckEquals(2, Automation.Spalten);
    CheckEquals('Register', Automation.Modus);
    CheckEquals('Vorf', gModus);

    Automation.Titel := '';
    gStrWert163 := TStringList.Create;
    gStrWert163.Add('Ort'#15'4');
    gStrWert163.Add('Ort'#15'5');
    Automation.Timer.Enabled := True;
    Form3.OList;
    CheckEquals('Orts-Register', Automation.Titel);
    Check(Pos('Ort  4, 5', Automation.Zeilen) > 0);
    CheckEquals(2, Automation.Spalten);
    CheckEquals('Vorf', gModus);

    Eintraege := TStringList.Create;
    Zeilen := TStringList.Create;
    try
      BereiteRegisterVor(DataModule2, Eintraege, True);
      DataModule2.LeseRegisterVorschauZeilen(Zeilen);
      CheckEquals(0, Zeilen.Count);
      Eintraege.Add('Leer'#15);
      Eintraege.Add('Ohne Trenner');
      BereiteRegisterVor(DataModule2, Eintraege, True);
      DataModule2.LeseRegisterVorschauZeilen(Zeilen);
      CheckEquals(0, Zeilen.Count);
      BereiteRegisterVor(DataModule2, Eintraege, False);
      DataModule2.LeseRegisterVorschauZeilen(Zeilen);
      CheckEquals(1, Zeilen.Count);
      CheckEquals('Leer  ', Zeilen[0]);
    finally
      Zeilen.Free;
      Eintraege.Free;
    end;
  finally
    Automation.Free;
    gStrWert162 := AlteNamen;
    gStrWert163 := AlteOrte;
    gModus := AlterModus;
    gStrWert16 := AlterBezug;
  end;
end;

function EigenesMeldungsfenster: HWND;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to Screen.FormCount - 1 do
    if Screen.Forms[i].Visible and
      (Screen.Forms[i].ClassName = 'TMessageForm') then
    begin
      Result := Screen.Forms[i].Handle;
      Exit;
    end;
end;

constructor TSpitzDialogAutomation.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FTimer := TTimer.Create(Self);
  FTimer.Enabled := False;
  FTimer.Interval := 50;
  FTimer.OnTimer := Timer;
  FGenerationen := '4';
end;

procedure TSpitzDialogAutomation.Timer(Sender: TObject);
var
  i, j: Integer;
  fenster: TCustomForm;
  meldung: HWND;
begin
  meldung := EigenesMeldungsfenster;
  if meldung <> 0 then
  begin
    for i := 0 to Screen.FormCount - 1 do
      if Screen.Forms[i].Handle = meldung then
        for j := 0 to Screen.Forms[i].ComponentCount - 1 do
          if Screen.Forms[i].Components[j] is TLabel then
            FMeldung := TLabel(Screen.Forms[i].Components[j]).Caption;
    Inc(FMeldungen);
    SendMessage(meldung, WM_CLOSE, 0, 0);
    Exit;
  end;
  for i := 0 to Screen.FormCount - 1 do
  begin
    fenster := Screen.Forms[i];
    if fenster.Visible and (fenster.Caption = 'Vorfahren') then
      for j := 0 to fenster.ComponentCount - 1 do
        if fenster.Components[j] is TEdit then
        begin
          Inc(FEingaben);
          if FAbbrechen then
          begin
            fenster.ModalResult := mrCancel;
            Exit;
          end;
          if FEingaben = 1 then
            TEdit(fenster.Components[j]).Text := '1'
          else
            TEdit(fenster.Components[j]).Text := FGenerationen;
          fenster.ModalResult := mrOk;
          Exit;
        end;
  end;
end;

constructor TAncestorDialogAutomation.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 50;
  FTimer.OnTimer := Timer;
  FGenerationen := 4;
  FStartKek := 10;
end;

procedure TAncestorDialogAutomation.Timer(Sender: TObject);
var
  dialogFenster: HWND;
  i, j: Integer;
begin
  if not FParameterErledigt then
  begin
    if (Form19 <> nil) and Form19.Visible then
    begin
      if FListenart >= 0 then
        Form19.cmbListenart.ItemIndex := FListenart;
      if FAhnenschwund then Form19.chkAhnenschwund.Checked := True;
      Form19.edtGenerationen.Text := IntToStr(FGenerationen);
      Form19.edtKekNr.Text := IntToStr(FStartKek);
      FParameterErledigt := True;
      Form19.bbtFertig.Click;
    end;
    Exit;
  end;

  if (DruckvorschauForm = nil) or not DruckvorschauForm.Visible then
  begin
    dialogFenster := EigenesMeldungsfenster;
    if dialogFenster <> 0 then
    begin
      for i := 0 to Screen.FormCount - 1 do
        if Screen.Forms[i].Handle = dialogFenster then
          for j := 0 to Screen.Forms[i].ComponentCount - 1 do
            if Screen.Forms[i].Components[j] is TLabel then
              FMeldung := TLabel(Screen.Forms[i].Components[j]).Caption;
      SendMessage(dialogFenster, WM_CLOSE, 0, 0);
      Inc(FMeldungenGeschlossen);
    end;
  end;
end;

procedure SichereListenArbeitsfamilien(const AQuellpfad, AZielpfad: string;
  ANamen: TStrings; ANurGrafik: Boolean = False);
const
  Basen: array[0..4] of string = ('VORF', 'OUTP', 'alfls', 'AWD', 'MRG');
var
  i: Integer;
  suche: TSearchRec;
  quellname, zielname: string;
begin
  for i := Low(Basen) to High(Basen) do
  begin
    if ANurGrafik and (i < 3) then Continue;
    if not ANurGrafik and (i = 4) then Continue;
    if FindFirst(IncludeTrailingPathDelimiter(AQuellpfad) + '*',
      faAnyFile, suche) = 0 then
    try
      repeat
        if ((suche.Attr and faDirectory) <> 0) or
           not SameText(ChangeFileExt(suche.Name, ''), Basen[i]) then
          Continue;
        quellname := IncludeTrailingPathDelimiter(AQuellpfad) + suche.Name;
        zielname := IncludeTrailingPathDelimiter(AZielpfad) + suche.Name;
        if not CopyFile(PChar(quellname), PChar(zielname), False) then
          raise Exception.Create('Arbeitsdatei konnte nicht gesichert werden.');
        ANamen.Add(suche.Name);
      until FindNext(suche) <> 0;
    finally
      FindClose(suche);
    end;
  end;
end;

procedure StelleListenArbeitsfamilienWiederHer(const AQuellpfad,
  AZielpfad: string; ANamen: TStrings; ANurGrafik: Boolean = False);
const
  Basen: array[0..4] of string = ('VORF', 'OUTP', 'alfls', 'AWD', 'MRG');
var
  i, j: Integer;
  suche: TSearchRec;
  name, quellname, zielname: string;
begin
  for i := Low(Basen) to High(Basen) do
  begin
    if ANurGrafik and (i < 3) then Continue;
    if not ANurGrafik and (i = 4) then Continue;
    if FindFirst(IncludeTrailingPathDelimiter(AQuellpfad) + '*',
      faAnyFile, suche) = 0 then
    try
      repeat
        if ((suche.Attr and faDirectory) = 0) and
           SameText(ChangeFileExt(suche.Name, ''), Basen[i]) then
          DeleteFile(PChar(IncludeTrailingPathDelimiter(AQuellpfad) +
            suche.Name));
      until FindNext(suche) <> 0;
    finally
      FindClose(suche);
    end;
  end;

  for j := 0 to ANamen.Count - 1 do
  begin
    name := ANamen[j];
    quellname := IncludeTrailingPathDelimiter(AZielpfad) + name;
    zielname := IncludeTrailingPathDelimiter(AQuellpfad) + name;
    if not CopyFile(PChar(quellname), PChar(zielname), False) then
      raise Exception.Create('Arbeitsdatei konnte nicht wiederhergestellt werden.');
  end;
end;

procedure TGoldenTests.TestUnbekannterOrtLiefertKeineNamen;
var
  namen: TStringList;
begin
  Check(SetupFehler = '', 'Setup-Fehler: ' + SetupFehler);
  namen := DataModule2.SammleOrtsliste('ZZZZ_UNBEKANNTER_TESTORT', False, False);
  try
    CheckEquals(0, namen.Count,
      'leere Wohnorte duerfen keinen beliebigen Ort treffen');
  finally
    namen.Free;
  end;
end;

procedure TGoldenTests.TestNachfahrenlisteMitKindern;
const
  Basis = 930000;
  Geschlechter: array[1..8] of string = ('m', 'w', 'M', 'W', 'x', 'X', 'z', '');
var
  i, j, anzahl, altePerson, altePerson7, alterFilter, fehlerZeile, vorher,
    alteRasterbreite: Integer;
  alterModus, altAusgabeIndex, pfad, unterschied, ersteNummer, zweiteNummer, alterPersonenfilter,
    alterPersonenfilter7, altExcelEhenIndex, altExcelPersonIndex,
    altExcelFilter, altExcelHauptIndex, altNachnamenIndex, altOrteIndex,
    ortsname, namensTestKommentar, altQuellenIndex, altHausFilter6,
    altPartnerIndex6, altPartnerIndex7, altPartnerIndexEhe, altPartnerMasterFeld,
    altPartnerFilter6, altPartnerFilter7, altReserveIndex,
    altEndeID, altEndeTrauzeuge, altEndeKommentar, suchname, suchvorname,
    altPartnerIndex5, altPartnerFilter5, altRollenText, altAdoptionsindex,
    altPerson7Index: string;
  altDialog: TForm19;
  automation: TSpitzDialogAutomation;
  menueAutomation: TAncestorDialogAutomation;
  ausgabeSperre: TAusgabeTabellenSperre;
  sortierFortschritt: TSicherungsKommentarTest;
  familienNummerierung: TFamilienNummerierung;
  excelFortschritt: TSicherungsKommentarTest;
  eheSpiegel: TEheSpiegelTest;
  partnerProbe: TPartnersucheTest;
  altPartnerMaster: TDataSource;
  plausErgebnis: TPlausibilitaetsErgebnis;
  verwandtschaftsKette: TVerwandtschaftsKette;
  verwandtenErgebnis: TVerwandtenErgebnis;
  altVorOeffnen, altWeitereOeffnen, altNummernOeffnen,
    altEhePost: TDataSetNotifyEvent;
  ausgabeText: TextFile;
  exportText: TStringList;
  alterSpeicherDialog, testSpeicherDialog: TSaveDialog;
  namen, manifestVorher, manifestNachher: TStringList;
  alteNamen, alteOrte: TStringList;
  tabellen: array of TTable;
  aktiv: array of Boolean;
  schliessen: TSpeedButton;
  namenDialog: TForm28;
  berufDialog: TForm36;
  hofDialog: TForm39;
  geschlechtGemeldet: array[1..8] of Boolean;
  plausRegeln: TPlausibilitaetsRegeln;
  gesichert, vorherGefiltert, vorherGefiltert7, namensfehlerGemeldet,
    excelEhenOffen, excelPersonenOffen, excelOrteOffen, excelGefiltert,
    nachnamenOffen, ortsdateiOffen, nameEingefuegt, reserveOffen,
    hausGefiltert6, partner6Offen, partner7Offen, partnerEheOffen,
    partner6Gefiltert, partner7Gefiltert, loeschTestFreigegeben,
    partner5Offen, partner5Gefiltert, eltern2Offen, eltern6Offen,
    adoptionOffen, person7Offen, adoptionAngelegt, eheFehler: Boolean;
  listenfeld: TListenEingabefeld;
  listenfelder: array[TListenEingabefeld] of TField;
  taste: Char;
  quelle: TQuellenEingabefeld;
  quellenfelder: array[qefPerson..qefScheidung] of TField;
  ortsfeld: TOrtsEingabefeld;
  ortsfelder: array[oefGeburt..oefAdresse] of TField;
  vorfahrenEhe: TVorfahrenEheDaten;
  familienblattEhe: TFamilienblattEheDaten;
  adoptivEltern: TFamilienblattAdoptivEltern;
  adoptivKinder: TFamilienblattAdoptivPersonen;
  familienblattKopf: TFamilienblattPersonKopf;
  familienblattLeben: TFamilienblattLebensdaten;
  familienblattZusatz: TFamilienblattPersonZusatz;
  verwandtenKopf: TFamilienblattVerwandtenKopf;
  verwandtenPartner: TFamilienblattEhepartner;
  familienblattQuellen: TEheQuellen;
  eheText, eheNummer, eheDatum: string;
  sortierteEhen: TStringList;

  procedure PruefeSprungzeile(ANummer: Integer; const ABeschreibung: string);
  var
    r: Integer;
  begin
    r := 1;
    while (r < Form1.BearbeitenFrame.grdListe.RowCount) and
      (Form1.BearbeitenFrame.grdListe.Cells[0, r] <> IntToStr(ANummer)) do
      Inc(r);
    Check(r < Form1.BearbeitenFrame.grdListe.RowCount, ABeschreibung + ': Zeile');
    Form1.BearbeitenFrame.grdListe.Cells[0, r] := 'Anzeigetext';
    Form1.BearbeitenFrame.grdListe.Row := r;
    Form1.StringGrid5DblClick(nil);
    CheckEquals(ANummer, DataModule2.tblPersonenNummer.AsInteger,
      ABeschreibung + ': gespeichertes Sprungziel');
  end;

  function FindeTestverbindung(AVon, ANach: Integer): Boolean;
  begin
    DataModule2.tblEhen4.IndexName := 'num';
    Result := DataModule2.tblEhen4.FindKey([AVon]);
    while Result and (DataModule2.tblEhen4Nummer.AsInteger = AVon) do
    begin
      if DataModule2.tblEhen4Epnum.AsInteger = ANach then Exit;
      DataModule2.tblEhen4.Next;
      if DataModule2.tblEhen4.Eof then Break;
    end;
    Result := False;
  end;
begin
  Check(SetupFehler = '', 'Golden-Setup');
  pfad := ExcludeTrailingPathDelimiter(NeuerGoldenOrdner(
    IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
    'AHN_NachListe_' + IntToStr(GetCurrentProcessId) + '_'));
  namen := TStringList.Create;
  manifestVorher := OrdnerManifest(TempDatenPfad);
  automation := TSpitzDialogAutomation.Create(nil);
  menueAutomation := TAncestorDialogAutomation.Create(nil);
  menueAutomation.FTimer.Enabled := False;
  ausgabeSperre := TAusgabeTabellenSperre.Create;
  altVorOeffnen := DataModule2.tblAusgabeZeilen.BeforeOpen;
  altWeitereOeffnen := DataModule2.tblWeiterePersonen.BeforeOpen;
  altNummernOeffnen := DataModule2.tblNummernZusaetze.BeforeOpen;
  altDialog := Form19;
  alterModus := gModus;
  alterFilter := gJahresFilter;
  alteNamen := gSortierteNamen;
  alteOrte := gSortierteKekZeilen;
  altePerson := DataModule2.tblPersonenNummer.AsInteger;
  altAusgabeIndex := DataModule2.tblAusgabeZeilen.IndexName;
  altHausFilter6 := DataModule2.tblPersonen6.Filter;
  hausGefiltert6 := DataModule2.tblPersonen6.Filtered;
  alterPersonenfilter7 := DataModule2.tblPersonen7.Filter;
  vorherGefiltert7 := DataModule2.tblPersonen7.Filtered;
  gesichert := False;
  Form19 := nil;
  try
    SichereListenArbeitsfamilien(TempDatenPfad, pfad, namen);
    SichereListenArbeitsfamilien(TempDatenPfad, pfad, namen, True);
    gesichert := True;
    DataModule2.tblPersonen7.Open;
    DataModule2.tblPersonen7.IndexName := '';
    for i := 1 to 8 do
    begin
      Check(not DataModule2.tblPersonen7.FindKey([Basis + i]));
      DataModule2.tblPersonen7.Append;
      DataModule2.tblPersonen7Nummer.AsInteger := Basis + i;
      DataModule2.tblPersonen7Name.AsString := 'NachTest' + IntToStr(i);
      if (i = 3) or (i = 6) then
        DataModule2.tblPersonen7Geschlecht.AsString := 'W'
      else
        DataModule2.tblPersonen7Geschlecht.AsString := 'M';
      if (i = 2) or (i = 3) then
        DataModule2.tblPersonen7Vater.AsInteger := Basis + 1;
      if i = 4 then DataModule2.tblPersonen7Vater.AsInteger := Basis + 2;
      if i = 7 then
      begin
        DataModule2.tblPersonen7Vater.AsInteger := Basis + 2;
        DataModule2.tblPersonen7Mutter.AsInteger := Basis + 3;
      end;
      if i = 1 then
      begin
        DataModule2.tblPersonen7Gebjahr.AsString := '1890';
        DataModule2.tblPersonen7Beruf.AsString := 'Testberuf';
        DataModule2.tblPersonen7IDNR.AsString := 'T-1';
        DataModule2.tblPersonen7Kommentar.AsString :=
          '!Titel: Listentitel'#13#10'!UID: listen-uid'#13#10 +
          '!Letzte Aenderung: 2001-02-03 04:05:06'#13#10 +
          '!GEDCOM SOURCE: listengeheim'#13#10'\!Ein Testkommentar';
        DataModule2.tblPersonen7Quelle.AsString := 'Personenquelle';
        DataModule2.tblPersonen7Hausname.AsString := 'Testhof';
      end;
      if (i = 2) or (i = 3) then
        DataModule2.tblPersonen7Gebjahr.AsString := '1895';
      if (i = 4) or (i = 7) then
        DataModule2.tblPersonen7Gebjahr.AsString := '1910';
      if i = 6 then DataModule2.tblPersonen7Gebjahr.AsString := '1880';
      DataModule2.tblPersonen7Taufjahr.AsString :=
        DataModule2.tblPersonen7Gebjahr.AsString;
      DataModule2.tblPersonen7.Post;
    end;
    DataModule2.tblEhen4.Open;
    DataModule2.tblEhen4.IndexName := 'num';
    for i := 1 to 2 do
    begin
      DataModule2.tblEhen4.Append;
      DataModule2.tblEhen4Nummer.AsInteger := Basis + 1;
      if i = 1 then
      begin
        DataModule2.tblEhen4Epnum.AsInteger := Basis + 6;
        DataModule2.tblEhen4Verbind.AsString := 'Ehes';
        DataModule2.tblEhen4Hjahr.AsString := '1910';
        DataModule2.tblEhen4Trauz.AsString := 'Testzeuge';
        DataModule2.tblEhen4Hqu.AsString := 'Ehequelle';
      end
      else
      begin
        DataModule2.tblEhen4Epnum.AsInteger := Basis + 8;
        DataModule2.tblEhen4Verbind.AsString := 'andere';
      end;
      DataModule2.tblEhen4.Post;
    end;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    reserveOffen := DataModule2.tblNummernReserve.Active;
    excelEhenOffen := DataModule2.tblEhen.Active;
    try
      vorher := -1;
      DataModule2.PositionierePersonenNachImport(vorher);
      CheckEquals(Basis + 8, vorher, 'Hoechste importierte Personennummer');
      Check(DataModule2.tblPersonen.Bof, 'Personenlauf steht wieder am Anfang');
      DataModule2.OeffneNachDOSImport;
      Check(DataModule2.tblNummernReserve.Active, 'DOS: Nummernreserve offen');
      Check(DataModule2.tblEhen.Active, 'DOS: Ehen offen');
      DataModule2.OeffneEhenNachOSImport;
      Check(DataModule2.tblEhen.Active, 'OS: Ehen erneut offen');
    finally
      if not reserveOffen then DataModule2.tblNummernReserve.Close;
      if not excelEhenOffen then DataModule2.tblEhen.Close;
      DataModule2.tblPersonen.FindKey([Basis + 1]);
    end;
    altExcelFilter := DataModule2.tblPersonen.Filter;
    excelGefiltert := DataModule2.tblPersonen.Filtered;
    try
      Check(DataModule2.tblPersonen7.FindKey([Basis + 5]));
      DataModule2.tblPersonen7.Edit;
      DataModule2.tblPersonen7Name.AsString := 'A,B,C';
      DataModule2.tblPersonen7Vornamen.AsString := ',Vorname';
      DataModule2.tblPersonen7.Post;
      Check(DataModule2.tblPersonen7.FindKey([Basis + 8]));
      DataModule2.tblPersonen7.Edit;
      DataModule2.tblPersonen7Vornamen.AsString := 'Ende,';
      DataModule2.tblPersonen7.Post;
      DataModule2.tblPersonen.Refresh;
      DataModule2.tblPersonen.Filtered := False;
      DataModule2.tblPersonen.Filter := 'Nummer >= ' + IntToStr(Basis + 5) +
        ' AND Nummer <= ' + IntToStr(Basis + 8);
      DataModule2.tblPersonen.Filtered := True;
      CheckEquals(3, DataModule2.ErsetzeNamenskommas(ErsetzeErstesNamenskomma),
        'Jedes geaenderte Feld wird einmal gezaehlt');
      Check(DataModule2.tblPersonen.Eof, 'Namenslauf endet hinter letztem Datensatz');
      Check(DataModule2.tblPersonen.FindKey([Basis + 5]));
      CheckEquals('A B,C', DataModule2.tblPersonenName.AsString);
      CheckEquals(' Vorname', DataModule2.tblPersonenVornamen.AsString);
      Check(DataModule2.tblPersonen.FindKey([Basis + 8]));
      CheckEquals('Ende', TrimRight(DataModule2.tblPersonenVornamen.AsString));
      CheckEquals(1, DataModule2.ErsetzeNamenskommas(ProbeNamenskomma));
      Check(DataModule2.tblPersonen.FindKey([Basis + 5]));
      CheckEquals('PROBE', DataModule2.tblPersonenName.AsString);
    finally
      DataModule2.tblPersonen.Filtered := False;
      DataModule2.tblPersonen.Filter := altExcelFilter;
      DataModule2.tblPersonen.Filtered := excelGefiltert;
      DataModule2.tblPersonen7.FindKey([Basis + 5]);
      DataModule2.tblPersonen7.Edit;
      DataModule2.tblPersonen7Name.AsString := 'NachTest5';
      DataModule2.tblPersonen7Vornamen.Clear;
      DataModule2.tblPersonen7.Post;
      DataModule2.tblPersonen7.FindKey([Basis + 8]);
      DataModule2.tblPersonen7.Edit;
      DataModule2.tblPersonen7Vornamen.Clear;
      DataModule2.tblPersonen7.Post;
      DataModule2.tblPersonen.Refresh;
    end;
    Check(DataModule2.tblPersonen.FindKey([Basis + 1]));
    familienblattKopf := DataModule2.LeseFamilienblattPersonKopf;
    CheckEquals('NachTest1', familienblattKopf.Name);
    CheckEquals('T-1', familienblattKopf.ID);
    CheckEquals('Testberuf', familienblattKopf.Beruf);
    CheckEquals('Testhof', familienblattKopf.Hausname);
    CheckEquals('1890', familienblattKopf.Geburtsjahr);
    familienblattLeben := DataModule2.LeseFamilienblattLebensdaten;
    CheckEquals('1890', familienblattLeben.Gebjahr);
    CheckEquals('1890', familienblattLeben.Taufjahr);
    familienblattZusatz := DataModule2.LeseFamilienblattPersonZusatz;
    CheckEquals('Personenquelle', familienblattZusatz.Quelle);
    Check(Pos('listen-uid', DataModule2.LeseFamilienblattKommentar) > 0);
    namensTestKommentar := DataModule2.tblPersonenKommentar.AsString;
    try
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenGebjahr.AsString := '1890';
      DataModule2.tblPersonenGebmonat.AsString := '03';
      DataModule2.tblPersonenGebtag.AsString := '04';
      DataModule2.tblPersonenTaufjahr.AsString := '1891';
      DataModule2.tblPersonenTaufmonat.AsString := '05';
      DataModule2.tblPersonenTauftag.AsString := '06';
      DataModule2.tblPersonen.Post;
      DataModule2.AktualisiereDetailsIndexdatum(DataModule2.tblPersonen);
      CheckEquals('1890', DataModule2.tblPersonenIndj.AsString);
      CheckEquals('03', DataModule2.tblPersonenIndm.AsString);
      CheckEquals('04', DataModule2.tblPersonenIndt.AsString);
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenGebjahr.Clear;
      DataModule2.tblPersonen.Post;
      DataModule2.AktualisiereDetailsIndexdatum(DataModule2.tblPersonen);
      CheckEquals('1891', DataModule2.tblPersonenIndj.AsString);
      CheckEquals('05', DataModule2.tblPersonenIndm.AsString);
      CheckEquals('06', DataModule2.tblPersonenIndt.AsString);
    finally
      DataModule2.BeginnePersonenLadevorgang;
      try
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenGebjahr.AsString := '1890';
        DataModule2.tblPersonenGebmonat.Clear;
        DataModule2.tblPersonenGebtag.Clear;
        DataModule2.tblPersonenTaufjahr.AsString := '1890';
        DataModule2.tblPersonenTaufmonat.Clear;
        DataModule2.tblPersonenTauftag.Clear;
        DataModule2.tblPersonenIndj.Clear;
        DataModule2.tblPersonenIndm.Clear;
        DataModule2.tblPersonenIndt.Clear;
        DataModule2.tblPersonenKommentar.AsString := namensTestKommentar;
        DataModule2.tblPersonen.Post;
      finally
        DataModule2.BeendePersonenLadevorgang;
      end;
    end;
    nachnamenOffen := DataModule2.tblNachnamen.Active;
    excelEhenOffen := DataModule2.tblEhen.Active;
    altNachnamenIndex := DataModule2.tblNachnamen.IndexName;
    nameEingefuegt := False;
    namensTestKommentar := DataModule2.tblPersonenKommentar.AsString;
    try
      DataModule2.BereiteNamenseingabeVor;
      DataModule2.tblNachnamen.IndexName := '';
      Check(not DataModule2.tblNachnamen.FindKey(['ZZNachTest930001']),
        'Testnachname ist neu');
      DataModule2.SpeichereEingegebenenNachnamen('ZZNachTest930001');
      nameEingefuegt := True;
      CheckEquals('ZZNachTest930001', DataModule2.tblPersonenName.AsString);
      Check(DataModule2.tblNachnamen.FindKey(['ZZNachTest930001']),
        'Neu eingegebener Nachname ist vorhanden');
      vorher := DataModule2.tblNachnamen.RecordCount;
      DataModule2.SpeichereEingegebenenNachnamen('ZZNachTest930001');
      CheckEquals(vorher, DataModule2.tblNachnamen.RecordCount,
        'Bekannter Nachname wird nicht doppelt angelegt');
    finally
      DataModule2.BeginnePersonenLadevorgang;
      try
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenName.AsString := 'NachTest1';
        DataModule2.tblPersonenKommentar.AsString := namensTestKommentar;
        DataModule2.tblPersonen.Post;
      finally
        DataModule2.BeendePersonenLadevorgang;
      end;
      if nameEingefuegt and DataModule2.tblNachnamen.FindKey(['ZZNachTest930001']) then
        DataModule2.tblNachnamen.Delete;
      DataModule2.tblNachnamen.IndexName := altNachnamenIndex;
      if not nachnamenOffen then DataModule2.tblNachnamen.Close;
      if not excelEhenOffen then DataModule2.tblEhen.Close;
    end;
    ortsdateiOffen := DataModule2.tblOrte.Active;
    altOrteIndex := DataModule2.tblOrte.IndexName;
    try
      Check(not DataModule2.PositioniereOrtsdatei(''), 'Leerer Ortsname');
      Check(not DataModule2.tblOrte.IsEmpty, 'Ortsliste fuer Test vorhanden');
      ortsname := DataModule2.tblOrteOrt.AsString;
      Check(DataModule2.PositioniereOrtsdatei(ortsname), 'Vorhandener Ort');
      CheckEquals(ortsname, DataModule2.tblOrteOrt.AsString);
      Check(not DataModule2.PositioniereOrtsdatei('ZZOrt930001'), 'Unbekannter Ort');
      DataModule2.BereiteFamilienblattOrtVor(foaGeburt, '');
      CheckEquals('', DataModule2.tblOrte.IndexName);
      DataModule2.BereiteFamilienblattOrtVor(foaTaufe, ortsname);
      CheckEquals(ortsname, DataModule2.tblOrteOrt.AsString);
      DataModule2.BereiteFamilienblattOrtVor(foaTod, ortsname);
      CheckEquals(ortsname, DataModule2.tblOrteOrt.AsString);
      DataModule2.BereiteFamilienblattOrtVor(foaBestattung, ortsname);
      CheckEquals(ortsname, DataModule2.tblOrteOrt.AsString);
    finally
      DataModule2.tblOrte.IndexName := altOrteIndex;
      if not ortsdateiOffen then DataModule2.tblOrte.Close;
    end;
    CheckEquals(Basis + 1, DataModule2.tblPersonenNummer.AsInteger,
      'Person nach Namen- und Ortspruefung');
    CheckEquals('NachTest1', DataModule2.tblPersonenName.AsString,
      'Personenname nach Namen- und Ortspruefung');
    Check(DataModule2.FindePerson(Basis + 2, True), 'Personensprung gefunden');
    CheckEquals(Basis + 2, DataModule2.tblPersonenNummer.AsInteger);
    Check(not DataModule2.FindePerson(Basis + 999, True), 'Unbekannter Personensprung');
    Check(DataModule2.FindePerson(Basis + 1, False), 'Sprung mit bestehendem Index');
    partner5Offen := DataModule2.tblPersonen5.Active;
    partner5Gefiltert := DataModule2.tblPersonen5.Filtered;
    altPartnerIndex5 := DataModule2.tblPersonen5.IndexName;
    altPartnerFilter5 := DataModule2.tblPersonen5.Filter;
    try
      DataModule2.BereiteKindPartnerSucheVor;
      DataModule2.tblPersonen5.Filtered := False;
      Check(DataModule2.LeseKindPartnerNamen(Basis + 6, suchname, suchvorname),
        'Partner fuer Kindersuche gefunden');
      CheckEquals('NachTest6', suchname);
      CheckEquals('', suchvorname);
      Check(not DataModule2.LeseKindPartnerNamen(Basis + 999, suchname, suchvorname),
        'Unbekannter Partner fuer Kindersuche');
      DataModule2.LeseAktuellenPersonennamen(suchname, suchvorname);
      CheckEquals('NachTest1', suchname);
    finally
      DataModule2.tblPersonen5.Filtered := False;
      DataModule2.tblPersonen5.Filter := altPartnerFilter5;
      DataModule2.tblPersonen5.Filtered := partner5Gefiltert;
      DataModule2.tblPersonen5.IndexName := altPartnerIndex5;
      if not partner5Offen then DataModule2.tblPersonen5.Close;
    end;
    altExcelFilter := DataModule2.tblPersonen.Filter;
    excelGefiltert := DataModule2.tblPersonen.Filtered;
    alterPersonenfilter := DataModule2.tblPersonen6.Filter;
    vorherGefiltert := DataModule2.tblPersonen6.Filtered;
    excelPersonenOffen := DataModule2.tblPersonen6.Active;
    try
      DataModule2.tblPersonen.Filtered := False;
      DataModule2.tblPersonen6.Open;
      DataModule2.tblPersonen6.Filtered := False;
      Check(DataModule2.SucheHausnamen(' Testhof '), 'Hausname wird getrimmt gesucht');
      CheckEquals(Basis + 1, DataModule2.tblPersonenNummer.AsInteger);
      Check(not DataModule2.SucheHausnamen('Nichtvorhanden930000'));
      DataModule2.PositionierePerson(Basis + 1);
      CheckEquals(Basis + 1, DataModule2.tblPersonenNummer.AsInteger);
      DataModule2.SetzeHausnamenfilter('Testhof');
      Check(DataModule2.tblPersonen.Filtered and DataModule2.tblPersonen6.Filtered,
        'Hausnamenfilter auf beiden Tabellen aktiv');
      CheckEquals(1, DataModule2.tblPersonen.RecordCount);
      CheckEquals(1, DataModule2.tblPersonen6.RecordCount);
      CheckEquals(Basis + 1, DataModule2.tblPersonenNummer.AsInteger);
      verwandtenKopf := DataModule2.LeseFamilienblattVerwandtenKopf;
      CheckEquals(Basis + 1, verwandtenKopf.Nummer);
      CheckEquals('NachTest1', verwandtenKopf.Name);
      CheckEquals('T-1', verwandtenKopf.ID);
      CheckEquals('Personenquelle', verwandtenKopf.Quelle);
      CheckEquals('Testberuf', verwandtenKopf.Beruf);
      CheckEquals('Testhof', verwandtenKopf.Hausname);
      Check(Pos('listen-uid', DataModule2.LeseFamilienblattVerwandtenKommentar) > 0);
      familienblattLeben := DataModule2.LeseFamilienblattVerwandtenLeben;
      CheckEquals('1890', familienblattLeben.Gebjahr);
      CheckEquals('1890', familienblattLeben.Taufjahr);
    finally
      DataModule2.tblPersonen.Filtered := False;
      DataModule2.tblPersonen.Filter := altExcelFilter;
      DataModule2.tblPersonen.Filtered := excelGefiltert;
      DataModule2.tblPersonen6.Filtered := False;
      DataModule2.tblPersonen6.Filter := altHausFilter6;
      DataModule2.tblPersonen6.Filtered := hausGefiltert6;
      if not excelPersonenOffen then DataModule2.tblPersonen6.Close;
      DataModule2.tblPersonen.FindKey([Basis + 1]);
    end;
    partner6Offen := DataModule2.tblPersonen6.Active;
    partner7Offen := DataModule2.tblPersonen7.Active;
    partnerEheOffen := DataModule2.tblEhen3.Active;
    partner6Gefiltert := DataModule2.tblPersonen6.Filtered;
    partner7Gefiltert := DataModule2.tblPersonen7.Filtered;
    altPartnerFilter6 := DataModule2.tblPersonen6.Filter;
    altPartnerFilter7 := DataModule2.tblPersonen7.Filter;
    altPartnerIndex6 := DataModule2.tblPersonen6.IndexName;
    altPartnerIndex7 := DataModule2.tblPersonen7.IndexName;
    altPartnerIndexEhe := DataModule2.tblEhen3.IndexName;
    altPartnerMasterFeld := DataModule2.tblEhen3.MasterFields;
    altPartnerMaster := DataModule2.tblEhen3.MasterSource;
    partnerProbe := TPartnersucheTest.Create;
    nameEingefuegt := False;
    try
      DataModule2.tblPersonen6.Open;
      DataModule2.tblPersonen7.Open;
      DataModule2.tblPersonen6.Filtered := False;
      DataModule2.tblPersonen7.Filtered := False;
      DataModule2.tblPersonen7.IndexName := '';
      Check(DataModule2.tblPersonen7.FindKey([Basis + 6]), 'Partner fuer Suchtest');
      DataModule2.tblPersonen7.Edit;
      DataModule2.tblPersonen7Vornamen.AsString := 'Anna';
      DataModule2.tblPersonen7.Post;
      nameEingefuegt := True;
      DataModule2.BereitePartnersucheVor;
      DataModule2.DurchlaufePartnersuche('nachtest1', 'ann', partnerProbe.Empfangen,
        PartnersucheMann, PartnersucheVorname);
      CheckEquals(1, partnerProbe.Anzahl, 'Partnersuche findet passenden Vornamen');
      CheckEquals(Basis + 6, partnerProbe.Letzte.Nummer);
      CheckEquals('NachTest6', partnerProbe.Letzte.Name);
      CheckEquals('Anna', partnerProbe.Letzte.Vornamen);
      CheckEquals('1880', partnerProbe.Letzte.Gebjahr);
      CheckEquals('Ehes', partnerProbe.Letzte.Verbindung);
      CheckEquals('1910', partnerProbe.Letzte.HJahr);
      DataModule2.DurchlaufePartnersuche('nachtest1', 'fehlt', partnerProbe.Empfangen,
        PartnersucheMann, PartnersucheVorname);
      CheckEquals(1, partnerProbe.Anzahl, 'Unpassender Vorname erzeugt keinen Treffer');
      DataModule2.DurchlaufePartnersuche('nachtest1', 'ann', partnerProbe.Empfangen,
        KeinPartnersucheMann, PartnersucheVorname);
      DataModule2.DurchlaufePartnersuche('nachtest1', 'ann', partnerProbe.Empfangen,
        PartnersucheMann, KeinPartnersucheVorname);
      CheckEquals(1, partnerProbe.Anzahl, 'Die uebergebenen Suchregeln entscheiden');
      DataModule2.SchliessePartnersucheAb(Basis + 1);
      Check(DataModule2.tblEhen3.MasterSource = nil, 'Partnersuche loest Masterbindung');
      CheckEquals(Basis + 1, DataModule2.tblPersonenNummer.AsInteger,
        'Partnersuche stellt Person wieder her');
    finally
      DataModule2.tblEhen3.MasterSource := nil;
      DataModule2.tblEhen3.MasterFields := altPartnerMasterFeld;
      DataModule2.tblEhen3.IndexName := altPartnerIndexEhe;
      DataModule2.tblEhen3.MasterSource := altPartnerMaster;
      if not partnerEheOffen then DataModule2.tblEhen3.Close;
      if nameEingefuegt then
      begin
        DataModule2.tblPersonen7.IndexName := '';
        DataModule2.tblPersonen7.FindKey([Basis + 6]);
        DataModule2.tblPersonen7.Edit;
        DataModule2.tblPersonen7Vornamen.Clear;
        DataModule2.tblPersonen7.Post;
      end;
      DataModule2.tblPersonen6.Filtered := False;
      DataModule2.tblPersonen6.Filter := altPartnerFilter6;
      DataModule2.tblPersonen6.Filtered := partner6Gefiltert;
      DataModule2.tblPersonen6.IndexName := altPartnerIndex6;
      DataModule2.tblPersonen7.Filtered := False;
      DataModule2.tblPersonen7.Filter := altPartnerFilter7;
      DataModule2.tblPersonen7.Filtered := partner7Gefiltert;
      DataModule2.tblPersonen7.IndexName := altPartnerIndex7;
      if not partner6Offen then DataModule2.tblPersonen6.Close;
      if not partner7Offen then DataModule2.tblPersonen7.Close;
      DataModule2.tblPersonen.IndexName := '';
      DataModule2.tblPersonen.FindKey([Basis + 1]);
      partnerProbe.Free;
    end;
    DataModule2.tblEhen.First;
    Check(not DataModule2.tblEhen.Eof, 'Ehe fuer Speichertest');
    Check(DataModule2.PositioniereEheFuerPartner(
      DataModule2.tblEhen, Basis + 6, familienblattQuellen),
      'Familienblatt-Ehe gefunden');
    familienblattEhe := DataModule2.LeseFamilienblattEhe;
    CheckEquals('Ehes', familienblattEhe.Verbindung);
    CheckEquals('1910', familienblattEhe.HJahr);
    CheckEquals('Testzeuge', familienblattEhe.HTrauzeugen);
    CheckEquals('Ehequelle', familienblattEhe.HQuelle);
    altEndeID := DataModule2.tblPersonenIDNR.AsString;
    altEndeTrauzeuge := DataModule2.tblEhenTrauz.AsString;
    altEndeKommentar := DataModule2.tblPersonenKommentar.AsString;
    try
      DataModule2.BeginneBearbeitungsmodus;
      Check(DataModule2.tblPersonen.State = dsEdit, 'Person in Bearbeitung');
      Check(DataModule2.tblEhen.State = dsEdit, 'Ehe in Bearbeitung');
      DataModule2.tblPersonenIDNR.AsString := 'T-Save';
      DataModule2.tblEhenTrauz.AsString := 'T-Save';
      Check(DataModule2.SpeichereVorProgrammende, 'Person fuer Sicherung vorhanden');
      Check(DataModule2.tblPersonen.State = dsBrowse, 'Person gespeichert');
      Check(DataModule2.tblEhen.State = dsBrowse, 'Ehe gespeichert');
      CheckEquals('T-Save', DataModule2.tblPersonenIDNR.AsString);
      CheckEquals('T-Save', DataModule2.tblEhenTrauz.AsString);
    finally
      if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then DataModule2.tblPersonen.Cancel;
      if DataModule2.tblEhen.State in [dsEdit, dsInsert] then DataModule2.tblEhen.Cancel;
      DataModule2.BeginnePersonenLadevorgang;
      try
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenIDNR.AsString := altEndeID;
        DataModule2.tblPersonenKommentar.AsString := altEndeKommentar;
        DataModule2.tblPersonen.Post;
      finally
        DataModule2.BeendePersonenLadevorgang;
      end;
      DataModule2.tblEhen.Edit;
      DataModule2.tblEhenTrauz.AsString := altEndeTrauzeuge;
      DataModule2.tblEhen.Post;
    end;
    reserveOffen := DataModule2.tblNummernReserve.Active;
    altReserveIndex := DataModule2.tblNummernReserve.IndexName;
    loeschTestFreigegeben := False;
    try
      DataModule2.tblPersonen7.IndexName := '';
      DataModule2.tblNummernReserve.Open;
      DataModule2.tblNummernReserve.IndexName := '';
      for i := 9 to 12 do
      begin
        Check(not DataModule2.tblPersonen7.FindKey([Basis + i]), 'Loesch-Testperson ist neu');
        Check(not DataModule2.tblNummernReserve.FindKey([Basis + i]), 'Nummer nicht reserviert');
      end;
      loeschTestFreigegeben := True;
      for i := 9 to 12 do
      begin
        DataModule2.tblPersonen7.Append;
        DataModule2.tblPersonen7Nummer.AsInteger := Basis + i;
        DataModule2.tblPersonen7Name.AsString := 'LoeschTest' + IntToStr(i);
        if i = 9 then DataModule2.tblPersonen7Geschlecht.AsString := 'M';
        if i = 11 then DataModule2.tblPersonen7Geschlecht.AsString := 'W';
        if i = 10 then DataModule2.tblPersonen7Vater.AsInteger := Basis + 9;
        if i = 12 then DataModule2.tblPersonen7Mutter.AsInteger := Basis + 11;
        DataModule2.tblPersonen7.Post;
      end;
      DataModule2.tblEhen4.Append;
      DataModule2.tblEhen4Nummer.AsInteger := Basis + 9;
      DataModule2.tblEhen4Epnum.AsInteger := Basis + 8;
      DataModule2.tblEhen4.Post;
      DataModule2.tblEhen4.Append;
      DataModule2.tblEhen4Nummer.AsInteger := Basis + 8;
      DataModule2.tblEhen4Epnum.AsInteger := Basis + 9;
      DataModule2.tblEhen4.Post;
      DataModule2.tblPersonen.Refresh;
      DataModule2.tblPersonen.IndexName := '';
      Check(DataModule2.tblPersonen.FindKey([Basis + 9]));
      DataModule2.LoeschePersonMitBeziehungen(Basis + 9, 'M');
      DataModule2.tblPersonen7.Refresh;
      Check(not DataModule2.tblPersonen7.FindKey([Basis + 9]), 'Person geloescht');
      Check(DataModule2.tblPersonen7.FindKey([Basis + 10]), 'Kind bleibt erhalten');
      CheckEquals(0, DataModule2.tblPersonen7Vater.AsInteger, 'Vaterverweis entfernt');
      DataModule2.tblEhen4.Refresh;
      Check(not FindeTestverbindung(Basis + 9, Basis + 8), 'Ehe entfernt');
      Check(not FindeTestverbindung(Basis + 8, Basis + 9), 'Rueckehe entfernt');
      Check(DataModule2.tblNummernReserve.FindKey([Basis + 9]), 'Nummer reserviert');
      Check(DataModule2.tblPersonen.FindKey([Basis + 11]));
      DataModule2.LoeschePersonMitBeziehungen(Basis + 11, 'W');
      DataModule2.AktualisierePersonenNachLoeschung;
      Check(not DataModule2.tblPersonen7.FindKey([Basis + 11]), 'Mutter geloescht');
      Check(DataModule2.tblPersonen7.FindKey([Basis + 12]), 'Kind der Mutter bleibt erhalten');
      CheckEquals(0, DataModule2.tblPersonen7Mutter.AsInteger, 'Mutterverweis entfernt');
      Check(DataModule2.tblNummernReserve.FindKey([Basis + 11]), 'Mutter-Nummer reserviert');
    finally
      if loeschTestFreigegeben then
      begin
        DataModule2.tblPersonen7.IndexName := '';
        for i := 9 to 12 do
          if DataModule2.tblPersonen7.FindKey([Basis + i]) then DataModule2.tblPersonen7.Delete;
        if FindeTestverbindung(Basis + 9, Basis + 8) then DataModule2.tblEhen4.Delete;
        if FindeTestverbindung(Basis + 8, Basis + 9) then DataModule2.tblEhen4.Delete;
        DataModule2.tblNummernReserve.IndexName := '';
        if DataModule2.tblNummernReserve.FindKey([Basis + 9]) then DataModule2.tblNummernReserve.Delete;
        if DataModule2.tblNummernReserve.FindKey([Basis + 11]) then DataModule2.tblNummernReserve.Delete;
      end;
      DataModule2.tblNummernReserve.IndexName := altReserveIndex;
      if not reserveOffen then DataModule2.tblNummernReserve.Close;
      DataModule2.tblPersonen.IndexName := '';
      DataModule2.tblPersonen.FindKey([Basis + 1]);
    end;
    try
      DataModule2.EntferneBiologischeEltern(Basis + 999);
      DataModule2.EntferneBiologischeEltern(Basis + 7);
      DataModule2.tblPersonen7.Refresh;
      Check(DataModule2.tblPersonen7.FindKey([Basis + 7]), 'Kind nach Entfernen');
      CheckEquals(0, DataModule2.tblPersonen7Vater.AsInteger);
      CheckEquals(0, DataModule2.tblPersonen7Mutter.AsInteger);
    finally
      DataModule2.tblPersonen7.FindKey([Basis + 7]);
      DataModule2.tblPersonen7.Edit;
      DataModule2.tblPersonen7Vater.AsInteger := Basis + 2;
      DataModule2.tblPersonen7Mutter.AsInteger := Basis + 3;
      DataModule2.tblPersonen7.Post;
    end;
    DataModule2.tblPersonen.IndexName := '';
    Check(not DataModule2.tblPersonen.FindKey([Basis + 99]));
    Check(not DataModule2.tblPersonen.FindKey([Basis + 100]));
    try
      DataModule2.tblPersonen.Append;
      DataModule2.tblPersonenNummer.AsInteger := Basis + 99;
      DataModule2.tblPersonenName.AsString := 'Testname';
      DataModule2.tblPersonen.Post;
      Check(not DataModule2.EntferneNamenlosenDetailsDatensatz(DataModule2.tblPersonen));
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenName.Clear;
      DataModule2.tblPersonenVornamen.AsString := 'Vorname';
      DataModule2.tblPersonen.Post;
      Check(not DataModule2.EntferneNamenlosenDetailsDatensatz(DataModule2.tblPersonen));
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenName.AsString := ' ';
      DataModule2.tblPersonenVornamen.AsString := ' ';
      DataModule2.tblPersonen.Post;
      Check(not DataModule2.EntferneNamenlosenDetailsDatensatz(DataModule2.tblPersonen),
        'Gespeicherte namenlose Person bleibt erhalten');
      Check(DataModule2.tblPersonen.FindKey([Basis + 99]));
      DataModule2.tblPersonen.Edit;
      Check(DataModule2.SpeicherePersonensatz(vorher));
      CheckEquals(0, vorher);
      Check(DataModule2.tblPersonen.FindKey([Basis + 99]),
        'Auch der Navigator loescht keine gespeicherte namenlose Person');
      DataModule2.tblPersonen.Append;
      DataModule2.tblPersonenNummer.AsInteger := Basis + 100;
      Check(DataModule2.EntferneNamenlosenDetailsDatensatz(DataModule2.tblPersonen),
        'Leere Neuanlage wird verworfen');
      Check(not DataModule2.tblPersonen.FindKey([Basis + 100]));
      DataModule2.tblPersonen.Append;
      DataModule2.tblPersonenNummer.AsInteger := Basis + 100;
      Check(DataModule2.SpeicherePersonensatz(vorher));
      Check(not DataModule2.tblPersonen.FindKey([Basis + 100]),
        'Auch der Navigator verwirft eine leere Neuanlage');
    finally
      if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
        DataModule2.tblPersonen.Cancel;
      if DataModule2.tblPersonen.FindKey([Basis + 99]) then
        DataModule2.tblPersonen.Delete;
      if DataModule2.tblPersonen.FindKey([Basis + 100]) then
        DataModule2.tblPersonen.Delete;
      DataModule2.tblPersonen.FindKey([Basis + 1]);
    end;
    nachnamenOffen := DataModule2.tblNachnamen.Active;
    Check(not DataModule2.tblPersonen.FindKey([Basis + 99]));
    try
      DataModule2.tblPersonen.Append;
      DataModule2.tblPersonenNummer.AsInteger := Basis + 99;
      DataModule2.tblPersonenName.AsString := 'Testname';
      DataModule2.BereiteElternEinfuegenVor;
      Check(DataModule2.tblNachnamen.Active);
      Check(DataModule2.tblPersonen.State = dsBrowse);
      Check(DataModule2.tblPersonen.FindKey([Basis + 99]));
      CheckEquals('Testname', DataModule2.tblPersonenName.AsString);
      DataModule2.tblPersonen.Delete;
      vorher := DataModule2.tblPersonen.RecordCount;
      DataModule2.tblPersonen.Append;
      DataModule2.BereiteElternEinfuegenVor;
      Check(DataModule2.tblPersonen.State = dsBrowse);
      CheckEquals(vorher, DataModule2.tblPersonen.RecordCount);
    finally
      if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
        DataModule2.tblPersonen.Cancel;
      if DataModule2.tblPersonen.FindKey([Basis + 99]) then
        DataModule2.tblPersonen.Delete;
      if not nachnamenOffen then DataModule2.tblNachnamen.Close;
      DataModule2.tblPersonen.FindKey([Basis + 1]);
    end;
    eltern2Offen := DataModule2.tblPersonen2.Active;
    eltern6Offen := DataModule2.tblPersonen6.Active;
    altRollenText := Form1.DetailsFrame.lblKindvon.Caption;
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([Basis + 7]));
    namensTestKommentar := DataModule2.tblPersonenKommentar.AsString;
    try
      DataModule2.tblPersonen2.Open;
      DataModule2.tblPersonen6.Open;
      Form1.DetailsFrame.lblKindvon.Caption := 'Vater von';
      DataModule2.UebernehmeDetailsElternteil(DataModule2.tblPersonen,
        Basis + 7, Basis + 1, Form1.DetailsFrame.LeseElternrolle);
      CheckEquals(Basis + 1, DataModule2.tblPersonenVater.AsInteger);
      CheckEquals(Basis + 3, DataModule2.tblPersonenMutter.AsInteger);
      Form1.DetailsFrame.lblKindvon.Caption := 'Mutter von';
      DataModule2.UebernehmeDetailsElternteil(DataModule2.tblPersonen,
        Basis + 7, Basis + 5, Form1.DetailsFrame.LeseElternrolle);
      CheckEquals(Basis + 1, DataModule2.tblPersonenVater.AsInteger);
      CheckEquals(Basis + 5, DataModule2.tblPersonenMutter.AsInteger);
      Form1.DetailsFrame.lblKindvon.Caption := 'unbekannt';
      DataModule2.UebernehmeDetailsElternteil(DataModule2.tblPersonen,
        Basis + 7, Basis + 6, Form1.DetailsFrame.LeseElternrolle);
      CheckEquals(Basis + 1, DataModule2.tblPersonenVater.AsInteger);
      CheckEquals(Basis + 5, DataModule2.tblPersonenMutter.AsInteger);
      DataModule2.PositioniereNachDetails(DataModule2.tblPersonen, Basis + 1);
      CheckEquals(Basis + 1, DataModule2.tblPersonenNummer.AsInteger);
    finally
      DataModule2.PositioniereNachDetails(DataModule2.tblPersonen, Basis + 7);
      DataModule2.BeginnePersonenLadevorgang;
      try
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenVater.AsInteger := Basis + 2;
        DataModule2.tblPersonenMutter.AsInteger := Basis + 3;
        DataModule2.tblPersonenKommentar.AsString := namensTestKommentar;
        DataModule2.tblPersonen.Post;
      finally
        DataModule2.BeendePersonenLadevorgang;
      end;
      Form1.DetailsFrame.lblKindvon.Caption := altRollenText;
      if not eltern2Offen then DataModule2.tblPersonen2.Close;
      if not eltern6Offen then DataModule2.tblPersonen6.Close;
      DataModule2.PositioniereNachDetails(DataModule2.tblPersonen, Basis + 1);
    end;
    adoptionOffen := DataModule2.tblAdoptionen.Active;
    person7Offen := DataModule2.tblPersonen7.Active;
    altAdoptionsindex := DataModule2.tblAdoptionen.IndexName;
    altPerson7Index := DataModule2.tblPersonen7.IndexName;
    altePerson7 := DataModule2.tblPersonen7Nummer.AsInteger;
    adoptionAngelegt := False;
    try
      DataModule2.tblAdoptionen.Open;
      DataModule2.tblAdoptionen.IndexName := '';
      Check(not DataModule2.tblAdoptionen.FindKey([Basis + 7]));
      Check(not DataModule2.LeseFamilienblattAdoption(Basis + 7, adoptivEltern));
      DataModule2.tblAdoptionen.Append;
      DataModule2.tblAdoptionenNummer.AsInteger := Basis + 7;
      DataModule2.tblAdoptionenAv.AsInteger := Basis + 1;
      DataModule2.tblAdoptionenAm.AsInteger := Basis + 3;
      DataModule2.tblAdoptionen.Post;
      adoptionAngelegt := True;
      Check(DataModule2.LeseFamilienblattAdoption(Basis + 7, adoptivEltern));
      Check(adoptivEltern.Vater.Vorhanden);
      CheckEquals('NachTest1', adoptivEltern.Vater.Name);
      CheckEquals('Testberuf', adoptivEltern.Vater.Beruf);
      Check(adoptivEltern.Mutter.Vorhanden);
      CheckEquals('NachTest3', adoptivEltern.Mutter.Name);
      excelPersonenOffen := DataModule2.tblPersonen6.Active;
      altExcelPersonIndex := DataModule2.tblPersonen6.IndexName;
      vorher := 0;
      if excelPersonenOffen and not DataModule2.tblPersonen6.IsEmpty then
        vorher := DataModule2.tblPersonen6Nummer.AsInteger;
      try
        DataModule2.tblPersonen7.IndexName := '';
        Check(DataModule2.tblPersonen7.FindKey([Basis + 7]));
        DataModule2.tblPersonen7.Edit;
        DataModule2.tblPersonen7Kistat.AsString := 'A';
        DataModule2.tblPersonen7.Post;
        DataModule2.tblPersonen6.Open;
        DataModule2.tblPersonen6.IndexName := '';
        Check(DataModule2.tblPersonen6.FindKey([Basis + 7]));
        Check(DataModule2.LeseFamilienblattVerwandtenAdoptiveltern(adoptivEltern));
        Check(adoptivEltern.Vater.Vorhanden and adoptivEltern.Mutter.Vorhanden);
        CheckEquals('NachTest1', adoptivEltern.Vater.Name);
        CheckEquals('NachTest3', adoptivEltern.Mutter.Name);
        Check(DataModule2.tblPersonen6.FindKey([Basis + 1]));
        adoptivKinder := DataModule2.LeseFamilienblattAdoptivkinder;
        CheckEquals(1, Length(adoptivKinder));
        CheckEquals('NachTest7', adoptivKinder[0].Name);
        Check(DataModule2.tblPersonen6.FindKey([Basis + 3]));
        adoptivKinder := DataModule2.LeseFamilienblattAdoptivkinder;
        CheckEquals(1, Length(adoptivKinder));
        CheckEquals('NachTest7', adoptivKinder[0].Name);
        DataModule2.tblAdoptionen.IndexName := '';
        Check(DataModule2.tblAdoptionen.FindKey([Basis + 7]));
        DataModule2.tblAdoptionen.Edit;
        DataModule2.tblAdoptionenAv.AsInteger := Basis + 999;
        DataModule2.tblAdoptionen.Post;
        Check(DataModule2.tblPersonen6.FindKey([Basis + 7]));
        Check(DataModule2.LeseFamilienblattVerwandtenAdoptiveltern(adoptivEltern));
        Check(not adoptivEltern.Vater.Vorhanden);
        Check(not adoptivEltern.Mutter.Vorhanden,
          'Ohne auffindbaren Vater wird Mutter historisch nicht gelesen');
      finally
        DataModule2.tblPersonen7.IndexName := '';
        if DataModule2.tblPersonen7.FindKey([Basis + 7]) then
        begin
          DataModule2.tblPersonen7.Edit;
          DataModule2.tblPersonen7Kistat.Clear;
          DataModule2.tblPersonen7.Post;
        end;
        DataModule2.tblPersonen6.IndexName := '';
        if vorher > 0 then DataModule2.tblPersonen6.FindKey([vorher]);
        DataModule2.tblPersonen6.IndexName := altExcelPersonIndex;
        if not excelPersonenOffen then DataModule2.tblPersonen6.Close;
      end;
      DataModule2.tblAdoptionen.IndexName := '';
      Check(DataModule2.tblAdoptionen.FindKey([Basis + 7]));
      DataModule2.tblAdoptionen.Edit;
      DataModule2.tblAdoptionenAv.AsInteger := 0;
      DataModule2.tblAdoptionen.Post;
      Check(DataModule2.LeseFamilienblattAdoption(Basis + 7, adoptivEltern));
      Check(not adoptivEltern.Vater.Vorhanden);
      Check(adoptivEltern.Mutter.Vorhanden);
    finally
      if DataModule2.tblAdoptionen.State in [dsEdit, dsInsert] then
        DataModule2.tblAdoptionen.Cancel;
      DataModule2.tblAdoptionen.IndexName := '';
      if adoptionAngelegt and DataModule2.tblAdoptionen.FindKey([Basis + 7]) then
        DataModule2.tblAdoptionen.Delete;
      DataModule2.tblAdoptionen.IndexName := altAdoptionsindex;
      if not adoptionOffen then DataModule2.tblAdoptionen.Close;
      DataModule2.tblPersonen7.IndexName := '';
      DataModule2.tblPersonen7.FindKey([altePerson7]);
      DataModule2.tblPersonen7.IndexName := altPerson7Index;
      if not person7Offen then DataModule2.tblPersonen7.Close;
    end;
    excelEhenOffen := DataModule2.tblEhen2.Active;
    altExcelEhenIndex := DataModule2.tblEhen2.IndexName;
    DataModule2.PositioniereNachDetails(DataModule2.tblPersonen, Basis + 7);
    try
      Check(not FindeTestverbindung(Basis + 2, Basis + 5));
      Check(not FindeTestverbindung(Basis + 2, Basis + 3));
      Check(not DataModule2.LeseFamilienblattElternEhe(familienblattEhe));
      DataModule2.tblEhen4.Append;
      DataModule2.tblEhen4Nummer.AsInteger := Basis + 2;
      DataModule2.tblEhen4Epnum.AsInteger := Basis + 5;
      DataModule2.tblEhen4Verbind.AsString := 'Ehes geschieden';
      DataModule2.tblEhen4Htag.AsString := '1';
      DataModule2.tblEhen4Hmonat.AsString := '2';
      DataModule2.tblEhen4Hjahr.AsString := '1901';
      DataModule2.tblEhen4Hort.AsString := 'Ort';
      DataModule2.tblEhen4Hqu.AsString := 'Quelle';
      DataModule2.tblEhen4Schtag.AsString := '3';
      DataModule2.tblEhen4Schmonat.AsString := '4';
      DataModule2.tblEhen4Schjahr.AsString := '1902';
      DataModule2.tblEhen4Schort.AsString := 'Trennung';
      DataModule2.tblEhen4.Post;
      DataModule2.tblEhen2.Refresh;
      Check(not DataModule2.LeseFamilienblattElternEhe(familienblattEhe),
        'Andere Partnerin ergibt keine Eltern-Ehe');
      DataModule2.tblEhen4.Append;
      DataModule2.tblEhen4Nummer.AsInteger := Basis + 2;
      DataModule2.tblEhen4Epnum.AsInteger := Basis + 3;
      DataModule2.tblEhen4.Post;
      DataModule2.tblEhen2.Refresh;
      Check(not DataModule2.LeseFamilienblattElternEhe(familienblattEhe),
        'Nur die erste Ehezeile des Vaters wird ausgewertet');
      Check(FindeTestverbindung(Basis + 2, Basis + 3));
      DataModule2.tblEhen4.Delete;
      Check(FindeTestverbindung(Basis + 2, Basis + 5));
      DataModule2.tblEhen4.Edit;
      DataModule2.tblEhen4Epnum.AsInteger := Basis + 3;
      DataModule2.tblEhen4.Post;
      DataModule2.tblEhen2.Refresh;
      Check(DataModule2.LeseFamilienblattElternEhe(familienblattEhe));
      CheckEquals('Ehes geschieden', familienblattEhe.Verbindung);
      CheckEquals('1', familienblattEhe.HTag);
      CheckEquals('2', familienblattEhe.HMonat);
      CheckEquals('1901', familienblattEhe.HJahr);
      CheckEquals('Ort', familienblattEhe.HOrt);
      CheckEquals('Quelle', familienblattEhe.HQuelle);
      CheckEquals('3', familienblattEhe.SchTag);
      CheckEquals('4', familienblattEhe.SchMonat);
      CheckEquals('1902', familienblattEhe.SchJahr);
      CheckEquals('Trennung', familienblattEhe.SchOrt);
      DataModule2.tblEhen4.Edit;
      DataModule2.tblEhen4Epnum.AsInteger := Basis + 7;
      DataModule2.tblEhen4.Post;
      DataModule2.tblPersonen7.IndexName := '';
      verwandtenPartner := DataModule2.LeseFamilienblattVerwandtenEhepartner;
      Check(verwandtenPartner.Gefunden);
      CheckEquals('NachTest7', verwandtenPartner.Partner.Name);
      Check(verwandtenPartner.Vater.Vorhanden);
      CheckEquals('NachTest2', verwandtenPartner.Vater.Name);
      Check(verwandtenPartner.Mutter.Vorhanden);
      CheckEquals('NachTest3', verwandtenPartner.Mutter.Name);
      CheckEquals('1910', verwandtenPartner.Leben.Gebjahr);
      CheckEquals(Basis + 7, DataModule2.tblPersonen7Nummer.AsInteger,
        'Partnerposition nach Elternsuche wiederhergestellt');
      excelPersonenOffen := DataModule2.tblPersonen6.Active;
      altExcelPersonIndex := DataModule2.tblPersonen6.IndexName;
      altePerson7 := 0;
      if excelPersonenOffen and not DataModule2.tblPersonen6.IsEmpty then
        altePerson7 := DataModule2.tblPersonen6Nummer.AsInteger;
      try
        DataModule2.tblPersonen6.Open;
        DataModule2.tblPersonen6.IndexName := '';
        Check(DataModule2.PositioniereFamilienblattStartElternteil(True));
        CheckEquals(Basis + 2, DataModule2.tblPersonen6Nummer.AsInteger);
        Check(DataModule2.PositioniereFamilienblattStartElternteil(False));
        CheckEquals(Basis + 3, DataModule2.tblPersonen6Nummer.AsInteger);
        Check(DataModule2.tblPersonen.FindKey([Basis + 1]));
        Check(not DataModule2.PositioniereFamilienblattStartElternteil(True));
        Check(not DataModule2.PositioniereFamilienblattStartElternteil(False));
        Check(DataModule2.tblPersonen.FindKey([Basis + 7]));
        Check(DataModule2.tblPersonen6.FindKey([Basis + 2]));
        Check(DataModule2.BeginneFamilienblattVerwandtenEhen);
        Check(DataModule2.LeseFamilienblattVerwandtenEhezeile(
          familienblattEhe, verwandtenPartner));
        CheckEquals('Ehes geschieden', familienblattEhe.Verbindung);
        CheckEquals('NachTest7', verwandtenPartner.Partner.Name);
        DataModule2.NaechsteFamilienblattVerwandtenEhe;
        Check(not DataModule2.LeseFamilienblattVerwandtenEhezeile(
          familienblattEhe, verwandtenPartner), 'Lauf endet bei naechster Person');
      finally
        DataModule2.tblPersonen.FindKey([Basis + 7]);
        DataModule2.tblPersonen6.IndexName := '';
        if altePerson7 > 0 then DataModule2.tblPersonen6.FindKey([altePerson7]);
        DataModule2.tblPersonen6.IndexName := altExcelPersonIndex;
        if not excelPersonenOffen then DataModule2.tblPersonen6.Close;
      end;
      Check(FindeTestverbindung(Basis + 2, Basis + 7));
      DataModule2.tblEhen4.Edit;
      DataModule2.tblEhen4Epnum.AsInteger := Basis + 3;
      DataModule2.tblEhen4.Post;
      Check(FindeTestverbindung(Basis + 2, Basis + 3));
      familienblattEhe := DataModule2.LeseFamilienblattVerwandtenEhe;
      CheckEquals('Ehes geschieden', familienblattEhe.Verbindung);
      CheckEquals('1', familienblattEhe.HTag);
      CheckEquals('2', familienblattEhe.HMonat);
      CheckEquals('1901', familienblattEhe.HJahr);
      CheckEquals('Ort', familienblattEhe.HOrt);
    finally
      if DataModule2.tblEhen4.State in [dsEdit, dsInsert] then DataModule2.tblEhen4.Cancel;
      if FindeTestverbindung(Basis + 2, Basis + 5) then DataModule2.tblEhen4.Delete;
      if FindeTestverbindung(Basis + 2, Basis + 3) then DataModule2.tblEhen4.Delete;
      if FindeTestverbindung(Basis + 2, Basis + 7) then DataModule2.tblEhen4.Delete;
      DataModule2.tblEhen2.IndexName := altExcelEhenIndex;
      if not excelEhenOffen then DataModule2.tblEhen2.Close;
      DataModule2.PositioniereNachDetails(DataModule2.tblPersonen, Basis + 1);
    end;
    excelEhenOffen := DataModule2.tblEhen2.Active;
    altExcelEhenIndex := DataModule2.tblEhen2.IndexName;
    try
      DataModule2.tblEhen.First;
      Check(not DataModule2.FuegeSuchtrefferAlsPartnerEin(Basis + 1, Basis + 6),
        'Vorhandene Verbindung wird abgelehnt');
      Check(not FindeTestverbindung(Basis + 1, Basis + 5), 'Neue Verbindung fehlt');
      Check(not FindeTestverbindung(Basis + 5, Basis + 1), 'Rueckverbindung fehlt');
      Check(DataModule2.FuegeSuchtrefferAlsPartnerEin(Basis + 1, Basis + 5),
        'Neue Verbindung wird angelegt');
      Check(FindeTestverbindung(Basis + 1, Basis + 5), 'Verbindung vorhanden');
      CheckEquals('Eheschliessung', DataModule2.tblEhen4Verbind.AsString);
      CheckEquals('', DataModule2.tblEhen4Hqu.AsString);
      CheckEquals('', DataModule2.tblEhen4Saqu.AsString);
      CheckEquals('', DataModule2.tblEhen4Schqu.AsString);
      Check(FindeTestverbindung(Basis + 5, Basis + 1), 'Rueckverbindung vorhanden');
      CheckEquals('Eheschliessung', DataModule2.tblEhen4Verbind.AsString);
      DataModule2.EntfernePartnerverbindung(Basis + 5);
      Check(not FindeTestverbindung(Basis + 1, Basis + 5), 'Verbindung entfernt');
      Check(not FindeTestverbindung(Basis + 5, Basis + 1), 'Rueckverbindung entfernt');
      CheckEquals(Basis + 1, DataModule2.tblPersonenNummer.AsInteger,
        'Person nach Partnerentfernung wiederhergestellt');
    finally
      if FindeTestverbindung(Basis + 1, Basis + 5) then DataModule2.tblEhen4.Delete;
      if FindeTestverbindung(Basis + 5, Basis + 1) then DataModule2.tblEhen4.Delete;
      DataModule2.tblEhen2.IndexName := altExcelEhenIndex;
      if not excelEhenOffen then DataModule2.tblEhen2.Close;
      DataModule2.tblEhen.First;
    end;
    eheSpiegel := TEheSpiegelTest.Create;
    try
      Check(not FindeTestverbindung(Basis + 1, 0));
      DataModule2.tblEhen.Append;
      DataModule2.tblEhenNummer.AsInteger := Basis + 1;
      DataModule2.tblEhenEpnum.AsInteger := 0;
      DataModule2.tblEhen.Post;
      DataModule2.tblEhen.First;
      while not DataModule2.tblEhen.Eof and
        (DataModule2.tblEhenEpnum.AsInteger <> 0) do
        DataModule2.tblEhen.Next;
      Check(not DataModule2.tblEhen.Eof, 'Ungueltige Ehezeile vorhanden');
      DataModule2.SpeichereDetailsEhe(DataModule2.tblPersonen, 0, eheSpiegel.Lesen);
      CheckEquals(0, eheSpiegel.Aufrufe, 'Ohne Partner keine Eingabewerte lesen');
      Check(not FindeTestverbindung(Basis + 1, 0), 'Ungueltige Ehezeile entfernt');
      Check(not FindeTestverbindung(Basis + 1, Basis + 5));
      Check(not FindeTestverbindung(Basis + 5, Basis + 1));
      altEhePost := DataModule2.tblEhen.AfterPost;
      try
        DataModule2.tblEhen.AfterPost := eheSpiegel.StoppePost;
        eheFehler := False;
        try
          DataModule2.SpeichereDetailsEhe(DataModule2.tblPersonen, Basis + 5,
            eheSpiegel.Lesen);
        except
          on EEheSpiegelTestFehler do eheFehler := True;
        end;
        Check(eheFehler, 'Fehler nach dem ersten Post wird gemeldet');
        Check(DataModule2.tblEhen.State = dsInsert,
          'Details-Eingabe nach Rollback erhalten');
        CheckEquals(Basis + 5, DataModule2.tblEhenEpnum.AsInteger);
      finally
        DataModule2.tblEhen.AfterPost := altEhePost;
        if DataModule2.tblEhen.State in [dsEdit, dsInsert] then
          DataModule2.tblEhen.Cancel;
      end;
      Check(not FindeTestverbindung(Basis + 1, Basis + 5),
        'Hinverbindung nach Fehler zurueckgerollt');
      Check(not FindeTestverbindung(Basis + 5, Basis + 1),
        'Rueckverbindung nach Fehler nicht angelegt');
      DataModule2.tblEhen.Append;
      DataModule2.tblEhenNummer.AsInteger := Basis + 1;
      DataModule2.tblEhenEpnum.AsInteger := 0;
      DataModule2.tblEhen.Post;
      DataModule2.SpeichereDetailsEhe(DataModule2.tblPersonen, Basis + 5,
        eheSpiegel.Lesen);
      CheckEquals(2, eheSpiegel.Aufrufe, 'Werte einmal pro Speicherversuch lesen');
      Check(FindeTestverbindung(Basis + 1, 0),
        'Unbeteiligte ungueltige Zeile wird bei Partneranlage nicht geloescht');
      for i := 1 to 2 do
      begin
        if i = 1 then
          Check(FindeTestverbindung(Basis + 5, Basis + 1))
        else
          Check(FindeTestverbindung(Basis + 1, Basis + 5));
        CheckEquals('Verlobung', DataModule2.tblEhen4Verbind.AsString);
        CheckEquals('1', DataModule2.tblEhen4Htag.AsString);
        CheckEquals('2', DataModule2.tblEhen4Hmonat.AsString);
        CheckEquals('1901', DataModule2.tblEhen4Hjahr.AsString);
        CheckEquals('HO', DataModule2.tblEhen4Hort.AsString);
        CheckEquals('HTZ', DataModule2.tblEhen4Trauz.AsString);
        CheckEquals('3', DataModule2.tblEhen4Satag.AsString);
        CheckEquals('4', DataModule2.tblEhen4Samonat.AsString);
        CheckEquals('1902', DataModule2.tblEhen4Sajahr.AsString);
        CheckEquals('SO', DataModule2.tblEhen4Saort.AsString);
        CheckEquals('STZ', DataModule2.tblEhen4Satrauz.AsString);
        CheckEquals('5', DataModule2.tblEhen4Schtag.AsString);
        CheckEquals('6', DataModule2.tblEhen4Schmonat.AsString);
        CheckEquals('1903', DataModule2.tblEhen4Schjahr.AsString);
        CheckEquals('TO', DataModule2.tblEhen4Schort.AsString);
        CheckEquals('HQ', DataModule2.tblEhen4Hqu.AsString);
        CheckEquals('SQ', DataModule2.tblEhen4Saqu.AsString);
        CheckEquals('TQ', DataModule2.tblEhen4Schqu.AsString);
      end;
      eheFehler := False;
      try
        DataModule2.SpeichereDetailsEhe(DataModule2.tblPersonen, Basis + 5,
          eheSpiegel.Lesen);
      except
        on E: Exception do eheFehler := True;
      end;
      Check(eheFehler, 'Doppelte Partneranlage wird abgelehnt');
      Check(DataModule2.tblEhen.State = dsInsert, 'Eingabe bleibt erhalten');
      DataModule2.tblEhen.Cancel;
      Check(FindeTestverbindung(Basis + 1, Basis + 5));
      Check(FindeTestverbindung(Basis + 5, Basis + 1));
    finally
      if DataModule2.tblEhen.State in [dsEdit, dsInsert] then DataModule2.tblEhen.Cancel;
      if FindeTestverbindung(Basis + 1, 0) then DataModule2.tblEhen4.Delete;
      if FindeTestverbindung(Basis + 1, Basis + 5) then DataModule2.tblEhen4.Delete;
      if FindeTestverbindung(Basis + 5, Basis + 1) then DataModule2.tblEhen4.Delete;
      DataModule2.tblEhen.Refresh;
      eheSpiegel.Free;
    end;
    excelPersonenOffen := DataModule2.tblPersonen6.Active;
    altExcelPersonIndex := DataModule2.tblPersonen6.IndexName;
    altExcelFilter := DataModule2.tblPersonen6.Filter;
    excelGefiltert := DataModule2.tblPersonen6.Filtered;
    try
      DataModule2.tblPersonen6.Open;
      DataModule2.tblPersonen6.Filtered := False;
      DataModule2.tblPersonen6.Refresh;
      DataModule2.SetzeSuchtrefferAlsKind(Basis + 1, Basis + 6, Basis + 1,
        Basis + 5, ProbeSuchtrefferKind);
      CheckEquals(Basis + 6, DataModule2.tblPersonen6Vater.AsInteger);
      CheckEquals(Basis + 1, DataModule2.tblPersonen6Mutter.AsInteger);
      DataModule2.SetzeSuchtrefferAlsKind(Basis + 1, Basis + 6, Basis + 1,
        Basis + 5, SuchtrefferKindEltern);
      CheckEquals(Basis + 1, DataModule2.tblPersonen6Vater.AsInteger);
      CheckEquals(Basis + 6, DataModule2.tblPersonen6Mutter.AsInteger);
      DataModule2.SetzeSuchtrefferAlsKind(Basis + 1, Basis + 6, Basis + 3,
        Basis + 5, SuchtrefferKindEltern);
      CheckEquals(Basis + 6, DataModule2.tblPersonen6Vater.AsInteger);
      CheckEquals(Basis + 1, DataModule2.tblPersonen6Mutter.AsInteger);
      Check(DataModule2.tblPersonen7.FindKey([Basis + 5]), 'Kind fuer Geschlechtstest');
      DataModule2.tblPersonen7.Edit;
      DataModule2.tblPersonen7Geschlecht.AsString := 'D';
      DataModule2.tblPersonen7.Post;
      DataModule2.tblPersonen6.Refresh;
      DataModule2.SetzeSuchtrefferAlsKind(Basis + 1, Basis + 6, Basis + 5,
        Basis + 5, SuchtrefferKindEltern);
      CheckEquals(Basis + 6, DataModule2.tblPersonen6Vater.AsInteger,
        'Unbekanntes Geschlecht behaelt Vater');
      CheckEquals(Basis + 1, DataModule2.tblPersonen6Mutter.AsInteger,
        'Unbekanntes Geschlecht behaelt Mutter');
      Check(DataModule2.tblPersonen6.FindKey([Basis + 6]), 'Mutter als Suchtreffer');
      DataModule2.BeginneSuchtrefferAlsEltern(ProbeSuchtrefferElternfeld);
      CheckEquals(Basis + 6, DataModule2.tblPersonenVater.AsInteger);
      DataModule2.tblPersonen.Cancel;
      DataModule2.BeginneSuchtrefferAlsEltern(SuchtrefferElternfeld);
      Check(DataModule2.tblPersonen.State = dsEdit, 'Elternzuordnung bleibt offen');
      CheckEquals(Basis + 6, DataModule2.tblPersonenMutter.AsInteger);
      DataModule2.tblPersonen.Cancel;
      Check(DataModule2.tblPersonen6.FindKey([Basis + 2]), 'Vater als Suchtreffer');
      DataModule2.BeginneSuchtrefferAlsEltern(SuchtrefferElternfeld);
      CheckEquals(Basis + 2, DataModule2.tblPersonenVater.AsInteger);
      DataModule2.tblPersonen.Cancel;
    finally
      if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
        DataModule2.tblPersonen.Cancel;
      DataModule2.tblPersonen7.FindKey([Basis + 5]);
      DataModule2.tblPersonen7.Edit;
      DataModule2.tblPersonen7Vater.Clear;
      DataModule2.tblPersonen7Mutter.Clear;
      DataModule2.tblPersonen7Geschlecht.AsString := 'M';
      DataModule2.tblPersonen7.Post;
      DataModule2.tblPersonen6.Filtered := False;
      DataModule2.tblPersonen6.Filter := altExcelFilter;
      DataModule2.tblPersonen6.Filtered := excelGefiltert;
      DataModule2.tblPersonen6.IndexName := altExcelPersonIndex;
      if not excelPersonenOffen then DataModule2.tblPersonen6.Close;
      DataModule2.tblPersonen.IndexName := '';
      DataModule2.tblPersonen.FindKey([Basis + 1]);
    end;
    AssignFile(ausgabeText, IncludeTrailingPathDelimiter(pfad) + 'excel-person.txt');
    Rewrite(ausgabeText);
    try
      SchreibeExcelPersonenfelder(ausgabeText, DataModule2.LeseExcelPersonenfeld);
    finally
      CloseFile(ausgabeText);
    end;
    exportText := TStringList.Create;
    try
      exportText.LoadFromFile(IncludeTrailingPathDelimiter(pfad) + 'excel-person.txt');
      CheckEquals(1, exportText.Count);
      Check(Pos(IntToStr(Basis + 1) + #9'0'#9'0'#9'NachTest1'#9,
        exportText[0]) = 1, 'Excel-Personenblock beginnt mit Nummer und Eltern');
      Check(Pos(#9'1890'#9, exportText[0]) > 0, 'Geburtsjahr im Personenblock');
      anzahl := 0;
      for j := 1 to Length(exportText[0]) do
        if exportText[0][j] = #9 then Inc(anzahl);
      CheckEquals(43, anzahl, '44 Personenfelder');
    finally
      exportText.Free;
      DeleteFile(PChar(IncludeTrailingPathDelimiter(pfad) + 'excel-person.txt'));
    end;
    excelEhenOffen := DataModule2.tblEhen2.Active;
    excelPersonenOffen := DataModule2.tblPersonen6.Active;
    altExcelEhenIndex := DataModule2.tblEhen2.IndexName;
    altExcelPersonIndex := DataModule2.tblPersonen6.IndexName;
    try
      DataModule2.tblEhen2.Open;
      DataModule2.tblEhen2.IndexName := 'num';
      DataModule2.tblEhen2.Refresh;
      DataModule2.tblPersonen6.Open;
      DataModule2.tblPersonen6.IndexName := '';
      DataModule2.tblPersonen6.Refresh;
      AssignFile(ausgabeText, IncludeTrailingPathDelimiter(pfad) + 'excel-ehen.txt');
      Rewrite(ausgabeText);
      try
        SchreibeExcelPersonenfelder(ausgabeText, DataModule2.LeseExcelPersonenfeld);
        SchreibeExcelEhen(ausgabeText, DataModule2.ExcelDatenzugriff);
        WriteLn(ausgabeText, #9 + ' ');
      finally
        CloseFile(ausgabeText);
      end;
      exportText := TStringList.Create;
      try
        exportText.LoadFromFile(IncludeTrailingPathDelimiter(pfad) + 'excel-ehen.txt');
        CheckEquals(2, exportText.Count, 'Eine Excel-Zeile je Ehe');
        for j := 0 to 1 do
          Check(Pos(IntToStr(Basis + 1) + #9'0'#9'0'#9'NachTest1'#9,
            exportText[j]) = 1, 'Jede Ehezeile wiederholt den Personenblock');
        Check(Pos('NachTest6', exportText.Text) > 0, 'Erster Partner');
        Check(Pos('NachTest8', exportText.Text) > 0, 'Zweiter Partner');
      finally
        exportText.Free;
        DeleteFile(PChar(IncludeTrailingPathDelimiter(pfad) + 'excel-ehen.txt'));
      end;
    finally
      DataModule2.tblEhen2.IndexName := altExcelEhenIndex;
      DataModule2.tblPersonen6.IndexName := altExcelPersonIndex;
      if not excelEhenOffen then DataModule2.tblEhen2.Close;
      if not excelPersonenOffen then DataModule2.tblPersonen6.Close;
    end;
    excelFortschritt := TSicherungsKommentarTest.Create;
    excelEhenOffen := DataModule2.tblEhen2.Active;
    excelPersonenOffen := DataModule2.tblPersonen6.Active;
    excelOrteOffen := DataModule2.tblOrte.Active;
    altExcelEhenIndex := DataModule2.tblEhen2.IndexName;
    altExcelPersonIndex := DataModule2.tblPersonen6.IndexName;
    altExcelHauptIndex := DataModule2.tblPersonen.IndexName;
    altExcelFilter := DataModule2.tblPersonen.Filter;
    excelGefiltert := DataModule2.tblPersonen.Filtered;
    try
      DataModule2.tblPersonen.Filtered := False;
      DataModule2.tblPersonen.Filter := 'Nummer >= ' + IntToStr(Basis + 1) +
        ' AND Nummer <= ' + IntToStr(Basis + 2);
      DataModule2.tblPersonen.Filtered := True;
      DataModule2.BereiteExcelTabellenVor;
      AssignFile(ausgabeText, IncludeTrailingPathDelimiter(pfad) + 'excel-lauf.txt');
      Rewrite(ausgabeText);
      try
        SchreibeExcelKopf(ausgabeText);
        SchreibeExcelPersonen(ausgabeText, DataModule2.ExcelDatenzugriff,
          excelFortschritt.Fortschritt);
      finally
        CloseFile(ausgabeText);
      end;
      CheckEquals('0;1;', excelFortschritt.Fortschritte, 'Fortschritt je Person');
      Check(DataModule2.tblPersonen.Eof, 'Export durchlaeuft alle gefilterten Personen');
      exportText := TStringList.Create;
      try
        exportText.LoadFromFile(IncludeTrailingPathDelimiter(pfad) + 'excel-lauf.txt');
        CheckEquals(5, exportText.Count, 'Kopf, Leerzeile und drei Ausgabezeilen');
        Check(Pos('Nr'#9'Vater'#9'Mutter'#9'Name', exportText[0]) = 1,
          'Excel-Kopfzeile');
        CheckEquals('                                ', exportText[1]);
        Check(Pos(IntToStr(Basis + 2) + #9, exportText[4]) = 1,
          'Zweite Excel-Person: ' + exportText[4]);
      finally
        exportText.Free;
        DeleteFile(PChar(IncludeTrailingPathDelimiter(pfad) + 'excel-lauf.txt'));
      end;
      DataModule2.StellePersonNachExcelWieder(Basis + 1);
      CheckEquals(Basis + 1, DataModule2.tblPersonenNummer.AsInteger);
    finally
      DataModule2.tblPersonen.Filtered := False;
      DataModule2.tblPersonen.Filter := altExcelFilter;
      DataModule2.tblPersonen.Filtered := excelGefiltert;
      DataModule2.tblPersonen.IndexName := altExcelHauptIndex;
      DataModule2.tblPersonen.FindKey([Basis + 1]);
      DataModule2.tblEhen2.IndexName := altExcelEhenIndex;
      DataModule2.tblPersonen6.IndexName := altExcelPersonIndex;
      if not excelEhenOffen then DataModule2.tblEhen2.Close;
      if not excelPersonenOffen then DataModule2.tblPersonen6.Close;
      if not excelOrteOffen then DataModule2.tblOrte.Close;
      excelFortschritt.Free;
    end;
    verwandtenErgebnis := TVerwandtenErgebnis.Create;
    try
      DataModule2.LeseTantenUndOnkel('', IntToStr(Basis + 1) + '*',
        False, verwandtenErgebnis.Hinzufuegen);
      CheckEquals(IntToStr(Basis + 6) + ';' + IntToStr(Basis + 8) + ';',
        verwandtenErgebnis.Nummern, 'Beide Partner bleiben in der Reihenfolge');
    finally
      verwandtenErgebnis.Free;
    end;
    DataModule2.tblAusgabeZeilen.Close;
    DataModule2.tblWeiterePersonen.Close;
    DataModule2.tblNummernZusaetze.Close;
    DataModule2.tblAusgabeZeilen.BeforeOpen := ausgabeSperre.VorOeffnen;
    DataModule2.tblWeiterePersonen.BeforeOpen := ausgabeSperre.VorOeffnen;
    DataModule2.tblNummernZusaetze.BeforeOpen := ausgabeSperre.VorOeffnen;
    Form19 := TForm19.Create(nil);
    Form19.RichteNachfahrenlistenFuerListenEin;
    Form19.cmbListenart.ItemIndex := 0;
    Form19.edtGenerationen.Text := '3';
    Form19.chkBeruf.Checked := True;
    Form19.chkIDs.Checked := True;
    Form19.chkDatensatzNr.Checked := True;
    Form19.chkTexte.Checked := True;
    Form19.chkUID.Checked := True;
    Form19.chkLetzteAenderung.Checked := True;
    Form19.chkAhnenschwund.Checked := True;
    Form19.chkQuellen.Checked := True;
    Form19.chkTrauzeugen.Checked := True;
    Form19.chkHofname.Checked := True;
    gModus := 'Nach';
    gJahresFilter := 0;
    automation.FTimer.Enabled := True;
    try
      Form19.bbtFertigClick(nil);
    finally
      automation.FTimer.Enabled := False;
    end;
    Check(DruckvorschauForm.Visible, 'Nachfahrenliste oeffnet eine Vorschau');
    Check(Pos('Titel: Listentitel', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Listentitel');
    Check(Pos('UID: listen-uid', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Listen-UID');
    Check(Pos('Letzte ' + #196 + 'nderung: 2001-02-03 04:05:06',
      DruckvorschauForm.ListenZeilen.Text) > 0, 'Listenaenderungsdatum');
    Check(Pos('!Ein Testkommentar', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Listenkommentar');
    Check(Pos('listengeheim', DruckvorschauForm.ListenZeilen.Text) = 0,
      'Technische Quellenangabe bleibt verborgen');
    Check((gSortierteNamen = alteNamen) and (gSortierteKekZeilen = alteOrte),
      'Vorherige Registerlisten bleiben erhalten');
    CheckEquals('', DataModule2.tblPersonen5.IndexName,
      'Kinderindex wird zurueckgesetzt');
    for i := 1 to 4 do
      Check(Pos('NachTest' + IntToStr(i), DruckvorschauForm.ListenZeilen.Text) > 0,
        'Vorschau enthaelt Nachfahren ' + IntToStr(i));
    Check(Pos('NachTest5', DruckvorschauForm.ListenZeilen.Text) = 0,
      'Nicht verwandte Person fehlt');
    Check(Pos('NachTest7', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Kind ueber den Mutterverweis wird gefunden');
    Check(Pos('Eltern: NachTest2 / NachTest3', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Eltern des Enkels sind erkennbar');
    Check(Pos('s. III.', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Doppelt erreichbare Person verweist auf ihren ersten Eintrag');
    Check(Pos('NachTest6', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Ehepartner wird angezeigt');
    Check(Pos('NachTest8', DruckvorschauForm.ListenZeilen.Text) = 0,
      'Andere Beziehung bleibt ohne gewaehlte Option verborgen');
    Check(Pos('1910', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Ehedatum wird angezeigt');
    Check(Pos('1890', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Geburtsjahr wird angezeigt');
    Check(Pos('Testberuf', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Gewaehlt: Beruf');
    Check(Pos('[ID: T-1]', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Gewaehlt: ID');
    Check(Pos('[DS: 930001]', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Gewaehlt: Datensatznummer');
    Check(Pos('Ein Testkommentar', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Gewaehlt: Personentext');
    Check(Pos('Personenquelle', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Gewaehlt: Personenquelle');
    Check(Pos('Ehequelle', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Gewaehlt: Ehequelle');
    Check(Pos('Testzeuge', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Gewaehlt: Trauzeuge');
    Check(Pos('Testhof', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Gewaehlt: Hofname');
    AssignFile(ausgabeText, IncludeTrailingPathDelimiter(pfad) + 'liste.txt');
    Rewrite(ausgabeText);
    try
      DruckvorschauForm.SchreibeListenZeilen(ausgabeText, '');
    finally
      CloseFile(ausgabeText);
    end;
    exportText := TStringList.Create;
    try
      exportText.LoadFromFile(IncludeTrailingPathDelimiter(pfad) + 'liste.txt');
      CheckEquals(DruckvorschauForm.ListenZeilen.Text, exportText.Text,
        'Textexport nutzt die dargestellten Speicherzeilen');
    finally
      exportText.Free;
      DeleteFile(PChar(IncludeTrailingPathDelimiter(pfad) + 'liste.txt'));
    end;
    DruckvorschauForm.ExportiereFamilienblattPDF(IncludeTrailingPathDelimiter(pfad) + 'liste.pdf');
    Check(FileExists(IncludeTrailingPathDelimiter(pfad) + 'liste.pdf'),
      'PDF-Export mit geschlossenen Arbeitstabellen');
    DeleteFile(PChar(IncludeTrailingPathDelimiter(pfad) + 'liste.pdf'));
    DruckvorschauForm.Close;

    Form19.chkNichtehelich.Checked := True;
    Form19.edtGenerationen.Text := '2';
    automation.FTimer.Enabled := True;
    try
      Form19.bbtFertigClick(nil);
    finally
      automation.FTimer.Enabled := False;
    end;
    Check(DruckvorschauForm.Visible, 'Wiederholung oeffnet eine neue Vorschau');
    Check(Pos('NachTest8', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Gewaehlt: andere Beziehung');
    Check(Pos('NachTest4', DruckvorschauForm.ListenZeilen.Text) = 0,
      'Enkel ausserhalb der Generationsgrenze');
    Check(Pos('NachTest7', DruckvorschauForm.ListenZeilen.Text) = 0,
      'Weiterer Enkel ausserhalb der Generationsgrenze');
    DruckvorschauForm.Close;

    DataModule2.tblPersonen6.Filtered := False;
    DataModule2.tblPersonen6.Filter := 'Nummer > 0';
    DataModule2.tblPersonen6.Filtered := True;
    Form19.edtGenerationen.Text := '3';
    gJahresFilter := 1900;
    automation.FTimer.Enabled := True;
    try
      Form19.bbtFertigClick(nil);
    finally
      automation.FTimer.Enabled := False;
    end;
    Check(DruckvorschauForm.Visible, 'Jahresfilter oeffnet eine Vorschau');
    Check(Pos('NachTest2', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Person vor dem Jahresfilter bleibt enthalten');
    Check(Pos('NachTest4', DruckvorschauForm.ListenZeilen.Text) = 0,
      'Person nach dem Jahresfilter wird ausgelassen');
    Check(DataModule2.tblPersonen6.Filtered and
      (DataModule2.tblPersonen6.Filter = 'Nummer > 0'),
      'Vorheriger Filter wird wiederhergestellt');
    DruckvorschauForm.Close;

    Form19.edtGenerationen.Text := '0';
    automation.FMeldung := '';
    automation.FTimer.Enabled := True;
    try
      Form19.bbtFertigClick(nil);
    finally
      automation.FTimer.Enabled := False;
    end;
    CheckEquals('Bitte eine positive Generationenzahl eingeben.',
      automation.FMeldung);
    Check(not DruckvorschauForm.Visible, 'Ungueltige Generation oeffnet keine Vorschau');

    gJahresFilter := 0;
    Form19.edtGenerationen.Text := '2';
    Form19.chkAlphabetisch.Checked := True;
    automation.FTimer.Enabled := True;
    try
      Form19.bbtFertigClick(nil);
    finally
      automation.FTimer.Enabled := False;
    end;
    Check(DruckvorschauForm.Visible, 'Alphabetische Zusatzliste oeffnet die Vorschau');
    Check(Pos('Alphabetische Liste:', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Alphabetische Zusatzliste wird angehaengt');
    DruckvorschauForm.Close;

    DataModule2.tblAusgabeZeilen.BeforeOpen := altVorOeffnen;
    DataModule2.tblWeiterePersonen.BeforeOpen := altWeitereOeffnen;
    DataModule2.tblNummernZusaetze.BeforeOpen := altNummernOeffnen;
    Form19.cmbListenart.ItemIndex := 1;
    Form19.edtGenerationen.Text := '3';
    automation.FTimer.Enabled := True;
    try
      Form19.bbtFertigClick(nil);
    finally
      automation.FTimer.Enabled := False;
    end;
    Check(DruckvorschauForm.Visible, 'Stammliste oeffnet eine Vorschau');
    Check(Pos('NachTest1', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Stammliste enthaelt die Startperson');
    Check(Pos('NachTest2', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Stammliste enthaelt das Kind');
    Check(Pos('NachTest7', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Stammliste enthaelt den Enkel');
    Check(Pos('NachTest5', DruckvorschauForm.ListenZeilen.Text) = 0,
      'Stammliste enthaelt keine fremde Person');
    DruckvorschauForm.ExportiereFamilienblattPDF(IncludeTrailingPathDelimiter(pfad) + 'stamm.pdf');
    exportText := TStringList.Create;
    try
      exportText.LoadFromFile(IncludeTrailingPathDelimiter(pfad) + 'stamm.pdf');
      Check(Pos('NachTest2', exportText.Text) > 0, 'Kind ist im PDF');
    finally
      exportText.Free;
      DeleteFile(PChar(IncludeTrailingPathDelimiter(pfad) + 'stamm.pdf'));
    end;
    Check((gSortierteNamen = alteNamen) and (gSortierteKekZeilen = alteOrte),
      'Stammliste stellt bestehende Registerlisten wieder her');
    DataModule2.tblAusgabeZeilen.Close;
    DataModule2.tblAusgabeZeilen.EmptyTable;
    alterSpeicherDialog := DruckvorschauForm.dlgWert12;
    testSpeicherDialog := TTestSpeicherDialog.Create(nil);
    try
      testSpeicherDialog.FileName := IncludeTrailingPathDelimiter(pfad) + 'stamm.txt';
      DruckvorschauForm.dlgWert12 := testSpeicherDialog;
      DruckvorschauForm.Speichernunter1Click;
      exportText := TStringList.Create;
      try
        exportText.LoadFromFile(testSpeicherDialog.FileName);
        Check(Pos('NachTest2', exportText.Text) > 0,
          'TXT verwendet den Snapshot statt der geleerten Arbeitstabelle');
      finally
        exportText.Free;
        DeleteFile(PChar(testSpeicherDialog.FileName));
      end;
    finally
      DruckvorschauForm.dlgWert12 := alterSpeicherDialog;
      testSpeicherDialog.Free;
    end;
    DruckvorschauForm.Close;
    gJahresFilter := 1900;
    automation.FTimer.Enabled := True;
    try
      Form19.bbtFertigClick(nil);
    finally
      automation.FTimer.Enabled := False;
    end;
    Check(DruckvorschauForm.Visible, 'Stammliste mit Jahresfilter ist sichtbar');
    Check(Pos('NachTest2', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Person vor dem Jahresfilter bleibt in der Stammliste');
    Check(Pos('NachTest7', DruckvorschauForm.ListenZeilen.Text) = 0,
      'Person nach dem Jahresfilter fehlt in der Stammliste');
    DruckvorschauForm.Close;
    gJahresFilter := 0;
    DataModule2.tblAusgabeZeilen.Close;
    DataModule2.tblWeiterePersonen.Close;
    DataModule2.tblNummernZusaetze.Close;
    for i := 0 to namen.Count - 1 do
      if SameText(ChangeFileExt(namen[i], ''), 'OUTP') then
        Check(CopyFile(PChar(IncludeTrailingPathDelimiter(pfad) + namen[i]),
          PChar(IncludeTrailingPathDelimiter(TempDatenPfad) + namen[i]), False),
          'OUTP-Sicherung wiederherstellen: ' + namen[i]);
    DataModule2.tblAusgabeZeilen.BeforeOpen := ausgabeSperre.VorOeffnen;
    DataModule2.tblWeiterePersonen.BeforeOpen := ausgabeSperre.VorOeffnen;
    DataModule2.tblNummernZusaetze.BeforeOpen := ausgabeSperre.VorOeffnen;

    DataModule2.tblPersonen6.Filtered := False;
    DataModule2.tblPersonen6.Filter := alterPersonenfilter;
    DataModule2.tblPersonen6.Filtered := vorherGefiltert;
    Form19.Free;
    Form19 := nil;
    Check(DataModule2.tblPersonen.FindKey([Basis + 1]));
    Form1.anzeigen;
    menueAutomation.FListenart := -1;
    menueAutomation.FGenerationen := 3;
    menueAutomation.FTimer.Enabled := True;
    try
      Form1.Liste1Click(nil);
    finally
      menueAutomation.FTimer.Enabled := False;
    end;
    Form19 := nil;
    Check(menueAutomation.FParameterErledigt, 'Echter Parameterdialog bestaetigt');
    Check(DruckvorschauForm.Visible, 'Echter Menueweg oeffnet die Vorschau');
    Check(Pos('NachTest4', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Echter Menueweg enthaelt einen Enkel');
    DruckvorschauForm.Close;

    DataModule2.tblPersonen7.IndexName := '';
    Check(DataModule2.tblPersonen7.FindKey([Basis + 2]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Mutter.AsInteger := Basis + 6;
    DataModule2.tblPersonen7.Post;
    DataModule2.tblEhen4.IndexName := 'num';
    DataModule2.tblEhen4.Append;
    DataModule2.tblEhen4Nummer.AsInteger := Basis + 2;
    DataModule2.tblEhen4Epnum.AsInteger := Basis + 3;
    DataModule2.tblEhen4Verbind.AsString := 'Ehes';
    DataModule2.tblEhen4.Post;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([Basis + 1]));
    Form1.anzeigen;
    Form1.geschachtelt1Click(nil);
    Check(DruckvorschauForm.Visible, 'Geschachtelte Nachfahren oeffnen die Vorschau');
    Check(Pos('Testberuf', DruckvorschauForm.ListenZeilen[0]) > 0,
      'Startzeile enthaelt den Beruf der ausgewaehlten Person');
    Check(Pos('1890', DruckvorschauForm.ListenZeilen[0]) > 0,
      'Startzeile enthaelt das Geburtsjahr der ausgewaehlten Person');
    Check(Pos('NACHTEST1', UpperCase(DruckvorschauForm.ListenZeilen.Text)) > 0,
      'Geschachtelte Vorschau enthaelt die Startperson');
    Check(Pos('NACHTEST6', UpperCase(DruckvorschauForm.ListenZeilen.Text)) > 0,
      'Geschachtelte Vorschau enthaelt den Partner');
    Check(Pos('NACHTEST2', UpperCase(DruckvorschauForm.ListenZeilen.Text)) > 0,
      'Geschachtelte Vorschau enthaelt ein Kind');
    Check(Pos('NACHTEST7', UpperCase(DruckvorschauForm.ListenZeilen.Text)) > 0,
      'Geschachtelte Vorschau enthaelt ein Enkelkind');
    Check(Pos('- -     NACHTEST2', UpperCase(DruckvorschauForm.ListenZeilen.Text)) > 0,
      'Kind ist auf der ersten Ebene eingerueckt');
    Check(Pos('- - -       NACHTEST7', UpperCase(DruckvorschauForm.ListenZeilen.Text)) > 0,
      'Enkel ist auf der zweiten Ebene eingerueckt');
    Check(Pos('NACHTEST5', UpperCase(DruckvorschauForm.ListenZeilen.Text)) = 0,
      'Geschachtelte Vorschau enthaelt keine fremde Person');
    DruckvorschauForm.ExportiereFamilienblattPDF(IncludeTrailingPathDelimiter(pfad) + 'geschachtelt.pdf');
    Check(FileExists(IncludeTrailingPathDelimiter(pfad) + 'geschachtelt.pdf'),
      'PDF der geschachtelten Vorschau');
    DeleteFile(PChar(IncludeTrailingPathDelimiter(pfad) + 'geschachtelt.pdf'));
    DruckvorschauForm.Close;
    DataModule2.tblPersonen6.Filter := 'Nummer > 0';
    DataModule2.tblPersonen6.Filtered := True;
    DataModule2.tblPersonen7.Filter := 'Nummer > 0';
    DataModule2.tblPersonen7.Filtered := True;
    gJahresFilter := 1900;
    Form1.geschachtelt1Click(nil);
    Check(DruckvorschauForm.Visible, 'Geschachtelte Vorschau mit Jahresfilter');
    Check(Pos('NACHTEST2', UpperCase(DruckvorschauForm.ListenZeilen.Text)) > 0,
      'Kind vor dem Jahresfilter bleibt enthalten');
    Check(Pos('NACHTEST7', UpperCase(DruckvorschauForm.ListenZeilen.Text)) = 0,
      'Enkel nach dem Jahresfilter wird ausgelassen');
    Check(DataModule2.tblPersonen6.Filtered and
      (DataModule2.tblPersonen6.Filter = 'Nummer > 0') and
      DataModule2.tblPersonen7.Filtered and
      (DataModule2.tblPersonen7.Filter = 'Nummer > 0'),
      'Vorherige Filter der Hilfscursor werden wiederhergestellt');
    Check(not DataModule2.tblAusgabeZeilen.Active,
      'OUTP bleibt geschlossen');
    Check(not DataModule2.tblWeiterePersonen.Active and
      not DataModule2.tblNummernZusaetze.Active,
      'Weitere Vorschau-Arbeitstabellen bleiben geschlossen');
    CheckEquals(0, ausgabeSperre.Anzahl,
      'Keine Arbeitstabelle wird fuer die Nachfahrenliste geoeffnet');
    for i := 0 to namen.Count - 1 do
      if SameText(ChangeFileExt(namen[i], ''), 'OUTP') then
        Check(DateienGleich(IncludeTrailingPathDelimiter(pfad) + namen[i],
          IncludeTrailingPathDelimiter(TempDatenPfad) + namen[i], j),
          'OUTP-Datei bleibt unveraendert: ' + namen[i]);
    DruckvorschauForm.Close;
    gJahresFilter := 0;
    DataModule2.tblPersonen7.IndexName := '';
    for i := 1 to 8 do
    begin
      Check(DataModule2.tblPersonen7.FindKey([Basis + i]));
      DataModule2.tblPersonen7.Edit;
      DataModule2.tblPersonen7Geschlecht.AsString := Geschlechter[i];
      if i = 8 then
        DataModule2.tblPersonen7Name.AsString := 'Nach/Test8';
      DataModule2.tblPersonen7.Post;
    end;
    Check(DataModule2.tblPersonen7.FindKey([Basis + 3]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Geschlecht.AsString := 'W';
    DataModule2.tblPersonen7.Post;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([Basis + 2]));
    Check(DataModule2.tblEhen.RecordCount > 0, 'Ehe fuer Partnerpruefung sichtbar');
    Check(DataModule2.tblEhen.FindKey([Basis + 2]), 'Ehe fuer Partnerpruefung auffindbar');
    CheckEquals(Basis + 3, DataModule2.tblEhenEpnum.AsInteger,
      'Richtiger Partner fuer Plausibilitaetspruefung');
    anzahl := 0;
    DataModule2.PruefePlausibilitaetsPartner(Basis + 2, anzahl,
      Form1.BearbeitenFrame.FuegePlausibilitaetszeileHinzu,
      StandardPlausibilitaetsRegeln);
    Check(anzahl > 0, 'Partnerpruefung meldet gleiches Geschlecht');
    Check(DataModule2.tblPersonen.FindKey([Basis + 2]));
    plausRegeln := StandardPlausibilitaetsRegeln;
    plausRegeln.Partner := ProbePlausPartner;
    anzahl := 0;
    DataModule2.PruefePlausibilitaetsPartner(Basis + 2, anzahl,
      Form1.BearbeitenFrame.FuegePlausibilitaetszeileHinzu, plausRegeln);
    CheckEquals(100, anzahl, 'Partnerpruefung verwendet die uebergebene Regel');
    Check(DataModule2.tblPersonen.FindKey([Basis + 1]));
    Form1.anzeigen;
    automation.FMeldungen := 0;
    automation.FTimer.Enabled := True;
    try
      Form1.Prfen1Click(nil);
    finally
      automation.FTimer.Enabled := False;
    end;
    CheckEquals(1, automation.FMeldungen, 'Plausibilitaetspruefung abgeschlossen');
    FillChar(geschlechtGemeldet, SizeOf(geschlechtGemeldet), 0);
    namensfehlerGemeldet := False;
    for i := 1 to Form1.BearbeitenFrame.grdListe.RowCount - 1 do
      for j := 1 to 8 do
        if Form1.BearbeitenFrame.grdListe.Cells[0, i] = IntToStr(Basis + j) then
        begin
          if Form1.BearbeitenFrame.grdListe.Cells[1, i] =
            'Geschlecht fehlend oder falsch' then
            geschlechtGemeldet[j] := True;
          if (j = 8) and (Form1.BearbeitenFrame.grdListe.Cells[1, i] =
            '/ in Name') then
            namensfehlerGemeldet := True;
        end;
    for i := 1 to 6 do
      Check(not geschlechtGemeldet[i],
        'Gueltiges Geschlecht darf nicht gemeldet werden: ' + Geschlechter[i]);
    Check(geschlechtGemeldet[7], 'Ungueltiges Geschlecht wird gemeldet');
    Check(geschlechtGemeldet[8], 'Fehlendes Geschlecht wird gemeldet');
    Check(namensfehlerGemeldet, 'Andere Plausibilitaetspruefungen bleiben aktiv');

    vorher := DataModule2.tblPersonenNummer.AsInteger;
    Form1.BearbeitenFrame.grdListe.Row := 0;
    Form1.StringGrid5DblClick(nil);
    CheckEquals(vorher, DataModule2.tblPersonenNummer.AsInteger,
      'Plausibilitaetskopf navigiert nicht');
    fehlerZeile := -1;
    for i := 1 to Form1.BearbeitenFrame.grdListe.RowCount - 1 do
      if (Form1.BearbeitenFrame.grdListe.Cells[0, i] = IntToStr(Basis + 8)) and
        (Form1.BearbeitenFrame.grdListe.Cells[1, i] = '/ in Name') then
        fehlerZeile := i;
    Check(fehlerZeile > 0, 'Sprungzeile vorhanden');
    Form1.BearbeitenFrame.grdListe.Cells[0, fehlerZeile] := 'anderer Anzeigetext';
    Form1.BearbeitenFrame.grdListe.Row := fehlerZeile;
    Form1.StringGrid5DblClick(nil);
    CheckEquals(Basis + 8, DataModule2.tblPersonenNummer.AsInteger,
      'Sprung verwendet die gespeicherte Nummer, nicht den Anzeigetext');
    schliessen := nil;
    for i := 0 to Form1.BearbeitenFrame.grdListe.ControlCount - 1 do
      if Form1.BearbeitenFrame.grdListe.Controls[i] is TSpeedButton then
        schliessen := TSpeedButton(Form1.BearbeitenFrame.grdListe.Controls[i]);
    Check(Assigned(schliessen) and schliessen.Visible,
      'Schliessknopf wird mit der Liste angezeigt');
    SendMessage(Form1.BearbeitenFrame.grdListe.Handle, WM_LBUTTONDOWN,
      MK_LBUTTON, MakeLong(schliessen.Left + schliessen.Width div 2,
        schliessen.Top + schliessen.Height div 2));
    SendMessage(Form1.BearbeitenFrame.grdListe.Handle, WM_LBUTTONUP, 0,
      MakeLong(schliessen.Left + schliessen.Width div 2,
        schliessen.Top + schliessen.Height div 2));
    Check(not Form1.BearbeitenFrame.grdListe.Visible,
      'Schliessknopf verbirgt die Liste');
    Form1.anzeigen1Click(nil);
    Check(Form1.BearbeitenFrame.grdListe.Visible and schliessen.Visible,
      'Liste und Schliessknopf sind erneut anzeigbar');
    alteRasterbreite := Form1.BearbeitenFrame.grdListe.Width;
    try
      Form1.BearbeitenFrame.grdListe.Width := alteRasterbreite + 40;
      Check(schliessen.Left + schliessen.Width <=
        Form1.BearbeitenFrame.grdListe.ClientWidth,
        'Schliessknopf bleibt im Raster');
      Check(schliessen.Left + schliessen.Width >=
        Form1.BearbeitenFrame.grdListe.ClientWidth - 2,
        'Schliessknopf bleibt rechts verankert');
      SendMessage(Form1.BearbeitenFrame.grdListe.Handle, WM_LBUTTONDOWN,
        MK_LBUTTON, MakeLong(schliessen.Left + schliessen.Width div 2,
          schliessen.Top + schliessen.Height div 2));
      SendMessage(Form1.BearbeitenFrame.grdListe.Handle, WM_LBUTTONUP, 0,
        MakeLong(schliessen.Left + schliessen.Width div 2,
          schliessen.Top + schliessen.Height div 2));
      Check(not Form1.BearbeitenFrame.grdListe.Visible,
        'Maus schliesst auch nach Groessenaenderung');
    finally
      Form1.BearbeitenFrame.grdListe.Width := alteRasterbreite;
    end;
    Form1.anzeigen1Click(nil);
    SendMessage(Form1.BearbeitenFrame.grdListe.Handle, WM_KEYDOWN, VK_ESCAPE, 0);
    Check(not Form1.BearbeitenFrame.grdListe.Visible, 'Escape schliesst weiterhin');
    Form1.anzeigen1Click(nil);
    Form1.BearbeitenFrame.VerwerfeListenSprungdaten;
    Form1.BearbeitenFrame.grdListe.Cells[0, fehlerZeile] := IntToStr(Basis + 7);
    Form1.StringGrid5DblClick(nil);
    CheckEquals(Basis + 8, DataModule2.tblPersonenNummer.AsInteger,
      'Text allein ist nach Verwerfen kein Sprungziel');
    Form1.BearbeitenFrame.SetzeListenSprungnummer(fehlerZeile, Basis + 7);
    Form1.StringGrid5DblClick(nil);
    CheckEquals(Basis + 7, DataModule2.tblPersonenNummer.AsInteger,
      'Andere Listen navigieren ueber ihr explizites Sprungziel');
    Form1.BearbeitenFrame.grdListe.Cells[0, fehlerZeile] := 'kein Sprung';
    Form1.StringGrid5DblClick(nil);
    CheckEquals(Basis + 7, DataModule2.tblPersonenNummer.AsInteger,
      'Anzeigeaenderung beeinflusst das andere Sprungziel nicht');

    Check(DataModule2.tblPersonen7.FindKey([Basis + 3]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Geschlecht.AsString := 'W';
    DataModule2.tblPersonen7.Post;
    Check(DataModule2.tblPersonen7.FindKey([Basis + 5]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Mutter.AsInteger := Basis + 3;
    DataModule2.tblPersonen7Geschlecht.AsString := 'W';
    DataModule2.tblPersonen7.Post;
    DataModule2.tblPersonen.Refresh;
    Check(DataModule2.tblPersonen.FindKey([Basis + 4]));
    verwandtschaftsKette := TVerwandtschaftsKette.Create;
    try
      DataModule2.LeseVerwandteFuerNichtenNeffen(Basis + 7, Basis + 2,
        Basis + 3, True, verwandtschaftsKette.FuegeHinzu);
      CheckEquals(IntToStr(Basis + 4) + '*', verwandtschaftsKette.Wert,
        'Geschwisterkette schliesst die Startperson aus');
    finally
      verwandtschaftsKette.Free;
    end;
    verwandtschaftsKette := TVerwandtschaftsKette.Create;
    try
      DataModule2.LeseNichtenNeffen(IntToStr(Basis + 3) + '*',
        Basis + 4, False, verwandtschaftsKette.FuegeHinzu);
      CheckEquals('', verwandtschaftsKette.Wert,
        'Muttersuche verwendet historisch das Vaterfeld als Abbruchbedingung');
    finally
      verwandtschaftsKette.Free;
    end;
    Form1.anzeigen;
    Form1.Basen1Click(nil);
    Check(Pos('Base(n) von ', Form1.BearbeitenFrame.grdListe.Cells[1, 0]) = 1);
    CheckEquals('Tante(n):', Form1.BearbeitenFrame.grdListe.Cells[1, 2]);
    fehlerZeile := -1;
    for i := 1 to Form1.BearbeitenFrame.grdListe.RowCount - 1 do
      if Form1.BearbeitenFrame.grdListe.Cells[0, i] = IntToStr(Basis + 5) then
        fehlerZeile := i;
    Check(fehlerZeile > 0, 'Cousine erscheint in der Verwandtenliste');
    Form1.BearbeitenFrame.grdListe.Cells[0, fehlerZeile] := 'Cousine';
    Form1.BearbeitenFrame.grdListe.Row := fehlerZeile;
    Form1.StringGrid5DblClick(nil);
    CheckEquals(Basis + 5, DataModule2.tblPersonenNummer.AsInteger,
      'Cousinenliste navigiert ueber gespeicherte Personennummer');

    if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen.Post;
    Check(DataModule2.tblPersonen.FindKey([Basis + 4]));
    Check(DataModule2.tblPersonen7.FindKey([Basis + 3]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Geschlecht.AsString := 'M';
    DataModule2.tblPersonen7.Post;
    Check(DataModule2.tblPersonen7.FindKey([Basis + 5]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Mutter.Clear;
    DataModule2.tblPersonen7Vater.AsInteger := Basis + 3;
    DataModule2.tblPersonen7Geschlecht.AsString := 'M';
    DataModule2.tblPersonen7.Post;
    DataModule2.tblPersonen.Refresh;
    Check(DataModule2.tblPersonen.FindKey([Basis + 4]));
    verwandtschaftsKette := TVerwandtschaftsKette.Create;
    try
      DataModule2.LeseCousinen(IntToStr(Basis + 3) + '*' +
        IntToStr(Basis + 3) + '*', '', 'M', verwandtschaftsKette.FuegeHinzu);
      CheckEquals(IntToStr(Basis + 5) + '*', verwandtschaftsKette.Wert,
        'Wiederholte Elterngeschwister liefern Cousins nur einmal');
    finally
      verwandtschaftsKette.Free;
    end;
    Check(DataModule2.tblPersonen7.FindKey([Basis + 8]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Vater.AsInteger := Basis + 3;
    DataModule2.tblPersonen7Geschlecht.AsString := 'W';
    DataModule2.tblPersonen7.Post;
    try
      verwandtschaftsKette := TVerwandtschaftsKette.Create;
      try
        DataModule2.LeseNichtenNeffen(IntToStr(Basis + 3) + '*',
          Basis + 4, False, verwandtschaftsKette.FuegeHinzu);
        Check(Pos(IntToStr(Basis + 5) + '*', verwandtschaftsKette.Wert) > 0);
        Check(Pos(IntToStr(Basis + 8) + '*', verwandtschaftsKette.Wert) > 0);
      finally
        verwandtschaftsKette.Free;
      end;
      verwandtschaftsKette := TVerwandtschaftsKette.Create;
      try
        DataModule2.LeseNichtenNeffen(IntToStr(Basis + 3) + '*',
          Basis + 4, True, verwandtschaftsKette.FuegeHinzu);
        CheckEquals(IntToStr(Basis + 5) + '*', verwandtschaftsKette.Wert,
          'Neffensuche filtert weibliche Kinder');
      finally
        verwandtschaftsKette.Free;
      end;
      verwandtenErgebnis := TVerwandtenErgebnis.Create;
      try
        DataModule2.LeseVerwandteAusKette(IntToStr(Basis + 5) + '*' +
          IntToStr(Basis + 8) + '*', Basis + 4, vfNeffen,
          verwandtenErgebnis.Hinzufuegen);
        CheckEquals(IntToStr(Basis + 5) + ';', verwandtenErgebnis.Nummern);
        verwandtenErgebnis.Nummern := '';
        DataModule2.LeseVerwandteAusKette(IntToStr(Basis + 5) + '*' +
          IntToStr(Basis + 8) + '*', Basis + 4, vfNichten,
          verwandtenErgebnis.Hinzufuegen);
        CheckEquals(IntToStr(Basis + 8) + ';', verwandtenErgebnis.Nummern);
        verwandtenErgebnis.Nummern := '';
        DataModule2.LeseVerwandteAusKette(IntToStr(Basis + 5) + '*',
          Basis + 3, vfNeffen, verwandtenErgebnis.Hinzufuegen);
        CheckEquals('', verwandtenErgebnis.Nummern, 'Eigene Kinder auslassen');
      finally
        verwandtenErgebnis.Free;
      end;
    finally
      Check(DataModule2.tblPersonen7.FindKey([Basis + 8]));
      DataModule2.tblPersonen7.Edit;
      DataModule2.tblPersonen7Vater.Clear;
      DataModule2.tblPersonen7Geschlecht.AsString := 'M';
      DataModule2.tblPersonen7.Post;
    end;
    Form1.anzeigen;
    Form1.Vettern1Click(nil);
    Check(Pos('Vetter(n) von ', Form1.BearbeitenFrame.grdListe.Cells[1, 0]) = 1);
    CheckEquals('Onkel:', Form1.BearbeitenFrame.grdListe.Cells[1, 2]);
    fehlerZeile := -1;
    for i := 1 to Form1.BearbeitenFrame.grdListe.RowCount - 1 do
      if Form1.BearbeitenFrame.grdListe.Cells[0, i] = IntToStr(Basis + 5) then
        fehlerZeile := i;
    Check(fehlerZeile > 0, 'Cousin erscheint in der Verwandtenliste');
    Form1.BearbeitenFrame.grdListe.Cells[0, fehlerZeile] := 'Cousin';
    Form1.BearbeitenFrame.grdListe.Row := fehlerZeile;
    Form1.StringGrid5DblClick(nil);
    CheckEquals(Basis + 5, DataModule2.tblPersonenNummer.AsInteger,
      'Cousinliste navigiert ueber gespeicherte Personennummer');

    namenDialog := TForm28.Create(nil);
    try
      namenDialog.lstNamen.Items.Add('NachTest1');
      namenDialog.lstNamen.ItemIndex := 0;
      namenDialog.chkGenau.Checked := True;
      vorher := DataModule2.tblPersonenNummer.AsInteger;
      namenDialog.btnSuchenClick(nil);
      CheckEquals(vorher, DataModule2.tblPersonenNummer.AsInteger);
      Check(not DataModule2.tblPersonen.ControlsDisabled);
      CheckEquals('Name: NachTest1', Form1.BearbeitenFrame.grdListe.Cells[1, 0]);
      PruefeSprungzeile(Basis + 1, 'Namensliste');
    finally
      namenDialog.Free;
    end;
    berufDialog := TForm36.Create(nil);
    try
      berufDialog.lstBerufe.Items.Add('Testberuf');
      berufDialog.lstBerufe.ItemIndex := 0;
      berufDialog.chkGenau.Checked := True;
      berufDialog.btnSuchenClick(nil);
      CheckEquals(Basis + 1, DataModule2.tblPersonenNummer.AsInteger,
        'Berufssuche stellt die aktuelle Person wieder her');
      Check(not DataModule2.tblPersonen.ControlsDisabled);
      i := 1;
      while (i < Form1.BearbeitenFrame.grdListe.RowCount) and
        (Form1.BearbeitenFrame.grdListe.Cells[0, i] <> IntToStr(Basis + 1)) do
        Inc(i);
      Check(i < Form1.BearbeitenFrame.grdListe.RowCount);
      CheckEquals('* 1890', Form1.BearbeitenFrame.grdListe.Cells[2, i]);
      PruefeSprungzeile(Basis + 1, 'Berufsliste');
    finally
      berufDialog.Free;
    end;
    hofDialog := TForm39.Create(nil);
    try
      hofDialog.lstHofnamen.Items.Add('Testhof');
      hofDialog.lstHofnamen.ItemIndex := 0;
      hofDialog.chkGenau.Checked := True;
      vorher := DataModule2.tblPersonenNummer.AsInteger;
      hofDialog.btnSuchenClick(nil);
      CheckEquals(vorher, DataModule2.tblPersonenNummer.AsInteger);
      Check(not DataModule2.tblPersonen.ControlsDisabled);
      CheckEquals('Hofname: Testhof', Form1.BearbeitenFrame.grdListe.Cells[1, 0]);
      PruefeSprungzeile(Basis + 1, 'Hofnamenliste');
    finally
      hofDialog.Free;
    end;

    DataModule2.tblPersonen7.IndexName := '';
    Check(DataModule2.tblPersonen7.FindKey([Basis + 8]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Vater.Clear;
    DataModule2.tblPersonen7Mutter.AsInteger := Basis + 3;
    DataModule2.tblPersonen7Gebjahr.AsString := '1999';
    DataModule2.tblPersonen7Taufjahr.AsString := '2000';
    DataModule2.tblPersonen7.Post;
    DataModule2.tblPersonen.Refresh;
    Check(DataModule2.tblPersonen.FindKey([Basis + 4]));
    sortierFortschritt := TSicherungsKommentarTest.Create;
    familienNummerierung := TFamilienNummerierung.Create;
    try
      DataModule2.OrdneEhenUndKinder(sortierFortschritt.Fortschritt,
        ErzeugeFamiliennummerierungsRegeln(familienNummerierung));
      Check(Pos('1;', sortierFortschritt.Fortschritte) = 1, 'Sortierfortschritt beginnt bei 1');
      CheckEquals(Basis + 4, DataModule2.tblPersonenNummer.AsInteger,
        'Sortierung stellt die ausgewaehlte Person wieder her');
      Check(DataModule2.tblEhen.MasterSource = DataModule2.dscPersonen);
      Check(not DataModule2.tblPersonen.ControlsDisabled);
      DataModule2.tblPersonen7.Refresh;
      DataModule2.tblPersonen7.IndexName := '';
      Check(DataModule2.tblPersonen7.FindKey([Basis + 2]));
      ersteNummer := DataModule2.tblPersonen7Indt.AsString;
      Check(DataModule2.tblPersonen7.FindKey([Basis + 3]));
      zweiteNummer := DataModule2.tblPersonen7Indt.AsString;
      Check(((ersteNummer = '01') and (zweiteNummer = '02')) or
        ((ersteNummer = '02') and (zweiteNummer = '01')),
        'Geschwister werden je Vater durchnummeriert');
      Check(DataModule2.tblPersonen7.FindKey([Basis + 8]));
      CheckEquals('2000', DataModule2.tblPersonen7Indj.AsString);
      CheckEquals('01', DataModule2.tblPersonen7Indt.AsString,
        'Kind ohne Vater wird nach Mutter nummeriert');
      DataModule2.tblEhen4.Refresh;
      DataModule2.tblEhen4.IndexName := 'num';
      Check(DataModule2.tblEhen4.FindKey([Basis + 1]));
      ersteNummer := DataModule2.tblEhen4Indm.AsString;
      DataModule2.tblEhen4.Next;
      CheckEquals(Basis + 1, DataModule2.tblEhen4Nummer.AsInteger);
      zweiteNummer := DataModule2.tblEhen4Indm.AsString;
      Check(((ersteNummer = '01') and (zweiteNummer = '02')) or
        ((ersteNummer = '02') and (zweiteNummer = '01')),
        'Ehen werden je Person durchnummeriert');
    finally
      familienNummerierung.Free;
      sortierFortschritt.Free;
    end;

    Check(DataModule2.tblPersonen7.FindKey([Basis + 1]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Gebjahr.AsString := '1900';
    DataModule2.tblPersonen7Stjahr.AsString := '1899';
    DataModule2.tblPersonen7Stmonat.Clear;
    DataModule2.tblPersonen7.Post;
    Check(DataModule2.tblPersonen7.FindKey([Basis + 3]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Gebjahr.AsString := '1890';
    DataModule2.tblPersonen7Stjahr.AsString := '1900';
    DataModule2.tblPersonen7Stmonat.AsString := '02';
    DataModule2.tblPersonen7.Post;
    Check(DataModule2.tblPersonen7.FindKey([Basis + 2]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Gebjahr.AsString := '1900';
    DataModule2.tblPersonen7Gebmonat.AsString := '03';
    DataModule2.tblPersonen7Mutter.AsInteger := Basis + 3;
    DataModule2.tblPersonen7.Post;
    DataModule2.tblPersonen.Refresh;
    plausErgebnis := TPlausibilitaetsErgebnis.Create;
    try
      Check(DataModule2.tblPersonen.FindKey([Basis + 2]));
      anzahl := 0;
      DataModule2.PruefeElternLebenszeit(Basis + 2, True, anzahl,
        plausErgebnis.Melden, StandardPlausibilitaetsRegeln);
      CheckEquals(3, anzahl);
      CheckEquals(IntToStr(Basis + 2) + ':Kind vor Vater geboren;' +
        IntToStr(Basis + 2) + ':Kind vor Vater geboren;' +
        IntToStr(Basis + 2) + ':Vater bei Geb.d.Kindes >= 1 J. tot ?;',
        plausErgebnis.Meldungen);
      CheckEquals(Basis + 2, DataModule2.tblPersonenNummer.AsInteger);
      plausErgebnis.Meldungen := '';
      plausErgebnis.Anzahl := 0;
      anzahl := 0;
      DataModule2.PruefeElternLebenszeit(Basis + 2, False, anzahl,
        plausErgebnis.Melden, StandardPlausibilitaetsRegeln);
      CheckEquals(1, anzahl);
      CheckEquals(IntToStr(Basis + 2) + ':Mutter bei Geb.d.Kindes tot;',
        plausErgebnis.Meldungen);
      CheckEquals(Basis + 2, DataModule2.tblPersonenNummer.AsInteger);
      Check(DataModule2.tblPersonen7.FindKey([Basis + 3]));
      DataModule2.tblPersonen7.Edit;
      DataModule2.tblPersonen7Stmonat.AsString := 'xx';
      DataModule2.tblPersonen7.Post;
      DataModule2.tblPersonen.Refresh;
      Check(DataModule2.tblPersonen.FindKey([Basis + 2]));
      plausErgebnis.Meldungen := '';
      anzahl := 0;
      DataModule2.PruefeElternLebenszeit(Basis + 2, False, anzahl,
        plausErgebnis.Melden, StandardPlausibilitaetsRegeln);
      CheckEquals(0, anzahl);
      CheckEquals('', plausErgebnis.Meldungen);
      CheckEquals(Basis + 3, DataModule2.tblPersonenNummer.AsInteger,
        'Fehler vor dem Ruecksprung belaesst den Elterncursor');
      Check(DataModule2.tblPersonen7.FindKey([Basis + 2]));
      DataModule2.tblPersonen7.Edit;
      DataModule2.tblPersonen7Gebjahr.AsString := 'xxxx';
      DataModule2.tblPersonen7.Post;
      Check(DataModule2.tblPersonen7.FindKey([Basis + 3]));
      DataModule2.tblPersonen7.Edit;
      DataModule2.tblPersonen7Name.AsString := 'Nach/Test3';
      DataModule2.tblPersonen7.Post;
      DataModule2.tblPersonen.Refresh;
      DataModule2.tblPersonen.DisableControls;
      DataModule2.tblEhen.DisableControls;
      try
        DataModule2.BereitePlausibilitaetslaufVor;
        vorher := DataModule2.tblPersonen.RecordCount;
        plausErgebnis.Meldungen := '';
        plausErgebnis.Anzahl := 0;
        anzahl := 0;
        DataModule2.PruefeAllePersonen(vorher, anzahl,
          plausErgebnis.Fortschritt, plausErgebnis.Melden,
          StandardPlausibilitaetsRegeln);
        Check(Pos(IntToStr(Basis + 2) + ':Schreibfehler in Datum o.' +
          #228 + '.;', plausErgebnis.Meldungen) > 0,
          'Datumsfehler wird fuer die aktuelle Person gemeldet');
        Check(Pos(IntToStr(Basis + 3) + ':/ in Name;', plausErgebnis.Meldungen) > 0,
          'Nach einem Datumsfehler werden weitere Personen geprueft');
        CheckEquals(vorher, plausErgebnis.Gesamt);
        CheckEquals(vorher, plausErgebnis.Bearbeitet);
        Check(DataModule2.tblPersonen.Eof, 'Der Lauf endet nach dem letzten Satz');
      finally
        DataModule2.tblPersonen.EnableControls;
        DataModule2.tblEhen.EnableControls;
      end;
    finally
      plausErgebnis.Free;
    end;
    Check(DataModule2.tblPersonen.FindKey([Basis + 1]));
    DataModule2.tblEhen.First;
    Check(not DataModule2.tblEhen.Eof, 'Ehe fuer Listenfeldtest');
    listenfelder[lefBestattungsquelle] := DataModule2.tblPersonenQuelleb;
    listenfelder[lefHeiratsquelle] := DataModule2.tblEhenHqu;
    listenfelder[lefTaufquelle] := DataModule2.tblPersonenQuellet;
    listenfelder[lefSterbequelle] := DataModule2.tblPersonenQuelles;
    listenfelder[lefQuelle] := DataModule2.tblPersonenQuelle;
    listenfelder[lefStandesamtsquelle] := DataModule2.tblEhenSaqu;
    listenfelder[lefScheidungsquelle] := DataModule2.tblEhenSchqu;
    listenfelder[lefGeburtsquelle] := DataModule2.tblPersonenQuelleg;
    listenfelder[lefScheidungsort] := DataModule2.tblEhenSchort;
    listenfelder[lefHeiratsort] := DataModule2.tblEhenHort;
    listenfelder[lefStandesamtsort] := DataModule2.tblEhenSaort;
    listenfelder[lefNachname] := DataModule2.tblPersonenName;
    listenfelder[lefGeburtsort] := DataModule2.tblPersonenGebort;
    listenfelder[lefTaufort] := DataModule2.tblPersonenTaufort;
    listenfelder[lefSterbeort] := DataModule2.tblPersonenStort;
    listenfelder[lefBestattungsort] := DataModule2.tblPersonenBegort;
    for listenfeld := Low(TListenEingabefeld) to High(TListenEingabefeld) do
    begin
      listenfelder[listenfeld].DataSet.Edit;
      listenfelder[listenfeld].AsString := 'Testwert';
      listenfelder[listenfeld].DataSet.Post;
      DataModule2.LeereListenEingabefeld(listenfeld);
      CheckEquals('', listenfelder[listenfeld].AsString, 'Listenfeld geleert');
    end;
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenQuelle.AsString := 'Bleibt';
    DataModule2.tblPersonen.Post;
    taste := 'x';
    Form1.DBLookupComboBox22KeyPress(nil, taste);
    CheckEquals('Bleibt', DataModule2.tblPersonenQuelle.AsString);
    taste := ' ';
    Form1.DBLookupComboBox22KeyPress(nil, taste);
    CheckEquals('', DataModule2.tblPersonenQuelle.AsString);
    quellenfelder[qefPerson] := DataModule2.tblPersonenQuelle;
    quellenfelder[qefGeburt] := DataModule2.tblPersonenQuelleg;
    quellenfelder[qefTaufe] := DataModule2.tblPersonenQuellet;
    quellenfelder[qefTod] := DataModule2.tblPersonenQuelles;
    quellenfelder[qefBestattung] := DataModule2.tblPersonenQuelleb;
    quellenfelder[qefHeirat] := DataModule2.tblEhenHqu;
    quellenfelder[qefStandesamt] := DataModule2.tblEhenSaqu;
    quellenfelder[qefScheidung] := DataModule2.tblEhenSchqu;
    DataModule2.tblGedcomQuellenTitel.Open;
    DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
    Check(not DataModule2.tblGedcomQuellenTitel.FindKey(['TestQuelle930000']));
    try
      for quelle := qefPerson to qefBestattung do
      begin
        Check(DataModule2.BereitePersonenQuellenEingabeVor(
          DataModule2.tblPersonen, quelle, ' TestQuelle930000 ', True));
        CheckEquals(' TestQuelle930000', quellenfelder[quelle].AsString);
      end;
      DataModule2.RegistriereQuellenEingabe(' TestQuelle930000 ');
      Form1.DetailsFrame.cmbWert12.Text := ' TestQuelle930000 ';
      Form1.SchreibeQuellenfeld(Form1.DetailsFrame.cmbWert12);
      CheckEquals(' TestQuelle930000', DataModule2.tblPersonenQuelleg.AsString,
        'Quellenfeld im Formular schreibt das Geburtsquellenfeld');
      CheckFalse(DataModule2.BereitePersonenQuellenEingabeVor(
        DataModule2.tblPersonen, qefKeines, ' TestQuelle930000 ', True),
        'Ungueltiges Quellenfeld wird nicht registriert');
      CheckFalse(DataModule2.BereitePersonenQuellenEingabeVor(
        DataModule2.tblPersonen, qefPerson, '   ', True),
        'Leerer Titel wird nicht registriert');
      for quelle := qefHeirat to qefScheidung do
      begin
        DataModule2.BeginneEhequelle(DataModule2.tblEhen);
        DataModule2.SpeichereEhequelle(DataModule2.tblEhen, quelle, 'Ehequelle');
        CheckEquals('Ehequelle', quellenfelder[quelle].AsString);
        Check(DataModule2.tblEhen.State = dsBrowse, 'Ehequelle ist gespeichert');
      end;
      DataModule2.BereiteDirekteQuelleneingabeVor(True);
      Check(not DataModule2.tblGedcomQuellenTitel.FindKey([' DirektQuelle930000']),
        'Direktquelle ist neu');
      DataModule2.SpeichereDirekteQuelle(qefPerson, ' DirektQuelle930000');
      CheckEquals('1', quellenfelder[qefPerson].AsString,
        'Neue Direktquelle zaehlt als eins');
      Check(DataModule2.tblGedcomQuellenTitel.FindKey([' DirektQuelle930000']),
        'Direktquelle wird unveraendert registriert');
      vorher := DataModule2.tblGedcomQuellenTitel.RecordCount;
      for quelle := qefPerson to qefScheidung do
      begin
        DataModule2.SpeichereDirekteQuelle(quelle, ' DirektQuelle930000');
        CheckEquals('0', quellenfelder[quelle].AsString,
          'Bekannte Direktquelle zaehlt als null');
        Check(quellenfelder[quelle].DataSet.State = dsBrowse,
          'Direktquelle ist gespeichert');
      end;
      CheckEquals(vorher, DataModule2.tblGedcomQuellenTitel.RecordCount,
        'Direktquelle wird nicht doppelt angelegt');
      DataModule2.BereiteDirekteQuelleneingabeVor(False);
    finally
      if DataModule2.tblEhen.State in [dsEdit, dsInsert] then
        DataModule2.tblEhen.Cancel;
      DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
      if DataModule2.tblGedcomQuellenTitel.FindKey(['TestQuelle930000']) then
        DataModule2.tblGedcomQuellenTitel.Delete;
      if DataModule2.tblGedcomQuellenTitel.FindKey([' DirektQuelle930000']) then
        DataModule2.tblGedcomQuellenTitel.Delete;
    end;
    DataModule2.tblPersonen.Edit;
    for quelle := qefPerson to qefBestattung do
      quellenfelder[quelle].AsString := ' ';
    quellenfelder[qefGeburt].AsString := 'Quelle bleibt';
    DataModule2.tblPersonen.Post;
    vorher := -1;
    DataModule2.SchliesseBearbeitungMitQuellenAb(DataModule2.tblPersonen, vorher);
    CheckEquals(Basis + 1, vorher, 'Bearbeitete Person wird gemerkt');
    Check(DataModule2.tblPersonen.State = dsBrowse, 'Bearbeitung ist gespeichert');
    for quelle := qefPerson to qefBestattung do
      if quelle = qefGeburt then
        CheckEquals('Quelle bleibt', quellenfelder[quelle].AsString)
      else
        CheckEquals('', quellenfelder[quelle].AsString, 'Leere Quelle');
    ortsfelder[oefGeburt] := DataModule2.tblPersonenGebort;
    ortsfelder[oefTaufe] := DataModule2.tblPersonenTaufort;
    ortsfelder[oefTod] := DataModule2.tblPersonenStort;
    ortsfelder[oefBestattung] := DataModule2.tblPersonenBegort;
    ortsfelder[oefHeirat] := DataModule2.tblEhenHort;
    ortsfelder[oefStandesamt] := DataModule2.tblEhenSaort;
    ortsfelder[oefScheidung] := DataModule2.tblEhenSchort;
    ortsfelder[oefAdresse] := DataModule2.tblPersonenOrt;
    ortsdateiOffen := DataModule2.tblOrte.Active;
    altOrteIndex := DataModule2.tblOrte.IndexName;
    nameEingefuegt := False;
    try
      DataModule2.BereiteDirekteOrtseingabeVor;
      DataModule2.tblOrte.IndexName := 'ort_';
      Check(not DataModule2.tblOrte.FindKey([' DirektOrt930000']),
        'Direktort ist neu');
      DataModule2.SpeichereDirektenOrt(oefGeburt, ' DirektOrt930000');
      nameEingefuegt := True;
      Check(DataModule2.tblOrte.FindKey([' DirektOrt930000']),
        'Direktort wird unveraendert registriert');
      vorher := DataModule2.tblOrte.RecordCount;
      for ortsfeld := oefGeburt to oefAdresse do
      begin
        DataModule2.SpeichereDirektenOrt(ortsfeld, ' DirektOrt930000');
        CheckEquals(' DirektOrt930000', ortsfelder[ortsfeld].AsString,
          'Direktort wird in ausgewaehltem Feld gespeichert');
        Check(ortsfelder[ortsfeld].DataSet.State = dsBrowse,
          'Direktort ist gespeichert');
      end;
      CheckEquals(vorher, DataModule2.tblOrte.RecordCount,
        'Direktort wird nicht doppelt angelegt');
    finally
      if nameEingefuegt and DataModule2.tblOrte.FindKey([' DirektOrt930000']) then
        DataModule2.tblOrte.Delete;
      DataModule2.tblOrte.IndexName := altOrteIndex;
      if not ortsdateiOffen then DataModule2.tblOrte.Close;
    end;
    DataModule2.tblPersonen7.IndexName := '';
    Check(DataModule2.tblPersonen7.FindKey([Basis + 2]));
    DataModule2.tblEhen4.IndexName := 'num';
    DataModule2.tblEhen4.Append;
    DataModule2.tblEhen4Nummer.AsInteger := Basis + 2;
    DataModule2.tblEhen4Epnum.AsInteger := Basis + 2;
    DataModule2.tblEhen4Verbind.AsString := 'Ehes';
    DataModule2.tblEhen4Sajahr.AsString := '1910';
    DataModule2.tblEhen4Saort.AsString := 'Testort';
    DataModule2.tblEhen4.Post;
    DataModule2.tblVorfahren.Open;
    DataModule2.tblVorfahren.Close;
    DataModule2.tblVorfahren.EmptyTable;
    DataModule2.tblVorfahren.Open;
    DataModule2.tblVorfahren.Append;
    DataModule2.tblVorfahrenLfdn.AsInteger := 1;
    DataModule2.tblVorfahrenKek.AsFloat := 1;
    DataModule2.tblVorfahren.Post;
    DataModule2.tblAusgabeZeilen.Open;
    DataModule2.tblAusgabeZeilen.Append;
    DataModule2.tblAusgabeZeilenZeile.AsString := 'Ausgangszeile';
    DataModule2.tblAusgabeZeilen.Post;
    sortierteEhen := TStringList.Create;
    try
      Check(DataModule2.BereiteVorfahreneheVor(Basis + 2, False,
        vorfahrenEhe, eheText, AHNAnzeigeVM.VorfahrenEhequelleErmitteln));
      CheckEquals('Ausgangszeile', eheText);
      CheckEquals('Testort', vorfahrenEhe.SaOrt);
      Check(DataModule2.tblAusgabeZeilen.State = dsEdit);
      eheNummer := 'vorher';
      eheDatum := 'vorher';
      eheText := AHNAnzeigeVM.VorfahrenEhezeile(vorfahrenEhe, eheText, '',
        False, False, eheNummer, eheDatum);
      DataModule2.SchreibeVorfahrenehe(eheText, eheNummer, sortierteEhen);
      Check(DataModule2.tblAusgabeZeilen.State = dsBrowse);
      CheckEquals(eheText, DataModule2.tblAusgabeZeilenZeile.AsString);
      CheckEquals(1, sortierteEhen.Count);
      CheckEquals(eheNummer + #15 + AHNHelpers.Zahl25(1), sortierteEhen[0]);
      Check(not DataModule2.BereiteVorfahreneheVor(0, False,
        vorfahrenEhe, eheText, AHNAnzeigeVM.VorfahrenEhequelleErmitteln));
    finally
      sortierteEhen.Free;
    end;
  finally
    automation.FTimer.Enabled := False;
    menueAutomation.FTimer.Enabled := False;
    if DruckvorschauForm.Visible then DruckvorschauForm.Close;
    DataModule2.tblAusgabeZeilen.BeforeOpen := altVorOeffnen;
    DataModule2.tblWeiterePersonen.BeforeOpen := altWeitereOeffnen;
    DataModule2.tblNummernZusaetze.BeforeOpen := altNummernOeffnen;
    ausgabeSperre.Free;
    Form19.Free;
    Form19 := altDialog;
    DataModule2.tblPersonen6.Filtered := False;
    DataModule2.tblPersonen6.Filter := alterPersonenfilter;
    DataModule2.tblPersonen6.Filtered := vorherGefiltert;
    DataModule2.tblPersonen7.Filtered := False;
    DataModule2.tblPersonen7.Filter := alterPersonenfilter7;
    DataModule2.tblPersonen7.Filtered := vorherGefiltert7;
    if gesichert then
    begin
      DataModule2.tblAusgabeZeilen.Close;
      anzahl := 0;
      for i := 0 to DataModule2.ComponentCount - 1 do
        if (DataModule2.Components[i] is TTable) and
           (SameText(ExtractFileName(TTable(DataModule2.Components[i]).TableName),
              'AWD.DB') or
            SameText(ExtractFileName(TTable(DataModule2.Components[i]).TableName),
              'MRG.DB')) then
        begin
          SetLength(tabellen, anzahl + 1);
          SetLength(aktiv, anzahl + 1);
          tabellen[anzahl] := TTable(DataModule2.Components[i]);
          aktiv[anzahl] := tabellen[anzahl].Active;
          tabellen[anzahl].Close;
          Inc(anzahl);
        end;
      StelleListenArbeitsfamilienWiederHer(TempDatenPfad, pfad, namen);
      StelleListenArbeitsfamilienWiederHer(TempDatenPfad, pfad, namen, True);
      for j := 0 to anzahl - 1 do
        if aktiv[j] then tabellen[j].Open;
      DataModule2.tblAusgabeZeilen.IndexName := altAusgabeIndex;
      DataModule2.tblPersonen.IndexName := '';
      if altePerson > 0 then DataModule2.tblPersonen.FindKey([altePerson]);
      manifestNachher := OrdnerManifest(TempDatenPfad);
      try
        Check(ManifestGleich(manifestVorher, manifestNachher, unterschied),
          'Nachfahrenliste hinterlaesst Fixture bytegleich: ' + unterschied);
      finally
        manifestNachher.Free;
      end;
    end;
    gModus := alterModus;
    gJahresFilter := alterFilter;
    automation.Free;
    menueAutomation.Free;
    manifestVorher.Free;
    for i := 0 to namen.Count - 1 do
      DeleteFile(PChar(IncludeTrailingPathDelimiter(pfad) + namen[i]));
    namen.Free;
    RemoveDir(pfad);
  end;
end;

procedure TGoldenTests.TestVorfahrenlisteMitElternUndGrossvater;
var
  automation: TAncestorDialogAutomation;
  spitzAutomation: TSpitzDialogAutomation;
  spitzLauf: TSpitzVorfahrenlaufModel;
  spitzProbe: TSpitzLaufProbe;
  duplikate: TVorfahrenDuplikateModel;
  duplikatProbe: TVorfahrenDuplikatProbe;
  personKopf: TVorfahrenPersonenKopf;
  personOptionen: TVorfahrenPersonenOptionen;
  personAnzeige: TVorfahrenPersonenAnzeige;
  lebensdaten: TVorfahrenLebensdaten;
  exportQuelle: TGedcomExportQuelle;
  arbeitsnamen, manifestNachher, vorschauTest: TStringList;
  backupPfad, unterschied, pdfPfad, nummerPuffer, datumPuffer, erwartet,
    textTest, quellenVorher, quellenLetzte, quellenTitel: string;
  i, j, altePersonNummer, tabellenAnzahl, basisIndex, alterJahresfilter,
    generationTest, nummerTest, anzahlVorher: Integer;
  personen: array[0..7] of Integer;
  personenTabellen: array of TTable;
  personenAktiv: array of Boolean;
  sichernErfolgreich, zustandGesichert: Boolean;
  vorfIndex, ausgabeIndex, alphabetIndex: string;
  personenIndex, ehenIndex, quellenIndex: string;
  alterModus: string;
  alteVorfahrenOption: Boolean;
  pdfStream: TFileStream;
  pdfKopf: array[0..4] of AnsiChar;

  procedure PruefeVertikaleVorfahrenGrafik;
  var
    bild: TBitmap;
    alteGeneration, alterBeginn, altBilder, altKek, altDatensatz, altID: Integer;
    altSkala: Extended;
    altCanvas: TCanvas;
    xRoot, xParent, yLinie, yParent, kind, i, zoom, bildAbstand,
      variante, elternIndex: Integer;
    linieGefunden: Boolean;
    spiegelQuelle: TBDENachfahrenSpiegelQuelle;
    spiegelPerson: TGrafikPersonStammdaten;
    spiegelKinder: TGrafikKinder;
    spiegelGenerationen, spiegelPersonen: Integer;
    spiegelKindGefunden: Boolean;
    anzeigePerson: TVerwandtschaftAnzeigePerson;
    grafikDialog: TTestGrafikSpeicherDialog;
    alterGrafikDialog: TSaveDialog;
    grafikCanvas: TCanvas;
    grafikTestPfad: string;
    grafikDatei: TFileStream;
    grafikSignatur: array[0..1] of Byte;

    procedure PruefeAbstaende(const AVariante: string);
    var
      zeile, andereZeile: Integer;
    begin
      for zeile := 1 to 15 do
        if gChartRasterA[zeile][3] > 0 then
          for andereZeile := zeile + 1 to 15 do
            if (gChartRasterA[andereZeile][3] > 0) and
               (gChartRasterA[zeile][1] = gChartRasterA[andereZeile][1]) then
              Check(gChartRasterA[zeile][0] <> gChartRasterA[andereZeile][0],
                AVariante + ': Personen derselben Generation duerfen nicht ueberlappen: ' +
                IntToStr(zeile) + ', ' + IntToStr(andereZeile));
    end;

    procedure PruefeGezeichneteAbstaende;
    var
      zeile, andereZeile: Integer;
    begin
      for zeile := 1 to 15 do
        if gChartRasterA[zeile][3] > 0 then
          for andereZeile := zeile + 1 to 15 do
            if (gChartRasterA[andereZeile][3] > 0) and
               (gChartRasterB[zeile][1] = gChartRasterB[andereZeile][1]) then
              Check(Abs(gChartRasterB[zeile][0] - gChartRasterB[andereZeile][0]) >=
                gIntWert1311, 'Gezeichnete Personenboxen ueberlappen nicht');
    end;
  begin
    alteGeneration := Form12.SpinEdit1.Value;
    alterBeginn := Form12.SpinEdit2.Value;
    altBilder := gSuchZaehler;
    altKek := gIntWert12;
    altDatensatz := gIntWert122;
    altID := gIntWert123;
    altSkala := gGrafikSkala;
    altCanvas := gObjTextWert13;
    bild := TBitmap.Create;
    try
      gModus := 'Vorgr2';
      gSuchZaehler := 0;
      gIntWert12 := 0;
      gIntWert122 := 0;
      gIntWert123 := 0;
      gGrafikSkala := 1;
      gIntWert1312 := 20;
      gStrWert13 := 'Arial';
      CheckEquals('Grafik horiz.', Form1.Grafikalt1.Caption);
      CheckEquals('Grafik vert.', Form1.Grafik1.Caption);
      CheckEquals('Grafik horiz.', Form1.GrafikI1.Caption);
      CheckEquals('Grafik vert.', Form1.Grafikneu1.Caption);
      Form12.SpinEdit2.Value := 1;
      Form12.SpinEdit1.Value := 2;
      Check(DataModule2.tblPersonen.FindKey([personen[0]]));
      anzeigePerson := AktuelleVerwandtschaftsperson(DataModule2);
      CheckEquals(personen[0], anzeigePerson.Nummer);
      CheckEquals('AhnenTest0', string(anzeigePerson.Name));
      Check(SucheVerwandtschaftsperson(DataModule2, personen[1], anzeigePerson));
      CheckEquals('AhnenTest1', string(anzeigePerson.Name));
      Check(DataModule2.tblPersonen.FindKey([personen[0]]));
      Form13.Vorf_erm1(3, 2);
      CheckEquals(personen[0], PInteger(@gPersonenSpiegel[0][0])^,
        'Historischer Vorfahrenspiegel beginnt bei der ausgewaehlten Person');
      CheckEquals(personen[1], PInteger(@gPersonenSpiegel[1][0])^,
        'Historischer Vorfahrenspiegel enthaelt den Vater');
      CheckEquals(personen[2], PInteger(@gPersonenSpiegel[2][0])^,
        'Historischer Vorfahrenspiegel enthaelt die Mutter');
      CheckEquals(personen[0], DataModule2.tblPersonenNummer.AsInteger,
        'Historischer Vorfahrenspiegel stellt die Person wieder her');
      spiegelQuelle := TBDENachfahrenSpiegelQuelle.Create(DataModule2);
      try
        spiegelQuelle.Oeffne(personen[1]);
        try
          spiegelPerson := spiegelQuelle.LesePerson(personen[0]);
          CheckEquals(personen[1], spiegelPerson.Vater);
          CheckEquals(personen[2], spiegelPerson.Mutter);
          spiegelKinder := spiegelQuelle.LeseKinder(personen[1], 'M');
          spiegelKindGefunden := False;
          for i := 0 to High(spiegelKinder) do
            if (spiegelKinder[i].Nummer = personen[0]) and
              (spiegelKinder[i].AndererElternteil = personen[2]) then
              spiegelKindGefunden := True;
          Check(spiegelKindGefunden, 'BDE-Quelle findet das gemeinsame Kind');
        finally
          spiegelQuelle.Schliesse(personen[1]);
        end;
        ErmittleNachfahrenspiegel(spiegelQuelle, gObjWert13, gStrTextWert13,
          personen[1], 1, spiegelGenerationen, spiegelPersonen);
        CheckEquals(1, spiegelGenerationen);
        Check(spiegelPersonen > 0);
        CheckEquals(personen[1], gObjWert13[1].Nummer);
        CheckEquals(personen[1], DataModule2.tblPersonenNummer.AsInteger);
      finally
        spiegelQuelle.Free;
      end;
      Check(DataModule2.tblPersonen.FindKey([personen[0]]));
      gObjTextWert13 := Form13.pntGrafik.Canvas;
      spitzAutomation.FTimer.Enabled := True;
      try
        Form13.Vorf_erm;
      finally
        spitzAutomation.FTimer.Enabled := False;
      end;
      CheckEquals(2, gIntWert139, 'Grafik begrenzt die Generationen');
      CheckEquals(0, gChartRasterA[4][2], 'Grosseltern ausserhalb der Grenze');

      Form12.SpinEdit1.Value := 8;
      Check(DataModule2.tblPersonen.FindKey([personen[0]]));
      gObjTextWert13 := Form13.pntGrafik.Canvas;
      spitzAutomation.FTimer.Enabled := True;
      try
        Form13.Vorf_erm;
      finally
        spitzAutomation.FTimer.Enabled := False;
      end;
      CheckEquals(4, gIntWert139, 'Vier vorhandene Generationen');
      CheckEquals(4, gChartRasterA[1][1], 'Startperson in der vierten Zeile');
      CheckEquals(1, gChartRasterA[8][1], 'Oberste Generation in der ersten Zeile');
      Check(Pos('%PDF-', GrafikPDFUeberHandler(True)) > 0,
        'Vertikale Vorfahrengrafik als PDF');
      Form13.memNotizen.Lines.Text := 'unveraendert';
      Form13.Vr2;
      grafikTestPfad := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
        'AHN_Grafik_JPEG_' + IntToStr(GetCurrentProcessId) + '.jpg';
      Check(not FileExists(grafikTestPfad), 'JPEG-Testdatei darf noch nicht existieren');
      grafikDialog := TTestGrafikSpeicherDialog.Create(nil);
      alterGrafikDialog := Form13.dlgSpeichern;
      grafikCanvas := gObjTextWert13;
      try
        Form13.dlgSpeichern := grafikDialog;
        Form13.btnJPGClick(nil);
        Check(gObjTextWert13 = grafikCanvas, 'JPEG-Abbruch stellt den Canvas wieder her');
        grafikDialog.FehlerAusloesen := True;
        try
          Form13.btnJPGClick(nil);
          Fail('Ein Fehler im JPEG-Dialog muss weitergereicht werden.');
        except
          on E: Exception do CheckEquals('Testfehler Grafikdialog', E.Message);
        end;
        Check(gObjTextWert13 = grafikCanvas, 'JPEG-Fehler stellt den Canvas wieder her');
        grafikDialog.FehlerAusloesen := False;
        grafikDialog.TestPfad := grafikTestPfad;
        Form13.btnJPGClick(nil);
        Check(gObjTextWert13 = grafikCanvas, 'JPEG-Export stellt den Canvas wieder her');
        Check(FileExists(grafikTestPfad), 'JPEG-Datei wurde gespeichert');
        grafikDatei := TFileStream.Create(grafikTestPfad, fmOpenRead or fmShareDenyWrite);
        try
          grafikDatei.ReadBuffer(grafikSignatur, SizeOf(grafikSignatur));
          CheckEquals($FF, grafikSignatur[0]);
          CheckEquals($D8, grafikSignatur[1]);
        finally
          grafikDatei.Free;
        end;
      finally
        Form13.dlgSpeichern := alterGrafikDialog;
        grafikDialog.Free;
        if FileExists(grafikTestPfad) then DeleteFile(grafikTestPfad);
      end;
      Form13.Vr2;
      CheckEquals('unveraendert', Form13.memNotizen.Lines[0],
        'Vorfahrenaufbereitung verwendet keinen Memo-Puffer');
      CheckEquals(4, gChartRasterA[1][1], 'Zeichenaufbereitung behaelt den vertikalen Offset');
      CheckEquals(1, gChartRasterA[8][1], 'Oberste Generation bleibt oben');
      CheckEquals(gChartRasterA[4][0], gChartRasterA[2][0],
        'Vater wird unter seinem ersten Elternteil angeordnet');
      CheckEquals(gChartRasterA[6][0], gChartRasterA[3][0],
        'Mutter wird unter ihrem ersten Elternteil angeordnet');
      PruefeAbstaende('Beide Zweige');

      bild.Width := 2000;
      bild.Height := 1200;
      for bildAbstand := 0 to 1 do
      begin
        gIntWert1316 := 9 * bildAbstand;
        for zoom := 0 to 2 do
        begin
          case zoom of
            0: gNumWert132 := 1;
            1: gNumWert132 := 0.63;
            2: gNumWert132 := 1.13;
          end;
          bild.Canvas.Brush.Style := bsSolid;
          bild.Canvas.Brush.Color := clWhite;
          bild.Canvas.FillRect(Rect(0, 0, bild.Width, bild.Height));
          Form13.vz2(bild.Canvas);
          xRoot := Round((gChartRasterB[1][0] + gIntWert1311 / 2) * gNumWert132);
          yLinie := Round((gChartRasterB[1][1] - gChartYAbstand / 2) * gNumWert132);
          linieGefunden := False;
          for i := 7 to 8 do
          begin
            kind := gChartRasterB[1][i];
            Check(kind > 0, 'Elternzeile vorhanden');
            xParent := Round((gChartRasterB[kind][0] + gIntWert1311 / 2) * gNumWert132);
            yParent := Round((gChartRasterB[kind][1] + gIntWert1322 * gIntWert135 +
              gIntWert135 + gChartYAbstand / 2 + gIntWert1316) * gNumWert132);
            CheckEquals(yLinie, yParent, 'Verbinder liegen auf derselben Hoehe');
            CheckEquals(Integer(clBlack), Integer(bild.Canvas.Pixels[xParent, yParent - 3]),
              'Elternverbindung erreicht die Box');
            if Abs(xParent - xRoot) > 4 then
            begin
              linieGefunden := True;
              CheckEquals(Integer(clBlack), Integer(bild.Canvas.Pixels[(xRoot + xParent) div 2, yLinie]),
                'Elternverbindung verlaeuft horizontal');
            end;
          end;
          Check(linieGefunden, 'Mindestens eine horizontale Verbindung pruefbar');
        end;
      end;
      try
        for variante := 0 to 15 do
        begin
          for elternIndex := 1 to 2 do
          begin
            Check(DataModule2.tblPersonen.FindKey([personen[elternIndex]]));
            DataModule2.tblPersonen.Edit;
            if (variante and (1 shl ((elternIndex - 1) * 2))) <> 0 then
              DataModule2.tblPersonenVater.AsInteger := personen[elternIndex * 2 + 1]
            else
              DataModule2.tblPersonenVater.AsInteger := 0;
            if (variante and (2 shl ((elternIndex - 1) * 2))) <> 0 then
              DataModule2.tblPersonenMutter.AsInteger := personen[elternIndex * 2 + 2]
            else
              DataModule2.tblPersonenMutter.AsInteger := 0;
            DataModule2.tblPersonen.Post;
          end;
          DataModule2.tblPersonen7.Refresh;
          Check(DataModule2.tblPersonen.FindKey([personen[0]]));
          gObjTextWert13 := Form13.pntGrafik.Canvas;
          spitzAutomation.FTimer.Enabled := True;
          try
            Form13.Vorf_erm;
          finally
            spitzAutomation.FTimer.Enabled := False;
          end;
          Form13.Vr2;
          PruefeAbstaende('Familienvariante ' + IntToStr(variante));
          Form13.Vr2;
          PruefeAbstaende('Neuzeichnen Variante ' + IntToStr(variante));
          bild.Canvas.Brush.Style := bsSolid;
          bild.Canvas.Brush.Color := clWhite;
          bild.Canvas.FillRect(Rect(0, 0, bild.Width, bild.Height));
          Form13.vz2(bild.Canvas);
          PruefeGezeichneteAbstaende;
        end;
      finally
        for elternIndex := 1 to 2 do
        begin
          Check(DataModule2.tblPersonen.FindKey([personen[elternIndex]]));
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenVater.AsInteger := personen[elternIndex * 2 + 1];
          DataModule2.tblPersonenMutter.AsInteger := personen[elternIndex * 2 + 2];
          DataModule2.tblPersonen.Post;
        end;
        DataModule2.tblPersonen7.Refresh;
      end;
      gModus := 'Vorgr1';
      Form12.SpinEdit1.Value := 2;
      Check(DataModule2.tblPersonen.FindKey([personen[0]]));
      gObjTextWert13 := Form13.pntGrafik.Canvas;
      spitzAutomation.FTimer.Enabled := True;
      try
        Form13.Vorf_erm;
      finally
        spitzAutomation.FTimer.Enabled := False;
      end;
      CheckEquals(2, gIntWert139, 'Horizontale Grafik begrenzt die Generationen');
      CheckEquals(0, gChartRasterA[4][2], 'Horizontale Grafik ohne Grosseltern');
      Check(Pos('%PDF-', GrafikPDFUeberHandler(False)) > 0,
        'Horizontale Vorfahrengrafik als PDF');
      Form13.memNotizen.Lines.Text := 'unveraendert';
      Form13.vr1;
      CheckEquals('unveraendert', Form13.memNotizen.Lines[0],
        'Vorfahrenaufbereitung verwendet keinen Memo-Puffer');
      CheckEquals(3, gChartRasterA[1][0], 'Proband steht links');
      CheckEquals(4, gChartRasterA[2][0], 'Eltern stehen rechts vom Probanden');
      CheckEquals(gChartRasterA[2][1], gChartRasterA[1][1],
        'Proband steht auf Hoehe des Vaters');
      try
        Form12.SpinEdit1.Value := 3;
        for variante := 0 to 15 do
        begin
          for elternIndex := 1 to 2 do
          begin
            Check(DataModule2.tblPersonen.FindKey([personen[elternIndex]]));
            DataModule2.tblPersonen.Edit;
            if (variante and (1 shl ((elternIndex - 1) * 2))) <> 0 then
              DataModule2.tblPersonenVater.AsInteger := personen[elternIndex * 2 + 1]
            else
              DataModule2.tblPersonenVater.AsInteger := 0;
            if (variante and (2 shl ((elternIndex - 1) * 2))) <> 0 then
              DataModule2.tblPersonenMutter.AsInteger := personen[elternIndex * 2 + 2]
            else
              DataModule2.tblPersonenMutter.AsInteger := 0;
            DataModule2.tblPersonen.Post;
          end;
          DataModule2.tblPersonen7.Refresh;
          Check(DataModule2.tblPersonen.FindKey([personen[0]]));
          spitzAutomation.FTimer.Enabled := True;
          try
            Form13.Vorf_erm;
          finally
            spitzAutomation.FTimer.Enabled := False;
          end;
          if variante = 0 then
          begin
            Form13.vr1;
            CheckEquals(2, gIntWert139, 'Ohne Grosseltern keine weitere Generation');
            CheckEquals(0, gChartRasterA[4][2], 'Keine leere Zusatzgeneration');
            Check(gChartRasterA[3][1] > gChartRasterA[2][1],
              'Eltern bleiben getrennt');
            Continue;
          end;
          for zoom := 0 to 1 do
          begin
            if zoom = 0 then gGrafikSkala := 0.8 else gGrafikSkala := 1.3;
            Form13.vr1;
            for i := 4 to 7 do
            begin
              if (variante and (1 shl (i - 4))) <> 0 then
                CheckEquals(personen[i - 1], gChartRasterA[i][3],
                  'Bekannter Elternteil am richtigen Platz')
              else
                CheckEquals(0, gChartRasterA[i][3],
                  'Unbekannter Elternteil bleibt leer');
              if (variante and (3 shl (((i - 4) div 2) * 2))) = 0 then
              begin
                if Odd(i) then
                  CheckEquals(0, gChartRasterA[i][1],
                    'Bei zwei fehlenden Eltern nur ein Leerplatz')
                else
                  Check(gChartRasterA[i][1] > 0,
                    'Gemeinsamer Leerplatz fuer beide fehlenden Eltern');
              end
              else
              begin
                CheckEquals(5, gChartRasterA[i][0],
                  'Elternplatz in der richtigen Generation');
                Check(gChartRasterA[i][1] > 0, 'Elternplatz vorhanden');
                if Odd(i) then
                  CheckEquals(gChartRasterA[i-1][1] + 1, gChartRasterA[i][1],
                    'Elternplaetze ohne Teilbaum stehen direkt nebeneinander');
              end;
            end;
            if (variante and 3) = 0 then
              CheckEquals(gChartRasterA[4][1] + 1, gChartRasterA[6][1],
                'Ein Leerplatz fuer das fehlende Elternpaar')
            else
              CheckEquals(gChartRasterA[5][1] + 1, gChartRasterA[6][1],
                'Benachbarte Familienzweige benoetigen keinen Zusatzplatz');
            if variante = 12 then
            begin
              CheckEquals(gChartRasterA[2][1], gChartRasterA[1][1],
                'Proband und Vater stehen wie im Original auf einer Hoehe');
              CheckEquals(gChartRasterA[2][1] + 1, gChartRasterA[3][1],
                'Mutter steht eine Zeile unter dem Vater');
              CheckEquals(gChartRasterA[3][1], gChartRasterA[6][1],
                'Mutter steht auf Hoehe ihres Vaters');
              CheckEquals(gChartRasterA[6][1] + 1, gChartRasterA[7][1],
                'Mutter ihrer Mutter folgt in der naechsten Zeile');
            end;
            bild.Canvas.Brush.Style := bsSolid;
            bild.Canvas.Brush.Color := clWhite;
            bild.Canvas.FillRect(Rect(0, 0, bild.Width, bild.Height));
            Form13.vz1(bild.Canvas);
            if (variante = 12) and (zoom = 1) and
               (GetEnvironmentVariable('AHN_GRAFIK_TEST_BILDER') = '1') then
              bild.SaveToFile(IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
                'vorfahren-originalvergleich-test.bmp');
            for i := 4 to 7 do
              if (gChartRasterA[i][3] = 0) and
                 (gChartRasterA[i][1] > 0) then
              begin
                xRoot := Round((gChartRasterB[i][0] +
                  gIntWert1311 div 2) * gNumWert132);
                yLinie := Round((gChartRasterB[i][1] +
                  (gIntWert1322 * gIntWert135 + gIntWert135 +
                   gIntWert1316) div 2) * gNumWert132);
                CheckEquals(Integer(clWhite), Integer(bild.Canvas.Pixels[xRoot, yLinie]),
                  'Leerplatz zeichnet keine erfundene Person');
              end
              else if gChartRasterA[i][3] > 0 then
              begin
                xRoot := Round((gChartRasterB[i][0] -
                  gChartXAbstand / 4) * gNumWert132);
                yLinie := Round((gChartRasterB[i][1] +
                  (gIntWert1322 * gIntWert135 + gIntWert135 +
                   gIntWert1316) / 2) * gNumWert132);
                CheckEquals(Integer(clBlack), Integer(bild.Canvas.Pixels[xRoot, yLinie]),
                  'Verbindung erreicht den bekannten Elternteil');
              end;
          end;
        end;
        Form12.SpinEdit1.Value := 2;
        for variante := 0 to 2 do
        begin
          Check(DataModule2.tblPersonen.FindKey([personen[0]]));
          DataModule2.tblPersonen.Edit;
          if variante = 0 then
          begin
            DataModule2.tblPersonenVater.AsInteger := 0;
            DataModule2.tblPersonenMutter.AsInteger := 0;
          end
          else if variante = 1 then
          begin
            DataModule2.tblPersonenVater.AsInteger := 0;
            DataModule2.tblPersonenMutter.AsInteger := personen[2];
          end
          else
          begin
            DataModule2.tblPersonenVater.AsInteger := personen[1];
            DataModule2.tblPersonenMutter.AsInteger := 0;
          end;
          DataModule2.tblPersonen.Post;
          DataModule2.tblPersonen7.Refresh;
          spitzAutomation.FTimer.Enabled := True;
          try
            Form13.Vorf_erm;
          finally
            spitzAutomation.FTimer.Enabled := False;
          end;
          Form13.vr1;
          if variante = 0 then
          begin
            CheckEquals(1, gIntWert139, 'Ohne Eltern keine weitere Generation');
            CheckEquals(0, gChartRasterA[2][2], 'Keine erfundenen Eltern');
            Continue;
          end;
          CheckEquals(4, gChartRasterA[2][0], 'Elternplatz in der richtigen Spalte');
          CheckEquals(4, gChartRasterA[3][0], 'Beide Elternplaetze in einer Spalte');
          Check(gChartRasterA[2][1] > 0, 'Vaterplatz vorhanden');
          CheckEquals(gChartRasterA[2][1] + 1, gChartRasterA[3][1],
            'Genau ein Platz fuer den fehlenden Elternteil');
        end;
      finally
        for elternIndex := 0 to 2 do
        begin
          Check(DataModule2.tblPersonen.FindKey([personen[elternIndex]]));
          DataModule2.tblPersonen.Edit;
          if elternIndex = 0 then
          begin
            DataModule2.tblPersonenVater.AsInteger := personen[1];
            DataModule2.tblPersonenMutter.AsInteger := personen[2];
          end
          else
          begin
            DataModule2.tblPersonenVater.AsInteger := personen[elternIndex * 2 + 1];
            DataModule2.tblPersonenMutter.AsInteger := personen[elternIndex * 2 + 2];
          end;
          DataModule2.tblPersonen.Post;
        end;
        DataModule2.tblPersonen7.Refresh;
      end;
      Form12.SpinEdit1.Value := 8;
      Check(DataModule2.tblPersonen.FindKey([personen[0]]));
      spitzAutomation.FTimer.Enabled := True;
      try
        Form13.Vorf_erm;
      finally
        spitzAutomation.FTimer.Enabled := False;
      end;
      Form13.vr1;
      CheckEquals(4, gIntWert139, 'Horizontale Grafik mit vier Generationen');
      for i := 4 to 7 do
      begin
        Check(gChartRasterA[i][1] > 0, 'Vorfahren bleiben sichtbar');
        if i > 4 then
          Check(gChartRasterA[i][1] > gChartRasterA[i-1][1],
            'Nachbarzweige bleiben geordnet');
      end;
      Check(gChartRasterA[9][1] > gChartRasterA[8][1],
        'Ur-Grossvater und fehlende Ur-Grossmutter haben eigene Plaetze');
      CheckEquals(gChartRasterA[4][1] + 1, gChartRasterA[5][1],
        'Ur-Grosselternteilbaum erzeugt keinen zusaetzlichen Leerraum');
      CheckEquals(gChartRasterA[4][1], gChartRasterA[2][1],
        'Vater folgt der ersten Elternposition');
      CheckEquals(gChartRasterA[6][1], gChartRasterA[3][1],
        'Mutter folgt der ersten Elternposition');
      try
        Check(DataModule2.tblPersonen.FindKey([personen[1]]));
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenVater.AsInteger := 0;
        DataModule2.tblPersonenMutter.AsInteger := personen[4];
        DataModule2.tblPersonen.Post;
        Check(DataModule2.tblPersonen.FindKey([personen[4]]));
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenVater.AsInteger := personen[7];
        DataModule2.tblPersonenMutter.AsInteger := personen[6];
        DataModule2.tblPersonen.Post;
        DataModule2.tblPersonen7.Refresh;
        Check(DataModule2.tblPersonen.FindKey([personen[0]]));
        spitzAutomation.FTimer.Enabled := True;
        try
          Form13.Vorf_erm;
        finally
          spitzAutomation.FTimer.Enabled := False;
        end;
        Form13.vr1;
        CheckEquals(0, gChartRasterA[4][3], 'Grossvater fehlt');
        CheckEquals(personen[4], gChartRasterA[5][3], 'Grossmutter mit Eltern');
        CheckEquals(gChartRasterA[4][1] + 1, gChartRasterA[5][1],
          'Auch neben einem tiefen Teilbaum nur ein fehlender Elternplatz');
        Check(DataModule2.tblPersonen.FindKey([personen[1]]));
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenVater.AsInteger := personen[4];
        DataModule2.tblPersonenMutter.AsInteger := 0;
        DataModule2.tblPersonen.Post;
        DataModule2.tblPersonen7.Refresh;
        Check(DataModule2.tblPersonen.FindKey([personen[0]]));
        spitzAutomation.FTimer.Enabled := True;
        try
          Form13.Vorf_erm;
        finally
          spitzAutomation.FTimer.Enabled := False;
        end;
        Form13.vr1;
        CheckEquals(personen[4], gChartRasterA[4][3], 'Grossvater mit Eltern');
        CheckEquals(0, gChartRasterA[5][3], 'Grossmutter fehlt');
        CheckEquals(gChartRasterA[4][1] + 1, gChartRasterA[5][1],
          'Auch nach einem tiefen Teilbaum nur ein fehlender Elternplatz');
      finally
        Check(DataModule2.tblPersonen.FindKey([personen[1]]));
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenVater.AsInteger := personen[3];
        DataModule2.tblPersonenMutter.AsInteger := personen[4];
        DataModule2.tblPersonen.Post;
        Check(DataModule2.tblPersonen.FindKey([personen[4]]));
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenVater.AsInteger := 0;
        DataModule2.tblPersonenMutter.AsInteger := 0;
        DataModule2.tblPersonen.Post;
        DataModule2.tblPersonen7.Refresh;
      end;
    finally
      bild.Free;
      gObjTextWert13 := altCanvas;
      gGrafikSkala := altSkala;
      gSuchZaehler := altBilder;
      gIntWert12 := altKek;
      gIntWert122 := altDatensatz;
      gIntWert123 := altID;
      Form12.SpinEdit1.Value := alteGeneration;
      Form12.SpinEdit2.Value := alterBeginn;
      spitzAutomation.FMeldungen := 0;
      spitzAutomation.FMeldung := '';
    end;
  end;
begin
  Check(SetupFehler = '', 'Setup-Fehler: ' + SetupFehler);
  if SetupFehler <> '' then
    Exit;
  sichernErfolgreich := False;
  zustandGesichert := False;
  vorfIndex := '';
  ausgabeIndex := '';
  alphabetIndex := '';
  personenIndex := '';
  ehenIndex := '';
  quellenIndex := '';
  alterModus := '';
  altePersonNummer := 0;
  alterJahresfilter := 0;
  alteVorfahrenOption := False;
  backupPfad := ExcludeTrailingPathDelimiter(NeuerGoldenOrdner(
    IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
    'AHN_Ancestor_' + IntToStr(GetCurrentProcessId) + '_'));

  arbeitsnamen := TStringList.Create;
  automation := TAncestorDialogAutomation.Create(nil);
  spitzAutomation := TSpitzDialogAutomation.Create(nil);
  try
    SichereListenArbeitsfamilien(FixturePfad, backupPfad, arbeitsnamen);
    sichernErfolgreich := True;
    vorfIndex := DataModule2.tblVorfahren.IndexName;
    ausgabeIndex := DataModule2.tblAusgabeZeilen.IndexName;
    alphabetIndex := DataModule2.tblAlphabetListe.IndexName;
    personenIndex := DataModule2.tblPersonen7.IndexName;
    ehenIndex := DataModule2.tblEhen4.IndexName;
    quellenIndex := DataModule2.tblGedcomQuellenTitel.IndexName;
    alterModus := gModus;
    alterJahresfilter := gJahresFilter;
    alteVorfahrenOption := Form26.radVorfahren.Checked;
    zustandGesichert := True;
    altePersonNummer := DataModule2.tblPersonenNummer.AsInteger;
    DataModule2.tblPersonen.First;
    for i := 0 to 7 do
    begin
      Check(not DataModule2.tblPersonen.Eof, 'Acht Fixture-Personen erforderlich');
      personen[i] := DataModule2.tblPersonenNummer.AsInteger;
      DataModule2.tblPersonen.Next;
    end;
    DataModule2.tblEhen4.Open;
    DataModule2.tblEhen4.IndexName := 'num';
    basisIndex := -1;
    for i := 4 to 7 do
      if (basisIndex < 0) and not DataModule2.tblEhen4.FindKey([personen[i]]) then
        basisIndex := i;
    Check(basisIndex >= 0, 'Fixture braucht eine Person ohne Beziehung');
    for i := 0 to 7 do
    begin
      Check(DataModule2.tblPersonen.FindKey([personen[i]]));
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenName.AsString := 'AhnenTest' + IntToStr(i);
      DataModule2.tblPersonenVornamen.AsString := 'Person';
      DataModule2.tblPersonenVater.AsInteger := 0;
      DataModule2.tblPersonenMutter.AsInteger := 0;
      DataModule2.tblPersonenGebjahr.Clear;
      DataModule2.tblPersonenStjahr.Clear;
      if i = 1 then
        DataModule2.tblPersonenGeschlecht.AsString := 'M';
      if i = 2 then
        DataModule2.tblPersonenGeschlecht.AsString := 'W';
      if i = basisIndex then
      begin
        DataModule2.tblPersonenGebjahr.AsString := '1900';
        DataModule2.tblPersonenStjahr.AsString := '1960';
        DataModule2.tblPersonenGeschlecht.AsString := '?';
      end;
      if i = 3 then
      begin
        DataModule2.tblPersonenGebjahr.AsString := 'vo19';
        DataModule2.tblPersonenStjahr.AsString := '1970';
      end;
      if i = 0 then
      begin
        DataModule2.tblPersonenVater.AsInteger := personen[1];
        DataModule2.tblPersonenMutter.AsInteger := personen[2];
      end;
      if i = 1 then
      begin
        DataModule2.tblPersonenVater.AsInteger := personen[3];
        DataModule2.tblPersonenMutter.AsInteger := personen[4];
      end;
      if i = 2 then
      begin
        DataModule2.tblPersonenVater.AsInteger := personen[5];
        DataModule2.tblPersonenMutter.AsInteger := personen[6];
      end;
      if i = 3 then
        DataModule2.tblPersonenVater.AsInteger := personen[7];
      DataModule2.tblPersonen.Post;
    end;
    Check(DataModule2.tblPersonen.FindKey([personen[0]]));
    PruefeVertikaleVorfahrenGrafik;
    Check(DataModule2.tblPersonen.FindKey([personen[0]]));

    automation.FTimer.Enabled := True;
    Form1.Listen2Click(nil);
    automation.FTimer.Enabled := False;

    Check(automation.TimerAktiv, 'Parameterdialog wurde bestaetigt');
    Check(automation.MeldungenGeschlossen > 0,
      'Ergebnis-Meldung wurde bestaetigt');
    CheckEquals('4 Generation(en) / 8 Person(en) gefunden.',
      automation.FMeldung, 'Meldung mit Eltern, Gross- und Urgrosseltern');
    Check(DruckvorschauForm.Visible, 'Vorfahrenliste muss die Vorschau oeffnen');
    Check(DruckvorschauForm.ListenVorschauAktiv,
      'Die Vorfahrenliste verwendet den internen Listenrenderer');
    CheckEquals('Vorfahren von', DruckvorschauForm.ListenTitel);
    CheckEquals(Form1.DetailsFrame.cmbWert1.Text,
      DruckvorschauForm.ListenVorschauKopfzeile);
    CheckEquals('Vorfahren', DruckvorschauForm.ListenKopf);
    CheckEquals(1, DruckvorschauForm.ListenSpalten);
    Check(DruckvorschauForm.FamilienblattSeitenzahl > 0,
      'Der Renderer erzeugt mindestens eine Vorschauseite');
    CheckEquals(8, DataModule2.tblVorfahren.RecordCount,
      'Startperson, Eltern, Gross- und Urgrosseltern');
    DataModule2.tblVorfahren.First;
    for i := 0 to 7 do
    begin
      Check(not DataModule2.tblVorfahren.Eof);
      CheckEquals(personen[i], DataModule2.tblVorfahrenNummer.AsInteger);
      DataModule2.tblVorfahren.Next;
    end;
    for i := 0 to 7 do
      Check(Pos('AhnenTest' + IntToStr(i), DruckvorschauForm.ListenZeilen.Text) > 0,
        'Vorschau enthaelt Person ' + IntToStr(i));
    Check(Pos('10 AhnenTest0', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Vorschau enthaelt die gewaehlte Kekule-Startnummer');
    Check(Pos('40 AhnenTest3', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Vorschau enthaelt die Kekule-Nummer des Grossvaters');
    Check(Pos('80 AhnenTest7', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Vorschau enthaelt die Kekule-Nummer des Urgrossvaters');
    DruckvorschauForm.Close;

    automation.FParameterErledigt := False;
    automation.FMeldungenGeschlossen := 0;
    automation.FListenart := 1;
    automation.FGenerationen := 2;
    automation.FStartKek := 1;
    automation.FMeldung := '';
    Check(DataModule2.tblPersonen.FindKey([personen[0]]));
    automation.FTimer.Enabled := True;
    Form1.Listen2Click(nil);
    automation.FTimer.Enabled := False;
    Check(automation.TimerAktiv, 'Alphabetischer Parameterdialog');
    Check(automation.MeldungenGeschlossen > 0, 'Alphabetische Ergebnismeldung');
    CheckEquals('2 Generation(en) / 3 Person(en) gefunden.',
      automation.FMeldung, 'Meldung mit Eltern');
    Check(DruckvorschauForm.Visible, 'Alphabetische Vorschau muss sichtbar sein');
    CheckEquals(3, DataModule2.tblVorfahren.RecordCount,
      'Zwei Generationen enthalten keinen Grossvater');
    for i := 0 to 2 do
      Check(Pos('AhnenTest' + IntToStr(i), DruckvorschauForm.ListenZeilen.Text) > 0,
        'Alphabetische Vorschau enthaelt Person ' + IntToStr(i));
    Check(Pos('1 AhnenTest0', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Alphabetische Liste enthaelt die Kekule-Startnummer');
    Check(Pos('AhnenTest3', DruckvorschauForm.ListenZeilen.Text) = 0,
      'Grossvater ausserhalb der Generationsgrenze');
    DruckvorschauForm.Close;

    Check(DataModule2.tblPersonen.FindKey([personen[0]]));
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenMutter.AsInteger := personen[1];
    DataModule2.tblPersonen.Post;
    try
      automation.FParameterErledigt := False;
      automation.FMeldungenGeschlossen := 0;
      automation.FListenart := 1;
      automation.FGenerationen := 2;
      automation.FStartKek := 1;
      automation.FAhnenschwund := True;
      automation.FTimer.Enabled := True;
      try
        Form1.Listen2Click(nil);
      finally
        automation.FTimer.Enabled := False;
        automation.FAhnenschwund := False;
      end;
      Check(DruckvorschauForm.Visible, 'Vorschau mit Ahnenschwund');
      Check(Pos('s.Nr. 2', DruckvorschauForm.ListenZeilen.Text) > 0,
        'Wiederholter Vorfahr verweist auf seine Kekule-Nummer: ' +
        DruckvorschauForm.ListenZeilen.Text);
      DruckvorschauForm.Close;
    finally
      Check(DataModule2.tblPersonen.FindKey([personen[0]]));
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenMutter.AsInteger := personen[2];
      DataModule2.tblPersonen.Post;
    end;

    automation.FParameterErledigt := False;
    automation.FMeldungenGeschlossen := 0;
    automation.FListenart := 0;
    automation.FGenerationen := 3;
    automation.FMeldung := '';
    Check(DataModule2.tblPersonen.FindKey([personen[7]]));
    automation.FTimer.Enabled := True;
    Form1.Listen2Click(nil);
    automation.FTimer.Enabled := False;
    CheckEquals('1 Generation(en) / 1 Person(en) gefunden.',
      automation.FMeldung, 'Meldung fuer Person ohne Eltern');
    Check(DruckvorschauForm.Visible, 'Auch die Startperson allein wird angezeigt');
    CheckEquals(1, DataModule2.tblVorfahren.RecordCount);
    Check(Pos('AhnenTest7', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Vorschau enthaelt die alleinstehende Startperson');
    DruckvorschauForm.Close;

    for i := 0 to 1 do
    begin
      automation.FParameterErledigt := False;
      automation.FMeldungenGeschlossen := 0;
      automation.FStartKek := 1;
      automation.FGenerationen := 3;
      if i = 0 then
        automation.FStartKek := 0
      else
        automation.FGenerationen := 0;
      automation.FMeldung := '';
      automation.FTimer.Enabled := True;
      Form1.Listen2Click(nil);
      automation.FTimer.Enabled := False;
      if i = 0 then
        CheckEquals('Bitte eine positive Kekule-Nummer eingeben.',
          automation.FMeldung)
      else
        CheckEquals('Bitte eine positive Generationenzahl eingeben.',
          automation.FMeldung);
      Check(not DruckvorschauForm.Visible, 'Ungueltige Parameter oeffnen keine Vorschau');
      CheckEquals(1, DataModule2.tblVorfahren.RecordCount,
        'Ungueltige Parameter veraendern die Arbeitsliste nicht');
    end;

    gJahresFilter := 0;
    Check(DataModule2.tblPersonen.FindKey([personen[0]]));
    Form1.allePersonen3Click(nil);
    Check(DruckvorschauForm.Visible, 'Alle Spitzenahnen muessen die Vorschau oeffnen');
    CheckEquals(4, DruckvorschauForm.ListenZeilen.Count, 'Vier Spitzenahnen');
    for i := 4 to 7 do
      Check(Pos('AhnenTest' + IntToStr(i), DruckvorschauForm.ListenZeilen.Text) > 0,
        'Spitzenahnen enthalten Person ' + IntToStr(i));
    Check(Pos('AhnenTest0', DruckvorschauForm.ListenZeilen.Text) = 0,
      'Person mit Eltern ist kein Spitzenahn');
    pdfPfad := IncludeTrailingPathDelimiter(backupPfad) + 'spitzen.pdf';
    try
      DruckvorschauForm.ExportiereFamilienblattPDF(pdfPfad);
      pdfStream := TFileStream.Create(pdfPfad, fmOpenRead or fmShareDenyNone);
      try
        Check(pdfStream.Size > 5, 'PDF-Ausgabe ist nicht leer');
        pdfStream.ReadBuffer(pdfKopf, SizeOf(pdfKopf));
        Check((pdfKopf[0] = '%') and (pdfKopf[1] = 'P') and
          (pdfKopf[2] = 'D') and (pdfKopf[3] = 'F') and
          (pdfKopf[4] = '-'), 'PDF-Ausgabe besitzt eine PDF-Signatur');
      finally
        pdfStream.Free;
      end;
    finally
      if FileExists(pdfPfad) then
        DeleteFile(PChar(pdfPfad));
    end;
    DruckvorschauForm.Close;

    Form1.Basisahnen1Click(nil);
    Check(DruckvorschauForm.Visible, 'Basisahnen muessen die Vorschau oeffnen');
    CheckEquals(1, DruckvorschauForm.ListenZeilen.Count, 'Ein synthetischer Basisahn');
    Check(Pos(IntToStr(personen[basisIndex]) + ' AhnenTest' +
      IntToStr(basisIndex), DruckvorschauForm.ListenZeilen.Text) > 0,
      'Basisahn mit ausreichendem Alter und ohne Beziehung');
    Check(Pos('(Nachfahren)', DruckvorschauForm.ListenZeilen.Text) = 0,
      'Unbekanntes Geschlecht erfindet keine Nachfahren');
    Check(Pos('AhnenTest3', DruckvorschauForm.ListenZeilen.Text) = 0,
      'Nichtnumerisches Geburtsjahr wird nicht als Alter interpretiert');
    DruckvorschauForm.Close;

    Check(DataModule2.tblPersonen.FindKey([personen[0]]));
    Form26.radVorfahren.Checked := False;
    spitzAutomation.FTimer.Enabled := True;
    Form1.Proband1Click(nil);
    spitzAutomation.FTimer.Enabled := False;
    CheckEquals(2, spitzAutomation.FEingaben, 'Beide Vorfahrendialoge');
    CheckEquals(0, spitzAutomation.FMeldungen, 'Keine unerwartete Meldung');
    Check(DruckvorschauForm.Visible, 'Spitzenahnen des Probanden brauchen eine Vorschau');
    CheckEquals(4, DruckvorschauForm.ListenZeilen.Count, 'Vier Probanden-Spitzenahnen');
    for i := 4 to 7 do
      Check(Pos('AhnenTest' + IntToStr(i), DruckvorschauForm.ListenZeilen.Text) > 0,
        'Probanden-Spitzenahnen enthalten Person ' + IntToStr(i));
    Check(Pos('AhnenTest0', DruckvorschauForm.ListenZeilen.Text) = 0,
      'Proband mit Eltern ist kein Spitzenahn');
    Check(Pos('[8] AhnenTest7', DruckvorschauForm.ListenZeilen.Text) > 0,
      'Kekule-Nummer des Urgrossvaters');
    DruckvorschauForm.Close;

    spitzAutomation.FEingaben := 0;
    spitzAutomation.FAbbrechen := True;
    spitzAutomation.FTimer.Enabled := True;
    Form1.Proband1Click(nil);
    spitzAutomation.FTimer.Enabled := False;
    CheckEquals(1, spitzAutomation.FEingaben, 'Abbruch des ersten Dialogs');
    Check(not DruckvorschauForm.Visible, 'Abbruch oeffnet keine Vorschau');
    CheckEquals(8, DataModule2.tblVorfahren.RecordCount,
      'Abbruch erhaelt die vorherige Vorfahrenliste');

    spitzAutomation.FEingaben := 0;
    spitzAutomation.FAbbrechen := False;
    spitzAutomation.FGenerationen := '2';
    spitzAutomation.FMeldungen := 0;
    spitzAutomation.FMeldung := '';
    spitzAutomation.FTimer.Enabled := True;
    Form1.Proband1Click(nil);
    spitzAutomation.FTimer.Enabled := False;
    CheckEquals(2, spitzAutomation.FEingaben, 'Dialoge fuer zwei Generationen');
    CheckEquals(3, DataModule2.tblVorfahren.RecordCount,
      'Generationsgrenze umfasst nur Startperson und Eltern');
    CheckEquals(1, spitzAutomation.FMeldungen, 'Keine Spitzenahnen im Ausschnitt');
    CheckEquals('Keine passenden Ahnen gefunden.', spitzAutomation.FMeldung);
    Check(not DruckvorschauForm.Visible, 'Leerer Ausschnitt oeffnet keine Vorschau');

    Check(DataModule2.tblPersonen.FindKey([personen[basisIndex]]));
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenGebjahr.Clear;
    DataModule2.tblPersonen.Post;
    spitzAutomation.FMeldungen := 0;
    spitzAutomation.FMeldung := '';
    spitzAutomation.FTimer.Enabled := True;
    Form1.Basisahnen1Click(nil);
    spitzAutomation.FTimer.Enabled := False;
    CheckEquals(1, spitzAutomation.FMeldungen, 'Meldung fuer leere Liste');
    CheckEquals('Keine passenden Ahnen gefunden.', spitzAutomation.FMeldung);
    Check(not DruckvorschauForm.Visible, 'Leere Liste oeffnet keine Vorschau');

    spitzLauf := TSpitzVorfahrenlaufModel.Create(2);
    spitzProbe := TSpitzLaufProbe.Create;
    try
      Check(DataModule2.ErzeugeSpitzVorfahren(personen[0], 'm', '1',
        ErzeugeSpitzVorfahrenlaufRegeln(spitzLauf), False, False,
        SpitzVorfahrenStandesamtFormatieren, spitzProbe.Start, spitzProbe.Fortschritt));
      CheckEquals(1, spitzProbe.Gestartet);
      CheckEquals('1,1,3,5,7,', spitzProbe.Fortschritte);
      CheckEquals(7, DataModule2.tblVorfahren.RecordCount);
      for i := 0 to 6 do
      begin
        Check(DataModule2.tblVorfahren.FindKey([i + 1]));
        CheckEquals(personen[i], DataModule2.tblVorfahrenNummer.AsInteger);
        CheckEquals(i + 1, Round(DataModule2.tblVorfahrenKek.AsFloat));
      end;
      Check(DataModule2.tblVorfahren.FindKey([2]));
      Check(DataModule2.tblPersonen7.FindKey([personen[1]]));
      generationTest := 1;
      textTest := 'vorher';
      anzahlVorher := DataModule2.tblAusgabeZeilen.RecordCount;
      Check(not DataModule2.BereiteChronologischeVorfahrenzeileVor(1, 1,
        generationTest, textTest, nummerTest, VorfahrenGenerationsAktion));
      CheckEquals(personen[1], nummerTest);
      CheckEquals(1, generationTest);
      CheckEquals('vorher', textTest);
      CheckEquals(anzahlVorher + 1, DataModule2.tblAusgabeZeilen.RecordCount,
        'Leerzeile wird historisch vor der Grenzpruefung geschrieben');
      Check(DataModule2.BereiteChronologischeVorfahrenzeileVor(1, 2,
        generationTest, textTest, nummerTest, VorfahrenGenerationsAktion));
      CheckEquals(2, generationTest);
      CheckEquals('I', textTest);
      CheckEquals('I', DataModule2.tblAusgabeZeilenZeile.AsString);
      generationTest := 1;
      Check(DataModule2.BereiteChronologischeVorfahrenzeileVor(1, 1,
        generationTest, textTest, nummerTest, AlternativeVorfahrenGenerationsAktion));
      CheckEquals(1, generationTest);
      Check(DataModule2.tblVorfahren.FindKey([4]));
      Check(DataModule2.tblPersonen7.FindKey([personen[3]]));
      erwartet := DataModule2.tblPersonen7Sttag.AsString + '.' +
        DataModule2.tblPersonen7Stmonat.AsString + '.' +
        DataModule2.tblPersonen7Stjahr.AsString;
      nummerPuffer := '';
      datumPuffer := '';
      DataModule2.SchreibeVorfahrenAlphabetzeile(
        AHNAnzeigeVM.VorfahrenAlphabetzeile, nummerPuffer, datumPuffer);
      CheckEquals(personen[3], DataModule2.tblAlphabetListeDsn.AsInteger);
      CheckEquals('vo19', DataModule2.tblAlphabetListeGeb.AsString);
      CheckEquals('1970', DataModule2.tblAlphabetListeSterb.AsString);
      Check(Pos('AhnenTest3 Person', DataModule2.tblAlphabetListeNamvorn.AsString) = 1);
      CheckEquals(erwartet, nummerPuffer, 'Letzter Datumspuffer bleibt erhalten');
      CheckEquals(AHNHelpers.DatumNormalisiertUnit1(erwartet), datumPuffer);
      Check(DataModule2.tblPersonen.FindKey([personen[0]]));
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenTaufjahr.Clear;
      DataModule2.tblPersonenBegjahr.Clear;
      DataModule2.tblPersonen.Post;
      DataModule2.tblPersonen7.Refresh;
      Check(DataModule2.tblVorfahren.FindKey([1]));
      Check(DataModule2.tblPersonen7.FindKey([personen[0]]));
      nummerPuffer := 'unveraendert';
      datumPuffer := 'unveraendert';
      DataModule2.SchreibeVorfahrenAlphabetzeile(
        AHNAnzeigeVM.VorfahrenAlphabetzeile, nummerPuffer, datumPuffer);
      CheckEquals('unveraendert', nummerPuffer);
      CheckEquals('unveraendert', datumPuffer);
      DataModule2.tblAusgabeZeilen.IndexName := '';
      anzahlVorher := DataModule2.tblAusgabeZeilen.RecordCount;
      DataModule2.HaengeAlphabetischeVorfahrenlisteAn('Alphabetische Liste:');
      CheckEquals(anzahlVorher + 3 + DataModule2.tblAlphabetListe.RecordCount,
        DataModule2.tblAusgabeZeilen.RecordCount);
      DataModule2.tblAusgabeZeilen.First;
      for i := 1 to anzahlVorher do DataModule2.tblAusgabeZeilen.Next;
      CheckEquals(' ', DataModule2.tblAusgabeZeilenZeile.AsString);
      DataModule2.tblAusgabeZeilen.Next;
      CheckEquals('Alphabetische Liste:', DataModule2.tblAusgabeZeilenZeile.AsString);
      DataModule2.tblAusgabeZeilen.Next;
      CheckEquals(' ', DataModule2.tblAusgabeZeilenZeile.AsString);
      DataModule2.tblAusgabeZeilen.Next;
      DataModule2.tblAlphabetListe.First;
      while not DataModule2.tblAlphabetListe.Eof do
      begin
        CheckEquals(DataModule2.tblAlphabetListeNamvorn.AsString,
          DataModule2.tblAusgabeZeilenZeile.AsString);
        CheckEquals(Trim(DataModule2.tblAlphabetListeKn.AsString),
          Trim(DataModule2.tblAusgabeZeilenNm.AsString));
        DataModule2.tblAlphabetListe.Next;
        DataModule2.tblAusgabeZeilen.Next;
      end;
      vorschauTest := TStringList.Create;
      try
        Check(DataModule2.LeseVorfahrenVorschau(vorschauTest,
          AHNAnzeigeVM.VorfahrenVorschauzeile));
        CheckEquals(DataModule2.tblAusgabeZeilen.RecordCount, vorschauTest.Count);
        CheckEquals(' ', vorschauTest[anzahlVorher]);
        CheckEquals('Alphabetische Liste:', vorschauTest[anzahlVorher + 1]);
        Check(DataModule2.tblAusgabeZeilen.Eof);
        DataModule2.tblAusgabeZeilen.Close;
        DataModule2.tblAusgabeZeilen.EmptyTable;
        DataModule2.tblAusgabeZeilen.Open;
        DataModule2.tblAusgabeZeilen.Append;
        DataModule2.tblAusgabeZeilenZeile.AsString := ' ';
        DataModule2.tblAusgabeZeilen.Post;
        vorschauTest.Clear;
        Check(not DataModule2.LeseVorfahrenVorschau(vorschauTest,
          AHNAnzeigeVM.VorfahrenVorschauzeile));
        CheckEquals(1, vorschauTest.Count);
        DataModule2.tblAusgabeZeilen.Close;
        DataModule2.tblAusgabeZeilen.EmptyTable;
        DataModule2.tblAusgabeZeilen.Open;
        for i := 1 to 3 do
        begin
          DataModule2.tblAusgabeZeilen.Append;
          if i = 3 then
            DataModule2.tblAusgabeZeilenNm3.AsString := 'Bauer'
          else
            DataModule2.tblAusgabeZeilenNm3.AsString := 'Muster';
          DataModule2.tblAusgabeZeilenZeile.AsString := 'Person ' + IntToStr(i);
          DataModule2.tblAusgabeZeilen.Post;
        end;
        DataModule2.OrdneVorfahrenausgabe(False, AHNHelpers.UmlautObercase,
          VorfahrenNeueNamensgruppe);
        CheckEquals(3, DataModule2.tblAusgabeZeilen.RecordCount);
        CheckEquals('', DataModule2.tblAusgabeZeilen.IndexName);
        DataModule2.OrdneVorfahrenausgabe(True, AHNHelpers.UmlautObercase,
          KeineVorfahrenNamensgruppe);
        CheckEquals(3, DataModule2.tblAusgabeZeilen.RecordCount);
        DataModule2.OrdneVorfahrenausgabe(True, AHNHelpers.UmlautObercase,
          VorfahrenNeueNamensgruppe);
        CheckEquals(9, DataModule2.tblAusgabeZeilen.RecordCount);
        CheckEquals('Valf', DataModule2.tblAusgabeZeilen.IndexName);
        DataModule2.tblAusgabeZeilen.Last;
        DataModule2.BereiteVorfahrenvorschauVor;
        Check(DataModule2.tblAusgabeZeilen.Bof,
          'Vorschauvorbereitung positioniert auf die erste Zeile');
        vorschauTest.Clear;
        Check(DataModule2.LeseVorfahrenVorschau(vorschauTest,
          AHNAnzeigeVM.VorfahrenVorschauzeile));
        Check(vorschauTest.IndexOf('BAUER') >= 0);
        Check(vorschauTest.IndexOf('MUSTER') >= 0);
        Check(vorschauTest.IndexOf('Person 1') >= 0);
        Check(vorschauTest.IndexOf('Person 2') >= 0);
        Check(vorschauTest.IndexOf('Person 3') >= 0);
      finally
        vorschauTest.Free;
      end;
      Check(DataModule2.tblVorfahren.FindKey([1]));
      Check(DataModule2.tblPersonen7.FindKey([personen[0]]));
      DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
      Check(not DataModule2.tblGedcomQuellenTitel.FindKey(['VorfahrenQuelleTest']));
      DataModule2.tblGedcomQuellenTitel.Append;
      DataModule2.tblGedcomQuellenTitelTitel.AsString := 'VorfahrenQuelleTest';
      DataModule2.tblGedcomQuellenTitelAbk.AsString := 'VQT';
      DataModule2.tblGedcomQuellenTitelBem.AsString := 'Bemerkung';
      DataModule2.tblGedcomQuellenTitel.Post;
      quellenVorher := DataModule2.tblPersonen7Quelleg.AsString;
      try
        exportQuelle := DataModule2.LeseGedcomExportQuelle;
        CheckEquals('VorfahrenQuelleTest', string(exportQuelle.Titel));
        CheckEquals('VQT', string(exportQuelle.Abkuerzung));
        CheckEquals('Bemerkung', string(exportQuelle.Bemerkung));
        CheckEquals(DataModule2.tblGedcomQuellenTitelN.AsInteger, exportQuelle.Nummer);
        CheckEquals(DataModule2.tblGedcomQuellenTitel.RecNo, exportQuelle.Satznummer);
        DataModule2.tblPersonen7.Edit;
        DataModule2.tblPersonen7Quelleg.AsString := 'VorfahrenQuelleTest';
        DataModule2.tblPersonen7.Post;
        quellenLetzte := '';
        Check(DataModule2.LeseVorfahrenKopfquelle(quellenLetzte, quellenTitel));
        CheckEquals('VorfahrenQuelleTest', quellenTitel);
        CheckEquals('VorfahrenQuelleTest', quellenLetzte);
        CheckFalse(DataModule2.LeseVorfahrenKopfquelle(quellenLetzte, quellenTitel));
        CheckEquals('', quellenTitel);
      finally
        DataModule2.tblPersonen7.Edit;
        DataModule2.tblPersonen7Quelleg.AsString := quellenVorher;
        DataModule2.tblPersonen7.Post;
        if DataModule2.tblGedcomQuellenTitel.FindKey(['VorfahrenQuelleTest']) then
          DataModule2.tblGedcomQuellenTitel.Delete;
      end;
      personKopf := DataModule2.BeginneVorfahrenperson;
      Check(DataModule2.tblAusgabeZeilen.State = dsInsert);
      FillChar(personOptionen, SizeOf(personOptionen), 0);
      personAnzeige := AHNAnzeigeVM.VorfahrenPersonenkopf(personKopf, personOptionen);
      vorschauTest := TStringList.Create;
      try
        DataModule2.SchreibeVorfahrenpersonenkopf(personKopf, personAnzeige,
          vorschauTest);
        CheckEquals('1', DataModule2.tblAusgabeZeilenNm.AsString);
        CheckEquals('AhnenTest0 Person', DataModule2.tblAusgabeZeilenZeile.AsString);
        CheckEquals('AhnenTest0', DataModule2.tblAusgabeZeilenNm3.AsString);
        CheckEquals(personAnzeige.Sortierzeile, vorschauTest[0]);
        DataModule2.SetzeVorfahrenPersonentext('Zwischenstand');
        Check(DataModule2.tblAusgabeZeilen.State = dsInsert);
        CheckEquals('Zwischenstand', DataModule2.tblAusgabeZeilenZeile.AsString);
        lebensdaten := DataModule2.LeseVorfahrenLebensdaten;
        CheckEquals(DataModule2.tblPersonen7Gebjahr.AsString, lebensdaten.Gebjahr);
        CheckEquals(DataModule2.tblPersonen7Stort.AsString, lebensdaten.Stort);
        CheckEquals(DataModule2.tblPersonen7Quelleg.AsString, lebensdaten.Quelleg);
        DataModule2.SchliesseVorfahrenpersonAb('Lebensdaten');
        Check(DataModule2.tblAusgabeZeilen.State = dsBrowse);
        CheckEquals('Lebensdaten', DataModule2.tblAusgabeZeilenZeile.AsString);
        DataModule2.SchreibeVorfahrenDoppelzeile('Eigener Verweis');
        CheckEquals('Eigener Verweis', DataModule2.tblAusgabeZeilenNm.AsString);
        CheckEquals('Eigener Verweis', DataModule2.tblAusgabeZeilenZeile.AsString);
      finally
        vorschauTest.Free;
      end;
      Check(DataModule2.tblVorfahren.FindKey([7]));
      DataModule2.tblVorfahren.Edit;
      DataModule2.tblVorfahrenNummer.AsInteger := personen[0];
      DataModule2.tblVorfahren.Post;
      duplikate := TVorfahrenDuplikateModel.Create;
      try
        Check(DataModule2.tblVorfahren.FindKey([1]));
        CheckEquals(0, DataModule2.BereiteVorfahrenzeileVor(False, duplikate.IstDuplikat));
        CheckEquals(0, DataModule2.BereiteVorfahrenzeileVor(True, duplikate.IstDuplikat));
        Check(DataModule2.tblVorfahren.FindKey([7]));
        CheckEquals(1, DataModule2.BereiteVorfahrenzeileVor(True, duplikate.IstDuplikat));
        CheckEquals(7, DataModule2.tblVorfahrenPp.AsInteger,
          'Doppelpruefung stellt die aktuelle Zeile wieder her');
        CheckEquals('', DataModule2.tblVorfahren.IndexName);
        CheckEquals(personen[0], DataModule2.tblPersonen7Nummer.AsInteger);
        duplikatProbe := TVorfahrenDuplikatProbe.Create;
        try
          CheckEquals(0, DataModule2.BereiteVorfahrenzeileVor(False,
            duplikatProbe.Pruefen));
          CheckEquals(0, duplikatProbe.Anzahl);
          CheckEquals(1, DataModule2.BereiteVorfahrenzeileVor(True,
            duplikatProbe.Pruefen));
          CheckEquals(1, duplikatProbe.Anzahl);
          CheckEquals(personen[0], duplikatProbe.Nummer);
          CheckEquals(7, DataModule2.tblVorfahrenPp.AsInteger);
          CheckEquals('', DataModule2.tblVorfahren.IndexName);
        finally
          duplikatProbe.Free;
        end;
      finally
        duplikate.Free;
      end;
    finally
      spitzProbe.Free;
      spitzLauf.Free;
    end;
    spitzLauf := TSpitzVorfahrenlaufModel.Create(2);
    spitzProbe := TSpitzLaufProbe.Create;
    try
      Check(not DataModule2.tblPersonen7.FindKey([999999]));
      Check(not DataModule2.ErzeugeSpitzVorfahren(999999, 'm', '1',
        ErzeugeSpitzVorfahrenlaufRegeln(spitzLauf), False, False,
        SpitzVorfahrenStandesamtFormatieren, spitzProbe.Start, spitzProbe.Fortschritt));
      CheckEquals(0, spitzProbe.Gestartet);
      CheckEquals('', spitzProbe.Fortschritte);
      CheckEquals(1, DataModule2.tblVorfahren.RecordCount,
        'Fehlender Startsatz hinterlaesst historisch die vorbereitete Wurzel');
    finally
      spitzProbe.Free;
      spitzLauf.Free;
    end;
  finally
    automation.FTimer.Enabled := False;
    spitzAutomation.FTimer.Enabled := False;
    if DruckvorschauForm.Visible then
      DruckvorschauForm.Close;
    if sichernErfolgreich then
    begin
      DataModule2.tblVorfahren.Close;
      DataModule2.tblAusgabeZeilen.Close;
      DataModule2.tblAlphabetListe.Close;
      tabellenAnzahl := 0;
      for i := 0 to DataModule2.ComponentCount - 1 do
        if (DataModule2.Components[i] is TTable) and
          SameText(ExtractFileName(TTable(DataModule2.Components[i]).TableName),
            'AWD.DB') then
        begin
          SetLength(personenTabellen, tabellenAnzahl + 1);
          SetLength(personenAktiv, tabellenAnzahl + 1);
          personenTabellen[tabellenAnzahl] := TTable(DataModule2.Components[i]);
          personenAktiv[tabellenAnzahl] := personenTabellen[tabellenAnzahl].Active;
          personenTabellen[tabellenAnzahl].Close;
          Inc(tabellenAnzahl);
        end;
      StelleListenArbeitsfamilienWiederHer(TempDatenPfad, backupPfad,
        arbeitsnamen);
      for j := 0 to tabellenAnzahl - 1 do
        if personenAktiv[j] then
          personenTabellen[j].Open;
      if zustandGesichert then
      begin
        DataModule2.tblVorfahren.IndexName := vorfIndex;
        DataModule2.tblAusgabeZeilen.IndexName := ausgabeIndex;
        DataModule2.tblAlphabetListe.IndexName := alphabetIndex;
        DataModule2.tblPersonen7.IndexName := personenIndex;
        DataModule2.tblEhen4.IndexName := ehenIndex;
        DataModule2.tblGedcomQuellenTitel.IndexName := quellenIndex;
        gModus := alterModus;
        gJahresFilter := alterJahresfilter;
        Form26.radVorfahren.Checked := alteVorfahrenOption;
      end;
      if altePersonNummer > 0 then
        DataModule2.tblPersonen.FindKey([altePersonNummer]);
      manifestNachher := OrdnerManifest(TempDatenPfad);
      try
        Check(ManifestGleich(ManifestVorher, manifestNachher, unterschied),
          'Ahnenlistenlauf hinterlaesst Fixture bytegleich: ' + unterschied);
      finally
        manifestNachher.Free;
      end;
    end;
    Form19 := nil;
    spitzAutomation.Free;
    automation.Free;
    for i := 0 to arbeitsnamen.Count - 1 do
      DeleteFile(PChar(IncludeTrailingPathDelimiter(backupPfad) +
        arbeitsnamen[i]));
    if DirectoryExists(backupPfad) then
      RemoveDir(backupPfad);
    arbeitsnamen.Free;
  end;
end;

procedure TGoldenTests.TestNachfahrengrafikenMitZweiPartnerschaften;
const
  Basis = 910000;
  DrehBasis = 920000;
var
  automation: TSpitzDialogAutomation;
  bild: TBitmap;
  i, variante, zoom, altPerson, altBilder, altJahr, altGeneration, x, y,
    hoehe, querachse: Integer;
  personZeile: array[1..10] of Integer;
  drehPosition, drehGeneration: array[1..7] of Integer;
  altModus, altPersonenIndex, altHauptIndex, altEhenIndex: string;
  altSkala: Extended;
  altCanvas: TCanvas;
  arbeitsnamen, manifestVorherGrafik, manifestNachGrafik: TStringList;
  grafikTexte: TStringList;
  kinderKette: AnsiString;
  backupPfad, unterschied, pdfInhalt: string;
  tabellen: array of TTable;
  tabellenAktiv: array of Boolean;
  anzahl, j: Integer;
  gesichert, personen7WarOffen, ehen4WarOffen: Boolean;
begin
  Check(SetupFehler = '', 'Golden-Setup');
  altPerson := DataModule2.tblPersonenNummer.AsInteger;
  altModus := gModus;
  altBilder := gSuchZaehler;
  altJahr := gJahresFilter;
  altGeneration := Form12.SpinEdit1.Value;
  altSkala := gGrafikSkala;
  altCanvas := gObjTextWert13;
  altPersonenIndex := DataModule2.tblPersonen7.IndexName;
  altHauptIndex := DataModule2.tblPersonen.IndexName;
  altEhenIndex := DataModule2.tblEhen4.IndexName;
  personen7WarOffen := DataModule2.tblPersonen7.Active;
  ehen4WarOffen := DataModule2.tblEhen4.Active;
  gesichert := False;
  backupPfad := ExcludeTrailingPathDelimiter(NeuerGoldenOrdner(
    IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
    'AHN_Nachfahren_' + IntToStr(GetCurrentProcessId) + '_'));
  arbeitsnamen := TStringList.Create;
  manifestVorherGrafik := OrdnerManifest(TempDatenPfad);
  automation := TSpitzDialogAutomation.Create(nil);
  bild := TBitmap.Create;
  try
    SichereListenArbeitsfamilien(TempDatenPfad, backupPfad, arbeitsnamen, True);
    gesichert := True;
    DataModule2.tblPersonen7.Open;
    DataModule2.tblPersonen7.IndexName := '';
    Check(not DataModule2.tblPersonen7.FindKey([999998]));
    Check(not DataModule2.tblPersonen7.FindKey([999999]));
    DataModule2.tblEhen4.Open;
    DataModule2.tblEhen4.IndexName := 'num';
    Check(not DataModule2.tblEhen4.FindKey([Basis + 1]));
    Check(not DataModule2.tblEhen4.FindKey([Basis + 4]));
    for i := 1 to 10 do
    begin
      Check(not DataModule2.tblPersonen7.FindKey([Basis + i]));
      DataModule2.tblPersonen7.Append;
      DataModule2.tblPersonen7Nummer.AsInteger := Basis + i;
      DataModule2.tblPersonen7Name.AsString := 'GrafikTest' + IntToStr(i);
      if (i = 1) or (i = 8) then
        DataModule2.tblPersonen7Geschlecht.AsString := 'M'
      else
        DataModule2.tblPersonen7Geschlecht.AsString := 'W';
      if (i >= 4) and (i <= 6) then
        DataModule2.tblPersonen7Vater.AsInteger := Basis + 1;
      if i = 4 then DataModule2.tblPersonen7Mutter.AsInteger := Basis + 2;
      if i = 5 then DataModule2.tblPersonen7Mutter.AsInteger := Basis + 3;
      if i = 6 then DataModule2.tblPersonen7Mutter.AsInteger := 999999;
      if i = 7 then DataModule2.tblPersonen7Mutter.AsInteger := Basis + 4;
      if i = 7 then DataModule2.tblPersonen7Vater.AsInteger := Basis + 8;
      if i = 9 then DataModule2.tblPersonen7Mutter.AsInteger := Basis + 4;
      if i = 10 then
      begin
        DataModule2.tblPersonen7Vater.AsInteger := Basis + 1;
        DataModule2.tblPersonen7Mutter.AsInteger := Basis + 2;
      end;
      DataModule2.tblPersonen7.Post;
    end;
    for i := 2 to 4 do
    begin
      DataModule2.tblEhen4.Append;
      DataModule2.tblEhen4Nummer.AsInteger := Basis + 1;
      if i = 4 then
        DataModule2.tblEhen4Epnum.AsInteger := 999998
      else
        DataModule2.tblEhen4Epnum.AsInteger := Basis + i;
      DataModule2.tblEhen4.Post;
    end;
    DataModule2.tblEhen4.Append;
    DataModule2.tblEhen4Nummer.AsInteger := Basis + 4;
    DataModule2.tblEhen4Epnum.AsInteger := Basis + 8;
    DataModule2.tblEhen4.Post;
    Check(SindBlutsverwandt(DataModule2, Basis + 4, Basis + 5),
      'Halbgeschwister haben einen gemeinsamen Vorfahren');
    Check(not SindBlutsverwandt(DataModule2, Basis + 4, Basis + 8),
      'Personen ohne gemeinsamen Vorfahren');
    kinderKette := '910004';
    ErgaenzeDirekteGrafikkinder(DataModule2, Basis + 1, kinderKette);
    CheckEquals(24, Length(kinderKette), 'Kinder werden nicht doppelt ergaenzt');
    Check(Pos('910004', kinderKette) > 0);
    Check(Pos('910005', kinderKette) > 0);
    Check(Pos('910006', kinderKette) > 0);
    Check(Pos('910010', kinderKette) > 0);
    CheckEquals(Basis + 1, DataModule2.tblPersonen7Nummer.AsInteger,
      'Personen-Cursor wird auf den Vater zurueckgesetzt');
    CheckEquals('', DataModule2.tblPersonen7.IndexName);
    kinderKette := '';
    ErgaenzeDirekteGrafikkinder(DataModule2, Basis + 4, kinderKette);
    CheckEquals(12, Length(kinderKette));
    Check(Pos('910007', kinderKette) > 0);
    Check(Pos('910009', kinderKette) > 0);
    CheckEquals(Basis + 4, DataModule2.tblPersonen7Nummer.AsInteger,
      'Personen-Cursor wird auf die Mutter zurueckgesetzt');
    kinderKette := 'vorhanden';
    ErgaenzeDirekteGrafikkinder(DataModule2, Basis + 6, kinderKette);
    CheckEquals('vorhanden', string(kinderKette));
    CheckEquals('', DataModule2.tblPersonen7.IndexName);
    Check(DataModule2.tblPersonen7.FindKey([Basis + 1]),
      'Grafiktext: Ausgangsperson gefunden');
    grafikTexte := TStringList.Create;
    try
      ErstelleGrafiktexte(DataModule2, Basis + 2, 'Nachgr1',
        False, False, False, grafikTexte);
      CheckEquals(5, grafikTexte.Count);
      CheckEquals('GrafikTest1 ', grafikTexte[0]);
      CheckEquals('--------', grafikTexte[1]);
      CheckEquals('o -o  ', grafikTexte[2]);
      ErstelleGrafiktexte(DataModule2, 0, 'Nachgr1',
        False, False, False, grafikTexte);
      CheckEquals(1, grafikTexte.Count);
      Form13.memNotizen.Lines.Clear;
      grafikTexte.Clear;
      Form13.memNotizen.Lines.Add('Name' + #13#10 + 'Zusatz');
      grafikTexte.Add('Name' + #13#10 + 'Zusatz');
      Form13.memNotizen.Lines.Add('***' + #13#10 + 's.a. Gen. 1 Pos. 1');
      grafikTexte.Text := grafikTexte.Text +
        '***' + #13#10 + 's.a. Gen. 1 Pos. 1' + #13#10;
      grafikTexte.Text := grafikTexte.Text;
      CheckEquals(Form13.memNotizen.Lines.Text, grafikTexte.Text,
        'Lokaler Textpuffer trennt Zeilen wie das bisherige Memo');
    finally
      grafikTexte.Free;
    end;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([Basis + 1]));
    Form12.SpinEdit1.Value := 3;
    gGrafikSkala := 1;
    gSuchZaehler := 0;
    gJahresFilter := 0;
    bild.Width := 3600;
    bild.Height := 3000;
    for variante := 1 to 2 do
    begin
      gModus := 'Nachgr' + IntToStr(variante);
      automation.FTimer.Enabled := True;
      try
        Form13.Nach_erm;
      finally
        automation.FTimer.Enabled := False;
      end;
      pdfInhalt := GrafikPDFUeberHandler(variante = 2);
      Check(Pos('%PDF-', pdfInhalt) > 0, 'Nachfahrengrafik als PDF');
      Check(Pos('GrafikTest1', pdfInhalt) > 0, 'Startperson im Grafik-PDF');
      Check(Pos('GrafikTest7', pdfInhalt) > 0, 'Enkel im Grafik-PDF');
      FillChar(personZeile, SizeOf(personZeile), 0);
      for i := 1 to gIntWert1315 - 1 do
        if (gChartRasterA[i][3] > Basis) and
           (gChartRasterA[i][3] <= Basis + 10) then
          personZeile[gChartRasterA[i][3] - Basis] := i;
      CheckEquals(11, gIntWert1315,
        'Fehlender Partner darf keine erfundene Person erzeugen');
      for i := 1 to 10 do
        Check(personZeile[i] > 0, 'Person in Grafik ' + IntToStr(i));
      CheckEquals(personZeile[1], gChartRasterA[personZeile[2]][10],
        'Erste Partnerin gehoert zur Startperson');
      CheckEquals(personZeile[1], gChartRasterA[personZeile[3]][10],
        'Zweite Partnerin gehoert zur Startperson');
      CheckEquals(personZeile[1], gChartRasterA[personZeile[4]][7]);
      CheckEquals(personZeile[2], gChartRasterA[personZeile[4]][8]);
      CheckEquals(personZeile[1], gChartRasterA[personZeile[5]][7]);
      CheckEquals(personZeile[3], gChartRasterA[personZeile[5]][8]);
      CheckEquals(personZeile[1], gChartRasterA[personZeile[6]][7]);
      CheckEquals(0, gChartRasterA[personZeile[6]][8],
        'Unbekannter Elternteil bleibt unbekannt');
      CheckEquals(personZeile[4], gChartRasterA[personZeile[7]][8],
        'Enkel bleibt mit seiner Mutter verbunden');
      CheckEquals(personZeile[8], gChartRasterA[personZeile[7]][7],
        'Enkel gehoert zum richtigen Partner der Tochter');
      CheckEquals(personZeile[4], gChartRasterA[personZeile[8]][10]);
      CheckEquals(0, gChartRasterA[personZeile[9]][7]);
      for zoom := 0 to 1 do
      begin
        if zoom = 0 then gGrafikSkala := 0.8 else gGrafikSkala := 1.3;
        gObjTextWert13 := Form13.pntGrafik.Canvas;
        Form13.memNotizen.Lines.Text := 'unveraendert';
        if variante = 1 then Form13.nr1 else Form13.nr2;
        CheckEquals('unveraendert', Form13.memNotizen.Lines[0],
          'Nachfahrenaufbereitung verwendet keinen Memo-Puffer');
        if variante = 1 then querachse := 1 else querachse := 0;
        CheckEquals(gChartRasterA[personZeile[2]][querachse] + 1,
          gChartRasterA[personZeile[3]][querachse],
          'Weitere Partnerin direkt neben der ersten');
        CheckEquals(gChartRasterA[personZeile[4]][querachse] + 1,
          gChartRasterA[personZeile[8]][querachse],
          'Einzelne Partnerin benoetigt keinen Platz fuer den Teilbaum');
        Check(gChartRasterA[personZeile[4]][querachse] <
          gChartRasterA[personZeile[10]][querachse],
          'Geschwister bleiben in ihrer Verbindungsgruppe');
        Check(gChartRasterA[personZeile[10]][querachse] <
          gChartRasterA[personZeile[5]][querachse],
          'Kinder verschiedener Verbindungen bleiben gruppiert');
        Check(gChartRasterA[personZeile[2]][querachse] >=
          gChartRasterA[personZeile[10]][querachse],
          'Abstand verhindert die Ueberlagerung der Kinderzweige');
        Check(gChartRasterA[personZeile[6]][querachse] <
          gChartRasterA[personZeile[4]][querachse],
          'Kind ohne dargestellte Verbindung bleibt separat');
        for i := 1 to 10 do
        begin
          Check(gChartRasterA[personZeile[i]][querachse] <= 5,
            'Kompaktes Layout innerhalb von fuenf Rasterpositionen');
          for j := i + 1 to 10 do
            if gChartRasterA[personZeile[i]][5] =
               gChartRasterA[personZeile[j]][5] then
              Check(gChartRasterA[personZeile[i]][querachse] <>
                gChartRasterA[personZeile[j]][querachse],
                'Keine ueberlappenden Personen derselben Generation');
        end;
        bild.Canvas.Brush.Style := bsSolid;
        bild.Canvas.Brush.Color := clWhite;
        bild.Canvas.FillRect(Rect(0, 0, bild.Width, bild.Height));
        bild.Canvas.Pen.Width := 1;
        if variante = 1 then Form13.nz1(bild.Canvas) else Form13.nz2(bild.Canvas);
        hoehe := gIntWert1322 * gIntWert135 + gIntWert135 + gIntWert1316;
        if variante = 1 then
        begin
          x := Round((gChartRasterB[personZeile[1]][0] +
            gIntWert1311 div 2 + 2) * gNumWert132);
          y := Round(((gChartRasterB[personZeile[1]][1] + hoehe +
            gChartRasterB[personZeile[2]][1]) div 2) * gNumWert132);
        end
        else
        begin
          x := Round(((gChartRasterB[personZeile[1]][0] + gIntWert1311 +
            gChartRasterB[personZeile[2]][0]) div 2) * gNumWert132);
          y := Round((gChartRasterB[personZeile[1]][1] +
            hoehe div 2 + 2) * gNumWert132);
        end;
        CheckEquals(Integer(clWhite), Integer(bild.Canvas.Pixels[x, y]),
          'Kinderzweig verbindet die parallelen Ehelinien nicht');
        if variante = 1 then
        begin
          x := Round((gChartRasterB[personZeile[10]][0] -
            gChartXAbstand div 2) * gNumWert132);
          y := Round(((gChartRasterB[personZeile[10]][1] + hoehe div 2 +
            (gChartRasterB[personZeile[2]][1] + hoehe +
             gChartRasterB[personZeile[3]][1]) div 2) div 2) * gNumWert132);
        end
        else
        begin
          x := Round(((gChartRasterB[personZeile[10]][0] + gIntWert1311 div 2 +
            (gChartRasterB[personZeile[2]][0] + gIntWert1311 +
             gChartRasterB[personZeile[3]][0]) div 2) div 2) * gNumWert132);
          y := Round((gChartRasterB[personZeile[10]][1] -
            gChartYAbstand div 2) * gNumWert132);
        end;
        CheckEquals(Integer(clWhite), Integer(bild.Canvas.Pixels[x, y]),
          'Verschiedene Kindergruppen teilen keine durchgehende Linie');
        for i := 2 to 3 do
        begin
          if variante = 1 then
          begin
            x := Round((gChartRasterB[personZeile[i]][0] +
              gIntWert1311 div 2 + (3 - i) * 4 + 4) * gNumWert132);
            y := Round(((gChartRasterB[personZeile[i-1]][1] + hoehe +
              gChartRasterB[personZeile[i]][1]) div 2) * gNumWert132);
          end
          else
          begin
            x := Round(((gChartRasterB[personZeile[i-1]][0] + gIntWert1311 +
              gChartRasterB[personZeile[i]][0]) div 2) * gNumWert132);
            y := Round((gChartRasterB[personZeile[i]][1] +
              hoehe div 2 + (3 - i) * 4 + 4) * gNumWert132);
          end;
          CheckEquals(Integer(clBlack), Integer(bild.Canvas.Pixels[x, y]),
            'Kinderzweig beginnt am Segment der Verbindung ' + IntToStr(i));
        end;
        if variante = 1 then
        begin
          x := Round((gChartRasterB[personZeile[1]][0] +
            gIntWert1311 div 2) * gNumWert132);
          y := Round(((gChartRasterB[personZeile[1]][1] + hoehe +
            gChartRasterB[personZeile[2]][1]) div 2) * gNumWert132);
        end
        else
        begin
          x := Round(((gChartRasterB[personZeile[1]][0] + gIntWert1311 +
            gChartRasterB[personZeile[2]][0]) div 2) * gNumWert132);
          y := Round((gChartRasterB[personZeile[1]][1] +
            hoehe div 2) * gNumWert132);
        end;
        CheckEquals(Integer(clBlack), Integer(bild.Canvas.Pixels[x, y]),
          'Zweite Verbindung beginnt an der Hauptperson');
        if variante = 1 then
        begin
          x := Round((gChartRasterB[personZeile[2]][0] +
            gIntWert1311 div 2) * gNumWert132);
          y := Round((gChartRasterB[personZeile[2]][1] + hoehe - 6) *
            gNumWert132);
        end
        else
        begin
          x := Round((gChartRasterB[personZeile[2]][0] +
            gIntWert1311 - 6) * gNumWert132);
          y := Round((gChartRasterB[personZeile[2]][1] +
            hoehe div 2) * gNumWert132);
        end;
        CheckEquals(Integer(clWhite), Integer(bild.Canvas.Pixels[x, y]),
          'Verbindungslinie wird nicht durch die Partnerbox gezeichnet');
        for i := 4 to 10 do
        begin
          if i = 8 then Continue;
          if variante = 1 then
          begin
            x := Round((gChartRasterB[personZeile[i]][0] -
              gChartXAbstand div 4) * gNumWert132);
            y := Round((gChartRasterB[personZeile[i]][1] +
              hoehe div 2) * gNumWert132);
          end
          else
          begin
            x := Round((gChartRasterB[personZeile[i]][0] +
              gIntWert1311 div 2) * gNumWert132);
            y := Round((gChartRasterB[personZeile[i]][1] -
              gChartYAbstand div 4) * gNumWert132);
          end;
          CheckEquals(Integer(clBlack), Integer(bild.Canvas.Pixels[x, y]),
            'Sichtbare Verbindung zum Kind ' + IntToStr(i));
        end;
        CheckEquals(personZeile[3], gChartRasterB[personZeile[5]][8],
          'Elternzuordnung bleibt beim Neuzeichnen erhalten');
      end;
      if GetEnvironmentVariable('AHN_GRAFIK_TEST_BILDER') = '1' then
        bild.SaveToFile(IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
          'nachfahren-test-' + IntToStr(variante) + '.bmp');
    end;

    DataModule2.tblPersonen7.IndexName := '';
    Check(DataModule2.tblPersonen7.FindKey([Basis + 10]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Mutter.AsInteger := Basis + 3;
    DataModule2.tblPersonen7.Post;
    DataModule2.tblPersonen.Refresh;
    for variante := 1 to 2 do
    begin
      gModus := 'Nachgr' + IntToStr(variante);
      automation.FTimer.Enabled := True;
      try
        Form13.Nach_erm;
      finally
        automation.FTimer.Enabled := False;
      end;
      FillChar(personZeile, SizeOf(personZeile), 0);
      for i := 1 to gIntWert1315 - 1 do
        if (gChartRasterA[i][3] > Basis) and
           (gChartRasterA[i][3] <= Basis + 10) then
          personZeile[gChartRasterA[i][3] - Basis] := i;
      for i := 1 to 10 do
        Check(personZeile[i] > 0, 'Person in kompakter Grafik ' + IntToStr(i));
      for zoom := 0 to 1 do
      begin
        if zoom = 0 then gGrafikSkala := 0.8 else gGrafikSkala := 1.3;
        gObjTextWert13 := Form13.pntGrafik.Canvas;
        if variante = 1 then Form13.nr1 else Form13.nr2;
        if variante = 1 then querachse := 1 else querachse := 0;
        CheckEquals(gChartRasterA[personZeile[1]][querachse] + 1,
          gChartRasterA[personZeile[2]][querachse],
          'Keine zusaetzliche Luecke bei getrennten Zweigen');
        CheckEquals(gChartRasterA[personZeile[2]][querachse] + 1,
          gChartRasterA[personZeile[3]][querachse],
          'Mehrere Partner ohne unnoetige Zwischenraeume');
        Check(gChartRasterA[personZeile[4]][querachse] <
          gChartRasterA[personZeile[5]][querachse],
          'Kind der ersten Verbindung vor der zweiten Kindergruppe');
        Check(gChartRasterA[personZeile[5]][querachse] <
          gChartRasterA[personZeile[10]][querachse],
          'Geschwister der zweiten Verbindung bleiben beieinander');
        bild.Canvas.Brush.Style := bsSolid;
        bild.Canvas.Brush.Color := clWhite;
        bild.Canvas.FillRect(Rect(0, 0, bild.Width, bild.Height));
        bild.Canvas.Pen.Width := 3;
        if variante = 1 then Form13.nz1(bild.Canvas) else Form13.nz2(bild.Canvas);
        hoehe := gIntWert1322 * gIntWert135 + gIntWert135 + gIntWert1316;
        if variante = 1 then
        begin
          x := Round((gChartRasterB[personZeile[4]][0] -
            gChartXAbstand div 2) * gNumWert132);
          y := Round(((gChartRasterB[personZeile[4]][1] + hoehe div 2 +
            (gChartRasterB[personZeile[2]][1] + hoehe +
             gChartRasterB[personZeile[3]][1]) div 2) div 2) * gNumWert132);
        end
        else
        begin
          x := Round(((gChartRasterB[personZeile[4]][0] + gIntWert1311 div 2 +
            (gChartRasterB[personZeile[2]][0] + gIntWert1311 +
             gChartRasterB[personZeile[3]][0]) div 2) div 2) * gNumWert132);
          y := Round((gChartRasterB[personZeile[4]][1] -
            gChartYAbstand div 2) * gNumWert132);
        end;
        CheckEquals(Integer(clWhite), Integer(bild.Canvas.Pixels[x, y]),
          'Kompakte Kindergruppen bleiben sichtbar getrennt');
        if variante = 1 then
        begin
          x := Round((gChartRasterB[personZeile[1]][0] +
            gIntWert1311 div 2 + 2) * gNumWert132);
          y := Round(((gChartRasterB[personZeile[1]][1] + hoehe +
            gChartRasterB[personZeile[2]][1]) div 2) * gNumWert132);
        end
        else
        begin
          x := Round(((gChartRasterB[personZeile[1]][0] + gIntWert1311 +
            gChartRasterB[personZeile[2]][0]) div 2) * gNumWert132);
          y := Round((gChartRasterB[personZeile[1]][1] +
            hoehe div 2 + 2) * gNumWert132);
        end;
        CheckEquals(Integer(clWhite), Integer(bild.Canvas.Pixels[x, y]),
          'Auch breite Ehelinien bleiben unterscheidbar');
      end;
      if GetEnvironmentVariable('AHN_GRAFIK_TEST_BILDER') = '1' then
        bild.SaveToFile(IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
          'nachfahren-kompakt-test-' + IntToStr(variante) + '.bmp');
    end;

    DataModule2.tblPersonen7.IndexName := '';
    for i := 1 to 7 do
    begin
      Check(not DataModule2.tblPersonen7.FindKey([DrehBasis + i]));
      DataModule2.tblPersonen7.Append;
      DataModule2.tblPersonen7Nummer.AsInteger := DrehBasis + i;
      DataModule2.tblPersonen7Name.AsString := 'DrehTest' + IntToStr(i);
      DataModule2.tblPersonen7Geschlecht.AsString := 'M';
      if i > 1 then
        DataModule2.tblPersonen7Vater.AsInteger := DrehBasis + i div 2;
      DataModule2.tblPersonen7.Post;
    end;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([DrehBasis + 1]));
    Form12.SpinEdit1.Value := 3;
    gModus := 'Nachgr2';
    gObjTextWert13 := Form13.pntGrafik.Canvas;
    automation.FTimer.Enabled := True;
    try
      Form13.Nach_erm;
    finally
      automation.FTimer.Enabled := False;
    end;
    Form13.nr2;
    FillChar(drehPosition, SizeOf(drehPosition), 0);
    for i := 1 to gIntWert1315 - 1 do
      if (gChartRasterA[i][3] > DrehBasis) and
         (gChartRasterA[i][3] <= DrehBasis + 7) then
      begin
        j := gChartRasterA[i][3] - DrehBasis;
        drehPosition[j] := gChartRasterA[i][0];
        drehGeneration[j] := gChartRasterA[i][1];
      end;
    for i := 1 to 7 do
      Check(drehPosition[i] > 0, 'Nachfahre fuer Drehvergleich vorhanden');

    for i := 1 to 7 do
    begin
      Check(DataModule2.tblPersonen7.FindKey([DrehBasis + i]));
      DataModule2.tblPersonen7.Edit;
      DataModule2.tblPersonen7Vater.AsInteger := 0;
      DataModule2.tblPersonen7Mutter.AsInteger := 0;
      if i <= 3 then
      begin
        DataModule2.tblPersonen7Vater.AsInteger := DrehBasis + 2 * i;
        DataModule2.tblPersonen7Mutter.AsInteger := DrehBasis + 2 * i + 1;
      end;
      DataModule2.tblPersonen7.Post;
    end;
    DataModule2.tblPersonen.Refresh;
    Check(DataModule2.tblPersonen.FindKey([DrehBasis + 1]));
    gModus := 'Vorgr1';
    automation.FTimer.Enabled := True;
    try
      Form13.Vorf_erm;
    finally
      automation.FTimer.Enabled := False;
    end;
    Form13.vr1;
    for i := 1 to 7 do
    begin
      CheckEquals(DrehBasis + i, gChartRasterA[i][3],
        'Vorfahre fuer Drehvergleich vorhanden');
      j := 0;
      case i of
        1: j := 1;
        2: j := 3;
        3: j := 2;
        4: j := 7;
        5: j := 6;
        6: j := 5;
        7: j := 4;
      end;
      CheckEquals(drehGeneration[j] + 2, gChartRasterA[i][0],
        'Vorfahren stehen rechts der juengeren Generation');
      CheckEquals(5 - drehPosition[j], gChartRasterA[i][1],
        'Gespiegelte Reihenfolge behaelt Vater vor Mutter');
    end;
    Form13.vr1;
    for i := 1 to 7 do
    begin
      j := 0;
      case i of
        1: j := 1;
        2: j := 3;
        3: j := 2;
        4: j := 7;
        5: j := 6;
        6: j := 5;
        7: j := 4;
      end;
      CheckEquals(5 - drehPosition[j], gChartRasterA[i][1],
        'Wiederholte Aufbereitung behaelt die Position');
    end;
    bild.Canvas.Brush.Style := bsSolid;
    bild.Canvas.Brush.Color := clWhite;
    bild.Canvas.FillRect(Rect(0, 0, bild.Width, bild.Height));
    Form13.vz1(bild.Canvas);
    if GetEnvironmentVariable('AHN_GRAFIK_TEST_BILDER') = '1' then
      bild.SaveToFile(IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
        'vorfahren-drehung-test.bmp');
    Form13.scrVertikal.Position := 0;
    Form13.vz1(Form13.pntGrafik.Canvas);
    j := gChartRasterB[1][0];
    Form13.scrVertikal.Position := 2 * (gIntWert1311 + gChartXAbstand) + 10;
    i := Form13.scrVertikal.Position;
    Check(i > 0, 'Horizontales Scrollen ist verfuegbar');
    Form13.vz1(Form13.pntGrafik.Canvas);
    CheckEquals(j - i, gChartRasterB[1][0],
      'Horizontales Scrollen verschiebt das gesamte Raster gleichmaessig');
    Form13.scrVertikal.Position := 0;
  finally
    automation.FTimer.Enabled := False;
    if gesichert then
    begin
      anzahl := 0;
      for i := 0 to DataModule2.ComponentCount - 1 do
        if (DataModule2.Components[i] is TTable) and
           (SameText(ExtractFileName(TTable(DataModule2.Components[i]).TableName), 'AWD.DB') or
            SameText(ExtractFileName(TTable(DataModule2.Components[i]).TableName), 'MRG.DB')) then
        begin
          SetLength(tabellen, anzahl + 1);
          SetLength(tabellenAktiv, anzahl + 1);
          tabellen[anzahl] := TTable(DataModule2.Components[i]);
          tabellenAktiv[anzahl] := tabellen[anzahl].Active;
          tabellen[anzahl].Close;
          Inc(anzahl);
        end;
      StelleListenArbeitsfamilienWiederHer(TempDatenPfad, backupPfad,
        arbeitsnamen, True);
      for j := 0 to anzahl - 1 do
        if tabellenAktiv[j] then tabellen[j].Open;
    end;
    DataModule2.tblPersonen7.IndexName := altPersonenIndex;
    DataModule2.tblEhen4.IndexName := altEhenIndex;
    if not personen7WarOffen then DataModule2.tblPersonen7.Close;
    if not ehen4WarOffen then DataModule2.tblEhen4.Close;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.FindKey([altPerson]);
    DataModule2.tblPersonen.IndexName := altHauptIndex;
    gModus := altModus;
    gSuchZaehler := altBilder;
    gJahresFilter := altJahr;
    gGrafikSkala := altSkala;
    gObjTextWert13 := altCanvas;
    Form12.SpinEdit1.Value := altGeneration;
    bild.Free;
    automation.Free;
    manifestNachGrafik := OrdnerManifest(TempDatenPfad);
    try
      Check(ManifestGleich(manifestVorherGrafik, manifestNachGrafik, unterschied),
        'Grafiktest hinterlaesst die Kopie bytegleich: ' + unterschied);
    finally
      manifestNachGrafik.Free;
      manifestVorherGrafik.Free;
      for i := 0 to arbeitsnamen.Count - 1 do
        DeleteFile(PChar(IncludeTrailingPathDelimiter(backupPfad) + arbeitsnamen[i]));
      RemoveDir(backupPfad);
      arbeitsnamen.Free;
    end;
  end;
end;

procedure TGoldenTests.TestNamensUndOrtslistenOeffnenVorschau;
begin
  Check(SetupFehler = '', 'Setup-Fehler: ' + SetupFehler);
  Form1.allePersonen1Click(nil);
  try
    Check(DruckvorschauForm.Visible, 'Namensliste muss die Vorschau oeffnen');
    Check(DruckvorschauForm.FamilienblattVorschauAktiv);
    Check(DruckvorschauForm.FamilienblattSeitenzahl > 0);
    CheckEquals(3, DruckvorschauForm.ListenSpalten,
      'Namensliste hat drei Spalten auf A4');
  finally
    DruckvorschauForm.Close;
  end;
  Form1.allePersonen2Click(nil);
  try
    Check(DruckvorschauForm.Visible, 'Ortsliste muss die Vorschau oeffnen');
    Check(DruckvorschauForm.FamilienblattVorschauAktiv);
    Check(DruckvorschauForm.FamilienblattSeitenzahl > 0);
    CheckEquals(2, DruckvorschauForm.ListenSpalten,
      'Ortsliste hat zwei Spalten auf A4');
  finally
    DruckvorschauForm.Close;
  end;
end;

procedure TGoldenTests.TestFixtureVoraussetzungen;
var
  erste: Integer;
begin
  Check(SetupFehler = '', 'Setup-Fehler: ' + SetupFehler);
  Check(FileExists(FixturePfad + 'Data.hej'), 'Data.hej vorhanden');
  Check(FileExists(FixturePfad + 'Test.hej'), 'Test.hej vorhanden');
  Check(FileExists(FixturePfad + 'AWD.DB'), 'AWD.DB der Fixture vorhanden');
  Check(DateienGleich(FixturePfad + 'Data.hej', FixturePfad + 'Test.hej',
    erste), 'Data.hej und Test.hej sind bytegleich; erste Abweichung Byte ' +
    IntToStr(erste));
end;

procedure TGoldenTests.TestGoldenByteGleich;
begin
  Check(SetupFehler = '', 'Setup-Fehler: ' + SetupFehler);
  Check(FileExists(ZielDatei), 'Zieldatei wurde erzeugt: ' + ZielDatei);
  Check(GoldenVergleichErgebnis,
    '.hej bytegleich zu Test.hej; erste Abweichung bei Byte ' +
    IntToStr(ErsteAbweichungGolden));
end;

procedure TGoldenTests.TestDatenmanifest;
var
  unterschied: string;
begin
  Check(Assigned(ManifestVorher), 'Kontrollmanifest vorhanden');
  Check(Assigned(ManifestNachher), 'Manifest nach der Sicherung vorhanden');
  if Assigned(ManifestVorher) and Assigned(ManifestNachher) then
    Check(ManifestGleich(ManifestVorher, ManifestNachher, unterschied),
      'Datenmanifest unveraendert: ' + unterschied);
end;

procedure TGoldenTests.TestFrischeTestordnerUndManifest;
var
  Praefix, Ordner1, Ordner2, Unterschied: string;
  Inhalt, Vorher, Nachher: TStringList;
begin
  Praefix := ExtractFilePath(ExcludeTrailingPathDelimiter(TempDatenPfad)) +
    'isolationsprobe_';
  Ordner1 := NeuerGoldenOrdner(Praefix);
  Ordner2 := '';
  Inhalt := TStringList.Create;
  Vorher := nil;
  Nachher := nil;
  try
    Ordner2 := NeuerGoldenOrdner(Praefix);
    Check(Ordner1 <> Ordner2, 'Bestehender Testordner wird nicht wiederverwendet');
    Inhalt.Text := 'erster Inhalt';
    Inhalt.SaveToFile(Ordner1 + 'OUTP.db');
    Vorher := OrdnerManifest(Ordner1);
    Check(RenameFile(Ordner1 + 'OUTP.db', Ordner1 + 'outp.db'));
    Nachher := OrdnerManifest(Ordner1);
    Check(ManifestGleich(Vorher, Nachher, Unterschied),
      'Grossschreibung des Dateinamens aendert den Inhalt nicht');
    FreeAndNil(Nachher);
    Inhalt.Text := 'anderer Inhalt';
    Inhalt.SaveToFile(Ordner1 + 'outp.db');
    Nachher := OrdnerManifest(Ordner1);
    Check(not ManifestGleich(Vorher, Nachher, Unterschied),
      'Geaenderter Dateiinhalt bleibt erkennbar');
  finally
    Nachher.Free;
    Vorher.Free;
    Inhalt.Free;
    DeleteFile(PChar(Ordner1 + 'outp.db'));
    RemoveDir(Ordner1);
    if Ordner2 <> '' then RemoveDir(Ordner2);
  end;
end;

procedure TGoldenTests.TestBilderGalerieImHauptformular;
begin
  Check(Assigned(Form1), 'Hauptformular ist fuer den Golden-Start erzeugt');
  if Assigned(Form1) then
  begin
    Check(Assigned(Form1.BilderGalerie), 'Galerie-Frame ist in Form1 gestreamt');
    CheckEquals(31, Form1.BilderGalerie.ComponentCount,
      'Frame enthaelt 25 Bildslots und sechs Labels');
    Check(Form1.BilderGalerie.FindComponent('imgWert26') <> nil,
      'letzter Bildslot wird aus Frame-DFM geladen');
  end;
end;

procedure TGoldenTests.TestOFBDruckmenueOeffnetGemeinsameVorschau;
const
  TestNummer = 930999;
var
  automation: TOFBMenuAutomation;
  abbrechenAutomation: TOFBMenuAutomation;
  namen: TStringList;
  tabellen: array of TTable;
  aktiv: array of Boolean;
  indexNamen: array of string;
  manifestVorher, manifestNachher: TStringList;
  backupPfad, unterschied: string;
  alteNamen, alteOrte: TStringList;
  alterModus, alterTitel, alterText24, alterText242, alterText32,
    alterText33, alterText34, alterText35, alterText36, alterText39,
    alterButton, alterStatusText: string;
  alterPerson, alterListenA, alterListenB: Integer;
  alterSeite: TTabSheet;
  alterFrameHoehe: Integer;
  alterCursor: TCursor;
  alterStatusSichtbar: Boolean;
  alteOFBWerte: array[0..17] of Integer;
  gesichert, alteTextOption, alteUIDOption, alteAenderungOption,
    alteEinzelOption: Boolean;
  testName: string;
  i: Integer;
begin
  Check(SetupFehler = '', 'Setup-Fehler: ' + SetupFehler);
  if SetupFehler <> '' then Exit;

  backupPfad := ExcludeTrailingPathDelimiter(NeuerGoldenOrdner(
    IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
    'AHN_OFB_' + IntToStr(GetCurrentProcessId) + '_'));

  namen := TStringList.Create;
  manifestVorher := OrdnerManifest(TempDatenPfad);
  alteNamen := gStrWert162;
  alteOrte := gStrWert163;
  alterModus := gModus;
  alterTitel := gStrWert16;
  alterText24 := gStrTextWert24;
  alterText242 := gStrTextWert242;
  alterText32 := gStrTextWert32;
  alterText33 := gStrTextWert33;
  alterText34 := gStrTextWert34;
  alterText35 := gStrTextWert35;
  alterText36 := gStrTextWert36;
  alterText39 := gStrTextWert39;
  alterButton := gStrTextWert113;
  alterListenA := gListenZaehlerA;
  alterListenB := gListenZaehlerB;
  alterPerson := DataModule2.tblPersonenNummer.AsInteger;
  alterSeite := Form1.pagWert1.ActivePage;
  alterFrameHoehe := Form1.BearbeitenFrame.Height;
  alterCursor := Screen.Cursor;
  alterStatusSichtbar := Form1.BearbeitenFrame.lblWert19.Visible;
  alterStatusText := Form1.BearbeitenFrame.lblWert19.Caption;
  alteTextOption := Form24.chkText.Checked;
  alteUIDOption := Form24.chkUID.Checked;
  alteAenderungOption := Form24.chkLetzteAenderung.Checked;
  alteEinzelOption := Form24.chkAuchEinzelpersonen.Checked;
  alteOFBWerte[0] := gIntWert24;
  alteOFBWerte[1] := gIntWert242;
  alteOFBWerte[2] := gIntWert243;
  alteOFBWerte[3] := gIntWert244;
  alteOFBWerte[4] := gIntWert245;
  alteOFBWerte[5] := gIntWert246;
  alteOFBWerte[6] := gIntWert247;
  alteOFBWerte[7] := gIntWert248;
  alteOFBWerte[8] := gIntWert249;
  alteOFBWerte[9] := gIntWert2410;
  alteOFBWerte[10] := gIntWert2411;
  alteOFBWerte[11] := gIntWert2412;
  alteOFBWerte[12] := gIntWert2413;
  alteOFBWerte[13] := gIntWert2414;
  alteOFBWerte[14] := gIntWert2415;
  alteOFBWerte[15] := gIntWert2416;
  alteOFBWerte[16] := gIntWert2417;
  alteOFBWerte[17] := gIntWert2418;
  gesichert := False;
  automation := nil;
  abbrechenAutomation := nil;
  try
    SichereListenArbeitsfamilien(TempDatenPfad, backupPfad, namen);
    SichereListenArbeitsfamilien(TempDatenPfad, backupPfad, namen, True);
    gesichert := True;

    SetLength(tabellen, 0);
    SetLength(aktiv, 0);
    SetLength(indexNamen, 0);
    for i := 0 to DataModule2.ComponentCount - 1 do
      if DataModule2.Components[i] is TTable then
      begin
        if SameText(ExtractFileName(TTable(DataModule2.Components[i]).TableName),
          'VORF.DB') or
          SameText(ExtractFileName(TTable(DataModule2.Components[i]).TableName),
          'OUTP.DB') or
          SameText(ExtractFileName(TTable(DataModule2.Components[i]).TableName),
          'ALFLS.DB') or
          SameText(ExtractFileName(TTable(DataModule2.Components[i]).TableName),
          'AWD.DB') or
          SameText(ExtractFileName(TTable(DataModule2.Components[i]).TableName),
          'MRG.DB') then
        begin
          SetLength(tabellen, Length(tabellen) + 1);
          SetLength(aktiv, Length(aktiv) + 1);
          SetLength(indexNamen, Length(indexNamen) + 1);
          tabellen[High(tabellen)] := TTable(DataModule2.Components[i]);
          aktiv[High(aktiv)] := tabellen[High(tabellen)].Active;
          indexNamen[High(indexNamen)] := tabellen[High(tabellen)].IndexName;
        end;
      end;

    DataModule2.tblNachnamen.Open;
    DataModule2.tblNachnamen.First;
    testName := DataModule2.tblNachnamenName.AsString;
    Check(testName <> '', 'Testnachname vorhanden');
    DataModule2.tblPersonen7.Open;
    DataModule2.tblPersonen7.IndexName := '';
    Check(not DataModule2.tblPersonen7.FindKey([TestNummer]));
    DataModule2.tblPersonen7.Append;
    DataModule2.tblPersonen7Nummer.AsInteger := TestNummer;
    DataModule2.tblPersonen7Name.AsString := testName;
    DataModule2.tblPersonen7Geschlecht.AsString := 'M';
    DataModule2.tblPersonen7Kommentar.AsString :=
      '!Titel: OFBtitel'#13#10'!UID: ofb-uid'#13#10 +
      '!Letzte Aenderung: 2001-02-03 04:05:06'#13#10 +
      '!GEDCOM SOURCE: ofbgeheim'#13#10'\!OFBtext';
    DataModule2.tblPersonen7.Post;
    DataModule2.tblPersonen.Refresh;
    automation := TOFBMenuAutomation.Create(nil);
    automation.Wunschname := testName;
    automation.PersonenfelderPruefen := True;
    automation.TimerKomponente.Enabled := True;
    Form1.OFBDruck1Click(nil);
    for i := 1 to 20 do
    begin
      Application.ProcessMessages;
      if not automation.TimerKomponente.Enabled then Break;
      Sleep(50);
    end;
    automation.TimerKomponente.Enabled := False;
    Check(automation.Fehler = '', automation.Fehler);
    Check(automation.VorschauGesehen,
      'OFB-Druckknopf oeffnet die gemeinsame Vorschau (timer=' +
      IntToStr(automation.TimerAufrufe) + ', parameter=' +
      IntToStr(automation.ParameterDialoge) + ', titel=' +
      IntToStr(automation.TitelDialoge) + ')');
    Check(Pos('Golden OFB', automation.Titel + ' ' + automation.Untertitel) > 0,
      'Ueberschrift wird an die gemeinsame Vorschau uebergeben');
    CheckEquals(#220'berschrift : ', automation.Frage, 'OFB-Frage mit Umlaut');
    Check(Pos(UpperCase(automation.AusgewaehlterName),
      UpperCase(automation.Zeilen)) > 0,
      'Vorschau enthaelt den ausgewaehlten Nachnamen');
    Check(Pos('Titel: OFBtitel', automation.Zeilen) > 0);
    Check(Pos('UID: ofb-uid', automation.Zeilen) > 0);
    Check(Pos('Letzte ' + #196 + 'nderung: 2001-02-03 04:05:06',
      automation.Zeilen) > 0);
    Check(Pos('!OFBtext', automation.Zeilen) > 0);
    Check(Pos('ofbgeheim', automation.Zeilen) = 0);

    abbrechenAutomation := TOFBMenuAutomation.Create(nil);
    abbrechenAutomation.Abbrechen := True;
    abbrechenAutomation.TimerKomponente.Enabled := True;
    Form1.OFBDruck1Click(nil);
    Application.ProcessMessages;
    abbrechenAutomation.TimerKomponente.Enabled := False;
    Check(not abbrechenAutomation.VorschauGesehen,
      'Abbrechen oeffnet keine OFB-Vorschau');
  finally
    Form24.chkText.Checked := alteTextOption;
    Form24.chkUID.Checked := alteUIDOption;
    Form24.chkLetzteAenderung.Checked := alteAenderungOption;
    Form24.chkAuchEinzelpersonen.Checked := alteEinzelOption;
    if Assigned(automation) then
      automation.TimerKomponente.Enabled := False;
    if Assigned(abbrechenAutomation) then
      abbrechenAutomation.TimerKomponente.Enabled := False;
    if DruckvorschauForm.Visible then
      DruckvorschauForm.Close;
    if Form24.Visible then
      Form24.sbtAbbruchClick(nil);
    if gesichert then
    begin
      for i := 0 to High(tabellen) do
        tabellen[i].Close;
      StelleListenArbeitsfamilienWiederHer(TempDatenPfad, backupPfad, namen);
      StelleListenArbeitsfamilienWiederHer(TempDatenPfad, backupPfad, namen,
        True);
      for i := 0 to High(tabellen) do
      begin
        tabellen[i].IndexName := indexNamen[i];
        if aktiv[i] then
          tabellen[i].Open;
      end;
      if alterPerson > 0 then
      begin
        DataModule2.tblPersonen.IndexName := '';
        DataModule2.tblPersonen.FindKey([alterPerson]);
      end;
      Form1.pagWert1.ActivePage := alterSeite;
      Form1.anzeigen;
      Form1.BearbeitenFrame.lblWert19.Caption := alterStatusText;
      Form1.BearbeitenFrame.lblWert19.Visible := alterStatusSichtbar;
      Application.ProcessMessages;
      Form1.BearbeitenFrame.Height := alterFrameHoehe;
      CheckEquals(alterFrameHoehe, Form1.BearbeitenFrame.Height,
        'OFB-Menuepfad stellt die Frame-Geometrie wieder her');
      manifestNachher := OrdnerManifest(TempDatenPfad);
      try
        Check(ManifestGleich(manifestVorher, manifestNachher, unterschied),
          'OFB-Menuepfad hinterlaesst die Fixture bytegleich: ' + unterschied);
      finally
        manifestNachher.Free;
      end;
    end;
    if (gStrWert162 <> nil) and (gStrWert162 <> alteNamen) then
      gStrWert162.Free;
    if (gStrWert163 <> nil) and (gStrWert163 <> alteOrte) then
      gStrWert163.Free;
    gStrWert162 := alteNamen;
    gStrWert163 := alteOrte;
    gModus := alterModus;
    gStrWert16 := alterTitel;
    gStrTextWert24 := alterText24;
    gStrTextWert242 := alterText242;
    gStrTextWert32 := alterText32;
    gStrTextWert33 := alterText33;
    gStrTextWert34 := alterText34;
    gStrTextWert35 := alterText35;
    gStrTextWert36 := alterText36;
    gStrTextWert39 := alterText39;
    gStrTextWert113 := alterButton;
    gListenZaehlerA := alterListenA;
    gListenZaehlerB := alterListenB;
    gIntWert24 := alteOFBWerte[0];
    gIntWert242 := alteOFBWerte[1];
    gIntWert243 := alteOFBWerte[2];
    gIntWert244 := alteOFBWerte[3];
    gIntWert245 := alteOFBWerte[4];
    gIntWert246 := alteOFBWerte[5];
    gIntWert247 := alteOFBWerte[6];
    gIntWert248 := alteOFBWerte[7];
    gIntWert249 := alteOFBWerte[8];
    gIntWert2410 := alteOFBWerte[9];
    gIntWert2411 := alteOFBWerte[10];
    gIntWert2412 := alteOFBWerte[11];
    gIntWert2413 := alteOFBWerte[12];
    gIntWert2414 := alteOFBWerte[13];
    gIntWert2415 := alteOFBWerte[14];
    gIntWert2416 := alteOFBWerte[15];
    gIntWert2417 := alteOFBWerte[16];
    gIntWert2418 := alteOFBWerte[17];
    automation.Free;
    abbrechenAutomation.Free;
    manifestVorher.Free;
    for i := 0 to namen.Count - 1 do
      DeleteFile(PChar(IncludeTrailingPathDelimiter(backupPfad) + namen[i]));
    namen.Free;
    RemoveDir(backupPfad);
    Screen.Cursor := alterCursor;
  end;
end;

procedure TQuellenverwaltungTests.TestQuellenverwaltungSpeichernAbbrechenUndUmbenennen;
const
  Alt = 'ZZ Quellenverwaltung Test Alt';
  Neu = 'ZZ Quellenverwaltung Test Neu';
  Andere = 'ZZ Quellenverwaltung Test Andere';
  NurTitel = 'ZZ Quellenverwaltung Test Nur Titel';
var
  Personen, Ehen: TTable;
  Automation: TQuellenDialogAutomation;
  AlterAfterPost: TDataSetNotifyEvent;
  Nummer, EheNummer, AltePerson: Integer;
  FokoOffen, Fehler: Boolean;
  FokoIndex, Kommentar, AlterComboText, AlterPersonenIndex: string;

  procedure QuelleAnlegen(const ATitel: string);
  begin
    DataModule2.tblGedcomQuellenTitel.Append;
    DataModule2.tblGedcomQuellenTitelTitel.AsString := ATitel;
    DataModule2.tblGedcomQuellenTitel.Post;
  end;

  procedure DialogOeffnen(const ATitel: string);
  begin
    gListBoxAuswahl := ATitel;
    Form30.Show;
  end;

  procedure Eingeben(AEdit: TDBEdit; const AText: string);
  var
    I: Integer;
  begin
    AEdit.SetFocus;
    AEdit.SelectAll;
    if AText = '' then
      AEdit.Perform(WM_CHAR, VK_BACK, 0)
    else
      for I := 1 to Length(AText) do
        AEdit.Perform(WM_CHAR, Ord(AText[I]), 0);
  end;

  procedure QuelleSuchen(const ATitel: string);
  begin
    DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
    Check(DataModule2.tblGedcomQuellenTitel.FindKey([ATitel]),
      'Quelle nicht gefunden: ' + ATitel);
  end;

  procedure QuelleLoeschen(const ATitel: string);
  begin
    DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
    if DataModule2.tblGedcomQuellenTitel.FindKey([ATitel]) then
      DataModule2.tblGedcomQuellenTitel.Delete;
  end;

begin
  Check(SetupFehler = '', 'Setup-Fehler: ' + SetupFehler);
  Personen := TTable.Create(nil);
  Ehen := TTable.Create(nil);
  Automation := TQuellenDialogAutomation.Create(nil);
  AlterAfterPost := DataModule2.tblGedcomQuellenTitel.AfterPost;
  Nummer := 900000001;
  EheNummer := 0;
  FokoOffen := DataModule2.tblFokoMitglieder.Active;
  FokoIndex := DataModule2.tblFokoMitglieder.IndexName;
  AlterComboText := Form1.DetailsFrame.cmbWert11.Text;
  AltePerson := DataModule2.tblPersonenNummer.AsInteger;
  AlterPersonenIndex := DataModule2.tblPersonen.IndexName;
  try
    DataModule2.tblGedcomQuellenTitel.Open;
    DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
    Check(not DataModule2.tblGedcomQuellenTitel.FindKey([Alt]));
    Check(not DataModule2.tblGedcomQuellenTitel.FindKey([Andere]));
    Check(not DataModule2.tblGedcomQuellenTitel.FindKey([NurTitel]));
    QuelleAnlegen(Alt);
    DataModule2.tblGedcomQuellenTitel.Edit;
    DataModule2.tblGedcomQuellenTitelAbk.AsString := 'Test-Abk';
    DataModule2.tblGedcomQuellenTitelPubl.AsString := 'Test-Anbieter';
    DataModule2.tblGedcomQuellenTitelBem.AsString := 'Test-Bemerkung';
    DataModule2.tblGedcomQuellenTitel.Post;
    QuelleAnlegen(Andere);
    QuelleAnlegen(NurTitel);

    DialogOeffnen(NurTitel);
    Form30.bbtFertigClick(nil);
    QuelleSuchen(NurTitel);
    CheckEquals('', DataModule2.tblGedcomQuellenTitelPubl.AsString);
    CheckEquals('', DataModule2.tblGedcomQuellenTitelBem.AsString);

    DialogOeffnen(Alt);
    Form30.bbtFertigClick(nil);
    QuelleSuchen(Alt);

    Form29.Show;
    Form29.FormActivate(nil);
    Form29.lstQuellen.ItemIndex := Form29.lstQuellen.Items.IndexOf(Alt);
    Check(Form29.lstQuellen.ItemIndex >= 0);
    Automation.Timer.Enabled := True;
    Form29.lstQuellenDblClick(nil);
    Check(Automation.Gesehen, 'Quelldialog aus der Liste geöffnet');
    CheckEquals('', Automation.Fehler);
    Check(not Form30.Visible, 'Fertig schließt den modalen Quelldialog');
    Form29.Close;

    DialogOeffnen(Alt);
    Eingeben(Form30.dbeEreig, 'Taufe');
    Check(DataModule2.tblGedcomQuellenTitel.State = dsEdit, 'Ereignisfeld startet Bearbeitung');
    Form30.bbtFertigClick(nil);
    QuelleSuchen(Alt);
    CheckEquals('Test-Abk', DataModule2.tblGedcomQuellenTitelAbk.AsString);
    CheckEquals('Taufe', DataModule2.tblGedcomQuellenTitelEreig.AsString);
    CheckEquals('Test-Anbieter', DataModule2.tblGedcomQuellenTitelPubl.AsString);
    CheckEquals('Test-Bemerkung', DataModule2.tblGedcomQuellenTitelBem.AsString);
    CheckEquals('', DataModule2.tblGedcomQuellenTitelVon.AsString);
    CheckEquals('', DataModule2.tblGedcomQuellenTitelBis.AsString);
    CheckEquals('', DataModule2.tblGedcomQuellenTitelStandort.AsString);
    CheckEquals('', DataModule2.tblGedcomQuellenTitelRep.AsString);
    CheckEquals('', DataModule2.tblGedcomQuellenTitelBestand.AsString);
    CheckEquals('', DataModule2.tblGedcomQuellenTitelMed.AsString);
    Check(FokoOffen = DataModule2.tblFokoMitglieder.Active, 'FOKO unverändert');
    CheckEquals(FokoIndex, DataModule2.tblFokoMitglieder.IndexName);

    DialogOeffnen(Alt);
    Eingeben(Form30.dbeAbk, 'Verwerfen');
    Check(DataModule2.tblGedcomQuellenTitel.State = dsEdit, 'Abkürzung startet Bearbeitung');
    Form30.bbtAbbruchClick(nil);
    QuelleSuchen(Alt);
    CheckEquals('Test-Abk', DataModule2.tblGedcomQuellenTitelAbk.AsString);
    DialogOeffnen(Alt);
    Eingeben(Form30.dbeAbk, 'Fenster schliessen');
    Form30.Close;
    QuelleSuchen(Alt);
    CheckEquals('Test-Abk', DataModule2.tblGedcomQuellenTitelAbk.AsString);

    DialogOeffnen(Alt);
    Eingeben(Form30.dbeTitel, '');
    Fehler := False;
    try
      Form30.bbtFertigClick(nil);
    except
      on E: Exception do Fehler := True;
    end;
    Check(Fehler, 'Leerer Titel muss abgewiesen werden');
    Form30.bbtAbbruchClick(nil);
    QuelleSuchen(Alt);

    DialogOeffnen(Alt);
    Eingeben(Form30.dbeTitel, Andere);
    Fehler := False;
    try
      Form30.bbtFertigClick(nil);
    except
      on E: Exception do Fehler := True;
    end;
    Check(Fehler, 'Doppelter Titel muss abgewiesen werden');
    Form30.bbtAbbruchClick(nil);
    QuelleSuchen(Alt);
    QuelleSuchen(Andere);

    Personen.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Personen.TableName := DataModule2.tblPersonen.TableName;
    Personen.Open;
    while Personen.FindKey([Nummer]) do Inc(Nummer);
    Personen.Append;
    Personen.FieldByName('Nummer').AsInteger := Nummer;
    Personen.FieldByName('Name').AsString := 'Quellentest';
    Personen.FieldByName('Quelle').AsString := Alt;
    Personen.FieldByName('Quelleg').AsString := Alt;
    Personen.FieldByName('Quellet').AsString := Andere;
    Personen.FieldByName('Quelles').AsString := Alt + ' Zusatz';
    Personen.FieldByName('Quelleb').AsString := Alt;
    Personen.FieldByName('Kommentar').AsString :=
      '!GEDCOM UID: unveraendert' + #13#10 + 'Sichtbarer Kommentar';
    Personen.Post;
    Ehen.DatabaseName := DataModule2.tblEhen.DatabaseName;
    Ehen.TableName := DataModule2.tblEhen.TableName;
    Ehen.Open;
    Ehen.Append;
    Ehen.FieldByName('Nummer').AsInteger := Nummer;
    Ehen.FieldByName('Epnum').AsInteger := Nummer + 1;
    Ehen.FieldByName('Hqu').AsString := Alt;
    Ehen.FieldByName('Saqu').AsString := Alt;
    Ehen.FieldByName('Schqu').AsString := Andere;
    Ehen.Post;
    EheNummer := Ehen.FieldByName('Numr').AsInteger;

    if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen.Cancel;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.Refresh;
    Check(DataModule2.tblPersonen.FindKey([Nummer]), 'Testperson ist aktuelle Person');
    Check(Pos('Sichtbarer Kommentar', DataModule2.tblPersonenKommentar.AsString) > 0);

    DialogOeffnen(Alt);
    Eingeben(Form30.dbeTitel, Neu);
    Check(DataModule2.tblGedcomQuellenTitel.State = dsEdit, 'Titel startet Bearbeitung');
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenName.AsString := 'Ungespeicherte Änderung';
    Fehler := False;
    try
      Form30.bbtFertigClick(nil);
    except
      on E: Exception do Fehler := True;
    end;
    Check(Fehler, 'Ungespeicherte Person darf nicht überschrieben werden');
    Check(DataModule2.tblPersonen.Modified, 'Personenänderung bleibt erhalten');
    DataModule2.tblPersonen.Cancel;

    DataModule2.tblGedcomQuellenTitel.AfterPost := Automation.FehlerNachPost;
    try
      Fehler := False;
      try
        Form30.bbtFertigClick(nil);
      except
        on E: Exception do Fehler := True;
      end;
      Check(Fehler, 'Fehler beim Post muss gemeldet werden');
    finally
      DataModule2.tblGedcomQuellenTitel.AfterPost := AlterAfterPost;
    end;
    QuelleSuchen(Alt);
    Check(not DataModule2.tblGedcomQuellenTitel.FindKey([Neu]),
      'Rollback stellt den ursprünglichen Quellentitel wieder her');
    Personen.Refresh;
    Check(Personen.FindKey([Nummer]));
    CheckEquals(Alt, Personen.FieldByName('Quelle').AsString);
    Form30.Close;

    DialogOeffnen(Alt);
    Eingeben(Form30.dbeTitel, Neu);
    Form1.DetailsFrame.cmbWert11.Items.Add(Alt);
    Form1.DetailsFrame.cmbWert11.Text := Alt;
    Form30.bbtFertigClick(nil);
    QuelleSuchen(Neu);
    CheckEquals('Test-Abk', DataModule2.tblGedcomQuellenTitelAbk.AsString);
    CheckEquals('Taufe', DataModule2.tblGedcomQuellenTitelEreig.AsString);
    CheckEquals('Test-Anbieter', DataModule2.tblGedcomQuellenTitelPubl.AsString);
    CheckEquals('Test-Bemerkung', DataModule2.tblGedcomQuellenTitelBem.AsString);
    Check(not DataModule2.tblGedcomQuellenTitel.FindKey([Alt]), 'Alter Titel entfernt');
    Personen.Refresh;
    Check(Personen.FindKey([Nummer]));
    CheckEquals(Neu, Personen.FieldByName('Quelle').AsString);
    CheckEquals(Neu, Personen.FieldByName('Quelleg').AsString);
    CheckEquals(Andere, Personen.FieldByName('Quellet').AsString);
    CheckEquals(Alt + ' Zusatz', Personen.FieldByName('Quelles').AsString);
    CheckEquals(Neu, Personen.FieldByName('Quelleb').AsString);
    CheckEquals(Neu, DataModule2.tblPersonenQuelle.AsString);
    Check(Pos('Sichtbarer Kommentar', DataModule2.tblPersonenKommentar.AsString) > 0);
    Kommentar := Personen.FieldByName('Kommentar').AsString;
    CheckEquals('unveraendert', PersonenUID(Kommentar));
    Check(HatPersonenCHAN(Kommentar), 'Personenänderung aktualisiert CHAN');
    Check(Pos('Sichtbarer Kommentar', Kommentar) > 0);
    Ehen.Refresh;
    Check(Ehen.FindKey([EheNummer]));
    CheckEquals(Neu, Ehen.FieldByName('Hqu').AsString);
    CheckEquals(Neu, Ehen.FieldByName('Saqu').AsString);
    CheckEquals(Andere, Ehen.FieldByName('Schqu').AsString);
    CheckEquals(Neu, Form1.DetailsFrame.cmbWert11.Text);
    Form1.DetailsFrame.cmbWert11.OnDropDown(Form1.DetailsFrame.cmbWert11);
    Check(Form1.DetailsFrame.cmbWert11.Items.IndexOf(Alt) < 0);
    Check(Form1.DetailsFrame.cmbWert11.Items.IndexOf(Neu) >= 0);

    Form1.listen_akt;
    Form1.DetailsFrame.cmbWert11.Text := Neu;
    Form1.DetailsFrame.cmbWert11.OnDropDown(Form1.DetailsFrame.cmbWert11);
    Check(Form1.DetailsFrame.cmbWert11.Items.IndexOf(Neu) >= 0,
      'Aktualisierter Quellentitel steht in der Personenliste');
    Form1.EheFrame.cmbWert23.Text := NurTitel;
    Form1.EheFrame.cmbWert23.OnDropDown(Form1.EheFrame.cmbWert23);
    Check(Form1.EheFrame.cmbWert23.Items.IndexOf(NurTitel) >= 0,
      'Titel ohne Zusatzfelder steht in der Verbindungsliste');
    QuelleSuchen(NurTitel);
  finally
    DataModule2.tblGedcomQuellenTitel.AfterPost := AlterAfterPost;
    Automation.Timer.Enabled := False;
    if Form30.Visible then Form30.Close;
    if Form29.Visible then Form29.Close;
    if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen.Cancel;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.FindKey([AltePerson]);
    DataModule2.tblPersonen.IndexName := AlterPersonenIndex;
    if Ehen.Active and (EheNummer <> 0) and Ehen.FindKey([EheNummer]) then
      Ehen.Delete;
    if Personen.Active and Personen.FindKey([Nummer]) then Personen.Delete;
    Ehen.Free;
    Personen.Free;
    Automation.Free;
    if DataModule2.tblGedcomQuellenTitel.State in [dsEdit, dsInsert] then
      DataModule2.tblGedcomQuellenTitel.Cancel;
    QuelleLoeschen(Alt);
    QuelleLoeschen(Neu);
    QuelleLoeschen(Andere);
    QuelleLoeschen(NurTitel);
    Form1.DetailsFrame.cmbWert11.Text := AlterComboText;
  end;
end;

initialization
  RegisterTest(TGoldenTests.Suite);
  RegisterTest(TQuellenverwaltungTests.Suite);
end.
