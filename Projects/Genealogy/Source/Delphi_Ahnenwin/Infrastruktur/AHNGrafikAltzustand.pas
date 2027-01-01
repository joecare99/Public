unit AHNGrafikAltzustand;

interface

uses AHNGrafikZeichnenSitzung, AHNGrafikLayoutSitzung,
  AHNGrafikErmittlungSitzung, AHNGrafikSpiegelSitzung,
  AHNVerwandtschaftsRaster;

function LeseGrafikZeichnenAltzustand: TGrafikZeichnenZustand;
procedure SchreibeGrafikZeichnenAltzustand(const AZustand: TGrafikZeichnenZustand;
  AVorfahren: Boolean);
function LeseGrafikLayoutAltzustand: TGrafikLayoutZustand;
procedure SchreibeGrafikLayoutAltzustand(const AZustand: TGrafikLayoutZustand;
  AVorfahren: Boolean);
function LeseGrafikErmittlungAltzustand: TGrafikErmittlungZustand;
procedure SchreibeGrafikErmittlungAltzustand(const AZustand: TGrafikErmittlungZustand;
  AVorfahren: Boolean);
procedure SchreibeGrafikBitmapAltzustand(const AMasse: TGrafikBitmapMasse);
function LeseGrafikSpiegelAltzustand: TGrafikSpiegelZustand;
procedure SchreibeGrafikSpiegelAltzustand(const AZustand: TGrafikSpiegelZustand);
procedure InitialisiereGrafikAltzustand;
procedure BereiteGrafikAltzustandVor;
procedure StarteGrafikAltzustand;

implementation

uses AHNGlobals, AHNGrafikVorbereitungModell;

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
  if Pos('Nachgr', gModus) > 0 then
    Result.Halbspalten := gGrafikNachfahrenZentriert or
      (gGrafikNachfahrenLueckenHalbspalten > 0)
  else
    Result.Halbspalten := gGrafikVorfahrenZentriert or
      (gGrafikVorfahrenLueckenHalbspalten > 0);
end;

procedure SchreibeGrafikZeichnenAltzustand(const AZustand: TGrafikZeichnenZustand;
  AVorfahren: Boolean);
begin
  gIntWert1319 := AZustand.Masse.ScrollX;
  gIntWert1320 := AZustand.Masse.ScrollY;
  if not AVorfahren then gIntWert137 := AZustand.RasterMaximum;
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
  if Pos('Nachgr', gModus) > 0 then
  begin
    Result.Zentriert := gGrafikNachfahrenZentriert;
    Result.LueckenHalbspalten := gGrafikNachfahrenLueckenHalbspalten;
  end
  else
  begin
    Result.Zentriert := gGrafikVorfahrenZentriert;
    Result.LueckenHalbspalten := gGrafikVorfahrenLueckenHalbspalten;
  end;
end;

procedure SchreibeGrafikLayoutAltzustand(const AZustand: TGrafikLayoutZustand;
  AVorfahren: Boolean);
begin
  if AVorfahren then
  begin
    gGrafikVorfahrenZentriert := AZustand.Zentriert;
    gGrafikVorfahrenLueckenHalbspalten := AZustand.LueckenHalbspalten;
  end
  else
  begin
    gGrafikNachfahrenZentriert := AZustand.Zentriert;
    gGrafikNachfahrenLueckenHalbspalten := AZustand.LueckenHalbspalten;
  end;
  gIntWert1319 := AZustand.Zeichnen.Masse.ScrollX;
  gIntWert1320 := AZustand.Zeichnen.Masse.ScrollY;
  gIntWert137 := AZustand.Zeichnen.RasterMaximum;
  if not AVorfahren then gIntWert138 := AZustand.Zeichnen.MaxY;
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

function LeseGrafikErmittlungAltzustand: TGrafikErmittlungZustand;
begin
  Result.Layout := LeseGrafikLayoutAltzustand;
  Result.WunschGenerationen := gIntWert132;
  Result.Generation := gIntWert1310;
  Result.Jahresfilter := gJahresFilter;
  Result.Verschiebung := gNumWert13;
  Result.Verschiedene := 0;
  Result.Gefunden := False;
  Result.Erfolgreich := False;
