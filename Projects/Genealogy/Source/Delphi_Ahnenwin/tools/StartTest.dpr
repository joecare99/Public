program StartTest;

{-------------------------------------------------------------------------------
  StartTest - starts the application step by step and reports which form
  fails, so that a startup problem can be localised without a debugger.
-------------------------------------------------------------------------------}

{$APPTYPE CONSOLE}

uses
  SysUtils, Classes, Forms, Controls, DBTables, AHNGlobals,
  AHNStart in '..\Units\AHNStart.pas',
  AHNHauptfenster  in '..\Units\AHNHauptfenster.pas',
  AHNDatenmodul  in '..\Units\AHNDatenmodul.pas',
  AHNImportExport  in '..\Units\AHNImportExport.pas',
  AHNKindEinfuegen in '..\Units\AHNKindEinfuegen.pas',
  AHNBericht5  in '..\Units\AHNBericht5.pas',
  AHNGregorianischerKalender  in '..\Units\AHNGregorianischerKalender.pas',
  AHNRevolutionskalender  in '..\Units\AHNRevolutionskalender.pas',
  AHNSplash  in '..\Units\AHNSplash.pas',
  AHNUeber  in '..\Units\AHNUeber.pas',
  AHNBrowserOstern in '..\Units\AHNBrowserOstern.pas',
  AHNFamiliengrafik in '..\Units\AHNFamiliengrafik.pas',
  AHNGrafikoptionen in '..\Units\AHNGrafikoptionen.pas',
  AHNVerwandtschaftsgrafik in '..\Units\AHNVerwandtschaftsgrafik.pas',
  AHNOrtsliste in '..\Units\AHNOrtsliste.pas',
  AHNZentralerBericht in '..\Units\AHNZentralerBericht.pas',
  AHNDruckvorschau in '..\Units\AHNDruckvorschau.pas',
  AHNFamilienblattParameter in '..\Units\AHNFamilienblattParameter.pas',
  AHNGlobaleSuche in '..\Units\AHNGlobaleSuche.pas',
  AHNListenParameter in '..\Units\AHNListenParameter.pas',
  AHNFokoErstellen in '..\Units\AHNFokoErstellen.pas',
  AHNFokoBearbeiten in '..\Units\AHNFokoBearbeiten.pas',
  AHNTinyTafelParameter in '..\Units\AHNTinyTafelParameter.pas',
  AHNFokoBericht in '..\Units\AHNFokoBericht.pas',
  AHNOFBParameter in '..\Units\AHNOFBParameter.pas',
  AHNBericht25 in '..\Units\AHNBericht25.pas',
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

var
  Step: string;

procedure Step1(const AName: string);
begin
  Step := AName;
  WriteLn('... ', AName);
  Flush(Output);
end;

begin
  SetCurrentDir(DatenVerzeichnisSetzen);
  Application.Initialize;
  Application.Title := 'AHNENWIN 5.1';

  try
    Step1('Form8 (Splash)');
    Form8 := TForm8.Create(nil);
    Form8.Show;
    Form8.Update;

    { Match AHNWIN51.dpr exactly: the data module exists before Form1's DFM
      resolves its DataSource references. Form1.FormCreate then configures
      the BDE alias and opens the tables. }
    Step1('DataModule2');   Application.CreateForm(TDataModule2, DataModule2);
    Step1('Form1');         Application.CreateForm(TForm1, Form1);
    Step1('Form3');         Application.CreateForm(TForm3, Form3);
    Step1('Form4');         Application.CreateForm(TForm4, Form4);
    Step1('Form5');         Application.CreateForm(TForm5, Form5);
    Step1('Form9');         Application.CreateForm(TForm9, Form9);
    Step1('Form10');        Application.CreateForm(TForm10, Form10);
    Step1('Form11');        Application.CreateForm(TForm11, Form11);
    Step1('Form12');        Application.CreateForm(TForm12, Form12);
    Step1('Form13');        Application.CreateForm(TForm13, Form13);
    Step1('Form15');        Application.CreateForm(TForm15, Form15);
    Step1('Form16');        Application.CreateForm(TForm16, Form16);
    Step1('Form17');        Application.CreateForm(TForm17, Form17);
    Step1('Form20');        Application.CreateForm(TForm20, Form20);
    Step1('Form21');        Application.CreateForm(TForm21, Form21);
    Step1('Form22');        Application.CreateForm(TOKBottomDlg, Form22);
    Step1('Form23');        Application.CreateForm(TForm23, Form23);
    Step1('Form24');        Application.CreateForm(TForm24, Form24);
    Step1('Form25');        Application.CreateForm(TForm25, Form25);
    Step1('Form26');        Application.CreateForm(TForm26, Form26);
    Step1('Form27');        Application.CreateForm(TOKBottomDlg1, Form27);
    Step1('Form31');        Application.CreateForm(TForm31, Form31);
    Step1('Form32');        Application.CreateForm(TForm32, Form32);
    Step1('Form14');        Application.CreateForm(TForm14, Form14);
    Step1('Form28');        Application.CreateForm(TForm28, Form28);
    Step1('Form29');        Application.CreateForm(TForm29, Form29);
    Step1('Form33');        Application.CreateForm(TForm33, Form33);
    Step1('Form34');        Application.CreateForm(TForm34, Form34);
    Step1('Form35');        Application.CreateForm(TForm35, Form35);
    Step1('Form36');        Application.CreateForm(TForm36, Form36);
    Step1('Form37');        Application.CreateForm(TForm37, Form37);
    Step1('Form30');        Application.CreateForm(TForm30, Form30);
    Step1('Form38');        Application.CreateForm(TForm38, Form38);
    Step1('Form39');        Application.CreateForm(TForm39, Form39);
    Step1('Form40');        Application.CreateForm(TForm40, Form40);
  except
    on E: Exception do
    begin
      WriteLn('FEHLER in ', Step, ': ', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;

  WriteLn('alle Formulare erzeugt');
  if Application.MainForm <> nil then
    WriteLn('MainForm = ', Application.MainForm.ClassName)
  else
    WriteLn('MainForm = nil');
  WriteLn('Terminated = ', Application.Terminated);
end.
