unit tst_AHW52_Unit21FokoPreviewTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52Unit21FokoPreview = class(TTestCase)
  published
    procedure TestButtonDispatchesCallerDatasetToInjectedWorkflow;
    procedure TestWorkflowPreparesEmbeddedTemplateWithoutOpeningPreviewUI;
    procedure TestBindingGuardsReportAndConfirmedDeletion;
    procedure TestMissingAndMismatchedBindingsAreRejected;
    procedure TestStreamedGridRejectsChangedModule;
    procedure TestReentrantPreviewIsRejectedAndGuardIsReset;
    procedure TestDestroyReleasesOwnedSnapshotOnly;
    procedure TestStreamedFormRecreationPreservesModuleAndCounter;
    procedure TestSuspendedHandlersAndSyntheticRollback;
    procedure TestConfirmationKeepsHandlersBusyAndRecovers;
    procedure TestPreviewKeepsHandlersBusy;
    procedure TestGridObservationRejectsUnavailableBindings;
    procedure TestGridObservationPreservesSyntheticEdits;
    procedure TestGridObservationDetectsActiveEditor;
    procedure TestGridFocusObservationAndRestoration;
    procedure TestDisabledGridDoesNotStopQueuedCallback;
    procedure TestPostedGridKeyAcrossDisable;
    procedure TestGridExitFailureAndRestoration;
    procedure TestPendingEditorAcrossDisable;
    procedure TestNativeGtkInsertKey;
    procedure TestPostedWindowsInsertKeyWhileDisabled;
    procedure TestNativeGtkQueuedInsertAndFocusChanges;
    procedure TestSyntheticGridKeyGateOnWindows;
  end;

implementation

uses
  SysUtils, Classes, DB, BufDataset, FokoListReport, FokoListReportWorkflow, LR_Class,
  ReportPdfContracts, Unit21, GenealogyDataModule, cmp_SQLTable, DBGrids,
  DBParadoxConnection, Dbf, SQLDB, SQLite3Conn, Forms, Controls, StdCtrls,
  LCLIntf, LCLType, LMessages
  {$IFDEF LCLGTK2}, Dynlibs{$ENDIF};

{$IFDEF LCLGTK2}
function gtk_widget_get_window(Widget: Pointer): Pointer; cdecl;
  external 'libgtk-x11-2.0.so.0';
function gdk_x11_drawable_get_xid(Drawable: Pointer): PtrUInt; cdecl;
  external 'libgdk-x11-2.0.so.0';
function gdk_display_get_default: Pointer; cdecl;
  external 'libgdk-x11-2.0.so.0';
function gdk_x11_display_get_xdisplay(Display: Pointer): Pointer; cdecl;
  external 'libgdk-x11-2.0.so.0';
function XOpenDisplay(DisplayName: PChar): Pointer; cdecl; external 'libX11.so.6';
function XCloseDisplay(Display: Pointer): LongInt; cdecl; external 'libX11.so.6';
function XKeysymToKeycode(Display: Pointer; KeySym: PtrUInt): Byte; cdecl;
  external 'libX11.so.6';
function XSetInputFocus(Display: Pointer; Window: PtrUInt; RevertTo: LongInt;
  Time: PtrUInt): LongInt; cdecl; external 'libX11.so.6';
function XSync(Display: Pointer; Discard: LongInt): LongInt; cdecl;
  external 'libX11.so.6';
function XCheckTypedWindowEvent(Display: Pointer; Window: PtrUInt;
  EventType: LongInt; Event: Pointer): LongInt; cdecl; external 'libX11.so.6';
function XPutBackEvent(Display, Event: Pointer): LongInt; cdecl;
  external 'libX11.so.6';

type
  TXTestFakeKeyEvent = function(Display: Pointer; Keycode: Cardinal;
    IsPress: LongInt; Delay: PtrUInt): LongInt; cdecl;
{$ENDIF}

type
  TRecordingFokoWorkflow = class(TInterfacedObject,
    IFokoListReportWorkflow)
  public
    CallCount: Integer;
    ReceivedDataSet: TDataSet;
    procedure Preview(ADataSet: TDataSet);
    procedure ExportToPdf(ADataSet: TDataSet;
      const AMetadata: TReportPdfMetadata; const AFileName: string;
      const AWriter: IReportPdfWriter);
  end;

  TRecordingFokoPreviewPresenter = class(TInterfacedObject,
    IFokoListReportPreviewPresenter)
  public
    CallCount: Integer;
    PreparedPageCount: Integer;
    TemplatePageCount: Integer;
    HasRecoveredNameCaption: Boolean;
    HasRecoveredNameField: Boolean;
    procedure ShowPreparedReport(AReport: TfrReport);
  end;

  TTestableForm21 = class(TForm21)
  private
    FTestDataSet: TDataSet;
  protected
    function GetFokoReportDataSet: TDataSet; override;
  public
    constructor CreateForTest(ADataSet: TDataSet);
  end;

  TBindingTestForm21 = class(TForm21)
  public
    function ActiveFokoDataSet: TDataSet;
    procedure DeleteConfirmed(const ExpectedDataSet: TDataSet);
    function AcquireReportDataSet: TDataSet;
  end;

  TConfirmationTestForm21 = class(TBindingTestForm21)
  public
    PromptCount: Integer;
    ConfirmResult, ProbeBusy, SuspensionRejected, NestedPreviewRejected: Boolean;
    RaiseOnConfirm: Boolean;
    CandidateDuringConfirm: TGenealogyDataModule;
  protected
    function ConfirmFokoDeletion: Boolean; override;
  end;

  TReentrantFokoWorkflow = class(TInterfacedObject, IFokoListReportWorkflow)
  public
    Form: TForm21;
    CallCount: Integer;
    TryNested, NestedRejected, DataSetSurvived, RaiseOnPreview: Boolean;
    ProbeBusy, SuspensionRejected, NestedDeleteRejected: Boolean;
    procedure Preview(ADataSet: TDataSet);
    procedure ExportToPdf(ADataSet: TDataSet;
      const AMetadata: TReportPdfMetadata; const AFileName: string;
      const AWriter: IReportPdfWriter);
  end;

  TRemovalObserver = class(TComponent)
  public
    Target: TComponent;
    Removed: Boolean;
  protected
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
  end;

  TDataSetActionCounter = class
    Posts, Cancels: Integer;
    procedure BeforePost(DataSet: TDataSet);
    procedure BeforeCancel(DataSet: TDataSet);
  end;

  TInspectableDBGrid = class(TDBGrid)
  protected
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    PostedKeyCount, KeyDownCount, InsertKeyCount, DownKeyCount: Integer;
    BlockedInsertCount: Integer;
    SuppressKeys: Boolean;
    LastKeyEnabled: Boolean;
    procedure WndProc(var Message: TLMessage); override;
    function ActiveEditor: TWinControl;
  end;

  TQueuedGridProbe = class
  public
    DataSet: TDataSet;
    CallCount: Integer;
    procedure ChangeSyntheticData(Data: PtrInt);
  end;

  TFailingEnabledProbe = class
    procedure EnabledChanged(Sender: TObject);
  end;

  TKeyProbe = class
    Inserts: Integer;
    procedure KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

  TExitProbe = class
    Count: Integer;
    Fail: Boolean;
    DataSet: TDataSet;
    procedure GridExit(Sender: TObject);
  end;

procedure TExitProbe.GridExit(Sender: TObject);
begin
  Inc(Count);
  if Fail then
  begin
    DataSet.Edit;
    DataSet.FieldByName('name').AsString := 'exit callback edit';
    raise EAbort.Create('Synthetic grid-exit failure');
  end;
end;

procedure TInspectableDBGrid.WndProc(var Message: TLMessage);
begin
  if (Message.Msg = LM_KEYDOWN) and (Message.wParam = VK_F2) then
  begin
    Inc(PostedKeyCount);
    LastKeyEnabled := Enabled;
  end;
  inherited WndProc(Message);
end;

procedure TInspectableDBGrid.KeyDown(var Key: Word; Shift: TShiftState);
begin
  if Key = VK_INSERT then
  begin
    Inc(InsertKeyCount);
    if SuppressKeys then
      Inc(BlockedInsertCount);
  end;
  if Key = VK_DOWN then
    Inc(DownKeyCount);
  if Key = VK_F2 then
  begin
    Inc(KeyDownCount);
    LastKeyEnabled := Enabled;
  end;
  if SuppressKeys then
  begin
    Key := 0;
    Exit;
  end;
  inherited KeyDown(Key, Shift);
end;

procedure TKeyProbe.KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_INSERT then
    Inc(Inserts);
end;

procedure TFailingEnabledProbe.EnabledChanged(Sender: TObject);
begin
  if not TControl(Sender).Enabled then
    raise EAbort.Create('Synthetic grid-disable failure');
end;

