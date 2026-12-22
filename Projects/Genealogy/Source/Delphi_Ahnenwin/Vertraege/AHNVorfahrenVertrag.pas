unit AHNVorfahrenVertrag;

interface

type
  TVorfahrenGenerationsAktion = (vgaWeiter, vgaUeberschrift, vgaEnde);
  TVorfahrenGenerationsRegel = function(AKek: Double; ABasis, AGrenze,
    AGeneration: Integer): TVorfahrenGenerationsAktion;
  TVorfahrenGruppenRegel = function(const AName: string;
    var ALetzterName: string): Boolean;
  TVorfahrentitelDaten = record
    Religion, Geburtsjahr, Sterbejahr: string;
  end;
  TVorfahrenAlphabetDaten = record
    Name, Vornamen: string;
    Gebtag, Gebmonat, Gebjahr, Tauftag, Taufmonat, Taufjahr: string;
    Sttag, Stmonat, Stjahr, Begtag, Begmonat, Begjahr: string;
  end;
  TVorfahrenEheDaten = record
    Verbindung, SaTag, SaMonat, SaJahr, SaOrt, SaTrauzeugen: string;
    HTag, HMonat, HJahr, HOrt, Trauzeugen: string;
    SchTag, SchMonat, SchJahr, SchOrt, Quellentitel: string;
  end;
  TVorfahrenQuelleSuchen = procedure(const ATitel: string) of object;
  TVorfahrenQuelleLesen = function: string of object;
  TVorfahrenQuelleZugriff = record
    Suchen: TVorfahrenQuelleSuchen;
    Lesen: TVorfahrenQuelleLesen;
  end;
  TVorfahrenEheQuelleErmitteln = procedure(const ADaten: TVorfahrenEheDaten;
    AMitQuellen: Boolean; const AZugriff: TVorfahrenQuelleZugriff;
    out AQuellentitel: string);
  TSpitzVorfahrenEheWert = (sveVerbindung, sveSaJahr, sveSaOrt, sveSaTag,
    sveSaMonat, sveQuelle, sveTrauzeugen);
  TSpitzVorfahrenEheWertLesen =
    function(AWert: TSpitzVorfahrenEheWert): AnsiString of object;
  TSpitzVorfahrenEheFormatieren = function(
    ALeseWert: TSpitzVorfahrenEheWertLesen; AMitQuellen,
    AMitTrauzeugen: Boolean; out AText: AnsiString): Boolean;
  TVorfahrenPersonenKopf = record
    Nummer: Integer;
    Kek: Double;
    Name, Vornamen, Religion, Beruf, Hausname, ID,
      Geburtsjahr, Sterbejahr: string;
  end;
  TVorfahrenPersonenOptionen = record
    Grossbuchstaben, Religion, Beruf, Hausname, ID, Datensatznummer: Boolean;
  end;
  TVorfahrenPersonenAnzeige = record
    Kek, Name, Text, Sortierzeile, Untertitel, LetzterTextpuffer: string;
  end;
  TVorfahrenLebensdaten = record
    Gebtag, Gebmonat, Gebjahr, Gebort: string;
    Tauftag, Taufmonat, Taufjahr, Taufort: string;
    Sttag, Stmonat, Stjahr, Stort, Quellet: string;
    Begtag, Begmonat, Begjahr, Begort, Quelleb: string;
    Lebensort, Quelleg: string;
  end;
  TVorfahrenAlphabetZeile = record
    Name, Geburtszusatz, Sterbezusatz, Geburtsjahr, Sterbejahr: string;
    LetzterDatumstext, LetztesDatum: string;
    HatGeburt, HatTod: Boolean;
  end;
  TVorfahrenAlphabetFormat = function(const ADaten: TVorfahrenAlphabetDaten):
    TVorfahrenAlphabetZeile;
  TVorfahrenVorschauFormat = function(const ANummer, AText: string): string;
  TVorfahrenGruppenFormat = function(const AName: AnsiString): AnsiString;
  TVorfahrenDuplikatPruefung = function(ANummer: Integer): Boolean of object;
  TVorfahrenGrenzePruefen = function(AKek: Extended): Boolean of object;
  TVorfahrenElternteilMerken = procedure(ANummer: Integer) of object;
  TVorfahrenLaufFortsetzen = function(AKek: Extended): Boolean of object;
  TVorfahrenGenerationLesen = function(AKek: Extended): Integer of object;
  TVorfahrenPersonenanzahlLesen = function: Integer of object;
  TVorfahrenlaufRegeln = record
    InnerhalbGrenze: TVorfahrenGrenzePruefen;
    MerkeElternteil: TVorfahrenElternteilMerken;
    Weiter: TVorfahrenLaufFortsetzen;
    Generation: TVorfahrenGenerationLesen;
    PersonenAnzahl: TVorfahrenPersonenanzahlLesen;
  end;
  TSpitzVorfahrenLaufnummerLesen = function: Integer of object;
  TSpitzVorfahrenPersonenLesen = function: Integer of object;
  TSpitzVorfahrenGenerationLesen = function: Integer of object;
  TSpitzVorfahrenSuchindexLesen = function: Integer of object;
  TSpitzVorfahrenZeileBeginnen = function(AKekr: Double): Boolean of object;
  TSpitzVorfahrenElternteilReservieren = function(ANummer: Integer): Boolean of object;
  TSpitzVorfahrenElternteilMerken = procedure(ANummer: Integer) of object;
  TSpitzVorfahrenNeueGenerationPruefen = function: Boolean of object;
  TSpitzVorfahrenlaufRegeln = record
    Laufnummer: TSpitzVorfahrenLaufnummerLesen;
    Personen: TSpitzVorfahrenPersonenLesen;
    Generation: TSpitzVorfahrenGenerationLesen;
    Suchindex: TSpitzVorfahrenSuchindexLesen;
    BeginneZeile: TSpitzVorfahrenZeileBeginnen;
    ReserviereElternteil: TSpitzVorfahrenElternteilReservieren;
    MerkeElternteil: TSpitzVorfahrenElternteilMerken;
    NeueHoechsteGeneration: TSpitzVorfahrenNeueGenerationPruefen;
  end;

implementation

end.
