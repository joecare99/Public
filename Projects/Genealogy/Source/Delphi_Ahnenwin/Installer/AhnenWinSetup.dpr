program AhnenWinSetup;

uses
  Windows, SysUtils, Classes, Forms, Dialogs, FileCtrl, Registry;

procedure PruefeBDE;
var
  Registry: TRegistry;
  Pfad, Konfiguration: string;
begin
  Registry := TRegistry.Create(KEY_READ);
  try
    Registry.RootKey := HKEY_LOCAL_MACHINE;
    if not Registry.OpenKeyReadOnly('SOFTWARE\Borland\Database Engine') then
      raise Exception.Create('Die 32-Bit-BDE ist nicht installiert.');
    Pfad := Registry.ReadString('DLLPath');
    Konfiguration := Registry.ReadString('CONFIGFILE01');
    if (Pfad = '') or
       not FileExists(IncludeTrailingPathDelimiter(Pfad) + 'IDAPI32.DLL') or
       not FileExists(IncludeTrailingPathDelimiter(Pfad) + 'IDPDX32.DLL') or
       not FileExists(Konfiguration) then
      raise Exception.Create('Die 32-Bit-BDE oder ihre Konfiguration ist unvollstaendig.');
  finally
    Registry.Free;
  end;
end;

procedure Installiere(const Quelle, Ziel, Daten: string);
var
  Konfiguration: TStringList;
begin
  PruefeBDE;
  if not FileExists(IncludeTrailingPathDelimiter(Quelle) + 'AHNWIN51.exe') then
    raise Exception.Create('AHNWIN51.exe fehlt neben dem Installer.');
  if not FileExists(IncludeTrailingPathDelimiter(Daten) + 'AWD.DB') then
    raise Exception.Create('Im Datenordner fehlt AWD.DB.');
  if Pos(AnsiUpperCase(IncludeTrailingPathDelimiter(ExpandFileName(Daten))),
    AnsiUpperCase(IncludeTrailingPathDelimiter(ExpandFileName(Ziel)))) = 1 then
    raise Exception.Create('Der Installationsordner darf nicht im Datenordner liegen.');
  if DirectoryExists(Ziel) or FileExists(Ziel) then
    raise Exception.Create('Der Installationsordner existiert bereits und wird nicht ueberschrieben.');
  if not ForceDirectories(ExtractFileDir(ExcludeTrailingPathDelimiter(Ziel))) then
    raise Exception.Create('Der uebergeordnete Installationsordner kann nicht erstellt werden.');
  if not CreateDir(Ziel) then
    raise Exception.Create('Der Installationsordner kann nicht erstellt werden.');
  if not CopyFile(PChar(IncludeTrailingPathDelimiter(Quelle) + 'AHNWIN51.exe'),
    PChar(IncludeTrailingPathDelimiter(Ziel) + 'AHNWIN51.exe'), True) then
    RaiseLastOSError;
  Konfiguration := TStringList.Create;
  try
    Konfiguration.Add('[Daten]');
    Konfiguration.Add('Verzeichnis=' + ExpandFileName(Daten));
    Konfiguration.SaveToFile(IncludeTrailingPathDelimiter(Ziel) + 'AHNWIN51.ini');
  finally
    Konfiguration.Free;
  end;
end;

var
  Daten, Ziel, Quelle: string;
  Automatisch: Boolean;
begin
  Application.Initialize;
  Automatisch := ParamCount = 2;
  try
    Quelle := ExtractFilePath(ParamStr(0));
    if Automatisch then
    begin
      Daten := ParamStr(1);
      Ziel := ParamStr(2);
    end
    else
    begin
      PruefeBDE;
      if GetEnvironmentVariable('LOCALAPPDATA') = '' then
        raise Exception.Create('LOCALAPPDATA ist nicht gesetzt.');
      Daten := '';
      if not SelectDirectory('Vorhandenen, beschreibbaren AHNENWIN-Datenordner auswaehlen',
        '', Daten) then
        Halt(1);
      Ziel := IncludeTrailingPathDelimiter(GetEnvironmentVariable('LOCALAPPDATA')) +
        'Programs\AhnenWin';
    end;
    Installiere(Quelle, Ziel, Daten);
    if not Automatisch then
      MessageDlg('Installiert: ' + Ziel + #13#10 +
        'Starten Sie dort AHNWIN51.exe. Der Datenordner wurde nicht veraendert.',
        mtInformation, [mbOK], 0);
  except
    on E: Exception do
    begin
      if not Automatisch then
        MessageDlg('Installation fehlgeschlagen: ' + E.Message,
          mtError, [mbOK], 0);
      Halt(1);
    end;
  end;
end.
