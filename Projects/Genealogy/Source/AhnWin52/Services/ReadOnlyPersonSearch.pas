unit ReadOnlyPersonSearch;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SysUtils, Generics.Collections, IndexedLookupContract, GenealogyDataModule,
  ReadOnlyPersonAddress;

type
  EReadOnlyPersonSearch = class(Exception);

  TSearchPartnership = record
    RecordNumber, PartnerNumber: LongInt;
    ReverseReferenceCount: SizeInt;
    SortYear, SortMonth: string;
    Kind, Year, Month, Day, Place, Ceremony, MarriageSource: string;
    CivilYear, CivilMonth, CivilDay, CivilPlace, CivilCeremony, CivilSource: string;
    SeparationYear, SeparationMonth, SeparationDay, SeparationPlace,
      SeparationSource: string;
    MarriageSourceAbbreviation, MarriageSourceEvent, MarriageSourceFrom,
      MarriageSourceTo, MarriageSourceLocation, MarriageSourceRepository,
      MarriageSourceShelf, MarriageSourceMedia: string;
    MarriageSourceMatchCount: SizeInt;
    CivilSourceAbbreviation, CivilSourceEvent, CivilSourceFrom, CivilSourceTo,
      CivilSourceLocation, CivilSourceRepository, CivilSourceShelf,
      CivilSourceMedia: string;
    CivilSourceMatchCount: SizeInt;
    SeparationSourceAbbreviation, SeparationSourceEvent, SeparationSourceFrom,
      SeparationSourceTo, SeparationSourceLocation, SeparationSourceRepository,
      SeparationSourceShelf, SeparationSourceMedia: string;
    SeparationSourceMatchCount: SizeInt;
    SourceMetadataAvailable: Boolean;
    SourceMetadataByLocale: Boolean;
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
    Address: TReadOnlyAddress;
    Partnerships: TSearchPartnerships;
  end;
  TSearchPeople = array of TSearchPerson;

  TSearchFamilyMember = record
    Number: LongInt;
    SharedFather, SharedMother: Boolean;
  end;
  TSearchFamilyMembers = array of TSearchFamilyMember;

  IReadOnlyPersonSnapshot = interface
    ['{A1E2A128-4EC9-43D1-9CBF-37B9539D0C88}']
    function TryGetPerson(Number: LongInt; out Person: TSearchPerson): Boolean;
    function FindPreviewPerson(const Surname, GivenNames: string): LongInt;
    function FindPreviewGivenNameMatches(
      const GivenNames: string): TTable9RecordNumbers;
    function GetOverview(Number: LongInt): TTable9RecordNumbers;
    procedure GetFamily(Number: LongInt; out Children, Siblings: TSearchFamilyMembers);
  end;

  // An in-memory snapshot: this code does not open any legacy editing cursor.
  TReadOnlyPersonSearch = class(TInterfacedObject, IIndexedLookupProvider,
    IReadOnlyPersonSnapshot)
  private
    FPeople: TSearchPeople;
    FByNumber: specialize TDictionary<LongInt, SizeInt>;
  public
    constructor Create(const People: TSearchPeople);
    destructor Destroy; override;
    function FindCandidates(const Request: TIndexedLookupRequest): TIndexedLookupResult;
    function TryGetPerson(Number: LongInt; out Person: TSearchPerson): Boolean;
    function FindPreviewPerson(const Surname, GivenNames: string): LongInt;
    function FindPreviewGivenNameMatches(
      const GivenNames: string): TTable9RecordNumbers;
    function GetOverview(Number: LongInt): TTable9RecordNumbers;
    procedure GetFamily(Number: LongInt; out Children, Siblings: TSearchFamilyMembers);
  end;

function ReadSearchPeople(const Directory: string): TSearchPeople;
procedure ReadSearchPartnerships(const Directory: string; var People: TSearchPeople;
  out Available: Boolean);
procedure ResolveSearchPartnershipSources(const Directory: string;
  var People: TSearchPeople; out Available: Boolean);
procedure ReadSearchSnapshotFromDataModule(
  DataModule: TGenealogyDataModule; out People: TSearchPeople;
  out PartnershipsAvailable, SourceMetadataAvailable: Boolean);

implementation

uses
  Classes, Math, DB, SQLDB, Generics.Defaults, DBParadoxFileReader, DBParadoxFamilyLock,
  LazUTF8, LConvEncoding
  {$IFDEF UNIX}, ctypes, clocale{$ENDIF};

{$IFDEF UNIX}
function strcoll(Left, Right: PChar): cint; cdecl; external 'c' name 'strcoll';
{$ENDIF}
{$IFDEF LINUX}
const LinuxLCCollate = 3;
function query_collation_locale(Category: cint; Locale: PChar): PChar; cdecl;
  external 'c' name 'setlocale';
{$ENDIF}

{$IFDEF MSWINDOWS}
function CompareStringW(Locale: LongWord; Flags: LongWord; Left: PWideChar;
  LeftLength: Integer; Right: PWideChar; RightLength: Integer): Integer;
  stdcall; external 'kernel32' name 'CompareStringW';
function GetUserDefaultLCID: LongWord; stdcall;
  external 'kernel32' name 'GetUserDefaultLCID';
{$ENDIF}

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

function CopySearchPerson(const Person: TSearchPerson): TSearchPerson;
begin
  Result := Person;
  Result.Partnerships := Copy(Person.Partnerships);
end;

constructor TReadOnlyPersonSearch.Create(const People: TSearchPeople);
var
  I: SizeInt;
begin
  inherited Create;
  FPeople := Copy(People);
  for I := 0 to High(FPeople) do
    FPeople[I].Partnerships := Copy(People[I].Partnerships);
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
    Person := CopySearchPerson(FPeople[Index])
  else
    Person := Default(TSearchPerson);
end;

