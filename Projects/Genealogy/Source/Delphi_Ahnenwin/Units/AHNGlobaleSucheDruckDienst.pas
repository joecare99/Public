unit AHNGlobaleSucheDruckDienst;

interface

uses DB;

type
  TGlobaleSucheDruckErgebnis = (gsdeKeineTreffer, gsdeAbgebrochen,
    gsdeVorschauVorbereitet);

  IGlobaleSucheDruckPort = interface
    ['{0F94791D-8F93-45C6-9AC8-8AF6BA93C5CF}']
    procedure SetzeDruckmodus;
    function Trefferzahl: Integer;
    procedure ZeigeMeldung(const AText: string);
    function FrageBerichtstitel(const ATitel, APrompt: string;
      var AWert: string): Boolean;
    procedure MerkeBerichtstitel(const ATitel, AUntertitel: string);
    function Druckdaten: TDataSet;
    procedure RichteBerichtEin(ADataSet: TDataSet);
    procedure OeffneDruckdaten;
    procedure SetzeBerichtskopf(const ATitel, AUntertitel: string);
    procedure BereiteVorschauVor;
  end;

  TGlobaleSucheDruckDienst = class
  private
    FPort: IGlobaleSucheDruckPort;
  public
    constructor Create(const APort: IGlobaleSucheDruckPort);
    function Ausfuehren: TGlobaleSucheDruckErgebnis;
  end;

implementation

uses SysUtils;

constructor TGlobaleSucheDruckDienst.Create(
  const APort: IGlobaleSucheDruckPort);
begin
  inherited Create;
  if APort = nil then
    raise Exception.Create('Der Druck-Port der globalen Suche fehlt.');
  FPort := APort;
end;

function TGlobaleSucheDruckDienst.Ausfuehren: TGlobaleSucheDruckErgebnis;
var
  titel: string;
  daten: TDataSet;
begin
  FPort.SetzeDruckmodus;
  if FPort.Trefferzahl <= 0 then
  begin
    FPort.ZeigeMeldung('Keine Suchergebnisse vorhanden.');
    Result := gsdeKeineTreffer;
    Exit;
  end;

  titel := '';
  if not FPort.FrageBerichtstitel('Globale Suche', 'Überschrift: ', titel) then
  begin
    Result := gsdeAbgebrochen;
    Exit;
  end;

  FPort.MerkeBerichtstitel(titel, 'Nr.       Name geb.am in ...');
  daten := FPort.Druckdaten;
  FPort.RichteBerichtEin(daten);
  FPort.OeffneDruckdaten;
  FPort.SetzeBerichtskopf(titel, 'Nr.       Name geb.am in ...');
  FPort.BereiteVorschauVor;
  Result := gsdeVorschauVorbereitet;
end;

end.
