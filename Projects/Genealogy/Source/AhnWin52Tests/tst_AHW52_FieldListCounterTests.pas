unit tst_AHW52_FieldListCounterTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52FieldListCounters = class(TTestCase)
  published
    procedure TestIncrementPreservesStringsWhenCounterRemainsNonzero;
    procedure TestIncrementClearsStringsWhenCounterBecomesZero;
    procedure TestDecrement;
    procedure TestCancelSetsSentinelAndGlobalModalResult;
    procedure TestPrintButtonUsesGlobalModalTargetWhenListsAreSelected;
    procedure TestListBox3DoubleClickDeletesSelectedItemFromGlobalForm;
    procedure TestListBox1DoubleClickAddsSelectedItemToGlobalTargetList;
    procedure TestListBox2DoubleClickAddsSelectedItemToGlobalTargetList;
    procedure TestListBox4DoubleClickDeletesSelectedItemFromGlobalList;
    procedure TestListBox5DoubleClickAddsOneHofnameAndSelectsRadioMode;
    procedure TestButton2AddsSelectedFirstListItemToGlobalThirdList;
    procedure TestButton3AddsSelectedSecondListItemToGlobalFourthList;
    procedure TestButton4DeletesSelectedGlobalThirdListItem;
    procedure TestButton5DeletesSelectedGlobalFourthListItem;
    procedure TestButton6ClearsGlobalThirdList;
    procedure TestButton7ClearsGlobalFourthList;
    procedure TestRadioButton4ChecksFirstElevenFields;
    procedure TestRadioButton5ClearsFirstElevenFields;
    procedure TestHofnameListButtonAddsSelectedItemAndSetsRadioMode;
    procedure TestHofnameListButtonDeletesSelectionAndReenablesRadioModes;
    procedure TestHofnameListButtonClearsTargetAndReenablesRadioModes;
    procedure TestCheckBox17ClickUsesCheckBox17AsGate;
    procedure TestCheckBox18ClickUsesCheckBox17AsGate;
  end;

implementation

uses
  Controls, Forms, StdCtrls, SysUtils, AHNOFBParameter;

procedure TTestAHW52FieldListCounters.
  TestIncrementPreservesStringsWhenCounterRemainsNonzero;
var
  fieldListForm: TForm24;
begin
  fieldListForm := TForm24.CreateNew(nil);
  try
    GlobalVar_0061E0D4 := 3;
    GlobalVar_0061E0D0 := 'First synthetic field';
    GlobalVar_0061E0CC := 'Second synthetic field';

    fieldListForm._PROC_0055FA85(fieldListForm);

    AssertEquals(4, GlobalVar_0061E0D4);
    AssertEquals('First synthetic field', GlobalVar_0061E0D0);
    AssertEquals('Second synthetic field', GlobalVar_0061E0CC);
  finally
    GlobalVar_0061E0D4 := 0;
    GlobalVar_0061E0D0 := '';
    GlobalVar_0061E0CC := '';
    fieldListForm.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestIncrementClearsStringsWhenCounterBecomesZero;
var
  fieldListForm: TForm24;
begin
  fieldListForm := TForm24.CreateNew(nil);
  try
    GlobalVar_0061E0D4 := -1;
    GlobalVar_0061E0D0 := 'First synthetic field';
    GlobalVar_0061E0CC := 'Second synthetic field';

    fieldListForm._PROC_0055FA85(fieldListForm);

    AssertEquals(0, GlobalVar_0061E0D4);
    AssertEquals('', GlobalVar_0061E0D0);
    AssertEquals('', GlobalVar_0061E0CC);
  finally
    GlobalVar_0061E0D4 := 0;
    GlobalVar_0061E0D0 := '';
    GlobalVar_0061E0CC := '';
    fieldListForm.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.TestDecrement;
var
  fieldListForm: TForm24;
