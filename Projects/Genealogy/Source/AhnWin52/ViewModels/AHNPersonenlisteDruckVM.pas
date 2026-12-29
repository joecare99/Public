unit AHNPersonenlisteDruckVM;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses AHNPersonenlisteVertrag, AHNPersonenlisteDruckDienst;

function PersonenlistenOptionenText(const AWerte: TPersonenlistenOptionswerte;
  AOptionen: TPersonenlistenOptionen): string;
function EinzelpersonenText(ALesen: TEinzelpersonenWertLesen): string;

type
  TPersonenlistenDuplikatVerarbeitung = class(TInterfacedObject,
    IPersonenlistenDuplikatVerarbeitung)
  private
    FVorherigerText, FVorherigeNummer: string;
    FInDuplikatgruppe: Boolean;
  public
    procedure Zuruecksetzen;
    procedure Verarbeite(const ADaten: IPersonenlistenDuplikatDaten);
  end;

  TPersonenlisteDruckViewModel = class
  private
    FDienst: TPersonenlisteDruckDienst;
  public
    constructor Create(ADienst: TPersonenlisteDruckDienst);
    function Druckbefehl(APersonenlistenArt: TPersonenlistenArt): TPersonenlisteDruckErgebnis;
  end;

implementation

uses SysUtils, AHNLebensdatenUIStrings, AHNHelpers;

procedure TPersonenlistenDuplikatVerarbeitung.Zuruecksetzen;
begin
  FVorherigerText := '';
  FVorherigeNummer := '';
  FInDuplikatgruppe := False;
end;

procedure TPersonenlistenDuplikatVerarbeitung.Verarbeite(
  const ADaten: IPersonenlistenDuplikatDaten);
var
  Optionen, Name: string;
begin
  Optionen := ADaten.OptionenText;
  if (Trim(ADaten.Name) <> '') and (Trim(ADaten.Name) <> 'NN') and
    (Trim(ADaten.Name) <> '?') then
  begin
    Name := UmlautObercase(ADaten.Name);
    if Name + ' ' + ADaten.Vornamen + Optionen = FVorherigerText then
    begin
      if not FInDuplikatgruppe then
      begin
        ADaten.BeginneZeile;
        ADaten.SetzeZeilentext('(' + FVorherigeNummer + ') ' + FVorherigerText);
        ADaten.SpeichereZeile;
      end;
      ADaten.BeginneZeile;
      Name := UmlautObercase(ADaten.Name);
      ADaten.SetzeZeilentext('(' + IntToStr(ADaten.Nummer) + ') ' + Name +
        ' ' + ADaten.Vornamen + Optionen);
      ADaten.SpeichereZeile;
      FInDuplikatgruppe := True;
    end
    else
      FInDuplikatgruppe := False;
  end;
  Name := UmlautObercase(ADaten.Name);
  FVorherigerText := Name + ' ' + ADaten.Vornamen + ADaten.OptionenText;
  FVorherigeNummer := IntToStr(ADaten.Nummer);
end;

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
    Orte := LebensdatenGeburt + DatumNormalisiertUnit1(Datum) + ' ' +
      ALesen(epGeburtsort);
  end
  else if (ALesen(epTaufjahr) <> '') or (ALesen(epTaufort) <> '') then
  begin
    Datum := ALesen(epTauftag) + '.' + ALesen(epTaufmonat) + '.' +
      ALesen(epTaufjahr);
    Orte := LebensdatenTaufe + DatumNormalisiertUnit1(Datum) + ' ' +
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
    Result := Result + LebensdatenGeburt + AWerte[ploGeburtsjahr];
  if ploGeburtsort in AOptionen then
    Result := Result + ' ' + Trim(AWerte[ploGeburtsort]);
  if ploTaufjahr in AOptionen then
    Result := Result + LebensdatenTaufe + AWerte[ploTaufjahr];
  if ploTaufort in AOptionen then
    Result := Result + ' ' + AWerte[ploTaufort];
  if ploSterbejahr in AOptionen then
    Result := Result + LebensdatenTod + AWerte[ploSterbejahr];
  if ploSterbeort in AOptionen then
    Result := Result + ' ' + AWerte[ploSterbeort];
  if ploBestattungsjahr in AOptionen then
    Result := Result + LebensdatenBestattung + AWerte[ploBestattungsjahr];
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
