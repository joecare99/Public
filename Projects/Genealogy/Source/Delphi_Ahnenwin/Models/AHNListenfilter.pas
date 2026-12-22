unit AHNListenfilter;

interface

type
  TListenfilter = class
  private
    FFilter: string;
    FGenau: Boolean;
  public
    constructor Create(const AFilter: string; AGenau: Boolean);
    function Passt(const AWert: string): Boolean;
  end;

implementation

uses AHNHelpers;

constructor TListenfilter.Create(const AFilter: string; AGenau: Boolean);
begin
  inherited Create;
  FFilter := AFilter;
  FGenau := AGenau;
end;

function TListenfilter.Passt(const AWert: string): Boolean;
begin
  Result := Pos(UmlautObercase(AWert), FFilter) > 0;
  if FGenau then Result := FFilter = AWert;
end;

end.
