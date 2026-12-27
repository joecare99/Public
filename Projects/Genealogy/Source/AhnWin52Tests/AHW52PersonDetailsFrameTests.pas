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
  Classes, DB, DBCtrls, Forms, BufDataset, AHNDatenmodul,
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
    AssertTrue(Frame.dbeVornamen.ReadOnly);
    Data.CreateDataset;
    Data.Append;
    Data.FieldByName('Nummer').AsInteger := 1;
    Data.FieldByName('Vornamen').AsString := 'Alt';
    Data.Post;
    AssertFalse(Frame.dbeVornamen.ReadOnly);
    AssertFalse(Frame.cmbWert16.ReadOnly);
    AssertFalse(Frame.dbcLebt.ReadOnly);
    AssertFalse('Unbound source controls must not imply persistence.',
      Frame.cmbWert11.Enabled);
    Host.Show;
    Application.ProcessMessages;
    Frame.dbeVornamen.SetFocus;
    Data.Edit;
    Frame.dbeVornamen.Text := 'Neuer Vorname';
    Data.Post;
    AssertEquals('Neuer Vorname', Data.FieldByName('Vornamen').AsString);
    Frame.cmbWert10.SetFocus;
    Data.Edit;
    Frame.cmbWert10.Text := 'Neuer Name';
    TTestDBComboBox(Frame.cmbWert10).SimulateUserChange;
    Application.ProcessMessages;
    Data.Post;
    AssertEquals('Neuer Name', Data.FieldByName('Name').AsString);
    Frame.cmbWert16.SetFocus;
    Data.Edit;
    Frame.cmbWert16.Text := 'Neuer Geburtsort';
    TTestDBComboBox(Frame.cmbWert16).SimulateUserChange;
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
    AssertTrue(Frame.dbeVornamen.ReadOnly);
    AssertTrue(Frame.cmbWert16.ReadOnly);
    AssertTrue(Frame.dbcLebt.ReadOnly);
    AssertEquals('Neuer Name', Data.FieldByName('Name').AsString);
    Data.ReadOnly := False;
    Frame.BindePersonenDaten(Data);
    AssertFalse(Frame.dbeVornamen.ReadOnly);
    Frame.BindReadOnlySelection(nil);
    AssertFalse(Frame.dbeVornamen.Visible);
    Frame.BindePersonenDaten(Data);
    AssertTrue(Frame.dbeVornamen.Visible);
    AssertFalse('The originally hidden Delphi control remains hidden.',
      Frame.edtWert4.Visible);
    AssertNull(Frame.FindComponent('ReadOnlyPersonDetails'));
    Frame.dbeVornamen.SetFocus;
    Data.Edit;
    Frame.dbeVornamen.Text := 'Nach dem Wechsel';
    Data.Post;
    AssertEquals('Nach dem Wechsel', Data.FieldByName('Vornamen').AsString);
    Data.Close;
    AssertTrue(Frame.dbeVornamen.ReadOnly);
    Frame.BindReadOnlySelection(nil);
    AssertFalse(Frame.dbeVornamen.Visible);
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
  dataModule: TDataModule2;
  dataSet: TMemDataset;
  frame: TDetailsFrame;
begin
  Application.Initialize;
  dataSet := TMemDataset.Create(nil);
  dataSet.FieldDefs.Add('Religion', ftString, 40);
  dataSet.CreateTable;
  dataSet.Open;
  dataSet.Append;
  dataModule := TDataModule2.CreateNew(nil);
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
  previousDataModule := GenealogyDataModuleAccess.AHNDatenmodul;
  frame := TDetailsFrame.Create(nil);
  try
    GenealogyDataModuleAccess.AHNDatenmodul := nil;
    frame.BindReadOnlySelection(nil);
    frame.dbcReligion.Text := 'Must not be written';
    frame.DBComboBox7Exit(frame.dbcReligion);
  finally
    GenealogyDataModuleAccess.AHNDatenmodul := previousDataModule;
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
    AssertEquals('The frame should own the original 71 controls and edtWert4.',
      72, mainForm.DetailsFrame.ComponentCount);
    AssertTrue('edtWert4 should stream as a standard TEdit.',
      mainForm.DetailsFrame.edtWert4 is TEdit);
    AssertEquals(115, mainForm.DetailsFrame.edtWert4.Left);
    AssertEquals(379, mainForm.DetailsFrame.edtWert4.Top);
    AssertEquals(25, mainForm.DetailsFrame.edtWert4.Width);
    AssertEquals(24, mainForm.DetailsFrame.edtWert4.Height);
    AssertEquals(2, mainForm.DetailsFrame.edtWert4.MaxLength);
    AssertFalse(mainForm.DetailsFrame.edtWert4.AutoSize);
    AssertFalse(mainForm.DetailsFrame.edtWert4.Visible);
    AssertEquals('The religion combo should retain its original horizontal position.',
      261, mainForm.DetailsFrame.dbcReligion.Left);
    AssertEquals('The religion combo should retain its original vertical position.',
      229, mainForm.DetailsFrame.dbcReligion.Top);
    AssertEquals('dbcReligion should retain its religion field binding.',
      'Religion', mainForm.DetailsFrame.dbcReligion.DataField);
    AssertEquals('dbeVornamen should retain its given-name field binding.',
      'Vornamen', mainForm.DetailsFrame.dbeVornamen.DataField);
    AssertTrue('The bound combo exit event should belong to the frame.',
      mainForm.DetailsFrame.dbcReligion.OnExit =
        @mainForm.DetailsFrame.DBComboBox7Exit);
    AssertTrue('The relationship combo change event should belong to frame.',
      mainForm.DetailsFrame.cmbWert5.OnChange =
        @mainForm.DetailsFrame.VerbindungsartGeaendert);
    AssertTrue('The relationship combo exit event should belong to frame.',
      mainForm.DetailsFrame.cmbWert5.OnExit =
        @mainForm.DetailsFrame.VerbindungsartVerlassen);
    AssertTrue('The hidden legacy key handler should retain a typed binding.',
      mainForm.DetailsFrame.cmbWert1.OnKeyPress =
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
    mainForm.DetailsFrame.VerbindungsartGeaendert(
      mainForm.DetailsFrame.cmbWert5);
    AssertTrue('Relationship change should focus the frame-owned edtWert4.',
      mainForm.ActiveControl = mainForm.DetailsFrame.edtWert4);

    mainForm.DetailsFrame.TabSheet3Enter(
      mainForm.DetailsFrame);
    mainForm.DetailsFrame.PersonenDatumJahrVerlassen(
      mainForm.DetailsFrame.dbeBegjahr);
    mainForm.DetailsFrame.EheEntwurfsortVerlassen(
      mainForm.DetailsFrame.cmbWert1);
    mainForm.DetailsFrame.NameOderOrtVerlassen(
      mainForm.DetailsFrame.cmbWert10);
    mainForm.DetailsFrame.QuellenfeldVerlassen(
      mainForm.DetailsFrame.cmbWert11);
    mainForm.DetailsFrame.NameOderOrtVerlassen(
      mainForm.DetailsFrame.cmbWert19);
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
      Frame.dbeVornamen is TTextHintDBEdit);
    AssertEquals('Vornamen eingeben', Frame.dbeVornamen.TextHint);
    AssertEquals('Todesursache eingeben', Frame.dbeTodesurs.TextHint);
    AssertEquals('Geburtsort eingeben', Frame.cmbWert16.TextHint);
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
