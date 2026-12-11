unit tst_AHW52_Unit23FokoReportTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52Unit23FokoReport = class(TTestCase)
  published
    procedure TestTemplateContainsRecoveredCaptionsAndFieldBindings;
    procedure TestSyntheticDatasetPreparesReportPages;
    procedure TestBorrowedDatasetDestructionIsReported;
    procedure TestReportDestructionKeepsBorrowedDataset;
    procedure TestPreviewUsesInjectedPresenter;
    procedure TestPrintFailsWithNamedCompatibilityException;
    procedure TestMissingDatasetFieldIsReported;
    procedure TestUnit23LazarusFormLoadsWithoutQuickReportComponents;
    procedure TestUnit23FactoryCreatesOwnedReportBuilder;
    procedure TestPreparedPageIsA4Portrait;
    procedure TestPreparedPageRendersVisibleContent;
    procedure TestPreparedPagesRenderDistinctContent;
    procedure TestPreparedPageRestoresLazReportState;
    procedure TestPreparedPageHonorsExistingCanvasClip;
    procedure TestWorkflowIncludesBothRowsAndPageCaptions;
    procedure TestWorkflowWrapsLongFieldValuesWithoutLosingText;
    procedure TestWorkflowKeepsAllRowsAcrossPages;
    procedure TestWorkflowKeepsLongRowAtPageBreak;
    procedure TestUnit23WorkflowExportsPdfFromSyntheticDataset;
  end;

implementation

uses
  SysUtils, Classes, DB, BufDataset, Forms, Graphics, Types, LCLIntf, LCLType,
  LazReport, LR_Class, FokoListReport, FokoListReportCompatibilityError,
  FokoListReportWorkflow, ReportPdfContracts, FpPdfReportWriter
  {$IFDEF MSWINDOWS}, FokoFilePrintForm{$ENDIF}
  ;

type
  TRecordingFokoPreviewPresenter = class(TInterfacedObject,
    IFokoListReportPreviewPresenter)
  public
    CallCount: Integer;
    PreparedPageCount: Integer;
    TemplatePageCount: Integer;
    FirstPageVisible: Boolean;
    PreparedReport: TfrReport;
    procedure ShowPreparedReport(AReport: TfrReport);
  end;

  TFokoTextCaptureFilter = class(TfrExportFilter)
  public
    procedure OnText(X, Y: Integer; const Text: string;
      View: TfrView); override;
  end;

  TContentFokoPreviewPresenter = class(TInterfacedObject,
    IFokoListReportPreviewPresenter)
  private
    FLines: TStringList;
  public
    PageCount: Integer;
    constructor Create;
    destructor Destroy; override;
    procedure ShowPreparedReport(AReport: TfrReport);
    function CountText(const AViewName, AText: string): Integer;
    function CountLines(const AViewName: string): Integer;
    function JoinText(const AViewName: string): string;
  end;

procedure TRecordingFokoPreviewPresenter.ShowPreparedReport(
  AReport: TfrReport);
begin
  Inc(CallCount);
  PreparedReport := AReport;
  PreparedPageCount := AReport.EMFPages.Count;
  TemplatePageCount := AReport.Pages.Count;
  if PreparedPageCount > 0 then
    FirstPageVisible := AReport.EMFPages[0]^.Visible;
end;

function BitmapContainsInk(ABitmap: TBitmap; const ABounds: TRect): Boolean;
var
  x, y: Integer;
  pixel: TColor;
begin
  y := ABounds.Top;
  while y < ABounds.Bottom do
  begin
    x := ABounds.Left;
    while x < ABounds.Right do
    begin
      pixel := ABitmap.Canvas.Pixels[x, y];
      if (pixel <> Graphics.clNone) and (pixel <> TColor(-1)) and
        (ColorToRGB(pixel) <> ColorToRGB(clWhite)) then
        Exit(True);
      Inc(x, 2);
    end;
    Inc(y, 2);
  end;
  Result := False;
end;

function BitmapsEqual(AFirst, ASecond: TBitmap): Boolean;
var
  rowIndex: Integer;
begin
  if (AFirst.Width <> ASecond.Width) or
    (AFirst.Height <> ASecond.Height) then
    Exit(False);
  for rowIndex := 0 to AFirst.Height - 1 do
    if not CompareMem(AFirst.ScanLine[rowIndex],
      ASecond.ScanLine[rowIndex], AFirst.Width * 3) then
      Exit(False);
  Result := True;
end;

procedure TFokoTextCaptureFilter.OnText(X, Y: Integer; const Text: string;
  View: TfrView);
var
  line: string;
begin
  line := View.Name + #9 + Text + LineEnding;
  Stream.WriteBuffer(line[1], Length(line));
end;

constructor TContentFokoPreviewPresenter.Create;
begin
  inherited Create;
  FLines := TStringList.Create;
end;

destructor TContentFokoPreviewPresenter.Destroy;
begin
  FLines.Free;
  inherited Destroy;
end;

procedure TContentFokoPreviewPresenter.ShowPreparedReport(AReport: TfrReport);
var
  output: TMemoryStream;
