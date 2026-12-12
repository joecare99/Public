unit tst_AHW52_MainFormResizeTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52MainFormResize = class(TTestCase)
  published
    procedure TestStartupAndRepeatedResizePreserveUsableFont;
    procedure TestShowResetsBaselineAfterInitialDpiScaling;
    procedure TestSeparateFormsKeepSeparateResizeBaselines;
    procedure TestReentrantResizeProcessesLatestHeightOnce;
    procedure TestGridColumnWidthsFollowRecoveredRatios;
  end;

implementation

uses
  Forms, frmAhnenWinMain;

type
  TReentrantResizeForm = class(TForm1)
  public
    Armed: Boolean;
    ScaleCalls: Integer;
    procedure ScaleControls(Multiplier, Divider: Integer); override;
  end;

procedure TReentrantResizeForm.ScaleControls(Multiplier, Divider: Integer);
begin
  if Armed then
  begin
    Inc(ScaleCalls);
    if ScaleCalls = 1 then
    begin
      Height := Height + 10;
      FormResize(nil);
    end;
  end;
  inherited ScaleControls(Multiplier, Divider);
end;

procedure TTestAHW52MainFormResize.TestStartupAndRepeatedResizePreserveUsableFont;
var
  mainForm: TForm1;
  originalHeight: Integer;
begin
  Application.Initialize;
  mainForm := TForm1.Create(nil);
  try
    AssertTrue('The initial tab font must not collapse to one pixel.',
      Abs(mainForm.PageControl1.Font.Height) > 1);
    mainForm.FormResize(nil);
    originalHeight := mainForm.Height;
    mainForm.PageControl1.Font.Height := -20;
    mainForm.FormResize(nil);
    AssertEquals('An unchanged height must not scale again.', -20,
      mainForm.PageControl1.Font.Height);
    mainForm.Height := originalHeight * 2;
    mainForm.FormResize(nil);
    AssertEquals('Doubling the height scales the font once.', 40,
      Abs(mainForm.PageControl1.Font.Height));
    mainForm.FormResize(nil);
    AssertEquals('A repeated notification does not scale again.', 40,
      Abs(mainForm.PageControl1.Font.Height));
    mainForm.Height := originalHeight;
    mainForm.FormResize(nil);
    AssertEquals('Returning to the original height restores the font.', 20,
      Abs(mainForm.PageControl1.Font.Height));
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52MainFormResize.TestShowResetsBaselineAfterInitialDpiScaling;
var
  mainForm: TForm1;
begin
  Application.Initialize;
  mainForm := TForm1.Create(nil);
  try
    mainForm.FormResize(nil);
    mainForm.OnResize := nil;
    mainForm.Height := mainForm.Height * 2;
    mainForm.PageControl1.Font.Height := -24;
    mainForm.FormShow(nil);
    mainForm.FormResize(nil);
    AssertEquals('Showing the DPI-scaled form must not scale it twice.',
      -24, mainForm.PageControl1.Font.Height);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52MainFormResize.TestSeparateFormsKeepSeparateResizeBaselines;
var
  firstForm, secondForm: TForm1;
begin
  Application.Initialize;
  firstForm := TForm1.Create(nil);
  try
    firstForm.FormResize(nil);
    firstForm.PageControl1.Font.Height := -20;
    secondForm := TForm1.Create(nil);
    try
      secondForm.FormResize(nil);
      secondForm.Height := secondForm.Height * 2;
      secondForm.FormResize(nil);
      firstForm.FormResize(nil);
      AssertEquals('Another form must not alter this form''s resize baseline.',
        -20, firstForm.PageControl1.Font.Height);
    finally
      secondForm.Free;
    end;
  finally
    firstForm.Free;
  end;
end;

procedure TTestAHW52MainFormResize.TestReentrantResizeProcessesLatestHeightOnce;
var
  mainForm: TReentrantResizeForm;
begin
  Application.Initialize;
  mainForm := TReentrantResizeForm.Create(nil);
  try
    mainForm.FormResize(nil);
    mainForm.Armed := True;
    mainForm.Height := mainForm.Height * 2;
    mainForm.FormResize(nil);
    AssertEquals('Both distinct heights must be processed exactly once.',
      2, mainForm.ScaleCalls);
    mainForm.FormResize(nil);
    AssertEquals('The last height must be retained after reentrancy.',
      2, mainForm.ScaleCalls);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52MainFormResize.TestGridColumnWidthsFollowRecoveredRatios;
var
  mainForm: TForm1;
