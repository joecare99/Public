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
  SysUtils, Classes, Windows, Forms, Controls, Dialogs, DBTables, IniFiles,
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
  AHNStart in '..\Units\AHNStart.pas',
  AHNGlobals in '..\Units\AHNGlobals.pas',
  AHNDialogDienst in '..\Units\AHNDialogDienst.pas',
  AHNSicherung in '..\Units\AHNSicherung.pas',
  AHNDatenmodul in '..\Units\AHNDatenmodul.pas',
  AHNHauptfenster in '..\Units\AHNHauptfenster.pas',
  AHNBearbeiten in '..\Units\AHNBearbeiten.pas',
  AHNDetails in '..\Units\AHNDetails.pas',
  AHNPersonenEntwurfVM in '..\ViewModels\AHNPersonenEntwurfVM.pas',
  AHNBilderGalerie in '..\Units\AHNBilderGalerie.pas',
  AHNGeschwister in '..\Units\AHNGeschwister.pas',
  AHNText in '..\Units\AHNText.pas',
  AHNSuche in '..\Units\AHNSuche.pas',
  AHNAuswahl in '..\Units\AHNAuswahl.pas',
  AHNEreignisListe in '..\Units\AHNEreignisListe.pas',
  AHNAuswahlAktionen in '..\Units\AHNAuswahlAktionen.pas',
  AHNAuswahlVM in '..\ViewModels\AHNAuswahlVM.pas',
  AHNSucheAktionen in '..\Units\AHNSucheAktionen.pas',
  AHNEhe in '..\Units\AHNEhe.pas',
  AHNEheVM in '..\Units\AHNEheVM.pas',
  AHNEheSignale in '..\Units\AHNEheSignale.pas',
  AHNEheVerdrahtung in '..\Units\AHNEheVerdrahtung.pas',
  AHNAdresse in '..\Units\AHNAdresse.pas',
  AHNImportExport in '..\Units\AHNImportExport.pas',
  AHNKindEinfuegen in '..\Units\AHNKindEinfuegen.pas',
  AHNGregorianischerKalender in '..\Units\AHNGregorianischerKalender.pas',
  AHNRevolutionskalender in '..\Units\AHNRevolutionskalender.pas',
  AHNSplash in '..\Units\AHNSplash.pas',
  AHNUeber in '..\Units\AHNUeber.pas',
  AHNBrowserOstern in '..\Units\AHNBrowserOstern.pas',
  AHNFamiliengrafik in '..\Units\AHNFamiliengrafik.pas',
  AHNGrafikoptionen in '..\Units\AHNGrafikoptionen.pas',
  AHNVerwandtschaftsgrafik in '..\Units\AHNVerwandtschaftsgrafik.pas',
  AHNOrtsliste in '..\Units\AHNOrtsliste.pas',
  AHNDruckvorschau in '..\Units\AHNDruckvorschau.pas',
  AHNFamilienblattParameter in '..\Units\AHNFamilienblattParameter.pas',
  AHNGlobaleSuche in '..\Units\AHNGlobaleSuche.pas',
  AHNListenParameter in '..\Units\AHNListenParameter.pas',
  AHNFokoErstellen in '..\Units\AHNFokoErstellen.pas',
  AHNFokoBearbeiten in '..\Units\AHNFokoBearbeiten.pas',
  AHNTinyTafelParameter in '..\Units\AHNTinyTafelParameter.pas',
  AHNOFBParameter in '..\Units\AHNOFBParameter.pas',
  AHNGedcomSchreiben in '..\Units\AHNGedcomSchreiben.pas',
  AHNGedcomParameter in '..\Units\AHNGedcomParameter.pas',
  AHNNamensliste in '..\Units\AHNNamensliste.pas',
  AHNQuellenliste in '..\Units\AHNQuellenliste.pas',
  AHNQuelleBearbeiten in '..\Units\AHNQuelleBearbeiten.pas',
  AHNFokoFeldauswahl in '..\Units\AHNFokoFeldauswahl.pas',
  AHNFamilienblattBilder in '..\Units\AHNFamilienblattBilder.pas',
  AHNOrtBearbeiten in '..\Units\AHNOrtBearbeiten.pas',
  AHNNamenUmbenennen in '..\Units\AHNNamenUmbenennen.pas',
  AHNFokoVergleichParameter in '..\Units\AHNFokoVergleichParameter.pas',
  AHNBerufsliste in '..\Units\AHNBerufsliste.pas',
  AHNBerufUmbenennen in '..\Units\AHNBerufUmbenennen.pas',
  AHNFokoAbkuerzungen in '..\Units\AHNFokoAbkuerzungen.pas',
  AHNHofnamenliste in '..\Units\AHNHofnamenliste.pas',
  AHNHofnamenUmbenennen in '..\Units\AHNHofnamenUmbenennen.pas';

type
  TGoldenFailureProbe = class(TTestCase)
  published
    procedure KontrollierterFehler;
  end;

procedure TGoldenFailureProbe.KontrollierterFehler;
begin
  Fail('Kontrollierter Fehler zum Testen des Runner-Fehlerpfads.');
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
