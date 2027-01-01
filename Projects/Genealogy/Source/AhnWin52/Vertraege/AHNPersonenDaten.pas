unit AHNPersonenDaten;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

type
  TTaufortLesen = function: string of object;
  TTaufortKorrektur = function(ALesen: TTaufortLesen;
    out ANeuerOrt: string): Boolean;

  TPersonennummerVergabe = (pnvKeine, pnvReserve, pnvNeu);
  TPersonennummerVergaberegel = function(AHatReserve: Boolean;
    AReservierteNummer: Integer): TPersonennummerVergabe;
  TPersonennummerAktualisieren = procedure(AHatVornamen: Boolean;
    ARegel: TPersonennummerVergaberegel) of object;

  { Empfaenger fuer die Suche nach nicht verknuepften Beziehungen. }
  TBeziehungsPersonEmpfaenger = procedure(ANummer: Integer;
    const AName, AVornamen: string) of object;

  TPartnersucheDaten = record
    Nummer: Integer;
    Name, Vornamen, Familienname, Beruf, Lebensort, Gebort, Stort, Gebjahr,
      Taufjahr, Stjahr, Begjahr, SaJahr, Verbindung, HJahr: string;
  end;
  TPartnersucheEmpfaenger = procedure(const ADaten: TPartnersucheDaten) of object;
  TPartnersucheMannPruefen = function(const ASuche, AName,
    AGeschlecht: string): Boolean;
  TPartnersucheVornamePruefen = function(const ASuche, AVorname: string): Boolean;

  { Unveraenderlicher Wertesatz eines Personenentwurfs. Die Feldnamen
    entsprechen den Spalten der Personentabelle (AWD.DB). }
  TPersonenEntwurfDaten = record
    Vater, Mutter: Integer;
    Name, Vornamen, Geschlecht, Religion, Beruf: string;
    Gebtag, Gebmonat, Gebjahr, Gebort: string;
    Tauftag, Taufmonat, Taufjahr, Taufort, Taufpat, Lebensort: string;
    Sttag, Stmonat, Stjahr, Stort, Todesurs: string;
    Begtag, Begmonat, Begjahr, Begort: string;
    Quelleg, Quellet, Quelles, Quelleb, Quelle: string;
    Lebt, Namex, IDNR, Kistat, Hausname, Rufname, Kommentar: string;
  end;

implementation

end.
