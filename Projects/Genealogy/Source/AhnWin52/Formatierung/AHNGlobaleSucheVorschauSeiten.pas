unit AHNGlobaleSucheVorschauSeiten;

{ Portierte Seitendarstellung der Globalen Suche und der FOKO-Datei.
  Die Referenz zeichnet die Seiten in ein TBitmap; der Port ergaenzt einen
  Adapter auf IReportPageSource, damit TDruckvorschauForm dieselben Seiten
  anzeigen, drucken und als PDF ausgeben kann. }

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, Graphics, DB, ReportPdfContracts;

type
  TTabellenVorschauSeiten = class
  private
    FZellen: TStringList;
    FSeiten: TList;
    FTitel: string;
    FUntertitel: string;
    FFoko: Boolean;
    FSpaltenanzahl: Integer;
    FLayoutbreite: Integer;
    FSpaltenLinks: array[0..14] of Integer;
    FSpaltenBreiten: array[0..14] of Integer;
    FSpaltenTitel: array[0..14] of string;
    FSeitenBreite: Integer;
    FSeitenHoehe: Integer;
    function GetAnzahl: Integer;
    function GetZeilenanzahl: Integer;
    function GetZellenwert(AZeile, ASpalte: Integer): string;
    procedure ErzeugeSeiten;
    procedure ZeichneBereich(ACanvas: TCanvas; ABreite, AHoehe,
      AErsteZeile, ALetzteZeile, ASeitennummer, ASeitenanzahl: Integer);
    procedure Initialisiere(ADaten: TDataSet; const ATitel,
      AUntertitel: string; ASeitenBreite, ASeitenHoehe: Integer);
  public
    constructor Create(ADaten: TDataSet; const ATitel, AUntertitel: string;
      ASeitenBreite, ASeitenHoehe: Integer);
    constructor CreateFoko(ADaten: TDataSet; ASeitenBreite,
      ASeitenHoehe: Integer);
    destructor Destroy; override;
    function Seite(AIndex: Integer): TBitmap;
    procedure ZeichneSeite(ACanvas: TCanvas; ABreite, AHoehe, AIndex: Integer);
    procedure SetzeSeitengroesse(ABreite, AHoehe: Integer);
    property Anzahl: Integer read GetAnzahl;
    property Zeilenanzahl: Integer read GetZeilenanzahl;
    property Zellenwert[AZeile, ASpalte: Integer]: string read GetZellenwert;
    property SeitenBreite: Integer read FSeitenBreite;
    property SeitenHoehe: Integer read FSeitenHoehe;
    property IstFoko: Boolean read FFoko;
  end;

  TGlobaleSucheVorschauSeiten = TTabellenVorschauSeiten;

function ErzeugeGlobaleSucheVorschauSeiten(ADaten: TDataSet;
  const ATitel, AUntertitel: string): IReportPageSource;
function ErzeugeFokoVorschauSeiten(ADaten: TDataSet): IReportPageSource;

implementation

uses SysUtils, Types;

type
  TGlobaleSucheSeite = class
    Bild: TBitmap;
    ErsteZeile: Integer;
    LetzteZeile: Integer;
    destructor Destroy; override;
  end;

  TGlobaleSucheVorschauQuelle = class(TInterfacedObject, IReportPageSource)
  private
    FSeiten: TGlobaleSucheVorschauSeiten;
  public
    constructor Create(ADaten: TDataSet; const ATitel, AUntertitel: string);
    destructor Destroy; override;
    function GetPageCount: Integer;
    function GetPageDefinition(AIndex: Integer): TReportPageDefinition;
    procedure RenderPage(AIndex: Integer; ACanvas: TCanvas;
      const ATargetBounds: TRect);
  end;

