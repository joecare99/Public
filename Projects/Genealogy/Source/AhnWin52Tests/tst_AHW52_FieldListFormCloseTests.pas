unit tst_AHW52_FieldListFormCloseTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52FieldListFormClose = class(TTestCase)
  published
    procedure TestFormCloseSerializesListsAndStoresSelectionFlags;
  end;

implementation

uses
  Controls, StdCtrls, AHNOFBParameter;

procedure TTestAHW52FieldListFormClose.
  TestFormCloseSerializesListsAndStoresSelectionFlags;
var
  fieldListForm: TForm24;
  checkBoxes: array[1..18] of TCheckBox;
  previousFlags: array[1..18] of LongInt;
  previousFieldList: string;
  previousFarmNameList: string;
  i: Integer;
begin
  previousFieldList := GlobalVar_0061E0CC;
  previousFarmNameList := GlobalVar_0061E0D0;
  previousFlags[1] := GlobalVar_025353E0;
  previousFlags[2] := GlobalVar_025353E4;
  previousFlags[3] := GlobalVar_025353E8;
  previousFlags[4] := GlobalVar_025353EC;
  previousFlags[5] := GlobalVar_025353F0;
  previousFlags[6] := GlobalVar_025353F4;
  previousFlags[7] := GlobalVar_025353F8;
  previousFlags[8] := GlobalVar_025353FC;
  previousFlags[9] := GlobalVar_02535400;
  previousFlags[10] := GlobalVar_02535404;
  previousFlags[11] := GlobalVar_02535408;
  previousFlags[12] := GlobalVar_0253540C;
  previousFlags[13] := GlobalVar_02535410;
  previousFlags[14] := GlobalVar_02535414;
  previousFlags[15] := GlobalVar_02535418;
  previousFlags[16] := GlobalVar_0253541C;
  previousFlags[17] := GlobalVar_02535420;
  previousFlags[18] := GlobalVar_02535424;

  fieldListForm := TForm24.CreateNew(nil);
  try
    fieldListForm.lstWert3 := TListBox.Create(fieldListForm);
    fieldListForm.lstWert3.Parent := fieldListForm;
    fieldListForm.lstWert3.Items.Add('First field');
    fieldListForm.lstWert3.Items.Add('Second field');
    fieldListForm.lstWert4 := TListBox.Create(fieldListForm);
    fieldListForm.lstWert4.Parent := fieldListForm;
    fieldListForm.lstWert4.Items.Add('First farm name');
    fieldListForm.lstWert4.Items.Add('Second farm name');

    fieldListForm.radGeburtsDatum := TRadioButton.Create(fieldListForm);
    fieldListForm.radGeburtsDatum.Parent := fieldListForm;
    fieldListForm.radGeburtsDatum.Checked := True;
    fieldListForm.radHeiratsDatum := TRadioButton.Create(fieldListForm);
    fieldListForm.radHeiratsDatum.Parent := fieldListForm;
    fieldListForm.radNameVorname := TRadioButton.Create(fieldListForm);
    fieldListForm.radNameVorname.Parent := fieldListForm;

    for i := Low(checkBoxes) to High(checkBoxes) do
    begin
      checkBoxes[i] := TCheckBox.Create(fieldListForm);
      checkBoxes[i].Parent := fieldListForm;
      checkBoxes[i].Checked := (i mod 2) = 0;
    end;
    fieldListForm.chkAuchEinzelpersonen := checkBoxes[1];
    fieldListForm.chkNichtehelKinder := checkBoxes[2];
    fieldListForm.chkDatensatzNr := checkBoxes[3];
    fieldListForm.chkAlter := checkBoxes[4];
    fieldListForm.chkBeruf := checkBoxes[5];
    fieldListForm.chkText := checkBoxes[6];
    fieldListForm.chkTodesursache := checkBoxes[7];
    fieldListForm.chkTrauzeugen := checkBoxes[8];
    fieldListForm.chkTaufpaten := checkBoxes[9];
    fieldListForm.chkBekenntnis := checkBoxes[10];
    fieldListForm.chkAndSchreibw := checkBoxes[11];
    fieldListForm.chkKindertabellarisch := checkBoxes[14];
    fieldListForm.chkOrteabk252rzen := checkBoxes[16];
    fieldListForm.chkMitVornamen := checkBoxes[17];
    fieldListForm.chkMitGebJahr := checkBoxes[18];

    GlobalVar_025353E0 := -1;
    GlobalVar_025353E4 := -1;
    GlobalVar_025353E8 := -1;
    GlobalVar_025353EC := -1;
    GlobalVar_025353F0 := -1;
    GlobalVar_025353F4 := -1;
    GlobalVar_025353F8 := -1;
    GlobalVar_025353FC := -1;
    GlobalVar_02535400 := -1;
    GlobalVar_02535404 := -1;
    GlobalVar_02535408 := -1;
    GlobalVar_0253540C := -1;
    GlobalVar_02535410 := -1;
    GlobalVar_02535414 := -1;
    GlobalVar_02535418 := -1;
    GlobalVar_0253541C := -1;
    GlobalVar_02535420 := -1;
    GlobalVar_02535424 := -1;

    fieldListForm.FormClose(fieldListForm);

    AssertEquals('Field list should preserve item order and trailing delimiter.',
      'First field%Second field%', GlobalVar_0061E0CC);
    AssertEquals('Farm-name list should preserve item order and trailing delimiter.',
      'First farm name%Second farm name%', GlobalVar_0061E0D0);
    AssertEquals(1, GlobalVar_025353E0);
    AssertEquals(0, GlobalVar_025353E4);
    AssertEquals(0, GlobalVar_025353E8);
    AssertEquals(1, GlobalVar_025353EC);
    AssertEquals(0, GlobalVar_025353F0);
    AssertEquals(1, GlobalVar_025353F4);
    AssertEquals(0, GlobalVar_025353F8);
    AssertEquals(1, GlobalVar_025353FC);
    AssertEquals(0, GlobalVar_02535400);
    AssertEquals(1, GlobalVar_02535404);
    AssertEquals(1, GlobalVar_02535408);
    AssertEquals(1, GlobalVar_0253540C);
    AssertEquals(1, GlobalVar_02535410);
    AssertEquals(0, GlobalVar_02535414);
    AssertEquals(1, GlobalVar_02535418);
    AssertEquals(0, GlobalVar_0253541C);
    AssertEquals(0, GlobalVar_02535420);
    AssertEquals(0, GlobalVar_02535424);

    fieldListForm.lstWert3.Clear;
    fieldListForm.lstWert4.Clear;
    fieldListForm.radGeburtsDatum.Checked := False;
    fieldListForm.radHeiratsDatum.Checked := True;
    for i := Low(checkBoxes) to High(checkBoxes) do
      checkBoxes[i].Checked := False;

    fieldListForm.FormClose(fieldListForm);

    AssertEquals('Empty field list should clear its shared string.',
      '', GlobalVar_0061E0CC);
    AssertEquals('Empty farm-name list should clear its shared string.',
      '', GlobalVar_0061E0D0);
    AssertEquals(0, GlobalVar_025353E0);
    AssertEquals(1, GlobalVar_025353E4);
    AssertEquals(0, GlobalVar_025353E8);
    AssertEquals(0, GlobalVar_025353EC);
    AssertEquals(0, GlobalVar_025353F0);
    AssertEquals(0, GlobalVar_025353F4);
    AssertEquals(0, GlobalVar_025353F8);
    AssertEquals(0, GlobalVar_025353FC);
    AssertEquals(0, GlobalVar_02535400);
    AssertEquals(0, GlobalVar_02535404);
    AssertEquals(0, GlobalVar_02535408);
    AssertEquals(0, GlobalVar_0253540C);
    AssertEquals(0, GlobalVar_02535410);
    AssertEquals(0, GlobalVar_02535414);
    AssertEquals(0, GlobalVar_02535418);
    AssertEquals(0, GlobalVar_0253541C);
    AssertEquals(0, GlobalVar_02535420);
    AssertEquals(0, GlobalVar_02535424);

    fieldListForm.radHeiratsDatum.Checked := False;
    fieldListForm.radNameVorname.Checked := True;
    fieldListForm.FormClose(fieldListForm);
    AssertEquals(0, GlobalVar_025353E0);
    AssertEquals(0, GlobalVar_025353E4);
    AssertEquals(1, GlobalVar_025353E8);

    fieldListForm.radNameVorname.Checked := False;
    fieldListForm.FormClose(fieldListForm);
    AssertEquals(0, GlobalVar_025353E0);
    AssertEquals(0, GlobalVar_025353E4);
    AssertEquals(0, GlobalVar_025353E8);
  finally
    GlobalVar_025353E0 := previousFlags[1];
    GlobalVar_025353E4 := previousFlags[2];
    GlobalVar_025353E8 := previousFlags[3];
    GlobalVar_025353EC := previousFlags[4];
    GlobalVar_025353F0 := previousFlags[5];
    GlobalVar_025353F4 := previousFlags[6];
    GlobalVar_025353F8 := previousFlags[7];
    GlobalVar_025353FC := previousFlags[8];
    GlobalVar_02535400 := previousFlags[9];
    GlobalVar_02535404 := previousFlags[10];
    GlobalVar_02535408 := previousFlags[11];
    GlobalVar_0253540C := previousFlags[12];
    GlobalVar_02535410 := previousFlags[13];
    GlobalVar_02535414 := previousFlags[14];
    GlobalVar_02535418 := previousFlags[15];
    GlobalVar_0253541C := previousFlags[16];
    GlobalVar_02535420 := previousFlags[17];
    GlobalVar_02535424 := previousFlags[18];
    GlobalVar_0061E0CC := previousFieldList;
    GlobalVar_0061E0D0 := previousFarmNameList;
    fieldListForm.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52FieldListFormClose);

end.