procedure TQueuedGridProbe.ChangeSyntheticData(Data: PtrInt);
begin
  Inc(CallCount);
  DataSet.Edit;
  DataSet.FieldByName('name').AsString := 'queued synthetic edit';
end;

function TInspectableDBGrid.ActiveEditor: TWinControl;
begin
  Result := Editor;
end;

procedure TDataSetActionCounter.BeforePost(DataSet: TDataSet);
begin
  Inc(Posts);
end;

procedure TDataSetActionCounter.BeforeCancel(DataSet: TDataSet);
begin
  Inc(Cancels);
end;

procedure TRemovalObserver.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = Target) then
    Removed := True;
end;

procedure TReentrantFokoWorkflow.Preview(ADataSet: TDataSet);
begin
  Inc(CallCount);
  if ProbeBusy then
  begin
    SuspensionRejected := not Form.TrySuspendReportAndDelete;
    if not SuspensionRejected then
      Form.ResumeReportAndDelete;
    try
      Form.Zeilelschen1Click(nil);
    except
      on EInvalidOperation do NestedDeleteRejected := True;
    end;
  end;
  if TryNested then
  begin
    TryNested := False;
    try
      Form.SpeedButton2Click(nil);
    except
      on EInvalidOperation do NestedRejected := True;
    end;
    DataSetSurvived := ADataSet.Active;
  end;
  if RaiseOnPreview then
    raise EAbort.Create('Synthetic preview failure');
end;

function TConfirmationTestForm21.ConfirmFokoDeletion: Boolean;
begin
  Inc(PromptCount);
  if ProbeBusy then
  begin
    SuspensionRejected := not TrySuspendReportAndDelete;
    if not SuspensionRejected then
      ResumeReportAndDelete;
    try
      SpeedButton2Click(nil);
    except
      on EInvalidOperation do NestedPreviewRejected := True;
    end;
  end;
  if CandidateDuringConfirm <> nil then
    DataModule2 := CandidateDuringConfirm;
  if RaiseOnConfirm then
    raise EAbort.Create('Synthetic confirmation failure');
  Result := ConfirmResult;
end;

procedure TReentrantFokoWorkflow.ExportToPdf(ADataSet: TDataSet;
  const AMetadata: TReportPdfMetadata; const AFileName: string;
  const AWriter: IReportPdfWriter);
begin
  raise Exception.Create('Unexpected PDF export.');
end;

function TBindingTestForm21.ActiveFokoDataSet: TDataSet;
begin
  Result := RequireActiveFokoDataSet;
end;

procedure TBindingTestForm21.DeleteConfirmed(const ExpectedDataSet: TDataSet);
begin
  DeleteConfirmedFokoRow(ExpectedDataSet);
end;

function TBindingTestForm21.AcquireReportDataSet: TDataSet;
begin
  Result := GetFokoReportDataSet;
end;

function CreateSyntheticModule: TGenealogyDataModule;
begin
  Result := TGenealogyDataModule.CreateNew(nil);
  Result.Table20 := TSQLTable.Create(Result);
  Result.DataSource20 := TDataSource.Create(Result);
  Result.DataSource20.DataSet := Result.Table20;
end;

function CreateInMemoryGridModule(IncludeSecondRow: Boolean = False): TGenealogyDataModule;
var
  connection: TSQLite3Connection;
  transaction: TSQLTransaction;
begin
  Result := CreateSyntheticModule;
  try
    connection := TSQLite3Connection.Create(Result);
    transaction := TSQLTransaction.Create(Result);
    connection.DatabaseName := ':memory:';
    connection.OpenFlags := [sofReadWrite, sofCreate, sofMemory];
    connection.Transaction := transaction;
    transaction.Database := connection;
    connection.Connected := True;
    connection.ExecuteDirect(
      'create table foko (id integer primary key, name varchar(40))');
    connection.ExecuteDirect(
      'insert into foko (id, name) values (1, ''synthetic'')');
    if IncludeSecondRow then
      connection.ExecuteDirect(
        'insert into foko (id, name) values (2, ''synthetic second'')');
    transaction.Commit;
    Result.Table20.Database := connection;
    Result.Table20.Transaction := transaction;
    Result.Table20.TableName := 'foko';
    Result.Table20.Open;
  except
    Result.Free;
    raise;
  end;
end;

procedure TRecordingFokoWorkflow.Preview(ADataSet: TDataSet);
begin
  Inc(CallCount);
  ReceivedDataSet := ADataSet;
end;

procedure TRecordingFokoWorkflow.ExportToPdf(ADataSet: TDataSet;
  const AMetadata: TReportPdfMetadata; const AFileName: string;
  const AWriter: IReportPdfWriter);
begin
  raise Exception.Create(
    'PDF export is not supported by the recording preview workflow.');
end;

procedure TRecordingFokoPreviewPresenter.ShowPreparedReport(
  AReport: TfrReport);
var
  reportObject: TfrObject;
begin
  Inc(CallCount);
  PreparedPageCount := AReport.EMFPages.Count;
  TemplatePageCount := AReport.Pages.Count;
  reportObject := AReport.Pages[0].FindObject('NameCaption');
  if reportObject is TfrMemoView then
    HasRecoveredNameCaption :=
      Pos('Name', TfrMemoView(reportObject).Memo.Text) > 0;
  reportObject := AReport.Pages[0].FindObject('NameField');
  if reportObject is TfrMemoView then
    HasRecoveredNameField :=
      Pos('Table20."NAME"', TfrMemoView(reportObject).Memo.Text) > 0;
end;

constructor TTestableForm21.CreateForTest(ADataSet: TDataSet);
begin
  CreateNew(nil);
  FTestDataSet := ADataSet;
end;

function TTestableForm21.GetFokoReportDataSet: TDataSet;
begin
  Result := FTestDataSet;
end;

function CreateSyntheticTable20: TBufDataset;
begin
  Result := TBufDataset.Create(nil);
  Result.Name := 'Table20';
  Result.FieldDefs.Add('STAAT', ftString, 10);
  Result.FieldDefs.Add('PLZ_KZ', ftString, 10);
  Result.FieldDefs.Add('ORT', ftString, 80);
  Result.FieldDefs.Add('TER', ftString, 10);
  Result.FieldDefs.Add('MK', ftString, 10);
  Result.FieldDefs.Add('VON', ftString, 20);
  Result.FieldDefs.Add('BIS', ftString, 20);
  Result.FieldDefs.Add('NAME', ftString, 100);
  Result.FieldDefs.Add('BEKENN', ftString, 20);
  Result.CreateDataset;
  Result.Open;
  Result.AppendRecord(['DE', '12345', 'Synthetic Town', '01', 'A', '1900',
    '1950', 'Synthetic Person', 'TEST-001']);
  Result.AppendRecord(['AT', '54321', 'Sample City', '02', 'B', '1910',
    '1960', 'Example Person', 'TEST-002']);
end;

procedure TTestAHW52Unit21FokoPreview.
  TestButtonDispatchesCallerDatasetToInjectedWorkflow;
var
  dataSet: TBufDataset;
  form: TTestableForm21;
  workflowObject: TRecordingFokoWorkflow;
  workflow: IFokoListReportWorkflow;
begin
  dataSet := CreateSyntheticTable20;
  form := TTestableForm21.CreateForTest(dataSet);
  workflowObject := TRecordingFokoWorkflow.Create;
  workflow := workflowObject;
  try
    form.ReportPreviewWorkflow := workflow;
    form.SpeedButton2Click(nil);
    AssertEquals(1, workflowObject.CallCount);
    AssertTrue('The FOKO button must pass the active caller dataset.',
      workflowObject.ReceivedDataSet = dataSet);
  finally
    form.Free;
    workflow := nil;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.
  TestWorkflowPreparesEmbeddedTemplateWithoutOpeningPreviewUI;
var
  dataSet: TBufDataset;
  workflow: IFokoListReportWorkflow;
  presenterObject: TRecordingFokoPreviewPresenter;
  presenter: IFokoListReportPreviewPresenter;
  currentIdentifier: string;
begin
  dataSet := CreateSyntheticTable20;
  currentIdentifier := dataSet.FieldByName('BEKENN').AsString;
  presenterObject := TRecordingFokoPreviewPresenter.Create;
  presenter := presenterObject;
  workflow := TFokoListReportWorkflow.Create(presenter);
  try
    workflow.Preview(dataSet);
    AssertEquals(1, presenterObject.CallCount);
    AssertEquals(1, presenterObject.TemplatePageCount);
    AssertTrue('The embedded report should prepare synthetic report pages.',
      presenterObject.PreparedPageCount > 0);
    AssertTrue('The embedded layout should contain the recovered caption.',
      presenterObject.HasRecoveredNameCaption);
    AssertTrue('The embedded layout should bind the recovered NAME field.',
      presenterObject.HasRecoveredNameField);
    AssertTrue('The report workflow must preserve caller dataset ownership.',
      dataSet.Active);
    AssertEquals(currentIdentifier,
      dataSet.FieldByName('BEKENN').AsString);
  finally
    workflow := nil;
    presenter := nil;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.
  TestBindingGuardsReportAndConfirmedDeletion;
