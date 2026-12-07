unit DBParadoxMemo;

{$mode objfpc}{$H+}

interface

uses
  SysUtils;

type
  EDBParadoxMemoError = class(Exception);
  EDBParadoxMemoUnsupported = class(EDBParadoxMemoError);

  TDBParadoxMemoWriter = class
  private
    FMemoFileName: string;
    FEncryption: Cardinal;
    FMemoFile: TBytes;
    FLoaded: Boolean;
    FChanged: Boolean;
    FModificationCount: Word;
    FSuballocatedBlockOffset: SizeInt;
    FSuballocatedBlobCount: Integer;
    FSuballocatedUsedUnits: Integer;
    procedure LoadMemoFile;
    procedure AdvanceModificationCount;
    function Append(const Contents: TBytes): Cardinal;
    function AppendSuballocated(var MemoFile: TBytes;
      const Contents: TBytes): Cardinal;
    procedure ValidateInlineReference(const Contents: TBytes;
      FieldLength: SizeInt; const FieldName: string);
    procedure Initialize;
  public
    constructor Create(const AMemoFileName: string; AEncryption: Cardinal); overload;
    constructor Create(const AMemoData: TBytes; AEncryption: Cardinal); overload;
    function CopyMemoFile: TBytes;
    function EncodeText(const Value: UnicodeString; FieldLength: SizeInt;
      const FieldName: string): TBytes;
    function EncodeBinary(const Value: TBytes; FieldLength: SizeInt;
      const FieldName: string; Graphic: Boolean = False): TBytes;
    procedure Save;
    property Changed: Boolean read FChanged;
  end;

function ReadDBParadoxMemo(const MemoFileName: string; Encryption: Cardinal;
  const FieldData: TBytes; Graphic: Boolean = False;
  BinaryPayload: Boolean = False): TBytes;
function DecodeDBParadoxMemoText(const Data: TBytes): UnicodeString;
function ReadDBParadoxEncryption(const DatabaseFileName: string): Cardinal;
function EncodeDBParadoxBinaryValue(const Data: TBytes): UnicodeString;
function DecodeDBParadoxBinaryValue(const Value: UnicodeString): TBytes;

implementation

uses
  Classes, DBParadoxBlockCipher;

const
  MemoBlockSize = 4096;
  MemoBlockHeaderSize = 9;
  InlineReferenceSize = 10;
  SuballocatedBlockHeaderSize = 12;
  SuballocatedSlotSize = 5;
  SuballocatedSlotCount = 64;
  SuballocatedDataStartUnit = 21;
  SuballocatedDataUnitSize = 16;
  MaximumSuballocatedBlobSize = 2048;
  ParadoxMemoType = $0C;
  ParadoxBlobType = $0D;
  ParadoxFormattedMemoType = $0E;
  ParadoxOleType = $0F;
  ParadoxGraphicType = $10;

function ReadUInt16LE(const Data: TBytes; Offset: SizeInt): Word;
begin
  if (Offset < 0) or (Offset + 1 >= Length(Data)) then
    raise EDBParadoxMemoError.Create('A memo field contains a truncated word.');
  Result := Word(Data[Offset]) or (Word(Data[Offset + 1]) shl 8);
end;

function ReadUInt32LE(const Data: TBytes; Offset: SizeInt): Cardinal;
begin
  if (Offset < 0) or (Offset + 3 >= Length(Data)) then
    raise EDBParadoxMemoError.Create('A memo field contains a truncated integer.');
  Result := Cardinal(Data[Offset]) or (Cardinal(Data[Offset + 1]) shl 8) or
    (Cardinal(Data[Offset + 2]) shl 16) or
    (Cardinal(Data[Offset + 3]) shl 24);
end;

procedure WriteUInt16LE(var Data: TBytes; Offset: SizeInt; Value: Word);
begin
  Data[Offset] := Byte(Value);
  Data[Offset + 1] := Byte(Value shr 8);
end;

procedure WriteUInt32LE(var Data: TBytes; Offset: SizeInt; Value: Cardinal);
begin
  Data[Offset] := Byte(Value);
  Data[Offset + 1] := Byte(Value shr 8);
  Data[Offset + 2] := Byte(Value shr 16);
  Data[Offset + 3] := Byte(Value shr 24);
end;

function CopyBytes(const Data: TBytes): TBytes;
begin
  Result := Copy(Data, 0, Length(Data));
end;

