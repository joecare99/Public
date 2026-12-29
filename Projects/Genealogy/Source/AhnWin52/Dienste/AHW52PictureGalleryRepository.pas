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
function CreateAHW52PictureWriteRepository(
  const ATenantDirectory: string): IAHW52PictureWriteRepository;

implementation

uses
  Classes, FPImage, FPReadBMP, FPWriteJPEG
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
    IAHW52PictureGalleryRepository, IAHW52EditPictureRepository,
    IAHW52PictureWriteRepository)
  private
    FTenantDirectory: string;
    function OpenTenantDirectory(const APath: string): PtrInt;
    function PathEntryExists(const APath: string): Boolean;
    function OpenChild(AParent: PtrInt; const AName: string;
      ADirectory: Boolean): PtrInt;
    function IsExpectedHandle(AHandle: PtrInt; ADirectory: Boolean): Boolean;
    function HandleSize(AHandle: PtrInt): QWord;
    function ReadHandle(AHandle: PtrInt; ASize: LongInt): TBytes;
    function ResolvePictureFolder(ACreate: Boolean): string;
    function UniqueArchivePath(const AFolder, AFileName: string): string;
    function UniqueTargetPath(const AFolder, ADesiredName: string): string;
    function IsPictureFileName(const AFileName: string): Boolean;
    function ReadFileContent(const AFileName: string; out AContent: TBytes;
      out AMessage: string): Boolean;
    function ConvertBmpContent(const AFileName: string; out AContent: TBytes;
      out AMessage: string): Boolean;
    function WriteNewFile(const APath: string; const AContent: TBytes;
      out AMessage: string): Boolean;
    procedure AddBatchEntry(var AResult: TAHW52PictureBatchResult;
      const ASourceName, ATargetName: string; ASuccess: Boolean;
      const AMessage: string);
    function BuildBatchMessage(
      const AResult: TAHW52PictureBatchResult): string;
  public
    constructor Create(const ATenantDirectory: string);
    function ReadPersonPictures(APersonNumber: LongInt): TAHW52PictureImages;
    function ReadPersonEditPictures(
      APersonNumber: LongInt): TAHW52EditPictureImages;
    function HasAnyPictures: Boolean;
    function AddPersonPicture(APersonNumber: LongInt;
      const ASourceFileName: string): TAHW52PictureWriteResult;
    function RemovePersonPicture(APersonNumber: LongInt;
      ASlot: Integer): TAHW52PictureWriteResult;
    function ConvertBmpToJpeg(
      const ASourceFileName: string): TAHW52PictureWriteResult;
    function RemoveAllPictures(
      const AArchiveFolderName: string): TAHW52PictureBatchResult;
    function ImportPictures(
      const ASourceDirectory: string): TAHW52PictureBatchResult;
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
  Info := Default(Stat);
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
  NameRecord := Default(TAHW52UnicodeString);
  FillChar(NameRecord, SizeOf(NameRecord), 0);
  NameRecord.Length := Length(WideName) * SizeOf(WideChar);
  NameRecord.MaximumLength := NameRecord.Length;
  NameRecord.Buffer := PWideChar(WideName);
  Attributes := Default(TAHW52ObjectAttributes);
  FillChar(Attributes, SizeOf(Attributes), 0);
  Attributes.Length := SizeOf(Attributes);
  Attributes.RootDirectory := THandle(AParent);
  Attributes.ObjectName := @NameRecord;
  Attributes.Attributes := $40;
  IoStatus := Default(TAHW52IoStatusBlock);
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
  Info := Default(TByHandleFileInformation);
  if not GetFileInformationByHandle(THandle(AHandle), Info) then Exit;
  if (Info.dwFileAttributes and $400) <> 0 then Exit;
  Result := ((Info.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) <> 0) =
    ADirectory;
  {$endif}
  {$ifdef linux}
  Info := Default(Stat);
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
  Info := Default(TByHandleFileInformation);
  if not GetFileInformationByHandle(THandle(AHandle), Info) then
    RaiseLastOSError;
  Result := (QWord(Info.nFileSizeHigh) shl 32) or Info.nFileSizeLow;
  {$endif}
  {$ifdef linux}
  Info := Default(Stat);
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

