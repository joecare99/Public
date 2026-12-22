unit AHNVerwandtschaftsRaster;

interface

uses AHNVerwandtschaftsLayout;

type
  TGrafikRasterMasse = record
    BoxBreite, Textzeilen, Zeilenhoehe, AbstandX, AbstandY: Integer;
    Einzug, RandX, RandY, ScrollX, ScrollY: Integer;
  end;

procedure BereiteNachfahrenZeileVor(const AOriginal: TChartRows;
  var AZiel: TChartRows; AZeile: Integer; const AMasse: TGrafikRasterMasse;
  var AMaxX: Integer);
procedure BereiteVorfahrenZeileVor(const AOriginal: TChartRows;
  var AZiel: TChartRows; AZeile, AXStart: Integer;
  const AMasse: TGrafikRasterMasse);
procedure OrdneNachfahrenElternZu(var ARaster: TChartRows; AZeile: Integer);
procedure OrdneNachfahrenPartnerZu(var ARaster: TChartRows; AZeile: Integer);

implementation

uses SysUtils;

function RasterText(var ARaster: TChartRows; AZeile, ASpalte: Integer): PAnsiString;
begin
  Result := PAnsiString(PAnsiChar(@ARaster) + 408 * AZeile + 4 * ASpalte);
end;

function RasterKurztext(var ARaster: TChartRows; AZeile, AOffset: Integer): PShortString;
begin
  Result := PShortString(PAnsiChar(@ARaster) + 408 * AZeile + AOffset);
end;

procedure OrdneNachfahrenElternZu(var ARaster: TChartRows; AZeile: Integer);
var
  I: Integer;
begin
  I := 1;
  while ARaster[I][2] > 0 do
  begin
    if (ARaster[I][7] > 0) and (ARaster[I][7] = ARaster[AZeile][3]) and
      (RasterKurztext(ARaster, I, 316)^ <> '*') then
    begin
      ARaster[I][7] := AZeile;
      RasterKurztext(ARaster, I, 316)^ := '*';
    end;
    if (ARaster[I][8] > 0) and (ARaster[I][8] = ARaster[AZeile][3]) and
      (RasterKurztext(ARaster, I, 318)^ <> '*') then
    begin
      ARaster[I][8] := AZeile;
      RasterKurztext(ARaster, I, 318)^ := '*';
    end;
    Inc(I);
  end;
end;

procedure OrdneNachfahrenPartnerZu(var ARaster: TChartRows; AZeile: Integer);
var
  I: Integer;
begin
  I := 1;
  while ARaster[I][2] > 0 do
  begin
    if (ARaster[I][10] > 0) and (ARaster[I][10] = ARaster[AZeile][3]) and
      (RasterKurztext(ARaster, I, 320)^ <> '*') then
    begin
      ARaster[I][10] := I - 1;
      RasterKurztext(ARaster, I, 320)^ := '*';
    end;
    Inc(I);
  end;
end;

procedure BereiteVorfahrenZeileVor(const AOriginal: TChartRows;
  var AZiel: TChartRows; AZeile, AXStart: Integer;
  const AMasse: TGrafikRasterMasse);
var
  I: Integer;
  Quelle: ^TChartRows;
begin
  Quelle := @AOriginal;
  AZiel[AZeile][2] := AOriginal[AZeile][2];
  AZiel[AZeile][3] := AOriginal[AZeile][3];
  AZiel[AZeile][5] := AOriginal[AZeile][5];
  RasterKurztext(AZiel, AZeile, 193)^ := RasterKurztext(Quelle^, AZeile, 193)^;
  AZiel[AZeile][14] := AOriginal[AZeile][14];
  AZiel[AZeile][15] := AOriginal[AZeile][15];
  AZiel[AZeile][16] := (AZiel[AZeile][16] and Longint($FFFF0000)) or
    (AOriginal[AZeile][16] and $0000FFFF);
  RasterKurztext(AZiel, AZeile, 152)^ := RasterKurztext(Quelle^, AZeile, 152)^;
  AZiel[AZeile][10] := AOriginal[AZeile][10];
  AZiel[AZeile][11] := AOriginal[AZeile][11];
  for I := 0 to 19 do
    RasterText(AZiel, AZeile, 18 + I)^ :=
      RasterText(Quelle^, AZeile, 18 + I)^;
  AZiel[AZeile][7] := AOriginal[AZeile][7];
  AZiel[AZeile][8] := AOriginal[AZeile][8];
  RasterKurztext(AZiel, AZeile, 322)^ := RasterKurztext(Quelle^, AZeile, 322)^;
  AZiel[AZeile][0] := (AOriginal[AZeile][0] - AXStart) *
    (AMasse.BoxBreite + AMasse.AbstandX) + AMasse.RandX - AMasse.ScrollX;
  AZiel[AZeile][1] := (AOriginal[AZeile][1] - 1) *
    (AMasse.Textzeilen * AMasse.Zeilenhoehe + AMasse.Zeilenhoehe +
    AMasse.Einzug + AMasse.AbstandY) + AMasse.RandY - AMasse.ScrollY;
end;

procedure BereiteNachfahrenZeileVor(const AOriginal: TChartRows;
  var AZiel: TChartRows; AZeile: Integer; const AMasse: TGrafikRasterMasse;
  var AMaxX: Integer);
var
  I: Integer;
  Quelle: ^TChartRows;
begin
  Quelle := @AOriginal;
  AZiel[AZeile][2] := AOriginal[AZeile][2];
  AZiel[AZeile][3] := AOriginal[AZeile][3];
  AZiel[AZeile][5] := AOriginal[AZeile][5];
  RasterKurztext(AZiel, AZeile, 193)^ :=
    UpperCase(RasterKurztext(Quelle^, AZeile, 193)^);
  AZiel[AZeile][7] := AOriginal[AZeile][7];
  AZiel[AZeile][8] := AOriginal[AZeile][8];
  for I := 0 to 19 do
    RasterText(AZiel, AZeile, 18 + I)^ :=
      RasterText(Quelle^, AZeile, 18 + I)^;
  RasterKurztext(AZiel, AZeile, 152)^ := RasterKurztext(Quelle^, AZeile, 152)^;
  AZiel[AZeile][9] := AOriginal[AZeile][9];
  AZiel[AZeile][10] := AOriginal[AZeile][10];
  AZiel[AZeile][11] := AOriginal[AZeile][11];
  RasterKurztext(AZiel, AZeile, 322)^ := RasterKurztext(Quelle^, AZeile, 322)^;
  AZiel[AZeile][12] := AOriginal[AZeile][12];
  AZiel[AZeile][0] := (AOriginal[AZeile][0] - 1) *
    (AMasse.BoxBreite + AMasse.AbstandX) + AMasse.RandX - AMasse.ScrollX;
  AZiel[AZeile][1] := (AOriginal[AZeile][1] - 1) *
    (AMasse.Textzeilen * AMasse.Zeilenhoehe + AMasse.Zeilenhoehe +
    AMasse.AbstandY + AMasse.Einzug) + AMasse.RandY - AMasse.ScrollY;
  if AOriginal[AZeile][0] > AMaxX then AMaxX := AOriginal[AZeile][0];
end;

end.
