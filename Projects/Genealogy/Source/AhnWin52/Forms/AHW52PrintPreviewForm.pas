unit AHW52PrintPreviewForm;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, Forms, Controls, StdCtrls, ExtCtrls, Spin, Dialogs,
  ReportPdfContracts, AHW52ReportPrinter;

type
  TAHW52PrintPreviewForm = class(TForm)
  private
    FPages: IReportPageSource;
    FWriter: IReportPdfWriter;
    FPrinter: IAHW52ReportPrinter;
    FPage: Integer;
    FTitle: string;
    FToolbar: TPanel;
    FScroll: TScrollBox;
    FImage: TImage;
    FStatus: TLabel;
    FPrevious, FNext, FPdf, FPrint, FClose: TButton;
    FZoom: TSpinEdit;
    procedure PreviousClick(Sender: TObject);
    procedure NextClick(Sender: TObject);
    procedure ZoomChanged(Sender: TObject);
    procedure PdfClick(Sender: TObject);
    procedure PrintClick(Sender: TObject);
    procedure CloseClick(Sender: TObject);
    procedure UpdatePage;
  public
    constructor CreatePreview(AOwner: TComponent; const ATitle: string;
      const APages: IReportPageSource; const AWriter: IReportPdfWriter;
      const APrinter: IAHW52ReportPrinter);
    procedure SetPage(AIndex: Integer);
    procedure SetZoom(APercent: Integer);
    procedure ExportPdf(const AFileName: string);
    function PrintReport: Boolean;
    property PageIndex: Integer read FPage;
    property StatusLabel: TLabel read FStatus;
    property PrintButton: TButton read FPrint;
    property PdfButton: TButton read FPdf;
  end;

implementation

uses SysUtils, Graphics, Types;

constructor TAHW52PrintPreviewForm.CreatePreview(AOwner: TComponent;
  const ATitle: string; const APages: IReportPageSource;
  const AWriter: IReportPdfWriter; const APrinter: IAHW52ReportPrinter);
  function AddButton(const ACaption: string; ALeft, AWidth: Integer;
    AClick: TNotifyEvent): TButton;
  begin
    Result := TButton.Create(Self);
    Result.Parent := FToolbar;
    Result.SetBounds(ALeft, 7, AWidth, 27);
    Result.Caption := ACaption;
    Result.OnClick := AClick;
  end;
var
  ZoomLabel: TLabel;
begin
  inherited CreateNew(AOwner);
  if APages = nil then raise EArgumentNilException.Create('APages');
  if APages.GetPageCount <= 0 then
    raise EReportPdfError.Create('Der Bericht enthält keine Seiten.');
  FPages := APages;
  FWriter := AWriter;
  FPrinter := APrinter;
  FTitle := ATitle;
  Caption := 'Druckvorschau';
  Position := poScreenCenter;
  ClientWidth := 792;
  ClientHeight := 545;
  FToolbar := TPanel.Create(Self);
  FToolbar.Parent := Self;
  FToolbar.Align := alTop;
  FToolbar.Height := 58;
  FPrevious := AddButton('<', 8, 36, @PreviousClick);
  FNext := AddButton('>', 48, 36, @NextClick);
  FStatus := TLabel.Create(Self);
  FStatus.Parent := FToolbar;
  FStatus.SetBounds(95, 14, 105, 20);
  FStatus.AutoSize := False;
  ZoomLabel := TLabel.Create(Self);
  ZoomLabel.Parent := FToolbar;
  ZoomLabel.SetBounds(210, 14, 55, 20);
  ZoomLabel.Caption := 'Zoom %';
  FZoom := TSpinEdit.Create(Self);
  FZoom.Parent := FToolbar;
  FZoom.SetBounds(265, 7, 65, 27);
  FZoom.MinValue := 25;
  FZoom.MaxValue := 200;
  FZoom.Value := 100;
  FZoom.OnChange := @ZoomChanged;
  FPrint := AddButton('Drucken', 340, 80, @PrintClick);
  FPrint.Enabled := FPrinter <> nil;
  FPdf := AddButton('PDF', 425, 65, @PdfClick);
  FPdf.Enabled := FWriter <> nil;
  FClose := AddButton('Fertig', 695, 80, @CloseClick);
  FClose.Anchors := [akTop, akRight];
  FScroll := TScrollBox.Create(Self);
  FScroll.Parent := Self;
  FScroll.Align := alClient;
  FImage := TImage.Create(Self);
  FImage.Parent := FScroll;
  FImage.SetBounds(8, 8, 10, 10);
  UpdatePage;
