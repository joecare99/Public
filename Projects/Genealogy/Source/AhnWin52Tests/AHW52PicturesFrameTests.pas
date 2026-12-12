unit AHW52PicturesFrameTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  AHW52PicturesFrame, ExtCtrls, StdCtrls, fpcunit, testregistry;

type
  TTestAHW52PicturesFrame = class(TTestCase)
  published
    procedure TestMainFormStreamsPicturesFrameAndPreservesLayout;
    procedure TestReadOnlyPlaceholderHidesAndClearsAllSlots;
    procedure TestSyntheticJPEGHeaderAndDecodeBounds;
    procedure TestSyntheticAnchoredImageHandles;
    procedure TestSyntheticImageSymlinksAreRefused;
    procedure TestSyntheticImageHardlinkOutsideTenant;
    procedure TestSyntheticImageRootParentSymlink;
    procedure TestSyntheticImageDirectoryPermissionDenied;
  end;

implementation

uses
  Classes, SysUtils, Types, FPImage, FPReadJPEG, FPWriteJPEG,
  {$ifdef windows}Windows,{$endif}
  {$ifdef linux}BaseUnix,{$endif}
  Forms, frmAhnenWinMain;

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
{$packrecords default}

function TestNtOpenFile(out Handle: THandle; Access: LongWord;
  var Attributes: TTestObjectAttributes; var IoStatus: TTestIoStatus;
  Share, Options: LongWord): LongInt; stdcall; external 'ntdll.dll' name 'NtOpenFile';
function TestCreateSymbolicLink(LinkName, TargetName: PWideChar;
  Flags: LongWord): ByteBool; stdcall; external 'kernel32.dll' name 'CreateSymbolicLinkW';
function TestCreateHardLink(LinkName, TargetName: PWideChar;
  Security: Pointer): LongBool; stdcall; external 'kernel32.dll' name 'CreateHardLinkW';

function TestCheckHandle(Handle: THandle; Directory: Boolean): Boolean;
var
  Info: TByHandleFileInformation;
begin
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
  FillChar(NameRecord, SizeOf(NameRecord), 0);
  NameRecord.Len := Length(WideName) * SizeOf(WideChar);
  NameRecord.MaxLen := NameRecord.Len;
  NameRecord.Buffer := PWideChar(WideName);
  FillChar(Attributes, SizeOf(Attributes), 0);
  Attributes.Len := SizeOf(Attributes);
  Attributes.Root := THandle(Parent);
  Attributes.Name := @NameRecord;
  Attributes.Attributes := $40;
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

function TestCreateLink(const LinkPath, TargetPath: string;
  Directory: Boolean): Boolean;
{$ifdef windows}
var
  LinkWide, TargetWide: UnicodeString;
  Flags: LongWord;
{$endif}
begin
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
  Result := GetFileInformationByHandle(THandle(First), A) and
    GetFileInformationByHandle(THandle(Second), B) and
    (A.dwVolumeSerialNumber = B.dwVolumeSerialNumber) and
    (A.nFileIndexHigh = B.nFileIndexHigh) and
    (A.nFileIndexLow = B.nFileIndexLow);
  {$endif}
  {$ifdef linux}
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
  mainForm: TForm1;
  picturesFrame: TAHW52PicturesFrame;
  images: array[0..24] of TImage;
  imageIndex: Integer;
begin
  Application.Initialize;
  mainForm := TForm1.Create(nil);
  try
    picturesFrame := mainForm.PicturesFrame;
    AssertTrue('TabSheet9 should stream its production pictures frame.',
      Assigned(picturesFrame));
    AssertTrue('The pictures frame should be parented by TabSheet9.',
      picturesFrame.Parent = mainForm.TabSheet9);
    AssertEquals('The pictures tab caption should remain unchanged.',
      'Bilder', mainForm.TabSheet9.Caption);
    AssertEquals('The pictures tab image index should remain unchanged.',
      8, mainForm.TabSheet9.ImageIndex);
    AssertEquals('The pictures frame should own all 25 images and 6 labels.',
      31, picturesFrame.ComponentCount);

    images[0] := picturesFrame.Image2;
    images[1] := picturesFrame.Image3;
    images[2] := picturesFrame.Image4;
    images[3] := picturesFrame.Image5;
    images[4] := picturesFrame.Image6;
    images[5] := picturesFrame.Image7;
    images[6] := picturesFrame.Image13;
    images[7] := picturesFrame.Image12;
    images[8] := picturesFrame.Image11;
    images[9] := picturesFrame.Image10;
    images[10] := picturesFrame.Image9;
    images[11] := picturesFrame.Image8;
    images[12] := picturesFrame.Image14;
    images[13] := picturesFrame.Image15;
    images[14] := picturesFrame.Image16;
    images[15] := picturesFrame.Image17;
    images[16] := picturesFrame.Image18;
    images[17] := picturesFrame.Image19;
    images[18] := picturesFrame.Image26;
    images[19] := picturesFrame.Image25;
    images[20] := picturesFrame.Image24;
    images[21] := picturesFrame.Image23;
    images[22] := picturesFrame.Image22;
    images[23] := picturesFrame.Image21;
    images[24] := picturesFrame.Image20;

    for imageIndex := Low(images) to High(images) do
    begin
      AssertTrue('Every picture slot should keep the original click handler.',
        images[imageIndex].OnClick = @picturesFrame.ImageClick);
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
      13, picturesFrame.Image2.Left);
    AssertEquals('The first picture slot should retain its original top.',
      29, picturesFrame.Image2.Top);
    AssertEquals('The final picture slot should retain its original position.',
      909, picturesFrame.Image26.Left);
    AssertEquals('The final picture slot should retain its original top.',
      533, picturesFrame.Image26.Top);
    AssertFalse('Label94 should remain initially hidden.',
      picturesFrame.Label94.Visible);
    AssertFalse('Label96 should remain initially hidden.',
      picturesFrame.Label96.Visible);
    AssertFalse('Label97 should remain initially hidden.',
      picturesFrame.Label97.Visible);
    AssertTrue('The pictures tab show event should route to the frame.',
      mainForm.TabSheet9.OnShow = @picturesFrame.TabSheet9Show);
    AssertTrue('The pictures tab exit event should route to the frame.',
      mainForm.TabSheet9.OnExit = @picturesFrame.TabSheet9Exit);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52PicturesFrame.TestReadOnlyPlaceholderHidesAndClearsAllSlots;
var
  MainForm: TForm1;
  Frame: TAHW52PicturesFrame;
  Status: TLabel;
  I, OriginalCount: Integer;
begin
  Application.Initialize;
  MainForm := TForm1.Create(nil);
  try
    Frame := MainForm.PicturesFrame;
    Frame.Image2.Picture.Bitmap.SetSize(2, 2);
    Frame.Image26.Picture.Bitmap.SetSize(2, 2);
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
    Frame.ImageClick(Frame.Image2);
    Frame.TabSheet9Exit(nil);
    Frame.EnableReadOnlyPlaceholder;
    AssertEquals(OriginalCount + 1, Frame.ComponentCount);
    AssertFalse(Frame.Image26.Visible);
    AssertTrue(Frame.Image26.Picture.Graphic = nil);
  finally
    MainForm.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52PicturesFrame);

end.
