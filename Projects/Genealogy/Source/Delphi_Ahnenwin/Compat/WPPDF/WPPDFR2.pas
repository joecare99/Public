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
    Die Zeichenflaeche ist weiterhin eine TBitmap, weil die gezeichneten
    Grafiken ueber ACanvas.TextOut/MoveTo/LineTo/Rectangle/RoundRect laufen.
    Beim EndDoc wird die Seite als JPEG in eine interne Seite liste
    aufgenommen; FinishDocument erzeugt daraus mit dem portierten fpPDF eine
    echte PDF-Datei (ein Bild pro Seite). Damit entsteht erstmals ein
    Delphi-internes PDF ohne die lizenzierte WPPDF-DLL. Es wird bewusst
    keine Byte-Paritaet oder visuelle Gleichheit mit dem Original behauptet.

  Dependency direction: WPPDFR2 references WPPDFR1, never the other way round.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Graphics, Classes, WPPDFR1;

type
  { Eine fertige PDF-Seite: JPEG-Daten und die Pixelabmessungen der Bitmap. }
  TWPPageImage = record
    Data: TMemoryStream;
    Width, Height: Integer;
  end;

  TWPPDFPrinter = class(TWPCustomPDFExport)
  private
    FCanvasBitmap: TBitmap;
    FPageImages: array of TWPPageImage;
    function GetCanvas: TCanvas;
    procedure ClearPageImages;
    procedure AddCurrentPage;
  public
    { 005731C4-5731CF (Unit13.WritePage), 005373F4: liefert die Zeichen-
      oberflaeche der laufenden PDF-Seite; Kompatibilitaet: TBitmap. }
    property Canvas: TCanvas read GetCanvas;
    { 0057319D-5731E2 / [vmt+4C]: neue Seite (Inhaltshoehe, Seitenhoehe
      und drei vom Aufrufer gepushte Setups) beginnen. }
    procedure StartPage(AContentHeight, APageHeight: Integer;
      AStack3, AStack4, AStack5: Integer);
    procedure StartDocument; override;
    procedure EndDoc; override;
    procedure FinishDocument; override;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

implementation

uses
  jpeg, fpPDF;

const
  { Die rekonstruierten Grafikroutinen rechnen mit Skalierungen, die ueber
    eine A4-Seite hinausgehen koennen; die Zeichenflaeche wird daher
    bewusst grosszuegig dimensioniert. }
  PDF_CANVAS_WIDTH = 2400;
  PDF_CANVAS_HEIGHT = 3200;

constructor TWPPDFPrinter.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FCanvasBitmap := TBitmap.Create;
  FCanvasBitmap.Width := PDF_CANVAS_WIDTH;
  FCanvasBitmap.Height := PDF_CANVAS_HEIGHT;
end;

destructor TWPPDFPrinter.Destroy;
begin
  ClearPageImages;
  FCanvasBitmap.Free;
  inherited Destroy;
end;

procedure TWPPDFPrinter.ClearPageImages;
var
  i: Integer;
begin
  for i := 0 to High(FPageImages) do
    FPageImages[i].Data.Free;
  SetLength(FPageImages, 0);
end;

function TWPPDFPrinter.GetCanvas: TCanvas;
begin
  Result := FCanvasBitmap.Canvas;
end;

procedure TWPPDFPrinter.StartDocument;
begin
  ClearPageImages;
  FCanvasBitmap.Width := PDF_CANVAS_WIDTH;
  FCanvasBitmap.Height := PDF_CANVAS_HEIGHT;
end;

procedure TWPPDFPrinter.StartPage(AContentHeight, APageHeight: Integer;
  AStack3, AStack4, AStack5: Integer);
begin
  { Kompatibilitaet: im Original werden hier PDF-Seitengroesse und
    Renderingmasstab ([vmt+4C] Aufruf in Unit13.WritePage 00573199)
    gesetzt; die Rekonstruktion bereitet eine frische, weisse Bitmap vor. }
  FCanvasBitmap.Canvas.Brush.Color := clWhite;
  FCanvasBitmap.Canvas.FillRect(Rect(0, 0, FCanvasBitmap.Width,
    FCanvasBitmap.Height));
end;

procedure TWPPDFPrinter.AddCurrentPage;
var
  J: TJPEGImage;
  MS: TMemoryStream;
  N: Integer;
begin
  J := TJPEGImage.Create;
  MS := TMemoryStream.Create;
  try
    J.Assign(FCanvasBitmap);
    J.CompressionQuality := 85;
    J.SaveToStream(MS);
    MS.Position := 0;
    N := Length(FPageImages);
    SetLength(FPageImages, N + 1);
    FPageImages[N].Data := MS;
    FPageImages[N].Width := FCanvasBitmap.Width;
    FPageImages[N].Height := FCanvasBitmap.Height;
  except
    MS.Free;
    J.Free;
    raise;
  end;
  J.Free;
end;

procedure TWPPDFPrinter.EndDoc;
begin
  { 00538C98 (vmt+48): Seite abschliessen. Die Rekonstruktion legt die
    gerade gezeichnete Bitmap als JPEG-Seite ab. }
  AddCurrentPage;
end;

procedure TWPPDFPrinter.FinishDocument;
var
  Doc: TPDFDocument;
  Section: TPDFSection;
  Page: TPDFPage;
  Paper: TPDFPaper;
  ImgIndex, i: Integer;
  OutName: string;
begin
  { 00538D00 (vmt+54): Export endgueltig schreiben. }
  if Length(FPageImages) = 0 then
    Exit;
  OutName := Filename;
  if OutName = '' then
    OutName := 'output.pdf';
  Doc := TPDFDocument.Create(nil);
  try
    Doc.Options := [poPageOriginAtTop, poNoEmbeddedFonts];
    Doc.StartDocument;
    Section := Doc.Sections.AddSection;
    for i := 0 to High(FPageImages) do
    begin
      Page := Doc.Pages.AddPage;
      Section.AddPage(Page);
      Paper.W := FPageImages[i].Width;
      Paper.H := FPageImages[i].Height;
      Page.Paper := Paper;
      Page.PaperType := ptCustom;
      { Der Seitenausschnitt ist in Pixeln (PDF-Punkten) angegeben: uomPixels
        unterbindet die Millimeter-Umrechnung und macht GetPaperHeight zur
        Bitmap-Hoehe. Mit poPageOriginAtTop misst Y von der Oberkante; die
        Bildunterkante liegt daher bei Paper.H - Bildhoehe = 0. }
      Page.UnitOfMeasure := uomPixels;
      FPageImages[i].Data.Position := 0;
      ImgIndex := Doc.Images.AddJPEGStream(FPageImages[i].Data,
        FPageImages[i].Width, FPageImages[i].Height);
      Page.DrawImageRawSize(0, FPageImages[i].Height,
        FPageImages[i].Width, FPageImages[i].Height, ImgIndex);
    end;
    Doc.SaveToFile(OutName);
  finally
    Doc.Free;
    ClearPageImages;
  end;
end;

end.
