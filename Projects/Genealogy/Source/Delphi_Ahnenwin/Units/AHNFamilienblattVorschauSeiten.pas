unit AHNFamilienblattVorschauSeiten;

interface

uses
  Classes, Graphics;

type
  TFamilienblattVorschauSeiten = class
  private
    FSeiten: TList;
    FZeilen: TStringList;
    FSchrift: TFont;
    FTitel: string;
    FUntertitel: string;
    FSeitenBreite: Integer;
    FSeitenHoehe: Integer;
    FLayoutBreite: Integer;
    FLayoutHoehe: Integer;
    FSeitenAnzahl: Integer;
    FZeilenHoehe: Integer;
    FZeilenProSeite: Integer;
    FInhaltRechts: Integer;
    FBild: TBitmap;
    FBildBreite, FBildHoehe: Integer;
    function Zeilenbreite(AZeilenIndex: Integer): Integer;
    procedure FuegeUmgebrocheneZeileHinzu(ACanvas: TCanvas;
      const AText: string);
    procedure FuegeTextHinzu(ACanvas: TCanvas; const AText: string);
  public
    constructor Create(const ATitel, AUntertitel: string; AZeilen: TStrings;
      ASchrift: TFont; ASeitenBreite, ASeitenHoehe: Integer;
      ABild: TGraphic);
    destructor Destroy; override;
    function Anzahl: Integer;
    function Seite(AIndex: Integer): TBitmap;
    procedure ZeichneSeite(ACanvas: TCanvas; ABreite, AHoehe,
      AIndex: Integer);
    property SeitenBreite: Integer read FSeitenBreite;
    property SeitenHoehe: Integer read FSeitenHoehe;
  end;

implementation

uses SysUtils;

const
  RAND = 51;
  TEXT_OBEN = 75;
  FUSS_ABSTAND = 50;
  BILD_MAX = 94;

function TFamilienblattVorschauSeiten.Zeilenbreite(
  AZeilenIndex: Integer): Integer;
begin
  Result := FInhaltRechts - RAND;
  if (FBild <> nil) and (AZeilenIndex < FZeilenProSeite) and
     (AZeilenIndex * FZeilenHoehe < FBildHoehe) then
    Result := Result - FBildBreite - 8;
end;

procedure TFamilienblattVorschauSeiten.FuegeUmgebrocheneZeileHinzu(
  ACanvas: TCanvas; const AText: string);
var
  restText, einzug, teil: string;
  i, anzahl, trennstelle, textBreite: Integer;
begin
  if Trim(AText) = '' then
  begin
    FZeilen.Add('');
    Exit;
  end;

  i := 1;
  while (i <= Length(AText)) and (AText[i] = ' ') do
    Inc(i);
  einzug := Copy(AText, 1, i - 1);
  restText := Copy(AText, i, MaxInt);

  while restText <> '' do
  begin
    textBreite := Zeilenbreite(FZeilen.Count) - ACanvas.TextWidth(einzug);
    if textBreite <= 0 then
    begin
      einzug := '';
      textBreite := Zeilenbreite(FZeilen.Count);
    end;

    anzahl := Length(restText);
    while (anzahl > 1) and
      (ACanvas.TextWidth(Copy(restText, 1, anzahl)) > textBreite) do
      Dec(anzahl);

    if anzahl < Length(restText) then
    begin
      trennstelle := LastDelimiter(' ', Copy(restText, 1, anzahl));
      if trennstelle > 1 then
        anzahl := trennstelle - 1;
    end;
    if anzahl < 1 then
      anzahl := 1;

    teil := Copy(restText, 1, anzahl);
    FZeilen.Add(einzug + teil);
    Delete(restText, 1, anzahl);
    while (restText <> '') and (restText[1] = ' ') do
      Delete(restText, 1, 1);
    if restText <> '' then
      einzug := Copy(AText, 1, i - 1);
  end;
end;

procedure TFamilienblattVorschauSeiten.FuegeTextHinzu(ACanvas: TCanvas;
  const AText: string);
var
  I, Anfang: Integer;
