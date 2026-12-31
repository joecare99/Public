unit AHW52GraphicVorschauSeiten;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, Graphics, ReportPdfContracts;

{ Erzeugt eine einseitige Vorschau fuer eine gerenderte Verwandtschaftsgrafik.
  Das normale Seitenformat ist A4 (Quer- oder Hochformat je nach Grafik);
  mit "frei" (IAHW52FreeFormatPageSource) entspricht die Seite exakt dem
  Zeichenbereich der Grafik (Pixel bei 96 dpi, in PDF-Punkte umgerechnet). }
function CreateAHW52GraphicVorschauSeiten(AGraphic: TBitmap;
  AWidthPx, AHeightPx: Integer): IReportPageSource;

implementation

uses SysUtils, Math, Types;

type
  TAHW52GraphicVorschauSeiten = class(TInterfacedObject, IReportPageSource,
    IAHW52FreeFormatPageSource)
  private
    FGraphic: TBitmap;
    FWidthPx, FHeightPx: Integer;
    FFreeFormat: Boolean;
    function FreeDefinition: TReportPageDefinition;
  public
    constructor Create(AGraphic: TBitmap; AWidthPx, AHeightPx: Integer);
    destructor Destroy; override;
    function GetPageCount: Integer;
    function GetPageDefinition(AIndex: Integer): TReportPageDefinition;
    procedure RenderPage(AIndex: Integer; ACanvas: TCanvas;
      const ATargetBounds: TRect);
    function SupportsFreeFormat: Boolean;
    procedure SetFreeFormat(AValue: Boolean);
    function GetFreeFormatPageDefinition: TReportPageDefinition;
  end;

function PointsFromPixels(APixels: Integer): Cardinal;
begin
  if APixels < 1 then APixels := 1;
  Result := Cardinal(Max(1, Round(APixels * 72.0 / 96.0)));
end;

constructor TAHW52GraphicVorschauSeiten.Create(AGraphic: TBitmap;
  AWidthPx, AHeightPx: Integer);
begin
  inherited Create;
  if AGraphic = nil then
    raise EArgumentNilException.Create('AGraphic');
  if (AWidthPx < 1) or (AHeightPx < 1) then
    raise EArgumentException.Create('Ungueltige Grafikgroesse.');
  FGraphic := TBitmap.Create;
  try
    FGraphic.PixelFormat := pf24bit;
    FGraphic.SetSize(AWidthPx, AHeightPx);
    FGraphic.Canvas.Brush.Color := clWhite;
    FGraphic.Canvas.FillRect(Rect(0, 0, AWidthPx, AHeightPx));
    FGraphic.Canvas.Draw(0, 0, AGraphic);
  except
    FGraphic.Free;
    raise;
  end;
  FWidthPx := AWidthPx;
  FHeightPx := AHeightPx;
  FFreeFormat := False;
end;

destructor TAHW52GraphicVorschauSeiten.Destroy;
begin
  FGraphic.Free;
  inherited Destroy;
end;

function TAHW52GraphicVorschauSeiten.FreeDefinition: TReportPageDefinition;
begin
  Result.WidthPoints := PointsFromPixels(FWidthPx);
  Result.HeightPoints := PointsFromPixels(FHeightPx);
  if Result.WidthPoints >= Result.HeightPoints then
    Result.Orientation := rpoLandscape
  else
    Result.Orientation := rpoPortrait;
end;

function TAHW52GraphicVorschauSeiten.GetPageCount: Integer;
begin
  Result := 1;
end;

function TAHW52GraphicVorschauSeiten.GetPageDefinition(
  AIndex: Integer): TReportPageDefinition;
begin
  if AIndex <> 0 then
    raise ERangeError.Create('Ungueltige Vorschauseite.');
  if FFreeFormat then
    Exit(FreeDefinition);
  Result.Orientation := rpoLandscape;
  if FWidthPx > FHeightPx then
  begin
    Result.WidthPoints := 842;
    Result.HeightPoints := 595;
  end
  else
  begin
    Result.WidthPoints := 595;
    Result.HeightPoints := 842;
    Result.Orientation := rpoPortrait;
  end;
end;

procedure TAHW52GraphicVorschauSeiten.RenderPage(AIndex: Integer;
  ACanvas: TCanvas; const ATargetBounds: TRect);
var
  W, H, RandX, RandY, ZielBreite, ZielHoehe, X, Y: Integer;
  Faktor: Double;
begin
  if AIndex <> 0 then
    raise ERangeError.Create('Ungueltige Vorschauseite.');
  if ACanvas = nil then raise EArgumentNilException.Create('ACanvas');
  W := ATargetBounds.Right - ATargetBounds.Left;
  H := ATargetBounds.Bottom - ATargetBounds.Top;
  if (W <= 0) or (H <= 0) then
    raise EArgumentException.Create('Ungueltiger Seitenbereich.');
  ACanvas.Brush.Color := clWhite;
  ACanvas.FillRect(ATargetBounds);
  if FFreeFormat then
  begin
    RandX := 0;
    RandY := 0;
  end
  else
  begin
    RandX := W div 25;
    RandY := H div 25;
  end;
  Faktor := (W - 2 * RandX) / FWidthPx;
  if (H - 2 * RandY) / FHeightPx < Faktor then
    Faktor := (H - 2 * RandY) / FHeightPx;
  if Faktor <= 0 then Exit;
  ZielBreite := Max(1, Round(FWidthPx * Faktor));
  ZielHoehe := Max(1, Round(FHeightPx * Faktor));
  X := ATargetBounds.Left + (W - ZielBreite) div 2;
  Y := ATargetBounds.Top + (H - ZielHoehe) div 2;
  ACanvas.StretchDraw(Rect(X, Y, X + ZielBreite, Y + ZielHoehe), FGraphic);
end;

function TAHW52GraphicVorschauSeiten.SupportsFreeFormat: Boolean;
begin
  Result := True;
end;

procedure TAHW52GraphicVorschauSeiten.SetFreeFormat(AValue: Boolean);
begin
  FFreeFormat := AValue;
end;

function TAHW52GraphicVorschauSeiten.GetFreeFormatPageDefinition:
  TReportPageDefinition;
begin
  Result := FreeDefinition;
end;

function CreateAHW52GraphicVorschauSeiten(AGraphic: TBitmap;
  AWidthPx, AHeightPx: Integer): IReportPageSource;
begin
  Result := TAHW52GraphicVorschauSeiten.Create(AGraphic, AWidthPx, AHeightPx);
end;

end.
