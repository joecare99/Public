unit AHNRegisterModell;

interface

type
  TRegisterAktion = (raIgnorieren, raAnhaengen, raNeu, raNurNameMerken);

function RegisterEintrag(const AEingabe, AVorigerName: AnsiString;
  ANamensregister: Boolean; out AName, AZusatz: AnsiString): TRegisterAktion;

implementation

uses SysUtils, AHNImportExportFormatStrings;

function RegisterEintrag(const AEingabe, AVorigerName: AnsiString;
  ANamensregister: Boolean; out AName, AZusatz: AnsiString): TRegisterAktion;
begin
  AName := Copy(AEingabe, 1, Pos(IERegisterTrenner, AEingabe) - 1);
  AZusatz := Trim(Copy(AEingabe, Pos(IERegisterTrenner, AEingabe) + 1,
    Length(AEingabe)));
  if (Trim(AName) = '') or (ANamensregister and (AName = IERegisterUnbekannt)) then
    Result := raIgnorieren
  else if AName = AVorigerName then
    Result := raAnhaengen
  else if ANamensregister and (AZusatz = '') then
    Result := raNurNameMerken
  else
    Result := raNeu;
end;

end.
