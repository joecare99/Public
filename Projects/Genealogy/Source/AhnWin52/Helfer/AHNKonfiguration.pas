unit AHNKonfiguration;

{-------------------------------------------------------------------------------
  AHNKonfiguration - Programmeinstellungen (Tabellen-Leerlauf).
-------------------------------------------------------------------------------}

{$mode objfpc}{$H+}

interface

uses
  SysUtils;

function ProgrammIniDatei: string;
procedure LadeTabellenLeerlaufKonfiguration(const IniDatei: string);
function TabellenLeerlaufAktiv: Boolean;

implementation

uses
  IniFiles;

var
  gTabellenLeerlaufAktiv: Boolean = True;

function ProgrammIniDatei: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'AHNWIN51.ini';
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

end.