begin
  PageCount := AReport.EMFPages.Count;
  output := TMemoryStream.Create;
  try
    if not AReport.ExportTo(TFokoTextCaptureFilter, output, False) then
      raise Exception.Create('Capturing the prepared FOKO report failed.');
    output.Position := 0;
    FLines.LoadFromStream(output);
  finally
    output.Free;
  end;
end;

function TContentFokoPreviewPresenter.CountText(const AViewName,
  AText: string): Integer;
var
  index: Integer;
begin
  Result := 0;
  for index := 0 to FLines.Count - 1 do
    if FLines[index] = AViewName + #9 + AText then
      Inc(Result);
end;

function TContentFokoPreviewPresenter.JoinText(const AViewName: string): string;
var
  index: Integer;
  prefix: string;
begin
  Result := '';
  prefix := AViewName + #9;
  for index := 0 to FLines.Count - 1 do
    if Pos(prefix, FLines[index]) = 1 then
      Result := Result + Copy(FLines[index], Length(prefix) + 1, MaxInt);
end;

function TContentFokoPreviewPresenter.CountLines(const AViewName: string): Integer;
var
  index: Integer;
  prefix: string;
begin
  Result := 0;
  prefix := AViewName + #9;
  for index := 0 to FLines.Count - 1 do
    if Pos(prefix, FLines[index]) = 1 then
      Inc(Result);
end;

function FindRepositoryTemplate: string;
var
  baseDirectory: string;
  candidate: string;
  parentDirectory: string;
  attempt: Integer;
begin
  baseDirectory := ExpandFileName(GetCurrentDir);
  for attempt := 0 to 12 do
  begin
    candidate := IncludeTrailingPathDelimiter(baseDirectory) + 'Source' +
      PathDelim + 'AhnWin52' + PathDelim + 'Reports' + PathDelim +
      'Unit23Foko.lrf';
    if FileExists(candidate) then
    begin
      Result := candidate;
      Exit;
    end;
    parentDirectory := ExtractFileDir(baseDirectory);
    if parentDirectory = baseDirectory then
      Break;
    baseDirectory := parentDirectory;
  end;
  raise Exception.Create(
    'Could not locate Source\AhnWin52\Reports\Unit23Foko.lrf from the test working directory.');
end;

function CreateSyntheticTable20(const AWithRows: Boolean = True): TBufDataset;
begin
  Result := TBufDataset.Create(nil);
  Result.Name := 'Table20';
  Result.FieldDefs.Add('STAAT', ftString, 10);
  Result.FieldDefs.Add('PLZ_KZ', ftString, 10);
  Result.FieldDefs.Add('ORT', ftString, 80);
  Result.FieldDefs.Add('TER', ftString, 10);
  Result.FieldDefs.Add('MK', ftString, 10);
  Result.FieldDefs.Add('VON', ftString, 20);
  Result.FieldDefs.Add('BIS', ftString, 20);
  Result.FieldDefs.Add('NAME', ftString, 100);
  Result.FieldDefs.Add('BEKENN', ftString, 20);
  Result.CreateDataset;
  Result.Open;
  if AWithRows then
  begin
    Result.AppendRecord(['DE', '12345', 'Synthetic Town', '01', 'A', '1900',
      '1950', 'Synthetic Person', 'TEST-001']);
    Result.AppendRecord(['AT', '54321', 'Sample City', '02', 'B', '1910',
      '1960', 'Example Person', 'TEST-002']);
  end;
end;

procedure AssertTemplateMemo(AReport: TfrReport; const AObjectName,
  AExpectedText: string);
var
  reportObject: TfrObject;
begin
  reportObject := AReport.Pages[0].FindObject(AObjectName);
  if not (reportObject is TfrMemoView) then
    raise Exception.CreateFmt('Template object "%s" is not a memo.',
      [AObjectName]);
  if Pos(AExpectedText, TfrMemoView(reportObject).Memo.Text) = 0 then
    raise Exception.CreateFmt('Template object "%s" lacks "%s".',
      [AObjectName, AExpectedText]);
end;

procedure TTestAHW52Unit23FokoReport.
  TestTemplateContainsRecoveredCaptionsAndFieldBindings;
var
  report: TfrReport;
begin
  report := TfrReport.Create(nil);
  try
    report.LoadFromFile(FindRepositoryTemplate);
    AssertEquals(1, report.Pages.Count);
    AssertTemplateMemo(report, 'ReportFileCaption', 'FOKO-Datei:');
    AssertTemplateMemo(report, 'NameCaption', 'Name');
    AssertTemplateMemo(report, 'IdentifierCaption', 'Bek.');
    AssertTemplateMemo(report, 'StateCaption', 'Staat');
    AssertTemplateMemo(report, 'PostalCodeCaption', 'PLZ');
    AssertTemplateMemo(report, 'PlaceCaption', 'Ort');
    AssertTemplateMemo(report, 'TerritoryCaption', 'Terr.');
    AssertTemplateMemo(report, 'MarkerCaption', 'MK');
    AssertTemplateMemo(report, 'FromCaption', 'von');
    AssertTemplateMemo(report, 'UntilCaption', 'bis');
    AssertTemplateMemo(report, 'FooterCaption', 'FOKO-Datei');
    AssertTemplateMemo(report, 'IdentifierField', 'Table20."BEKENN"');
    AssertTemplateMemo(report, 'StateField', 'Table20."STAAT"');
    AssertTemplateMemo(report, 'PostalCodeField', 'Table20."PLZ_KZ"');
    AssertTemplateMemo(report, 'PlaceField', 'Table20."ORT"');
    AssertTemplateMemo(report, 'TerritoryField', 'Table20."TER"');
    AssertTemplateMemo(report, 'MarkerField', 'Table20."MK"');
    AssertTemplateMemo(report, 'FromField', 'Table20."VON"');
    AssertTemplateMemo(report, 'UntilField', 'Table20."BIS"');
    AssertTemplateMemo(report, 'NameField', 'Table20."NAME"');
  finally
    report.Free;
  end;
