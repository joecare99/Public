unit AHNGeschachtelteNachfahrenDienst;

interface

uses AHNGeschachtelteNachfahrenVertrag;

type
  TGeschachtelteNachfahrenErgebnis = (gndeKeineDaten, gndeLeereAuswahl,
    gndeBerichtVorbereitet);

  TGeschachtelteNachfahrenDienst = class
  private
    FDaten: IGeschachtelteNachfahrenDaten;
    FAnsicht: IGeschachtelteNachfahrenAnsicht;
  public
    constructor Create(const ADaten: IGeschachtelteNachfahrenDaten;
      const AAnsicht: IGeschachtelteNachfahrenAnsicht);
    function Ausfuehren: TGeschachtelteNachfahrenErgebnis;
  end;

implementation

uses SysUtils;

constructor TGeschachtelteNachfahrenDienst.Create(
  const ADaten: IGeschachtelteNachfahrenDaten;
  const AAnsicht: IGeschachtelteNachfahrenAnsicht);
begin
  inherited Create;
  if (ADaten = nil) or (AAnsicht = nil) then
    raise Exception.Create('Die Ports der geschachtelten Nachfahrenliste muessen vorhanden sein.');
  FDaten := ADaten;
  FAnsicht := AAnsicht;
end;

function TGeschachtelteNachfahrenDienst.Ausfuehren:
  TGeschachtelteNachfahrenErgebnis;
var
  startNummer: Integer;
  geschlecht: string;
  jahresfilter: Integer;
  titel, untertitel: string;
begin
  FAnsicht.BereiteListenKontextVor;
  FAnsicht.SpeicherePerson;
  if FDaten.PersonenAnzahl < 2 then
  begin
    FAnsicht.ZeigeKeineDaten;
    Result := gndeKeineDaten;
    Exit;
  end;

  FAnsicht.PruefePersonenregister;
  if not FAnsicht.HatAusgewaehltePerson then
  begin
    FAnsicht.ZeigeLeereAuswahl;
    Result := gndeLeereAuswahl;
    Exit;
  end;

  geschlecht := FDaten.StartGeschlecht;
  startNummer := FDaten.StartNummer;
  jahresfilter := FDaten.Jahresfilter;
  if jahresfilter > 1 then
  begin
    FDaten.BereiteJahresfilterVor(jahresfilter);
    FAnsicht.ZeigeJahresfilter;
  end;
  FDaten.ErzeugeListe(startNummer, geschlecht, titel, untertitel);
  FAnsicht.BereiteBerichtVor(titel, untertitel);
  FDaten.OeffneBerichtsdaten;
  FAnsicht.FinalisiereBericht(untertitel);
  Result := gndeBerichtVorbereitet;
end;

end.
