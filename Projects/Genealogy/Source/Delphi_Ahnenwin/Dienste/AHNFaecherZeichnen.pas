unit AHNFaecherZeichnen;

interface

uses Windows, Graphics, AHNFaecherModell;

const
  FaecherExportBreite = 2400;
  FaecherExportHoehe = 1700;

procedure ZeichneFaecher(ACanvas: TCanvas; ABreite, AHoehe: Integer;
  const APersonen: TFaecherPersonen; AGenerationen: Integer;
  const ASchrift: AnsiString);
procedure ZeichneFaecherAlsDIB(ACanvas: TCanvas;
  const APersonen: TFaecherPersonen; AGenerationen: Integer;
  const ASchrift: AnsiString);

implementation

uses SysUtils, Math, Types, AHNFaecherQuelle;

const
  Ringfarben: array[0..6] of TColor =
    ($E3DFE8, $E8E2DC, $E4ECE4, $DDE8D6, $D9F0F6, $EAE4F0, $E8ECE1);

function Punkt(CX, CY, Radius, Winkel: Double): TPoint;
var
  A: Double;
begin
  A := DegToRad(Winkel);
  Result.X := Round(CX + Radius * Sin(A));
  Result.Y := Round(CY - Radius * Cos(A));
end;

procedure TextInFeld(ACanvas: TCanvas; const AName, AJahre, ASchrift: AnsiString;
  AX, AY, AWinkel, ABreite, AHoehe: Double);
var
  Schriftgroesse, Zeilen, Speicher: Integer;
  LogFont: TLogFont;
  Font, AltFont: HFONT;
  NormalX, NormalY, Versatz: Double;
  P: TPoint;
  AnzeigeName, AnzeigeJahre: AnsiString;

  procedure Ausgabe(const S: AnsiString; AAbstand: Double);
  begin
    P.X := Round(AX + NormalX * AAbstand);
    P.Y := Round(AY + NormalY * AAbstand);
    Windows.TextOut(ACanvas.Handle, P.X, P.Y, PAnsiChar(S), Length(S));
  end;

