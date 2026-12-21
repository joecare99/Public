unit AHNGedcomExportDienst;

interface

uses AHNDatenmodul;

procedure SchreibeGedcomEreignisOrtMitVerweis(ADaten: TDataModule2;
  var ADatei: TextFile; const AOrt: AnsiString; var AOrtsliste: AnsiString;
  AUtf8: Boolean);
procedure SchreibeGedcomGefundenenEreignisOrt(ADaten: TDataModule2;
  var ADatei: TextFile; const AOrt: AnsiString; var AOrtsliste: AnsiString;
  AUtf8: Boolean);

implementation

uses SysUtils, AHNGedcomExportSchreiber;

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
