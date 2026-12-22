unit AHNSpitzbasisDruckDienst;

interface

uses AHNSpitzbasisVertrag;

type
  TSpitzbasisDruckErgebnis = (sbdeKeineDaten, sbdeKeineVorfahren,
    sbdeAbgebrochen, sbdeBerichtVorbereitet);

  TSpitzbasisDruckDienst = class
  private
    FDaten: ISpitzbasisDaten;
    FAnsicht: ISpitzbasisAnsicht;
  public
    constructor Create(const ADaten: ISpitzbasisDaten;
      const AAnsicht: ISpitzbasisAnsicht);
    function Ausfuehren(AArt: TSpitzbasisArt): TSpitzbasisDruckErgebnis;
  end;

implementation

uses SysUtils;

constructor TSpitzbasisDruckDienst.Create(const ADaten: ISpitzbasisDaten;
  const AAnsicht: ISpitzbasisAnsicht);
begin
  inherited Create;
  if (ADaten = nil) or (AAnsicht = nil) then
    raise Exception.Create('Die Ports der Ahnenlisten muessen vorhanden sein.');
  FDaten := ADaten;
  FAnsicht := AAnsicht;
end;

function TSpitzbasisDruckDienst.Ausfuehren(
  AArt: TSpitzbasisArt): TSpitzbasisDruckErgebnis;
var
  personenAnzahl: Integer;
  gesamt: Integer;
  scanErfolgreich: Boolean;
begin
  if AArt = sbaProbandenSpitzenAhnen then
  begin
    if not FDaten.ProbandHatEltern then
    begin
      FAnsicht.ZeigeKeineVorfahren;
      Result := sbdeKeineVorfahren;
      Exit;
    end;
    FAnsicht.SetzeProbandenModus;
    if not FAnsicht.ErmittleProbandenVorfahren then
    begin
      Result := sbdeAbgebrochen;
      Exit;
    end;
    personenAnzahl := FDaten.PersonenAnzahl;
    if personenAnzahl < 2 then
    begin
      Result := sbdeKeineDaten;
      Exit;
    end;
    FAnsicht.SpeicherePerson;
  end
  else
  begin
    FAnsicht.SpeicherePerson;
    personenAnzahl := FDaten.PersonenAnzahl;
    if personenAnzahl < 2 then
    begin
      FAnsicht.ZeigeKeineDaten;
      Result := sbdeKeineDaten;
      Exit;
    end;
  end;

  scanErfolgreich := False;
  try
    FAnsicht.BereiteListenKontextVor(AArt);
    FAnsicht.BereiteFortschrittVor(AArt);
    FDaten.BereiteScanVor(AArt, FDaten.Jahresfilter, gesamt);
    FAnsicht.ZeigeJahresfilter;
    FDaten.Scanne(AArt, gesamt, FAnsicht);
    scanErfolgreich := True;
  finally
    try
      FDaten.StelleScanIndizesZurueck;
    finally
      try
        FAnsicht.SchliesseFortschritt;
      finally
        FDaten.SchliesseScan(scanErfolgreich);
      end;
    end;
  end;

  FAnsicht.BereiteBerichtVor(AArt);
  FDaten.OeffneBerichtsdaten(AArt);
  FAnsicht.FinalisiereBericht;
  Result := sbdeBerichtVorbereitet;
end;

end.
