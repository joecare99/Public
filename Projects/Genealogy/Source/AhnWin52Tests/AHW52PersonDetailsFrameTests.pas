unit AHW52PersonDetailsFrameTests;

{$mode objfpc}{$H+}

interface

uses
  AHNDetails, Controls, fpcunit, StdCtrls, testregistry;

type
  TTestAHW52PersonDetailsFrame = class(TTestCase)
  published
    procedure TestMainFormStreamsDetailsFrameAndPreservesBindings;
    procedure TestReligionExitDoesNotWriteThroughLegacyInterface;
    procedure TestReadOnlyReligionExitDoesNotUseGlobalInterface;
    procedure TestRelationshipChangeFocusesLocalEditControl;
    procedure TestPersonBindingFollowsDatasetAndPersistsEdits;
    procedure TestDetailsTextHints;
    procedure TestDateYearExitUpdatesWeekdayLabels;
    procedure TestDraftBindingUsesLocalDataSourceAndRestoresReadOnlySelection;
    procedure TestDraftBindsReferenceFieldsCommentAndSources;
    procedure TestDraftCancelRestoresReadOnlyAndTabStops;
    procedure TestDraftFocusPrimaryField;
  end;

implementation

uses
  Classes, DB, DBCtrls, Forms, BufDataset, AHNDatenmodul,
  GenealogyDataModuleAccess, MemDS, AHNTextHint,
  AHNHauptfenster, AHW52PersonDraft, AHNPersonenDaten, AHW52BufDataset;
type
  TTestDBComboBox = class(TDBComboBox)
  public
    procedure SimulateUserChange;
  end;

  TDetailsDraftCommitProbe = class
  public
    Calls: Integer;
    LastData: TPersonenEntwurfDaten;
    function Commit(const AEntwurf: IPersonenEntwurf;
      const ADaten: TPersonenEntwurfDaten): LongInt;
  end;

function TDetailsDraftCommitProbe.Commit(const AEntwurf: IPersonenEntwurf;
  const ADaten: TPersonenEntwurfDaten): LongInt;
begin
  if AEntwurf = nil then ;
  Inc(Calls);
  LastData := ADaten;
  Result := 50;
end;

procedure TTestDBComboBox.SimulateUserChange;
begin
  Change;
end;

function CreateFullDraftSchema: TBufDataset;
const
  TextFields: array[0..34] of string = (
    'Name', 'Vornamen', 'Geschlecht', 'Religion', 'Beruf', 'IDNR',
    'Gebtag', 'Gebmonat', 'Gebjahr', 'Gebort',
    'Tauftag', 'Taufmonat', 'Taufjahr', 'Taufort', 'Taufpat', 'Lebensort',
    'Sttag', 'Stmonat', 'Stjahr', 'Stort', 'Todesurs',
    'Begtag', 'Begmonat', 'Begjahr', 'Begort',
    'Quelle', 'Quelleg', 'Quellet', 'Quelles', 'Quelleb',
    'Lebt', 'Namex', 'Rufname', 'Kistat', 'Hausname');
var
  I: Integer;
begin
  Result := TAHW52BufDataset.Create(nil);
  Result.FieldDefs.Add('Nummer', ftInteger);
  Result.FieldDefs.Add('Vater', ftInteger);
  Result.FieldDefs.Add('Mutter', ftInteger);
  for I := Low(TextFields) to High(TextFields) do
    Result.FieldDefs.Add(TextFields[I], ftString, 80);
  Result.FieldDefs.Add('Kommentar', ftMemo);
  Result.CreateDataset;
  Result.Open;
  Result.Append;
  Result.Post;
end;

