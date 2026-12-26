unit AHW52PersonDetailsFrameTests;

{$mode objfpc}{$H+}

interface

uses
  AHW52PersonDetailsFrame, Controls, fpcunit, StdCtrls, testregistry;

type
  TTestAHW52PersonDetailsFrame = class(TTestCase)
  published
    procedure TestMainFormStreamsDetailsFrameAndPreservesBindings;
    procedure TestReligionExitUsesGenealogyInterface;
    procedure TestReadOnlyReligionExitDoesNotUseGlobalInterface;
    procedure TestRelationshipChangeFocusesLocalEditControl;
    procedure TestPersonBindingFollowsDatasetAndPersistsEdits;
  end;

implementation

uses
  Classes, DB, DBCtrls, Forms, BufDataset, GenealogyDataModule,
  GenealogyDataModuleAccess, MemDS,
  frmAhnenWinMain;

type
  TTestDBComboBox = class(TDBComboBox)
  public
    procedure SimulateUserChange;
  end;

procedure TTestDBComboBox.SimulateUserChange;
begin
  Change;
end;

procedure TTestAHW52PersonDetailsFrame.
  TestPersonBindingFollowsDatasetAndPersistsEdits;
const
  Fields: array[0..24] of string = (
    'IDNR', 'Begtag', 'Begmonat', 'Begjahr', 'Todesurs', 'Stjahr',
    'Stmonat', 'Sttag', 'Taufpat', 'Tauftag', 'Taufmonat', 'Taufjahr',
    'Gebjahr', 'Gebmonat', 'Gebtag', 'Lebensort', 'Geschlecht', 'Religion',
    'Lebt', 'Namex', 'Beruf', 'Vornamen', 'Rufname', 'Name', 'Gebort');
  OtherFields: array[0..2] of string = ('Taufort', 'Stort', 'Begort');
var
  Host: TForm;
  Frame: TAHW52PersonDetailsFrame;
  Data, Reopened: TBufDataset;
  Stream: TMemoryStream;
  FieldName: string;
begin
  Application.Initialize;
  Host := TForm.Create(nil);
  Data := TBufDataset.Create(nil);
  Reopened := TBufDataset.Create(nil);
  Stream := TMemoryStream.Create;
  try
    Frame := TAHW52PersonDetailsFrame.Create(Host);
    Frame.Parent := Host;
    Data.FieldDefs.Add('Nummer', ftInteger);
    for FieldName in Fields do Data.FieldDefs.Add(FieldName, ftString, 80);
    for FieldName in OtherFields do Data.FieldDefs.Add(FieldName, ftString, 80);
    Frame.BindePersonenDaten(Data);
    AssertTrue(Frame.DBEdit33.ReadOnly);
    Data.CreateDataset;
    Data.Append;
    Data.FieldByName('Nummer').AsInteger := 1;
    Data.FieldByName('Vornamen').AsString := 'Alt';
    Data.Post;
    AssertFalse(Frame.DBEdit33.ReadOnly);
    AssertFalse(Frame.ComboBox16.ReadOnly);
    AssertFalse(Frame.DBCheckBox2.ReadOnly);
    AssertFalse('Unbound source controls must not imply persistence.',
      Frame.ComboBox11.Enabled);
    Host.Show;
    Application.ProcessMessages;
    Frame.DBEdit33.SetFocus;
    Data.Edit;
    Frame.DBEdit33.Text := 'Neuer Vorname';
    Data.Post;
    AssertEquals('Neuer Vorname', Data.FieldByName('Vornamen').AsString);
    Frame.ComboBox10.SetFocus;
    Data.Edit;
    Frame.ComboBox10.Text := 'Neuer Name';
    TTestDBComboBox(Frame.ComboBox10).SimulateUserChange;
    Application.ProcessMessages;
    Data.Post;
    AssertEquals('Neuer Name', Data.FieldByName('Name').AsString);
    Frame.ComboBox16.SetFocus;
    Data.Edit;
    Frame.ComboBox16.Text := 'Neuer Geburtsort';
    TTestDBComboBox(Frame.ComboBox16).SimulateUserChange;
    Application.ProcessMessages;
    Data.Post;
    AssertEquals('Neuer Geburtsort', Data.FieldByName('Gebort').AsString);
    Data.Edit;
    Data.FieldByName('Gebort').AsString := 'Verworfen';
    Data.Cancel;
    AssertEquals('Neuer Geburtsort', Data.FieldByName('Gebort').AsString);
    Data.SaveToStream(Stream);
    Stream.Position := 0;
    Reopened.LoadFromStream(Stream);
    AssertEquals('Neuer Vorname', Reopened.FieldByName('Vornamen').AsString);
    AssertEquals('Neuer Name', Reopened.FieldByName('Name').AsString);
    AssertEquals('Neuer Geburtsort', Reopened.FieldByName('Gebort').AsString);
    Data.ReadOnly := True;
    Frame.BindePersonenDaten(Data);
    AssertTrue(Frame.DBEdit33.ReadOnly);
    AssertTrue(Frame.ComboBox16.ReadOnly);
    AssertTrue(Frame.DBCheckBox2.ReadOnly);
    AssertEquals('Neuer Name', Data.FieldByName('Name').AsString);
    Data.ReadOnly := False;
    Frame.BindePersonenDaten(Data);
    AssertFalse(Frame.DBEdit33.ReadOnly);
    Frame.BindReadOnlySelection(nil);
    AssertFalse(Frame.DBEdit33.Visible);
    Frame.BindePersonenDaten(Data);
    AssertTrue(Frame.DBEdit33.Visible);
    AssertFalse('The originally hidden Delphi control remains hidden.',
      Frame.Edit4.Visible);
    AssertNull(Frame.FindComponent('ReadOnlyPersonDetails'));
    Frame.DBEdit33.SetFocus;
    Data.Edit;
    Frame.DBEdit33.Text := 'Nach dem Wechsel';
    Data.Post;
    AssertEquals('Nach dem Wechsel', Data.FieldByName('Vornamen').AsString);
    Data.Close;
    AssertTrue(Frame.DBEdit33.ReadOnly);
    Frame.BindReadOnlySelection(nil);
    AssertFalse(Frame.DBEdit33.Visible);
    Host.Hide;
  finally
    Host.Free;
    Reopened.Free;
    Data.Free;
    Stream.Free;
  end;
