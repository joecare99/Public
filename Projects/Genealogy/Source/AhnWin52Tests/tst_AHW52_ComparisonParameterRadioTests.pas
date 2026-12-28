unit tst_AHW52_ComparisonParameterRadioTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry, AHNFokoVergleichParameter;

type
  TTestAHW52ComparisonParameterRadio = class(TTestCase)
  private
    procedure SetCheckBoxes(dialog: TForm35; checked: Boolean);
    procedure AssertCheckBoxes(dialog: TForm35; expected: Boolean);
  published
    procedure TestFirstRadioEnablesAllCheckBoxesAndClearsRadios;
    procedure TestSecondRadioDisablesAllCheckBoxesAndClearsRadios;
  end;

implementation

uses
  Forms, StdCtrls, SysUtils;

procedure TTestAHW52ComparisonParameterRadio.SetCheckBoxes(dialog: TForm35;
  checked: Boolean);
begin
  dialog.chkGeburtsjahr.Checked := checked;
  dialog.chkGeburtsort.Checked := checked;
  dialog.chkTaufjahr.Checked := checked;
  dialog.chkTaufort.Checked := checked;
  dialog.chkSterbejahr.Checked := checked;
  dialog.chkSterbeort.Checked := checked;
  dialog.chkBestattungsjahr.Checked := checked;
  dialog.chkBestattungsort.Checked := checked;
  dialog.chkBeruf.Checked := checked;
  dialog.chkID.Checked := checked;
end;

procedure TTestAHW52ComparisonParameterRadio.AssertCheckBoxes(dialog: TForm35;
  expected: Boolean);
var
  checkBoxes: array[0..9] of TCheckBox;
  index: Integer;
begin
  checkBoxes[0] := dialog.chkGeburtsjahr;
  checkBoxes[1] := dialog.chkGeburtsort;
  checkBoxes[2] := dialog.chkTaufjahr;
  checkBoxes[3] := dialog.chkTaufort;
  checkBoxes[4] := dialog.chkSterbejahr;
  checkBoxes[5] := dialog.chkSterbeort;
  checkBoxes[6] := dialog.chkBestattungsjahr;
  checkBoxes[7] := dialog.chkBestattungsort;
  checkBoxes[8] := dialog.chkBeruf;
  checkBoxes[9] := dialog.chkID;
  for index := Low(checkBoxes) to High(checkBoxes) do
    AssertTrue(Format('CheckBox%d expected Checked=%s.', [index + 1,
      BoolToStr(expected, True)]), checkBoxes[index].Checked = expected);
end;

procedure TTestAHW52ComparisonParameterRadio.
  TestFirstRadioEnablesAllCheckBoxesAndClearsRadios;
var
  comparisonDialog: TForm35;
begin
  comparisonDialog := TForm35.Create(nil);
  try
    SetCheckBoxes(comparisonDialog, False);
    comparisonDialog.radAllemarkieren.Checked := True;

    AssertCheckBoxes(comparisonDialog, True);
    AssertFalse(comparisonDialog.radAllemarkieren.Checked);
    AssertFalse(comparisonDialog.radMarkierungenl246schen.Checked);
  finally
    comparisonDialog.Free;
  end;
end;

procedure TTestAHW52ComparisonParameterRadio.
  TestSecondRadioDisablesAllCheckBoxesAndClearsRadios;
var
  comparisonDialog: TForm35;
begin
  comparisonDialog := TForm35.Create(nil);
  try
    SetCheckBoxes(comparisonDialog, True);
    comparisonDialog.radMarkierungenl246schen.Checked := True;

    AssertCheckBoxes(comparisonDialog, False);
    AssertFalse(comparisonDialog.radAllemarkieren.Checked);
    AssertFalse(comparisonDialog.radMarkierungenl246schen.Checked);
  finally
    comparisonDialog.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52ComparisonParameterRadio);

end.
