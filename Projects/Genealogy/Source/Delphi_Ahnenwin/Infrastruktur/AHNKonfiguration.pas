unit AHNKonfiguration;

{-------------------------------------------------------------------------------
  AHNKonfiguration - Fenstertitel getrennt von der Originalkonfiguration.
  par.cfg wird ausschliesslich gelesen; ihr Format ist nicht verifiziert.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils;

const
  EigeneTiteldatei = 'AHNWIN51.rekonstruktion.cfg';

function LadeFenstertitel(const Datenverzeichnis, TitelStandard: string): string;
procedure SpeichereFenstertitelBeiAenderung(const Datenverzeichnis,
  AlterTitel, NeuerTitel: string);

implementation

uses
  Classes;

type
  TParCfgDatensatz = string[32];

const
  ParCfgDatensatzGroesse = 33;

function LeseTiteldatei(const Dateiname: string; var Titel: string): Boolean;
var
  Datei: TFileStream;
  Datensatz: TParCfgDatensatz;
begin
  Result := False;
  if not FileExists(Dateiname) then Exit;
  Datei := TFileStream.Create(Dateiname, fmOpenRead or fmShareDenyNone);
  try
    if Datei.Size < ParCfgDatensatzGroesse then Exit;
    Datei.ReadBuffer(Datensatz, ParCfgDatensatzGroesse);
    if Ord(Datensatz[0]) > 32 then Exit;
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
  if LeseTiteldatei(Pfad + EigeneTiteldatei, Result) then Exit;
  LeseTiteldatei(Pfad + 'par.cfg', Result);
end;

procedure SpeichereFenstertitelBeiAenderung(const Datenverzeichnis,
  AlterTitel, NeuerTitel: string);
var
  Datei: TFileStream;
  Datensatz: TParCfgDatensatz;
begin
  if NeuerTitel = AlterTitel then Exit;
  FillChar(Datensatz, SizeOf(Datensatz), 0);
  Datensatz := Copy(NeuerTitel, 1, 32);
  Datei := TFileStream.Create(
    IncludeTrailingPathDelimiter(Datenverzeichnis) + EigeneTiteldatei, fmCreate);
  try
    Datei.WriteBuffer(Datensatz, ParCfgDatensatzGroesse);
  finally
    Datei.Free;
  end;
end;

end.
