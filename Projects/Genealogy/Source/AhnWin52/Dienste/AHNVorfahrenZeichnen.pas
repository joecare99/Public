unit AHNVorfahrenZeichnen;

interface

uses Graphics, AHNVerwandtschaftsLayout, AHNVerwandtschaftsRaster,
  AHNGrafikPersonenQuelle;

type
  TVorfahrenPersonenOptionen = record
    RasterMasse: TGrafikRasterMasse;
    GrafikSkala, Skala: Extended;
    MitKekule, MitNummer, MitID, MitBild, Vertikal, Halbspalten: Boolean;
  end;

  TVorfahrenZeichenOptionen = record
    Personen: TVorfahrenPersonenOptionen;
    Proband, Generationen: Integer;
    Vorschau: Boolean;
  end;

procedure ZeichneVorfahrenGrafik(ACanvas: TCanvas; var AOriginal, AZiel: TChartRows; var ATexte: TChartTexts; const APersonen: TChartPersons;
  AQuelle: TGrafikPersonenQuelle; const AOptionen: TVorfahrenZeichenOptionen;
  out AMaxX, AMaxY: Integer);
procedure ZeichneVorfahrenPersonen(ACanvas: TCanvas; var ARaster: TChartRows; var ATexte: TChartTexts; const APersonen: TChartPersons;
  AQuelle: TGrafikPersonenQuelle; const AOptionen: TVorfahrenPersonenOptionen;
  var AMaxX, AMaxY: Integer);

implementation

uses AHNVerwandtschaftsFormat, AHNVerwandtschaftsPersonZeichner,
  AHNVerwandtschaftsLinienDienst, AHNImportExportUIStrings;

procedure ZeichneVorfahrenGrafik(ACanvas: TCanvas; var AOriginal, AZiel: TChartRows; var ATexte: TChartTexts; const APersonen: TChartPersons;
  AQuelle: TGrafikPersonenQuelle; const AOptionen: TVorfahrenZeichenOptionen;
  out AMaxX, AMaxY: Integer);
var
  Zeile, XStart: Integer;
  Name, Titel: AnsiString;

  procedure ZeichneTitel;
  begin
    ACanvas.Pen.Color := 0;
    AQuelle.Positioniere(AOptionen.Proband);
    GrafikGrossbuchstaben(AQuelle.Name, Name);
    Titel := IEVorfahrenVon + ' ' + Name + ' ' + AQuelle.Vornamen;
    ACanvas.TextOut(Round(AOptionen.Personen.Skala * 30) -
      AOptionen.Personen.RasterMasse.ScrollX - 8,
      Round(AOptionen.Personen.Skala * 5) -
      AOptionen.Personen.RasterMasse.ScrollY, Titel);
  end;

begin
  if AOptionen.Personen.Vertikal then ZeichneTitel;
  if AOptionen.Personen.Vertikal then XStart := 1 else XStart := 3;
  Zeile := 1;
  while AOriginal[Zeile][2] > 0 do
  begin
    BereiteVorfahrenZeileVor(AOriginal, AZiel, Zeile, XStart,
      AOptionen.Personen.RasterMasse,
      AOptionen.Personen.Halbspalten and AOptionen.Personen.Vertikal);
    Inc(Zeile);
  end;
  if AOptionen.Personen.Vertikal then
    VerschiebeVorfahrenRaster(AZiel, AOptionen.Personen.RasterMasse)
  else
    ZeichneTitel;
  AMaxX := 0;
  AMaxY := 0;
  ZeichneVorfahrenVerbindungen(ACanvas, AZiel, APersonen, AOptionen.Generationen,
    AOptionen.Personen.RasterMasse.BoxBreite,
    AOptionen.Personen.RasterMasse.Textzeilen *
      AOptionen.Personen.RasterMasse.Zeilenhoehe +
      AOptionen.Personen.RasterMasse.Zeilenhoehe,
    AOptionen.Personen.RasterMasse.Einzug,
    AOptionen.Personen.RasterMasse.AbstandX,
    AOptionen.Personen.RasterMasse.AbstandY, AOptionen.Personen.Skala,
    AOptionen.Personen.Vertikal, AOptionen.Vorschau);
  ZeichneVorfahrenPersonen(ACanvas, AZiel, ATexte, APersonen, AQuelle, AOptionen.Personen,
    AMaxX, AMaxY);
end;

procedure ZeichneVorfahrenPersonen(ACanvas: TCanvas; var ARaster: TChartRows; var ATexte: TChartTexts; const APersonen: TChartPersons;
  AQuelle: TGrafikPersonenQuelle; const AOptionen: TVorfahrenPersonenOptionen;
  var AMaxX, AMaxY: Integer);
var
  Zeile: Integer;
  Kennung: AnsiString;
  Masse: TGrafikPersonMasse;
begin
  Masse.BoxBreite := AOptionen.RasterMasse.BoxBreite;
  Masse.Textzeilen := AOptionen.RasterMasse.Textzeilen;
  Masse.Zeilenhoehe := AOptionen.RasterMasse.Zeilenhoehe;
  Masse.Einzug := AOptionen.RasterMasse.Einzug;
  Masse.Skala := AOptionen.Skala;
  Masse.MitBild := AOptionen.MitBild;
  Zeile := 1;
  while ARaster[Zeile][2] > 0 do
  begin
    AktualisiereVorfahrenGrenzen(ARaster, Zeile, AOptionen.RasterMasse,
      AOptionen.Vertikal, AMaxX, AMaxY);
    AQuelle.Positioniere(ARaster[Zeile][3]);
    if ARaster[Zeile][3] > 0 then
    begin
      Kennung := GrafikVorfahrenKennung(ARaster[Zeile][3], APersonen[Zeile].ID,
        ARaster[Zeile][14], ARaster[Zeile][15], Word(ARaster[Zeile][16] and $FFFF),
        AOptionen.MitKekule, AOptionen.MitNummer, AOptionen.MitID);
      ACanvas.Font.Size := Round(AOptionen.GrafikSkala * 9) - 1;
      ACanvas.TextOut(Round(ARaster[Zeile][0] * AOptionen.Skala) + 2,
        Round(ARaster[Zeile][1] * AOptionen.Skala) + ACanvas.Font.Height - 2,
        Kennung);
      ACanvas.Font.Size := Round(AOptionen.GrafikSkala * 9);
      ZeichneVorfahrenPerson(ACanvas, ARaster, Zeile, ATexte, APersonen[Zeile], Masse);
    end;
    Inc(Zeile);
  end;
end;

end.