end;

procedure TTestAHW52PersonDetailsFrame.TestReligionExitUsesGenealogyInterface;
var
  dataModule: TGenealogyDataModule;
  dataSet: TMemDataset;
  frame: TAHW52PersonDetailsFrame;
begin
  Application.Initialize;
  dataSet := TMemDataset.Create(nil);
  dataSet.FieldDefs.Add('Religion', ftString, 40);
  dataSet.CreateTable;
  dataSet.Open;
  dataSet.Append;
  dataModule := TGenealogyDataModule.CreateNew(nil);
  frame := TAHW52PersonDetailsFrame.Create(nil);
  try
    dataModule.Table1Religion :=
      dataSet.FieldByName('Religion') as TStringField;
    frame.SetGenealogyDataModule(
      CreateGenealogyDataModuleAdapter(dataModule));
    frame.DBComboBox7.Text := 'Synthetic religion';

    frame.DBComboBox7Exit(frame.DBComboBox7);

    AssertEquals('The religion value is written through the interface-backed field.',
      'Synthetic religion', dataSet.FieldByName('Religion').AsString);
  finally
    frame.Free;
    dataModule.Free;
    dataSet.Free;
  end;
end;

procedure TTestAHW52PersonDetailsFrame.
  TestReadOnlyReligionExitDoesNotUseGlobalInterface;
var
  frame: TAHW52PersonDetailsFrame;
  previousDataModule: IGenealogyDataModule;
begin
  Application.Initialize;
  previousDataModule := GenealogyDataModuleAccess.GenealogyDataModule;
  frame := TAHW52PersonDetailsFrame.Create(nil);
  try
    GenealogyDataModuleAccess.GenealogyDataModule := nil;
    frame.BindReadOnlySelection(nil);
    frame.DBComboBox7.Text := 'Must not be written';
    frame.DBComboBox7Exit(frame.DBComboBox7);
  finally
    GenealogyDataModuleAccess.GenealogyDataModule := previousDataModule;
    frame.Free;
  end;
end;

procedure TTestAHW52PersonDetailsFrame.
  TestMainFormStreamsDetailsFrameAndPreservesBindings;
var
  mainForm: TForm1;