var
  oldModule, moduleA, moduleB: TGenealogyDataModule;
  form: TBindingTestForm21;
  workflowObject: TRecordingFokoWorkflow;
  workflow: IFokoListReportWorkflow;
  rejected: Boolean;
begin
  oldModule := DataModule2;
  moduleA := CreateSyntheticModule;
  moduleB := CreateSyntheticModule;
  form := TBindingTestForm21.CreateNew(nil);
  form.DBGrid1 := TDBGrid.Create(form);
  workflowObject := TRecordingFokoWorkflow.Create;
  workflow := workflowObject;
  try
    DataModule2 := moduleA;
    form.DBGrid1.DataSource := moduleA.DataSource20;
    form.ReportPreviewWorkflow := workflow;
    AssertTrue(form.ActiveFokoDataSet = moduleA.Table20);
    form.SpeedButton2Click(nil);
    AssertEquals(1, workflowObject.CallCount);
    AssertTrue(workflowObject.ReceivedDataSet = moduleA.Table20);

    DataModule2 := moduleB;
    rejected := False;
    try
      form.SpeedButton2Click(nil);
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('A report must reject a stale grid binding.', rejected);
    AssertEquals(1, workflowObject.CallCount);
    rejected := False;
    try
      form.DeleteConfirmed(moduleA.Table20);
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('A stale grid must not delete from the new module.', rejected);

    form.DBGrid1.DataSource := moduleB.DataSource20;
    rejected := False;
    try
      form.DeleteConfirmed(moduleA.Table20);
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('A changed dataset must not be deleted after confirmation.',
      rejected);
    form.SpeedButton2Click(nil);
    AssertEquals(2, workflowObject.CallCount);
    AssertTrue(workflowObject.ReceivedDataSet = moduleB.Table20);
  finally
    DataModule2 := oldModule;
    form.Free;
    workflow := nil;
    moduleB.Free;
    moduleA.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.
  TestMissingAndMismatchedBindingsAreRejected;
var
  oldModule, moduleA: TGenealogyDataModule;
  form: TBindingTestForm21;

  procedure CheckRejected;
  var
    rejected: Boolean;
  begin
    rejected := False;
    try
      form.ActiveFokoDataSet;
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('An incomplete FOKO binding must be rejected.', rejected);
  end;

begin
  oldModule := DataModule2;
  moduleA := CreateSyntheticModule;
  form := TBindingTestForm21.CreateNew(nil);
  try
    DataModule2 := nil;
    CheckRejected;
    DataModule2 := moduleA;
    CheckRejected;
    form.DBGrid1 := TDBGrid.Create(form);
    CheckRejected;
    form.DBGrid1.DataSource := moduleA.DataSource20;
    moduleA.DataSource20.DataSet := nil;
    CheckRejected;
    moduleA.DataSource20.DataSet := moduleA.Table20;
    AssertTrue(form.ActiveFokoDataSet = moduleA.Table20);
  finally
    DataModule2 := oldModule;
    form.Free;
    moduleA.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.TestStreamedGridRejectsChangedModule;
var
  oldModule, moduleA, moduleB: TGenealogyDataModule;
  form: TForm21;
  rejected: Boolean;
begin
  oldModule := DataModule2;
  moduleA := TGenealogyDataModule.Create(nil);
  moduleB := CreateSyntheticModule;
  form := nil;
  try
    DataModule2 := moduleA;
    form := TForm21.Create(nil);
    AssertTrue('The streamed grid must reference the original data source.',
      form.DBGrid1.DataSource = moduleA.DataSource20);
    DataModule2 := moduleB;
    rejected := False;
    try
      form.SpeedButton2Click(nil);
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('The streamed form must reject the changed module.', rejected);
  finally
    DataModule2 := oldModule;
    form.Free;
    moduleB.Free;
    moduleA.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.
  TestReentrantPreviewIsRejectedAndGuardIsReset;
var
  dataSet: TBufDataset;
  form: TTestableForm21;
  workflowObject: TReentrantFokoWorkflow;
  workflow: IFokoListReportWorkflow;
  failed: Boolean;
begin
  dataSet := CreateSyntheticTable20;
  form := TTestableForm21.CreateForTest(dataSet);
  workflowObject := TReentrantFokoWorkflow.Create;
  workflow := workflowObject;
  try
    workflowObject.Form := form;
    workflowObject.TryNested := True;
    workflowObject.RaiseOnPreview := True;
    form.ReportPreviewWorkflow := workflow;
    failed := False;
    try
      form.SpeedButton2Click(nil);
    except
      on EAbort do failed := True;
    end;
    AssertTrue('The workflow failure must propagate.', failed);
    AssertTrue('Nested preview must be rejected.', workflowObject.NestedRejected);
    AssertTrue('The outer dataset must remain active.',
      workflowObject.DataSetSurvived);
    AssertEquals(1, workflowObject.CallCount);
    workflowObject.RaiseOnPreview := False;
    form.SpeedButton2Click(nil);
    AssertEquals('A later preview must be allowed after failure.',
      2, workflowObject.CallCount);
    AssertTrue('The borrowed dataset remains caller-owned.', dataSet.Active);
  finally
    form.Free;
    workflow := nil;
    dataSet.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.TestDestroyReleasesOwnedSnapshotOnly;
const
  Names: array[0..13] of string = ('GV', 'MNR', 'NAME', 'BEKENN', 'STAAT',
    'PLZ_KZ', 'ORT', 'TER', 'MK', 'VON', 'BIS', 'ZTRL', 'KORRDAT', 'STD');
  Sizes: array[0..13] of Integer = (3, 4, 32, 2, 3, 6, 24, 3, 2, 4, 4, 1, 8, 1);
var
  oldModule, moduleA: TGenealogyDataModule;
  form: TBindingTestForm21;
  table: TDbf;
  fileStream: TFileStream;
  connection: TDBParadoxConnection;
  snapshot: TDataSet;
  snapshotObserver, moduleObserver: TRemovalObserver;
  workflowObject: TReentrantFokoWorkflow;
  workflow: IFokoListReportWorkflow;
  directoryName, fileName: string;
  id: TGUID;
  languageId: Byte;
  i: Integer;
begin
  if CreateGUID(id) <> 0 then
    raise Exception.Create('Unable to allocate a synthetic DBF directory.');
  directoryName := IncludeTrailingPathDelimiter(GetTempDir) +
    'AhnWin52-Unit21-' + GUIDToString(id);
  if not CreateDir(directoryName) then
    raise Exception.Create('Unable to create the synthetic DBF directory.');
  fileName := IncludeTrailingPathDelimiter(directoryName) + 'FOKO.DBF';
  oldModule := DataModule2;
  moduleA := nil;
  form := nil;
  snapshotObserver := nil;
  moduleObserver := nil;
  try
    table := TDbf.Create(nil);
    try
      table.FilePath := IncludeTrailingPathDelimiter(directoryName);
      table.TableName := 'FOKO.DBF';
      table.TableLevel := 3;
      table.LanguageID := $0F;
      for i := Low(Names) to High(Names) do
        table.FieldDefs.Add(Names[i], ftString, Sizes[i]);
      table.CreateTable;
    finally
      table.Free;
    end;
    { TDbf creation did not persist the requested language ID. }
    fileStream := TFileStream.Create(fileName, fmOpenReadWrite);
    try
      fileStream.Position := 29;
      languageId := $0F;
      fileStream.WriteBuffer(languageId, SizeOf(languageId));
    finally
      fileStream.Free;
    end;
    moduleA := CreateSyntheticModule;
    connection := TDBParadoxConnection.Create(moduleA);
    connection.DatabaseName := directoryName;
    moduleA.Table20.Database := connection;
    moduleA.Table20.TableName := 'FOKO.DBF';
    DataModule2 := moduleA;
    form := TBindingTestForm21.CreateNew(nil);
    form.DBGrid1 := TDBGrid.Create(form);
    form.DBGrid1.DataSource := moduleA.DataSource20;
    workflowObject := TReentrantFokoWorkflow.Create;
    workflow := workflowObject;
    workflowObject.Form := form;
    workflowObject.TryNested := True;
    form.ReportPreviewWorkflow := workflow;
    form.SpeedButton2Click(nil);
    AssertTrue('The nested DBF preview must be rejected.',
      workflowObject.NestedRejected);
    AssertTrue('The outer DBF snapshot must remain active.',
      workflowObject.DataSetSurvived);
    AssertEquals(1, workflowObject.CallCount);
    form.ReportPreviewWorkflow := nil;
    workflow := nil;
    snapshot := form.AcquireReportDataSet;
    AssertTrue('The report snapshot must be active.', snapshot.Active);
    AssertTrue('The report snapshot must be separately owned.',
      snapshot <> moduleA.Table20);
    snapshotObserver := TRemovalObserver.Create(nil);
    snapshotObserver.Target := snapshot;
    snapshot.FreeNotification(snapshotObserver);
    moduleObserver := TRemovalObserver.Create(nil);
    moduleObserver.Target := moduleA.Table20;
    moduleA.Table20.FreeNotification(moduleObserver);
    FreeAndNil(form);
    AssertTrue('Destroying the form must release its snapshot.',
      snapshotObserver.Removed);
    AssertFalse('Destroying the form must not free the module dataset.',
      moduleObserver.Removed);
  finally
    DataModule2 := oldModule;
    form.Free;
    snapshotObserver.Free;
    moduleObserver.Free;
    moduleA.Free;
    if FileExists(fileName) then
      DeleteFile(fileName);
    RemoveDir(directoryName);
  end;
