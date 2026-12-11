unit AHNKonfiguration;

{-------------------------------------------------------------------------------
  AHNKonfiguration - kompatibles Lesen und Schreiben des festen par.cfg-Titels.

  Das Legacy-Format ist ein 33-Byte-ShortString-Datensatz (string[32]);
  gStrWert15 ist im rekonstruierten Programm dagegen string[50]. Niemals
  SizeOf(gStrWert15) als Dateiformatgroesse verwenden.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils;

function LadeFenstertitel(const Dateiname, TitelStandard: string): string;
procedure SpeichereFenstertitel(const Dateiname, Titel: string);

implementation

uses
  Classes;

type
  TParCfgDatensatz = string[32];

const
  ParCfgDatensatzGroesse = 33;

procedure SpeichereFenstertitel(const Dateiname, Titel: string);
var
  Datei: TFileStream;
  Datensatz: TParCfgDatensatz;
begin
  FillChar(Datensatz, SizeOf(Datensatz), 0);
  Datensatz := Copy(Titel, 1, 32);
  Datei := TFileStream.Create(Dateiname, fmCreate);
  try
    Datei.WriteBuffer(Datensatz, ParCfgDatensatzGroesse);
  finally
    Datei.Free;
  end;
end;

function LadeFenstertitel(const Dateiname, TitelStandard: string): string;
var
  Datei: TFileStream;
  Datensatz: TParCfgDatensatz;
begin
  Result := TitelStandard;
  if not FileExists(Dateiname) then
  begin
    SpeichereFenstertitel(Dateiname, Result);
    Exit;
  end;

  Datei := TFileStream.Create(Dateiname, fmOpenRead or fmShareDenyNone);
  try
    if Datei.Size < ParCfgDatensatzGroesse then
      Exit;
    Datei.ReadBuffer(Datensatz, ParCfgDatensatzGroesse);
    { A valid legacy title is limited to 32 characters. Reject a malformed
      length byte rather than reading beyond the 33-byte record. }
    if Ord(Datensatz[0]) <= 32 then
      Result := Datensatz;
  finally
    Datei.Free;
  end;
end;

end.
