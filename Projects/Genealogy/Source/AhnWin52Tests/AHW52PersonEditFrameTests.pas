unit AHW52PersonEditFrameTests;

{$mode objfpc}{$H+}

interface

uses
  AHNBearbeiten, AHW52LegacySharedState, Classes, Controls, DB, DBGrids,
  DBCtrls, ComCtrls, fpcunit, testregistry;

type
  TTestAHW52PersonEditFrame = class(TTestCase)
  private
    FHostActionCount: Integer;
    FLastAction: Integer;
    FLastSender: TObject;
    procedure RecordHostAction(Sender: TObject;
      Action: TPersonEditTabHostAction);
    procedure RecordSaveRequest(Sender: TObject);
  published
    procedure TestMainFormStreamsEditFrameAndRetainsBoundControls;
    procedure TestFrameForwardsOnlyHostOwnedActions;
    procedure TestGridEscapeAndExitBehaviorStaysInsideFrame;
    procedure TestEditTabShowAndFormActivationFocusPrimaryField;
    procedure TestConfiguredReadOnlyHostSuppressesLegacyActions;
    procedure TestUnparentedFocusRaisesExplicitError;
    procedure TestDBCheckBoxExitRefreshesDatasetThroughInterface;
    procedure TestDBCheckBoxExitRequiresInitializedInterface;
    procedure TestDBCheckBoxExitPropagatesRefreshErrors;
    procedure TestDataModuleAdapterDelegatesTable1;
    procedure TestDataModuleAdapterRefusesAmbientTransaction;
    procedure TestDataModuleAdapterRequiresConfiguredTransaction;
    procedure TestDataModuleAdapterRejectsMissingForm;
    procedure TestDataModuleAdapterRejectsDestroyedForm;
    procedure TestDataModuleAdapterCanBeReleasedBeforeForm;
    procedure TestRetainedAdapterRejectsOldDestroyedForm;
    procedure TestTemporaryDataModuleCanBeSubstituted;
    procedure TestTemporaryDataModuleRequiresInitialization;
    procedure TestDBEdit69ChangeResetsSharedStateWithoutHostDispatch;
  end;

implementation

uses
  BufDataset, Forms, GenealogyDataModule, Grids, LCLType, SQLite3Conn, SQLDB, StdCtrls,
  SysUtils, AHW52PictureGalleryContracts, AHNTextHint,
  GenealogyDataModuleAccess, frmAhnenWinMain;

type
  ERefreshTestFailure = class(Exception);

  TRecordingRefreshDataSet = class(TBufDataset)
  protected
    procedure InternalRefresh; override;
  public
    RefreshCount: Integer;
    RaiseOnRefresh: Boolean;
  end;

  TFakeGenealogyDataModule = class(TInterfacedObject, IGenealogyDataModule)
  private
    FTable1: TDataSet;
    procedure WriteMarriagePair(const PersonNumber, PartnerNumber: Integer;
      const Details: TMarriageDetails);
    procedure RenameVorname(const OldValue, NewValue: string);
    procedure MergeVorname(const OldValue, NewValue: string);
    procedure RenameNachname(const OldValue, NewValue: string);
    procedure MergeNachname(const OldValue, NewValue: string);
    procedure RenameOrt(const OldValue, NewValue: string);
    procedure MergeOrt(const OldValue, NewValue: string);
    procedure RenameQuelle(const OldValue, NewValue: string);
    procedure MergeQuelle(const OldValue, NewValue: string);
    procedure RenameBeruf(const OldValue, NewValue: string);
    procedure MergeBeruf(const OldValue, NewValue: string);
    procedure ReadConfiguredSurnames(AValues: TStrings);
    procedure ReadConfiguredPlaces(AValues: TStrings);
    procedure ReadConfiguredHouseNames(AValues: TStrings);
    procedure RefreshConfiguredDerivedLists;
    procedure CloseApplicationDataSets;
    function ReadConfiguredPersonPictures(
      APersonNumber: LongInt): TAHW52PictureImages;
    function ReadConfiguredPersonEditPictures(
      APersonNumber: LongInt): TAHW52EditPictureImages;
    function GetPersonenTable: TDataSet;
    function GetPersonenNummer: TField;
    function GetPersonenVater: TField;
    function GetPersonenMutter: TField;
    function GetPersonenName: TField;
    function GetPersonenVornamen: TField;
    function GetPersonenReligion: TField;
    function GetEheTable: TDataSet;
    function GetEheNumr: TField;
    function GetEheEpnum: TField;
    function GetPersonenPruefTable: TDataSet;
    function GetPersonenAuswahlTable: TDataSet;
    function GetEheAuswahlTable: TDataSet;
    function GetOrteTable: TDataSet;
    function GetOrteOrt: TField;
    procedure SetOrteIndex(const AIndexName: string);
  public
    constructor Create(ATable1: TDataSet);
  end;

  TFakeTemporaryDataModule = class(TInterfacedObject, ITemporaryDataModule)
  end;

procedure TRecordingRefreshDataSet.InternalRefresh;
begin
  Inc(RefreshCount);
  if RaiseOnRefresh then
    raise ERefreshTestFailure.Create('Synthetic refresh failure.');
