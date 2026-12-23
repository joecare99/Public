unit AHNStart;

{-------------------------------------------------------------------------------
  AHNStart - finds the directory that holds the data of the program.

  The program works with relative paths - the BDE alias, the picture
  directory "Bilder", par.cfg, style.css - so the data has to be found at
  run time. The original program expects the program file to lie in the
  directory of the data. The reconstruction looks for the data in this
  order:

     1. the parameter of the program ("AHNWIN51 <Verzeichnis>"),
     2. the file AHNWIN51.ini next to the program file,
     3. the directory of the program file, if it holds AWD.DB,
     4. the current directory, if it holds AWD.DB,
     5. the directory of the program file.

  B3.2: the result is resolved exactly once, before the BDE and the forms
  are initialized, and then cached. Later changes of the process working
  directory (picture operations, imports) can no longer change the data
  directory. Relative values of the argument and of the INI are resolved
  against the working directory inherited at program start; absolute values
  keep their drive/root. Every result ends with a backslash (GetCurrentDir
  of Delphi 9 does not add one).

  B3.4: DatenpfadVorbereiten only resolves and validates, it no longer
  changes the process working directory. All consumers use the explicit
  path gDatenPfad instead. The only remaining CWD coupling is the BDE alias
  fallback for data paths longer than 120 characters, where the Paradox
  driver rejects an absolute alias (measured: "Pfad nicht gefunden"); there
  the alias "." is registered and the CWD is set to the data directory at
  that single place. DatenVerzeichnisSetzen stays as an explicit helper for
  tools/tests that deliberately want the old behaviour.

  The INI is always read from the directory of the program file. It is
  never written by the program or by the build/test configuration if a
  local file already exists.
-------------------------------------------------------------------------------}

interface

{ Pure resolution of the data directory. ExeName is ParamStr(0), Argument is
  ParamStr(1) or '', IniVerzeichnis is the value of [Daten]Verzeichnis or '',
  StartVerzeichnis is the working directory inherited at program start. }
function DatenVerzeichnisAufloesen(const ExeName, Argument, IniVerzeichnis,
  StartVerzeichnis: string): string;

{ Error text for a resolved directory that does not contain AWD.DB. The text
  always includes the directory that was actually used. }
function DatenVerzeichnisFehler(const Pfad: string): string;

{ The once resolved directory, with a trailing backslash. Calling it more
  than once never re-reads the parameter, the INI or the current directory. }
function DatenVerzeichnis: string;

{ Compatibility wrapper: resolve/cache the directory and change the process
  working directory to it. }
function DatenVerzeichnisSetzen: string;

{ B3.2/B3.4 start-up call: resolve/cache the directory and report a missing
  AWD.DB with the directory actually used. Since B3.4 it does NOT change
  the working directory. }
function DatenpfadVorbereiten: string;

procedure BilderverzeichnisVorbereiten(const ADatenpfad: string);
function DateidatumOderNull(const ADateiname: string): TDateTime;

{ Shows the splash screen. The original program creates it before the main
  form and lets the main form close it again. The order matters: the
  reader of the resources resolves the references to the data module
  while the form is streamed, and that only works when the splash
  screen has been created before. }
procedure SplashZeigen;

implementation

uses
  SysUtils, Classes, IniFiles, Windows, Forms, AHNSplash, AHNProgrammUIStrings;

var
  gDatenVerzeichnis: string;

procedure BilderverzeichnisVorbereiten(const ADatenpfad: string);
begin
  if not DirectoryExists(ADatenpfad + 'Bilder') then
    if not CreateDir(ADatenpfad + 'Bilder') then
      raise Exception.Create('Verzeichnis Bilder kann nicht erstellt werden');
end;

function DateidatumOderNull(const ADateiname: string): TDateTime;
var
  Handle: Integer;
