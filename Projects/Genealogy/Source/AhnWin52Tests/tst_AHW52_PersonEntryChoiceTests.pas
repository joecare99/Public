unit tst_AHW52_PersonEntryChoiceTests;

{$mode objfpc}{$H+}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52PersonEntryChoice = class(TTestCase)
  published
    procedure TestChoiceDialogContract;
    procedure TestUnboundCounterIncrement;
    procedure TestUnboundCounterDecrement;
  end;

implementation

uses
  SysUtils, Classes, Interfaces, Forms, AHNKindEinfuegen;

type
  TCloseQueryRecorder = class
  private
    FCount: Integer;
  public
    procedure RecordCloseQuery(Sender: TObject; var CanClose: Boolean);
    property Count: Integer read FCount;
  end;

var
  choiceForm: TForm4;
  closeQueryRecorder: TCloseQueryRecorder;

procedure AssertModalResult(const Description: string; Expected, Actual: Integer);
begin
  if Expected <> Actual then
    raise Exception.CreateFmt('%s: expected modal result %d, got %d.',
      [Description, Expected, Actual]);
end;

procedure AssertUnchecked(const Description: string; Checked: Boolean);
begin
  if Checked then
    raise Exception.CreateFmt('%s should be unchecked after activation.',
      [Description]);
end;

procedure AssertChecked(const Description: string; Checked: Boolean);
begin
  if not Checked then
    raise Exception.CreateFmt('%s should remain checked after selection.',
      [Description]);
end;

procedure AssertEventBound(const Description: string; Event: TNotifyEvent);
begin
  if not Assigned(Event) then
    raise Exception.CreateFmt('%s has no click handler.', [Description]);
end;

procedure TCloseQueryRecorder.RecordCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  Inc(FCount);
  CanClose := False;
end;

procedure TTestAHW52PersonEntryChoice.TestChoiceDialogContract;
begin
  Application.Initialize;
    closeQueryRecorder := TCloseQueryRecorder.Create;
    try
      choiceForm := TForm4.Create(nil);
      try
        AssertEventBound('Create-new option',
          choiceForm.radNeu.OnClick);
        choiceForm.radNeu.Checked := True;
        choiceForm.radNeuClick(choiceForm.radNeu);
        AssertModalResult('Create-new choice', 1, choiceForm.ModalResult);
        AssertChecked('Create-new option after modal selection',
          choiceForm.radNeu.Checked);

        choiceForm.ModalResult := 0;
        AssertEventBound('Select-existing option',
          choiceForm.radAuswahl.OnClick);
        choiceForm.radAuswahl.Checked := True;
        choiceForm.radAuswahlClick(
          choiceForm.radAuswahl);
        AssertModalResult('Select-existing choice', 2, choiceForm.ModalResult);
        AssertChecked('Select-existing option after modal selection',
          choiceForm.radAuswahl.Checked);
        AssertUnchecked('Create-new option after selecting existing',
          choiceForm.radNeu.Checked);

        choiceForm.ModalResult := 0;
        choiceForm.radZurueck.Checked := True;
        choiceForm.OnCloseQuery := @closeQueryRecorder.RecordCloseQuery;
        AssertEventBound('Cancel option', choiceForm.radZurueck.OnClick);
        choiceForm.radZurueckClick(choiceForm.radZurueck);
        if closeQueryRecorder.Count <> 1 then
          raise Exception.CreateFmt('Expected one close query, got %d.',
            [closeQueryRecorder.Count]);
        AssertChecked('Cancel option after closing',
          choiceForm.radZurueck.Checked);
        AssertUnchecked('Create-new option after canceling',
          choiceForm.radNeu.Checked);
        AssertUnchecked('Select-existing option after canceling',
          choiceForm.radAuswahl.Checked);

        choiceForm.radNeu.Checked := True;
        choiceForm.radAuswahl.Checked := True;
        choiceForm.radZurueck.Checked := True;
        choiceForm.FormActivate(choiceForm);
        AssertUnchecked('Create-new option',
          choiceForm.radNeu.Checked);
        AssertUnchecked('Select-existing option',
          choiceForm.radAuswahl.Checked);
        AssertUnchecked('Cancel option', choiceForm.radZurueck.Checked);
      finally
        choiceForm.Free;
      end;
    finally
      closeQueryRecorder.Free;
    end;
end;

procedure TTestAHW52PersonEntryChoice.TestUnboundCounterIncrement;
var
  choiceForm: TForm4;
begin
  Application.Initialize;
  choiceForm := TForm4.CreateNew(nil);
  try
    GlobalVar_0253587C := 41;

    choiceForm._PROC_005C6A20(choiceForm);

    AssertEquals(42, GlobalVar_0253587C);
  finally
    GlobalVar_0253587C := 0;
    choiceForm.Free;
  end;
end;

procedure TTestAHW52PersonEntryChoice.TestUnboundCounterDecrement;
var
  choiceForm: TForm4;
begin
  Application.Initialize;
  choiceForm := TForm4.CreateNew(nil);
  try
    GlobalVar_0253587C := 41;

    choiceForm._PROC_005C6A50(choiceForm);

    AssertEquals(40, GlobalVar_0253587C);
  finally
    GlobalVar_0253587C := 0;
    choiceForm.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52PersonEntryChoice);

end.