begin
  fieldListForm := TForm24.CreateNew(nil);
  try
    GlobalVar_0061E0D4 := 3;

    fieldListForm._PROC_0055FAC8(fieldListForm);

    AssertEquals(2, GlobalVar_0061E0D4);
  finally
    GlobalVar_0061E0D4 := 0;
    GlobalVar_0061E0D0 := '';
    GlobalVar_0061E0CC := '';
    fieldListForm.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestCancelSetsSentinelAndGlobalModalResult;
var
  fieldListForm: TForm24;
  globalDialog: TForm24;
  previousDialog: TForm24;
  previousSentinel: string;
begin
  fieldListForm := TForm24.CreateNew(nil);
  globalDialog := nil;
  previousDialog := AHNOFBParameter.Form24;
  previousSentinel := GlobalVar_02535B50;
  try
    globalDialog := TForm24.CreateNew(nil);
    AHNOFBParameter.Form24 := globalDialog;
    GlobalVar_02535B50 := 'previous value';

    fieldListForm.sbtAbbruchClick(fieldListForm);

    AssertEquals('butt8', GlobalVar_02535B50);
    AssertEquals(mrCancel, globalDialog.ModalResult);
    AssertEquals(mrNone, fieldListForm.ModalResult);
  finally
    GlobalVar_02535B50 := previousSentinel;
    AHNOFBParameter.Form24 := previousDialog;
    globalDialog.Free;
    fieldListForm.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestPrintButtonUsesGlobalModalTargetWhenListsAreSelected;
var
  receiver: TForm24;
  target: TForm24;
  previousForm: TForm24;
  previousSentinel: string;
begin
  receiver := TForm24.CreateNew(nil);
  target := TForm24.CreateNew(nil);
  previousForm := AHNOFBParameter.Form24;
  previousSentinel := GlobalVar_02535B50;
  try
    receiver.lstWert3 := TListBox.Create(receiver);
    receiver.lstWert4 := TListBox.Create(receiver);
    receiver.lstWert6 := TListBox.Create(receiver);
    receiver.lstWert6.Items.Add('Selected synthetic farm name');
    target.ModalResult := mrNone;
    AHNOFBParameter.Form24 := target;
    GlobalVar_02535B50 := '';

    receiver.sbtOFBDruckClick(nil);

    AssertEquals('butt1', GlobalVar_02535B50);
    AssertEquals(mrCancel, target.ModalResult);
    AssertEquals(mrNone, receiver.ModalResult);
  finally
    AHNOFBParameter.Form24 := previousForm;
    GlobalVar_02535B50 := previousSentinel;
    receiver.Free;
    target.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestListBox3DoubleClickDeletesSelectedItemFromGlobalForm;
var
  receiver: TForm24;
  target: TForm24;
  previousForm: TForm24;
begin
  receiver := TForm24.CreateNew(nil);
  target := TForm24.CreateNew(nil);
  previousForm := AHNOFBParameter.Form24;
  try
    receiver.lstWert3 := TListBox.Create(receiver);
    target.lstWert3 := TListBox.Create(target);
    target.lstWert3.Items.Add('First retained field');
    target.lstWert3.Items.Add('Selected field');
    target.lstWert3.Items.Add('Last retained field');
    target.lstWert3.ItemIndex := 1;
    AHNOFBParameter.Form24 := target;

    receiver.lstWert3DblClick(receiver.lstWert3);

    AssertEquals('The selected field should be removed from global Form24.',
      2, target.lstWert3.Items.Count);
    AssertEquals('The earlier item should be retained.',
      'First retained field', target.lstWert3.Items[0]);
    AssertEquals('The later item should be retained.',
      'Last retained field', target.lstWert3.Items[1]);
    AssertEquals('The receiver list should not be modified.',
      0, receiver.lstWert3.Items.Count);
  finally
    AHNOFBParameter.Form24 := previousForm;
    receiver.Free;
    target.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestListBox1DoubleClickAddsSelectedItemToGlobalTargetList;
var
  receiver: TForm24;
  target: TForm24;
  previousForm: TForm24;
