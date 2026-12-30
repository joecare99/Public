unit tst_AHW52_AboutFormTests;

{$mode objfpc}{$H+}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry, Forms;

type
  TTestAHW52AboutForm = class(TTestCase)
  private
    FCloseEventCount: Integer;
    procedure RecordFormClose(Sender: TObject; var CloseAction: TCloseAction);
  published
    procedure TestStreamsReferenceComponentNames;
    procedure TestCompileTimestampParsing;
    procedure TestExecutableDateDiffersBoundary;
    procedure TestAboutMetadataLifecycle;
    procedure TestAnimationSplitsFrames;
    procedure TestTimerCallbackClosesForm;
    procedure TestUnboundCounterIncrement;
    procedure TestUnboundCounterDecrement;
  end;

implementation

uses
  SysUtils, Classes, Interfaces, StdCtrls, Graphics, AHNUeber, AHNAnimation;

procedure TTestAHW52AboutForm.RecordFormClose(Sender: TObject;
  var CloseAction: TCloseAction);
begin
  Inc(FCloseEventCount);
  CloseAction := caHide;
end;

procedure AssertText(const Description, Expected, Actual: string);
begin
  if Expected <> Actual then
    raise Exception.CreateFmt('%s: expected "%s", got "%s".',
      [Description, Expected, Actual]);
end;

procedure CreateSyntheticFile(const FileName: string; const ModifiedAt: TDateTime);
var
  fileStream: TFileStream;
begin
  fileStream := TFileStream.Create(FileName, fmCreate);
  fileStream.Free;
  if FileSetDate(FileName, DateTimeToFileDate(ModifiedAt)) <> 0 then
    raise EFOpenError.CreateFmt('Could not set test file date for "%s".', [FileName]);
end;

procedure AddSyntheticAboutLabels(aboutDialog: TForm9);
begin
  aboutDialog.lblProgrammname := TLabel.Create(aboutDialog);
  aboutDialog.lblProgrammname.Parent := aboutDialog;
  aboutDialog.lblAutor := TLabel.Create(aboutDialog);
  aboutDialog.lblAutor.Parent := aboutDialog;
  aboutDialog.lblStrasse := TLabel.Create(aboutDialog);
  aboutDialog.lblStrasse.Parent := aboutDialog;
  aboutDialog.lblOrt := TLabel.Create(aboutDialog);
  aboutDialog.lblOrt.Parent := aboutDialog;
  aboutDialog.lblEmail := TLabel.Create(aboutDialog);
  aboutDialog.lblEmail.Parent := aboutDialog;
  aboutDialog.lblCopyright := TLabel.Create(aboutDialog);
  aboutDialog.lblCopyright.Parent := aboutDialog;
  aboutDialog.lblAusgabev03112000 := TLabel.Create(aboutDialog);
  aboutDialog.lblAusgabev03112000.Parent := aboutDialog;
  aboutDialog.lblWert9 := TLabel.Create(aboutDialog);
  aboutDialog.lblWert9.Parent := aboutDialog;
end;

var
  aboutDialog: TForm9;
  originalFormatSettings: TFormatSettings;
  testDirectory: string;
  executableDate, databaseDate, compileTimestamp: TDateTime;
  databaseFile: string;

procedure TTestAHW52AboutForm.TestStreamsReferenceComponentNames;
const
  ReferenceNames: array[0..12] of string = (
    'lblProgrammname', 'imgPersonenbild', 'lblCopyright', 'lblAutor',
    'lblStrasse', 'lblOrt', 'lblEmail', 'imgGalerie', 'lblWert9',
    'lblWert10', 'shpWert1', 'lblAusgabev03112000', 'tmrWert1');
var
  Dialog: TForm9;
  ComponentName: string;
begin
  Application.Initialize;
  Dialog := TForm9.Create(nil);
  try
    for ComponentName in ReferenceNames do
      AssertNotNull(ComponentName, Dialog.FindComponent(ComponentName));
    AssertEquals('Form9', Dialog.Name);
    AssertTrue('The timer callback must remain unbound.',
      not Assigned(Dialog.tmrWert1.OnTimer));
  finally
    Dialog.Free;
  end;
end;

procedure TTestAHW52AboutForm.TestCompileTimestampParsing;
var
  Parsed, CompileNow: TDateTime;
  Year, Month, Day, Hour, Minute, Second, Milliseconds: Word;
