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
procedure LoeseNachfahrenElternzeilenAuf(var ARaster: TChartRows; AAnzahl: Integer);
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

procedure LoeseNachfahrenElternzeilenAuf(var ARaster: TChartRows; AAnzahl: Integer);
var
  kind, zeile, partner, vater, mutter, vaterZeile, mutterZeile,
    vaterTreffer, mutterTreffer, paarTreffer, paarVater, paarMutter: Integer;
begin
  for kind := 1 to AAnzahl - 1 do
  begin
    vater := ARaster[kind][7];
    mutter := ARaster[kind][8];
    vaterZeile := 0;
    mutterZeile := 0;
    vaterTreffer := 0;
    mutterTreffer := 0;
    paarTreffer := 0;
    paarVater := 0;
    paarMutter := 0;
    if (vater > 0) or (mutter > 0) then
      for zeile := 1 to AAnzahl - 1 do
        if (ARaster[zeile][3] > 0) and
           (ARaster[zeile][5] = ARaster[kind][5] - 1) then
        begin
          if (vater > 0) and (ARaster[zeile][3] = vater) then
          begin
            Inc(vaterTreffer);
            vaterZeile := zeile;
          end;
          if (mutter > 0) and (ARaster[zeile][3] = mutter) then
          begin
            Inc(mutterTreffer);
            mutterZeile := zeile;
          end;
          partner := ARaster[zeile][10];
          if (vater > 0) and (mutter > 0) and (vater <> mutter) and
             (ARaster[zeile][11] > 0) and (partner > 0) and
             (partner < AAnzahl) and
             (ARaster[partner][5] = ARaster[zeile][5]) then
          begin
            if (ARaster[partner][3] = vater) and
               (ARaster[zeile][3] = mutter) then
            begin
              Inc(paarTreffer);
              paarVater := partner;
              paarMutter := zeile;
            end
            else if (ARaster[partner][3] = mutter) and
                    (ARaster[zeile][3] = vater) then
            begin
              Inc(paarTreffer);
              paarVater := zeile;
              paarMutter := partner;
            end;
          end;
        end;
    if paarTreffer = 1 then
    begin
      vaterZeile := paarVater;
      mutterZeile := paarMutter;
    end
    else if paarTreffer > 1 then
    begin
      vaterZeile := 0;
      mutterZeile := 0;
    end
    else
    begin
      if vaterTreffer <> 1 then vaterZeile := 0;
      if mutterTreffer <> 1 then mutterZeile := 0;
    end;
    ARaster[kind][7] := vaterZeile;
    ARaster[kind][8] := mutterZeile;
    RasterKurztext(ARaster, kind, 316)^ := '*';
    RasterKurztext(ARaster, kind, 318)^ := '*';
  end;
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
