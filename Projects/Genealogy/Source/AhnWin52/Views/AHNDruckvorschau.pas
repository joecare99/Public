unit AHNDruckvorschau;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, Forms, Controls, StdCtrls, ExtCtrls, Spin, Dialogs, Buttons,
  Graphics, ReportPdfContracts, AHW52ReportPrinter;

type
  TDruckvorschauForm = class(TForm)
    shpWert1: TShape;
    panWert2: TPanel;
    panVorschau: TPanel;
    lblAnzeige: TLabel;
    lblZoom: TLabel;
    bvlWert1: TBevel;
    bvlWert2: TBevel;
    lblWert2: TLabel;
    cmbWert1: TComboBox;
    SpinEdit1: TSpinEdit;
    btnWert1: TButton;
    btnWert2: TButton;
    btnWert3: TButton;
    btnWert4: TButton;
    sbtWert2: TSpeedButton;
    sbtWert3: TSpeedButton;
    sbtPDF: TSpeedButton;
    sbtWert1: TSpeedButton;
    imgVorschau: TImage;
    chkFrei: TCheckBox;
    procedure SpinEdit1Change(Sender: TObject);
    procedure btnWert1Click(Sender: TObject);
    procedure btnWert2Click(Sender: TObject);
    procedure btnWert3Click(Sender: TObject);
    procedure btnWert4Click(Sender: TObject);
    procedure sbtWert2Click(Sender: TObject);
    procedure sbtWert3Click(Sender: TObject);
    procedure sbtPDFClick(Sender: TObject);
    procedure sbtWert1Click(Sender: TObject);
    procedure chkFreiClick(Sender: TObject);
  private
    FPages: IReportPageSource;
    FWriter: IReportPdfWriter;
    FPrinter: IAHW52ReportPrinter;
    FPage: Integer;
    FTitle: string;
    FFreeSource: IAHW52FreeFormatPageSource;
    FFreeFormat: Boolean;
    procedure UpdatePage;
  public
    constructor CreatePreview(AOwner: TComponent; const ATitle: string;
      const APages: IReportPageSource; const AWriter: IReportPdfWriter;
      const APrinter: IAHW52ReportPrinter);
    procedure SetPage(AIndex: Integer);
    procedure SetZoom(APercent: Integer);
    procedure SetFreeFormat(AValue: Boolean);
    function FreeFormatPossible: Boolean;
    procedure ExportPdf(const AFileName: string);
    function PrintReport: Boolean;
    property PageIndex: Integer read FPage;
    property FreeFormat: Boolean read FFreeFormat;
    property StatusLabel: TLabel read lblWert2;
    property PrintButton: TSpeedButton read sbtWert2;
    property PdfButton: TSpeedButton read sbtPDF;
    property FreeFormatCheckBox: TCheckBox read chkFrei;
  end;

implementation

{$R *.lfm}
{$WARN 5024 OFF}

uses SysUtils, Types, AHNProgrammUIStrings;

constructor TDruckvorschauForm.CreatePreview(AOwner: TComponent;
  const ATitle: string; const APages: IReportPageSource;
  const AWriter: IReportPdfWriter; const APrinter: IAHW52ReportPrinter);
begin
  inherited Create(AOwner);
  if APages = nil then raise EArgumentNilException.Create('APages');
  if APages.GetPageCount <= 0 then
    raise EReportPdfError.Create('Der Bericht enthält keine Seiten.');
  FPages := APages;
  FWriter := AWriter;
  FPrinter := APrinter;
  FTitle := ATitle;
  Caption := 'Druckvorschau';
  FFreeSource := nil;
  FFreeFormat := False;
  if Supports(FPages, IAHW52FreeFormatPageSource, FFreeSource) and
     FFreeSource.SupportsFreeFormat then
  begin
    chkFrei.Checked := False;
    chkFrei.Visible := True;
  end
  else
  begin
    FFreeSource := nil;
    chkFrei.Checked := False;
    chkFrei.Visible := False;
  end;
  sbtWert2.Enabled := FPrinter <> nil;
  sbtWert3.Enabled := FWriter <> nil;
  sbtPDF.Enabled := FWriter <> nil;
  UpdatePage;
end;

function TDruckvorschauForm.FreeFormatPossible: Boolean;
begin
  Result := FFreeSource <> nil;
end;

