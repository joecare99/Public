unit AHW52PictureGalleryRepository;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SysUtils, AHW52PictureGalleryContracts;

function CreateAHW52PictureGalleryRepository(
  const ATenantDirectory: string): IAHW52PictureGalleryRepository;
function CreateAHW52EditPictureRepository(
  const ATenantDirectory: string): IAHW52EditPictureRepository;

implementation

uses
  Classes
  {$ifdef windows}, Windows{$endif}
  {$ifdef linux}, BaseUnix{$endif};

const
  MaxPictureBytes = 16 * 1024 * 1024;
  MaxPersonPictureBytes = 32 * 1024 * 1024;

{$ifdef windows}
type
  TAHW52UnicodeString = record
    Length, MaximumLength: Word;
    Buffer: PWideChar;
  end;
  PAHW52UnicodeString = ^TAHW52UnicodeString;
  TAHW52ObjectAttributes = record
    Length: LongWord;
    RootDirectory: THandle;
    ObjectName: PAHW52UnicodeString;
    Attributes: LongWord;
    SecurityDescriptor, SecurityQualityOfService: Pointer;
  end;
  TAHW52IoStatusBlock = record
    Status: PtrUInt;
    Information: PtrUInt;
  end;

function AHW52NtOpenFile(out AHandle: THandle; ADesiredAccess: LongWord;
  var AObjectAttributes: TAHW52ObjectAttributes;
  var AIoStatus: TAHW52IoStatusBlock; AShareAccess,
  AOpenOptions: LongWord): LongInt; stdcall;
  external 'ntdll.dll' name 'NtOpenFile';
{$endif}

{$ifdef linux}
function AHW52OpenAt(AParent: cint; AName: PChar; AFlags: cint): cint; cdecl;
  external 'c' name 'openat';
{$endif}

type
  TAHW52PictureGalleryRepository = class(TInterfacedObject,
    IAHW52PictureGalleryRepository, IAHW52EditPictureRepository)
  private
    FTenantDirectory: string;
    function OpenTenantDirectory(const APath: string): PtrInt;
    function PathEntryExists(const APath: string): Boolean;
    function OpenChild(AParent: PtrInt; const AName: string;
      ADirectory: Boolean): PtrInt;
    function IsExpectedHandle(AHandle: PtrInt; ADirectory: Boolean): Boolean;
    function HandleSize(AHandle: PtrInt): QWord;
    function ReadHandle(AHandle: PtrInt; ASize: LongInt): TBytes;
  public
    constructor Create(const ATenantDirectory: string);
    function ReadPersonPictures(APersonNumber: LongInt): TAHW52PictureImages;
    function ReadPersonEditPictures(
      APersonNumber: LongInt): TAHW52EditPictureImages;
  end;

constructor TAHW52PictureGalleryRepository.Create(
  const ATenantDirectory: string);
begin
  inherited Create;
  if Trim(ATenantDirectory) = '' then
    raise EArgumentException.Create('Mandantenverzeichnis fehlt.');
  FTenantDirectory := ExpandFileName(ATenantDirectory);
end;

function TAHW52PictureGalleryRepository.PathEntryExists(
  const APath: string): Boolean;
{$ifdef windows}
var
  WidePath: UnicodeString;
  Attributes: LongWord;
  ErrorCode: LongWord;
{$endif}
{$ifdef linux}
var
  Info: Stat;
  ErrorCode: LongInt;
{$endif}
begin
  {$ifdef windows}
  WidePath := UTF8Decode(APath);
  Attributes := GetFileAttributesW(PWideChar(WidePath));
  if Attributes <> $FFFFFFFF then Exit(True);
  ErrorCode := GetLastError;
  if ErrorCode in [2, 3] then Exit(False);
  RaiseLastOSError(ErrorCode);
  {$endif}
  {$ifdef linux}
  if fpLStat(PChar(APath), Info) = 0 then Exit(True);
  ErrorCode := fpGetErrNo;
  if ErrorCode in [ESysENOENT, ESysENOTDIR] then Exit(False);
  RaiseLastOSError(ErrorCode);
  {$endif}
  Result := False;
end;