end;

procedure TTestAHW52Unit21FokoPreview.
  TestStreamedFormRecreationPreservesModuleAndCounter;
var
  oldModule, moduleA, candidate: TGenealogyDataModule;
  oldForm, form, otherForm: TForm21;
  oldCounter: LongInt;
begin
  oldModule := DataModule2;
  oldForm := Form21;
  oldCounter := GlobalVar_025358D8;
  moduleA := TGenealogyDataModule.Create(nil);
  candidate := CreateSyntheticModule;
  form := nil;
  try
    DataModule2 := moduleA;
    GlobalVar_025358D8 := 17;
    form := TForm21.Create(nil);
    Form21 := form;
    AssertTrue(form.DBGrid1.DataSource = moduleA.DataSource20);
    otherForm := TBindingTestForm21.CreateNew(nil);
    otherForm.Free;
    AssertTrue('Another form must not clear the global.', Form21 = form);
    DataModule2 := candidate;
    AssertTrue('A candidate must not rebind the old form.',
      form.DBGrid1.DataSource = moduleA.DataSource20);
    DataModule2 := moduleA;
    FreeAndNil(form);
    AssertTrue('The destroyed global form must be cleared.', Form21 = nil);
    AssertEquals('The counter must not be reset by destruction.',
      17, GlobalVar_025358D8);
    AssertTrue('The old module must remain alive.', moduleA.DataSource20 <> nil);
    form := TForm21.Create(nil);
    Form21 := form;
    AssertTrue('The recreated form must bind the still-live module.',
      form.DBGrid1.DataSource = moduleA.DataSource20);
  finally
    form.Free;
    Form21 := oldForm;
    DataModule2 := oldModule;
    GlobalVar_025358D8 := oldCounter;
    candidate.Free;
    moduleA.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.TestSuspendedHandlersAndSyntheticRollback;
var
  oldModule, moduleA, candidate: TGenealogyDataModule;
  form: TConfirmationTestForm21;
  workflowObject: TRecordingFokoWorkflow;
  workflow: IFokoListReportWorkflow;
  rejected: Boolean;
begin
  oldModule := DataModule2;
  moduleA := CreateSyntheticModule;
  candidate := CreateSyntheticModule;
  form := TConfirmationTestForm21.CreateNew(nil);
  form.DBGrid1 := TDBGrid.Create(form);
  workflowObject := TRecordingFokoWorkflow.Create;
  workflow := workflowObject;
  try
    DataModule2 := moduleA;
    form.DBGrid1.DataSource := moduleA.DataSource20;
    form.ReportPreviewWorkflow := workflow;
    AssertTrue('Idle handlers can be suspended.', form.TrySuspendReportAndDelete);
    AssertFalse('A second suspension must not take ownership.',
      form.TrySuspendReportAndDelete);
    DataModule2 := candidate;
    rejected := False;
    try
      form.SpeedButton2Click(nil);
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('Suspension must block report dispatch.', rejected);
    rejected := False;
    try
      form.Zeilelschen1Click(nil);
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('Suspension must block the delete prompt.', rejected);
    AssertEquals(0, form.PromptCount);
    AssertEquals(0, workflowObject.CallCount);
    AssertTrue(form.DBGrid1.DataSource = moduleA.DataSource20);
    DataModule2 := moduleA;
    form.ResumeReportAndDelete;
    rejected := False;
    try
      form.ResumeReportAndDelete;
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('Resuming without a suspension must fail.', rejected);
    form.Zeilelschen1Click(nil);
    AssertEquals(1, form.PromptCount);
    form.SpeedButton2Click(nil);
    AssertEquals(1, workflowObject.CallCount);
    AssertTrue(workflowObject.ReceivedDataSet = moduleA.Table20);
  finally
    DataModule2 := oldModule;
    form.Free;
    workflow := nil;
    candidate.Free;
    moduleA.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.TestConfirmationKeepsHandlersBusyAndRecovers;
var
  oldModule, moduleA, candidate: TGenealogyDataModule;
  form: TConfirmationTestForm21;
  rejected: Boolean;
begin
  oldModule := DataModule2;
  moduleA := CreateSyntheticModule;
  candidate := CreateSyntheticModule;
  form := TConfirmationTestForm21.CreateNew(nil);
  form.DBGrid1 := TDBGrid.Create(form);
  try
    DataModule2 := moduleA;
    form.DBGrid1.DataSource := moduleA.DataSource20;
    form.ProbeBusy := True;
    form.Zeilelschen1Click(nil);
    AssertTrue('A pending confirmation must prevent suspension.',
      form.SuspensionRejected);
    AssertTrue('A pending confirmation must prevent a nested preview.',
      form.NestedPreviewRejected);
    AssertTrue('Cancellation must release the busy state.',
      form.TrySuspendReportAndDelete);
    form.ResumeReportAndDelete;

    form.ProbeBusy := False;
    form.RaiseOnConfirm := True;
    rejected := False;
    try
      form.Zeilelschen1Click(nil);
    except
      on EAbort do rejected := True;
    end;
    AssertTrue('Confirmation errors must propagate.', rejected);
    AssertTrue('Confirmation errors must release the busy state.',
      form.TrySuspendReportAndDelete);
    form.ResumeReportAndDelete;

    form.RaiseOnConfirm := False;
    form.ConfirmResult := True;
    form.CandidateDuringConfirm := candidate;
    rejected := False;
    try
      form.Zeilelschen1Click(nil);
    except
      on EInvalidOperation do rejected := True;
    end;
    AssertTrue('Changing modules during confirmation must prevent deletion.',
      rejected);
    DataModule2 := moduleA;
    AssertTrue('A rejected delete must release the busy state.',
      form.TrySuspendReportAndDelete);
    form.ResumeReportAndDelete;
  finally
    DataModule2 := oldModule;
    form.Free;
    candidate.Free;
    moduleA.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.TestPreviewKeepsHandlersBusy;
var
  oldModule, moduleA: TGenealogyDataModule;
  form: TConfirmationTestForm21;
  workflowObject: TReentrantFokoWorkflow;
  workflow: IFokoListReportWorkflow;
begin
  oldModule := DataModule2;
  moduleA := CreateSyntheticModule;
  form := TConfirmationTestForm21.CreateNew(nil);
  form.DBGrid1 := TDBGrid.Create(form);
  workflowObject := TReentrantFokoWorkflow.Create;
  workflow := workflowObject;
  try
    DataModule2 := moduleA;
    form.DBGrid1.DataSource := moduleA.DataSource20;
    workflowObject.Form := form;
    workflowObject.ProbeBusy := True;
    form.ReportPreviewWorkflow := workflow;
    form.SpeedButton2Click(nil);
    AssertTrue('An active preview must prevent suspension.',
      workflowObject.SuspensionRejected);
    AssertTrue('An active preview must prevent a nested delete.',
      workflowObject.NestedDeleteRejected);
    AssertEquals('The delete confirmation must not open.', 0, form.PromptCount);
    AssertTrue('A completed preview must release the busy state.',
      form.TrySuspendReportAndDelete);
    form.ResumeReportAndDelete;
  finally
    DataModule2 := oldModule;
    form.Free;
    workflow := nil;
    moduleA.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.TestGridObservationRejectsUnavailableBindings;
var
  oldModule, moduleA, moduleB: TGenealogyDataModule;
  form: TBindingTestForm21;
begin
  oldModule := DataModule2;
  moduleA := CreateSyntheticModule;
  moduleB := CreateSyntheticModule;
  form := TBindingTestForm21.CreateNew(nil);
  try
    DataModule2 := nil;
    AssertTrue(form.ObserveFokoGrid = fgoUnavailable);
    DataModule2 := moduleA;
    AssertTrue(form.ObserveFokoGrid = fgoUnavailable);
    form.DBGrid1 := TDBGrid.Create(form);
    AssertTrue(form.ObserveFokoGrid = fgoUnavailable);
    form.DBGrid1.DataSource := moduleA.DataSource20;
    AssertTrue('Inactive dataset must not be reported clear.',
      form.ObserveFokoGrid = fgoNotBrowsing);
    DataModule2 := moduleB;
    AssertTrue('A stale grid binding must not be reported clear.',
      form.ObserveFokoGrid = fgoUnavailable);
    moduleA.DataSource20.DataSet := nil;
    DataModule2 := moduleA;
    AssertTrue(form.ObserveFokoGrid = fgoUnavailable);
  finally
    DataModule2 := oldModule;
    form.Free;
    moduleB.Free;
    moduleA.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.TestGridObservationPreservesSyntheticEdits;
