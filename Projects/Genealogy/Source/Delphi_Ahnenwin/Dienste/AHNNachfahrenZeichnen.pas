unit AHNNachfahrenZeichnen;

interface

uses Graphics, AHNVerwandtschaftsLayout, AHNVerwandtschaftsRaster,
  AHNGrafikPersonenQuelle;

type
  TNachfahrenZeichenOptionen = record
    RasterMasse: TGrafikRasterMasse;
    GrafikSkala, Skala: Extended;
    Anzahl: Integer;
    MitNummer, MitID, MitBild, Vertikal, Halbspalten: Boolean;
  end;

procedure ZeichneNachfahrenGrafik(ACanvas: TCanvas; var AOriginal, AZiel: TChartRows;
  AQuelle: TGrafikPersonenQuelle; const AOptionen: TNachfahrenZeichenOptionen;
  var ARasterMax: Integer; out AMaxX, AMaxY: Integer);

implementation

uses SysUtils, AHNVerwandtschaftsFormat, AHNVerwandtschaftsLinienDienst,
  AHNVerwandtschaftsPersonZeichner;

procedure ZeichneNachfahrenGrafik(ACanvas: TCanvas; var AOriginal, AZiel: TChartRows;
  AQuelle: TGrafikPersonenQuelle; const AOptionen: TNachfahrenZeichenOptionen;
  var ARasterMax: Integer; out AMaxX, AMaxY: Integer);
var
  Zeile: Integer;
  Name, Titel, Kennung: AnsiString;
  ID: PShortString;
  Masse: TGrafikPersonMasse;
begin
  Zeile := 1;
  while AOriginal[Zeile][2] > 0 do
  begin
    AQuelle.Positioniere(AOriginal[Zeile][3]);
    BereiteNachfahrenZeileVor(AOriginal, AZiel, Zeile,
      AOptionen.RasterMasse, ARasterMax, AOptionen.Vertikal,
      AOptionen.Halbspalten);
    Inc(Zeile);
  end;
  AQuelle.Positioniere(AZiel[1][3]);
  GrafikGrossbuchstaben(AQuelle.Name, Name);
  Titel := 'Nachfahren von ' + Name + ' ' + AQuelle.Vornamen;
  ACanvas.TextOut(Round(AOptionen.Skala * 30) - AOptionen.RasterMasse.ScrollX,
    Round(AOptionen.Skala * 5) - AOptionen.RasterMasse.ScrollY, Titel);
  AMaxX := 0;
  AMaxY := 0;
  ZeichneNachfahrenVerbindungen(ACanvas, AZiel, AOptionen.Anzahl,
    AOptionen.RasterMasse.BoxBreite,
    AOptionen.RasterMasse.Textzeilen * AOptionen.RasterMasse.Zeilenhoehe +
    AOptionen.RasterMasse.Zeilenhoehe + AOptionen.RasterMasse.Einzug,
    AOptionen.RasterMasse.AbstandX, AOptionen.RasterMasse.AbstandY,
    AOptionen.Skala, AOptionen.Vertikal);
  Masse.BoxBreite := AOptionen.RasterMasse.BoxBreite;
  Masse.Textzeilen := AOptionen.RasterMasse.Textzeilen;
  Masse.Zeilenhoehe := AOptionen.RasterMasse.Zeilenhoehe;
  Masse.Einzug := AOptionen.RasterMasse.Einzug;
  Masse.Skala := AOptionen.Skala;
  Masse.MitBild := AOptionen.MitBild;
  Zeile := 1;
  if AOptionen.Vertikal then ACanvas.Pen.Color := 0;
  while AZiel[Zeile][2] > 0 do
  begin
    AktualisiereNachfahrenGrenzen(AZiel, Zeile, AOptionen.RasterMasse,
      AOptionen.Vertikal, AMaxX, AMaxY);
    if AZiel[Zeile][3] > 0 then
    begin
      ID := PShortString(PAnsiChar(@AZiel) + 408 * Zeile + 152);
      Kennung := GrafikNachfahrenKennung(AZiel[Zeile][3], ID^,
        AOptionen.MitNummer, AOptionen.MitID);
      ACanvas.Font.Size := Round(AOptionen.GrafikSkala * 9) - 1;
      ACanvas.TextOut(Round(AZiel[Zeile][0] * AOptionen.Skala) + 2,
        Round((AZiel[Zeile][1] - AOptionen.RasterMasse.Zeilenhoehe) *
        AOptionen.Skala) + 1, Kennung);
      ACanvas.Font.Size := Round(AOptionen.GrafikSkala * 9);
      AQuelle.Positioniere(AZiel[Zeile][3]);
      ZeichneNachfahrenPerson(ACanvas, AZiel, Zeile, Masse);
    end;
    Inc(Zeile);
  end;
end;

end.
