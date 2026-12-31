unit AHNKonfiguration;

{-------------------------------------------------------------------------------
  AHNKonfiguration - Programmeinstellungen und Fenstertitel in par.cfg.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils;

const
  EigeneTiteldatei = 'AHNWIN51.rekonstruktion.cfg';
  MaxFenstertitelLaenge = 50;

function ProgrammIniDatei: string;
procedure LadeTextHintKonfiguration(const IniDatei: string);
function TextHintsAktiv: Boolean;
procedure LadeTabellenLeerlaufKonfiguration(const IniDatei: string);
function TabellenLeerlaufAktiv: Boolean;
function LadeFenstertitel(const Datenverzeichnis, TitelStandard: string): string;
procedure SpeichereFenstertitelBeiAenderung(const Datenverzeichnis,
  AlterTitel, NeuerTitel: string);

implementation

uses
  Classes, Windows, IniFiles;

type
  TTitelDatensatz = string[MaxFenstertitelLaenge];

const
  AlterTitelMaxLaenge = 32;

var
  gTextHintsAktiv: Boolean = True;
  gTabellenLeerlaufAktiv: Boolean = True;

function ProgrammIniDatei: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'AHNWIN51.ini';
end;

procedure LadeTextHintKonfiguration(const IniDatei: string);
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(IniDatei);
  try
    { Nur eine explizite 0 schaltet die Hinweise aus. }
    gTextHintsAktiv := Trim(Ini.ReadString('Anzeige', 'TextHints', '1')) <> '0';
  finally
    Ini.Free;
  end;
end;

function TextHintsAktiv: Boolean;
begin
  Result := gTextHintsAktiv;
end;

procedure LadeTabellenLeerlaufKonfiguration(const IniDatei: string);
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(IniDatei);
  try
    { Nur eine explizite 0 schaltet das automatische Schliessen aus. }
    gTabellenLeerlaufAktiv :=
      Trim(Ini.ReadString('Anzeige', 'TabellenLeerlauf', '1')) <> '0';
  finally
    Ini.Free;
  end;
end;

function TabellenLeerlaufAktiv: Boolean;
begin
  Result := gTabellenLeerlaufAktiv;
end;

function LeseTiteldatei(const Dateiname: string; AltesFormatErlaubt: Boolean;
  var Titel: string): Boolean;
var
  Datei: TFileStream;
  Datensatz: TTitelDatensatz;
  MaxLaenge: Integer;
begin
  Result := False;
  if not FileExists(Dateiname) then Exit;
  Datei := TFileStream.Create(Dateiname, fmOpenRead or fmShareDenyNone);
  try
    MaxLaenge := MaxFenstertitelLaenge;
    if AltesFormatErlaubt and (Datei.Size < SizeOf(Datensatz)) then
      MaxLaenge := AlterTitelMaxLaenge;
    if Datei.Size < MaxLaenge + 1 then Exit;
    FillChar(Datensatz, SizeOf(Datensatz), 0);
    Datei.ReadBuffer(Datensatz, MaxLaenge + 1);
    if Ord(Datensatz[0]) > MaxLaenge then Exit;
    Titel := Datensatz;
    Result := True;
  finally
    Datei.Free;
  end;
end;

function LadeFenstertitel(const Datenverzeichnis, TitelStandard: string): string;
var
  Pfad: string;
begin
  Pfad := IncludeTrailingPathDelimiter(Datenverzeichnis);
  Result := TitelStandard;
  if LeseTiteldatei(Pfad + EigeneTiteldatei, True, Result) then Exit;
  LeseTiteldatei(Pfad + 'par.cfg', False, Result);
end;

procedure SpeichereFenstertitelBeiAenderung(const Datenverzeichnis,
  AlterTitel, NeuerTitel: string);
var
  Datei: TFileStream;
  Datensatz: TTitelDatensatz;
  Pfad, AlteDatei, Sicherung, AlterEigenerTitel: string;
  AltesFormat: Boolean;
  I: Integer;
  TempDatei: array[0..MAX_PATH - 1] of Char;
begin
  Pfad := IncludeTrailingPathDelimiter(Datenverzeichnis);
  AlteDatei := Pfad + EigeneTiteldatei;
  AlterEigenerTitel := '';
  AltesFormat := LeseTiteldatei(AlteDatei, True, AlterEigenerTitel);
  if AltesFormat and (AlterEigenerTitel <> AlterTitel) then
    raise Exception.Create('Die bisherige Titeldatei wurde zwischenzeitlich geaendert.');
  if (NeuerTitel = AlterTitel) and not AltesFormat then Exit;
  FillChar(Datensatz, SizeOf(Datensatz), 0);
  Datensatz := Copy(NeuerTitel, 1, MaxFenstertitelLaenge);
  if GetTempFileName(PChar(Pfad), 'ahn', 0, TempDatei) = 0 then RaiseLastOSError;
  try
    Datei := TFileStream.Create(TempDatei, fmOpenWrite or fmShareExclusive);
    try
      Datei.WriteBuffer(Datensatz, SizeOf(Datensatz));
    finally
      Datei.Free;
    end;
    if not MoveFileEx(TempDatei, PChar(Pfad + 'par.cfg'),
      MOVEFILE_REPLACE_EXISTING or MOVEFILE_WRITE_THROUGH) then RaiseLastOSError;
  finally
    Windows.DeleteFile(TempDatei);
  end;
  if AltesFormat then
  begin
    I := 0;
    repeat
      Sicherung := AlteDatei + '.bak';
      if I > 0 then Sicherung := Sicherung + IntToStr(I);
      if MoveFile(PChar(AlteDatei), PChar(Sicherung)) then Exit;
      if (GetLastError <> ERROR_ALREADY_EXISTS) and
         (GetLastError <> ERROR_FILE_EXISTS) then RaiseLastOSError;
      Inc(I);
    until False;
  end;
end;

end.
