unit AHNFamilienVerknuepfungVertrag;

{$mode objfpc}{$H+}

interface

type
  TFamilienVerknuepfung = (fvKeine, fvVater, fvMutter, fvKind, fvPartner);
  TFamilienMenueArt = (fmVater, fmMutter, fmKindBiologisch, fmPartner);
  TFamiliennummerierungBeginnen = procedure(AGruppe: Integer) of object;
  TFamiliennummerierungNaechste = function(AGruppe: Integer): string of object;
  TFamilienIndexjahrBerechnen = function(const AGeburtsjahr,
    ATaufjahr: string): string;
  TFamiliennummerierungsRegeln = record
    Beginne: TFamiliennummerierungBeginnen;
    NaechsteNummer: TFamiliennummerierungNaechste;
    Indexjahr: TFamilienIndexjahrBerechnen;
  end;

implementation

end.