function TReadOnlyPersonSearch.FindPreviewPerson(const Surname,
  GivenNames: string): LongInt;
var
  LastKey, FirstKey: string;
  Row: TSearchPerson;
begin
  if (CP850ToUTF8(UTF8ToCP850(Surname)) <> Surname) or
     (CP850ToUTF8(UTF8ToCP850(GivenNames)) <> GivenNames) then
    raise EReadOnlyPersonSearch.Create(
      'Der Suchtext enthält Zeichen außerhalb des unterstützten Zeichensatzes CP850.');
  LastKey := FoldName(Surname);
  FirstKey := FoldName(GivenNames);
  for Row in FPeople do
    if (Pos(LastKey, FoldName(Row.Surname)) = 1) and
       ((FirstKey = '') or (Pos(FirstKey, FoldName(Row.GivenNames)) = 1)) then
      Exit(Row.Number);
  Result := 0;
end;

function TReadOnlyPersonSearch.GetOverview(Number: LongInt): TTable9RecordNumbers;
var
  Index, StartIndex, Count, I: SizeInt;
begin
  Result := nil;
  if not FByNumber.TryGetValue(Number, Index) then Exit;
  Count := Min(20, Length(FPeople));
  StartIndex := Max(0, Min(Index - 10, Length(FPeople) - Count));
  SetLength(Result, Count);
  for I := 0 to Count - 1 do
    Result[I] := FPeople[StartIndex + I].Number;
end;

function TReadOnlyPersonSearch.FindPreviewGivenNameMatches(
  const GivenNames: string): TTable9RecordNumbers;
var
  FirstKey: string;
  Row: TSearchPerson;
  Count: SizeInt;
begin
  Result := nil;
  if GivenNames = '' then Exit;
  if CP850ToUTF8(UTF8ToCP850(GivenNames)) <> GivenNames then
    raise EReadOnlyPersonSearch.Create(
      'Der Suchtext enthält Zeichen außerhalb des unterstützten Zeichensatzes CP850.');
  FirstKey := FoldName(GivenNames);
  SetLength(Result, Length(FPeople));
  Count := 0;
  for Row in FPeople do
    if Pos(FirstKey, FoldName(Row.GivenNames)) = 1 then
    begin
      Result[Count] := Row.Number;
      Inc(Count);
    end;
  SetLength(Result, Count);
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

procedure ReadPreviewTable(const Path: string; out Fields: TDBParadoxFileFields;
  out Rows: TDBParadoxFileRows; out RecordSize: Integer; out SortOrder: string);
var
  FamilyLock: TDBParadoxFamilyLock;
  JournalPath: string;
  Stream: TFileStream;
begin
  FamilyLock := nil;
  try
    try
      FamilyLock := TDBParadoxFamilyLock.Create(Path, True);
    except
      on E: EDBParadoxFamilyLockError do
        raise EReadOnlyPersonSearch.Create(E.Message);
    end;
    JournalPath := Path + '.dbparadox-journal';
    if FileExists(JournalPath) or DirectoryExists(JournalPath) then
      raise EReadOnlyPersonSearch.CreateFmt(
        'Für die Tabelle steht eine Wiederherstellung aus: %s.', [Path]);
    Stream := TFileStream.Create(Path, fmOpenRead or fmShareDenyWrite);
    try
      ReadDBParadoxTable(Path, Fields, Rows, RecordSize);
      SortOrder := ReadParadoxSortOrder(Stream, Fields);
    finally
      Stream.Free;
    end;
    if FileExists(JournalPath) or DirectoryExists(JournalPath) then
      raise EReadOnlyPersonSearch.CreateFmt(
        'Während des Lesens wurde ein Wiederherstellungsjournal angelegt: %s.', [Path]);
    if not FamilyLock.Locked and
       (FileExists(FamilyLock.LockPath) or DirectoryExists(FamilyLock.LockPath)) then
      raise EReadOnlyPersonSearch.CreateFmt(
        'Während des Lesens wurde eine Tabellensperre angelegt: %s.', [Path]);
  finally
    FamilyLock.Free;
  end;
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
  ReadPreviewTable(Path, Fields, Rows, RecordSize, SortOrder);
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
    Result[I].BirthYear := ReadText(BYr, True);
    Result[I].BirthMonth := ReadText(BMo, True);
    Result[I].BirthDay := ReadText(BDay, True);
    Result[I].BaptismYear := ReadText(TYr, True);
    Result[I].BaptismMonth := ReadText(TMo, True);
    Result[I].BaptismDay := ReadText(TDay, True);
    Result[I].BirthPlace := ReadText(BirthPlace, True);
    Result[I].BaptismPlace := ReadText(BaptismPlace, True);
    Result[I].Occupation := ReadText(Occupation, True);
    Result[I].Residence := ReadText(Residence, True);
    Result[I].DeathYear := ReadText(DYr, True);
    Result[I].DeathMonth := ReadText(DMo, True);
    Result[I].DeathDay := ReadText(DDay, True);
    Result[I].DeathPlace := ReadText(DeathPlace, True);
    Result[I].BurialYear := ReadText(UYr, True);
    Result[I].BurialMonth := ReadText(UMo, True);
    Result[I].BurialDay := ReadText(UDay, True);
    Result[I].BurialPlace := ReadText(BurialPlace, True);
  end;
end;

procedure ReadSearchPartnerships(const Directory: string; var People: TSearchPeople;
  out Available: Boolean);