var
  oldModule, moduleA: TGenealogyDataModule;
  form: TBindingTestForm21;
  counter: TDataSetActionCounter;
  postCount, cancelCount: Integer;

  procedure CheckNoImplicitActions;
  begin
    AssertEquals('Observation must not post.', postCount, counter.Posts);
    AssertEquals('Observation must not cancel.', cancelCount, counter.Cancels);
  end;

begin
  oldModule := DataModule2;
  moduleA := CreateInMemoryGridModule;
  form := TBindingTestForm21.CreateNew(nil);
  form.DBGrid1 := TDBGrid.Create(form);
  counter := TDataSetActionCounter.Create;
  try
    DataModule2 := moduleA;
    form.DBGrid1.DataSource := moduleA.DataSource20;
    moduleA.Table20.BeforePost := @counter.BeforePost;
    moduleA.Table20.BeforeCancel := @counter.BeforeCancel;
    AssertTrue('A clean browsing dataset should have no observed changes.',
      form.ObserveFokoGrid = fgoNoObservedChanges);

    moduleA.Table20.Edit;
    moduleA.Table20.FieldByName('name').AsString := 'edited in memory';
    postCount := counter.Posts;
    cancelCount := counter.Cancels;
    AssertTrue(form.ObserveFokoGrid = fgoNotBrowsing);
    AssertTrue(moduleA.Table20.State = dsEdit);
    AssertEquals('edited in memory', moduleA.Table20.FieldByName('name').AsString);
    CheckNoImplicitActions;
    moduleA.Table20.Cancel;

    moduleA.Table20.Append;
    moduleA.Table20.FieldByName('name').AsString := 'inserted in memory';
    postCount := counter.Posts;
    cancelCount := counter.Cancels;
    AssertTrue(form.ObserveFokoGrid = fgoNotBrowsing);
    AssertTrue(moduleA.Table20.State = dsInsert);
    AssertEquals('inserted in memory', moduleA.Table20.FieldByName('name').AsString);
    CheckNoImplicitActions;
    moduleA.Table20.Cancel;

    moduleA.Table20.Edit;
    moduleA.Table20.FieldByName('name').AsString := 'cached in memory';
    moduleA.Table20.Post;
    postCount := counter.Posts;
    cancelCount := counter.Cancels;
    AssertTrue('A posted but unapplied SQLDB change must be detected.',
      moduleA.Table20.ChangeCount > 0);
    AssertTrue(form.ObserveFokoGrid = fgoCachedUpdates);
    AssertEquals('cached in memory', moduleA.Table20.FieldByName('name').AsString);
    CheckNoImplicitActions;
  finally
    DataModule2 := oldModule;
    form.Free;
    moduleA.Table20.BeforePost := nil;
    moduleA.Table20.BeforeCancel := nil;
    counter.Free;
    moduleA.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.TestGridObservationDetectsActiveEditor;
var
  oldModule, moduleA: TGenealogyDataModule;
  form: TBindingTestForm21;
  grid: TInspectableDBGrid;
  counter: TDataSetActionCounter;
  fieldBefore: string;
  stateBefore: TDataSetState;
begin
  oldModule := DataModule2;
  moduleA := CreateInMemoryGridModule;
  form := TBindingTestForm21.CreateNew(nil);
  counter := TDataSetActionCounter.Create;
  try
    DataModule2 := moduleA;
    form.Position := poDesigned;
    form.Left := -10000;
    form.Top := -10000;
    grid := TInspectableDBGrid.Create(form);
    form.DBGrid1 := grid;
    grid.Parent := form;
    grid.Align := alClient;
    grid.DataSource := moduleA.DataSource20;
    moduleA.Table20.BeforePost := @counter.BeforePost;
    moduleA.Table20.BeforeCancel := @counter.BeforeCancel;
    form.Show;
    Application.ProcessMessages;
    grid.SelectedField := moduleA.Table20.FieldByName('name');
    grid.EditorMode := True;
    AssertTrue('The synthetic grid editor must be active.',
      grid.EditorMode);
    AssertTrue('An active grid editor must not be reported clear.',
      form.ObserveFokoGrid = fgoEditorActive);
    AssertTrue('The synthetic editor must accept text.',
      grid.ActiveEditor is TCustomEdit);
    TCustomEdit(grid.ActiveEditor).Text := 'pending editor input';
    fieldBefore := moduleA.Table20.FieldByName('name').AsString;
    stateBefore := moduleA.Table20.State;
    AssertFalse('Pending editor input must not be reported clear.',
      form.ObserveFokoGrid = fgoNoObservedChanges);
    AssertEquals('pending editor input', TCustomEdit(grid.ActiveEditor).Text);
    AssertEquals(fieldBefore, moduleA.Table20.FieldByName('name').AsString);
    AssertTrue(moduleA.Table20.State = stateBefore);
    AssertEquals('Observation must not post.', 0, counter.Posts);
    AssertEquals('Observation must not cancel.', 0, counter.Cancels);
    AssertTrue('Observation must leave the editor active.',
      grid.EditorMode);
  finally
    DataModule2 := oldModule;
    moduleA.Table20.BeforePost := nil;
    moduleA.Table20.BeforeCancel := nil;
    form.Free;
    counter.Free;
    moduleA.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.TestGridFocusObservationAndRestoration;
var
  oldModule, moduleA: TGenealogyDataModule;
  form: TBindingTestForm21;
  grid: TDBGrid;
  failureProbe: TFailingEnabledProbe;
  failed: Boolean;
begin
  oldModule := DataModule2;
  moduleA := CreateInMemoryGridModule;
  form := TBindingTestForm21.CreateNew(nil);
  try
    DataModule2 := moduleA;
    form.Position := poDesigned;
    form.Left := -10000;
    form.Top := -10000;
    grid := TDBGrid.Create(form);
    form.DBGrid1 := grid;
    grid.Parent := form;
    grid.Align := alClient;
    grid.DataSource := moduleA.DataSource20;
    form.Show;
    Application.ProcessMessages;
    form.ActiveControl := grid;
    AssertTrue('The grid must be the active control.', form.ActiveControl = grid);
    AssertTrue('The observation must report an active grid.',
      form.ObserveFokoGrid = fgoGridFocused);
    grid.Enabled := False;
    AssertTrue('Disabling the grid must remove it as the active control.',
      form.ActiveControl = nil);
    grid.Enabled := True;
    AssertTrue('Re-enabling alone does not restore the active control.',
      form.ActiveControl = nil);
    AssertTrue('The synthetic dataset remains browsing.',
      moduleA.Table20.State = dsBrowse);
    AssertEquals('synthetic', moduleA.Table20.FieldByName('name').AsString);
    form.ActiveControl := grid;
    AssertTrue('Explicit restoration must restore the observation.',
      form.ObserveFokoGrid = fgoGridFocused);

    failureProbe := TFailingEnabledProbe.Create;
    grid.AddHandlerOnEnabledChanged(@failureProbe.EnabledChanged);
    try
      failed := False;
      try
        grid.Enabled := False;
      except
        on EAbort do failed := True;
      end;
      AssertTrue('The synthetic disable failure must propagate.', failed);
      AssertFalse('Failure can leave the grid disabled.', grid.Enabled);
      AssertTrue('Failure can also leave the active control cleared.',
        form.ActiveControl = nil);
      grid.Enabled := True;
      form.ActiveControl := grid;
      AssertTrue('Explicit recovery must restore the active control.',
        form.ObserveFokoGrid = fgoGridFocused);
      AssertTrue(moduleA.Table20.State = dsBrowse);
      AssertEquals('synthetic', moduleA.Table20.FieldByName('name').AsString);
    finally
      grid.RemoveHandlerOnEnabledChanged(@failureProbe.EnabledChanged);
      failureProbe.Free;
    end;
  finally
    DataModule2 := oldModule;
    form.Free;
    moduleA.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.TestDisabledGridDoesNotStopQueuedCallback;
var
  oldModule, moduleA: TGenealogyDataModule;
  form: TBindingTestForm21;
  grid: TDBGrid;
  probe: TQueuedGridProbe;
