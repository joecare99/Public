unit AHNVerwandtschaftsPersonZeichner;

interface

uses Graphics, AHNVerwandtschaftsLayout;

type
  TGrafikPersonMasse = record
    BoxBreite, Textzeilen, Zeilenhoehe, Einzug: Integer;
    Skala: Extended;
    MitBild: Boolean;
  end;

procedure ZeichneNachfahrenPerson(ACanvas: TCanvas; var ARaster: TChartRows;
  AZeile: Integer; const AMasse: TGrafikPersonMasse);
procedure ZeichneVorfahrenPerson(ACanvas: TCanvas; var ARaster: TChartRows;
  AZeile: Integer; const AMasse: TGrafikPersonMasse);

implementation

uses SysUtils, StrUtils, Types, ExtCtrls, JPEG, AHNVerwandtschaftsFormat,
  AHNGrafikTextZeichner;

function TextSlot(var ARaster: TChartRows; AZeile, ASlot: Integer): PAnsiString;
begin
  Result := PAnsiString(PAnsiChar(@ARaster) + 408 * AZeile + 72 + 4 * ASlot);
end;

function Kurztext(var ARaster: TChartRows; AZeile, AOffset: Integer): PShortString;
begin
  Result := PShortString(PAnsiChar(@ARaster) + 408 * AZeile + AOffset);
end;

procedure ZeichneGrafikfoto(ACanvas: TCanvas; var ARaster: TChartRows;
  AZeile: Integer; const AMasse: TGrafikPersonMasse; AVorfahren: Boolean);
var
  Q1, Q2: Integer;
  Bild: TImage;
  Ratio: Extended;
  Ziel: TRect;
begin
  if not AMasse.MitBild or (Kurztext(ARaster, AZeile, 322)^ <= ' ') then
    Exit;
  Bild := TImage.Create(nil);
  try
    Bild.Picture.LoadFromFile(Kurztext(ARaster, AZeile, 322)^);
    if Bild.Picture.Graphic is TJPEGImage then
    begin
      Ratio := Bild.Height / Bild.Picture.Graphic.Height;
      Bild.Width := Round(Bild.Picture.Graphic.Width * Ratio);
    end;
    Q1 := Round((AMasse.Textzeilen * AMasse.Zeilenhoehe +
      AMasse.Zeilenhoehe) * 4 / 5);
    if AVorfahren then
      Q2 := Round(Bild.Width / Bild.Height *
        (AMasse.Textzeilen * AMasse.Zeilenhoehe + AMasse.Zeilenhoehe) * 4 / 5)
    else
      Q2 := Round(Bild.Width / Bild.Height *
        ((AMasse.Textzeilen * AMasse.Zeilenhoehe + AMasse.Zeilenhoehe) * 4 / 5));
    Ziel := Rect(Round((ARaster[AZeile][0] + 4) * AMasse.Skala),
      Round((ARaster[AZeile][1] + 2) * AMasse.Skala),
      Round((ARaster[AZeile][0] + Q2) * AMasse.Skala),
      Round((ARaster[AZeile][1] + Q1) * AMasse.Skala));
    Bild.Proportional := True;
    ACanvas.StretchDraw(Ziel, Bild.Picture.Graphic);
  finally
    Bild.Free;
  end;
end;

procedure ZeichneNachfahrenPerson(ACanvas: TCanvas; var ARaster: TChartRows;
  AZeile: Integer; const AMasse: TGrafikPersonMasse);
var
  I, TextX: Integer;
  Text: AnsiString;