function CreateReadOnlyPersonData: TBufDataset;
begin
  Result := TAHW52BufDataset.Create(nil);
  Result.FieldDefs.Add('Nummer', ftInteger);
  Result.FieldDefs.Add('Name', ftString, 45);
  Result.FieldDefs.Add('Vornamen', ftString, 45);
  Result.FieldDefs.Add('Geschlecht', ftString, 1);
  Result.FieldDefs.Add('Kommentar', ftMemo);
  Result.FieldDefs.Add('Quelle', ftString, 150);
  Result.CreateDataset;
  Result.Open;
  Result.Append;
  Result.FieldByName('Nummer').AsInteger := 10;
  Result.FieldByName('Name').AsString := 'Müller';
  Result.FieldByName('Vornamen').AsString := 'Anna';
  Result.FieldByName('Geschlecht').AsString := 'W';
  Result.FieldByName('Kommentar').AsString := 'Alter Titel';
  Result.FieldByName('Quelle').AsString := 'Alte Quelle';
  Result.Post;
  Result.ReadOnly := True;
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
  Data := TAHW52BufDataset.Create(nil);
  Reopened := TAHW52BufDataset.Create(nil);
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
    Data.FieldByName('Namex').AsString := 'AKA1; AKA2 verh. Müller, Meyer';
    Data.Post;
    AssertFalse(Frame.dbeVornamen.ReadOnly);
    AssertFalse(Frame.cmbWert16.ReadOnly);
    AssertFalse(Frame.dbcLebt.ReadOnly);
    AssertEquals('AKA1, AKA2', Frame.dbeNamex.Text);
    AssertEquals('Müller, Meyer', Frame.dbeFamilienname.Text);
    AssertFalse('Unbound source controls must not imply persistence.',
      Frame.cmbWert11.Enabled);
    Host.Show;
    Application.ProcessMessages;
    Frame.dbeVornamen.SetFocus;
    Data.Edit;
    Frame.dbeVornamen.Text := 'Neuer Vorname';
    Data.Post;
    AssertEquals('Neuer Vorname', Data.FieldByName('Vornamen').AsString);
    Data.Edit;
    Frame.dbeFamilienname.Text := 'Schork, Muster';
    Data.Post;
    AssertEquals('AKA1, AKA2 verh. Schork, Muster',
      Data.FieldByName('Namex').AsString);
    AssertEquals('AKA1, AKA2', Frame.dbeNamex.Text);
    Data.Edit;
    Frame.dbeNamex.Text := 'Alias 1; Alias 2';
    Data.Post;
    AssertEquals('Alias 1, Alias 2 verh. Schork, Muster',
      Data.FieldByName('Namex').AsString);
    AssertEquals('Schork, Muster', Frame.dbeFamilienname.Text);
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
    AssertEquals('Alias 1, Alias 2 verh. Schork, Muster',
      Reopened.FieldByName('Namex').AsString);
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

procedure TTestAHW52PersonDetailsFrame.
  TestReligionExitDoesNotWriteThroughLegacyInterface;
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

    AssertEquals('The religion exit handler must not write directly into the interface-backed field.',
      '', dataSet.FieldByName('Religion').AsString);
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
  mainForm: TAHNHauptfenster;
begin
  Application.Initialize;
  mainForm := TAHNHauptfenster.Create(nil);
  try
    AssertTrue('TabSheet3 should stream its production details frame.',
      Assigned(mainForm.DetailsFrame));
    AssertTrue('The details frame should be parented by TabSheet3.',
      mainForm.DetailsFrame.Parent = mainForm.Tabs[2]);
    AssertEquals('The details tab caption should remain unchanged.',
      'Details', mainForm.Tabs[2].Caption);
    AssertEquals('The details frame includes the two virtual-name editors and warning shapes.',
      76, mainForm.DetailsFrame.ComponentCount);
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
    AssertEquals('dbeTaufpat should retain its person-field binding.',
      'Taufpat', mainForm.DetailsFrame.dbeTaufpat.DataField);
    AssertTrue('The baptism sponsor field should expose reference actions.',
      (mainForm.DetailsFrame.dbeTaufpat.PopupMenu <> nil) and
      Assigned(mainForm.DetailsFrame.dbeTaufpat.OnPersonenReferenzAktion));
    AssertEquals('The sponsor menu should offer choose, create, jump and remove.',
      5, mainForm.DetailsFrame.dbeTaufpat.PopupMenu.Items.Count);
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
      mainForm.Tabs[2].OnEnter =
        @mainForm.DetailsFrame.TabSheet3Enter);
    AssertTrue('Tab exit should dispatch through the details frame.',
      mainForm.Tabs[2].OnExit =
        @mainForm.DetailsFrame.TabSheet3Exit);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52PersonDetailsFrame.
  TestRelationshipChangeFocusesLocalEditControl;
var
  mainForm: TAHNHauptfenster;
begin
  Application.Initialize;
  mainForm := TAHNHauptfenster.Create(nil);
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

