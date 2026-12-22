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

implementation

end.
