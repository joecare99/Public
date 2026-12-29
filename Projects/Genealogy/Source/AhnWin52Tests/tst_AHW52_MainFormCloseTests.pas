unit tst_AHW52_MainFormCloseTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52MainFormClose = class(TTestCase)
  published
    procedure TestCaseConfirmedCloseSequence;
    procedure TestCaseCancelledCloseSequence;
    procedure TestCaseActionFailureStopsSequence;
    procedure SaveFailureStopsBeforeExitConfirmation;
    procedure BackupFailureStopsBeforeDatasetCloseAndTermination;
    procedure TestCaseCaptionConfigurationFile;
    procedure ClosePreservesUnownedWorkingDirectoryFiles;
    procedure WritesUserCaptionWithoutChangingLegacyConfiguration;
    {$IFDEF UNIX}
    procedure ReadOnlyInstallDirectoryDoesNotReceiveCaptionConfiguration;
    {$ENDIF}
    procedure RejectsUnavailableUserConfigurationDirectory;
    procedure TestCaseNilActionsRejected;
  end;

implementation

uses
  {$IFDEF UNIX}
  BaseUnix,
  {$ENDIF}
  Classes, SysUtils, MainFormCloseBehavior;

{$IFDEF UNIX}
procedure SetUnixMode(const Directory: string; Mode: mode_t);
begin
  if fpchmod(PChar(Directory), Mode) <> 0 then
    RaiseLastOSError;
end;
{$ENDIF}

type
  TRecordingCloseActions = class(TInterfacedObject, IMainFormCloseActions)
  private
    FCalls: TStringList;
    FConfirmed: Boolean;
    FFailAt: string;
    FCleanupDirectory: string;
    procedure RecordCall(const Name: string);
  public
    constructor Create(const Confirmed: Boolean; const FailAt: string = '';
      const CleanupDirectory: string = '');
    destructor Destroy; override;
    procedure ActivateDataPage;
    procedure SaveCurrentPerson;
    // Model the removed legacy cleanup to catch its reintroduction.
    procedure DeleteGeneratedReportFiles;
    function ConfirmApplicationExit: Boolean;
    procedure PostPendingPerson;
    procedure PostPendingMarriage;
    procedure CreateBackupWhenPersonExists;
    procedure CloseApplicationDataSets;
    procedure DeleteAuxiliaryTextFiles;
    procedure WriteCaptionConfiguration;
    procedure ClearCachedPasswords;
    procedure TerminateApplication;
    procedure CancelClose;
    property Calls: TStringList read FCalls;
  end;

constructor TRecordingCloseActions.Create(const Confirmed: Boolean;
  const FailAt: string; const CleanupDirectory: string);
begin
  inherited Create;
  FCalls := TStringList.Create;
  FConfirmed := Confirmed;
  FFailAt := FailAt;
  FCleanupDirectory := CleanupDirectory;
end;

destructor TRecordingCloseActions.Destroy;
begin
  FCalls.Free;
  inherited Destroy;
end;

procedure TRecordingCloseActions.RecordCall(const Name: string);
begin
  FCalls.Add(Name);
  if Name = FFailAt then
    raise Exception.CreateFmt('Injected failure at %s.', [Name]);
end;

procedure TRecordingCloseActions.ActivateDataPage;
begin
  RecordCall('ActivateDataPage');
end;

procedure TRecordingCloseActions.SaveCurrentPerson;
begin
  RecordCall('SaveCurrentPerson');
end;

procedure TRecordingCloseActions.DeleteGeneratedReportFiles;
begin
  RecordCall('DeleteGeneratedReportFiles');
  if FCleanupDirectory <> '' then
    DeleteFile(IncludeTrailingPathDelimiter(FCleanupDirectory) + '_q-existing.txt');
end;

function TRecordingCloseActions.ConfirmApplicationExit: Boolean;
begin
  RecordCall('ConfirmApplicationExit');
  Result := FConfirmed;
end;

procedure TRecordingCloseActions.PostPendingPerson;
begin
  RecordCall('PostPendingPerson');
end;

procedure TRecordingCloseActions.PostPendingMarriage;
begin
  RecordCall('PostPendingMarriage');
end;

