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

procedure ZeichneNachfahrenGrafik(ACanvas: TCanvas; var AOriginal, AZiel: TChartRows; var ATexte: TChartTexts; const APersonen: TChartPersons;
  AQuelle: TGrafikPersonenQuelle; const AOptionen: TNachfahrenZeichenOptionen;
  var ARasterMax: Integer; out AMaxX, AMaxY: Integer);

implementation

uses SysUtils, AHNVerwandtschaftsFormat, AHNVerwandtschaftsLinienDienst,
  AHNVerwandtschaftsPersonZeichner, AHNImportExportUIStrings;

procedure ZeichneNachfahrenGrafik(ACanvas: TCanvas; var AOriginal, AZiel: TChartRows; var ATexte: TChartTexts; const APersonen: TChartPersons;
  AQuelle: TGrafikPersonenQuelle; const AOptionen: TNachfahrenZeichenOptionen;
  var ARasterMax: Integer; out AMaxX, AMaxY: Integer);
var
  Zeile: Integer;
  Name, Titel, Kennung: AnsiString;
  Masse: TGrafikPersonMasse;
begin
  Name := '';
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
  Titel := IENachfahrenVon + ' ' + Name + ' ' + AQuelle.Vornamen;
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
      Kennung := GrafikNachfahrenKennung(AZiel[Zeile][3], APersonen[Zeile].ID,
        AOptionen.MitNummer, AOptionen.MitID);
      ACanvas.Font.Size := Round(AOptionen.GrafikSkala * 9) - 1;
      ACanvas.TextOut(Round(AZiel[Zeile][0] * AOptionen.Skala) + 2,
        Round((AZiel[Zeile][1] - AOptionen.RasterMasse.Zeilenhoehe) *
        AOptionen.Skala) + 1, Kennung);
      ACanvas.Font.Size := Round(AOptionen.GrafikSkala * 9);
      AQuelle.Positioniere(AZiel[Zeile][3]);
      ZeichneNachfahrenPerson(ACanvas, AZiel, Zeile, ATexte, APersonen[Zeile], Masse);
    end;
    Inc(Zeile);
  end;
end;

end.
