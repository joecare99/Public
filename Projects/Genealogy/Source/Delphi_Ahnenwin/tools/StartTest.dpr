program StartTest;

{-------------------------------------------------------------------------------
  StartTest - starts the application step by step and reports which form
  fails, so that a startup problem can be localised without a debugger.
-------------------------------------------------------------------------------}

{$APPTYPE CONSOLE}

uses
  SysUtils, Classes, Forms, Controls, DBTables, AHNGlobals, AHNProgrammUIStrings,
  AHNStart in '..\Infrastruktur\AHNStart.pas',
  AHNHauptfenster  in '..\Views\AHNHauptfenster.pas',
  AHNDatenmodul  in '..\Daten\AHNDatenmodul.pas',
  AHNImportExport  in '..\Views\AHNImportExport.pas',
  AHNKindEinfuegen in '..\Views\AHNKindEinfuegen.pas',
  AHNGregorianischerKalender  in '..\Views\AHNGregorianischerKalender.pas',
  AHNRevolutionskalender  in '..\Views\AHNRevolutionskalender.pas',
  AHNSplash  in '..\Views\AHNSplash.pas',
  AHNUeber  in '..\Views\AHNUeber.pas',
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
  Application.Title := ProgrammName;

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
    Step1('Form9');         Application.CreateForm(TForm9, Form9);
    Step1('Form10');        Application.CreateForm(TForm10, Form10);
    Step1('Form11');        Application.CreateForm(TForm11, Form11);
    Step1('Form12');        Application.CreateForm(TForm12, Form12);
    Step1('Form13');        Application.CreateForm(TForm13, Form13);
    Step1('DruckvorschauForm'); Application.CreateForm(TDruckvorschauForm, DruckvorschauForm);
    Step1('Form17');        Application.CreateForm(TForm17, Form17);
    Step1('Form20');        Application.CreateForm(TForm20, Form20);
    Step1('Form21');        Application.CreateForm(TForm21, Form21);
    Step1('Form22');        Application.CreateForm(TOKBottomDlg, Form22);
    Step1('Form24');        Application.CreateForm(TForm24, Form24);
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
