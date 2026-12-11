unit FpPdfReportWriter;

{$IFDEF FPC}
{$MODE DELPHI}
{$H+}
{$ENDIF}

interface

uses
  ReportPdfContracts;

type
  TFpPdfReportWriter = class(TInterfacedObject, IReportPdfWriter)
  public
    procedure WriteDocument(const AMetadata: TReportPdfMetadata;
      const APages: IReportPageSource; const AFileName: string);
  end;

implementation

uses
  Classes, SysUtils, Graphics, Types, FPReadBMP, fpImage, fppdf,
  ReportPdfFilePublisher;

type
  TReportPdfDictionary = class(TPDFDictionary)
  public
    procedure AddValue(const AKey: string; const AValue: TPDFObject);
  end;

  TReportPdfDocument = class(TPDFDocument)
  private
    FSubject: string;
  protected
    procedure CreateInfoEntry(UseUTF16: Boolean); override;
  end;

procedure TReportPdfDictionary.AddValue(const AKey: string;
  const AValue: TPDFObject);
begin
  AddElement(AKey, AValue);
end;

procedure TReportPdfDocument.CreateInfoEntry(UseUTF16: Boolean);
var
  infoDictionary: TPDFDictionary;
  subjectValue: TPDFObject;
begin
  inherited CreateInfoEntry(UseUTF16);
  if FSubject = '' then
    Exit;

  infoDictionary := GlobalXRefs[GlobalXRefCount - 1].Dict;
  if UseUTF16 then
    subjectValue := CreateUTF16String(UTF8Decode(FSubject), -1)
  else
    subjectValue := CreateString(FSubject);
  { This stateless helper only exposes the base dictionary's protected API. }
  TReportPdfDictionary(infoDictionary).AddValue('Subject', subjectValue);
end;

function PagePixelExtent(APoints: Cardinal): Integer;
var
  pixelExtent: Int64;
begin
  if APoints > High(Integer) then
    raise EReportPdfError.Create(
      'Report page dimensions exceed the supported PDF range.');

  pixelExtent := Round(APoints * (96.0 / 72.0));
  if (pixelExtent <= 0) or (pixelExtent > High(Integer)) then
    raise EReportPdfError.Create(
      'Report page dimensions exceed the supported raster range.');
  Result := pixelExtent;
end;

procedure ConfigurePage(APdfPage: TPDFPage;
  const ADefinition: TReportPageDefinition);
var
  paper: TPDFPaper;
begin
  paper.W := ADefinition.WidthPoints;
  paper.H := ADefinition.HeightPoints;
  paper.Printable.T := 0;
  paper.Printable.L := 0;
  paper.Printable.R := 0;
  paper.Printable.B := 0;
  APdfPage.Paper := paper;
  APdfPage.PaperType := ptCustom;
  APdfPage.UnitOfMeasure := uomPixels;
  if ADefinition.Orientation = rpoLandscape then
    APdfPage.Orientation := ppoLandscape
  else
    APdfPage.Orientation := ppoPortrait;
end;

procedure TFpPdfReportWriter.WriteDocument(
  const AMetadata: TReportPdfMetadata; const APages: IReportPageSource;
  const AFileName: string);
var
  document: TReportPdfDocument;
  pdfStream: TMemoryStream;
  bitmapStream: TMemoryStream;
  bitmap: TBitmap;
  pageCount: Integer;
  pageIndex: Integer;
  pageDefinition: TReportPageDefinition;
  pdfPage: TPDFPage;
  pdfSection: TPDFSection;
  imageIndex: Integer;
  pixelWidth: Integer;
  pixelHeight: Integer;
begin
  if APages = nil then
    raise EReportPdfArgumentError.Create('APages must not be nil.');
  if Trim(AFileName) = '' then
    raise EReportPdfArgumentError.Create('AFileName must not be blank.');
  pageCount := APages.GetPageCount;
  if pageCount <= 0 then
    raise EReportPdfError.Create('A report must contain at least one page.');

  document := TReportPdfDocument.Create(nil);
  try
    document.Options := [poPageOriginAtTop, poCompressImages, poUTF16Info];
    document.Infos.Title := AMetadata.Title;
    document.Infos.Author := AMetadata.Author;
    document.Infos.ApplicationName := AMetadata.Creator;
    document.Infos.Keywords := AMetadata.Keywords;
    document.FSubject := AMetadata.Subject;
    document.StartDocument;
    pdfSection := document.Sections.AddSection;

    for pageIndex := 0 to pageCount - 1 do
    begin
      pageDefinition := APages.GetPageDefinition(pageIndex);
      ValidateReportPageDefinition(pageDefinition);
      pixelWidth := PagePixelExtent(pageDefinition.WidthPoints);
      pixelHeight := PagePixelExtent(pageDefinition.HeightPoints);

      bitmap := TBitmap.Create;
      try
        bitmap.PixelFormat := pf24bit;
        bitmap.SetSize(pixelWidth, pixelHeight);
        bitmap.Canvas.Brush.Color := clWhite;
        bitmap.Canvas.FillRect(Rect(0, 0, pixelWidth, pixelHeight));
        APages.RenderPage(pageIndex, bitmap.Canvas,
          Rect(0, 0, pixelWidth, pixelHeight));

        bitmapStream := TMemoryStream.Create;
        try
          bitmap.SaveToStream(bitmapStream);
          bitmapStream.Position := 0;
          imageIndex := document.Images.AddFromStream(bitmapStream,
            TFPReaderBMP);
        finally
          bitmapStream.Free;
        end;
      finally
        bitmap.Free;
      end;

      pdfPage := document.Pages.AddPage;
      ConfigurePage(pdfPage, pageDefinition);
      pdfPage.DrawImage(0, 0, pageDefinition.WidthPoints,
        pageDefinition.HeightPoints, imageIndex);
      pdfSection.AddPage(pdfPage);
    end;

    pdfStream := TMemoryStream.Create;
    try
      document.SaveToStream(pdfStream);
      PublishPdfStream(AFileName, pdfStream);
    finally
      pdfStream.Free;
    end;
  finally
    document.Free;
  end;
end;

end.
