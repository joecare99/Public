program AHNGoldenTests;

{-------------------------------------------------------------------------------
  W2 Golden-Integrationstest (DUnit-Konsolenprogramm, aufgerufen von tests.cmd).

  Der Aufbau l?uft auf einer frischen Temp-Kopie der lokalen Fixture
  Tests\Fixtures\M12: echte Startsequenz, echter BDE-Leser, echter
  .hej-Schreiber in TForm1.datsich. Der Dialog wird ?ber die W1-Grenze durch
  "Ja" und ein Ziel au?erhalb des Datenordners ersetzt. Danach werden die
  erzeugten Bytes gegen Test.hej und das Datenmanifest gegen den
  Start-/Anzeige-Kontrollzustand gepr?ft.

  Keine Produktivdaten, keine Original-EXE, kein Schreiben in die Fixture.
-------------------------------------------------------------------------------}

{$APPTYPE CONSOLE}

uses
  SysUtils, Classes, Windows, Forms, Controls, Dialogs, DB, DBTables, IniFiles,
  TestFramework, TextTestRunner,
  GoldenKontext in 'GoldenKontext.pas',
  TestGolden in 'TestGolden.pas',
  TestGalerieHost in 'TestGalerieHost.pas',
  TestGeschwisterHost in 'TestGeschwisterHost.pas',
  TestTextHost in 'TestTextHost.pas',
  TestSucheHost in 'TestSucheHost.pas',
  TestAdresseHost in 'TestAdresseHost.pas',
  TestAuswahlHost in 'TestAuswahlHost.pas',
  TestEheHost in 'TestEheHost.pas',
  TestPersonenTabsHost in 'TestPersonenTabsHost.pas',
  TestGrafikHost in 'TestGrafikHost.pas',
  TestGedcomImport in 'TestGedcomImport.pas',
  AHNStart in '..\Infrastruktur\AHNStart.pas',
  AHNGlobals in '..\Infrastruktur\AHNGlobals.pas',
  AHNDialogDienst in '..\Infrastruktur\AHNDialogDienst.pas',
  AHNSicherung in '..\Dienste\AHNSicherung.pas',
  AHNSicherungStream in '..\Formatierung\AHNSicherungStream.pas',
  AHNSicherungVertrag in '..\Vertraege\AHNSicherungVertrag.pas',
  AHNListenFortschrittVertrag in '..\Vertraege\AHNListenFortschrittVertrag.pas',
  AHNDatenmodul in '..\Daten\AHNDatenmodul.pas',
  AHNHauptfenster in '..\Views\AHNHauptfenster.pas',
  AHNBearbeiten in '..\Views\AHNBearbeiten.pas',
  AHNDetails in '..\Views\AHNDetails.pas',
  AHNPersonenEntwurfVM in '..\ViewModels\AHNPersonenEntwurfVM.pas',
  AHNBilderGalerie in '..\Views\AHNBilderGalerie.pas',
  AHNGeschwister in '..\Views\AHNGeschwister.pas',
  AHNText in '..\Views\AHNText.pas',
  AHNSuche in '..\Views\AHNSuche.pas',
  AHNAuswahl in '..\Views\AHNAuswahl.pas',
  AHNEreignisListe in '..\Views\AHNEreignisListe.pas',
  AHNAuswahlAktionen in '..\Views\AHNAuswahlAktionen.pas',
  AHNAuswahlVM in '..\ViewModels\AHNAuswahlVM.pas',
  AHNSucheAktionen in '..\Views\AHNSucheAktionen.pas',
  AHNEhe in '..\Views\AHNEhe.pas',
  AHNEheVM in '..\ViewModels\AHNEheVM.pas',
  AHNEheSignale in '..\Views\AHNEheSignale.pas',
  AHNEheVerdrahtung in '..\Dienste\AHNEheVerdrahtung.pas',
  AHNAdresse in '..\Views\AHNAdresse.pas',
  AHNImportExport in '..\Views\AHNImportExport.pas',
  AHNKindEinfuegen in '..\Views\AHNKindEinfuegen.pas',
  AHNGregorianischerKalender in '..\Views\AHNGregorianischerKalender.pas',
  AHNRevolutionskalender in '..\Views\AHNRevolutionskalender.pas',
  AHNSplash in '..\Views\AHNSplash.pas',
  AHNUeber in '..\Views\AHNUeber.pas',
  AHNBrowserOstern in '..\Views\AHNBrowserOstern.pas',
  AHNFamiliengrafik in '..\Views\AHNFamiliengrafik.pas',
  AHNGrafikoptionen in '..\Views\AHNGrafikoptionen.pas',
  AHNVerwandtschaftsgrafik in '..\Views\AHNVerwandtschaftsgrafik.pas',
  AHNOrtsliste in '..\Views\AHNOrtsliste.pas',
  AHNDruckvorschau in '..\Views\AHNDruckvorschau.pas',
  AHNFamilienblattParameter in '..\Views\AHNFamilienblattParameter.pas',
  AHNGlobaleSuche in '..\Views\AHNGlobaleSuche.pas',
  AHNListenParameter in '..\Views\AHNListenParameter.pas',
  AHNFokoErstellen in '..\Views\AHNFokoErstellen.pas',
  AHNFokoBearbeiten in '..\Views\AHNFokoBearbeiten.pas',
  AHNTinyTafelParameter in '..\Views\AHNTinyTafelParameter.pas',
  AHNOFBParameter in '..\Views\AHNOFBParameter.pas',
  AHNGedcomSchreiben in '..\Views\AHNGedcomSchreiben.pas',
  AHNGedcomParameter in '..\Views\AHNGedcomParameter.pas',
  AHNNamensliste in '..\Views\AHNNamensliste.pas',
  AHNQuellenliste in '..\Views\AHNQuellenliste.pas',
  AHNQuelleBearbeiten in '..\Views\AHNQuelleBearbeiten.pas',
  AHNFokoFeldauswahl in '..\Views\AHNFokoFeldauswahl.pas',
  AHNFamilienblattBilder in '..\Views\AHNFamilienblattBilder.pas',
  AHNOrtBearbeiten in '..\Views\AHNOrtBearbeiten.pas',
  AHNNamenUmbenennen in '..\Views\AHNNamenUmbenennen.pas',
  AHNFokoVergleichParameter in '..\Views\AHNFokoVergleichParameter.pas',
  AHNBerufsliste in '..\Views\AHNBerufsliste.pas',
  AHNBerufUmbenennen in '..\Views\AHNBerufUmbenennen.pas',
  AHNFokoAbkuerzungen in '..\Views\AHNFokoAbkuerzungen.pas',
  AHNHofnamenliste in '..\Views\AHNHofnamenliste.pas',
  AHNHofnamenUmbenennen in '..\Views\AHNHofnamenUmbenennen.pas';

