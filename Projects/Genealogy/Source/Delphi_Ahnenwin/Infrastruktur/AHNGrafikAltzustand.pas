unit AHNGrafikAltzustand;

interface

uses AHNGrafikZeichnenSitzung;

function LeseGrafikZeichnenAltzustand: TGrafikZeichnenZustand;
procedure SchreibeGrafikZeichnenAltzustand(const AZustand: TGrafikZeichnenZustand);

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

end.
