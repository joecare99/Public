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
    procedure ReadSyntheticParadoxFile;
    procedure ReadSyntheticIntl850File;
  end;

implementation

uses
  SysUtils, Forms, StdCtrls, IndexedLookupContract, PersonSearchLookupRequest,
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
  AssertFalse(Person.FatherFieldUnavailable);
  AssertFalse(Person.MotherFieldUnavailable);
  AssertTrue(Reader.TryGetPerson(51, Person));
  AssertEquals(0, Person.FatherNumber);
  AssertEquals(51, Person.MotherNumber);
  AssertTrue(Reader.TryGetPerson(10, Person));
  AssertEquals(0, Person.FatherNumber);
  AssertEquals(0, Person.MotherNumber);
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

initialization
  RegisterTest(TTestAHW52ReadOnlyPersonSearch);

end.
