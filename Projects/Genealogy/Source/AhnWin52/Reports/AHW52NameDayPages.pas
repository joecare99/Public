unit AHW52NameDayPages;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses AHW52NameDayContracts, ReportPdfContracts;

function CreateAHW52NameDayPages(const Days: TAHW52NameDays): IReportPageSource;

implementation

uses SysUtils, Math, Graphics, Types;

const
  RowsPerColumn = 56;
  EntriesPerPage = RowsPerColumn * 3;

type
  TNameDayPages = class(TInterfacedObject, IReportPageSource)
  private
    FDays: TAHW52NameDays;
  public
    constructor Create(const Days: TAHW52NameDays);
    function GetPageCount: Integer;
    function GetPageDefinition(AIndex: Integer): TReportPageDefinition;
    procedure RenderPage(AIndex: Integer; ACanvas: TCanvas;
      const ATargetBounds: TRect);
  end;

constructor TNameDayPages.Create(const Days: TAHW52NameDays);
begin
  inherited Create;
  FDays := Copy(Days, 0, Length(Days));
end;

function TNameDayPages.GetPageCount: Integer;
begin
  Result := (Length(FDays) + EntriesPerPage - 1) div EntriesPerPage;
  if Result = 0 then Result := 1;
end;

function TNameDayPages.GetPageDefinition(AIndex: Integer): TReportPageDefinition;
begin
  if (AIndex < 0) or (AIndex >= GetPageCount) then
    raise ERangeError.Create('Ungültige Vorschauseite.');
  Result.WidthPoints := 595;
  Result.HeightPoints := 842;
  Result.Orientation := rpoPortrait;
end;

procedure TNameDayPages.RenderPage(AIndex: Integer; ACanvas: TCanvas;
  const ATargetBounds: TRect);
var
  Width, Height, Margin, Top, LineHeight, ColumnWidth, I, Index, X, Y,
    BodyFontSize: Integer;
  Area: TRect;
begin
  GetPageDefinition(AIndex);
  if ACanvas = nil then raise EArgumentNilException.Create('ACanvas');
  Width := ATargetBounds.Right - ATargetBounds.Left;
  Height := ATargetBounds.Bottom - ATargetBounds.Top;
  if (Width <= 0) or (Height <= 0) then
    raise EArgumentException.Create('Ungültiger Seitenbereich.');
  ACanvas.Brush.Color := clWhite;
  ACanvas.FillRect(ATargetBounds);
  ACanvas.Font.Name := 'Arial';
  ACanvas.Font.Color := clBlack;
  ACanvas.Font.Size := Max(1, Height div 75);
  ACanvas.Font.Style := [fsBold];
  Margin := Width div 25;
  ACanvas.TextOut(ATargetBounds.Left + Margin,
    ATargetBounds.Top + Height div 40, 'Christliche Namenstage');
  ACanvas.Font.Style := [];
  BodyFontSize := Max(1, Height div 110);
  ACanvas.Font.Size := BodyFontSize;
  Top := ATargetBounds.Top + Height div 12;
  LineHeight := Max(1, (Height - Height div 8) div RowsPerColumn);
  ColumnWidth := (Width - 2 * Margin) div 3;
  for I := 0 to EntriesPerPage - 1 do
  begin
    Index := AIndex * EntriesPerPage + I;
    if Index >= Length(FDays) then Break;
    X := ATargetBounds.Left + Margin + (I div RowsPerColumn) * ColumnWidth;
    Y := Top + (I mod RowsPerColumn) * LineHeight;
    Area := Rect(X, Y, X + ColumnWidth * 3 div 4, Y + LineHeight);
    ACanvas.Font.Size := BodyFontSize;
    while (ACanvas.Font.Size > 1) and
      (ACanvas.TextWidth(FDays[Index].Name) > Area.Right - Area.Left) do
      ACanvas.Font.Size := ACanvas.Font.Size - 1;
    ACanvas.TextRect(Area, X, Y, FDays[Index].Name);
    ACanvas.Font.Size := BodyFontSize;
    Area := Rect(X + ColumnWidth * 3 div 4, Y, X + ColumnWidth,
      Y + LineHeight);
    ACanvas.TextRect(Area, Area.Left, Y,
      FDays[Index].Day + '.' + FDays[Index].Month + '.');
  end;
end;

function CreateAHW52NameDayPages(const Days: TAHW52NameDays): IReportPageSource;
begin
  Result := TNameDayPages.Create(Days);
end;

end.
