unit tst_AHW52_FokoDialogCancelTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry, Forms;

type
  TTestAHW52FokoDialog = class(TTestCase)
  published
    procedure TestLookupClickFocusesMemberNumberEdit;
    procedure TestActivationAssignsFokoAssociationListSource;
    procedure TestActivationRefusesDifferentModuleAndRestoresOld;
    procedure TestStreamedDialogRefusesSourceChange;
    procedure TestActivationRejectsMissingSourceAndCanRetry;
    procedure TestActivationDetectsExternallyReboundLookup;
    procedure TestFailedInitialBindingRequiresNewDialog;
    procedure TestDestroyedSourceRequiresNewDialog;
    procedure TestDialogDestructionKeepsBorrowedSource;
    procedure TestCancelButtonSetsCancelModalResult;
    procedure TestUnboundCounterIncrement;
    procedure TestUnboundCounterDecrement;
  end;

implementation

uses
  Classes, SysUtils, Controls, DB, BufDataset, DBCtrls, StdCtrls, GenealogyDataModule,
  Unit20;

function CreateSyntheticModule(const Value: string): TGenealogyDataModule;
var
  dataSet: TBufDataset;
begin
  Result := TGenealogyDataModule.CreateNew(nil);
  try
    dataSet := TBufDataset.Create(Result);
    dataSet.FieldDefs.Add('TX', ftString, 40);
    dataSet.CreateDataset;
    dataSet.AppendRecord([Value]);
    Result.DataSource19 := TDataSource.Create(Result);
    Result.DataSource19.DataSet := dataSet;
  except
    Result.Free;
    raise;
  end;
end;

function CreateSyntheticDialog: TForm20;
begin
  Result := TForm20.CreateNew(nil);
  try
    Result.dblookupcombobox1 := TDBLookupComboBox.Create(Result);
    Result.dblookupcombobox1.Parent := Result;
    Result.dblookupcombobox1.KeyField := 'TX';
    Result.dblookupcombobox1.ListField := 'TX';
  except
    Result.Free;
    raise;
  end;
end;

procedure TTestAHW52FokoDialog.TestActivationRefusesDifferentModuleAndRestoresOld;
var
  oldModule, newModule, previousModule: TGenealogyDataModule;
  dialog: TForm20;
  rejected: Boolean;
begin
  Application.Initialize;
  previousModule := DataModule2;
  oldModule := nil;
  newModule := nil;
  dialog := nil;
  try
    oldModule := CreateSyntheticModule('old');
    newModule := CreateSyntheticModule('new');
    dialog := CreateSyntheticDialog;
    DataModule2 := oldModule;
    dialog.FormActivate(dialog);
    DataModule2 := newModule;
    rejected := False;
    try
      dialog.FormActivate(dialog);
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('A bound dialog must refuse a different module source.', rejected);
    AssertTrue('A refusal must preserve the old source.',
      dialog.dblookupcombobox1.ListSource = oldModule.DataSource19);
    AssertEquals('old', oldModule.DataSource19.DataSet.FieldByName('TX').AsString);
    DataModule2 := oldModule;
    dialog.FormActivate(dialog);
    AssertTrue('The old source remains usable after restoration.',
      dialog.dblookupcombobox1.ListSource = oldModule.DataSource19);
    AssertEquals(Ord(dsBrowse), Ord(oldModule.DataSource19.DataSet.State));
  finally
    DataModule2 := previousModule;
    dialog.Free;
    newModule.Free;
    oldModule.Free;
  end;
end;

procedure TTestAHW52FokoDialog.TestActivationRejectsMissingSourceAndCanRetry;
var
  oldModule, missingModule, previousModule: TGenealogyDataModule;
  dialog: TForm20;
  rejected: Boolean;
  attempt: Integer;
begin
  Application.Initialize;
  previousModule := DataModule2;
  oldModule := nil;
  missingModule := nil;
  dialog := nil;
  try
    oldModule := CreateSyntheticModule('old');
    missingModule := TGenealogyDataModule.CreateNew(nil);
    dialog := CreateSyntheticDialog;
    for attempt := 0 to 1 do
    begin
      if attempt = 0 then DataModule2 := nil
      else DataModule2 := missingModule;
      rejected := False;
      try
        dialog.FormActivate(dialog);
      except
        on EInvalidOperation do rejected := True;
      end;
      AssertTrue('An unavailable module or source must be rejected.', rejected);
      AssertTrue(dialog.dblookupcombobox1.ListSource = nil);
    end;
    DataModule2 := oldModule;
    dialog.FormActivate(dialog);
    DataModule2 := missingModule;
    rejected := False;
    try
      dialog.FormActivate(dialog);
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('An unavailable replacement must be rejected.', rejected);
    AssertTrue('The existing source must remain bound.',
      dialog.dblookupcombobox1.ListSource = oldModule.DataSource19);
    DataModule2 := oldModule;
    dialog.FormActivate(dialog);
  finally
    DataModule2 := previousModule;
    dialog.Free;
    missingModule.Free;
    oldModule.Free;
  end;
