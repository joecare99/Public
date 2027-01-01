unit AHNVerwandtschaftsRaster;

interface

uses AHNVerwandtschaftsLayout;

type
  TGrafikRasterMasse = record
    BoxBreite, Textzeilen, Zeilenhoehe, AbstandX, AbstandY: Integer;
    Einzug, RandX, RandY, ScrollX, ScrollY: Integer;
  end;
  TGrafikBitmapMasse = record
    MaximumX, MaximumY, Breite, Hoehe: Integer;
  end;
  TGrafikScrollGrenzen = record
    X, Y: Integer;
  end;

function BerechneGrafikBitmapMasse(const ARaster: TChartRows;
  const AMasse: TGrafikRasterMasse): TGrafikBitmapMasse;
function BerechneGrafikScrollGrenzen(const AMasse: TGrafikRasterMasse;
  ASpalten, AZeilen: Integer): TGrafikScrollGrenzen;
procedure BereiteNachfahrenZeileVor(const AOriginal: TChartRows;
  var AZiel: TChartRows; AZeile: Integer; const AMasse: TGrafikRasterMasse;
  var AMaxX: Integer; AVertikal: Boolean = True;
  AHalbspalten: Boolean = False);
procedure BereiteVorfahrenZeileVor(const AOriginal: TChartRows;
  var AZiel: TChartRows; AZeile, AXStart: Integer;
  const AMasse: TGrafikRasterMasse; AHalbspalten: Boolean = False);
procedure AktualisiereNachfahrenGrenzen(const ARaster: TChartRows;
  AZeile: Integer; const AMasse: TGrafikRasterMasse; AVertikal: Boolean;
  var AMaxX, AMaxY: Integer);
procedure VerschiebeVorfahrenRaster(var ARaster: TChartRows;
  const AMasse: TGrafikRasterMasse);
procedure AktualisiereVorfahrenGrenzen(const ARaster: TChartRows;
  AZeile: Integer; const AMasse: TGrafikRasterMasse; AVertikal: Boolean;
  var AMaxX, AMaxY: Integer);
procedure UebertrageVorfahrenKoordinaten(var AZiel: TChartRows;
  const AQuelle: array of Integer);
function VorfahrenRasterMaximum(const ARaster: TChartRows; ASpalte: Integer): Integer;
procedure NormalisiereVorfahrenErmittlung(var ARaster: TChartRows;
  var AQuellKoordinaten: array of Integer; const AModus: AnsiString;
  AGeneration, AAnzeigeGenerationen, AGrenze: Integer; var AMaxY: Integer);
procedure InitialisiereNachfahrenRaster(var ARasterA, ARasterB: TChartRows);
function SchliesseNachfahrenRasterAb(const ARaster: TChartRows;
  var AQuellX, AQuellY: array of Integer): Integer;
procedure OrdneHistorischeNachfahrenVertikal(var ARaster: TChartRows;
  var AQuellX, AQuellY: array of Integer; AGenerationen, AAnzahl: Integer;
  const AVerarbeiteteListe: AnsiString; out AMaxX, AMaxY: Integer;
  AZentriert: Boolean = False; AHalbspalten: Integer = 0);
procedure OrdneHistorischeNachfahrenHorizontal(var ARaster: TChartRows;
  AGenerationen, AAnzahl: Integer; out AMaxX, AMaxY: Integer;
  AZentriert: Boolean = False; AHalbspalten: Integer = 0);
procedure LoeseNachfahrenElternzeilenAuf(var ARaster: TChartRows; AAnzahl: Integer);
procedure OrdneNachfahrenElternZu(var ARaster: TChartRows; AZeile: Integer);
procedure OrdneNachfahrenPartnerZu(var ARaster: TChartRows; AZeile: Integer);

implementation

uses SysUtils, AHNVerwandtschaftsFormat;

function BerechneGrafikScrollGrenzen(const AMasse: TGrafikRasterMasse;
  ASpalten, AZeilen: Integer): TGrafikScrollGrenzen;
begin
  Result.X := ASpalten * (AMasse.BoxBreite + AMasse.AbstandX) + AMasse.RandX;
  Result.Y := (AMasse.Textzeilen * AMasse.Zeilenhoehe + AMasse.AbstandY +
    AMasse.Zeilenhoehe + AMasse.Einzug) * AZeilen + AMasse.RandY;
end;

function BerechneGrafikBitmapMasse(const ARaster: TChartRows;
  const AMasse: TGrafikRasterMasse): TGrafikBitmapMasse;
var
  Zeile: Integer;
begin
  Result.MaximumX := 0;
  Result.MaximumY := 0;
  Zeile := 1;
  while Zeile <= High(ARaster) do
  begin
    if ARaster[Zeile][2] <= 0 then Break;
    if ARaster[Zeile][0] > Result.MaximumX then
      Result.MaximumX := ARaster[Zeile][0];
    if ARaster[Zeile][1] > Result.MaximumY then
      Result.MaximumY := ARaster[Zeile][1];
    Inc(Zeile);
  end;
  Result.Breite := (AMasse.BoxBreite + AMasse.AbstandX) *
    Result.MaximumX + AMasse.RandY;
  Result.Hoehe := (AMasse.Textzeilen * AMasse.Zeilenhoehe +
    AMasse.Zeilenhoehe + AMasse.Einzug + AMasse.AbstandY) *
    Result.MaximumY + AMasse.RandX;