begin
  receiver := TForm24.CreateNew(nil);
  target := TForm24.CreateNew(nil);
  previousForm := AHNOFBParameter.Form24;
  try
    receiver.lstWert1 := TListBox.Create(receiver);
    receiver.lstWert3 := TListBox.Create(receiver);
    target.lstWert1 := TListBox.Create(target);
    target.lstWert3 := TListBox.Create(target);
    target.lstWert1.Items.Add('Unselected field');
    target.lstWert1.Items.Add('Selected field');
    target.lstWert1.ItemIndex := 1;
    target.lstWert3.Items.Add('Existing target field');
    AHNOFBParameter.Form24 := target;

    receiver.lstWert1DblClick(receiver.lstWert1);

    AssertEquals(2, target.lstWert3.Items.Count);
    AssertEquals('Existing target field', target.lstWert3.Items[0]);
    AssertEquals('Selected field', target.lstWert3.Items[1]);
    AssertEquals(2, target.lstWert1.Items.Count);
    AssertEquals(0, receiver.lstWert3.Items.Count);
  finally
    AHNOFBParameter.Form24 := previousForm;
    receiver.Free;
    target.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestListBox2DoubleClickAddsSelectedItemToGlobalTargetList;
var
  receiver: TForm24;
  target: TForm24;
  previousForm: TForm24;
begin
  receiver := TForm24.CreateNew(nil);
  target := TForm24.CreateNew(nil);
  previousForm := AHNOFBParameter.Form24;
  try
    receiver.lstWert2 := TListBox.Create(receiver);
    receiver.lstWert4 := TListBox.Create(receiver);
    target.lstWert2 := TListBox.Create(target);
    target.lstWert4 := TListBox.Create(target);
    target.lstWert2.Items.Add('Unselected profession');
    target.lstWert2.Items.Add('Selected profession');
    target.lstWert2.ItemIndex := 1;
    target.lstWert4.Items.Add('Existing target profession');
    AHNOFBParameter.Form24 := target;

    receiver.lstWert2DblClick(receiver.lstWert2);

    AssertEquals(2, target.lstWert4.Items.Count);
    AssertEquals('Existing target profession', target.lstWert4.Items[0]);
    AssertEquals('Selected profession', target.lstWert4.Items[1]);
    AssertEquals(2, target.lstWert2.Items.Count);
    AssertEquals(0, receiver.lstWert4.Items.Count);
  finally
    AHNOFBParameter.Form24 := previousForm;
    receiver.Free;
    target.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestListBox4DoubleClickDeletesSelectedItemFromGlobalList;
var
  receiver: TForm24;
  target: TForm24;
  previousForm: TForm24;
begin
  receiver := TForm24.CreateNew(nil);
  target := TForm24.CreateNew(nil);
  previousForm := AHNOFBParameter.Form24;
  try
    receiver.lstWert6 := TListBox.Create(receiver);
    receiver.lstWert6.Items.Add('Receiver-only item');
    target.lstWert4 := TListBox.Create(target);
    target.lstWert4.Items.Add('First retained profession');
    target.lstWert4.Items.Add('Selected profession');
    target.lstWert4.Items.Add('Last retained profession');
    target.lstWert4.ItemIndex := 1;
    AHNOFBParameter.Form24 := target;

    receiver.lstWert4DblClick(receiver.lstWert6);

    AssertEquals(2, target.lstWert4.Items.Count);
    AssertEquals('First retained profession', target.lstWert4.Items[0]);
    AssertEquals('Last retained profession', target.lstWert4.Items[1]);
    AssertEquals(1, receiver.lstWert6.Items.Count);
    AssertEquals('Receiver-only item', receiver.lstWert6.Items[0]);
  finally
    AHNOFBParameter.Form24 := previousForm;
    receiver.Free;
    target.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestListBox5DoubleClickAddsOneHofnameAndSelectsRadioMode;
var
  receiver: TForm24;
  target: TForm24;
  previousForm: TForm24;
