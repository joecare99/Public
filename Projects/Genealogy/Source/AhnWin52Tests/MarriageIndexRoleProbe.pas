program MarriageIndexRoleProbe;

{$mode objfpc}{$H+}

uses Classes, SysUtils, DBParadoxFileReader, DBParadoxBlockCipher,
  DBParadoxPrimaryKeyDiscovery, AHW52IndexRoleComparison;

function U16(const Data: TBytes; Offset: SizeInt): Word;
begin
  if (Offset < 0) or (Offset + 2 > Length(Data)) then
    raise Exception.Create('Truncated word.');
  Result := Word(Data[Offset]) or (Word(Data[Offset + 1]) shl 8);
end;

function U32(const Data: TBytes; Offset: SizeInt): Cardinal;
begin
  if (Offset < 0) or (Offset + 4 > Length(Data)) then
    raise Exception.Create('Truncated integer.');
  Result := Cardinal(Data[Offset]) or (Cardinal(Data[Offset + 1]) shl 8) or
    (Cardinal(Data[Offset + 2]) shl 16) or
    (Cardinal(Data[Offset + 3]) shl 24);
end;

function LoadBytes(const Name: string): TBytes;
var
  Stream: TFileStream;
begin
  Result := nil;
  Stream := TFileStream.Create(Name, fmOpenRead or fmShareDenyWrite);
  try
    SetLength(Result, Stream.Size);
    if Length(Result) > 0 then Stream.ReadBuffer(Result[0], Length(Result));
  finally
    Stream.Free;
  end;
end;

function ReadHeaderName(const Data: TBytes; var Offset: SizeInt;
  HeaderSize: SizeInt): string;
var
  Start: SizeInt;
begin
  Start := Offset;
  while (Offset < HeaderSize) and (Data[Offset] <> 0) do Inc(Offset);
  if Offset >= HeaderSize then raise Exception.Create('Unterminated metadata.');
  SetLength(Result, Offset - Start);
  if Length(Result) > 0 then Move(Data[Start], Result[1], Length(Result));
  Inc(Offset);
end;

function FindField(const Fields: TDBParadoxFileFields; const Name: string;
  FieldType, Width: Byte): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to High(Fields) do
    if Fields[I].Name = Name then
    begin
      if Result >= 0 then raise Exception.Create('Duplicate table field.');
      Result := I;
    end;
  if (Result < 0) or (Fields[Result].FieldType <> FieldType) or
    (Fields[Result].FieldLength <> Width) then
    raise Exception.Create('Unsupported table field.');
end;

procedure Examine(const Dir, Suffix, LogicalName: string;
  const Fields: TDBParadoxFileFields; const TableRows: TDBParadoxFileRows;
  Primary: Integer);
var
  Rows: TIndexRoleRows;
  Entries: TIndexRoleEntries;
  Counts: TIndexRoleCounts;
  Data, Block: TBytes;
  Seen: array of Boolean;
  Logical, I, J, HeaderSize, BlockSize, IndexSize, BlockCount, BlockNumber,
    Previous, Next, Visited, RawSize, UsedSize, EntryCount, Position: Integer;
  NamesOffset: SizeInt;
  Encryption: Cardinal;