type
  TGoldenFailureProbe = class(TTestCase)
  published
    procedure KontrollierterFehler;
  end;

  { Rueckgabekontext fuer den Wiederherstellungs-Roundtrip: Fortschritt
    und Kommentarzeilen mit derselben Semantik wie das Hauptfenster. }
  TRestoreKontext = class
  public
    Zeilen: TStringList;
    Fortschritte: Integer;
    constructor Create;
    destructor Destroy; override;
    procedure Fortschritt(AWert: Integer);
    procedure Vorbereiten;
    function Kommentar: TStrings;
  end;

procedure TGoldenFailureProbe.KontrollierterFehler;
begin
  Fail('Kontrollierter Fehler zum Testen des Runner-Fehlerpfads.');
end;

constructor TRestoreKontext.Create;
begin
  inherited Create;
  Zeilen := TStringList.Create;
  Fortschritte := 0;
end;

destructor TRestoreKontext.Destroy;
begin
  Zeilen.Free;
  inherited Destroy;
end;

procedure TRestoreKontext.Fortschritt(AWert: Integer);
begin
  Inc(Fortschritte);
end;

procedure TRestoreKontext.Vorbereiten;
begin
  { Das Original (TForm1.BereiteSicherungsKommentarVor) setzt nur die
    Breite des Kommentar-Memos; auf die geschriebenen Bytes hat das
    keinen Einfluss. }
end;

function TRestoreKontext.Kommentar: TStrings;
begin
  { Gleiche Semantik wie TForm1.SicherungsKommentarZeilen: die Zeilen
    des Kommentarfelds des jeweils aktuellen Personensatzes. }
  Zeilen.Assign(DataModule2.tblPersonenKommentar);
  Result := Zeilen;
