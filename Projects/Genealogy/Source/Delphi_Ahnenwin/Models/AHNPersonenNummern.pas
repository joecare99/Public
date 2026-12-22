unit AHNPersonenNummern;

interface

uses AHNPersonenDaten;

function DetailsNummernvergabe(AHatReserve: Boolean;
  AReservierteNummer: Integer): TPersonennummerVergabe;
function EintragNummernvergabe(AHatReserve: Boolean;
  AReservierteNummer: Integer): TPersonennummerVergabe;

var
  gIntWert16: Integer;
  gIntWert18: Integer;
  gIntWert120: Integer;

implementation

function DetailsNummernvergabe(AHatReserve: Boolean;
  AReservierteNummer: Integer): TPersonennummerVergabe;
begin
  if not AHatReserve then Result := pnvKeine
  else if AReservierteNummer > 0 then Result := pnvReserve
  else Result := pnvNeu;
end;

function EintragNummernvergabe(AHatReserve: Boolean;
  AReservierteNummer: Integer): TPersonennummerVergabe;
begin
  if not AHatReserve then Result := pnvNeu
  else if AReservierteNummer > 0 then Result := pnvReserve
  else Result := pnvKeine;
end;

end.
