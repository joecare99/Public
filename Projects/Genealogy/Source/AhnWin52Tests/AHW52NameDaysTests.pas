unit AHW52NameDaysTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TTestAHW52NameDays = class(TTestCase)
  published
    procedure TestWithoutTenantAndReload;
    procedure TestDialogShowsReferenceColumns;
    procedure TestDialogClearsOnFailureAndHandlesShortLists;
    procedure TestSharedPreviewNavigationAndPdf;
    procedure TestPreviewRejectsInvalidPageAndMissingWriter;
    procedure TestPrinterFitUsesPhysicalResolution;
    procedure TestPrintPageRangeAndFailure;
  end;

implementation

uses DB, SysUtils, Classes, Types, Graphics, Forms, AHNDatenmodul, AHW52NameDayContracts,
  AHW52NameDaySource, AHW52NameDaysForm, AHW52NameDayPages,
  AHNDruckvorschau, ReportPdfContracts, FpPdfReportWriter, AHW52ReportPrinter;

type
  TNameDaysStub = class(TInterfacedObject, IAHW52NameDaySource)
  public
    Days: TAHW52NameDays;
    Fail: Boolean;
    function ReadNameDays: TAHW52NameDays;
  end;

  TPrinterStub = class(TInterfacedObject, IAHW52ReportPrinter)
  public
    Calls, PageCount: Integer;
    Title: string;
    function Print(const ATitle: string; const APages: IReportPageSource): Boolean;
  end;

  TPrintTargetStub = class(TInterfacedObject, IAHW52PrintTarget)
  public
    Begins, NewPages, Draws, Ends, Aborts: Integer;
    FailDraw: Boolean;
    procedure BeginDocument(const ATitle: string);
    procedure NewPage;
    procedure EndDocument;
    procedure AbortDocument;
    procedure GetMetrics(out Width, Height, DpiX, DpiY: Integer);
    procedure DrawPage(const Bounds: TRect; Bitmap: TBitmap);
  end;

procedure TPrintTargetStub.BeginDocument(const ATitle: string);
begin
  if ATitle = ATitle then ;
  Inc(Begins);
end;

procedure TPrintTargetStub.NewPage;
begin
  Inc(NewPages);
end;

procedure TPrintTargetStub.EndDocument;
begin
  Inc(Ends);
end;

procedure TPrintTargetStub.AbortDocument;
begin
  Inc(Aborts);
end;

procedure TPrintTargetStub.GetMetrics(out Width, Height, DpiX, DpiY: Integer);
begin
  Width := 1200;
  Height := 1600;
  DpiX := 300;
  DpiY := 300;
end;

procedure TPrintTargetStub.DrawPage(const Bounds: TRect; Bitmap: TBitmap);
begin
  if Bounds.Left = Bounds.Left then ;
  if Bitmap = Bitmap then ;
  Inc(Draws);
  if FailDraw then raise Exception.Create('Druckfehler');
end;

function TPrinterStub.Print(const ATitle: string;
  const APages: IReportPageSource): Boolean;
begin
  Inc(Calls);
  Title := ATitle;
  PageCount := APages.GetPageCount;
  Result := True;
end;

function TNameDaysStub.ReadNameDays: TAHW52NameDays;
begin
  if Fail then raise Exception.Create('Testfehler');
  Result := Copy(Days, 0, Length(Days));
end;

procedure TTestAHW52NameDays.TestWithoutTenantAndReload;
var
  Module: TDataModule2;
  Day: TNameDay;
begin
  Module := TDataModule2.Create(nil);
  try
    AssertFalse(Module.Table11.Active);
    AssertTrue(Module.DataSource11.DataSet = Module.Table11);
    AssertEquals(168, Module.PrepareNameDays);
    Day := Module.ReadNameDay(1);
    AssertEquals('Achatius, Achaz', Day.Name);
    AssertEquals('22', Day.Day);
    AssertEquals('06', Day.Month);
    Day := Module.ReadNameDay(25);
    AssertEquals('Bartholomäus', Day.Name);
    Day := Module.ReadNameDay(98);
    AssertEquals('Lichtmeß', Day.Name);
    Day := Module.ReadNameDay(168);
    AssertEquals('Zeno', Day.Name);
    try
      Module.ReadNameDay(169);
      Fail('An unknown number must be rejected.');
    except
      on E: EDatabaseError do ;
    end;
    Module.CloseDataAccess;
    AssertEquals('The fixed resource is not tenant data.', 168,
      Module.PrepareNameDays);
    Module.Table11.Close;
    AssertEquals(168, Module.PrepareNameDays);
    AssertEquals('Bartholomäus', Module.ReadNameDay(25).Name);
  finally
    Module.Free;
  end;