end;

procedure WischeWiederherstellungstabelle(ATabelle: TTable);
begin
  if not ATabelle.Active then
    ATabelle.Open;
  if ATabelle.State in [dsEdit, dsInsert] then
    ATabelle.Cancel;
  ATabelle.Filtered := False;
  ATabelle.First;
  while not ATabelle.Eof do
    ATabelle.Delete;
end;

procedure WischeWiederherstellungstabellen;
begin
  { Nur die Tabellen, die eine .hej wieder aufbaut; alle anderen
    Tabellen der Wegwerfkopie bleiben unberuehrt. }
  WischeWiederherstellungstabelle(DataModule2.tblPersonen);
  WischeWiederherstellungstabelle(DataModule2.tblEhen);
  WischeWiederherstellungstabelle(DataModule2.tblAdoptionen);
  WischeWiederherstellungstabelle(DataModule2.tblOrte);
  WischeWiederherstellungstabelle(DataModule2.tblGedcomQuellenTitel);
  WischeWiederherstellungstabelle(DataModule2.tblNummernReserve);
end;

function StelleWiederHer(const ADatei: string; AKontext: TRestoreKontext;
  out AMeldung: string): Boolean;
var
  f: TextFile;
begin
  Result := False;
  DataModule2.BeginneSicherungsWiederherstellung;
  try
    AssignFile(f, ADatei);
    {$I-}
    Reset(f);
    {$I+}
    if IOResult <> 0 then
    begin
      AMeldung := 'Wiederherstellung: Oeffnen fehlgeschlagen: ' + ADatei;
      Exit;
    end;
    try
      DataModule2.LeseSicherungsDatei(f, AKontext.Fortschritt);
    finally
      CloseFile(f);
    end;
  finally
    DataModule2.BeendeSicherungsWiederherstellung;
  end;
  Result := True;
end;

function SchreibeSicherungStream(const AZiel: string;
  AKontext: TRestoreKontext): Boolean;
var
  Schreiber: TSicherungsSchreiber;
  Laufnummer: Integer;
begin
  Result := False;
  DataModule2.tblPersonen.Filtered := False;
  DataModule2.tblPersonen.IndexName := '';
  DataModule2.tblPersonen.First;
  Laufnummer := 0;
  Schreiber := TSicherungsSchreiber.CreateDatei(AZiel);
  try
    DataModule2.SchreibeSicherungsPersonen(Schreiber, Laufnummer,
      AKontext.Fortschritt, AKontext.Vorbereiten, AKontext.Kommentar);
    DataModule2.SchreibeSicherungsNachtabellen(Schreiber, Laufnummer,
      AKontext.Fortschritt);
    Schreiber.Schliesse;
  finally
    Schreiber.Free;
  end;
  Result := True;
end;

function SchreibeSicherungText(const AZiel: string;
  AKontext: TRestoreKontext): Boolean;
var
  f: TextFile;
  Laufnummer: Integer;
begin
  Result := False;
  DataModule2.tblPersonen.Filtered := False;
  DataModule2.tblPersonen.IndexName := '';
  DataModule2.tblPersonen.First;
  Laufnummer := 0;
  AssignFile(f, AZiel);
  {$I-}
  Rewrite(f);
  {$I+}
  if IOResult <> 0 then
    Exit;
  try
    DataModule2.SchreibeSicherungsPersonen(f, Laufnummer,
      AKontext.Fortschritt, AKontext.Vorbereiten, AKontext.Kommentar);
    DataModule2.SchreibeSicherungsNachtabellen(f, Laufnummer,
      AKontext.Fortschritt);
  finally
    CloseFile(f);
  end;
  Result := True;
end;

function WiederherstellungsProbe(var AMeldung: string): Boolean;
var
  Kontext: TRestoreKontext;
  ZielStream, ZielText, ZielKommentar, ZielKommentarZwei: string;
  ProbeNummer, Erste: Integer;