end;

function RasterText(var ARaster: TChartRows; AZeile, ASpalte: Integer): PAnsiString;
begin
  Result := PAnsiString(PAnsiChar(@ARaster) + 408 * AZeile + 4 * ASpalte);
end;

function RasterKurztext(var ARaster: TChartRows; AZeile, AOffset: Integer): PShortString;
begin
  Result := PShortString(PAnsiChar(@ARaster) + 408 * AZeile + AOffset);
end;

procedure InitialisiereNachfahrenRaster(var ARasterA, ARasterB: TChartRows);
var
  I: Integer;
begin
  for I := High(ARasterA) downto 1 do
  begin
    ARasterA[I][0] := 0;
    ARasterA[I][1] := 0;
    ARasterA[I][2] := 0;
    ARasterA[I][3] := 0;
    ARasterA[I][5] := 0;
    ARasterA[I][7] := 0;
    ARasterA[I][8] := 0;
    ARasterA[I][10] := 0;
    ARasterA[I][11] := 0;
    ARasterA[I][12] := 0;
    RasterKurztext(ARasterA, I, 316)^ := #0;
    RasterKurztext(ARasterA, I, 318)^ := #0;
    RasterKurztext(ARasterA, I, 320)^ := #0;
    RasterKurztext(ARasterA, I, 322)^ := #0;
    ARasterB[I][0] := 0;
    ARasterB[I][1] := 0;
    ARasterB[I][2] := 0;
    ARasterB[I][3] := 0;
    ARasterB[I][5] := 0;
    ARasterB[I][7] := 0;
    ARasterB[I][8] := 0;
    ARasterB[I][9] := 0;
    ARasterB[I][10] := 0;
    ARasterB[I][11] := 0;
    ARasterB[I][12] := 0;
    RasterKurztext(ARasterB, I, 316)^ := #0;
    RasterKurztext(ARasterB, I, 318)^ := #0;
    RasterKurztext(ARasterB, I, 320)^ := #0;
    RasterKurztext(ARasterB, I, 322)^ := #0;
  end;
end;

function SchliesseNachfahrenRasterAb(const ARaster: TChartRows;
  var AQuellX, AQuellY: array of Integer): Integer;
var
  Zeile: Integer;
begin
  Result := 0;
  Zeile := 1;
  while Zeile <= High(ARaster) do
  begin
    if ARaster[Zeile][2] <= 0 then Break;
    if ARaster[Zeile][5] > Result then Result := ARaster[Zeile][5];
    AQuellX[Zeile] := ARaster[Zeile][0];
    AQuellY[Zeile] := ARaster[Zeile][1];
    Inc(Zeile);
  end;
end;

procedure UebertrageVorfahrenKoordinaten(var AZiel: TChartRows;
  const AQuelle: array of Integer);
var
  Zeile, Quelle: Integer;
begin
  for Zeile := 1 to High(AZiel) do
  begin
    Quelle := 102 * (Zeile - 1);
    AZiel[Zeile][2] := AQuelle[Quelle + 2];
    AZiel[Zeile][0] := AQuelle[Quelle];
    AZiel[Zeile][1] := AQuelle[Quelle + 1];
  end;
end;

function VorfahrenRasterMaximum(const ARaster: TChartRows; ASpalte: Integer): Integer;
var
  Zeile: Integer;
begin
  Result := 0;
  Zeile := 1;
  while Zeile <= High(ARaster) do
  begin
    if ARaster[Zeile][2] <= 0 then Break;
    if ARaster[Zeile][ASpalte] > Result then Result := ARaster[Zeile][ASpalte];
    Inc(Zeile);
  end;
  Dec(Result);
end;

procedure NormalisiereVorfahrenErmittlung(var ARaster: TChartRows;
  var AQuellKoordinaten: array of Integer; const AModus: AnsiString;
  AGeneration, AAnzeigeGenerationen, AGrenze: Integer; var AMaxY: Integer);
var
  Zeile: Integer;
begin
  if AGeneration - AAnzeigeGenerationen - 1 = 0 then Exit;
  if (AModus <> 'Vorgr1') and (AModus <> 'Vorgr2') then Exit;
  AMaxY := 0;
  Zeile := 1;
  while Zeile <= High(ARaster) do
  begin
    if ARaster[Zeile][2] <= 0 then Break;
    if (AModus = 'Vorgr2') and (ARaster[Zeile][5] > AAnzeigeGenerationen) then
      Break;
    if AModus = 'Vorgr1' then
      ARaster[Zeile][1] := ARaster[Zeile][1] - AAnzeigeGenerationen + AGeneration
    else
    begin
      ARaster[Zeile][1] := ARaster[Zeile][1] + AGeneration - AGrenze;
      AQuellKoordinaten[102 * (Zeile - 1) + 1] := ARaster[Zeile][1];
    end;
    if ARaster[Zeile][1] > AMaxY then AMaxY := ARaster[Zeile][1];
    Inc(Zeile);
  end;