end;

procedure TTestAHW52NameDays.TestDialogShowsReferenceColumns;
var
  Form: TAHW52NameDaysForm;
  Source: IAHW52NameDaySource;
  Days: TAHW52NameDays;
begin
  Application.Initialize;
  Source := CreateAHW52NameDaySource;
  Days := Source.ReadNameDays;
  AssertEquals(168, Length(Days));
  Form := TAHW52NameDaysForm.Create(nil);
  try
    Form.SetSource(Source);
    AssertEquals('Christliche Namenstage', Form.Caption);
    AssertEquals(56, Form.grdNamenstage.RowCount);
    AssertEquals('Achatius, Achaz', Form.grdNamenstage.Cells[0, 0]);
    AssertEquals('22.06.', Form.grdNamenstage.Cells[1, 0]);
    AssertEquals(Days[56].Name, Form.grdNamenstage.Cells[2, 0]);
    AssertEquals(Days[112].Name, Form.grdNamenstage.Cells[4, 0]);
    AssertEquals('Zeno', Form.grdNamenstage.Cells[4, 55]);
    AssertTrue(Form.btnDrucken.Enabled);
    AssertFalse(Form.btnSpeichern.Enabled);
    AssertEquals('', Form.lblStatus.Caption);
  finally
    Form.Free;
  end;
end;

procedure TTestAHW52NameDays.TestDialogClearsOnFailureAndHandlesShortLists;
var
  Form: TAHW52NameDaysForm;
  Stub: TNameDaysStub;
  Source: IAHW52NameDaySource;
begin
  Application.Initialize;
  Stub := TNameDaysStub.Create;
  Source := Stub;
  SetLength(Stub.Days, 4);
  Stub.Days[0].Name := 'Änne';
  Stub.Days[2].Name := 'Dritte';
  Stub.Days[3].Name := 'Vierte';
  Form := TAHW52NameDaysForm.Create(nil);
  try
    Form.SetSource(Source);
    AssertEquals(2, Form.grdNamenstage.RowCount);
    AssertEquals('Änne', Form.grdNamenstage.Cells[0, 0]);
    AssertEquals('Dritte', Form.grdNamenstage.Cells[2, 0]);
    AssertEquals('Vierte', Form.grdNamenstage.Cells[2, 1]);
    Stub.Fail := True;
    Form.RefreshNameDays;
    AssertEquals('', Form.grdNamenstage.Cells[0, 0]);
    AssertTrue(Pos('Testfehler', Form.lblStatus.Caption) > 0);
    AssertFalse(Form.btnDrucken.Enabled);
    Form.SetSource(nil);
    AssertEquals('Keine Namenstage verfügbar.', Form.lblStatus.Caption);
    Stub.Fail := False;
    SetLength(Stub.Days, 0);
    Form.SetSource(Source);
    AssertEquals('Keine Namenstage vorhanden.', Form.lblStatus.Caption);
  finally
    Form.Free;
  end;
end;

procedure TTestAHW52NameDays.TestSharedPreviewNavigationAndPdf;
var
  Days: TAHW52NameDays;
  Source: IAHW52NameDaySource;
  Pages: IReportPageSource;
  Preview: TDruckvorschauForm;
  FileName: string;
  Stream: TFileStream;
  Header: array[0..4] of AnsiChar;
  PrinterStub: TPrinterStub;
  Printer: IAHW52ReportPrinter;
