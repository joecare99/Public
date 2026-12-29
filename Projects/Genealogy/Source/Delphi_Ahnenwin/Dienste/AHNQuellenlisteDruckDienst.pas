unit AHNQuellenlisteDruckDienst;

interface

type
  TQuellenlisteDruckErgebnis = (qldeKeineQuellen, qldeVorschauVorbereitet);

  IQuellenlisteDruckPort = interface
    ['{926FCA18-D7F4-4F0E-B8C6-0FCB96931CD2}']
    procedure SetzeDruckkontext;
    procedure SetzeSanduhr;
    function ErzeugeQuellenliste: Boolean;
    procedure ZeigeKeineQuellenMeldung;
    procedure BereiteVorschauVor;
    procedure OeffneListenberichtDaten;
    procedure SetzeStandardCursor;
  end;

  TQuellenlisteDruckDienst = class
  private
    FPort: IQuellenlisteDruckPort;
  public
    constructor Create(const APort: IQuellenlisteDruckPort);
    function Ausfuehren: TQuellenlisteDruckErgebnis;
  end;

implementation

uses SysUtils;

constructor TQuellenlisteDruckDienst.Create(
  const APort: IQuellenlisteDruckPort);
begin
  inherited Create;
  if APort = nil then
    raise Exception.Create('Der Druck-Port der Quellenliste fehlt.');
  FPort := APort;
end;

function TQuellenlisteDruckDienst.Ausfuehren: TQuellenlisteDruckErgebnis;
begin
  { Reihenfolge aus Quellenliste1Click beibehalten: Kontext, Cursor,
    BDE-Aufbereitung, anschliessend Report und Vorschau. }
  FPort.SetzeDruckkontext;
  FPort.SetzeSanduhr;
  if not FPort.ErzeugeQuellenliste then
  begin
    FPort.ZeigeKeineQuellenMeldung;
    Result := qldeKeineQuellen;
    Exit;
  end;

  FPort.BereiteVorschauVor;
  FPort.OeffneListenberichtDaten;
  FPort.SetzeStandardCursor;
  Result := qldeVorschauVorbereitet;
end;

end.