const
  SPALTENANZAHL = 15;
  LAYOUTBREITE = 980;
  RANDBREITE = 30;
  KOPFUNTEN = 62;
  FUSSOBEN = 36;
  SPALTENLINKS: array[0..SPALTENANZAHL - 1] of Integer =
    (10, 51, 210, 231, 247, 279, 400, 421, 437, 469, 590, 628, 647, 668, 796);
  SPALTENBREITEN: array[0..SPALTENANZAHL - 1] of Integer =
    (35, 150, 21, 16, 32, 120, 21, 16, 32, 120, 39, 19, 23, 123, 175);
  FELDNAMEN: array[0..SPALTENANZAHL - 1] of string =
    ('nummer', 'name', 'gebtag', 'gebmonat', 'gebjahr', 'gebort',
     'sttag', 'stmonat', 'stjahr', 'stort', 'htag', 'hmonat', 'hjahr',
     'hort', 'hname');
  FOKO_SPALTEN = 9;
  FOKO_FELDER: array[0..FOKO_SPALTEN - 1] of string =
    ('NAME', 'BEKENN', 'STAAT', 'PLZ_KZ', 'ORT', 'TER', 'MK', 'VON', 'BIS');
  FOKO_TITEL: array[0..FOKO_SPALTEN - 1] of string =
    ('Name', 'Bek.', 'Staat', 'PLZ', 'Ort', 'Terr.', 'MK', 'von', 'bis');
  FOKO_LINKS: array[0..FOKO_SPALTEN - 1] of Integer =
    (0, 123, 161, 194, 250, 434, 474, 522, 594);
  FOKO_BREITEN: array[0..FOKO_SPALTEN - 1] of Integer =
    (120, 36, 30, 56, 184, 38, 46, 70, 70);

function Skaliert(AWert: Integer; AFaktor: Double): Integer;
begin
  Result := Round(AWert * AFaktor);
end;

function ZeilenFuerText(ACanvas: TCanvas; const AText: string;
  ABreite: Integer): TStringList;
var
  rest, abschnitt, zeile: string;
  start, trennstelle, anzahl: Integer;