begin
  Application.Initialize;
  Source := CreateAHW52NameDaySource;
  Days := Source.ReadNameDays;
  SetLength(Days, 169);
  Days[168].Name := 'Zusatz';
  Pages := CreateAHW52NameDayPages(Days);
  AssertEquals(2, Pages.GetPageCount);
  PrinterStub := TPrinterStub.Create;
  Printer := PrinterStub;
  Preview := TDruckvorschauForm.CreatePreview(nil, 'Namenstage',
    Pages, TFpPdfReportWriter.Create, Printer);
  try
    AssertEquals('Seite 1 von 2', Preview.StatusLabel.Caption);
    AssertTrue(Preview.PrintButton.Enabled);
    AssertTrue(Preview.PrintReport);
    AssertEquals(1, PrinterStub.Calls);
    AssertEquals(2, PrinterStub.PageCount);
    AssertEquals('Namenstage', PrinterStub.Title);
    AssertTrue(Preview.PdfButton.Enabled);
    Preview.SetPage(1);
    AssertEquals('Seite 2 von 2', Preview.StatusLabel.Caption);
    Preview.SetZoom(70);
    AssertEquals(1, Preview.PageIndex);
    FileName := GetTempFileName(GetTempDir(False), 'aw5');
    try
      Preview.ExportPdf(FileName);
      Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyWrite);
      try
        Header[0] := #0;
        FillChar(Header, SizeOf(Header), 0);
        Stream.ReadBuffer(Header, SizeOf(Header));
        AssertEquals('%PDF-', string(Header));
      finally
        Stream.Free;
      end;
    finally
      DeleteFile(FileName);
    end;
  finally
    Preview.Free;
  end;
end;

procedure TTestAHW52NameDays.TestPreviewRejectsInvalidPageAndMissingWriter;
var
  Pages: IReportPageSource;
  Preview: TDruckvorschauForm;
  Days: TAHW52NameDays;
begin
  Application.Initialize;
  Days := nil;
  Pages := CreateAHW52NameDayPages(Days);
  Preview := TDruckvorschauForm.CreatePreview(nil, 'Test', Pages, nil, nil);
  try
    AssertFalse(Preview.PdfButton.Enabled);
    AssertFalse(Preview.PrintButton.Enabled);
    try
      Preview.SetPage(1);
      Fail('A nonexistent page must be rejected.');
    except
      on E: ERangeError do ;
    end;
    AssertEquals(0, Preview.PageIndex);
    try
      Preview.ExportPdf('unused.pdf');
      Fail('A missing writer must be rejected.');
    except
      on E: EReportPdfArgumentError do ;
    end;
  finally
    Preview.Free;
  end;
end;

procedure TTestAHW52NameDays.TestPrinterFitUsesPhysicalResolution;
var
  Definition: TReportPageDefinition;
  Bounds: TRect;
begin
  Definition.WidthPoints := 600;
  Definition.HeightPoints := 800;
  Definition.Orientation := rpoPortrait;
  Bounds := FitReportToPrinter(Definition, 1200, 800, 600, 300);
  AssertEquals(1200, Bounds.Right - Bounds.Left);
  AssertEquals(800, Bounds.Bottom - Bounds.Top);
  Bounds := FitReportToPrinter(Definition, 1200, 400, 600, 300);
  AssertEquals(600, Bounds.Right - Bounds.Left);
  AssertEquals(400, Bounds.Bottom - Bounds.Top);
  AssertEquals(300, Bounds.Left);
  try
    FitReportToPrinter(Definition, 1200, 800, 0, 300);
    Fail('An unknown printer resolution must be rejected.');
  except
    on E: EReportPdfError do ;
  end;
end;

procedure TTestAHW52NameDays.TestPrintPageRangeAndFailure;
var
  Days: TAHW52NameDays;
  Pages: IReportPageSource;
  Stub: TPrintTargetStub;
  Target: IAHW52PrintTarget;
begin
  Application.Initialize;
  Days := nil;
  SetLength(Days, 169);
  Pages := CreateAHW52NameDayPages(Days);
  Stub := TPrintTargetStub.Create;
  Target := Stub;
  PrintReportPages('Test', Pages, Target, 2, 2);
  AssertEquals(1, Stub.Begins);
  AssertEquals(1, Stub.Draws);
  AssertEquals(0, Stub.NewPages);
  AssertEquals(1, Stub.Ends);
  try
    PrintReportPages('Test', Pages, Target, 0, 2);
    Fail('An invalid range must not begin a document.');
  except
    on E: EReportPdfError do ;
  end;
  AssertEquals(1, Stub.Begins);
  PrintReportPages('Test', Pages, Target, 1, 2);
  AssertEquals(3, Stub.Draws);
  AssertEquals(1, Stub.NewPages);
  Stub.FailDraw := True;
  try
    PrintReportPages('Test', Pages, Target, 1, 1);
    Fail('A drawing failure must be propagated.');
  except
    on E: Exception do AssertEquals('Druckfehler', E.Message);
  end;
  AssertEquals(1, Stub.Aborts);
  AssertEquals(2, Stub.Ends);
end;

initialization
  RegisterTest(TTestAHW52NameDays);

end.
