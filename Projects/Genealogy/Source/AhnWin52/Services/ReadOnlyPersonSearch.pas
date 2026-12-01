unit ReadOnlyPersonSearch;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SysUtils, Generics.Collections, IndexedLookupContract;

type
  EReadOnlyPersonSearch = class(Exception);

  TSearchPartnership = record
    PartnerNumber: LongInt;
    Kind, Year, Month, Day, Place: string;
  end;
  TSearchPartnerships = array of TSearchPartnership;

  TSearchPerson = record
    Number: LongInt;
    FatherNumber, MotherNumber: LongInt;
    FatherFieldUnavailable, MotherFieldUnavailable: Boolean;
    Surname, GivenNames: string;
    BirthYear, BirthMonth, BirthDay: string;
    BaptismYear, BaptismMonth, BaptismDay: string;
    BirthPlace, BaptismPlace, Occupation, Residence: string;
    DeathYear, DeathMonth, DeathDay, DeathPlace: string;
    BurialYear, BurialMonth, BurialDay, BurialPlace: string;
    Partnerships: TSearchPartnerships;
  end;
  TSearchPeople = array of TSearchPerson;

  TSearchFamilyMember = record
    Number: LongInt;
    SharedFather, SharedMother: Boolean;
  end;
  TSearchFamilyMembers = array of TSearchFamilyMember;

  // An in-memory snapshot: this code does not open any legacy editing cursor.
  TReadOnlyPersonSearch = class(TInterfacedObject, IIndexedLookupProvider)
  private
    FPeople: TSearchPeople;
    FByNumber: specialize TDictionary<LongInt, SizeInt>;
  public
    constructor Create(const People: TSearchPeople);
    destructor Destroy; override;
    function FindCandidates(const Request: TIndexedLookupRequest): TIndexedLookupResult;
    function TryGetPerson(Number: LongInt; out Person: TSearchPerson): Boolean;
    procedure GetFamily(Number: LongInt; out Children, Siblings: TSearchFamilyMembers);
  end;

function ReadSearchPeople(const Directory: string): TSearchPeople;
procedure ReadSearchPartnerships(const Directory: string; var People: TSearchPeople;
  out Available: Boolean);

implementation

uses
  Classes, Math, Generics.Defaults, DBParadoxFileReader, LazUTF8, LConvEncoding;

function FoldName(const Value: string): string;
begin
  Result := UTF8LowerCase(Value);
end;

function CompareNames(const Left, Right: string): Integer;
begin
  // Only rows with equal folded name keys are returned together. The order
  // between different names is internal, not an intl850 collation result.
  Result := CompareStr(FoldName(Left), FoldName(Right));
end;

function ComparePeople(constref Left, Right: TSearchPerson): Integer;
begin
  Result := CompareNames(Left.Surname, Right.Surname);
  if Result = 0 then Result := CompareNames(Left.GivenNames, Right.GivenNames);
  if Result = 0 then Result := CompareStr(Left.BirthYear, Right.BirthYear);
  if Result = 0 then Result := CompareStr(Left.BirthMonth, Right.BirthMonth);
  if Result = 0 then Result := CompareStr(Left.BirthDay, Right.BirthDay);
  if Result = 0 then Result := CompareStr(Left.BaptismYear, Right.BaptismYear);
  if Result = 0 then Result := CompareStr(Left.BaptismMonth, Right.BaptismMonth);
  if Result = 0 then Result := CompareStr(Left.BaptismDay, Right.BaptismDay);
  if Result = 0 then Result := CompareValue(Left.Number, Right.Number);
end;

constructor TReadOnlyPersonSearch.Create(const People: TSearchPeople);
var
  I: SizeInt;
begin
  inherited Create;
  FPeople := Copy(People);
  specialize TArrayHelper<TSearchPerson>.Sort(FPeople,
    specialize TComparer<TSearchPerson>.Construct(@ComparePeople));
  FByNumber := specialize TDictionary<LongInt, SizeInt>.Create;
  for I := 0 to High(FPeople) do
  begin
    if (FPeople[I].Number <= 0) or FByNumber.ContainsKey(FPeople[I].Number) then
      raise EReadOnlyPersonSearch.Create('Ungültige oder doppelte Personen-ID.');
    FByNumber.Add(FPeople[I].Number, I);
  end;
end;

destructor TReadOnlyPersonSearch.Destroy;
begin
  FByNumber.Free;
  inherited Destroy;
