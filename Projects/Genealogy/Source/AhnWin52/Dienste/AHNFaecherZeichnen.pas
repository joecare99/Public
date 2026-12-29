unit AHNFaecherZeichnen;

{$mode objfpc}{$H+}

interface

uses Graphics, AHNFaecherQuelle, AHNFaecherModell;

procedure ZeichneFaecher(ACanvas: TCanvas; ABreite, AHoehe: Integer;
  const APersonen: TFaecherPersonen; AGenerationen: Integer;
  const ASchrift: AnsiString);

implementation

uses
  SysUtils, Math, Types, LCLIntf, LCLType;

const
  Ringfarben: array[0..6] of TColor =
    ($E3DFE8, $E8E2DC, $E4ECE4, $DDE8D6, $D9F0F6, $EAE4F0, $E8ECE1);

function Punkt(CX, CY, Radius, Winkel: Double): TPoint;
begin
  Result.X := Round(CX + Radius * Sin(DegToRad(Winkel)));
  Result.Y := Round(CY - Radius * Cos(DegToRad(Winkel)));
end;

procedure TextOutZentriert(ACanvas: TCanvas; const S: AnsiString;
  AX, AY, AWinkel: Double);
var
  Winkel: Double;
  Breite, Hoehe: Integer;
begin
  if S = '' then Exit;
  Winkel := DegToRad(AWinkel);
  Breite := ACanvas.TextWidth(S);
  Hoehe := ACanvas.TextHeight('Ag');
  TextOut(ACanvas.Handle,
    Round(AX - Cos(Winkel) * Breite / 2 - Sin(Winkel) * Hoehe),
    Round(AY + Sin(Winkel) * Breite / 2 - Cos(Winkel) * Hoehe),
    PAnsiChar(S), Length(S));
end;

procedure TextInFeld(ACanvas: TCanvas; const AName, AJahre, ASchrift: AnsiString;
  AX, AY, AWinkel, ABreite, AHoehe: Double);
var
  Schriftgroesse, Zeilen, Speicher: Integer;
  LogFont: TLogFont;
  Font, AltFont: HFONT;
  NormalX, NormalY, Versatz: Double;

  procedure Ausgabe(const S: AnsiString; AAbstand: Double);
  begin
    TextOutZentriert(ACanvas, S, AX + NormalX * AAbstand,
      AY + NormalY * AAbstand, AWinkel);
  end;

begin
  if (AName = '') and (AJahre = '') then Exit;
  if (ABreite < 1) or (AHoehe < 1) then Exit;
  Zeilen := 1;
  if AJahre <> '' then Inc(Zeilen);
  ACanvas.Font.Name := ASchrift;
  ACanvas.Font.Style := [];
  Schriftgroesse := Min(60, Max(1, Trunc(AHoehe / Zeilen * 0.8)));
  repeat
    ACanvas.Font.Height := -Schriftgroesse;
    if (ACanvas.TextWidth(AName) <= ABreite * 0.9) and
      (ACanvas.TextWidth(AJahre) <= ABreite * 0.9) and
      (ACanvas.TextHeight('Ag') * Zeilen <= AHoehe * 0.9) then Break;
    Dec(Schriftgroesse);
  until Schriftgroesse <= 1;
  ACanvas.Font.Height := -Schriftgroesse;
  LogFont := Default(TLogFont);
  FillChar(LogFont, SizeOf(LogFont), 0);
  GetObject(ACanvas.Font.Handle, SizeOf(LogFont), @LogFont);
  while AWinkel > 90 do AWinkel := AWinkel - 180;
  while AWinkel < -90 do AWinkel := AWinkel + 180;
  LogFont.lfEscapement := Round(AWinkel * 10);
  LogFont.lfOrientation := LogFont.lfEscapement;
  Font := CreateFontIndirect(LogFont);
  if Font = 0 then RaiseLastOSError;
  Speicher := SaveDC(ACanvas.Handle);
  try
    AltFont := SelectObject(ACanvas.Handle, Font);
    SetBkMode(ACanvas.Handle, TRANSPARENT);
    SetTextColor(ACanvas.Handle, ColorToRGB(clBlack));
    NormalX := Sin(DegToRad(AWinkel));
    NormalY := Cos(DegToRad(AWinkel));
    Versatz := ACanvas.TextHeight('Ag') * 0.35;
    if AJahre <> '' then
    begin
      Ausgabe(AName, Versatz - ACanvas.TextHeight('Ag') * 0.5);
      Ausgabe(AJahre, Versatz + ACanvas.TextHeight('Ag') * 0.5);
    end
    else
      Ausgabe(AName, Versatz);
    SelectObject(ACanvas.Handle, AltFont);
  finally
    RestoreDC(ACanvas.Handle, Speicher);
    DeleteObject(Font);
  end;
