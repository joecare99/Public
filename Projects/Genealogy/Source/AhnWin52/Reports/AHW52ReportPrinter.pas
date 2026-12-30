unit AHW52ReportPrinter;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Types, Graphics, ReportPdfContracts;

type
  IAHW52ReportPrinter = interface
    ['{F5B541D7-9EF0-4E6F-A090-B1D42D50942C}']
    function Print(const ATitle: string; const APages: IReportPageSource): Boolean;
  end;

  IAHW52PrintTarget = interface
    ['{FC4D3DFA-4AE8-469D-9F3C-1C09DF13C4A5}']
    procedure BeginDocument(const ATitle: string);
    procedure NewPage;
    procedure EndDocument;
    procedure AbortDocument;
    procedure GetMetrics(out Width, Height, DpiX, DpiY: Integer);
    procedure DrawPage(const Bounds: TRect; Bitmap: TBitmap);
  end;

function CreateAHW52ReportPrinter: IAHW52ReportPrinter;
function PrintReportPagesDirect(const ATitle: string;
  const APages: IReportPageSource): Boolean;
function FitReportToPrinter(const Definition: TReportPageDefinition;
  Width, Height, DpiX, DpiY: Integer): TRect;
procedure PrintReportPages(const ATitle: string; const APages: IReportPageSource;
  const ATarget: IAHW52PrintTarget; FirstPage, LastPage: Integer);

implementation

uses SysUtils, Dialogs, Printers, PrintersDlgs;

type
  TAHW52ReportPrinter = class(TInterfacedObject, IAHW52ReportPrinter)
  public
    function Print(const ATitle: string; const APages: IReportPageSource): Boolean;
  end;

  TPrinterTarget = class(TInterfacedObject, IAHW52PrintTarget)
  public
    procedure BeginDocument(const ATitle: string);
    procedure NewPage;
    procedure EndDocument;
    procedure AbortDocument;
    procedure GetMetrics(out Width, Height, DpiX, DpiY: Integer);
    procedure DrawPage(const Bounds: TRect; Bitmap: TBitmap);
  end;

procedure TPrinterTarget.BeginDocument(const ATitle: string);
begin
  Printer.Title := ATitle;
  Printer.BeginDoc;
end;

procedure TPrinterTarget.NewPage;
begin
  Printer.NewPage;
end;

procedure TPrinterTarget.EndDocument;
begin
  Printer.EndDoc;
end;

procedure TPrinterTarget.AbortDocument;
begin
  Printer.Abort;
end;

procedure TPrinterTarget.GetMetrics(out Width, Height, DpiX, DpiY: Integer);
begin
  Width := Printer.PageWidth;
  Height := Printer.PageHeight;
  DpiX := Printer.XDPI;
  DpiY := Printer.YDPI;
end;

procedure TPrinterTarget.DrawPage(const Bounds: TRect; Bitmap: TBitmap);
begin
  Printer.Canvas.StretchDraw(Bounds, Bitmap);
end;

function FitReportToPrinter(const Definition: TReportPageDefinition;
  Width, Height, DpiX, DpiY: Integer): TRect;
var
  DrawWidth, DrawHeight: Integer;
begin
  ValidateReportPageDefinition(Definition);
  if (Width <= 0) or (Height <= 0) or (DpiX <= 0) or (DpiY <= 0) then
    raise EReportPdfError.Create('Der Druckbereich oder die Druckauflösung ist ungültig.');
  DrawWidth := Width;
  if Width * (Double(Definition.HeightPoints) / Definition.WidthPoints) *
    (Double(DpiY) / DpiX) > Height then
  begin
    DrawHeight := Height;
    DrawWidth := Round(Height * (Double(Definition.WidthPoints) /
      Definition.HeightPoints) * (Double(DpiX) / DpiY));
  end
  else
    DrawHeight := Round(Width * (Double(Definition.HeightPoints) /
      Definition.WidthPoints) * (Double(DpiY) / DpiX));
  if (DrawWidth <= 0) or (DrawHeight <= 0) then
    raise EReportPdfError.Create('Der Druckbereich ist zu klein.');
  Result := Rect((Width - DrawWidth) div 2, (Height - DrawHeight) div 2,
    (Width - DrawWidth) div 2 + DrawWidth,
    (Height - DrawHeight) div 2 + DrawHeight);
