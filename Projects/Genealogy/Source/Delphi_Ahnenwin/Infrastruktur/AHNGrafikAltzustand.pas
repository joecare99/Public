unit AHNGrafikAltzustand;

interface

uses AHNGrafikZeichnenSitzung, AHNGrafikLayoutSitzung;

function LeseGrafikZeichnenAltzustand: TGrafikZeichnenZustand;
procedure SchreibeGrafikZeichnenAltzustand(const AZustand: TGrafikZeichnenZustand);
function LeseGrafikLayoutAltzustand: TGrafikLayoutZustand;
procedure SchreibeGrafikLayoutAltzustand(const AZustand: TGrafikLayoutZustand);

implementation

uses AHNGlobals;

function LeseGrafikZeichnenAltzustand: TGrafikZeichnenZustand;
begin
  Result.RasterA := @gChartRasterA;
  Result.RasterB := @gChartRasterB;
  Result.Masse.BoxBreite := gIntWert1311;
  Result.Masse.Textzeilen := gIntWert1322;
  Result.Masse.Zeilenhoehe := gIntWert135;
  Result.Masse.AbstandX := gChartXAbstand;
  Result.Masse.AbstandY := gChartYAbstand;
  Result.Masse.Einzug := gIntWert1316;
  Result.Masse.RandX := gIntWert1314;
  Result.Masse.RandY := gIntWert1313;
  Result.Masse.ScrollX := gIntWert1319;
  Result.Masse.ScrollY := gIntWert1320;
  Result.GrafikSkala := gGrafikSkala;
  Result.Skala := gNumWert132;
  Result.Anzahl := gIntWert1315;
  Result.Proband := gIntReserve133;
  Result.Generationen := gIntWert139;
  Result.RasterMaximum := gIntWert137;
  Result.MaxX := gIntWert136;
  Result.MaxY := gIntWert138;
  Result.MitKekule := gIntWert12 = 1;
  Result.MitNummer := gIntWert122 = 1;
  Result.MitID := gIntWert123 = 1;
  Result.MitBild := gSuchZaehler = 1;
end;

procedure SchreibeGrafikZeichnenAltzustand(const AZustand: TGrafikZeichnenZustand);
begin
  gIntWert1319 := AZustand.Masse.ScrollX;
  gIntWert1320 := AZustand.Masse.ScrollY;
  gIntWert137 := AZustand.RasterMaximum;
  gIntWert136 := AZustand.MaxX;
  gIntWert138 := AZustand.MaxY;
end;

function LeseGrafikLayoutAltzustand: TGrafikLayoutZustand;
begin
  Result.Zeichnen := LeseGrafikZeichnenAltzustand;
  Result.QuellX := @gArrWert13;
  Result.QuellY := @gArrWert132;
  Result.VorfahrenKoordinaten := @gObjWert133;
  Result.TextSlots := @gChartTextSlots;
  Result.Modus := gModus;
  Result.Schrift := gStrWert13;
  Result.Religion := gIntWert126 = 1;
  Result.Beruf := gIntWert124 = 1;
  Result.Hausname := gIntWert125 = 1;
  Result.Zusatzbreite := gIntWert1312;
  Result.TextAnzahl := gIntWert1321;
end;

procedure SchreibeGrafikLayoutAltzustand(const AZustand: TGrafikLayoutZustand);
begin
  SchreibeGrafikZeichnenAltzustand(AZustand.Zeichnen);
  gIntWert1313 := AZustand.Zeichnen.Masse.RandY;
  gIntWert1314 := AZustand.Zeichnen.Masse.RandX;
  gChartXAbstand := AZustand.Zeichnen.Masse.AbstandX;
  gChartYAbstand := AZustand.Zeichnen.Masse.AbstandY;
  gIntWert1311 := AZustand.Zeichnen.Masse.BoxBreite;
  gIntWert1316 := AZustand.Zeichnen.Masse.Einzug;
  gIntWert1322 := AZustand.Zeichnen.Masse.Textzeilen;
  gIntWert135 := AZustand.Zeichnen.Masse.Zeilenhoehe;
  gNumWert132 := AZustand.Zeichnen.Skala;
  gIntWert1321 := AZustand.TextAnzahl;
end;

end.