end;

procedure TextAmBogen(ACanvas: TCanvas; const AName, AJahre, ASchrift: AnsiString;
  CX, CY, AMittelwinkel, AInnen, AAussen, AWinkelbreite: Double);
var
  Schriftgroesse, Zeilen, Speicher: Integer;
  LogFont: TLogFont;
  InnenRadius, Dicke, Verfuegbar: Double;

  function Zeichenbreite(const S: AnsiString): Integer;
  var
    I: Integer;
  begin
    Result := 0;
    for I := 1 to Length(S) do
      Inc(Result, ACanvas.TextWidth(Copy(S, I, 1)));
  end;

  procedure Ausgabe(const S: AnsiString; ARadius: Double);
  var
    I, Breite, Gesamt: Integer;
    Abstand, Winkel: Double;
    Position: TPoint;
    Font, AltFont: HFONT;
  begin
    if S = '' then Exit;
    Gesamt := Zeichenbreite(S);
    Abstand := -Gesamt / 2.0;
    for I := 1 to Length(S) do
    begin
      Breite := ACanvas.TextWidth(Copy(S, I, 1));
      Winkel := FaecherBogenZeichenwinkel(AMittelwinkel,
        Abstand + Breite / 2.0, ARadius);
      LogFont.lfEscapement := Round(-Winkel * 10);
      LogFont.lfOrientation := LogFont.lfEscapement;
      Font := CreateFontIndirect(LogFont);
      if Font = 0 then RaiseLastOSError;
      try
        AltFont := SelectObject(ACanvas.Handle, Font);
        Position := Punkt(CX, CY, ARadius, Winkel);
        TextOutZentriert(ACanvas, Copy(S, I, 1), Position.X, Position.Y,
          -Winkel);
        SelectObject(ACanvas.Handle, AltFont);
      finally
        DeleteObject(Font);
      end;
      Abstand := Abstand + Breite;
    end;
  end;

begin
  if (AName = '') and (AJahre = '') then Exit;
  Dicke := AAussen - AInnen;
  InnenRadius := AInnen + Dicke * 0.15;
  Verfuegbar := InnenRadius * DegToRad(AWinkelbreite) * 0.85;
  Zeilen := 1;
  if AJahre <> '' then Inc(Zeilen);
  ACanvas.Font.Name := ASchrift;
  ACanvas.Font.Style := [];
  Schriftgroesse := Min(60, Max(1, Trunc(Dicke * 0.8 / Zeilen)));
  repeat
    ACanvas.Font.Height := -Schriftgroesse;
    if (Zeichenbreite(AName) <= Verfuegbar) and
      (Zeichenbreite(AJahre) <= Verfuegbar) and
      (ACanvas.TextHeight('Ag') * Zeilen <= Dicke * 0.8) then Break;
    Dec(Schriftgroesse);
  until Schriftgroesse <= 1;
  ACanvas.Font.Height := -Schriftgroesse;
  FillChar(LogFont, SizeOf(LogFont), 0);
  GetObject(ACanvas.Font.Handle, SizeOf(LogFont), @LogFont);
  Speicher := SaveDC(ACanvas.Handle);
  try
    SetBkMode(ACanvas.Handle, TRANSPARENT);
    SetTextColor(ACanvas.Handle, ColorToRGB(clBlack));
    if AJahre <> '' then
    begin
      Ausgabe(AName, (AInnen + AAussen) / 2 + ACanvas.TextHeight('Ag') * 0.15);
      Ausgabe(AJahre, (AInnen + AAussen) / 2 - ACanvas.TextHeight('Ag') * 0.85);
    end
    else
      Ausgabe(AName, (AInnen + AAussen) / 2 - ACanvas.TextHeight('Ag') * 0.35);
  finally
    RestoreDC(ACanvas.Handle, Speicher);
  end;
end;

procedure ZeichneFaecher(ACanvas: TCanvas; ABreite, AHoehe: Integer;
  const APersonen: TFaecherPersonen; AGenerationen: Integer;
  const ASchrift: AnsiString);
