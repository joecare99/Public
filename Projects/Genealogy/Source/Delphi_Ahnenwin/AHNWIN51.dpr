program AHNWIN51;

{-------------------------------------------------------------------------------
  AHNWIN51 - AHNENWIN 5.1, reconstructed from the IDR disassembly.

  This project is a from-scratch Delphi reconstruction of the original
  AHNENWIN 5.1 genealogy program, based exclusively on the IDR
  (Interactive Delphi Reconstructor) disassembly in
  Source\Projects_AhnenWin\.

  Structure:
    Units\                the application units (Unit1 .. Unit40)
    Forms\                the original DFM resources, unchanged
    Compat\QuickReport\   QuickReport compatibility stubs
    Compat\WPPDF\         WPPDFDelphi compatibility stubs
    tools\                StreamCheck (resource verification) and gen-unit
    docs\                 cross reference and reconstruction evidence

  The order in which the forms are created is the order of the original
  program (Source\Projects_AhnenWin\AHNWIN51.dpr).

  Build with build.cmd (Delphi 9 / RAD Studio 3.0 + BDE 5.2).
-------------------------------------------------------------------------------}

uses
  SysUtils, Classes, Forms, DBTables,
  AHNStart,
  { The JPEG unit registers the JPEG graphic format at run time. A graphic
    that is stored in a DFM as "Picture.Data" is loaded through
    TBitmap.LoadFromStream, which dispatches over the registered graphic
    formats - without this unit every JPEG picture of the program would be
    silently dropped. The original binary links the unit as well (it is
    present in the decompilation as jpeg.pas). }
  JPEG,
  AHNHauptfenster  in 'Units\AHNHauptfenster.pas',
  AHNBearbeiten in 'Units\AHNBearbeiten.pas',
  AHNDetails in 'Units\AHNDetails.pas',
  AHNBilderGalerie in 'Units\AHNBilderGalerie.pas',
  AHNDatenmodul  in 'Units\AHNDatenmodul.pas',
  AHNImportExport  in 'Units\AHNImportExport.pas',
  AHNKindEinfuegen in 'Units\AHNKindEinfuegen.pas',
  AHNBericht5  in 'Units\AHNBericht5.pas',
  AHNGregorianischerKalender  in 'Units\AHNGregorianischerKalender.pas',
  AHNRevolutionskalender  in 'Units\AHNRevolutionskalender.pas',
  AHNSplash  in 'Units\AHNSplash.pas',
  AHNUeber  in 'Units\AHNUeber.pas',
  AHNBrowserOstern in 'Units\AHNBrowserOstern.pas',
  AHNFamiliengrafik in 'Units\AHNFamiliengrafik.pas',
  AHNGrafikoptionen in 'Units\AHNGrafikoptionen.pas',
  AHNVerwandtschaftsgrafik in 'Units\AHNVerwandtschaftsgrafik.pas',
  AHNOrtsliste in 'Units\AHNOrtsliste.pas',
  AHNZentralerBericht in 'Units\AHNZentralerBericht.pas',
  AHNDruckvorschau in 'Units\AHNDruckvorschau.pas',
  AHNFamilienblattParameter in 'Units\AHNFamilienblattParameter.pas',
  AHNGlobaleSuche in 'Units\AHNGlobaleSuche.pas',
  AHNListenParameter in 'Units\AHNListenParameter.pas',
  AHNFokoErstellen in 'Units\AHNFokoErstellen.pas',
  AHNFokoBearbeiten in 'Units\AHNFokoBearbeiten.pas',
  AHNTinyTafelParameter in 'Units\AHNTinyTafelParameter.pas',
  AHNFokoBericht in 'Units\AHNFokoBericht.pas',
  AHNOFBParameter in 'Units\AHNOFBParameter.pas',
  AHNBericht25 in 'Units\AHNBericht25.pas',
  AHNGedcomSchreiben in 'Units\AHNGedcomSchreiben.pas',
  AHNGedcomParameter in 'Units\AHNGedcomParameter.pas',
  AHNNamensliste in 'Units\AHNNamensliste.pas',
  AHNQuellenliste in 'Units\AHNQuellenliste.pas',
  AHNQuelleBearbeiten in 'Units\AHNQuelleBearbeiten.pas',
  AHNFokoFeldauswahl in 'Units\AHNFokoFeldauswahl.pas',
  AHNFamilienblattBilder in 'Units\AHNFamilienblattBilder.pas',
  AHNOrtBearbeiten in 'Units\AHNOrtBearbeiten.pas',
  AHNNamenUmbenennen in 'Units\AHNNamenUmbenennen.pas',
  AHNFokoVergleichParameter in 'Units\AHNFokoVergleichParameter.pas',
  AHNBerufsliste in 'Units\AHNBerufsliste.pas',
  AHNBerufUmbenennen in 'Units\AHNBerufUmbenennen.pas',
  AHNFokoAbkuerzungen in 'Units\AHNFokoAbkuerzungen.pas',
  AHNHofnamenliste in 'Units\AHNHofnamenliste.pas',
  AHNHofnamenUmbenennen in 'Units\AHNHofnamenUmbenennen.pas';

{$R *.res}

begin
  { B3.2/B3.4: resolve the data directory exactly once, before the BDE and
    any form is initialized. AHNStart keeps the original order of
    preference (parameter, AHNWIN51.ini, data next to the EXE, data in the
    inherited working directory, EXE directory as last resort), freezes
    relative values against the working directory inherited at start and
    reports a missing AWD.DB with the directory actually used. Since B3.4
    the process working directory is no longer switched here; all file and
    BDE accesses use the explicit path gDatenPfad. The only remaining CWD
    coupling is the documented BDE alias fallback for paths > 120 chars. }
  DatenpfadVorbereiten;

  Application.Initialize;
  Application.Title := 'AHNENWIN 5.1';

  { The splash screen is created and shown before the main form; the main
    form closes it again in its OnCreate.

    The original calls a *virtual* method of the splash form here (the
    listing shows "call dword ptr [edx+88]"). The method cannot be
    identified from the disassembly, because the VMT layout of the VCL
    version the original was built with is not preserved in the IDR output.
    The purpose is to let the splash screen paint before the main form
    appears, and Update has exactly that effect. }
  SplashZeigen;

  { Create the data module before any form DFM that references it. This
    avoids stream-reader failures on DataSource links to DataModule2. }
  Application.CreateForm(TDataModule2, DataModule2);

  Application.CreateForm(TForm1, Form1);
  Application.CreateForm(TForm3, Form3);
  Application.CreateForm(TForm4, Form4);
  Application.CreateForm(TForm5, Form5);
  Application.CreateForm(TForm9, Form9);
  Application.CreateForm(TForm10, Form10);
  Application.CreateForm(TForm11, Form11);
  Application.CreateForm(TForm12, Form12);
  Application.CreateForm(TForm13, Form13);
  Application.CreateForm(TForm15, Form15);
  Application.CreateForm(TForm16, Form16);
  Application.CreateForm(TForm17, Form17);
  Application.CreateForm(TForm20, Form20);
  Application.CreateForm(TForm21, Form21);
  Application.CreateForm(TOKBottomDlg, Form22);
  Application.CreateForm(TForm23, Form23);
  Application.CreateForm(TForm24, Form24);
  Application.CreateForm(TForm25, Form25);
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

  Application.Run;
end.