begin
  Application.Initialize;
  mainForm := TForm1.Create(nil);
  try
    mainForm.PersonEditFrame.StringGrid1.Width := 531;
    mainForm.PersonEditFrame.StringGrid2.Width := 512;
    mainForm.RelationshipsFrame.StringGrid3.Width := 10;
    mainForm.SiblingsFrame.StringGrid4.Width := 10;
    mainForm.PersonEditFrame.StringGrid5.Width := 100;

    mainForm.gridanp;

    AssertEquals('First-person grid column 1 uses the 13% ratio.', 69,
      mainForm.PersonEditFrame.StringGrid1.ColWidths[1]);
    AssertEquals('First-person grid name column uses the 45% ratio.', 239,
      mainForm.PersonEditFrame.StringGrid1.ColWidths[2]);
    AssertEquals('First-person grid column 3 uses the 11% ratio.', 58,
      mainForm.PersonEditFrame.StringGrid1.ColWidths[3]);
    AssertEquals('First-person grid column 4 uses the same 11% ratio.', 58,
      mainForm.PersonEditFrame.StringGrid1.ColWidths[4]);
    AssertEquals('First-person grid last column uses the 14% ratio.', 74,
      mainForm.PersonEditFrame.StringGrid1.ColWidths[5]);
    AssertEquals('First-person grid column 0 is not modified.', 12,
      mainForm.PersonEditFrame.StringGrid1.ColWidths[0]);
    AssertEquals('Second-person grid column 1 is rounded from 13%.', 67,
      mainForm.PersonEditFrame.StringGrid2.ColWidths[1]);
    AssertEquals('Second-person grid name column is rounded from 45%.', 230,
      mainForm.PersonEditFrame.StringGrid2.ColWidths[2]);
    AssertEquals('Second-person grid column 3 uses the 11% ratio.', 56,
      mainForm.PersonEditFrame.StringGrid2.ColWidths[3]);
    AssertEquals('Second-person grid column 4 uses the 11% ratio.', 56,
      mainForm.PersonEditFrame.StringGrid2.ColWidths[4]);
    AssertEquals('Second-person grid column 5 uses the 14% ratio.', 72,
      mainForm.PersonEditFrame.StringGrid2.ColWidths[5]);
    AssertEquals('Second-person grid column 0 is not modified.', 12,
      mainForm.PersonEditFrame.StringGrid2.ColWidths[0]);
    AssertEquals('Relationship grid column 0 uses the 13% ratio.', 1,
      mainForm.RelationshipsFrame.StringGrid3.ColWidths[0]);
    AssertEquals('Relationship grid uses banker''s rounding for 4.5.', 4,
      mainForm.RelationshipsFrame.StringGrid3.ColWidths[1]);
    AssertEquals('Relationship grid uses the 12% columns.', 1,
      mainForm.RelationshipsFrame.StringGrid3.ColWidths[2]);
    AssertEquals('Relationship grid repeats the 12% ratio.', 1,
      mainForm.RelationshipsFrame.StringGrid3.ColWidths[3]);
    AssertEquals('Relationship grid uses banker''s rounding for 1.5.', 2,
      mainForm.RelationshipsFrame.StringGrid3.ColWidths[4]);
    AssertEquals('Sibling grid column 0 uses the 13% ratio.', 1,
      mainForm.SiblingsFrame.StringGrid4.ColWidths[0]);
    AssertEquals('Sibling grid column 1 uses the 45% ratio.', 4,
      mainForm.SiblingsFrame.StringGrid4.ColWidths[1]);
    AssertEquals('Sibling grid columns 2 and 3 use the 12% ratio.', 1,
      mainForm.SiblingsFrame.StringGrid4.ColWidths[2]);
    AssertEquals('Sibling grid column 3 repeats the 12% ratio.', 1,
      mainForm.SiblingsFrame.StringGrid4.ColWidths[3]);
    AssertEquals('Sibling grid receives the same five-column ratios.', 2,
      mainForm.SiblingsFrame.StringGrid4.ColWidths[4]);
    AssertEquals('Additional-data grid column 0 uses the 13% ratio.', 13,
      mainForm.PersonEditFrame.StringGrid5.ColWidths[0]);
    AssertEquals('Additional-data grid column 1 uses the 53% ratio.', 53,
      mainForm.PersonEditFrame.StringGrid5.ColWidths[1]);
    AssertEquals('Additional-data grid column 2 uses the 12% ratio.', 12,
      mainForm.PersonEditFrame.StringGrid5.ColWidths[2]);
    AssertEquals('Additional-data grid column 3 uses the 16% ratio.', 16,
      mainForm.PersonEditFrame.StringGrid5.ColWidths[3]);
  finally
    mainForm.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52MainFormResize);

end.