function TAHW52PictureGalleryRepository.OpenTenantDirectory(
  const APath: string): PtrInt;
{$ifdef windows}
var
  WidePath: UnicodeString;
  Handle: THandle;
{$endif}
begin
  Result := -1;
  {$ifdef windows}
  WidePath := UTF8Decode(APath);
  Handle := CreateFileW(PWideChar(WidePath), $100080, 7, nil, OPEN_EXISTING,
    FILE_FLAG_BACKUP_SEMANTICS or $200000, 0);
  if Handle = INVALID_HANDLE_VALUE then Exit;
  if IsExpectedHandle(PtrInt(Handle), True) then
    Result := PtrInt(Handle)
  else
    CloseHandle(Handle);
  {$endif}
  {$ifdef linux}
  Result := fpOpen(PChar(APath), O_RDONLY or O_DIRECTORY or O_NOFOLLOW);
  if (Result >= 0) and not IsExpectedHandle(Result, True) then
  begin
    fpClose(Result);
    Result := -1;
  end;
  {$endif}
end;

function TAHW52PictureGalleryRepository.OpenChild(AParent: PtrInt;
  const AName: string; ADirectory: Boolean): PtrInt;
{$ifdef windows}
var
  WideName: UnicodeString;
  NameRecord: TAHW52UnicodeString;
  Attributes: TAHW52ObjectAttributes;
  IoStatus: TAHW52IoStatusBlock;
  Handle: THandle;
  Options: LongWord;
{$endif}
{$ifdef linux}
var
  Flags: cint;
{$endif}
begin
  Result := -1;
  if (AParent < 0) or (AName = '') or (AName = '.') or (AName = '..') or
     (Pos('/', AName) <> 0) or (Pos('\', AName) <> 0) or
     (Pos(':', AName) <> 0) then Exit;
  {$ifdef windows}
  WideName := UTF8Decode(AName);
  FillChar(NameRecord, SizeOf(NameRecord), 0);
  NameRecord.Length := Length(WideName) * SizeOf(WideChar);
  NameRecord.MaximumLength := NameRecord.Length;
  NameRecord.Buffer := PWideChar(WideName);
  FillChar(Attributes, SizeOf(Attributes), 0);
  Attributes.Length := SizeOf(Attributes);
  Attributes.RootDirectory := THandle(AParent);
  Attributes.ObjectName := @NameRecord;
  Attributes.Attributes := $40;
  FillChar(IoStatus, SizeOf(IoStatus), 0);
  Options := $200000 or $20;
  if ADirectory then Options := Options or $1
  else Options := Options or $40;
  if AHW52NtOpenFile(Handle, $100081, Attributes, IoStatus, 7, Options) < 0 then
    Exit;
  if IsExpectedHandle(PtrInt(Handle), ADirectory) then
    Result := PtrInt(Handle)
  else
    CloseHandle(Handle);
  {$endif}
  {$ifdef linux}
  Flags := O_RDONLY or O_NOFOLLOW or O_NONBLOCK;
  if ADirectory then Flags := Flags or O_DIRECTORY;
  Result := AHW52OpenAt(AParent, PChar(AName), Flags);
  if (Result >= 0) and not IsExpectedHandle(Result, ADirectory) then
  begin
    fpClose(Result);
    Result := -1;
  end;
  {$endif}
end;

function TAHW52PictureGalleryRepository.IsExpectedHandle(AHandle: PtrInt;
  ADirectory: Boolean): Boolean;
{$ifdef windows}
var
  Info: TByHandleFileInformation;
{$endif}
{$ifdef linux}
var
  Info: Stat;
{$endif}
begin
  Result := False;
  {$ifdef windows}
  if not GetFileInformationByHandle(THandle(AHandle), Info) then Exit;
  if (Info.dwFileAttributes and $400) <> 0 then Exit;
  Result := ((Info.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) <> 0) =
    ADirectory;
  {$endif}
  {$ifdef linux}
  if fpFStat(AHandle, Info) <> 0 then Exit;
  if ADirectory then
    Result := fpS_ISDIR(Info.st_mode)
  else
    Result := fpS_ISREG(Info.st_mode);
  {$endif}
end;

function TAHW52PictureGalleryRepository.HandleSize(AHandle: PtrInt): QWord;
{$ifdef windows}
var
  Info: TByHandleFileInformation;
{$endif}
{$ifdef linux}
var
  Info: Stat;
{$endif}
begin
  {$ifdef windows}
  if not GetFileInformationByHandle(THandle(AHandle), Info) then
    RaiseLastOSError;
  Result := (QWord(Info.nFileSizeHigh) shl 32) or Info.nFileSizeLow;
  {$endif}
  {$ifdef linux}
  if fpFStat(AHandle, Info) <> 0 then RaiseLastOSError;
  if Info.st_size < 0 then
    raise EFOpenError.Create('Ungueltige Bilddateigroesse.');
  Result := QWord(Info.st_size);
  {$endif}
end;

function TAHW52PictureGalleryRepository.ReadHandle(AHandle: PtrInt;
  ASize: LongInt): TBytes;
var
  Offset, Count: LongInt;
begin
  Result := nil;
  SetLength(Result, ASize);
  Offset := 0;
  while Offset < ASize do
  begin
    Count := FileRead(AHandle, Result[Offset], ASize - Offset);
    if Count <= 0 then
      raise EFOpenError.Create('Bilddatei konnte nicht vollstaendig gelesen werden.');
    Inc(Offset, Count);
  end;
end;

function TAHW52PictureGalleryRepository.ReadPersonPictures(
  APersonNumber: LongInt): TAHW52PictureImages;
var
  TenantHandle, PicturesHandle, ImageHandle: PtrInt;
  PicturesPath, PicturesName, FileName: string;
  Slot: Integer;
  Image: TAHW52PictureImage;
  Size, TotalSize: QWord;

  procedure AddFailure(const AMessage: string);
  begin
    Image.Content := nil;
    Image.ErrorMessage := AMessage;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := Image;
  end;

begin
  Result := nil;
  if APersonNumber <= 0 then Exit;
  TenantHandle := OpenTenantDirectory(FTenantDirectory);
  if TenantHandle < 0 then
    raise EFOpenError.Create('Mandantenverzeichnis kann nicht sicher geoeffnet werden.');
  Initialize(Image);
  PicturesHandle := -1;
  try
    PicturesName := 'Bilder';
    PicturesPath := IncludeTrailingPathDelimiter(FTenantDirectory) + PicturesName;
    if not PathEntryExists(PicturesPath) then
    begin
      PicturesName := 'bilder';
      PicturesPath := IncludeTrailingPathDelimiter(FTenantDirectory) + PicturesName;
      if not PathEntryExists(PicturesPath) then Exit;
    end;
    PicturesHandle := OpenChild(TenantHandle, PicturesName, True);
    if PicturesHandle < 0 then
      raise EFOpenError.Create('Bilderverzeichnis kann nicht sicher geoeffnet werden.');
    TotalSize := 0;
    for Slot := 2 to 26 do
    begin
      FileName := 'b' + IntToStr(APersonNumber) +
        Chr(Ord('a') + Slot - 2) + '.jpg';
      if not FileExists(PicturesPath + PathDelim + FileName) then Continue;
      Image.Slot := Slot;
      Image.DisplayName := FileName;
      Image.Content := nil;
      Image.ErrorMessage := '';
      ImageHandle := OpenChild(PicturesHandle, FileName, False);
      if ImageHandle < 0 then
      begin
        AddFailure('Bilddatei konnte nicht sicher geoeffnet werden.');
        Continue;
      end;
      try
        try
          Size := HandleSize(ImageHandle);
          if (Size = 0) or (Size > MaxPictureBytes) then
          begin
            AddFailure('Bilddateigroesse liegt ausserhalb des erlaubten Bereichs.');
            Continue;
          end;
          if TotalSize + Size > MaxPersonPictureBytes then
          begin
            AddFailure('Gesamtgroesse der Personenbilder ueberschreitet das Limit.');
            Continue;
          end;
          Image.Content := ReadHandle(ImageHandle, LongInt(Size));
          Inc(TotalSize, Size);
          SetLength(Result, Length(Result) + 1);
          Result[High(Result)] := Image;
        except
          on E: Exception do
            AddFailure(E.Message);
        end;
      finally
        {$ifdef windows}CloseHandle(THandle(ImageHandle));{$endif}
        {$ifdef linux}fpClose(ImageHandle);{$endif}
      end;
    end;
  finally
    Finalize(Image);
    if PicturesHandle >= 0 then
    begin
      {$ifdef windows}CloseHandle(THandle(PicturesHandle));{$endif}
      {$ifdef linux}fpClose(PicturesHandle);{$endif}
    end;
    {$ifdef windows}CloseHandle(THandle(TenantHandle));{$endif}
    {$ifdef linux}fpClose(TenantHandle);{$endif}
  end;
end;

function TAHW52PictureGalleryRepository.ReadPersonEditPictures(
  APersonNumber: LongInt): TAHW52EditPictureImages;
var
  TenantHandle, PicturesHandle, ImageHandle: PtrInt;
  PicturesPath, PicturesName, FileName, Extension: string;
  Slot: Integer;
  Image: TAHW52EditPictureImage;
  Size, TotalSize: QWord;

  procedure AddFailure(const AMessage: string);
  begin
    Image.Content := nil;
    Image.ErrorMessage := AMessage;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := Image;
  end;

begin
  Result := nil;
  if APersonNumber <= 0 then Exit;
  TenantHandle := OpenTenantDirectory(FTenantDirectory);
  if TenantHandle < 0 then
    raise EFOpenError.Create('Mandantenverzeichnis kann nicht sicher geoeffnet werden.');
  Initialize(Image);
  PicturesHandle := -1;
  try
    PicturesName := 'bilder';
    PicturesPath := IncludeTrailingPathDelimiter(FTenantDirectory) + PicturesName;
    if not PathEntryExists(PicturesPath) then
    begin
      PicturesName := 'Bilder';
      PicturesPath := IncludeTrailingPathDelimiter(FTenantDirectory) + PicturesName;
      if not PathEntryExists(PicturesPath) then Exit;
    end;
    PicturesHandle := OpenChild(TenantHandle, PicturesName, True);
    if PicturesHandle < 0 then
      raise EFOpenError.Create('Bilderverzeichnis kann nicht sicher geoeffnet werden.');
    TotalSize := 0;
    for Slot := 1 to 26 do
    begin
      Extension := '.jpg';
      FileName := 'b' + IntToStr(APersonNumber) +
        Chr(Ord('a') + Slot - 1) + Extension;
      if not FileExists(PicturesPath + PathDelim + FileName) then
      begin
        Extension := '.bmp';
        FileName := 'b' + IntToStr(APersonNumber) +
          Chr(Ord('a') + Slot - 1) + Extension;
        if not FileExists(PicturesPath + PathDelim + FileName) then Continue;
      end;
      Image.Slot := Slot;
      Image.DisplayName := FileName;
      Image.Content := nil;
      Image.ErrorMessage := '';
      ImageHandle := OpenChild(PicturesHandle, FileName, False);
      if ImageHandle < 0 then
      begin
        AddFailure('Bilddatei konnte nicht sicher geoeffnet werden.');
        Continue;
      end;
      try
        try
          Size := HandleSize(ImageHandle);
          if (Size = 0) or (Size > MaxPictureBytes) then
          begin
            AddFailure('Bilddateigroesse liegt ausserhalb des erlaubten Bereichs.');
            Continue;
          end;
          if TotalSize + Size > MaxPersonPictureBytes then
          begin
            AddFailure('Gesamtgroesse der Personenbilder ueberschreitet das Limit.');
            Continue;
          end;
          Image.Content := ReadHandle(ImageHandle, LongInt(Size));
          Inc(TotalSize, Size);
          SetLength(Result, Length(Result) + 1);
          Result[High(Result)] := Image;
        except
          on E: Exception do
            AddFailure(E.Message);
        end;
      finally
        {$ifdef windows}CloseHandle(THandle(ImageHandle));{$endif}
        {$ifdef linux}fpClose(ImageHandle);{$endif}
      end;
    end;
  finally
    Finalize(Image);
    if PicturesHandle >= 0 then
    begin
      {$ifdef windows}CloseHandle(THandle(PicturesHandle));{$endif}
      {$ifdef linux}fpClose(PicturesHandle);{$endif}
    end;
    {$ifdef windows}CloseHandle(THandle(TenantHandle));{$endif}
    {$ifdef linux}fpClose(TenantHandle);{$endif}
  end;
end;

function CreateAHW52PictureGalleryRepository(
  const ATenantDirectory: string): IAHW52PictureGalleryRepository;
begin
  Result := TAHW52PictureGalleryRepository.Create(ATenantDirectory);
end;

function CreateAHW52EditPictureRepository(
  const ATenantDirectory: string): IAHW52EditPictureRepository;
begin
  Result := TAHW52PictureGalleryRepository.Create(ATenantDirectory);
end;

end.