end;

procedure VerschiebeVorfahrenRaster(var ARaster: TChartRows;
  const AMasse: TGrafikRasterMasse);
var
  Zeile, Minimum: Integer;
begin
  Minimum := 100000;
  Zeile := 1;
  while ARaster[Zeile][2] > 0 do
  begin
    if (ARaster[Zeile][3] > 0) and (Minimum > ARaster[Zeile][0]) then
      Minimum := ARaster[Zeile][0];
    Inc(Zeile);
  end;
  if Minimum > AMasse.RandX then
  begin
    Zeile := 1;
    while ARaster[Zeile][2] > 0 do
    begin
      if ARaster[Zeile][3] > 0 then
        ARaster[Zeile][0] := ARaster[Zeile][0] - AMasse.ScrollX -
          Minimum + AMasse.RandX;
      Inc(Zeile);
    end;
  end;
end;

procedure AktualisiereVorfahrenGrenzen(const ARaster: TChartRows;
  AZeile: Integer; const AMasse: TGrafikRasterMasse; AVertikal: Boolean;
  var AMaxX, AMaxY: Integer);
var
  X, Y: Integer;
begin
  if AVertikal then
  begin
    X := (ARaster[AZeile][0] - AMasse.RandX + AMasse.ScrollX) div
      (AMasse.BoxBreite + AMasse.AbstandY);
    Y := ARaster[AZeile][5];
  end
  else
  begin
    X := ARaster[AZeile][5];
    Y := (ARaster[AZeile][1] - AMasse.RandY + AMasse.ScrollY) div
      (AMasse.Textzeilen * AMasse.Zeilenhoehe + AMasse.AbstandY +
      AMasse.Zeilenhoehe + AMasse.Einzug);
  end;
  if X > AMaxX then AMaxX := X;
  if Y > AMaxY then AMaxY := Y;
end;

procedure AktualisiereNachfahrenGrenzen(const ARaster: TChartRows;
  AZeile: Integer; const AMasse: TGrafikRasterMasse; AVertikal: Boolean;
  var AMaxX, AMaxY: Integer);
var
  X, Y: Integer;
begin
  if AVertikal then
    Y := ARaster[AZeile][5]
  else
    Y := (ARaster[AZeile][1] - AMasse.RandY + AMasse.ScrollY) div
      (AMasse.Textzeilen * AMasse.Zeilenhoehe + AMasse.AbstandY +
      AMasse.Zeilenhoehe + AMasse.Einzug);
  X := (ARaster[AZeile][0] - AMasse.RandX + AMasse.ScrollX) div
    (AMasse.AbstandX + AMasse.BoxBreite);
  if Y > AMaxY then AMaxY := Y;
  if X > AMaxX then AMaxX := X;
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

function RasterFlachwert(var ARaster: TChartRows; AIndex: Integer): Integer;
begin
  Result := PInteger(PAnsiChar(@ARaster) + 4 * AIndex)^;
end;

procedure SetzeRasterFlachwert(var ARaster: TChartRows; AIndex, AWert: Integer);
begin
  PInteger(PAnsiChar(@ARaster) + 4 * AIndex)^ := AWert;
end;

procedure OrdneHistorischeNachfahrenVertikal(var ARaster: TChartRows;
  var AQuellX, AQuellY: array of Integer; AGenerationen, AAnzahl: Integer;
  const AVerarbeiteteListe: AnsiString; out AMaxX, AMaxY: Integer;
  AZentriert: Boolean; AHalbspalten: Integer);
var
  zeile, anzahl, generation, verarbeiteteZeile, generationZaehler, letzteZeile: Integer;
  textHilf1, textHilf2, textHilf3, paar1, paar2: AnsiString;
