unit tst_AHW52_SiblingListModelTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52SiblingListModel = class(TTestCase)
  published
    procedure TestBiologicalPassesDeduplicateAndMarkOtherParent;
    procedure TestMotherPassRetainsLegacyOppositeParentGate;
    procedure TestTwoZeroOppositeParentValuesProduceG;
    procedure TestOtherPartnerChildrenAreMarkedSWithoutSeenListDeduplication;
    procedure TestEntryGuardAndZeroParentsProduceNoRows;
  end;

implementation

uses
  SysUtils, SiblingListModel;

function Person(const Number, FatherNumber, MotherNumber: Integer;
  const Name, GivenNames: string): TSiblingPerson;
begin
  Result := Default(TSiblingPerson);
  Result.Number := Number;
  Result.FatherNumber := FatherNumber;
  Result.MotherNumber := MotherNumber;
  Result.Name := Name;
  Result.GivenNames := GivenNames;
end;

procedure TTestAHW52SiblingListModel.
  TestBiologicalPassesDeduplicateAndMarkOtherParent;
var
  Input: TSiblingListInput;
  Rows: TSiblingListRows;
begin
  Input := Default(TSiblingListInput);
  Input.EntryGuardValue := 2;
  Input.CurrentPerson := Person(100, 1, 2, 'Current', 'Person');
  Input.FatherLookup.Found := True;
  SetLength(Input.FatherLookup.Rows, 4);
  Input.FatherLookup.Rows[0] := Input.CurrentPerson;
  Input.FatherLookup.Rows[1] := Person(101, 1, 2, 'Full', 'Sibling');
  Input.FatherLookup.Rows[1].BaptismYear := 1701;
  Input.FatherLookup.Rows[1].BurialYear := 1777;
  Input.FatherLookup.Rows[2] := Person(102, 1, 3, 'Half', 'Sibling');
  Input.FatherLookup.Rows[2].BirthYear := 1710;
  Input.FatherLookup.Rows[2].DeathYear := 1780;
  Input.FatherLookup.Rows[3] := Person(999, 9, 4, 'Outside', 'Range');

  Input.MotherLookup.Found := True;
  SetLength(Input.MotherLookup.Rows, 4);
  Input.MotherLookup.Rows[0] := Input.FatherLookup.Rows[1];
  Input.MotherLookup.Rows[1] := Person(103, 1, 2, 'Maternal', 'Full');
  Input.MotherLookup.Rows[2] := Person(104, 4, 2, 'Maternal', 'Half');
  Input.MotherLookup.Rows[3] := Person(998, 5, 9, 'Outside', 'Range');

  Rows := BuildSiblingListModel(Input);
  AssertEquals('The current person is excluded and a duplicate is suppressed.',
    4, Length(Rows));
  AssertEquals('Father-index traversal is emitted first.', '   101',
    Rows[0].NumberText);
  AssertEquals('Names are joined without trimming.', 'Full Sibling',
    Rows[0].NameText);
  AssertEquals('Baptism is used when birth year is absent.', '~ 1701',
    Rows[0].BirthText);
  AssertEquals('Burial is used when death year is absent.', '# 1777',
    Rows[0].DeathText);
  AssertEquals('Equal mother references receive G.', 'G', Rows[0].RelationCode);
  AssertEquals('Birth and death years take precedence.', '* 1710',
    Rows[1].BirthText);
  AssertEquals('Death year takes precedence over burial.', '+ 1780',
    Rows[1].DeathText);
  AssertEquals('Different mother references receive H.', 'H',
    Rows[1].RelationCode);
  AssertEquals('Mother-index traversal follows father-index traversal.',
    '   103', Rows[2].NumberText);
  AssertEquals('Equal father references receive G.', 'G', Rows[2].RelationCode);
  AssertEquals('Different father references receive H.', 'H',
    Rows[3].RelationCode);
end;

procedure TTestAHW52SiblingListModel.
  TestMotherPassRetainsLegacyOppositeParentGate;
var
  Input: TSiblingListInput;
  Rows: TSiblingListRows;
begin
  Input := Default(TSiblingListInput);
  Input.EntryGuardValue := 2;
  Input.CurrentPerson := Person(100, 1, 2, 'Current', 'Person');
  Input.FatherLookup.Found := True;
  SetLength(Input.FatherLookup.Rows, 2);
  Input.FatherLookup.Rows[0] := Input.CurrentPerson;
  Input.FatherLookup.Rows[1] := Person(101, 1, 0, 'Paternal', 'Sibling');

  Input.MotherLookup.Found := True;
  SetLength(Input.MotherLookup.Rows, 1);
  Input.MotherLookup.Rows[0] := Person(102, 4, 2, 'Maternal', 'Sibling');

  Rows := BuildSiblingListModel(Input);
  AssertEquals('A zero opposite-parent value leaves the gate empty; the mother '
    + 'lookup is skipped despite a nonzero current mother.', 1, Length(Rows));
  AssertEquals('Only the father-index row is emitted.', 101,
    StrToInt(Trim(Rows[0].NumberText)));
  AssertEquals('The candidate differs on mother.', 'H', Rows[0].RelationCode);
end;

procedure TTestAHW52SiblingListModel.
  TestTwoZeroOppositeParentValuesProduceG;
var
  Input: TSiblingListInput;
  Rows: TSiblingListRows;
