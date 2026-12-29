unit tst_AHW52_Unit24RadioPresetTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52Unit24RadioPresets = class(TTestCase)
  published
    procedure TestRadioButton4ChecksAllElevenPresetCheckboxes;
    procedure TestRadioButton5UnchecksAllElevenPresetCheckboxes;
    procedure TestPresetsLeaveOtherCheckboxesUnchanged;
    procedure TestCheckBox17ClickClearsCheckBox18OnlyWhenUnchecked;
    procedure TestCheckBox18ClickClearsCheckBox18OnlyWhenCheckBox17IsUnchecked;
  end;

implementation

uses
  Classes, Controls, Forms, StdCtrls, SysUtils, AHNOFBParameter;

function CreatePresetForm: TForm24;
begin
  Application.Initialize;
  Result := TForm24.Create(nil);
  if Result.FindComponent('chkUID') = nil then
    raise Exception.Create('chkUID is not streamed from the LFM.');
  if Result.FindComponent('chkLetzteAenderung') = nil then
    raise Exception.Create('chkLetzteAenderung is not streamed from the LFM.');
end;

procedure AssertPresetValues(TestCase: TTestCase;
  Form: TForm24; Expected: Boolean);
begin
  TestCase.AssertEquals(Expected, Form.chkAuchEinzelpersonen.Checked);
  TestCase.AssertEquals(Expected, Form.chkNichtehelKinder.Checked);
  TestCase.AssertEquals(Expected, Form.chkDatensatzNr.Checked);
  TestCase.AssertEquals(Expected, Form.chkAlter.Checked);
  TestCase.AssertEquals(Expected, Form.chkBeruf.Checked);
  TestCase.AssertEquals(Expected, Form.chkText.Checked);
  TestCase.AssertEquals(Expected, Form.chkTodesursache.Checked);
  TestCase.AssertEquals(Expected, Form.chkTrauzeugen.Checked);
  TestCase.AssertEquals(Expected, Form.chkTaufpaten.Checked);
  TestCase.AssertEquals(Expected, Form.chkBekenntnis.Checked);
  TestCase.AssertEquals(Expected, Form.chkAndSchreibw.Checked);
  TestCase.AssertEquals(Expected, Form.chkUID.Checked);
  TestCase.AssertEquals(Expected, Form.chkLetzteAenderung.Checked);
end;

procedure TTestAHW52Unit24RadioPresets.
  TestRadioButton4ChecksAllElevenPresetCheckboxes;
var
  Form: TForm24;
begin
  Form := CreatePresetForm;
  try
    Form.radAllemarkierenClick(nil);
    AssertPresetValues(Self, Form, True);
  finally
    Form.Free;
  end;
end;

procedure TTestAHW52Unit24RadioPresets.
  TestRadioButton5UnchecksAllElevenPresetCheckboxes;
var
  Form: TForm24;
begin
  Form := CreatePresetForm;
  try
    Form.chkAuchEinzelpersonen.Checked := True;
    Form.chkNichtehelKinder.Checked := True;
    Form.chkDatensatzNr.Checked := True;
    Form.chkAlter.Checked := True;
    Form.chkBeruf.Checked := True;
    Form.chkText.Checked := True;
    Form.chkTodesursache.Checked := True;
    Form.chkTrauzeugen.Checked := True;
    Form.chkTaufpaten.Checked := True;
    Form.chkBekenntnis.Checked := True;
    Form.chkAndSchreibw.Checked := True;
    Form.chkUID.Checked := True;
    Form.chkLetzteAenderung.Checked := True;

    Form.radMarkierungenentfernenClick(nil);
    AssertPresetValues(Self, Form, False);
  finally
    Form.Free;
  end;
end;

procedure TTestAHW52Unit24RadioPresets.
  TestPresetsLeaveOtherCheckboxesUnchanged;
var
  Form: TForm24;
begin
  Form := CreatePresetForm;
  try
    Form.chkKindertabellarisch.Checked := True;
    Form.chkOrteabk252rzen.Checked := True;
    Form.chkMitVornamen.Checked := True;
    Form.chkMitGebJahr.Checked := True;

    Form.radAllemarkierenClick(nil);
    AssertTrue('The preset does not alter chkKindertabellarisch.',
      Form.chkKindertabellarisch.Checked);
    AssertTrue('The preset does not alter chkOrteabk252rzen.',
      Form.chkOrteabk252rzen.Checked);
    AssertTrue('The preset does not alter chkMitVornamen.',
      Form.chkMitVornamen.Checked);
    AssertTrue('The preset does not alter chkMitGebJahr.',
      Form.chkMitGebJahr.Checked);

    Form.radMarkierungenentfernenClick(nil);
    AssertTrue('The second preset does not alter chkKindertabellarisch.',
      Form.chkKindertabellarisch.Checked);
    AssertTrue('The second preset does not alter chkOrteabk252rzen.',
      Form.chkOrteabk252rzen.Checked);
    AssertTrue('The second preset does not alter chkMitVornamen.',
      Form.chkMitVornamen.Checked);
    AssertTrue('The second preset does not alter chkMitGebJahr.',
      Form.chkMitGebJahr.Checked);
  finally
    Form.Free;
  end;
end;

procedure TTestAHW52Unit24RadioPresets.
  TestCheckBox17ClickClearsCheckBox18OnlyWhenUnchecked;
var
  Form: TForm24;
begin
  Form := CreatePresetForm;
  try
    Form.chkMitVornamen.Checked := True;
    Form.chkMitGebJahr.Checked := True;
    Form.chkKindertabellarisch.Checked := True;
    Form.chkOrteabk252rzen.Checked := False;

    Form.chkMitVornamenClick(nil);
    AssertTrue('With chkMitVornamen enabled, chkMitGebJahr remains unchanged.',
      Form.chkMitGebJahr.Checked);
    AssertTrue('The handler leaves unrelated checked state intact.',
      Form.chkKindertabellarisch.Checked);
    AssertFalse('The handler leaves unrelated unchecked state intact.',
      Form.chkOrteabk252rzen.Checked);

    Form.chkMitVornamen.Checked := False;
    Form.chkMitVornamenClick(nil);
    AssertFalse('With chkMitVornamen disabled, chkMitGebJahr is cleared.',
      Form.chkMitGebJahr.Checked);
  finally
    Form.Free;
  end;
end;

procedure TTestAHW52Unit24RadioPresets.
  TestCheckBox18ClickClearsCheckBox18OnlyWhenCheckBox17IsUnchecked;
var
  Form: TForm24;
begin
  Form := CreatePresetForm;
  try
    Form.chkMitVornamen.Checked := True;
    Form.chkMitGebJahr.Checked := True;
    Form.chkMitGebJahrClick(nil);
    AssertTrue('With chkMitVornamen enabled, chkMitGebJahr remains unchanged.',
      Form.chkMitGebJahr.Checked);

    Form.chkMitVornamen.Checked := False;
    Form.chkMitGebJahr.Checked := True;
    Form.chkMitGebJahrClick(nil);
    AssertFalse('With chkMitVornamen disabled, chkMitGebJahr is cleared.',
      Form.chkMitGebJahr.Checked);
  finally
    Form.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52Unit24RadioPresets);

end.