begin
  verarbeiteteZeile := 0;
  { 0056D129-222: mark pass for Vater d7 (zeile index) / Mutter d8,
    stopping at rows 1 .. 011AE344-1; bytes 316/318 flag AVerarbeiteteListe
    rows. Anchor edi = 011AE364 = zeile 1 d2: [edi] = d2(zeile),
    [edi+4] = d3(zeile). }
  if AAnzahl > 1 then                                         //0056D129-31
    for zeile := 1 to AAnzahl - 1 do
      if RasterFlachwert(ARaster, 102 * zeile + 2) > 0 then begin                    //0056D13F-47
        OrdneNachfahrenElternZu(ARaster, zeile);
      end;

  { 0056D224-2D4: d10 partner pass - the partner zeile index is the
    kindIndex's own index minus one, and x1/y1 are then synced back to
    the 'Nachgr2' sources AQuellX/0252C718 (converted anchors:
    [edi-8] = d0(zeile), [edi-4] = d1(zeile)). }
  if AAnzahl > 1 then                                         //0056D224-C
    for zeile := 1 to AAnzahl - 1 do
      if RasterFlachwert(ARaster, 102 * zeile + 2) > 0 then begin                    //0056D248-B
        OrdneNachfahrenPartnerZu(ARaster, zeile);
        AQuellX[zeile] := RasterFlachwert(ARaster, 102 * zeile);                 //0056D2AE
        AQuellY[zeile] := RasterFlachwert(ARaster, 102 * zeile + 1);             //0056D2B6
      end;

  { 0056D2D5-46A: alignment over father/mother pairs. Per zeile:
    paar1 = Num2Str(d7) + '*' + Num2Str(d8) is rebuilt first (it is
    built for every zeile - also for rows failing the d5/AVerarbeiteteListe
    checks, mirroring the listing). Anchor conversions: [ebx] = d7,
    [ebx+4] = d8, [ebx-8] = d5, [ebx-10] = d3, [ebx-1C] = d0 of the
    zeile; sub_0056CAD4 pushes overlapping siblings. }
  anzahl := Round(AGenerationen / 2) + 1;                            //0056D2D5-6
  if anzahl > 0 then                                                 //0056D2E7-9
    repeat
      if AGenerationen >= 1 then begin                              //0056D2F2-F7
        generation := AGenerationen;                                       //0056D300
        repeat
          letzteZeile := 0;                                             //0056D303
          if AAnzahl > 0 then begin                           //0056D316-A
            for zeile := 1 to AAnzahl do begin                  //0056D31B-450
              FormatiereGrafikNummer(RasterFlachwert(ARaster, 102 * zeile + 7), textHilf1);        //0056D31B-23
              FormatiereGrafikNummer(RasterFlachwert(ARaster, 102 * zeile + 8), textHilf2);       //0056D333-C
              paar1 := textHilf1 + '*' + textHilf2;                          //0056D347-40
              if RasterFlachwert(ARaster, 102 * zeile + 5) = generation then begin         //0056D354-60
                FormatiereGrafikNummer(RasterFlachwert(ARaster, 102 * zeile + 3), textHilf3);     //0056D366
                if Pos(textHilf3, AVerarbeiteteListe) = 0 then begin             //0056D36E-E
                  verarbeiteteZeile := RasterFlachwert(ARaster, 102 * zeile + 7);                 //0056D384
                  if RasterFlachwert(ARaster, 102 * zeile + 8) < verarbeiteteZeile then           //0056D386-C
                    verarbeiteteZeile := RasterFlachwert(ARaster, 102 * zeile + 8);
                  FormatiereGrafikNummer(RasterFlachwert(ARaster, 102 * zeile + 7), textHilf1);    //0056D395-D3B7
                  FormatiereGrafikNummer(RasterFlachwert(ARaster, 102 * zeile + 8), textHilf2);   //0056D3AD
                  paar2 := textHilf1 + '*' + textHilf2;                      //0056D3BB-6
                  if CompareStr(paar2, paar1) <> 0 then begin       //0056D3CB-9
                    if (verarbeiteteZeile > 0) and (verarbeiteteZeile <> letzteZeile) then begin        //0056D3DB-2
                      FormatiereGrafikNummer(RasterFlachwert(ARaster, 102 * zeile + 7), textHilf1); //0056D3EA
                      FormatiereGrafikNummer(RasterFlachwert(ARaster, 102 * zeile + 8), textHilf2); //0056D402
                      paar1 := textHilf1 + '*' + textHilf2;                  //0056D410
                      if RasterFlachwert(ARaster, 102 * verarbeiteteZeile) > RasterFlachwert(ARaster, 102 * zeile) then //0056D41D-2
                        SetzeRasterFlachwert(ARaster, 102 * zeile, RasterFlachwert(ARaster, 102 * verarbeiteteZeile)) //0056D43B-6
                      else
                        SetzeRasterFlachwert(ARaster, 102 * verarbeiteteZeile, RasterFlachwert(ARaster, 102 * zeile)); //0056D43B-D441
                      VerschiebeUeberlappendeNachfahren(ARaster, AGenerationen, AAnzahl);                                 //0056D448
                      letzteZeile := verarbeiteteZeile;                               //0056D44D
                    end;
                  end;
                end;
              end;
            end;
          end;
          Dec(generation);                                                 //0056D45D
        until generation <= 0;
      end;
      Dec(anzahl);                                                   //0056D531
    until anzahl <= 0;

  { 0056D46A-52B: alignment from generation 2 upward zeile by zeile - the
    verarbeiteteZeile + 1 guard skips rows already covered by the last AVerarbeiteteListe
    pair, then the d0 columns of both rows in a pair are equalized
    (max of both) before sub_0056CAD4. }
  if AGenerationen >= 2 then begin                                  //0056D46A-79
    anzahl := AGenerationen - 2;                                     //0056D470
    anzahl := anzahl + 1;                                             //0056D479
    generationZaehler := 2;                                                       //0056D47A
    repeat
      letzteZeile := 0;                                                 //0056D481
      if AAnzahl > 0 then begin                               //0056D486-91
        for zeile := 1 to AAnzahl do begin                      //0056D496-D51E
          if not ((verarbeiteteZeile + 1 >= RasterFlachwert(ARaster, 102 * zeile + 7)) and        //0056D49B-24
                  (verarbeiteteZeile + 1 >= RasterFlachwert(ARaster, 102 * zeile + 8))) then begin
            if RasterFlachwert(ARaster, 102 * zeile + 5) = generationZaehler then begin           //0056D4A7-AD
              FormatiereGrafikNummer(RasterFlachwert(ARaster, 102 * zeile + 3), textHilf1);        //0056D4AF
              if Pos(textHilf1, AVerarbeiteteListe) = 0 then begin                //0056D4BD-CD
                verarbeiteteZeile := RasterFlachwert(ARaster, 102 * zeile + 7);                   //0056D4CF-D6
                if RasterFlachwert(ARaster, 102 * zeile + 8) < verarbeiteteZeile then
                  verarbeiteteZeile := RasterFlachwert(ARaster, 102 * zeile + 8);
                if (verarbeiteteZeile > 0) and (verarbeiteteZeile <> letzteZeile) then begin            //0056D4DC-E3
                  if RasterFlachwert(ARaster, 102 * verarbeiteteZeile) > RasterFlachwert(ARaster, 102 * zeile) then //0056D4E5-1
                    SetzeRasterFlachwert(ARaster, 102 * zeile, RasterFlachwert(ARaster, 102 * verarbeiteteZeile)) //0056D503
                  else
                    SetzeRasterFlachwert(ARaster, 102 * verarbeiteteZeile, RasterFlachwert(ARaster, 102 * zeile)); //0056D503-9
                  VerschiebeUeberlappendeNachfahren(ARaster, AGenerationen, AAnzahl);                                     //0056D510
                  letzteZeile := verarbeiteteZeile;                                   //0056D515
                end;
              end;
            end;
          end;
        end;
      end;
      Inc(generationZaehler);                                                     //0056D527
      Dec(anzahl);                                                   //0056D52A-D34
    until anzahl <= 0;
  end;

  OrdneNachfahren(ARaster, AAnzahl, True, AZentriert, AHalbspalten);
  AMaxX := 0;
  AMaxY := 0;
  { 0056D53A-8A: track the maximal d0 column in AMaxX and the
    maximal d1 zeile in AMaxY. }
  zeile := 1;
  while RasterFlachwert(ARaster, 102 * zeile + 2) > 0 do begin                      //0056D57E-8A
    if RasterFlachwert(ARaster, 102 * zeile) > AMaxX then                   //0056D541-4
      AMaxX := RasterFlachwert(ARaster, 102 * zeile);                       //0056D550
    if RasterFlachwert(ARaster, 102 * zeile + 1) > AMaxY then               //0056D560-D
      AMaxY := RasterFlachwert(ARaster, 102 * zeile + 1);                   //0056D578
    Inc(zeile);                                                       //0056D57E
  end;

