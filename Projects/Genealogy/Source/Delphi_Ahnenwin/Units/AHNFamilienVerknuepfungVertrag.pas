unit AHNFamilienVerknuepfungVertrag;

interface

type
  TFamilienVerknuepfung = (fvKeine, fvVater, fvMutter, fvKind, fvPartner);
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

implementation

end.