end;

procedure PrintReportPages(const ATitle: string; const APages: IReportPageSource;
  const ATarget: IAHW52PrintTarget; FirstPage, LastPage: Integer);
var
  I, PixelWidth, PixelHeight, Width, Height, DpiX, DpiY: Integer;
  Definition: TReportPageDefinition;
  Bounds: TRect;
  Bitmap: TBitmap;
begin
  if APages = nil then raise EArgumentNilException.Create('APages');
  if ATarget = nil then raise EArgumentNilException.Create('ATarget');
  if (FirstPage < 1) or (LastPage > APages.GetPageCount) or
    (FirstPage > LastPage) then
    raise EReportPdfError.Create('Ungültiger Druckbereich.');
  ATarget.BeginDocument(ATitle);
  try
    for I := FirstPage - 1 to LastPage - 1 do
    begin
      if I > FirstPage - 1 then ATarget.NewPage;
      Definition := APages.GetPageDefinition(I);
      ATarget.GetMetrics(Width, Height, DpiX, DpiY);
      Bounds := FitReportToPrinter(Definition, Width, Height, DpiX, DpiY);
      PixelWidth := Round(Definition.WidthPoints * (96.0 / 72.0));
      PixelHeight := Round(Definition.HeightPoints * (96.0 / 72.0));
      if (PixelWidth <= 0) or (PixelHeight <= 0) or
        (PixelWidth > 4000) or (PixelHeight > 4000) then
        raise EReportPdfError.Create('Die Druckseite ist zu groß.');
      Bitmap := TBitmap.Create;
      try
        Bitmap.SetSize(PixelWidth, PixelHeight);
        Bitmap.Canvas.Brush.Color := clWhite;
        Bitmap.Canvas.FillRect(Rect(0, 0, PixelWidth, PixelHeight));
        APages.RenderPage(I, Bitmap.Canvas,
          Rect(0, 0, PixelWidth, PixelHeight));
        ATarget.DrawPage(Bounds, Bitmap);
      finally
        Bitmap.Free;
      end;
    end;
    ATarget.EndDocument;
  except
    try
      ATarget.AbortDocument;
    except
    end;
    raise;
  end;
end;

function TAHW52ReportPrinter.Print(const ATitle: string;
  const APages: IReportPageSource): Boolean;
var
  Dialog: TPrintDialog;
  FirstPage, LastPage: Integer;
begin
  Result := False;
  if APages = nil then raise EArgumentNilException.Create('APages');
  if APages.GetPageCount <= 0 then
    raise EReportPdfError.Create('Der Bericht enthält keine Seiten.');
  Dialog := TPrintDialog.Create(nil);
  try
    Dialog.MinPage := 1;
    Dialog.MaxPage := APages.GetPageCount;
    Dialog.FromPage := 1;
    Dialog.ToPage := Dialog.MaxPage;
    Dialog.Options := Dialog.Options + [poPageNums];
    if not Dialog.Execute then Exit;
    FirstPage := 1;
    LastPage := APages.GetPageCount;
    case Dialog.PrintRange of
      prAllPages: ;
      prPageNums:
        begin
          FirstPage := Dialog.FromPage;
          LastPage := Dialog.ToPage;
        end;
    else
      raise EReportPdfError.Create('Dieser Druckbereich wird nicht unterstützt.');
    end;
    PrintReportPages(ATitle, APages, TPrinterTarget.Create, FirstPage, LastPage);
    Result := True;
  finally
    Dialog.Free;
  end;
end;

function PrintReportPagesDirect(const ATitle: string;
  const APages: IReportPageSource): Boolean;
var
  Target: IAHW52PrintTarget;
begin
  if APages = nil then
    raise EArgumentNilException.Create('APages');
  if APages.GetPageCount <= 0 then
    raise EReportPdfError.Create('Der Bericht enthält keine Seiten.');
  Target := TPrinterTarget.Create;
  PrintReportPages(ATitle, APages, Target, 1, APages.GetPageCount);
  Result := True;
end;

function CreateAHW52ReportPrinter: IAHW52ReportPrinter;
begin
  Result := TAHW52ReportPrinter.Create;
end;

end.