end;

constructor TFakeGenealogyDataModule.Create(ATable1: TDataSet);
begin
  inherited Create;
  FTable1 := ATable1;
end;

function TFakeGenealogyDataModule.GetPersonenTable: TDataSet;
begin
  Result := FTable1;
end;

procedure TFakeGenealogyDataModule.WriteMarriagePair(
  const PersonNumber, PartnerNumber: Integer; const Details: TMarriageDetails);
begin
  raise EDataModuleWriteUnavailable.Create(
    'The synthetic module does not provide marriage writes.');
end;

procedure TFakeGenealogyDataModule.RenameVorname(const OldValue, NewValue: string);
begin raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.MergeVorname(const OldValue, NewValue: string);
begin raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.RenameNachname(const OldValue, NewValue: string);
begin raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.MergeNachname(const OldValue, NewValue: string);
begin raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.RenameOrt(const OldValue, NewValue: string);
begin raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.MergeOrt(const OldValue, NewValue: string);
begin raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.RenameQuelle(const OldValue, NewValue: string);
begin raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.MergeQuelle(const OldValue, NewValue: string);
begin raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.RenameBeruf(const OldValue, NewValue: string);
begin raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.MergeBeruf(const OldValue, NewValue: string);
begin raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;

procedure TFakeGenealogyDataModule.ReadConfiguredSurnames(AValues: TStrings);
begin
  raise EInvalidOperation.Create('The synthetic module has no surname list.');
end;

procedure TFakeGenealogyDataModule.ReadConfiguredPlaces(AValues: TStrings);
begin
  raise EInvalidOperation.Create('The synthetic module has no place list.');
end;

procedure TFakeGenealogyDataModule.ReadConfiguredHouseNames(AValues: TStrings);
begin
  raise EInvalidOperation.Create('The synthetic module has no house-name list.');
end;

procedure TFakeGenealogyDataModule.RefreshConfiguredDerivedLists;
begin
  raise EInvalidOperation.Create(
    'The synthetic module has no configured derived lists.');
end;

procedure TFakeGenealogyDataModule.CloseApplicationDataSets;
begin
end;

function TFakeGenealogyDataModule.ReadConfiguredPersonPictures(
  APersonNumber: LongInt): TAHW52PictureImages;
begin
  Result := nil;
end;

function TFakeGenealogyDataModule.ReadConfiguredPersonEditPictures(
  APersonNumber: LongInt): TAHW52EditPictureImages;
begin
  Result := nil;
end;

function TFakeGenealogyDataModule.GetPersonenNummer: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no PersonenNummer.');
end;

function TFakeGenealogyDataModule.GetPersonenVater: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no PersonenVater.');
end;

function TFakeGenealogyDataModule.GetPersonenMutter: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no PersonenMutter.');
end;

function TFakeGenealogyDataModule.GetPersonenName: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no PersonenName.');
end;

function TFakeGenealogyDataModule.GetPersonenVornamen: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no PersonenVornamen.');
end;

function TFakeGenealogyDataModule.GetPersonenReligion: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no PersonenReligion.');
end;

function TFakeGenealogyDataModule.GetEheTable: TDataSet;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no EheTable.');
end;

function TFakeGenealogyDataModule.GetEheNumr: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no EheNumr.');
end;

function TFakeGenealogyDataModule.GetEheEpnum: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no EheEpnum.');
end;

function TFakeGenealogyDataModule.GetPersonenPruefTable: TDataSet;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no PersonenPruefTable.');
end;

function TFakeGenealogyDataModule.GetPersonenAuswahlTable: TDataSet;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no PersonenAuswahlTable.');
end;

function TFakeGenealogyDataModule.GetEheAuswahlTable: TDataSet;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no EheAuswahlTable.');
end;

function TFakeGenealogyDataModule.GetOrteTable: TDataSet;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no OrteTable.');
end;

function TFakeGenealogyDataModule.GetOrteOrt: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no OrteOrt.');
end;

procedure TFakeGenealogyDataModule.SetOrteIndex(const AIndexName: string);
begin
  raise EInvalidOperation.Create(
    'The synthetic module does not provide places index operations.');
end;

procedure TTestAHW52PersonEditFrame.
  TestDBCheckBoxExitRefreshesDatasetThroughInterface;
var
  editFrame: TBearbeitenFrame;
  dataSet: TRecordingRefreshDataSet;
  fakeDataModule: IGenealogyDataModule;
  previousDataModule: IGenealogyDataModule;
begin
  Application.Initialize;
  previousDataModule := GenealogyDataModuleAccess.GenealogyDataModule;
  editFrame := TBearbeitenFrame.Create(nil);
  dataSet := TRecordingRefreshDataSet.Create(nil);
  dataSet.FieldDefs.Add('VALUE', ftString, 1);
  dataSet.CreateDataset;
  fakeDataModule := TFakeGenealogyDataModule.Create(dataSet);
  try
    editFrame.SetGenealogyDataModule(fakeDataModule);

    editFrame.DBCheckBox1Exit(editFrame.DBCheckBox1);

    AssertEquals('One checkbox exit should refresh the active dataset once.',
      1, dataSet.RefreshCount);
  finally
    GenealogyDataModuleAccess.GenealogyDataModule := previousDataModule;
    fakeDataModule := nil;
    dataSet.Free;
    editFrame.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestDBCheckBoxExitRequiresInitializedInterface;
