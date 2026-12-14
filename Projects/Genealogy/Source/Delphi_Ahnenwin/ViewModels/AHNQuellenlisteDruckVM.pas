unit AHNQuellenlisteDruckVM;

interface

uses AHNQuellenlisteDruckDienst;

type
  TQuellenlisteDruckViewModel = class
  private
    FDienst: TQuellenlisteDruckDienst;
  public
    constructor Create(ADienst: TQuellenlisteDruckDienst);
    function Druckbefehl: TQuellenlisteDruckErgebnis;
  end;

implementation

uses SysUtils;

constructor TQuellenlisteDruckViewModel.Create(
  ADienst: TQuellenlisteDruckDienst);
begin
  inherited Create;
  if ADienst = nil then
    raise Exception.Create('Der Druckdienst der Quellenliste fehlt.');
  FDienst := ADienst;
end;

function TQuellenlisteDruckViewModel.Druckbefehl:
  TQuellenlisteDruckErgebnis;
begin
  Result := FDienst.Ausfuehren;
end;

end.
