unit AHNFaecherQuelle;

interface

type
  TFaecherPerson = record
    Nummer, Vater, Mutter: Integer;
    Name, Vornamen, Geburtsjahr, Sterbejahr: AnsiString;
  end;

  TFaecherQuelle = class
  public
    procedure Oeffne; virtual; abstract;
    function LesePerson(ANummer: Integer;
      out APerson: TFaecherPerson): Boolean; virtual; abstract;
  end;

implementation

end.