function TAHW52PictureGalleryRepository.ResolvePictureFolder(
  ACreate: Boolean): string;
var
  Lower, Upper: string;
begin
  Lower := IncludeTrailingPathDelimiter(FTenantDirectory) + 'bilder';
  Upper := IncludeTrailingPathDelimiter(FTenantDirectory) + 'Bilder';
  if DirectoryExists(Lower) then Exit(Lower);
  if DirectoryExists(Upper) then Exit(Upper);
  if not ACreate then Exit('');
  if not ForceDirectories(Lower) then
    raise EFOpenError.Create('Bilderverzeichnis kann nicht angelegt werden.');
  Result := Lower;
end;

function TAHW52PictureGalleryRepository.UniqueArchivePath(
  const AFolder, AFileName: string): string;
var
  Stem, Ext, Candidate: string;
  Index: Integer;
begin
  Stem := '_' + Copy(ChangeFileExt(AFileName, ''), 2, MaxInt);
  Ext := ExtractFileExt(AFileName);
  Candidate := IncludeTrailingPathDelimiter(AFolder) + Stem + Ext;
  Index := 1;
  while FileExists(Candidate) do
  begin
    Candidate := IncludeTrailingPathDelimiter(AFolder) + Stem + '_' +
      IntToStr(Index) + Ext;
    Inc(Index);
  end;
  Result := Candidate;
end;

function TAHW52PictureGalleryRepository.UniqueTargetPath(
  const AFolder, ADesiredName: string): string;
var
  Stem, Ext, Candidate: string;
  Index: Integer;
begin
  Candidate := IncludeTrailingPathDelimiter(AFolder) + ADesiredName;
  if not PathEntryExists(Candidate) then Exit(Candidate);
  Stem := ChangeFileExt(ADesiredName, '');
  Ext := ExtractFileExt(ADesiredName);
  Index := 1;
  repeat
    Candidate := IncludeTrailingPathDelimiter(AFolder) + Stem + '_' +
      IntToStr(Index) + Ext;
    Inc(Index);
  until not PathEntryExists(Candidate);
  Result := Candidate;
end;

function TAHW52PictureGalleryRepository.IsPictureFileName(
  const AFileName: string): Boolean;
var
  Ext: string;
begin
  Ext := LowerCase(ExtractFileExt(AFileName));
  Result := (Ext = '.jpg') or (Ext = '.jpeg') or (Ext = '.bmp');
end;

function TAHW52PictureGalleryRepository.ReadFileContent(
  const AFileName: string; out AContent: TBytes;
  out AMessage: string): Boolean;
var
  Stream: TFileStream;
begin
  Result := False;
  AContent := nil;
  AMessage := '';
  if not FileExists(AFileName) then
  begin
    AMessage := 'Die ausgewählte Bilddatei wurde nicht gefunden.';
    Exit;
  end;
  try
    Stream := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyWrite);
    try
      if (Stream.Size <= 0) or (Stream.Size > MaxPictureBytes) then
      begin
        AMessage :=
          'Die Bilddateigröße liegt außerhalb des erlaubten Bereichs.';
        Exit;
      end;
      SetLength(AContent, Stream.Size);
      Stream.ReadBuffer(AContent[0], Length(AContent));
      Result := True;
    finally
      Stream.Free;
    end;
  except
    on E: Exception do
    begin
      AContent := nil;
      AMessage := E.Message;
    end;
  end;
end;

function TAHW52PictureGalleryRepository.ConvertBmpContent(
  const AFileName: string; out AContent: TBytes;
  out AMessage: string): Boolean;
