unit tst_AHW52_Unit20FocusTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52Unit20Focus = class(TTestCase)
  published
    procedure TestLookupClickMovesActiveControlToMembershipEdit;
    procedure TestCancelRejectsDifferentOrMissingGlobalForm;
    procedure TestStreamedCancelButtonRejectsChangedGlobal;
    procedure TestDestroyClearsOnlyOwnGlobalForm;
    procedure TestQueuedCancelRejectsChangedGlobalForm;
    procedure TestQueuedGlobalLookupCanStillTargetNewForm;
  end;

implementation

uses
  Classes, SysUtils, Controls, Forms, StdCtrls, DB, BufDataset, DBCtrls,
  GenealogyDataModule, Unit20;

type
  TQueuedCancelProbe = class
    Target: TForm20;
    Called: Boolean;
    Rejected: Boolean;
    procedure CancelCaptured(Data: PtrInt);
    procedure CancelCurrentGlobal(Data: PtrInt);
  end;

procedure TQueuedCancelProbe.CancelCaptured(Data: PtrInt);
begin
  Called := True;
  try
    Target.BitBtn2Click(Target);
  except
    on EInvalidOperation do Rejected := True;
  end;
end;

procedure TQueuedCancelProbe.CancelCurrentGlobal(Data: PtrInt);
begin
  Called := True;
  if Form20 <> nil then
    Form20.BitBtn2Click(Form20);
end;

procedure TTestAHW52Unit20Focus.
  TestLookupClickMovesActiveControlToMembershipEdit;
var
  form: TForm20;
  lookup: TDBLookupComboBox;
  membershipEdit: TEdit;
begin
  form := TForm20.CreateNew(nil);
  try
    lookup := TDBLookupComboBox.Create(form);
    lookup.Parent := form;
    membershipEdit := TEdit.Create(form);
    membershipEdit.Parent := form;
    form.dblookupcombobox1 := lookup;
    form.Edit1 := membershipEdit;
    form.ActiveControl := lookup;

    form.dblookupcombobox1Click(lookup);

    AssertSame(membershipEdit, form.ActiveControl);
  finally
    form.Free;
  end;
end;

procedure TTestAHW52Unit20Focus.TestCancelRejectsDifferentOrMissingGlobalForm;
var
  globalForm: TForm20;
  eventReceiver: TForm20;
  previousGlobalForm: TForm20;
  rejected: Boolean;
begin
  previousGlobalForm := Form20;
  globalForm := TForm20.CreateNew(nil);
  eventReceiver := TForm20.CreateNew(nil);
  try
    Form20 := globalForm;
    globalForm.ModalResult := mrNone;
    eventReceiver.ModalResult := mrNone;

    rejected := False;
    try
      eventReceiver.BitBtn2Click(eventReceiver);
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('A different global form must be rejected.', rejected);
    AssertEquals(Ord(mrNone), Ord(globalForm.ModalResult));
    AssertEquals(Ord(mrNone), Ord(eventReceiver.ModalResult));
    Form20 := nil;
    rejected := False;
    try
      eventReceiver.BitBtn2Click(eventReceiver);
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('A missing global form must be rejected.', rejected);
    AssertEquals(Ord(mrNone), Ord(eventReceiver.ModalResult));
  finally
    Form20 := previousGlobalForm;
    eventReceiver.Free;
    globalForm.Free;
  end;
end;

procedure TTestAHW52Unit20Focus.TestStreamedCancelButtonRejectsChangedGlobal;
var
  oldForm, newForm, previousGlobalForm: TForm20;
  rejected: Boolean;
begin
  Application.Initialize;
  previousGlobalForm := Form20;
  oldForm := nil;
  newForm := nil;
  try
    oldForm := TForm20.Create(nil);
    newForm := TForm20.CreateNew(nil);
    Form20 := oldForm;
    oldForm.BitBtn2.Click;
    AssertEquals('The streamed button must cancel its own form.',
      Ord(mrCancel), Ord(oldForm.ModalResult));
    oldForm.ModalResult := mrNone;
    Form20 := newForm;
    rejected := False;
    try
      oldForm.BitBtn2.Click;
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('The streamed button must reject a different global.', rejected);
    AssertEquals(Ord(mrNone), Ord(oldForm.ModalResult));
    AssertEquals(Ord(mrNone), Ord(newForm.ModalResult));
  finally
    Form20 := previousGlobalForm;
    newForm.Free;
    oldForm.Free;
  end;
end;

procedure TTestAHW52Unit20Focus.TestDestroyClearsOnlyOwnGlobalForm;
var
  firstForm, otherForm, previousGlobalForm: TForm20;
  previousCounter: LongInt;
