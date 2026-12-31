unit AHNVerwandtschaftsPruefDienst;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses AHNDatenmodul;

function SindBlutsverwandt(ADaten: TDataModule2;
  AErste, AZweite: Integer): Boolean;

implementation

uses SysUtils, AHNVerwandtschaftsPruefung, AHNVerwandtschaftsQuelle;

function SindBlutsverwandt(ADaten: TDataModule2;
  AErste, AZweite: Integer): Boolean;
var
  Quelle: TAHW52VerwandtschaftsQuelle;
begin
  if ADaten = nil then
    raise EArgumentNilException.Create('ADaten');
  Quelle := TAHW52VerwandtschaftsQuelle.Create(
    ADaten.LadeVerwandtschaftsPersonen,
    ADaten.LadeVerwandtschaftsEhen);
  try
    Result := HabenGemeinsameVorfahren(Quelle, AErste, AZweite);
  finally
    Quelle.Free;
  end;
end;

end.