var
  Source: TMemoryStream;
  Image: TFPMemoryImage;
  Reader: TFPReaderBMP;
  Writer: TFPWriterJPEG;
  Output: TMemoryStream;
  Bytes: TBytes;
begin
  Result := False;
  AContent := nil;
  AMessage := '';
  if not SameText(ExtractFileExt(AFileName), '.bmp') then
  begin
    AMessage := 'Nur BMP-Dateien können in JPEG umgewandelt werden.';
    Exit;
  end;
  if not ReadFileContent(AFileName, Bytes, AMessage) then Exit;

  Source := TMemoryStream.Create;
  Image := nil;
  Reader := nil;
  Writer := nil;
  Output := nil;
  try
    if Length(Bytes) > 0 then
      Source.WriteBuffer(Bytes[0], Length(Bytes));
    Source.Position := 0;
    Image := TFPMemoryImage.Create(0, 0);
    Reader := TFPReaderBMP.Create;
    Writer := TFPWriterJPEG.Create;
    Output := TMemoryStream.Create;
    try
      Image.LoadFromStream(Source, Reader);
      Writer.CompressionQuality := 50;
      Image.SaveToStream(Output, Writer);
      if (Output.Size <= 0) or (Output.Size > MaxPictureBytes) then
      begin
        AMessage :=
          'Die erzeugte JPEG-Datei liegt außerhalb des erlaubten Bereichs.';
        Exit;
      end;
      SetLength(AContent, Output.Size);
      Output.Position := 0;
      Output.ReadBuffer(AContent[0], Length(AContent));
      Result := True;
    except
      on E: Exception do
      begin
        AContent := nil;
        AMessage := E.Message;
        Result := False;
      end;
    end;
  finally
    Output.Free;
    Writer.Free;
    Reader.Free;
    Image.Free;
    Source.Free;
  end;
end;

function TAHW52PictureGalleryRepository.WriteNewFile(
  const APath: string; const AContent: TBytes;
  out AMessage: string): Boolean;
var
  Stream: TFileStream;
  Created: Boolean;
begin
  Result := False;
  AMessage := '';
  Created := False;
  try
    Stream := TFileStream.Create(APath, fmCreate);
    Created := True;
    try
      if Length(AContent) > 0 then
        Stream.WriteBuffer(AContent[0], Length(AContent));
    finally
      Stream.Free;
    end;
    Result := True;
  except
    on E: Exception do
    begin
      if Created and FileExists(APath) then SysUtils.DeleteFile(APath);
      AMessage := E.Message;
    end;
  end;
end;

procedure TAHW52PictureGalleryRepository.AddBatchEntry(
  var AResult: TAHW52PictureBatchResult; const ASourceName, ATargetName: string;
  ASuccess: Boolean; const AMessage: string);
var
  Entry: TAHW52PictureBatchEntry;
begin
  Entry := Default(TAHW52PictureBatchEntry);
  Entry.SourceName := ASourceName;
  Entry.TargetName := ATargetName;
  Entry.Success := ASuccess;
  Entry.Message := AMessage;
  SetLength(AResult.Entries, Length(AResult.Entries) + 1);
  AResult.Entries[High(AResult.Entries)] := Entry;
  if ASuccess then
    Inc(AResult.ProcessedCount)
  else
    Inc(AResult.FailedCount);
end;

function TAHW52PictureGalleryRepository.BuildBatchMessage(
  const AResult: TAHW52PictureBatchResult): string;

  procedure AddLine(const ALine: string);
  begin
    if Result <> '' then Result := Result + LineEnding;
    Result := Result + ALine;
  end;

var
  I: Integer;
