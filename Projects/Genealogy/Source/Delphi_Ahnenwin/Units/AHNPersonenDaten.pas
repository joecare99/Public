unit AHNPersonenDaten;

interface

type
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