begin
  if (AName = '') and (AJahre = '') then Exit;
  if (ABreite < 1) or (AHoehe < 1) then Exit;
  AnzeigeName := FaecherAnzeigeText(AName);
  AnzeigeJahre := FaecherAnzeigeText(AJahre);
  Zeilen := 1;
  if AnzeigeJahre <> '' then Inc(Zeilen);
  ACanvas.Font.Name := ASchrift;
  ACanvas.Font.Style := [];
  Schriftgroesse := Min(60, Max(1, Trunc(AHoehe / Zeilen * 0.8)));
  ACanvas.Font.Height := -Schriftgroesse;
  SelectObject(ACanvas.Handle, ACanvas.Font.Handle);
  repeat
    ACanvas.Font.Height := -Schriftgroesse;
    if (ACanvas.TextWidth(AnzeigeName) <= ABreite * 0.9) and
      (ACanvas.TextWidth(AnzeigeJahre) <= ABreite * 0.9) and
      (ACanvas.TextHeight('Ag') * Zeilen <= AHoehe * 0.9) then Break;
    Dec(Schriftgroesse);
  until Schriftgroesse <= 1;
  ACanvas.Font.Height := -Schriftgroesse;
  SelectObject(ACanvas.Handle, ACanvas.Font.Handle);
  FillChar(LogFont, SizeOf(LogFont), 0);
  GetObject(ACanvas.Font.Handle, SizeOf(LogFont), @LogFont);
  LogFont.lfEscapement := Round(AWinkel * 10);
  LogFont.lfOrientation := LogFont.lfEscapement;
  Font := CreateFontIndirect(LogFont);
  if Font = 0 then RaiseLastOSError;
  Speicher := SaveDC(ACanvas.Handle);
  try
    AltFont := SelectObject(ACanvas.Handle, Font);
    SetBkMode(ACanvas.Handle, TRANSPARENT);
    SetTextColor(ACanvas.Handle, ColorToRGB(clBlack));
    SetTextAlign(ACanvas.Handle, TA_CENTER or TA_BASELINE);
    NormalX := Sin(DegToRad(AWinkel));
    NormalY := Cos(DegToRad(AWinkel));
    Versatz := ACanvas.TextHeight('Ag') * 0.35;
    if AnzeigeJahre <> '' then
    begin
      Ausgabe(AnzeigeName, Versatz - ACanvas.TextHeight('Ag') * 0.5);
      Ausgabe(AnzeigeJahre, Versatz + ACanvas.TextHeight('Ag') * 0.5);
    end
    else Ausgabe(AnzeigeName, Versatz);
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
  InnenRadius, Dicke, Verfuegbar, TextHoehe, Mitte: Double;
  Umgekehrt: Boolean;

  function ClusterBreite(const ACluster: WideString): Integer;
  begin
    Result := ACanvas.TextWidth(FaecherClusterText(ACluster));
  end;

  function Zeichenbreite(const S: AnsiString): Integer;
  var
    Cluster: TFaecherCluster;
    I: Integer;
  begin
    Result := 0;
    Cluster := FaecherTextCluster(S);
    for I := 0 to High(Cluster) do
      Inc(Result, ClusterBreite(Cluster[I]));
  end;

  procedure Ausgabe(const S: AnsiString; ARadius: Double);
  var
    Cluster: TFaecherCluster;
    Index, Schritt, Breite, Gesamt, AltFont: Integer;
    Abstand, Winkel, Drehung: Double;
    Position: TPoint;
    Font: HFONT;
    Text: AnsiString;
  begin
    if S = '' then Exit;
    Cluster := FaecherTextCluster(S);
    Gesamt := Zeichenbreite(S);
    Index := 0;
    Schritt := 1;
    if Umgekehrt then
      Abstand := Gesamt / 2.0
    else
      Abstand := -Gesamt / 2.0;
    while (Index >= 0) and (Index <= High(Cluster)) do
    begin
      Breite := ClusterBreite(Cluster[Index]);
      if Umgekehrt then
        Winkel := FaecherBogenZeichenwinkel(AMittelwinkel,
          Abstand - Breite / 2.0, ARadius)
      else
        Winkel := FaecherBogenZeichenwinkel(AMittelwinkel,
          Abstand + Breite / 2.0, ARadius);
      Drehung := -Winkel;
      if Umgekehrt then Drehung := Drehung + 180;
      while Drehung > 180 do Drehung := Drehung - 360;
      while Drehung <= -180 do Drehung := Drehung + 360;
      LogFont.lfEscapement := Round(Drehung * 10);
      LogFont.lfOrientation := LogFont.lfEscapement;
      Font := CreateFontIndirect(LogFont);
      if Font = 0 then RaiseLastOSError;
      Text := FaecherClusterText(Cluster[Index]);
      try
        AltFont := SelectObject(ACanvas.Handle, Font);
        Position := Punkt(CX, CY, ARadius, Winkel);
        Windows.TextOut(ACanvas.Handle, Position.X, Position.Y,
          PAnsiChar(Text), Length(Text));
        SelectObject(ACanvas.Handle, AltFont);
      finally
        DeleteObject(Font);
      end;
      if Umgekehrt then
        Abstand := Abstand - Breite
      else
        Abstand := Abstand + Breite;
      Inc(Index, Schritt);
    end;
  end;

begin
  if (AName = '') and (AJahre = '') then Exit;
  // Bogenbeschriftung nie wenden: Auch FF/MM (Ringmitte -84/+84 Grad)
  // lesen entlang des Bogens mit den Oberseiten aussen, stetig zu den
  // Nachbarsektoren. Ein Wenden liesse sie verkehrt lesen.
  Umgekehrt := False;
  Dicke := AAussen - AInnen;
  Mitte := (AInnen + AAussen) / 2;
  InnenRadius := AInnen + Dicke * 0.15;
  Verfuegbar := InnenRadius * DegToRad(AWinkelbreite) * 0.85;
  Zeilen := 1;
  if AJahre <> '' then Inc(Zeilen);
  ACanvas.Font.Name := ASchrift;
  ACanvas.Font.Style := [];
  Schriftgroesse := Min(60, Max(1, Trunc(Dicke * 0.8 / Zeilen)));
  ACanvas.Font.Height := -Schriftgroesse;
  SelectObject(ACanvas.Handle, ACanvas.Font.Handle);
  repeat
    ACanvas.Font.Height := -Schriftgroesse;
    if (Zeichenbreite(AName) <= Verfuegbar) and
      (Zeichenbreite(AJahre) <= Verfuegbar) and
      (ACanvas.TextHeight('Ag') * Zeilen <= Dicke * 0.8) then Break;
    Dec(Schriftgroesse);
  until Schriftgroesse <= 1;
  ACanvas.Font.Height := -Schriftgroesse;
  SelectObject(ACanvas.Handle, ACanvas.Font.Handle);
  TextHoehe := ACanvas.TextHeight('Ag');
  FillChar(LogFont, SizeOf(LogFont), 0);
  GetObject(ACanvas.Font.Handle, SizeOf(LogFont), @LogFont);
  Speicher := SaveDC(ACanvas.Handle);
  try
    SetBkMode(ACanvas.Handle, TRANSPARENT);
    SetTextColor(ACanvas.Handle, ColorToRGB(clBlack));
    SetTextAlign(ACanvas.Handle, TA_CENTER or TA_BASELINE);
    if AJahre <> '' then
    begin
      if Umgekehrt then
      begin
        Ausgabe(AName, Mitte - TextHoehe * 0.15);
        Ausgabe(AJahre, Mitte + TextHoehe * 0.85);
      end
      else
      begin
        Ausgabe(AName, Mitte + TextHoehe * 0.15);
        Ausgabe(AJahre, Mitte - TextHoehe * 0.85);
      end;
    end
    else if Umgekehrt then
      Ausgabe(AName, Mitte + TextHoehe * 0.35)
    else
      Ausgabe(AName, Mitte - TextHoehe * 0.35);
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
    TextBreite, TextHoehe, TextX, TextY: Double;
  Generation, I, J, Schritte, N, Speicher: Integer;
  Punkte: array of TPoint;
  Region: HRGN;
  Person: TFaecherPerson;
  Name, Jahre: AnsiString;