procedure TTestAHW52PersonDetailsFrame.TestDateYearExitUpdatesWeekdayLabels;
var
  Frame: TDetailsFrame;
begin
  Application.Initialize;
  Frame := TDetailsFrame.Create(nil);
  try
    Frame.dbeGebtag.Text := '01';
    Frame.dbeGebmonat.Text := '01';
    Frame.dbeGebjahr.Text := '2024';
    Frame.PersonenDatumJahrVerlassen(Frame.dbeGebjahr);
    AssertEquals('Mo', Frame.lblWochentagGeburt.Caption);

    Frame.dbeTauftag.Text := '02';
    Frame.dbeTaufmonat.Text := '01';
    Frame.dbeTaufjahr.Text := '2024';
    Frame.PersonenDatumJahrVerlassen(Frame.dbeTaufjahr);
    AssertEquals('Di', Frame.lblWochentagTaufe.Caption);
  finally
    Frame.Free;
  end;
end;

procedure TTestAHW52PersonDetailsFrame.
  TestDraftBindingUsesLocalDataSourceAndRestoresReadOnlySelection;
var
  Host: TForm;
  Frame: TDetailsFrame;
  SelectionData, DraftSchema: TBufDataset;
  SelectionSource: TDataSource;
  Probe: TDetailsDraftCommitProbe;
  Draft: TPersonenEntwurf;
begin
  Application.Initialize;
  Host := TForm.Create(nil);
  SelectionData := TAHW52BufDataset.Create(nil);
  DraftSchema := TAHW52BufDataset.Create(nil);
  SelectionSource := TDataSource.Create(nil);
  Probe := TDetailsDraftCommitProbe.Create;
  Draft := nil;
  try
    SelectionData.FieldDefs.Add('Nummer', ftInteger);
    SelectionData.FieldDefs.Add('Name', ftString, 45);
    SelectionData.FieldDefs.Add('Vornamen', ftString, 45);
    SelectionData.FieldDefs.Add('Geschlecht', ftString, 1);
    SelectionData.CreateDataset;
    SelectionData.Open;
    SelectionData.Append;
    SelectionData.FieldByName('Nummer').AsInteger := 10;
    SelectionData.FieldByName('Name').AsString := 'Müller';
    SelectionData.FieldByName('Vornamen').AsString := 'Anna';
    SelectionData.FieldByName('Geschlecht').AsString := 'W';
    SelectionData.Post;
    SelectionData.ReadOnly := True;
    SelectionSource.AutoEdit := False;
    SelectionSource.DataSet := SelectionData;

    DraftSchema.FieldDefs.Add('Nummer', ftInteger);
    DraftSchema.FieldDefs.Add('Vater', ftInteger);
    DraftSchema.FieldDefs.Add('Mutter', ftInteger);
    DraftSchema.FieldDefs.Add('Name', ftString, 45);
    DraftSchema.FieldDefs.Add('Vornamen', ftString, 45);
    DraftSchema.FieldDefs.Add('Geschlecht', ftString, 1);
    DraftSchema.FieldDefs.Add('Religion', ftString, 2);
    DraftSchema.FieldDefs.Add('Beruf', ftString, 70);
    DraftSchema.FieldDefs.Add('IDNR', ftString, 10);
    DraftSchema.FieldDefs.Add('Gebtag', ftString, 2);
    DraftSchema.FieldDefs.Add('Gebmonat', ftString, 2);
    DraftSchema.FieldDefs.Add('Gebjahr', ftString, 4);
    DraftSchema.FieldDefs.Add('Gebort', ftString, 40);
    DraftSchema.FieldDefs.Add('Tauftag', ftString, 2);
    DraftSchema.FieldDefs.Add('Taufmonat', ftString, 2);
    DraftSchema.FieldDefs.Add('Taufjahr', ftString, 4);
    DraftSchema.FieldDefs.Add('Taufort', ftString, 40);
    DraftSchema.FieldDefs.Add('Taufpat', ftString, 120);
    DraftSchema.FieldDefs.Add('Lebensort', ftString, 80);
    DraftSchema.FieldDefs.Add('Sttag', ftString, 2);
    DraftSchema.FieldDefs.Add('Stmonat', ftString, 2);
    DraftSchema.FieldDefs.Add('Stjahr', ftString, 4);
    DraftSchema.FieldDefs.Add('Stort', ftString, 40);
    DraftSchema.FieldDefs.Add('Todesurs', ftString, 40);
    DraftSchema.FieldDefs.Add('Begtag', ftString, 2);
    DraftSchema.FieldDefs.Add('Begmonat', ftString, 2);
    DraftSchema.FieldDefs.Add('Begjahr', ftString, 4);
    DraftSchema.FieldDefs.Add('Begort', ftString, 40);
    DraftSchema.FieldDefs.Add('Lebt', ftString, 1);
    DraftSchema.FieldDefs.Add('Namex', ftString, 60);
    DraftSchema.FieldDefs.Add('Rufname', ftString, 40);
    DraftSchema.FieldDefs.Add('Kommentar', ftMemo);
    DraftSchema.CreateDataset;
    DraftSchema.Open;
    DraftSchema.Append;
    DraftSchema.Post;

    Frame := TDetailsFrame.Create(Host);
    Frame.Parent := Host;
    Frame.BindReadOnlySelection(SelectionSource);
    Draft := TPersonenEntwurf.Create(DraftSchema, 10, npbVater, 'W',
      'Müller', 0, 0, 0, True, @Probe.Commit);
    Frame.BindePersonenEntwurf(Draft);
    AssertTrue('The details frame must report an active draft.',
      Frame.PersonenEntwurfAktiv);
    AssertTrue('The details controls must use the draft DataSource.',
      Frame.dbeVornamen.DataSource.DataSet = Draft.DataSource.DataSet);
    AssertTrue('The draft DataSource must not be the read-only selection.',
      Frame.dbeVornamen.DataSource <> SelectionSource);
    AssertFalse('Draft fields must be editable.', Frame.dbeVornamen.ReadOnly);

    Draft.Dataset.Edit;
    Frame.dbeVornamen.Text := 'Hans';
    Draft.Dataset.Post;
    Frame.BeendePersonenEntwurf(True);
    AssertEquals(1, Probe.Calls);
    AssertEquals('Hans', Probe.LastData.Vornamen);
    AssertFalse('The draft must be finished after confirm.',
      Frame.PersonenEntwurfAktiv);
    AssertTrue('Read-only selection binding must be restored.',
      Frame.dbeVornamen.ReadOnly);
    AssertTrue('The controls must return to the selection DataSource.',
      Frame.dbeVornamen.DataSource = SelectionSource);
    Draft := nil;
  finally
    Frame.Free;
    Probe.Free;
    SelectionSource.Free;
    SelectionData.Free;
    DraftSchema.Free;
    Host.Free;
  end;
