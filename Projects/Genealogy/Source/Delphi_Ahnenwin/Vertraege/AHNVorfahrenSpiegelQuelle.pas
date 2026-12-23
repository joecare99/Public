unit AHNVorfahrenSpiegelQuelle;

interface

type
  TPersonRec = array[0..531] of Byte;
  TPersonRecs = array[0..79999] of TPersonRec;
  TSpiegelPerson = record
    Nummer, Vater, Mutter: Integer;
    Geschlecht, ID, Religion: AnsiString;
  end;
  TSpiegelVerbindung = record
    Art, SaTag, SaMonat, SaJahr, SaOrt, HTag, HMonat, HJahr, HOrt: AnsiString;
  end;
  TVorfahrenSpiegelQuelle = class
  public
    procedure Oeffne(ANummer: Integer); virtual; abstract;
    function LesePerson(ANummer: Integer): TSpiegelPerson; virtual; abstract;
    function LeseVerbindung(ANummer, APartner: Integer;
      out AVerbindung: TSpiegelVerbindung): Boolean; virtual; abstract;
    procedure Positioniere(ANummer: Integer); virtual; abstract;
  end;

implementation

end.
