unit AHNOsterberechnungSeiten;

{$mode objfpc}{$H+}

interface

uses ReportPdfContracts;

function ErzeugeOsterberechnungSeiten(AJahr: Integer): IReportPageSource;

implementation

uses SysUtils, Math, Graphics, Types, AHNBrowserOsternVM;

type
  TOsterberechnungSeiten = class(TInterfacedObject, IReportPageSource)
  private
    FJahr: Integer;
    FSonntage: TOsterSonntage;
  public
    constructor Create(AJahr: Integer);
    function GetPageCount: Integer;
    function GetPageDefinition(AIndex: Integer): TReportPageDefinition;
    procedure RenderPage(AIndex: Integer; ACanvas: TCanvas;
      const ATargetBounds: TRect);
  end;

constructor TOsterberechnungSeiten.Create(AJahr: Integer);
begin
  inherited Create;
  FSonntage := TForm10ViewModel.Sonntage(AJahr);
  FJahr := AJahr;
end;

function TOsterberechnungSeiten.GetPageCount: Integer;
begin
  Result := 1;
end;

function TOsterberechnungSeiten.GetPageDefinition(AIndex: Integer): TReportPageDefinition;
begin
  if AIndex <> 0 then raise ERangeError.Create('Ungueltige Vorschauseite.');
  Result.WidthPoints := 595;
  Result.HeightPoints := 842;
  Result.Orientation := rpoPortrait;
end;

procedure TOsterberechnungSeiten.RenderPage(AIndex: Integer; ACanvas: TCanvas;
  const ATargetBounds: TRect);
var
  W, H, X, Y, DatumX, Zeilenhoehe, I: Integer;
begin
  GetPageDefinition(AIndex);
  if ACanvas = nil then raise EArgumentNilException.Create('ACanvas');
  W := ATargetBounds.Right - ATargetBounds.Left;
  H := ATargetBounds.Bottom - ATargetBounds.Top;
  if (W <= 0) or (H <= 0) then
    raise EArgumentException.Create('Ungueltiger Seitenbereich.');

  ACanvas.Brush.Color := clWhite;
  ACanvas.FillRect(ATargetBounds);
  ACanvas.Font.Name := 'Arial';
  ACanvas.Font.Color := clBlack;
  ACanvas.Font.Size := Max(1, H div 55);
  ACanvas.Font.Style := [fsBold];
  X := ATargetBounds.Left + W div 12;
  DatumX := ATargetBounds.Left + W * 2 div 3;
  Y := ATargetBounds.Top + H div 16;
  ACanvas.TextOut(X, Y, Format('Sonntage vor und nach Ostern %d', [FJahr]));

  Y := ATargetBounds.Top + H div 7;
  Zeilenhoehe := Max(1, H div 26);
  ACanvas.Font.Size := Max(1, H div 75);
  ACanvas.TextOut(X, Y, 'Sonntag');
  ACanvas.TextOut(DatumX, Y, 'Datum');
  for I := Low(FSonntage) to High(FSonntage) do
  begin
    Inc(Y, Zeilenhoehe);
    if (FSonntage[I].Name = 'Ostern') or (FSonntage[I].Name = 'Pfingsten') then
      ACanvas.Font.Style := [fsBold]
    else
      ACanvas.Font.Style := [];
    ACanvas.TextOut(X, Y, FSonntage[I].Name);
    ACanvas.TextOut(DatumX, Y, FormatDateTime('dd"."mm"."yyyy', FSonntage[I].Datum));
  end;
end;

function ErzeugeOsterberechnungSeiten(AJahr: Integer): IReportPageSource;
begin
  Result := TOsterberechnungSeiten.Create(AJahr);
end;

end.