var
  Path, SortOrder: string;
  Fields: TDBParadoxFileFields;
  Rows: TDBParadoxFileRows;
  RecordSize, RecordField, OwnerField, PartnerField, KindField, YearField,
    MonthField, DayField, PlaceField, CeremonyField, MarriageSourceField,
    CivilYearField, CivilMonthField, CivilDayField, CivilPlaceField,
    CivilCeremonyField, CivilSourceField, SeparationYearField,
    SeparationMonthField, SeparationDayField, SeparationPlaceField,
    SeparationSourceField, SortYearField, SortMonthField: Integer;
  Row: TDBParadoxFileRow;
  Owners: specialize TDictionary<LongInt, SizeInt>;
  Counts: array of SizeInt;
  I, J, K, N, PartnerIndex: SizeInt;
  Owner, Partner: LongInt;
  TempPartnership: TSearchPartnership;

  function SameEvent(const Left, Right: TSearchPartnership): Boolean;
  begin
    // The legacy app may store extended civil/separation details on only one
    // side of a pair. Match the base event and the num-index date keys only.
    Result := (Left.Kind = Right.Kind) and
      (Left.Year = Right.Year) and (Left.Month = Right.Month) and
      (Left.Day = Right.Day) and (Left.Place = Right.Place) and
      (Left.SortYear = Right.SortYear) and (Left.SortMonth = Right.SortMonth);
  end;

  function Field(const Name: string; Kind: Byte; Width: Integer = 0): Integer;
  begin
    for Result := 0 to High(Fields) do
      if SameText(Fields[Result].Name, Name) then
      begin
        if (Fields[Result].FieldType = Kind) and
           ((Kind <> $04) or (Fields[Result].FieldLength = 4)) and
           ((Width = 0) or (Fields[Result].FieldLength = Width)) then Exit;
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

  function ReadText(Index: Integer): string;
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

  function ReadSortPart(Index: Integer): string;
  var
    P, Len: Integer;
  begin
    P := Fields[Index].Offset;
    Len := 0;
    while (Len < Fields[Index].FieldLength) and (Row.Data[P + Len] <> 0) do Inc(Len);
    if SameText(SortOrder, 'DBWINUS0') and (Len > 0) and (Row.Data[P] > 127) then
      raise EReadOnlyPersonSearch.CreateFmt('Nicht-ASCII-Sortierwert in MRG.DB: %s.',
        [Fields[Index].Name]);
    SetString(Result, PAnsiChar(@Row.Data[P]), Len);
    Result := TrimRight(Result);
  end;

begin
  Available := False;
  Path := IncludeTrailingPathDelimiter(Directory) + 'MRG.DB';
  if not FileExists(Path) then Exit;
  ReadPreviewTable(Path, Fields, Rows, RecordSize, SortOrder);
  if not SameText(SortOrder, 'intl850') and not SameText(SortOrder, 'intl') and
     not SameText(SortOrder, 'DBWINUS0') then
    raise EReadOnlyPersonSearch.CreateFmt('Nicht unterstützte Sortierkennung in MRG.DB: %s.', [SortOrder]);
  RecordField := -1;
  for I := 0 to High(Fields) do
    if SameText(Fields[I].Name, 'Numr') and (Fields[I].FieldLength = 4) and
       (Fields[I].FieldType in [$04, $16]) then
    begin
      RecordField := I;
      Break;
    end;
  if RecordField < 0 then
    raise EReadOnlyPersonSearch.Create('Fehlendes oder ungültiges Feld Numr in MRG.DB.');
  OwnerField := Field('Nummer', $04, 4);
  PartnerField := Field('Epnum', $04, 4);
  KindField := Field('Verbind', $01, 20);
  YearField := Field('Hjahr', $01, 4);
  MonthField := Field('Hmonat', $01, 2);
  DayField := Field('Htag', $01, 2);
  PlaceField := Field('Hort', $01, 40);
  CeremonyField := Field('Trauz', $01, 120);
  CivilYearField := Field('Sajahr', $01, 4);
  CivilMonthField := Field('Samonat', $01, 2);
  CivilDayField := Field('Satag', $01, 2);
  CivilPlaceField := Field('Saort', $01, 40);
  CivilCeremonyField := Field('Satrauz', $01, 120);
  MarriageSourceField := Field('Hqu', $01, 150);
  CivilSourceField := Field('Saqu', $01, 150);
  SeparationSourceField := Field('Schqu', $01, 150);
  SeparationYearField := Field('Schjahr', $01, 4);
  SeparationMonthField := Field('Schmonat', $01, 2);
  SeparationDayField := Field('Schtag', $01, 2);
  SeparationPlaceField := Field('Schort', $01, 40);
  SortYearField := Field('Indj', $01, 4);
  SortMonthField := Field('Indm', $01, 2);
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
        RecordNumber := ReadID(RecordField);
        PartnerNumber := Partner;
        SortYear := ReadSortPart(SortYearField);
        SortMonth := ReadSortPart(SortMonthField);
        Kind := ReadText(KindField);
        Year := ReadText(YearField);
        Month := ReadText(MonthField);
        Day := ReadText(DayField);
        Place := ReadText(PlaceField);
        Ceremony := ReadText(CeremonyField);
        MarriageSource := ReadText(MarriageSourceField);
        CivilYear := ReadText(CivilYearField);
        CivilMonth := ReadText(CivilMonthField);
        CivilDay := ReadText(CivilDayField);
        CivilPlace := ReadText(CivilPlaceField);
        CivilCeremony := ReadText(CivilCeremonyField);
        CivilSource := ReadText(CivilSourceField);
        SeparationYear := ReadText(SeparationYearField);
        SeparationMonth := ReadText(SeparationMonthField);
        SeparationDay := ReadText(SeparationDayField);
        SeparationPlace := ReadText(SeparationPlaceField);
        SeparationSource := ReadText(SeparationSourceField);
      end;
    end;
    // Mark paired references; keep orphan and one-sided references visible.
    for I := 0 to High(People) do
      for J := 0 to High(People[I].Partnerships) do
      begin
        Partner := People[I].Partnerships[J].PartnerNumber;
        if (Partner <= 0) or (Partner = People[I].Number) or
           not Owners.TryGetValue(Partner, PartnerIndex) then Continue;
        for K := 0 to High(People[PartnerIndex].Partnerships) do
          if (People[PartnerIndex].Partnerships[K].PartnerNumber = People[I].Number) and
             SameEvent(People[I].Partnerships[J], People[PartnerIndex].Partnerships[K]) then
            Inc(People[I].Partnerships[J].ReverseReferenceCount);
      end;

    // BDE index num: Nummer, Indj, Indm and the primary key Numr.
    for I := 0 to High(People) do
      for J := 1 to High(People[I].Partnerships) do
      begin
        TempPartnership := People[I].Partnerships[J];
        N := J;
        while (N > 0) and
          ((CompareStr(People[I].Partnerships[N - 1].SortYear, TempPartnership.SortYear) > 0) or
           ((People[I].Partnerships[N - 1].SortYear = TempPartnership.SortYear) and
            (CompareStr(People[I].Partnerships[N - 1].SortMonth, TempPartnership.SortMonth) > 0)) or
           ((People[I].Partnerships[N - 1].SortYear = TempPartnership.SortYear) and
            (People[I].Partnerships[N - 1].SortMonth = TempPartnership.SortMonth) and
            (People[I].Partnerships[N - 1].RecordNumber > TempPartnership.RecordNumber))) do
        begin
          People[I].Partnerships[N] := People[I].Partnerships[N - 1];
          Dec(N);
        end;
        People[I].Partnerships[N] := TempPartnership;
      end;
  finally
    Owners.Free;
  end;
  Available := True;
