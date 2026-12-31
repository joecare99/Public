program AHNWIN51;

{-------------------------------------------------------------------------------
  AHNWIN51 - AHNENWIN 5.1, reconstructed from the IDR disassembly.

  This project is a from-scratch Delphi reconstruction of the original
  AHNENWIN 5.1 genealogy program, based exclusively on the IDR
  (Interactive Delphi Reconstructor) disassembly in
  Source\Projects_AhnenWin\.

  Structure:
    Views\, ViewModels\   user interface and presentation
    Daten\, Models\       data access and domain models
    Vertraege\, Dienste\  contracts and orchestration
    Forms\                active application DFM resources
    old\Forms\            replaced QuickReport and legacy dialog resources
    Compat\WPPDF\         WPPDFDelphi compatibility stubs
    tools\                StreamCheck (resource verification) and gen-unit
    docs\                 cross reference and reconstruction evidence

  The order in which the forms are created is the order of the original
  program (Source\Projects_AhnenWin\AHNWIN51.dpr).

  Build with build.cmd (Delphi 9 / RAD Studio 3.0 + BDE 5.2).
-------------------------------------------------------------------------------}

uses
  SysUtils, Classes, Forms, DBTables,
  AHNStart, AHNKonfiguration, AHNProgrammUIStrings,
  { The JPEG unit registers the JPEG graphic format at run time. A graphic
    that is stored in a DFM as "Picture.Data" is loaded through
    TBitmap.LoadFromStream, which dispatches over the registered graphic
    formats - without this unit every JPEG picture of the program would be
    silently dropped. The original binary links the unit as well (it is
    present in the decompilation as jpeg.pas). }
  JPEG,
  AHNHauptfenster  in 'Views\AHNHauptfenster.pas',
  AHNBearbeiten in 'Views\AHNBearbeiten.pas',
  AHNDetails in 'Views\AHNDetails.pas',
  AHNBilderGalerie in 'Views\AHNBilderGalerie.pas',
  AHNDatenmodul  in 'Daten\AHNDatenmodul.pas',
  AHNImportExport  in 'Views\AHNImportExport.pas',
  AHNKindEinfuegen in 'Views\AHNKindEinfuegen.pas',
  AHNGregorianischerKalender  in 'Views\AHNGregorianischerKalender.pas',
  AHNRevolutionskalender  in 'Views\AHNRevolutionskalender.pas',
  AHNSplash  in 'Views\AHNSplash.pas',
  AHNUeber  in 'Views\AHNUeber.pas',
  AHNBrowserOstern in 'Views\AHNBrowserOstern.pas',
  AHNFamiliengrafik in 'Views\AHNFamiliengrafik.pas',
  AHNGrafikoptionen in 'Views\AHNGrafikoptionen.pas',
  AHNVerwandtschaftsgrafik in 'Views\AHNVerwandtschaftsgrafik.pas',
  AHNOrtsliste in 'Views\AHNOrtsliste.pas',
  AHNDruckvorschau in 'Views\AHNDruckvorschau.pas',
  AHNFamilienblattParameter in 'Views\AHNFamilienblattParameter.pas',
  AHNGlobaleSuche in 'Views\AHNGlobaleSuche.pas',
  AHNListenParameter in 'Views\AHNListenParameter.pas',
  AHNFokoErstellen in 'Views\AHNFokoErstellen.pas',
  AHNFokoBearbeiten in 'Views\AHNFokoBearbeiten.pas',
  AHNTinyTafelParameter in 'Views\AHNTinyTafelParameter.pas',
  AHNOFBParameter in 'Views\AHNOFBParameter.pas',
  AHNGedcomSchreiben in 'Views\AHNGedcomSchreiben.pas',
  AHNGedcomParameter in 'Views\AHNGedcomParameter.pas',
  AHNNamensliste in 'Views\AHNNamensliste.pas',
  AHNQuellenliste in 'Views\AHNQuellenliste.pas',
  AHNQuelleBearbeiten in 'Views\AHNQuelleBearbeiten.pas',
  AHNFokoFeldauswahl in 'Views\AHNFokoFeldauswahl.pas',
  AHNFamilienblattBilder in 'Views\AHNFamilienblattBilder.pas',
  AHNOrtBearbeiten in 'Views\AHNOrtBearbeiten.pas',
  AHNNamenUmbenennen in 'Views\AHNNamenUmbenennen.pas',
  AHNFokoVergleichParameter in 'Views\AHNFokoVergleichParameter.pas',
  AHNBerufsliste in 'Views\AHNBerufsliste.pas',
  AHNBerufUmbenennen in 'Views\AHNBerufUmbenennen.pas',
  AHNFokoAbkuerzungen in 'Views\AHNFokoAbkuerzungen.pas',
  AHNHofnamenliste in 'Views\AHNHofnamenliste.pas',
  AHNHofnamenUmbenennen in 'Views\AHNHofnamenUmbenennen.pas';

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
  LadeTextHintKonfiguration(ProgrammIniDatei);
  LadeTabellenLeerlaufKonfiguration(ProgrammIniDatei);

  Application.Initialize;
  Application.Title := ProgrammName;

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

  Application.Run;
end.
