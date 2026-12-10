unit AHNAdresseVM;

{-------------------------------------------------------------------------------
  W3 continuation (2026-12-10): pure preparation for the "Adresse" tab.

  TForm1.TabSheet8Enter only built the caption of Label78. The rule is moved
  here unchanged: 'Adresse von: ' plus the upper-cased surname and the given
  name. UpperCase of SysUtils is intentional (the original did not use the
  umlaut-aware ucase helper here). No Controls, Forms or BDE references.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNViewModel;

type
  TAdresseViewModel = class(TViewModelBase)
  public
    class function Titel(const AName, AVorname: AnsiString): AnsiString; static;
  end;

implementation

class function TAdresseViewModel.Titel(const AName,
  AVorname: AnsiString): AnsiString;
begin
  Result := 'Adresse von: ' + UpperCase(AName) + ' ' + AVorname;
end;

end.