begin
  oldModule := DataModule2;
  moduleA := CreateInMemoryGridModule;
  form := TBindingTestForm21.CreateNew(nil);
  grid := TDBGrid.Create(form);
  probe := TQueuedGridProbe.Create;
  try
    DataModule2 := moduleA;
    form.DBGrid1 := grid;
    grid.Parent := form;
    grid.DataSource := moduleA.DataSource20;
    probe.DataSet := moduleA.Table20;
    AssertTrue(form.ObserveFokoGrid = fgoNoObservedChanges);
    AssertTrue(form.TrySuspendReportAndDelete);
    Application.QueueAsyncCall(@probe.ChangeSyntheticData, 0);
    grid.Enabled := False;
    Application.ProcessMessages;
    AssertEquals('A queued callback must still run.', 1, probe.CallCount);
    AssertTrue('The callback can still edit the synthetic dataset.',
      moduleA.Table20.State = dsEdit);
    AssertEquals('queued synthetic edit',
      moduleA.Table20.FieldByName('name').AsString);
    AssertTrue('The observation must detect the new edit.',
      form.ObserveFokoGrid = fgoNotBrowsing);
    grid.Enabled := True;
    form.ResumeReportAndDelete;
  finally
    Application.RemoveAsyncCalls(probe);
    DataModule2 := oldModule;
    form.Free;
    probe.Free;
    moduleA.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.TestPostedGridKeyAcrossDisable;
var
  oldModule, moduleA: TGenealogyDataModule;
  form: TBindingTestForm21;
  grid: TInspectableDBGrid;
begin
  oldModule := DataModule2;
  moduleA := CreateInMemoryGridModule;
  form := TBindingTestForm21.CreateNew(nil);
  try
    DataModule2 := moduleA;
    form.Position := poDesigned;
    form.Left := -10000;
    form.Top := -10000;
    grid := TInspectableDBGrid.Create(form);
    form.DBGrid1 := grid;
    grid.Parent := form;
    grid.DataSource := moduleA.DataSource20;
    form.Show;
    Application.ProcessMessages;
    form.ActiveControl := grid;
    AssertTrue('The grid must have widgetset focus.', grid.Focused);
    AssertTrue('The report/delete gate must be acquired.',
      form.TrySuspendReportAndDelete);
    try
      AssertTrue(PostMessage(grid.Handle, LM_KEYDOWN, VK_F2, 0));
      Application.ProcessMessages;
      {$IFDEF WINDOWS}
      AssertEquals('The enabled grid must receive the baseline key.', 1, grid.KeyDownCount);
      {$ELSE}
      AssertEquals('The enabled grid must receive the baseline LCL message.', 1, grid.PostedKeyCount);
      {$ENDIF}
      AssertTrue('The synthetic LCL key must be queued.',
        PostMessage(grid.Handle, LM_KEYDOWN, VK_F2, 0));
      grid.Enabled := False;
      Application.ProcessMessages;
      {$IFDEF WINDOWS}
      AssertEquals('The queued key reaches the disabled grid handler.', 2,
        grid.KeyDownCount);
      {$ELSE}
      AssertEquals('The queued LCL message reaches the disabled grid.', 2,
        grid.PostedKeyCount);
      {$ENDIF}
      AssertFalse('The grid was disabled at delivery.', grid.LastKeyEnabled);
      AssertTrue('The second synthetic LCL key must be queued.',
        PostMessage(grid.Handle, LM_KEYDOWN, VK_F2, 0));
      grid.Enabled := True;
      Application.ProcessMessages;
      {$IFDEF WINDOWS}
      AssertEquals('The queued key reaches the re-enabled grid handler.', 3,
        grid.KeyDownCount);
      {$ELSE}
      AssertEquals('The queued LCL message reaches the re-enabled grid.', 3,
        grid.PostedKeyCount);
      AssertEquals('GTK2 LCL posts do not exercise native KeyDown here.', 0,
        grid.KeyDownCount);
      {$ENDIF}
      AssertTrue('The grid was enabled at delivery.', grid.LastKeyEnabled);
    finally
      grid.Enabled := True;
      form.ResumeReportAndDelete;
    end;
  finally
    DataModule2 := oldModule;
    form.Free;
    moduleA.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.TestGridExitFailureAndRestoration;
var
  oldModule, moduleA: TGenealogyDataModule;
  form: TBindingTestForm21;
  grid: TDBGrid;
  other: TButton;
  probe: TExitProbe;
  failed: Boolean;
begin
  oldModule := DataModule2;
  moduleA := CreateInMemoryGridModule;
  form := TBindingTestForm21.CreateNew(nil);
  probe := TExitProbe.Create;
  try
    DataModule2 := moduleA;
    form.Position := poDesigned;
    form.Left := -10000;
    form.Top := -10000;
    grid := TDBGrid.Create(form);
    form.DBGrid1 := grid;
    grid.Parent := form;
    grid.DataSource := moduleA.DataSource20;
    other := TButton.Create(form);
    other.Parent := form;
    probe.DataSet := moduleA.Table20;
    grid.OnExit := @probe.GridExit;
    form.Show;
    Application.ProcessMessages;
    form.ActiveControl := grid;
    AssertTrue('The grid must have widgetset focus.', grid.Focused);
    grid.Enabled := False;
    {$IFDEF WINDOWS}
    AssertEquals('Disabling a focused grid invokes OnExit here.', 1, probe.Count);
    {$ELSE}
    AssertEquals('Disabling does not invoke grid OnExit here.', 0, probe.Count);
    {$ENDIF}
    grid.Enabled := True;
    form.ActiveControl := grid;
    form.ActiveControl := other;
    {$IFDEF WINDOWS}
    AssertEquals('Changing focus invokes OnExit again.', 2, probe.Count);
    {$ELSE}
    AssertEquals('Changing focus invokes grid OnExit.', 1, probe.Count);
    {$ENDIF}
    form.ActiveControl := grid;
    probe.Fail := True;
    failed := False;
    try
      form.ActiveControl := other;
    except
      on EAbort do failed := True;
    end;
    AssertFalse('The synthetic EAbort is handled by the widgetset.', failed);
    {$IFDEF WINDOWS}
    AssertEquals('The failing OnExit ran.', 3, probe.Count);
    {$ELSE}
    AssertEquals('The failing OnExit ran.', 2, probe.Count);
    {$ENDIF}
    AssertTrue('The active control changed despite the failure.',
      form.ActiveControl = other);
    probe.Fail := False;
    form.ActiveControl := grid;
    AssertTrue('Explicit recovery must restore the active grid.',
      form.ActiveControl = grid);
    AssertEquals('Focus restoration must not undo the callback edit.',
      'exit callback edit', moduleA.Table20.FieldByName('name').AsString);
    AssertTrue(moduleA.Table20.State = dsEdit);
    moduleA.Table20.Cancel;
    AssertEquals('synthetic', moduleA.Table20.FieldByName('name').AsString);
  finally
    DataModule2 := oldModule;
    probe.Fail := False;
    if Assigned(form.DBGrid1) then
      form.DBGrid1.OnExit := nil;
    form.Free;
    probe.Free;
    moduleA.Free;
  end;
end;