end;

procedure TTestAHW52Unit23FokoReport.
  TestSyntheticDatasetPreparesReportPages;
var
  dataSet: TBufDataset;
  fokoReport: TFokoListReport;
begin
  dataSet := CreateSyntheticTable20;
  fokoReport := nil;
  try
    AssertEquals('TEST-002', dataSet.FieldByName('BEKENN').AsString);
    fokoReport := TFokoListReport.Create(nil, FindRepositoryTemplate, dataSet);
    AssertEquals(1, fokoReport.TemplatePageCount);
    AssertTrue('Synthetic report preparation should succeed.',
      fokoReport.PrepareReport);
    AssertTrue('Synthetic report should produce at least one page.',
      fokoReport.PreparedPageCount > 0);
    AssertTrue('The caller retains ownership of its dataset.',
      dataSet.Active);
    AssertEquals('TEST-002', dataSet.FieldByName('BEKENN').AsString);
  finally
    fokoReport.Free;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit23FokoReport.TestBorrowedDatasetDestructionIsReported;
var
  dataSet: TBufDataset;
  fokoReport: TFokoListReport;
  rejected: Boolean;
  preparedPages: Integer;
begin
  dataSet := CreateSyntheticTable20;
  fokoReport := nil;
  try
    fokoReport := TFokoListReport.Create(nil, FindRepositoryTemplate, dataSet);
    AssertTrue('The report must prepare with the live dataset.',
      fokoReport.PrepareReport);
    preparedPages := fokoReport.PreparedPageCount;
    AssertTrue(preparedPages > 0);
    FreeAndNil(dataSet);
    AssertTrue('The destroyed borrowed dataset must no longer be exposed.',
      fokoReport.DataSet = nil);
    AssertEquals('Already prepared page count is preserved.',
      preparedPages, fokoReport.PreparedPageCount);
    rejected := False;
    try
      fokoReport.PrepareReport;
    except
      on E: EDatabaseError do
      begin
        rejected := True;
        AssertTrue('The error must identify the unavailable dataset.',
          Pos('dataset', LowerCase(E.Message)) > 0);
      end;
    end;
    AssertTrue('Preparation must reject the missing borrowed dataset.', rejected);
  finally
    fokoReport.Free;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit23FokoReport.TestReportDestructionKeepsBorrowedDataset;
var
  dataSet: TBufDataset;
  fokoReport: TFokoListReport;
begin
  dataSet := CreateSyntheticTable20;
  try
    fokoReport := TFokoListReport.Create(nil, FindRepositoryTemplate, dataSet);
    fokoReport.Free;
    AssertTrue('The caller still owns an active dataset.', dataSet.Active);
    AssertEquals('TEST-002', dataSet.FieldByName('BEKENN').AsString);
  finally
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit23FokoReport.
  TestPrintFailsWithNamedCompatibilityException;
var
  dataSet: TBufDataset;
  fokoReport: TFokoListReport;
  rejected: Boolean;
begin
  dataSet := CreateSyntheticTable20;
  fokoReport := nil;
  try
    fokoReport := TFokoListReport.Create(nil, FindRepositoryTemplate, dataSet);
    rejected := False;
    try
      fokoReport.Print;
    except
      on E: EFokoListReportOperationUnsupported do
      begin
        rejected := True;
        AssertEquals('TfrReport.PrintPreparedReport', E.Operation);
      end;
    end;
    AssertTrue('Unported printing must be rejected explicitly.', rejected);
  finally
    fokoReport.Free;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit23FokoReport.TestMissingDatasetFieldIsReported;
var
  dataSet: TBufDataset;
  fokoReport: TFokoListReport;
  rejected: Boolean;
begin
  dataSet := TBufDataset.Create(nil);
  dataSet.Name := 'Table20';
  dataSet.FieldDefs.Add('NAME', ftString, 30);
  dataSet.CreateDataset;
  dataSet.Open;
  fokoReport := nil;
  try
    fokoReport := TFokoListReport.Create(nil, FindRepositoryTemplate, dataSet);
    rejected := False;
    try
      fokoReport.PrepareReport;
    except
      on E: EDatabaseError do
      begin
        rejected := True;
        AssertTrue('The missing schema field should be named.',
          Pos('STAAT', E.Message) > 0);
      end;
    end;
    AssertTrue('A missing report field must not yield a false success.',
      rejected);
  finally
    fokoReport.Free;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit23FokoReport.TestPreviewUsesInjectedPresenter;
