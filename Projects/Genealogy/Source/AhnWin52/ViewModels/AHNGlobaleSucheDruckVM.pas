unit AHNGlobaleSucheDruckVM;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses AHNGlobaleSucheDruckDienst;

type
  TGlobaleSucheDruckViewModel = class
  private
    FDienst: TGlobaleSucheDruckDienst;
  public
    constructor Create(ADienst: TGlobaleSucheDruckDienst);
    function Druckbefehl: TGlobaleSucheDruckErgebnis;
  end;

implementation

uses SysUtils;

constructor TGlobaleSucheDruckViewModel.Create(
  ADienst: TGlobaleSucheDruckDienst);
begin
  inherited Create;
  if ADienst = nil then
    raise Exception.Create('Der Druckdienst der globalen Suche fehlt.');
  FDienst := ADienst;
end;

function TGlobaleSucheDruckViewModel.Druckbefehl: TGlobaleSucheDruckErgebnis;
begin
  Result := FDienst.Ausfuehren;
end;

end.