end;

function TReadOnlyPersonSearch.TryGetPerson(Number: LongInt;
  out Person: TSearchPerson): Boolean;
var
  Index: SizeInt;
begin
  Result := FByNumber.TryGetValue(Number, Index);
  if Result then
    Person := FPeople[Index]
  else
    Person := Default(TSearchPerson);
end;

procedure TReadOnlyPersonSearch.GetFamily(Number: LongInt;
  out Children, Siblings: TSearchFamilyMembers);
var
  Person, Row: TSearchPerson;
  HasFather, HasMother, SharedFather, SharedMother: Boolean;
  ChildCount, SiblingCount: SizeInt;

  procedure Add(var List: TSearchFamilyMembers; var Count: SizeInt;
    Father, Mother: Boolean);
  begin
    if Count = Length(List) then SetLength(List, Count * 2 + 8);
    List[Count].Number := Row.Number;
    List[Count].SharedFather := Father;
    List[Count].SharedMother := Mother;
    Inc(Count);
  end;

begin
  Children := nil;
  Siblings := nil;
  if not TryGetPerson(Number, Person) then Exit;
  HasFather := not Person.FatherFieldUnavailable and (Person.FatherNumber > 0) and
    (Person.FatherNumber <> Number) and FByNumber.ContainsKey(Person.FatherNumber);
  HasMother := not Person.MotherFieldUnavailable and (Person.MotherNumber > 0) and
    (Person.MotherNumber <> Number) and FByNumber.ContainsKey(Person.MotherNumber);
  ChildCount := 0;
  SiblingCount := 0;
  // FPeople already has the same deterministic order as the search results.
  for Row in FPeople do
  begin
    if Row.Number = Number then Continue;
    if (not Row.FatherFieldUnavailable and (Row.FatherNumber = Number)) or
       (not Row.MotherFieldUnavailable and (Row.MotherNumber = Number)) then
      Add(Children, ChildCount, False, False);
    SharedFather := HasFather and not Row.FatherFieldUnavailable and
      (Row.FatherNumber = Person.FatherNumber) and (Row.FatherNumber <> Row.Number);
    SharedMother := HasMother and not Row.MotherFieldUnavailable and
      (Row.MotherNumber = Person.MotherNumber) and (Row.MotherNumber <> Row.Number);
    if SharedFather or SharedMother then
      Add(Siblings, SiblingCount, SharedFather, SharedMother);
  end;
  SetLength(Children, ChildCount);
  SetLength(Siblings, SiblingCount);
end;

function TReadOnlyPersonSearch.FindCandidates(
  const Request: TIndexedLookupRequest): TIndexedLookupResult;
var
  Numbers: TTable9RecordNumbers;
  Surname, GivenNames: string;
  Row: TSearchPerson;
  Count: SizeInt;

  function QueryKey(const Value: string): string;
  begin
    if CP850ToUTF8(UTF8ToCP850(Value)) <> Value then
      raise EReadOnlyPersonSearch.Create(
        'Der Suchtext enthält Zeichen außerhalb des unterstützten Zeichensatzes CP850.');
    Result := FoldName(Value);
  end;

begin
  if not SameText(Request.IndexName, 'geba') then
    raise EUnknownLookupIndex.Create('Expected the geba index.');
  if Length(Request.KeyValues) <> 2 then
    raise EInvalidLookupKey.Create('Expected surname and given-name keys.');
  Surname := QueryKey(Request.KeyValues[0]);
  GivenNames := QueryKey(Request.KeyValues[1]);
  Numbers := nil;
  SetLength(Numbers, Length(FPeople));
  Count := 0;
  for Row in FPeople do
    if (FoldName(Row.Surname) = Surname) and
       (FoldName(Row.GivenNames) = GivenNames) then
    begin
      Numbers[Count] := Row.Number;
      Inc(Count);
    end;
  SetLength(Numbers, Count);
  Result := CreateIndexedLookupResult(Numbers);
end;

function ReadParadoxSortOrder(Stream: TStream;
  const Fields: TDBParadoxFileFields): string;
const
  DataHeaderSize = $78;
  ShortTableNameSize = 79;
  LongTableNameSize = 261;
var
  Prefix: array[0..DataHeaderSize - 1] of Byte;
  HeaderSize, FieldCount, Offset, TableNameSize, I: Integer;
  Header: TBytes;
  NameLength: SizeInt;
  Start: Integer;
