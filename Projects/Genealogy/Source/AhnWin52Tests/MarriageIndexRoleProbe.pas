program MarriageIndexRoleProbe;

{$mode objfpc}{$H+}

uses Classes, SysUtils, DBParadoxFileReader, DBParadoxBlockCipher,
  DBParadoxPrimaryKeyDiscovery, AHW52IndexRoleComparison,
  AHW52IndexBoundaryComparison;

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

type
  TComponentSpec = record
    Name: string;
    FieldType, Width: Byte;
    FieldIndex: Integer;
  end;
  TComponentSpecs = array of TComponentSpec;
  TRoleRowGroups = array of TIndexRoleRows;
  TRoleEntryGroups = array of TIndexRoleEntries;
  TWidths = array of SizeInt;

procedure Examine(const Dir, Suffix: string;
  const Fields: TDBParadoxFileFields; const TableRows: TDBParadoxFileRows;
  Primary: Integer);
var
  Specs: TComponentSpecs;
  Widths: TWidths;
  Rows: TRoleRowGroups;
  Entries: TRoleEntryGroups;
  Counts: TIndexRoleCounts;
  Boundary: TIndexBoundaryObservation;
  Data, Block, Key, PrimaryBytes: TBytes;
  Components: TIndexRoleComponents;
  Seen: array of Boolean;
  I, J, K, FieldCount, ExpectedSize, ExpectedFlag, HeaderSize, BlockSize,
    IndexSize, BlockCount, BlockNumber, Previous, Next, Visited, RawSize,
    UsedSize, EntryCount, Position: Integer;
  NamesOffset: SizeInt;
  Encryption: Cardinal;

  procedure Add(const Name: string; FieldType, Width: Byte);
  var
    N: SizeInt;
  begin
    N := Length(Specs);
    SetLength(Specs, N + 1);
    Specs[N].Name := Name;
    Specs[N].FieldType := FieldType;
    Specs[N].Width := Width;
    Specs[N].FieldIndex := FindField(Fields, Name, FieldType, Width);
  end;

