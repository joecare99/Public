unit AHNGedcomExportDienst;

interface

uses AHNDatenmodul;

procedure SchreibeGedcomPersonEreignisOrt(ADaten: TDataModule2;
  var ADatei: TextFile; const AOrt: AnsiString; var AOrtsliste: AnsiString;
  AUtf8: Boolean);

implementation

uses SysUtils, AHNGedcomExportSchreiber;

procedure SchreibeGedcomPersonEreignisOrt(ADaten: TDataModule2;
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