begin
  Result := False;
  if not GoldenVergleichErgebnis then
  begin
    { Ohne bytegleiches golden.hej prueft TestGoldenByteGleich den
      Schreiblauf bereits als Fehler; ein Roundtrip haette dann keine
      gueltige Referenz. }
    WriteLn('RESTORE UEBERSPRUNGEN: golden.hej war nicht bytegleich');
    Result := True;
    Exit;
  end;
  ZielStream := ZielDatei + '.r1';
  ZielText := ZielDatei + '.r2';
  ZielKommentar := ZielDatei + '.r3';
  ZielKommentarZwei := ZielDatei + '.r4';
  Kontext := TRestoreKontext.Create;
  try
    try
      { 1. Grund-Roundtrip: die wiederherstellbaren Tabellen leeren,
        golden.hej ueber den Produktionsleser neu aufbauen und beide
        Schreibwege gegen die unveraenderliche Test.hej vergleichen. }
      WischeWiederherstellungstabellen;
      if not StelleWiederHer(ZielDatei, Kontext, AMeldung) then
        Exit;
      if not SchreibeSicherungStream(ZielStream, Kontext) then
      begin
        AMeldung := 'Stream-Schreiblauf nach Wiederherstellung fehlgeschlagen';
        Exit;
      end;
      if not DateienGleich(ZielStream, FixturePfad + 'Test.hej', Erste) then
      begin
        AMeldung := 'Stream-Roundtrip weicht von Test.hej ab bei Position ' +
          IntToStr(Erste);
        Exit;
      end;
      if not SchreibeSicherungText(ZielText, Kontext) then
      begin
        AMeldung := 'TextFile-Schreiblauf nach Wiederherstellung fehlgeschlagen';
        Exit;
      end;
      if not DateienGleich(ZielText, FixturePfad + 'Test.hej', Erste) then
      begin
        AMeldung := 'TextFile-Paritaet weicht von Test.hej ab bei Position ' +
          IntToStr(Erste);
        Exit;
      end;

      { 2. Kommentar-Roundtrip: eine fortlaufende ProbePerson mit
        zweizeiligem Kommentar sichern, wiederherstellen und erneut
        sichern; beide Dateien muessen bytegleich sein. }
      DataModule2.tblPersonen.Last;
      ProbeNummer := DataModule2.tblPersonenNummer.AsInteger + 1;
      DataModule2.tblPersonen.Append;
      DataModule2.tblPersonenNummer.AsInteger := ProbeNummer;
      DataModule2.tblPersonenName.AsString := 'Sonderrunde';
      DataModule2.tblPersonenKommentar.AsString :=
        'Zeile eins' + #13#10 + 'Zeile zwei';
      DataModule2.tblPersonen.Post;
      if not SchreibeSicherungStream(ZielKommentar, Kontext) then
      begin
        AMeldung := 'Stream-Schreiblauf der ProbePerson fehlgeschlagen';
        Exit;
      end;
      WischeWiederherstellungstabellen;
      if not StelleWiederHer(ZielKommentar, Kontext, AMeldung) then
        Exit;
      if not SchreibeSicherungStream(ZielKommentarZwei, Kontext) then
      begin
        AMeldung :=
          'Stream-Schreiblauf nach Kommentar-Wiederherstellung fehlgeschlagen';
        Exit;
      end;
      if not DateienGleich(ZielKommentarZwei, ZielKommentar, Erste) then
      begin
        AMeldung := 'Kommentar-Roundtrip weicht ab bei Position ' +
          IntToStr(Erste);
        Exit;
      end;
      WriteLn('RESTORE ZEILEN=' + IntToStr(Kontext.Fortschritte));
      Result := True;
    except
      on E: Exception do
      begin
        AMeldung := E.ClassName + ': ' + E.Message;
        Result := False;
      end;
    end;
  finally
    Kontext.Free;
  end;
end;

function FindeFixture: string;
var
  pfad, exeDir: string;
begin
  Result := GetEnvironmentVariable('AHN_GOLDEN_DIR');
  if Result <> '' then
    Result := IncludeTrailingPathDelimiter(ExpandFileName(Result));
  if (Result <> '') and FileExists(Result + 'AWD.DB') then
    Exit;

  exeDir := ExtractFilePath(ParamStr(0));
  pfad := IncludeTrailingPathDelimiter(
    ExpandFileName(exeDir + '..\..\Tests\Fixtures\M12'));
  if FileExists(pfad + 'AWD.DB') then
  begin
    Result := pfad;
    Exit;
  end;
  pfad := IncludeTrailingPathDelimiter(
    ExpandFileName(exeDir + '..\Tests\Fixtures\M12'));
  if FileExists(pfad + 'AWD.DB') then
    Result := pfad;