begin
  Result := '';
  if AResult.TargetName <> '' then
    AddLine('Ziel: ' + AResult.TargetName);
  AddLine(Format('%d Bild(er) verarbeitet, %d Fehler.',
    [AResult.ProcessedCount, AResult.FailedCount]));
  if AResult.SkippedCount > 0 then
    AddLine(Format('%d Datei(en) übersprungen.', [AResult.SkippedCount]));
  for I := 0 to High(AResult.Entries) do
  begin
    if AResult.Entries[I].Success then
    begin
      if AResult.Entries[I].TargetName <> '' then
        AddLine('OK: ' + AResult.Entries[I].SourceName + ' -> ' +
          AResult.Entries[I].TargetName)
      else
        AddLine('OK: ' + AResult.Entries[I].SourceName);
    end
    else
      AddLine('Fehler: ' + AResult.Entries[I].SourceName + ': ' +
        AResult.Entries[I].Message);
  end;
end;

function TAHW52PictureGalleryRepository.HasAnyPictures: Boolean;
var
  Folder: string;
  Search: TSearchRec;
begin
  Result := False;
  Folder := ResolvePictureFolder(False);
  if Folder = '' then Exit;
  if FindFirst(IncludeTrailingPathDelimiter(Folder) + '*.*', faAnyFile,
    Search) = 0 then
  try
    repeat
      if ((Search.Attr and faDirectory) = 0) and
         IsPictureFileName(Search.Name) then
      begin
        Result := True;
        Break;
      end;
    until FindNext(Search) <> 0;
  finally
    SysUtils.FindClose(Search);
  end;
end;

function TAHW52PictureGalleryRepository.ConvertBmpToJpeg(
  const ASourceFileName: string): TAHW52PictureWriteResult;
var
  Folder, ErrorMessage, TargetPath: string;
  Content: TBytes;
begin
  Result := Default(TAHW52PictureWriteResult);
  try
    if not FileExists(ASourceFileName) then
    begin
      Result.Message := 'Die ausgewählte Bilddatei wurde nicht gefunden.';
      Exit;
    end;
    if not ConvertBmpContent(ASourceFileName, Content, ErrorMessage) then
    begin
      Result.Message := 'BMP konnte nicht in JPEG konvertiert werden: ' +
        ErrorMessage;
      Exit;
    end;
    Folder := ResolvePictureFolder(True);
    TargetPath := UniqueTargetPath(Folder,
      ChangeFileExt(ExtractFileName(ASourceFileName), '.jpg'));
    if not WriteNewFile(TargetPath, Content, ErrorMessage) then
    begin
      Result.Message := 'Bild konnte nicht gespeichert werden: ' +
        ErrorMessage;
      Exit;
    end;
    Result.Success := True;
    Result.FileName := ExtractFileName(TargetPath);
  except
    on E: Exception do
    begin
      Result.Success := False;
      Result.Message := 'BMP konnte nicht in JPEG konvertiert werden: ' +
        E.Message;
    end;
  end;
end;

function TAHW52PictureGalleryRepository.RemoveAllPictures(
  const AArchiveFolderName: string): TAHW52PictureBatchResult;
