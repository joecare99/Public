unit DBParadoxFamilyLock;

{$mode objfpc}{$H+}

interface

uses
  SysUtils
  {$IFDEF MSWINDOWS}
  , Windows
  {$ELSE}
  , BaseUnix, Unix
  {$ENDIF};

type
  EDBParadoxFamilyLockError = class(Exception);

  TDBParadoxFamilyLock = class
  private
    FLockPath: string;
    FLocked: Boolean;
    {$IFDEF MSWINDOWS}
    FHandle: THandle;
    {$ELSE}
    FFileDescriptor: cint;
    {$ENDIF}
    procedure Release;
  public
    constructor Create(const ATableFileName: string;
      AReadOnlyExisting: Boolean = False);
    destructor Destroy; override;
    property LockPath: string read FLockPath;
    property Locked: Boolean read FLocked;
  end;

implementation

constructor TDBParadoxFamilyLock.Create(const ATableFileName: string;
  AReadOnlyExisting: Boolean);
var
  ErrorCode: Integer;
  {$IFDEF MSWINDOWS}
  WideLockPath: UnicodeString;
  {$ELSE}
  OpenFlags, LockFlags: cint;
  {$ENDIF}
begin
  inherited Create;
  if Trim(ATableFileName) = '' then
    raise EDBParadoxFamilyLockError.Create(
      'A table file name is required to acquire a family lock.');

  FLockPath := ExpandFileName(ATableFileName) + '.dbparadox.lock';
  if AReadOnlyExisting and DirectoryExists(FLockPath) then
    raise EDBParadoxFamilyLockError.CreateFmt(
      'The DBParadox family lock path is a directory: "%s".', [FLockPath]);
  {$IFDEF MSWINDOWS}
  WideLockPath := UnicodeString(FLockPath);
  if AReadOnlyExisting then
    FHandle := CreateFileW(PWideChar(WideLockPath), GENERIC_READ, FILE_SHARE_READ,
      nil, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0)
  else
    FHandle := CreateFileW(PWideChar(WideLockPath),
      GENERIC_READ or GENERIC_WRITE, 0, nil, OPEN_ALWAYS,
      FILE_ATTRIBUTE_NORMAL, 0);
  if FHandle = THandle(-1) then
  begin
    ErrorCode := GetLastError;
    if AReadOnlyExisting and (ErrorCode = ERROR_FILE_NOT_FOUND) then
      Exit;
    raise EDBParadoxFamilyLockError.CreateFmt(
      'Cannot acquire the DBParadox family lock "%s" (%d: %s).',
      [FLockPath, ErrorCode, SysErrorMessage(ErrorCode)]);
  end;
  {$ELSE}
  if AReadOnlyExisting then
  begin
    OpenFlags := O_RDONLY;
    LockFlags := LOCK_SH;
  end
  else
  begin
    OpenFlags := O_RDWR or O_CREAT;
    LockFlags := LOCK_EX;
  end;
  FFileDescriptor := fpOpen(PChar(FLockPath), OpenFlags, &600);
  if FFileDescriptor < 0 then
  begin
    ErrorCode := GetLastOSError;
    if AReadOnlyExisting and (ErrorCode = ESysENOENT) then
      Exit;
    raise EDBParadoxFamilyLockError.CreateFmt(
      'Cannot open the DBParadox family lock "%s" (%d: %s).',
      [FLockPath, ErrorCode, SysErrorMessage(ErrorCode)]);
  end;
  if fpFlock(FFileDescriptor, LockFlags or LOCK_NB) <> 0 then
  begin
    ErrorCode := GetLastOSError;
    fpClose(FFileDescriptor);
    FFileDescriptor := -1;
    raise EDBParadoxFamilyLockError.CreateFmt(
      'Cannot acquire the DBParadox family lock "%s" (%d: %s).',
      [FLockPath, ErrorCode, SysErrorMessage(ErrorCode)]);
  end;
  {$ENDIF}
  FLocked := True;
end;

procedure TDBParadoxFamilyLock.Release;
var
  ErrorCode: Integer;
begin
  if not FLocked then
    Exit;
  {$IFDEF MSWINDOWS}
  if not CloseHandle(FHandle) then
  begin
    ErrorCode := GetLastError;
    raise EDBParadoxFamilyLockError.CreateFmt(
      'Cannot release the DBParadox family lock "%s" (%d: %s).',
      [FLockPath, ErrorCode, SysErrorMessage(ErrorCode)]);
  end;
  {$ELSE}
  if fpClose(FFileDescriptor) <> 0 then
  begin
    ErrorCode := GetLastOSError;
    raise EDBParadoxFamilyLockError.CreateFmt(
      'Cannot release the DBParadox family lock "%s" (%d: %s).',
      [FLockPath, ErrorCode, SysErrorMessage(ErrorCode)]);
  end;
  FFileDescriptor := -1;
  {$ENDIF}
  FLocked := False;
end;

destructor TDBParadoxFamilyLock.Destroy;
begin
  Release;
  inherited Destroy;
end;

end.
