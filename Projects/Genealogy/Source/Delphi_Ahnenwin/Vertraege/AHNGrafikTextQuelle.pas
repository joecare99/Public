unit AHNGrafikTextQuelle;

interface

uses Classes;

type
  TGrafikTextQuelle = class
  public
    procedure Positioniere(ANummer: Integer); virtual; abstract;
    procedure ErstelleTexte(APartner: Integer; const AModus: AnsiString;
      AReligion, ABeruf, AHausname: Boolean; AZeilen: TStrings); virtual; abstract;
  end;

implementation

end.
