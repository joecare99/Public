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

procedure ReadSearchSnapshotFromDataModule(
  DataModule: TGenealogyDataModule; out People: TSearchPeople;
  out PartnershipsAvailable, SourceMetadataAvailable: Boolean);

implementation

uses
  Math, DB, Generics.Defaults, LazUTF8, LConvEncoding
  {$IFDEF UNIX}, ctypes, clocale{$ENDIF};

{$IFDEF LINUX}
const LinuxLCCollate = 3;
function query_collation_locale(Category: cint; Locale: PChar): PChar; cdecl;
  external 'c' name 'setlocale';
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
