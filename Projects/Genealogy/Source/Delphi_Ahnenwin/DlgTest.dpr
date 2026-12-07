program DlgTest;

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
  SysUtils, Classes, Forms, DBTables, ExtCtrls,
  AHNStart,
  { The JPEG unit registers the JPEG graphic format at run time. A graphic
    that is stored in a DFM as "Picture.Data" is loaded through
    TBitmap.LoadFromStream, which dispatches over the registered graphic
    formats - without this unit every JPEG picture of the program would be
    silently dropped. The original binary links the unit as well (it is
    present in the decompilation as jpeg.pas). }
  JPEG,
  AHNHauptfenster  in 'Units\AHNHauptfenster.pas',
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

  Auto := TAutoShow.Create;
  Tmr := TTimer.Create(nil);
  Tmr.Interval := 3000;
  Tmr.OnTimer := Auto.ShowIt;
  Application.Run;
end.