begin
  Application.Initialize;
  mainForm := TForm1.Create(nil);
  try
    AssertTrue('TabSheet3 should stream its production details frame.',
      Assigned(mainForm.PersonDetailsFrame));
    AssertTrue('The details frame should be parented by TabSheet3.',
      mainForm.PersonDetailsFrame.Parent = mainForm.TabSheet3);
    AssertEquals('The details tab caption should remain unchanged.',
      'Details', mainForm.TabSheet3.Caption);
    AssertEquals('The frame should own the original 71 controls and Edit4.',
      72, mainForm.PersonDetailsFrame.ComponentCount);
    AssertTrue('Edit4 should stream as a standard TEdit.',
      mainForm.PersonDetailsFrame.Edit4 is TEdit);
    AssertEquals(115, mainForm.PersonDetailsFrame.Edit4.Left);
    AssertEquals(379, mainForm.PersonDetailsFrame.Edit4.Top);
    AssertEquals(25, mainForm.PersonDetailsFrame.Edit4.Width);
    AssertEquals(24, mainForm.PersonDetailsFrame.Edit4.Height);
    AssertEquals(2, mainForm.PersonDetailsFrame.Edit4.MaxLength);
    AssertFalse(mainForm.PersonDetailsFrame.Edit4.AutoSize);
    AssertFalse(mainForm.PersonDetailsFrame.Edit4.Visible);
    AssertEquals('The religion combo should retain its original horizontal position.',
      261, mainForm.PersonDetailsFrame.DBComboBox7.Left);
    AssertEquals('The religion combo should retain its original vertical position.',
      229, mainForm.PersonDetailsFrame.DBComboBox7.Top);
    AssertEquals('DBComboBox7 should retain its religion field binding.',
      'Religion', mainForm.PersonDetailsFrame.DBComboBox7.DataField);
    AssertEquals('DBEdit33 should retain its given-name field binding.',
      'Vornamen', mainForm.PersonDetailsFrame.DBEdit33.DataField);
    AssertTrue('The bound combo exit event should belong to the frame.',
      mainForm.PersonDetailsFrame.DBComboBox7.OnExit =
        @mainForm.PersonDetailsFrame.DBComboBox7Exit);
    AssertTrue('The relationship combo change event should belong to frame.',
      mainForm.PersonDetailsFrame.ComboBox5.OnChange =
        @mainForm.PersonDetailsFrame.ComboBox5Change);
    AssertTrue('The relationship combo exit event should belong to frame.',
      mainForm.PersonDetailsFrame.ComboBox5.OnExit =
        @mainForm.PersonDetailsFrame.ComboBox5Exit);
    AssertTrue('The hidden legacy key handler should retain a typed binding.',
      mainForm.PersonDetailsFrame.ComboBox1.OnKeyPress =
        @mainForm.PersonDetailsFrame.ComboBox1KeyPress);
    AssertTrue('Tab enter should dispatch through the details frame.',
      mainForm.TabSheet3.OnEnter =
        @mainForm.PersonDetailsFrame.TabSheet3Enter);
    AssertTrue('Tab exit should dispatch through the details frame.',
      mainForm.TabSheet3.OnExit =
        @mainForm.PersonDetailsFrame.TabSheet3Exit);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52PersonDetailsFrame.
  TestRelationshipChangeFocusesLocalEditControl;
var
  mainForm: TForm1;
begin
  Application.Initialize;
  mainForm := TForm1.Create(nil);
  try
    AssertTrue('The Details frame should be streamed.',
      Assigned(mainForm.PersonDetailsFrame));
    mainForm.PersonDetailsFrame.ComboBox5Change(
      mainForm.PersonDetailsFrame.ComboBox5);
    AssertTrue('Relationship change should focus the frame-owned Edit4.',
      mainForm.ActiveControl = mainForm.PersonDetailsFrame.Edit4);

    mainForm.PersonDetailsFrame.TabSheet3Enter(
      mainForm.PersonDetailsFrame);
    mainForm.PersonDetailsFrame.DBEdit55Exit(
      mainForm.PersonDetailsFrame.DBEdit55);
    mainForm.PersonDetailsFrame.ComboBox1Exit(
      mainForm.PersonDetailsFrame.ComboBox1);
    mainForm.PersonDetailsFrame.ComboBox10Exit(
      mainForm.PersonDetailsFrame.ComboBox10);
    mainForm.PersonDetailsFrame.ComboBox11Exit(
      mainForm.PersonDetailsFrame.ComboBox11);
    mainForm.PersonDetailsFrame.ComboBox19Exit(
      mainForm.PersonDetailsFrame.ComboBox19);
  finally
    mainForm.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52PersonDetailsFrame);

end.
