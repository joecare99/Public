unit AHNFokoDaten;

{$mode objfpc}{$H+}

interface

const
  { Interne Zeilenkennung des FOKO-Editor-Datasets; sie bleibt beim Sortieren
    erhalten und verweist auf die physische Satznummer in FOKO.DBF. }
  FokoRecordNumberField = '__FOKO_RECNO';

type
  TFokoSortierung = (fsUnveraendert, fsName, fsOrt);
  TFokoExportzeile = record
    Name, Bekenntnis, Staat, PLZ, Ort, Territorium, MK, Von, Bis: string;
  end;
  TFokoExportempfaenger = procedure(const AZeile: TFokoExportzeile) of object;

implementation

end.
