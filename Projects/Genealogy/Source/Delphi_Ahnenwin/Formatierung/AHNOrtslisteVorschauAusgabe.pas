unit AHNOrtslisteVorschauAusgabe;

interface

uses AHNDruckvorschau;

procedure KonfiguriereOrtslistenVorschau(AVorschau: TDruckvorschauForm;
  ASpalten: Integer; out AHandler: TAusgabeeinstellungenGeaendert);

implementation

uses Classes, SysUtils;

type
  TOrtslistenVorschauAusgabe = class(TComponent)
  private
    FVorschau: TDruckvorschauForm;
    procedure AusgabeGeaendert(
      const AAlt, ANeu: TVorschauAusgabeeinstellungen);
  public
    constructor CreateFuer(AVorschau: TDruckvorschauForm);
  end;

constructor TOrtslistenVorschauAusgabe.CreateFuer(AVorschau: TDruckvorschauForm);
begin
  inherited Create(AVorschau);
  FVorschau := AVorschau;
end;

procedure TOrtslistenVorschauAusgabe.AusgabeGeaendert(
  const AAlt, ANeu: TVorschauAusgabeeinstellungen);
var
  Spalten: Integer;
begin
  if not FVorschau.ListenVorschauAktiv or (AAlt.A3 = ANeu.A3) then
    Exit;
  Spalten := FVorschau.ListenSpalten;
  if ANeu.A3 then
  begin
    if Spalten < 4 then
      Inc(Spalten);
  end
  else if Spalten > 1 then
    Dec(Spalten);
  FVorschau.SetzeListenSpaltenFuerLayout(Spalten);
end;

procedure KonfiguriereOrtslistenVorschau(AVorschau: TDruckvorschauForm;
  ASpalten: Integer; out AHandler: TAusgabeeinstellungenGeaendert);
var
  Ausgabe: TOrtslistenVorschauAusgabe;
begin
  if AVorschau = nil then
    raise Exception.Create('Die Ortslisten-Vorschau fehlt.');
  AVorschau.SetzeListenSpaltenFuerLayout(ASpalten);
  Ausgabe := AVorschau.FindComponent('OrtslistenVorschauAusgabe')
    as TOrtslistenVorschauAusgabe;
  if Ausgabe = nil then
  begin
    Ausgabe := TOrtslistenVorschauAusgabe.CreateFuer(AVorschau);
    Ausgabe.Name := 'OrtslistenVorschauAusgabe';
  end;
  AHandler := Ausgabe.AusgabeGeaendert;
end;

end.
