unit AHNAdresseVM;

interface

type
  TAdresseViewModel = class
  public
    class function Titel(const AName, AVorname: AnsiString): AnsiString; static;
  end;

implementation

uses
  SysUtils;

class function TAdresseViewModel.Titel(const AName, AVorname: AnsiString): AnsiString;
begin
  { 005FD9DC: UpperCase wie im Original; das Leerzeichen bleibt erhalten. }
  Result := 'Adresse von: ' + UpperCase(AName) + ' ' + AVorname;
end;

end.
