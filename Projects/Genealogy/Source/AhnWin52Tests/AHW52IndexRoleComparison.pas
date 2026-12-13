unit AHW52IndexRoleComparison;

{$mode objfpc}{$H+}

interface

uses SysUtils;

type
  EIndexRoleComparison = class(Exception);

  TIndexRoleRow = record
    PrimaryBytes: TBytes;
    LogicalBytes: TBytes;
  end;
  TIndexRoleRows = array of TIndexRoleRow;

  TIndexRoleEntry = record
    PrimaryBytes: TBytes;
    LogicalBytes: TBytes;
  end;
  TIndexRoleEntries = array of TIndexRoleEntry;
  TIndexRoleComponents = array of TBytes;

  TIndexRoleCounts = record
    Entries, Unmatched, Ambiguous, UniqueMatches, DuplicateMatches,
      SeenRows, LogicalExact, AsciiEligible, AsciiFoldEqual,
      NonAscii: SizeInt;
  end;

procedure CompareIndexRoleEntries(const Rows: TIndexRoleRows;
  const Entries: TIndexRoleEntries; PrimaryWidth, LogicalWidth: SizeInt;
  out Counts: TIndexRoleCounts);

procedure SplitCompositeIndexKey(const Key: TBytes;
  const ComponentWidths: array of SizeInt; PrimaryWidth: SizeInt;
  out Components: TIndexRoleComponents; out Primary: TBytes);

implementation

procedure SplitCompositeIndexKey(const Key: TBytes;
  const ComponentWidths: array of SizeInt; PrimaryWidth: SizeInt;
  out Components: TIndexRoleComponents; out Primary: TBytes);
var
  I, Offset: SizeInt;
begin
  Components := nil;
  Primary := nil;
  if (Length(ComponentWidths) = 0) or (PrimaryWidth <= 0) or
    (PrimaryWidth > Length(Key)) then
    raise EIndexRoleComparison.Create('Invalid composite key widths.');
  Offset := 0;
  for I := 0 to High(ComponentWidths) do
  begin
    if (ComponentWidths[I] <= 0) or
      (ComponentWidths[I] > Length(Key) - PrimaryWidth - Offset) then
      raise EIndexRoleComparison.Create('Invalid composite key widths.');
    Inc(Offset, ComponentWidths[I]);
  end;
  if Offset <> Length(Key) - PrimaryWidth then
    raise EIndexRoleComparison.Create('Invalid composite key size.');
  SetLength(Components, Length(ComponentWidths));
  Offset := 0;
  for I := 0 to High(ComponentWidths) do
  begin
    Components[I] := Copy(Key, Offset, ComponentWidths[I]);
    Inc(Offset, ComponentWidths[I]);
  end;
  Primary := Copy(Key, Offset, PrimaryWidth);
end;

procedure CompareIndexRoleEntries(const Rows: TIndexRoleRows;
  const Entries: TIndexRoleEntries; PrimaryWidth, LogicalWidth: SizeInt;
  out Counts: TIndexRoleCounts);
var
  Seen: array of Boolean;
  I, J, K, MatchCount, MatchIndex: SizeInt;
  LeftByte, RightByte: Byte;
  Exact, FoldEqual, IsAscii: Boolean;
begin
  FillChar(Counts, SizeOf(Counts), 0);
  if (PrimaryWidth <= 0) or (LogicalWidth <= 0) then
    raise EIndexRoleComparison.Create('Field widths must be positive.');
  for I := 0 to High(Rows) do
    if (Length(Rows[I].PrimaryBytes) <> PrimaryWidth) or
      (Length(Rows[I].LogicalBytes) <> LogicalWidth) then
      raise EIndexRoleComparison.Create('A table field has an invalid width.');
  for I := 0 to High(Entries) do
    if (Length(Entries[I].PrimaryBytes) <> PrimaryWidth) or
      (Length(Entries[I].LogicalBytes) <> LogicalWidth) then
      raise EIndexRoleComparison.Create('An index component has an invalid width.');

  SetLength(Seen, Length(Rows));
  Counts.Entries := Length(Entries);
  for I := 0 to High(Entries) do
  begin
    MatchCount := 0;
    MatchIndex := -1;
    for J := 0 to High(Rows) do
      if CompareMem(@Entries[I].PrimaryBytes[0], @Rows[J].PrimaryBytes[0],
        PrimaryWidth) then
      begin
        Inc(MatchCount);
        MatchIndex := J;
      end;
    if MatchCount = 0 then
    begin
      Inc(Counts.Unmatched);
      Continue;
    end;
    if MatchCount > 1 then
    begin
      Inc(Counts.Ambiguous);
      Continue;
    end;
    Inc(Counts.UniqueMatches);
    if Seen[MatchIndex] then Inc(Counts.DuplicateMatches)
    else
    begin
      Seen[MatchIndex] := True;
      Inc(Counts.SeenRows);
    end;
    Exact := True;
    FoldEqual := True;
    IsAscii := True;
    for K := 0 to LogicalWidth - 1 do
    begin
      LeftByte := Entries[I].LogicalBytes[K];
      RightByte := Rows[MatchIndex].LogicalBytes[K];
      if LeftByte <> RightByte then Exact := False;
      if (LeftByte > $7F) or (RightByte > $7F) then IsAscii := False;
      if (RightByte >= Ord('a')) and (RightByte <= Ord('z')) then
        Dec(RightByte, Ord('a') - Ord('A'));
      if LeftByte <> RightByte then FoldEqual := False;
    end;
    if Exact then Inc(Counts.LogicalExact);
    if IsAscii then
    begin
      Inc(Counts.AsciiEligible);
      if FoldEqual then Inc(Counts.AsciiFoldEqual);
    end
    else
      Inc(Counts.NonAscii);
  end;
end;

end.