end;

procedure OrdneHistorischeNachfahrenHorizontal(var ARaster: TChartRows;
  AGenerationen, AAnzahl: Integer; out AMaxX, AMaxY: Integer;
  AZentriert: Boolean; AHalbspalten: Integer);
var
  zeile, kindIndex, anzahl, generation, verarbeiteteZeile: Integer;
begin
  { 0056C46D-C52B: pass 1 - replace d7 Vater person numbers by the
    zeile index carrying the same Nummer (d3); the '*' ShortStrings at
    bytes 316/318/320 remember already processed rows. }
  zeile := 1;
  while RasterFlachwert(ARaster, 102 * zeile + 2) > 0 do begin                      //0056C508-25
    OrdneNachfahrenElternZu(ARaster, zeile);
    Inc(zeile);
  end;

  { 0056C52B-C599: pass 2 - same scan over the partner link d10; the
    partner zeile index is ebx-1 here. }
  zeile := 1;
  while RasterFlachwert(ARaster, 102 * zeile + 2) > 0 do begin                      //0056C580-B
    OrdneNachfahrenPartnerZu(ARaster, zeile);
    Inc(zeile);
  end;

  { 0056C59B-C732: column alignment. Anchor conversions: [eax] = d5,
    [eax-10] = d1, [eax+8] = d7, [eax+0C] = d8 of the current zeile;
    [eax+198] = d1 of the next zeile, [eax+1A8] = its d5. The inner
    kindIndex terms [edi+W-17C/-178] = d7/d8 and [edi+W-194] = d1 of zeile
    W. Level ecx runs over generations. }
  if AGenerationen >= 3 then begin                                  //0056C59B-A8
    anzahl := AGenerationen - 3 + 1;                                 //0056C5A8-C
    generation := 3;                                                       //0056C5BB
    repeat
      verarbeiteteZeile := 0;                                                     //0056C5C0
      if AGenerationen >= 3 then begin                              //0056C5C2-A
        for zeile := 1 to AAnzahl do begin                      //0056C5D9-56
          if (RasterFlachwert(ARaster, 102 * zeile + 5) = generation) and                  //0056C5DC-E8
             (verarbeiteteZeile <> RasterFlachwert(ARaster, 102 * zeile + 7)) and
             (verarbeiteteZeile <> RasterFlachwert(ARaster, 102 * zeile + 8)) then begin
            { childs carrying d7 }
            if (RasterFlachwert(ARaster, 102 * zeile + 7) > 0) and                  //0056C5EA-1A
               ((RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 7) + 7) > 0) or
                (RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 7) + 8) > 0)) then begin
              verarbeiteteZeile := RasterFlachwert(ARaster, 102 * zeile + 1);                     //0056C610
              SetzeRasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 7) + 1, verarbeiteteZeile);
              verarbeiteteZeile := RasterFlachwert(ARaster, 102 * zeile + 7);                     //0056C61A
            end;
            { the same for d8/mother childs }
            if (RasterFlachwert(ARaster, 102 * zeile + 8) > 0) and                  //0056C61D-D
               ((RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 8) + 7) > 0) or
                (RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 8) + 8) > 0)) then begin
              verarbeiteteZeile := RasterFlachwert(ARaster, 102 * zeile + 1);                     //0056C63F-6
              SetzeRasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 8) + 1, verarbeiteteZeile);
              verarbeiteteZeile := RasterFlachwert(ARaster, 102 * zeile + 8);                     //0056C64D
            end;
          end;
        end;
      end;
      { 0056C658-8C: push overlapping siblings of the same generation
        one column right. }
      for zeile := 1 to AAnzahl do begin                        //0056C658-8C
        verarbeiteteZeile := RasterFlachwert(ARaster, 102 * zeile + 1);                           //0056C665
        if (RasterFlachwert(ARaster, 102 * zeile + 5) > 1) and                      //0056C66A-F
           (RasterFlachwert(ARaster, 102 * zeile + 5) = RasterFlachwert(ARaster, 102 * (zeile + 1) + 5)) and
           (verarbeiteteZeile >= RasterFlachwert(ARaster, 102 * (zeile + 1) + 1)) then begin      //0056C677-C
          Inc(verarbeiteteZeile);                                                 //0056C67F
          SetzeRasterFlachwert(ARaster, 102 * (zeile + 1) + 1, verarbeiteteZeile);                  //0056C680
        end;
      end;
      { 0056C68E-F5: second pass - parent d1 onto the kindIndex column. }
      for zeile := 1 to AAnzahl do begin                        //0056C68E-F5
        if RasterFlachwert(ARaster, 102 * zeile + 5) = generation then begin               //0056C69B-D
          if (RasterFlachwert(ARaster, 102 * zeile + 7) > 0) and                    //0056C69F-F
             ((RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 7) + 7) > 0) or
              (RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 7) + 8) > 0)) then
            SetzeRasterFlachwert(ARaster, 102 * zeile + 1,                            //0056C6BD-6
              RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 7) + 1));
          if (RasterFlachwert(ARaster, 102 * zeile + 8) > 0) and                    //0056C6C7-E5
             ((RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 8) + 7) > 0) or
              (RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 8) + 8) > 0)) then
            SetzeRasterFlachwert(ARaster, 102 * zeile + 1,                            //0056C6E5-C
              RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 8) + 1));
        end;
      end;
      { 0056C6F7-2B: horizontal push again. }
      for zeile := 1 to AAnzahl do begin
        verarbeiteteZeile := RasterFlachwert(ARaster, 102 * zeile + 1);
        if (RasterFlachwert(ARaster, 102 * zeile + 5) > 1) and
           (RasterFlachwert(ARaster, 102 * zeile + 5) = RasterFlachwert(ARaster, 102 * (zeile + 1) + 5)) and
           (verarbeiteteZeile >= RasterFlachwert(ARaster, 102 * (zeile + 1) + 1)) then begin
          Inc(verarbeiteteZeile);
          SetzeRasterFlachwert(ARaster, 102 * (zeile + 1) + 1, verarbeiteteZeile);
        end;
      end;
      Inc(generation);                                                     //0056C72D-2
      Dec(anzahl);                                                   //0056C72E-32
    until anzahl <= 0;
  end;

  { 0056C738-C7C7: single scan - parent d1 onto kindIndex column for the
    generations 3..anzahl-2. }
  if AGenerationen >= 3 then begin
    anzahl := AGenerationen - 3;                                     //0056C745-A
    anzahl := anzahl + 1;                                             //0056C74F
    generation := 3;                                                       //0056C754
    repeat
      for zeile := 1 to AAnzahl do begin                        //0056C759-C0
        if RasterFlachwert(ARaster, 102 * zeile + 5) = generation then begin               //0056C766-C
          if (RasterFlachwert(ARaster, 102 * zeile + 7) > 0) and                    //0056C76A-F
             ((RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 7) + 7) > 0) or
              (RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 7) + 8) > 0)) then
            SetzeRasterFlachwert(ARaster, 102 * zeile + 1,                            //0056C788-F
              RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 7) + 1));
          if (RasterFlachwert(ARaster, 102 * zeile + 8) > 0) and                    //0056C792-B
             ((RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 8) + 7) > 0) or
              (RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 8) + 8) > 0)) then
            SetzeRasterFlachwert(ARaster, 102 * zeile + 1,                            //0056C7B0-7
              RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 8) + 1));
        end;
      end;
      Inc(generation);                                                     //0056C7C2-3
      Dec(anzahl);
    until anzahl <= 0;
  end;

  { 0056C7C9-C805: horizontal push once more. }
  for zeile := 1 to AAnzahl do begin
    verarbeiteteZeile := RasterFlachwert(ARaster, 102 * zeile + 1);
    if (RasterFlachwert(ARaster, 102 * zeile + 5) > 1) and
       (RasterFlachwert(ARaster, 102 * zeile + 5) = RasterFlachwert(ARaster, 102 * (zeile + 1) + 5)) and
       (verarbeiteteZeile >= RasterFlachwert(ARaster, 102 * (zeile + 1) + 1)) then begin
      Inc(verarbeiteteZeile);
      SetzeRasterFlachwert(ARaster, 102 * (zeile + 1) + 1, verarbeiteteZeile);
    end;
  end;

  { 0056C807-C8D1: alignment from generation 2 upward. }
  if AGenerationen >= 2 then begin                                  //0056C807-E
    anzahl := AGenerationen - 2 + 1;                                 //0056C814-3
    generation := 2;                                                       //0056C827
    repeat
      for zeile := 1 to AAnzahl do begin                        //0056C82C-93
        if RasterFlachwert(ARaster, 102 * zeile + 5) = generation then begin               //0056C839-A
          if (RasterFlachwert(ARaster, 102 * zeile + 7) > 0) and                    //0056C83D-5
             ((RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 7) + 7) > 0) or
              (RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 7) + 8) > 0)) then
            SetzeRasterFlachwert(ARaster, 102 * zeile + 1,                            //0056C85B-4
              RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 7) + 1));
          if (RasterFlachwert(ARaster, 102 * zeile + 8) > 0) and                    //0056C865-D
             ((RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 8) + 7) > 0) or
              (RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 8) + 8) > 0)) then
            SetzeRasterFlachwert(ARaster, 102 * zeile + 1,                            //0056C883-A
              RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 8) + 1));
        end;
      end;
      { 0056C895-CC: push. }
      for zeile := 1 to AAnzahl do begin
        verarbeiteteZeile := RasterFlachwert(ARaster, 102 * zeile + 1);
        if (RasterFlachwert(ARaster, 102 * zeile + 5) > 1) and
           (RasterFlachwert(ARaster, 102 * zeile + 5) = RasterFlachwert(ARaster, 102 * (zeile + 1) + 5)) and
           (verarbeiteteZeile >= RasterFlachwert(ARaster, 102 * (zeile + 1) + 1)) then begin
          Inc(verarbeiteteZeile);
          SetzeRasterFlachwert(ARaster, 102 * (zeile + 1) + 1, verarbeiteteZeile);
        end;
      end;
      Inc(generation);                                                     //0056C8CC-D1
      Dec(anzahl);
    until anzahl <= 0;
  end;

  { 0056C8D7-C98C: children adopt the parent's column, generations
    from AGenerationen downto 2. verarbeiteteZeile = the last processed kindIndex zeile. }
  verarbeiteteZeile := 0;                                                         //0056C8D7-9
  if AGenerationen >= 2 then begin                                  //0056C8D9-F
    generation := AGenerationen;                                           //0056C8E6-E
    repeat
      for zeile := 1 to AAnzahl do begin                        //0056C906-7D
        if (RasterFlachwert(ARaster, 102 * zeile + 5) = generation) and                    //0056C909-B
           (verarbeiteteZeile <> RasterFlachwert(ARaster, 102 * zeile + 7)) and
           (verarbeiteteZeile <> RasterFlachwert(ARaster, 102 * zeile + 8)) then begin
          if (RasterFlachwert(ARaster, 102 * zeile + 7) > 0) and                    //0056C90D-39
             ((RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 7) + 7) > 0) or
              (RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 7) + 8) > 0)) then begin
            SetzeRasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 7) + 1,      //0056C939-8
              RasterFlachwert(ARaster, 102 * zeile + 1));
            verarbeiteteZeile := RasterFlachwert(ARaster, 102 * zeile + 7);                       //0056C947
          end;
          if (RasterFlachwert(ARaster, 102 * zeile + 8) > 0) and                    //0056C94A-7A
             ((RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 8) + 7) > 0) or
              (RasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 8) + 8) > 0)) then begin
            SetzeRasterFlachwert(ARaster, 102 * RasterFlachwert(ARaster, 102 * zeile + 8) + 1,      //0056C96C-A
              RasterFlachwert(ARaster, 102 * zeile + 1));
            verarbeiteteZeile := RasterFlachwert(ARaster, 102 * zeile + 8);                       //0056C97A
          end;
        end;
      end;
      Dec(generation);                                                     //0056C988-C
    until generation <= 1;
  end;

  { 0056C992-C9CE: final horizontal push. }
  for zeile := 1 to AAnzahl do begin
    verarbeiteteZeile := RasterFlachwert(ARaster, 102 * zeile + 1);
    if (RasterFlachwert(ARaster, 102 * zeile + 5) > 1) and
       (RasterFlachwert(ARaster, 102 * zeile + 5) = RasterFlachwert(ARaster, 102 * (zeile + 1) + 5)) and
       (verarbeiteteZeile >= RasterFlachwert(ARaster, 102 * (zeile + 1) + 1)) then begin
      Inc(verarbeiteteZeile);
      SetzeRasterFlachwert(ARaster, 102 * (zeile + 1) + 1, verarbeiteteZeile);
    end;
  end;

  OrdneNachfahren(ARaster, AAnzahl, False, AZentriert, AHalbspalten);
  AMaxX := 0;
  AMaxY := 0;
  { 0056C9D0-CA22: track the maximal x/d1 column in AMaxX and
    AMaxY. }
  zeile := 1;
  while RasterFlachwert(ARaster, 102 * zeile + 2) > 0 do begin                      //0056CA17-22
    if RasterFlachwert(ARaster, 102 * zeile + 1) > AMaxX then               //0056C9D7-E4
      AMaxX := RasterFlachwert(ARaster, 102 * zeile + 1);
    if RasterFlachwert(ARaster, 102 * zeile + 1) > AMaxY then               //0056C9F5-16
      AMaxY := RasterFlachwert(ARaster, 102 * zeile + 1);
    Inc(zeile);
  end;

  AMaxX := AMaxX - 1;                               //0056CA24