end;

procedure ResolveSearchPartnershipSources(const Directory: string;
  var People: TSearchPeople; out Available: Boolean);
type
  TSourceRecord = record
    Number: LongInt;
    Title, Abbreviation, EventName, DateFrom, DateTo, Location,
      Repository, Shelf, Media: string;
  end;
  TSourceRecords = array of TSourceRecord;
var
  Path, SortOrder, LocaleName, RawLocale: string;
  {$IFDEF LINUX}
  ActiveLocale: PChar;
  {$ENDIF}
  Fields: TDBParadoxFileFields;
  Rows: TDBParadoxFileRows;
  RecordSize, NumberField, TitleField, AbbreviationField, EventField,
    FromField, ToField, LocationField, RepositoryField, ShelfField,
    MediaField: Integer;
  Row: TDBParadoxFileRow;
  Sources: TSourceRecords;
  I, J, K, N: SizeInt;
  RecordValue: TSourceRecord;
  Partnership: ^TSearchPartnership;

  function Field(const Name: string; Kind: Byte; Width: Integer = 0): Integer;
  begin
    for Result := 0 to High(Fields) do
      if SameText(Fields[Result].Name, Name) then
      begin
        if ((Fields[Result].FieldType = Kind) or
            ((Kind = $04) and (Fields[Result].FieldType = $16))) and
           ((Kind <> $04) or (Fields[Result].FieldLength = 4)) and
           ((Width = 0) or (Fields[Result].FieldLength = Width)) then Exit;
        Break;
      end;
    raise EReadOnlyPersonSearch.CreateFmt('Fehlendes oder ungültiges Feld %s in sour2.DB.', [Name]);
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

  function ReadText(Index: Integer): string;
  var
    P, Len: Integer;
    RawText: RawByteString;
  begin
    P := Fields[Index].Offset;
    Len := 0;
    while (Len < Fields[Index].FieldLength) and (Row.Data[P + Len] <> 0) do
      Inc(Len);
    SetString(RawText, PAnsiChar(@Row.Data[P]), Len);
    Result := CP1252ToUTF8(TrimRight(AnsiString(RawText)));
  end;

  function CompareLocaleText(const Left, Right: string): Integer;
  var
    A, B: RawByteString;
    WideA, WideB: UnicodeString;
    NativeResult: Integer;
  begin
    {$IFDEF UNIX}
    A := UTF8ToCP1252(Left);
    B := UTF8ToCP1252(Right);
    if CP1252ToUTF8(A) <> Left then
      raise EReadOnlyPersonSearch.Create('Nicht darstellbarer Unicode-Titel für ANSIINTL.');
    if CP1252ToUTF8(B) <> Right then
      raise EReadOnlyPersonSearch.Create('Nicht darstellbarer Unicode-Titel für ANSIINTL.');
    if (Pos(#0, string(A)) > 0) or (Pos(#0, string(B)) > 0) then
      raise EReadOnlyPersonSearch.Create('Nullzeichen in sour2-Titel nicht unterstützt.');
    Result := strcoll(PChar(A + #0), PChar(B + #0));
    {$ENDIF}
    {$IFDEF MSWINDOWS}
    WideA := UTF8Decode(Left);
    WideB := UTF8Decode(Right);
    NativeResult := CompareStringW(GetUserDefaultLCID, 1, PWideChar(WideA), Length(WideA),
      PWideChar(WideB), Length(WideB));
    if NativeResult = 0 then RaiseLastOSError;
    Result := NativeResult - 2;
    {$ENDIF}
    {$IFNDEF UNIX}{$IFNDEF MSWINDOWS}
    raise EReadOnlyPersonSearch.Create('ANSIINTL-Titelsortierung auf dieser Plattform nicht verfügbar.');
    {$ENDIF}{$ENDIF}
  end;

  function SameSourceTitle(const StoredTitle, RequestedTitle: string): Boolean;
  var
    StoredKey, RequestedKey: string;
  begin
    StoredKey := StoredTitle;
    RequestedKey := RequestedTitle;
    while (Length(StoredKey) > 0) and (StoredKey[Length(StoredKey)] = ' ') do
      SetLength(StoredKey, Length(StoredKey) - 1);
    while (Length(RequestedKey) > 0) and
      (RequestedKey[Length(RequestedKey)] = ' ') do
      SetLength(RequestedKey, Length(RequestedKey) - 1);
    Result := (StoredTitle = RequestedTitle) and
      (CompareLocaleText(StoredKey, RequestedKey) = 0);
  end;

  procedure SetMetadata(var Target: TSearchPartnership; const Source: TSourceRecord);
  begin
    if (Target.MarriageSource <> '') and
       SameSourceTitle(Source.Title, Target.MarriageSource) then
    begin
      Inc(Target.MarriageSourceMatchCount);
      if Target.MarriageSourceMatchCount = 1 then
      begin
        Target.MarriageSourceAbbreviation := Source.Abbreviation;
        Target.MarriageSourceEvent := Source.EventName;
        Target.MarriageSourceFrom := Source.DateFrom;
        Target.MarriageSourceTo := Source.DateTo;
        Target.MarriageSourceLocation := Source.Location;
        Target.MarriageSourceRepository := Source.Repository;
        Target.MarriageSourceShelf := Source.Shelf;
        Target.MarriageSourceMedia := Source.Media;
      end;
    end;
    if (Target.CivilSource <> '') and
       SameSourceTitle(Source.Title, Target.CivilSource) then
    begin
      Inc(Target.CivilSourceMatchCount);
      if Target.CivilSourceMatchCount = 1 then
      begin
        Target.CivilSourceAbbreviation := Source.Abbreviation;
        Target.CivilSourceEvent := Source.EventName;
        Target.CivilSourceFrom := Source.DateFrom;
        Target.CivilSourceTo := Source.DateTo;
        Target.CivilSourceLocation := Source.Location;
        Target.CivilSourceRepository := Source.Repository;
        Target.CivilSourceShelf := Source.Shelf;
        Target.CivilSourceMedia := Source.Media;
      end;
    end;
    if (Target.SeparationSource <> '') and
       SameSourceTitle(Source.Title, Target.SeparationSource) then
    begin
      Inc(Target.SeparationSourceMatchCount);
      if Target.SeparationSourceMatchCount = 1 then
      begin
        Target.SeparationSourceAbbreviation := Source.Abbreviation;
        Target.SeparationSourceEvent := Source.EventName;
        Target.SeparationSourceFrom := Source.DateFrom;
        Target.SeparationSourceTo := Source.DateTo;
        Target.SeparationSourceLocation := Source.Location;
        Target.SeparationSourceRepository := Source.Repository;
        Target.SeparationSourceShelf := Source.Shelf;
        Target.SeparationSourceMedia := Source.Media;
      end;
    end;
  end;

begin
  Available := False;
  Path := IncludeTrailingPathDelimiter(Directory) + 'sour2.DB';
  if not FileExists(Path) then Exit;
  ReadPreviewTable(Path, Fields, Rows, RecordSize, SortOrder);
  if not SameText(SortOrder, 'ANSIINTL') then
    raise EReadOnlyPersonSearch.CreateFmt(
      'Nicht unterstützte Sortierkennung in sour2.DB: %s.', [SortOrder]);
  if Length(People) = 0 then
  begin
    Available := True;
    Exit;
  end;
  if (Length(Rows) > 0) and (Length(People) > 0) then
  begin
    NumberField := Field('N', $04, 4);
    TitleField := Field('Titel', $01, 80);
    AbbreviationField := Field('Abk', $01, 80);
    EventField := Field('Ereig', $01, 40);
    FromField := Field('Von', $01, 10);
    ToField := Field('Bis', $01, 10);
    LocationField := Field('Standort', $01, 40);
    RepositoryField := Field('Rep', $01, 60);
    ShelfField := Field('Bestand', $01, 40);
    MediaField := Field('Med', $01, 20);
  end;
  RawLocale := GetEnvironmentVariable('LC_COLLATE');
  if RawLocale = '' then RawLocale := GetEnvironmentVariable('LANG');
  LocaleName := RawLocale;
  if Length(Rows) = 0 then
  begin
    if (Length(People) > 0) and (Length(People[0].Partnerships) > 0) then
    begin
      for I := 0 to High(People) do
        for J := 0 to High(People[I].Partnerships) do
        begin
          People[I].Partnerships[J].SourceMetadataAvailable := True;
          People[I].Partnerships[J].SourceMetadataByLocale := True;
        end;
    end;
    Available := True;
    Exit;
  end;
  {$IFDEF UNIX}
  {$IFDEF LINUX}
  ActiveLocale := query_collation_locale(LinuxLCCollate, nil);
  if ActiveLocale = nil then LocaleName := ''
  else LocaleName := string(ActiveLocale);
  {$ENDIF}
  if (LocaleName = '') or SameText(LocaleName, 'C') or
     SameText(LocaleName, 'POSIX') then
    raise EReadOnlyPersonSearch.Create(
      'ANSIINTL-Quellenmetadaten benötigen eine aktive OS-Sortierlocale.');
  {$ENDIF}

  SetLength(Sources, Length(Rows));
  for I := 0 to High(Rows) do
  begin
    Row := Rows[I];
    Sources[I].Number := ReadID(NumberField);
    Sources[I].Title := ReadText(TitleField);
    Sources[I].Abbreviation := ReadText(AbbreviationField);
    Sources[I].EventName := ReadText(EventField);
    Sources[I].DateFrom := ReadText(FromField);
    Sources[I].DateTo := ReadText(ToField);
    Sources[I].Location := ReadText(LocationField);
    Sources[I].Repository := ReadText(RepositoryField);
    Sources[I].Shelf := ReadText(ShelfField);
    Sources[I].Media := ReadText(MediaField);
  end;
  for I := 0 to High(Sources) do
    for J := I + 1 to High(Sources) do
      if (CompareLocaleText(Sources[I].Title, Sources[J].Title) > 0) or
         ((CompareLocaleText(Sources[I].Title, Sources[J].Title) = 0) and
          (Sources[I].Number > Sources[J].Number)) then
      begin
        RecordValue := Sources[I];
        Sources[I] := Sources[J];
        Sources[J] := RecordValue;
      end;
  for I := 0 to High(People) do
    for J := 0 to High(People[I].Partnerships) do
    begin
      Partnership := @People[I].Partnerships[J];
      Partnership^.MarriageSourceMatchCount := 0;
      Partnership^.CivilSourceMatchCount := 0;
      Partnership^.SeparationSourceMatchCount := 0;
      for K := 0 to High(Sources) do SetMetadata(Partnership^, Sources[K]);
      Partnership^.SourceMetadataAvailable := True;
      Partnership^.SourceMetadataByLocale := True;
    end;
  Available := True;
end;

procedure ReadSearchSnapshotFromDataModule(
  DataModule: TGenealogyDataModule; out People: TSearchPeople;
  out PartnershipsAvailable, SourceMetadataAvailable: Boolean);
type
  TSourceRecord = record
    Number: LongInt;
    Title, Abbreviation, EventName, DateFrom, DateTo, Location,
      Repository, Shelf, Media: string;
  end;
var
  PersonData, MarriageData, SourceData: TDataSet;
  Person, Other: TSearchPerson;
  Partnership: TSearchPartnership;
  Source: TSourceRecord;
  Owners: specialize TDictionary<LongInt, SizeInt>;
  Sources: array of TSourceRecord;
  Field: TField;
  I, PersonIndex, J, K: SizeInt;
  Owner, Partner: LongInt;
  LocaleName: string;
  {$IFDEF LINUX}
  ActiveLocale: PChar;
  {$ENDIF}

  function FindDataField(DataSet: TDataSet; const Name: string;
    Required: Boolean): TField;
  begin
    Result := DataSet.FindField(Name);
    if Required and (Result = nil) then
      raise EReadOnlyPersonSearch.CreateFmt(
        'Fehlendes Feld %s in DataModule-Abfrage.', [Name]);
  end;

  function TextValue(DataSet: TDataSet; const Name: string;
    Required: Boolean = False): string;
  var
    Index: SizeInt;
  begin
    Field := FindDataField(DataSet, Name, Required);
    if (Field = nil) or Field.IsNull then Exit('');
    Result := TrimRight(Field.AsString);
    if (Field is TStringField) and
       (TStringField(Field).CodePage <> CP_UTF8) then
      for Index := 1 to Length(Result) do
        if Ord(Result[Index]) > 127 then
          raise EReadOnlyPersonSearch.CreateFmt(
            'Nicht-ASCII-Daten im Feld %s werden für diese Tabellenkodierung nicht unterstützt.',
            [Name]);
  end;

  function IntegerValue(DataSet: TDataSet; const Name: string;
    Required: Boolean = False): LongInt;
  begin
    Field := FindDataField(DataSet, Name, Required);
    if Field = nil then Exit(0);
    if not Field.IsNull then
    begin
      if not (Field.DataType in [ftSmallint, ftInteger, ftWord, ftAutoInc,
        ftLargeint]) then
        raise EReadOnlyPersonSearch.CreateFmt(
          'Ungültiger Zahlentyp in DataModule-Feld %s.', [Name]);
      Result := Field.AsLargeInt;
    end
    else
      Result := 0;
  end;

  procedure RequireTextFields(DataSet: TDataSet; const Names: array of string);
  var
    Index: Integer;
  begin
    for Index := Low(Names) to High(Names) do
      FindDataField(DataSet, Names[Index], True);
  end;

  procedure ApplySourceMetadata(var Target: TSearchPartnership;
    const Value: TSourceRecord);
  begin
    if (Target.MarriageSource <> '') and (Target.MarriageSource = Value.Title) then
    begin
      Inc(Target.MarriageSourceMatchCount);
      if Target.MarriageSourceMatchCount = 1 then
      begin
        Target.MarriageSourceAbbreviation := Value.Abbreviation;
        Target.MarriageSourceEvent := Value.EventName;
        Target.MarriageSourceFrom := Value.DateFrom;
        Target.MarriageSourceTo := Value.DateTo;
        Target.MarriageSourceLocation := Value.Location;
        Target.MarriageSourceRepository := Value.Repository;
        Target.MarriageSourceShelf := Value.Shelf;
        Target.MarriageSourceMedia := Value.Media;
      end;
    end;
    if (Target.CivilSource <> '') and (Target.CivilSource = Value.Title) then
    begin
      Inc(Target.CivilSourceMatchCount);
      if Target.CivilSourceMatchCount = 1 then
      begin
        Target.CivilSourceAbbreviation := Value.Abbreviation;
        Target.CivilSourceEvent := Value.EventName;
        Target.CivilSourceFrom := Value.DateFrom;
        Target.CivilSourceTo := Value.DateTo;
        Target.CivilSourceLocation := Value.Location;
        Target.CivilSourceRepository := Value.Repository;
        Target.CivilSourceShelf := Value.Shelf;
        Target.CivilSourceMedia := Value.Media;
      end;
    end;
    if (Target.SeparationSource <> '') and
       (Target.SeparationSource = Value.Title) then
    begin
      Inc(Target.SeparationSourceMatchCount);
      if Target.SeparationSourceMatchCount = 1 then
      begin
        Target.SeparationSourceAbbreviation := Value.Abbreviation;
        Target.SeparationSourceEvent := Value.EventName;
        Target.SeparationSourceFrom := Value.DateFrom;
        Target.SeparationSourceTo := Value.DateTo;
        Target.SeparationSourceLocation := Value.Location;
        Target.SeparationSourceRepository := Value.Repository;
        Target.SeparationSourceShelf := Value.Shelf;
        Target.SeparationSourceMedia := Value.Media;
      end;
    end;
  end;

begin
  People := nil;
  PartnershipsAvailable := False;
  SourceMetadataAvailable := False;
  if DataModule = nil then
    raise EReadOnlyPersonSearch.Create('DataModule für die Personenauswahl fehlt.');
  PersonData := DataModule.PreviewPersonQuery;
  if (PersonData = nil) or not PersonData.Active then
    raise EReadOnlyPersonSearch.Create(
      'Die AWD-Personendaten wurden vom DataModule nicht geöffnet.');
  RequireTextFields(PersonData, ['Name', 'Vornamen', 'Gebjahr', 'Gebmonat',
    'Gebtag', 'Taufjahr', 'Taufmonat', 'Tauftag']);
  FindDataField(PersonData, 'Nummer', True);
  SetLength(People, 0);
  PersonData.First;
  while not PersonData.EOF do
  begin
    I := Length(People);
    SetLength(People, I + 1);
    Person := Default(TSearchPerson);
    Person.Number := IntegerValue(PersonData, 'Nummer', True);
    Person.FatherFieldUnavailable := FindDataField(PersonData, 'Vater', False) = nil;
    Person.MotherFieldUnavailable := FindDataField(PersonData, 'Mutter', False) = nil;
    Person.FatherNumber := IntegerValue(PersonData, 'Vater');
    Person.MotherNumber := IntegerValue(PersonData, 'Mutter');
    Person.Surname := TextValue(PersonData, 'Name', True);
    Person.GivenNames := TextValue(PersonData, 'Vornamen', True);
    Person.BirthYear := TextValue(PersonData, 'Gebjahr', True);
    Person.BirthMonth := TextValue(PersonData, 'Gebmonat', True);
    Person.BirthDay := TextValue(PersonData, 'Gebtag', True);
    Person.BaptismYear := TextValue(PersonData, 'Taufjahr', True);
    Person.BaptismMonth := TextValue(PersonData, 'Taufmonat', True);
    Person.BaptismDay := TextValue(PersonData, 'Tauftag', True);
    Person.BirthPlace := TextValue(PersonData, 'Gebort');
    Person.BaptismPlace := TextValue(PersonData, 'Taufort');
    Person.Occupation := TextValue(PersonData, 'Beruf');
    Person.Residence := TextValue(PersonData, 'Lebensort');
    Person.DeathYear := TextValue(PersonData, 'Stjahr');
    Person.DeathMonth := TextValue(PersonData, 'Stmonat');
    Person.DeathDay := TextValue(PersonData, 'Sttag');
    Person.DeathPlace := TextValue(PersonData, 'Stort');
    Person.BurialYear := TextValue(PersonData, 'Begjahr');
    Person.BurialMonth := TextValue(PersonData, 'Begmonat');
    Person.BurialDay := TextValue(PersonData, 'Begtag');
    Person.BurialPlace := TextValue(PersonData, 'Begort');
    Person.Address := CaptureReadOnlyAddress(PersonData);
    People[I] := Person;
    PersonData.Next;
  end;

  MarriageData := DataModule.PreviewMarriageQuery;
  if (MarriageData <> nil) and MarriageData.Active then
  begin
    RequireTextFields(MarriageData, ['Verbind', 'Hjahr', 'Hmonat', 'Htag',
      'Hort', 'Trauz', 'Sajahr', 'Samonat', 'Satag', 'Saort', 'Satrauz',
      'Hqu', 'Saqu', 'Schqu', 'Schjahr', 'Schmonat', 'Schtag', 'Schort',
      'Indj', 'Indm']);
    FindDataField(MarriageData, 'Numr', True);
    FindDataField(MarriageData, 'Nummer', True);
    FindDataField(MarriageData, 'Epnum', True);
    Owners := specialize TDictionary<LongInt, SizeInt>.Create;
    try
      for I := 0 to High(People) do
        Owners.Add(People[I].Number, I);
      MarriageData.First;
      while not MarriageData.EOF do
      begin
        Owner := IntegerValue(MarriageData, 'Nummer', True);
        if Owners.TryGetValue(Owner, PersonIndex) then
        begin
          Partnership := Default(TSearchPartnership);
          Partnership.RecordNumber := IntegerValue(MarriageData, 'Numr', True);
          Partnership.PartnerNumber := IntegerValue(MarriageData, 'Epnum', True);
          Partnership.Kind := TextValue(MarriageData, 'Verbind', True);
          Partnership.Year := TextValue(MarriageData, 'Hjahr', True);
          Partnership.Month := TextValue(MarriageData, 'Hmonat', True);
          Partnership.Day := TextValue(MarriageData, 'Htag', True);
          Partnership.Place := TextValue(MarriageData, 'Hort', True);
          Partnership.Ceremony := TextValue(MarriageData, 'Trauz', True);
          Partnership.CivilYear := TextValue(MarriageData, 'Sajahr', True);
          Partnership.CivilMonth := TextValue(MarriageData, 'Samonat', True);
          Partnership.CivilDay := TextValue(MarriageData, 'Satag', True);
          Partnership.CivilPlace := TextValue(MarriageData, 'Saort', True);
          Partnership.CivilCeremony := TextValue(MarriageData, 'Satrauz', True);
          Partnership.MarriageSource := TextValue(MarriageData, 'Hqu', True);
          Partnership.CivilSource := TextValue(MarriageData, 'Saqu', True);
          Partnership.SeparationSource := TextValue(MarriageData, 'Schqu', True);
          Partnership.SeparationYear := TextValue(MarriageData, 'Schjahr', True);
          Partnership.SeparationMonth := TextValue(MarriageData, 'Schmonat', True);
          Partnership.SeparationDay := TextValue(MarriageData, 'Schtag', True);
          Partnership.SeparationPlace := TextValue(MarriageData, 'Schort', True);
          Partnership.SortYear := TextValue(MarriageData, 'Indj', True);
          Partnership.SortMonth := TextValue(MarriageData, 'Indm', True);
          J := Length(People[PersonIndex].Partnerships);
          SetLength(People[PersonIndex].Partnerships, J + 1);
          People[PersonIndex].Partnerships[J] := Partnership;
        end;
        MarriageData.Next;
      end;
      for I := 0 to High(People) do
        for J := 0 to High(People[I].Partnerships) do
        begin
          Partner := People[I].Partnerships[J].PartnerNumber;
          if (Partner <= 0) or (Partner = People[I].Number) or
             not Owners.TryGetValue(Partner, PersonIndex) then Continue;
          for K := 0 to High(People[PersonIndex].Partnerships) do
          begin
            Other := People[PersonIndex];
            if (Other.Partnerships[K].PartnerNumber = People[I].Number) and
               (Other.Partnerships[K].Kind = People[I].Partnerships[J].Kind) and
               (Other.Partnerships[K].Year = People[I].Partnerships[J].Year) and
               (Other.Partnerships[K].Month = People[I].Partnerships[J].Month) and
               (Other.Partnerships[K].Day = People[I].Partnerships[J].Day) and
               (Other.Partnerships[K].Place = People[I].Partnerships[J].Place) and
               (Other.Partnerships[K].SortYear = People[I].Partnerships[J].SortYear) and
               (Other.Partnerships[K].SortMonth = People[I].Partnerships[J].SortMonth) then
              Inc(People[I].Partnerships[J].ReverseReferenceCount);
          end;
        end;
      for I := 0 to High(People) do
        for J := 1 to High(People[I].Partnerships) do
        begin
          Partnership := People[I].Partnerships[J];
          PersonIndex := J;
          while (PersonIndex > 0) and
            ((People[I].Partnerships[PersonIndex - 1].SortYear > Partnership.SortYear) or
             ((People[I].Partnerships[PersonIndex - 1].SortYear = Partnership.SortYear) and
              (People[I].Partnerships[PersonIndex - 1].SortMonth > Partnership.SortMonth)) or
             ((People[I].Partnerships[PersonIndex - 1].SortYear = Partnership.SortYear) and
              (People[I].Partnerships[PersonIndex - 1].SortMonth = Partnership.SortMonth) and
              (People[I].Partnerships[PersonIndex - 1].RecordNumber > Partnership.RecordNumber))) do
          begin
            People[I].Partnerships[PersonIndex] :=
              People[I].Partnerships[PersonIndex - 1];
            Dec(PersonIndex);
          end;
          People[I].Partnerships[PersonIndex] := Partnership;
        end;
    finally
      Owners.Free;
    end;
    PartnershipsAvailable := True;
  end;

  SourceData := DataModule.PreviewSourceQuery;
  if (SourceData = nil) or not SourceData.Active then Exit;
  SourceMetadataAvailable := True;
  if (SourceData.IsEmpty) then
  begin
    for I := 0 to High(People) do
      for J := 0 to High(People[I].Partnerships) do
      begin
        People[I].Partnerships[J].SourceMetadataAvailable := True;
        People[I].Partnerships[J].SourceMetadataByLocale := True;
      end;
    Exit;
  end;
  if Length(People) = 0 then Exit;

  {$IFDEF LINUX}
  ActiveLocale := query_collation_locale(LinuxLCCollate, nil);
  if ActiveLocale = nil then LocaleName := '' else LocaleName := string(ActiveLocale);
  if (LocaleName = '') or SameText(LocaleName, 'C') or SameText(LocaleName, 'POSIX') then
    raise EReadOnlyPersonSearch.Create(
      'ANSIINTL-Quellenmetadaten benötigen eine aktive OS-Sortierlocale.');
  {$ENDIF}

  RequireTextFields(SourceData, ['Titel', 'Abk', 'Ereig', 'Von', 'Bis',
    'Standort', 'Rep', 'Bestand', 'Med']);
  FindDataField(SourceData, 'N', True);
  SetLength(Sources, 0);
  SourceData.First;
  while not SourceData.EOF do
  begin
    I := Length(Sources);
    SetLength(Sources, I + 1);
    Sources[I].Number := IntegerValue(SourceData, 'N', True);
    Sources[I].Title := TextValue(SourceData, 'Titel', True);
    Sources[I].Abbreviation := TextValue(SourceData, 'Abk', True);
    Sources[I].EventName := TextValue(SourceData, 'Ereig', True);
    Sources[I].DateFrom := TextValue(SourceData, 'Von', True);
    Sources[I].DateTo := TextValue(SourceData, 'Bis', True);
    Sources[I].Location := TextValue(SourceData, 'Standort', True);
    Sources[I].Repository := TextValue(SourceData, 'Rep', True);
    Sources[I].Shelf := TextValue(SourceData, 'Bestand', True);
    Sources[I].Media := TextValue(SourceData, 'Med', True);
    SourceData.Next;
  end;
  for I := 0 to High(Sources) do
    for J := I + 1 to High(Sources) do
      if (Sources[I].Title > Sources[J].Title) or
         ((Sources[I].Title = Sources[J].Title) and
          (Sources[I].Number > Sources[J].Number)) then
      begin
        Source := Sources[I];
        Sources[I] := Sources[J];
        Sources[J] := Source;
      end;
  for I := 0 to High(People) do
    for J := 0 to High(People[I].Partnerships) do
    begin
      for PersonIndex := 0 to High(Sources) do
        ApplySourceMetadata(People[I].Partnerships[J], Sources[PersonIndex]);
      People[I].Partnerships[J].SourceMetadataAvailable := True;
      People[I].Partnerships[J].SourceMetadataByLocale := True;
    end;
end;

end.