begin
  if (ABreite < 2) or (AHoehe < 2) or (AGenerationen < 1) or
    (AGenerationen > FaecherMaxGenerationen) or
    (Length(APersonen) <> (1 shl AGenerationen)) then Exit;
  ACanvas.Brush.Color := clWhite;
  ACanvas.FillRect(Rect(0, 0, ABreite, AHoehe));
  Radius := Min((ABreite - 8) / 2.0,
    (AHoehe - 8) / (1.0 + Sin(DegToRad(22))));
  CX := ABreite / 2.0;
  CY := 4 + Radius;
  if AGenerationen = 1 then ProbandRadius := Radius * 0.3
  else ProbandRadius := Radius / Sqrt((1 shl AGenerationen) - 1);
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
      Region := CreatePolygonRgn(Punkte[0], Length(Punkte), WINDING);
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
        begin
          TextX := CX + Mitte * Sin(DegToRad(Winkel));
          TextY := CY - Mitte * Cos(DegToRad(Winkel));
          SchriftWinkel := FaecherTextWinkel(SchriftWinkel, TextX, TextY,
            ABreite / 2.0, AHoehe);
          TextInFeld(ACanvas, Name, Jahre, ASchrift, TextX, TextY,
            SchriftWinkel, TextBreite, TextHoehe);
        end;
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

procedure ZeichneFaecherAlsDIB(ACanvas: TCanvas;
  const APersonen: TFaecherPersonen; AGenerationen: Integer;
  const ASchrift: AnsiString);
var
  Bild: TBitmap;
  Info: TBitmapInfo;
  Bits: Pointer;
  Zeile, Zeilenlaenge, Groesse: Integer;
begin
  Bild := TBitmap.Create;
  try
    Bild.PixelFormat := pf24bit;
    Bild.Width := FaecherExportBreite;
    Bild.Height := FaecherExportHoehe;
    ZeichneFaecher(Bild.Canvas, Bild.Width, Bild.Height, APersonen,
      AGenerationen, ASchrift);
    Zeilenlaenge := (Bild.Width * 3 + 3) and not 3;
    Groesse := Zeilenlaenge * Bild.Height;
    GetMem(Bits, Groesse);
    try
      for Zeile := 0 to Bild.Height - 1 do
        Move(Bild.ScanLine[Bild.Height - 1 - Zeile]^,
          PByte(Integer(Bits) + Zeile * Zeilenlaenge)^, Zeilenlaenge);
      FillChar(Info, SizeOf(Info), 0);
      Info.bmiHeader.biSize := SizeOf(TBitmapInfoHeader);
      Info.bmiHeader.biWidth := Bild.Width;
      Info.bmiHeader.biHeight := Bild.Height;
      Info.bmiHeader.biPlanes := 1;
      Info.bmiHeader.biBitCount := 24;
      Info.bmiHeader.biCompression := BI_RGB;
      Info.bmiHeader.biSizeImage := Groesse;
      if Cardinal(StretchDIBits(ACanvas.Handle, 0, 0, Bild.Width, Bild.Height,
        0, 0, Bild.Width, Bild.Height, Bits, Info, DIB_RGB_COLORS, SRCCOPY)) =
        Cardinal(GDI_ERROR) then
        RaiseLastOSError;
    finally
      FreeMem(Bits);
    end;
  finally
    Bild.Free;
  end;
end;

end.
