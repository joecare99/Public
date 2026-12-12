unit AhnWin52Application;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

procedure RunAhnWin52;

implementation

uses
  Classes, SysUtils, DB, LazUTF8, Forms, frmAhnenWinMain, GenealogyDataModule,
  GenealogyDataModuleAccess, AboutForm, frm_Splash, Dialogs,
  ReadOnlyPersonSearch, ReadOnlyPersonSearchForm, AHW52CredentialSetupDialog,
  AHW52CredentialStore
  {$IFDEF UNIX}, clocale{$ENDIF};

procedure RunPersonSearchPreview(FromCommandLine: Boolean);
var
  SearchForm: TReadOnlyPersonSearchForm;
begin
  try
    if FromCommandLine and not (ParamCount in [1, 2]) then
      raise EReadOnlyPersonSearch.Create(
        'Aufruf: AHNWIN52 --read-only [Mandantenverzeichnis]');
    Application.CreateForm(TReadOnlyPersonSearchForm, SearchForm);
    if FromCommandLine and (ParamCount = 2) then
      SearchForm.OpenTenantDirectory(ParamStr(2));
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
var
  DataDirectory, StartupError: string;
  TenantOpenFailed: Boolean;
  SelectionSource: TDataSource;
begin
  Application.Scaled := True;
  RequireDerivedFormResource := True;
  Application.Initialize;
  Application.Title := 'AHNENWIN 5.2';
  if ParamStr(1) = '--set-passwd' then
  begin
    if ParamCount <> 1 then
    begin
      MessageDlg('Aufruf: AHNWIN52 --set-passwd (ohne Kennwortargument)',
        mtError, [mbOK], 0);
      ExitCode := 2;
      Exit;
    end;
    try
      if RunCredentialSetup then
        MessageDlg('Das Kennwort wurde im Schluesselbund dieses ' +
          'Benutzerkontos gespeichert.', mtInformation, [mbOK], 0)
      else
        ExitCode := 1;
    except
      on E: EAHW52CredentialStore do
      begin
        MessageDlg(E.Message, mtError, [mbOK], 0);
        ExitCode := 1;
      end;
    end;
    Exit;
  end;
  if ParamStr(1) = '--read-only' then
  begin
    RunPersonSearchPreview(True);
    Exit;
  end;
  DataDirectory := GetEnvironmentVariableUTF8('AHNWIN52_DATA_DIRECTORY');
  if (ParamCount = 0) and (Trim(DataDirectory) = '') then
  begin
    RunPersonSearchPreview(False);
    Exit;
  end;
  // Create the splash outside CreateForm so it cannot become the LCL MainForm.
  TenantOpenFailed := False;
  StartupError := '';
  frmSplash := TfrmSplash.Create(Application);
  try
    frmSplash.Show;
    frmSplash.Update;
    try
      DataModule2 := TGenealogyDataModule.PrepareConfiguredTenant(
        Application, DataDirectory);
    except
      on E: EFOpenError do
      begin
        if ParamCount <> 0 then
          raise;
        TenantOpenFailed := True;
        StartupError := E.Message;
      end;
    end;
    if not TenantOpenFailed then
      Application.CreateForm(TForm1, Form1);
  finally
    FreeAndNil(frmSplash);
  end;
  if TenantOpenFailed then
  begin
    FreeAndNil(DataModule2);
    MessageDlg(Format('Der konfigurierte Mandant konnte nicht geöffnet werden: ' +
      '%s%sBitte wählen Sie einen Mandanten aus.', [StartupError, LineEnding]),
      mtWarning, [mbOK], 0);
    RunPersonSearchPreview(False);
    Exit;
  end;
  Application.CreateForm(TAboutForm, AboutDialog);
  try
    GenealogyDataModuleAccess.GenealogyDataModule :=
      CreateGenealogyDataModuleAdapter(DataModule2);
    GenealogyDataModuleAccess.TemporaryDataModule :=
      CreateTemporaryDataModuleAdapter(DataModule2);
    Form1.PersonDetailsFrame.BindReadOnlySelection(nil);
    Form1.PersonEditFrame.BindReadOnlyChildren(nil, nil);
    Form1.PersonTextFrame.BindReadOnlySelection(nil, nil);
    Form1.AddressFrame.BindReadOnlySelection(nil, nil);
    Form1.PicturesFrame.EnableReadOnlyPlaceholder;
    Form1.SiblingsFrame.BindReadOnlySelection(nil, nil);
    Form1.RelationshipsFrame.BindReadOnlySelection(nil, nil);
    Form1.gridanp;
    try
      SelectionSource := DataModule2.OpenConfiguredPersonSelection;
      Form1.PersonSelectionFrame.BindReadOnlySelection(SelectionSource);
      Form1.PersonDetailsFrame.BindReadOnlySelection(SelectionSource);
      Form1.PersonEditFrame.BindReadOnlyChildren(SelectionSource, DataModule2);
      Form1.PersonTextFrame.BindReadOnlySelection(SelectionSource, DataModule2);
      Form1.AddressFrame.BindReadOnlySelection(SelectionSource, DataModule2);
      Form1.PersonSelectionFrame.BindPersonNumberSearch(DataModule2);
      Form1.PersonDetailsFrame.BindParentNavigation(DataModule2);
      Form1.SiblingsFrame.BindReadOnlySelection(SelectionSource, DataModule2);
      Form1.RelationshipsFrame.BindReadOnlySelection(SelectionSource, DataModule2);
      Form1.PersonSelectionFrame.IndicateReadOnlyDetailsConnected;
    except
      on E: Exception do
        MessageDlg('Die Personenauswahl konnte nicht geladen werden: ' +
          E.Message, mtWarning, [mbOK], 0);
    end;
    Application.Run;
  finally
    GenealogyDataModuleAccess.TemporaryDataModule := nil;
    GenealogyDataModuleAccess.GenealogyDataModule := nil;
  end;
end;

end.
