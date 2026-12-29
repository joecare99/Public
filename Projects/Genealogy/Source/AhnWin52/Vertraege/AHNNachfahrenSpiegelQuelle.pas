unit AHNNachfahrenSpiegelQuelle;

interface

uses AHNGrafikPersonenQuelle, AHNNachfahrenGrafikQuelle;

type
  TNachfNode = record
    Nummer, Row, Col, Ref1, Ref2, Flag1, Flag2, Order, F20, F24, Flag3: Integer;
    Geschlecht, Verbindungstext: AnsiString;
  end;
  TNachfNodes = array[0..9999] of TNachfNode;
  PNachfNode = ^TNachfNode;
  TNachfSpiegelVerbindung = record
    Partner: Integer;
    Ereignis: TGrafikVerbindungStammdaten;
  end;
  TNachfSpiegelVerbindungen = array of TNachfSpiegelVerbindung;
  TNachfahrenSpiegelQuelle = class
  public
    procedure Oeffne(ANummer: Integer); virtual; abstract;
    function LesePerson(ANummer: Integer): TGrafikPersonStammdaten; virtual; abstract;
    function LeseVerbindungen(ANummer: Integer): TNachfSpiegelVerbindungen; virtual; abstract;
    function LeseKinder(ANummer: Integer;
      const AGeschlecht: AnsiString): TGrafikKinder; virtual; abstract;
    procedure Schliesse(ANummer: Integer); virtual; abstract;
  end;

implementation

end.
