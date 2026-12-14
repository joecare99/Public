unit AHNPersonenlisteDruckVM;

interface

uses AHNPersonenlisteVertrag, AHNPersonenlisteDruckDienst;

type
  TPersonenlisteDruckViewModel = class
  private
    FDienst: TPersonenlisteDruckDienst;
  public
    constructor Create(ADienst: TPersonenlisteDruckDienst);
    function Druckbefehl(APersonenlistenArt: TPersonenlistenArt): TPersonenlisteDruckErgebnis;
  end;

implementation

uses SysUtils;

constructor TPersonenlisteDruckViewModel.Create(
  ADienst: TPersonenlisteDruckDienst);
begin
  inherited Create;
  if ADienst = nil then
    raise Exception.Create('Der Personenlisten-Druckdienst fehlt.');
  FDienst := ADienst;
end;

function TPersonenlisteDruckViewModel.Druckbefehl(
  APersonenlistenArt: TPersonenlistenArt): TPersonenlisteDruckErgebnis;
begin
  Result := FDienst.Ausfuehren(APersonenlistenArt);
end;

end.
