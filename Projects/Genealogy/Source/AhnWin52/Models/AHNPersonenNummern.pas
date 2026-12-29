unit AHNPersonenNummern;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses AHNPersonenDaten, AHNListenFortschrittVertrag;

function DetailsNummernvergabe(AHatReserve: Boolean;
  AReservierteNummer: Integer): TPersonennummerVergabe;
function EintragNummernvergabe(AHatReserve: Boolean;
  AReservierteNummer: Integer): TPersonennummerVergabe;
function BerechneAktualisierteID(Aktion: TIDNummernAktion;
  ALesen: TIDNummernLesen): string;

var
  gIntWert16: Integer;
  gIntWert18: Integer;
  gIntWert120: Integer;

implementation

uses SysUtils;

function BerechneAktualisierteID(Aktion: TIDNummernAktion;
  ALesen: TIDNummernLesen): string;
begin
  Result := '';
  case Aktion of
    inaErsetzen: Result := ALesen(idfNummer);
    inaErgaenzen:
      if Trim(ALesen(idfID)) <> '' then
        Result := ALesen(idfID) + ' ' + ALesen(idfNummer)
      else
        Result := ALesen(idfNummer);
  end;
end;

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