procedure TRecordingCloseActions.CreateBackupWhenPersonExists;
begin
  RecordCall('CreateBackupWhenPersonExists');
end;

procedure TRecordingCloseActions.CloseApplicationDataSets;
begin
  RecordCall('CloseApplicationDataSets');
end;

procedure TRecordingCloseActions.DeleteAuxiliaryTextFiles;
begin
  RecordCall('DeleteAuxiliaryTextFiles');
  if FCleanupDirectory <> '' then
  begin
    DeleteFile(IncludeTrailingPathDelimiter(FCleanupDirectory) + 'vorfa.txt');
    DeleteFile(IncludeTrailingPathDelimiter(FCleanupDirectory) + 'kn.txt');
  end;
end;

procedure TRecordingCloseActions.WriteCaptionConfiguration;
begin
  RecordCall('WriteCaptionConfiguration');
end;

procedure TRecordingCloseActions.ClearCachedPasswords;
begin
  RecordCall('ClearCachedPasswords');
end;

procedure TRecordingCloseActions.TerminateApplication;
begin
  RecordCall('TerminateApplication');
end;

procedure TRecordingCloseActions.CancelClose;
begin
  RecordCall('CancelClose');
end;

procedure AssertEqual(const Description: string;
  const Expected, Actual: string);
begin
  if Expected <> Actual then
    raise Exception.CreateFmt('%s: expected "%s", got "%s".',
      [Description, Expected, Actual]);
end;

procedure AssertCallSequence(Actions: TRecordingCloseActions;
  const Expected: array of string);
var
  Index: Integer;
begin
  if Actions.Calls.Count <> Length(Expected) then
    raise Exception.CreateFmt('Expected %d calls, got %d.',
      [Length(Expected), Actions.Calls.Count]);

  for Index := 0 to High(Expected) do
    AssertEqual(Format('Call %d', [Index]), Expected[Index],
      Actions.Calls[Index]);
end;

procedure TestConfirmedCloseSequence;
var
  ActionsObject: TRecordingCloseActions;
  Actions: IMainFormCloseActions;
begin
  ActionsObject := TRecordingCloseActions.Create(True);
  Actions := ActionsObject;
  if not ExecuteMainFormClose(Actions) then
    raise Exception.Create('Confirmed close was rejected.');

  AssertCallSequence(ActionsObject, [
    'ActivateDataPage',
    'SaveCurrentPerson',
    'ConfirmApplicationExit',
    'PostPendingPerson',
    'PostPendingMarriage',
    'CreateBackupWhenPersonExists',
    'CloseApplicationDataSets',
    'WriteCaptionConfiguration',
    'ClearCachedPasswords',
    'TerminateApplication'
  ]);
  Actions := nil;
end;

procedure TestCancelledCloseSequence;
var
  ActionsObject: TRecordingCloseActions;
  Actions: IMainFormCloseActions;
begin
  ActionsObject := TRecordingCloseActions.Create(False);
  Actions := ActionsObject;
  if ExecuteMainFormClose(Actions) then
    raise Exception.Create('Cancelled close was accepted.');

  AssertCallSequence(ActionsObject, [
    'ActivateDataPage',
    'SaveCurrentPerson',
    'ConfirmApplicationExit',
    'CancelClose'
  ]);
  Actions := nil;
end;

procedure TestActionFailureStopsSequence;
var
  ActionsObject: TRecordingCloseActions;
  Actions: IMainFormCloseActions;
  Raised: Boolean;
begin
  ActionsObject := TRecordingCloseActions.Create(True, 'CloseApplicationDataSets');
  Actions := ActionsObject;
  Raised := False;
  try
    ExecuteMainFormClose(Actions);
  except
    on E: Exception do
      Raised := E.Message = 'Injected failure at CloseApplicationDataSets.';
  end;

  if not Raised then
    raise Exception.Create('Close action failure was not propagated.');
  AssertCallSequence(ActionsObject, [
    'ActivateDataPage',
    'SaveCurrentPerson',
    'ConfirmApplicationExit',
    'PostPendingPerson',
    'PostPendingMarriage',
    'CreateBackupWhenPersonExists',
    'CloseApplicationDataSets'
  ]);
  Actions := nil;
end;

