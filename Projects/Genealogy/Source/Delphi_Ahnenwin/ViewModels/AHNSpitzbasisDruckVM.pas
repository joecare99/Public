unit AHNSpitzbasisDruckVM;

interface

uses AHNSpitzbasisVertrag, AHNSpitzbasisDruckDienst;

type
  TSpitzbasisDruckViewModel = class
  private
    FDienst: TSpitzbasisDruckDienst;
  public
    constructor Create(ADienst: TSpitzbasisDruckDienst);
    function Druckbefehl(AArt: TSpitzbasisArt): TSpitzbasisDruckErgebnis;
  end;

implementation

uses SysUtils;

constructor TSpitzbasisDruckViewModel.Create(
  ADienst: TSpitzbasisDruckDienst);
begin
  inherited Create;
  if ADienst = nil then
    raise Exception.Create('Der Ahnenlisten-Druckdienst fehlt.');
  FDienst := ADienst;
end;

function TSpitzbasisDruckViewModel.Druckbefehl(
  AArt: TSpitzbasisArt): TSpitzbasisDruckErgebnis;
begin
  Result := FDienst.Ausfuehren(AArt);
end;

end.