end;

procedure TTestAHW52PersonDetailsFrame.
  TestDraftBindsReferenceFieldsCommentAndSources;
var
  Host: TForm;
  Frame: TDetailsFrame;
  SelectionData, DraftSchema: TBufDataset;
  SelectionSource: TDataSource;
  Probe: TDetailsDraftCommitProbe;
  Draft: TPersonenEntwurf;
  CommentEdit: TDBEdit;
  TitleEdit: TEdit;
begin
  Application.Initialize;
  Host := TForm.Create(nil);
  SelectionData := CreateReadOnlyPersonData;
  DraftSchema := CreateFullDraftSchema;
  SelectionSource := TDataSource.Create(nil);
  Probe := TDetailsDraftCommitProbe.Create;
  Draft := nil;
  try
    SelectionSource.AutoEdit := False;
    SelectionSource.DataSet := SelectionData;
    Frame := TDetailsFrame.Create(Host);
    Frame.Parent := Host;
    Frame.BindReadOnlySelection(SelectionSource);
    Draft := TPersonenEntwurf.Create(DraftSchema, 10, npbVater, 'W',
      'Müller', 0, 0, 0, True, @Probe.Commit);
    Draft.Dataset.Edit;
    Draft.Dataset.FieldByName('Quelle').AsString := 'Kirchenbuch';
    Draft.Dataset.FieldByName('Quelleg').AsString := 'Geburtsregister';
    Draft.Dataset.FieldByName('Quellet').AsString := 'Taufregister';
    Draft.Dataset.FieldByName('Quelles').AsString := 'Sterberegister';
    Draft.Dataset.FieldByName('Quelleb').AsString := 'Bestattungsregister';
    Draft.Dataset.FieldByName('Kommentar').AsString :=
      '!Titel: Dr. Test'#13#10'Notiz';
    Draft.Dataset.Post;
    Frame.BindePersonenEntwurf(Draft);

    AssertTrue('The draft must bind the surname combo to its local DataSource.',
      Frame.cmbWert10.DataSource.DataSet = Draft.Dataset);
    AssertEquals('Name', Frame.cmbWert10.DataField);
    AssertFalse('The draft name field must be editable.',
      Frame.cmbWert10.ReadOnly);
    AssertTrue('The draft name field must be reachable with Tab.',
      Frame.cmbWert10.TabStop);
    AssertTrue('The draft given-name field must use the draft DataSource.',
      Frame.dbeVornamen.DataSource.DataSet = Draft.Dataset);
    AssertFalse('The draft given-name field must be editable.',
      Frame.dbeVornamen.ReadOnly);
    AssertTrue('The draft given-name field must be reachable with Tab.',
      Frame.dbeVornamen.TabStop);
    AssertFalse('Date tag combos must be editable in a draft.',
      Frame.dbeGebtag.ReadOnly);
    AssertTrue('Date tag combos must be reachable with Tab in a draft.',
      Frame.dbeGebtag.TabStop);
    AssertFalse('Place combos must be editable in a draft.',
      Frame.cmbWert16.ReadOnly);
    AssertTrue('Place combos must be reachable with Tab in a draft.',
      Frame.cmbWert16.TabStop);
    AssertTrue('The draft place combo must use the draft DataSource.',
      Frame.cmbWert16.DataSource.DataSet = Draft.Dataset);
    AssertFalse('The reference TabStop=False of dbeRufname must be preserved.',
      Frame.dbeRufname.TabStop);

    CommentEdit := Frame.FindComponent('dbeTitel') as TDBEdit;
    AssertNotNull('The bound title edit must exist in the draft view.',
      CommentEdit);
    AssertTrue('The bound title edit must be visible during a draft.',
      CommentEdit.Visible);
    AssertTrue('The title edit must bind to the draft DataSource.',
      CommentEdit.DataSource.DataSet = Draft.Dataset);
    AssertEquals('Kommentar', CommentEdit.DataField);
    AssertFalse('The title field must be editable during a draft.',
      CommentEdit.ReadOnly);
    AssertEquals('Dr. Test', CommentEdit.Text);
    AssertEquals('Titel eingeben', CommentEdit.TextHint);
    TitleEdit := Frame.FindComponent('ReadOnlyTitleEdit') as TEdit;
    AssertNotNull(TitleEdit);
    AssertFalse('The read-only title edit must yield to dbeTitel in a draft.',
      TitleEdit.Visible);

    AssertEquals('Kirchenbuch', Frame.cmbWert11.Text);
    AssertEquals('Geburtsregister', Frame.cmbWert12.Text);
    AssertEquals('Taufregister', Frame.cmbWert13.Text);
    AssertEquals('Sterberegister', Frame.cmbWert14.Text);
    AssertEquals('Bestattungsregister', Frame.cmbWert15.Text);
    AssertFalse('Source fields stay read-only in the first draft slice.',
      Frame.cmbWert11.Enabled);
    AssertTrue(Frame.cmbWert11.ReadOnly);

    Host.Show;
    Application.ProcessMessages;
    Draft.Dataset.Edit;
    Frame.cmbWert10.Text := 'Neu';
    TTestDBComboBox(Frame.cmbWert10).SimulateUserChange;
    Application.ProcessMessages;
    Frame.NameOderOrtVerlassen(Frame.cmbWert10);
    AssertEquals('The name exit must post the draft name.',
      'Neu', Draft.Dataset.FieldByName('Name').AsString);
    AssertEquals(Ord(dsBrowse), Ord(Draft.Dataset.State));

    Frame.BeendePersonenEntwurf(False);
    Draft := nil;
    Host.Hide;
  finally
    Frame.Free;
    Probe.Free;
    SelectionSource.Free;
    SelectionData.Free;
    DraftSchema.Free;
    Host.Free;
  end;