var
  dataSet: TBufDataset;
  fokoReport: TFokoListReport;
  presenterObject: TRecordingFokoPreviewPresenter;
  presenter: IFokoListReportPreviewPresenter;
begin
  dataSet := CreateSyntheticTable20;
  fokoReport := nil;
  presenterObject := TRecordingFokoPreviewPresenter.Create;
  presenter := presenterObject;
  try
    fokoReport := TFokoListReport.Create(nil, FindRepositoryTemplate, dataSet);
    AssertTrue(fokoReport.PrepareReport);
    fokoReport.ShowPreview(presenter);
    AssertEquals(1, presenterObject.CallCount);
    AssertTrue('The presenter should receive prepared report pages.',
      presenterObject.PreparedPageCount > 0);
    AssertEquals(1, presenterObject.TemplatePageCount);
  finally
    fokoReport.Free;
    dataSet.Free;
    presenter := nil;
  end;
end;

procedure TTestAHW52Unit23FokoReport.
  TestUnit23LazarusFormLoadsWithoutQuickReportComponents;
{$IFNDEF MSWINDOWS}
begin
  Ignore('FokoFilePrintForm uses Windows-only APIs.');
end;
{$ELSE}
var
  reportForm: TFokoFilePrintForm;
begin
  reportForm := TFokoFilePrintForm.Create(nil);
  try
    AssertEquals('FOKO-Datei drucken', reportForm.Caption);
    AssertEquals(0, reportForm.ComponentCount);
  finally
    reportForm.Free;
  end;
end;
{$ENDIF}

procedure TTestAHW52Unit23FokoReport.
  TestUnit23FactoryCreatesOwnedReportBuilder;
{$IFNDEF MSWINDOWS}
begin
  Ignore('FokoFilePrintForm uses Windows-only APIs.');
end;
{$ELSE}
var
  dataSet: TBufDataset;
  reportForm: TFokoFilePrintForm;
  fokoReport: TFokoListReport;
begin
  dataSet := CreateSyntheticTable20;
  reportForm := TFokoFilePrintForm.Create(nil);
  try
    fokoReport := reportForm.CreateFokoListReport(FindRepositoryTemplate,
      dataSet);
    AssertTrue('The form should own its report builder.',
      fokoReport.Owner = reportForm);
    AssertTrue(fokoReport.PrepareReport);
  finally
    reportForm.Free;
    AssertTrue('Destroying the form must not destroy the caller dataset.',
      dataSet.Active);
    dataSet.Free;
  end;
end;
{$ENDIF}

procedure TTestAHW52Unit23FokoReport.TestPreparedPageIsA4Portrait;
var
  dataSet: TBufDataset;
  fokoReport: TFokoListReport;
  pageDefinition: TReportPageDefinition;
begin
  dataSet := CreateSyntheticTable20;
  fokoReport := nil;
  try
    fokoReport := TFokoListReport.Create(nil, FindRepositoryTemplate, dataSet);
    AssertTrue(fokoReport.PrepareReport);
    AssertEquals(1, fokoReport.GetPageCount);
    pageDefinition := fokoReport.GetPageDefinition(0);
    AssertEquals(595, pageDefinition.WidthPoints);
    AssertEquals(842, pageDefinition.HeightPoints);
    AssertEquals(Ord(rpoPortrait), Ord(pageDefinition.Orientation));
  finally
    fokoReport.Free;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit23FokoReport.TestPreparedPageRendersVisibleContent;
var
  dataSet: TBufDataset;
  report: TFokoListReport;
  bitmap: TBitmap;
  presenterObject: TRecordingFokoPreviewPresenter;
  presenter: IFokoListReportPreviewPresenter;
  visibleBefore: Boolean;
begin
  dataSet := CreateSyntheticTable20;
  report := nil;
  bitmap := TBitmap.Create;
  presenterObject := TRecordingFokoPreviewPresenter.Create;
  presenter := presenterObject;
  try
    report := TFokoListReport.Create(nil, FindRepositoryTemplate, dataSet);
    AssertTrue(report.PrepareReport);
    report.ShowPreview(presenter);
    visibleBefore := presenterObject.FirstPageVisible;
    bitmap.SetSize(595, 842);
    bitmap.Canvas.Brush.Color := clWhite;
    bitmap.Canvas.FillRect(Rect(0, 0, bitmap.Width, bitmap.Height));

    report.RenderPage(0, bitmap.Canvas, Rect(0, 0, bitmap.Width, bitmap.Height));

    AssertTrue('Rendering must preserve access to the destination canvas.',
      bitmap.Canvas.Pixels[0, 0] <> TColor(-1));
    AssertTrue('The prepared report must draw its header.',
      BitmapContainsInk(bitmap, Rect(0, 0, 595, 180)));
    AssertTrue('The prepared report must draw its records.',
      BitmapContainsInk(bitmap, Rect(0, 55, 595, 180)));
    AssertTrue('The prepared report must draw its footer.',
      BitmapContainsInk(bitmap, Rect(0, 700, 595, 842)));
    report.ShowPreview(presenter);
    AssertEquals(visibleBefore, presenterObject.FirstPageVisible);
    AssertEquals('TEST-002', dataSet.FieldByName('BEKENN').AsString);
  finally
    presenter := nil;
    bitmap.Free;
    report.Free;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit23FokoReport.TestPreparedPagesRenderDistinctContent;