begin
  Anfang := 1;
  I := 1;
  while I <= Length(AText) do
  begin
    if (AText[I] = #13) or (AText[I] = #10) then
    begin
      FuegeUmgebrocheneZeileHinzu(ACanvas, Copy(AText, Anfang, I - Anfang));
      if (AText[I] = #13) and (I < Length(AText)) and
         (AText[I + 1] = #10) then
        Inc(I);
      Anfang := I + 1;
    end;
    Inc(I);
  end;
  if (Anfang <= Length(AText)) or (AText = '') then
    FuegeUmgebrocheneZeileHinzu(ACanvas, Copy(AText, Anfang, MaxInt));
end;

constructor TFamilienblattVorschauSeiten.Create(const ATitel,
  AUntertitel: string; AZeilen: TStrings; ASchrift: TFont;
  ASeitenBreite, ASeitenHoehe: Integer; ABild: TGraphic);
var
  messBitmap, seitenBitmap: TBitmap;
  i, seite, seitenAnzahl, fussOben, kurzeSeite: Integer;
  hatText: Boolean;
begin
  inherited Create;
  FSeiten := TList.Create;
  FZeilen := TStringList.Create;
  FSchrift := TFont.Create;
  if (AZeilen = nil) or (AZeilen.Count = 0) then
    raise Exception.Create('Das Familienblatt enthaelt keine Textzeilen.');
  if (ASeitenBreite < 400) or (ASeitenHoehe < 500) then
    raise Exception.Create('Die Familienblatt-Seitengroesse ist ungueltig.');

  FSeitenBreite := ASeitenBreite;
  FSeitenHoehe := ASeitenHoehe;
  kurzeSeite := ASeitenBreite;
  if ASeitenHoehe < kurzeSeite then
    kurzeSeite := ASeitenHoehe;
  FLayoutBreite := Round(ASeitenBreite * 794 / kurzeSeite);
  FLayoutHoehe := Round(ASeitenHoehe * 794 / kurzeSeite);
  FInhaltRechts := ((FLayoutBreite - 50) * 2) div 3;
  FTitel := ATitel;
  if Trim(FTitel) = '' then
    FTitel := 'Familienblatt';
  FUntertitel := AUntertitel;
  hatText := False;
  for i := 0 to AZeilen.Count - 1 do
    if Trim(AZeilen[i]) <> '' then
      hatText := True;
  if not hatText then
    raise Exception.Create('Das Familienblatt enthaelt keine ausgabefaehigen Textzeilen.');

  messBitmap := TBitmap.Create;
  try
    if ASchrift <> nil then
      FSchrift.Assign(ASchrift);
    if FSchrift.Name = '' then
      FSchrift.Name := 'Arial';
    if FSchrift.Size <= 0 then
      FSchrift.Size := 10;
    messBitmap.Canvas.Font.Assign(FSchrift);
    messBitmap.Canvas.Font.Height := (FSchrift.Height * 2) div 3;
    if messBitmap.Canvas.Font.Height = 0 then
      messBitmap.Canvas.Font.Height := -1;
    FZeilenHoehe := messBitmap.Canvas.TextHeight('Ag') + 1;
    fussOben := FLayoutHoehe - FUSS_ABSTAND;
    FZeilenProSeite := (fussOben - TEXT_OBEN) div FZeilenHoehe;
    if FZeilenProSeite < 1 then
      raise Exception.Create('Auf der Familienblatt-Seite ist kein Textbereich verfuegbar.');
    if (ABild <> nil) and not ABild.Empty then
    begin
      FBild := TBitmap.Create;
      FBild.Assign(ABild);
      if (FBild.Width <= 0) or (FBild.Height <= 0) then
        raise Exception.Create('Das Familienblattbild hat keine Groesse.');
      if FBild.Width >= FBild.Height then
      begin
        FBildBreite := BILD_MAX;
        FBildHoehe := (FBild.Height * BILD_MAX) div FBild.Width;
      end
      else
      begin
        FBildHoehe := BILD_MAX;
        FBildBreite := (FBild.Width * BILD_MAX) div FBild.Height;
      end;
      if FBildBreite < 1 then FBildBreite := 1;
      if FBildHoehe < 1 then FBildHoehe := 1;
    end;

    for i := 0 to AZeilen.Count - 1 do
      FuegeTextHinzu(messBitmap.Canvas, AZeilen[i]);

    if FZeilen.Count = 0 then
      raise Exception.Create('Das Familienblatt enthaelt keine ausgabefaehigen Textzeilen.');
    seitenAnzahl := (FZeilen.Count + FZeilenProSeite - 1) div
      FZeilenProSeite;
    FSeitenAnzahl := seitenAnzahl;

    for seite := 0 to seitenAnzahl - 1 do
    begin
      seitenBitmap := TBitmap.Create;
      try
        seitenBitmap.PixelFormat := pf24bit;
        seitenBitmap.Width := ASeitenBreite;
        seitenBitmap.Height := ASeitenHoehe;
        ZeichneSeite(seitenBitmap.Canvas, ASeitenBreite, ASeitenHoehe,
          seite);

        FSeiten.Add(seitenBitmap);
        seitenBitmap := nil;
      finally
        seitenBitmap.Free;
      end;
    end;
  finally
    messBitmap.Free;
  end;
end;

destructor TFamilienblattVorschauSeiten.Destroy;
var
  i: Integer;
begin
  if FSeiten <> nil then
  begin
    for i := 0 to FSeiten.Count - 1 do
      TObject(FSeiten[i]).Free;
    FSeiten.Free;
  end;
  FZeilen.Free;
  FSchrift.Free;
  FBild.Free;
  inherited Destroy;
end;

function TFamilienblattVorschauSeiten.Anzahl: Integer;
begin
  Result := FSeiten.Count;
end;

function TFamilienblattVorschauSeiten.Seite(AIndex: Integer): TBitmap;
begin
  if (AIndex < 0) or (AIndex >= FSeiten.Count) then
    raise ERangeError.Create('Familienblatt-Seitennummer ausserhalb des Bereichs.');
  Result := TBitmap(FSeiten[AIndex]);
end;

procedure TFamilienblattVorschauSeiten.ZeichneSeite(ACanvas: TCanvas;
  ABreite, AHoehe, AIndex: Integer);
var
  faktorX, faktorY, faktor: Double;
  versatzX, versatzY: Integer;
  textOben, fussOben, i, zeilenIndex: Integer;
begin
  if ACanvas = nil then
    raise Exception.Create('Die Familienblatt-Zeichenflaeche fehlt.');
  if (AIndex < 0) or (AIndex >= FSeitenAnzahl) then
    raise ERangeError.Create('Familienblatt-Seitennummer ausserhalb des Bereichs.');
  if (ABreite < 1) or (AHoehe < 1) then
    raise Exception.Create('Die Familienblatt-Zielseitengroesse ist ungueltig.');

  faktorX := ABreite / FLayoutBreite;
  faktorY := AHoehe / FLayoutHoehe;
  faktor := faktorX;
  if faktorY < faktor then
    faktor := faktorY;
  versatzX := (ABreite - Round(FLayoutBreite * faktor)) div 2;
  versatzY := (AHoehe - Round(FLayoutHoehe * faktor)) div 2;

  ACanvas.Brush.Color := clWhite;
  ACanvas.Pen.Color := clWhite;
  ACanvas.Rectangle(0, 0, ABreite, AHoehe);
  ACanvas.Font.Name := 'Arial';
  ACanvas.Font.Height := -Round(9 * faktor);
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := clBlack;
  ACanvas.TextOut(versatzX + Round(RAND * faktor),
    versatzY + Round(43 * faktor), FTitel);

  ACanvas.Pen.Color := clBlack;
  ACanvas.MoveTo(versatzX + Round(RAND * faktor),
    versatzY + Round(57 * faktor));
  ACanvas.LineTo(versatzX + Round(FInhaltRechts * faktor),
    versatzY + Round(57 * faktor));

  if Trim(FUntertitel) <> '' then
  begin
    ACanvas.TextOut(versatzX + Round(RAND * faktor),
      versatzY + Round(60 * faktor), FUntertitel);
  end;

  ACanvas.Pen.Color := clBlack;
  ACanvas.MoveTo(versatzX + Round(RAND * faktor),
    versatzY + Round(72 * faktor));
  ACanvas.LineTo(versatzX + Round(FInhaltRechts * faktor),
    versatzY + Round(72 * faktor));

  ACanvas.Font.Assign(FSchrift);
  ACanvas.Font.Height := Round((FSchrift.Height * 2 / 3) * faktor);
  if ACanvas.Font.Height = 0 then
    ACanvas.Font.Height := -1;
  textOben := versatzY + Round(TEXT_OBEN * faktor);
  fussOben := versatzY + Round((FLayoutHoehe - FUSS_ABSTAND) * faktor);
  zeilenIndex := AIndex * FZeilenProSeite;
  for i := 0 to FZeilenProSeite - 1 do
  begin
    if zeilenIndex >= FZeilen.Count then
      Break;
    ACanvas.TextOut(versatzX + Round(RAND * faktor),
      textOben + Round((i * FZeilenHoehe) * faktor),
      FZeilen[zeilenIndex]);
    Inc(zeilenIndex);
  end;

  if (FBild <> nil) and (AIndex = 0) then
    ACanvas.StretchDraw(Rect(
      versatzX + Round((FInhaltRechts - FBildBreite) * faktor),
      textOben, versatzX + Round(FInhaltRechts * faktor),
      textOben + Round(FBildHoehe * faktor)), FBild);

  ACanvas.Pen.Color := clSilver;
  ACanvas.MoveTo(versatzX + Round(RAND * faktor),
    fussOben - Round(12 * faktor));
  ACanvas.LineTo(versatzX + Round(FInhaltRechts * faktor),
    fussOben - Round(12 * faktor));
  ACanvas.Font.Name := 'Arial';
  ACanvas.Font.Height := -Round(7 * faktor);
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := clGray;
  ACanvas.TextOut(versatzX + Round(RAND * faktor), fussOben,
    'Seite ' + IntToStr(AIndex + 1) + ' von ' +
    IntToStr(FSeitenAnzahl) + '   AHNENWIN 5.1');
end;

end.
