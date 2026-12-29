unit AHNOrtslisteDruckVM;

{$mode objfpc}{$H+}

interface

uses AHNOrtslisteDruckDienst;

type
  TOrtslistenDruckViewModel = class
  private
    FDienst: TOrtslistenDruckDienst;
  public
    constructor Create(ADienst: TOrtslistenDruckDienst);
    function Druckbefehl(AArt: TOrtslistenArt;
      const AAusgewaehlterName: string): TOrtslistenDruckErgebnis;
  end;

implementation

uses SysUtils;

constructor TOrtslistenDruckViewModel.Create(ADienst: TOrtslistenDruckDienst);
begin
  inherited Create;
  if ADienst = nil then
    raise Exception.Create('Der Druckdienst der Ortsliste fehlt.');
  FDienst := ADienst;
end;

function TOrtslistenDruckViewModel.Druckbefehl(
  AArt: TOrtslistenArt;
  const AAusgewaehlterName: string): TOrtslistenDruckErgebnis;
begin
  Result := FDienst.Ausfuehren(AArt, AAusgewaehlterName);
end;

end.
