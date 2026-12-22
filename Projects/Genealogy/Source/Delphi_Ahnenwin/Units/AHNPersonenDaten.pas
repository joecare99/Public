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

  TPersonenSuchfeld = (psfName, psfBeruf, psfHausname);
  TPersonenSuchtreffer = record
    Nummer: Integer;
    Name, Vornamen, Gebjahr, Taufjahr, Stjahr: string;
  end;
  TPersonenfeldPruefen = function(const AWert: string): Boolean of object;
  TPersonenSuchtrefferEmpfaenger =
    procedure(const ATreffer: TPersonenSuchtreffer) of object;

  TPartnersucheDaten = record
    Nummer: Integer;
    Name, Vornamen, Gebjahr, Taufjahr, SaJahr, Verbindung, HJahr: string;
  end;
  TPartnersucheEmpfaenger = procedure(const ADaten: TPartnersucheDaten) of object;

implementation

end.
