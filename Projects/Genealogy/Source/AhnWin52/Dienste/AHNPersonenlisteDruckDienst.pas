unit AHNPersonenlisteDruckDienst;

{$mode objfpc}{$H+}

interface

uses AHNPersonenlisteVertrag;

type
  TPersonenlisteDruckErgebnis = (pldeKeineDaten, pldeEinzelpersonenAngezeigt,
    pldeKeineTreffer, pldeBerichtVorbereitet);

  TPersonenlisteDruckDienst = class
  private
    FDaten: IPersonenlistenDaten;
    FAnsicht: IPersonenlistenAnsicht;
  public
    constructor Create(const ADaten: IPersonenlistenDaten;
      const AAnsicht: IPersonenlistenAnsicht);
    function Ausfuehren(APersonenlistenArt: TPersonenlistenArt): TPersonenlisteDruckErgebnis;
  end;

implementation

uses SysUtils;

constructor TPersonenlisteDruckDienst.Create(const ADaten: IPersonenlistenDaten;
  const AAnsicht: IPersonenlistenAnsicht);
begin
  inherited Create;
  if (ADaten = nil) or (AAnsicht = nil) then
    raise Exception.Create('Die Ports des Personenlisten-Drucks muessen vorhanden sein.');
  FDaten := ADaten;
  FAnsicht := AAnsicht;
end;

function TPersonenlisteDruckDienst.Ausfuehren(
  APersonenlistenArt: TPersonenlistenArt): TPersonenlisteDruckErgebnis;
var
  rasterZeilen: TPersonenlistenRaster;
  optionen: TPersonenlistenOptionen;
  duplikatFilter: string;
  personenNummer: Integer;
begin
  optionen := [];
  duplikatFilter := '';
  if not FAnsicht.BereiteVor(APersonenlistenArt, optionen, duplikatFilter) then
  begin
    Result := pldeKeineTreffer;
    Exit;
  end;
  if FDaten.PersonenAnzahl < 2 then
  begin
    FAnsicht.ZeigeKeineDaten;
    Result := pldeKeineDaten;
    Exit;
  end;

  personenNummer := FDaten.BereiteScanVor;
  try
    try
      FAnsicht.BereiteFortschrittVor(APersonenlistenArt);
      FDaten.Scanne(APersonenlistenArt, optionen, FAnsicht,
        rasterZeilen);
    finally
      FAnsicht.SchliesseFortschritt;
    end;
  finally
    FDaten.SchliesseScan(personenNummer);
  end;

  if APersonenlistenArt = plaEinzelpersonen then
  begin
    FAnsicht.ZeigeEinzelpersonen(rasterZeilen);
    Result := pldeEinzelpersonenAngezeigt;
    Exit;
  end;

  if FDaten.BerichtZeilenAnzahl <= 0 then
  begin
    FAnsicht.ZeigeKeineTreffer;
    Result := pldeKeineTreffer;
    Exit;
  end;

  FAnsicht.BereiteBerichtVor(APersonenlistenArt, optionen, duplikatFilter);
  FDaten.OeffneBerichtsdaten;
  Result := pldeBerichtVorbereitet;
end;

end.
