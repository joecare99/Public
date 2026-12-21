unit AHNOFBOrte;

interface

type
  TOFBOrtLesen = function(const AOrt: AnsiString; out AAbkuerzung: AnsiString;
    out ADatensatz: Integer): Boolean of object;

procedure ErgaenzeOFBOrt(AOrt: AnsiString; var AText, AErgebnis: AnsiString;
  ALesen: TOFBOrtLesen);
function OFBOrtsregisterZeile(const AAbkuerzung, AOrt: AnsiString): AnsiString;

implementation

uses SysUtils, AHNHelpers, AHNImportExportFormatStrings;

function OFBOrtsregisterZeile(const AAbkuerzung, AOrt: AnsiString): AnsiString;
begin
  Result := AAbkuerzung + IEOFBOrtsabkuerzungTrenner + AOrt;
end;

procedure ErgaenzeOFBOrt(AOrt: AnsiString; var AText, AErgebnis: AnsiString;
  ALesen: TOFBOrtLesen);
var
  Abkuerzung: AnsiString;
  Datensatz: Integer;
begin
  AErgebnis := '';
  if Trim(AOrt) = '' then Exit;
  if ALesen(AOrt, Abkuerzung, Datensatz) then
  begin
    if Trim(Abkuerzung) = '' then
      AText := AText + ' ' + AOrt
    else
    begin
      AText := AText + ' ' + Trim(Abkuerzung);
      AErgebnis := Zahl6(Datensatz) + '*';
    end;
  end;
end;

end.