var
  editFrame: TBearbeitenFrame;
  previousDataModule: IGenealogyDataModule;
  raisedExpectedError: Boolean;
begin
  Application.Initialize;
  previousDataModule := GenealogyDataModuleAccess.GenealogyDataModule;
  editFrame := TBearbeitenFrame.Create(nil);
  try
    GenealogyDataModuleAccess.GenealogyDataModule := nil;
    raisedExpectedError := False;
    try
      editFrame.DBCheckBox1Exit(editFrame.DBCheckBox1);
    except
      on EDataModuleInterfaceUnavailable do
        raisedExpectedError := True;
    end;
    AssertTrue('A missing data-module interface must fail explicitly.',
      raisedExpectedError);
  finally
    GenealogyDataModuleAccess.GenealogyDataModule := previousDataModule;
    editFrame.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestDBCheckBoxExitPropagatesRefreshErrors;
var
  editFrame: TBearbeitenFrame;
  dataSet: TRecordingRefreshDataSet;
  fakeDataModule: IGenealogyDataModule;
  previousDataModule: IGenealogyDataModule;
  raisedExpectedError: Boolean;
begin
  Application.Initialize;
  previousDataModule := GenealogyDataModuleAccess.GenealogyDataModule;
  editFrame := TBearbeitenFrame.Create(nil);
  dataSet := TRecordingRefreshDataSet.Create(nil);
  dataSet.FieldDefs.Add('VALUE', ftString, 1);
  dataSet.CreateDataset;
  dataSet.RaiseOnRefresh := True;
  fakeDataModule := TFakeGenealogyDataModule.Create(dataSet);
  try
    editFrame.SetGenealogyDataModule(fakeDataModule);
    raisedExpectedError := False;
    try
      editFrame.DBCheckBox1Exit(editFrame.DBCheckBox1);
    except
      on ERefreshTestFailure do
        raisedExpectedError := True;
    end;

    AssertTrue('The checkbox handler must propagate refresh failures.',
      raisedExpectedError);
    AssertEquals('The failing refresh should still be dispatched once.',
      1, dataSet.RefreshCount);
  finally
    GenealogyDataModuleAccess.GenealogyDataModule := previousDataModule;
    fakeDataModule := nil;
    dataSet.Free;
    editFrame.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestDataModuleAdapterDelegatesTable1;
var
  dataModule: TGenealogyDataModule;
  adapter: IGenealogyDataModule;
  temporaryAdapter: ITemporaryDataModule;
  raisedExpectedError: Boolean;
begin
  Application.Initialize;
  dataModule := TGenealogyDataModule.Create(nil);
  try
    if dataModule.Table1Nummer = nil then
      dataModule.Table1Nummer := TIntegerField.Create(dataModule);
    if dataModule.Table1Vater = nil then
      dataModule.Table1Vater := TIntegerField.Create(dataModule);
    if dataModule.Table1Mutter = nil then
      dataModule.Table1Mutter := TIntegerField.Create(dataModule);
    adapter := CreateGenealogyDataModuleAdapter(dataModule);
    temporaryAdapter := CreateTemporaryDataModuleAdapter(dataModule);
    AssertTrue('The adapter should expose the current person table.',
      adapter.PersonenTable = dataModule.Table1);
    AssertTrue('The adapter should expose the person number field.',
      adapter.PersonenNummer = dataModule.Table1Nummer);
    AssertTrue('The adapter should expose the person father field.',
      adapter.PersonenVater = dataModule.Table1Vater);
    AssertTrue('The adapter should expose the person mother field.',
      adapter.PersonenMutter = dataModule.Table1Mutter);
    AssertTrue('The adapter should expose the person name field.',
      adapter.PersonenName = dataModule.Table1Name);
    AssertTrue('The adapter should expose the person given-name field.',
      adapter.PersonenVornamen = dataModule.Table1Vornamen);
    AssertTrue('The adapter should expose the person religion field.',
      adapter.PersonenReligion = dataModule.Table1Religion);
    AssertTrue('The adapter should expose the current marriage table.',
      adapter.EheTable = dataModule.Table5);
    AssertTrue('The adapter should expose the marriage Numr field.',
      adapter.EheNumr = dataModule.Table5Numr);
    AssertTrue('The adapter should expose the marriage Epnum field.',
      adapter.EheEpnum = dataModule.Table5Epnum);
    AssertTrue('The adapter should expose the read-only person check table.',
      adapter.PersonenPruefTable = dataModule.Table3);
    AssertTrue('The adapter should expose the read-only person browse table.',
      adapter.PersonenAuswahlTable = dataModule.Table17);
    AssertTrue('The adapter should expose the read-only marriage browse table.',
      adapter.EheAuswahlTable = dataModule.Table18);
    AssertTrue('The adapter should expose the read-only places table.',
      adapter.OrteTable = dataModule.Table13);
    AssertTrue('The adapter should expose the places Ort field.',
      adapter.OrteOrt = dataModule.Table13Ort);
    AssertFalse('The places index mapping must not open its dataset.',
      dataModule.Table13.Active);
    adapter.SetOrteIndex('ort_');
    AssertEquals('Ort', dataModule.Table13.IndexFieldNames);
    AssertFalse('Setting the places index must not open its dataset.',
      dataModule.Table13.Active);
    raisedExpectedError := False;
    try
      adapter.SetOrteIndex('unsupported');
    except
      on EUnsupportedGenealogyDataIndex do
        raisedExpectedError := True;
    end;
    AssertTrue('Unknown places indexes must fail explicitly.',
      raisedExpectedError);
    AssertTrue('The form adapter should implement the temporary-data contract.',
      temporaryAdapter <> nil);
  finally
    temporaryAdapter := nil;
    adapter := nil;
    dataModule.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestDataModuleAdapterRefusesAmbientTransaction;