var
  dataSet: TBufDataset;
  report: TFokoListReport;
  firstPage, secondPage: TBitmap;
  index: Integer;
  suffix: string;
begin
  dataSet := CreateSyntheticTable20(False);
  firstPage := TBitmap.Create;
  secondPage := TBitmap.Create;
  report := nil;
  try
    for index := 1 to 100 do
    begin
      suffix := Format('%.3d', [index]);
      dataSet.AppendRecord(['DE', '12345', 'Ort' + suffix, '01', 'A',
        '1900', '1950', 'P' + suffix, suffix]);
    end;
    dataSet.Last;
    report := TFokoListReport.Create(nil, FindRepositoryTemplate, dataSet);
    AssertTrue(report.PrepareReport);
    AssertTrue('The report should produce more than one prepared page.',
      report.PreparedPageCount > 1);

    firstPage.PixelFormat := pf24bit;
    firstPage.SetSize(793, 1123);
    firstPage.Canvas.Brush.Color := clWhite;
    firstPage.Canvas.FillRect(Rect(0, 0, firstPage.Width, firstPage.Height));
    secondPage.PixelFormat := pf24bit;
    secondPage.SetSize(firstPage.Width, firstPage.Height);
    secondPage.Canvas.Brush.Color := clWhite;
    secondPage.Canvas.FillRect(Rect(0, 0, secondPage.Width, secondPage.Height));

    report.RenderPage(0, firstPage.Canvas,
      Rect(0, 0, firstPage.Width, firstPage.Height));
    report.RenderPage(1, secondPage.Canvas,
      Rect(0, 0, secondPage.Width, secondPage.Height));
    AssertFalse('Different prepared pages must render different content.',
      BitmapsEqual(firstPage, secondPage));
  finally
    report.Free;
    secondPage.Free;
    firstPage.Free;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit23FokoReport.
  TestPreparedPageRestoresLazReportState;
type
  TViewRenderState = record
    ScaleX: Double;
    ScaleY: Double;
    OffsX: Integer;
    OffsY: Integer;
    IsPrinting: Boolean;
  end;
var
  dataSet: TBufDataset;
  report: TFokoListReport;
  presenterObject: TRecordingFokoPreviewPresenter;
  presenter: IFokoListReportPreviewPresenter;
  bitmap: TBitmap;
  pageInfo: PfrPageInfo;
  reportView: TfrView;
  viewStates: array of TViewRenderState;
  viewIndex: Integer;
  previousDocModeWasDesigning: Boolean;
begin
  dataSet := CreateSyntheticTable20;
  report := nil;
  bitmap := TBitmap.Create;
  presenterObject := TRecordingFokoPreviewPresenter.Create;
  presenter := presenterObject;
  previousDocModeWasDesigning := DocMode = dmDesigning;
  try
    report := TFokoListReport.Create(nil, FindRepositoryTemplate, dataSet);
    AssertTrue(report.PrepareReport);
    report.ShowPreview(presenter);
    pageInfo := presenterObject.PreparedReport.EMFPages[0];
    if pageInfo^.Page = nil then
      presenterObject.PreparedReport.EMFPages.ObjectsToPage(0);
    SetLength(viewStates, pageInfo^.Page.Objects.Count);
    AssertTrue('The prepared page must contain report views.',
      Length(viewStates) > 0);
    for viewIndex := 0 to pageInfo^.Page.Objects.Count - 1 do
    begin
      reportView := TfrView(pageInfo^.Page.Objects[viewIndex]);
      viewStates[viewIndex].ScaleX := 1.25;
      viewStates[viewIndex].ScaleY := 1.5;
      viewStates[viewIndex].OffsX := 17;
      viewStates[viewIndex].OffsY := 29;
      viewStates[viewIndex].IsPrinting := (viewIndex mod 2) = 0;
      reportView.ScaleX := viewStates[viewIndex].ScaleX;
      reportView.ScaleY := viewStates[viewIndex].ScaleY;
      reportView.OffsX := viewStates[viewIndex].OffsX;
      reportView.OffsY := viewStates[viewIndex].OffsY;
      reportView.IsPrinting := viewStates[viewIndex].IsPrinting;
    end;
    DocMode := dmDesigning;
    bitmap.SetSize(595, 842);

    report.RenderPage(0, bitmap.Canvas, Rect(0, 0, bitmap.Width, bitmap.Height));

    AssertTrue('Rendering must restore LazReport document mode.',
      DocMode = dmDesigning);
    for viewIndex := 0 to pageInfo^.Page.Objects.Count - 1 do
    begin
      reportView := TfrView(pageInfo^.Page.Objects[viewIndex]);
      AssertEquals('View scale X must be restored.', viewStates[viewIndex].ScaleX,
        reportView.ScaleX, 0.0001);
      AssertEquals('View scale Y must be restored.', viewStates[viewIndex].ScaleY,
        reportView.ScaleY, 0.0001);
      AssertEquals('View offset X must be restored.', viewStates[viewIndex].OffsX,
        reportView.OffsX);
      AssertEquals('View offset Y must be restored.', viewStates[viewIndex].OffsY,
        reportView.OffsY);
      AssertEquals('View printing state must be restored.',
        viewStates[viewIndex].IsPrinting, reportView.IsPrinting);
    end;
  finally
    if previousDocModeWasDesigning then
      DocMode := dmDesigning
    else
      DocMode := dmPrinting;
    presenter := nil;
    bitmap.Free;
    report.Free;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit23FokoReport.TestPreparedPageHonorsExistingCanvasClip;
