unit WPPDFR2;

{-------------------------------------------------------------------------------
  WPPDFR2 - WPPDFDelphi 5.0 printer component (compatibility stub).

  In the original WPPDFDelphi 5.0, WPPDFR2 declares the concrete PDF
  *printer* component TWPPDFPrinter that descends from the abstract export
  component of WPPDFR1. The decompiled Source\Projects_AhnenWin\WPPDFR2.pas
  is only a 306 byte shell (the class body was not recovered), and the
  library itself is not installed in this environment.

  This stub therefore declares TWPPDFPrinter as a descendant of
  TWPCustomPDFExport, which is exactly the relationship that the decompiled
  WPPDFR2 shows, and which the AHNENWIN units rely on.

  The page/canvas machinery recovered from the IDR decompilation of the
  AHNENWIN units (Unit13.SpeedButton3Click and its nested procs
  sub_00573314/sub_0057316C, Unit16.SpeedButton4Click) uses the following
  WPPDF printer entry points, which are stubbed here under recovered/
  semantic names (original addresses in comments):

    GetCanvas          (005373F4) - page canvas factory
    StartPage          (vmt+4C, called 005731B9 with 5 params)
    EndDoc / FinishDoc (vmt+48=00538C98, vmt+54=00538D00)

  PDF-Backend (Rekonstruktion):
    Jede Seite wird als Enhanced Metafile aufgezeichnet. WPPDFVectorRenderer
    schreibt Text und GDI-Grundformen als PDF-Text bzw. Vektoroperationen;
    StretchDIBits-Bilddaten werden separat als JPEG eingebettet. Eine ganze
    Seite wird nicht mehr gerastert.

  Dependency direction: WPPDFR2 references WPPDFR1, never the other way round.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Graphics, Classes, WPPDFR1;

type
  { Eine fertige PDF-Seite: JPEG-Daten und die Pixelabmessungen der Bitmap. }
  TWPPageMetafile = record
    Data: TMetafile;
    Width, Height: Integer;
    Scale, OffsetX, OffsetY: Double;
  end;

  TWPPDFPrinter = class(TWPCustomPDFExport)
  private
    FCanvasMetafile: TMetafile;
    FMetafileCanvas: TMetafileCanvas;
    FPages: array of TWPPageMetafile;
    FCurrentPageWidth: Integer;
    FCurrentPageHeight: Integer;
    function GetCanvas: TCanvas;
    procedure ClearPages;
    procedure CloseCurrentPage;
    procedure BeginPageWithSize(AWidth, AHeight: Integer);
  public
    { 005731C4-5731CF (Unit13.WritePage), 005373F4: liefert die Zeichen-
      oberflaeche der laufenden PDF-Seite; Kompatibilitaet: TBitmap. }
    property Canvas: TCanvas read GetCanvas;
    { 0057319D-5731E2 / [vmt+4C]: neue Seite (Inhaltshoehe, Seitenhoehe
      und drei vom Aufrufer gepushte Setups) beginnen. }
    procedure StartPage(AContentHeight, APageHeight: Integer;
      AStack3, AStack4, AStack5: Integer);
    procedure StartPageSized(AWidth, AHeight: Integer);
    procedure AddMetafilePage(AMetafile: TMetafile; AWidth, AHeight: Integer;
      AScale, AOffsetX, AOffsetY: Double);
    procedure StartDocument; override;
    procedure EndDoc; override;
    procedure FinishDocument; override;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

implementation

uses
  Windows, fpPDF, WPPDFVectorRenderer;

const
  { Die rekonstruierten Grafikroutinen rechnen mit Skalierungen, die ueber
    eine A4-Seite hinausgehen koennen; die Zeichenflaeche wird daher
    bewusst grosszuegig dimensioniert. }
  PDF_CANVAS_WIDTH = 2400;
  PDF_CANVAS_HEIGHT = 3200;

constructor TWPPDFPrinter.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
end;

destructor TWPPDFPrinter.Destroy;
begin
  FreeAndNil(FMetafileCanvas);
  FreeAndNil(FCanvasMetafile);
  ClearPages;
  inherited Destroy;
end;

procedure TWPPDFPrinter.ClearPages;
var
  i: Integer;
begin
  for i := 0 to High(FPages) do
    FPages[i].Data.Free;
  SetLength(FPages, 0);
end;

function TWPPDFPrinter.GetCanvas: TCanvas;
begin
  if not Assigned(FMetafileCanvas) then
    raise Exception.Create('No PDF page is currently open.');
  Result := FMetafileCanvas;
end;

procedure TWPPDFPrinter.StartDocument;
begin
  FreeAndNil(FMetafileCanvas);
  FreeAndNil(FCanvasMetafile);
  FCurrentPageWidth := 0;
  FCurrentPageHeight := 0;
  ClearPages;
end;

procedure TWPPDFPrinter.StartPage(AContentHeight, APageHeight: Integer;
  AStack3, AStack4, AStack5: Integer);
begin
  BeginPageWithSize(PDF_CANVAS_WIDTH, PDF_CANVAS_HEIGHT);
end;

procedure TWPPDFPrinter.StartPageSized(AWidth, AHeight: Integer);
begin
  BeginPageWithSize(AWidth, AHeight);
end;

procedure TWPPDFPrinter.BeginPageWithSize(AWidth, AHeight: Integer);
begin
  if Assigned(FMetafileCanvas) then
    raise Exception.Create('The previous PDF page has not been closed.');
  if (AWidth < 1) or (AHeight < 1) or (AWidth > 10000) or (AHeight > 10000) then
    raise Exception.Create('The PDF page dimensions are invalid.');
  FCanvasMetafile := TMetafile.Create;
  try
    FCanvasMetafile.Width := AWidth;
    FCanvasMetafile.Height := AHeight;
    FMetafileCanvas := TMetafileCanvas.Create(FCanvasMetafile, 0);
    SetMapMode(FMetafileCanvas.Handle, MM_ANISOTROPIC);
    SetWindowOrgEx(FMetafileCanvas.Handle, 0, 0, nil);
    SetWindowExtEx(FMetafileCanvas.Handle, AWidth, AHeight, nil);
    SetViewportOrgEx(FMetafileCanvas.Handle, 0, 0, nil);
    SetViewportExtEx(FMetafileCanvas.Handle, AWidth, AHeight, nil);
    FMetafileCanvas.Pen.Color := clBlack;
    FMetafileCanvas.Brush.Color := clWhite;
    FCurrentPageWidth := AWidth;
    FCurrentPageHeight := AHeight;
  except
    FreeAndNil(FMetafileCanvas);
    FreeAndNil(FCanvasMetafile);
    FCurrentPageWidth := 0;
    FCurrentPageHeight := 0;
    raise;
  end;
end;

procedure TWPPDFPrinter.CloseCurrentPage;
var
  N: Integer;
begin
  if not Assigned(FMetafileCanvas) then
    Exit;
  FreeAndNil(FMetafileCanvas);
  N := Length(FPages);
  SetLength(FPages, N + 1);
  FPages[N].Data := FCanvasMetafile;
  FPages[N].Width := FCurrentPageWidth;
  FPages[N].Height := FCurrentPageHeight;
  FPages[N].Scale := 1;
  FPages[N].OffsetX := 0;
  FPages[N].OffsetY := 0;
  FCanvasMetafile := nil;
  FCurrentPageWidth := 0;
  FCurrentPageHeight := 0;
end;

procedure TWPPDFPrinter.EndDoc;
begin
  { 00538C98 (vmt+48): finish the active vector-recorded page. }
  CloseCurrentPage;
end;

procedure TWPPDFPrinter.AddMetafilePage(AMetafile: TMetafile;
  AWidth, AHeight: Integer; AScale, AOffsetX, AOffsetY: Double);
var
  N: Integer;
begin
  if (AMetafile = nil) or AMetafile.Empty or (AWidth < 1) or
    (AHeight < 1) or (AScale <= 0) then
    raise Exception.Create('Invalid PDF metafile page.');
  CloseCurrentPage;
  N := Length(FPages);
  SetLength(FPages, N + 1);
  FPages[N].Data := TMetafile.Create;
  FPages[N].Data.Assign(AMetafile);
  FPages[N].Width := AWidth;
  FPages[N].Height := AHeight;
  FPages[N].Scale := AScale;
  FPages[N].OffsetX := AOffsetX;
  FPages[N].OffsetY := AOffsetY;
end;

procedure TWPPDFPrinter.FinishDocument;
var
  Doc: TPDFDocument;
  Section: TPDFSection;
  Page: TPDFPage;
  Paper: TPDFPaper;
  i: Integer;
  OutName: string;
  NumberFormat: TFormatSettings;
begin
  { 00538D00 (vmt+54): write vector content and embedded source images. }
  CloseCurrentPage;
  if Length(FPages) = 0 then
    Exit;
  OutName := Filename;
  if OutName = '' then
    OutName := 'output.pdf';
  Doc := TPDFDocument.Create(nil);
  try
    Doc.Options := [poPageOriginAtTop, poNoEmbeddedFonts];
    Doc.StartDocument;
    Section := Doc.Sections.AddSection;
    for i := 0 to High(FPages) do
    begin
      Page := Doc.Pages.AddPage;
      Section.AddPage(Page);
      Paper.W := FPages[i].Width;
      Paper.H := FPages[i].Height;
      Paper.Printable.T := 0;
      Paper.Printable.L := 0;
      Paper.Printable.R := 0;
      Paper.Printable.B := 0;
      Page.Paper := Paper;
      Page.PaperType := ptCustom;
      Page.UnitOfMeasure := uomPixels;
      if (FPages[i].Scale <> 1) or (FPages[i].OffsetX <> 0) or
        (FPages[i].OffsetY <> 0) then
      begin
        GetLocaleFormatSettings(LOCALE_USER_DEFAULT, NumberFormat);
        NumberFormat.DecimalSeparator := '.';
        Page.PushGraphicsStack;
        { Abschluss mit Zeilenumbruch: Das folgende Objekt beginnt mit
          'q'; ohne Umbruch entsteht der ungueltige Operator 'cmq' und
          die Skalierung bliebe wirkungslos (Seite laeuft ueber). }
        Page.AddObject(TPDFFreeFormString.Create(Doc,
          Format('%.8f 0 0 %.8f %.8f %.8f cm',
            [FPages[i].Scale, FPages[i].Scale,
             FPages[i].OffsetX,
             FPages[i].Height * (1 - FPages[i].Scale) -
               FPages[i].OffsetY], NumberFormat) + #13#10));
      end;
      RenderMetafileToPDF(FPages[i].Data, Doc, Page);
      if (FPages[i].Scale <> 1) or (FPages[i].OffsetX <> 0) or
        (FPages[i].OffsetY <> 0) then
        Page.PopGraphicsStack;
    end;
    Doc.SaveToFile(OutName);
  finally
    Doc.Free;
    ClearPages;
  end;
end;

end.
