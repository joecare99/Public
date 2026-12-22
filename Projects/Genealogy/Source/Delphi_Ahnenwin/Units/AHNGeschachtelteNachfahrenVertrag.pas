unit AHNGeschachtelteNachfahrenVertrag;

interface

uses Classes;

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

  IGeschachtelteNachfahrenDaten = interface
    ['{E3E9AE91-7CC8-4203-9B08-3D994D487C3D}']
    function PersonenAnzahl: Integer;
    function StartNummer: Integer;
    function StartGeschlecht: string;
    function Jahresfilter: Integer;
    procedure BereiteJahresfilterVor(AJahr: Integer);
    procedure ErzeugeListe(AStartNummer: Integer; const AGeschlecht: string;
      AZeilen: TStrings; out ATitel, AUntertitel: string);
  end;

  IGeschachtelteNachfahrenAnsicht = interface
    ['{BDB8C42A-5D0A-40ED-8C74-2F742E66158D}']
    procedure BereiteListenKontextVor;
    procedure SpeicherePerson;
    procedure ZeigeKeineDaten;
    procedure PruefePersonenregister;
    function HatAusgewaehltePerson: Boolean;
    procedure ZeigeLeereAuswahl;
    procedure ZeigeJahresfilter;
    procedure BereiteBerichtVor(const ATitel, AUntertitel: string;
      AZeilen: TStrings);
    procedure FinalisiereBericht(const AUntertitel: string);
  end;

implementation

end.
