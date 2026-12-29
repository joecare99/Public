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
    FKopfzeile: string;
    FSeitenBreite: Integer;
    FSeitenHoehe: Integer;
    FLayoutBreite: Integer;
    FLayoutHoehe: Integer;
    FSeitenAnzahl: Integer;
    FZeilenHoehe: Integer;
    FZeilenProSeite: Integer;
    FInhaltRechts: Integer;
    FSpalten: Integer;
    FBild: TBitmap;
    FBildBreite, FBildHoehe: Integer;
    function Zeilenbreite(AZeilenIndex: Integer): Integer;
    procedure FuegeUmgebrocheneZeileHinzu(ACanvas, AHochCanvas: TCanvas;
      const AText: string);
    procedure FuegeTextHinzu(ACanvas, AHochCanvas: TCanvas;
      const AText: string);
  public
    constructor Create(const ATitel, AUntertitel: string; AZeilen: TStrings;
      ASchrift: TFont; ASeitenBreite, ASeitenHoehe: Integer;
      ABild: TGraphic; ASpalten: Integer = 1;
      const AKopfzeile: string = '');
    destructor Destroy; override;
    function Anzahl: Integer;
    function Seite(AIndex: Integer): TBitmap;
    procedure ZeichneSeite(ACanvas: TCanvas; ABreite, AHoehe,
      AIndex: Integer);
    property SeitenBreite: Integer read FSeitenBreite;
    property SeitenHoehe: Integer read FSeitenHoehe;
  end;

implementation

uses SysUtils, AHNProgrammUIStrings;

const
  RAND = 51;
  TEXT_OBEN = 82;
  FUSS_ABSTAND = 50;
  BILD_MAX = 141;
  MESS_FAKTOR = 8;
  UMBRUCH_PROZENT = 98;

{ Kleine Bildschirm- und hochaufgeloeste Druckerschriften runden verschieden. }
function GemesseneTextbreite(ACanvas, AHochCanvas: TCanvas;
  const AText: string): Integer;
var
  hochBreite: Integer;
begin
  Result := ACanvas.TextWidth(AText);
  hochBreite := (AHochCanvas.TextWidth(AText) + MESS_FAKTOR - 1) div
    MESS_FAKTOR;
  if hochBreite > Result then
    Result := hochBreite;
end;

function TFamilienblattVorschauSeiten.Zeilenbreite(
  AZeilenIndex: Integer): Integer;
begin
  Result := (FInhaltRechts - RAND - (FSpalten - 1) * 12) div FSpalten;
  if (FBild <> nil) and (AZeilenIndex < FZeilenProSeite) and
     (AZeilenIndex * FZeilenHoehe < FBildHoehe) then
    Result := Result - FBildBreite - 8;
end;

procedure TFamilienblattVorschauSeiten.FuegeUmgebrocheneZeileHinzu(
  ACanvas, AHochCanvas: TCanvas; const AText: string);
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
    textBreite := (Zeilenbreite(FZeilen.Count) * UMBRUCH_PROZENT) div 100 -
      GemesseneTextbreite(ACanvas, AHochCanvas, einzug);
    if textBreite <= 0 then
    begin
      einzug := '';
      textBreite := (Zeilenbreite(FZeilen.Count) * UMBRUCH_PROZENT) div 100;
    end;

    anzahl := Length(restText);
    while (anzahl > 1) and
      (GemesseneTextbreite(ACanvas, AHochCanvas,
        Copy(restText, 1, anzahl)) > textBreite) do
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

procedure TFamilienblattVorschauSeiten.FuegeTextHinzu(ACanvas,
  AHochCanvas: TCanvas; const AText: string);
var
  I, Anfang: Integer;
