unit AHNAdressenVertrag;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

type
  TAdressenExportPerson = record
    Geschlecht, Vornamen, Name, Adresse1, Adresse2, PLZ, Ort, Zusatz: AnsiString;
  end;
  TAdressenExportEmpfaenger = procedure(const APerson: TAdressenExportPerson) of object;
  TAdressenExportFortschritt = procedure(ASatz: Integer) of object;

implementation

end.
