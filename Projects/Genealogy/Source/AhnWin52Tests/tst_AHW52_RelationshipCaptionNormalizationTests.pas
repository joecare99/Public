unit tst_AHW52_RelationshipCaptionNormalizationTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52RelationshipCaptionNormalization = class(TTestCase)
  published
    procedure TestNormalizesMarriageCaption;
    procedure TestNormalizesOtherRelationshipCaption;
    procedure TestLeavesUnmatchedCaptionUnchanged;
    procedure TestMatchingIsCaseSensitive;
  end;

implementation

uses
  AHNDetails, StdCtrls;

function CreateDetailsFrameWithRelationshipComboBox(
  out relationshipComboBox: TComboBox): TDetailsFrame;
begin
  Result := TDetailsFrame.Create(nil);
  relationshipComboBox := Result.cmbWert5;
end;

procedure TTestAHW52RelationshipCaptionNormalization.TestNormalizesMarriageCaption;
var
  detailsFrame: TDetailsFrame;
  relationshipComboBox: TComboBox;
begin
  detailsFrame :=
    CreateDetailsFrameWithRelationshipComboBox(relationshipComboBox);
  try
    relationshipComboBox.Text := 'vorherige heschl. Verbindung';

    detailsFrame.VerbindungsartVerlassen(relationshipComboBox);

    AssertEquals('Eheschliessung', relationshipComboBox.Text);
  finally
    detailsFrame.Free;
  end;
end;

procedure TTestAHW52RelationshipCaptionNormalization.TestNormalizesOtherRelationshipCaption;
var
  detailsFrame: TDetailsFrame;
  relationshipComboBox: TComboBox;
begin
  detailsFrame :=
    CreateDetailsFrameWithRelationshipComboBox(relationshipComboBox);
  try
    relationshipComboBox.Text := 'andere Bez. zur Familie';

    detailsFrame.VerbindungsartVerlassen(relationshipComboBox);

    AssertEquals('andere Beziehung', relationshipComboBox.Text);
  finally
    detailsFrame.Free;
  end;
end;

procedure TTestAHW52RelationshipCaptionNormalization.TestLeavesUnmatchedCaptionUnchanged;
var
  detailsFrame: TDetailsFrame;
  relationshipComboBox: TComboBox;
begin
  detailsFrame :=
    CreateDetailsFrameWithRelationshipComboBox(relationshipComboBox);
  try
    relationshipComboBox.Text := 'Verlobung';

    detailsFrame.VerbindungsartVerlassen(relationshipComboBox);

    AssertEquals('Verlobung', relationshipComboBox.Text);
  finally
    detailsFrame.Free;
  end;
end;

procedure TTestAHW52RelationshipCaptionNormalization.TestMatchingIsCaseSensitive;
var
  detailsFrame: TDetailsFrame;
  relationshipComboBox: TComboBox;
begin
  detailsFrame :=
    CreateDetailsFrameWithRelationshipComboBox(relationshipComboBox);
  try
    relationshipComboBox.Text := 'Heschl. Verbindung';

    detailsFrame.VerbindungsartVerlassen(relationshipComboBox);

    AssertEquals('Heschl. Verbindung', relationshipComboBox.Text);
  finally
    detailsFrame.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52RelationshipCaptionNormalization);

end.
