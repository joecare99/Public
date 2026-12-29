unit tst_AHW52_CredentialStoreTests;

{$mode objfpc}{$H+}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52CredentialStore = class(TTestCase)
  published
    procedure ConfirmedPasswordIsSavedAndBuffersAreCleared;
    procedure EmptyOrMismatchedPasswordsAreNotSaved;
    procedure StoreFailureClearsBuffers;
    procedure DialogMasksAndClearsInputs;
    procedure DialogSavesInBackground;
    procedure ModalDialogCompletesBackgroundSave;
    procedure DialogWaitsForAnActiveSave;
    {$IFDEF WINDOWS}
    procedure WindowsCredentialRoundTripsInIsolatedTarget;
    {$ENDIF}
    {$IFDEF LINUX}
    procedure SecretServiceRoundTripsInIsolatedSession;
    procedure SecretServicePersistsAcrossDaemonRestarts;
    procedure MissingSecretServiceFailsExplicitly;
    {$ENDIF}
  end;

implementation

uses
  Classes, SysUtils, SyncObjs, Forms, Controls, ExtCtrls, AHW52CredentialStore,
  AHW52CredentialSetupDialog
  {$IFDEF WINDOWS}, Windows{$ENDIF};
{$WARN 5024 OFF}

type
  TRecordingStore = class(TInterfacedObject, IAHW52CredentialStore)
  public
    Saved: TBytes;
    SaveCount: Integer;
    FailSave: Boolean;
    destructor Destroy; override;
    procedure SavePassword(const Password: TBytes); virtual;
    function LoadPassword(out Password: TBytes): Boolean;
    procedure DeletePassword;
  end;

  TBlockingStore = class(TRecordingStore)
  public
    Entered, ReleaseSave: TEvent;
    constructor Create;
    destructor Destroy; override;
    procedure SavePassword(const Password: TBytes); override;
  end;

  TModalSaveDriver = class
  public
    Dialog: TCredentialSetupDialog;
    Deadline: QWord;
    Started, TimedOut: Boolean;
    procedure Tick(Sender: TObject);
  end;

function BytesOf(const Value: string): TBytes;
begin
  Result := nil;
  SetLength(Result, Length(Value));
  if Value <> '' then
    Move(Value[1], Result[0], Length(Value));
end;

function BytesEqual(const Left, Right: TBytes): Boolean;
begin
  Result := Length(Left) = Length(Right);
  if Result and (Length(Left) > 0) then
    Result := CompareMem(@Left[0], @Right[0], Length(Left));
end;

function BytesCleared(const Value: TBytes): Boolean;
var
  Index: SizeInt;
begin
  Result := True;
  for Index := 0 to High(Value) do
    if Value[Index] <> 0 then
      Exit(False);
end;

destructor TRecordingStore.Destroy;
begin
  ClearCredentialBytes(Saved);
  inherited Destroy;
end;

procedure TRecordingStore.SavePassword(const Password: TBytes);
begin
  Inc(SaveCount);
  if FailSave then
    raise EAHW52CredentialStore.Create('Synthetic store failure.');
  ClearCredentialBytes(Saved);
  Saved := Copy(Password, 0, Length(Password));
end;

function TRecordingStore.LoadPassword(out Password: TBytes): Boolean;
begin
  Password := Copy(Saved, 0, Length(Saved));
  Result := Length(Password) > 0;
end;

procedure TRecordingStore.DeletePassword;
begin
  ClearCredentialBytes(Saved);
end;

constructor TBlockingStore.Create;
begin
  inherited Create;
  Entered := TEvent.Create(nil, True, False, '');
  ReleaseSave := TEvent.Create(nil, True, False, '');
end;

destructor TBlockingStore.Destroy;
begin
  ReleaseSave.Free;
  Entered.Free;
  inherited Destroy;
end;

procedure TBlockingStore.SavePassword(const Password: TBytes);
begin
  Entered.SetEvent;
  if ReleaseSave.WaitFor(5000) <> wrSignaled then
    raise EAHW52CredentialStore.Create('Synthetic save timed out.');
  inherited SavePassword(Password);
end;

