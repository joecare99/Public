unit AHW52PicturesFrameTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  AHNBilderGalerie, ExtCtrls, StdCtrls, fpcunit, testregistry;

type
  TTestAHW52PicturesFrame = class(TTestCase)
  published
    procedure TestMainFormStreamsPicturesFrameAndPreservesLayout;
    procedure TestReadOnlyPlaceholderHidesAndClearsAllSlots;
    procedure TestConfiguredPicturesLoadOnlyForRequestedPerson;
    procedure TestConfiguredPictureReaderRefusesSymlinkFiles;
    procedure TestSyntheticJPEGHeaderAndDecodeBounds;
    procedure TestSyntheticAnchoredImageHandles;
    procedure TestSyntheticImageSymlinksAreRefused;
    procedure TestSyntheticImageHardlinkOutsideTenant;
    procedure TestSyntheticImageRootParentSymlink;
    procedure TestSyntheticImageDirectoryPermissionDenied;
    procedure TestSyntheticJPEGIsolatedProcess;
    procedure TestPictureWriteRepositoryAddsAndArchives;
    procedure TestPictureWriteRepositoryConvertsBmpAndProtectsOriginals;
    procedure TestPictureWriteRepositoryImportsDirectorySafely;
    procedure TestPictureWriteRepositoryArchivesAllPictures;
  end;

implementation

uses
  Classes, SysUtils, Process, FPImage, FPReadJPEG, FPWriteJPEG,
  FPWriteBMP,
  {$ifdef windows}Windows,{$endif}
  {$ifdef linux}BaseUnix,{$endif}
  Forms, AHNHauptfenster, AHW52PictureGalleryContracts,
  AHW52PictureGalleryRepository, AHW52PicturesViewModel;

{$ifdef windows}
{$packrecords c}
type
  TTestUnicodeString = record
    Len, MaxLen: Word;
    Buffer: PWideChar;
  end;
  TTestObjectAttributes = record
    Len: LongWord;
    Root: THandle;
    Name: ^TTestUnicodeString;
    Attributes: LongWord;
    Security, Quality: Pointer;
  end;
  TTestIoStatus = record
    Status: PtrUInt;
    Information: PtrUInt;
  end;
  TTestJobBasicLimit = record
    ProcessTime, JobTime: Int64;
    Flags: LongWord;
    MinWorkingSet, MaxWorkingSet: PtrUInt;
    ActiveProcesses: LongWord;
    Affinity: PtrUInt;
    Priority, Scheduling: LongWord;
  end;
  TTestJobExtendedLimit = record
    Basic: TTestJobBasicLimit;
    IoCounters: array[0..5] of QWord;
    ProcessMemory, JobMemory, PeakProcessMemory, PeakJobMemory: PtrUInt;
  end;
{$packrecords default}

function TestNtOpenFile(out Handle: THandle; Access: LongWord;
  var Attributes: TTestObjectAttributes; var IoStatus: TTestIoStatus;
  Share, Options: LongWord): LongInt; stdcall; external 'ntdll.dll' name 'NtOpenFile';
function TestCreateSymbolicLink(LinkName, TargetName: PWideChar;
  Flags: LongWord): ByteBool; stdcall; external 'kernel32.dll' name 'CreateSymbolicLinkW';
function TestCreateHardLink(LinkName, TargetName: PWideChar;
  Security: Pointer): LongBool; stdcall; external 'kernel32.dll' name 'CreateHardLinkW';
function TestCreateJob(Security, Name: Pointer): THandle; stdcall;
  external 'kernel32.dll' name 'CreateJobObjectW';
function TestSetJob(Job: THandle; InfoClass: LongWord; Info: Pointer;
  InfoSize: LongWord): LongBool; stdcall;
  external 'kernel32.dll' name 'SetInformationJobObject';
function TestQueryJob(Job: THandle; InfoClass: LongWord; Info: Pointer;
  InfoSize: LongWord; ReturnLength: Pointer): LongBool; stdcall;
  external 'kernel32.dll' name 'QueryInformationJobObject';
function TestAssignJob(Job, ProcessHandle: THandle): LongBool; stdcall;
  external 'kernel32.dll' name 'AssignProcessToJobObject';

function TestCheckHandle(Handle: THandle; Directory: Boolean): Boolean;
var
  Info: TByHandleFileInformation;
begin
  Info := Default(TByHandleFileInformation);
  Result := GetFileInformationByHandle(Handle, Info) and
    ((Info.dwFileAttributes and $400) = 0) and
    (((Info.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) <> 0) = Directory);
end;
{$endif}

{$ifdef linux}
function TestOpenAt(Parent: cint; Name: PChar; Flags: cint): cint; cdecl;
  external 'c' name 'openat';
function TestLibcErrno: Pcint; cdecl; external 'c' name '__errno_location';

function TestCheckHandle(Handle: PtrInt; Directory: Boolean): Boolean;
var
  Info: Stat;
begin
  Info := Default(Stat);
  Result := (fpFStat(Handle, Info) = 0) and
    ((Directory and fpS_ISDIR(Info.st_mode)) or
     ((not Directory) and fpS_ISREG(Info.st_mode)));
end;
{$endif}

function TestOpenRoot(const Path: string): PtrInt;
{$ifdef windows}
var
  WidePath: UnicodeString;
  Handle: THandle;
{$endif}
begin
  Result := -1;
  {$ifdef windows}
  WidePath := UTF8Decode(Path);
  Handle := CreateFileW(PWideChar(WidePath), $100080, 7, nil, OPEN_EXISTING,
    FILE_FLAG_BACKUP_SEMANTICS or $200000, 0);
  if Handle = INVALID_HANDLE_VALUE then Exit;
  if not TestCheckHandle(Handle, True) then
    CloseHandle(Handle)
  else Result := PtrInt(Handle);
  {$endif}
  {$ifdef linux}
  Result := fpOpen(PChar(Path), O_RDONLY or O_DIRECTORY or O_NOFOLLOW);
  if (Result >= 0) and not TestCheckHandle(Result, True) then
  begin
    fpClose(Result);
    Result := -1;
  end;
  {$endif}
end;

