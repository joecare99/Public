unit SiblingListModel;

{$IFDEF FPC}{$MODE DELPHI}{$ENDIF}

interface

type
  TSiblingPerson = record
    Number: Integer;
    FatherNumber: Integer;
    MotherNumber: Integer;
    Name: string;
    GivenNames: string;
    BirthYear: Integer;
    BaptismYear: Integer;
    DeathYear: Integer;
    BurialYear: Integer;
  end;

  TSiblingPeople = array of TSiblingPerson;

  TSiblingPersonLookup = record
    Found: Boolean;
    Rows: TSiblingPeople;
  end;

  TSiblingMarriage = record
    PersonNumber: Integer;
    PartnerNumber: Integer;
  end;

  TSiblingMarriages = array of TSiblingMarriage;

  TSiblingMarriageLookup = record
    Found: Boolean;
    Rows: TSiblingMarriages;
  end;

  TSiblingPartnerLookup = record
    PartnerNumber: Integer;
    Found: Boolean;
    Rows: TSiblingPeople;
  end;

  TSiblingPartnerLookups = array of TSiblingPartnerLookup;

  TSiblingListInput = record
    { Captures the unresolved Table1 virtual-call result; the legacy handler
      proceeds only when it is greater than one. }
    EntryGuardValue: Integer;
    CurrentPerson: TSiblingPerson;
    FatherLookup: TSiblingPersonLookup;
    MotherLookup: TSiblingPersonLookup;
    FatherMarriageLookup: TSiblingMarriageLookup;
    MotherMarriageLookup: TSiblingMarriageLookup;
    ChildrenByMother: TSiblingPartnerLookups;
    ChildrenByFather: TSiblingPartnerLookups;
  end;

  TSiblingListRow = record
    NumberText: string;
    NameText: string;
    BirthText: string;
    DeathText: string;
    RelationCode: string;
  end;

  TSiblingListRows = array of TSiblingListRow;

/// Builds a provider-free projection from explicit ordered lookup snapshots.
/// The snapshots represent rows starting at the corresponding legacy FindKey.
function BuildSiblingListModel(
  const Input: TSiblingListInput): TSiblingListRows;

implementation

uses
  SysUtils, Unit3SixCharacterInteger;

function FormatGridNumber(const Number: Integer): string;
begin
  Result := Format('%6s', [IntToStr(Number)]);
end;

function ContainsNumber(const NumberList: string;
  const Number: Integer): Boolean;
begin
  Result := Pos(FormatUnit3SixCharacterInteger(Number), NumberList) > 0;
end;

procedure AppendNumber(var NumberList: string; const Number: Integer);
begin
  NumberList := NumberList + FormatUnit3SixCharacterInteger(Number) + '*';
end;

procedure AppendRow(var Rows: TSiblingListRows;
  const Person: TSiblingPerson; const RelationCode: string);
var
  Row: TSiblingListRow;
begin
  Row.NumberText := FormatGridNumber(Person.Number);
  Row.NameText := Person.Name + ' ' + Person.GivenNames;
  Row.BirthText := '';
  if Person.BirthYear > 0 then
    Row.BirthText := '* ' + IntToStr(Person.BirthYear)
  else if Person.BaptismYear > 0 then
    Row.BirthText := '~ ' + IntToStr(Person.BaptismYear);

  Row.DeathText := '';
  if Person.DeathYear > 0 then
    Row.DeathText := '+ ' + IntToStr(Person.DeathYear)
  else if Person.BurialYear > 0 then
    Row.DeathText := '# ' + IntToStr(Person.BurialYear);

  Row.RelationCode := RelationCode;
  SetLength(Rows, Length(Rows) + 1);
  Rows[High(Rows)] := Row;
end;

procedure AddIndexedSiblings(const Candidates: TSiblingPersonLookup;
  const UseFatherIndex: Boolean; const CurrentPerson: TSiblingPerson;
  var SeenNumbers, OppositeParentNumbers: string;
  var Rows: TSiblingListRows);
var
  Index: Integer;
  Candidate: TSiblingPerson;
  IndexedParentNumber: Integer;
  OppositeParentNumber: Integer;
  RelationCode: string;
begin
  if not Candidates.Found then
    Exit;

  if UseFatherIndex then
    IndexedParentNumber := CurrentPerson.FatherNumber
  else
    IndexedParentNumber := CurrentPerson.MotherNumber;

  for Index := 0 to High(Candidates.Rows) do
  begin
    Candidate := Candidates.Rows[Index];
    if UseFatherIndex then
    begin
      if Candidate.FatherNumber <> IndexedParentNumber then
        Break;
      OppositeParentNumber := Candidate.MotherNumber;
    end
    else
    begin
      if Candidate.MotherNumber <> IndexedParentNumber then
        Break;
      OppositeParentNumber := Candidate.FatherNumber;
    end;

    if Candidate.Number = CurrentPerson.Number then
      Continue;
    if ContainsNumber(SeenNumbers, Candidate.Number) then
      Continue;

    AppendNumber(SeenNumbers, Candidate.Number);
    if OppositeParentNumber > 0 then
      if not ContainsNumber(OppositeParentNumbers, OppositeParentNumber) then
        AppendNumber(OppositeParentNumbers, OppositeParentNumber);

    if UseFatherIndex then
    begin
      if OppositeParentNumber = CurrentPerson.MotherNumber then
        RelationCode := 'G'
      else
        RelationCode := 'H';
    end
    else if OppositeParentNumber = CurrentPerson.FatherNumber then
      RelationCode := 'G'
    else
      RelationCode := 'H';

    AppendRow(Rows, Candidate, RelationCode);
  end;