procedure TTestAHW52Unit21FokoPreview.TestPendingEditorAcrossDisable;

  procedure RunCase(InjectFailure: Boolean);
  var
    oldModule, moduleA: TGenealogyDataModule;
    form: TBindingTestForm21;
    grid: TInspectableDBGrid;
    failureProbe: TFailingEnabledProbe;
    counter: TDataSetActionCounter;
    failed: Boolean;
  begin
    oldModule := DataModule2;
    moduleA := CreateInMemoryGridModule;
    form := TBindingTestForm21.CreateNew(nil);
    failureProbe := TFailingEnabledProbe.Create;
    counter := TDataSetActionCounter.Create;
    try
      DataModule2 := moduleA;
      form.Position := poDesigned;
      form.Left := -10000;
      form.Top := -10000;
      grid := TInspectableDBGrid.Create(form);
      form.DBGrid1 := grid;
      grid.Parent := form;
      grid.Align := alClient;
      grid.Options := grid.Options + [dgEditing, dgCancelOnExit];
      grid.DataSource := moduleA.DataSource20;
      moduleA.Table20.BeforePost := @counter.BeforePost;
      moduleA.Table20.BeforeCancel := @counter.BeforeCancel;
      form.Show;
      Application.ProcessMessages;
      form.ActiveControl := grid;
      grid.SelectedField := moduleA.Table20.FieldByName('name');
      grid.EditorMode := True;
      AssertTrue(grid.EditorMode);
      AssertTrue(grid.ActiveEditor is TCustomEdit);
      TCustomEdit(grid.ActiveEditor).Text := 'pending synthetic input';
      AssertTrue(moduleA.Table20.State = dsEdit);
      AssertEquals('synthetic', moduleA.Table20.FieldByName('name').AsString);
      AssertEquals(0, counter.Posts);
      AssertEquals(0, counter.Cancels);
      if InjectFailure then
        grid.AddHandlerOnEnabledChanged(@failureProbe.EnabledChanged);
      try
        failed := False;
        try
          grid.Enabled := False;
        except
          on EAbort do failed := True;
        end;
        AssertTrue('The injected failure must propagate exactly when enabled.',
          failed = InjectFailure);
        AssertFalse('The grid remains disabled after either path.', grid.Enabled);
        AssertTrue('The dataset remains in edit state.', moduleA.Table20.State = dsEdit);
        AssertEquals('Disabling must not post the synthetic edit.', 0, counter.Posts);
        AssertEquals('Disabling must not cancel the synthetic edit.', 0, counter.Cancels);
        {$IFDEF WINDOWS}
        AssertFalse('The Windows editor is closed.', grid.EditorMode);
        AssertEquals('Windows transfers the input to the field.',
          'pending synthetic input', moduleA.Table20.FieldByName('name').AsString);
        {$ELSE}
        AssertTrue('The GTK2 editor remains active.', grid.EditorMode);
        AssertEquals('GTK2 retains the pending text in the editor.',
          'pending synthetic input', TCustomEdit(grid.ActiveEditor).Text);
        AssertEquals('GTK2 has not transferred the text to the field.',
          'synthetic', moduleA.Table20.FieldByName('name').AsString);
        {$ENDIF}
        grid.Enabled := True;
        form.ActiveControl := grid;
        AssertTrue('The active control can be restored.', form.ActiveControl = grid);
        AssertTrue('The dataset remains in edit state.', moduleA.Table20.State = dsEdit);
        {$IFDEF WINDOWS}
        AssertFalse('Focus restoration does not reopen the editor.', grid.EditorMode);
        AssertEquals('The field still contains the transferred input.',
          'pending synthetic input', moduleA.Table20.FieldByName('name').AsString);
        {$ELSE}
        AssertTrue('The editor is still active.', grid.EditorMode);
        AssertEquals('The editor still contains the input.',
          'pending synthetic input', TCustomEdit(grid.ActiveEditor).Text);
        AssertEquals('The field still has its original value.',
          'synthetic', moduleA.Table20.FieldByName('name').AsString);
        {$ENDIF}
        AssertEquals(0, counter.Posts);
        AssertEquals(0, counter.Cancels);
        moduleA.Table20.Cancel;
      finally
        if InjectFailure then
          grid.RemoveHandlerOnEnabledChanged(@failureProbe.EnabledChanged);
      end;
    finally
      DataModule2 := oldModule;
      moduleA.Table20.BeforePost := nil;
      moduleA.Table20.BeforeCancel := nil;
      form.Free;
      counter.Free;
      failureProbe.Free;
      moduleA.Free;
    end;
  end;

begin
  RunCase(False);
  RunCase(True);
end;

procedure TTestAHW52Unit21FokoPreview.TestNativeGtkInsertKey;
{$IFDEF LCLGTK2}
const
  GdkKeyInsert = $FF63;
  GdkKeyDown = $FF54;
var
  oldModule, moduleA: TGenealogyDataModule;
  form: TBindingTestForm21;
  grid: TInspectableDBGrid;
  i: Integer;
  display, window: Pointer;
  keycode: Byte;
  xtest: TLibHandle;
  fakeKey: TXTestFakeKeyEvent;

  procedure SendKey(KeySym: PtrUInt);
  begin
    keycode := XKeysymToKeycode(display, KeySym);
    AssertTrue('The key must exist in the X keymap.', keycode <> 0);
    AssertTrue('Native XTest key press must be sent.',
      fakeKey(display, keycode, 1, 0) <> 0);
    AssertTrue('Native XTest key release must be sent.',
      fakeKey(display, keycode, 0, 0) <> 0);
    XSync(display, 0);
  end;
{$ENDIF}
begin
  {$IFDEF LCLGTK2}
  if GetEnvironmentVariable('AHW52_NATIVE_GTK_TEST') <> '1' then
    Ignore('Requires an explicitly isolated GTK display.');
  oldModule := DataModule2;
  moduleA := CreateInMemoryGridModule(True);
  form := TBindingTestForm21.CreateNew(nil);
  try
    DataModule2 := moduleA;
    form.Position := poDesigned;
    form.Left := 20;
    form.Top := 20;
    grid := TInspectableDBGrid.Create(form);
    form.DBGrid1 := grid;
    grid.Parent := form;
    grid.Align := alClient;
    grid.Options := grid.Options + [dgEditing, dgCancelOnExit];
    grid.DataSource := moduleA.DataSource20;
    form.Show;
    Application.ProcessMessages;
    form.ActiveControl := grid;
    AssertTrue('The grid must have widgetset focus.', grid.Focused);
    AssertTrue('The report/delete gate must be acquired.',
      form.TrySuspendReportAndDelete);
    try
      xtest := LoadLibrary('libXtst.so.6');
      AssertTrue('The XTest library is required for this opt-in test.',
        xtest <> NilHandle);
      try
        display := XOpenDisplay(nil);
        AssertTrue('The isolated X display must open.', display <> nil);
        try
          Pointer(fakeKey) := GetProcedureAddress(xtest, 'XTestFakeKeyEvent');
          AssertTrue('The XTest key function must be available.', Assigned(fakeKey));
          window := gtk_widget_get_window(Pointer(grid.Handle));
          AssertTrue('The grid must have a native window.', window <> nil);
          XSetInputFocus(display, gdk_x11_drawable_get_xid(window), 2, 0);
          XSync(display, 0);
          SendKey(GdkKeyDown);
          for i := 1 to 100 do
          begin
            Application.ProcessMessages;
            if grid.DownKeyCount > 0 then Break;
            Sleep(10);
          end;
          AssertEquals('The native down key must reach the grid.', 1,
            grid.DownKeyCount);
          AssertEquals('The native down key navigates to the second row.', 2,
            moduleA.Table20.FieldByName('id').AsInteger);
          SendKey(GdkKeyInsert);
          for i := 1 to 100 do
          begin
            Application.ProcessMessages;
            if grid.InsertKeyCount > 0 then Break;
            Sleep(10);
          end;
        finally
          XCloseDisplay(display);
        end;
      finally
        UnloadLibrary(xtest);
      end;
      AssertEquals('The native insert key must reach the grid.', 1,
        grid.InsertKeyCount);
      AssertTrue('The native insert key starts a synthetic insert.',
        moduleA.Table20.State = dsInsert);
      moduleA.Table20.Cancel;
    finally
      form.ResumeReportAndDelete;
    end;
  finally
    DataModule2 := oldModule;
    form.Free;
    moduleA.Free;
  end;
  {$ELSE}
  Ignore('Native GTK test only applies to GTK2.');
  {$ENDIF}
end;

procedure TTestAHW52Unit21FokoPreview.TestPostedWindowsInsertKeyWhileDisabled;
{$IFDEF WINDOWS}
var
  oldModule, moduleA: TGenealogyDataModule;
  form: TBindingTestForm21;
  grid: TInspectableDBGrid;
{$ENDIF}
begin
  {$IFDEF WINDOWS}
  oldModule := DataModule2;
  moduleA := CreateInMemoryGridModule(True);
  form := TBindingTestForm21.CreateNew(nil);
  try
    DataModule2 := moduleA;
    form.Position := poDesigned;
    form.Left := -10000;
    form.Top := -10000;
    grid := TInspectableDBGrid.Create(form);
    form.DBGrid1 := grid;
    grid.Parent := form;
    grid.Align := alClient;
    grid.Options := grid.Options + [dgEditing, dgCancelOnExit];
    grid.DataSource := moduleA.DataSource20;
    form.Show;
    Application.ProcessMessages;
    form.ActiveControl := grid;
    AssertTrue(form.TrySuspendReportAndDelete);
    try
      AssertTrue(PostMessage(grid.Handle, LM_KEYDOWN, VK_INSERT, 0));
      grid.Enabled := False;
      Application.ProcessMessages;
      AssertEquals('The queued key reaches the disabled grid.', 1,
        grid.InsertKeyCount);
      AssertTrue('The disabled grid starts a synthetic insert.',
        moduleA.Table20.State = dsInsert);
      moduleA.Table20.Cancel;
      grid.Enabled := True;
      form.ActiveControl := grid;
      AssertTrue(PostMessage(grid.Handle, LM_KEYDOWN, VK_DOWN, 0));
      Application.ProcessMessages;
      AssertEquals('The posted down key reaches the enabled grid.', 1,
        grid.DownKeyCount);
      AssertEquals('The posted down key navigates to the second row.', 2,
        moduleA.Table20.FieldByName('id').AsInteger);
    finally
      grid.Enabled := True;
      form.ResumeReportAndDelete;
    end;
  finally
    DataModule2 := oldModule;
    form.Free;
    moduleA.Free;
  end;
  {$ELSE}
  Ignore('Posted Windows key test only applies to Windows.');
  {$ENDIF}
end;

procedure TTestAHW52Unit21FokoPreview.TestNativeGtkQueuedInsertAndFocusChanges;
{$IFDEF LCLGTK2}
const
  GdkKeyInsert = $FF63;
  XKeyPress = 2;
