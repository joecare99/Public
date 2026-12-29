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
    Gefunden: Boolean;
    Grafik: TVorfahrenGrafikErgebnis;
    AnzeigeGenerationen, MaxY: Integer;
  end;

procedure ErmittleNachfahrenSitzung(var ARasterA, ARasterB: TChartRows;
  var APersonen: TChartPersons; var AQuellX, AQuellY: array of Integer; var ASlots: array of AnsiString;
  AQuelle: TNachfahrenGrafikQuelle; ACanvas: TCanvas;
  const AOptionen: TNachfahrenGrafikOptionen; AJahresfilter: Integer;
  ASkala: Extended; AKastenbreite: Integer; out AErgebnis: TNachfahrenSitzungErgebnis);
procedure ErmittleVorfahrenSitzung(var ARasterA, ARasterB: TChartRows;
  var APersonen: TChartPersons; var AQuellKoordinaten: array of Integer; AQuelle: TVorfahrenGrafikQuelle;
  const AOptionen: TVorfahrenGrafikOptionen; AAnzeigeAktualisieren: Boolean;
  AAnzeigeGenerationen: Integer; out AErgebnis: TVorfahrenSitzungErgebnis);

implementation

uses AHNVerwandtschaftsRaster, AHNGrafikVorbereitungModell;

procedure ErmittleNachfahrenSitzung(var ARasterA, ARasterB: TChartRows;
  var APersonen: TChartPersons; var AQuellX, AQuellY: array of Integer; var ASlots: array of AnsiString;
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
  SetLength(APersonen, 0);
  AErgebnis.Gefunden := AQuelle.PruefeStart(AOptionen.Proband, AJahresfilter);
  if not AErgebnis.Gefunden then Exit;
  ACanvas.Font.Name := 'Arial';
  ACanvas.Font.Size := Round(ASkala * 9);
  AErgebnis.Zeilenhoehe := 2 - ACanvas.Font.Height;
  ErmittleNachfahrenGrafik(ARasterA, APersonen, ASlots, AQuelle, AOptionen, AErgebnis.Grafik);
  AErgebnis.AnzeigeGenerationen := SchliesseNachfahrenRasterAb(ARasterA, AQuellX, AQuellY);
end;

procedure ErmittleVorfahrenSitzung(var ARasterA, ARasterB: TChartRows;
  var APersonen: TChartPersons; var AQuellKoordinaten: array of Integer; AQuelle: TVorfahrenGrafikQuelle;
  const AOptionen: TVorfahrenGrafikOptionen; AAnzeigeAktualisieren: Boolean;
  AAnzeigeGenerationen: Integer; out AErgebnis: TVorfahrenSitzungErgebnis);
begin
  ErmittleVorfahrenGrafik(ARasterA, ARasterB, APersonen, AQuellKoordinaten,
    AQuelle, AOptionen, AErgebnis.Grafik);
  AErgebnis.Gefunden := (ARasterA[1][7] > 0) or (ARasterA[1][8] > 0);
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
