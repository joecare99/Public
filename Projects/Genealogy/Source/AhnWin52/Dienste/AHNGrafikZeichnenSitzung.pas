unit AHNGrafikZeichnenSitzung;

interface

uses Graphics, AHNVerwandtschaftsLayout, AHNVerwandtschaftsRaster,
  AHNGrafikPersonenQuelle;

type
  PChartRows = ^TChartRows;
  TGrafikZeichnenZustand = record
    RasterA, RasterB: PChartRows;
    Texte: TChartTexts;
    Personen: TChartPersons;
    Masse: TGrafikRasterMasse;
    GrafikSkala, Skala: Extended;
    Anzahl, Proband, Generationen, RasterMaximum, MaxX, MaxY: Integer;
    MitKekule, MitNummer, MitID, MitBild, Halbspalten: Boolean;
  end;

procedure ZeichneGrafikSitzung(ACanvas: TCanvas; AQuelle: TGrafikPersonenQuelle;
  AVorfahren, AVertikal, AVorschau: Boolean; var AZustand: TGrafikZeichnenZustand;
  out AGrenzen: TGrafikScrollGrenzen);

implementation

uses AHNNachfahrenZeichnen, AHNVorfahrenZeichnen;

procedure ZeichneGrafikSitzung(ACanvas: TCanvas; AQuelle: TGrafikPersonenQuelle;
  AVorfahren, AVertikal, AVorschau: Boolean; var AZustand: TGrafikZeichnenZustand;
  out AGrenzen: TGrafikScrollGrenzen);
var
  Nachfahren: TNachfahrenZeichenOptionen;
  Vorfahren: TVorfahrenZeichenOptionen;
  Spalten: Integer;
begin
  if AVorfahren then
  begin
    Vorfahren.Personen.RasterMasse := AZustand.Masse;
    Vorfahren.Personen.GrafikSkala := AZustand.GrafikSkala;
    Vorfahren.Personen.Skala := AZustand.Skala;
    Vorfahren.Personen.MitKekule := AZustand.MitKekule;
    Vorfahren.Personen.MitNummer := AZustand.MitNummer;
    Vorfahren.Personen.MitID := AZustand.MitID;
    Vorfahren.Personen.MitBild := AZustand.MitBild;
    Vorfahren.Personen.Halbspalten := AZustand.Halbspalten and AVertikal;
    Vorfahren.Personen.Vertikal := AVertikal;
    Vorfahren.Proband := AZustand.Proband;
    Vorfahren.Generationen := AZustand.Generationen;
    Vorfahren.Vorschau := AVorschau;
    ZeichneVorfahrenGrafik(ACanvas, AZustand.RasterA^, AZustand.RasterB^, AZustand.Texte, AZustand.Personen,
      AQuelle, Vorfahren, AZustand.MaxX, AZustand.MaxY);
    if AVertikal then Spalten := AZustand.MaxX + 1
    else Spalten := AZustand.Generationen;
  end
  else
  begin
    Nachfahren.RasterMasse := AZustand.Masse;
    Nachfahren.GrafikSkala := AZustand.GrafikSkala;
    Nachfahren.Skala := AZustand.Skala;
    Nachfahren.Anzahl := AZustand.Anzahl;
    Nachfahren.MitNummer := AZustand.MitNummer;
    Nachfahren.MitID := AZustand.MitID;
    Nachfahren.MitBild := AZustand.MitBild;
    Nachfahren.Vertikal := AVertikal;
    Nachfahren.Halbspalten := AZustand.Halbspalten;
    ZeichneNachfahrenGrafik(ACanvas, AZustand.RasterA^, AZustand.RasterB^, AZustand.Texte, AZustand.Personen,
      AQuelle, Nachfahren, AZustand.RasterMaximum, AZustand.MaxX, AZustand.MaxY);
    Spalten := AZustand.MaxX + 1;
  end;
  AGrenzen := BerechneGrafikScrollGrenzen(AZustand.Masse, Spalten, AZustand.MaxY);
end;

end.