var
  dataSet: TBufDataset;
  report: TFokoListReport;
  bitmap: TBitmap;
  clipRegion, excludedRegion: HRGN;
begin
  dataSet := CreateSyntheticTable20;
  report := nil;
  bitmap := TBitmap.Create;
  try
    report := TFokoListReport.Create(nil, FindRepositoryTemplate, dataSet);
    AssertTrue(report.PrepareReport);
    bitmap.SetSize(595, 842);
    bitmap.Canvas.Brush.Color := clWhite;
    bitmap.Canvas.FillRect(Rect(0, 0, bitmap.Width, bitmap.Height));
    clipRegion := LCLIntf.CreateRectRgn(0, 0, 595, 842);
    excludedRegion := LCLIntf.CreateRectRgn(200, 0, 350, 842);
    try
      LCLIntf.CombineRgn(clipRegion, clipRegion, excludedRegion, RGN_DIFF);
      LCLIntf.SelectClipRGN(bitmap.Canvas.Handle, clipRegion);
    finally
      LCLIntf.DeleteObject(excludedRegion);
      LCLIntf.DeleteObject(clipRegion);
    end;

    report.RenderPage(0, bitmap.Canvas, Rect(0, 0, 595, 842));

    AssertFalse('The caller clip must still exclude its original hole.',
      LCLIntf.RectVisible(bitmap.Canvas.Handle, Rect(220, 20, 300, 40)));
    LCLIntf.SelectClipRGN(bitmap.Canvas.Handle, 0);
    AssertTrue('The report must draw in the permitted left area.',
      BitmapContainsInk(bitmap, Rect(0, 0, 200, 180)));
    AssertTrue('The report must draw in the permitted right area.',
      BitmapContainsInk(bitmap, Rect(350, 0, 595, 180)));
    AssertFalse('The report must not draw inside the excluded area.',
      BitmapContainsInk(bitmap, Rect(200, 0, 350, 842)));
  finally
    bitmap.Free;
    report.Free;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit23FokoReport.TestWorkflowIncludesBothRowsAndPageCaptions;
var
  dataSet: TBufDataset;
  presenterObject: TContentFokoPreviewPresenter;
  presenter: IFokoListReportPreviewPresenter;
  workflow: IFokoListReportWorkflow;