begin
  Logical := FindField(Fields, LogicalName, 4, 4);
  SetLength(Rows, Length(TableRows));
  for I := 0 to High(TableRows) do
  begin
    Rows[I].PrimaryBytes := Copy(TableRows[I].Data, Fields[Primary].Offset, 4);
    Rows[I].LogicalBytes := Copy(TableRows[I].Data, Fields[Logical].Offset, 4);
  end;
  Data := LoadBytes(Dir + 'MRG.XG' + Suffix);
  if (Length(Data) < $80) or (Data[4] <> 8) or
    (U16(Data, $21) <> 3) or (U16(Data, $23) <> 2) or
    (Data[$55] <> 1) or (Data[$78] <> 4) or (Data[$79] <> 4) or
    (Data[$7A] <> $16) or (Data[$7B] <> 4) or
    (Data[$7C] <> 3) or (Data[$7D] <> 2) then
    raise Exception.Create('Unsupported index layout.');
  HeaderSize := U16(Data, 2);
  BlockSize := Data[5] * 1024;
  IndexSize := U16(Data, 0);
  BlockCount := U16(Data, $0C);
  if (HeaderSize < $80) or (HeaderSize > Length(Data)) or
    (IndexSize <> 10) or (BlockSize < IndexSize + 6) or
    (Int64(HeaderSize) + Int64(BlockSize) * BlockCount > Length(Data)) then
    raise Exception.Create('Invalid index size.');
  if Data[$39] = $0B then NamesOffset := $78 + 3 * 2 + 4 + 3 * 4 + 79
  else if Data[$39] = $0C then NamesOffset := $78 + 3 * 2 + 4 + 3 * 4 + 261
  else raise Exception.Create('Unsupported index version.');
  if (ReadHeaderName(Data, NamesOffset, HeaderSize) <> LogicalName) or
    (ReadHeaderName(Data, NamesOffset, HeaderSize) <> 'Numr') or
    (ReadHeaderName(Data, NamesOffset, HeaderSize) <> 'Blk Num') then
    raise Exception.Create('Unexpected index fields.');
  Inc(NamesOffset, 3 * SizeOf(Word));
  if ReadHeaderName(Data, NamesOffset, HeaderSize) <> 'intl' then
    raise Exception.Create('Unexpected sort order.');
  Encryption := U32(Data, $25);
  if Encryption = $FF00FF00 then Encryption := U32(Data, $5C);
  SetLength(Seen, BlockCount + 1);
  BlockNumber := U16(Data, $0E);
  Previous := 0;
  Visited := 0;
  Entries := nil;
  while BlockNumber <> 0 do
  begin
    if (BlockNumber > BlockCount) or Seen[BlockNumber] then
      raise Exception.Create('Invalid index block chain.');
    Seen[BlockNumber] := True;
    Inc(Visited);
    Block := Copy(Data, HeaderSize + (BlockNumber - 1) * BlockSize, BlockSize);
    if Encryption <> 0 then TBlockCipher.DecryptDatabaseBlock(Block, Encryption, BlockNumber);
    Next := U16(Block, 0);
    if U16(Block, 2) <> Previous then raise Exception.Create('Invalid previous block.');
    RawSize := U16(Block, 4);
    if RawSize >= $8000 then UsedSize := RawSize - $10000 else UsedSize := RawSize;
    if UsedSize = -IndexSize then EntryCount := 0
    else if (UsedSize < 0) or ((UsedSize mod IndexSize) <> 0) then
      raise Exception.Create('Invalid block usage.')
    else EntryCount := UsedSize div IndexSize + 1;
    if 6 + Int64(EntryCount) * IndexSize > BlockSize then
      raise Exception.Create('Index entries exceed block.');
    for I := 0 to EntryCount - 1 do
    begin
      J := Length(Entries);
      SetLength(Entries, J + 1);
      Position := 6 + I * IndexSize;
      Entries[J].LogicalBytes := Copy(Block, Position, 4);
      Entries[J].PrimaryBytes := Copy(Block, Position + 4, 4);
    end;
    Previous := BlockNumber;
    BlockNumber := Next;
  end;
  if (Visited <> BlockCount) or (Length(Entries) <> U32(Data, 6)) then
    raise Exception.Create('Index block or entry count mismatch.');
  CompareIndexRoleEntries(Rows, Entries, 4, 4, Counts);
  WriteLn('XG', Suffix, ' rows=', Length(Rows), ' entries=', Counts.Entries,
    ' unique=', Counts.UniqueMatches, ' unmatched=', Counts.Unmatched,
    ' ambiguous=', Counts.Ambiguous, ' duplicate_hits=', Counts.DuplicateMatches,
    ' seen_rows=', Counts.SeenRows, ' field_exact=', Counts.LogicalExact);
end;

var
  Dir, SortOrder: string;
  Fields: TDBParadoxFileFields;
  TableRows: TDBParadoxFileRows;
  RecordSize, KeyCount, Primary: Integer;
begin
  if ParamCount <> 1 then Halt(2);
  Dir := IncludeTrailingPathDelimiter(ParamStr(1));
  ReadDBParadoxTable(Dir + 'MRG.DB', Fields, TableRows,
    RecordSize, KeyCount, SortOrder);
  Primary := DiscoverDBParadoxPrimaryKeyFieldIndex(Fields, TableRows,
    KeyCount, Dir + 'MRG.PX');
  if Primary <> FindField(Fields, 'Numr', $16, 4) then
    raise Exception.Create('Unsupported primary key.');
  Examine(Dir, '0', 'Nummer', Fields, TableRows, Primary);
  Examine(Dir, '3', 'Epnum', Fields, TableRows, Primary);
end.