type
  TXEvent = array[0..23] of PtrInt;
  TFocusProbeMode = (fpmDisable, fpmSwitch, fpmGate);

  procedure RunCase(Mode: TFocusProbeMode);
  var
    oldModule, moduleA: TGenealogyDataModule;
    form: TBindingTestForm21;
    grid: TInspectableDBGrid;
    other: TEdit;
    probe: TKeyProbe;
    callback: TQueuedGridProbe;
    display, gtkDisplay, window: Pointer;
    xid: PtrUInt;
    keycode: Byte;
    xtest: TLibHandle;
    fakeKey: TXTestFakeKeyEvent;
    event: TXEvent;
    i: Integer;
    found: Boolean;
  begin
    oldModule := DataModule2;
    moduleA := CreateInMemoryGridModule;
    form := TBindingTestForm21.CreateNew(nil);
    probe := TKeyProbe.Create;
    callback := TQueuedGridProbe.Create;
    try
      DataModule2 := moduleA;
      form.Position := poDesigned;
      form.Left := 20;
      form.Top := 20;
      grid := TInspectableDBGrid.Create(form);
      form.DBGrid1 := grid;
      grid.Parent := form;
      grid.Align := alClient;
      grid.Options := grid.Options + [dgEditing, dgCancelOnExit];
      grid.DataSource := moduleA.DataSource20;
      other := TEdit.Create(form);
      other.Parent := form;
      other.Align := alBottom;
      other.OnKeyDown := @probe.KeyDown;
      callback.DataSet := moduleA.Table20;
      form.Show;
      Application.ProcessMessages;
      form.ActiveControl := grid;
      AssertTrue('The grid must initially have focus.', grid.Focused);
      AssertTrue(form.TrySuspendReportAndDelete);
      try
        xtest := LoadLibrary('libXtst.so.6');
        AssertTrue('XTest must be available.', xtest <> NilHandle);
        try
          display := XOpenDisplay(nil);
          AssertTrue('The isolated X display must open.', display <> nil);
          try
            Pointer(fakeKey) := GetProcedureAddress(xtest, 'XTestFakeKeyEvent');
            AssertTrue(Assigned(fakeKey));
            window := gtk_widget_get_window(Pointer(grid.Handle));
            AssertTrue(window <> nil);
            xid := gdk_x11_drawable_get_xid(window);
            gtkDisplay := gdk_x11_display_get_xdisplay(gdk_display_get_default);
            AssertTrue(gtkDisplay <> nil);
            XSetInputFocus(display, xid, 2, 0);
            XSync(display, 0);
            Application.ProcessMessages;
            keycode := XKeysymToKeycode(display, GdkKeyInsert);
            AssertTrue(keycode <> 0);
            AssertTrue(fakeKey(display, keycode, 1, 0) <> 0);
            AssertTrue(fakeKey(display, keycode, 0, 0) <> 0);
            XSync(display, 0);
            found := False;
            for i := 1 to 100 do
            begin
              FillChar(event, SizeOf(event), 0);
              found := XCheckTypedWindowEvent(gtkDisplay, xid, XKeyPress,
                @event) <> 0;
              if found then Break;
              Sleep(10);
            end;
            AssertTrue('The native key press must be queued for the grid.', found);
            XPutBackEvent(gtkDisplay, @event);
            AssertEquals('The key must not yet have reached KeyDown.', 0,
              grid.InsertKeyCount);
            case Mode of
              fpmDisable: grid.Enabled := False;
              fpmSwitch:
                begin
                  grid.SuppressKeys := True;
                  form.ActiveControl := other;
                end;
              fpmGate: grid.SuppressKeys := True;
            end;
            AssertEquals('The grid must not receive the key before pumping.', 0,
              grid.InsertKeyCount);
            AssertEquals('The other control must not receive the key before pumping.',
              0, probe.Inserts);
            Application.ProcessMessages;
            XSync(display, 0);
            Application.ProcessMessages;
            AssertTrue('The queued key must not insert into the synthetic dataset.',
              moduleA.Table20.State = dsBrowse);
            case Mode of
              fpmDisable:
                begin
                  AssertEquals('The disabled grid did not receive the key.', 0,
                    grid.InsertKeyCount);
                  AssertEquals('The other control did not receive the key.', 0,
                    probe.Inserts);
                end;
              fpmSwitch:
                begin
                  AssertTrue('The other control must be active.',
                    form.ActiveControl = other);
                  AssertEquals('The old grid did not receive the key.', 0,
                    grid.InsertKeyCount);
                  AssertEquals('The grid-only gate cannot intercept another control.', 0,
                    grid.BlockedInsertCount);
                  AssertEquals('GTK delivered the queued key to the new control.', 1,
                    probe.Inserts);
                end;
              fpmGate:
                begin
                  AssertEquals('The test-only grid gate must receive the key.', 1,
                    grid.BlockedInsertCount);
                  AssertEquals('The other control did not receive the key.', 0,
                    probe.Inserts);
                  Application.QueueAsyncCall(@callback.ChangeSyntheticData, 0);
                  Application.ProcessMessages;
                  AssertEquals('The key gate must not stop an independent callback.',
                    1, callback.CallCount);
                  AssertTrue('The callback can still edit the synthetic dataset.',
                    moduleA.Table20.State = dsEdit);
                  moduleA.Table20.Cancel;
                  grid.SuppressKeys := False;
                  AssertTrue(fakeKey(display, keycode, 1, 0) <> 0);
                  AssertTrue(fakeKey(display, keycode, 0, 0) <> 0);
                  XSync(display, 0);
                  for i := 1 to 100 do
                  begin
                    Application.ProcessMessages;
                    if grid.InsertKeyCount > 1 then Break;
                    Sleep(10);
                  end;
                  AssertEquals('The reopened grid receives a later key.', 2,
                    grid.InsertKeyCount);
                  AssertTrue('The later key starts a synthetic insert.',
                    moduleA.Table20.State = dsInsert);
                end;
            end;
            if moduleA.Table20.State = dsInsert then
              moduleA.Table20.Cancel;
          finally
            XCloseDisplay(display);
          end;
        finally
          UnloadLibrary(xtest);
        end;
      finally
        grid.SuppressKeys := False;
        grid.Enabled := True;
        form.ResumeReportAndDelete;
      end;
    finally
      Application.RemoveAsyncCalls(callback);
      DataModule2 := oldModule;
      form.Free;
      callback.Free;
      probe.Free;
      moduleA.Free;
    end;
  end;
{$ENDIF}
begin
  {$IFDEF LCLGTK2}
  if GetEnvironmentVariable('AHW52_NATIVE_GTK_TEST') <> '1' then
    Ignore('Requires an explicitly isolated GTK display.');
  RunCase(fpmDisable);
  RunCase(fpmSwitch);
  RunCase(fpmGate);
  {$ELSE}
  Ignore('Native GTK test only applies to GTK2.');
  {$ENDIF}
end;

procedure TTestAHW52Unit21FokoPreview.TestSyntheticGridKeyGateOnWindows;
{$IFDEF WINDOWS}
var
  oldModule, moduleA: TGenealogyDataModule;
  form: TBindingTestForm21;
  grid: TInspectableDBGrid;
{$ENDIF}
begin
  {$IFDEF WINDOWS}
  oldModule := DataModule2;
  moduleA := CreateInMemoryGridModule;
  form := TBindingTestForm21.CreateNew(nil);
  try
    DataModule2 := moduleA;
    form.Position := poDesigned;
    form.Left := -10000;
    form.Top := -10000;
    grid := TInspectableDBGrid.Create(form);
    form.DBGrid1 := grid;
    grid.Parent := form;
    grid.DataSource := moduleA.DataSource20;
    form.Show;
    Application.ProcessMessages;
    form.ActiveControl := grid;
    AssertTrue(PostMessage(grid.Handle, LM_KEYDOWN, VK_INSERT, 0));
    grid.SuppressKeys := True;
    grid.Enabled := False;
    Application.ProcessMessages;
    AssertEquals('The test-only KeyDown gate must receive the key.', 1,
      grid.BlockedInsertCount);
    AssertTrue('The suppressed key must not start an insert.',
      moduleA.Table20.State = dsBrowse);
    grid.Enabled := True;
    grid.SuppressKeys := False;
    AssertTrue(PostMessage(grid.Handle, LM_KEYDOWN, VK_INSERT, 0));
    Application.ProcessMessages;
    AssertTrue('An unsuppressed key still starts an insert.',
      moduleA.Table20.State = dsInsert);
    moduleA.Table20.Cancel;
  finally
    DataModule2 := oldModule;
    form.Free;
    moduleA.Free;
  end;
  {$ELSE}
  Ignore('Posted Windows key test only applies to Windows.');
  {$ENDIF}
end;

initialization
  RegisterTest(TTestAHW52Unit21FokoPreview);

end.