begin
  receiver := TForm24.CreateNew(nil);
  target := TForm24.CreateNew(nil);
  previousForm := AHNOFBParameter.Form24;
  try
    receiver.radGeburtsDatum := TRadioButton.Create(receiver);
    receiver.radHeiratsDatum := TRadioButton.Create(receiver);
    receiver.radNameVorname := TRadioButton.Create(receiver);
    receiver.radGeburtsDatum.Enabled := True;
    receiver.radHeiratsDatum.Checked := False;
    receiver.radNameVorname.Enabled := True;
    receiver.lstWert5 := TListBox.Create(receiver);
    receiver.lstWert6 := TListBox.Create(receiver);

    target.lstWert5 := TListBox.Create(target);
    target.lstWert6 := TListBox.Create(target);
    target.lstWert5.Items.Add('Selected synthetic Hofname');
    target.lstWert5.ItemIndex := 0;
    AHNOFBParameter.Form24 := target;

    receiver.lstWert5DblClick(receiver.lstWert5);

    AssertEquals(1, target.lstWert6.Items.Count);
    AssertEquals('Selected synthetic Hofname', target.lstWert6.Items[0]);
    AssertEquals(1, target.lstWert5.Items.Count);
    AssertFalse(receiver.radGeburtsDatum.Enabled);
    AssertTrue(receiver.radHeiratsDatum.Checked);
    AssertFalse(receiver.radNameVorname.Enabled);
    AssertEquals(0, receiver.lstWert6.Items.Count);
  finally
    AHNOFBParameter.Form24 := previousForm;
    receiver.Free;
    target.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestHofnameListButtonAddsSelectedItemAndSetsRadioMode;
var
  receiver: TForm24;
  target: TForm24;
  previousForm: TForm24;
begin
  receiver := TForm24.CreateNew(nil);
  target := TForm24.CreateNew(nil);
  previousForm := AHNOFBParameter.Form24;
  try
    receiver.radGeburtsDatum := TRadioButton.Create(receiver);
    receiver.radHeiratsDatum := TRadioButton.Create(receiver);
    receiver.radNameVorname := TRadioButton.Create(receiver);
    receiver.lstWert5 := TListBox.Create(receiver);
    receiver.lstWert6 := TListBox.Create(receiver);
    target.lstWert5 := TListBox.Create(target);
    target.lstWert6 := TListBox.Create(target);
    target.lstWert5.Items.Add('Selected button Hofname');
    target.lstWert5.ItemIndex := 0;
    AHNOFBParameter.Form24 := target;

    receiver.btnWert1Click(nil);

    AssertEquals(1, target.lstWert6.Items.Count);
    AssertEquals('Selected button Hofname', target.lstWert6.Items[0]);
    AssertEquals(1, target.lstWert5.Items.Count);
    AssertFalse(receiver.radGeburtsDatum.Enabled);
    AssertTrue(receiver.radHeiratsDatum.Checked);
    AssertFalse(receiver.radNameVorname.Enabled);
    AssertEquals(0, receiver.lstWert6.Items.Count);
  finally
    AHNOFBParameter.Form24 := previousForm;
    receiver.Free;
    target.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestHofnameListButtonDeletesSelectionAndReenablesRadioModes;
var
  receiver: TForm24;
  target: TForm24;
  previousForm: TForm24;
