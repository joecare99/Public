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
  AHNStart in 'Units\AHNStart.pas',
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
  TryCheck('Form5', TForm5);
  TryCheck('Form6', TForm6);
  TryCheck('Form7', TForm7);
  TryCheck('Form8', TForm8);
  TryCheck('Form9', TForm9);
  TryCheck('Form10', TForm10);
  TryCheck('Form11', TForm11);
  TryCheck('Form12', TForm12);
  TryCheck('Form13', TForm13);
  TryCheck('Form14', TForm14);
  TryCheck('Form15', TForm15);
  TryCheck('Form16', TForm16);
  TryCheck('Form17', TForm17);
  TryCheck('Form18', TForm18);
  TryCheck('Form19', TForm19);
  TryCheck('Form20', TForm20);
  TryCheck('Form21', TForm21);
  TryCheck('Form22', TOKBottomDlg);
  TryCheck('Form23', TForm23);
  TryCheck('Form24', TForm24);
  TryCheck('Form25', TForm25);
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