var
  adapter: IGenealogyDataModule;
  connection: TSQLite3Connection;
  dataModule: TGenealogyDataModule;
  transaction: TSQLTransaction;
  details: TMarriageDetails;
  rejected: Boolean;
begin
  Application.Initialize;
  dataModule := TGenealogyDataModule.Create(nil);
  connection := TSQLite3Connection.Create(nil);
  transaction := TSQLTransaction.Create(nil);
  try
    connection.DatabaseName := ':memory:';
    connection.OpenFlags := [sofReadWrite, sofCreate, sofMemory];
    connection.Transaction := transaction;
    transaction.Database := connection;
    connection.Connected := True;
    dataModule.Table5.Transaction := transaction;
    dataModule.Table5.Database := connection;
    dataModule.Table5.ReadOnly := False;
    adapter := CreateGenealogyDataModuleAdapter(dataModule);

    transaction.StartTransaction;
    details := Default(TMarriageDetails);
    rejected := False;
    try
      adapter.WriteMarriagePair(1, 2, details);
    except
      on EDataModuleTransactionUnavailable do
        rejected := True;
    end;
    AssertTrue('A pre-existing transaction must not be commandeered.',
      rejected);
    AssertTrue('The pre-existing transaction must remain active.',
      transaction.Active);
  finally
    adapter := nil;
    if Assigned(dataModule.Table5) then
    begin
      dataModule.Table5.Transaction := nil;
      dataModule.Table5.Database := nil;
    end;
    dataModule.Free;
    if transaction.Active then
      transaction.Rollback;
    connection.Close;
    transaction.Free;
    connection.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestDataModuleAdapterRequiresConfiguredTransaction;
var
  adapter: IGenealogyDataModule;
  dataModule: TGenealogyDataModule;
  raisedExpectedError: Boolean;
begin
  Application.Initialize;
  dataModule := TGenealogyDataModule.Create(nil);
  try
    dataModule.Table5.ReadOnly := False;
    adapter := CreateGenealogyDataModuleAdapter(dataModule);
    raisedExpectedError := False;
    try
      adapter.WriteMarriagePair(1, 2, Default(TMarriageDetails));
    except
      on EDataModuleTransactionUnavailable do
        raisedExpectedError := True;
    end;
    AssertTrue('A missing Table5 transaction must fail explicitly.',
      raisedExpectedError);
  finally
    adapter := nil;
    dataModule.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestDataModuleAdapterRejectsMissingForm;
var
  raisedExpectedError: Boolean;
  adapter: IGenealogyDataModule;
  temporaryAdapter: ITemporaryDataModule;
begin
  raisedExpectedError := False;
  try
    adapter := CreateGenealogyDataModuleAdapter(nil);
  except
    on EDataModuleInterfaceUnavailable do
      raisedExpectedError := True;
  end;
  adapter := nil;
  AssertTrue('The adapter factory must reject an absent backing form.',
    raisedExpectedError);

  raisedExpectedError := False;
  try
    temporaryAdapter := CreateTemporaryDataModuleAdapter(nil);
  except
    on EDataModuleInterfaceUnavailable do
      raisedExpectedError := True;
  end;
  temporaryAdapter := nil;
  AssertTrue('The temporary adapter factory must reject an absent form.',
    raisedExpectedError);
end;

procedure TTestAHW52PersonEditFrame.TestDataModuleAdapterRejectsDestroyedForm;
var
  adapter: IGenealogyDataModule;
  temporaryAdapter: ITemporaryDataModule;
  dataModule: TGenealogyDataModule;
  details: TMarriageDetails;
  index: Integer;
  rejected: Boolean;
