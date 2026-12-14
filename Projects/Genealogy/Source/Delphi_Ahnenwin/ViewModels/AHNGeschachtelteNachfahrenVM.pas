unit AHNGeschachtelteNachfahrenVM;

interface

uses AHNGeschachtelteNachfahrenDienst;

type
  TGeschachtelteNachfahrenViewModel = class
  private
    FDienst: TGeschachtelteNachfahrenDienst;
  public
    constructor Create(ADienst: TGeschachtelteNachfahrenDienst);
    function BefehlAusfuehren: TGeschachtelteNachfahrenErgebnis;
  end;

implementation

uses SysUtils;

constructor TGeschachtelteNachfahrenViewModel.Create(
  ADienst: TGeschachtelteNachfahrenDienst);
begin
  inherited Create;
  if ADienst = nil then
    raise Exception.Create('Der Dienst der geschachtelten Nachfahrenliste muss vorhanden sein.');
  FDienst := ADienst;
end;

function TGeschachtelteNachfahrenViewModel.BefehlAusfuehren:
  TGeschachtelteNachfahrenErgebnis;
begin
  Result := FDienst.Ausfuehren;
end;

end.