end;

procedure BereiteVorfahrenZeileVor(const AOriginal: TChartRows;
  var AZiel: TChartRows; AZeile, AXStart: Integer;
  const AMasse: TGrafikRasterMasse; AHalbspalten: Boolean = False);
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
  if AHalbspalten then
    AZiel[AZeile][0] :=
      ((AOriginal[AZeile][0] - 2 * AXStart) *
        (AMasse.BoxBreite + AMasse.AbstandX)) div 2 +
      AMasse.RandX - AMasse.ScrollX
  else
    AZiel[AZeile][0] := (AOriginal[AZeile][0] - AXStart) *
      (AMasse.BoxBreite + AMasse.AbstandX) + AMasse.RandX - AMasse.ScrollX;
  AZiel[AZeile][1] := (AOriginal[AZeile][1] - 1) *
    (AMasse.Textzeilen * AMasse.Zeilenhoehe + AMasse.Zeilenhoehe +
    AMasse.Einzug + AMasse.AbstandY) + AMasse.RandY - AMasse.ScrollY;
end;

procedure BereiteNachfahrenZeileVor(const AOriginal: TChartRows;
  var AZiel: TChartRows; AZeile: Integer; const AMasse: TGrafikRasterMasse;
  var AMaxX: Integer; AVertikal: Boolean; AHalbspalten: Boolean);
