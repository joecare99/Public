unit AHNGrafikPersonenQuelle;

interface

type
  TGrafikPersonStammdaten = record
    Nummer, Vater, Mutter: Integer;
    ID, Geschlecht: AnsiString;
  end;
  TGrafikVerbindungStammdaten = record
    Art, SaTag, SaMonat, SaJahr, SaOrt, HTag, HMonat, HJahr, HOrt: AnsiString;
  end;

  TGrafikPersonenQuelle = class
  public
    procedure Positioniere(ANummer: Integer); virtual; abstract;
    function Name: AnsiString; virtual; abstract;
    function Vornamen: AnsiString; virtual; abstract;
  end;

implementation

end.
