unit tst_AHW52_PersonSelectionFrameTests;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, fpcunit, testregistry;

type
  TTestAHW52PersonSelectionFrame = class(TTestCase)
  published
    procedure TestFrameStreamsSelectionGridAndEvents;
    procedure TestMainFormBindsSelectionTabEventsThroughFrame;
    procedure TestMainFormStreamsSelectionFrameIntoSelectionTab;
    procedure TestEnterSearchesFromBothNameFields;
  end;

implementation

uses
  AHNAuswahl, ComCtrls, Forms, AHNHauptfenster, AHNDatenmodul,
  DB, BufDataset, StdCtrls, LCLType;

procedure TTestAHW52PersonSelectionFrame.TestFrameStreamsSelectionGridAndEvents;
var
  selectionFrame: TAuswahlFrame;
begin
  Application.Initialize;
  selectionFrame := TAuswahlFrame.Create(nil);
  try
    AssertEquals('The selection grid should retain all ten columns.',
      10, selectionFrame.dbgPersonen.Columns.Count);
    AssertEquals('Nummer', selectionFrame.dbgPersonen.Columns[0].FieldName);
    AssertEquals('Name', selectionFrame.dbgPersonen.Columns[1].FieldName);
    AssertEquals('Vornamen', selectionFrame.dbgPersonen.Columns[2].FieldName);
    AssertEquals('Familienname',
      selectionFrame.dbgPersonen.Columns[3].FieldName);
    AssertEquals('Gebjahr', selectionFrame.dbgPersonen.Columns[4].FieldName);
    AssertEquals('Gebort', selectionFrame.dbgPersonen.Columns[5].FieldName);
    AssertEquals('Taufjahr', selectionFrame.dbgPersonen.Columns[6].FieldName);
    AssertEquals('Taufort', selectionFrame.dbgPersonen.Columns[7].FieldName);
    AssertEquals('Stjahr', selectionFrame.dbgPersonen.Columns[8].FieldName);
    AssertEquals('IDNR', selectionFrame.dbgPersonen.Columns[9].FieldName);
    AssertTrue('The grid double-click event should be streamed.',
      Assigned(selectionFrame.dbgPersonen.OnDblClick));
    AssertTrue('The grid key-down event should be streamed.',
      Assigned(selectionFrame.dbgPersonen.OnKeyDown));
  finally
    selectionFrame.Free;
  end;
end;

procedure TTestAHW52PersonSelectionFrame.
  TestMainFormBindsSelectionTabEventsThroughFrame;
var
  mainForm: TAHNHauptfenster;
  selectionTab: TTabSheet;
  selectionFrame: TAuswahlFrame;
begin
  Application.Initialize;
  mainForm := TAHNHauptfenster.Create(nil);
  try
    selectionTab := mainForm.Tabs[0];
    selectionFrame := mainForm.AuswahlFrame;
    AssertTrue('The tab exit event should be owned by its frame.',
      selectionTab.OnExit = @selectionFrame.SelectionTabExit);
    AssertTrue('The tab mouse event should be owned by its frame.',
      selectionTab.OnMouseDown = @selectionFrame.SelectionTabMouseDown);
    AssertTrue('The tab show event should be owned by its frame.',
      selectionTab.OnShow = @selectionFrame.SelectionTabShow);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52PersonSelectionFrame.
  TestMainFormStreamsSelectionFrameIntoSelectionTab;
var
  mainForm: TAHNHauptfenster;
begin
  Application.Initialize;
  mainForm := TAHNHauptfenster.Create(nil);
  try
    AssertTrue('The main form should stream the selection frame.',
      Assigned(mainForm.AuswahlFrame));
    AssertTrue('The frame should be parented by the selection tab.',
      mainForm.AuswahlFrame.Parent = mainForm.Tabs[0]);
    AssertEquals('The selection tab caption should remain unchanged.',
      'Auswahl', mainForm.Tabs[0].Caption);
    AssertEquals('The streamed selection grid should retain its columns.',
      10, mainForm.AuswahlFrame.dbgPersonen.Columns.Count);
    AssertEquals('The original grid left position should remain unchanged.',
      37, mainForm.AuswahlFrame.dbgPersonen.Left);
    AssertEquals('The original grid top position should remain unchanged.',
      13, mainForm.AuswahlFrame.dbgPersonen.Top);
    AssertEquals('The original grid width should remain unchanged.',
      987, mainForm.AuswahlFrame.dbgPersonen.Width);
    AssertEquals('The original grid height should remain unchanged.',
      640, mainForm.AuswahlFrame.dbgPersonen.Height);
    AssertTrue('The streamed tab lifecycle should route through the frame.',
      mainForm.Tabs[0].OnShow =
        @mainForm.AuswahlFrame.SelectionTabShow);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52PersonSelectionFrame.TestEnterSearchesFromBothNameFields;
var
  Form: TForm;
  Frame: TAuswahlFrame;
  Data: TBufDataset;
  Source: TDataSource;
  Module: TDataModule2;
  Edit: TEdit;
  Status: TLabel;
  Key: Word;
begin
  Application.Initialize;
  Form := TForm.Create(nil);
  try
    Frame := TAuswahlFrame.Create(Form);
    Frame.Parent := Form;
    Data := TBufDataset.Create(Form);
    Data.FieldDefs.Add('Nummer', ftInteger);
    Data.FieldDefs.Add('Name', ftString, 40);
    Data.FieldDefs.Add('Vornamen', ftString, 40);
    Data.CreateDataset;
    Data.Open;
    Data.AppendRecord([1, 'Muller', 'Anna']);
    Source := TDataSource.Create(Form);
    Source.AutoEdit := False;
    Source.DataSet := Data;
    Module := TDataModule2.Create(nil);
    try
      Frame.BindReadOnlySelection(Source);
      Frame.BindPersonNumberSearch(Module);
      Status := TLabel(Frame.FindComponent('PersonNameStatus'));
      Edit := TEdit(Frame.FindComponent('PersonSurnameEdit'));
      Edit.Text := 'Muller';
      Key := VK_RETURN;
      Edit.OnKeyDown(Edit, Key, []);
      AssertEquals(0, Key);
      AssertEquals('Personenauswahl ist nicht verfügbar.', Status.Caption);

      Edit := TEdit(Frame.FindComponent('PersonGivenNamesEdit'));
      Edit.Text := 'Anna';
      Key := VK_RETURN;
      Edit.OnKeyDown(Edit, Key, []);
      AssertEquals(0, Key);
      AssertEquals('Personenauswahl ist nicht verfügbar.', Status.Caption);
    finally
      Module.Free;
    end;
  finally
    Form.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52PersonSelectionFrame);

end.
