unit AHNVorfahrenGrafikQuelle;

interface

uses AHNGrafikPersonenQuelle;

type
  TVorfahrenGrafikQuelle = class
  public
    procedure Oeffne; virtual; abstract;
    procedure Positioniere(ANummer: Integer); virtual; abstract;
    function AktuellePerson: TGrafikPersonStammdaten; virtual; abstract;
    function Bildpfad(ANummer: Integer): AnsiString; virtual; abstract;
  end;

implementation

end.