function TestOpenChild(Parent: PtrInt; const Name: string;
  Directory: Boolean): PtrInt;
{$ifdef windows}
var
  WideName: UnicodeString;
  NameRecord: TTestUnicodeString;
  Attributes: TTestObjectAttributes;
  IoStatus: TTestIoStatus;
  Handle: THandle;
  Options: LongWord;
{$endif}
{$ifdef linux}
var
  Flags: cint;
{$endif}
begin
  Result := -1;
  if (Parent < 0) or (Name = '') or (Name = '.') or (Name = '..') or
     (Pos('/', Name) <> 0) or (Pos('\', Name) <> 0) or
     (Pos(':', Name) <> 0) then Exit;
  {$ifdef windows}
  WideName := UTF8Decode(Name);
  NameRecord := Default(TTestUnicodeString);
  FillChar(NameRecord, SizeOf(NameRecord), 0);
  NameRecord.Len := Length(WideName) * SizeOf(WideChar);
  NameRecord.MaxLen := NameRecord.Len;
  NameRecord.Buffer := PWideChar(WideName);
  Attributes := Default(TTestObjectAttributes);
  FillChar(Attributes, SizeOf(Attributes), 0);
  Attributes.Len := SizeOf(Attributes);
  Attributes.Root := THandle(Parent);
  Attributes.Name := @NameRecord;
  Attributes.Attributes := $40;
  IoStatus := Default(TTestIoStatus);
  FillChar(IoStatus, SizeOf(IoStatus), 0);
  Options := $200000 or $20;
  if Directory then Options := Options or $1 else Options := Options or $40;
  if TestNtOpenFile(Handle, $100081, Attributes, IoStatus, 7, Options) < 0 then Exit;
  if not TestCheckHandle(Handle, Directory) then CloseHandle(Handle)
  else Result := PtrInt(Handle);
  {$endif}
  {$ifdef linux}
  Flags := O_RDONLY or O_NOFOLLOW or O_NONBLOCK;
  if Directory then Flags := Flags or O_DIRECTORY;
  Result := TestOpenAt(Parent, PChar(Name), Flags);
  if (Result >= 0) and not TestCheckHandle(Result, Directory) then
  begin
    fpClose(Result);
    Result := -1;
  end;
  {$endif}
end;

function TestReadHandleByte(Handle: PtrInt): Byte;
var
  Extra: Byte;
begin
  if (FileSeek(Handle, 0, 0) <> 0) or (FileRead(Handle, Result, 1) <> 1) or
     (FileRead(Handle, Extra, 1) <> 0) then
    raise Exception.Create('Cannot read synthetic handle.');
end;

procedure TestWriteByteFile(const Path: string; Value: Byte);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(Path, fmCreate);
  try
    Stream.WriteBuffer(Value, 1);
  finally
    Stream.Free;
  end;
end;

function TestReadFileByte(const Path: string): Byte;
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(Path, fmOpenRead or fmShareDenyNone);
  try
    if Stream.Size < 1 then
      raise Exception.Create('Synthetic file is empty.');
    Result := 0;
    Stream.ReadBuffer(Result, 1);
  finally
    Stream.Free;
  end;
end;

function TestCreateLink(const LinkPath, TargetPath: string;
  Directory: Boolean): Boolean;
{$ifdef windows}
var
  LinkWide, TargetWide: UnicodeString;
  Flags: LongWord;
{$endif}
begin
  if Directory then ;
  Result := False;
  {$ifdef windows}
  LinkWide := UTF8Decode(LinkPath);
  TargetWide := UTF8Decode(TargetPath);
  Flags := 2;
  if Directory then Flags := Flags or 1;
  Result := TestCreateSymbolicLink(PWideChar(LinkWide), PWideChar(TargetWide), Flags);
  if not Result then
  begin
    Flags := Flags and not LongWord(2);
    Result := TestCreateSymbolicLink(PWideChar(LinkWide), PWideChar(TargetWide), Flags);
  end;
  {$endif}
  {$ifdef linux}
  Result := fpSymlink(PChar(TargetPath), PChar(LinkPath)) = 0;
  {$endif}
end;

function TestSameFile(First, Second: PtrInt): Boolean;
{$ifdef windows}
var
  A, B: TByHandleFileInformation;
{$endif}
{$ifdef linux}
var
  A, B: Stat;
{$endif}
begin
  Result := False;
  {$ifdef windows}
  A := Default(TByHandleFileInformation);
  B := Default(TByHandleFileInformation);
  Result := GetFileInformationByHandle(THandle(First), A) and
    GetFileInformationByHandle(THandle(Second), B) and
    (A.dwVolumeSerialNumber = B.dwVolumeSerialNumber) and
    (A.nFileIndexHigh = B.nFileIndexHigh) and
    (A.nFileIndexLow = B.nFileIndexLow);
  {$endif}
  {$ifdef linux}
  A := Default(Stat);
  B := Default(Stat);
  Result := (fpFStat(First, A) = 0) and (fpFStat(Second, B) = 0) and
    (A.st_dev = B.st_dev) and (A.st_ino = B.st_ino);
  {$endif}
end;

function TestEntryCount(const Path: string): Integer;
var
  Entry: TSearchRec;
begin
  Result := 0;
  if FindFirst(Path + PathDelim + '*', faAnyFile, Entry) <> 0 then
    raise Exception.Create('Cannot enumerate synthetic directory.');
  try
    repeat
      if (Entry.Name <> '.') and (Entry.Name <> '..') then Inc(Result);
    until FindNext(Entry) <> 0;
  finally
    SysUtils.FindClose(Entry);
  end;
end;

procedure TTestAHW52PicturesFrame.TestSyntheticImageHardlinkOutsideTenant;
var
  Id: TGUID;
  Root, Tenant, Pictures, OutsideDir, SourceFile, LinkFile: string;
  TenantHandle, PictureHandle, SourceRoot, SourceHandle, ImageHandle: PtrInt;
  Linked: Boolean;
  {$ifdef windows} LinkWide, SourceWide: UnicodeString; {$endif}
begin
  {$if not defined(windows) and not defined(linux)}
  Ignore('The handle prototype is limited to Windows and Linux.');
  {$endif}
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-image-hardlink-' + GUIDToString(Id);
  Tenant := Root + PathDelim + 'tenant';
  Pictures := Tenant + PathDelim + 'Bilder';
  OutsideDir := Root + PathDelim + 'outside';
  SourceFile := OutsideDir + PathDelim + 'source.jpg';
  LinkFile := Pictures + PathDelim + 'b10a.jpg';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  AssertTrue(CreateDir(Pictures));
  AssertTrue(CreateDir(OutsideDir));
  TestWriteByteFile(SourceFile, Ord('H'));
  TenantHandle := -1;
  PictureHandle := -1;
  SourceRoot := -1;
  SourceHandle := -1;
  ImageHandle := -1;
  Linked := False;
  try
    TenantHandle := TestOpenRoot(Tenant);
    AssertTrue(TenantHandle >= 0);
    AssertEquals(-1, TestOpenChild(TenantHandle, 'missing', True));
    PictureHandle := TestOpenChild(TenantHandle, 'Bilder', True);
    AssertTrue(PictureHandle >= 0);
    AssertEquals(-1, TestOpenChild(PictureHandle, 'missing.jpg', False));
    SourceRoot := TestOpenRoot(OutsideDir);
    SourceHandle := TestOpenChild(SourceRoot, 'source.jpg', False);
    AssertTrue(SourceHandle >= 0);
    AssertEquals(Ord('H'), TestReadHandleByte(SourceHandle));
    {$ifdef windows}
    LinkWide := UTF8Decode(LinkFile);
    SourceWide := UTF8Decode(SourceFile);
    Linked := TestCreateHardLink(PWideChar(LinkWide), PWideChar(SourceWide), nil);
    {$endif}
    {$ifdef linux}
    Linked := fpLink(PChar(SourceFile), PChar(LinkFile)) = 0;
    {$endif}
    if not Linked then
    begin
      WriteLn('Synthetic hardlink creation refused, OS error=', GetLastOSError);
      Ignore('Creating a disposable hardlink is unavailable on this filesystem.');
    end;
    ImageHandle := TestOpenChild(PictureHandle, 'b10a.jpg', False);
    AssertTrue('The prototype accepts this regular hardlink.', ImageHandle >= 0);
    AssertTrue('Both handles must identify the same file.',
      TestSameFile(SourceHandle, ImageHandle));
    AssertEquals(Ord('H'), TestReadHandleByte(ImageHandle));
    AssertEquals(Ord('H'), TestReadHandleByte(SourceHandle));
    AssertEquals(2, TestEntryCount(Root));
    AssertEquals(1, TestEntryCount(Tenant));
    AssertEquals(1, TestEntryCount(Pictures));
    AssertEquals(1, TestEntryCount(OutsideDir));
  finally
    if ImageHandle >= 0 then FileClose(ImageHandle);
    if SourceHandle >= 0 then FileClose(SourceHandle);
    if SourceRoot >= 0 then FileClose(SourceRoot);
    if PictureHandle >= 0 then FileClose(PictureHandle);
    if TenantHandle >= 0 then FileClose(TenantHandle);
    if Linked then AssertTrue(SysUtils.DeleteFile(LinkFile));
    SourceRoot := TestOpenRoot(OutsideDir);
    SourceHandle := TestOpenChild(SourceRoot, 'source.jpg', False);
    try
      AssertTrue(SourceHandle >= 0);
      AssertEquals(Ord('H'), TestReadHandleByte(SourceHandle));
    finally
      if SourceHandle >= 0 then FileClose(SourceHandle);
      if SourceRoot >= 0 then FileClose(SourceRoot);
    end;
    AssertEquals(0, TestEntryCount(Pictures));
    AssertEquals(1, TestEntryCount(OutsideDir));
    AssertTrue(SysUtils.DeleteFile(SourceFile));
    AssertTrue(RemoveDir(Pictures));
    AssertTrue(RemoveDir(Tenant));
    AssertTrue(RemoveDir(OutsideDir));
    AssertTrue(RemoveDir(Root));
  end;
end;

procedure TTestAHW52PicturesFrame.TestSyntheticImageRootParentSymlink;
var
  Id: TGUID;
  Root, Actual, AliasPath, Tenant, Pictures, ImageFile, AliasTenant: string;
  RootHandle, DirectoryHandle, ImageHandle, FinalLink: PtrInt;
  Linked: Boolean;
begin
  {$if not defined(windows) and not defined(linux)}
  Ignore('The handle prototype is limited to Windows and Linux.');
  {$endif}
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-image-parent-' + GUIDToString(Id);
  Actual := Root + PathDelim + 'actual';
  AliasPath := Root + PathDelim + 'alias';
  Tenant := Actual + PathDelim + 'tenant';
  AliasTenant := AliasPath + PathDelim + 'tenant';
  Pictures := Tenant + PathDelim + 'Bilder';
  ImageFile := Pictures + PathDelim + 'b10a.jpg';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Actual));
  AssertTrue(CreateDir(Tenant));
  AssertTrue(CreateDir(Pictures));
  TestWriteByteFile(ImageFile, Ord('P'));
  RootHandle := -1;
  DirectoryHandle := -1;
  ImageHandle := -1;
  Linked := False;
  try
    AssertEquals(-1, TestOpenRoot(Root + PathDelim + 'missing'));
    Linked := TestCreateLink(AliasPath, Actual, True);
    if not Linked then
    begin
      WriteLn('Synthetic parent symlink creation refused, OS error=', GetLastOSError);
      Ignore('Creating a disposable directory symlink is unavailable.');
    end;
    FinalLink := TestOpenRoot(AliasPath);
    if FinalLink >= 0 then FileClose(FinalLink);
    AssertEquals('A final-component symlink is refused.', -1, FinalLink);
    RootHandle := TestOpenRoot(AliasTenant);
    AssertTrue('The prototype follows an ancestor symlink.', RootHandle >= 0);
    DirectoryHandle := TestOpenChild(RootHandle, 'Bilder', True);
    AssertTrue(DirectoryHandle >= 0);
    ImageHandle := TestOpenChild(DirectoryHandle, 'b10a.jpg', False);
    AssertTrue(ImageHandle >= 0);
    AssertEquals(Ord('P'), TestReadHandleByte(ImageHandle));
    AssertEquals(2, TestEntryCount(Root));
    AssertEquals(1, TestEntryCount(Actual));
    AssertEquals(1, TestEntryCount(Tenant));
    AssertEquals(1, TestEntryCount(Pictures));
  finally
    if ImageHandle >= 0 then FileClose(ImageHandle);
    if DirectoryHandle >= 0 then FileClose(DirectoryHandle);
    if RootHandle >= 0 then FileClose(RootHandle);
    if Linked then
    begin
      {$ifdef windows}
      AssertTrue(RemoveDir(AliasPath));
      {$else}
      AssertTrue(SysUtils.DeleteFile(AliasPath));
      {$endif}
    end;
    RootHandle := TestOpenRoot(Tenant);
    DirectoryHandle := TestOpenChild(RootHandle, 'Bilder', True);
    ImageHandle := TestOpenChild(DirectoryHandle, 'b10a.jpg', False);
    try
      AssertTrue(ImageHandle >= 0);
      AssertEquals(Ord('P'), TestReadHandleByte(ImageHandle));
    finally
      if ImageHandle >= 0 then FileClose(ImageHandle);
      if DirectoryHandle >= 0 then FileClose(DirectoryHandle);
      if RootHandle >= 0 then FileClose(RootHandle);
    end;
    AssertTrue(SysUtils.DeleteFile(ImageFile));
    AssertTrue(RemoveDir(Pictures));
    AssertTrue(RemoveDir(Tenant));
    AssertTrue(RemoveDir(Actual));
    AssertTrue(RemoveDir(Root));
  end;
end;

procedure TTestAHW52PicturesFrame.TestSyntheticImageDirectoryPermissionDenied;
{$ifdef linux}
var
  Id: TGUID;
  Root, Tenant, Pictures, ImageFile: string;
  RootHandle, DirectoryHandle, ImageHandle: PtrInt;
  Changed: Boolean;
  OpenError: cint;
{$endif}
begin
  {$ifndef linux}
  Ignore('The disposable mode-bit permission probe is Linux-only.');
  {$else}
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-image-permission-' + GUIDToString(Id);
  Tenant := Root + PathDelim + 'tenant';
  Pictures := Tenant + PathDelim + 'Bilder';
  ImageFile := Pictures + PathDelim + 'b10a.jpg';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  AssertTrue(CreateDir(Pictures));
  TestWriteByteFile(ImageFile, Ord('D'));
  RootHandle := -1;
  DirectoryHandle := -1;
  ImageHandle := -1;
  Changed := False;
  try
    RootHandle := TestOpenRoot(Tenant);
    AssertTrue(RootHandle >= 0);
    AssertEquals(0, fpChmod(PChar(Pictures), 0));
    Changed := True;
    DirectoryHandle := TestOpenChild(RootHandle, 'Bilder', True);
    OpenError := TestLibcErrno^;
    if DirectoryHandle >= 0 then
    begin
      WriteLn('Synthetic mode 000 directory remained readable; uid=', fpGetEUid);
      Ignore('The test process bypasses the disposable directory mode bits.');
    end;
    AssertEquals('A denied directory must report EACCES.', ESysEACCES, OpenError);
    AssertEquals(1, TestEntryCount(Root));
    AssertEquals(1, TestEntryCount(Tenant));
  finally
    if DirectoryHandle >= 0 then FileClose(DirectoryHandle);
    if RootHandle >= 0 then FileClose(RootHandle);
    if Changed then AssertEquals(0, fpChmod(PChar(Pictures), &700));
    RootHandle := TestOpenRoot(Tenant);
    DirectoryHandle := TestOpenChild(RootHandle, 'Bilder', True);
    ImageHandle := TestOpenChild(DirectoryHandle, 'b10a.jpg', False);
    try
      AssertTrue(ImageHandle >= 0);
      AssertEquals(Ord('D'), TestReadHandleByte(ImageHandle));
      AssertEquals(1, TestEntryCount(Pictures));
    finally
      if ImageHandle >= 0 then FileClose(ImageHandle);
      if DirectoryHandle >= 0 then FileClose(DirectoryHandle);
      if RootHandle >= 0 then FileClose(RootHandle);
    end;
    AssertTrue(SysUtils.DeleteFile(ImageFile));
    AssertTrue(RemoveDir(Pictures));
    AssertTrue(RemoveDir(Tenant));
    AssertTrue(RemoveDir(Root));
  end;
  {$endif}
