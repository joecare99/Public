unit AHNSpitzbasisVertrag;

interface

type
  TSpitzbasisArt = (sbaAlleSpitzenAhnen, sbaProbandenSpitzenAhnen,
    sbaBasisAhnen);

  TSpitzbasisWert = (sbGebjahr, sbGebort, sbGebtag, sbGebmonat,
    sbTaufjahr, sbTaufort, sbTauftag, sbTaufmonat,
    sbStjahr, sbStort, sbSttag, sbStmonat,
    sbBegjahr, sbBegort, sbBegtag, sbBegmonat, sbName, sbVornamen);
  TSpitzbasisWertLesen = function(AWert: TSpitzbasisWert): string of object;
  TSpitzbasisTextLesen = function: string of object;
  TSpitzbasisTextSchreiben = procedure(const AText: string) of object;
  TSpitzbasisLebensdatenZugriff = record
    LeseWert: TSpitzbasisWertLesen;
    LeseText: TSpitzbasisTextLesen;
    SchreibeText: TSpitzbasisTextSchreiben;
  end;
  TSpitzbasisLebensdatenFormatieren = procedure(
    const AZugriff: TSpitzbasisLebensdatenZugriff);
  TSpitzbasisNummerLesen = function: Integer of object;
  TSpitzbasisKekLesen = function: Double of object;
  TSpitzbasisKopfZugriff = record
    LeseWert: TSpitzbasisWertLesen;
    LeseNummer: TSpitzbasisNummerLesen;
    LeseKek: TSpitzbasisKekLesen;
    SchreibeNummer: TSpitzbasisTextSchreiben;
    SchreibeText: TSpitzbasisTextSchreiben;
  end;
  TSpitzbasisHinweisArt = (sbhVerbindung, sbhNachfahren);
  TSpitzbasisHinweisFormatieren = function(AArt: TSpitzbasisHinweisArt;
    const AVerbindung: string): string;
  TSpitzbasisKopfFormatieren = procedure(const AZugriff: TSpitzbasisKopfZugriff;
    AProbandenAhnen: Boolean; const AHinweis: string);
  TSpitzbasisFormatierung = record
    Hinweis: TSpitzbasisHinweisFormatieren;
    Kopf: TSpitzbasisKopfFormatieren;
    Lebensdaten: TSpitzbasisLebensdatenFormatieren;
  end;
  TSpitzbasisAuswahlZugriff = record
    LeseWert: TSpitzbasisWertLesen;
    LeseVater: TSpitzbasisNummerLesen;
    LeseMutter: TSpitzbasisNummerLesen;
  end;
  TSpitzbasisAuswahlRegel = function(
    const AZugriff: TSpitzbasisAuswahlZugriff): Boolean;
  TSpitzbasisAuswahlRegeln = record
    SpitzenAhn: TSpitzbasisAuswahlRegel;
    BasisAlter: TSpitzbasisAuswahlRegel;
  end;

  ISpitzbasisFortschritt = interface
    ['{A9FDC315-6A2B-48F0-B89E-348BB75D95B2}']
    procedure Fortschritt(AAktuell, AGesamt: Integer);
  end;

  ISpitzbasisDaten = interface
    ['{DFBB40D3-E976-4FA3-A7F7-091B9297B804}']
    function PersonenAnzahl: Integer;
    function ProbandHatEltern: Boolean;
    function Jahresfilter: Integer;
    procedure BereiteScanVor(AArt: TSpitzbasisArt; AJahresfilter: Integer;
      out AGesamt: Integer);
    procedure Scanne(AArt: TSpitzbasisArt; AGesamt: Integer;
      const AFortschritt: ISpitzbasisFortschritt);
    procedure StelleScanIndizesZurueck;
    procedure SchliesseScan(AScanErfolgreich: Boolean);
    procedure OeffneBerichtsdaten(AArt: TSpitzbasisArt);
  end;

  ISpitzbasisAnsicht = interface(ISpitzbasisFortschritt)
    ['{D0F0965F-9F54-4EE0-AC55-63BE0B148C02}']
    procedure SpeicherePerson;
    procedure ZeigeKeineDaten;
    procedure ZeigeKeineVorfahren;
    procedure SetzeProbandenModus;
    function ErmittleProbandenVorfahren: Boolean;
    procedure BereiteListenKontextVor(AArt: TSpitzbasisArt);
    procedure BereiteFortschrittVor(AArt: TSpitzbasisArt);
    procedure SchliesseFortschritt;
    procedure ZeigeJahresfilter;
    procedure BereiteBerichtVor(AArt: TSpitzbasisArt);
    procedure FinalisiereBericht;
  end;

implementation

end.
