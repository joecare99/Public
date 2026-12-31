unit tst_AHW52_GregorianCalendarPrintTests;

{$mode objfpc}{$H+}

interface

uses
  Controls,
  StdCtrls,
  Buttons,
  Grids,
  Forms,
  fpcunit,
  testregistry;

type
  TTestAHW52GregorianCalendarPrint = class(TTestCase)
  private
    FCalendarForm: TCustomForm;
    FFollowYearButton: TButton;
    FPreviousYearButton: TButton;
    FOkButton: TBitBtn;
    FPrintButton: TSpeedButton;
    FFollowYearVisibleDuringPrint: Boolean;
    FPreviousYearVisibleDuringPrint: Boolean;
    FOkButtonVisibleDuringPrint: Boolean;
    FPrintButtonVisibleDuringPrint: Boolean;
    FPrintActionReceivedForm: Boolean;
    procedure ObservePrint(Sender: TObject);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestStreamedCalendarControlsAndYearNavigation;
    procedure TestCalendarDaysAlignUnderMonthLabels;
    procedure TestUnsupportedPrintRaisesBeforeAccessingControls;
    procedure TestVisibilityMatchesDuringPrintAndIsRestored;
  end;

implementation

uses
  SysUtils, DateUtils,
  AHNGregorianischerKalender,
  GregorianCalendarViewModel,
  GregorianCalendarPrintCompatibilityError,
  GregorianCalendarPrintWorkflow;

procedure MonthColumnRange(const Year, Month: Integer;
  out MinColumn, MaxColumn: Integer);
var
  weekColumn, currentMonth, day, weekday: Integer;
begin
  weekColumn := 1;
  MinColumn := -1;
  MaxColumn := -1;
  for currentMonth := 1 to Month do
  begin
    if (currentMonth = 5) or (currentMonth = 9) then
      weekColumn := 1;
    Inc(weekColumn, 2);
    for day := 1 to DaysInAMonth(Year, currentMonth) do
    begin
      weekday := DayOfWeek(EncodeDate(Year, currentMonth, day)) - 1;
      if currentMonth = Month then
      begin
        if MinColumn < 0 then
          MinColumn := weekColumn;
        MaxColumn := weekColumn;
      end;
      if weekday = 6 then
        Inc(weekColumn);
    end;
  end;
end;

procedure TTestAHW52GregorianCalendarPrint.TestCalendarDaysAlignUnderMonthLabels;
var
  Calendar: TForm6;
  MonthLabels: array[1..12] of TEdit;
  Grids: array[0..2] of TStringGrid;
  Month, MinColumn, MaxColumn, GridIndex, LabelCenter, LeftX, RightX: Integer;
  Grid: TStringGrid;
  LabelEdit: TEdit;
begin
  Application.Initialize;
  Calendar := TForm6.Create(nil);
  try
    Calendar.ViewModel := TGregorianCalendarViewModel.Create;
    Calendar.edtName.Text := '2024';
    MonthLabels[1] := Calendar.edtVorname;
    MonthLabels[2] := Calendar.edtWert3;
    MonthLabels[3] := Calendar.edtWert4;
    MonthLabels[4] := Calendar.edtWert5;
    MonthLabels[5] := Calendar.edtWert6;
    MonthLabels[6] := Calendar.edtWert7;
    MonthLabels[7] := Calendar.edtWert8;
    MonthLabels[8] := Calendar.edtWert9;
    MonthLabels[9] := Calendar.edtWert10;
    MonthLabels[10] := Calendar.edtWert11;
    MonthLabels[11] := Calendar.edtWert12;
    MonthLabels[12] := Calendar.edtWert13;
    Grids[0] := Calendar.grdVerbindungen;
    Grids[1] := Calendar.grdKinder;
    Grids[2] := Calendar.grdPartner;

    for Month := 1 to 12 do
    begin
      GridIndex := (Month - 1) div 4;
      Grid := Grids[GridIndex];
      LabelEdit := MonthLabels[Month];
      MonthColumnRange(2024, Month, MinColumn, MaxColumn);
      LeftX := Grid.Left + MinColumn * Grid.DefaultColWidth;
      RightX := Grid.Left + (MaxColumn + 1) * Grid.DefaultColWidth;
      LabelCenter := LabelEdit.Left + LabelEdit.Width div 2;
      AssertTrue(Format('Month %d label must be above its grid.', [Month]),
        (LabelEdit.Top + LabelEdit.Height <= Grid.Top));
      AssertTrue(Format('Month %d label center %d must be inside day columns %d..%d.',
        [Month, LabelCenter, LeftX, RightX]),
        (LabelCenter >= LeftX) and (LabelCenter <= RightX));
    end;
  finally
    Calendar.Free;
  end;
end;