end;

procedure SchreibeGrafikErmittlungAltzustand(const AZustand: TGrafikErmittlungZustand;
  AVorfahren: Boolean);
begin
  gIntReserve133 := AZustand.Layout.Zeichnen.Proband;
  gIntWert132 := AZustand.WunschGenerationen;
  if not AVorfahren or AZustand.Erfolgreich then
    gIntWert1315 := AZustand.Layout.Zeichnen.Anzahl;
  gIntWert136 := AZustand.Layout.Zeichnen.MaxX;
  gIntWert1311 := AZustand.Layout.Zeichnen.Masse.BoxBreite;
  if AVorfahren then
  begin
    gNumWert13 := AZustand.Verschiebung;
    gIntWert138 := AZustand.Layout.Zeichnen.MaxY;
  end
  else
  begin
    gNumWert132 := AZustand.Layout.Zeichnen.Skala;
    gIntWert1321 := AZustand.Layout.TextAnzahl;
    gIntWert1322 := AZustand.Layout.Zeichnen.Masse.Textzeilen;
    gChartXAbstand := AZustand.Layout.Zeichnen.Masse.AbstandX;
    gChartYAbstand := AZustand.Layout.Zeichnen.Masse.AbstandY;
    if AZustand.Gefunden then
    begin
      gIntWert135 := AZustand.Layout.Zeichnen.Masse.Zeilenhoehe;
      gIntWert1313 := AZustand.Layout.Zeichnen.Masse.RandY;
      gIntWert1314 := AZustand.Layout.Zeichnen.Masse.RandX;
    end;
  end;
  if AZustand.Erfolgreich and (AVorfahren or AZustand.Gefunden) then
  begin
    gIntWert1310 := AZustand.Generation;
    gIntWert139 := AZustand.Layout.Zeichnen.Generationen;
  end;
end;

procedure SchreibeGrafikBitmapAltzustand(const AMasse: TGrafikBitmapMasse);
begin
  gIntWert1317 := AMasse.MaximumX;
  gIntWert1318 := AMasse.MaximumY;
end;

function LeseGrafikSpiegelAltzustand: TGrafikSpiegelZustand;
begin
  Result.Personen := @gPersonenSpiegel;
  Result.Knoten := @gObjWert13;
  Result.Generationstexte := @gStrTextWert13;
  Result.WunschGenerationen := gIntWert132;
  Result.Zeilenhoehe := gChartZeilenHoehe;
end;

procedure SchreibeGrafikSpiegelAltzustand(const AZustand: TGrafikSpiegelZustand);
begin
  gIntWert132 := AZustand.WunschGenerationen;
  gChartZeilenHoehe := AZustand.Zeilenhoehe;
end;

procedure InitialisiereGrafikAltzustand;
begin
  gGrafikVorfahrenZentriert := False;
  gGrafikVorfahrenLueckenHalbspalten := 0;
  gGrafikNachfahrenZentriert := False;
  gGrafikNachfahrenLueckenHalbspalten := 0;
  gIntWert1323 := $35C;
  gIntWert1324 := $258;
  gIntWert136 := 0;
  gIntWert138 := 0;
  gIntWert135 := 0;
  gIntWert1322 := 0;
end;

procedure BereiteGrafikAltzustandVor;
begin
  gIntWert1325 := 0;
  gNumWert132 := 1.0;
  gStrWert13 := 'Arial';
end;

procedure StarteGrafikAltzustand;
var
  Werte: TGrafikInitialwerte;
begin
  Werte := BerechneGrafikInitialwerte;
  gIntWert133 := 0;
  gIntWert134 := 0;
  gGrafikSkala := Werte.Skala;
  gIntWert1 := Werte.Schriftgroesse;
  gIntWert1312 := Werte.Zusatzbreite;
  gIntWert1311 := Werte.Kastenbreite;
end;

end.
