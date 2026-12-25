unit tst_AHW52_SelectionSearchLaunchTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52SelectionSearchLaunch = class(TTestCase)
  published
    procedure TestPrimarySelectionRightClickLaunchesGlobalSearch;
    procedure TestRelatedSelectionRightClickLaunchesGlobalSearch;
    procedure TestOtherMouseButtonsDoNotLaunchSearch;
    procedure TestMissingSearchDialogRaisesExplicitError;
    procedure TestMissingFirstSearchEditRaisesExplicitError;
  end;

implementation

uses
  Controls, Forms, StdCtrls, SysUtils,
  AHW52PersonSelectionFrame, AHNSuche, frmAhnenWinMain,
  PersonSearchForm;

type
  TTestPersonSearchForm = class(TPersonSearchForm)
  public
    ModalCallCount: Integer;
    EditWasClearedAtModalCall: Boolean;
    function ShowModal: Integer; override;
  end;

function TTestPersonSearchForm.ShowModal: Integer;
begin
  Inc(ModalCallCount);
  EditWasClearedAtModalCall := (Edit1 <> nil) and (Edit1.Text = '');
  Result := mrCancel;
end;

function CreateTestSearchDialog: TTestPersonSearchForm;
begin
  Result := TTestPersonSearchForm.CreateNew(nil);
  try
    Result.Edit1 := TEdit.Create(Result);
    Result.Edit1.Parent := Result;
    Result.Edit1.Text := 'Existing search';
  except
    Result.Free;
    raise;
  end;
end;

procedure TTestAHW52SelectionSearchLaunch.
  TestPrimarySelectionRightClickLaunchesGlobalSearch;
var
  previousDialog: TPersonSearchForm;
  testDialog: TTestPersonSearchForm;
  otherDialog: TTestPersonSearchForm;
  frame: TAHW52PersonSelectionFrame;
begin
  Application.Initialize;
  previousDialog := PersonSearchDialog;
  testDialog := CreateTestSearchDialog;
  otherDialog := CreateTestSearchDialog;
  frame := TAHW52PersonSelectionFrame.Create(nil);
  try
    PersonSearchDialog := testDialog;
    frame.SelectionTabMouseDown(frame, mbRight, [], 12, 34);

    AssertEquals('The right-click should show the global dialog once.',
      1, testDialog.ModalCallCount);
    AssertTrue('The search field should be cleared before modal display.',
      testDialog.EditWasClearedAtModalCall);
    AssertEquals('A different dialog instance must remain untouched.',
      0, otherDialog.ModalCallCount);
  finally
    PersonSearchDialog := previousDialog;
    frame.Free;
    otherDialog.Free;
    testDialog.Free;
  end;
end;

procedure TTestAHW52SelectionSearchLaunch.
  TestRelatedSelectionRightClickLaunchesGlobalSearch;
var
  previousDialog: TPersonSearchForm;
  testDialog: TTestPersonSearchForm;
  frame: TSucheFrame;
  mainForm: TForm1;
begin
  Application.Initialize;
  previousDialog := PersonSearchDialog;
  testDialog := CreateTestSearchDialog;
  mainForm := TForm1.Create(nil);
  frame := mainForm.RelatedPersonSelectionFrame;
  try
    PersonSearchDialog := testDialog;
    frame.TabSheet7MouseDown(frame, mbRight, [], 56, 78);

    AssertEquals('The right-click should show the global dialog once.',
      1, testDialog.ModalCallCount);
    AssertTrue('The search field should be cleared before modal display.',
      testDialog.EditWasClearedAtModalCall);
  finally
    PersonSearchDialog := previousDialog;
    mainForm.Free;
    testDialog.Free;
  end;
end;

procedure TTestAHW52SelectionSearchLaunch.
  TestOtherMouseButtonsDoNotLaunchSearch;
var
  previousDialog: TPersonSearchForm;
  testDialog: TTestPersonSearchForm;
  primaryFrame: TAHW52PersonSelectionFrame;
  relatedFrame: TSucheFrame;
  mainForm: TForm1;
begin
  Application.Initialize;
  previousDialog := PersonSearchDialog;
  testDialog := CreateTestSearchDialog;
  primaryFrame := TAHW52PersonSelectionFrame.Create(nil);
  mainForm := TForm1.Create(nil);
  relatedFrame := mainForm.RelatedPersonSelectionFrame;
  try
    PersonSearchDialog := testDialog;
    primaryFrame.SelectionTabMouseDown(primaryFrame, mbLeft, [], 0, 0);
    primaryFrame.SelectionTabMouseDown(primaryFrame, mbMiddle, [], 0, 0);
    relatedFrame.TabSheet7MouseDown(relatedFrame, mbLeft, [], 0, 0);
    relatedFrame.TabSheet7MouseDown(relatedFrame, mbMiddle, [], 0, 0);

    AssertEquals('Non-right clicks must not show the search dialog.',
      0, testDialog.ModalCallCount);
    AssertEquals('Non-right clicks must preserve the search field.',
      'Existing search', testDialog.Edit1.Text);
  finally
    PersonSearchDialog := previousDialog;
    mainForm.Free;
    primaryFrame.Free;
    testDialog.Free;
  end;
end;

procedure TTestAHW52SelectionSearchLaunch.
  TestMissingSearchDialogRaisesExplicitError;
var
  previousDialog: TPersonSearchForm;
  primaryFrame: TAHW52PersonSelectionFrame;
  relatedFrame: TSucheFrame;
  mainForm: TForm1;
  primaryRaised: Boolean;
  relatedRaised: Boolean;
begin
  Application.Initialize;
  previousDialog := PersonSearchDialog;
  primaryFrame := TAHW52PersonSelectionFrame.Create(nil);
  mainForm := TForm1.Create(nil);
  relatedFrame := mainForm.RelatedPersonSelectionFrame;
  try
    PersonSearchDialog := nil;
    primaryRaised := False;
    try
      primaryFrame.SelectionTabMouseDown(primaryFrame, mbRight, [], 0, 0);
    except
      on E: Exception do
        primaryRaised := E.ClassName = 'EInvalidOperation';
    end;
    AssertTrue('Primary selection must report the missing search dialog.',
      primaryRaised);

    relatedRaised := False;
    try
      relatedFrame.TabSheet7MouseDown(relatedFrame, mbRight, [], 0, 0);
    except
      on E: Exception do
        relatedRaised := E.ClassName = 'EInvalidOperation';
    end;
    AssertTrue('Related selection must report the missing search dialog.',
      relatedRaised);
  finally
    PersonSearchDialog := previousDialog;
    mainForm.Free;
    primaryFrame.Free;
  end;
end;

procedure TTestAHW52SelectionSearchLaunch.
  TestMissingFirstSearchEditRaisesExplicitError;
var
  searchDialog: TPersonSearchForm;
  raisedExplicitError: Boolean;
begin
  Application.Initialize;
  searchDialog := TPersonSearchForm.CreateNew(nil);
  try
    raisedExplicitError := False;
    try
      searchDialog.ShowForSelection;
    except
      on E: Exception do
        raisedExplicitError := E.ClassName = 'EInvalidOperation';
    end;
    AssertTrue('The launcher must report a missing first search edit.',
      raisedExplicitError);
  finally
    searchDialog.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52SelectionSearchLaunch);

end.
