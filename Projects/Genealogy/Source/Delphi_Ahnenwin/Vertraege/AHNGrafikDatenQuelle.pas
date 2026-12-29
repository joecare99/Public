unit AHNGrafikDatenQuelle;

interface

uses AHNGrafikTextQuelle, AHNGrafikPersonenQuelle, AHNVorfahrenGrafikQuelle,
  AHNNachfahrenGrafikQuelle, AHNVorfahrenSpiegelQuelle, AHNFaecherQuelle,
  AHNNachfahrenSpiegelQuelle, AHNVerwandtschaftsPruefung;

type
  TGrafikDatenQuelle = class
  public
    procedure BereiteVor(AAngezeigtePerson: Integer); virtual; abstract;
    function AktuellePerson: Integer; virtual; abstract;
    function AktuelleVerwandtschaftsperson: TVerwandtschaftAnzeigePerson; virtual; abstract;
    function SucheVerwandtschaftsperson(ANummer: Integer;
      out APerson: TVerwandtschaftAnzeigePerson): Boolean; virtual; abstract;
    function PersonenAnzahl: Integer; virtual; abstract;
    function SindBlutsverwandt(AErste, AZweite: Integer): Boolean; virtual; abstract;
    function NeueTextQuelle: TGrafikTextQuelle; virtual; abstract;
    function NeuePersonenQuelle: TGrafikPersonenQuelle; virtual; abstract;
    function NeueVorfahrenQuelle(const ADatenpfad: AnsiString): TVorfahrenGrafikQuelle; virtual; abstract;
    function NeueFaecherQuelle: TFaecherQuelle; virtual; abstract;
    function NeueNachfahrenQuelle(const ADatenpfad: AnsiString): TNachfahrenGrafikQuelle; virtual; abstract;
    function NeueVorfahrenSpiegelQuelle: TVorfahrenSpiegelQuelle; virtual; abstract;
    function NeueNachfahrenSpiegelQuelle: TNachfahrenSpiegelQuelle; virtual; abstract;
  end;

implementation

end.
