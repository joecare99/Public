unit AHNPlausibilitaetsVertrag;

interface

type
  TPlausibilitaetsGrunddaten = record
    Name, Vornamen, Geburtsort, Taufort, Sterbeort, Bestattungsort,
      Geschlecht, Rufname: string;
  end;
  TPlausibilitaetsLebensdaten = record
    Lebt, Geburtsjahr, Taufjahr, Sterbejahr, Sterbemonat, Sterbetag,
      Sterbeort, Bestattungsjahr, Bestattungsmonat, Bestattungstag,
      Bestattungsort: string;
  end;
  TPlausibilitaetsElternteil = record
    Verweis, Nummer: Integer;
    Geschlecht: string;
  end;
  TPlausibilitaetsEhe = record
    Geburtsjahr, Taufjahr, Sterbejahr, Bestattungsjahr: string;
    Heiratsort, Standesamtsort, Scheidungsort: string;
    Heiratsjahr, Standesamtsjahr, Scheidungsjahr: string;
  end;
  TPlausibilitaetszeileEmpfaenger = function(ANummer: Integer;
    const AText: string): Integer of object;
  TPlausibilitaetsFortschritt = procedure(ABearbeitet, AGesamt: Integer) of object;

implementation

end.
