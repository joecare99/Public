program SourceIndexRoleProbe;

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

var
  Fields: TDBParadoxFileFields;
  TableRows: TDBParadoxFileRows;
  Rows: TIndexRoleRows;
  Entries: TIndexRoleEntries;
  Counts: TIndexRoleCounts;
  Data, Block: TBytes;
  Seen: array of Boolean;
  Dir, SortOrder, Name: string;
  RecordSize, KeyCount, Primary, Title, I, J, HeaderSize, BlockSize,
    IndexSize, BlockCount, BlockNumber, Previous, Next, Visited,
    RawSize, UsedSize, EntryCount, Position: Integer;
  NamesOffset: SizeInt;
  Encryption: Cardinal;
begin
  if ParamCount <> 1 then Halt(2);
  Dir := IncludeTrailingPathDelimiter(ParamStr(1));
  ReadDBParadoxTable(Dir + 'sour2.DB', Fields, TableRows,
    RecordSize, KeyCount, SortOrder);
  Primary := DiscoverDBParadoxPrimaryKeyFieldIndex(Fields, TableRows,
    KeyCount, Dir + 'sour2.PX');
  if (Primary < 0) or (Primary >= Length(Fields)) then Halt(3);
  if (Fields[Primary].Name <> 'N') or (Fields[Primary].FieldType <> $16) or
    (Fields[Primary].FieldLength <> 4) then Halt(4);
  Title := -1;
  for I := 0 to High(Fields) do
    if Fields[I].Name = 'Titel' then
    begin
      if Title >= 0 then Halt(5);
      Title := I;
    end;
  if (Title < 0) or (Fields[Title].FieldType <> 1) or
    (Fields[Title].FieldLength <> 80) then Halt(6);
  SetLength(Rows, Length(TableRows));
  for I := 0 to High(TableRows) do
  begin
    Rows[I].PrimaryBytes := Copy(TableRows[I].Data, Fields[Primary].Offset, 4);
    Rows[I].LogicalBytes := Copy(TableRows[I].Data, Fields[Title].Offset, 80);
  end;

  Data := LoadBytes(Dir + 'sour2.XG0');
  if (Length(Data) < $80) or (Data[4] <> 8) or
    (U16(Data, $21) <> 3) or (U16(Data, $23) <> 2) or
    (Data[$55] <> 1) or (Data[$78] <> 1) or (Data[$79] <> 80) or
    (Data[$7A] <> $16) or (Data[$7B] <> 4) or
    (Data[$7C] <> 3) or (Data[$7D] <> 2) then Halt(7);
  HeaderSize := U16(Data, 2);
  BlockSize := Data[5] * 1024;
  IndexSize := U16(Data, 0);
  BlockCount := U16(Data, $0C);
  if (HeaderSize < $80) or (HeaderSize > Length(Data)) or
    (IndexSize <> 86) or (BlockSize < IndexSize + 6) or
    (Int64(HeaderSize) + Int64(BlockSize) * BlockCount > Length(Data)) then Halt(8);
  if Data[$39] = $0B then NamesOffset := $78 + 3 * 2 + 4 + 3 * 4 + 79
  else if Data[$39] = $0C then NamesOffset := $78 + 3 * 2 + 4 + 3 * 4 + 261
  else Halt(9);
  if ReadHeaderName(Data, NamesOffset, HeaderSize) <> 'Titel' then Halt(10);
  if ReadHeaderName(Data, NamesOffset, HeaderSize) <> 'N' then Halt(11);
  if ReadHeaderName(Data, NamesOffset, HeaderSize) <> 'Blk Num' then Halt(12);
  Inc(NamesOffset, 3 * SizeOf(Word));
  Name := ReadHeaderName(Data, NamesOffset, HeaderSize);
  if Name <> 'ANSIINTL' then Halt(13);

  Encryption := U32(Data, $25);
  if Encryption = $FF00FF00 then Encryption := U32(Data, $5C);
  SetLength(Seen, BlockCount + 1);
  BlockNumber := U16(Data, $0E);
  Previous := 0;
  Visited := 0;
  Entries := nil;
  while BlockNumber <> 0 do
  begin
    if (BlockNumber > BlockCount) or Seen[BlockNumber] then Halt(14);
    Seen[BlockNumber] := True;
    Inc(Visited);
    Block := Copy(Data, HeaderSize + (BlockNumber - 1) * BlockSize, BlockSize);
    if Encryption <> 0 then TBlockCipher.DecryptDatabaseBlock(Block, Encryption, BlockNumber);
    Next := U16(Block, 0);
    if U16(Block, 2) <> Previous then Halt(15);
    RawSize := U16(Block, 4);
    if RawSize >= $8000 then UsedSize := RawSize - $10000 else UsedSize := RawSize;
    if UsedSize = -IndexSize then EntryCount := 0
    else if (UsedSize < 0) or ((UsedSize mod IndexSize) <> 0) then Halt(16)
    else EntryCount := UsedSize div IndexSize + 1;
    if 6 + Int64(EntryCount) * IndexSize > BlockSize then Halt(17);
    for I := 0 to EntryCount - 1 do
    begin
      J := Length(Entries);
      SetLength(Entries, J + 1);
      Position := 6 + I * IndexSize;
      Entries[J].LogicalBytes := Copy(Block, Position, 80);
      Entries[J].PrimaryBytes := Copy(Block, Position + 80, 4);
    end;
    Previous := BlockNumber;
    BlockNumber := Next;
  end;
  if (Visited <> BlockCount) or (Length(Entries) <> U32(Data, 6)) then Halt(18);
  CompareIndexRoleEntries(Rows, Entries, 4, 80, Counts);
  WriteLn('table_rows=', Length(Rows), ' entries=', Counts.Entries,
    ' unique=', Counts.UniqueMatches, ' unmatched=', Counts.Unmatched,
    ' ambiguous=', Counts.Ambiguous, ' duplicate_hits=', Counts.DuplicateMatches,
    ' seen_rows=', Counts.SeenRows, ' logical_exact=', Counts.LogicalExact,
    ' ascii_eligible=', Counts.AsciiEligible, ' ascii_fold_equal=', Counts.AsciiFoldEqual,
    ' non_ascii=', Counts.NonAscii);
end.
