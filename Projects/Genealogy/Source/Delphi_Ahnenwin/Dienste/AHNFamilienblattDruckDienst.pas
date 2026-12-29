unit AHNFamilienblattDruckDienst;

interface

type
  TFamilienblattDruckErgebnis = (fbdeKeineDaten, fbdeAbgebrochen,
    fbdeVorschauVorbereitet);

  IFamilienblattDruckDaten = interface
    ['{0B8976E2-7CE6-4713-8E5C-A5BA16E5D4F0}']
    procedure BereiteQuellenVor;
    function PersonenAnzahl: Integer;
  end;

  IFamilienblattDruckAnsicht = interface
    ['{C4214345-2E0E-4B88-9A84-8A145B9655BA}']
    procedure SetzeDruckkontext;
    procedure SpeicherePerson;
    procedure ZeigeKeineDaten;
    procedure AktivierePersonenregister;
    procedure SetzeBerichtstitel;
    function ZeigeParameter: Boolean;
    procedure BereiteBerichtVor;
    procedure BereiteVorschauVor;
    procedure FinalisiereBerichtlayout;
    procedure LadeBilder;
  end;

  TFamilienblattDruckDienst = class
  private
    FDaten: IFamilienblattDruckDaten;
    FAnsicht: IFamilienblattDruckAnsicht;
  public
    constructor Create(const ADaten: IFamilienblattDruckDaten;
      const AAnsicht: IFamilienblattDruckAnsicht);
    function Ausfuehren: TFamilienblattDruckErgebnis;
  end;

implementation

uses SysUtils;

constructor TFamilienblattDruckDienst.Create(
  const ADaten: IFamilienblattDruckDaten;
  const AAnsicht: IFamilienblattDruckAnsicht);
begin
  inherited Create;
  if (ADaten = nil) or (AAnsicht = nil) then
    raise Exception.Create('Die Ports des Familienblatt-Drucks muessen vorhanden sein.');
  FDaten := ADaten;
  FAnsicht := AAnsicht;
end;

function TFamilienblattDruckDienst.Ausfuehren: TFamilienblattDruckErgebnis;
begin
  FAnsicht.SetzeDruckkontext;
  FAnsicht.SpeicherePerson;
  FDaten.BereiteQuellenVor;
  if FDaten.PersonenAnzahl < 2 then
  begin
    FAnsicht.ZeigeKeineDaten;
    Result := fbdeKeineDaten;
    Exit;
  end;

  FAnsicht.AktivierePersonenregister;
  FAnsicht.SetzeBerichtstitel;
  if not FAnsicht.ZeigeParameter then
  begin
    Result := fbdeAbgebrochen;
    Exit;
  end;

  FAnsicht.BereiteBerichtVor;
  FAnsicht.FinalisiereBerichtlayout;
  FAnsicht.LadeBilder;
  FAnsicht.BereiteVorschauVor;
  Result := fbdeVorschauVorbereitet;
end;

end.