end;

function CollectPartners(const Lookup: TSiblingMarriageLookup;
  const PersonNumber, ExcludedPartnerNumber: Integer): string;
var
  Index: Integer;
  Row: TSiblingMarriage;
begin
  Result := '';
  if not Lookup.Found then
    Exit;

  for Index := 0 to High(Lookup.Rows) do
  begin
    Row := Lookup.Rows[Index];
    if Row.PersonNumber <> PersonNumber then
      Break;
    if Row.PartnerNumber <> ExcludedPartnerNumber then
      Result := Result + FormatUnit3SixCharacterInteger(Row.PartnerNumber);
  end;
end;

function FindPartnerLookup(const Lookups: TSiblingPartnerLookups;
  const PartnerNumber: Integer): Integer;
var
  Index: Integer;
begin
  Result := -1;
  for Index := 0 to High(Lookups) do
    if Lookups[Index].PartnerNumber = PartnerNumber then
      Exit(Index);
end;

procedure AddStepSiblings(const PartnerList: string;
  const ChildrenByPartner: TSiblingPartnerLookups;
  const UseMotherIndex: Boolean; const CurrentPerson: TSiblingPerson;
  var Rows: TSiblingListRows);
var
  PartnerIndex: Integer;
  PartnerNumber: Integer;
  LookupIndex: Integer;
  CandidateIndex: Integer;
  Candidate: TSiblingPerson;
  Lookup: TSiblingPartnerLookup;
begin
  for PartnerIndex := 1 to Length(PartnerList) div 6 do
  begin
    PartnerNumber := StrToInt(Copy(PartnerList,
      (PartnerIndex - 1) * 6 + 1, 6));
    if PartnerNumber <= 0 then
      Continue;

    LookupIndex := FindPartnerLookup(ChildrenByPartner, PartnerNumber);
    if LookupIndex < 0 then
      Continue;
    Lookup := ChildrenByPartner[LookupIndex];
    if not Lookup.Found then
      Continue;

    for CandidateIndex := 0 to High(Lookup.Rows) do
    begin
      Candidate := Lookup.Rows[CandidateIndex];
      if UseMotherIndex then
      begin
        if Candidate.MotherNumber <> PartnerNumber then
          Break;
        if Candidate.FatherNumber = CurrentPerson.FatherNumber then
          Continue;
      end
      else
      begin
        if Candidate.FatherNumber <> PartnerNumber then
          Break;
        if Candidate.MotherNumber = CurrentPerson.MotherNumber then
          Continue;
      end;
      AppendRow(Rows, Candidate, 'S');
    end;
  end;
end;

function BuildSiblingListModel(
  const Input: TSiblingListInput): TSiblingListRows;
var
  SeenNumbers: string;
  OppositeParentNumbers: string;
  FatherPartners: string;
  MotherPartners: string;
begin
  Result := nil;
  if Input.EntryGuardValue <= 1 then
    Exit;

  SeenNumbers := '';
  OppositeParentNumbers := '';
  FatherPartners := '';
  MotherPartners := '';

  if Input.CurrentPerson.FatherNumber > 0 then
  begin
    AddIndexedSiblings(Input.FatherLookup, True, Input.CurrentPerson,
      SeenNumbers, OppositeParentNumbers, Result);
    FatherPartners := CollectPartners(Input.FatherMarriageLookup,
      Input.CurrentPerson.FatherNumber, Input.CurrentPerson.MotherNumber);
  end;

  if (Input.CurrentPerson.MotherNumber > 0) and
    (OppositeParentNumbers <> '') then
    AddIndexedSiblings(Input.MotherLookup, False, Input.CurrentPerson,
      SeenNumbers, OppositeParentNumbers, Result);

  if Input.CurrentPerson.MotherNumber > 0 then
    MotherPartners := CollectPartners(Input.MotherMarriageLookup,
      Input.CurrentPerson.MotherNumber, Input.CurrentPerson.FatherNumber);

  AddStepSiblings(FatherPartners, Input.ChildrenByMother, True,
    Input.CurrentPerson, Result);
  AddStepSiblings(MotherPartners, Input.ChildrenByFather, False,
    Input.CurrentPerson, Result);
end;

end.
