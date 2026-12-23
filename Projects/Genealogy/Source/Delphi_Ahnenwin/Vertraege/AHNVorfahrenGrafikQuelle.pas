unit AHNVorfahrenGrafikQuelle;

interface

type
  TVorfahrenGrafikPerson = record
    Nummer, Vater, Mutter: Integer;
    ID, Geschlecht: AnsiString;
  end;

  TVorfahrenGrafikQuelle = class
  public
    procedure Oeffne; virtual; abstract;
    procedure Positioniere(ANummer: Integer); virtual; abstract;
    function AktuellePerson: TVorfahrenGrafikPerson; virtual; abstract;
    function Bildpfad(ANummer: Integer): AnsiString; virtual; abstract;
  end;

implementation

end.
