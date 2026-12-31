unit AHW52VorfahrenGrafikLayoutTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TVorfahrenGrafikLayoutTests = class(TTestCase)
  published
    procedure ZentriertOrdnetVorfahren;
    procedure ZentriertLaesstEinzelneElternZu;
    procedure LueckenfuellungHalbspalten;
    procedure HalbspaltenGeometrie;
  end;

implementation

uses
  SysUtils, AHNVerwandtschaftsLayout, AHNVerwandtschaftsRaster;

procedure BaueVollstaendigenBaum(var ARaster: TChartRows; AGenerationen: Integer);
var
  Zeile, LetzteZeile, Generation, Erste, Anzahl: Integer;
begin
  FillChar(ARaster, SizeOf(ARaster), 0);
  LetzteZeile := (1 shl AGenerationen) - 1;
  for Zeile := 1 to LetzteZeile do
  begin
    ARaster[Zeile][2] := Zeile;
    ARaster[Zeile][3] := Zeile;
    if Zeile * 2 <= LetzteZeile then
    begin
      ARaster[Zeile][7] := Zeile * 2;
      ARaster[Zeile][8] := Zeile * 2 + 1;
    end;
  end;
  Generation := 1;
  Erste := 1;
  while Erste <= LetzteZeile do
  begin
    Anzahl := 1 shl (Generation - 1);
    for Zeile := Erste to Erste + Anzahl - 1 do
      ARaster[Zeile][5] := Generation;
    Inc(Generation);
    Inc(Erste, Anzahl);
  end;
end;

procedure TVorfahrenGrafikLayoutTests.ZentriertOrdnetVorfahren;
var
  Raster: ^TChartRows;
begin
  New(Raster);
  try
    BaueVollstaendigenBaum(Raster^, 3);
    OrdneVorfahrenZentriert(Raster^);
    AssertEquals(5, Raster^[1][0]);
    AssertEquals(3, Raster^[2][0]);
    AssertEquals(7, Raster^[3][0]);
    AssertEquals(2, Raster^[4][0]);
    AssertEquals(4, Raster^[5][0]);
    AssertEquals(6, Raster^[6][0]);
    AssertEquals(8, Raster^[7][0]);
    AssertEquals(2 * Raster^[1][0], Raster^[2][0] + Raster^[3][0]);
    AssertEquals(2 * Raster^[2][0], Raster^[4][0] + Raster^[5][0]);
    AssertEquals(2 * Raster^[3][0], Raster^[6][0] + Raster^[7][0]);
  finally
    Dispose(Raster);
  end;
end;

procedure TVorfahrenGrafikLayoutTests.ZentriertLaesstEinzelneElternZu;
var
  Raster: ^TChartRows;
begin
  New(Raster);
  try
    FillChar(Raster^, SizeOf(Raster^), 0);
    Raster^[1][2] := 1;
    Raster^[1][3] := 1;
    Raster^[1][7] := 2;
    Raster^[1][5] := 1;
    Raster^[2][2] := 2;
    Raster^[2][3] := 2;
    Raster^[2][5] := 2;
    OrdneVorfahrenZentriert(Raster^);
    AssertEquals(2, Raster^[1][0]);
    AssertEquals(2, Raster^[2][0]);
  finally
    Dispose(Raster);
  end;
end;

procedure TVorfahrenGrafikLayoutTests.LueckenfuellungHalbspalten;
var
  Raster: ^TChartRows;
begin
  New(Raster);
  try
    BaueVollstaendigenBaum(Raster^, 3);
    OrdneVorfahrenZentriert(Raster^);
    OrdneVorfahrenLueckenfuellung(Raster^, 1);
    AssertEquals(2, Raster^[1][0]);
    AssertEquals(2, Raster^[2][0]);
    AssertEquals(9, Raster^[3][0]);
    AssertEquals(2, Raster^[4][0]);
    AssertEquals(5, Raster^[5][0]);
    AssertEquals(8, Raster^[6][0]);
    AssertEquals(12, Raster^[7][0]);
    BaueVollstaendigenBaum(Raster^, 3);
    OrdneVorfahrenZentriert(Raster^);
    OrdneVorfahrenLueckenfuellung(Raster^, 2);
    AssertEquals(2, Raster^[1][0]);
    AssertEquals(2, Raster^[2][0]);
    AssertEquals(8, Raster^[3][0]);
    AssertEquals(2, Raster^[4][0]);
    AssertEquals(4, Raster^[5][0]);
    AssertEquals(6, Raster^[6][0]);
    AssertEquals(10, Raster^[7][0]);
  finally
    Dispose(Raster);
  end;
end;

procedure TVorfahrenGrafikLayoutTests.HalbspaltenGeometrie;
var
  Original, Ziel: ^TChartRows;
  Masse: TGrafikRasterMasse;
begin
  New(Original);
  New(Ziel);
  try
    FillChar(Original^, SizeOf(Original^), 0);
    FillChar(Ziel^, SizeOf(Ziel^), 0);
    Original^[1][0] := 5;
    Original^[1][1] := 3;
    Original^[1][2] := 1;
    Original^[1][3] := 7;
    Masse := Default(TGrafikRasterMasse);
    Masse.BoxBreite := 100;
    Masse.AbstandX := 20;
    Masse.Textzeilen := 4;
    Masse.Zeilenhoehe := 15;
    Masse.Einzug := 7;
    Masse.AbstandY := 10;
    Masse.RandX := 10;
    Masse.RandY := 5;
    Masse.ScrollX := 0;
    Masse.ScrollY := 0;
    BereiteVorfahrenZeileVor(Original^, Ziel^, 1, 1, Masse, False);
    AssertEquals(490, Ziel^[1][0]);
    AssertEquals(2 * (4 * 15 + 15 + 7 + 10) + 5, Ziel^[1][1]);
    BereiteVorfahrenZeileVor(Original^, Ziel^, 1, 1, Masse, True);
    AssertEquals(190, Ziel^[1][0]);
    AssertEquals(7, Ziel^[1][3]);
    AssertEquals(1, Ziel^[1][2]);
  finally
    Dispose(Ziel);
    Dispose(Original);
  end;
end;

initialization
  RegisterTest(TVorfahrenGrafikLayoutTests);

end.