end;

procedure TTestAHW52PicturesFrame.TestSyntheticAnchoredImageHandles;
var
  Id: TGUID;
  Root, Tenant, Pictures, SavedPictures, Other, AFile, BFile, SavedFile,
    ReplacementFile: string;
  RootHandle, DirectoryHandle, OldFile, NewDirectory, NewFile: PtrInt;
  FirstMoved, SecondMoved, FileMoved, ReplacementMoved: Boolean;
  Entries: TSearchRec;
  Count, FirstError, SecondError: Integer;
begin
  {$if not defined(windows) and not defined(linux)}
  Ignore('The handle prototype is limited to Windows and Linux.');
  {$endif}
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-image-handles-' + GUIDToString(Id);
  Tenant := Root + PathDelim + 'tenant';
  Pictures := Tenant + PathDelim + 'Bilder';
  SavedPictures := Tenant + PathDelim + 'saved';
  Other := Tenant + PathDelim + 'other';
  AFile := Pictures + PathDelim + 'b10a.jpg';
  BFile := Other + PathDelim + 'b10a.jpg';
  SavedFile := Pictures + PathDelim + 'saved.jpg';
  ReplacementFile := Pictures + PathDelim + 'replacement.jpg';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  AssertTrue(CreateDir(Pictures));
  AssertTrue(CreateDir(Other));
  TestWriteByteFile(AFile, Ord('A'));
  TestWriteByteFile(BFile, Ord('B'));
  TestWriteByteFile(ReplacementFile, Ord('C'));
  RootHandle := -1;
  DirectoryHandle := -1;
  OldFile := -1;
  NewDirectory := -1;
  NewFile := -1;
  FirstMoved := False;
  SecondMoved := False;
  try
    RootHandle := TestOpenRoot(Tenant);
    AssertTrue('The disposable root must open.', RootHandle >= 0);
    AssertEquals(-1, TestOpenChild(RootHandle, '..', True));
    AssertEquals(-1, TestOpenChild(RootHandle, 'Bilder/b10a.jpg', False));
    DirectoryHandle := TestOpenChild(RootHandle, 'Bilder', True);
    AssertTrue('The image directory must open relative to the root.', DirectoryHandle >= 0);
    AssertEquals(-1, TestOpenChild(DirectoryHandle, 'b10b.jpg', False));
    OldFile := TestOpenChild(DirectoryHandle, 'b10a.jpg', False);
    AssertTrue('The image must open relative to its directory.', OldFile >= 0);
    AssertEquals(Ord('A'), TestReadHandleByte(OldFile));
    FileMoved := False;
    ReplacementMoved := False;
    FirstError := 0;
    SecondError := 0;
    try
      FileMoved := RenameFile(AFile, SavedFile);
      if not FileMoved then FirstError := GetLastOSError;
      if FileMoved then
      begin
        ReplacementMoved := RenameFile(ReplacementFile, AFile);
        if not ReplacementMoved then SecondError := GetLastOSError;
        if ReplacementMoved then
        begin
          AssertEquals(Ord('A'), TestReadHandleByte(OldFile));
          NewFile := TestOpenChild(DirectoryHandle, 'b10a.jpg', False);
          AssertTrue(NewFile >= 0);
          AssertEquals(Ord('C'), TestReadHandleByte(NewFile));
          FileClose(NewFile);
          NewFile := -1;
        end;
      end;
      WriteLn('Synthetic anchored file replacement: first=', FileMoved,
        ' error=', FirstError, ' second=', ReplacementMoved,
        ' error=', SecondError);
    finally
      if NewFile >= 0 then
      begin
        FileClose(NewFile);
        NewFile := -1;
      end;
      if ReplacementMoved then
        AssertTrue('Restore the replacement file.', RenameFile(AFile, ReplacementFile));
      if FileMoved then
        AssertTrue('Restore the original file.', RenameFile(SavedFile, AFile));
    end;
    FirstError := 0;
    SecondError := 0;
    FirstMoved := RenameFile(Pictures, SavedPictures);
    if not FirstMoved then FirstError := GetLastOSError;
    if FirstMoved then
    begin
      SecondMoved := RenameFile(Other, Pictures);
      if not SecondMoved then SecondError := GetLastOSError;
      if SecondMoved then
      begin
        AssertEquals(Ord('A'), TestReadHandleByte(OldFile));
        NewFile := TestOpenChild(DirectoryHandle, 'b10a.jpg', False);
        AssertTrue(NewFile >= 0);
        AssertEquals(Ord('A'), TestReadHandleByte(NewFile));
        FileClose(NewFile);
        NewFile := -1;
        NewDirectory := TestOpenChild(RootHandle, 'Bilder', True);
        AssertTrue(NewDirectory >= 0);
        NewFile := TestOpenChild(NewDirectory, 'b10a.jpg', False);
        AssertTrue(NewFile >= 0);
        AssertEquals(Ord('B'), TestReadHandleByte(NewFile));
      end;
    end;
    WriteLn('Synthetic anchored directory replacement: first=', FirstMoved,
      ' error=', FirstError, ' second=', SecondMoved,
      ' error=', SecondError);
  finally
    if NewFile >= 0 then FileClose(NewFile);
    if NewDirectory >= 0 then FileClose(NewDirectory);
    if OldFile >= 0 then FileClose(OldFile);
    if DirectoryHandle >= 0 then FileClose(DirectoryHandle);
    if RootHandle >= 0 then FileClose(RootHandle);
    if SecondMoved then
      AssertTrue('Restore the replacement directory.', RenameFile(Pictures, Other));
    if FirstMoved then
      AssertTrue('Restore the original directory.', RenameFile(SavedPictures, Pictures));
    RootHandle := TestOpenRoot(Tenant);
    DirectoryHandle := TestOpenChild(RootHandle, 'Bilder', True);
    OldFile := TestOpenChild(DirectoryHandle, 'b10a.jpg', False);
    try
      AssertTrue(OldFile >= 0);
      AssertEquals(Ord('A'), TestReadHandleByte(OldFile));
    finally
      if OldFile >= 0 then FileClose(OldFile);
      if DirectoryHandle >= 0 then FileClose(DirectoryHandle);
      if RootHandle >= 0 then FileClose(RootHandle);
    end;
    RootHandle := TestOpenRoot(Tenant);
    DirectoryHandle := TestOpenChild(RootHandle, 'other', True);
    OldFile := TestOpenChild(DirectoryHandle, 'b10a.jpg', False);
    try
      AssertTrue(OldFile >= 0);
      AssertEquals(Ord('B'), TestReadHandleByte(OldFile));
    finally
      if OldFile >= 0 then FileClose(OldFile);
      if DirectoryHandle >= 0 then FileClose(DirectoryHandle);
      if RootHandle >= 0 then FileClose(RootHandle);
    end;
    Count := 0;
    if FindFirst(Tenant + PathDelim + '*', faAnyFile, Entries) = 0 then
    try
      repeat
        if (Entries.Name <> '.') and (Entries.Name <> '..') then Inc(Count);
      until FindNext(Entries) <> 0;
    finally
      SysUtils.FindClose(Entries);
    end;
    AssertEquals(2, Count);
    AssertTrue(FileExists(ReplacementFile));
    RootHandle := TestOpenRoot(Pictures);
    OldFile := TestOpenChild(RootHandle, 'replacement.jpg', False);
    try
      AssertTrue(OldFile >= 0);
      AssertEquals(Ord('C'), TestReadHandleByte(OldFile));
    finally
      if OldFile >= 0 then FileClose(OldFile);
      if RootHandle >= 0 then FileClose(RootHandle);
    end;
    AssertTrue(SysUtils.DeleteFile(AFile));
    AssertTrue(SysUtils.DeleteFile(BFile));
    AssertTrue(SysUtils.DeleteFile(ReplacementFile));
    AssertTrue(RemoveDir(Pictures));
    AssertTrue(RemoveDir(Other));
    AssertTrue(RemoveDir(Tenant));
    AssertTrue(RemoveDir(Root));
  end;
end;

procedure TTestAHW52PicturesFrame.TestSyntheticImageSymlinksAreRefused;
var
  Id: TGUID;
  Root, Tenant, OutsideDir, Pictures, ExternalFile, LinkFile: string;
  RootHandle, DirectoryHandle, Candidate: PtrInt;
  DirectoryLink, FileLink: Boolean;
begin
  {$if not defined(windows) and not defined(linux)}
  Ignore('The handle prototype is limited to Windows and Linux.');
  {$endif}
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-image-links-' + GUIDToString(Id);
  Tenant := Root + PathDelim + 'tenant';
  OutsideDir := Root + PathDelim + 'outside';
  Pictures := Tenant + PathDelim + 'Bilder';
  ExternalFile := OutsideDir + PathDelim + 'external.jpg';
  LinkFile := Pictures + PathDelim + 'b10a.jpg';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  AssertTrue(CreateDir(OutsideDir));
  TestWriteByteFile(ExternalFile, Ord('X'));
  RootHandle := -1;
  DirectoryHandle := -1;
  Candidate := -1;
  DirectoryLink := False;
  FileLink := False;
  try
    DirectoryLink := TestCreateLink(Pictures, OutsideDir, True);
    if not DirectoryLink then
      Ignore('Creating a disposable symbolic link is unavailable on this system.');
    Candidate := TestOpenRoot(Pictures);
    if Candidate >= 0 then FileClose(Candidate);
    AssertEquals('A symlinked root must be refused.', -1, Candidate);
    RootHandle := TestOpenRoot(Tenant);
    AssertTrue(RootHandle >= 0);
    Candidate := TestOpenChild(RootHandle, 'Bilder', True);
    if Candidate >= 0 then FileClose(Candidate);
    AssertEquals('A symlinked image directory must be refused.', -1, Candidate);
    {$ifdef windows}
    AssertTrue(RemoveDir(Pictures));
    {$else}
    AssertTrue(SysUtils.DeleteFile(Pictures));
    {$endif}
    DirectoryLink := False;
    AssertTrue(CreateDir(Pictures));
    FileLink := TestCreateLink(LinkFile, ExternalFile, False);
    if not FileLink then
      Ignore('Creating a disposable file symbolic link is unavailable on this system.');
    DirectoryHandle := TestOpenChild(RootHandle, 'Bilder', True);
    AssertTrue(DirectoryHandle >= 0);
    Candidate := TestOpenChild(DirectoryHandle, 'b10a.jpg', False);
    if Candidate >= 0 then FileClose(Candidate);
    AssertEquals('A symlinked image must be refused.', -1, Candidate);
  finally
    if DirectoryHandle >= 0 then FileClose(DirectoryHandle);
    if RootHandle >= 0 then FileClose(RootHandle);
    if FileLink then AssertTrue(SysUtils.DeleteFile(LinkFile));
    if DirectoryLink then
    begin
      {$ifdef windows} AssertTrue(RemoveDir(Pictures)); {$else}
      AssertTrue(SysUtils.DeleteFile(Pictures)); {$endif}
    end
    else if DirectoryExists(Pictures) then AssertTrue(RemoveDir(Pictures));
    RootHandle := TestOpenRoot(OutsideDir);
    Candidate := TestOpenChild(RootHandle, 'external.jpg', False);
    try
      AssertTrue(Candidate >= 0);
      AssertEquals(Ord('X'), TestReadHandleByte(Candidate));
    finally
      if Candidate >= 0 then FileClose(Candidate);
      if RootHandle >= 0 then FileClose(RootHandle);
    end;
    AssertTrue(SysUtils.DeleteFile(ExternalFile));
    AssertTrue(RemoveDir(OutsideDir));
    AssertTrue(RemoveDir(Tenant));
    AssertTrue(RemoveDir(Root));
  end;
