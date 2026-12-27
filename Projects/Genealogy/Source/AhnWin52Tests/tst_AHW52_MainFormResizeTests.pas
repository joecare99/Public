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
    procedure TestReadOnlyPartnershipColumnsUseOriginalRatios;
    procedure TestSmallWorkAreaKeepsContentAndFont;
    procedure TestPositionOnlyFitKeepsNormalLayout;
    procedure TestInvalidWorkAreaRetainsMenuAndLayout;
    procedure TestDestroyBeforeQueuedFit;
    procedure TestMenuSurvivesHideAndShow;
    {$IFDEF LCLGTK2}
    procedure TestDeferredMenuMayBeDestroyed;
    {$ENDIF}
  end;

implementation

uses
  Classes, Types, Forms, Controls, ExtCtrls, Menus, LCLIntf, SysUtils,
  frmAhnenWinMain;

type
  TReentrantResizeForm = class(TForm1)
  public
    Armed: Boolean;
    ScaleCalls: Integer;
    procedure ScaleControls(Multiplier, Divider: Integer); override;
  end;

  TSmallScreenForm = class(TForm1)
  public
    ShowFontHeight: Integer;
    procedure RecordShow(Sender: TObject);
  protected
    function ScreenFitWorkArea: TRect; override;
  end;

  TOffsetScreenForm = class(TForm1)
  protected
    function ScreenFitWorkArea: TRect; override;
  end;

  TInvalidScreenForm = class(TForm1)
  public
    WorkAreaRead: Boolean;
  protected
    function ScreenFitWorkArea: TRect; override;
  end;

function TInvalidScreenForm.ScreenFitWorkArea: TRect;
begin
  WorkAreaRead := True;
  Result := Rect(0, 0, 0, 0);
end;

function TOffsetScreenForm.ScreenFitWorkArea: TRect;
begin
  Result := Rect(50, 70, 3000, 3000);
end;

function TSmallScreenForm.ScreenFitWorkArea: TRect;
begin
  Result := Rect(0, 0, 800, 600);
end;

procedure TSmallScreenForm.RecordShow(Sender: TObject);
begin
  FormShow(Sender);
  ShowFontHeight := PageControl1.Font.Height;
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

procedure TTestAHW52MainFormResize.TestReadOnlyPartnershipColumnsUseOriginalRatios;
var
  MainForm: TForm1;
  Viewport: TScrollBox;
begin
  Application.Initialize;
  MainForm := TForm1.Create(nil);
  try
    MainForm.RelationshipsFrame.BindSelection(nil, nil, nil);
    Viewport := TScrollBox(MainForm.FindComponent('ScreenFitViewport'));
    AssertNotNull('Screen viewport exists.', Viewport);
    Viewport.Align := alNone;
    Viewport.Width := 800;
    MainForm.RelationshipsFrame.StringGrid3.Align := alNone;
    MainForm.RelationshipsFrame.StringGrid3.Width := 1500;
    MainForm.gridanp;
    AssertEquals(195, MainForm.RelationshipsFrame.StringGrid3.ColWidths[0]);
    AssertEquals(675, MainForm.RelationshipsFrame.StringGrid3.ColWidths[1]);
    AssertEquals(180, MainForm.RelationshipsFrame.StringGrid3.ColWidths[2]);
    AssertEquals(180, MainForm.RelationshipsFrame.StringGrid3.ColWidths[3]);
    AssertEquals(225, MainForm.RelationshipsFrame.StringGrid3.ColWidths[4]);
  finally
    MainForm.Free;
  end;
end;

procedure TTestAHW52MainFormResize.TestSmallWorkAreaKeepsContentAndFont;
var
  MainForm: TSmallScreenForm;
  Viewport: TScrollBox;
  NativeBounds: TRect;
  I, PageWidth, PageHeight: Integer;
begin
  Application.Initialize;
  MainForm := TSmallScreenForm.Create(nil);
  try
    MainForm.OnActivate := nil;
    MainForm.OnShow := @MainForm.RecordShow;
    MainForm.Show;
    for I := 1 to 100 do
    begin
      Application.ProcessMessages;
      if (GetWindowRect(MainForm.Handle, NativeBounds) <> 0) and
        (NativeBounds.Right - NativeBounds.Left <= 800) and
        (NativeBounds.Bottom - NativeBounds.Top <= 600) then Break;
      Sleep(20);
    end;
    AssertTrue('The native window bounds are available.',
      GetWindowRect(MainForm.Handle, NativeBounds) <> 0);
    AssertTrue('The native window fits the work area horizontally.',
      NativeBounds.Right - NativeBounds.Left <= 800);
    AssertTrue('The native window fits the work area vertically.',
      NativeBounds.Bottom - NativeBounds.Top <= 600);
    AssertTrue('The window is inside the work area.',
      (MainForm.Left >= 0) and (MainForm.Top >= 0) and
      (MainForm.Left + NativeBounds.Right - NativeBounds.Left <= 800) and
      (MainForm.Top + NativeBounds.Bottom - NativeBounds.Top <= 600));
    Viewport := MainForm.FindComponent('ScreenFitViewport') as TScrollBox;
    AssertNotNull(Viewport);
    AssertTrue('The tab content is wider than the fitted viewport.',
      MainForm.PageControl1.Width > Viewport.ClientWidth);
    AssertTrue('The tab content is taller than the fitted viewport.',
      MainForm.PageControl1.Height > Viewport.ClientHeight);
    AssertEquals('Fitting the window must not shrink tab text.',
      MainForm.ShowFontHeight, MainForm.PageControl1.Font.Height);
    AssertTrue('The originally active tab remains selected.',
      MainForm.PageControl1.ActivePage = MainForm.TabSheet2);
    Viewport.HorzScrollBar.Position := 50;
    Viewport.VertScrollBar.Position := 50;
    AssertTrue('The oversized content can be scrolled horizontally.',
      Viewport.HorzScrollBar.Position > 0);
    AssertTrue('The oversized content can be scrolled vertically.',
      Viewport.VertScrollBar.Position > 0);
    PageWidth := MainForm.PageControl1.Width;
    PageHeight := MainForm.PageControl1.Height;
    MainForm.Height := MainForm.Height - 80;
    Application.ProcessMessages;
    AssertEquals('A later resize must not shrink tab text.',
      MainForm.ShowFontHeight, MainForm.PageControl1.Font.Height);
    AssertEquals('A later resize keeps the content width.', PageWidth,
      MainForm.PageControl1.Width);
    AssertEquals('A later resize keeps the content height.', PageHeight,
      MainForm.PageControl1.Height);
  finally
    MainForm.Free;
  end;