begin
  dataSet := CreateSyntheticTable20;
  presenterObject := TContentFokoPreviewPresenter.Create;
  presenter := presenterObject;
  workflow := TFokoListReportWorkflow.Create(presenter);
  try
    dataSet.First;
    dataSet.Edit;
    dataSet.FieldByName('NAME').AsString := 'M' + #$C3#$BC + 'ller';
    dataSet.FieldByName('ORT').AsString := 'K' + #$C3#$B6 + 'ln';
    dataSet.FieldByName('BEKENN').AsString := 'A01';
    dataSet.Post;
    dataSet.Next;
    dataSet.Edit;
    dataSet.FieldByName('NAME').AsString := 'Meyer';
    dataSet.FieldByName('ORT').AsString := 'Z' + #$C3#$BC + 'rich';
    dataSet.FieldByName('BEKENN').AsString := 'B02';
    dataSet.Post;
    dataSet.Last;

    workflow.Preview(dataSet);

    AssertEquals(1, presenterObject.PageCount);
    AssertEquals(1, presenterObject.CountText('ReportFileCaption', 'FOKO-Datei:'));
    AssertEquals(1, presenterObject.CountText('NameCaption', 'Name'));
    AssertEquals(1, presenterObject.CountText('FooterCaption', 'FOKO-Datei'));
    AssertEquals(1, presenterObject.CountText('PageNumber', 'Seite 1'));
    AssertEquals(1, presenterObject.CountText('NameField', 'M' + #$C3#$BC + 'ller'));
    AssertEquals(1, presenterObject.CountText('NameField', 'Meyer'));
    AssertEquals(1, presenterObject.CountText('PlaceField', 'K' + #$C3#$B6 + 'ln'));
    AssertEquals(1, presenterObject.CountText('PlaceField', 'Z' + #$C3#$BC + 'rich'));
    AssertEquals(1, presenterObject.CountText('IdentifierField', 'A01'));
    AssertEquals(1, presenterObject.CountText('IdentifierField', 'B02'));
    AssertEquals(1, presenterObject.CountText('FromField', '1900'));
    AssertEquals(1, presenterObject.CountText('FromField', '1910'));
    AssertTrue('The caller retains its dataset.', dataSet.Active);
    AssertEquals('B02', dataSet.FieldByName('BEKENN').AsString);
  finally
    workflow := nil;
    presenter := nil;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit23FokoReport.
  TestWorkflowWrapsLongFieldValuesWithoutLosingText;
var
  dataSet: TBufDataset;
  presenterObject: TContentFokoPreviewPresenter;
  presenter: IFokoListReportPreviewPresenter;
  workflow: IFokoListReportWorkflow;
  longName, longPlace, longIdentifier: string;
begin
  dataSet := CreateSyntheticTable20(False);
  presenterObject := TContentFokoPreviewPresenter.Create;
  presenter := presenterObject;
  workflow := TFokoListReportWorkflow.Create(presenter);
  try
    longName := StringOfChar('M', 80);
    longPlace := StringOfChar('W', 60);
    longIdentifier := StringOfChar('I', 20);
    dataSet.AppendRecord([StringOfChar('S', 10), StringOfChar('P', 10),
      longPlace, StringOfChar('T', 10), StringOfChar('K', 10),
      StringOfChar('V', 20), StringOfChar('B', 20), longName, longIdentifier]);
    dataSet.AppendRecord(['DE', '12345', 'Tailtown', '01', 'A', '1900',
      '1950', 'NextPerson', 'TAIL']);

    workflow.Preview(dataSet);

    AssertEquals(longName + 'NextPerson', presenterObject.JoinText('NameField'));
    AssertEquals(longPlace + 'Tailtown', presenterObject.JoinText('PlaceField'));
    AssertEquals(longIdentifier + 'TAIL', presenterObject.JoinText('IdentifierField'));
    AssertEquals(StringOfChar('S', 10) + 'DE', presenterObject.JoinText('StateField'));
    AssertEquals(StringOfChar('P', 10) + '12345',
      presenterObject.JoinText('PostalCodeField'));
    AssertEquals(StringOfChar('T', 10) + '01',
      presenterObject.JoinText('TerritoryField'));
    AssertEquals(StringOfChar('K', 10) + 'A', presenterObject.JoinText('MarkerField'));
    AssertEquals(StringOfChar('V', 20) + '1900', presenterObject.JoinText('FromField'));
    AssertEquals(StringOfChar('B', 20) + '1950', presenterObject.JoinText('UntilField'));
    AssertTrue('The long identifier must wrap before the next column.',
      presenterObject.CountLines('IdentifierField') > 2);
    AssertEquals(1, presenterObject.CountText('NameField', 'NextPerson'));
    AssertEquals('TAIL', dataSet.FieldByName('BEKENN').AsString);
    AssertEquals(1, presenterObject.CountText('FooterCaption', 'FOKO-Datei'));
  finally
    workflow := nil;
    presenter := nil;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit23FokoReport.TestWorkflowKeepsAllRowsAcrossPages;
var
  dataSet: TBufDataset;
  presenterObject: TContentFokoPreviewPresenter;
  presenter: IFokoListReportPreviewPresenter;
  workflow: IFokoListReportWorkflow;
  index: Integer;
  suffix: string;
begin
  dataSet := CreateSyntheticTable20(False);
  presenterObject := TContentFokoPreviewPresenter.Create;
  presenter := presenterObject;
  workflow := TFokoListReportWorkflow.Create(presenter);
  try
    for index := 1 to 100 do
    begin
      suffix := Format('%.3d', [index]);
      dataSet.AppendRecord(['DE', '12345', 'Ort' + suffix, '01', 'A',
        '1900', '1950', 'P' + suffix, suffix]);
    end;
    dataSet.Last;

    workflow.Preview(dataSet);

    AssertTrue('The synthetic report must span pages.',
      presenterObject.PageCount > 1);
    for index := 1 to 100 do
    begin
      suffix := Format('%.3d', [index]);
      AssertEquals('Every person must occur once.', 1,
        presenterObject.CountText('NameField', 'P' + suffix));
      AssertEquals('Every place must occur once.', 1,
        presenterObject.CountText('PlaceField', 'Ort' + suffix));
      AssertEquals('Every identifier must occur once.', 1,
        presenterObject.CountText('IdentifierField', suffix));
    end;
    AssertEquals(presenterObject.PageCount,
      presenterObject.CountText('ReportFileCaption', 'FOKO-Datei:'));
    AssertEquals(presenterObject.PageCount,
      presenterObject.CountText('FooterCaption', 'FOKO-Datei'));
    AssertEquals('100', dataSet.FieldByName('BEKENN').AsString);
  finally
    workflow := nil;
    presenter := nil;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit23FokoReport.TestWorkflowKeepsLongRowAtPageBreak;
var
  dataSet: TBufDataset;
  presenterObject: TContentFokoPreviewPresenter;
  presenter: IFokoListReportPreviewPresenter;
  workflow: IFokoListReportWorkflow;
  index: Integer;
  longName, longPlace, longIdentifier: string;
begin
  dataSet := CreateSyntheticTable20(False);
  presenterObject := TContentFokoPreviewPresenter.Create;
  presenter := presenterObject;
  workflow := TFokoListReportWorkflow.Create(presenter);
  try
    for index := 1 to 50 do
      dataSet.AppendRecord(['DE', '12345', 'Ort', '01', 'A', '1900',
        '1950', Format('P%.3d', [index]), Format('%.3d', [index])]);
    longName := StringOfChar('M', 80);
    longPlace := StringOfChar('W', 60);
    longIdentifier := StringOfChar('I', 20);
    dataSet.AppendRecord([StringOfChar('S', 10), StringOfChar('P', 10),
      longPlace, StringOfChar('T', 10), StringOfChar('K', 10),
      StringOfChar('V', 20), StringOfChar('B', 20), longName, longIdentifier]);
    dataSet.AppendRecord(['DE', '12345', 'Tailtown', '01', 'A', '1900',
      '1950', 'NextPerson', 'TAIL']);

    workflow.Preview(dataSet);

    AssertEquals(2, presenterObject.PageCount);
    AssertEquals(1, presenterObject.CountText('NameField', 'P050'));
    AssertTrue('The long name must be preserved across the page break.',
      Pos(longName + 'NextPerson', presenterObject.JoinText('NameField')) > 0);
    AssertTrue('The long place must be preserved across the page break.',
      Pos(longPlace + 'Tailtown', presenterObject.JoinText('PlaceField')) > 0);
    AssertTrue('The long identifier must be preserved across the page break.',
      Pos(longIdentifier + 'TAIL', presenterObject.JoinText('IdentifierField')) > 0);
    AssertEquals(1, presenterObject.CountText('NameField', 'NextPerson'));
    AssertEquals(2, presenterObject.CountText('ReportFileCaption', 'FOKO-Datei:'));
    AssertEquals(2, presenterObject.CountText('FooterCaption', 'FOKO-Datei'));
    AssertEquals('TAIL', dataSet.FieldByName('BEKENN').AsString);
  finally
    workflow := nil;
    presenter := nil;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit23FokoReport.
  TestUnit23WorkflowExportsPdfFromSyntheticDataset;
var
  dataSet: TBufDataset;
  workflow: IFokoListReportWorkflow;
  writer: IReportPdfWriter;
  metadata: TReportPdfMetadata;
  outputFileName: string;
  pdfStream: TFileStream;
  pdfContent: AnsiString;
  index: Integer;
  suffix: string;
begin
  dataSet := CreateSyntheticTable20(False);
  for index := 1 to 100 do
  begin
    suffix := Format('%.3d', [index]);
    dataSet.AppendRecord(['DE', '12345', 'Ort' + suffix, '01', 'A',
      '1900', '1950', 'P' + suffix, suffix]);
  end;
  dataSet.Last;
  workflow := TFokoListReportWorkflow.Create;
  writer := TFpPdfReportWriter.Create;
  outputFileName := IncludeTrailingPathDelimiter(GetTempDir) +
    'AhnWin52-Unit23-' + IntToHex(GetTickCount, 8) + '.pdf';
  try
    metadata.Title := 'Synthetic Unit23 FOKO';
    metadata.Author := 'AhnWin52 tests';
    metadata.Subject := 'Synthetic LazReport PDF slice';
    metadata.Keywords := 'synthetic; report';
    metadata.Creator := 'AhnWin52 test suite';

    workflow.ExportToPdf(dataSet, metadata, outputFileName, writer);

    AssertTrue('PDF output should be created.', FileExists(outputFileName));
    pdfStream := TFileStream.Create(outputFileName, fmOpenRead or fmShareDenyNone);
    try
      AssertTrue('PDF output must contain data.', pdfStream.Size > 0);
      SetLength(pdfContent, pdfStream.Size);
      pdfStream.ReadBuffer(pdfContent[1], Length(pdfContent));
    finally
      pdfStream.Free;
    end;
    AssertEquals('%PDF-', Copy(string(pdfContent), 1, 5));
    AssertTrue('PDF output should define a page media box.',
      Pos('/MediaBox', string(pdfContent)) > 0);
    AssertTrue('PDF page should use the recovered Unit23 A4 dimensions.',
      Pos('0 0 595 842', string(pdfContent)) > 0);
    AssertTrue('PDF metadata must preserve the caller title and subject.',
      (Pos('/Title', string(pdfContent)) > 0) and
      (Pos('/Subject', string(pdfContent)) > 0));
    AssertTrue('The FOKO page should be embedded as rendered content.',
      Pos('/Subtype /Image', string(pdfContent)) > 0);
    AssertTrue('The caller dataset must remain active.', dataSet.Active);
    AssertEquals('100', dataSet.FieldByName('BEKENN').AsString);
  finally
    writer := nil;
    workflow := nil;
    dataSet.Free;
    if FileExists(outputFileName) then
      DeleteFile(outputFileName);
  end;
end;

initialization
  RegisterTest(TTestAHW52Unit23FokoReport);

end.