end;

procedure TTestAHW52FokoDialog.TestStreamedDialogRefusesSourceChange;
var
  oldModule, newModule, previousModule: TGenealogyDataModule;
  dialog: TForm20;
  rejected: Boolean;
begin
  Application.Initialize;
  previousModule := DataModule2;
  oldModule := nil;
  newModule := nil;
  dialog := nil;
  try
    oldModule := CreateSyntheticModule('old');
    newModule := CreateSyntheticModule('new');
    DataModule2 := oldModule;
    dialog := TForm20.Create(nil);
    AssertTrue('The streamed form must bind the activation handler.',
      Assigned(dialog.OnActivate));
    AssertEquals('TX', dialog.dblookupcombobox1.KeyField);
    dialog.OnActivate(dialog);
    DataModule2 := newModule;
    rejected := False;
    try
      dialog.OnActivate(dialog);
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('The streamed dialog must reject a different source.', rejected);
    AssertTrue(dialog.dblookupcombobox1.ListSource = oldModule.DataSource19);
  finally
    DataModule2 := previousModule;
    dialog.Free;
    newModule.Free;
    oldModule.Free;
  end;
end;

procedure TTestAHW52FokoDialog.TestDestroyedSourceRequiresNewDialog;
var
  oldModule, newModule, previousModule: TGenealogyDataModule;
  dialog, newDialog: TForm20;
  rejected: Boolean;
begin
  Application.Initialize;
  previousModule := DataModule2;
  oldModule := nil;
  newModule := nil;
  dialog := nil;
  newDialog := nil;
  try
    oldModule := CreateSyntheticModule('old');
    newModule := CreateSyntheticModule('new');
    dialog := CreateSyntheticDialog;
    DataModule2 := oldModule;
    dialog.FormActivate(dialog);
    DataModule2 := nil;
    FreeAndNil(oldModule);
    AssertTrue('The lookup must release the destroyed source.',
      dialog.dblookupcombobox1.ListSource = nil);
    DataModule2 := newModule;
    rejected := False;
    try
      dialog.FormActivate(dialog);
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('A dialog with a destroyed source must be recreated.', rejected);
    AssertTrue(dialog.dblookupcombobox1.ListSource = nil);
    newDialog := CreateSyntheticDialog;
    newDialog.FormActivate(newDialog);
    AssertTrue('A new dialog can bind the new source.',
      newDialog.dblookupcombobox1.ListSource = newModule.DataSource19);
    AssertEquals('new', newModule.DataSource19.DataSet.FieldByName('TX').AsString);
  finally
    DataModule2 := previousModule;
    newDialog.Free;
    dialog.Free;
    newModule.Free;
    oldModule.Free;
  end;
end;

procedure TTestAHW52FokoDialog.TestActivationDetectsExternallyReboundLookup;
var
  oldModule, newModule, previousModule: TGenealogyDataModule;
  dialog: TForm20;
  rejected: Boolean;
begin
  Application.Initialize;
  previousModule := DataModule2;
  oldModule := nil;
  newModule := nil;
  dialog := nil;
  try
    oldModule := CreateSyntheticModule('old');
    newModule := CreateSyntheticModule('new');
    dialog := CreateSyntheticDialog;
    DataModule2 := oldModule;
    dialog.FormActivate(dialog);
    dialog.dblookupcombobox1.ListSource := newModule.DataSource19;
    rejected := False;
    try
      dialog.FormActivate(dialog);
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('An externally changed lookup must be rejected.', rejected);
    AssertTrue('The guard must not silently overwrite the changed lookup.',
      dialog.dblookupcombobox1.ListSource = newModule.DataSource19);
    dialog.dblookupcombobox1.ListSource := oldModule.DataSource19;
    dialog.FormActivate(dialog);
  finally
    DataModule2 := previousModule;
    dialog.Free;
    newModule.Free;
    oldModule.Free;
  end;
end;

procedure TTestAHW52FokoDialog.TestFailedInitialBindingRequiresNewDialog;
var
  module, previousModule: TGenealogyDataModule;
  dialog: TForm20;
  failed, rejected: Boolean;