procedure TModalSaveDriver.Tick(Sender: TObject);
begin
  if not Started then
  begin
    Started := True;
    Dialog.PasswordEdit.Text := 'synthetic-'#$C3#$A4'-'#$F0#$9F#$98#$80;
    Dialog.ConfirmationEdit.Text := 'synthetic-'#$C3#$A4'-'#$F0#$9F#$98#$80;
    Dialog.SaveButton.Click;
  end
  else if GetTickCount64 >= Deadline then
  begin
    TimedOut := True;
    CheckSynchronize(0);
    if Dialog.CloseQuery then
      Dialog.ModalResult := mrCancel;
  end;
end;

procedure TTestAHW52CredentialStore.
  ConfirmedPasswordIsSavedAndBuffersAreCleared;
var
  Recording: TRecordingStore;
  Store: IAHW52CredentialStore;
  Password, Confirmation, PasswordAlias, ConfirmationAlias, Expected: TBytes;
begin
  Recording := TRecordingStore.Create;
  Store := Recording;
  Password := BytesOf('synthetic-password');
  Confirmation := BytesOf('synthetic-password');
  Expected := BytesOf('synthetic-password');
  PasswordAlias := Password;
  ConfirmationAlias := Confirmation;
  try
    AssertEquals(Ord(psSaved),
      Ord(SaveConfirmedPassword(Store, Password, Confirmation)));
    AssertEquals(1, Recording.SaveCount);
    AssertTrue(BytesEqual(Expected, Recording.Saved));
    AssertEquals(0, Length(Password));
    AssertEquals(0, Length(Confirmation));
    AssertTrue(BytesCleared(PasswordAlias));
    AssertTrue(BytesCleared(ConfirmationAlias));
  finally
    ClearCredentialBytes(Expected);
    ClearCredentialBytes(PasswordAlias);
    ClearCredentialBytes(ConfirmationAlias);
    Store := nil;
  end;
end;

procedure TTestAHW52CredentialStore.EmptyOrMismatchedPasswordsAreNotSaved;
var
  Recording: TRecordingStore;
  Store: IAHW52CredentialStore;
  Password, Confirmation, PasswordAlias, ConfirmationAlias: TBytes;
begin
  Recording := TRecordingStore.Create;
  Store := Recording;
  try
    Password := BytesOf('synthetic-first');
    Confirmation := BytesOf('synthetic-other');
    PasswordAlias := Password;
    ConfirmationAlias := Confirmation;
    AssertEquals(Ord(psMismatch),
      Ord(SaveConfirmedPassword(Store, Password, Confirmation)));
    AssertEquals(0, Recording.SaveCount);
    AssertTrue(BytesCleared(PasswordAlias));
    AssertTrue(BytesCleared(ConfirmationAlias));
    ClearCredentialBytes(PasswordAlias);
    ClearCredentialBytes(ConfirmationAlias);
    Confirmation := BytesOf('synthetic-confirmation');
    ConfirmationAlias := Confirmation;
    AssertEquals(Ord(psEmpty),
      Ord(SaveConfirmedPassword(Store, Password, Confirmation)));
    AssertEquals(0, Recording.SaveCount);
    AssertTrue(BytesCleared(ConfirmationAlias));
  finally
    ClearCredentialBytes(Password);
    ClearCredentialBytes(Confirmation);
    ClearCredentialBytes(PasswordAlias);
    ClearCredentialBytes(ConfirmationAlias);
    Store := nil;
  end;
end;

procedure TTestAHW52CredentialStore.StoreFailureClearsBuffers;
var
  Recording: TRecordingStore;
  Store: IAHW52CredentialStore;
  Password, Confirmation, PasswordAlias, ConfirmationAlias: TBytes;
  Failed: Boolean;
begin
  Recording := TRecordingStore.Create;
  Recording.FailSave := True;
  Store := Recording;
  Password := BytesOf('synthetic-password');
  Confirmation := BytesOf('synthetic-password');
  PasswordAlias := Password;
  ConfirmationAlias := Confirmation;
  try
    Failed := False;
    try
      SaveConfirmedPassword(Store, Password, Confirmation);
    except
      on E: EAHW52CredentialStore do
        Failed := True;
    end;
    AssertTrue(Failed);
    AssertTrue(BytesCleared(PasswordAlias));
    AssertTrue(BytesCleared(ConfirmationAlias));
  finally
    ClearCredentialBytes(PasswordAlias);
    ClearCredentialBytes(ConfirmationAlias);
    Store := nil;
  end;
