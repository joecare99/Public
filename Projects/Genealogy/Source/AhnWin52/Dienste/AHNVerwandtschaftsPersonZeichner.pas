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
  AZeile: Integer; var ATexte: TChartTexts; const APerson: TChartPerson; const AMasse: TGrafikPersonMasse);
procedure ZeichneVorfahrenPerson(ACanvas: TCanvas; var ARaster: TChartRows;
  AZeile: Integer; var ATexte: TChartTexts; const APerson: TChartPerson; const AMasse: TGrafikPersonMasse);

implementation

uses SysUtils, Classes, StrUtils, Types, ExtCtrls, AHNVerwandtschaftsFormat,
  AHNGrafikTextZeichner;

procedure ZeichneGrafikfoto(ACanvas: TCanvas; var ARaster: TChartRows;
  AZeile: Integer; const APerson: TChartPerson; const AMasse: TGrafikPersonMasse; AVorfahren: Boolean);
var
  Q1, Q2: Integer;
  Bild: TImage;
  Stream: TMemoryStream;
  Daten: TBytes;
  Ratio: Extended;
  Ziel: TRect;
begin
  if not AMasse.MitBild or (APerson.Bild = nil) then
    Exit;
  try
    Daten := APerson.Bild.Laden;
  except
    on E: Exception do Exit;
  end;
  if Length(Daten) = 0 then Exit;
  Bild := TImage.Create(nil);
  Stream := TMemoryStream.Create;
  try
    Stream.WriteBuffer(Daten[0], Length(Daten));
    Stream.Position := 0;
    try
      Bild.Picture.LoadFromStream(Stream);
    except
      on E: Exception do Exit;
    end;
    if (Bild.Picture.Graphic = nil) or
       (Bild.Picture.Graphic.Height <= 0) then Exit;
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
    Stream.Free;
    Bild.Free;
  end;
end;

procedure ZeichneNachfahrenPerson(ACanvas: TCanvas; var ARaster: TChartRows;
  AZeile: Integer; var ATexte: TChartTexts; const APerson: TChartPerson; const AMasse: TGrafikPersonMasse);
var
  I, TextX: Integer;
  Text, Zeilentext: AnsiString;
