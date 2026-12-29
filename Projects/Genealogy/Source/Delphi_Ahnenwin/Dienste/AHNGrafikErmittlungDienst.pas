unit AHNGrafikErmittlungDienst;

interface

uses Graphics, AHNVerwandtschaftsLayout, AHNNachfahrenGrafikQuelle,
  AHNNachfahrenGrafikModell, AHNVorfahrenGrafikQuelle, AHNVorfahrenGrafikModell;

type
  TNachfahrenSitzungErgebnis = record
    Gefunden: Boolean;
    Grafik: TNachfahrenGrafikErgebnis;
    AnzeigeGenerationen, Zeilenhoehe, SchrittX, SchrittY, AbstandX, AbstandY, Kastenbreite: Integer;
  end;
  TVorfahrenSitzungErgebnis = record
    Grafik: TVorfahrenGrafikErgebnis;
    AnzeigeGenerationen, MaxY: Integer;
  end;

procedure ErmittleNachfahrenSitzung(var ARasterA, ARasterB: TChartRows;
  var AQuellX, AQuellY: array of Integer; var ASlots: array of AnsiString;
  AQuelle: TNachfahrenGrafikQuelle; ACanvas: TCanvas;
  const AOptionen: TNachfahrenGrafikOptionen; AJahresfilter: Integer;
  ASkala: Extended; AKastenbreite: Integer; out AErgebnis: TNachfahrenSitzungErgebnis);
procedure ErmittleVorfahrenSitzung(var ARasterA, ARasterB: TChartRows;
  var AQuellKoordinaten: array of Integer; AQuelle: TVorfahrenGrafikQuelle;
  const AOptionen: TVorfahrenGrafikOptionen; AAnzeigeAktualisieren: Boolean;
  AAnzeigeGenerationen: Integer; out AErgebnis: TVorfahrenSitzungErgebnis);

implementation

uses AHNVerwandtschaftsRaster, AHNGrafikVorbereitungModell;

procedure ErmittleNachfahrenSitzung(var ARasterA, ARasterB: TChartRows;
  var AQuellX, AQuellY: array of Integer; var ASlots: array of AnsiString;
  AQuelle: TNachfahrenGrafikQuelle; ACanvas: TCanvas;
  const AOptionen: TNachfahrenGrafikOptionen; AJahresfilter: Integer;
  ASkala: Extended; AKastenbreite: Integer; out AErgebnis: TNachfahrenSitzungErgebnis);
var
  StartMasse: TNachfahrenStartMasse;
begin
  StartMasse := BerechneNachfahrenStartMasse(ASkala, AKastenbreite, AOptionen.MitBild);
  AErgebnis.SchrittX := StartMasse.SchrittX;
  AErgebnis.SchrittY := StartMasse.SchrittY;
  AErgebnis.AbstandX := StartMasse.AbstandX;
  AErgebnis.AbstandY := StartMasse.AbstandY;
  AErgebnis.Kastenbreite := StartMasse.Kastenbreite;
  InitialisiereNachfahrenRaster(ARasterA, ARasterB);
  AErgebnis.Gefunden := AQuelle.PruefeStart(AOptionen.Proband, AJahresfilter);
  if not AErgebnis.Gefunden then Exit;
  ACanvas.Font.Name := 'Arial';
  ACanvas.Font.Size := Round(ASkala * 9);
  AErgebnis.Zeilenhoehe := 2 - ACanvas.Font.Height;
  ErmittleNachfahrenGrafik(ARasterA, ASlots, AQuelle, AOptionen, AErgebnis.Grafik);
  AErgebnis.AnzeigeGenerationen := SchliesseNachfahrenRasterAb(ARasterA, AQuellX, AQuellY);
end;

procedure ErmittleVorfahrenSitzung(var ARasterA, ARasterB: TChartRows;
  var AQuellKoordinaten: array of Integer; AQuelle: TVorfahrenGrafikQuelle;
  const AOptionen: TVorfahrenGrafikOptionen; AAnzeigeAktualisieren: Boolean;
  AAnzeigeGenerationen: Integer; out AErgebnis: TVorfahrenSitzungErgebnis);
begin
  ErmittleVorfahrenGrafik(ARasterA, ARasterB, AQuellKoordinaten,
    AQuelle, AOptionen, AErgebnis.Grafik);
  AErgebnis.AnzeigeGenerationen := AAnzeigeGenerationen;
  if AAnzeigeAktualisieren then
  begin
    AErgebnis.AnzeigeGenerationen := AErgebnis.Grafik.Generation;
    if AErgebnis.Grafik.LetzteGenerationHatEltern then
      Dec(AErgebnis.AnzeigeGenerationen);
  end;
  AErgebnis.MaxY := 0;
  NormalisiereVorfahrenErmittlung(ARasterA, AQuellKoordinaten, AOptionen.Modus,
    AErgebnis.Grafik.Generation, AErgebnis.AnzeigeGenerationen,
    AOptionen.Generationen, AErgebnis.MaxY);
end;

end.
