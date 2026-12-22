unit AHNVorfahrenZeichnen;

interface

uses Graphics, AHNVerwandtschaftsLayout, AHNVerwandtschaftsRaster,
  AHNGrafikPersonenQuelle;

type
  TVorfahrenPersonenOptionen = record
    RasterMasse: TGrafikRasterMasse;
    GrafikSkala, Skala: Extended;
    MitKekule, MitNummer, MitID, MitBild, Vertikal: Boolean;
  end;

procedure ZeichneVorfahrenPersonen(ACanvas: TCanvas; var ARaster: TChartRows;
  AQuelle: TGrafikPersonenQuelle; const AOptionen: TVorfahrenPersonenOptionen;
  var AMaxX, AMaxY: Integer);

implementation

uses AHNVerwandtschaftsFormat, AHNVerwandtschaftsPersonZeichner;

procedure ZeichneVorfahrenPersonen(ACanvas: TCanvas; var ARaster: TChartRows;
  AQuelle: TGrafikPersonenQuelle; const AOptionen: TVorfahrenPersonenOptionen;
  var AMaxX, AMaxY: Integer);
var
  Zeile: Integer;
  ID: PShortString;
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
      ID := PShortString(PAnsiChar(@ARaster) + 408 * Zeile + 152);
      Kennung := GrafikVorfahrenKennung(ARaster[Zeile][3], ID^,
        ARaster[Zeile][14], ARaster[Zeile][15], Word(ARaster[Zeile][16] and $FFFF),
        AOptionen.MitKekule, AOptionen.MitNummer, AOptionen.MitID);
      ACanvas.Font.Size := Round(AOptionen.GrafikSkala * 9) - 1;
      ACanvas.TextOut(Round(ARaster[Zeile][0] * AOptionen.Skala) + 2,
        Round(ARaster[Zeile][1] * AOptionen.Skala) + ACanvas.Font.Height - 2,
        Kennung);
      ACanvas.Font.Size := Round(AOptionen.GrafikSkala * 9);
      ZeichneVorfahrenPerson(ACanvas, ARaster, Zeile, Masse);
    end;
    Inc(Zeile);
  end;
end;

end.