end;

procedure TAHW52PrintPreviewForm.UpdatePage;
var
  Definition: TReportPageDefinition;
  Bitmap: TBitmap;
  W, H: Integer;
begin
  Definition := FPages.GetPageDefinition(FPage);
  ValidateReportPageDefinition(Definition);
  W := Round(Definition.WidthPoints * (96.0 / 72.0) * FZoom.Value / 100);
  H := Round(Definition.HeightPoints * (96.0 / 72.0) * FZoom.Value / 100);
  if (W < 1) or (H < 1) or (W > 4000) or (H > 4000) then
    raise EReportPdfError.Create('Die Vorschauseite ist zu groß.');
  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(W, H);
    FPages.RenderPage(FPage, Bitmap.Canvas, Rect(0, 0, W, H));
    FImage.Picture.Assign(Bitmap);
    FImage.Width := W;
    FImage.Height := H;
  finally
    Bitmap.Free;
  end;
  FStatus.Caption := Format('Seite %d von %d', [FPage + 1, FPages.GetPageCount]);
  FPrevious.Enabled := FPage > 0;
  FNext.Enabled := FPage + 1 < FPages.GetPageCount;
end;

procedure TAHW52PrintPreviewForm.SetPage(AIndex: Integer);
var
  OldPage: Integer;
begin
  if (AIndex < 0) or (AIndex >= FPages.GetPageCount) then
    raise ERangeError.Create('Ungültige Vorschauseite.');
  OldPage := FPage;
  FPage := AIndex;
  try
    UpdatePage;
  except
    FPage := OldPage;
    raise;
  end;
end;

procedure TAHW52PrintPreviewForm.SetZoom(APercent: Integer);
begin
  if (APercent < 25) or (APercent > 200) then
    raise ERangeError.Create('Ungültiger Zoom.');
  FZoom.Value := APercent;
end;

procedure TAHW52PrintPreviewForm.ExportPdf(const AFileName: string);
var
  Metadata: TReportPdfMetadata;
begin
  Metadata := Default(TReportPdfMetadata);
  Metadata.Title := FTitle;
  Metadata.Creator := 'AhnenWin 5.2';
  ExportReportToPdf(Metadata, FPages, FWriter, AFileName);
end;

function TAHW52PrintPreviewForm.PrintReport: Boolean;
begin
  if FPrinter = nil then
    raise EReportPdfArgumentError.Create('Kein Druckdienst verfügbar.');
  Result := FPrinter.Print(FTitle, FPages);
end;

procedure TAHW52PrintPreviewForm.PreviousClick(Sender: TObject);
begin
  if FPage > 0 then SetPage(FPage - 1);
end;

procedure TAHW52PrintPreviewForm.NextClick(Sender: TObject);
begin
  if FPage + 1 < FPages.GetPageCount then SetPage(FPage + 1);
end;

procedure TAHW52PrintPreviewForm.ZoomChanged(Sender: TObject);
begin
  UpdatePage;
end;

procedure TAHW52PrintPreviewForm.PdfClick(Sender: TObject);
var
  Dialog: TSaveDialog;
begin
  Dialog := TSaveDialog.Create(Self);
  try
    Dialog.Filter := 'PDF-Dateien|*.pdf';
    Dialog.DefaultExt := 'pdf';
    Dialog.Options := Dialog.Options + [ofOverwritePrompt];
    if Dialog.Execute then
      try
        ExportPdf(Dialog.FileName);
      except
        on E: Exception do ShowMessage('PDF konnte nicht erstellt werden: ' + E.Message);
      end;
  finally
    Dialog.Free;
  end;
end;

procedure TAHW52PrintPreviewForm.PrintClick(Sender: TObject);
begin
  try
    PrintReport;
  except
    on E: Exception do ShowMessage('Drucken fehlgeschlagen: ' + E.Message);
  end;
end;

procedure TAHW52PrintPreviewForm.CloseClick(Sender: TObject);
begin
  ModalResult := mrClose;
  Close;
end;

end.