begin
  Result := TStringList.Create;
  rest := AText;
  if rest = '' then
  begin
    Result.Add('');
    Exit;
  end;

  while rest <> '' do
  begin
    start := Pos(#10, rest);
    if start = 0 then
      abschnitt := rest
    else
      abschnitt := Copy(rest, 1, start - 1);
    abschnitt := StringReplace(abschnitt, #13, '', [rfReplaceAll]);

    while abschnitt <> '' do
    begin
      anzahl := Length(abschnitt);
      while (anzahl > 1) and
        (ACanvas.TextWidth(Copy(abschnitt, 1, anzahl)) > ABreite) do
        Dec(anzahl);
      if anzahl < Length(abschnitt) then
      begin
        trennstelle := LastDelimiter(' ', Copy(abschnitt, 1, anzahl));
        if trennstelle > 0 then
          anzahl := trennstelle - 1;
      end;
      if anzahl < 1 then
        anzahl := 1;
      zeile := Copy(abschnitt, 1, anzahl);
      Result.Add(zeile);
      Delete(abschnitt, 1, anzahl);
      while (abschnitt <> '') and (abschnitt[1] = ' ') do
        Delete(abschnitt, 1, 1);
    end;

    if start = 0 then
      rest := ''
    else
    begin
      Delete(rest, 1, start);
      if rest = '' then
        Result.Add('');
    end;
  end;
end;

destructor TGlobaleSucheSeite.Destroy;
begin
  Bild.Free;
  inherited Destroy;
end;

constructor TTabellenVorschauSeiten.Create(ADaten: TDataSet;
  const ATitel, AUntertitel: string; ASeitenBreite, ASeitenHoehe: Integer);
var
  i: Integer;
begin
  inherited Create;
  FZellen := TStringList.Create;
  FSeiten := TList.Create;
  FSpaltenanzahl := SPALTENANZAHL;
  FLayoutbreite := LAYOUTBREITE;
  for i := 0 to FSpaltenanzahl - 1 do
  begin
    FSpaltenLinks[i] := SPALTENLINKS[i];
    FSpaltenBreiten[i] := SPALTENBREITEN[i];
  end;
  Initialisiere(ADaten, ATitel, AUntertitel, ASeitenBreite, ASeitenHoehe);
end;

constructor TTabellenVorschauSeiten.CreateFoko(ADaten: TDataSet;
  ASeitenBreite, ASeitenHoehe: Integer);
var
  i: Integer;
begin
  inherited Create;
  FZellen := TStringList.Create;
  FSeiten := TList.Create;
  FFoko := True;
  FSpaltenanzahl := FOKO_SPALTEN;
  FLayoutbreite := 670;
  for i := 0 to FSpaltenanzahl - 1 do
  begin
    FSpaltenLinks[i] := FOKO_LINKS[i];
    FSpaltenBreiten[i] := FOKO_BREITEN[i];
    FSpaltenTitel[i] := FOKO_TITEL[i];
  end;
  Initialisiere(ADaten, 'FOKO-Datei', '', ASeitenBreite, ASeitenHoehe);
end;

procedure TTabellenVorschauSeiten.Initialisiere(ADaten: TDataSet;
  const ATitel, AUntertitel: string; ASeitenBreite, ASeitenHoehe: Integer);
var
  felder: array[0..SPALTENANZAHL - 1] of TField;
  i: Integer;
  bookmark: TBookmark;
  bookmarkGueltig: Boolean;
  feldname: string;
begin
  FTitel := ATitel;
  FUntertitel := AUntertitel;
  if (ADaten = nil) or not ADaten.Active then
    raise Exception.Create('Die Berichtsdaten sind nicht geoeffnet.');
  if FFoko and (ADaten.State <> dsBrowse) then
    raise Exception.Create('Bitte die FOKO-Bearbeitung zuerst abschliessen.');
  if not FFoko and ADaten.IsEmpty then
    raise Exception.Create('Die globale Suche enthaelt keine Druckdaten.');
  if (ASeitenBreite < 400) or (ASeitenHoehe < 500) then
    raise Exception.Create('Die Seitengroesse der globalen Suche ist ungueltig.');

  for i := 0 to FSpaltenanzahl - 1 do
  begin
    if FFoko then
      feldname := FOKO_FELDER[i]
    else
      feldname := FELDNAMEN[i];
    felder[i] := ADaten.FindField(feldname);
    if felder[i] = nil then
      raise Exception.CreateFmt(
        'Das Feld "%s" fehlt in den Berichtsdaten.', [feldname]);
  end;

  bookmark := nil;
  bookmarkGueltig := False;
  ADaten.DisableControls;
  try
    if not ADaten.IsEmpty then
    begin
      bookmark := ADaten.GetBookmark;
      bookmarkGueltig := True;
    end;
    ADaten.First;
    while not ADaten.EOF do
    begin
      for i := 0 to FSpaltenanzahl - 1 do
        FZellen.Add(felder[i].AsString);
      ADaten.Next;
    end;
  finally
    try
      if bookmarkGueltig and ADaten.BookmarkValid(bookmark) then
        ADaten.GotoBookmark(bookmark);
    finally
      try
        if bookmarkGueltig then
          ADaten.FreeBookmark(bookmark);
      finally
        ADaten.EnableControls;
      end;
    end;
  end;
  if not FFoko and (FZellen.Count = 0) then
    raise Exception.Create('Die globale Suche enthaelt keine Druckdaten.');
  FSeitenBreite := ASeitenBreite;
  FSeitenHoehe := ASeitenHoehe;
  ErzeugeSeiten;
end;

destructor TTabellenVorschauSeiten.Destroy;
var
  i: Integer;
begin
  for i := 0 to FSeiten.Count - 1 do
    TGlobaleSucheSeite(FSeiten[i]).Free;
  FSeiten.Free;
  FZellen.Free;
  inherited Destroy;
end;

function TTabellenVorschauSeiten.GetAnzahl: Integer;
begin
  Result := FSeiten.Count;
end;

function TTabellenVorschauSeiten.GetZeilenanzahl: Integer;
begin
  Result := FZellen.Count div FSpaltenanzahl;
end;

function TTabellenVorschauSeiten.GetZellenwert(AZeile,
  ASpalte: Integer): string;
begin
  if (AZeile < 0) or (AZeile >= Zeilenanzahl) or
    (ASpalte < 0) or (ASpalte >= FSpaltenanzahl) then
    raise ERangeError.Create('Die globale Suchzelle liegt ausserhalb des Bereichs.');
  Result := FZellen[AZeile * FSpaltenanzahl + ASpalte];
end;

procedure TTabellenVorschauSeiten.ErzeugeSeiten;
var
  messBild: TBitmap;
  AktuelleSeite: TGlobaleSucheSeite;
  zeile, zeilenHoehe, zeilenProDatensatz, y, startzeile,
    zellenBreite: Integer;
  seitenFaktor, breite, verfuegbar: Double;
  zellenZeilen: array[0..SPALTENANZAHL - 1] of TStringList;
  spalte: Integer;
begin
  while FSeiten.Count > 0 do
  begin
    TGlobaleSucheSeite(FSeiten[FSeiten.Count - 1]).Free;
    FSeiten.Delete(FSeiten.Count - 1);
  end;

  messBild := TBitmap.Create;
  try
    messBild.Width := FSeitenBreite;
    messBild.Height := FSeitenHoehe;
    messBild.Canvas.Font.Name := 'Arial';
    messBild.Canvas.Font.Height := -11;
    seitenFaktor := (FSeitenBreite - 2 * RANDBREITE) / FLayoutbreite;
    zeilenHoehe := messBild.Canvas.TextHeight('Ag') + 2;
    verfuegbar := FSeitenHoehe - KOPFUNTEN - FUSSOBEN;
    if verfuegbar < zeilenHoehe then
      raise Exception.Create('Der globale Suchbericht hat keinen Textbereich.');

    startzeile := 0;
    y := KOPFUNTEN;
    for zeile := 0 to Zeilenanzahl - 1 do
    begin
      zeilenProDatensatz := 1;
      for spalte := 0 to FSpaltenanzahl - 1 do
      begin
        breite := FSpaltenBreiten[spalte] * seitenFaktor;
        zellenBreite := Round(breite) - 2;
        if zellenBreite < 1 then
          zellenBreite := 1;
        zellenZeilen[spalte] := ZeilenFuerText(messBild.Canvas,
          GetZellenwert(zeile, spalte), zellenBreite);
        try
          if zellenZeilen[spalte].Count > zeilenProDatensatz then
            zeilenProDatensatz := zellenZeilen[spalte].Count;
        finally
          zellenZeilen[spalte].Free;
        end;
      end;
      if zeilenProDatensatz * zeilenHoehe > verfuegbar then
        raise Exception.CreateFmt(
          'Eine globale Suchzeile ist zu hoch fuer eine Druckseite (Zeile %d).',
          [zeile + 1]);
      if (y + zeilenProDatensatz * zeilenHoehe > FSeitenHoehe - FUSSOBEN) and
        (zeile > startzeile) then
      begin
        AktuelleSeite := TGlobaleSucheSeite.Create;
        AktuelleSeite.ErsteZeile := startzeile;
        AktuelleSeite.LetzteZeile := zeile - 1;
        FSeiten.Add(AktuelleSeite);
        startzeile := zeile;
        y := KOPFUNTEN;
      end;
      Inc(y, zeilenProDatensatz * zeilenHoehe);
    end;

    AktuelleSeite := TGlobaleSucheSeite.Create;
    AktuelleSeite.ErsteZeile := startzeile;
    AktuelleSeite.LetzteZeile := Zeilenanzahl - 1;
    FSeiten.Add(AktuelleSeite);
    for zeile := 0 to FSeiten.Count - 1 do
    begin
      AktuelleSeite := TGlobaleSucheSeite(FSeiten[zeile]);
      AktuelleSeite.Bild := TBitmap.Create;
      AktuelleSeite.Bild.Width := FSeitenBreite;
      AktuelleSeite.Bild.Height := FSeitenHoehe;
      ZeichneBereich(AktuelleSeite.Bild.Canvas, FSeitenBreite, FSeitenHoehe,
        AktuelleSeite.ErsteZeile, AktuelleSeite.LetzteZeile, zeile,
        FSeiten.Count);
    end;
  finally
    messBild.Free;
  end;
end;

procedure TTabellenVorschauSeiten.SetzeSeitengroesse(ABreite,
  AHoehe: Integer);
begin
  if (ABreite < 400) or (AHoehe < 500) then
    raise Exception.Create('Die Seitengroesse der globalen Suche ist ungueltig.');
  if (FSeitenBreite = ABreite) and (FSeitenHoehe = AHoehe) then
    Exit;
  FSeitenBreite := ABreite;
  FSeitenHoehe := AHoehe;
  ErzeugeSeiten;
end;

function TTabellenVorschauSeiten.Seite(AIndex: Integer): TBitmap;
begin
  if (AIndex < 0) or (AIndex >= FSeiten.Count) then
    raise ERangeError.Create('Die globale Suchseitennummer liegt ausserhalb des Bereichs.');
  Result := TGlobaleSucheSeite(FSeiten[AIndex]).Bild;
end;

procedure TTabellenVorschauSeiten.ZeichneSeite(ACanvas: TCanvas;
  ABreite, AHoehe, AIndex: Integer);
var
  AktuelleSeite: TGlobaleSucheSeite;
begin
  if ACanvas = nil then
    raise Exception.Create('Die globale Such-Zeichenflaeche fehlt.');
  if (ABreite < 1) or (AHoehe < 1) then
    raise Exception.Create('Die Zielseitengroesse der globalen Suche ist ungueltig.');
  if (AIndex < 0) or (AIndex >= FSeiten.Count) then
    raise ERangeError.Create('Die globale Suchseitennummer liegt ausserhalb des Bereichs.');
  AktuelleSeite := TGlobaleSucheSeite(FSeiten[AIndex]);
  ZeichneBereich(ACanvas, ABreite, AHoehe, AktuelleSeite.ErsteZeile,
    AktuelleSeite.LetzteZeile, AIndex, FSeiten.Count);
end;

procedure TTabellenVorschauSeiten.ZeichneBereich(ACanvas: TCanvas;
  ABreite, AHoehe, AErsteZeile, ALetzteZeile, ASeitennummer,
  ASeitenanzahl: Integer);
var
  faktorX, faktorY, skalierung, layoutFaktor: Double;
  versatzX, versatzY, zeile, spalte, zellenBreite, zeilenHoehe,
    ZeilenImBlock, zeileHoehe, zellenLinks, i: Integer;
  zellenZeilen: array[0..SPALTENANZAHL - 1] of TStringList;
begin
  faktorX := ABreite / FSeitenBreite;
  faktorY := AHoehe / FSeitenHoehe;
  skalierung := faktorX;
  if faktorY < skalierung then
    skalierung := faktorY;
  if skalierung <= 0 then
    raise Exception.Create('Die Skalierung der globalen Suche ist ungueltig.');
  versatzX := (ABreite - Round(FSeitenBreite * skalierung)) div 2;
  versatzY := (AHoehe - Round(FSeitenHoehe * skalierung)) div 2;
  layoutFaktor := (FSeitenBreite - 2 * RANDBREITE) / FLayoutbreite;

  ACanvas.Brush.Color := clWhite;
  ACanvas.Pen.Color := clWhite;
  ACanvas.Rectangle(0, 0, ABreite, AHoehe);
  ACanvas.Font.Name := 'Arial';
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Height := -Skaliert(16, skalierung);
  ACanvas.Font.Color := clBlack;
  ACanvas.TextOut(versatzX +
    (Round(FSeitenBreite * skalierung) - ACanvas.TextWidth(FTitel)) div 2,
    versatzY + Skaliert(8, skalierung), FTitel);
  ACanvas.Font.Style := [];
  ACanvas.Font.Height := -Skaliert(10, skalierung);
  if FFoko then
  begin
    for spalte := 0 to FSpaltenanzahl - 1 do
      ACanvas.TextOut(versatzX + Skaliert(RANDBREITE, skalierung) +
        Skaliert(Round(FSpaltenLinks[spalte] * layoutFaktor), skalierung),
        versatzY + Skaliert(34, skalierung), FSpaltenTitel[spalte]);
  end
  else
    ACanvas.TextOut(versatzX +
      (Round(FSeitenBreite * skalierung) - ACanvas.TextWidth(FUntertitel)) div 2,
      versatzY + Skaliert(34, skalierung), FUntertitel);

  ACanvas.Pen.Color := clBlack;
  ACanvas.MoveTo(versatzX + Skaliert(RANDBREITE, skalierung),
    versatzY + Skaliert(KOPFUNTEN - 5, skalierung));
  ACanvas.LineTo(versatzX +
    Skaliert(FSeitenBreite - RANDBREITE, skalierung),
    versatzY + Skaliert(KOPFUNTEN - 5, skalierung));
  ACanvas.Font.Height := -Skaliert(11, skalierung);
  zeilenHoehe := ACanvas.TextHeight('Ag') + 2;
  versatzY := versatzY + Skaliert(KOPFUNTEN, skalierung);

  for zeile := AErsteZeile to ALetzteZeile do
  begin
    ZeilenImBlock := 1;
    for spalte := 0 to FSpaltenanzahl - 1 do
    begin
      zellenBreite := Round(FSpaltenBreiten[spalte] * layoutFaktor *
        skalierung) - 2;
      if zellenBreite < 1 then
        zellenBreite := 1;
      zellenZeilen[spalte] := ZeilenFuerText(ACanvas,
        GetZellenwert(zeile, spalte), zellenBreite);
      if zellenZeilen[spalte].Count > ZeilenImBlock then
        ZeilenImBlock := zellenZeilen[spalte].Count;
    end;

    zeileHoehe := ZeilenImBlock * zeilenHoehe;
    try
      for spalte := 0 to FSpaltenanzahl - 1 do
      begin
        zellenLinks := versatzX + Skaliert(RANDBREITE, skalierung) +
          Skaliert(Round(FSpaltenLinks[spalte] * layoutFaktor), skalierung);
        for i := 0 to zellenZeilen[spalte].Count - 1 do
          ACanvas.TextOut(zellenLinks,
            versatzY + i * zeilenHoehe, zellenZeilen[spalte][i]);
      end;
    finally
      for spalte := 0 to FSpaltenanzahl - 1 do
        zellenZeilen[spalte].Free;
    end;
    Inc(versatzY, zeileHoehe);
  end;

  ACanvas.Pen.Color := clSilver;
  ACanvas.MoveTo(versatzX + Skaliert(RANDBREITE, skalierung),
    versatzY + Skaliert(4, skalierung));
  ACanvas.LineTo(versatzX +
    Skaliert(FSeitenBreite - RANDBREITE, skalierung),
    versatzY + Skaliert(4, skalierung));
  ACanvas.Font.Height := -Skaliert(9, skalierung);
  ACanvas.TextOut(versatzX + Skaliert(RANDBREITE, skalierung),
    versatzY + Skaliert(10, skalierung), FormatDateTime('dd.mm.yyyy', Date));
  ACanvas.TextOut(versatzX +
    Skaliert(FSeitenBreite - RANDBREITE - 90, skalierung),
    versatzY + Skaliert(10, skalierung),
    Format('Seite %d / %d', [ASeitennummer + 1, ASeitenanzahl]));
end;

constructor TGlobaleSucheVorschauQuelle.Create(ADaten: TDataSet;
  const ATitel, AUntertitel: string);
begin
  inherited Create;
  FSeiten := TGlobaleSucheVorschauSeiten.Create(ADaten, ATitel, AUntertitel,
    1123, 794);
end;

destructor TGlobaleSucheVorschauQuelle.Destroy;
begin
  FSeiten.Free;
  inherited Destroy;
end;

function TGlobaleSucheVorschauQuelle.GetPageCount: Integer;
begin
  Result := FSeiten.Anzahl;
end;

function TGlobaleSucheVorschauQuelle.GetPageDefinition(
  AIndex: Integer): TReportPageDefinition;
var
  Breite, Hoehe: Integer;
begin
  if (AIndex < 0) or (AIndex >= FSeiten.Anzahl) then
    raise ERangeError.Create('Ungültige Vorschauseite.');
  Breite := Round(FSeiten.SeitenBreite * 72 / 96);
  Hoehe := Round(FSeiten.SeitenHoehe * 72 / 96);
  Result.WidthPoints := Breite;
  Result.HeightPoints := Hoehe;
  if Breite >= Hoehe then
    Result.Orientation := rpoLandscape
  else
    Result.Orientation := rpoPortrait;
end;

procedure TGlobaleSucheVorschauQuelle.RenderPage(AIndex: Integer;
  ACanvas: TCanvas; const ATargetBounds: TRect);
var
  Breite, Hoehe: Integer;
begin
  if ACanvas = nil then
    raise EArgumentNilException.Create('ACanvas');
  Breite := ATargetBounds.Right - ATargetBounds.Left;
  Hoehe := ATargetBounds.Bottom - ATargetBounds.Top;
  if (Breite < 1) or (Hoehe < 1) then
    raise EArgumentException.Create('Ungültiger Seitenbereich.');
  FSeiten.ZeichneSeite(ACanvas, Breite, Hoehe, AIndex);
end;

function ErzeugeGlobaleSucheVorschauSeiten(ADaten: TDataSet;
  const ATitel, AUntertitel: string): IReportPageSource;
begin
  Result := TGlobaleSucheVorschauQuelle.Create(ADaten, ATitel, AUntertitel);
end;

type
  TFokoVorschauQuelle = class(TInterfacedObject, IReportPageSource)
  private
    FSeiten: TTabellenVorschauSeiten;
  public
    constructor Create(ADaten: TDataSet);
    destructor Destroy; override;
    function GetPageCount: Integer;
    function GetPageDefinition(AIndex: Integer): TReportPageDefinition;
    procedure RenderPage(AIndex: Integer; ACanvas: TCanvas;
      const ATargetBounds: TRect);
  end;

constructor TFokoVorschauQuelle.Create(ADaten: TDataSet);
begin
  inherited Create;
  FSeiten := TTabellenVorschauSeiten.CreateFoko(ADaten, 794, 1123);
end;

destructor TFokoVorschauQuelle.Destroy;
begin
  FSeiten.Free;
  inherited Destroy;
end;

function TFokoVorschauQuelle.GetPageCount: Integer;
begin
  Result := FSeiten.Anzahl;
end;

function TFokoVorschauQuelle.GetPageDefinition(
  AIndex: Integer): TReportPageDefinition;
var
  Breite, Hoehe: Integer;
begin
  if (AIndex < 0) or (AIndex >= FSeiten.Anzahl) then
    raise ERangeError.Create('Ungültige Vorschauseite.');
  Breite := Round(FSeiten.SeitenBreite * 72 / 96);
  Hoehe := Round(FSeiten.SeitenHoehe * 72 / 96);
  Result.WidthPoints := Breite;
  Result.HeightPoints := Hoehe;
  if Breite >= Hoehe then
    Result.Orientation := rpoLandscape
  else
    Result.Orientation := rpoPortrait;
end;

procedure TFokoVorschauQuelle.RenderPage(AIndex: Integer;
  ACanvas: TCanvas; const ATargetBounds: TRect);
var
  Breite, Hoehe: Integer;
begin
  if ACanvas = nil then
    raise EArgumentNilException.Create('ACanvas');
  if (AIndex < 0) or (AIndex >= FSeiten.Anzahl) then
    raise ERangeError.Create('Ungültige Vorschauseite.');
  Breite := ATargetBounds.Right - ATargetBounds.Left;
  Hoehe := ATargetBounds.Bottom - ATargetBounds.Top;
  if (Breite < 1) or (Hoehe < 1) then
    raise EArgumentException.Create('Ungültiger Seitenbereich.');
  FSeiten.ZeichneSeite(ACanvas, Breite, Hoehe, AIndex);
end;

function ErzeugeFokoVorschauSeiten(ADaten: TDataSet): IReportPageSource;
begin
  Result := TFokoVorschauQuelle.Create(ADaten);
end;

end.
