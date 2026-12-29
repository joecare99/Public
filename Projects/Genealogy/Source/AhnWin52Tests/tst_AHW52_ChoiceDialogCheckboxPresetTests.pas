unit tst_AHW52_ChoiceDialogCheckboxPresetTests;

{$mode objfpc}{$H+}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry, Forms, AHNFokoFeldauswahl;

type
  TTestAHW52ChoiceDialogCheckboxPresets = class(TTestCase)
  private
    FCloseEventCount: Integer;
    FHideEventCount: Integer;
    procedure MakeTestFormInvisible(form: TCustomForm);
    procedure RecordFormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure RecordFormHide(Sender: TObject);
    procedure SetCheckBoxes(dialog: TForm31; checked: Boolean);
    procedure AssertMarkAllPreset(dialog: TForm31);
    procedure AssertClearAllPreset(dialog: TForm31);
  published
    procedure TestStreamsReferenceControls;
    procedure TestMarkAllFollowsReferencePreset;
    procedure TestClearAllFollowsReferencePreset;
    procedure TestFinishHandlerHidesDialog;
    procedure TestCancelHandlerClosesDialog;
  end;

implementation

uses
  Controls, StdCtrls, SysUtils;

procedure TTestAHW52ChoiceDialogCheckboxPresets.MakeTestFormInvisible(
  form: TCustomForm);
begin
  form.AlphaBlend := True;
  form.AlphaBlendValue := 0;
  form.ShowInTaskBar := stNever;
end;

procedure TTestAHW52ChoiceDialogCheckboxPresets.SetCheckBoxes(dialog: TForm31;
  checked: Boolean);
begin
  dialog.chkIDs.Checked := checked;
  dialog.chkQuellen.Checked := checked;
  dialog.chkTexte.Checked := checked;
  dialog.chkBeruf.Checked := checked;
  dialog.chkBekenntnis.Checked := checked;
  dialog.chkTodesursachen.Checked := checked;
  dialog.chkAlphabetischeListe.Checked := checked;
  dialog.chkAhnenschwundber252cks.Checked := checked;
  dialog.chkAllemarkieren.Checked := checked;
  dialog.chkAllel246schen.Checked := checked;
  dialog.chkNichtehelNachkommen.Checked := checked;
  dialog.chkHausname.Checked := checked;
  dialog.chkTaufpaten.Checked := checked;
  dialog.chkTrauzeugen.Checked := checked;
  dialog.chkLebensorte.Checked := checked;
  dialog.chkB252rgerorte.Checked := checked;
end;

procedure TTestAHW52ChoiceDialogCheckboxPresets.RecordFormClose(
  Sender: TObject; var CloseAction: TCloseAction);
begin
  Inc(FCloseEventCount);
  CloseAction := caHide;
end;

procedure TTestAHW52ChoiceDialogCheckboxPresets.RecordFormHide(Sender: TObject);
begin
  Inc(FHideEventCount);
end;

procedure TTestAHW52ChoiceDialogCheckboxPresets.AssertMarkAllPreset(
  dialog: TForm31);
var
  checkBoxes: array[0..15] of TCheckBox;
  index: Integer;
begin
  checkBoxes[0] := dialog.chkIDs;
  checkBoxes[1] := dialog.chkQuellen;
  checkBoxes[2] := dialog.chkTexte;
  checkBoxes[3] := dialog.chkBeruf;
  checkBoxes[4] := dialog.chkBekenntnis;
  checkBoxes[5] := dialog.chkTodesursachen;
  checkBoxes[6] := dialog.chkAlphabetischeListe;
  checkBoxes[7] := dialog.chkAhnenschwundber252cks;
  checkBoxes[8] := dialog.chkAllemarkieren;
  checkBoxes[9] := dialog.chkAllel246schen;
  checkBoxes[10] := dialog.chkNichtehelNachkommen;
  checkBoxes[11] := dialog.chkHausname;
  checkBoxes[12] := dialog.chkTaufpaten;
  checkBoxes[13] := dialog.chkTrauzeugen;
  checkBoxes[14] := dialog.chkLebensorte;
  checkBoxes[15] := dialog.chkB252rgerorte;
  for index := Low(checkBoxes) to High(checkBoxes) do
    AssertTrue(Format('CheckBox%d has unexpected Checked state.', [index + 1]),
      checkBoxes[index].Checked = (index <> 8));
end;

procedure TTestAHW52ChoiceDialogCheckboxPresets.AssertClearAllPreset(
  dialog: TForm31);