end;

procedure TTestAHW52CredentialStore.DialogMasksAndClearsInputs;
var
  Store: IAHW52CredentialStore;
  Dialog: TCredentialSetupDialog;
begin
  Application.Initialize;
  Store := TRecordingStore.Create;
  Dialog := TCredentialSetupDialog.CreateForStore(nil, Store);
  try
    AssertTrue(Dialog.PasswordEdit.PasswordChar <> #0);
    AssertTrue(Dialog.ConfirmationEdit.PasswordChar <> #0);
    Dialog.Show;
    Dialog.PasswordEdit.Text := 'synthetic-password';
    Dialog.ConfirmationEdit.Text := 'synthetic-password';
    Dialog.Hide;
    AssertEquals('', Dialog.PasswordEdit.Text);
    AssertEquals('', Dialog.ConfirmationEdit.Text);
  finally
    Dialog.Free;
    Store := nil;
  end;
end;

procedure TTestAHW52CredentialStore.DialogSavesInBackground;
var
  Recording: TRecordingStore;
  Store: IAHW52CredentialStore;
  Dialog: TCredentialSetupDialog;
  Deadline: QWord;
  Expected: TBytes;
begin
  Application.Initialize;
  Recording := TRecordingStore.Create;
  Store := Recording;
  Dialog := TCredentialSetupDialog.CreateForStore(nil, Store);
  Expected := BytesOf('synthetic-'#$C3#$A4'-'#$F0#$9F#$98#$80);
  try
    Dialog.Show;
    Dialog.PasswordEdit.Text := 'synthetic-'#$C3#$A4'-'#$F0#$9F#$98#$80;
    Dialog.ConfirmationEdit.Text := 'synthetic-'#$C3#$A4'-'#$F0#$9F#$98#$80;
    Dialog.SaveButton.Click;
    Deadline := GetTickCount64 + 5000;
    while (Dialog.ModalResult <> mrOK) and (GetTickCount64 < Deadline) do
    begin
      Application.ProcessMessages;
      CheckSynchronize(10);
      Sleep(1);
    end;
    AssertEquals(Ord(mrOK), Ord(Dialog.ModalResult));
    AssertEquals(1, Recording.SaveCount);
    AssertTrue(BytesEqual(Expected, Recording.Saved));
    AssertEquals('', Dialog.PasswordEdit.Text);
    AssertEquals('', Dialog.ConfirmationEdit.Text);
  finally
    ClearCredentialBytes(Expected);
    Dialog.Free;
    Store := nil;
  end;
end;

procedure TTestAHW52CredentialStore.ModalDialogCompletesBackgroundSave;
var
  Recording: TRecordingStore;
  Store: IAHW52CredentialStore;
  Dialog: TCredentialSetupDialog;
  Driver: TModalSaveDriver;
  Timer: TTimer;
  Expected: TBytes;
  DialogResult: Integer;
begin
  Application.Initialize;
  Recording := TRecordingStore.Create;
  Store := Recording;
  Dialog := TCredentialSetupDialog.CreateForStore(nil, Store);
  Driver := TModalSaveDriver.Create;
  Timer := TTimer.Create(nil);
  Expected := BytesOf('synthetic-'#$C3#$A4'-'#$F0#$9F#$98#$80);
  try
    Driver.Dialog := Dialog;
    Driver.Deadline := GetTickCount64 + 5000;
    Timer.Enabled := False;
    Timer.Interval := 10;
    Timer.OnTimer := @Driver.Tick;
    Timer.Enabled := True;
    DialogResult := Dialog.ShowModal;
    AssertFalse('The modal save must finish without a timeout.', Driver.TimedOut);
    AssertEquals(Ord(mrOK), DialogResult);
    AssertEquals(1, Recording.SaveCount);
    AssertTrue(BytesEqual(Expected, Recording.Saved));
    AssertEquals('', Dialog.PasswordEdit.Text);
    AssertEquals('', Dialog.ConfirmationEdit.Text);
  finally
    Timer.Enabled := False;
    Timer.Free;
    Driver.Free;
    ClearCredentialBytes(Expected);
    Dialog.Free;
    Store := nil;
  end;
end;

procedure TTestAHW52CredentialStore.DialogWaitsForAnActiveSave;
var
  Blocking: TBlockingStore;
  Store: IAHW52CredentialStore;
  Dialog: TCredentialSetupDialog;
  Deadline: QWord;
begin
  Application.Initialize;
  Blocking := TBlockingStore.Create;
  Store := Blocking;
  Dialog := TCredentialSetupDialog.CreateForStore(nil, Store);
  try
    Dialog.Show;
    Dialog.PasswordEdit.Text := 'synthetic-password';
    Dialog.ConfirmationEdit.Text := 'synthetic-password';
    Dialog.SaveButton.Click;
    AssertEquals(Ord(wrSignaled), Ord(Blocking.Entered.WaitFor(5000)));
    AssertFalse(Dialog.CloseQuery);
    AssertFalse(Dialog.SaveButton.Enabled);
  finally
    Blocking.ReleaseSave.SetEvent;
    Deadline := GetTickCount64 + 5000;
    while (Dialog.ModalResult <> mrOK) and (GetTickCount64 < Deadline) do
    begin
      Application.ProcessMessages;
      CheckSynchronize(10);
      Sleep(1);
    end;
    Dialog.Free;
    Store := nil;
  end;
  AssertTrue('The background save must finish.', GetTickCount64 < Deadline);
end;

{$IFDEF WINDOWS}
type
  PTestCredentialW = ^TTestCredentialW;
  TTestCredentialW = record
    Flags, CredentialType: DWORD;
    TargetName, Comment: PWideChar;
    LastWritten: TFileTime;
    CredentialBlobSize: DWORD;
    CredentialBlob: PByte;
    Persist, AttributeCount: DWORD;
    Attributes: Pointer;
    TargetAlias, UserName: PWideChar;
  end;

function CredReadW(TargetName: PWideChar; CredentialType, Flags: DWORD;
  out Credential: PTestCredentialW): BOOL;
  stdcall; external 'Advapi32.dll' name 'CredReadW';
procedure CredFree(Buffer: Pointer);
  stdcall; external 'Advapi32.dll' name 'CredFree';

procedure TTestAHW52CredentialStore.
  WindowsCredentialRoundTripsInIsolatedTarget;
var
  Guid: TGUID;
  Target, ExpectedWide: UnicodeString;
  Store: IAHW52CredentialStore;
  Password, Loaded, Empty: TBytes;
  Credential: PTestCredentialW;
  Created, Rejected: Boolean;
begin
  AssertEquals(0, CreateGUID(Guid));
  Target := UnicodeString('AhnWin52Tests/' + GUIDToString(Guid));
  Store := CreateWindowsCredentialStore(Target);
  Password := BytesOf('synthetic-'#$C3#$A4'-'#$F0#$9F#$98#$80);
  ExpectedWide := UTF8Decode('synthetic-'#$C3#$A4'-'#$F0#$9F#$98#$80);
  Loaded := nil;
  Created := False;
  try
    AssertFalse(Store.LoadPassword(Loaded));
    Store.SavePassword(Password);
    Created := True;
    Credential := nil;
    AssertTrue(CredReadW(PWideChar(Target), 1, 0, Credential));
    try
      AssertEquals(Length(ExpectedWide) * SizeOf(WideChar),
        Integer(Credential^.CredentialBlobSize));
      AssertTrue(CompareMem(@ExpectedWide[1], Credential^.CredentialBlob,
        Credential^.CredentialBlobSize));
    finally
      if Credential^.CredentialBlob <> nil then
        FillChar(Credential^.CredentialBlob^, Credential^.CredentialBlobSize, 0);
      CredFree(Credential);
    end;
    AssertTrue(Store.LoadPassword(Loaded));
    AssertTrue(BytesEqual(Password, Loaded));
    ClearCredentialBytes(Loaded);
    Empty := nil;
    Rejected := False;
    try
      Store.SavePassword(Empty);
    except
      on E: EAHW52CredentialStore do
        Rejected := True;
    end;
    AssertTrue(Rejected);
    AssertTrue(Store.LoadPassword(Loaded));
    AssertTrue(BytesEqual(Password, Loaded));
    Store.DeletePassword;
    Created := False;
    ClearCredentialBytes(Loaded);
    AssertFalse(Store.LoadPassword(Loaded));
  finally
    if Created then
      Store.DeletePassword;
    ClearCredentialBytes(Password);
    ClearCredentialBytes(Loaded);
    Store := nil;
  end;
end;
{$ENDIF}

{$IFDEF LINUX}
procedure TTestAHW52CredentialStore.
  SecretServiceRoundTripsInIsolatedSession;
var
  Guid: TGUID;
  Store: IAHW52CredentialStore;
  Password, Loaded: TBytes;
  Created: Boolean;
begin
  if GetEnvironmentVariable('AHNWIN52_TEST_SECRET_SERVICE') <> 'isolated' then
  begin
    Ignore('Requires a private test-only Secret Service session.');
    Exit;
  end;
  AssertEquals(0, CreateGUID(Guid));
  Store := CreateSecretServiceCredentialStore(
    UTF8String('AhnWin52Tests/' + GUIDToString(Guid)));
  Password := BytesOf('synthetic-'#$C3#$A4'-'#$F0#$9F#$98#$80);
  Loaded := nil;
  Created := False;
  try
    AssertFalse(Store.LoadPassword(Loaded));
    Store.SavePassword(Password);
    Created := True;
    AssertTrue(Store.LoadPassword(Loaded));
    AssertTrue(BytesEqual(Password, Loaded));
    Store.DeletePassword;
    Created := False;
    ClearCredentialBytes(Loaded);
    AssertFalse(Store.LoadPassword(Loaded));
  finally
    if Created then
      Store.DeletePassword;
    ClearCredentialBytes(Password);
    ClearCredentialBytes(Loaded);
    Store := nil;
  end;
end;

procedure TTestAHW52CredentialStore.SecretServicePersistsAcrossDaemonRestarts;
var
  Phase: string;
  Store: IAHW52CredentialStore;
  Password, Loaded: TBytes;
begin
  if GetEnvironmentVariable('AHNWIN52_TEST_SECRET_SERVICE') <> 'isolated' then
  begin
    Ignore('Requires a private persistent Secret Service session.');
    Exit;
  end;
  Phase := GetEnvironmentVariable('AHNWIN52_TEST_SECRET_PHASE');
  if (Phase <> 'write') and (Phase <> 'read') then
  begin
    Ignore('Requires write and read phases in separate daemon sessions.');
    Exit;
  end;
  Store := CreateSecretServiceCredentialStore(
    'AhnWin52Tests/persistent-credential');
  Password := BytesOf('synthetic-persistence-'#$C3#$A4);
  Loaded := nil;
  try
    if Phase = 'write' then
    begin
      AssertFalse(Store.LoadPassword(Loaded));
      Store.SavePassword(Password);
    end
    else
    begin
      AssertTrue(Store.LoadPassword(Loaded));
      AssertTrue(BytesEqual(Password, Loaded));
      Store.DeletePassword;
      ClearCredentialBytes(Loaded);
      AssertFalse(Store.LoadPassword(Loaded));
    end;
  finally
    ClearCredentialBytes(Password);
    ClearCredentialBytes(Loaded);
    Store := nil;
  end;
end;

procedure TTestAHW52CredentialStore.MissingSecretServiceFailsExplicitly;
var
  Store: IAHW52CredentialStore;
  Password: TBytes;
  Rejected: Boolean;
begin
  if GetEnvironmentVariable('AHNWIN52_TEST_SECRET_SERVICE') <> 'missing' then
  begin
    Ignore('Requires a private D-Bus session without a Secret Service.');
    Exit;
  end;
  Store := CreateSecretServiceCredentialStore('AhnWin52Tests/missing-service');
  Password := BytesOf('synthetic-password');
  try
    Rejected := False;
    try
      Store.SavePassword(Password);
    except
      on E: EAHW52CredentialStore do
        Rejected := True;
    end;
    AssertTrue(Rejected);
  finally
    ClearCredentialBytes(Password);
    Store := nil;
  end;
end;
{$ENDIF}

initialization
  RegisterTest(TTestAHW52CredentialStore);

end.
