program ImgTest;

{-------------------------------------------------------------------------------
  ImgTest - checks whether the images of every form are loaded from the DFM
  resources.

  A graphic that is stored in a DFM as "Picture.Data" is loaded by
  TBitmap.LoadFromStream, which dispatches over the graphic formats that are
  registered at run time. The JPEG format is only registered when the JPEG
  unit is linked into the program, so a program that forgets it silently
  loses every JPEG picture.

  This program reports, for every form, the images it contains and whether
  their graphic was loaded.
-------------------------------------------------------------------------------}

{$APPTYPE CONSOLE}

uses
  SysUtils, Classes, Forms, Controls, Graphics, DBTables, ExtCtrls, JPEG,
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
  Total, Loaded, Missing: Integer;

procedure CheckForm(const AName: string; AForm: TForm);
var
  I: Integer;
  Img: TImage;
begin
  for I := 0 to AForm.ComponentCount - 1 do
    if AForm.Components[I] is TImage then
    begin
      Img := TImage(AForm.Components[I]);
      Inc(Total);
      if (Img.Picture.Graphic <> nil) and (Img.Picture.Graphic.Width > 0) then
        Inc(Loaded)
      else
      begin
        Inc(Missing);
        if Img.Picture.Graphic = nil then
          WriteLn('  FEHLT: ', AName, '.', Img.Name, '  (kein Graphic)')
        else
          WriteLn('  LEER: ', AName, '.', Img.Name, '  (', Img.Picture.Graphic.ClassName, ')');
      end;
    end;
end;

procedure Check(const AName: string; AForm: TForm);
begin
  CheckForm(AName, AForm);
  AForm.Free;
end;

{ Creates the form and checks its images. A form that cannot be created at
  all is reported and skipped, so that one problematic form does not hide
  the result of all the others. }
procedure TryCheck(const AName: string; AClass: TFormClass);
var
  F: TForm;
begin
  Write(AName, ' ... ');
  Flush(Output);
  try
    Application.CreateForm(AClass, F);
  except
    on E: Exception do
    begin
      WriteLn('KANN NICHT ERZEUGT WERDEN: ', E.ClassName, ': ', E.Message);
      Inc(Total);
      Inc(Missing);
      Exit;
    end;
  end;
  try
    CheckForm(AName, F);
  finally
    F.Free;
  end;
  WriteLn;
end;

begin
  SetCurrentDir(DatenVerzeichnisSetzen);
  { The data module has to exist before the forms are streamed: the
    resources of the forms refer to it by name. }
  Application.CreateForm(TDataModule2, DataModule2);
  { The BDE of Delphi 9 writes its net file into the root of the drive
    when it has no configuration; it belongs next to the data. }
  Session.NetFileDir := DatenVerzeichnis;
  Application.Initialize;
  SplashZeigen;
  TryCheck('Form1', TForm1);
  TryCheck('Form3', TForm3);
  TryCheck('Form4', TForm4);
  TryCheck('Form6', TForm6);
  TryCheck('Form7', TForm7);
  TryCheck('Form8', TForm8);
  TryCheck('Form9', TForm9);
  TryCheck('Form10', TForm10);
  TryCheck('Form11', TForm11);
  TryCheck('Form12', TForm12);
  TryCheck('Form13', TForm13);
  TryCheck('Form14', TForm14);
  TryCheck('DruckvorschauForm', TDruckvorschauForm);
  TryCheck('Form17', TForm17);
  TryCheck('Form18', TForm18);
  TryCheck('Form19', TForm19);
  TryCheck('Form20', TForm20);
  TryCheck('Form21', TForm21);
  TryCheck('Form22', TOKBottomDlg);
  TryCheck('Form24', TForm24);
  TryCheck('Form26', TForm26);
  TryCheck('Form27', TOKBottomDlg1);
  TryCheck('Form28', TForm28);
  TryCheck('Form29', TForm29);
  TryCheck('Form30', TForm30);
  TryCheck('Form31', TForm31);
  TryCheck('Form32', TForm32);
  TryCheck('Form33', TForm33);
  TryCheck('Form34', TForm34);
  TryCheck('Form35', TForm35);
  TryCheck('Form36', TForm36);
  TryCheck('Form37', TForm37);
  TryCheck('Form38', TForm38);
  TryCheck('Form39', TForm39);
  TryCheck('Form40', TForm40);

  WriteLn;
  WriteLn('Bilder gesamt: ', Total, '  geladen: ', Loaded, '  fehlend: ', Missing);

end.