begin
  if (AZeile < 0) or (AZeile >= Length(ATexte)) then
    raise EArgumentOutOfRangeException.Create('AZeile');
  for I := 0 to 19 do
  begin
    ACanvas.Font.Style := [];
    if I = 0 then ACanvas.Font.Style := [fsBold];
    Zeilentext := ATexte[AZeile][I];
    if (I <= 3) and (RightStr(Zeilentext, 1) = '#') then
    begin
      Delete(Zeilentext, Length(Zeilentext), 1);
      ACanvas.Font.Style := [fsBold];
    end;
    Text := GrafikSichtbarerName(Zeilentext);
    TextX := Round((AMasse.BoxBreite * AMasse.Skala -
      ACanvas.TextWidth(Text)) / 2);
    if Pos(#1, Zeilentext) > 0 then
      ZeichnePersonenname(ACanvas,
        Round(ARaster[AZeile][0] * AMasse.Skala) + TextX,
        Round((ARaster[AZeile][1] + I * AMasse.Zeilenhoehe +
        AMasse.Einzug) * AMasse.Skala) + 3,
        Zeilentext, ACanvas.Font.Style)
    else
      ACanvas.TextOut(Round(ARaster[AZeile][0] * AMasse.Skala) + TextX,
        Round((ARaster[AZeile][1] + I * AMasse.Zeilenhoehe +
        AMasse.Einzug) * AMasse.Skala) + 3, Text);
  end;
  ACanvas.Brush.Style := bsClear;
  ACanvas.Pen.Color := 0;
  if APerson.Geschlecht = 'M' then
    ACanvas.Rectangle(Round(ARaster[AZeile][0] * AMasse.Skala),
      Round(ARaster[AZeile][1] * AMasse.Skala),
      Round((ARaster[AZeile][0] + AMasse.BoxBreite) * AMasse.Skala),
      Round((ARaster[AZeile][1] + AMasse.Textzeilen * AMasse.Zeilenhoehe +
      AMasse.Zeilenhoehe + AMasse.Einzug) * AMasse.Skala));
  if (APerson.Geschlecht = 'W') or
    (APerson.Geschlecht = 'X') then
    ACanvas.RoundRect(Round(ARaster[AZeile][0] * AMasse.Skala),
      Round(ARaster[AZeile][1] * AMasse.Skala),
      Round((ARaster[AZeile][0] + AMasse.BoxBreite) * AMasse.Skala),
      Round((ARaster[AZeile][1] + AMasse.Textzeilen * AMasse.Zeilenhoehe +
      AMasse.Zeilenhoehe + AMasse.Einzug) * AMasse.Skala), 15, 15);
  ACanvas.Pen.Color := 0;
  ZeichneGrafikfoto(ACanvas, ARaster, AZeile, APerson, AMasse, False);
end;

procedure ZeichneVorfahrenPerson(ACanvas: TCanvas; var ARaster: TChartRows;
  AZeile: Integer; var ATexte: TChartTexts; const APerson: TChartPerson; const AMasse: TGrafikPersonMasse);
var
  I, TextX: Integer;
  Text, Zeilentext: AnsiString;
begin
  if (AZeile < 0) or (AZeile >= Length(ATexte)) then
    raise EArgumentOutOfRangeException.Create('AZeile');
  ZeichneGrafikfoto(ACanvas, ARaster, AZeile, APerson, AMasse, True);
  for I := 0 to 19 do
  begin
    ACanvas.Font.Style := [];
    if I = 0 then ACanvas.Font.Style := [fsBold];
    Zeilentext := ATexte[AZeile][I];
    if (I <= 3) and (RightStr(Zeilentext, 1) = '#') then
    begin
      Delete(Zeilentext, Length(Zeilentext), 1);
      ACanvas.Font.Style := [fsBold];
    end;
    Text := GrafikSichtbarerName(Zeilentext);
    TextX := Round((AMasse.BoxBreite * AMasse.Skala -
      ACanvas.TextWidth(Text)) / 2);
    if Pos(#1, Zeilentext) > 0 then
      ZeichnePersonenname(ACanvas,
        Round(ARaster[AZeile][0] * AMasse.Skala) + TextX,
        Round((ARaster[AZeile][1] + 3 + I * AMasse.Zeilenhoehe +
        AMasse.Einzug) * AMasse.Skala),
        Zeilentext, ACanvas.Font.Style)
    else
      ACanvas.TextOut(Round(ARaster[AZeile][0] * AMasse.Skala) + TextX,
        Round((ARaster[AZeile][1] + 3 + I * AMasse.Zeilenhoehe +
        AMasse.Einzug) * AMasse.Skala), Trim(Text));
  end;
  ACanvas.Pen.Color := 0;
  ACanvas.Brush.Style := bsClear;
  if APerson.Geschlecht = 'M' then
    ACanvas.Rectangle(Round(ARaster[AZeile][0] * AMasse.Skala),
      Round(ARaster[AZeile][1] * AMasse.Skala),
      Round((ARaster[AZeile][0] + AMasse.BoxBreite) * AMasse.Skala),
      Round((ARaster[AZeile][1] + AMasse.Textzeilen * AMasse.Zeilenhoehe +
      AMasse.Zeilenhoehe + AMasse.Einzug) * AMasse.Skala));
  if APerson.Geschlecht = 'W' then
    ACanvas.RoundRect(Round(ARaster[AZeile][0] * AMasse.Skala),
      Round(ARaster[AZeile][1] * AMasse.Skala),
      Round((ARaster[AZeile][0] + AMasse.BoxBreite) * AMasse.Skala),
      Round((ARaster[AZeile][1] + AMasse.Textzeilen * AMasse.Zeilenhoehe +
      AMasse.Zeilenhoehe + AMasse.Einzug) * AMasse.Skala), 15, 15);
  ACanvas.Pen.Color := 0;
end;

end.
