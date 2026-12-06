unit tst_AHW52_ReadOnlyPersonSearchTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52ReadOnlyPersonSearch = class(TTestCase)
  published
    procedure SingleHitShowsPerson;
    procedure MultipleHitsAreOrderedAndSelectable;
    procedure MissClearsPreviousResult;
    procedure EmptyGivenNameIsAnExactKey;
    procedure ResetClearsSearchAndSelection;
    procedure NumberLookupShowsPerson;
    procedure UnsupportedInputIsNotReportedAsMiss;
    procedure AccentedNamesFoldCaseButKeepAccents;
    procedure PersonDetailsShowOnlyAvailableValues;
    procedure ParentDetailsDistinguishMissingAndInvalidReferences;
    procedure PartnershipDetailsShowSeparateEvents;
    procedure ChildrenAndSiblingsUseOnlyValidParentLinks;
    procedure RelatedNavigationPreservesSearchAndReturnsInOrder;
    procedure ReadSyntheticParadoxFile;
    procedure ReadSyntheticIntl850File;
    procedure InvalidTenantSwitchRetainsCurrentData;
  end;

implementation

uses
  SysUtils, Forms, StdCtrls, LCLType, IndexedLookupContract, PersonSearchLookupRequest,
  ReadOnlyPersonSearch, ReadOnlyPersonSearchForm;

type
  TSearchUI = class
    Form: TReadOnlyPersonSearchForm;
    Surname, GivenNames: TEdit;
    SearchButton, ResetButton: TButton;
    Candidates: TListBox;
    Status: TLabel;
    Detail: TMemo;
    constructor Create;
    destructor Destroy; override;
    procedure Search(const AName, AGivenNames: string);
  end;

function SamplePerson(Number: LongInt; const Surname, GivenNames,
  BirthYear: string): TSearchPerson;
begin
  Result := Default(TSearchPerson);
  Result.Number := Number;
  Result.Surname := Surname;
  Result.GivenNames := GivenNames;
  Result.BirthYear := BirthYear;
end;

constructor TSearchUI.Create;
begin
  inherited Create;
  Form := TReadOnlyPersonSearchForm.Create(nil);
  Form.SetPeople([SamplePerson(20, 'Muster', 'Anna', '1950'),
    SamplePerson(10, 'Alpha', 'Anna', '1980'),
    SamplePerson(30, 'Muster', 'Anna', '1900'),
    SamplePerson(15, 'Muster', 'Berta', '1940')]);
  Surname := Form.FindComponent('edtSurname') as TEdit;
  GivenNames := Form.FindComponent('edtGivenNames') as TEdit;
  SearchButton := Form.FindComponent('btnSearch') as TButton;
  ResetButton := Form.FindComponent('btnReset') as TButton;
  Candidates := Form.FindComponent('lstCandidates') as TListBox;
  Status := Form.FindComponent('lblStatus') as TLabel;
  Detail := Form.FindComponent('memDetail') as TMemo;
end;

destructor TSearchUI.Destroy;
begin
  Form.Free;
  inherited Destroy;
end;

procedure TSearchUI.Search(const AName, AGivenNames: string);
begin
  Surname.Text := AName;
  GivenNames.Text := AGivenNames;
  SearchButton.Click;
end;

procedure TTestAHW52ReadOnlyPersonSearch.SingleHitShowsPerson;
var UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Search('alpha', 'ANNA');
    AssertEquals(1, UI.Candidates.Count);
    AssertEquals(0, UI.Candidates.ItemIndex);
    AssertTrue(Pos('Nr. 10', UI.Detail.Text) = 1);
    AssertTrue(Pos('1980', UI.Detail.Text) > 0);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.MultipleHitsAreOrderedAndSelectable;
var UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Search('Muster', 'Anna');
    AssertEquals(2, UI.Candidates.Count);
    AssertTrue(Pos('30', UI.Candidates.Items[0]) = 1);
    AssertTrue(Pos('20', UI.Candidates.Items[1]) = 1);
    AssertEquals('', UI.Detail.Text);
    UI.Candidates.ItemIndex := 1;
    UI.Candidates.OnSelectionChange(UI.Candidates, True);
    AssertTrue(Pos('Nr. 20', UI.Detail.Text) = 1);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.MissClearsPreviousResult;
var UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Search('Alpha', 'Anna');
    UI.Search('Muster', 'Clara');
    AssertEquals(0, UI.Candidates.Count);
    AssertEquals('', UI.Detail.Text);
    AssertEquals('Keine Person gefunden.', UI.Status.Caption);
    UI.Search('Muster', '');
    AssertEquals(0, UI.Candidates.Count);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ResetClearsSearchAndSelection;
var UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Search('Alpha', 'Anna');
    UI.ResetButton.Click;
    AssertEquals('', UI.Surname.Text);
    AssertEquals('', UI.GivenNames.Text);
    AssertEquals(0, UI.Candidates.Count);
    AssertEquals('', UI.Detail.Text);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.EmptyGivenNameIsAnExactKey;
var UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Form.SetPeople([SamplePerson(20, 'Muster', 'Anna', '1950'),
      SamplePerson(30, 'Muster', '', '1900')]);
    UI.Search('Muster', '');
    AssertEquals(1, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 30', UI.Detail.Text) = 1);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NumberLookupShowsPerson;
var UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Search('15', '');
    AssertEquals(1, UI.Candidates.Count);
    AssertTrue(Pos('Berta', UI.Detail.Text) > 0);
    UI.Search('999', '');
    AssertEquals(0, UI.Candidates.Count);
    AssertEquals('', UI.Detail.Text);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.UnsupportedInputIsNotReportedAsMiss;
var UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Search('Москва', 'Anna');
    AssertEquals(0, UI.Candidates.Count);
    AssertTrue(Pos('CP850', UI.Status.Caption) > 0);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.AccentedNamesFoldCaseButKeepAccents;
var UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Form.SetPeople([SamplePerson(50, 'Müller', 'Änne', '1910'),
      SamplePerson(51, 'MÜLLER', 'äNNE', '1900'),
      SamplePerson(52, 'Muller', 'Anne', '1920'),
      SamplePerson(53, 'Mueller', 'Anne', '1930')]);
    UI.Search('müller', 'ÄNNE');
    AssertEquals(2, UI.Candidates.Count);
    AssertTrue(Pos('51', UI.Candidates.Items[0]) = 1);
    AssertTrue(Pos('50', UI.Candidates.Items[1]) = 1);
    UI.Search('Muller', 'Anne');
    AssertEquals(1, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 52', UI.Detail.Text) = 1);
    UI.Search('Müller', 'Anne');
    AssertEquals(0, UI.Candidates.Count);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ReadSyntheticParadoxFile;
var
  Directory: string;
  People: TSearchPeople;
  Provider: IIndexedLookupProvider;
  Matches: TIndexedLookupResult;
  PartnershipsAvailable: Boolean;
  UI: TSearchUI;
  ActiveTenant: TLabel;
  Failed: Boolean;
begin
  Directory := GetEnvironmentVariable('AHNWIN52_GEBA_TEST_FIXTURE');
  if Directory = '' then
    Ignore('Set AHNWIN52_GEBA_TEST_FIXTURE to the synthetic BDE probe directory.');
  People := ReadSearchPeople(Directory);
  AssertEquals(5, Length(People));
  AssertEquals('', People[0].Occupation);
  AssertEquals('', People[0].DeathYear);
  AssertTrue(People[0].FatherFieldUnavailable);
  AssertTrue(People[0].MotherFieldUnavailable);
  ReadSearchPartnerships(Directory, People, PartnershipsAvailable);
  AssertFalse(PartnershipsAvailable);
  Provider := TReadOnlyPersonSearch.Create(People);
  Matches := FindPersonSearchCandidates(Provider, 'Muster', 'Anna');
  AssertEquals(2, Length(Matches.CandidateRecordNumbers));
  AssertEquals(30, Matches.CandidateRecordNumbers[0]);
  AssertEquals(20, Matches.CandidateRecordNumbers[1]);
  Matches := FindPersonSearchCandidates(Provider, 'Alpha', 'Anna');
  AssertEquals(1, Length(Matches.CandidateRecordNumbers));
  AssertEquals(10, Matches.CandidateRecordNumbers[0]);
  Matches := FindPersonSearchCandidates(Provider, 'Niemals', 'Anna');
  AssertEquals(0, Length(Matches.CandidateRecordNumbers));
  UI := TSearchUI.Create;
  try
    UI.Form.SetPeople([SamplePerson(99, 'Vorherig', 'Mandant', '')]);
    UI.Search('99', '');
    AssertTrue(Pos('Nr. 99', UI.Detail.Text) = 1);
    UI.Form.OpenTenantDirectory(Directory);
    ActiveTenant := UI.Form.FindComponent('lblActiveTenant') as TLabel;
    AssertTrue(Pos(ExpandFileName(Directory), ActiveTenant.Caption) > 0);
    AssertEquals(0, UI.Candidates.Count);
    AssertEquals('', UI.Detail.Text);
    UI.Search('10', '');
    AssertEquals(1, UI.Candidates.Count);
    AssertTrue(Pos('Alpha', UI.Candidates.Items[0]) > 0);
    Failed := False;
    try
      UI.Form.OpenTenantDirectory('');
    except
      on E: EReadOnlyPersonSearch do
        Failed := True;
    end;
    AssertTrue('The empty directory must be rejected.', Failed);
    AssertTrue(Pos(ExpandFileName(Directory), ActiveTenant.Caption) > 0);
    AssertEquals(1, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 10', UI.Detail.Text) = 1);
  finally
    UI.Free;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.PersonDetailsShowOnlyAvailableValues;
var
  UI: TSearchUI;
  Person: TSearchPerson;
begin
  UI := TSearchUI.Create;
  try
    Person := SamplePerson(50, 'Müller', 'Änne', '1910');
    Person.BirthPlace := 'Köln';
    Person.Occupation := 'Bäcker';
    Person.Residence := 'Köln';
    Person.DeathYear := '1985';
    Person.DeathMonth := '07';
    Person.DeathDay := '12';
    Person.BurialPlace := 'Brühl';
    UI.Form.SetPeople([Person, SamplePerson(10, 'Alpha', 'Anna', '')]);
    UI.Search('50', '');
    AssertTrue(UI.Detail.ReadOnly);
    AssertTrue(Pos('Geburt: 1910 – Köln', UI.Detail.Text) > 0);
    AssertTrue(Pos('Beruf: Bäcker', UI.Detail.Text) > 0);
    AssertTrue(Pos('Lebensort: Köln', UI.Detail.Text) > 0);
    AssertTrue(Pos('Tod: 1985 / 07 / 12 (J/M/T)', UI.Detail.Text) > 0);
    AssertTrue(Pos('Bestattung: Brühl', UI.Detail.Text) > 0);
    AssertEquals(0, Pos('Taufe:', UI.Detail.Text));
    UI.Search('10', '');
    AssertTrue(Pos('Nr. 10', UI.Detail.Text) = 1);
    AssertEquals(3, UI.Detail.Lines.Count);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ParentDetailsDistinguishMissingAndInvalidReferences;
var
  UI: TSearchUI;
  Child, Father, Mother: TSearchPerson;
begin
  UI := TSearchUI.Create;
  try
    Child := SamplePerson(10, 'Müller', 'Anna', '');
    Father := SamplePerson(20, 'Müller', 'Jörg', '');
    Mother := SamplePerson(30, 'Schäfer', 'Eva', '');
    Child.FatherNumber := 20;
    Child.MotherNumber := 30;
    Father.FatherNumber := 999;
    Father.MotherNumber := 20;
    Mother.MotherNumber := -1;
    UI.Form.SetPeople([Child, Father, Mother]);
    UI.Search('10', '');
    AssertTrue(Pos('Vater: Müller Jörg (Nr. 20)', UI.Detail.Text) > 0);
    AssertTrue(Pos('Mutter: Schäfer Eva (Nr. 30)', UI.Detail.Text) > 0);
    UI.Search('20', '');
    AssertTrue(Pos('Vater: Person nicht gefunden (Nr. 999)', UI.Detail.Text) > 0);
    AssertTrue(Pos('Mutter: ungültiger Selbstverweis (Nr. 20)', UI.Detail.Text) > 0);
    UI.Search('30', '');
    AssertTrue(Pos('Vater: nicht eingetragen', UI.Detail.Text) > 0);
    AssertTrue(Pos('Mutter: ungültige Personen-Nr. (-1)', UI.Detail.Text) > 0);
    AssertEquals(0, Pos('Schäfer Eva', UI.Detail.Text));
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ReadSyntheticIntl850File;
var
  Directory: string;
  People: TSearchPeople;
  Reader: TReadOnlyPersonSearch;
  Provider: IIndexedLookupProvider;
  Person: TSearchPerson;
  PartnershipsAvailable, SourceMetadataAvailable: Boolean;
  UI: TSearchUI;
  Children, Siblings: TSearchFamilyMembers;

  procedure CheckMatches(const LastName, GivenNames: string;
    const Expected: array of LongInt);
  var
    Matches: TIndexedLookupResult;
    I: Integer;
  begin
    Matches := FindPersonSearchCandidates(Provider, LastName, GivenNames);
    AssertEquals(Length(Expected), Length(Matches.CandidateRecordNumbers));
    for I := 0 to High(Expected) do
      AssertEquals(Expected[I], Matches.CandidateRecordNumbers[I]);
  end;

begin
  Directory := GetEnvironmentVariable('AHNWIN52_GEBA_INTL850_FIXTURE');
  if Directory = '' then
    Ignore('Set AHNWIN52_GEBA_INTL850_FIXTURE to the synthetic --intl850 directory.');
  People := ReadSearchPeople(Directory);
  AssertEquals(15, Length(People));
  ReadSearchPartnerships(Directory, People, PartnershipsAvailable);
  AssertTrue(PartnershipsAvailable);
  ResolveSearchPartnershipSources(Directory, People, SourceMetadataAvailable);
  AssertTrue(SourceMetadataAvailable);
  Reader := TReadOnlyPersonSearch.Create(People);
  Provider := Reader;
  AssertTrue(Reader.TryGetPerson(50, Person));
  AssertEquals('Müller', Person.Surname);
  AssertEquals('Änne', Person.GivenNames);
  AssertEquals('Köln', Person.BirthPlace);
  AssertEquals('Düsseldorf', Person.BaptismPlace);
  AssertEquals('Bäcker', Person.Occupation);
  AssertEquals('Köln', Person.Residence);
  AssertEquals('1985', Person.DeathYear);
  AssertEquals('07', Person.DeathMonth);
  AssertEquals('12', Person.DeathDay);
  AssertEquals('Bonn', Person.DeathPlace);
  AssertEquals('', Person.BurialYear);
  AssertEquals('Brühl', Person.BurialPlace);
  AssertEquals(51, Person.FatherNumber);
  AssertEquals(999, Person.MotherNumber);
  AssertEquals(5, Length(Person.Partnerships));
  AssertEquals(1, Person.Partnerships[0].RecordNumber);
  AssertEquals(15, Person.Partnerships[0].PartnerNumber);
  AssertEquals('1930', Person.Partnerships[0].SortYear);
  AssertEquals('1930', Person.Partnerships[0].Year);
  AssertEquals('Köln', Person.Partnerships[0].Place);
  AssertEquals('Kirche', Person.Partnerships[0].Ceremony);
  AssertEquals('1931', Person.Partnerships[0].CivilYear);
  AssertEquals('Bonn', Person.Partnerships[0].CivilPlace);
  AssertEquals('Standesamt', Person.Partnerships[0].CivilCeremony);
  AssertEquals('1940', Person.Partnerships[0].SeparationYear);
  AssertEquals('Aachen', Person.Partnerships[0].SeparationPlace);
  AssertEquals('Kirchenbuch Köln', Person.Partnerships[0].MarriageSource);
  AssertEquals('Standesamt Bonn', Person.Partnerships[0].CivilSource);
  AssertEquals('Trennungsakte Aachen', Person.Partnerships[0].SeparationSource);
  AssertEquals(2, Person.Partnerships[0].MarriageSourceMatchCount);
  AssertEquals('KBK', Person.Partnerships[0].MarriageSourceAbbreviation);
  AssertEquals('Kirchenbuch', Person.Partnerships[0].MarriageSourceEvent);
  AssertEquals('1800', Person.Partnerships[0].MarriageSourceFrom);
  AssertEquals('1900', Person.Partnerships[0].MarriageSourceTo);
  AssertEquals('Bonn', Person.Partnerships[0].MarriageSourceLocation);
  AssertEquals('Testbestand', Person.Partnerships[0].MarriageSourceRepository);
  AssertEquals('A 1', Person.Partnerships[0].MarriageSourceShelf);
  AssertEquals('Papier', Person.Partnerships[0].MarriageSourceMedia);
  AssertEquals(2, Person.Partnerships[0].ReverseReferenceCount);
  AssertEquals(6, Person.Partnerships[1].RecordNumber);
  AssertEquals(18, Person.Partnerships[1].PartnerNumber);
  AssertEquals('1930', Person.Partnerships[1].SortYear);
  AssertEquals('1932', Person.Partnerships[1].Year);
  AssertEquals('', Person.Partnerships[1].Place);
  AssertEquals(0, Person.Partnerships[1].ReverseReferenceCount);
  AssertEquals(5, Person.Partnerships[2].RecordNumber);
  AssertEquals(999, Person.Partnerships[2].PartnerNumber);
  AssertEquals(0, Person.Partnerships[2].ReverseReferenceCount);
  AssertEquals('1932', Person.Partnerships[2].SortYear);
  AssertEquals('', Person.Partnerships[2].Year);
  AssertEquals('Test ¢', Person.Partnerships[2].Place);
  AssertEquals(3, Person.Partnerships[3].RecordNumber);
  AssertEquals(15, Person.Partnerships[3].PartnerNumber);
  AssertEquals('1935', Person.Partnerships[3].SortYear);
  AssertEquals(9, Person.Partnerships[4].RecordNumber);
  AssertEquals(15, Person.Partnerships[4].PartnerNumber);
  AssertEquals('1936', Person.Partnerships[4].SortYear);
  AssertEquals('Einmalige Quelle', Person.Partnerships[4].MarriageSource);
  AssertEquals(1, Person.Partnerships[4].MarriageSourceMatchCount);
  AssertEquals('EQ', Person.Partnerships[4].MarriageSourceAbbreviation);
  AssertEquals(1, Person.Partnerships[4].ReverseReferenceCount);
  AssertTrue(Reader.TryGetPerson(15, Person));
  AssertEquals(4, Length(Person.Partnerships));
  AssertEquals(50, Person.Partnerships[0].PartnerNumber);
  AssertEquals(2, Person.Partnerships[0].RecordNumber);
  AssertEquals(1, Person.Partnerships[0].ReverseReferenceCount);
  AssertEquals(50, Person.Partnerships[1].PartnerNumber);
  AssertEquals(8, Person.Partnerships[1].RecordNumber);
  AssertEquals(1, Person.Partnerships[1].ReverseReferenceCount);
  AssertEquals(50, Person.Partnerships[2].PartnerNumber);
  AssertEquals(4, Person.Partnerships[2].RecordNumber);
  AssertEquals('1935', Person.Partnerships[2].SortYear);
  AssertEquals(50, Person.Partnerships[3].PartnerNumber);
  AssertEquals(10, Person.Partnerships[3].RecordNumber);
  AssertEquals('1936', Person.Partnerships[3].SortYear);
  AssertEquals(1, Person.Partnerships[3].ReverseReferenceCount);
  AssertTrue(Reader.TryGetPerson(20, Person));
  AssertEquals(1, Length(Person.Partnerships));
  AssertEquals(50, Person.Partnerships[0].PartnerNumber);
  AssertEquals(0, Person.Partnerships[0].ReverseReferenceCount);
  AssertTrue(Reader.TryGetPerson(50, Person));
  AssertFalse(Person.FatherFieldUnavailable);
  AssertFalse(Person.MotherFieldUnavailable);
  AssertTrue(Reader.TryGetPerson(51, Person));
  AssertEquals(0, Person.FatherNumber);
  AssertEquals(51, Person.MotherNumber);
  AssertTrue(Reader.TryGetPerson(10, Person));
  AssertEquals(0, Person.FatherNumber);
  AssertEquals(0, Person.MotherNumber);
  Reader.GetFamily(50, Children, Siblings);
  AssertEquals(0, Length(Children));
  AssertEquals(1, Length(Siblings));
  AssertEquals(52, Siblings[0].Number);
  AssertTrue(Siblings[0].SharedFather);
  AssertFalse(Siblings[0].SharedMother);
  Reader.GetFamily(51, Children, Siblings);
  AssertEquals(2, Length(Children));
  AssertEquals(0, Length(Siblings));
  UI := TSearchUI.Create;
  try
    UI.Form.SetPeople(People, True, SourceMetadataAvailable);
    UI.Search('50', '');
    AssertTrue(Pos('2 passende Gegenzeilen beim Partner; Zuordnung mehrdeutig',
      UI.Detail.Text) > 0);
    AssertEquals(0, Pos('keine passende Gegenzeile beim Partner gefunden',
      UI.Detail.Text));
  finally UI.Free; end;
  CheckMatches('müller', 'ÄNNE', [51, 50]);
  CheckMatches('Müller', 'Anne', [54]);
  CheckMatches('Muller', 'Anne', [52]);
  CheckMatches('Mueller', 'Anne', [53]);
  CheckMatches('Straße', 'Eva', [55]);
  CheckMatches('Strasse', 'Eva', [56]);
  CheckMatches('özil', 'René', [58, 57]);
  CheckMatches('Ozil', 'Rene', [59]);
  CheckMatches('Müller', 'Nichtvorhanden', []);
end;

procedure TTestAHW52ReadOnlyPersonSearch.InvalidTenantSwitchRetainsCurrentData;
var
  UI: TSearchUI;
  Failed: Boolean;
begin
  UI := TSearchUI.Create;
  try
    UI.Search('Alpha', 'Anna');
    Failed := False;
    try
      UI.Form.OpenTenantDirectory('');
    except
      on E: EReadOnlyPersonSearch do
        Failed := True;
    end;
    AssertTrue('The empty directory must be rejected.', Failed);
    AssertEquals(1, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 10', UI.Detail.Text) = 1);
    AssertEquals('Mandant: (keiner geöffnet)',
      (UI.Form.FindComponent('lblActiveTenant') as TLabel).Caption);
  finally
    UI.Free;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ChildrenAndSiblingsUseOnlyValidParentLinks;
var
  UI: TSearchUI;
  Person, FullSibling, FatherSibling, MotherSibling, Child, Father, Mother,
    Unrelated: TSearchPerson;
begin
  UI := TSearchUI.Create;
  try
    Person := SamplePerson(10, 'Person', 'Anna', '');
    Person.FatherNumber := 20;
    Person.MotherNumber := 30;
    Father := SamplePerson(20, 'Vater', '', '');
    Mother := SamplePerson(30, 'Mutter', '', '');
    FullSibling := SamplePerson(11, 'Voll', 'Berta', '');
    FullSibling.FatherNumber := 20;
    FullSibling.MotherNumber := 30;
    FatherSibling := SamplePerson(12, 'Halb', 'Carl', '');
    FatherSibling.FatherNumber := 20;
    MotherSibling := SamplePerson(13, 'Halb', 'Dora', '');
    MotherSibling.MotherNumber := 30;
    Child := SamplePerson(14, 'Kind', 'Eva', '');
    Child.MotherNumber := 10;
    Unrelated := SamplePerson(15, 'Ohne', 'Eltern', '');
    Father.FatherNumber := 999;
    Unrelated.FatherNumber := 999;
    UI.Form.SetPeople([Person, FullSibling, FatherSibling, MotherSibling,
      Child, Father, Mother, Unrelated]);
    UI.Search('10', '');
    AssertTrue(Pos('Kinder:', UI.Detail.Text) > 0);
    AssertTrue(Pos('Kind Eva (Nr. 14)', UI.Detail.Text) > 0);
    AssertTrue(Pos('Voll Berta (Nr. 11) – gemeinsamer Vater und gemeinsame Mutter',
      UI.Detail.Text) > 0);
    AssertTrue(Pos('Halb Carl (Nr. 12) – gemeinsamer Vater', UI.Detail.Text) > 0);
    AssertTrue(Pos('Halb Dora (Nr. 13) – gemeinsame Mutter', UI.Detail.Text) > 0);
    AssertEquals(0, Pos('Ohne Eltern', UI.Detail.Text));
    UI.Search('20', '');
    AssertTrue(Pos('Kinder:', UI.Detail.Text) > 0);
    AssertEquals(0, Pos('Geschwister:', UI.Detail.Text));
    AssertEquals(0, Pos('Ohne Eltern', UI.Detail.Text));
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.PartnershipDetailsShowSeparateEvents;
var
  UI: TSearchUI;
  Person, Partner: TSearchPerson;
begin
  UI := TSearchUI.Create;
  try
    Person := SamplePerson(50, 'Müller', 'Änne', '');
    Partner := SamplePerson(15, 'Muster', 'Berta', '');
    SetLength(Person.Partnerships, 4);
    Person.Partnerships[0].PartnerNumber := 15;
    Person.Partnerships[0].Kind := 'Eheschliessung';
    Person.Partnerships[0].Year := '1930';
    Person.Partnerships[0].Place := 'Köln';
    Person.Partnerships[0].CivilYear := '1931';
    Person.Partnerships[0].CivilPlace := 'Bonn';
    Person.Partnerships[0].MarriageSource := 'Kirchenbuch Köln';
    Person.Partnerships[0].MarriageSourceMatchCount := 2;
    Person.Partnerships[0].SourceMetadataByLocale := True;
    Person.Partnerships[0].MarriageSourceAbbreviation := 'KBK';
    Person.Partnerships[0].MarriageSourceEvent := 'Kirchenbuch';
    Person.Partnerships[0].MarriageSourceFrom := '1800';
    Person.Partnerships[0].MarriageSourceTo := '1900';
    Person.Partnerships[0].MarriageSourceLocation := 'Bonn';
    Person.Partnerships[0].MarriageSourceRepository := 'Testbestand';
    Person.Partnerships[0].MarriageSourceShelf := 'A 1';
    Person.Partnerships[0].MarriageSourceMedia := 'Papier';
    Person.Partnerships[0].CivilSource := 'Standesamt Bonn';
    Person.Partnerships[0].CivilSourceMatchCount := 3;
    Person.Partnerships[0].SeparationSource := 'Trennungsakte Aachen';
    Person.Partnerships[0].SeparationYear := '1940';
    Person.Partnerships[0].SeparationPlace := 'Aachen';
    Person.Partnerships[1].PartnerNumber := 15;
    Person.Partnerships[1].Kind := 'andere Beziehung';
    Person.Partnerships[2].PartnerNumber := 999;
    Person.Partnerships[2].Kind := 'Eheschliessung';
    Person.Partnerships[2].Year := '1940';
    Person.Partnerships[2].ReverseReferenceCount := 0;
    Person.Partnerships[3].PartnerNumber := 15;
    Person.Partnerships[3].Kind := 'Eheschliessung';
    Person.Partnerships[3].Year := '1940';
    Person.Partnerships[3].ReverseReferenceCount := 0;
    Person.Partnerships[1].ReverseReferenceCount := 0;
    UI.Form.SetPeople([Person, Partner], True, True);
    UI.Search('50', '');
    AssertTrue(Pos('Eheschliessung: Muster Berta (Nr. 15)', UI.Detail.Text) > 0);
    AssertTrue(Pos('andere Beziehung: Muster Berta (Nr. 15)', UI.Detail.Text) > 0);
    AssertTrue(Pos('Heirat: 1930 – Köln', UI.Detail.Text) > 0);
    AssertTrue(Pos('Standesamt: 1931 – Bonn', UI.Detail.Text) > 0);
    AssertTrue(Pos('Trennung: 1940 – Aachen', UI.Detail.Text) > 0);
    AssertTrue(Pos('Heiratsquelle (Titel): Kirchenbuch Köln', UI.Detail.Text) > 0);
    AssertTrue(Pos('Quellentitel nicht eindeutig (2 Treffer)', UI.Detail.Text) > 0);
    AssertEquals(0, Pos('Kürzel: KBK', UI.Detail.Text));
    AssertEquals(0, Pos('Quellereignis: Kirchenbuch', UI.Detail.Text));
    AssertEquals(0, Pos('Zeitraum: 1800 – 1900', UI.Detail.Text));
    AssertEquals(0, Pos('Standort: Bonn', UI.Detail.Text));
    AssertEquals(0, Pos('Repository: Testbestand', UI.Detail.Text));
    AssertEquals(0, Pos('Bestand: A 1', UI.Detail.Text));
    AssertEquals(0, Pos('Medium: Papier', UI.Detail.Text));
    AssertTrue(Pos('Standesamtsquelle (Titel): Standesamt Bonn', UI.Detail.Text) > 0);
    AssertTrue(Pos('Quellentitel nicht eindeutig (3 Treffer)', UI.Detail.Text) > 0);
    AssertTrue(Pos('Trennungsquelle (Titel): Trennungsakte Aachen', UI.Detail.Text) > 0);
    AssertTrue(Pos('Eheschliessung: Person nicht gefunden (Nr. 999)', UI.Detail.Text) > 0);
    AssertTrue(Pos('keine passende Gegenzeile beim Partner gefunden', UI.Detail.Text) > 0);
    AssertTrue(Pos('Heirat: 1940', UI.Detail.Text) > 0);
    UI.Search('15', '');
    AssertTrue(Pos('Keine Verbindungen eingetragen.', UI.Detail.Text) > 0);
    AssertEquals(0, Pos('Köln', UI.Detail.Text));
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.RelatedNavigationPreservesSearchAndReturnsInOrder;
var
  UI: TSearchUI;
  Person, Father, Mother, Sibling: TSearchPerson;
  Related: TListBox;
  OpenButton, Back: TButton;
  Key: Word;
begin
  UI := TSearchUI.Create;
  try
    Person := SamplePerson(10, 'Müller', 'Anna', '');
    Person.FatherNumber := 20;
    Person.MotherNumber := 999;
    Father := SamplePerson(20, 'Müller', 'Jörg', '');
    Father.MotherNumber := 30;
    Mother := SamplePerson(30, 'Schäfer', 'Eva', '');
    Sibling := SamplePerson(11, 'Müller', 'Berta', '');
    Sibling.FatherNumber := 20;
    SetLength(Person.Partnerships, 2);
    Person.Partnerships[0].PartnerNumber := 30;
    Person.Partnerships[1].PartnerNumber := 30;
    UI.Form.SetPeople([Person, Father, Mother, Sibling], True);
    Related := UI.Form.FindComponent('lstRelated') as TListBox;
    OpenButton := UI.Form.FindComponent('btnOpenRelated') as TButton;
    Back := UI.Form.FindComponent('btnBack') as TButton;
    UI.Search('Müller', 'Anna');
    AssertEquals(3, Related.Count);
    AssertEquals('Vater: Müller Jörg (Nr. 20)', Related.Items[0]);
    AssertEquals('Partner: Schäfer Eva (Nr. 30)', Related.Items[1]);
    AssertEquals('Geschwister: Müller Berta (Nr. 11)', Related.Items[2]);
    AssertFalse(OpenButton.Enabled);
    AssertFalse(Back.Enabled);
    Related.ItemIndex := 0;
    Related.OnSelectionChange(Related, True);
    AssertTrue(OpenButton.Enabled);
    OpenButton.Click;
    AssertTrue(Pos('Nr. 20', UI.Detail.Text) = 1);
    AssertEquals('Mutter: Schäfer Eva (Nr. 30)', Related.Items[0]);
    AssertTrue(Back.Enabled);
    Related.ItemIndex := 0;
    Key := VK_RETURN;
    Related.OnKeyDown(Related, Key, []);
    AssertEquals(0, Key);
    AssertTrue(Pos('Nr. 30', UI.Detail.Text) = 1);
    AssertEquals('Müller', UI.Surname.Text);
    AssertEquals('Anna', UI.GivenNames.Text);
    AssertEquals(1, UI.Candidates.Count);
    AssertEquals(0, UI.Candidates.ItemIndex);
    Back.Click;
    AssertTrue(Pos('Nr. 20', UI.Detail.Text) = 1);
    Back.Click;
    AssertTrue(Pos('Nr. 10', UI.Detail.Text) = 1);
    AssertFalse(Back.Enabled);
    Related.ItemIndex := 0;
    Related.OnDblClick(Related);
    AssertTrue(Back.Enabled);
    UI.Search('999', '');
    AssertFalse(Back.Enabled);
    AssertEquals(0, Related.Count);
    AssertEquals('', UI.Detail.Text);
  finally UI.Free; end;
end;

initialization
  RegisterTest(TTestAHW52ReadOnlyPersonSearch);

end.
