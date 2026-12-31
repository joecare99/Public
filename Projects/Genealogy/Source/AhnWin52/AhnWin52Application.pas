unit AhnWin52Application;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

procedure RunAhnWin52;

implementation

uses
  Classes, SysUtils, LazUTF8, Forms, AHNHauptfenster,
  AHNUeber, AHNSplash, Dialogs, AHNProgrammUIStrings,
  ReadOnlyPersonSearch, ReadOnlyPersonSearchForm, ReadOnlyTenantSession,
  AHW52StartupDirectory, AHW52CredentialSetupDialog,
  AHW52CredentialStore, AHW52Profil, AHNKonfiguration
  {$IFDEF UNIX}, clocale{$ENDIF};
{$WARN 5024 OFF}

procedure LogStartup(const AText: string);
var
  FileName: string;
  Stream: TFileStream;
  Data: RawByteString;
begin
  FileName := IncludeTrailingPathDelimiter(
    GetEnvironmentVariableUTF8('LOCALAPPDATA')) + 'AHNWIN52\AHNWIN52.log';
  try
    ForceDirectories(ExtractFileDir(FileName));
    if FileExists(FileName) then
      Stream := TFileStream.Create(FileName, fmOpenReadWrite or fmShareDenyNone)
    else
      Stream := TFileStream.Create(FileName, fmCreate or fmShareDenyNone);
    try
      Stream.Seek(0, soEnd);
      Data := UTF8Encode(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz', Now) +
        ' ' + AText + LineEnding);
      if Data <> '' then
        Stream.WriteBuffer(Data[1], Length(Data));
    finally
      Stream.Free;
    end;
  except
    // Logging must never prevent startup.
  end;
end;

type
  TStartupLog = class
    procedure HandleException(Sender: TObject; E: Exception);
  end;

procedure TStartupLog.HandleException(Sender: TObject; E: Exception);
begin
  LogStartup('Exception: ' + E.ClassName + ': ' + E.Message);
end;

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
  StartupLog: TStartupLog;
begin
  LogStartup('RunAhnWin52 start; ParamCount=' + IntToStr(ParamCount));
  LadeTabellenLeerlaufKonfiguration(ProgrammIniDatei);
  Application.Scaled := True;
  RequireDerivedFormResource := True;
  Application.Initialize;
  StartupLog := TStartupLog.Create;
  Application.OnException := @StartupLog.HandleException;
  if StartupLog = nil then ;
  Application.Title := ProgrammName;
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
  if not ResolveStartupDirectory(DataDirectory, @PickStartupTenantDirectory,
    SelectedDirectory) then
    DataDirectory := ''
  else
    DataDirectory := SelectedDirectory;
  Application.CreateForm(TAHNHauptfenster, Hauptfenster);
  Application.CreateForm(TForm9, Form9);
  Form8 := nil;
  StartupError := '';
  if Trim(DataDirectory) <> '' then
  begin
    Form8 := TForm8.Create(Application);
    try
      AHW52PumpMethod := @Application.ProcessMessages;
      Form8.Show;
      Form8.Update;
      LogStartup(string('Mandant wird geöffnet: ') + DataDirectory);
      try
        Hauptfenster.SwitchTenant(DataDirectory);
        LogStartup(string('Mandant geöffnet: ') + Hauptfenster.ActiveDirectory);
      except
        on E: Exception do
        begin
          StartupError := E.Message;
          LogStartup(string('Mandant konnte nicht geöffnet werden: ') +
            E.ClassName + ': ' + E.Message);
        end;
      end;
    finally
      { Nur die Freigabe erteilen; der Splash beendet seine Animation und
        schliesst sich selbst (ab Frame 60). }
      AHW52PumpMethod := nil;
      Form8.FreigabeZumSchliessen;
    end;
    if StartupError <> '' then
      MessageDlg(Format('Der Mandant konnte nicht geöffnet werden: %s%s' +
        'Die Anwendung startet ohne Mandant; über "Mandant öffnen/wechseln" ' +
        'kann ein Verzeichnis gewählt werden.', [StartupError, LineEnding]),
        mtWarning, [mbOK], 0);
  end;
  try
    Application.Run;
  finally
    FreeAndNil(Form8);
    LogStartup('Anwendung beendet');
  end;
end;

end.