end;

procedure IniSichern(const ADatei: string; AStream: TMemoryStream;
  out AVorhanden: Boolean);
begin
  AVorhanden := FileExists(ADatei);
  AStream.Clear;
  if AVorhanden then
    AStream.LoadFromFile(ADatei);
end;

procedure IniZurueck(const ADatei: string; AStream: TMemoryStream;
  AVorhanden: Boolean);
begin
  if AVorhanden then
  begin
    AStream.SaveToFile(ADatei);
  end
  else if FileExists(ADatei) then
    DeleteFile(PChar(ADatei));
end;

procedure Startsequenz;
begin
  DatenpfadVorbereiten;
  Application.Initialize;
  Application.Title := 'AHNENWIN 5.1';
  SplashZeigen;
  Application.CreateForm(TDataModule2, DataModule2);
  Application.CreateForm(TForm1, Form1);
  Application.CreateForm(TForm3, Form3);
  Application.CreateForm(TForm4, Form4);
  Application.CreateForm(TForm9, Form9);
  Application.CreateForm(TForm10, Form10);
  Application.CreateForm(TForm11, Form11);
  Application.CreateForm(TForm12, Form12);
  Application.CreateForm(TForm13, Form13);
  Application.CreateForm(TDruckvorschauForm, DruckvorschauForm);
  Application.CreateForm(TForm17, Form17);
  Application.CreateForm(TForm20, Form20);
  Application.CreateForm(TForm21, Form21);
  Application.CreateForm(TOKBottomDlg, Form22);
  Application.CreateForm(TForm24, Form24);
  Application.CreateForm(TForm26, Form26);
  Application.CreateForm(TOKBottomDlg1, Form27);
  Application.CreateForm(TForm31, Form31);
  Application.CreateForm(TForm32, Form32);
  Application.CreateForm(TForm14, Form14);
  Application.CreateForm(TForm28, Form28);
  Application.CreateForm(TForm29, Form29);
  Application.CreateForm(TForm33, Form33);
  Application.CreateForm(TForm34, Form34);
  Application.CreateForm(TForm35, Form35);
  Application.CreateForm(TForm36, Form36);
  Application.CreateForm(TForm37, Form37);
  Application.CreateForm(TForm30, Form30);
  Application.CreateForm(TForm38, Form38);
  Application.CreateForm(TForm39, Form39);
  Application.CreateForm(TForm40, Form40);
end;

var
  iniPfad, tempBasis, cwdPfad: string;
  iniOriginal: TMemoryStream;
  iniVorhanden: Boolean;
  iniDatei: TIniFile;
  groessenStream: TFileStream;
  erste, fehlerAnzahl: Integer;
  testergebnis: TTestResult;
  wiederherstellungsMeldung: string;

