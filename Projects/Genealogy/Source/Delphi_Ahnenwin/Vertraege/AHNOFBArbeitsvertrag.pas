unit AHNOFBArbeitsvertrag;

interface

type
  TOFBSortierPerson = record
    Vornamen, Gebjahr, Gebmonat, Gebtag: AnsiString;
    Taufjahr, Taufmonat, Tauftag: AnsiString;
  end;
  TOFBSortierEhe = record
    Sajahr, Samonat, Satag, Hjahr, Hmonat, Htag: AnsiString;
  end;
  TOFBPersonSortieren = function(const APerson: TOFBSortierPerson;
    ANachVornamen, ANachGeburt, ANurVornamen: Boolean;
    out AWert: AnsiString): Boolean;
  TOFBEheSortieren = function(const AEhe: TOFBSortierEhe;
    AWeiblich: Boolean; out AWert: AnsiString): Boolean;
  TOFBHeimatLesen = function(const AKommentar: AnsiString;
    out AWert: AnsiString): Boolean;
  TOFBArbeitsregeln = record
    PersonSortieren: TOFBPersonSortieren;
    EheSortieren: TOFBEheSortieren;
    HeimatLesen: TOFBHeimatLesen;
  end;

implementation

end.