begin
  AssertTrue('A valid FPC date/time pair must parse.',
    TryParseCompileTimestamp('2026/12/29', '17:02:39', Parsed));
  DecodeDate(Parsed, Year, Month, Day);
  DecodeTime(Parsed, Hour, Minute, Second, Milliseconds);
  AssertEquals(2026, Integer(Year));
  AssertEquals(12, Integer(Month));
  AssertEquals(29, Integer(Day));
  AssertEquals(17, Integer(Hour));
  AssertEquals(2, Integer(Minute));
  AssertEquals(39, Integer(Second));
  AssertFalse('An invalid month must be rejected.',
    TryParseCompileTimestamp('2026/13/29', '17:02:39', Parsed));
  AssertFalse('An invalid hour must be rejected.',
    TryParseCompileTimestamp('2026/12/29', '25:02:39', Parsed));
  AssertFalse('A missing date component must be rejected.',
    TryParseCompileTimestamp('2026/12', '17:02:39', Parsed));
  AssertTrue('The FPC compile timestamp must parse.',
    TryGetCompileTimestamp(CompileNow));
  AssertTrue(CompileNow > EncodeDate(2020, 1, 1));
end;

procedure TTestAHW52AboutForm.TestExecutableDateDiffersBoundary;
var
  Base: TDateTime;
begin
  Base := EncodeDate(2026, 12, 29) + EncodeTime(12, 0, 0, 0);
  AssertFalse('Exactly one minute must not be flagged.',
    ExecutableDateDiffers(Base, Base + EncodeTime(0, 1, 0, 0)));
  AssertFalse('Thirty seconds must not be flagged.',
    ExecutableDateDiffers(Base, Base + EncodeTime(0, 0, 30, 0)));
  AssertTrue('One minute and one second must be flagged.',
    ExecutableDateDiffers(Base, Base + EncodeTime(0, 1, 1, 0)));
  AssertTrue('An earlier file date beyond one minute must be flagged.',
    ExecutableDateDiffers(Base, Base - EncodeTime(0, 1, 1, 0)));
end;

procedure TTestAHW52AboutForm.TestAboutMetadataLifecycle;
var
  originalDirectory: string;
begin
  originalDirectory := GetCurrentDir;
  originalFormatSettings := DefaultFormatSettings;
  DefaultFormatSettings.ShortDateFormat := 'dd.mm.yyyy';
  DefaultFormatSettings.DateSeparator := '.';
  testDirectory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AboutFormTests-' + IntToStr(GetTickCount64);
  if not CreateDir(testDirectory) then
    raise EFCreateError.CreateFmt('Could not create test directory "%s".',
      [testDirectory]);
  try
    if not SetCurrentDir(testDirectory) then
      raise EInOutError.CreateFmt('Could not enter test directory "%s".',
        [testDirectory]);
    AssertTrue('The compile timestamp must be available.',
      TryGetCompileTimestamp(compileTimestamp));
    executableDate := compileTimestamp + EncodeTime(0, 0, 30, 0);
    databaseDate := EncodeDate(2024, 6, 15) + EncodeTime(9, 30, 0, 0);
    CreateSyntheticFile(IncludeTrailingPathDelimiter(testDirectory) +
      'Programm.exe', executableDate);
    databaseFile := IncludeTrailingPathDelimiter(testDirectory) + 'awd.db';
    CreateSyntheticFile(databaseFile, databaseDate);

    Application.Initialize;
    aboutDialog := TForm9.CreateNew(nil);
    AddSyntheticAboutLabels(aboutDialog);
    try
      AHNUeber.Form9 := aboutDialog;
      aboutDialog.ExecutableFileName :=
        IncludeTrailingPathDelimiter(testDirectory) + 'Programm.exe';
      aboutDialog.DatabaseDirectory := testDirectory;
      aboutDialog.ClientWidth := 321;
      aboutDialog.ClientHeight := 123;
      aboutDialog.FormCreate(aboutDialog);
      if GlobalVar_02535884 <> aboutDialog.ClientWidth then
        raise Exception.CreateFmt(
          'Expected client-width state %d, got %d.',
          [aboutDialog.ClientWidth, GlobalVar_02535884]);
      if GlobalVar_02535888 <> aboutDialog.ClientHeight then
        raise Exception.CreateFmt(
          'Expected client-height state %d, got %d.',
          [aboutDialog.ClientHeight, GlobalVar_02535888]);

      aboutDialog.FormActivate(aboutDialog);
      AssertText('Copyright caption', '© 1998-2026',
        aboutDialog.lblCopyright.Caption);
      AssertText('Compile issue-date caption',
        '(Ausgabe vom ' + DateToStr(compileTimestamp) + ')',
        aboutDialog.lblAusgabev03112000.Caption);
      AssertText('Database modification caption',
        'Letzte Bearbeitung am 15.06.2024', aboutDialog.lblWert9.Caption);
      AssertEquals('A matching executable date must stay black.',
        Integer(clBlack), Integer(aboutDialog.lblAusgabev03112000.Font.Color));
      AssertText('A matching executable date must not set a hint.', '',
        aboutDialog.lblAusgabev03112000.Hint);
      AssertFalse('A matching executable date must not show a hint.',
        aboutDialog.lblAusgabev03112000.ShowHint);

      CreateSyntheticFile(IncludeTrailingPathDelimiter(testDirectory) +
        'Programm.exe', compileTimestamp + EncodeTime(0, 2, 0, 0));
      aboutDialog.FormActivate(aboutDialog);
      AssertEquals('A deviating executable date must be red.',
        Integer(clRed), Integer(aboutDialog.lblAusgabev03112000.Font.Color));
      AssertTrue('A deviating executable date must set a hint.',
        Pos('Programmdatei', aboutDialog.lblAusgabev03112000.Hint) > 0);
      AssertTrue('The mismatch hint must be shown.',
        aboutDialog.lblAusgabev03112000.ShowHint);

      DeleteFile(IncludeTrailingPathDelimiter(testDirectory) + 'Programm.exe');
      DeleteFile(databaseFile);
      aboutDialog.FormActivate(aboutDialog);
      AssertText('Compile issue-date caption without files',
        '(Ausgabe vom ' + DateToStr(compileTimestamp) + ')',
        aboutDialog.lblAusgabev03112000.Caption);
      AssertEquals('A missing executable must not be red.',
        Integer(clBlack), Integer(aboutDialog.lblAusgabev03112000.Font.Color));
      AssertText('A missing executable must not set a hint.', '',
        aboutDialog.lblAusgabev03112000.Hint);
      AssertText('A missing database must leave the date empty.',
        'Letzte Bearbeitung am ', aboutDialog.lblWert9.Caption);
    finally
      AHNUeber.Form9 := nil;
      aboutDialog.Free;
    end;
  finally
    SetCurrentDir(originalDirectory);
    DefaultFormatSettings := originalFormatSettings;
    DeleteFile(IncludeTrailingPathDelimiter(testDirectory) + 'Programm.exe');
    DeleteFile(databaseFile);
    RemoveDir(testDirectory);
  end;