begin
  receiver := TForm24.CreateNew(nil);
  target := TForm24.CreateNew(nil);
  previousForm := AHNOFBParameter.Form24;
  try
    receiver.radGeburtsDatum := TRadioButton.Create(receiver);
    receiver.radNameVorname := TRadioButton.Create(receiver);
    receiver.radGeburtsDatum.Enabled := False;
    receiver.radNameVorname.Enabled := False;
    target.lstWert6 := TListBox.Create(target);
    target.lstWert6.Items.Add('Selected synthetic Hofname');
    target.lstWert6.ItemIndex := 0;
    AHNOFBParameter.Form24 := target;

    receiver.btnWert8Click(nil);

    AssertEquals(0, target.lstWert6.Items.Count);
    AssertTrue(receiver.radGeburtsDatum.Enabled);
    AssertTrue(receiver.radNameVorname.Enabled);

    target.lstWert6.Items.Add('Retained synthetic Hofname');
    target.lstWert6.Items.Add('Selected synthetic Hofname');
    target.lstWert6.ItemIndex := 1;
    receiver.radGeburtsDatum.Enabled := False;
    receiver.radNameVorname.Enabled := False;

    receiver.btnWert8Click(nil);

    AssertEquals(1, target.lstWert6.Items.Count);
    AssertEquals('Retained synthetic Hofname', target.lstWert6.Items[0]);
    AssertFalse(receiver.radGeburtsDatum.Enabled);
    AssertFalse(receiver.radNameVorname.Enabled);
  finally
    AHNOFBParameter.Form24 := previousForm;
    receiver.Free;
    target.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestHofnameListButtonClearsTargetAndReenablesRadioModes;
var
  receiver: TForm24;
  target: TForm24;
  previousForm: TForm24;
begin
  receiver := TForm24.CreateNew(nil);
  target := TForm24.CreateNew(nil);
  previousForm := AHNOFBParameter.Form24;
  try
    receiver.radGeburtsDatum := TRadioButton.Create(receiver);
    receiver.radNameVorname := TRadioButton.Create(receiver);
    receiver.radGeburtsDatum.Enabled := False;
    receiver.radNameVorname.Enabled := False;
    target.lstWert6 := TListBox.Create(target);
    target.lstWert6.Items.Add('First synthetic Hofname');
    target.lstWert6.Items.Add('Second synthetic Hofname');
    AHNOFBParameter.Form24 := target;

    receiver.btnWert10Click(nil);

    AssertEquals(0, target.lstWert6.Items.Count);
    AssertTrue(receiver.radGeburtsDatum.Enabled);
    AssertTrue(receiver.radNameVorname.Enabled);
  finally
    AHNOFBParameter.Form24 := previousForm;
    receiver.Free;
    target.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestButton2AddsSelectedFirstListItemToGlobalThirdList;
var
  receiver: TForm24;
  target: TForm24;
  previousForm: TForm24;
begin
  receiver := TForm24.CreateNew(nil);
  target := TForm24.CreateNew(nil);
  previousForm := AHNOFBParameter.Form24;
  try
    receiver.lstWert3 := TListBox.Create(receiver);
    receiver.lstWert3.Items.Add('Receiver-only target');
    target.lstWert1 := TListBox.Create(target);
    target.lstWert3 := TListBox.Create(target);
    target.lstWert1.Items.Add('Unselected first-list item');
    target.lstWert1.Items.Add('Selected first-list item');
    target.lstWert1.ItemIndex := 1;
    target.lstWert3.Items.Add('Existing third-list item');
    AHNOFBParameter.Form24 := target;

    receiver.btnWert2Click(nil);

    AssertEquals(2, target.lstWert3.Items.Count);
    AssertEquals('Existing third-list item', target.lstWert3.Items[0]);
    AssertEquals('Selected first-list item', target.lstWert3.Items[1]);
    AssertEquals(2, target.lstWert1.Items.Count);
    AssertEquals(1, receiver.lstWert3.Items.Count);
    AssertEquals('Receiver-only target', receiver.lstWert3.Items[0]);
  finally
    AHNOFBParameter.Form24 := previousForm;
    receiver.Free;
    target.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestButton3AddsSelectedSecondListItemToGlobalFourthList;
var
  receiver: TForm24;
  target: TForm24;
  previousForm: TForm24;