begin
  Anfang := 1;
  I := 1;
  while I <= Length(AText) do
  begin
    if (AText[I] = #13) or (AText[I] = #10) then
    begin
      FuegeUmgebrocheneZeileHinzu(ACanvas, AHochCanvas,
        Copy(AText, Anfang, I - Anfang));
      if (AText[I] = #13) and (I < Length(AText)) and
         (AText[I + 1] = #10) then
        Inc(I);
      Anfang := I + 1;
    end;
    Inc(I);
  end;
  if (Anfang <= Length(AText)) or (AText = '') then
    FuegeUmgebrocheneZeileHinzu(ACanvas, AHochCanvas,
      Copy(AText, Anfang, MaxInt));
end;

constructor TFamilienblattVorschauSeiten.Create(const ATitel,
  AUntertitel: string; AZeilen: TStrings; ASchrift: TFont;
  ASeitenBreite, ASeitenHoehe: Integer; ABild: TGraphic; ASpalten: Integer;
  const AKopfzeile: string);
var
  messBitmap, hochMessBitmap, seitenBitmap: TBitmap;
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
  if (ASpalten < 1) or (ASpalten > 4) then
    raise Exception.Create('Die Spaltenzahl ist ungueltig.');
  if (ASpalten > 1) and (ABild <> nil) and not ABild.Empty then
    raise Exception.Create('Ein Bild ist nur in einspaltigen Berichten erlaubt.');
  FSpalten := ASpalten;

  FSeitenBreite := ASeitenBreite;
  FSeitenHoehe := ASeitenHoehe;
  kurzeSeite := ASeitenBreite;
  if ASeitenHoehe < kurzeSeite then
    kurzeSeite := ASeitenHoehe;
  FLayoutBreite := Round(ASeitenBreite * 794 / kurzeSeite);
  FLayoutHoehe := Round(ASeitenHoehe * 794 / kurzeSeite);
  FInhaltRechts := FLayoutBreite - RAND;
  FTitel := ATitel;
  if Trim(FTitel) = '' then
    FTitel := 'Familienblatt';
  FUntertitel := AUntertitel;
  FKopfzeile := AKopfzeile;
  hatText := False;
  for i := 0 to AZeilen.Count - 1 do
    if Trim(AZeilen[i]) <> '' then
      hatText := True;
  if not hatText then
    raise Exception.Create('Das Familienblatt enthaelt keine ausgabefaehigen Textzeilen.');

  messBitmap := TBitmap.Create;
  hochMessBitmap := nil;
  try
    if ASchrift <> nil then
      FSchrift.Assign(ASchrift);
    if FSchrift.Name = '' then
      FSchrift.Name := 'Arial';
    if FSchrift.Size <= 0 then
      FSchrift.Size := 10;
    messBitmap.Canvas.Font.Assign(FSchrift);
    FZeilenHoehe := messBitmap.Canvas.TextHeight('Ag') + 1;
    hochMessBitmap := TBitmap.Create;
    hochMessBitmap.Canvas.Font.Assign(FSchrift);
    hochMessBitmap.Canvas.Font.Height := FSchrift.Height * MESS_FAKTOR;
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
      FuegeTextHinzu(messBitmap.Canvas, hochMessBitmap.Canvas, AZeilen[i]);

    if FZeilen.Count = 0 then
      raise Exception.Create('Das Familienblatt enthaelt keine ausgabefaehigen Textzeilen.');
    seitenAnzahl := (FZeilen.Count + FZeilenProSeite * FSpalten - 1) div
      (FZeilenProSeite * FSpalten);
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
    hochMessBitmap.Free;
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
  versatzX, versatzY, kopfLinks: Integer;
  textOben, fussOben, i, spalte, spaltenBreite, zeilenIndex: Integer;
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
  if Trim(FKopfzeile) <> '' then
  begin
    ACanvas.Font.Height := -Round(11 * faktor);
    ACanvas.Font.Style := [];
    ACanvas.Font.Color := clBlack;
    kopfLinks := (FLayoutBreite - ACanvas.TextWidth(FKopfzeile)) div 2;
    ACanvas.TextOut(versatzX + Round(kopfLinks * faktor),
      versatzY + Round(18 * faktor), FKopfzeile);
  end;
  ACanvas.Font.Height := -Round(12 * faktor);
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := clBlack;
  ACanvas.TextOut(versatzX + Round(RAND * faktor),
    versatzY + Round(39 * faktor), FTitel);

  ACanvas.Pen.Color := clBlack;
  ACanvas.MoveTo(versatzX + Round(RAND * faktor),
    versatzY + Round(57 * faktor));
  ACanvas.LineTo(versatzX + Round(FInhaltRechts * faktor),
    versatzY + Round(57 * faktor));

  if Trim(FUntertitel) <> '' then
  begin
    ACanvas.TextOut(versatzX + Round(RAND * faktor),
      versatzY + Round(59 * faktor), FUntertitel);
  end;

  ACanvas.Pen.Color := clBlack;
  ACanvas.MoveTo(versatzX + Round(RAND * faktor),
    versatzY + Round(77 * faktor));
  ACanvas.LineTo(versatzX + Round(FInhaltRechts * faktor),
    versatzY + Round(77 * faktor));

  ACanvas.Font.Assign(FSchrift);
  ACanvas.Font.Height := Round(FSchrift.Height * faktor);
  if ACanvas.Font.Height = 0 then
    ACanvas.Font.Height := -1;
  textOben := versatzY + Round(TEXT_OBEN * faktor);
  fussOben := versatzY + Round((FLayoutHoehe - FUSS_ABSTAND) * faktor);
  zeilenIndex := AIndex * FZeilenProSeite * FSpalten;
  spaltenBreite := (FInhaltRechts - RAND - (FSpalten - 1) * 12) div FSpalten;
  for spalte := 0 to FSpalten - 1 do
  begin
    for i := 0 to FZeilenProSeite - 1 do
    begin
      if zeilenIndex >= FZeilen.Count then
        Break;
      ACanvas.TextOut(versatzX + Round((RAND + spalte *
        (spaltenBreite + 12)) * faktor),
        textOben + Round((i * FZeilenHoehe) * faktor),
        FZeilen[zeilenIndex]);
      Inc(zeilenIndex);
    end;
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
  ACanvas.Font.Height := -Round(10 * faktor);
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := clGray;
  ACanvas.TextOut(versatzX + Round(RAND * faktor), fussOben,
    'Seite ' + IntToStr(AIndex + 1) + ' von ' +
    IntToStr(FSeitenAnzahl) + '   ' + ProgrammName);
end;

end.