end;

function TrySyntheticBoundedJPEG(Stream: TMemoryStream; out Attempted: Boolean;
  out Width, Height: Integer): Boolean;
var
  Size: TPoint;
  Reader: TFPReaderJPEG;
  Image: TFPMemoryImage;
begin
  Result := False;
  Attempted := False;
  Width := 0;
  Height := 0;
  if (Stream.Size = 0) or (Stream.Size > 4096) then Exit;
  try
    Stream.Position := 0;
    Size := TFPReaderJPEG.ImageSize(Stream);
    if (Size.X <= 0) or (Size.Y <= 0) or (Size.X > 32) or
       (Size.Y > 32) or (Int64(Size.X) * Size.Y > 1024) then Exit;
    Reader := TFPReaderJPEG.Create;
    Image := TFPMemoryImage.Create(0, 0);
    try
      Stream.Position := 0;
      Attempted := True;
      Image.LoadFromStream(Stream, Reader);
      Width := Image.Width;
      Height := Image.Height;
      Result := (Width = Size.X) and (Height = Size.Y);
    finally
      Image.Free;
      Reader.Free;
    end;
  except
    Result := False;
  end;
end;

function TestJPEGChildMemoryLimit(out Job: PtrInt): string;
const
  LimitBytes = 512 * 1024 * 1024;
{$ifdef windows}
var
  Info: TTestJobExtendedLimit;
  Handle: THandle;
{$endif}
{$ifdef linux}
var
  Limit: TRLimit;
{$endif}
begin
  Job := -1;
  Result := 'unavailable';
  {$ifdef windows}
  Handle := TestCreateJob(nil, nil);
  if Handle = 0 then Exit('create-error-' + IntToStr(GetLastOSError));
  Info := Default(TTestJobExtendedLimit);
  FillChar(Info, SizeOf(Info), 0);
  Info.Basic.Flags := $100;
  Info.ProcessMemory := LimitBytes;
  if not TestSetJob(Handle, 9, @Info, SizeOf(Info)) then
  begin
    Result := 'set-error-' + IntToStr(GetLastOSError);
    CloseHandle(Handle);
    Exit;
  end;
  if not TestAssignJob(Handle, GetCurrentProcess) then
  begin
    Result := 'assign-error-' + IntToStr(GetLastOSError);
    CloseHandle(Handle);
    Exit;
  end;
  Job := PtrInt(Handle);
  FillChar(Info, SizeOf(Info), 0);
  if not TestQueryJob(Handle, 9, @Info, SizeOf(Info), nil) then
    Exit('query-error-' + IntToStr(GetLastOSError));
  if ((Info.Basic.Flags and $100) = 0) or
     (Info.ProcessMemory <> LimitBytes) then Exit('unexpected-limit');
  Result := 'job-commit-' + IntToStr(Info.ProcessMemory);
  {$endif}
  {$ifdef linux}
  if fpGetRLimit(RLIMIT_AS, @Limit) <> 0 then
    Exit('get-error-' + IntToStr(fpGetErrno));
  if Limit.rlim_cur > LimitBytes then Limit.rlim_cur := LimitBytes;
  if fpSetRLimit(RLIMIT_AS, @Limit) <> 0 then
    Exit('set-error-' + IntToStr(fpGetErrno));
  if fpGetRLimit(RLIMIT_AS, @Limit) <> 0 then
    Exit('verify-error-' + IntToStr(fpGetErrno));
  if Limit.rlim_cur > LimitBytes then Exit('unexpected-limit');
  Result := 'address-space-' + IntToStr(Limit.rlim_cur);
  {$endif}
end;

function TestJPEGChildPeak(Job: PtrInt): string;
{$ifdef windows}
var
  Info: TTestJobExtendedLimit;
{$endif}
{$ifdef linux}
var
  Lines: TStringList;
  I: Integer;
  Value: string;
{$endif}
begin
  if Job < 0 then ;
  Result := 'unavailable';
  {$ifdef windows}
  if Job >= 0 then
  begin
    Info := Default(TTestJobExtendedLimit);
    FillChar(Info, SizeOf(Info), 0);
    if TestQueryJob(THandle(Job), 9, @Info, SizeOf(Info), nil) then
      Result := 'job-commit-bytes-' + IntToStr(Info.PeakProcessMemory);
  end;
  {$endif}
  {$ifdef linux}
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile('/proc/self/status');
      for I := 0 to Lines.Count - 1 do
        if Pos('VmHWM:', Lines[I]) = 1 then
        begin
          Value := Trim(Copy(Lines[I], 7, MaxInt));
          Result := 'rss-' + StringReplace(Value, ' ', '', [rfReplaceAll]);
          Break;
        end;
    except
      Result := 'unavailable';
    end;
  finally
    Lines.Free;
  end;
  {$endif}
end;

procedure TTestAHW52PicturesFrame.TestSyntheticJPEGIsolatedProcess;
const
  ModeVariable = 'AHNWIN52_SYNTHETIC_JPEG_MODE';
  TokenVariable = 'AHNWIN52_SYNTHETIC_JPEG_TOKEN';
  Modes: array[0..12] of string = ('valid', 'damaged', 'large', 'timeout',
    'pixels-full', 'pixels-scan0', 'pixels-scan1', 'pixels-mid',
    'pixels-eoi1', 'pixels-eoi2', 'pixels-forged-scan0',
    'pixels-forged-scan1', 'pixels-forged-mid');
var
  Mode, Token, LimitStatus, Outcome, Text, Piece, MemoryProbe: string;
  Job: PtrInt;
  Image: TFPMemoryImage;
  Writer: TFPWriterJPEG;
  Stream: TMemoryStream;
  Color: TFPColor;
  Header: TPoint;
  Marker: array[0..3] of Byte;
  Attempted, Found, TimedOut: Boolean;
  Width, Height, I, J, Available, Count, HeaderEnd: Integer;
  Child: TProcess;
  Id: TGUID;
  StartTick, ReadyTick: QWord;
  Buffer: array[0..4095] of Byte;
  {$ifdef linux}
  Mapping: Pointer;
  MapError: cint;
  {$endif}

  procedure DrainOutput;
  begin
    Available := Child.Output.NumBytesAvailable;
    while Available > 0 do
    begin
      if Available > SizeOf(Buffer) then Count := SizeOf(Buffer)
      else Count := Available;
      Count := Child.Output.Read(Buffer, Count);
      if Count <= 0 then Break;
      SetString(Piece, PAnsiChar(@Buffer[0]), Count);
      Text := Text + Piece;
      if Length(Text) > 65536 then
        raise Exception.Create('Synthetic child output exceeded its limit.');
      Available := Child.Output.NumBytesAvailable;
    end;
  end;

  procedure CompareSyntheticPixels;
  var
    Original, Candidate: TMemoryStream;
    InputImage, ReferenceImage, DecodedImage: TFPMemoryImage;
    JPEGWriter: TFPWriterJPEG;
    JPEGReader: TFPReaderJPEG;
    Pixel, Expected, Actual: TFPColor;
    Size: TPoint;
    B: array[0..3] of Byte;
    X, Y, K, ScanStart, EoiStart, Cut, Different: Integer;
    Comparison, HeaderStatus: string;
    HasScan, Forged, TailEOI: Boolean;
  begin
    Original := TMemoryStream.Create;
    Candidate := TMemoryStream.Create;
    InputImage := TFPMemoryImage.Create(32, 32);
    ReferenceImage := TFPMemoryImage.Create(0, 0);
    DecodedImage := TFPMemoryImage.Create(0, 0);
    JPEGWriter := TFPWriterJPEG.Create;
    JPEGReader := TFPReaderJPEG.Create;
    try
      for Y := 0 to 31 do
        for X := 0 to 31 do
        begin
          Pixel.Red := (X * 1901 + Y * 317) mod 65536;
          Pixel.Green := (X * 727 + Y * 1597) mod 65536;
          Pixel.Blue := (X * 997 + Y * 1093) mod 65536;
          Pixel.Alpha := $FFFF;
          InputImage.Colors[X, Y] := Pixel;
        end;
      InputImage.SaveToStream(Original, JPEGWriter);
      AssertTrue('The synthetic JPEG must fit the test byte limit.',
        (Original.Size > 4) and (Original.Size <= 4096));
      Original.Position := Original.Size - 2;
      B[0] := 0;
      FillChar(B, SizeOf(B), 0);
      Original.ReadBuffer(B, 2);
      AssertTrue('The intact synthetic JPEG must end in EOI.',
        (B[0] = $FF) and (B[1] = $D9));
      EoiStart := Original.Size - 2;
      ScanStart := -1;
      HasScan := False;
      for K := 0 to EoiStart - 4 do
      begin
        Original.Position := K;
        Original.ReadBuffer(B, 4);
        if (B[0] = $FF) and (B[1] = $DA) then
        begin
          ScanStart := K + 2 + (Integer(B[2]) shl 8) + B[3];
          AssertTrue('The scan header must precede scan bytes.',
            (ScanStart > K + 3) and (ScanStart + 2 < EoiStart));
          HasScan := True;
          Break;
        end;
      end;
      AssertTrue('The generated JPEG must have a scan header.', HasScan);
      Original.Position := 0;
      Size := TFPReaderJPEG.ImageSize(Original);
      AssertEquals(32, Size.X);
      AssertEquals(32, Size.Y);
      Original.Position := 0;
      ReferenceImage.LoadFromStream(Original, JPEGReader);
      AssertEquals(32, ReferenceImage.Width);
      AssertEquals(32, ReferenceImage.Height);
      FreeAndNil(JPEGReader);
      JPEGReader := TFPReaderJPEG.Create;

      Candidate.CopyFrom(Original, 0);
      Forged := Pos('pixels-forged-', Mode) = 1;
      if (Mode = 'pixels-scan0') or (Mode = 'pixels-forged-scan0') then Cut := ScanStart
      else if (Mode = 'pixels-scan1') or (Mode = 'pixels-forged-scan1') then Cut := ScanStart + 1
      else if (Mode = 'pixels-mid') or (Mode = 'pixels-forged-mid') then
        Cut := ScanStart + (EoiStart - ScanStart) div 2
      else if Mode = 'pixels-eoi1' then Cut := Original.Size - 1
      else if Mode = 'pixels-eoi2' then Cut := EoiStart
      else Cut := Original.Size;
      Candidate.Size := Cut;
      if Forged then
      begin
        AssertTrue('The forged marker must replace missing scan bytes.',
          Cut < EoiStart);
        Candidate.Position := Candidate.Size;
        B[0] := $FF;
        B[1] := $D9;
        Candidate.WriteBuffer(B, 2);
      end;
      if Mode <> 'pixels-full' then
        AssertTrue('The synthetic candidate must really be truncated.',
          Candidate.Size < Original.Size);
      AssertTrue(Candidate.Size >= 2);
      Candidate.Position := Candidate.Size - 2;
      Candidate.ReadBuffer(B, 2);
      TailEOI := (B[0] = $FF) and (B[1] = $D9);
      if Forged or (Mode = 'pixels-full') then
        AssertTrue('The naive end-marker check must pass.', TailEOI)
      else
        AssertFalse('The truncated control must lack the end marker.', TailEOI);
      HeaderStatus := 'ok';
      Comparison := 'not-attempted';
      try
        Candidate.Position := 0;
        Size := TFPReaderJPEG.ImageSize(Candidate);
        if (Size.X <> 32) or (Size.Y <> 32) then
          HeaderStatus := 'unexpected-dimensions';
      except
        on E: Exception do HeaderStatus := 'error-' + E.ClassName;
      end;
      if HeaderStatus = 'ok' then
      begin
        try
          Candidate.Position := 0;
          DecodedImage.LoadFromStream(Candidate, JPEGReader);
          if (DecodedImage.Width <> 32) or (DecodedImage.Height <> 32) then
            Comparison := 'unexpected-dimensions'
          else
          begin
            Different := 0;
            for Y := 0 to 31 do
              for X := 0 to 31 do
              begin
                Expected := ReferenceImage.Colors[X, Y];
                Actual := DecodedImage.Colors[X, Y];
                if (Expected.Red <> Actual.Red) or
                   (Expected.Green <> Actual.Green) or
                   (Expected.Blue <> Actual.Blue) or
                   (Expected.Alpha <> Actual.Alpha) then Inc(Different);
              end;
            Comparison := 'different-pixels-' + IntToStr(Different) + '-of-1024';
            if Mode = 'pixels-full' then AssertEquals(0, Different);
          end;
        except
          on E: Exception do
          begin
            if Mode = 'pixels-full' then raise;
            Comparison := 'decode-error-' + E.ClassName;
          end;
        end;
      end;
      if Mode = 'pixels-full' then
      begin
        AssertEquals('ok', HeaderStatus);
        AssertEquals('different-pixels-0-of-1024', Comparison);
      end;
      WriteLn('JPEG-RESULT|', Token, '|', Mode, '|header-', HeaderStatus,
        '|', Comparison, '|cut-', Cut, '-of-', Original.Size, '|tail-eoi-',
        TailEOI, '|scan-', ScanStart, '|', LimitStatus, '|', TestJPEGChildPeak(Job));
      Flush(Output);
    finally
      JPEGReader.Free;
      JPEGWriter.Free;
      DecodedImage.Free;
      ReferenceImage.Free;
      InputImage.Free;
      Candidate.Free;
      Original.Free;
    end;
  end;

