program DlgTest;

{-------------------------------------------------------------------------------
  AHNWIN51 - AHNENWIN 5.1, reconstructed from the IDR disassembly.

  This project is a from-scratch Delphi reconstruction of the original
  AHNENWIN 5.1 genealogy program, based exclusively on the IDR
  (Interactive Delphi Reconstructor) disassembly in
  Source\Projects_AhnenWin\.

  Structure:
    Views\, Daten\        application forms and data module
    Forms\                the original DFM resources, unchanged
    Compat\WPPDF\         WPPDFDelphi compatibility stubs
    tools\                StreamCheck (resource verification) and gen-unit
    docs\                 cross reference and reconstruction evidence

  The order in which the forms are created is the order of the original
  program (Source\Projects_AhnenWin\AHNWIN51.dpr).

  Build with build.cmd (Delphi 9 / RAD Studio 3.0 + BDE 5.2).
-------------------------------------------------------------------------------}

uses
  SysUtils, Classes, Forms, DBTables, ExtCtrls,
  AHNStart, AHNProgrammUIStrings,
  { The JPEG unit registers the JPEG graphic format at run time. A graphic
    that is stored in a DFM as "Picture.Data" is loaded through
    TBitmap.LoadFromStream, which dispatches over the registered graphic
    formats - without this unit every JPEG picture of the program would be
    silently dropped. The original binary links the unit as well (it is
    present in the decompilation as jpeg.pas). }
  JPEG,
  AHNHauptfenster  in 'Views\AHNHauptfenster.pas',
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

type
  TAutoShow = class
    procedure ShowIt(Sender: TObject);
  end;

var Tmr: TTimer; Auto: TAutoShow;

procedure TAutoShow.ShowIt(Sender: TObject);
begin
  Tmr.Enabled := False;
  if ParamStr(2) = 'greg' then Form1.GregorianischerKalender1Click(nil)
  else if ParamStr(2) = 'frz' then Form1.FrzRevolutionskalender1Click(nil)
  else if ParamStr(2) = 'nam' then Form1.allePersonen1Click(nil);
end;

begin
  { The program works with relative paths (the picture directory "Bilder",
    the BDE alias, par.cfg, style.css) and with the BDE, which creates
    its PDOXUSRS.NET in the current directory. The original program
    therefore has to be started from the directory that holds its data.

    The reconstruction is more flexible: the directory of the data is
    looked for by AHNStart (parameter, AHNWIN51.ini, the directory of the
    program file, the current directory). The current directory is then
    set to it, so that the data is found no matter from where the program
    was started. }
  DatenVerzeichnisSetzen;

  { The BDE of Delphi 9 places its net file in the root of the drive when
    it has no configuration file, and a normal user may not write there
    ("Fehler beim Initialisieren des Netzwerkes / Zugriff verweigert").
    The net file belongs next to the data, so its directory is set
    explicitly. The session is not yet active at this point. }
  Session.NetFileDir := DatenVerzeichnis;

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

  { The order of the forms is the order of the original program. The data
    module is NOT created here: TForm1.FormCreate creates it, exactly as
    the original does. }
  { The data module is created before the forms. The original program
    creates it in TForm1.FormCreate, but the resources of the forms refer
    to it by name ("DataSource = DataModule2.DataSource1"), and the
    reader of the resources dereferences the global variable while it
    streams. If the data module does not exist yet, that is an access
    violation. TForm1.FormCreate only creates the data module when it
    does not exist yet, so that there is always exactly one. }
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

  Auto := TAutoShow.Create;
  Tmr := TTimer.Create(nil);
  Tmr.Interval := 3000;
  Tmr.OnTimer := Auto.ShowIt;
  Application.Run;
end.
