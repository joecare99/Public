unit AHNVerwandtschaftsPruefDienst;

interface

uses AHNDatenmodul;

function SindBlutsverwandt(ADaten: TDataModule2;
  AErste, AZweite: Integer): Boolean;

implementation

uses AHNVerwandtschaftsPruefung, AHNVerwandtschaftsQuelle;

function SindBlutsverwandt(ADaten: TDataModule2;
  AErste, AZweite: Integer): Boolean;
var
  Quelle: TBDEVerwandtschaftsQuelle;
begin
  Quelle := TBDEVerwandtschaftsQuelle.Create(ADaten);
  try
    Result := HabenGemeinsameVorfahren(Quelle, AErste, AZweite);
  finally
    Quelle.Free;
  end;
end;

end.
