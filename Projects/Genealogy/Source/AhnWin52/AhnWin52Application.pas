unit AhnWin52Application;

{$mode objfpc}{$H+}

interface

procedure RunAhnWin52;

implementation

uses
  SysUtils, Forms, frmAhnenWinMain, GenealogyDataModule, GenealogyDataModuleAccess,
  AboutForm, frm_Splash, Dialogs, ReadOnlyPersonSearch, ReadOnlyPersonSearchForm
  {$IFDEF UNIX}, clocale{$ENDIF};

procedure RunPersonSearchPreview;
var
  SearchForm: TReadOnlyPersonSearchForm;
  People: TSearchPeople;
  PartnershipsAvailable, SourceMetadataAvailable: Boolean;
begin
  try
    if ParamCount <> 2 then
      raise EReadOnlyPersonSearch.Create(
        'Aufruf: AHNWIN52 --read-only <Testdatenverzeichnis>');
    People := ReadSearchPeople(ParamStr(2));
    ReadSearchPartnerships(ParamStr(2), People, PartnershipsAvailable);
    if PartnershipsAvailable then
      ResolveSearchPartnershipSources(ParamStr(2), People, SourceMetadataAvailable)
    else
      SourceMetadataAvailable := False;
    Application.CreateForm(TReadOnlyPersonSearchForm, SearchForm);
    SearchForm.SetPeople(People, PartnershipsAvailable, SourceMetadataAvailable);
  except
    on E: Exception do
    begin
      MessageDlg('Personensuche: ' + E.Message, mtError, [mbOK], 0);
      ExitCode := 1;
      Exit;
    end;
  end;
  Application.Run;
end;

procedure RunAhnWin52;
begin
  Application.Scaled := True;
  RequireDerivedFormResource := True;
  Application.Initialize;
  Application.Title := 'AHNENWIN 5.2';
  if ParamStr(1) = '--read-only' then
  begin
    RunPersonSearchPreview;
    Exit;
  end;
  // Create the splash outside CreateForm so it cannot become the LCL MainForm.
  frmSplash := TfrmSplash.Create(Application);
  try
    frmSplash.Show;
    frmSplash.Update;
    Application.CreateForm(TGenealogyDataModule, DataModule2);
    DataModule2.InitializeDataAccess;
    Application.CreateForm(TForm1, Form1);
  finally
    FreeAndNil(frmSplash);
  end;
  Application.CreateForm(TAboutForm, AboutDialog);
  try
    GenealogyDataModuleAccess.GenealogyDataModule :=
      CreateGenealogyDataModuleAdapter(DataModule2);
    GenealogyDataModuleAccess.TemporaryDataModule :=
      CreateTemporaryDataModuleAdapter(DataModule2);
    Application.Run;
  finally
    GenealogyDataModuleAccess.TemporaryDataModule := nil;
    GenealogyDataModuleAccess.GenealogyDataModule := nil;
  end;
end;

end.