begin
  Mode := SysUtils.GetEnvironmentVariable(ModeVariable);
  Token := SysUtils.GetEnvironmentVariable(TokenVariable);
  if Mode <> '' then
  begin
    Found := False;
    for J := Low(Modes) to High(Modes) do
      if Mode = Modes[J] then Found := True;
    AssertTrue('The synthetic child mode must be known.', Found);
    AssertEquals(GUIDToString(StringToGUID(Token)), Token);
    LimitStatus := TestJPEGChildMemoryLimit(Job);
    try
      WriteLn('JPEG-READY|', Token, '|', Mode, '|', LimitStatus);
      Flush(Output);
      if Mode = 'timeout' then
      begin
        Sleep(5000);
        Fail('The watchdog did not stop the synthetic child.');
      end;
      if Pos('pixels-', Mode) = 1 then
      begin
        CompareSyntheticPixels;
        Exit;
      end;
      MemoryProbe := 'not-tested';
      {$ifdef linux}
      if (Mode = 'valid') and (Pos('address-space-', LimitStatus) = 1) then
      begin
        Mapping := fpMMap(nil, 512 * 1024 * 1024, PROT_NONE,
          MAP_PRIVATE or MAP_ANONYMOUS, -1, 0);
        MapError := fpGetErrno;
        if Mapping <> Pointer(PtrInt(-1)) then
        begin
          fpMunmap(Mapping, 512 * 1024 * 1024);
          Fail('The synthetic address-space limit did not refuse the mapping.');
        end;
        AssertEquals('The mapping must be refused for lack of address space.',
          ESysENOMEM, MapError);
        MemoryProbe := 'mapping-denied';
      end;
      {$endif}
      Image := TFPMemoryImage.Create(4, 3);
      Writer := TFPWriterJPEG.Create;
      Stream := TMemoryStream.Create;
      try
        Color.Red := $FFFF;
        Color.Green := 0;
        Color.Blue := 0;
        Color.Alpha := $FFFF;
        Image.Colors[0, 0] := Color;
        Image.SaveToStream(Stream, Writer);
        AssertTrue(Stream.Size < 4096);
        if Mode = 'damaged' then
        begin
          Found := False;
          Marker[0] := 0;
          FillChar(Marker, SizeOf(Marker), 0);
          for I := 0 to Stream.Size - 4 do
          begin
            Stream.Position := I;
            Stream.ReadBuffer(Marker, 4);
            if (Marker[0] = $FF) and (Marker[1] = $DA) then
            begin
              HeaderEnd := I + 2 + (Integer(Marker[2]) shl 8) + Marker[3];
              AssertTrue((HeaderEnd > I + 3) and (HeaderEnd + 1 < Stream.Size));
              Stream.Size := HeaderEnd + 1;
              Found := True;
              Break;
            end;
          end;
          AssertTrue('The synthetic scan header must exist.', Found);
        end
        else if Mode = 'large' then
        begin
          Found := False;
          for I := 0 to Stream.Size - 10 do
          begin
            Stream.Position := I;
            Stream.ReadBuffer(Marker, 2);
            if (Marker[0] = $FF) and (Marker[1] in [$C0, $C2]) then
            begin
              Stream.Position := I + 5;
              Marker[0] := $02;
              Marker[1] := $00;
              Stream.WriteBuffer(Marker, 2);
              Stream.WriteBuffer(Marker, 2);
              Found := True;
              Break;
            end;
          end;
          AssertTrue(Found);
        end;
        Stream.Position := 0;
        Header := TFPReaderJPEG.ImageSize(Stream);
        if Mode = 'large' then
        begin
          AssertEquals(512, Header.X);
          AssertEquals(512, Header.Y);
        end
        else
        begin
          AssertEquals(4, Header.X);
          AssertEquals(3, Header.Y);
        end;
        if TrySyntheticBoundedJPEG(Stream, Attempted, Width, Height) then
          Outcome := 'decoded'
        else Outcome := 'refused';
        if Mode = 'large' then
        begin
          AssertFalse(Attempted);
          AssertEquals('refused', Outcome);
        end
        else
        begin
          AssertTrue('Valid header must reach the decoder.', Attempted);
          if Mode = 'valid' then
          begin
            AssertEquals('decoded', Outcome);
            AssertEquals(4, Width);
            AssertEquals(3, Height);
          end;
        end;
        WriteLn('JPEG-RESULT|', Token, '|', Mode, '|', Outcome, '|',
          LimitStatus, '|', TestJPEGChildPeak(Job), '|', MemoryProbe);
        Flush(Output);
      finally
        Stream.Free;
        Writer.Free;
        Image.Free;
      end;
    finally
      {$ifdef windows}
      if Job >= 0 then CloseHandle(THandle(Job));
      {$endif}
    end;
    Exit;
  end;

  for J := Low(Modes) to High(Modes) do
  begin
    AssertEquals(0, CreateGUID(Id));
    Token := GUIDToString(Id);
    Child := TProcess.Create(nil);
    try
      Child.Executable := ExpandFileName(ParamStr(0));
      Child.Parameters.Add(
        '--suite=TTestAHW52PicturesFrame.TestSyntheticJPEGIsolatedProcess');
      Child.Parameters.Add('--format=plainnotiming');
      for I := 1 to GetEnvironmentVariableCount do
        Child.Environment.Add(GetEnvironmentString(I));
      Child.Environment.Values[ModeVariable] := Modes[J];
      Child.Environment.Values[TokenVariable] := Token;
      Child.Options := [poUsePipes, poStderrToOutPut];
      Child.Execute;
      StartTick := GetTickCount64;
      ReadyTick := 0;
      Text := '';
      TimedOut := False;
      while Child.Running do
      begin
        DrainOutput;
        if (ReadyTick = 0) and
           (Pos('JPEG-READY|' + Token + '|' + Modes[J] + '|', Text) > 0) then
          ReadyTick := GetTickCount64;
        if (GetTickCount64 - StartTick > 15000) or
           ((Modes[J] = 'timeout') and (ReadyTick <> 0) and
            (GetTickCount64 - ReadyTick > 250)) then
        begin
          TimedOut := True;
          Child.Terminate(124);
          Break;
        end;
        Sleep(10);
      end;
      Child.WaitOnExit;
      DrainOutput;
      if Modes[J] = 'timeout' then
      begin
        AssertTrue('The child must start before testing the watchdog.', ReadyTick <> 0);
        AssertTrue('The watchdog must stop only its own child.', TimedOut);
        AssertEquals(0, Pos('JPEG-RESULT|' + Token + '|', Text));
        WriteLn('Synthetic JPEG child watchdog stopped the owned child.');
      end
      else
      begin
        AssertFalse('The synthetic JPEG child timed out.', TimedOut);
        AssertEquals('The synthetic JPEG child failed: ' + Text, 0, Child.ExitStatus);
        AssertTrue('The selected child test must report its result: ' + Text,
          Pos('JPEG-RESULT|' + Token + '|' + Modes[J] + '|', Text) > 0);
        I := Pos('JPEG-RESULT|' + Token + '|', Text);
        Piece := Copy(Text, I, MaxInt);
        I := Pos(LineEnding, Piece);
        if I > 0 then SetLength(Piece, I - 1);
        WriteLn(Piece, '|elapsed-ms-', GetTickCount64 - StartTick);
      end;
    finally
      if Child.Running then
      begin
        Child.Terminate(124);
        Child.WaitOnExit;
      end;
      Child.Free;
    end;
  end;
end;

