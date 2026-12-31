program AHNTests;

{-------------------------------------------------------------------------------
  AHNTests - DUnit-Konsolentest fuer die Rekonstruktion.

  Testet die oeffentlichen Helper, die ViewModels und (headless) das
  Erzeugen von DataModule2 und TForm19. Der Aufruf erfolgt ueber
  ..\tests.cmd.
-------------------------------------------------------------------------------}

{$APPTYPE CONSOLE}

uses
  SysUtils, Forms, TestFramework,
  TestHelpers in 'TestHelpers.pas',
  TestDatum in 'TestDatum.pas',
  TestWochentag in 'TestWochentag.pas',
  TestZahl25 in 'TestZahl25.pas',
  TestEheVM in 'TestEheVM.pas',
  TestEheFrame in 'TestEheFrame.pas',
  TestFrameGrafik in 'TestFrameGrafik.pas',
  TestPersonenEntwurf in 'TestPersonenEntwurf.pas',
  TestOrtVorschlaege in 'TestOrtVorschlaege.pas',
  TestAuswahl in 'TestAuswahl.pas',
  TestAuswahlVM in 'TestAuswahlVM.pas',
  TestViewModel in 'TestViewModel.pas',
  TestAnzeige in 'TestAnzeige.pas',
  TestBild in 'TestBild.pas',
  TestStart in 'TestStart.pas',
  TestKonfiguration in 'TestKonfiguration.pas',
  TestArchitektur in 'TestArchitektur.pas',
  TestFilterDaten in 'TestFilterDaten.pas',
  TestTabellenLeerlauf in 'TestTabellenLeerlauf.pas',
  TestDialogDienst in 'TestDialogDienst.pas',
  TestSicherung in 'TestSicherung.pas',
  TestSicherungsSchreiber in 'TestSicherungsSchreiber.pas',
  TestBilderGalerie in 'TestBilderGalerie.pas',
  TestBilderGalerieVM in 'TestBilderGalerieVM.pas',
  TestGeschwister in 'TestGeschwister.pas',
  TestText in 'TestText.pas',
  TestVirtuelleFelder in 'TestVirtuelleFelder.pas',
  TestSuche in 'TestSuche.pas',
  TestAdresse in 'TestAdresse.pas',
  TestKomponentenNamen in 'TestKomponentenNamen.pas',
  TestKalender in 'TestKalender.pas',
  TestFamilienblatt in 'TestFamilienblatt.pas',
  TestAhnenDOSKopie in 'TestAhnenDOSKopie.pas',
  TestGedcomBaum in 'TestGedcomBaum.pas',
  TestGedcomModell in 'TestGedcomModell.pas',
  TestGedcomEheKopie in 'TestGedcomEheKopie.pas',
  TestGedcomPhase3EheKopie in 'TestGedcomPhase3EheKopie.pas',
  TestGedcomTextRecordKopie in 'TestGedcomTextRecordKopie.pas',
  TestGedcomPersonStartKopie in 'TestGedcomPersonStartKopie.pas',
  TestGedcomPersonContactKopie in 'TestGedcomPersonContactKopie.pas',
  TestGedcomPersonAddressKopie in 'TestGedcomPersonAddressKopie.pas',
  TestGedcomPersonSourceKopie in 'TestGedcomPersonSourceKopie.pas',
  TestGedcomPersonEreignisQuelleKopie in 'TestGedcomPersonEreignisQuelleKopie.pas',
  TestGedcomExtendedLocationKopie in 'TestGedcomExtendedLocationKopie.pas',
  TestGedcomSourceTitleRecordKopie in 'TestGedcomSourceTitleRecordKopie.pas',
  TestGedcomNoteRecordKopie in 'TestGedcomNoteRecordKopie.pas',
  TestGedcomPlaceRecordKopie in 'TestGedcomPlaceRecordKopie.pas',
  TestOSBPersonKopie in 'TestOSBPersonKopie.pas',
  TestOSBEhenKopie in 'TestOSBEhenKopie.pas',
  TestListenvorschau in 'TestListenvorschau.pas',
  TestGlobaleSucheDruck in 'TestGlobaleSucheDruck.pas',
  TestQuellenlisteDruck in 'TestQuellenlisteDruck.pas',
  TestOrtslisteDruck in 'TestOrtslisteDruck.pas',
  TestPersonenlisteDruck in 'TestPersonenlisteDruck.pas',
  TestFamilienblattDruck in 'TestFamilienblattDruck.pas',
  TestSpitzbasisDruck in 'TestSpitzbasisDruck.pas',
  TestGeschachtelteNachfahren in 'TestGeschachtelteNachfahren.pas',
  TestSmoke in 'TestSmoke.pas',
  TestFpPdf in 'TestFpPdf.pas',
  AHNPersonenEntwurfVM in '..\ViewModels\AHNPersonenEntwurfVM.pas',
  TextTestRunner;

begin
  WriteLn('AHNENWIN 5.1 - DUnit Testsuite');
  RunRegisteredTests(rxbHaltOnFailures);
end.