begin
  Input := Default(TSiblingListInput);
  Input.EntryGuardValue := 2;
  Input.CurrentPerson := Person(100, 1, 0, 'Current', 'Person');
  Input.FatherLookup.Found := True;
  SetLength(Input.FatherLookup.Rows, 2);
  Input.FatherLookup.Rows[0] := Input.CurrentPerson;
  Input.FatherLookup.Rows[1] := Person(101, 1, 0, 'Zero', 'Parent');

  Rows := BuildSiblingListModel(Input);
  AssertEquals('One candidate is emitted.', 1, Length(Rows));
  AssertEquals('The listing compares parent IDs without requiring nonzero.',
    'G', Rows[0].RelationCode);
end;

procedure TTestAHW52SiblingListModel.
  TestOtherPartnerChildrenAreMarkedSWithoutSeenListDeduplication;
var
  Input: TSiblingListInput;
  Rows: TSiblingListRows;
begin
  Input := Default(TSiblingListInput);
  Input.EntryGuardValue := 2;
  Input.CurrentPerson := Person(100, 1, 2, 'Current', 'Person');
  Input.FatherLookup.Found := True;
  SetLength(Input.FatherLookup.Rows, 2);
  Input.FatherLookup.Rows[0] := Input.CurrentPerson;
  Input.FatherLookup.Rows[1] := Person(101, 1, 5, 'Biological', 'Sibling');

  Input.FatherMarriageLookup.Found := True;
  SetLength(Input.FatherMarriageLookup.Rows, 3);
  Input.FatherMarriageLookup.Rows[0] := Default(TSiblingMarriage);
  Input.FatherMarriageLookup.Rows[0].PersonNumber := 1;
  Input.FatherMarriageLookup.Rows[0].PartnerNumber := 2;
  Input.FatherMarriageLookup.Rows[1].PersonNumber := 1;
  Input.FatherMarriageLookup.Rows[1].PartnerNumber := 3;
  Input.FatherMarriageLookup.Rows[2] := Input.FatherMarriageLookup.Rows[1];

  Input.MotherMarriageLookup.Found := True;
  SetLength(Input.MotherMarriageLookup.Rows, 2);
  Input.MotherMarriageLookup.Rows[0].PersonNumber := 2;
  Input.MotherMarriageLookup.Rows[0].PartnerNumber := 1;
  Input.MotherMarriageLookup.Rows[1].PersonNumber := 2;
  Input.MotherMarriageLookup.Rows[1].PartnerNumber := 4;

  SetLength(Input.ChildrenByMother, 1);
  Input.ChildrenByMother[0].PartnerNumber := 3;
  Input.ChildrenByMother[0].Found := True;
  SetLength(Input.ChildrenByMother[0].Rows, 3);
  Input.ChildrenByMother[0].Rows[0] := Person(301, 9, 3, 'Step', 'Via Father');
  Input.ChildrenByMother[0].Rows[1] := Person(302, 1, 3, 'Blood', 'Via Father');
  Input.ChildrenByMother[0].Rows[2] := Person(303, 8, 7, 'Outside', 'Range');

  SetLength(Input.ChildrenByFather, 1);
  Input.ChildrenByFather[0].PartnerNumber := 4;
  Input.ChildrenByFather[0].Found := True;
  SetLength(Input.ChildrenByFather[0].Rows, 2);
  Input.ChildrenByFather[0].Rows[0] := Person(401, 4, 8, 'Step', 'Via Mother');
  Input.ChildrenByFather[0].Rows[1] := Person(402, 4, 2, 'Blood', 'Via Mother');

  Rows := BuildSiblingListModel(Input);
  AssertEquals('One biological and three other-partner rows are emitted.',
    4, Length(Rows));
  AssertEquals('Biological output precedes the other-partner passes.',
    '   101', Rows[0].NumberText);
  AssertEquals('Father partner children are emitted once per partner entry.',
    '   301', Rows[1].NumberText);
  AssertEquals('A repeated partner produces the same S row again.',
    '   301', Rows[2].NumberText);
  AssertEquals('The literal S is written by the father-partner pass.', 'S',
    Rows[1].RelationCode);
  AssertEquals('No seen-list de-duplication is applied to the S pass.', 'S',
    Rows[2].RelationCode);
  AssertEquals('Mother partner children follow father partner children.',
    '   401', Rows[3].NumberText);
  AssertEquals('The mother-partner pass also writes S.', 'S',
    Rows[3].RelationCode);
  AssertEquals('Rows sharing the current parent are excluded.', 301,
    StrToInt(Trim(Rows[1].NumberText)));
end;

procedure TTestAHW52SiblingListModel.
  TestEntryGuardAndZeroParentsProduceNoRows;
var
  Input: TSiblingListInput;
  Rows: TSiblingListRows;
begin
  Input := Default(TSiblingListInput);
  Input.EntryGuardValue := 1;
  Rows := BuildSiblingListModel(Input);
  AssertEquals('The legacy entry guard requires a value above one.',
    0, Length(Rows));

  Input.EntryGuardValue := 2;
  Input.CurrentPerson := Person(100, 0, 0, 'Current', 'Person');
  Rows := BuildSiblingListModel(Input);
  AssertEquals('Zero parent numbers skip both biological lookup passes.',
    0, Length(Rows));
end;

initialization
  RegisterTest(TTestAHW52SiblingListModel);

end.