begin
  for I := 0 to 19 do
  begin
    ACanvas.Font.Style := [];
    if I = 0 then ACanvas.Font.Style := [fsBold];
    if (I <= 3) and (RightStr(TextSlot(ARaster, AZeile, I)^, 1) = '#') then
    begin
      TextSlot(ARaster, AZeile, I)^ := Copy(TextSlot(ARaster, AZeile, I)^,
        1, Length(TextSlot(ARaster, AZeile, I)^) - 1);
      ACanvas.Font.Style := [fsBold];
    end;
    Text := GrafikSichtbarerName(TextSlot(ARaster, AZeile, I)^);
    TextX := Round((AMasse.BoxBreite * AMasse.Skala -
      ACanvas.TextWidth(Text)) / 2);
    if (I = 0) and (Pos(#1, TextSlot(ARaster, AZeile, I)^) > 0) then
      ZeichnePersonenname(ACanvas,
        Round(ARaster[AZeile][0] * AMasse.Skala) + TextX,
        Round((ARaster[AZeile][1] + I * AMasse.Zeilenhoehe +
        AMasse.Einzug) * AMasse.Skala) + 3,
        TextSlot(ARaster, AZeile, I)^, [fsBold])
    else
      ACanvas.TextOut(Round(ARaster[AZeile][0] * AMasse.Skala) + TextX,
        Round((ARaster[AZeile][1] + I * AMasse.Zeilenhoehe +
        AMasse.Einzug) * AMasse.Skala) + 3, Text);
  end;
  ACanvas.Brush.Style := bsClear;
  ACanvas.Pen.Color := 0;
  if Kurztext(ARaster, AZeile, 193)^ = 'M' then
    ACanvas.Rectangle(Round(ARaster[AZeile][0] * AMasse.Skala),
      Round(ARaster[AZeile][1] * AMasse.Skala),
      Round((ARaster[AZeile][0] + AMasse.BoxBreite) * AMasse.Skala),
      Round((ARaster[AZeile][1] + AMasse.Textzeilen * AMasse.Zeilenhoehe +
      AMasse.Zeilenhoehe + AMasse.Einzug) * AMasse.Skala));
  if (Kurztext(ARaster, AZeile, 193)^ = 'W') or
    (Kurztext(ARaster, AZeile, 193)^ = 'X') then
    ACanvas.RoundRect(Round(ARaster[AZeile][0] * AMasse.Skala),
      Round(ARaster[AZeile][1] * AMasse.Skala),
      Round((ARaster[AZeile][0] + AMasse.BoxBreite) * AMasse.Skala),
      Round((ARaster[AZeile][1] + AMasse.Textzeilen * AMasse.Zeilenhoehe +
      AMasse.Zeilenhoehe + AMasse.Einzug) * AMasse.Skala), 15, 15);
  ACanvas.Pen.Color := 0;
  ZeichneGrafikfoto(ACanvas, ARaster, AZeile, AMasse, False);
end;

procedure ZeichneVorfahrenPerson(ACanvas: TCanvas; var ARaster: TChartRows;
  AZeile: Integer; const AMasse: TGrafikPersonMasse);
var
  I, TextX: Integer;
  Text: AnsiString;
begin
  ZeichneGrafikfoto(ACanvas, ARaster, AZeile, AMasse, True);
  for I := 0 to 19 do
  begin
    ACanvas.Font.Style := [];
    if I = 0 then ACanvas.Font.Style := [fsBold];
    if (I <= 3) and (RightStr(TextSlot(ARaster, AZeile, I)^, 1) = '#') then
    begin
      TextSlot(ARaster, AZeile, I)^ := Copy(TextSlot(ARaster, AZeile, I)^,
        1, Length(TextSlot(ARaster, AZeile, I)^) - 1);
      ACanvas.Font.Style := [fsBold];
    end;
    Text := GrafikSichtbarerName(TextSlot(ARaster, AZeile, I)^);
    TextX := Round((AMasse.BoxBreite * AMasse.Skala -
      ACanvas.TextWidth(Text)) / 2);
    if Pos(#1, TextSlot(ARaster, AZeile, I)^) > 0 then
      ZeichnePersonenname(ACanvas,
        Round(ARaster[AZeile][0] * AMasse.Skala) + TextX,
        Round((ARaster[AZeile][1] + 3 + I * AMasse.Zeilenhoehe +
        AMasse.Einzug) * AMasse.Skala),
        TextSlot(ARaster, AZeile, I)^, ACanvas.Font.Style)
    else
      ACanvas.TextOut(Round(ARaster[AZeile][0] * AMasse.Skala) + TextX,
        Round((ARaster[AZeile][1] + 3 + I * AMasse.Zeilenhoehe +
        AMasse.Einzug) * AMasse.Skala), Trim(Text));
  end;
  ACanvas.Pen.Color := 0;
  ACanvas.Brush.Style := bsClear;
  if Kurztext(ARaster, AZeile, 193)^ = 'M' then
    ACanvas.Rectangle(Round(ARaster[AZeile][0] * AMasse.Skala),
      Round(ARaster[AZeile][1] * AMasse.Skala),
      Round((ARaster[AZeile][0] + AMasse.BoxBreite) * AMasse.Skala),
      Round((ARaster[AZeile][1] + AMasse.Textzeilen * AMasse.Zeilenhoehe +
      AMasse.Zeilenhoehe + AMasse.Einzug) * AMasse.Skala));
  if Kurztext(ARaster, AZeile, 193)^ = 'W' then
    ACanvas.RoundRect(Round(ARaster[AZeile][0] * AMasse.Skala),
      Round(ARaster[AZeile][1] * AMasse.Skala),
      Round((ARaster[AZeile][0] + AMasse.BoxBreite) * AMasse.Skala),
      Round((ARaster[AZeile][1] + AMasse.Textzeilen * AMasse.Zeilenhoehe +
      AMasse.Zeilenhoehe + AMasse.Einzug) * AMasse.Skala), 15, 15);
  ACanvas.Pen.Color := 0;
end;

end.