end;

procedure TTestAHW52PersonDetailsFrame.
  TestDraftCancelRestoresReadOnlyAndTabStops;
var
  Host: TForm;
  Frame: TDetailsFrame;
  SelectionData, DraftSchema: TBufDataset;
  SelectionSource: TDataSource;
  Probe: TDetailsDraftCommitProbe;
  Draft: TPersonenEntwurf;
  CommentEdit: TDBEdit;
  TitleEdit: TEdit;
  CancelButton: TButton;
begin
  Application.Initialize;
  Host := TForm.Create(nil);
  SelectionData := CreateReadOnlyPersonData;
  DraftSchema := CreateFullDraftSchema;
  SelectionSource := TDataSource.Create(nil);
  Probe := TDetailsDraftCommitProbe.Create;
  Draft := nil;
  try
    SelectionSource.AutoEdit := False;
    SelectionSource.DataSet := SelectionData;
    Frame := TDetailsFrame.Create(Host);
    Frame.Parent := Host;
    Frame.BindReadOnlySelection(SelectionSource);
    CommentEdit := Frame.FindComponent('dbeTitel') as TDBEdit;
    TitleEdit := Frame.FindComponent('ReadOnlyTitleEdit') as TEdit;
    AssertNotNull(CommentEdit);
    AssertNotNull(TitleEdit);
    AssertTrue(Frame.dbeVornamen.ReadOnly);
    AssertFalse(Frame.dbeVornamen.TabStop);
    AssertFalse('The bound title edit is hidden in read-only mode.',
      CommentEdit.Visible);
    AssertTrue(TitleEdit.Visible);

    Draft := TPersonenEntwurf.Create(DraftSchema, 10, npbVater, 'W',
      'Müller', 0, 0, 0, True, @Probe.Commit);
    Frame.BindePersonenEntwurf(Draft);
    AssertTrue(CommentEdit.Visible);
    AssertTrue(Frame.dbeVornamen.TabStop);
    Draft.Dataset.Edit;
    Frame.dbeVornamen.Text := 'Entwurf';
    Draft.Dataset.Post;
    AssertEquals('Entwurf', Draft.Dataset.FieldByName('Vornamen').AsString);

    CancelButton := Frame.FindComponent('btnPersonAbbrechen') as TButton;
    AssertNotNull(CancelButton);
    CancelButton.Click;
    AssertFalse('Cancel must end the draft.', Frame.PersonenEntwurfAktiv);
    AssertEquals('Cancel must not commit.', 0, Probe.Calls);
    AssertEquals('The selected person must stay unchanged.',
      'Anna', SelectionData.FieldByName('Vornamen').AsString);
    AssertTrue('The read-only binding must be restored.',
      Frame.dbeVornamen.DataSource = SelectionSource);
    AssertTrue(Frame.dbeVornamen.ReadOnly);
    AssertFalse('Read-only controls must not remain tab stops.',
      Frame.dbeVornamen.TabStop);
    AssertFalse('The bound title edit must hide again after cancel.',
      CommentEdit.Visible);
    AssertTrue('The read-only title edit must return after cancel.',
      TitleEdit.Visible);
    Draft := nil;
  finally
    Frame.Free;
    Probe.Free;
    SelectionSource.Free;
    SelectionData.Free;
    DraftSchema.Free;
    Host.Free;
  end;