begin
  Application.Initialize;
  dataModule := TGenealogyDataModule.Create(nil);
  adapter := nil;
  temporaryAdapter := nil;
  try
    adapter := CreateGenealogyDataModuleAdapter(dataModule);
    temporaryAdapter := CreateTemporaryDataModuleAdapter(dataModule);
    FreeAndNil(dataModule);
    details := Default(TMarriageDetails);
    for index := 0 to 16 do
    begin
      rejected := False;
      try
        case index of
          0: adapter.WriteMarriagePair(1, 2, details);
          1: adapter.PersonenTable;
          2: adapter.PersonenNummer;
          3: adapter.PersonenVater;
          4: adapter.PersonenMutter;
          5: adapter.PersonenName;
          6: adapter.PersonenVornamen;
          7: adapter.PersonenReligion;
          8: adapter.EheTable;
          9: adapter.EheNumr;
          10: adapter.EheEpnum;
          11: adapter.PersonenPruefTable;
          12: adapter.PersonenAuswahlTable;
          13: adapter.EheAuswahlTable;
          14: adapter.OrteTable;
          15: adapter.OrteOrt;
          16: adapter.SetOrteIndex('ort_');
        end;
      except
        on EDataModuleInterfaceUnavailable do
          rejected := True;
      end;
      AssertTrue('Adapter operation ' + IntToStr(index) +
        ' must reject the destroyed module.', rejected);
    end;
  finally
    temporaryAdapter := nil;
    adapter := nil;
    dataModule.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.TestDataModuleAdapterCanBeReleasedBeforeForm;
var
  adapter: IGenealogyDataModule;
  temporaryAdapter: ITemporaryDataModule;
  dataModule: TGenealogyDataModule;
begin
  Application.Initialize;
  dataModule := TGenealogyDataModule.Create(nil);
  try
    adapter := CreateGenealogyDataModuleAdapter(dataModule);
    temporaryAdapter := CreateTemporaryDataModuleAdapter(dataModule);
    AssertTrue(adapter.PersonenTable = dataModule.Table1);
    adapter := nil;
    temporaryAdapter := nil;
    AssertTrue('Releasing adapters must leave the module usable.',
      dataModule.Table1 <> nil);
  finally
    dataModule.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.TestRetainedAdapterRejectsOldDestroyedForm;
var
  oldModule, newModule: TGenealogyDataModule;
  previousAdapter, oldAdapter: IGenealogyDataModule;
  rejected: Boolean;
begin
  Application.Initialize;
  oldModule := nil;
  newModule := nil;
  previousAdapter := GenealogyDataModuleAccess.GenealogyDataModule;
  try
    oldModule := TGenealogyDataModule.Create(nil);
    newModule := TGenealogyDataModule.Create(nil);
    oldAdapter := CreateGenealogyDataModuleAdapter(oldModule);
    GenealogyDataModuleAccess.GenealogyDataModule := oldAdapter;
    GenealogyDataModuleAccess.GenealogyDataModule :=
      CreateGenealogyDataModuleAdapter(newModule);
    FreeAndNil(oldModule);
    rejected := False;
    try
      oldAdapter.PersonenTable;
    except
      on EDataModuleInterfaceUnavailable do
        rejected := True;
    end;
    AssertTrue('A retained old adapter must reject its destroyed module.',
      rejected);
    AssertTrue('The replacement adapter still resolves its own module.',
      RequireGenealogyDataModule.PersonenTable = newModule.Table1);
  finally
    GenealogyDataModuleAccess.GenealogyDataModule := previousAdapter;
    oldAdapter := nil;
    oldModule.Free;
    newModule.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestTemporaryDataModuleCanBeSubstituted;
var
  fakeDataModule: ITemporaryDataModule;
  previousDataModule: ITemporaryDataModule;
begin
  previousDataModule := GenealogyDataModuleAccess.TemporaryDataModule;
  fakeDataModule := TFakeTemporaryDataModule.Create;
  try
    GenealogyDataModuleAccess.TemporaryDataModule := fakeDataModule;
    AssertTrue('The temporary-data interface should be independently replaceable.',
      RequireTemporaryDataModule = fakeDataModule);
  finally
    GenealogyDataModuleAccess.TemporaryDataModule := previousDataModule;
    fakeDataModule := nil;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestTemporaryDataModuleRequiresInitialization;
var
  previousDataModule: ITemporaryDataModule;
  raisedExpectedError: Boolean;
begin
  previousDataModule := GenealogyDataModuleAccess.TemporaryDataModule;
  try
    GenealogyDataModuleAccess.TemporaryDataModule := nil;
    raisedExpectedError := False;
    try
      RequireTemporaryDataModule;
    except
      on EDataModuleInterfaceUnavailable do
        raisedExpectedError := True;
    end;
    AssertTrue('An unset temporary-data contract must fail explicitly.',
      raisedExpectedError);
  finally
    GenealogyDataModuleAccess.TemporaryDataModule := previousDataModule;
  end;
end;

procedure TTestAHW52PersonEditFrame.RecordHostAction(Sender: TObject;
  Action: TPersonEditTabHostAction);
begin
  Inc(FHostActionCount);
  FLastAction := Ord(Action);
  FLastSender := Sender;
end;

procedure TTestAHW52PersonEditFrame.RecordSaveRequest(Sender: TObject);
begin
  FLastSender := Sender;
end;

procedure TTestAHW52PersonEditFrame.
  TestMainFormStreamsEditFrameAndRetainsBoundControls;