begin
  Stream.ReadBuffer(Prefix, SizeOf(Prefix));
  HeaderSize := Prefix[2] or (Integer(Prefix[3]) shl 8);
  FieldCount := Prefix[$21] or (Integer(Prefix[$22]) shl 8);
  if (HeaderSize < SizeOf(Prefix)) or (HeaderSize > Stream.Size) or
     (FieldCount <> Length(Fields)) or not (Prefix[$39] in [$09..$0C]) then
    raise EReadOnlyPersonSearch.Create('Ungültiger Paradox-Dateikopf.');
  Header := nil;
  SetLength(Header, HeaderSize);
  Stream.Position := 0;
  Stream.ReadBuffer(Header[0], HeaderSize);
  if Prefix[$39] = $0C then
    TableNameSize := LongTableNameSize
  else
    TableNameSize := ShortTableNameSize;
  // Field descriptors, table/field-name pointers, table name, field names,
  // then a Word per field. The sort-order string follows these ordinals.
  Offset := DataHeaderSize + FieldCount * 6 + 4 + TableNameSize;
  for I := 0 to High(Fields) do
  begin
    NameLength := Length(Fields[I].Name);
    if (Offset + NameLength >= Length(Header)) or
       (Header[Offset + NameLength] <> 0) then
      raise EReadOnlyPersonSearch.Create('Ungültige Paradox-Feldnamenliste.');
    Inc(Offset, NameLength + 1);
  end;
  Inc(Offset, FieldCount * SizeOf(Word));
  Start := Offset;
  while (Offset < Length(Header)) and (Header[Offset] in [33..126]) do
    Inc(Offset);
  if (Offset = Start) or (Offset >= Length(Header)) or (Header[Offset] <> 0) then
    raise EReadOnlyPersonSearch.Create('Paradox-Sortierkennung fehlt oder ist ungültig.');
  SetString(Result, PAnsiChar(@Header[Start]), Offset - Start);
end;

function ReadSearchPeople(const Directory: string): TSearchPeople;
var
  Fields: TDBParadoxFileFields;
  Rows: TDBParadoxFileRows;
  RecordSize, I: Integer;
  Number, Surname, GivenNames, BYr, BMo, BDay, TYr, TMo, TDay: Integer;
  Father, Mother: Integer;
  BirthPlace, BaptismPlace, Occupation, Residence: Integer;
  DYr, DMo, DDay, DeathPlace, UYr, UMo, UDay, BurialPlace: Integer;
  Path, SortOrder: string;
  Stream: TFileStream;
  CP850: Boolean;

  function FindField(const Name: string; FieldType: Byte;
    Required: Boolean = True): Integer;
  begin
    for Result := 0 to High(Fields) do
      if SameText(Fields[Result].Name, Name) then
      begin
        if (Fields[Result].FieldType <> FieldType) or
           ((FieldType = $04) and (Fields[Result].FieldLength <> 4)) then
          raise EReadOnlyPersonSearch.CreateFmt('Falscher Feldtyp: %s', [Name]);
        Exit;
      end;
    if Required then
      raise EReadOnlyPersonSearch.CreateFmt('Fehlendes Feld in AWD.DB: %s', [Name]);
    Result := -1;
  end;

  function ReadText(FieldIndex: Integer; AllowCP850: Boolean = False): string;
  var
    Start, N: Integer;
  begin
    if FieldIndex < 0 then Exit('');
    Start := Fields[FieldIndex].Offset;
    N := 0;
    while (N < Fields[FieldIndex].FieldLength) and (Rows[I].Data[Start + N] <> 0) do
    begin
      if not (CP850 and AllowCP850) and
         (Rows[I].Data[Start + N] > 127) then
        raise EReadOnlyPersonSearch.CreateFmt('Nicht-ASCII-Daten im Feld %s werden für diese Tabelle nicht unterstützt.',
          [Fields[FieldIndex].Name]);
      Inc(N);
    end;
    if N = 0 then Exit('');
    SetString(Result, PAnsiChar(@Rows[I].Data[Start]), N);
    Result := TrimRight(Result);
    if CP850 and AllowCP850 then
      Result := CP850ToUTF8(Result);
  end;

  function ReadNumber(FieldIndex: Integer): LongInt;
  var
    P: Integer;
    D: Cardinal;
  begin
    if FieldIndex < 0 then Exit(0);
    P := Fields[FieldIndex].Offset;
    D := (Cardinal(Rows[I].Data[P]) shl 24) or
         (Cardinal(Rows[I].Data[P + 1]) shl 16) or
         (Cardinal(Rows[I].Data[P + 2]) shl 8) or Rows[I].Data[P + 3];
    if D = 0 then Exit(0);
    Result := LongInt(D xor $80000000);
  end;

