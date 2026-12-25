unit AHNAdresseVM;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

type
  TAdresseViewModel = class
  public
    class function Titel(const AName, AVorname: string): string; static;
  end;

implementation

uses
  LazUTF8;

class function TAdresseViewModel.Titel(const AName, AVorname: string): string;
begin
  Result := 'Adresse von: ' + UTF8UpperCase(AName) + ' ' + AVorname;
end;

end.