procedure TTestAHW52PicturesFrame.TestSyntheticJPEGHeaderAndDecodeBounds;
var
  Image: TFPMemoryImage;
  Writer: TFPWriterJPEG;
  Stream, Damaged: TMemoryStream;
  Color: TFPColor;
  Attempted: Boolean;
  Width, Height, I: Integer;
  Marker: array[0..1] of Byte;
  Found: Boolean;
  HeaderSize: TPoint;
begin
  Image := TFPMemoryImage.Create(4, 3);
  Writer := TFPWriterJPEG.Create;
  Stream := TMemoryStream.Create;
  Damaged := TMemoryStream.Create;
  try
    Color.Red := $FFFF;
    Color.Green := 0;
    Color.Blue := 0;
    Color.Alpha := $FFFF;
    Image.Colors[0, 0] := Color;
    Image.SaveToStream(Stream, Writer);
    AssertTrue(Stream.Size < 4096);
    AssertTrue(TrySyntheticBoundedJPEG(Stream, Attempted, Width, Height));
    AssertTrue(Attempted);
    AssertEquals(4, Width);
    AssertEquals(3, Height);

    Damaged.CopyFrom(Stream, 0);
    Found := False;
    Marker[0] := 0;
    FillChar(Marker, SizeOf(Marker), 0);
    for I := 0 to Damaged.Size - 10 do
    begin
      Damaged.Position := I;
      Damaged.ReadBuffer(Marker, 2);
      if (Marker[0] = $FF) and (Marker[1] in [$C0, $C2]) then
      begin
        Damaged.Position := I + 5;
        Marker[0] := $02;
        Marker[1] := $00;
        Damaged.WriteBuffer(Marker, 2);
        Damaged.WriteBuffer(Marker, 2);
        Found := True;
        Break;
      end;
    end;
    AssertTrue('The generated JPEG must contain a supported SOF marker.', Found);
    Damaged.Position := 0;
    HeaderSize := TFPReaderJPEG.ImageSize(Damaged);
    AssertEquals(512, HeaderSize.X);
    AssertEquals(512, HeaderSize.Y);
    AssertFalse(TrySyntheticBoundedJPEG(Damaged, Attempted, Width, Height));
    AssertFalse('Oversized dimensions must be rejected before decoding.', Attempted);

    Damaged.Size := 3;
    Damaged.Position := 0;
    Marker[0] := $FF;
    Marker[1] := $D8;
    Damaged.WriteBuffer(Marker, 2);
    AssertFalse(TrySyntheticBoundedJPEG(Damaged, Attempted, Width, Height));
    AssertFalse(Attempted);
    Damaged.Size := 4097;
    AssertFalse(TrySyntheticBoundedJPEG(Damaged, Attempted, Width, Height));
    AssertFalse(Attempted);
  finally
    Damaged.Free;
    Stream.Free;
    Writer.Free;
    Image.Free;
  end;
end;

procedure TTestAHW52PicturesFrame.
  TestMainFormStreamsPicturesFrameAndPreservesLayout;
var
  mainForm: TAHNHauptfenster;
  picturesFrame: TBilderGalerieFrame;
  images: array[0..24] of TImage;
  imageIndex: Integer;
begin
  Application.Initialize;
  mainForm := TAHNHauptfenster.Create(nil);
  try
    picturesFrame := mainForm.BilderGalerieFrame;
    AssertTrue('TabSheet9 should stream its production pictures frame.',
      Assigned(picturesFrame));
    AssertTrue('The pictures frame should be parented by TabSheet9.',
      picturesFrame.Parent = mainForm.Tabs[7]);
    AssertEquals('The pictures tab caption should remain unchanged.',
      'Bilder', mainForm.Tabs[7].Caption);
    AssertEquals('The pictures tab image index should remain unchanged.',
      8, mainForm.Tabs[7].ImageIndex);
    AssertEquals('The pictures frame should own all 25 images and 6 labels.',
      31, picturesFrame.ComponentCount);

    images[0] := picturesFrame.imgGalerie;
    images[1] := picturesFrame.imgWert3;
    images[2] := picturesFrame.imgWert4;
    images[3] := picturesFrame.imgWert5;
    images[4] := picturesFrame.imgWert6;
    images[5] := picturesFrame.imgWert7;
    images[6] := picturesFrame.imgWert13;
    images[7] := picturesFrame.imgWert12;
    images[8] := picturesFrame.imgWert11;
    images[9] := picturesFrame.imgWert10;
    images[10] := picturesFrame.imgWert9;
    images[11] := picturesFrame.imgWert8;
    images[12] := picturesFrame.imgWert14;
    images[13] := picturesFrame.imgWert15;
    images[14] := picturesFrame.imgWert16;
    images[15] := picturesFrame.imgWert17;
    images[16] := picturesFrame.imgWert18;
    images[17] := picturesFrame.imgWert19;
    images[18] := picturesFrame.imgWert26;
    images[19] := picturesFrame.imgWert25;
    images[20] := picturesFrame.imgWert24;
    images[21] := picturesFrame.imgWert23;
    images[22] := picturesFrame.imgWert22;
    images[23] := picturesFrame.imgWert21;
    images[24] := picturesFrame.imgWert20;

    for imageIndex := Low(images) to High(images) do
    begin
      AssertTrue('Every picture slot should keep the original click handler.',
        images[imageIndex].OnClick = @picturesFrame.BildAngeklickt);
      AssertTrue('Every picture slot should retain proportional sizing.',
        images[imageIndex].Proportional);
      AssertTrue('Every picture slot should retain stretching.',
        images[imageIndex].Stretch);
      AssertEquals('Every picture slot should retain its original dimensions.',
        119, images[imageIndex].Width);
      AssertEquals('Every picture slot should retain its original height.',
        129, images[imageIndex].Height);
    end;

    AssertEquals('The first picture slot should retain its original position.',
      13, picturesFrame.imgGalerie.Left);
    AssertEquals('The first picture slot should retain its original top.',
      29, picturesFrame.imgGalerie.Top);
    AssertEquals('The final picture slot should retain its original position.',
      909, picturesFrame.imgWert26.Left);
    AssertEquals('The final picture slot should retain its original top.',
      533, picturesFrame.imgWert26.Top);
    AssertFalse('lblWert94 should remain initially hidden.',
      picturesFrame.lblWert94.Visible);
    AssertFalse('lblWert96 should remain initially hidden.',
      picturesFrame.lblWert96.Visible);
    AssertFalse('lblWert97 should remain initially hidden.',
      picturesFrame.lblWert97.Visible);
    AssertTrue('The pictures tab show event should route to the frame.',
      mainForm.Tabs[7].OnShow = @picturesFrame.TabSheet9Show);
    AssertTrue('The pictures tab exit event should route to the frame.',
      mainForm.Tabs[7].OnExit = @picturesFrame.TabSheet9Exit);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52PicturesFrame.TestReadOnlyPlaceholderHidesAndClearsAllSlots;
var
  MainForm: TAHNHauptfenster;
  Frame: TBilderGalerieFrame;
  Status: TLabel;
  I, OriginalCount: Integer;
begin
  Application.Initialize;
  MainForm := TAHNHauptfenster.Create(nil);
  try
    Frame := MainForm.BilderGalerieFrame;
    Frame.imgGalerie.Picture.Bitmap.SetSize(2, 2);
    Frame.imgWert26.Picture.Bitmap.SetSize(2, 2);
    OriginalCount := Frame.ComponentCount;
    Frame.EnableReadOnlyPlaceholder;
    AssertEquals(OriginalCount + 1, Frame.ComponentCount);
    Status := Frame.FindComponent('ReadOnlyPicturesStatus') as TLabel;
    AssertNotNull(Status);
    AssertEquals('Bilder sind im Lesemodus noch nicht verfügbar.', Status.Caption);
    AssertTrue(Status.Visible);
    for I := 0 to Frame.ControlCount - 1 do
      if Frame.Controls[I] <> Status then
      begin
        AssertFalse(Frame.Controls[I].Visible);
        AssertFalse(Frame.Controls[I].Enabled);
        if Frame.Controls[I] is TImage then
          AssertTrue(TImage(Frame.Controls[I]).Picture.Graphic = nil);
      end;
    Frame.TabSheet9Show(nil);
    Frame.BildAngeklickt(Frame.imgGalerie);
    Frame.TabSheet9Exit(nil);
    Frame.EnableReadOnlyPlaceholder;
    AssertEquals(OriginalCount + 1, Frame.ComponentCount);
    AssertFalse(Frame.imgWert26.Visible);
    AssertTrue(Frame.imgWert26.Picture.Graphic = nil);
    Frame.imgWert26.Picture.Bitmap.SetSize(2, 2);
    Frame.imgWert26.Visible := True;
    Frame.imgWert26.Enabled := True;
    Status.Visible := False;
    Status.Enabled := False;
    Frame.EnableReadOnlyPlaceholder;
    AssertTrue(Status.Visible);
    AssertTrue(Status.Enabled);
    AssertFalse(Frame.imgWert26.Visible);
    AssertFalse(Frame.imgWert26.Enabled);
    AssertTrue(Frame.imgWert26.Picture.Graphic = nil);
    AssertEquals(OriginalCount + 1, Frame.ComponentCount);
  finally
    MainForm.Free;
  end;
end;

procedure TTestAHW52PicturesFrame.TestConfiguredPicturesLoadOnlyForRequestedPerson;
var
  Id: TGUID;
  Root, Pictures, FirstFile, LastFile, BrokenFile, OversizedFile: string;
  FrameHost: TAHNHauptfenster;
  Frame: TBilderGalerieFrame;
  Reader: IAHW52PictureGalleryRepository;
  ViewModel: IAHW52PicturesViewModel;
  Image: TFPMemoryImage;
  Writer: TFPWriterJPEG;
  Stream: TMemoryStream;
  Color: TFPColor;
  OriginalContent, CurrentContent, OversizedContent: TBytes;
  I: Integer;
  FoundSOF: Boolean;

  function ReadBytes(const FileName: string): TBytes;
  var
    FileStream: TFileStream;
  begin
    FileStream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try
      Result := nil;
      SetLength(Result, FileStream.Size);
      if FileStream.Size > 0 then
        FileStream.ReadBuffer(Result[0], FileStream.Size);
    finally
      FileStream.Free;
    end;
  end;

begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-picture-gallery-' + GUIDToString(Id);
  Pictures := Root + PathDelim + 'Bilder';
  FirstFile := Pictures + PathDelim + 'b42a.jpg';
  LastFile := Pictures + PathDelim + 'b42y.jpg';
  BrokenFile := Pictures + PathDelim + 'b42b.jpg';
  OversizedFile := Pictures + PathDelim + 'b42c.jpg';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Pictures));
  try
    Image := TFPMemoryImage.Create(4, 3);
    Writer := TFPWriterJPEG.Create;
    Stream := TMemoryStream.Create;
    try
      Color.Red := $FFFF;
      Color.Green := $2020;
      Color.Blue := $1010;
      Color.Alpha := $FFFF;
      for I := 0 to Image.Width - 1 do
        Image.Colors[I, 0] := Color;
      Image.SaveToStream(Stream, Writer);
      Stream.SaveToFile(FirstFile);
      Stream.SaveToFile(LastFile);
    finally
      Stream.Free;
      Writer.Free;
      Image.Free;
    end;
    Stream := TMemoryStream.Create;
    try
      Stream.WriteByte($FF);
      Stream.WriteByte($D8);
      Stream.SaveToFile(BrokenFile);
    finally
      Stream.Free;
    end;
    OriginalContent := ReadBytes(FirstFile);
    OversizedContent := Copy(OriginalContent, 0, Length(OriginalContent));
    FoundSOF := False;
    for I := 0 to Length(OversizedContent) - 9 do
      if (OversizedContent[I] = $FF) and
         (OversizedContent[I + 1] in [$C0, $C2]) then
      begin
        OversizedContent[I + 5] := $23;
        OversizedContent[I + 6] := $29;
        OversizedContent[I + 7] := $23;
        OversizedContent[I + 8] := $29;
        FoundSOF := True;
        Break;
      end;
    AssertTrue('The generated JPEG must contain a supported SOF marker.',
      FoundSOF);
    Stream := TMemoryStream.Create;
    try
      Stream.WriteBuffer(OversizedContent[0], Length(OversizedContent));
      Stream.SaveToFile(OversizedFile);
    finally
      Stream.Free;
    end;

    Application.Initialize;
    FrameHost := TAHNHauptfenster.Create(nil);
    try
      Frame := FrameHost.BilderGalerieFrame;
      Reader := CreateAHW52PictureGalleryRepository(Root);
      ViewModel := CreateAHW52PicturesViewModel(Reader);
      Frame.SetPicturesViewModel(ViewModel);
      Frame.DisplayPersonPictures(42, 'Doe', 'Jane');

      AssertTrue(Frame.imgGalerie.Visible);
      AssertTrue(Frame.imgWert26.Visible);
      AssertFalse(Frame.imgWert3.Visible);
      AssertFalse(Frame.imgWert4.Visible);
      AssertTrue(Frame.imgGalerie.Picture.Graphic <> nil);
      AssertEquals(4, Frame.imgGalerie.Picture.Width);
      AssertEquals(3, Frame.imgGalerie.Picture.Height);
      AssertEquals('Doe Jane: Einige Bilder konnten nicht geladen werden.',
        (Frame.FindComponent('ReadOnlyPicturesStatus') as TLabel).Caption);

      Frame.BildAngeklickt(Frame.imgGalerie);
      CurrentContent := ReadBytes(FirstFile);
      AssertEquals(Length(OriginalContent), Length(CurrentContent));
      for I := 0 to High(OriginalContent) do
        AssertEquals(OriginalContent[I], CurrentContent[I]);

      Frame.DisplayPersonPictures(41, 'Other', 'Person');
      AssertFalse(Frame.imgGalerie.Visible);
      AssertFalse(Frame.imgWert26.Visible);
      AssertEquals('Other Person: Keine Bilder für diese Person gefunden.',
        (Frame.FindComponent('ReadOnlyPicturesStatus') as TLabel).Caption);
    finally
      FrameHost.Free;
      ViewModel := nil;
      Reader := nil;
    end;
  finally
    if FileExists(FirstFile) then SysUtils.DeleteFile(FirstFile);
    if FileExists(LastFile) then SysUtils.DeleteFile(LastFile);
    if FileExists(BrokenFile) then SysUtils.DeleteFile(BrokenFile);
    if FileExists(OversizedFile) then SysUtils.DeleteFile(OversizedFile);
    RemoveDir(Pictures);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PicturesFrame.TestConfiguredPictureReaderRefusesSymlinkFiles;
var
  Id: TGUID;
  Root, Pictures, OutsideDir, LinkFile, TargetFile: string;
  Reader: IAHW52PictureGalleryRepository;
  PicturesVM: IAHW52PicturesViewModel;
  Images: TAHW52PictureImages;
begin
  {$if not defined(windows) and not defined(linux)}
  Ignore('The anchored image reader is limited to Windows and Linux.');
  {$endif}
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-picture-link-' + GUIDToString(Id);
  Pictures := Root + PathDelim + 'Bilder';
  OutsideDir := Root + PathDelim + 'outside';
  LinkFile := Pictures + PathDelim + 'b42a.jpg';
  TargetFile := OutsideDir + PathDelim + 'image.jpg';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Pictures));
  AssertTrue(CreateDir(OutsideDir));
  try
    TestWriteByteFile(TargetFile, Ord('X'));
    if not TestCreateLink(LinkFile, TargetFile, False) then
      Ignore('Creating a disposable symlink is unavailable on this system.');
    Reader := CreateAHW52PictureGalleryRepository(Root);
    PicturesVM := CreateAHW52PicturesViewModel(Reader);
    Images := PicturesVM.LoadPersonPictures(42);
    AssertEquals(1, Length(Images));
    AssertTrue(Images[0].ErrorMessage <> '');
    AssertEquals(0, Length(Images[0].Content));
  finally
    PicturesVM := nil;
    Reader := nil;
    if FileExists(LinkFile) then SysUtils.DeleteFile(LinkFile);
    if FileExists(TargetFile) then SysUtils.DeleteFile(TargetFile);
    RemoveDir(Pictures);
    RemoveDir(OutsideDir);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PicturesFrame.TestPictureWriteRepositoryAddsAndArchives;
var
  Id: TGUID;
  Root, SourceDir, Pictures, SourceJpg, SourceBmp, SourceTxt: string;
  Writer: IAHW52PictureWriteRepository;
  Res: TAHW52PictureWriteResult;

  function ReadByte(const FileName: string): Byte;
  var
    Stream: TFileStream;
  begin
    Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try
      if Stream.Size <> 1 then
        raise Exception.Create('Synthetic picture must have one byte.');
      Result := 0;
      Stream.ReadBuffer(Result, 1);
    finally
      Stream.Free;
    end;
  end;

begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-picture-write-' + GUIDToString(Id);
  SourceDir := Root + PathDelim + 'source';
  Pictures := Root + PathDelim + 'bilder';
  SourceJpg := SourceDir + PathDelim + 'photo.jpg';
  SourceBmp := SourceDir + PathDelim + 'photo.bmp';
  SourceTxt := SourceDir + PathDelim + 'photo.txt';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(SourceDir));
  Writer := nil;
  try
    TestWriteByteFile(SourceJpg, 11);
    TestWriteByteFile(SourceBmp, 22);
    TestWriteByteFile(SourceTxt, 33);
    Writer := CreateAHW52PictureWriteRepository(Root);

    Res := Writer.AddPersonPicture(42, SourceJpg);
    AssertTrue(Res.Success);
    AssertEquals(1, Res.Slot);
    AssertEquals('b42a.jpg', Res.FileName);
    AssertTrue(FileExists(Pictures + PathDelim + 'b42a.jpg'));
    AssertEquals(11, ReadByte(Pictures + PathDelim + 'b42a.jpg'));

    Res := Writer.AddPersonPicture(42, SourceBmp);
    AssertTrue(Res.Success);
    AssertEquals(2, Res.Slot);
    AssertEquals('b42b.bmp', Res.FileName);
    AssertTrue(FileExists(Pictures + PathDelim + 'b42b.bmp'));

    Res := Writer.RemovePersonPicture(42, 1);
    AssertTrue(Res.Success);
    AssertEquals('_42a.jpg', Res.FileName);
    AssertFalse(FileExists(Pictures + PathDelim + 'b42a.jpg'));
    AssertTrue(FileExists(Pictures + PathDelim + '_42a.jpg'));
    AssertEquals(11, ReadByte(Pictures + PathDelim + '_42a.jpg'));

    Res := Writer.RemovePersonPicture(42, 1);
    AssertFalse(Res.Success);
    AssertEquals('Kein Bild vorhanden.', Res.Message);

    Res := Writer.AddPersonPicture(42, SourceJpg);
    AssertTrue(Res.Success);
    AssertEquals(1, Res.Slot);
    Res := Writer.RemovePersonPicture(42, 1);
    AssertTrue(Res.Success);
    AssertEquals('_42a_1.jpg', Res.FileName);
    AssertTrue(FileExists(Pictures + PathDelim + '_42a.jpg'));
    AssertTrue(FileExists(Pictures + PathDelim + '_42a_1.jpg'));

    Res := Writer.RemovePersonPicture(42, 2);
    AssertTrue(Res.Success);
    AssertEquals('_42b.bmp', Res.FileName);
    AssertFalse(FileExists(Pictures + PathDelim + 'b42b.bmp'));
    AssertTrue(FileExists(Pictures + PathDelim + '_42b.bmp'));

    Res := Writer.AddPersonPicture(42, SourceTxt);
    AssertFalse(Res.Success);
    AssertTrue(Pos('JPG', Res.Message) > 0);
  finally
    Writer := nil;
    if FileExists(Pictures + PathDelim + 'b42a.jpg') then
      SysUtils.DeleteFile(Pictures + PathDelim + 'b42a.jpg');
    if FileExists(Pictures + PathDelim + 'b42b.bmp') then
      SysUtils.DeleteFile(Pictures + PathDelim + 'b42b.bmp');
    if FileExists(Pictures + PathDelim + '_42a.jpg') then
      SysUtils.DeleteFile(Pictures + PathDelim + '_42a.jpg');
    if FileExists(Pictures + PathDelim + '_42a_1.jpg') then
      SysUtils.DeleteFile(Pictures + PathDelim + '_42a_1.jpg');
    if FileExists(Pictures + PathDelim + '_42b.bmp') then
      SysUtils.DeleteFile(Pictures + PathDelim + '_42b.bmp');
    if FileExists(SourceJpg) then SysUtils.DeleteFile(SourceJpg);
    if FileExists(SourceBmp) then SysUtils.DeleteFile(SourceBmp);
    if FileExists(SourceTxt) then SysUtils.DeleteFile(SourceTxt);
    RemoveDir(Pictures);
    RemoveDir(SourceDir);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PicturesFrame.TestPictureWriteRepositoryConvertsBmpAndProtectsOriginals;