var
  I: Integer;
  Quelle: ^TChartRows;
  Abstandsbreite: Integer;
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
  if AVertikal then
  begin
    Abstandsbreite := AMasse.BoxBreite + AMasse.AbstandX;
  end
  else
  begin
    Abstandsbreite := AMasse.Textzeilen * AMasse.Zeilenhoehe +
      AMasse.Zeilenhoehe + AMasse.AbstandY + AMasse.Einzug;
  end;
  if AHalbspalten then
  begin
    if AVertikal then
      AZiel[AZeile][0] :=
        ((AOriginal[AZeile][0] - 2) * Abstandsbreite) div 2 +
        AMasse.RandX - AMasse.ScrollX
    else
      AZiel[AZeile][1] :=
        ((AOriginal[AZeile][1] - 2) * Abstandsbreite) div 2 +
        AMasse.RandY - AMasse.ScrollY;
  end
  else if AVertikal then
    AZiel[AZeile][0] := (AOriginal[AZeile][0] - 1) *
      Abstandsbreite + AMasse.RandX - AMasse.ScrollX
  else
    AZiel[AZeile][1] := (AOriginal[AZeile][1] - 1) *
      Abstandsbreite + AMasse.RandY - AMasse.ScrollY;
  if AVertikal then
    AZiel[AZeile][1] := (AOriginal[AZeile][1] - 1) *
      (AMasse.Textzeilen * AMasse.Zeilenhoehe + AMasse.Zeilenhoehe +
      AMasse.AbstandY + AMasse.Einzug) + AMasse.RandY - AMasse.ScrollY
  else
    AZiel[AZeile][0] := (AOriginal[AZeile][0] - 1) *
      (AMasse.BoxBreite + AMasse.AbstandX) + AMasse.RandX - AMasse.ScrollX;
  if AOriginal[AZeile][0] > AMaxX then AMaxX := AOriginal[AZeile][0];
end;

end.
