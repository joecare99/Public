unit AHNGrafikKomposition;

interface

uses AHNGrafikDatenQuelle;

function ErzeugeGrafikDatenAusGlobalemDatenmodul: TGrafikDatenQuelle;

implementation

uses AHNDatenmodul, AHNGrafikQuellenDaten;

function ErzeugeGrafikDatenAusGlobalemDatenmodul: TGrafikDatenQuelle;
begin
  Result := TBDEGrafikDatenQuelle.Create(DataModule2);
end;

end.