procedure TestCaptionConfigurationFile;
var
  FileName: string;
  InputStream: TFileStream;
  CaptionRecord: string[50];
  Buffer: array[0..50] of Byte;
  ReadCount: Integer;
  Index: Integer;
  ExpectedByte: Byte;
begin
  FileName := GetTempFileName(GetTempDir(False), 'AFC');
  try
    WriteMainFormCaptionConfiguration(FileName, 'AHNENWIN 5.1');
    InputStream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try
      if InputStream.Size <> 51 then
        raise Exception.CreateFmt('Expected 51 config bytes, got %d.',
          [InputStream.Size]);
      Buffer[0] := 0;
      ReadCount := InputStream.Read(Buffer, SizeOf(Buffer));
      if ReadCount <> SizeOf(Buffer) then
        raise Exception.CreateFmt('Expected 51 read bytes, got %d.', [ReadCount]);
    finally
      InputStream.Free;
    end;

    CaptionRecord := 'AHNENWIN 5.1';
    AssertEqual('ShortString length byte', IntToStr(Length(CaptionRecord)),
      IntToStr(Buffer[0]));
    for Index := 1 to High(Buffer) do
    begin
      ExpectedByte := 0;
      if Index <= Length(CaptionRecord) then
        ExpectedByte := Ord(CaptionRecord[Index]);
      if Buffer[Index] <> ExpectedByte then
        raise Exception.CreateFmt('Caption config byte %d does not match.',
          [Index]);
    end;

    WriteMainFormCaptionConfiguration(FileName, StringOfChar('X', 60));
    InputStream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try
      if InputStream.Size <> 51 then
        raise Exception.CreateFmt('Expected 51 truncated config bytes, got %d.',
          [InputStream.Size]);
      ReadCount := InputStream.Read(Buffer, SizeOf(Buffer));
      if (ReadCount <> SizeOf(Buffer)) or (Buffer[0] <> 50) then
        raise Exception.Create('Long caption was not truncated to 50 bytes.');
      for Index := 1 to High(Buffer) do
        if Buffer[Index] <> Ord('X') then
          raise Exception.CreateFmt('Truncated caption byte %d is incorrect.',
            [Index]);
    finally
      InputStream.Free;
    end;
  finally
    if FileExists(FileName) and not DeleteFile(FileName) then
      raise Exception.CreateFmt('Could not remove test file "%s".', [FileName]);
  end;
end;

procedure TTestAHW52MainFormClose.TestCaseConfirmedCloseSequence;
begin
    TestConfirmedCloseSequence;
end;

procedure TTestAHW52MainFormClose.TestCaseCancelledCloseSequence;
begin
    TestCancelledCloseSequence;
end;

procedure TTestAHW52MainFormClose.TestCaseActionFailureStopsSequence;
begin
    TestActionFailureStopsSequence;
end;

procedure TTestAHW52MainFormClose.SaveFailureStopsBeforeExitConfirmation;
var
  ActionsObject: TRecordingCloseActions;
  Actions: IMainFormCloseActions;
  Raised: Boolean;
begin
  ActionsObject := TRecordingCloseActions.Create(True, 'SaveCurrentPerson');
  Actions := ActionsObject;
  Raised := False;
  try
    ExecuteMainFormClose(Actions);
  except
    on E: Exception do
      Raised := E.Message = 'Injected failure at SaveCurrentPerson.';
  end;
  AssertTrue('Save failure must propagate.', Raised);
  AssertCallSequence(ActionsObject, ['ActivateDataPage', 'SaveCurrentPerson']);
end;

procedure TTestAHW52MainFormClose.BackupFailureStopsBeforeDatasetCloseAndTermination;
var
  ActionsObject: TRecordingCloseActions;
  Actions: IMainFormCloseActions;
  Raised: Boolean;
begin
  ActionsObject := TRecordingCloseActions.Create(True,
    'CreateBackupWhenPersonExists');
  Actions := ActionsObject;
  Raised := False;
  try
    ExecuteMainFormClose(Actions);
  except
    on E: Exception do
      Raised := E.Message = 'Injected failure at CreateBackupWhenPersonExists.';
  end;
  AssertTrue('Backup failure must propagate.', Raised);
  AssertCallSequence(ActionsObject, [
    'ActivateDataPage', 'SaveCurrentPerson', 'ConfirmApplicationExit',
    'PostPendingPerson', 'PostPendingMarriage', 'CreateBackupWhenPersonExists'
  ]);