var
  CX, CY, Radius, ProbandRadius, Innen, Aussen, Mitte, StartWinkel,
    EndWinkel, Winkel, Tangential, Dicke, SchriftWinkel,
    TextBreite, TextHoehe: Double;
  Generation, I, J, Schritte, N, Speicher: Integer;
  Punkte: array of TPoint;
  Region: HRGN;
  Person: TFaecherPerson;
  Name, Jahre: AnsiString;
begin
  Punkte := nil;
  if (ABreite < 2) or (AHoehe < 2) or (AGenerationen < 1) or
    (AGenerationen > FaecherMaxGenerationen) or
    (Length(APersonen) <> (1 shl AGenerationen)) then Exit;
  ACanvas.Brush.Color := clWhite;
  ACanvas.FillRect(Rect(0, 0, ABreite, AHoehe));
  Radius := Min((ABreite - 8) / 2.0,
    (AHoehe - 8) / (1.0 + Sin(DegToRad(22))));
  CX := ABreite / 2.0;
  CY := 4 + Radius;
  if AGenerationen = 1 then
    ProbandRadius := Radius * 0.3
  else
    ProbandRadius := Radius / Sqrt((1 shl AGenerationen) - 1);
  ACanvas.Pen.Color := clGray;
  ACanvas.Pen.Width := 1;
  for Generation := 1 to AGenerationen - 1 do
  begin
    Innen := FaecherRadius(Generation - 1, AGenerationen, ProbandRadius, Radius);
    Aussen := FaecherRadius(Generation, AGenerationen, ProbandRadius, Radius);
    for I := 0 to (1 shl Generation) - 1 do
    begin
      StartWinkel := FaecherWinkel(Generation, I);
      EndWinkel := FaecherWinkel(Generation, I + 1);
      Schritte := Max(2, Ceil((EndWinkel - StartWinkel) / 2));
      SetLength(Punkte, 2 * (Schritte + 1));
      for J := 0 to Schritte do
      begin
        Winkel := StartWinkel + (EndWinkel - StartWinkel) * J / Schritte;
        Punkte[J] := Punkt(CX, CY, Aussen, Winkel);
        Punkte[2 * Schritte + 1 - J] := Punkt(CX, CY, Innen, Winkel);
      end;
      ACanvas.Brush.Color := Ringfarben[(Generation - 1) mod Length(Ringfarben)];
      ACanvas.Polygon(Punkte);
      N := (1 shl Generation) + I;
      Person := APersonen[N];
      if Person.Nummer = 0 then Continue;
      Region := CreatePolygonRgn(@Punkte[0], Length(Punkte), WINDING);
      if Region = 0 then RaiseLastOSError;
      Speicher := SaveDC(ACanvas.Handle);
      try
        ExtSelectClipRgn(ACanvas.Handle, Region, RGN_AND);
        Winkel := (StartWinkel + EndWinkel) / 2;
        Mitte := (Innen + Aussen) / 2;
        Tangential := 2 * Innen * Sin(DegToRad((EndWinkel - StartWinkel) / 2));
        Dicke := Aussen - Innen;
        if Tangential > Dicke then
        begin
          SchriftWinkel := -Winkel;
          TextBreite := Tangential;
          TextHoehe := Dicke;
        end
        else
        begin
          SchriftWinkel := 90 - Winkel;
          TextBreite := Dicke;
          TextHoehe := Tangential;
        end;
        Name := FaecherName(Person);
        Jahre := FaecherJahre(Person, Generation < AGenerationen - 1);
        if Generation <= 2 then
          TextAmBogen(ACanvas, Name, Jahre, ASchrift, CX, CY, Winkel,
            Innen, Aussen, EndWinkel - StartWinkel)
        else
          TextInFeld(ACanvas, Name, Jahre, ASchrift,
            CX + Mitte * Sin(DegToRad(Winkel)),
            CY - Mitte * Cos(DegToRad(Winkel)), SchriftWinkel,
            TextBreite, TextHoehe);
      finally
        RestoreDC(ACanvas.Handle, Speicher);
        DeleteObject(Region);
      end;
    end;
  end;
  ACanvas.Brush.Color := clWhite;
  ACanvas.Ellipse(Round(CX - ProbandRadius), Round(CY - ProbandRadius),
    Round(CX + ProbandRadius), Round(CY + ProbandRadius));
  TextInFeld(ACanvas, FaecherName(APersonen[1]),
    FaecherJahre(APersonen[1], True), ASchrift, CX, CY, 0,
    ProbandRadius * 1.65, ProbandRadius);
end;

end.
