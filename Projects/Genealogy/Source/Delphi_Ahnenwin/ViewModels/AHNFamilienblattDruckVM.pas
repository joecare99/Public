unit AHNFamilienblattDruckVM;

interface

uses AHNFamilienblattDruckDienst;

type
  TFamilienblattDruckViewModel = class
  private
    FDienst: TFamilienblattDruckDienst;
  public
    constructor Create(ADienst: TFamilienblattDruckDienst);
    function Druckbefehl: TFamilienblattDruckErgebnis;
  end;

implementation

uses SysUtils;

constructor TFamilienblattDruckViewModel.Create(
  ADienst: TFamilienblattDruckDienst);
begin
  inherited Create;
  if ADienst = nil then
    raise Exception.Create('Der Familienblatt-Druckdienst fehlt.');
  FDienst := ADienst;
end;

function TFamilienblattDruckViewModel.Druckbefehl:
  TFamilienblattDruckErgebnis;
begin
  Result := FDienst.Ausfuehren;
end;

end.