procedure TDruckvorschauForm.SetFreeFormat(AValue: Boolean);
begin
  if FFreeSource = nil then
  begin
    if chkFrei.Checked <> AValue then chkFrei.Checked := AValue;
    Exit;
  end;
  if FFreeFormat = AValue then
  begin
    if chkFrei.Checked <> AValue then chkFrei.Checked := AValue;
    Exit;
  end;
  FFreeFormat := AValue;
  FFreeSource.SetFreeFormat(AValue);
  if chkFrei.Checked <> AValue then chkFrei.Checked := AValue;
  UpdatePage;
end;

procedure TDruckvorschauForm.chkFreiClick(Sender: TObject);
begin
  SetFreeFormat(chkFrei.Checked);
end;

procedure TDruckvorschauForm.UpdatePage;
var
  Definition: TReportPageDefinition;
  Bitmap: TBitmap;
  W, H: Integer;
begin
  if FPages = nil then Exit;
  Definition := FPages.GetPageDefinition(FPage);
  ValidateReportPageDefinition(Definition);
  W := Round(Definition.WidthPoints * (96.0 / 72.0) * SpinEdit1.Value / 100);
  H := Round(Definition.HeightPoints * (96.0 / 72.0) * SpinEdit1.Value / 100);
  if (W < 1) or (H < 1) or (W > 4000) or (H > 4000) then
    raise EReportPdfError.Create('Die Vorschauseite ist zu groß.');
  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(W, H);
    FPages.RenderPage(FPage, Bitmap.Canvas, Rect(0, 0, W, H));
    imgVorschau.Picture.Assign(Bitmap);
    imgVorschau.Width := W;
    imgVorschau.Height := H;
  finally
    Bitmap.Free;
  end;
  lblWert2.Caption := Format('Seite %d von %d', [FPage + 1, FPages.GetPageCount]);
  btnWert2.Enabled := FPage > 0;
  btnWert3.Enabled := FPage + 1 < FPages.GetPageCount;
  btnWert1.Enabled := FPage > 0;
  btnWert4.Enabled := FPage + 1 < FPages.GetPageCount;
end;

procedure TDruckvorschauForm.SetPage(AIndex: Integer);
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

procedure TDruckvorschauForm.SetZoom(APercent: Integer);
begin
  if (APercent < 25) or (APercent > 200) then
    raise ERangeError.Create('Ungültiger Zoom.');
  SpinEdit1.Value := APercent;
end;

procedure TDruckvorschauForm.ExportPdf(const AFileName: string);
var
  Metadata: TReportPdfMetadata;
begin
  Metadata := Default(TReportPdfMetadata);
  Metadata.Title := FTitle;
  Metadata.Creator := ProgrammName;
  ExportReportToPdf(Metadata, FPages, FWriter, AFileName);
end;

function TDruckvorschauForm.PrintReport: Boolean;
begin
  if FPrinter = nil then
    raise EReportPdfArgumentError.Create('Kein Druckdienst verfügbar.');
  Result := FPrinter.Print(FTitle, FPages);
end;

procedure TDruckvorschauForm.SpinEdit1Change(Sender: TObject);
begin
  UpdatePage;
end;

procedure TDruckvorschauForm.btnWert1Click(Sender: TObject);
begin
  if FPage > 0 then SetPage(0);
end;

procedure TDruckvorschauForm.btnWert2Click(Sender: TObject);
begin
  if FPage > 0 then SetPage(FPage - 1);
end;

procedure TDruckvorschauForm.btnWert3Click(Sender: TObject);
begin
  if FPage + 1 < FPages.GetPageCount then SetPage(FPage + 1);
end;

procedure TDruckvorschauForm.btnWert4Click(Sender: TObject);
begin
  if FPage + 1 < FPages.GetPageCount then
    SetPage(FPages.GetPageCount - 1);
end;

procedure TDruckvorschauForm.sbtPDFClick(Sender: TObject);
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

procedure TDruckvorschauForm.sbtWert3Click(Sender: TObject);
begin
  sbtPDFClick(Sender);
end;

procedure TDruckvorschauForm.sbtWert2Click(Sender: TObject);
begin
  try
    PrintReport;
  except
    on E: Exception do ShowMessage('Drucken fehlgeschlagen: ' + E.Message);
  end;
end;

procedure TDruckvorschauForm.sbtWert1Click(Sender: TObject);
begin
  ModalResult := mrClose;
  Close;
end;

end.
