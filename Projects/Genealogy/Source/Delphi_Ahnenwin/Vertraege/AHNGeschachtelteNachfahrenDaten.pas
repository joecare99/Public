unit AHNGeschachtelteNachfahrenDaten;

interface

type
  TGeschachtelteStartperson = record
    Name, Vornamen, Beruf, Religion: string;
    Gebtag, Gebmonat, Gebjahr: string;
    Tauftag, Taufmonat, Taufjahr: string;
    Sttag, Stmonat, Stjahr: string;
  end;
  TGeschachtelteStartpersonFormatieren = procedure(
    const APerson: TGeschachtelteStartperson; out AZeile, ATitel,
    AUntertitel: string);
  TGeschachteltePerson = record
    Name, Vornamen: string;
    Gebtag, Gebmonat, Gebjahr, Gebort: string;
    Tauftag, Taufmonat, Taufjahr, Taufort: string;
    Sttag, Stmonat, Stjahr, Stort: string;
    Begtag, Begmonat, Begjahr, Begort: string;
  end;
  TGeschachteltePersonFormatieren = function(
    const APerson: TGeschachteltePerson; const AEinrueckung, APartnerMarke,
    APartnerDatum: string; APartner: Boolean): string;
  TGeschachteltePartnerDaten = record
    Nummer: Integer;
    Satag, Samonat, Sajahr, Saort: string;
    Htag, Hmonat, Hjahr, Verbindung: string;
  end;
  TPartnerketteErgaenzen = function(const AKette: string;
    const APartner: TGeschachteltePartnerDaten): string;
  TPartnerketteAnzahl = function(const AKette: string): Integer;
  TPartnerketteNummer = function(const AKette: string; AIndex: Integer): Integer;
  TPartnerketteText = function(const AKette: string; AIndex: Integer): string;
  TGeschachtelteEinrueckung = function(AEbene: Integer): string;
  TGeschachtelteFormatRegeln = record
    Ergaenzen: TPartnerketteErgaenzen;
    Anzahl: TPartnerketteAnzahl;
    Nummer: TPartnerketteNummer;
    Marke, Datum: TPartnerketteText;
    Einrueckung, PartnerEinrueckung: TGeschachtelteEinrueckung;
  end;

implementation

end.
