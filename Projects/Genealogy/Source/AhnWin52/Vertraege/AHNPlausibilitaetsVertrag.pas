unit AHNPlausibilitaetsVertrag;

{$mode objfpc}{$H+}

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
  TPlausGrunddatenPruefen = procedure(ANummer: Integer;
    const ADaten: TPlausibilitaetsGrunddaten; var AAnzahl: Integer;
    AZeile: TPlausibilitaetszeileEmpfaenger);
  TPlausLebensdatenPruefen = procedure(ANummer: Integer;
    const ADaten: TPlausibilitaetsLebensdaten; var AAnzahl: Integer;
    AZeile: TPlausibilitaetszeileEmpfaenger);
  TPlausElternteilPruefen = procedure(ANummer: Integer; AVater: Boolean;
    const ADaten: TPlausibilitaetsElternteil; var AAnzahl: Integer;
    AZeile: TPlausibilitaetszeileEmpfaenger);
  TPlausEhePruefen = procedure(ANummer: Integer;
    const ADaten: TPlausibilitaetsEhe; var AAnzahl: Integer;
    AZeile: TPlausibilitaetszeileEmpfaenger);
  TPlausPartnerPruefen = procedure(ANummer: Integer;
    const AGeschlecht, APartnergeschlecht: string; var AAnzahl: Integer;
    AZeile: TPlausibilitaetszeileEmpfaenger);
  TPlausElterngeburtPruefen = procedure(ANummer, AKindjahr: Integer;
    AVater: Boolean; const AElternjahr: string; var AAnzahl: Integer;
    AZeile: TPlausibilitaetszeileEmpfaenger);
  TPlausMonatszahl = function(const AJahr, AMonat: string): Integer;
  TPlausElternsterbemonatPruefen = procedure(ANummer, AKindmonate,
    AElternmonate: Integer; AVater: Boolean; var AAnzahl: Integer;
    AZeile: TPlausibilitaetszeileEmpfaenger);
  TPlausElternsterbejahrPruefen = procedure(ANummer, AElternjahr: Integer;
    AVater: Boolean; const AKindjahr: string; var AAnzahl: Integer;
    AZeile: TPlausibilitaetszeileEmpfaenger);
  TPlausibilitaetsRegeln = record
    Grunddaten: TPlausGrunddatenPruefen;
    Lebensdaten: TPlausLebensdatenPruefen;
    Elternteil: TPlausElternteilPruefen;
    Ehe: TPlausEhePruefen;
    Partner: TPlausPartnerPruefen;
    Elterngeburt: TPlausElterngeburtPruefen;
    Monatszahl: TPlausMonatszahl;
    Elternsterbemonat: TPlausElternsterbemonatPruefen;
    Elternsterbejahr: TPlausElternsterbejahrPruefen;
  end;

implementation

end.