begin
  receiver := TForm24.CreateNew(nil);
  target := TForm24.CreateNew(nil);
  previousForm := AHNOFBParameter.Form24;
  try
    receiver.lstWert4 := TListBox.Create(receiver);
    receiver.lstWert4.Items.Add('Receiver-only profession');
    target.lstWert2 := TListBox.Create(target);
    target.lstWert4 := TListBox.Create(target);
    target.lstWert2.Items.Add('Unselected second-list item');
    target.lstWert2.Items.Add('Selected second-list item');
    target.lstWert2.ItemIndex := 1;
    target.lstWert4.Items.Add('Existing fourth-list item');
    AHNOFBParameter.Form24 := target;

    receiver.btnWert3Click(nil);

    AssertEquals(2, target.lstWert4.Items.Count);
    AssertEquals('Existing fourth-list item', target.lstWert4.Items[0]);
    AssertEquals('Selected second-list item', target.lstWert4.Items[1]);
    AssertEquals(2, target.lstWert2.Items.Count);
    AssertEquals(1, receiver.lstWert4.Items.Count);
    AssertEquals('Receiver-only profession', receiver.lstWert4.Items[0]);
  finally
    AHNOFBParameter.Form24 := previousForm;
    receiver.Free;
    target.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestButton4DeletesSelectedGlobalThirdListItem;
var
  receiver: TForm24;
  target: TForm24;
  previousForm: TForm24;
begin
  receiver := TForm24.CreateNew(nil);
  target := TForm24.CreateNew(nil);
  previousForm := AHNOFBParameter.Form24;
  try
    receiver.lstWert3 := TListBox.Create(receiver);
    receiver.lstWert3.Items.Add('Receiver-only item');
    target.lstWert3 := TListBox.Create(target);
    target.lstWert3.Items.Add('Retained third-list item');
    target.lstWert3.Items.Add('Selected third-list item');
    target.lstWert3.ItemIndex := 1;
    AHNOFBParameter.Form24 := target;

    receiver.btnWert4Click(nil);

    AssertEquals(1, target.lstWert3.Items.Count);
    AssertEquals('Retained third-list item', target.lstWert3.Items[0]);
    AssertEquals('Receiver-only item', receiver.lstWert3.Items[0]);
  finally
    AHNOFBParameter.Form24 := previousForm;
    receiver.Free;
    target.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestButton5DeletesSelectedGlobalFourthListItem;
var
  receiver: TForm24;
  target: TForm24;
  previousForm: TForm24;
begin
  receiver := TForm24.CreateNew(nil);
  target := TForm24.CreateNew(nil);
  previousForm := AHNOFBParameter.Form24;
  try
    receiver.lstWert4 := TListBox.Create(receiver);
    receiver.lstWert4.Items.Add('Receiver-only item');
    target.lstWert4 := TListBox.Create(target);
    target.lstWert4.Items.Add('Retained fourth-list item');
    target.lstWert4.Items.Add('Selected fourth-list item');
    target.lstWert4.ItemIndex := 1;
    AHNOFBParameter.Form24 := target;

    receiver.btnWert5Click(nil);

    AssertEquals(1, target.lstWert4.Items.Count);
    AssertEquals('Retained fourth-list item', target.lstWert4.Items[0]);
    AssertEquals('Receiver-only item', receiver.lstWert4.Items[0]);
  finally
    AHNOFBParameter.Form24 := previousForm;
    receiver.Free;
    target.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestButton6ClearsGlobalThirdList;
var
  receiver: TForm24;
  target: TForm24;
  previousForm: TForm24;
begin
  receiver := TForm24.CreateNew(nil);
  target := TForm24.CreateNew(nil);
  previousForm := AHNOFBParameter.Form24;
  try
    receiver.lstWert3 := TListBox.Create(receiver);
    receiver.lstWert3.Items.Add('Receiver-only item');
    target.lstWert3 := TListBox.Create(target);
    target.lstWert3.Items.Add('First third-list item');
    target.lstWert3.Items.Add('Second third-list item');
    AHNOFBParameter.Form24 := target;

    receiver.btnWert6Click(nil);

    AssertEquals(0, target.lstWert3.Items.Count);
    AssertEquals(1, receiver.lstWert3.Items.Count);
    AssertEquals('Receiver-only item', receiver.lstWert3.Items[0]);
  finally
    AHNOFBParameter.Form24 := previousForm;
    receiver.Free;
    target.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestButton7ClearsGlobalFourthList;
