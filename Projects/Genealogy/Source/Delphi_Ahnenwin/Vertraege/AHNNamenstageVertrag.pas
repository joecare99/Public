unit AHNNamenstageVertrag;

interface

type
  TNamenstag = record
    Name, Tag, Monat: string;
  end;
  TNamenstageVorbereiten = function: Integer of object;
  TNamenstagLesen = function(ANummer: Integer): TNamenstag of object;

implementation

end.
