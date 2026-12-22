unit AHNFamilienVerknuepfungVertrag;

interface

type
  TFamilienVerknuepfung = (fvKeine, fvVater, fvMutter, fvKind, fvPartner);
  TFamilienMenueArt = (fmVater, fmMutter, fmKindBiologisch, fmPartner);
  TDetailsElternrolleLesen = function: TFamilienVerknuepfung of object;
  TElternAbfrage = function(ANummer: Integer;
    out AVater, AMutter: Integer): Boolean of object;
  TFamilienAuswahlPruefen = procedure(AArt: TFamilienVerknuepfung;
    ABezug, ANummer: Integer);
  TFamilienElternfeldLesen = function(AArt: TFamilienVerknuepfung;
    const AGeschlecht: string): string;
  TFamilienElternfeldWaehlen = function(AArt: TFamilienVerknuepfung;
    ABezug, ANummer, AVater, AMutter: Integer;
    const AElternfeld: string): string;
  TFamilienKreisPruefen = function(AElternteil, AKind: Integer;
    AElternAbfrage: TElternAbfrage): Boolean;
  TFamilienVerknuepfungRegeln = record
    PruefeAuswahl: TFamilienAuswahlPruefen;
    Elternfeld: TFamilienElternfeldLesen;
    WaehleElternfeld: TFamilienElternfeldWaehlen;
    FuehrtZuKreis: TFamilienKreisPruefen;
  end;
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