var
  mainForm: TForm1;
begin
  Application.Initialize;
  mainForm := TForm1.Create(nil);
  try
    AssertTrue('TabSheet2 should stream its production edit frame.',
      Assigned(mainForm.BearbeitenFrame));
    AssertTrue('The edit frame should be parented by TabSheet2.',
      mainForm.BearbeitenFrame.Parent = mainForm.TabSheet2);
    AssertEquals('The edit tab caption should remain unchanged.',
      'Bearbeiten', mainForm.TabSheet2.Caption);
    AssertEquals('The edit frame should own 68 active streamed controls.',
      68, mainForm.BearbeitenFrame.ComponentCount);
    AssertTrue('The unused developer-path file browsers must not be streamed.',
      (mainForm.BearbeitenFrame.FindComponent('FileListBox1') = nil) and
      (mainForm.BearbeitenFrame.FindComponent('FileListBox2') = nil));
    AssertEquals('DBEdit2 should retain its original data field.',
      'Vornamen', mainForm.BearbeitenFrame.DBEdit2.DataField);
    AssertEquals('dbcKistat should retain its original data field.',
      'Kistat', mainForm.BearbeitenFrame.dbcKistat.DataField);
    AssertTrue('DBEdit69 should retain its frame-owned reset binding.',
      mainForm.BearbeitenFrame.DBEdit69.OnChange =
        @mainForm.BearbeitenFrame.DBEdit69Change);
    AssertTrue('DBCheckBox1 should retain its frame-owned refresh binding.',
      mainForm.BearbeitenFrame.DBCheckBox1.OnExit =
        @mainForm.BearbeitenFrame.DBCheckBox1Exit);
    AssertTrue('DBGrid3 should retain its double-click binding.',
      Assigned(mainForm.BearbeitenFrame.DBGrid3.OnDblClick));
    AssertFalse('The transient lookup grid is hidden at startup.',
      mainForm.BearbeitenFrame.DBGrid3.Visible);
    AssertFalse('The transient lookup label is hidden at startup.',
      mainForm.BearbeitenFrame.Label81.Visible);
    AssertTrue('DBGrid3 should retain its key-down binding.',
      Assigned(mainForm.BearbeitenFrame.DBGrid3.OnKeyDown));
    AssertTrue('The grid should retain its lifecycle event bindings.',
      Assigned(mainForm.BearbeitenFrame.DBGrid3.OnExit));
    AssertTrue('The navigator should retain its before-action binding.',
      mainForm.BearbeitenFrame.DBNavigator1.BeforeAction =
        @mainForm.BearbeitenFrame.DBNavigator1BeforeAction);
    AssertTrue('The navigator save request should use the shared save workflow.',
      mainForm.BearbeitenFrame.OnSaveRequested = @mainForm.speich1);
    AssertTrue('Tab enter should dispatch through the frame.',
      mainForm.TabSheet2.OnEnter = @mainForm.BearbeitenFrame.TabSheet2Enter);
    AssertTrue('Tab exit should dispatch through the frame.',
      mainForm.TabSheet2.OnExit = @mainForm.BearbeitenFrame.TabSheet2Exit);
    AssertTrue('Tab show should dispatch through the frame.',
      mainForm.TabSheet2.OnShow = @mainForm.BearbeitenFrame.TabSheet2Show);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.TestFrameForwardsOnlyHostOwnedActions;
var
  editFrame: TBearbeitenFrame;
begin
  Application.Initialize;
  editFrame := TBearbeitenFrame.Create(nil);
  try
    FHostActionCount := 0;
    FLastAction := -1;
    FLastSender := nil;
    editFrame.OnHostAction := @RecordHostAction;
    editFrame.OnSaveRequested := @RecordSaveRequest;

    editFrame.TabSheet2Enter(editFrame);
    AssertEquals(1, FHostActionCount);
    AssertEquals(Ord(peaTabSheet2Enter), FLastAction);
    AssertTrue('Tab entry should preserve its original sender.',
      FLastSender = editFrame);

    GlobalVar_0061E0A0 := 'first synthetic value';
    GlobalVar_0061E0A4 := 'second synthetic value';
    GlobalVar_02535B58 := 'third synthetic value';
    editFrame.DBEdit69.OnChange(editFrame.DBEdit69);
    AssertEquals('The reset must not dispatch another host action.',
      Ord(peaTabSheet2Enter), FLastAction);
    AssertEquals(1, FHostActionCount);
    AssertTrue('The reset must not replace the active host sender.',
      FLastSender = editFrame);
    AssertEquals('', GlobalVar_0061E0A0);
    AssertEquals('', GlobalVar_0061E0A4);
    AssertEquals('', GlobalVar_02535B58);

    editFrame.DBEdit12Exit(editFrame.dbeTauftag);
    editFrame.DBEdit13Exit(editFrame.DBEdit13);
    editFrame.DBEdit20Exit(editFrame.dbeBegtag);
    editFrame.DBEdit21Exit(editFrame.DBEdit21);
    AssertEquals('Listing-only field exits should not dispatch to the host.',
      Ord(peaTabSheet2Enter), FLastAction);
    AssertEquals(1, FHostActionCount);
    AssertTrue('Inert exits should not replace the active host sender.',
      FLastSender = editFrame);

    editFrame.DBNavigator1.BeforeAction(editFrame.DBNavigator1, nbPost);
    AssertTrue('Navigator save request should preserve the navigator sender.',
      FLastSender = editFrame.DBNavigator1);
    AssertEquals('Navigator save should not dispatch through the tab host.',
      Ord(peaTabSheet2Enter), FLastAction);
    AssertEquals('Navigator save should not invoke the tab host action.',
      1, FHostActionCount);
  finally
    GlobalVar_0061E0A0 := '';
    GlobalVar_0061E0A4 := '';
    GlobalVar_02535B58 := '';
    editFrame.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestDBEdit69ChangeResetsSharedStateWithoutHostDispatch;