end;

procedure TTestAHW52MainFormClose.TestCaseCaptionConfigurationFile;
begin
    TestCaptionConfigurationFile;
end;

procedure TTestAHW52MainFormClose.ClosePreservesUnownedWorkingDirectoryFiles;
const
  FixtureNames: array[0..2] of string = (
    '_q-existing.txt', 'vorfa.txt', 'kn.txt');
var
  Id: TGUID;
  RootDirectory, PreviousDirectory, FileName: string;
  Text: TStringList;
  Actions: IMainFormCloseActions;
  Confirmed: Boolean;
  Index: Integer;
begin
  AssertEquals(0, CreateGUID(Id));
  RootDirectory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-close-' + GUIDToString(Id);
  AssertTrue(CreateDir(RootDirectory));
  PreviousDirectory := GetCurrentDir;
  Text := TStringList.Create;
  try
    for Index := 0 to High(FixtureNames) do
    begin
      Text.Text := 'unowned fixture ' + IntToStr(Index);
      Text.SaveToFile(IncludeTrailingPathDelimiter(RootDirectory) +
        FixtureNames[Index]);
    end;
    AssertTrue(SetCurrentDir(RootDirectory));
    for Confirmed := False to True do
    begin
      Actions := TRecordingCloseActions.Create(Confirmed, '', RootDirectory);
      try
        AssertEquals(Confirmed, ExecuteMainFormClose(Actions));
      finally
        Actions := nil;
      end;
      for Index := 0 to High(FixtureNames) do
      begin
        FileName := IncludeTrailingPathDelimiter(RootDirectory) +
          FixtureNames[Index];
        AssertTrue('Unowned file must remain: ' + FixtureNames[Index],
          FileExists(FileName));
        Text.LoadFromFile(FileName);
        AssertEquals('unowned fixture ' + IntToStr(Index), Trim(Text.Text));
      end;
    end;
  finally
    SetCurrentDir(PreviousDirectory);
    Text.Free;
    for Index := 0 to High(FixtureNames) do
      DeleteFile(IncludeTrailingPathDelimiter(RootDirectory) +
        FixtureNames[Index]);
    RemoveDir(RootDirectory);
  end;
end;

procedure TTestAHW52MainFormClose.
  WritesUserCaptionWithoutChangingLegacyConfiguration;
var
  Id: TGUID;
  RootDirectory, ConfigDirectory, LegacyFile, ConfigFile,
    PreviousDirectory: string;
  Text: TStringList;
  Input: TFileStream;
  CaptionRecord: string[50];
begin
  AssertEquals(0, CreateGUID(Id));
  RootDirectory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-config-' + GUIDToString(Id);
  AssertTrue(CreateDir(RootDirectory));
  ConfigDirectory := IncludeTrailingPathDelimiter(RootDirectory) + 'user config';
  LegacyFile := IncludeTrailingPathDelimiter(RootDirectory) + 'par.cfg';
  ConfigFile := IncludeTrailingPathDelimiter(ConfigDirectory) + 'par2.cfg';
  PreviousDirectory := GetCurrentDir;
  Text := TStringList.Create;
  try
    Text.Text := 'legacy configuration';
    Text.SaveToFile(LegacyFile);
    AssertTrue(SetCurrentDir(RootDirectory));
    AssertFalse(SameFileName(
      ExcludeTrailingPathDelimiter(MainFormUserConfigDirectory),
      ExcludeTrailingPathDelimiter(ExtractFilePath(ExpandFileName(ParamStr(0))))));
    WriteMainFormUserCaptionConfiguration(ConfigDirectory, 'Synthetic caption');
    AssertFalse(FileExists(IncludeTrailingPathDelimiter(RootDirectory) +
      'par2.cfg'));
    Text.LoadFromFile(LegacyFile);
    AssertEquals('legacy configuration', Trim(Text.Text));
    Input := TFileStream.Create(ConfigFile, fmOpenRead or fmShareDenyNone);
    try
      AssertEquals(Int64(SizeOf(CaptionRecord)), Input.Size);
      CaptionRecord := '';
      Input.ReadBuffer(CaptionRecord[0], SizeOf(CaptionRecord));
      AssertEquals('Synthetic caption', string(CaptionRecord));
    finally
      Input.Free;
    end;
  finally
    SetCurrentDir(PreviousDirectory);
    Text.Free;
    if FileExists(ConfigFile) then
      DeleteFile(ConfigFile);
    if DirectoryExists(ConfigDirectory) then
      RemoveDir(ConfigDirectory);
    if FileExists(LegacyFile) then
      DeleteFile(LegacyFile);
    RemoveDir(RootDirectory);
  end;
