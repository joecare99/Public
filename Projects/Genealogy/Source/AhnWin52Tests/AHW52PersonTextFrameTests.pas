unit AHW52PersonTextFrameTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  AHW52PersonTextFrame, Controls, fpcunit, testregistry;

type
  TTestAHW52PersonTextFrame = class(TTestCase)
  private
    FSaveSender: TObject;
    procedure RecordSaveRequest(Sender: TObject);
  published
    procedure TestMainFormStreamsPersonTextFrameAndPreservesBindings;
    procedure TestMemoExitRequestsSharedSave;
    procedure TestReadOnlyHostSuppressesLegacySave;
  end;

implementation

uses
  Forms, StdCtrls, frmAhnenWinMain;

procedure TTestAHW52PersonTextFrame.RecordSaveRequest(Sender: TObject);
begin
  FSaveSender := Sender;
end;

procedure TTestAHW52PersonTextFrame.
  TestMainFormStreamsPersonTextFrameAndPreservesBindings;
var
  mainForm: TForm1;
begin
  Application.Initialize;
  mainForm := TForm1.Create(nil);
  try
    AssertTrue('TabSheet6 should stream its production person-text frame.',
      Assigned(mainForm.PersonTextFrame));
    AssertTrue('The person-text frame should be parented by TabSheet6.',
      mainForm.PersonTextFrame.Parent = mainForm.TabSheet6);
    AssertEquals('The text tab caption should remain unchanged.',
      'Text', mainForm.TabSheet6.Caption);
    AssertEquals('The text tab image index should remain unchanged.',
      5, mainForm.TabSheet6.ImageIndex);
    AssertEquals('The frame should own the original two tab controls.',
      2, mainForm.PersonTextFrame.ComponentCount);
    AssertEquals('The text label should retain its original horizontal position.',
      64, mainForm.PersonTextFrame.Label21.Left);
    AssertEquals('The text memo should retain its original horizontal position.',
      64, mainForm.PersonTextFrame.DBMemo1.Left);
    AssertEquals('The text memo should retain its original vertical position.',
      53, mainForm.PersonTextFrame.DBMemo1.Top);
    AssertEquals('The text memo should retain its original width.',
      823, mainForm.PersonTextFrame.DBMemo1.Width);
    AssertEquals('The text memo should retain its original height.',
      577, mainForm.PersonTextFrame.DBMemo1.Height);
    AssertEquals('The text memo should retain its comment field binding.',
      'Kommentar', mainForm.PersonTextFrame.DBMemo1.DataField);
    AssertEquals('The text memo should retain its activation hint.',
      'Zeilenumbruch mit [Strg][Eingabetaste]',
      mainForm.PersonTextFrame.DBMemo1.Hint);
    AssertTrue('The memo exit event should belong to the frame.',
      mainForm.PersonTextFrame.DBMemo1.OnExit =
        @mainForm.PersonTextFrame.DBMemo1Exit);
    AssertTrue('Memo exit should request the existing shared save workflow.',
      mainForm.PersonTextFrame.OnSaveRequested = @mainForm.speich1);
    AssertFalse('Tab enter should not dispatch through an inert adapter.',
      Assigned(mainForm.TabSheet6.OnEnter));
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52PersonTextFrame.TestMemoExitRequestsSharedSave;
var
  personTextFrame: TAHW52PersonTextFrame;
begin
  Application.Initialize;
  FSaveSender := nil;
  personTextFrame := TAHW52PersonTextFrame.Create(nil);
  try
    personTextFrame.OnSaveRequested := @RecordSaveRequest;
    personTextFrame.DBMemo1Exit(personTextFrame.DBMemo1);
    AssertTrue('Memo exit should preserve the memo as save sender.',
      FSaveSender = personTextFrame.DBMemo1);
  finally
    personTextFrame.Free;
  end;
end;

procedure TTestAHW52PersonTextFrame.TestReadOnlyHostSuppressesLegacySave;
var
  MainForm: TForm1;
  Frame: TAHW52PersonTextFrame;
  Memo: TMemo;
  Status: TLabel;
begin
  Application.Initialize;
  MainForm := TForm1.Create(nil);
  try
    Frame := MainForm.PersonTextFrame;
    Frame.OnSaveRequested := @RecordSaveRequest;
    MainForm.OnActivate := nil;
    MainForm.Show;
    MainForm.PageControl1.ActivePage := MainForm.TabSheet6;
    Application.ProcessMessages;
    MainForm.ActiveControl := Frame.DBMemo1;
    AssertTrue(MainForm.ActiveControl = Frame.DBMemo1);
    FSaveSender := nil;
    Frame.BindReadOnlySelection(nil, nil);
    Memo := Frame.FindComponent('ReadOnlyPersonText') as TMemo;
    AssertNotNull(Memo);
    AssertTrue(Memo.ReadOnly);
    AssertTrue(Memo.Visible);
    AssertFalse(Frame.DBMemo1.Visible);
    AssertFalse(Frame.DBMemo1.Enabled);
    AssertFalse(Frame.Label21.Visible);
    Status := Frame.FindComponent('ReadOnlyPersonTextStatus') as TLabel;
    AssertEquals('Personentext nicht verfügbar.', Status.Caption);
    AssertTrue('The full status must fit in its top panel.',
      Status.Top + Status.Height <= Status.Parent.Height);
    AssertTrue('The text memo must not cover the status panel.',
      Memo.Top >= Status.Parent.Top + Status.Parent.Height);
    Frame.DBMemo1Exit(Frame.DBMemo1);
    AssertTrue(FSaveSender = nil);
    MainForm.Hide;
  finally
    MainForm.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52PersonTextFrame);

end.
