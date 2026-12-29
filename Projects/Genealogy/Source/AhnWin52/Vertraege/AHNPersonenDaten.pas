unit AHNPersonenDaten;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

type
  TTaufortLesen = function: string of object;
  TTaufortKorrektur = function(ALesen: TTaufortLesen;
    out ANeuerOrt: string): Boolean;

  { Empfaenger fuer die Suche nach nicht verknuepften Beziehungen. }
  TBeziehungsPersonEmpfaenger = procedure(ANummer: Integer;
    const AName, AVornamen: string) of object;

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