begin
  Handle := FileOpen(ADateiname, 64);
  if Handle < 0 then
  begin
    Result := 0;
    Exit;
  end;
  try
    Result := FileDateToDateTime(FileGetDate(Handle));
  finally
    FileClose(Handle);
  end;
end;

function MitSchrag(const Pfad: string): string;
begin
  if Pfad = '' then
    Result := ''
  else
    Result := IncludeTrailingPathDelimiter(Pfad);
end;

function AbsoluterPfad(const Basis, Pfad: string): string;
begin
  if Pfad = '' then
  begin
    Result := '';
    Exit;
  end;
  { A drive letter or a leading backslash (including UNC) is absolute. }
  if ((Length(Pfad) >= 2) and (Pfad[2] = ':')) or (Pfad[1] = '\') then
    Result := ExpandFileName(Pfad)
  else
    Result := ExpandFileName(MitSchrag(Basis) + Pfad);
  Result := MitSchrag(Result);
end;

function DatenVerzeichnisAusIniDatei(const IniDatei: string): string;
var
  ini: TIniFile;
begin
  Result := '';
  if not FileExists(IniDatei) then
    Exit;
  ini := TIniFile.Create(IniDatei);
  try
    Result := Trim(ini.ReadString('Daten', 'Verzeichnis', ''));
  finally
    ini.Free;
  end;
end;

function DatenVerzeichnisAufloesen(const ExeName, Argument, IniVerzeichnis,
  StartVerzeichnis: string): string;
var
  exeDir, startDir, arg, iniDir: string;
begin
  exeDir := ExtractFilePath(ExeName);
  if exeDir = '' then
    exeDir := GetCurrentDir;
  exeDir := MitSchrag(exeDir);
  startDir := MitSchrag(StartVerzeichnis);
  { Rand-Leerzeichen gehoeren nicht zum Pfad; Leerzeichen *im* Pfad bleiben. }
  arg := Trim(Argument);
  iniDir := Trim(IniVerzeichnis);

  if arg <> '' then
    Result := AbsoluterPfad(StartVerzeichnis, arg)
  else if iniDir <> '' then
    Result := AbsoluterPfad(StartVerzeichnis, iniDir)
  else if FileExists(exeDir + 'AWD.DB') then
    Result := exeDir
  else if (startDir <> '') and FileExists(startDir + 'AWD.DB') then
    Result := startDir
  else
    Result := exeDir;
end;

function DatenpfadBerechnen: string;
var
  arg, iniName, iniDir: string;
begin
  arg := '';
  if ParamCount > 0 then
    arg := ParamStr(1);
  iniName := ExtractFilePath(ParamStr(0)) + 'AHNWIN51.ini';
  iniDir := DatenVerzeichnisAusIniDatei(iniName);
  Result := DatenVerzeichnisAufloesen(ParamStr(0), arg, iniDir, GetCurrentDir);
end;

function DatenVerzeichnis: string;
begin
  if gDatenVerzeichnis = '' then
    gDatenVerzeichnis := DatenpfadBerechnen;
  Result := gDatenVerzeichnis;
end;

function DatenVerzeichnisSetzen: string;
begin
  Result := DatenVerzeichnis;
  SetCurrentDir(Result);
end;

function DatenVerzeichnisFehler(const Pfad: string): string;
begin
  Result := ProgrammName + ': no data file AWD.DB in ' + Pfad;
end;

function DatenpfadVorbereiten: string;
begin
  { B3.4: no SetCurrentDir here. The cache is filled and the marker is
    checked; every later consumer uses DatenVerzeichnis/gDatenPfad
    explicitly. Tools that need the old behaviour still call
    DatenVerzeichnisSetzen themselves. }
  Result := DatenVerzeichnis;
  if not FileExists(Result + 'AWD.DB') then
    raise Exception.Create(DatenVerzeichnisFehler(Result));
end;

procedure SplashZeigen;
begin
  Form8 := TForm8.Create(nil);
  Form8.Show;
  Form8.Update;
end;

end.
