unit AHW52PersonDetailsFrameTests;

{$mode objfpc}{$H+}

interface

uses
  AHNDetails, Controls, fpcunit, StdCtrls, testregistry;

type
  TTestAHW52PersonDetailsFrame = class(TTestCase)
  published
    procedure TestMainFormStreamsDetailsFrameAndPreservesBindings;
    procedure TestReligionExitUsesGenealogyInterface;
    procedure TestReadOnlyReligionExitDoesNotUseGlobalInterface;
    procedure TestRelationshipChangeFocusesLocalEditControl;
    procedure TestPersonBindingFollowsDatasetAndPersistsEdits;
    procedure TestDetailsTextHints;
  end;

implementation

uses
  Classes, DB, DBCtrls, Forms, BufDataset, GenealogyDataModule,
  GenealogyDataModuleAccess, MemDS, AHNTextHint,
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
  Frame: TDetailsFrame;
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
    Frame := TDetailsFrame.Create(Host);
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
  frame: TDetailsFrame;
begin
  Application.Initialize;
  dataSet := TMemDataset.Create(nil);
  dataSet.FieldDefs.Add('Religion', ftString, 40);
  dataSet.CreateTable;
  dataSet.Open;
  dataSet.Append;
  dataModule := TGenealogyDataModule.CreateNew(nil);
  frame := TDetailsFrame.Create(nil);
  try
    dataModule.Table1Religion :=
      dataSet.FieldByName('Religion') as TStringField;
    frame.SetGenealogyDataModule(
      CreateGenealogyDataModuleAdapter(dataModule));
    frame.dbcReligion.Text := 'Synthetic religion';

    frame.DBComboBox7Exit(frame.dbcReligion);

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
  frame: TDetailsFrame;
  previousDataModule: IGenealogyDataModule;
begin
  Application.Initialize;
  previousDataModule := GenealogyDataModuleAccess.GenealogyDataModule;
  frame := TDetailsFrame.Create(nil);
  try
    GenealogyDataModuleAccess.GenealogyDataModule := nil;
    frame.BindReadOnlySelection(nil);
    frame.dbcReligion.Text := 'Must not be written';
    frame.DBComboBox7Exit(frame.dbcReligion);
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
      Assigned(mainForm.DetailsFrame));
    AssertTrue('The details frame should be parented by TabSheet3.',
      mainForm.DetailsFrame.Parent = mainForm.TabSheet3);
    AssertEquals('The details tab caption should remain unchanged.',
      'Details', mainForm.TabSheet3.Caption);
    AssertEquals('The frame should own the original 71 controls and Edit4.',
      72, mainForm.DetailsFrame.ComponentCount);
    AssertTrue('Edit4 should stream as a standard TEdit.',
      mainForm.DetailsFrame.Edit4 is TEdit);
    AssertEquals(115, mainForm.DetailsFrame.Edit4.Left);
    AssertEquals(379, mainForm.DetailsFrame.Edit4.Top);
    AssertEquals(25, mainForm.DetailsFrame.Edit4.Width);
    AssertEquals(24, mainForm.DetailsFrame.Edit4.Height);
    AssertEquals(2, mainForm.DetailsFrame.Edit4.MaxLength);
    AssertFalse(mainForm.DetailsFrame.Edit4.AutoSize);
    AssertFalse(mainForm.DetailsFrame.Edit4.Visible);
    AssertEquals('The religion combo should retain its original horizontal position.',
      261, mainForm.DetailsFrame.dbcReligion.Left);
    AssertEquals('The religion combo should retain its original vertical position.',
      229, mainForm.DetailsFrame.dbcReligion.Top);
    AssertEquals('dbcReligion should retain its religion field binding.',
      'Religion', mainForm.DetailsFrame.dbcReligion.DataField);
    AssertEquals('DBEdit33 should retain its given-name field binding.',
      'Vornamen', mainForm.DetailsFrame.DBEdit33.DataField);
    AssertTrue('The bound combo exit event should belong to the frame.',
      mainForm.DetailsFrame.dbcReligion.OnExit =
        @mainForm.DetailsFrame.DBComboBox7Exit);
    AssertTrue('The relationship combo change event should belong to frame.',
      mainForm.DetailsFrame.ComboBox5.OnChange =
        @mainForm.DetailsFrame.ComboBox5Change);
    AssertTrue('The relationship combo exit event should belong to frame.',
      mainForm.DetailsFrame.ComboBox5.OnExit =
        @mainForm.DetailsFrame.ComboBox5Exit);
    AssertTrue('The hidden legacy key handler should retain a typed binding.',
      mainForm.DetailsFrame.ComboBox1.OnKeyPress =
        @mainForm.DetailsFrame.ComboBox1KeyPress);
    AssertTrue('Tab enter should dispatch through the details frame.',
      mainForm.TabSheet3.OnEnter =
        @mainForm.DetailsFrame.TabSheet3Enter);
    AssertTrue('Tab exit should dispatch through the details frame.',
      mainForm.TabSheet3.OnExit =
        @mainForm.DetailsFrame.TabSheet3Exit);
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
      Assigned(mainForm.DetailsFrame));
    mainForm.DetailsFrame.ComboBox5Change(
      mainForm.DetailsFrame.ComboBox5);
    AssertTrue('Relationship change should focus the frame-owned Edit4.',
      mainForm.ActiveControl = mainForm.DetailsFrame.Edit4);

    mainForm.DetailsFrame.TabSheet3Enter(
      mainForm.DetailsFrame);
    mainForm.DetailsFrame.DBEdit55Exit(
      mainForm.DetailsFrame.DBEdit55);
    mainForm.DetailsFrame.ComboBox1Exit(
      mainForm.DetailsFrame.ComboBox1);
    mainForm.DetailsFrame.ComboBox10Exit(
      mainForm.DetailsFrame.ComboBox10);
    mainForm.DetailsFrame.ComboBox11Exit(
      mainForm.DetailsFrame.ComboBox11);
    mainForm.DetailsFrame.ComboBox19Exit(
      mainForm.DetailsFrame.ComboBox19);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52PersonDetailsFrame.TestDetailsTextHints;
var
  Frame: TDetailsFrame;
  NameEdit, TitleEdit: TEdit;
begin
  Application.Initialize;
  Frame := TDetailsFrame.Create(nil);
  try
    AssertTrue('Details edits stream as reference text-hint edits.',
      Frame.DBEdit33 is TTextHintDBEdit);
    AssertEquals('Vornamen eingeben', Frame.DBEdit33.TextHint);
    AssertEquals('Todesursache eingeben', Frame.DBEdit60.TextHint);
    AssertEquals('Geburtsort eingeben', Frame.ComboBox16.TextHint);
    Frame.BindReadOnlySelection(nil);
    NameEdit := Frame.FindComponent('ReadOnlyNameEdit') as TEdit;
    TitleEdit := Frame.FindComponent('ReadOnlyTitleEdit') as TEdit;
    AssertNotNull(NameEdit);
    AssertNotNull(TitleEdit);
    AssertEquals('Name eingeben', NameEdit.TextHint);
    AssertEquals('Titel eingeben', TitleEdit.TextHint);
    AssertTrue(TitleEdit.ShowHint);
    AssertTrue(Pos('Mehrere Titel mit Semikolon trennen', TitleEdit.Hint) = 1);
  finally
    Frame.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52PersonDetailsFrame);

end.