var
  editFrame: TBearbeitenFrame;
begin
  Application.Initialize;
  editFrame := TBearbeitenFrame.Create(nil);
  try
    FLastAction := -1;
    FLastSender := nil;
    editFrame.OnHostAction := @RecordHostAction;
    GlobalVar_0061E0A0 := 'search state one';
    GlobalVar_0061E0A4 := 'search state two';
    GlobalVar_02535B58 := 'shared image state';

    editFrame.DBEdit69Change(editFrame.DBEdit69);

    AssertEquals('DBEdit69Change should not call the host dispatcher.',
      -1, FLastAction);
    AssertEquals('', GlobalVar_0061E0A0);
    AssertEquals('', GlobalVar_0061E0A4);
    AssertEquals('', GlobalVar_02535B58);
  finally
    GlobalVar_0061E0A0 := '';
    GlobalVar_0061E0A4 := '';
    GlobalVar_02535B58 := '';
    editFrame.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestGridEscapeAndExitBehaviorStaysInsideFrame;
var
  mainForm: TForm1;
  editFrame: TBearbeitenFrame;
  key: Word;
begin
  Application.Initialize;
  mainForm := TForm1.Create(nil);
  try
    editFrame := mainForm.BearbeitenFrame;

    editFrame.DBGrid3.Visible := True;
    editFrame.Label81.Visible := True;
    editFrame.DBGrid3Exit(editFrame.DBGrid3);
    AssertFalse(editFrame.DBGrid3.Visible);
    AssertFalse(editFrame.Label81.Visible);
    AssertTrue('Leaving the grid should focus dbcKistat on the form.',
      mainForm.ActiveControl = editFrame.dbcKistat);

    editFrame.DBGrid3.Visible := True;
    editFrame.Label81.Visible := True;
    editFrame.dbcKistat.Text := 'synthetic value';
    key := VK_ESCAPE;
    editFrame.DBGrid3KeyDown(editFrame.DBGrid3, key, []);
    AssertEquals('', editFrame.dbcKistat.Text);
    AssertFalse(editFrame.DBGrid3.Visible);
    AssertFalse(editFrame.Label81.Visible);
    AssertTrue('Escape should focus dbcKistat on the form.',
      mainForm.ActiveControl = editFrame.dbcKistat);
    AssertEquals('The frame should not consume the Escape key.',
      VK_ESCAPE, key);

    editFrame.StringGrid5.Visible := True;
    key := VK_ESCAPE;
    editFrame.StringGrid5KeyDown(editFrame.StringGrid5, key, []);
    AssertFalse(editFrame.StringGrid5.Visible);
    AssertEquals('The string grid handler should not consume Escape.',
      VK_ESCAPE, key);

    editFrame.StringGrid5.Visible := True;
    key := Ord('A');
    editFrame.StringGrid5KeyDown(editFrame.StringGrid5, key, []);
    AssertTrue('Ordinary keys should leave the string grid visible.',
      editFrame.StringGrid5.Visible);
    AssertEquals(Ord('A'), key);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestEditTabShowAndFormActivationFocusPrimaryField;
var
  mainForm: TForm1;
begin
  Application.Initialize;
  mainForm := TForm1.Create(nil);
  try
    mainForm.TabSheet2.OnShow(mainForm.TabSheet2);
    AssertTrue('Showing the edit tab should focus its primary field locally.',
      mainForm.ActiveControl = mainForm.BearbeitenFrame.DBEdit2);
    mainForm.ActiveControl := nil;
    mainForm.FormActivate(mainForm);
    AssertTrue('Form activation should focus the primary field locally.',
      mainForm.ActiveControl = mainForm.BearbeitenFrame.DBEdit2);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.TestConfiguredReadOnlyHostSuppressesLegacyActions;
var
  MainForm: TForm1;
  EditFrame: TBearbeitenFrame;
  Context: TMemo;
  PreviousControl: TWinControl;
  I: Integer;
  Key: Word;