end;

{$IFDEF UNIX}
procedure TTestAHW52MainFormClose.
  ReadOnlyInstallDirectoryDoesNotReceiveCaptionConfiguration;
var
  Id: TGUID;
  InstallDirectory, UserDirectory, ConfigDirectory, ConfigFile, WriteProbe,
    PreviousDirectory: string;
  Handle: cint;
begin
  if fpgetuid = 0 then
    Ignore('Requires an unprivileged user to verify installation write denial.');
  AssertEquals(0, CreateGUID(Id));
  InstallDirectory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-install-ro-' + GUIDToString(Id);
  UserDirectory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-user-config-' + GUIDToString(Id);
  ConfigDirectory := IncludeTrailingPathDelimiter(UserDirectory) + 'config';
  ConfigFile := IncludeTrailingPathDelimiter(ConfigDirectory) + 'par2.cfg';
  WriteProbe := IncludeTrailingPathDelimiter(InstallDirectory) + 'write-probe';
  AssertTrue(CreateDir(InstallDirectory));
  AssertTrue(CreateDir(UserDirectory));
  PreviousDirectory := GetCurrentDir;
  try
    AssertTrue(SetCurrentDir(InstallDirectory));
    SetUnixMode(InstallDirectory, &0555);
    Handle := fpOpen(PChar(WriteProbe), O_WRONLY or O_CREAT or O_EXCL, &0600);
    if Handle >= 0 then
    begin
      fpClose(Handle);
      DeleteFile(WriteProbe);
      Fail('The installation directory must reject file creation.');
    end;
    AssertFalse(FileExists(WriteProbe));

    WriteMainFormUserCaptionConfiguration(ConfigDirectory, 'Synthetic caption');
    AssertTrue(FileExists(ConfigFile));
    AssertFalse(FileExists(
      IncludeTrailingPathDelimiter(InstallDirectory) + 'par2.cfg'));
  finally
    SetCurrentDir(PreviousDirectory);
    SetUnixMode(InstallDirectory, &0755);
    if FileExists(ConfigFile) then
      DeleteFile(ConfigFile);
    if DirectoryExists(ConfigDirectory) then
      RemoveDir(ConfigDirectory);
    RemoveDir(UserDirectory);
    RemoveDir(InstallDirectory);
  end;
end;
{$ENDIF}

procedure TTestAHW52MainFormClose.
  RejectsUnavailableUserConfigurationDirectory;
var
  ParentFile: string;
  Stream: TFileStream;
  Rejected: Boolean;
begin
  ParentFile := GetTempFileName(GetTempDir(False), 'AFC');
  Stream := TFileStream.Create(ParentFile, fmCreate);
  Stream.Free;
  try
    Rejected := False;
    try
      WriteMainFormUserCaptionConfiguration(
        IncludeTrailingPathDelimiter(ParentFile) + 'child', 'Synthetic');
    except
      on E: Exception do
        Rejected := True;
    end;
    AssertTrue('An unavailable config directory must fail.', Rejected);
    Stream := TFileStream.Create(ParentFile, fmOpenRead or fmShareDenyNone);
    try
      AssertEquals(Int64(0), Stream.Size);
    finally
      Stream.Free;
    end;
  finally
    DeleteFile(ParentFile);
  end;
end;

procedure TTestAHW52MainFormClose.TestCaseNilActionsRejected;
var
  rejected: Boolean;
begin
  rejected := False;
  try
    ExecuteMainFormClose(nil);
  except
    on E: EArgumentNilException do
      rejected := True;
  end;
  if not rejected then
    raise Exception.Create('Nil close actions were accepted.');
end;

initialization
  RegisterTest(TTestAHW52MainFormClose);

end.