var
  checkBoxes: array[0..15] of TCheckBox;
  index: Integer;
begin
  checkBoxes[0] := dialog.chkIDs;
  checkBoxes[1] := dialog.chkQuellen;
  checkBoxes[2] := dialog.chkTexte;
  checkBoxes[3] := dialog.chkBeruf;
  checkBoxes[4] := dialog.chkBekenntnis;
  checkBoxes[5] := dialog.chkTodesursachen;
  checkBoxes[6] := dialog.chkAlphabetischeListe;
  checkBoxes[7] := dialog.chkAhnenschwundber252cks;
  checkBoxes[8] := dialog.chkAllemarkieren;
  checkBoxes[9] := dialog.chkAllel246schen;
  checkBoxes[10] := dialog.chkNichtehelNachkommen;
  checkBoxes[11] := dialog.chkHausname;
  checkBoxes[12] := dialog.chkTaufpaten;
  checkBoxes[13] := dialog.chkTrauzeugen;
  checkBoxes[14] := dialog.chkLebensorte;
  checkBoxes[15] := dialog.chkB252rgerorte;
  for index := Low(checkBoxes) to High(checkBoxes) do
    AssertTrue(Format('CheckBox%d has unexpected Checked state.', [index + 1]),
      checkBoxes[index].Checked = (index = 9));
end;

procedure TTestAHW52ChoiceDialogCheckboxPresets.TestStreamsReferenceControls;
const
  ReferenceNames: array[0..20] of string = (
    'bbtFertig', 'bbtWert2', 'panQuellen', 'chkQuellen', 'chkIDs',
    'chkTexte', 'chkBeruf', 'chkBekenntnis', 'chkTodesursachen',
    'chkHausname', 'chkTaufpaten', 'chkTrauzeugen', 'chkLebensorte',
    'chkB252rgerorte', 'panAlphabetischeListe', 'chkAlphabetischeListe',
    'chkAhnenschwundber252cks', 'chkNichtehelNachkommen',
    'panAllemarkieren', 'chkAllemarkieren', 'chkAllel246schen');
var
  Dialog: TForm31;
  Name: string;
begin
  Application.Initialize;
  Dialog := TForm31.Create(nil);
  try
    for Name in ReferenceNames do
      AssertNotNull(Name, Dialog.FindComponent(Name));
  finally
    Dialog.Free;
  end;
end;

procedure TTestAHW52ChoiceDialogCheckboxPresets.
  TestMarkAllFollowsReferencePreset;
var
  dialog: TForm31;
begin
  dialog := TForm31.Create(nil);
  try
    SetCheckBoxes(dialog, False);
    dialog.chkAllemarkierenClick(dialog.chkAllemarkieren);
    AssertMarkAllPreset(dialog);
  finally
    dialog.Free;
  end;
end;

procedure TTestAHW52ChoiceDialogCheckboxPresets.
  TestClearAllFollowsReferencePreset;
var
  dialog: TForm31;
begin
  dialog := TForm31.Create(nil);
  try
    SetCheckBoxes(dialog, True);
    dialog.chkAllel246schenClick(dialog.chkAllel246schen);
    AssertClearAllPreset(dialog);
  finally
    dialog.Free;
  end;
end;

procedure TTestAHW52ChoiceDialogCheckboxPresets.TestFinishHandlerHidesDialog;
var
  dialog: TForm31;
begin
  Application.Initialize;
  FHideEventCount := 0;
  dialog := TForm31.Create(nil);
  try
    MakeTestFormInvisible(dialog);
    dialog.OnHide := @RecordFormHide;
    dialog.Show;
    dialog.bbtFertigClick(dialog);

    AssertEquals('The dialog should receive one hide event.', 1,
      FHideEventCount);
    AssertFalse('The dialog should be hidden.', dialog.Visible);
  finally
    dialog.Free;
  end;
end;

procedure TTestAHW52ChoiceDialogCheckboxPresets.TestCancelHandlerClosesDialog;
var
  dialog: TForm31;
begin
  Application.Initialize;
  FCloseEventCount := 0;
  dialog := TForm31.Create(nil);
  try
    MakeTestFormInvisible(dialog);
    dialog.OnClose := @RecordFormClose;
    dialog.Show;
    dialog.bbtWert2Click(dialog);

    AssertEquals('The dialog should receive one close event.', 1,
      FCloseEventCount);
    AssertFalse('The close action should hide the dialog.', dialog.Visible);
  finally
    dialog.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52ChoiceDialogCheckboxPresets);

end.