begin
  Application.Initialize;
  MainForm := TForm1.Create(nil);
  try
    EditFrame := MainForm.BearbeitenFrame;
    FHostActionCount := 0;
    FLastSender := nil;
    EditFrame.OnHostAction := @RecordHostAction;
    EditFrame.OnSaveRequested := @RecordSaveRequest;
    MainForm.OnActivate := nil;
    MainForm.Show;
    MainForm.PageControl1.ActivePage := MainForm.TabSheet2;
    Application.ProcessMessages;
    MainForm.ActiveControl := EditFrame.DBCheckBox1;
    AssertTrue(MainForm.ActiveControl = EditFrame.DBCheckBox1);
    FHostActionCount := 0;
    FLastSender := nil;
    EditFrame.BindReadOnlyChildren(nil, nil);
    Context := EditFrame.FindComponent('ReadOnlyPersonContext') as TMemo;
    AssertNotNull(Context);
    AssertTrue(Context.ReadOnly);
    AssertFalse('The compatibility memo is hidden behind the visual layout.',
      Context.Visible);
    AssertFalse('The compatibility child grid is hidden behind the visual grid.',
      EditFrame.StringGrid2.Visible);
    AssertTrue('The visual name field is shown read-only.',
      (EditFrame.FindComponent('ReadOnlyNameEdit') as TEdit).Visible);
    AssertTrue((EditFrame.FindComponent('ReadOnlyNameEdit') as TEdit).ReadOnly);
    AssertTrue(EditFrame.DBEdit2.Visible and EditFrame.DBEdit2.ReadOnly);
    AssertEquals('Vornamen eingeben', EditFrame.DBEdit2.TextHint);
    AssertEquals('Geburtsort eingeben', EditFrame.ComboBox6.TextHint);
    AssertTrue('Place combos stream as reference text-hint combos.',
      EditFrame.ComboBox6 is TTextHintDBComboBox);
    AssertEquals('Name eingeben',
      (EditFrame.FindComponent('ReadOnlyNameEdit') as TEdit).TextHint);
    AssertTrue(EditFrame.StringGrid1.Visible);
    AssertTrue((EditFrame.FindComponent('ReadOnlyChildGrid') as TStringGrid).Visible);
    AssertTrue((EditFrame.FindComponent('ReadOnlyChildGrid') as TStringGrid).ShowHint);
    AssertTrue(Pos('A = adoptiert',
      (EditFrame.FindComponent('ReadOnlyChildGrid') as TStringGrid).Hint) = 1);
    AssertFalse(EditFrame.DBGrid3.Visible);
    AssertTrue('The person image area stays visible like the reference.',
      EditFrame.Image1.Visible);
    AssertFalse('The image switch stays hidden without an image.',
      EditFrame.UpDown1.Visible);
    AssertFalse(EditFrame.DBEdit69.Visible);
    AssertFalse(EditFrame.Memo1.Visible);
    EditFrame.TabSheet2Enter(EditFrame);
    EditFrame.DBNavigator1BeforeAction(EditFrame.DBNavigator1, nbPost);
    AssertEquals(0, FHostActionCount);
    AssertTrue(FLastSender = nil);
    EditFrame.DBCheckBox1Exit(EditFrame.DBCheckBox1);
    GlobalVar_0061E0A0 := 'read-only sentinel';
    EditFrame.DBEdit69Change(EditFrame.DBEdit69);
    AssertEquals('read-only sentinel', GlobalVar_0061E0A0);
    EditFrame.ShowSearchGrid;
    EditFrame.ShowProgress;
    AssertFalse(EditFrame.StringGrid5.Visible);
    AssertFalse(EditFrame.Label18.Visible);
    AssertFalse(EditFrame.Label19.Visible);
    Key := VK_ESCAPE;
    EditFrame.DBGrid3KeyDown(EditFrame.DBGrid3, Key, []);
    EditFrame.DBGrid3Exit(EditFrame.DBGrid3);
    AssertEquals(VK_ESCAPE, Key);
    Application.ProcessMessages;
    AssertTrue('The read-only name field should be focusable.',
      (EditFrame.FindComponent('ReadOnlyNameEdit') as TEdit).CanFocus);
    EditFrame.FocusPrimaryField;
    AssertTrue(MainForm.ActiveControl =
      (EditFrame.FindComponent('ReadOnlyNameEdit') as TEdit));
    MainForm.PageControl1.ActivePage := MainForm.TabSheet1;
    Application.ProcessMessages;
    MainForm.ActiveControl := MainForm.AuswahlFrame.DBGrid1;
    PreviousControl := MainForm.ActiveControl;
    MainForm.FormActivate(MainForm);
    AssertTrue('Activating another tab must not steal focus.',
      MainForm.ActiveControl = PreviousControl);
    MainForm.Hide;
  finally
    GlobalVar_0061E0A0 := '';
    MainForm.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.TestUnparentedFocusRaisesExplicitError;
var
  editFrame: TBearbeitenFrame;
  raisedExpectedError: Boolean;
begin
  Application.Initialize;
  editFrame := TBearbeitenFrame.Create(nil);
  try
    raisedExpectedError := False;
    try
      editFrame.FocusPrimaryField;
    except
      on EInvalidOperation do
        raisedExpectedError := True;
    end;
    AssertTrue('Focus requests without a containing form must fail explicitly.',
      raisedExpectedError);
  finally
    editFrame.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52PersonEditFrame);

end.
