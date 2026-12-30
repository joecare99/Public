unit AHNFokoDaten;

{$mode objfpc}{$H+}

interface

type
  TFokoSortierung = (fsUnveraendert, fsName, fsOrt);
  TFokoExportzeile = record
    Name, Bekenntnis, Staat, PLZ, Ort, Territorium, MK, Von, Bis: string;
  end;
  TFokoExportempfaenger = procedure(const AZeile: TFokoExportzeile) of object;

implementation

end.
