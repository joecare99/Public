unit AHNOFBLebenslinienVM;

interface

procedure ErzeugeOFBPersonenlinie(ALine: AnsiString; ANr: Integer;
  var AErgebnis: AnsiString);

implementation

uses AHNGlobals, AHNDatenmodul, AHNOFBLebenslinien, AHNOFBLebensvertrag;

procedure ErzeugeOFBPersonenlinie(ALine: AnsiString; ANr: Integer;
  var AErgebnis: AnsiString);
var
  Optionen: TOFBLebensOptionen;
begin
  Optionen.MitVorname := gIntWert2414 = 1;
  Optionen.MitGeburtsjahr := gIntWert2415 = 1;
  Optionen.MitReligion := gIntWert2410 = 1;
  Optionen.MitBeruf := gIntWert245 = 1;
  Optionen.MitOrten := gIntWert2413 = 1;
  Optionen.MitTaufpaten := gIntWert249 = 1;
  ErzeugeOFBLebenslinien(ALine, ANr, Optionen, gStrWert162, gStrWert163,
    gStrWert3, gStrTextWert36, gStrTextWert39, AErgebnis,
    DataModule2.BereiteOFBLebensPersonenVor, DataModule2.LeseOFBLebensPerson,
    DataModule2.LeseOFBVerweis, DataModule2.LeseOFBOrt);
end;

end.