end;

procedure TTestAHW52MainFormResize.TestPositionOnlyFitKeepsNormalLayout;
var
  MainForm: TOffsetScreenForm;
  I, FontHeight: Integer;
begin
  Application.Initialize;
  MainForm := TOffsetScreenForm.Create(nil);
  try
    MainForm.OnActivate := nil;
    MainForm.Position := poDesigned;
    MainForm.SetBounds(0, 0, MainForm.Width, MainForm.Height);
    FontHeight := MainForm.PageControl1.Font.Height;
    MainForm.Show;
    for I := 1 to 100 do
    begin
      Application.ProcessMessages;
      if (MainForm.Left >= 50) and (MainForm.Top >= 70) then Break;
      Sleep(20);
    end;
    AssertTrue('A fitting window is moved inside the work area.',
      (MainForm.Left >= 50) and (MainForm.Top >= 70));
    AssertEquals('Position-only fitting keeps the normal tab layout.',
      Ord(alClient), Ord(MainForm.PageControl1.Align));
    AssertEquals('Position-only fitting does not resize the font.',
      FontHeight, MainForm.PageControl1.Font.Height);
  finally
    MainForm.Free;
  end;
end;

procedure TTestAHW52MainFormResize.TestInvalidWorkAreaRetainsMenuAndLayout;
var
  MainForm: TInvalidScreenForm;
  OriginalMenu: TMainMenu;
  I: Integer;
begin
  Application.Initialize;
  MainForm := TInvalidScreenForm.Create(nil);
  try
    MainForm.OnActivate := nil;
    OriginalMenu := MainForm.Menu;
    MainForm.Show;
    for I := 1 to 100 do
    begin
      Application.ProcessMessages;
      if (MainForm.Menu = OriginalMenu) and MainForm.WorkAreaRead then Break;
      Sleep(20);
    end;
    AssertTrue('The menu is restored even with an invalid work area.',
      MainForm.Menu = OriginalMenu);
    AssertTrue('The invalid work area was checked.', MainForm.WorkAreaRead);
    AssertEquals('An invalid work area leaves the normal layout intact.',
      Ord(alClient), Ord(MainForm.PageControl1.Align));
  finally
    MainForm.Free;
  end;
end;

procedure TTestAHW52MainFormResize.TestDestroyBeforeQueuedFit;
var
  MainForm: TSmallScreenForm;
begin
  Application.Initialize;
  MainForm := TSmallScreenForm.Create(nil);
  MainForm.OnActivate := nil;
  MainForm.Show;
  MainForm.Free;
  Application.ProcessMessages;
end;

procedure TTestAHW52MainFormResize.TestMenuSurvivesHideAndShow;
var
  MainForm: TSmallScreenForm;
  OriginalMenu: TMainMenu;
  I: Integer;
begin
  Application.Initialize;
  MainForm := TSmallScreenForm.Create(nil);
  try
    MainForm.OnActivate := nil;
    OriginalMenu := MainForm.Menu;
    AssertNotNull(OriginalMenu);
    MainForm.Show;
    MainForm.Hide;
    MainForm.Show;
    for I := 1 to 100 do
    begin
      Application.ProcessMessages;
      if MainForm.Menu = OriginalMenu then Break;
      Sleep(20);
    end;
    AssertTrue('The same main menu is restored after hiding and showing.',
      MainForm.Menu = OriginalMenu);
    AssertTrue('Restored menu entries remain available.',
      MainForm.Menu.Items.Count > 0);
  finally
    MainForm.Free;
  end;
end;

{$IFDEF LCLGTK2}
procedure TTestAHW52MainFormResize.TestDeferredMenuMayBeDestroyed;
var
  MainForm: TSmallScreenForm;
begin
  Application.Initialize;
  MainForm := TSmallScreenForm.Create(nil);
  try
    MainForm.OnActivate := nil;
    MainForm.FormShow(nil);
    AssertTrue('The menu is temporarily detached.', MainForm.Menu = nil);
    FreeAndNil(MainForm.MainMenu1);
    MainForm.Show;
    Application.ProcessMessages;
    AssertTrue('A destroyed deferred menu is not restored.', MainForm.Menu = nil);
  finally
    MainForm.Free;
  end;
end;
{$ENDIF}

initialization
  RegisterTest(TTestAHW52MainFormResize);

end.
