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
    procedure TestAboutMetadataLifecycle;
    procedure TestTimerCallbackClosesForm;
    procedure TestUnboundCounterIncrement;
    procedure TestUnboundCounterDecrement;
  end;

implementation

uses
  SysUtils, Classes, Interfaces, StdCtrls, AHNUeber,
  AboutFormMessageServiceIntf;

type
  TRecordingAboutFormMessageService = class(TInterfacedObject,
    IAboutFormMessageService)
  private
    FErrorCount: Integer;
    FLastError: string;
  public
    procedure ShowError(const Message: string);
    property ErrorCount: Integer read FErrorCount;
    property LastError: string read FLastError;
  end;

procedure TRecordingAboutFormMessageService.ShowError(const Message: string);
begin
  Inc(FErrorCount);
  FLastError := Message;
end;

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
  aboutDialog, missingMetadataDialog: TForm9;
  recordingMessageService: TRecordingAboutFormMessageService;
  messageService: IAboutFormMessageService;
  originalDirectory, testDirectory: string;
  originalFormatSettings: TFormatSettings;
  executableDate, databaseDate: TDateTime;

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

procedure TTestAHW52AboutForm.TestAboutMetadataLifecycle;
begin
  originalDirectory := GetCurrentDir;
    originalFormatSettings := DefaultFormatSettings;
    DefaultFormatSettings.ShortDateFormat := 'dd.mm.yyyy';
    DefaultFormatSettings.DateSeparator := '.';
    testDirectory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
      'AboutFormTests-' + IntToStr(GetTickCount64);
    if not CreateDir(testDirectory) then
      raise EFCreateError.CreateFmt('Could not create test directory "%s".', [testDirectory]);

    try
      if not SetCurrentDir(testDirectory) then
        raise EInOutError.CreateFmt('Could not enter test directory "%s".',
          [testDirectory]);
      executableDate := EncodeDate(2019, 1, 11) + EncodeTime(12, 0, 0, 0);
      databaseDate := EncodeDate(2024, 6, 15) + EncodeTime(9, 30, 0, 0);
      CreateSyntheticFile('AHNWIN51.exe', executableDate);
      CreateSyntheticFile('awd.db', databaseDate);

      Application.Initialize;
      aboutDialog := TForm9.CreateNew(nil);
      AddSyntheticAboutLabels(aboutDialog);
      try
        AHNUeber.Form9 := aboutDialog;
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

        if not DeleteFile('AHNWIN51.exe') or not DeleteFile('awd.db') then
          raise EFOpenError.Create('Could not remove synthetic input files.');
        aboutDialog.FormActivate(aboutDialog);

        AssertText('Copyright caption', '© 1998-2026', aboutDialog.lblCopyright.Caption);
        AssertText('Cached issue-date caption', '(Ausgabe vom 11.01.2019)',
           aboutDialog.lblAusgabev03112000.Caption);
        AssertText('Cached database modification caption',
           'Letzte Bearbeitung am 15.06.2024', aboutDialog.lblWert9.Caption);
      finally
        AHNUeber.Form9 := nil;
        aboutDialog.Free;
      end;

      CreateSyntheticFile('AHNWIN51.exe', executableDate);
      recordingMessageService := TRecordingAboutFormMessageService.Create;
      messageService := recordingMessageService;
      missingMetadataDialog := TForm9.CreateNew(nil);
      AddSyntheticAboutLabels(missingMetadataDialog);
      try
        missingMetadataDialog.MessageService := messageService;
        AHNUeber.Form9 := missingMetadataDialog;
        missingMetadataDialog.FormCreate(missingMetadataDialog);
        missingMetadataDialog.FormActivate(missingMetadataDialog);
        if GlobalVar_02535884 <> missingMetadataDialog.ClientWidth then
          raise Exception.CreateFmt(
            'Expected client-width state %d after metadata failure, got %d.',
            [missingMetadataDialog.ClientWidth, GlobalVar_02535884]);
        if GlobalVar_02535888 <> missingMetadataDialog.ClientHeight then
          raise Exception.CreateFmt(
            'Expected client-height state %d after metadata failure, got %d.',
            [missingMetadataDialog.ClientHeight, GlobalVar_02535888]);

        if recordingMessageService.ErrorCount <> 1 then
          raise Exception.CreateFmt(
            'Expected one metadata error notification, got %d.',
            [recordingMessageService.ErrorCount]);
        if Pos('awd.db', recordingMessageService.LastError) = 0 then
          raise Exception.CreateFmt(
            'Expected the missing database filename in the error, got "%s".',
            [recordingMessageService.LastError]);
      finally
        AHNUeber.Form9 := nil;
        missingMetadataDialog.Free;
        messageService := nil;
      end;

      if not DeleteFile('AHNWIN51.exe') then
        raise EFOpenError.Create('Could not remove the synthetic executable file.');
      recordingMessageService := TRecordingAboutFormMessageService.Create;
      messageService := recordingMessageService;
      missingMetadataDialog := TForm9.CreateNew(nil);
      AddSyntheticAboutLabels(missingMetadataDialog);
      try
        missingMetadataDialog.MessageService := messageService;
        AHNUeber.Form9 := missingMetadataDialog;
        missingMetadataDialog.FormCreate(missingMetadataDialog);
        missingMetadataDialog.FormActivate(missingMetadataDialog);
        if GlobalVar_02535884 <> missingMetadataDialog.ClientWidth then
          raise Exception.CreateFmt(
            'Expected client-width state %d when the executable is missing, got %d.',
            [missingMetadataDialog.ClientWidth, GlobalVar_02535884]);
        if GlobalVar_02535888 <> missingMetadataDialog.ClientHeight then
          raise Exception.CreateFmt(
            'Expected client-height state %d when the executable is missing, got %d.',
            [missingMetadataDialog.ClientHeight, GlobalVar_02535888]);
        if recordingMessageService.ErrorCount <> 1 then
          raise Exception.CreateFmt(
            'Expected one missing-executable notification, got %d.',
            [recordingMessageService.ErrorCount]);
        if Pos('AHNWIN51.exe', recordingMessageService.LastError) = 0 then
          raise Exception.CreateFmt(
            'Expected the missing executable filename in the error, got "%s".',
            [recordingMessageService.LastError]);
      finally
        AHNUeber.Form9 := nil;
        missingMetadataDialog.Free;
        messageService := nil;
      end;
    finally
      SetCurrentDir(originalDirectory);
      DefaultFormatSettings := originalFormatSettings;
      DeleteFile(IncludeTrailingPathDelimiter(testDirectory) + 'AHNWIN51.exe');
      DeleteFile(IncludeTrailingPathDelimiter(testDirectory) + 'awd.db');
      RemoveDir(testDirectory);
    end;
    if (DefaultFormatSettings.ShortDateFormat <>
        originalFormatSettings.ShortDateFormat) or
      (DefaultFormatSettings.DateSeparator <>
        originalFormatSettings.DateSeparator) then
      raise Exception.Create('The AHNUeber test did not restore date formatting.');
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
