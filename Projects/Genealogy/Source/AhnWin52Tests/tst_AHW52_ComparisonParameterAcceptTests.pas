unit tst_AHW52_ComparisonParameterAcceptTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry, AHNFokoVergleichParameter;

type
  TTestAHW52ComparisonParameterAccept = class(TTestCase)
  private
    procedure SetCheckBoxes(dialog: TForm35; checked: Boolean);
  published
    procedure TestAcceptCollectsSelectedFieldsAndFlags;
    procedure TestAcceptClearsFieldListWhenNothingIsSelected;
  end;

implementation

uses
  Controls, Forms;

procedure TTestAHW52ComparisonParameterAccept.SetCheckBoxes(
  dialog: TForm35; checked: Boolean);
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

procedure TTestAHW52ComparisonParameterAccept.
  TestAcceptCollectsSelectedFieldsAndFlags;
var
  comparisonDialog: TForm35;
begin
  comparisonDialog := TForm35.Create(nil);
  try
    SetCheckBoxes(comparisonDialog, True);
    GlobalVar_02535B90 := 0;
    GlobalVar_02535B98 := 'stale';
    GlobalVar_02535B8C := 0;
    GlobalVar_02535B88 := 0;
    GlobalVar_02535B68 := 0;
    GlobalVar_02535B6C := 0;
    GlobalVar_02535B70 := 0;
    GlobalVar_02535B74 := 0;
    GlobalVar_02535B78 := 0;
    GlobalVar_02535B7C := 0;
    GlobalVar_02535B80 := 0;
    GlobalVar_02535B84 := 0;

    comparisonDialog.bbtOK.Click;

    AssertEquals(1, GlobalVar_02535B90);
    AssertEquals(1, GlobalVar_02535B8C);
    AssertEquals(1, GlobalVar_02535B88);
    AssertEquals(1, GlobalVar_02535B68);
    AssertEquals(1, GlobalVar_02535B6C);
    AssertEquals(1, GlobalVar_02535B70);
    AssertEquals(1, GlobalVar_02535B74);
    AssertEquals(1, GlobalVar_02535B78);
    AssertEquals(1, GlobalVar_02535B7C);
    AssertEquals(1, GlobalVar_02535B80);
    AssertEquals(1, GlobalVar_02535B84);
    AssertEquals(', ID, Beruf, Geb.Jahr, Geb.Ort, Taufjahr, Taufort, ' +
      'St.Jahr, St.Ort, Best.Jahr, Best.Ort', GlobalVar_02535B98);
    AssertEquals(mrCancel, comparisonDialog.ModalResult);
  finally
    GlobalVar_02535B90 := 0;
    GlobalVar_02535B98 := '';
    GlobalVar_02535B8C := 0;
    GlobalVar_02535B88 := 0;
    GlobalVar_02535B68 := 0;
    GlobalVar_02535B6C := 0;
    GlobalVar_02535B70 := 0;
    GlobalVar_02535B74 := 0;
    GlobalVar_02535B78 := 0;
    GlobalVar_02535B7C := 0;
    GlobalVar_02535B80 := 0;
    GlobalVar_02535B84 := 0;
    comparisonDialog.Free;
  end;
end;

procedure TTestAHW52ComparisonParameterAccept.
  TestAcceptClearsFieldListWhenNothingIsSelected;
var
  comparisonDialog: TForm35;
begin
  comparisonDialog := TForm35.Create(nil);
  try
    SetCheckBoxes(comparisonDialog, False);
    GlobalVar_02535B90 := 0;
    GlobalVar_02535B98 := 'stale';
    GlobalVar_02535B68 := 7;

    comparisonDialog.bbtOK.Click;

    AssertEquals(1, GlobalVar_02535B90);
    AssertEquals('', GlobalVar_02535B98);
    AssertEquals('An unchecked field flag is left untouched.', 7,
      GlobalVar_02535B68);
    AssertEquals(mrCancel, comparisonDialog.ModalResult);
  finally
    GlobalVar_02535B90 := 0;
    GlobalVar_02535B98 := '';
    GlobalVar_02535B68 := 0;
    comparisonDialog.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52ComparisonParameterAccept);

end.