var
  Name, Folder, TargetDir, SourcePath, TargetPath: string;
  Files: TStringList;
  Search: TSearchRec;
  I: Integer;
  CreatedTarget: Boolean;

  function IsValidFolderName(const AValue: string): Boolean;
  const
    InvalidChars = ['/', '\', ':', '*', '?', '"', '<', '>', '|'];
  var
    J: Integer;
  begin
    Result := (AValue <> '') and (AValue <> '.') and (AValue <> '..') and
      (Length(AValue) <= 120) and
      (AValue[Length(AValue)] <> '.') and
      (AValue[Length(AValue)] <> ' ');
    if not Result then Exit;
    for J := 1 to Length(AValue) do
      if (AValue[J] in InvalidChars) or (AValue[J] < ' ') then
        Exit(False);
  end;

begin
  Result := Default(TAHW52PictureBatchResult);
  CreatedTarget := False;
  TargetDir := '';
  try
    Name := Trim(AArchiveFolderName);
    if not IsValidFolderName(Name) then
    begin
      Result.Message := 'Ungültiger Ordnername.';
      Exit;
    end;
    Folder := ResolvePictureFolder(False);
    if Folder = '' then
    begin
      Result.Message := 'Keine Bilder vorhanden.';
      Exit;
    end;
    Files := TStringList.Create;
    try
      Files.Sorted := True;
      if FindFirst(IncludeTrailingPathDelimiter(Folder) + '*.*', faAnyFile,
        Search) = 0 then
      try
        repeat
          if ((Search.Attr and faDirectory) = 0) and
             IsPictureFileName(Search.Name) then
            Files.Add(Search.Name);
        until FindNext(Search) <> 0;
      finally
        SysUtils.FindClose(Search);
      end;
      if Files.Count = 0 then
      begin
        Result.Message := 'Keine Bilder vorhanden.';
        Exit;
      end;
      TargetDir := IncludeTrailingPathDelimiter(FTenantDirectory) + Name;
      if PathEntryExists(TargetDir) then
      begin
        Result.Message := 'Ordner ' + Name + ' existiert bereits.';
        Exit;
      end;
      if not CreateDir(TargetDir) then
      begin
        Result.Message := 'Ordner ' + Name + ' konnte nicht angelegt werden.';
        Exit;
      end;
      CreatedTarget := True;
      Result.TargetName := Name;
      for I := 0 to Files.Count - 1 do
      begin
        SourcePath := IncludeTrailingPathDelimiter(Folder) + Files[I];
        TargetPath := IncludeTrailingPathDelimiter(TargetDir) + Files[I];
        if RenameFile(SourcePath, TargetPath) then
          AddBatchEntry(Result, Files[I], Files[I], True, '')
        else
          AddBatchEntry(Result, Files[I], '', False,
            'Datei konnte nicht verschoben werden.');
      end;
      if Result.ProcessedCount = 0 then
        RemoveDir(TargetDir);
      Result.Success := (Result.FailedCount = 0) and
        (Result.ProcessedCount > 0);
      Result.Message := BuildBatchMessage(Result);
    finally
      Files.Free;
    end;
  except
    on E: Exception do
    begin
      if CreatedTarget and (Result.ProcessedCount = 0) and
         (TargetDir <> '') then
        RemoveDir(TargetDir);
      Result.Success := False;
      Result.Message := 'Bilder konnten nicht entfernt werden: ' + E.Message;
    end;
  end;
end;

function TAHW52PictureGalleryRepository.ImportPictures(
  const ASourceDirectory: string): TAHW52PictureBatchResult;
var
  SourceDir, DestFolder, SourcePath, TargetPath, FileName, Base, Ext,
    DesiredName, ErrorMessage: string;
  Files: TStringList;
  Search: TSearchRec;
  I: Integer;
  HasSupported: Boolean;
  Content: TBytes;
begin
  Result := Default(TAHW52PictureBatchResult);
  try
    if Trim(ASourceDirectory) = '' then
    begin
      Result.Message := 'Kein Quellverzeichnis angegeben.';
      Exit;
    end;
    if not DirectoryExists(ASourceDirectory) then
    begin
      Result.Message := 'Quellverzeichnis wurde nicht gefunden.';
      Exit;
    end;
    SourceDir := ExcludeTrailingPathDelimiter(
      ExpandFileName(ASourceDirectory));
    Files := TStringList.Create;
    try
      Files.Sorted := True;
      if FindFirst(IncludeTrailingPathDelimiter(SourceDir) + '*.*', faAnyFile,
        Search) = 0 then
      try
        repeat
          if (Search.Attr and faDirectory) = 0 then
            Files.Add(Search.Name);
        until FindNext(Search) <> 0;
      finally
        SysUtils.FindClose(Search);
      end;
      HasSupported := False;
      for I := 0 to Files.Count - 1 do
      begin
        Ext := LowerCase(ExtractFileExt(Files[I]));
        if (Ext = '.jpg') or (Ext = '.jpeg') or (Ext = '.bmp') then
        begin
          HasSupported := True;
          Break;
        end;
      end;
      if not HasSupported then
      begin
        Result.SkippedCount := Files.Count;
        Result.Message := 'Keine Bilder gefunden.';
        Exit;
      end;

      DestFolder := ResolvePictureFolder(True);
      Result.TargetName := ExtractFileName(
        ExcludeTrailingPathDelimiter(DestFolder));
      for I := 0 to Files.Count - 1 do
      begin
        FileName := Files[I];
        Ext := LowerCase(ExtractFileExt(FileName));
        if (Ext <> '.jpg') and (Ext <> '.jpeg') and (Ext <> '.bmp') then
        begin
          Inc(Result.SkippedCount);
          Continue;
        end;
        SourcePath := IncludeTrailingPathDelimiter(SourceDir) + FileName;
        Base := ChangeFileExt(FileName, '');
        if Ext = '.bmp' then
        begin
          DesiredName := Base + 'ba.jpg';
          if not ConvertBmpContent(SourcePath, Content, ErrorMessage) then
          begin
            AddBatchEntry(Result, FileName, '', False,
              'BMP konnte nicht in JPEG konvertiert werden: ' + ErrorMessage);
            Continue;
          end;
        end
        else
        begin
          DesiredName := Base + '.jpg';
          TargetPath := IncludeTrailingPathDelimiter(DestFolder) + DesiredName;
          if SameText(ExpandFileName(SourcePath), ExpandFileName(TargetPath)) then
          begin
            Inc(Result.SkippedCount);
            Continue;
          end;
          if not ReadFileContent(SourcePath, Content, ErrorMessage) then
          begin
            AddBatchEntry(Result, FileName, '', False, ErrorMessage);
            Continue;
          end;
        end;
        TargetPath := UniqueTargetPath(DestFolder, DesiredName);
        if not WriteNewFile(TargetPath, Content, ErrorMessage) then
        begin
          AddBatchEntry(Result, FileName, '', False, ErrorMessage);
          Continue;
        end;
        AddBatchEntry(Result, FileName, ExtractFileName(TargetPath), True, '');
      end;
      Result.Success := Result.FailedCount = 0;
      Result.Message := BuildBatchMessage(Result);
    finally
      Files.Free;
    end;
  except
    on E: Exception do
    begin
      Result.Success := False;
      Result.Message := string('Bilder konnten nicht übernommen werden: ') + E.Message;
    end;
  end;
end;

function TAHW52PictureGalleryRepository.AddPersonPicture(
  APersonNumber: LongInt; const ASourceFileName: string): TAHW52PictureWriteResult;
var
  SourceExt, Folder, DestName, DestPath, Letter: string;
  Source: TFileStream;
  Content: TBytes;
  I, Slot: Integer;
begin
  Result := Default(TAHW52PictureWriteResult);
  try
    if APersonNumber <= 0 then
    begin
      Result.Message := 'Ungültige Personennummer.';
      Exit;
    end;
    SourceExt := LowerCase(ExtractFileExt(ASourceFileName));
    if SourceExt = '.jpeg' then SourceExt := '.jpg';
    if (SourceExt <> '.jpg') and (SourceExt <> '.bmp') then
    begin
      Result.Message := 'Nur JPG- und BMP-Bilder werden unterstützt.';
      Exit;
    end;
    if not FileExists(ASourceFileName) then
    begin
      Result.Message := 'Die ausgewählte Bilddatei wurde nicht gefunden.';
      Exit;
    end;
    Source := TFileStream.Create(ASourceFileName, fmOpenRead or fmShareDenyWrite);
    try
      if (Source.Size <= 0) or (Source.Size > MaxPictureBytes) then
      begin
        Result.Message := 'Die Bilddateigröße liegt außerhalb des erlaubten Bereichs.';
        Exit;
      end;
      Content := nil;
      SetLength(Content, Source.Size);
      Source.ReadBuffer(Content[0], Length(Content));
    finally
      Source.Free;
    end;

    Folder := ResolvePictureFolder(True);
    Slot := 0;
    Letter := '';
    for I := 0 to 25 do
    begin
      Letter := Chr(Ord('a') + I);
      if not FileExists(IncludeTrailingPathDelimiter(Folder) + 'b' +
        IntToStr(APersonNumber) + Letter + '.jpg') and
        not FileExists(IncludeTrailingPathDelimiter(Folder) + 'b' +
        IntToStr(APersonNumber) + Letter + '.bmp') then
      begin
        Slot := I + 1;
        Break;
      end;
    end;
    if Slot = 0 then
    begin
      Result.Message := 'Alle 26 Bildplätze dieser Person sind belegt.';
      Exit;
    end;
    DestName := 'b' + IntToStr(APersonNumber) + Letter + SourceExt;
    DestPath := IncludeTrailingPathDelimiter(Folder) + DestName;
    if FileExists(DestPath) then
    begin
      Result.Message := 'Die Zieldatei ist bereits vorhanden.';
      Exit;
    end;
    try
      Source := TFileStream.Create(DestPath, fmCreate);
      try
        Source.WriteBuffer(Content[0], Length(Content));
      finally
        Source.Free;
      end;
    except
      if FileExists(DestPath) then SysUtils.DeleteFile(DestPath);
      raise;
    end;
    Result.Success := True;
    Result.Slot := Slot;
    Result.FileName := DestName;
  except
    on E: Exception do
    begin
      Result.Success := False;
      Result.Message := string('Bild konnte nicht übernommen werden: ') + E.Message;
    end;
  end;
end;

function TAHW52PictureGalleryRepository.RemovePersonPicture(
  APersonNumber: LongInt; ASlot: Integer): TAHW52PictureWriteResult;
var
  Folder, Letter, Ext, FileName, SourcePath, ArchivePath, Archived: string;
  I: Integer;
begin
  Result := Default(TAHW52PictureWriteResult);
  try
    if APersonNumber <= 0 then
    begin
      Result.Message := 'Ungültige Personennummer.';
      Exit;
    end;
    if (ASlot < 1) or (ASlot > 26) then
    begin
      Result.Message := 'Ungültiger Bildplatz.';
      Exit;
    end;
    Folder := ResolvePictureFolder(False);
    if Folder = '' then
    begin
      Result.Message := 'Kein Bilderverzeichnis vorhanden.';
      Exit;
    end;
    Letter := Chr(Ord('a') + ASlot - 1);
    Archived := '';
    for I := 0 to 1 do
    begin
      if I = 0 then Ext := '.jpg' else Ext := '.bmp';
      FileName := 'b' + IntToStr(APersonNumber) + Letter + Ext;
      SourcePath := IncludeTrailingPathDelimiter(Folder) + FileName;
      if not FileExists(SourcePath) then Continue;
      ArchivePath := UniqueArchivePath(Folder, FileName);
      if not RenameFile(SourcePath, ArchivePath) then
      begin
        Result.Message := 'Bild konnte nicht archiviert werden: ' + FileName;
        Exit;
      end;
      if Archived <> '' then Archived := Archived + '; ';
      Archived := Archived + ExtractFileName(ArchivePath);
    end;
    if Archived = '' then
    begin
      Result.Message := 'Kein Bild vorhanden.';
      Exit;
    end;
    Result.Success := True;
    Result.Slot := ASlot;
    Result.FileName := Archived;
  except
    on E: Exception do
    begin
      Result.Success := False;
      Result.Message := 'Bild konnte nicht entfernt werden: ' + E.Message;
    end;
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

function CreateAHW52PictureWriteRepository(
  const ATenantDirectory: string): IAHW52PictureWriteRepository;
begin
  Result := TAHW52PictureGalleryRepository.Create(ATenantDirectory);
end;

end.