var
  Id: TGUID;
  Root, SourceDir, Pictures, SourceBmp, BrokenBmp, ExistingJpg,
    ConvertedPath: string;
  Writer: IAHW52PictureWriteRepository;
  Res: TAHW52PictureWriteResult;
  Image: TFPMemoryImage;
  BmpWriter: TFPWriterBMP;
  Stream: TFileStream;
  Header: array[0..1] of Byte;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-picture-convert-' + GUIDToString(Id);
  SourceDir := Root + PathDelim + 'source';
  Pictures := Root + PathDelim + 'bilder';
  SourceBmp := SourceDir + PathDelim + 'photo.bmp';
  BrokenBmp := SourceDir + PathDelim + 'kaputt.bmp';
  ExistingJpg := Pictures + PathDelim + 'photo.jpg';
  ConvertedPath := Pictures + PathDelim + 'photo_1.jpg';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(SourceDir));
  AssertTrue(CreateDir(Pictures));
  Writer := nil;
  try
    Image := TFPMemoryImage.Create(4, 3);
    BmpWriter := TFPWriterBMP.Create;
    try
      Image.SaveToFile(SourceBmp, BmpWriter);
    finally
      BmpWriter.Free;
      Image.Free;
    end;
    TestWriteByteFile(ExistingJpg, 77);
    TestWriteByteFile(BrokenBmp, 1);

    Writer := CreateAHW52PictureWriteRepository(Root);
    AssertTrue('A picture in the tenant folder must be detected.',
      Writer.HasAnyPictures);

    Res := Writer.ConvertBmpToJpeg(SourceBmp);
    AssertTrue(Res.Success);
    AssertEquals('photo_1.jpg', Res.FileName);
    AssertTrue(FileExists(ConvertedPath));
    AssertTrue('The source BMP must be preserved.', FileExists(SourceBmp));
    AssertEquals('The existing JPEG must not be overwritten.',
      77, Integer(TestReadFileByte(ExistingJpg)));
    Stream := TFileStream.Create(ConvertedPath, fmOpenRead or fmShareDenyNone);
    try
      Header[0] := 0;
      FillChar(Header, SizeOf(Header), 0);
      Stream.ReadBuffer(Header[0], 2);
    finally
      Stream.Free;
    end;
    AssertEquals($FF, Integer(Header[0]));
    AssertEquals($D8, Integer(Header[1]));

    Res := Writer.ConvertBmpToJpeg(BrokenBmp);
    AssertFalse('A broken BMP must not convert successfully.', Res.Success);
    AssertTrue('A failed conversion must preserve the source.',
      FileExists(BrokenBmp));
    AssertFalse('A failed conversion must not create a target.',
      FileExists(Pictures + PathDelim + 'kaputt.jpg'));
  finally
    Writer := nil;
    if FileExists(ConvertedPath) then SysUtils.DeleteFile(ConvertedPath);
    if FileExists(ExistingJpg) then SysUtils.DeleteFile(ExistingJpg);
    if FileExists(SourceBmp) then SysUtils.DeleteFile(SourceBmp);
    if FileExists(BrokenBmp) then SysUtils.DeleteFile(BrokenBmp);
    RemoveDir(Pictures);
    RemoveDir(SourceDir);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PicturesFrame.TestPictureWriteRepositoryImportsDirectorySafely;
var
  Id: TGUID;
  Root, SourceDir, Pictures, SourceBmp, SourceJpg, SourceTxt, BrokenBmp,
    ExistingConverted, ConvertedPath, CopiedPath: string;
  Writer: IAHW52PictureWriteRepository;
  Res: TAHW52PictureBatchResult;
  Image: TFPMemoryImage;
  BmpWriter: TFPWriterBMP;
  Stream: TFileStream;
  Header: array[0..1] of Byte;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-picture-import-' + GUIDToString(Id);
  SourceDir := Root + PathDelim + 'source';
  Pictures := Root + PathDelim + 'bilder';
  SourceBmp := SourceDir + PathDelim + 'foto.bmp';
  SourceJpg := SourceDir + PathDelim + 'original.JPG';
  SourceTxt := SourceDir + PathDelim + 'ignoriert.txt';
  BrokenBmp := SourceDir + PathDelim + 'kaputt.bmp';
  ExistingConverted := Pictures + PathDelim + 'fotoba.jpg';
  ConvertedPath := Pictures + PathDelim + 'fotoba_1.jpg';
  CopiedPath := Pictures + PathDelim + 'original.jpg';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(SourceDir));
  AssertTrue(CreateDir(Pictures));
  Writer := nil;
  try
    Image := TFPMemoryImage.Create(4, 3);
    BmpWriter := TFPWriterBMP.Create;
    try
      Image.SaveToFile(SourceBmp, BmpWriter);
    finally
      BmpWriter.Free;
      Image.Free;
    end;
    TestWriteByteFile(SourceJpg, 55);
    TestWriteByteFile(SourceTxt, 66);
    TestWriteByteFile(BrokenBmp, 1);
    TestWriteByteFile(ExistingConverted, 99);

    Writer := CreateAHW52PictureWriteRepository(Root);
    Res := Writer.ImportPictures(SourceDir);
    AssertFalse('One failed conversion must be reported.', Res.Success);
    AssertEquals(2, Res.ProcessedCount);
    AssertEquals(1, Res.FailedCount);
    AssertEquals(1, Res.SkippedCount);
    AssertEquals('bilder', Res.TargetName);
    AssertTrue(Pos('Ziel: bilder', Res.Message) > 0);
    AssertTrue(Pos('Fehler: kaputt.bmp', Res.Message) > 0);
    AssertTrue(Pos('OK: foto.bmp -> fotoba_1.jpg', Res.Message) > 0);
    AssertTrue(Pos('OK: original.JPG -> original.jpg', Res.Message) > 0);
    AssertTrue('The imported BMP conversion must exist.',
      FileExists(ConvertedPath));
    AssertTrue('The imported JPEG copy must exist.', FileExists(CopiedPath));
    AssertEquals('An existing target must not be overwritten.',
      99, Integer(TestReadFileByte(ExistingConverted)));
    AssertEquals(55, Integer(TestReadFileByte(CopiedPath)));
    AssertTrue('The imported BMP source must remain.', FileExists(SourceBmp));
    AssertTrue('The imported JPEG source must remain.', FileExists(SourceJpg));
    AssertTrue('The failed BMP source must remain.', FileExists(BrokenBmp));
    AssertFalse('An ignored file must not be copied.',
      FileExists(Pictures + PathDelim + 'ignoriert.txt'));
    AssertFalse('A failed conversion must not create a target.',
      FileExists(Pictures + PathDelim + 'kaputtba.jpg'));
    Stream := TFileStream.Create(ConvertedPath, fmOpenRead or fmShareDenyNone);
    try
      Header[0] := 0;
      FillChar(Header, SizeOf(Header), 0);
      Stream.ReadBuffer(Header[0], 2);
    finally
      Stream.Free;
    end;
    AssertEquals($FF, Integer(Header[0]));
    AssertEquals($D8, Integer(Header[1]));
  finally
    Writer := nil;
    if FileExists(ConvertedPath) then SysUtils.DeleteFile(ConvertedPath);
    if FileExists(ExistingConverted) then SysUtils.DeleteFile(ExistingConverted);
    if FileExists(CopiedPath) then SysUtils.DeleteFile(CopiedPath);
    if FileExists(SourceBmp) then SysUtils.DeleteFile(SourceBmp);
    if FileExists(SourceJpg) then SysUtils.DeleteFile(SourceJpg);
    if FileExists(SourceTxt) then SysUtils.DeleteFile(SourceTxt);
    if FileExists(BrokenBmp) then SysUtils.DeleteFile(BrokenBmp);
    RemoveDir(Pictures);
    RemoveDir(SourceDir);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52PicturesFrame.TestPictureWriteRepositoryArchivesAllPictures;
var
  Id: TGUID;
  Root, Pictures, ArchiveDir, JpgFile, BmpFile, NoteFile, ArchivedJpg,
    ArchivedBmp: string;
  Writer: IAHW52PictureWriteRepository;
  Res: TAHW52PictureBatchResult;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-picture-archive-all-' + GUIDToString(Id);
  Pictures := Root + PathDelim + 'bilder';
  ArchiveDir := Root + PathDelim + 'Archiv';
  JpgFile := Pictures + PathDelim + 'b1a.jpg';
  BmpFile := Pictures + PathDelim + 'b1b.bmp';
  NoteFile := Pictures + PathDelim + 'notiz.txt';
  ArchivedJpg := ArchiveDir + PathDelim + 'b1a.jpg';
  ArchivedBmp := ArchiveDir + PathDelim + 'b1b.bmp';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Pictures));
  Writer := nil;
  try
    TestWriteByteFile(JpgFile, 1);
    TestWriteByteFile(BmpFile, 2);
    TestWriteByteFile(NoteFile, 3);

    Writer := CreateAHW52PictureWriteRepository(Root);
    Res := Writer.RemoveAllPictures('Archiv');
    AssertTrue('RemoveAllPictures must succeed: ' + Res.Message, Res.Success);
    AssertEquals('Processed count', 2, Res.ProcessedCount);
    AssertEquals('Failed count', 0, Res.FailedCount);
    AssertEquals('Target name', 'Archiv', Res.TargetName);
    AssertTrue('Report target: ' + Res.Message,
      Pos('Ziel: Archiv', Res.Message) > 0);
    AssertTrue('Report entry: ' + Res.Message,
      Pos('OK: b1a.jpg -> b1a.jpg', Res.Message) > 0);
    AssertTrue('Archived JPEG exists', FileExists(ArchivedJpg));
    AssertTrue('Archived BMP exists', FileExists(ArchivedBmp));
    AssertEquals('Archived JPEG content', 1,
      Integer(TestReadFileByte(ArchivedJpg)));
    AssertEquals('Archived BMP content', 2,
      Integer(TestReadFileByte(ArchivedBmp)));
    AssertFalse('Source JPEG removed', FileExists(JpgFile));
    AssertFalse('Source BMP removed', FileExists(BmpFile));
    AssertTrue('Non-picture files must stay untouched.', FileExists(NoteFile));
    AssertFalse('No picture may remain in the picture folder.',
      Writer.HasAnyPictures);

    TestWriteByteFile(JpgFile, 4);
    Res := Writer.RemoveAllPictures('Archiv');
    AssertFalse('An existing archive folder must not be reused: ' + Res.Message,
      Res.Success);
    AssertTrue('Existing folder report: ' + Res.Message,
      Pos('existiert bereits', Res.Message) > 0);
    AssertTrue(FileExists(ArchivedJpg));
    AssertTrue('The picture must remain when the archive exists.',
      FileExists(JpgFile));
    AssertEquals(4, Integer(TestReadFileByte(JpgFile)));
    SysUtils.DeleteFile(JpgFile);

    Res := Writer.RemoveAllPictures('../Archiv2');
    AssertFalse('Path traversal must be rejected: ' + Res.Message,
      Res.Success);
    AssertEquals('Invalid folder report', 'Ungültiger Ordnername.',
      Res.Message);

    Res := Writer.RemoveAllPictures('Leer');
    AssertFalse('No pictures report: ' + Res.Message, Res.Success);
    AssertEquals('No pictures message', 'Keine Bilder vorhanden.',
      Res.Message);
    AssertFalse('No empty folder created',
      DirectoryExists(Root + PathDelim + 'Leer'));
  finally
    Writer := nil;
    if FileExists(NoteFile) then SysUtils.DeleteFile(NoteFile);
    if FileExists(ArchivedJpg) then SysUtils.DeleteFile(ArchivedJpg);
    if FileExists(ArchivedBmp) then SysUtils.DeleteFile(ArchivedBmp);
    if FileExists(JpgFile) then SysUtils.DeleteFile(JpgFile);
    if FileExists(BmpFile) then SysUtils.DeleteFile(BmpFile);
    RemoveDir(ArchiveDir);
    RemoveDir(Pictures);
    RemoveDir(Root);
  end;
end;

initialization
  RegisterTest(TTestAHW52PicturesFrame);

end.