end;

procedure TTestAHW52AboutForm.TestAnimationSplitsFrames;
var
  Anim: TAHNAnimation;
  Bitmap: TBitmap;
  Color: TColor;
begin
  Anim := TAHNAnimation.Create('AHN_INFO_ANIM');
  try
    AssertTrue('The animation resource must provide frames.',
      Anim.FrameCount > 0);
    Anim.Start;
    Bitmap := Anim.CurrentBitmap;
    AssertNotNull('The first animation frame must be available.', Bitmap);
    AssertTrue('The first animation frame must have a width.',
      Bitmap.Width > 0);
    AssertTrue('The first animation frame must have a height.',
      Bitmap.Height > 0);
    Color := Bitmap.Canvas.Pixels[Bitmap.Width div 2, Bitmap.Height div 2];
    AssertEquals('The red channel must match the green channel.',
      Integer(Red(Color)), Integer(Green(Color)));
    AssertEquals('The green channel must match the blue channel.',
      Integer(Green(Color)), Integer(Blue(Color)));
  finally
    Anim.Free;
  end;
end;

procedure TTestAHW52AboutForm.TestTimerCallbackClosesForm;
var
  aboutDialog: TForm9;
begin
  Application.Initialize;
  FCloseEventCount := 0;
  aboutDialog := TForm9.CreateNew(nil);
  try
    aboutDialog.OnClose := @RecordFormClose;
    aboutDialog.tmrWert1Timer(aboutDialog);

    if FCloseEventCount <> 1 then
      raise Exception.CreateFmt('Expected one close event, got %d.',
        [FCloseEventCount]);
  finally
    aboutDialog.Free;
  end;
end;

procedure TTestAHW52AboutForm.TestUnboundCounterIncrement;
var
  aboutDialog: TForm9;
begin
  aboutDialog := TForm9.CreateNew(nil);
  try
    GlobalVar_0253588C := 41;
    aboutDialog._PROC_005C6E80(aboutDialog);
    AssertEquals('The unbound callback should increment the counter.',
      42, GlobalVar_0253588C);
  finally
    aboutDialog.Free;
  end;
end;

procedure TTestAHW52AboutForm.TestUnboundCounterDecrement;
var
  aboutDialog: TForm9;
begin
  aboutDialog := TForm9.CreateNew(nil);
  try
    GlobalVar_0253588C := 41;
    aboutDialog._PROC_005C6EB0(aboutDialog);
    AssertEquals('The unbound callback should decrement the counter.',
      40, GlobalVar_0253588C);
  finally
    aboutDialog.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52AboutForm);

end.
