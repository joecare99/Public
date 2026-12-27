unit AHNVorfahrenGrafikQuelle;

interface

uses AHNGrafikPersonenQuelle, AHNVerwandtschaftsLayout;

type
  TVorfahrenGrafikQuelle = class
  public
    procedure Oeffne; virtual; abstract;
    procedure Positioniere(ANummer: Integer); virtual; abstract;
    function AktuellePerson: TGrafikPersonStammdaten; virtual; abstract;
    function Bild(ANummer: Integer): IAHNGrafikBild; virtual; abstract;
  end;

implementation

end.
