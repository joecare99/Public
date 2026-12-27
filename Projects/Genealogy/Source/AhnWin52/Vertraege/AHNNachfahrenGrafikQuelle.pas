unit AHNNachfahrenGrafikQuelle;

interface

uses AHNGrafikPersonenQuelle, AHNVerwandtschaftsLayout;

type
  TGrafikKind = record
    Nummer, AndererElternteil: Integer;
  end;
  TGrafikKinder = array of TGrafikKind;
  TGrafikKindListe = array of Integer;

  TNachfahrenGrafikQuelle = class
  public
    function PruefeStart(ANummer, AJahresfilter: Integer): Boolean; virtual; abstract;
    procedure Standardindex; virtual; abstract;
    function Positioniere(ANummer: Integer): Boolean; virtual; abstract;
    function AktuellePerson: TGrafikPersonStammdaten; virtual; abstract;
    function StarteVerbindungen(ANummer: Integer): Boolean; virtual; abstract;
    function VerbindungAktiv(ANummer: Integer): Boolean; virtual; abstract;
    function Partnernummer: Integer; virtual; abstract;
    procedure NaechsteVerbindung; virtual; abstract;
    function KinderZuPartner(ANummer: Integer;
      const APartnerGeschlecht: AnsiString): TGrafikKinder; virtual; abstract;
    function DirekteKinder(ANummer: Integer): TGrafikKindListe; virtual; abstract;
    function Bild(ANummer: Integer): IAHNGrafikBild; virtual; abstract;
  end;

implementation

end.
