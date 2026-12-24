unit AHNKonfiguration;

{-------------------------------------------------------------------------------
  AHNKonfiguration - Fenstertitel getrennt von der Originalkonfiguration.
  par.cfg wird ausschliesslich als Pascal-String[50] gelesen.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils;

const
  EigeneTiteldatei = 'AHNWIN51.rekonstruktion.cfg';
  MaxFenstertitelLaenge = 50;

function LadeFenstertitel(const Datenverzeichnis, TitelStandard: string): string;
procedure SpeichereFenstertitelBeiAenderung(const Datenverzeichnis,
  AlterTitel, NeuerTitel: string);

implementation

uses
  Classes;

type
  TTitelDatensatz = string[MaxFenstertitelLaenge];

const
  AlterTitelMaxLaenge = 32;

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
begin
  if NeuerTitel = AlterTitel then Exit;
  FillChar(Datensatz, SizeOf(Datensatz), 0);
  Datensatz := Copy(NeuerTitel, 1, MaxFenstertitelLaenge);
  Datei := TFileStream.Create(
    IncludeTrailingPathDelimiter(Datenverzeichnis) + EigeneTiteldatei, fmCreate);
  try
    Datei.WriteBuffer(Datensatz, SizeOf(Datensatz));
  finally
    Datei.Free;
  end;
end;

end.
