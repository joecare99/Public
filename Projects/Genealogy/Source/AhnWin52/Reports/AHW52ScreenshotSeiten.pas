unit AHW52ScreenshotSeiten;

{ Portierungszusatz fuer "Bildschirm drucken": Die Delphi-Referenz druckt
  das Formular ueber TForm.Print. LCL kennt diese Methode nicht; der Port
  nimmt daher einen Screenshot des Hauptfensters und stellt ihn als
  IReportPageSource fuer Vorschau und Drucker zur Verfuegung. }

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, Graphics, ReportPdfContracts;

function CreateAHW52ScreenshotSeiten(const ATitel: string;
  ABitmap: TBitmap): IReportPageSource;

implementation

uses SysUtils, Types;

type
  TAHW52ScreenshotSeiten = class(TInterfacedObject, IReportPageSource)
  private
    FTitle: string;
    FBitmap: TBitmap;
  public
    constructor Create(const ATitel: string; ABitmap: TBitmap);
    destructor Destroy; override;
    function GetPageCount: Integer;
    function GetPageDefinition(AIndex: Integer): TReportPageDefinition;
    procedure RenderPage(AIndex: Integer; ACanvas: TCanvas;
      const ATargetBounds: TRect);
  end;

constructor TAHW52ScreenshotSeiten.Create(const ATitel: string;
  ABitmap: TBitmap);
begin
  inherited Create;
  if ABitmap = nil then
    raise EArgumentNilException.Create('ABitmap');
  if (ABitmap.Width <= 0) or (ABitmap.Height <= 0) then
    raise EReportPdfArgumentError.Create('Der Bildschirmausschnitt ist leer.');
  FTitle := ATitel;
  FBitmap := TBitmap.Create;
  try
    FBitmap.Assign(ABitmap);
  except
    FBitmap.Free;
    raise;
  end;
end;

destructor TAHW52ScreenshotSeiten.Destroy;
begin
  FBitmap.Free;
  inherited Destroy;
end;

function TAHW52ScreenshotSeiten.GetPageCount: Integer;
begin
  Result := 1;
end;

function TAHW52ScreenshotSeiten.GetPageDefinition(
  AIndex: Integer): TReportPageDefinition;
var
  Breite, Hoehe: Integer;
begin
  if AIndex <> 0 then
    raise ERangeError.Create('Ungültige Vorschauseite.');
  Breite := Round(FBitmap.Width * 72 / 96);
  Hoehe := Round(FBitmap.Height * 72 / 96);
  if (Breite < 1) or (Hoehe < 1) then
    raise EReportPdfArgumentError.Create(
      'Der Bildschirmausschnitt ist zu klein.');
  Result.WidthPoints := Breite;
  Result.HeightPoints := Hoehe;
  if Breite >= Hoehe then
    Result.Orientation := rpoLandscape
  else
    Result.Orientation := rpoPortrait;
end;

procedure TAHW52ScreenshotSeiten.RenderPage(AIndex: Integer;
  ACanvas: TCanvas; const ATargetBounds: TRect);
begin
  GetPageDefinition(AIndex);
  if ACanvas = nil then
    raise EArgumentNilException.Create('ACanvas');
  if (ATargetBounds.Right <= ATargetBounds.Left) or
     (ATargetBounds.Bottom <= ATargetBounds.Top) then
    raise EArgumentException.Create('Ungültiger Seitenbereich.');
  ACanvas.Brush.Color := clWhite;
  ACanvas.FillRect(ATargetBounds);
  ACanvas.StretchDraw(ATargetBounds, FBitmap);
end;

function CreateAHW52ScreenshotSeiten(const ATitel: string;
  ABitmap: TBitmap): IReportPageSource;
begin
  Result := TAHW52ScreenshotSeiten.Create(ATitel, ABitmap);
end;

end.