var
  receiver: TForm24;
  target: TForm24;
  previousForm: TForm24;
begin
  receiver := TForm24.CreateNew(nil);
  target := TForm24.CreateNew(nil);
  previousForm := AHNOFBParameter.Form24;
  try
    receiver.lstWert4 := TListBox.Create(receiver);
    receiver.lstWert4.Items.Add('Receiver-only item');
    target.lstWert4 := TListBox.Create(target);
    target.lstWert4.Items.Add('First fourth-list item');
    target.lstWert4.Items.Add('Second fourth-list item');
    AHNOFBParameter.Form24 := target;

    receiver.btnWert7Click(nil);

    AssertEquals(0, target.lstWert4.Items.Count);
    AssertEquals(1, receiver.lstWert4.Items.Count);
    AssertEquals('Receiver-only item', receiver.lstWert4.Items[0]);
  finally
    AHNOFBParameter.Form24 := previousForm;
    receiver.Free;
    target.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestRadioButton4ChecksFirstElevenFields;
var
  fieldListForm: TForm24;
  checkBoxes: array[1..11] of TCheckBox;
  index: Integer;
begin
  fieldListForm := TForm24.Create(nil);
  try
    fieldListForm.chkAuchEinzelpersonen := TCheckBox.Create(fieldListForm);
    fieldListForm.chkNichtehelKinder := TCheckBox.Create(fieldListForm);
    fieldListForm.chkDatensatzNr := TCheckBox.Create(fieldListForm);
    fieldListForm.chkAlter := TCheckBox.Create(fieldListForm);
    fieldListForm.chkBeruf := TCheckBox.Create(fieldListForm);
    fieldListForm.chkText := TCheckBox.Create(fieldListForm);
    fieldListForm.chkTodesursache := TCheckBox.Create(fieldListForm);
    fieldListForm.chkTrauzeugen := TCheckBox.Create(fieldListForm);
    fieldListForm.chkTaufpaten := TCheckBox.Create(fieldListForm);
    fieldListForm.chkBekenntnis := TCheckBox.Create(fieldListForm);
    fieldListForm.chkAndSchreibw := TCheckBox.Create(fieldListForm);
    checkBoxes[1] := fieldListForm.chkAuchEinzelpersonen;
    checkBoxes[2] := fieldListForm.chkNichtehelKinder;
    checkBoxes[3] := fieldListForm.chkDatensatzNr;
    checkBoxes[4] := fieldListForm.chkAlter;
    checkBoxes[5] := fieldListForm.chkBeruf;
    checkBoxes[6] := fieldListForm.chkText;
    checkBoxes[7] := fieldListForm.chkTodesursache;
    checkBoxes[8] := fieldListForm.chkTrauzeugen;
    checkBoxes[9] := fieldListForm.chkTaufpaten;
    checkBoxes[10] := fieldListForm.chkBekenntnis;
    checkBoxes[11] := fieldListForm.chkAndSchreibw;
    for index := Low(checkBoxes) to High(checkBoxes) do
      checkBoxes[index].Checked := False;

    fieldListForm.radAllemarkierenClick(fieldListForm);

    for index := Low(checkBoxes) to High(checkBoxes) do
      AssertTrue('Checkbox ' + IntToStr(index) + ' should be checked',
        checkBoxes[index].Checked);
  finally
    fieldListForm.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestRadioButton5ClearsFirstElevenFields;
var
  fieldListForm: TForm24;
  checkBoxes: array[1..11] of TCheckBox;
  index: Integer;
