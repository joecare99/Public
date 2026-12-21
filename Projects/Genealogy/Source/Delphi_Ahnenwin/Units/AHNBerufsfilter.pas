unit AHNBerufsfilter;

interface

function BerufPasst(const AWert, AFilter: string; AGenau: Boolean): Boolean;

implementation

uses AHNHelpers;

function BerufPasst(const AWert, AFilter: string; AGenau: Boolean): Boolean;
begin
  Result := Pos(UmlautObercase(AWert), AFilter) > 0;
  if AGenau then Result := AFilter = AWert;
end;

end.