procedure TTestAHW52GregorianCalendarPrint.TestStreamedCalendarControlsAndYearNavigation;
const
  ReferenceNames: array[0..20] of string = (
    'shpWert1', 'sbtWert1', 'grdVerbindungen', 'grdKinder', 'grdPartner',
    'edtName', 'btnWert1', 'btnWert2', 'bbtFertig', 'edtVorname',
    'edtWert3', 'edtWert4', 'edtWert5', 'edtWert6', 'edtWert7', 'edtWert8',
    'edtWert9', 'edtWert10', 'edtWert11', 'edtWert12', 'edtWert13');
var
  Calendar: TForm6;
  ComponentName: string;
begin
  Application.Initialize;
  Calendar := TForm6.Create(nil);
  try
    for ComponentName in ReferenceNames do
      AssertNotNull(ComponentName, Calendar.FindComponent(ComponentName));
    AssertTrue('Year input should be the active control.',
      Calendar.ActiveControl = Calendar.edtName);
    Calendar.ViewModel := TGregorianCalendarViewModel.Create;
    Calendar.edtName.Text := '2024';
    AssertEquals(2024, Calendar.ViewModel.Year);
    AssertEquals('So', Calendar.grdVerbindungen.Cells[0, 0]);
    AssertEquals('So', Calendar.grdKinder.Cells[0, 0]);
    AssertEquals('So', Calendar.grdPartner.Cells[0, 0]);
    Calendar.btnWert1.Click;
    AssertEquals('2025', Calendar.edtName.Text);
    AssertEquals(2025, Calendar.ViewModel.Year);
    Calendar.btnWert2.Click;
    AssertEquals('2024', Calendar.edtName.Text);
    AssertEquals(2024, Calendar.ViewModel.Year);
  finally
    Calendar.Free;
  end;
end;

procedure TTestAHW52GregorianCalendarPrint.
  TestUnsupportedPrintRaisesBeforeAccessingControls;
var
  calendarForm: TForm6;
begin
  calendarForm := TForm6.CreateNew(nil);
  try
    try
      calendarForm.sbtWert1Click(calendarForm);
      Fail('The unsupported native print operation should raise an exception.');
    except
      on error: EGregorianCalendarPrintUnsupported do
        AssertEquals('Form.Print', error.Operation);
    end;
  finally
    calendarForm.Free;
  end;
end;

procedure TTestAHW52GregorianCalendarPrint.SetUp;
begin
  inherited SetUp;
  FCalendarForm := TForm.CreateNew(nil);

  FFollowYearButton := TButton.Create(FCalendarForm);
  FFollowYearButton.Parent := FCalendarForm;
  FFollowYearButton.Visible := True;

  FPreviousYearButton := TButton.Create(FCalendarForm);
  FPreviousYearButton.Parent := FCalendarForm;
  FPreviousYearButton.Visible := True;

  FOkButton := TBitBtn.Create(FCalendarForm);
  FOkButton.Parent := FCalendarForm;
  FOkButton.Visible := True;

  FPrintButton := TSpeedButton.Create(FCalendarForm);
  FPrintButton.Parent := FCalendarForm;
  FPrintButton.Visible := True;
end;

procedure TTestAHW52GregorianCalendarPrint.TearDown;
begin
  FCalendarForm.Free;
  inherited TearDown;
end;

procedure TTestAHW52GregorianCalendarPrint.ObservePrint(Sender: TObject);
begin
  FPrintActionReceivedForm := Sender = FCalendarForm;
  FFollowYearVisibleDuringPrint := FFollowYearButton.Visible;
  FPreviousYearVisibleDuringPrint := FPreviousYearButton.Visible;
  FOkButtonVisibleDuringPrint := FOkButton.Visible;
  FPrintButtonVisibleDuringPrint := FPrintButton.Visible;
end;

procedure TTestAHW52GregorianCalendarPrint.
  TestVisibilityMatchesDuringPrintAndIsRestored;
begin
  RunGregorianCalendarPrintWorkflow(FCalendarForm, FFollowYearButton,
    FPreviousYearButton, FOkButton, FPrintButton, @ObservePrint);

  AssertTrue('The print action should receive the calendar form.',
    FPrintActionReceivedForm);
  AssertFalse('The follow-year button should be hidden while printing.',
    FFollowYearVisibleDuringPrint);
  AssertTrue('The previous-year button should remain visible while printing.',
    FPreviousYearVisibleDuringPrint);
  AssertFalse('The OK button should be hidden while printing.',
    FOkButtonVisibleDuringPrint);
  AssertFalse('The print button should be hidden while printing.',
    FPrintButtonVisibleDuringPrint);
  AssertTrue('The follow-year button should be restored.',
    FFollowYearButton.Visible);
  AssertTrue('The previous-year button should be restored.',
    FPreviousYearButton.Visible);
  AssertTrue('The OK button should be restored.', FOkButton.Visible);
  AssertTrue('The print button should be restored.', FPrintButton.Visible);
end;

initialization
  RegisterTest(TTestAHW52GregorianCalendarPrint);

end.
