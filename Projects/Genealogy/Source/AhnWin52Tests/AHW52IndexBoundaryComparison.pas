unit AHW52IndexBoundaryComparison;

{$mode objfpc}{$H+}

interface

uses SysUtils;

type
  EIndexBoundaryComparison = class(Exception);

  TIndexBoundaryObservation = record
    KeyWidth, XgEntries, YgEntries, XgBlockReference,
      DeclaredEntries, ReservedValue: Integer;
    ReferenceValid, CountMatches, FirstKeyEqual, LastKeyEqual: Boolean;
  end;

procedure InspectSingleBlockSecondaryPair(const Xg, Yg: TBytes;
  out Observation: TIndexBoundaryObservation);

implementation

uses DBParadoxBlockCipher;

function U16(const Data: TBytes; Offset: SizeInt): Word;
begin
  if (Offset < 0) or (Offset + 2 > Length(Data)) then
    raise EIndexBoundaryComparison.Create('Truncated word.');
  Result := Word(Data[Offset]) or (Word(Data[Offset + 1]) shl 8);
end;

function U32(const Data: TBytes; Offset: SizeInt): Cardinal;
begin
  if (Offset < 0) or (Offset + 4 > Length(Data)) then
    raise EIndexBoundaryComparison.Create('Truncated integer.');
  Result := Cardinal(Data[Offset]) or (Cardinal(Data[Offset + 1]) shl 8) or
    (Cardinal(Data[Offset + 2]) shl 16) or
    (Cardinal(Data[Offset + 3]) shl 24);
end;

function DecodeShort(const Data: TBytes; Offset: SizeInt): Integer;
begin
  if (Offset < 0) or (Offset + 2 > Length(Data)) or
    ((Data[Offset] and $80) = 0) then
    raise EIndexBoundaryComparison.Create('Unsupported short encoding.');
  Result := ((Data[Offset] and $7F) shl 8) or Data[Offset + 1];
end;

function ReadBlock(const Data: TBytes; HeaderSize, BlockSize: Integer): TBytes;
var
  Encryption: Cardinal;
begin
  Result := Copy(Data, HeaderSize, BlockSize);
  Encryption := U32(Data, $25);
  if Encryption = $FF00FF00 then
  begin
    if HeaderSize < $60 then
      raise EIndexBoundaryComparison.Create('Truncated encryption header.');
    Encryption := U32(Data, $5C);
  end;
  if Encryption <> 0 then TBlockCipher.DecryptDatabaseBlock(Result, Encryption, 1);
  if (U16(Result, 0) <> 0) or (U16(Result, 2) <> 0) then
    raise EIndexBoundaryComparison.Create('Unsupported block links.');
end;

function EntryCount(const Block: TBytes; RecordSize: Integer): Integer;
var
  UsedSize: Integer;
begin
  UsedSize := U16(Block, 4);
  if UsedSize >= $8000 then Dec(UsedSize, $10000);
  if (UsedSize < 0) or (UsedSize mod RecordSize <> 0) then
    raise EIndexBoundaryComparison.Create('Unsupported block occupancy.');
  Result := UsedSize div RecordSize + 1;
  if 6 + Int64(Result) * RecordSize > Length(Block) then
    raise EIndexBoundaryComparison.Create('Block entries exceed its size.');
end;

procedure InspectSingleBlockSecondaryPair(const Xg, Yg: TBytes;
  out Observation: TIndexBoundaryObservation);
var
  XgHeader, YgHeader, XgSize, YgSize, XgRecord, YgRecord,
    FieldCount, KeyWidth, I, XgCount, YgCount, Reference, Declared,
    Reserved: Integer;
  XgBlock, YgBlock: TBytes;
  ResultValue: TIndexBoundaryObservation;
