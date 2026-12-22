unit AHNPersonenlisteDruckVM;

interface

uses AHNPersonenlisteVertrag, AHNPersonenlisteDruckDienst;

function PersonenlistenOptionenText(const AWerte: TPersonenlistenOptionswerte;
  AOptionen: TPersonenlistenOptionen): string;
function EinzelpersonenText(ALesen: TEinzelpersonenWertLesen): string;

type
  TPersonenlisteDruckViewModel = class
  private
    FDienst: TPersonenlisteDruckDienst;
  public
    constructor Create(ADienst: TPersonenlisteDruckDienst);
    function Druckbefehl(APersonenlistenArt: TPersonenlistenArt): TPersonenlisteDruckErgebnis;
  end;

implementation

uses SysUtils, AHNPersonenlisteUIStrings, AHNHelpers;

function EinzelpersonenText(ALesen: TEinzelpersonenWertLesen): string;
var
  Datum, Orte: string;
begin
  Result := UmlautObercase(ALesen(epName)) + ' ' + ALesen(epVornamen) +
    ', ' + ALesen(epBeruf) + ' ';
  Orte := '';
  if (ALesen(epGeburtsjahr) <> '') or (ALesen(epGeburtsort) <> '') then
  begin
    Datum := ALesen(epGeburtstag) + '.' + ALesen(epGeburtsmonat) + '.' +
      ALesen(epGeburtsjahr);
    Orte := PersonenlisteGeburt + DatumNormalisiertUnit1(Datum) + ' ' +
      ALesen(epGeburtsort);
  end
  else if (ALesen(epTaufjahr) <> '') or (ALesen(epTaufort) <> '') then
  begin
    Datum := ALesen(epTauftag) + '.' + ALesen(epTaufmonat) + '.' +
      ALesen(epTaufjahr);
    Orte := PersonenlisteTaufe + DatumNormalisiertUnit1(Datum) + ' ' +
      ALesen(epTaufort);
  end;
  if (ALesen(epSterbejahr) <> '') or (ALesen(epSterbeort) <> '') then
  begin
    Datum := ALesen(epSterbetag) + '.' + ALesen(epSterbemonat) + '.' +
      ALesen(epSterbejahr);
    Orte := Orte + DatumNormalisiertUnit1(Datum) + ' ' + ALesen(epSterbeort);
  end
  else if (ALesen(epBestattungsjahr) <> '') or
    (ALesen(epBestattungsort) <> '') then
  begin
    Datum := ALesen(epBestattungstag) + '.' + ALesen(epBestattungsmonat) + '.' +
      ALesen(epBestattungsjahr);
    Orte := Orte + DatumNormalisiertUnit1(Datum) + ' ' + ALesen(epBestattungsort);
  end;
  Result := Result + Orte;
end;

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