begin
  iniOriginal := TMemoryStream.Create;
  iniPfad := ExtractFilePath(ParamStr(0)) + 'AHNWIN51.ini';
  IniSichern(iniPfad, iniOriginal, iniVorhanden);
  try
    FixturePfad := FindeFixture;
    if (FixturePfad = '') or (not FileExists(FixturePfad + 'AWD.DB')) then
      SetupFehler := 'Golden-Fixture fehlt (AHN_GOLDEN_DIR oder Tests\Fixtures\M12)'
    else if not FileExists(FixturePfad + 'Test.hej') then
      SetupFehler := 'Golden-Datei Test.hej fehlt'
    else
    try
      tempBasis := NeuerGoldenOrdner(IncludeTrailingPathDelimiter(
        GetEnvironmentVariable('TEMP')) + 'AHNGolden_' +
        IntToStr(GetCurrentProcessId) + '_');
      TempDatenPfad := tempBasis + 'daten\';
      cwdPfad := tempBasis + 'cwd\';
      ZielDatei := tempBasis + 'golden.hej';
      ForceDirectories(TempDatenPfad);
      ForceDirectories(cwdPfad);

      if not FixtureKopieren(FixturePfad, TempDatenPfad) then
        raise Exception.Create('Fixture-Kopie fehlgeschlagen');

      iniDatei := TIniFile.Create(iniPfad);
      try
        iniDatei.WriteString('Daten', 'Verzeichnis', TempDatenPfad);
      finally
        iniDatei.Free;
      end;

      SetCurrentDir(cwdPfad);
      Startsequenz;

      { Kontrollzustand: nach der Startsequenz mit anzeigen, vor der Sicherung. }
      ManifestVorher := OrdnerManifest(TempDatenPfad);

      { Echter BDE-Leser und echter Schreiber ?ber die schmale Grenze. }
      Sicherung.Datensichern(ZielDatei);

      ManifestNachher := OrdnerManifest(TempDatenPfad);
      GoldenVergleichErgebnis := DateienGleich(ZielDatei,
        FixturePfad + 'Test.hej', erste);
      ErsteAbweichungGolden := erste;

      WriteLn('GOLDEN PFAD=' + TempDatenPfad);
      WriteLn('GOLDEN ZIEL=' + ZielDatei);
      if FileExists(ZielDatei) then
      begin
        groessenStream := TFileStream.Create(ZielDatei,
          fmOpenRead or fmShareDenyNone);
        try
          WriteLn('GOLDEN BYTES=' + IntToStr(groessenStream.Size));
        finally
          groessenStream.Free;
        end;
      end;
    except
      on E: Exception do
        SetupFehler := E.ClassName + ': ' + E.Message;
    end;
  finally
    IniZurueck(iniPfad, iniOriginal, iniVorhanden);
    iniOriginal.Free;
  end;

  WriteLn('AHNENWIN 5.1 - W2 Golden-Integrationstest');
  if GetEnvironmentVariable('AHN_GOLDEN_FAILURE_PROBE') = '1' then
    RegisterTest(TGoldenFailureProbe.Suite);
  testergebnis := nil;
  try
    if GetEnvironmentVariable('AHN_QUELLEN_NUR_TEST') = '1' then
    begin
      testergebnis := RunTest(TQuellenverwaltungTests.Suite, rxbContinue);
      fehlerAnzahl := testergebnis.ErrorCount + testergebnis.FailureCount;
    end
    else if GetEnvironmentVariable('AHN_GEDCOM_NUR_MUSTER') = '1' then
    begin
      testergebnis := RunTest(TGedcomMusterTests.Suite, rxbContinue);
      fehlerAnzahl := testergebnis.ErrorCount + testergebnis.FailureCount;
    end
    else if GetEnvironmentVariable('AHN_GEDCOM_NUR_KLEIN') = '1' then
    begin
      testergebnis := RunTest(TGedcomImportTests.Suite, rxbContinue);
      fehlerAnzahl := testergebnis.ErrorCount + testergebnis.FailureCount;
    end
    else
    begin
      testergebnis := RunRegisteredTests(rxbContinue);
      fehlerAnzahl := testergebnis.ErrorCount + testergebnis.FailureCount;
      FreeAndNil(testergebnis);
      { Der Import veraendert die Wegwerfkopie und laeuft deshalb zuletzt. }
      testergebnis := RunTest(TGedcomImportTests.Suite, rxbContinue);
      Inc(fehlerAnzahl, testergebnis.ErrorCount + testergebnis.FailureCount);
    end;

    { Wiederherstellungs-Roundtrip danach: die wiederherstellbaren
      Tabellen der Wegwerfkopie werden geleert, aus golden.hej ueber den
      Produktionsleser neu aufgebaut und mit beiden Schreibwegen
      bytegenau gegen Test.hej geprueft; zusaetzlich ein Kommentar-
      Roundtrip. Laeuft nach allen Suiten, weil es den Datenbestand
      neu aufbaut, und zaehlt direkt auf den Exitcode. }
    WriteLn('Wiederherstellungs-Roundtrip ...');
    wiederherstellungsMeldung := '';
    if not WiederherstellungsProbe(wiederherstellungsMeldung) then
    begin
      WriteLn('RESTORE FEHLER: ' + wiederherstellungsMeldung);
      Inc(fehlerAnzahl);
    end;
  finally
    testergebnis.Free;
    if Form1 <> nil then
    begin
      Form1.Free;
      Form1 := nil;
    end;
    if DataModule2 <> nil then
    begin
      DataModule2.Free;
      DataModule2 := nil;
    end;
  end;
  ExitCode := fehlerAnzahl;
end.