function EncodeWindows1252(const Value: UnicodeString): TBytes;
var
  Index: SizeInt;
  CodePoint: Cardinal;
begin
  Result := nil;
  SetLength(Result, Length(Value));
  for Index := 1 to Length(Value) do
  begin
    CodePoint := Ord(Value[Index]);
    if (CodePoint <= $7F) or ((CodePoint >= $A0) and (CodePoint <= $FF)) then
      Result[Index - 1] := Byte(CodePoint)
    else
      case CodePoint of
        $20AC: Result[Index - 1] := $80;
        $201A: Result[Index - 1] := $82;
        $0192: Result[Index - 1] := $83;
        $201E: Result[Index - 1] := $84;
        $2026: Result[Index - 1] := $85;
        $2020: Result[Index - 1] := $86;
        $2021: Result[Index - 1] := $87;
        $02C6: Result[Index - 1] := $88;
        $2030: Result[Index - 1] := $89;
        $0160: Result[Index - 1] := $8A;
        $2039: Result[Index - 1] := $8B;
        $0152: Result[Index - 1] := $8C;
        $017D: Result[Index - 1] := $8E;
        $2018: Result[Index - 1] := $91;
        $2019: Result[Index - 1] := $92;
        $201C: Result[Index - 1] := $93;
        $201D: Result[Index - 1] := $94;
        $2022: Result[Index - 1] := $95;
        $2013: Result[Index - 1] := $96;
        $2014: Result[Index - 1] := $97;
        $02DC: Result[Index - 1] := $98;
        $2122: Result[Index - 1] := $99;
        $0161: Result[Index - 1] := $9A;
        $203A: Result[Index - 1] := $9B;
        $0153: Result[Index - 1] := $9C;
        $017E: Result[Index - 1] := $9E;
        $0178: Result[Index - 1] := $9F;
      else
        raise EDBParadoxMemoUnsupported.CreateFmt(
          'Character U+%.4x cannot be represented in Paradox memo field.',
          [CodePoint]);
      end;
  end;
end;

function DecodeWindows1252(const Data: TBytes): UnicodeString;
const
  Cp1252: array[$80..$9F] of Word = (
    $20AC, $0081, $201A, $0192, $201E, $2026, $2020, $2021,
    $02C6, $2030, $0160, $2039, $0152, $008D, $017D, $008F,
    $0090, $2018, $2019, $201C, $201D, $2022, $2013, $2014,
    $02DC, $2122, $0161, $203A, $0153, $009D, $017E, $0178);
var
  Index: SizeInt;
  CodePoint: Word;
begin
  SetLength(Result, Length(Data));
  for Index := 0 to High(Data) do
  begin
    if (Data[Index] >= $80) and (Data[Index] <= $9F) then
      CodePoint := Cp1252[Data[Index]]
    else
      CodePoint := Data[Index];
    Result[Index + 1] := WideChar(CodePoint);
  end;
end;

function DecodeDBParadoxMemoText(const Data: TBytes): UnicodeString;
begin
  Result := DecodeWindows1252(Data);
end;

function ReadDBParadoxEncryption(const DatabaseFileName: string): Cardinal;
var
  Stream: TFileStream;
  HeaderValue: TBytes;
  Marker: Cardinal;
begin
  Result := 0;
  Stream := TFileStream.Create(DatabaseFileName, fmOpenRead or fmShareDenyNone);
  try
    if Stream.Size < $29 then
      raise EDBParadoxMemoError.Create('The Paradox database header is truncated.');
    SetLength(HeaderValue, 4);
    Stream.Position := $25;
    Stream.ReadBuffer(HeaderValue[0], Length(HeaderValue));
    Marker := ReadUInt32LE(HeaderValue, 0);
    Result := Marker;
    if Marker = $FF00FF00 then
    begin
      if Stream.Size < $60 then
        raise EDBParadoxMemoError.Create(
          'The encrypted Paradox database header is truncated.');
      Stream.Position := $5C;
      Stream.ReadBuffer(HeaderValue[0], Length(HeaderValue));
      Result := ReadUInt32LE(HeaderValue, 0);
    end;
  finally
    Stream.Free;
  end;
end;

function EncodeDBParadoxBinaryValue(const Data: TBytes): UnicodeString;
var
  Index: SizeInt;
begin
  SetLength(Result, Length(Data));
  for Index := 0 to High(Data) do
    Result[Index + 1] := WideChar(Data[Index]);