begin
  Result := nil;
  if (Directory = '') or not DirectoryExists(Directory) then
    raise EReadOnlyPersonSearch.Create('Testdatenverzeichnis nicht gefunden.');
  Path := IncludeTrailingPathDelimiter(ExpandFileName(Directory)) + 'AWD.DB';
  // Keep a read-only handle denying writes while the reader loads the rows.
  Stream := TFileStream.Create(Path, fmOpenRead or fmShareDenyWrite);
  try
    ReadDBParadoxTable(Path, Fields, Rows, RecordSize);
    SortOrder := ReadParadoxSortOrder(Stream, Fields);
  finally
    Stream.Free;
  end;
  CP850 := SameText(SortOrder, 'intl850');
  if not CP850 and not SameText(SortOrder, 'DBWINUS0') then
    raise EReadOnlyPersonSearch.CreateFmt('Nicht unterstützte Paradox-Sortierkennung: %s.', [SortOrder]);
  Number := FindField('Nummer', $04);
  Father := FindField('Vater', $04, False);
  Mother := FindField('Mutter', $04, False);
  Surname := FindField('Name', $01);
  GivenNames := FindField('Vornamen', $01);
  BYr := FindField('Gebjahr', $01);
  BMo := FindField('Gebmonat', $01);
  BDay := FindField('Gebtag', $01);
  TYr := FindField('Taufjahr', $01);
  TMo := FindField('Taufmonat', $01);
  TDay := FindField('Tauftag', $01);
  BirthPlace := FindField('Gebort', $01, False);
  BaptismPlace := FindField('Taufort', $01, False);
  Occupation := FindField('Beruf', $01, False);
  Residence := FindField('Lebensort', $01, False);
  DYr := FindField('Stjahr', $01, False);
  DMo := FindField('Stmonat', $01, False);
  DDay := FindField('Sttag', $01, False);
  DeathPlace := FindField('Stort', $01, False);
  UYr := FindField('Begjahr', $01, False);
  UMo := FindField('Begmonat', $01, False);
  UDay := FindField('Begtag', $01, False);
  BurialPlace := FindField('Begort', $01, False);
  SetLength(Result, Length(Rows));
  for I := 0 to High(Rows) do
  begin
    Result[I].Number := ReadNumber(Number);
    Result[I].FatherNumber := ReadNumber(Father);
    Result[I].MotherNumber := ReadNumber(Mother);
    Result[I].FatherFieldUnavailable := Father < 0;
    Result[I].MotherFieldUnavailable := Mother < 0;
    Result[I].Surname := ReadText(Surname, True);
    Result[I].GivenNames := ReadText(GivenNames, True);
    Result[I].BirthYear := ReadText(BYr);
    Result[I].BirthMonth := ReadText(BMo);
    Result[I].BirthDay := ReadText(BDay);
    Result[I].BaptismYear := ReadText(TYr);
    Result[I].BaptismMonth := ReadText(TMo);
    Result[I].BaptismDay := ReadText(TDay);
    Result[I].BirthPlace := ReadText(BirthPlace, True);
    Result[I].BaptismPlace := ReadText(BaptismPlace, True);
    Result[I].Occupation := ReadText(Occupation, True);
    Result[I].Residence := ReadText(Residence, True);
    Result[I].DeathYear := ReadText(DYr);
    Result[I].DeathMonth := ReadText(DMo);
    Result[I].DeathDay := ReadText(DDay);
    Result[I].DeathPlace := ReadText(DeathPlace, True);
    Result[I].BurialYear := ReadText(UYr);
    Result[I].BurialMonth := ReadText(UMo);
    Result[I].BurialDay := ReadText(UDay);
    Result[I].BurialPlace := ReadText(BurialPlace, True);
  end;
end;

procedure ReadSearchPartnerships(const Directory: string; var People: TSearchPeople;
  out Available: Boolean);