begin
  previousGlobalForm := Form20;
  previousCounter := GlobalVar_025358E0;
  firstForm := nil;
  otherForm := nil;
  try
    firstForm := TForm20.CreateNew(nil);
    otherForm := TForm20.CreateNew(nil);
    Form20 := firstForm;
    GlobalVar_025358E0 := 4;
    FreeAndNil(otherForm);
    AssertTrue('Destroying another form must preserve the global.',
      Form20 = firstForm);
    FreeAndNil(firstForm);
    AssertTrue('Destroying the global form must clear its pointer.', Form20 = nil);
    AssertEquals('Destruction must not reset the independent counter.',
      4, GlobalVar_025358E0);
    firstForm := TForm20.CreateNew(nil);
    Form20 := firstForm;
    firstForm.BitBtn2Click(firstForm);
    AssertEquals(Ord(mrCancel), Ord(firstForm.ModalResult));
  finally
    Form20 := previousGlobalForm;
    firstForm.Free;
    otherForm.Free;
    GlobalVar_025358E0 := previousCounter;
  end;
end;

procedure TTestAHW52Unit20Focus.TestQueuedCancelRejectsChangedGlobalForm;
var
  oldForm, newForm, previousGlobalForm: TForm20;
  module, previousModule: TGenealogyDataModule;
  dataSet: TBufDataset;
  probe: TQueuedCancelProbe;
begin
  Application.Initialize;
  previousGlobalForm := Form20;
  previousModule := DataModule2;
  oldForm := nil;
  newForm := nil;
  module := nil;
  probe := nil;
  try
    module := TGenealogyDataModule.CreateNew(nil);
    dataSet := TBufDataset.Create(module);
    dataSet.FieldDefs.Add('TX', ftString, 40);
    dataSet.CreateDataset;
    dataSet.AppendRecord(['old']);
    module.DataSource19 := TDataSource.Create(module);
    module.DataSource19.DataSet := dataSet;
    oldForm := TForm20.CreateNew(nil);
    oldForm.dblookupcombobox1 := TDBLookupComboBox.Create(oldForm);
    oldForm.dblookupcombobox1.Parent := oldForm;
    DataModule2 := module;
    oldForm.FormActivate(oldForm);
    dataSet.Edit;
    dataSet.FieldByName('TX').AsString := 'pending';
    newForm := TForm20.CreateNew(nil);
    probe := TQueuedCancelProbe.Create;
    probe.Target := oldForm;
    Form20 := oldForm;
    Application.QueueAsyncCall(@probe.CancelCaptured, 0);
    Form20 := newForm;
    Application.ProcessMessages;
    AssertTrue('The synthetic queued callback must run.', probe.Called);
    AssertTrue('The old receiver must reject a different global.', probe.Rejected);
    AssertEquals(Ord(mrNone), Ord(oldForm.ModalResult));
    AssertEquals(Ord(mrNone), Ord(newForm.ModalResult));
    AssertTrue('The old source remains bound after refusal.',
      oldForm.dblookupcombobox1.ListSource = module.DataSource19);
    AssertEquals('The synthetic edit must not be posted or canceled.',
      Ord(dsEdit), Ord(dataSet.State));
    AssertEquals('pending', dataSet.FieldByName('TX').AsString);
    Form20 := oldForm;
    oldForm.BitBtn2Click(oldForm);
    AssertEquals(Ord(mrCancel), Ord(oldForm.ModalResult));
    dataSet.Cancel;
  finally
    if probe <> nil then Application.RemoveAsyncCalls(probe);
    Form20 := previousGlobalForm;
    DataModule2 := previousModule;
    probe.Free;
    newForm.Free;
    oldForm.Free;
    module.Free;
  end;
end;

procedure TTestAHW52Unit20Focus.TestQueuedGlobalLookupCanStillTargetNewForm;
var
  oldForm, newForm, previousGlobalForm: TForm20;
  probe: TQueuedCancelProbe;
begin
  Application.Initialize;
  previousGlobalForm := Form20;
  oldForm := nil;
  newForm := nil;
  probe := nil;
  try
    oldForm := TForm20.CreateNew(nil);
    newForm := TForm20.CreateNew(nil);
    probe := TQueuedCancelProbe.Create;
    Form20 := oldForm;
    Application.QueueAsyncCall(@probe.CancelCurrentGlobal, 0);
    Form20 := newForm;
    Application.ProcessMessages;
    AssertTrue('The synthetic queued callback must run.', probe.Called);
    AssertEquals(Ord(mrNone), Ord(oldForm.ModalResult));
    AssertEquals('A callback resolving the global later reaches the new form.',
      Ord(mrCancel), Ord(newForm.ModalResult));
  finally
    if probe <> nil then Application.RemoveAsyncCalls(probe);
    Form20 := previousGlobalForm;
    probe.Free;
    newForm.Free;
    oldForm.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52Unit20Focus);

end.