begin
  Specs := nil;
  if (Suffix = '0') or (Suffix = '2') or (Suffix = '4') then
    Add('Nummer', 4, 4)
  else if (Suffix = '1') or (Suffix = '3') then
    Add('Epnum', 4, 4)
  else raise Exception.Create('Unsupported index.');
  if (Suffix = '1') or (Suffix = '2') then
  begin
    Add('Indj', 1, 4);
    Add('Indm', 1, 2);
  end
  else if Suffix = '4' then
  begin
    Add('Hjahr', 1, 4);
    Add('Hmonat', 1, 2);
    Add('Htag', 1, 2);
    Add('Sajahr', 1, 4);
    Add('Samonat', 1, 2);
    Add('Satag', 1, 2);
  end;
  ExpectedFlag := 1;
  if (Suffix = '1') or (Suffix = '2') then ExpectedFlag := 0;
  FieldCount := Length(Specs) + 2;
  ExpectedSize := 6;
  SetLength(Widths, Length(Specs));
  SetLength(Rows, Length(Specs));
  SetLength(Entries, Length(Specs));
  for J := 0 to High(Specs) do
  begin
    Widths[J] := Specs[J].Width;
    Inc(ExpectedSize, Specs[J].Width);
    SetLength(Rows[J], Length(TableRows));
    for I := 0 to High(TableRows) do
    begin
      Rows[J][I].PrimaryBytes := Copy(TableRows[I].Data, Fields[Primary].Offset, 4);
      Rows[J][I].LogicalBytes := Copy(TableRows[I].Data,
        Fields[Specs[J].FieldIndex].Offset, Specs[J].Width);
    end;
  end;
  Data := LoadBytes(Dir + 'MRG.XG' + Suffix);
  if (Length(Data) < $78 + 2 * FieldCount) or (Data[4] <> 8) or
    (U16(Data, $21) <> FieldCount) or (U16(Data, $23) <> FieldCount - 1) or
    (Data[$55] <> ExpectedFlag) then
    raise Exception.Create('Unsupported index layout.');
  HeaderSize := U16(Data, 2);
  BlockSize := Data[5] * 1024;
  IndexSize := U16(Data, 0);
  BlockCount := U16(Data, $0C);
  if (HeaderSize < $78 + 2 * FieldCount) or (HeaderSize > Length(Data)) or
    (IndexSize <> ExpectedSize) or (BlockSize < IndexSize + 6) or
    (Int64(HeaderSize) + Int64(BlockSize) * BlockCount > Length(Data)) then
    raise Exception.Create('Invalid index size.');
  for J := 0 to High(Specs) do
    if (Data[$78 + 2 * J] <> Specs[J].FieldType) or
      (Data[$79 + 2 * J] <> Specs[J].Width) then
      raise Exception.Create('Unsupported index component.');
  J := Length(Specs);
  if (Data[$78 + 2 * J] <> $16) or (Data[$79 + 2 * J] <> 4) or
    (Data[$7A + 2 * J] <> 3) or (Data[$7B + 2 * J] <> 2) then
    raise Exception.Create('Unsupported index primary or hint.');
  if Data[$39] = $0B then NamesOffset := $78 + FieldCount * 2 + 4 + FieldCount * 4 + 79
  else if Data[$39] = $0C then NamesOffset := $78 + FieldCount * 2 + 4 + FieldCount * 4 + 261
  else raise Exception.Create('Unsupported index version.');
  for J := 0 to High(Specs) do
    if ReadHeaderName(Data, NamesOffset, HeaderSize) <> Specs[J].Name then
      raise Exception.Create('Unexpected index fields.');
  if (ReadHeaderName(Data, NamesOffset, HeaderSize) <> 'Numr') or
    (ReadHeaderName(Data, NamesOffset, HeaderSize) <> 'Blk Num') then
    raise Exception.Create('Unexpected index fields.');
  Inc(NamesOffset, FieldCount * SizeOf(Word));
  if ReadHeaderName(Data, NamesOffset, HeaderSize) <> 'intl' then
    raise Exception.Create('Unexpected sort order.');
  Encryption := U32(Data, $25);
  if Encryption = $FF00FF00 then Encryption := U32(Data, $5C);
  SetLength(Seen, BlockCount + 1);
  BlockNumber := U16(Data, $0E);
  Previous := 0;
  Visited := 0;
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
      Position := 6 + I * IndexSize;
      Key := Copy(Block, Position, IndexSize - 2);
      SplitCompositeIndexKey(Key, Widths, 4, Components, PrimaryBytes);
      for J := 0 to High(Specs) do
      begin
        K := Length(Entries[J]);
        SetLength(Entries[J], K + 1);
        Entries[J][K].LogicalBytes := Components[J];
        Entries[J][K].PrimaryBytes := PrimaryBytes;
      end;
    end;
    Previous := BlockNumber;
    BlockNumber := Next;
  end;
  if (Visited <> BlockCount) or (Length(Entries[0]) <> U32(Data, 6)) then
    raise Exception.Create('Index block or entry count mismatch.');
  InspectSingleBlockSecondaryPair(Data, LoadBytes(Dir + 'MRG.YG' + Suffix),
    Boundary);
  WriteLn('YG', Suffix, ' key_width=', Boundary.KeyWidth,
    ' xg_entries=', Boundary.XgEntries, ' yg_entries=', Boundary.YgEntries,
    ' reference_valid=', BoolToStr(Boundary.ReferenceValid, True),
    ' count_matches=', BoolToStr(Boundary.CountMatches, True),
    ' first_key_equal=', BoolToStr(Boundary.FirstKeyEqual, True),
    ' last_key_equal=', BoolToStr(Boundary.LastKeyEqual, True),
    ' reserved_zero=', BoolToStr(Boundary.ReservedValue = 0, True));
  for J := 0 to High(Specs) do
  begin
    CompareIndexRoleEntries(Rows[J], Entries[J], 4, Widths[J], Counts);
    Write('XG', Suffix, ' field=', Specs[J].Name, ' rows=', Length(TableRows),
      ' entries=', Counts.Entries, ' unique=', Counts.UniqueMatches,
      ' unmatched=', Counts.Unmatched, ' ambiguous=', Counts.Ambiguous,
      ' duplicate_hits=', Counts.DuplicateMatches, ' seen_rows=', Counts.SeenRows,
      ' field_exact=', Counts.LogicalExact);
    if Specs[J].FieldType = 1 then
      Write(' ascii_eligible=', Counts.AsciiEligible, ' ascii_fold_equal=',
        Counts.AsciiFoldEqual, ' non_ascii=', Counts.NonAscii);
    WriteLn;
  end;
end;

var
  Dir, SortOrder: string;
  Fields: TDBParadoxFileFields;
  TableRows: TDBParadoxFileRows;
  RecordSize, KeyCount, Primary, IndexNumber: Integer;
begin
  if ParamCount <> 1 then Halt(2);
  Dir := IncludeTrailingPathDelimiter(ParamStr(1));
  ReadDBParadoxTable(Dir + 'MRG.DB', Fields, TableRows,
    RecordSize, KeyCount, SortOrder);
  Primary := DiscoverDBParadoxPrimaryKeyFieldIndex(Fields, TableRows,
    KeyCount, Dir + 'MRG.PX');
  if Primary <> FindField(Fields, 'Numr', $16, 4) then
    raise Exception.Create('Unsupported primary key.');
  for IndexNumber := 0 to 4 do
    Examine(Dir, IntToStr(IndexNumber), Fields, TableRows, Primary);
end.