begin
  Application.Initialize;
  previousModule := DataModule2;
  module := nil;
  dialog := nil;
  try
    module := CreateSyntheticModule('old');
    dialog := CreateSyntheticDialog;
    dialog.dblookupcombobox1.KeyField := 'MISSING';
    DataModule2 := module;
    failed := False;
    try
      dialog.FormActivate(dialog);
    except
      on EDatabaseError do failed := True;
    end;
    AssertTrue('The missing lookup field must fail the initial binding.', failed);
    dialog.dblookupcombobox1.KeyField := 'TX';
    rejected := False;
    try
      dialog.FormActivate(dialog);
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('A failed initial binding must require a new dialog.', rejected);
    AssertTrue('The source dataset remains usable.', module.DataSource19.DataSet.Active);
  finally
    DataModule2 := previousModule;
    dialog.Free;
    module.Free;
  end;
end;

procedure TTestAHW52FokoDialog.TestDialogDestructionKeepsBorrowedSource;
var
  module, previousModule: TGenealogyDataModule;
  dialog: TForm20;
begin
  Application.Initialize;
  previousModule := DataModule2;
  module := nil;
  dialog := nil;
  try
    module := CreateSyntheticModule('old');
    dialog := CreateSyntheticDialog;
    DataModule2 := module;
    dialog.FormActivate(dialog);
    FreeAndNil(dialog);
    AssertTrue(module.DataSource19.DataSet.Active);
    AssertEquals('old', module.DataSource19.DataSet.FieldByName('TX').AsString);
  finally
    DataModule2 := previousModule;
    dialog.Free;
    module.Free;
  end;
end;

procedure TTestAHW52FokoDialog.TestLookupClickFocusesMemberNumberEdit;
var
  fokoDialog: TForm20;
begin
  fokoDialog := TForm20.CreateNew(nil);
  try
    fokoDialog.Edit1 := TEdit.Create(fokoDialog);
    fokoDialog.Edit1.Parent := fokoDialog;

    fokoDialog.dblookupcombobox1Click(nil);

    AssertTrue('Lookup selection should move active control to Edit1.',
      fokoDialog.ActiveControl = fokoDialog.Edit1);
  finally
    fokoDialog.Free;
  end;
end;

procedure TTestAHW52FokoDialog.
  TestActivationAssignsFokoAssociationListSource;
var
  fokoDialog: TForm20;
  dataModule: TGenealogyDataModule;
  previousDataModule: TGenealogyDataModule;
begin
  Application.Initialize;
  previousDataModule := GenealogyDataModule.DataModule2;
  dataModule := nil;
  fokoDialog := nil;
  try
    dataModule := TGenealogyDataModule.CreateNew(nil);
    GenealogyDataModule.DataModule2 := dataModule;
    dataModule.DataSource19 := TDataSource.Create(dataModule);

    fokoDialog := TForm20.CreateNew(nil);
    fokoDialog.dblookupcombobox1 := TDBLookupComboBox.Create(fokoDialog);
    fokoDialog.dblookupcombobox1.Parent := fokoDialog;

    fokoDialog.FormActivate(fokoDialog);

    AssertTrue('Activation should use the FOKO association data source.',
      fokoDialog.dblookupcombobox1.ListSource = dataModule.DataSource19);
  finally
    GenealogyDataModule.DataModule2 := previousDataModule;
    fokoDialog.Free;
    dataModule.Free;
  end;
end;

procedure TTestAHW52FokoDialog.TestCancelButtonSetsCancelModalResult;
var
  fokoDialog: TForm20;
begin
  Application.Initialize;
  fokoDialog := TForm20.CreateNew(nil);
  Unit20.Form20 := fokoDialog;
  try
    fokoDialog.ModalResult := mrNone;
    fokoDialog.BitBtn2Click(fokoDialog.BitBtn2);

    if fokoDialog.ModalResult <> mrCancel then
      raise Exception.CreateFmt('Expected mrCancel, got %d.',
        [fokoDialog.ModalResult]);
  finally
    Unit20.Form20 := nil;
    fokoDialog.Free;
  end;
end;

procedure TTestAHW52FokoDialog.TestUnboundCounterIncrement;
var
  fokoDialog: TForm20;
begin
  fokoDialog := TForm20.CreateNew(nil);
  try
    GlobalVar_025358E0 := 3;
    fokoDialog._PROC_005CD7E9(fokoDialog);
    AssertEquals('Increment callback should add one.', 4,
      GlobalVar_025358E0);
  finally
    GlobalVar_025358E0 := 0;
    fokoDialog.Free;
  end;
end;

procedure TTestAHW52FokoDialog.TestUnboundCounterDecrement;
var
  fokoDialog: TForm20;
begin
  fokoDialog := TForm20.CreateNew(nil);
  try
    GlobalVar_025358E0 := 3;
    fokoDialog._PROC_005CD818(fokoDialog);
    AssertEquals('Decrement callback should subtract one.', 2,
      GlobalVar_025358E0);
  finally
    GlobalVar_025358E0 := 0;
    fokoDialog.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52FokoDialog);

end.
