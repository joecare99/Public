unit AHNGedcomExportDienst;

interface

uses AHNDatenmodul;

type
  PGedcomQuellenliste = ^AnsiString;

procedure SchreibeGefundenenGedcomQuellenverweis(ADaten: TDataModule2;
  var ADatei: TextFile; const ATitel: AnsiString; APerson: Boolean;
  AQuellenliste: PGedcomQuellenliste);
procedure SchreibeGedcomEreignisOrtMitVerweis(ADaten: TDataModule2;
  var ADatei: TextFile; const AOrt: AnsiString; var AOrtsliste: AnsiString;
  AUtf8: Boolean);
procedure SchreibeGedcomGefundenenEreignisOrt(ADaten: TDataModule2;
  var ADatei: TextFile; const AOrt: AnsiString; var AOrtsliste: AnsiString;
  AUtf8: Boolean);

implementation

uses SysUtils, AHNHelpers, AHNGedcomExportSchreiber;

procedure SchreibeGefundenenGedcomQuellenverweis(ADaten: TDataModule2;
  var ADatei: TextFile; const ATitel: AnsiString; APerson: Boolean;
  AQuellenliste: PGedcomQuellenliste);
var
  Nummer: Integer;
begin
  if ADaten.SucheGedcomQuellentitel(ATitel, Nummer) then
  begin
    SchreibeGedcomQuellenverweis(ADatei, Nummer, APerson);
    if AQuellenliste <> nil then
      AQuellenliste^ := AQuellenliste^ + Zahl6(Nummer) + '*';
  end;
end;

procedure SchreibeGedcomGefundenenEreignisOrt(ADaten: TDataModule2;
  var ADatei: TextFile; const AOrt: AnsiString; var AOrtsliste: AnsiString;
  AUtf8: Boolean);
begin
  if Trim(AOrt) = '' then Exit;
  if ADaten.SucheGedcomEreignisOrt(AOrt) then
  begin
    SchreibeGedcomEreignisOrt(ADatei, AOrt, ADaten.LeseGedcomEreignisOrt, AUtf8);
    SchreibeGedcomEreignisOrtVerweis(ADatei, ADaten.GedcomEreignisOrtSatznummer,
      AOrtsliste);
  end;
end;

procedure SchreibeGedcomEreignisOrtMitVerweis(ADaten: TDataModule2;
  var ADatei: TextFile; const AOrt: AnsiString; var AOrtsliste: AnsiString;
  AUtf8: Boolean);
begin
  if Trim(AOrt) = '' then Exit;
  ADaten.SucheGedcomEreignisOrt(AOrt);
  SchreibeGedcomEreignisOrt(ADatei, AOrt, ADaten.LeseGedcomEreignisOrt, AUtf8);
  if ADaten.SucheGedcomEreignisOrt(AOrt) then
    SchreibeGedcomEreignisOrtVerweis(ADatei, ADaten.GedcomEreignisOrtSatznummer,
      AOrtsliste);
end;

end.