var
  Path, SortOrder: string;
  Stream: TFileStream;
  Fields: TDBParadoxFileFields;
  Rows: TDBParadoxFileRows;
  RecordSize, OwnerField, PartnerField, KindField, YearField, MonthField,
    DayField, PlaceField: Integer;
  Row: TDBParadoxFileRow;
  Owners: specialize TDictionary<LongInt, SizeInt>;
  Counts: array of SizeInt;
  I, N: SizeInt;
  Owner, Partner: LongInt;

  function Field(const Name: string; Kind: Byte): Integer;
  begin
    for Result := 0 to High(Fields) do
      if SameText(Fields[Result].Name, Name) then
      begin
        if (Fields[Result].FieldType = Kind) and
           ((Kind <> $04) or (Fields[Result].FieldLength = 4)) then Exit;
        Break;
      end;
    raise EReadOnlyPersonSearch.CreateFmt('Fehlendes oder ungültiges Feld %s in MRG.DB.', [Name]);
  end;

  function ReadID(Index: Integer): LongInt;
  var
    P: Integer;
    Bits: Cardinal;
  begin
    P := Fields[Index].Offset;
    Bits := (Cardinal(Row.Data[P]) shl 24) or
      (Cardinal(Row.Data[P + 1]) shl 16) or
      (Cardinal(Row.Data[P + 2]) shl 8) or Row.Data[P + 3];
    if Bits = 0 then Exit(0);
    Result := LongInt(Bits xor $80000000);
  end;

  function ReadValue(Index: Integer): string;
  var
    P, Len: Integer;
  begin
    P := Fields[Index].Offset;
    Len := 0;
    while (Len < Fields[Index].FieldLength) and (Row.Data[P + Len] <> 0) do
    begin
      if SameText(SortOrder, 'DBWINUS0') and (Row.Data[P + Len] > 127) then
        raise EReadOnlyPersonSearch.CreateFmt('Nicht-ASCII-Daten in MRG.DB: %s.', [Fields[Index].Name]);
      Inc(Len);
    end;
    SetString(Result, PAnsiChar(@Row.Data[P]), Len);
    Result := TrimRight(Result);
    if SameText(SortOrder, 'intl850') then Result := CP850ToUTF8(Result)
    else if SameText(SortOrder, 'intl') then Result := CP437ToUTF8(Result);
  end;

begin
  Available := False;
  Path := IncludeTrailingPathDelimiter(Directory) + 'MRG.DB';
  if not FileExists(Path) then Exit;
  Stream := TFileStream.Create(Path, fmOpenRead or fmShareDenyWrite);
  try
    ReadDBParadoxTable(Path, Fields, Rows, RecordSize);
    SortOrder := ReadParadoxSortOrder(Stream, Fields);
  finally
    Stream.Free;
  end;
  if not SameText(SortOrder, 'intl850') and not SameText(SortOrder, 'intl') and
     not SameText(SortOrder, 'DBWINUS0') then
    raise EReadOnlyPersonSearch.CreateFmt('Nicht unterstützte Sortierkennung in MRG.DB: %s.', [SortOrder]);
  OwnerField := Field('Nummer', $04);
  PartnerField := Field('Epnum', $04);
  KindField := Field('Verbind', $01);
  YearField := Field('Hjahr', $01);
  MonthField := Field('Hmonat', $01);
  DayField := Field('Htag', $01);
  PlaceField := Field('Hort', $01);
  Owners := specialize TDictionary<LongInt, SizeInt>.Create;
  try
    Counts := nil;
    SetLength(Counts, Length(People));
    for I := 0 to High(People) do Owners.Add(People[I].Number, I);
    for Row in Rows do
      if Owners.TryGetValue(ReadID(OwnerField), I) then Inc(Counts[I]);
    for I := 0 to High(People) do
    begin
      People[I].Partnerships := nil;
      SetLength(People[I].Partnerships, Counts[I]);
      Counts[I] := 0;
    end;
    for Row in Rows do
    begin
      Owner := ReadID(OwnerField);
      if not Owners.TryGetValue(Owner, I) then Continue;
      Partner := ReadID(PartnerField);
      N := Counts[I];
      Inc(Counts[I]);
      with People[I].Partnerships[N] do
      begin
        PartnerNumber := Partner;
        Kind := ReadValue(KindField);
        Year := ReadValue(YearField);
        Month := ReadValue(MonthField);
        Day := ReadValue(DayField);
        Place := ReadValue(PlaceField);
      end;
    end;
  finally
    Owners.Free;
  end;
  Available := True;
end;

end.
