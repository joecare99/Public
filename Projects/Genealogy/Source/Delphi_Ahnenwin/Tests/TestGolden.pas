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
    procedure TestGoldenByteGleich;
    procedure TestDatenmanifest;
    procedure TestBilderGalerieImHauptformular;
    procedure TestNamensUndOrtslistenOeffnenVorschau;
    procedure TestUnbekannterOrtLiefertKeineNamen;
    procedure TestVorfahrenlisteSchliesstMeldungBeiLeeremErgebnis;
  end;

implementation

uses
  Windows, Messages, SysUtils, Classes, ExtCtrls, DBTables, GoldenKontext,
  AHNHauptfenster, AHNBilderGalerie, AHNDruckvorschau, AHNDatenmodul,
  AHNListenParameter, AHNZentralerBericht, AHNGlobals;

type
  TAncestorDialogAutomation = class(TComponent)
  private
    FTimer: TTimer;
    FParameterErledigt: Boolean;
    FMeldungenGeschlossen: Integer;
    procedure Timer(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    property TimerAktiv: Boolean read FParameterErledigt;
    property MeldungenGeschlossen: Integer read FMeldungenGeschlossen;
  end;

constructor TAncestorDialogAutomation.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 50;
  FTimer.OnTimer := Timer;
end;

procedure TAncestorDialogAutomation.Timer(Sender: TObject);
var
  dialogFenster: HWND;
begin
  if not FParameterErledigt then
  begin
    if (Form19 <> nil) and Form19.Visible then
    begin
      Form19.cmbListenart.ItemIndex := 0;
      Form19.edtGenerationen.Text := '2';
      Form19.edtKekNr.Text := '10';
      Form19.bbtFertig.Click;
      FParameterErledigt := True;
    end;
    Exit;
  end;

  if (Form16 = nil) or not Form16.Visible then
  begin
    dialogFenster := FindWindow('TMessageForm', nil);
    if dialogFenster <> 0 then
    begin
      SendMessage(dialogFenster, WM_CLOSE, 0, 0);
      Inc(FMeldungenGeschlossen);
    end;
  end;
end;

procedure SichereListenArbeitsfamilien(const AQuellpfad, AZielpfad: string;
  ANamen: TStrings);
const
  Basen: array[0..2] of string = ('VORF', 'OUTP', 'alfls');
var
  i: Integer;
  suche: TSearchRec;
  quellname, zielname: string;
begin
  for i := Low(Basen) to High(Basen) do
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

procedure StelleListenArbeitsfamilienWiederHer(const AQuellpfad,
  AZielpfad: string; ANamen: TStrings);
const
  Basen: array[0..2] of string = ('VORF', 'OUTP', 'alfls');
var
  i, j: Integer;
  suche: TSearchRec;
  name, quellname, zielname: string;
begin
  for i := Low(Basen) to High(Basen) do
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

procedure TGoldenTests.TestVorfahrenlisteSchliesstMeldungBeiLeeremErgebnis;
var
  automation: TAncestorDialogAutomation;
  arbeitsnamen, manifestNachher: TStringList;
  backupPfad, unterschied: string;
  i, altePersonNummer, testPersonNummer: Integer;
  sichernErfolgreich, zustandGesichert: Boolean;
  vorfIndex, ausgabeIndex, alphabetIndex: string;
  personenIndex, ehenIndex, quellenIndex: string;
  alteListenSpalten: Integer;
  alterModus: string;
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
  alteListenSpalten := 1;
  alterModus := '';
  altePersonNummer := 0;
  backupPfad := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
    'AHN_Ancestor_' + IntToStr(GetCurrentProcessId);
  Check(not DirectoryExists(backupPfad), 'frischer Sicherungspfad');
  if DirectoryExists(backupPfad) then
    Exit;
  if not ForceDirectories(backupPfad) then
    Fail('Sicherungspfad konnte nicht erstellt werden.');

  arbeitsnamen := TStringList.Create;
  automation := TAncestorDialogAutomation.Create(nil);
  try
    SichereListenArbeitsfamilien(FixturePfad, backupPfad, arbeitsnamen);
    sichernErfolgreich := True;
    vorfIndex := DataModule2.tblVorfahren.IndexName;
    ausgabeIndex := DataModule2.tblAusgabeZeilen.IndexName;
    alphabetIndex := DataModule2.tblAlphabetListe.IndexName;
    personenIndex := DataModule2.tblPersonen7.IndexName;
    ehenIndex := DataModule2.tblEhen4.IndexName;
    quellenIndex := DataModule2.tblGedcomQuellenTitel.IndexName;
    alteListenSpalten := Form15.qrpWert1.Page.Columns;
    alterModus := gModus;
    zustandGesichert := True;
    altePersonNummer := DataModule2.tblPersonenNummer.AsInteger;
    Check(DataModule2.tblPersonen.FindKey([1]),
      'Fixture enthaelt die erwartete Startperson 1');
    testPersonNummer := DataModule2.tblPersonenNummer.AsInteger;

    automation.FTimer.Enabled := True;
    Form1.Listen2Click(nil);
    automation.FTimer.Enabled := False;

    Check(automation.TimerAktiv, 'Parameterdialog wurde bestaetigt');
    Check(automation.MeldungenGeschlossen > 0,
      'Ergebnis-Meldung wurde bestaetigt');
    Check(not Form16.Visible,
      'Einpersonenfixture ohne Vorfahren zeigt keine leere Vorschau');
    DataModule2.tblVorfahren.First;
    CheckEquals(testPersonNummer, DataModule2.tblVorfahrenNummer.AsInteger,
      'Vorfahrenberechnung startet bei der ausgewaehlten Person');
  finally
    automation.FTimer.Enabled := False;
    if Form16.Visible then
      Form16.Close;
    if sichernErfolgreich then
    begin
      DataModule2.tblVorfahren.Close;
      DataModule2.tblAusgabeZeilen.Close;
      DataModule2.tblAlphabetListe.Close;
      StelleListenArbeitsfamilienWiederHer(TempDatenPfad, backupPfad,
        arbeitsnamen);
      if zustandGesichert then
      begin
        DataModule2.tblVorfahren.IndexName := vorfIndex;
        DataModule2.tblAusgabeZeilen.IndexName := ausgabeIndex;
        DataModule2.tblAlphabetListe.IndexName := alphabetIndex;
        DataModule2.tblPersonen7.IndexName := personenIndex;
        DataModule2.tblEhen4.IndexName := ehenIndex;
        DataModule2.tblGedcomQuellenTitel.IndexName := quellenIndex;
        Form15.qrpWert1.Page.Columns := alteListenSpalten;
        gModus := alterModus;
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
    automation.Free;
    for i := 0 to arbeitsnamen.Count - 1 do
      DeleteFile(PChar(IncludeTrailingPathDelimiter(backupPfad) +
        arbeitsnamen[i]));
    if DirectoryExists(backupPfad) then
      RemoveDir(backupPfad);
    arbeitsnamen.Free;
  end;
end;

procedure TGoldenTests.TestNamensUndOrtslistenOeffnenVorschau;
begin
  Check(SetupFehler = '', 'Setup-Fehler: ' + SetupFehler);
  Form1.allePersonen1Click(nil);
  try
    Check(Form16.Visible, 'Namensliste muss die Vorschau oeffnen');
    Check(Form16.FamilienblattVorschauAktiv);
    Check(Form16.FamilienblattSeitenzahl > 0);
  finally
    Form16.Close;
  end;
  Form1.allePersonen2Click(nil);
  try
    Check(Form16.Visible, 'Ortsliste muss die Vorschau oeffnen');
    Check(Form16.FamilienblattVorschauAktiv);
    Check(Form16.FamilienblattSeitenzahl > 0);
  finally
    Form16.Close;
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

initialization
  RegisterTest(TGoldenTests.Suite);
end.
