unit AHNPersonenlisteDruckVM;

interface

uses AHNPersonenlisteVertrag, AHNPersonenlisteDruckDienst;

function PersonenlistenOptionenText(const AWerte: TPersonenlistenOptionswerte;
  AOptionen: TPersonenlistenOptionen): string;

type
  TPersonenlisteDruckViewModel = class
  private
    FDienst: TPersonenlisteDruckDienst;
  public
    constructor Create(ADienst: TPersonenlisteDruckDienst);
    function Druckbefehl(APersonenlistenArt: TPersonenlistenArt): TPersonenlisteDruckErgebnis;
  end;

implementation

uses SysUtils, AHNPersonenlisteUIStrings;

function PersonenlistenOptionenText(const AWerte: TPersonenlistenOptionswerte;
  AOptionen: TPersonenlistenOptionen): string;
begin
  Result := '';
  if ploGeburtsjahr in AOptionen then
    Result := Result + PersonenlisteGeburt + AWerte[ploGeburtsjahr];
  if ploGeburtsort in AOptionen then
    Result := Result + ' ' + Trim(AWerte[ploGeburtsort]);
  if ploTaufjahr in AOptionen then
    Result := Result + PersonenlisteTaufe + AWerte[ploTaufjahr];
  if ploTaufort in AOptionen then
    Result := Result + ' ' + AWerte[ploTaufort];
  if ploSterbejahr in AOptionen then
    Result := Result + PersonenlisteTod + AWerte[ploSterbejahr];
  if ploSterbeort in AOptionen then
    Result := Result + ' ' + AWerte[ploSterbeort];
  if ploBestattungsjahr in AOptionen then
    Result := Result + PersonenlisteBestattung + AWerte[ploBestattungsjahr];
  if ploBestattungsort in AOptionen then
    Result := Result + ' ' + AWerte[ploBestattungsort];
  if ploBeruf in AOptionen then
    Result := Result + ' ' + AWerte[ploBeruf];
  if ploIDNR in AOptionen then
    Result := Result + ' ' + AWerte[ploIDNR];
end;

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
