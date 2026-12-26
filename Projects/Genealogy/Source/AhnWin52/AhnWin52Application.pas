unit AhnWin52Application;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

procedure RunAhnWin52;

implementation

uses
  Classes, SysUtils, LazUTF8, Forms, frmAhnenWinMain, GenealogyDataModule,
  AboutForm, frm_Splash, Dialogs,
  ReadOnlyPersonSearch, ReadOnlyPersonSearchForm, ReadOnlyTenantSession,
  ConfiguredTenantSession, AHW52PersonNameWriter, AHW52StartupDirectory,
  AHW52CredentialSetupDialog,
  AHW52CredentialStore
  {$IFDEF UNIX}, clocale{$ENDIF};

function PickStartupTenantDirectory(out ADirectory: string): Boolean;
var
  Dialog: TSelectDirectoryDialog;
begin
  ADirectory := '';
  Dialog := TSelectDirectoryDialog.Create(nil);
  try
    Dialog.Title := 'Mandant auswählen';
    Result := Dialog.Execute;
    if Result then ADirectory := Dialog.FileName;
  finally
    Dialog.Free;
  end;
end;

procedure RunPersonSearchPreview(FromCommandLine: Boolean);
var
  SearchForm: TReadOnlyPersonSearchForm;
begin
  try
    if FromCommandLine and not (ParamCount in [1, 2]) then
      raise EReadOnlyPersonSearch.Create(
        'Aufruf: AHNWIN52 --read-only [Mandantenverzeichnis]');
    Application.CreateForm(TReadOnlyPersonSearchForm, SearchForm);
    SearchForm.SetTenantSession(CreateReadOnlyTenantSession);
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
  DataDirectory, SelectedDirectory, StartupError: string;
  TenantOpenFailed: Boolean;
  ConfiguredSession: IConfiguredTenantSession;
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
  if ParamCount > 1 then
  begin
    MessageDlg('Aufruf: AHNWIN52 [Mandantenverzeichnis]', mtError, [mbOK], 0);
    ExitCode := 2;
    Exit;
  end;
  if ParamCount = 1 then
    DataDirectory := ParamStrUTF8(1);
  repeat
    if not ResolveStartupDirectory(DataDirectory, @PickStartupTenantDirectory,
      SelectedDirectory) then Exit;
    DataDirectory := SelectedDirectory;
    TenantOpenFailed := False;
    StartupError := '';
    frmSplash := TfrmSplash.Create(Application);
    try
      frmSplash.Show;
      frmSplash.Update;
      try
        ConfiguredSession := PrepareConfiguredTenantSession(Application,
          DataDirectory);
        DataModule2 := ConfiguredSession.ActiveModule;
      except
        on E: Exception do
        begin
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
      MessageDlg(Format('Der Mandant konnte nicht geöffnet werden: ' +
        '%s%sBitte wählen Sie einen Mandanten aus.', [StartupError, LineEnding]),
        mtWarning, [mbOK], 0);
      DataDirectory := '';
    end;
  until not TenantOpenFailed;
  Application.CreateForm(TAboutForm, AboutDialog);
  Form1.PersonDetailsFrame.BindReadOnlySelection(nil);
  Form1.PersonEditFrame.BindReadOnlyChildren(nil, nil);
  Form1.PersonTextFrame.BindReadOnlySelection(nil, nil);
  Form1.AddressFrame.BindReadOnlySelection(nil, nil);
  Form1.SiblingsFrame.BindReadOnlySelection(nil, nil);
  Form1.RelationshipsFrame.BindReadOnlySelection(nil, nil);
  Form1.gridanp;
  try
    Form1.BindConfiguredTenant(ConfiguredSession,
      CreatePersonNameWriter(ConfiguredSession));
  except
    on E: Exception do
    begin
      MessageDlg('Die Personenauswahl konnte nicht geladen werden: ' +
        E.Message + LineEnding +
        'Die Anwendung wird beendet, statt teilweise gebundene Ansichten ' +
        'anzuzeigen.', mtError, [mbOK], 0);
      ExitCode := 1;
      Exit;
    end;
  end;
  Application.Run;
end;

end.