end;

procedure TTestAHW52PersonDetailsFrame.TestDraftFocusPrimaryField;
var
  Host: TForm;
  Frame: TDetailsFrame;
  DraftSchema: TBufDataset;
  Probe: TDetailsDraftCommitProbe;
  Draft: TPersonenEntwurf;
begin
  Application.Initialize;
  Host := TForm.Create(nil);
  DraftSchema := CreateFullDraftSchema;
  Probe := TDetailsDraftCommitProbe.Create;
  Draft := nil;
  try
    Host.SetBounds(0, 0, 900, 700);
    Frame := TDetailsFrame.Create(Host);
    Frame.Parent := Host;
    Frame.Align := alClient;
    Host.Show;
    Application.ProcessMessages;
    Draft := TPersonenEntwurf.Create(DraftSchema, 0, npbAllgemein, '',
      '', 0, 0, 0, True, @Probe.Commit);
    Frame.BindePersonenEntwurf(Draft);
    Application.ProcessMessages;
    Frame.FocusPrimaryField;
    AssertTrue('Starting a draft must focus the primary name field.',
      Host.ActiveControl = Frame.cmbWert10);
    Frame.BeendePersonenEntwurf(False);
    Draft := nil;
    Host.Hide;
  finally
    Frame.Free;
    Probe.Free;
    DraftSchema.Free;
    Host.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52PersonDetailsFrame);

end.