end;

function DecodeDBParadoxBinaryValue(const Value: UnicodeString): TBytes;
var
  Index: SizeInt;
begin
  Result := nil;
  SetLength(Result, Length(Value));
  for Index := 1 to Length(Value) do
  begin
    if Ord(Value[Index]) > 255 then
      raise EDBParadoxMemoError.Create(
        'A binary memo value contains a character outside the byte range.');
    Result[Index - 1] := Byte(Ord(Value[Index]));
  end;
end;

function NormalizeLineEndings(const Value: UnicodeString): UnicodeString;
var
  Index: SizeInt;
begin
  Result := '';
  Index := 1;
  while Index <= Length(Value) do
  begin
    if Value[Index] = #13 then
    begin
      Result := Result + #13#10;
      if (Index < Length(Value)) and (Value[Index + 1] = #10) then
        Inc(Index);
    end
    else if Value[Index] = #10 then
      Result := Result + #13#10
    else
      Result := Result + Value[Index];
    Inc(Index);
  end;
end;

function ReadMemoRange(const Data: TBytes; Offset: Cardinal;
  Count: SizeInt): TBytes;
begin
  if (Count < 0) or (QWord(Offset) > QWord(High(SizeInt))) or
    (Count > Length(Data)) or (SizeInt(Offset) > Length(Data) - Count) then
    raise EDBParadoxMemoError.Create(
      'A Paradox memo reference extends beyond the .MB file.');
  SetLength(Result, Count);
  if Count > 0 then
    Move(Data[SizeInt(Offset)], Result[0], Count);
end;

function ReadDBParadoxMemo(const MemoFileName: string; Encryption: Cardinal;
  const FieldData: TBytes; Graphic, BinaryPayload: Boolean): TBytes;
var
  MemoFile: TBytes;
  LeaderLength, PayloadLength, ValueLength, Index: SizeInt;
  RawSize, Location, Offset, StoredSize: Cardinal;
  BlobIndex: Byte;
  BlockType, HeaderLength: Byte;
  DataOffset: SizeInt;
  PointerData: TBytes;
begin
  Result := nil;
  if Length(FieldData) < InlineReferenceSize then
    raise EDBParadoxMemoError.Create(
      'A Paradox memo/blob reference must contain at least ten bytes.');
  LeaderLength := Length(FieldData) - InlineReferenceSize;
  RawSize := ReadUInt32LE(FieldData, LeaderLength + 4);
  if RawSize = 0 then
    Exit;
  if Graphic then
  begin
    if RawSize < 8 then
      raise EDBParadoxMemoError.Create(
        'A Paradox graphic reference has an invalid size.');
    PayloadLength := RawSize - 8;
  end
  else
    PayloadLength := RawSize;
  if PayloadLength <= LeaderLength then
  begin
    SetLength(Result, PayloadLength);
    if PayloadLength > 0 then
      Move(FieldData[0], Result[0], PayloadLength);
    Exit;
  end;

  Location := ReadUInt32LE(FieldData, LeaderLength);
  BlobIndex := Byte(Location and $FF);
  Offset := Location and $FFFFFF00;
  if Offset = 0 then
    raise EDBParadoxMemoError.Create(
      'A non-empty Paradox memo/blob has no .MB file offset.');
  MemoFile := nil;
  with TFileStream.Create(MemoFileName, fmOpenRead or fmShareDenyNone) do
  try
    if Size > High(SizeInt) then
      raise EDBParadoxMemoError.Create('The Paradox .MB file is too large.');
    SetLength(MemoFile, SizeInt(Size));
    if Length(MemoFile) > 0 then
      ReadBuffer(MemoFile[0], Length(MemoFile));
  finally
    Free;
  end;
  if Encryption <> 0 then
  begin
    if (Length(MemoFile) = 0) or (Length(MemoFile) mod 256 <> 0) then
      raise EDBParadoxMemoError.Create(
        'An encrypted Paradox .MB file must contain complete cipher blocks.');
    TBlockCipher.DecryptMemoBlock(MemoFile, Encryption);
  end;
  if QWord(Offset) >= QWord(Length(MemoFile)) then
    raise EDBParadoxMemoError.Create(
      'A Paradox memo reference points outside the .MB file.');
  BlockType := MemoFile[SizeInt(Offset)];
  case BlockType of
    2:
      begin
        if BlobIndex <> $FF then
          raise EDBParadoxMemoError.Create(
            'A standalone Paradox memo block has an invalid blob index.');
        if Graphic then
          HeaderLength := 17
        else
          HeaderLength := 9;
        PointerData := ReadMemoRange(MemoFile, Offset + 3, 4);
        StoredSize := ReadUInt32LE(PointerData, 0);
        if StoredSize <> RawSize then
          raise EDBParadoxMemoError.Create(
            'The memo reference size differs from the standalone block size.');
        Result := ReadMemoRange(MemoFile, Offset + HeaderLength, PayloadLength);
      end;
    3:
      begin
        PointerData := ReadMemoRange(MemoFile,
          Offset + 12 + Cardinal(BlobIndex) * SuballocatedSlotSize,
          SuballocatedSlotSize);
        if PointerData[1] = 0 then
          raise EDBParadoxMemoError.Create(
            'A Paradox memo block points to an empty suballocated slot.');
        StoredSize := (Cardinal(PointerData[1]) - 1) * 16 + PointerData[4];
        if StoredSize <> RawSize then
          raise EDBParadoxMemoError.Create(
            'The memo reference size differs from its suballocated block size.');
        DataOffset := SizeInt(Offset) + PointerData[0] * 16;
        if (DataOffset < 0) or (DataOffset > Length(MemoFile)) then
          raise EDBParadoxMemoError.Create(
            'A Paradox suballocated memo points outside the .MB file.');
        Result := ReadMemoRange(MemoFile, Cardinal(DataOffset), PayloadLength);
      end;
  else
    raise EDBParadoxMemoUnsupported.CreateFmt(
      'Paradox memo block type %d is not supported.', [BlockType]);
  end;
  Index := 0;
  ValueLength := Length(Result);
  while (Index < ValueLength) and (Result[Index] <> 0) do
    Inc(Index);
  if not BinaryPayload and (Index < ValueLength) then
    SetLength(Result, Index);
end;

constructor TDBParadoxMemoWriter.Create(const AMemoFileName: string;
  AEncryption: Cardinal);
begin
  inherited Create;
  if Trim(AMemoFileName) = '' then
    raise EDBParadoxMemoError.Create('A Paradox .MB file name is required.');
  FMemoFileName := ExpandFileName(AMemoFileName);
  FEncryption := AEncryption;
  Initialize;
end;

constructor TDBParadoxMemoWriter.Create(const AMemoData: TBytes;
  AEncryption: Cardinal);
begin
  inherited Create;
  FMemoFileName := '';
  FEncryption := AEncryption;
  FMemoFile := CopyBytes(AMemoData);
  FLoaded := True;
  FChanged := False;
  FModificationCount := 0;
  FSuballocatedBlockOffset := 0;
  FSuballocatedBlobCount := 0;
  FSuballocatedUsedUnits := SuballocatedDataStartUnit;
  if FEncryption <> 0 then
    TBlockCipher.DecryptMemoBlock(FMemoFile, FEncryption);
  if (Length(FMemoFile) < MemoBlockSize) or
    (Length(FMemoFile) mod MemoBlockSize <> 0) then
    raise EDBParadoxMemoError.Create(
      'The Paradox .MB file is not aligned to complete 4096-byte blocks.');
  if Length(FMemoFile) >= 5 then
    FModificationCount := ReadUInt16LE(FMemoFile, 3);
end;

procedure TDBParadoxMemoWriter.Initialize;
begin
  FLoaded := False;
  FChanged := False;
  FModificationCount := 0;
  FSuballocatedBlockOffset := 0;
  FSuballocatedBlobCount := 0;
  FSuballocatedUsedUnits := SuballocatedDataStartUnit;
end;

function TDBParadoxMemoWriter.CopyMemoFile: TBytes;
begin
  LoadMemoFile;
  Result := CopyBytes(FMemoFile);
end;

procedure TDBParadoxMemoWriter.LoadMemoFile;
var
  Stream: TFileStream;
begin
  if FLoaded then
    Exit;
  FLoaded := True;
  if FMemoFileName = '' then
    raise EDBParadoxMemoError.Create(
      'The staged database family has no source .MB image.');
  if not FileExists(FMemoFileName) then
    raise EDBParadoxMemoError.CreateFmt(
      'The database family is missing its memo file "%s".', [FMemoFileName]);
  Stream := TFileStream.Create(FMemoFileName, fmOpenRead or fmShareDenyNone);
  try
    if (Stream.Size = 0) or (Stream.Size > High(SizeInt)) or
      ((FEncryption <> 0) and (Stream.Size mod 256 <> 0)) then
      raise EDBParadoxMemoError.Create(
        'The Paradox .MB file has an invalid cipher-block size.');
    SetLength(FMemoFile, SizeInt(Stream.Size));
    Stream.ReadBuffer(FMemoFile[0], Length(FMemoFile));
  finally
    Stream.Free;
  end;
  if FEncryption <> 0 then
    TBlockCipher.DecryptMemoBlock(FMemoFile, FEncryption);
  if (Length(FMemoFile) < MemoBlockSize) or
    (Length(FMemoFile) mod MemoBlockSize <> 0) then
    raise EDBParadoxMemoError.Create(
      'The Paradox .MB file is not aligned to complete 4096-byte blocks.');
  if Length(FMemoFile) >= 5 then
    FModificationCount := ReadUInt16LE(FMemoFile, 3);
end;

procedure TDBParadoxMemoWriter.AdvanceModificationCount;
begin
  Inc(FModificationCount);
  if FModificationCount = 0 then
    FModificationCount := 1;
end;

procedure TDBParadoxMemoWriter.ValidateInlineReference(const Contents: TBytes;
  FieldLength: SizeInt; const FieldName: string);
begin
  if FieldLength < InlineReferenceSize then
    raise EDBParadoxMemoError.CreateFmt(
      'Memo/blob field "%s" is shorter than the ten-byte inline reference.',
      [FieldName]);
end;

function TDBParadoxMemoWriter.AppendSuballocated(var MemoFile: TBytes;
  const Contents: TBytes): Cardinal;
var
  RequiredUnits, Start, Slot, DataUnitOffset, TableOffset, FinalUnitLength: Integer;
begin
  RequiredUnits := (Length(Contents) + SuballocatedDataUnitSize - 1) div
    SuballocatedDataUnitSize;
  if (FSuballocatedBlockOffset = 0) or
    (FSuballocatedBlobCount >= SuballocatedSlotCount) or
    (FSuballocatedUsedUnits + RequiredUnits > MemoBlockSize div SuballocatedDataUnitSize) then
  begin
    Start := Length(MemoFile);
    if (Start mod MemoBlockSize <> 0) or (Cardinal(Start) > $FFFFFF00) then
      raise EDBParadoxMemoError.Create(
        'The Paradox memo file has an invalid or exhausted block offset.');
    SetLength(MemoFile, Start + MemoBlockSize);
    MemoFile[Start] := 3;
    WriteUInt16LE(MemoFile, Start + 1, 1);
    FSuballocatedBlockOffset := Start;
    FSuballocatedBlobCount := 0;
    FSuballocatedUsedUnits := SuballocatedDataStartUnit;
  end;
  Slot := SuballocatedSlotCount - 1 - FSuballocatedBlobCount;
  DataUnitOffset := FSuballocatedUsedUnits;
  TableOffset := FSuballocatedBlockOffset + SuballocatedBlockHeaderSize +
    Slot * SuballocatedSlotSize;
  MemoFile[TableOffset] := Byte(DataUnitOffset);
  MemoFile[TableOffset + 1] := Byte(RequiredUnits);
  AdvanceModificationCount;
  WriteUInt16LE(MemoFile, TableOffset + 2, FModificationCount);
  FinalUnitLength := Length(Contents) mod SuballocatedDataUnitSize;
  if FinalUnitLength = 0 then
    FinalUnitLength := SuballocatedDataUnitSize;
  MemoFile[TableOffset + 4] := Byte(FinalUnitLength);
  if Length(Contents) > 0 then
    Move(Contents[0], MemoFile[FSuballocatedBlockOffset +
      DataUnitOffset * SuballocatedDataUnitSize], Length(Contents));
  Inc(FSuballocatedBlobCount);
  Inc(FSuballocatedUsedUnits, RequiredUnits);
  FChanged := True;
  Result := Cardinal(FSuballocatedBlockOffset) or Cardinal(Slot);
end;

function TDBParadoxMemoWriter.Append(const Contents: TBytes): Cardinal;
var
  Start, BlockCount, ReservedLength: SizeInt;
begin
  LoadMemoFile;
  if Length(Contents) <= MaximumSuballocatedBlobSize then
    Exit(AppendSuballocated(FMemoFile, Contents));
  Start := Length(FMemoFile);
  if (Start mod MemoBlockSize <> 0) or (Cardinal(Start) > $FFFFFF00) then
    raise EDBParadoxMemoError.Create(
      'The Paradox memo file has an invalid or exhausted block offset.');
  BlockCount := (Length(Contents) + MemoBlockHeaderSize + MemoBlockSize - 1) div
    MemoBlockSize;
  if (BlockCount < 1) or (BlockCount > High(Word)) then
    raise EDBParadoxMemoUnsupported.Create(
      'The memo value needs an unsupported number of .MB blocks.');
  ReservedLength := BlockCount * MemoBlockSize;
  SetLength(FMemoFile, Start + ReservedLength);
  FMemoFile[Start] := 2;
  WriteUInt16LE(FMemoFile, Start + 1, Word(BlockCount));
  WriteUInt32LE(FMemoFile, Start + 3, Length(Contents));
  AdvanceModificationCount;
  WriteUInt16LE(FMemoFile, Start + 7, FModificationCount);
  if Length(Contents) > 0 then
    Move(Contents[0], FMemoFile[Start + MemoBlockHeaderSize], Length(Contents));
  FChanged := True;
  Result := Cardinal(Start) or $FF;
end;

function TDBParadoxMemoWriter.EncodeText(const Value: UnicodeString;
  FieldLength: SizeInt; const FieldName: string): TBytes;
var
  Contents: TBytes;
  LeaderLength, Location: SizeInt;
  Reference: Cardinal;
begin
  ValidateInlineReference([], FieldLength, FieldName);
  Contents := EncodeWindows1252(NormalizeLineEndings(Value));
  SetLength(Result, FieldLength);
  LeaderLength := FieldLength - InlineReferenceSize;
  if Length(Contents) <= LeaderLength then
  begin
    if Length(Contents) > 0 then
      Move(Contents[0], Result[0], Length(Contents));
    WriteUInt32LE(Result, LeaderLength + 4, Length(Contents));
    Exit;
  end;
  Reference := Append(Contents);
  WriteUInt32LE(Result, LeaderLength, Reference);
  WriteUInt32LE(Result, LeaderLength + 4, Length(Contents));
  WriteUInt16LE(Result, LeaderLength + 8, FModificationCount);
  Location := Length(Contents);
  if Location < 0 then
    raise EDBParadoxMemoError.Create('Invalid Paradox memo size.');
end;

function TDBParadoxMemoWriter.EncodeBinary(const Value: TBytes;
  FieldLength: SizeInt; const FieldName: string; Graphic: Boolean): TBytes;
var
  LeaderLength: SizeInt;
  Contents: TBytes;
  Reference: Cardinal;
begin
  ValidateInlineReference(Value, FieldLength, FieldName);
  SetLength(Result, FieldLength);
  if Length(Value) = 0 then
    Exit;
  LeaderLength := FieldLength - InlineReferenceSize;
  if (not Graphic) and (Length(Value) <= LeaderLength) then
  begin
    Move(Value[0], Result[0], Length(Value));
    WriteUInt32LE(Result, LeaderLength + 4, Length(Value));
    Exit;
  end;
  Contents := Value;
  if Graphic then
  begin
    SetLength(Contents, Length(Value) + 8);
    Move(Value[0], Contents[8], Length(Value));
  end;
  Reference := Append(Contents);
  WriteUInt32LE(Result, LeaderLength, Reference);
  WriteUInt32LE(Result, LeaderLength + 4, Length(Contents));
  WriteUInt16LE(Result, LeaderLength + 8, FModificationCount);
end;

procedure TDBParadoxMemoWriter.Save;
var
  Stream: TFileStream;
begin
  if not FChanged then
    Exit;
  if FMemoFileName = '' then
    raise EDBParadoxMemoError.Create(
      'Save cannot write an in-memory memo family image.');
  if FEncryption <> 0 then
    TBlockCipher.EncryptMemoBlock(FMemoFile, FEncryption);
  Stream := TFileStream.Create(FMemoFileName, fmCreate);
  try
    if Length(FMemoFile) > 0 then
      Stream.WriteBuffer(FMemoFile[0], Length(FMemoFile));
  finally
    Stream.Free;
  end;
  if FEncryption <> 0 then
    TBlockCipher.DecryptMemoBlock(FMemoFile, FEncryption);
  FChanged := False;
end;

end.