begin
  fieldListForm := TForm24.Create(nil);
  try
    fieldListForm.chkAuchEinzelpersonen := TCheckBox.Create(fieldListForm);
    fieldListForm.chkNichtehelKinder := TCheckBox.Create(fieldListForm);
    fieldListForm.chkDatensatzNr := TCheckBox.Create(fieldListForm);
    fieldListForm.chkAlter := TCheckBox.Create(fieldListForm);
    fieldListForm.chkBeruf := TCheckBox.Create(fieldListForm);
    fieldListForm.chkText := TCheckBox.Create(fieldListForm);
    fieldListForm.chkTodesursache := TCheckBox.Create(fieldListForm);
    fieldListForm.chkTrauzeugen := TCheckBox.Create(fieldListForm);
    fieldListForm.chkTaufpaten := TCheckBox.Create(fieldListForm);
    fieldListForm.chkBekenntnis := TCheckBox.Create(fieldListForm);
    fieldListForm.chkAndSchreibw := TCheckBox.Create(fieldListForm);
    checkBoxes[1] := fieldListForm.chkAuchEinzelpersonen;
    checkBoxes[2] := fieldListForm.chkNichtehelKinder;
    checkBoxes[3] := fieldListForm.chkDatensatzNr;
    checkBoxes[4] := fieldListForm.chkAlter;
    checkBoxes[5] := fieldListForm.chkBeruf;
    checkBoxes[6] := fieldListForm.chkText;
    checkBoxes[7] := fieldListForm.chkTodesursache;
    checkBoxes[8] := fieldListForm.chkTrauzeugen;
    checkBoxes[9] := fieldListForm.chkTaufpaten;
    checkBoxes[10] := fieldListForm.chkBekenntnis;
    checkBoxes[11] := fieldListForm.chkAndSchreibw;
    for index := Low(checkBoxes) to High(checkBoxes) do
      checkBoxes[index].Checked := True;

    fieldListForm.radMarkierungenentfernenClick(fieldListForm);

    for index := Low(checkBoxes) to High(checkBoxes) do
      AssertFalse('Checkbox ' + IntToStr(index) + ' should be clear',
        checkBoxes[index].Checked);
  finally
    fieldListForm.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestCheckBox17ClickUsesCheckBox17AsGate;
var
  fieldListForm: TForm24;
begin
  fieldListForm := TForm24.CreateNew(nil);
  try
    fieldListForm.chkMitVornamen := TCheckBox.Create(fieldListForm);
    fieldListForm.chkMitGebJahr := TCheckBox.Create(fieldListForm);

    fieldListForm.chkMitVornamen.Checked := False;
    fieldListForm.chkMitGebJahr.Checked := True;
    fieldListForm.chkMitVornamenClick(fieldListForm.chkMitVornamen);
    AssertFalse(fieldListForm.chkMitGebJahr.Checked);

    fieldListForm.chkMitVornamen.Checked := True;
    fieldListForm.chkMitGebJahr.Checked := True;
    fieldListForm.chkMitVornamenClick(fieldListForm.chkMitVornamen);
    AssertTrue(fieldListForm.chkMitGebJahr.Checked);
  finally
    fieldListForm.Free;
  end;
end;

procedure TTestAHW52FieldListCounters.
  TestCheckBox18ClickUsesCheckBox17AsGate;
var
  fieldListForm: TForm24;
begin
  fieldListForm := TForm24.CreateNew(nil);
  try
    fieldListForm.chkMitVornamen := TCheckBox.Create(fieldListForm);
    fieldListForm.chkMitGebJahr := TCheckBox.Create(fieldListForm);

    fieldListForm.chkMitVornamen.Checked := False;
    fieldListForm.chkMitGebJahr.Checked := True;
    fieldListForm.chkMitGebJahrClick(fieldListForm.chkMitGebJahr);
    AssertFalse(fieldListForm.chkMitGebJahr.Checked);

    fieldListForm.chkMitVornamen.Checked := True;
    fieldListForm.chkMitGebJahr.Checked := True;
    fieldListForm.chkMitGebJahrClick(fieldListForm.chkMitGebJahr);
    AssertTrue(fieldListForm.chkMitGebJahr.Checked);
  finally
    fieldListForm.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52FieldListCounters);

end.