begin
  Observation := Default(TIndexBoundaryObservation);
  ResultValue := Default(TIndexBoundaryObservation);
  if (Length(Xg) < $78) or (Length(Yg) < $58) or
    (Xg[4] <> 8) or (Yg[4] <> 7) then
    raise EIndexBoundaryComparison.Create('Unsupported XG/YG types.');
  XgHeader := U16(Xg, 2);
  YgHeader := U16(Yg, 2);
  XgSize := Integer(Xg[5]) * 1024;
  YgSize := Integer(Yg[5]) * 1024;
  XgRecord := U16(Xg, 0);
  YgRecord := U16(Yg, 0);
  FieldCount := U16(Yg, $21);
  if (FieldCount < 1) or (U16(Xg, $21) <> FieldCount + 1) or
    (U16(Xg, $23) <> FieldCount) or
    (XgHeader < $78 + 2 * (FieldCount + 1)) or
    (YgHeader < $58 + 2 * FieldCount) or
    (XgHeader > Length(Xg)) or (YgHeader > Length(Yg)) or
    (XgSize < 6) or (YgSize < 6) or
    (Int64(XgHeader) + XgSize <> Length(Xg)) or
    (Int64(YgHeader) + YgSize <> Length(Yg)) or
    (U16(Xg, $0A) <> 1) or (U16(Xg, $0C) <> 1) or
    (U16(Xg, $0E) <> 1) or (U16(Xg, $10) <> 1) or
    (U16(Yg, $0A) <> 1) or (U16(Yg, $0C) <> 1) or
    (U16(Yg, $0E) <> 1) or (U16(Yg, $10) <> 1) or
    (U16(Yg, $1E) <> 1) or (Yg[$20] <> 1) then
    raise EIndexBoundaryComparison.Create('Unsupported single-block layout.');
  KeyWidth := 0;
  for I := 0 to FieldCount - 1 do
  begin
    if (Xg[$78 + 2 * I] <> Yg[$58 + 2 * I]) or
      (Xg[$79 + 2 * I] <> Yg[$59 + 2 * I]) or
      (Xg[$79 + 2 * I] = 0) then
      raise EIndexBoundaryComparison.Create('Inconsistent field descriptors.');
    Inc(KeyWidth, Xg[$79 + 2 * I]);
  end;
  if (Xg[$78 + 2 * FieldCount] <> 3) or
    (Xg[$79 + 2 * FieldCount] <> 2) or
    (XgRecord <> KeyWidth + 2) or (YgRecord <> KeyWidth + 6) then
    raise EIndexBoundaryComparison.Create('Unsupported record widths.');
  XgBlock := ReadBlock(Xg, XgHeader, XgSize);
  YgBlock := ReadBlock(Yg, YgHeader, YgSize);
  XgCount := EntryCount(XgBlock, XgRecord);
  YgCount := EntryCount(YgBlock, YgRecord);
  if (Cardinal(XgCount) <> U32(Xg, 6)) or
    (YgCount <> 1) or (U32(Yg, 6) <> 1) then
    raise EIndexBoundaryComparison.Create('Unsupported entry counts.');
  Reference := DecodeShort(YgBlock, 6 + KeyWidth);
  Declared := DecodeShort(YgBlock, 8 + KeyWidth);
  Reserved := DecodeShort(YgBlock, 10 + KeyWidth);
  ResultValue.KeyWidth := KeyWidth;
  ResultValue.XgEntries := XgCount;
  ResultValue.YgEntries := YgCount;
  ResultValue.XgBlockReference := Reference;
  ResultValue.DeclaredEntries := Declared;
  ResultValue.ReservedValue := Reserved;
  ResultValue.ReferenceValid := Reference = 1;
  ResultValue.CountMatches := Declared = XgCount;
  ResultValue.FirstKeyEqual := CompareMem(@YgBlock[6], @XgBlock[6], KeyWidth);
  ResultValue.LastKeyEqual := CompareMem(@YgBlock[6],
    @XgBlock[6 + (XgCount - 1) * XgRecord], KeyWidth);
  Observation := ResultValue;
end;

end.
