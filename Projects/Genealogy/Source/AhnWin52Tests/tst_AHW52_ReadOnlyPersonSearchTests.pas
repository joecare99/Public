unit tst_AHW52_ReadOnlyPersonSearchTests;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52ReadOnlyPersonSearch = class(TTestCase)
  published
    procedure SingleHitShowsPerson;
    procedure MultipleHitsAreOrderedAndSelectable;
    procedure MissClearsPreviousResult;
    procedure EmptyGivenNameFindsSurname;
    procedure GivenNameOnlyFindsMatchingPeople;
    procedure GivenNameOnlyMovesAcrossMatches;
    procedure GivenNameOnlyPreservesRelativeNavigation;
    procedure OverviewMovesAcrossCachedNeighbors;
    procedure ResetClearsSearchAndSelection;
    procedure NumberLookupShowsPerson;
    procedure UTF8NamesSearchWithoutLegacyEncodingRestrictions;
    procedure AccentedNamesFoldCaseButKeepAccents;
    procedure PersonDetailsShowOnlyAvailableValues;
    procedure LegacyTextDatesRemainReadable;
    procedure ParentDetailsDistinguishMissingAndInvalidReferences;
    procedure PartnershipDetailsShowSeparateEvents;
    procedure ChildrenAndSiblingsUseOnlyValidParentLinks;
    procedure RelatedNavigationPreservesSearchAndReturnsInOrder;
    procedure ReadSyntheticParadoxFile;
    procedure ReadSyntheticIntl850File;
    procedure SourceMetadataAcceptsAutoIncrementAndIntegerKeys;
    procedure SourceMetadataRejectsInvalidKeys;
    procedure SourceMetadataMatchesExactDecodedTitles;
    procedure SourceMetadataRejectsCLocale;
    procedure InvalidTenantSwitchRetainsCurrentData;
    procedure InvalidUnicodePathSwitchRetainsCurrentData;
    procedure InjectedTenantSessionPreservesStateOnFailure;
    procedure SnapshotReferencesFollowTenantLifecycle;
    procedure SnapshotSurvivesSessionResetAndDestruction;
    procedure SnapshotDoesNotSharePartnershipArrays;
    procedure SnapshotResultArraysAreDetached;
    procedure TenantSwitchRejectsReentrantChanges;
    procedure TenantResetRejectsReentrantChanges;
    procedure ClosingTenantPreservesStateOnResetFailure;
    procedure StartsWithoutTenantAndOpensSelectedDirectory;
    procedure SwitchingTenantsResetsAndPreservesTheRightState;
    procedure PreviewTabsExposeOnlyAvailableReadOnlyViews;
    procedure PreviewTabsFollowPersonSelectionAndReset;
    procedure PreviewAddressTracksSelectionAndTenantSwitch;
    procedure PreviewSiblingsFrameUsesAndClearsSnapshot;
    procedure PreviewReadsRejectPendingJournalsAndWriterLocks;
    procedure PreviewFailedGuardRetainsPreviousTenant;
    procedure PersonSelectionLoadsFromReadOnlyDataModule;
    procedure ConfiguredMainSelectionUsesItsDataModule;
    procedure ConfiguredCandidatePreparesSelectionBeforeActivation;
    procedure ConfiguredDelayedImageResultTracksSelectionLifetime;
    procedure ConfiguredMainSelectionShowsEmptyTable;
    procedure ConfiguredSeparateScanQueryKeepsCursorsIndependent;
    procedure ConfiguredPersonNumberSearchPreservesSelection;
    procedure ConfiguredParentNavigationPreservesSelection;
    procedure ConfiguredSiblingListPreservesSelection;
    procedure ConfiguredPartnershipListPreservesSelection;
    procedure ConfiguredPartnershipEditsPersistBothDirections;
    procedure SourceRegistryUsesIndexComparatorAndPersistsTitles;
    procedure SourceRegistryRejectsMissingIndexWithoutWriting;
    procedure ConfiguredChildrenListPreservesSelection;
    procedure ConfiguredPersonContextFormatsFieldStates;
    procedure ConfiguredPersonTextTracksSelection;
    procedure ConfiguredPersonAddressTracksSelection;
    procedure PreviewInitializationCharacterizesBetweenQueryReplacement;
    procedure PreviewInitializationRejectsLockBetweenQueryOpens;
    procedure PreviewExistingReadLocksCharacterizeLease;
    procedure PreviewReadLockExcludesSeparateWriter;
    procedure PreviewCanObserveBetweenCooperativeFamilyUpdates;
    procedure PersonSelectionUsesProviderCodePageMapping;
    procedure PersonSelectionPreservesCP437OnlyCharacter;
    procedure SessionRejectsActiveModuleAsCandidate;
    procedure SessionActivationRejectsWritableCandidate;
    procedure ConfiguredSessionOwnsStartupIdentity;
    procedure ConfiguredSessionOpensReadOnlyFiles;
    procedure ConfiguredSessionOpensAclReadOnlyTenant;
    procedure ActiveReadOnlyBindingsRequireExplicitDetach;
    procedure DelphiGoldenFixtureBindsTextAndAddress;
    procedure PersonNameWriterCommitsAndRejectsStaleOrUnrepresentableData;
    procedure ConfiguredMainFormEditsNamesAndHonoursReadOnlyFiles;
    procedure ConfiguredMainSwitchesAndClosesTenant;
    procedure NewMainWindowSwitchesAndClosesTenant;
    procedure NewMainWindowSurvivesExternalModuleRelease;
    procedure NewMainWindowTenantLineAndCaption;
    procedure NewMainWindowWritableTenantEditsName;
    procedure NewMainWindowSelectionListIndependentSortedAndOpensPerson;
    procedure NewMainWindowFamilyJumpNavigation;
    procedure NewMainWindowAdoptiveChildrenWithoutDuplicates;
    procedure NewMainWindowTabShortcuts;
    procedure NewMainWindowRelativesList;
    procedure NewMainWindowAdoptionAndPictureDisplay;
    procedure NewMainWindowDatasetMenuDynamicActions;
    procedure NewMainWindowEditContextMenus;
    procedure NewMainWindowGraphicMenuActions;
    procedure NewMainWindowListAndInfoActions;
    procedure NewMainWindowPictureMenuActions;
    procedure NewMainWindowPictureBatchActions;
    procedure ConfiguredGraphicSourcesCreateChart;
    procedure StartupUsesConfiguredOrSelectedTenant;
    procedure PictureDataModuleAdapterTracksTenantLifecycle;
  end;

implementation

uses
  {$IFDEF UNIX}BaseUnix,{$ENDIF}
  Classes, SysUtils, Types, Process, MD5, DB, BufDataset, SQLDB, Forms, Controls, Menus, StdCtrls, ComCtrls, ExtCtrls, LCLType, Grids, LMessages, Buttons, Graphics,
  FPImage, FPWriteJPEG, FPWriteBMP,
  AHNAuswahl, AHNBearbeiten, AHNGeschwister,
  AHNDetails, AHNAdresse, AHNText, DBParadoxFamilyLock,
  AHNEhe, AHW52RelationshipsViewModel,
  AHW52ConfiguredRelationshipsRepository,
  DBParadoxConnection, DBParadoxDMLExecutor, DBParadoxRecordEncoder, DBParadoxTableFileBuilder,
  DBParadoxComparator, DBParadoxIntl850Experimental, DBParadoxIntlDriversExperimental,
  DBParadoxSecondaryIndexBuilder, AHW52SourceRegistryWriter,
  DBParadoxMemo,
  IndexedLookupContract,
  PersonSearchLookupRequest,
  ReadOnlyPersonSearch, ReadOnlyPersonSearchLegacyReader,
  ReadOnlyPersonSearchForm, ReadOnlyTenantSession,
  ConfiguredTenantSession, AHW52PersonNameWriter, AHW52StartupDirectory,
  AHNBilderGalerie, AHW52PictureGalleryContracts, AHW52PicturesViewModel,
  AHW52ConfiguredGraphicSources, AHNVerwandtschaftsLayout,
  AHNGrafikoptionen, AHNVerwandtschaftsgrafik,
  ReadOnlyPersonAddress,
  AHNTextVM, AHNAdresseVM, AHNVirtuelleFelder,
  AHNDatenmodul, Unit18DataSetExportSource, Unit18ExportWorkflow,
  Unit18GlobalDataSetExportSource,
  GenealogyDataModuleAccess, AHNFamilienVerknuepfungVertrag,
  frmAhnenWinMain, AHNHauptfenster,
  AHW52TenantCaption,
  TenantSessionContracts,
  tst_AHW52_MarriagePairDataModuleAdapterTests, AHW52BufDataset;
{$WARN 5024 OFF}
var
  StartupPickCount: Integer;
  StartupPickValue: string;
  StartupPickAccepted: Boolean;

procedure BindRelationshipsFrame(AFrame: TEheFrame;
  ASource: TDataSource; AModule: TDataModule2);
var
  PartnershipSource: TDataSource;
  ViewModel: IAHW52RelationshipsViewModel;
begin
  ViewModel := CreateAHW52ConfiguredRelationshipsViewModel(ASource, AModule,
    PartnershipSource);
  AFrame.BindSelection(ASource, PartnershipSource, ViewModel);
end;

function TestStartupPicker(out ADirectory: string): Boolean;
begin
  Inc(StartupPickCount);
  ADirectory := StartupPickValue;
  Result := StartupPickAccepted;
end;

type
  TDelayedImageLink = class(TDataLink)
  public
    OnChange: TNotifyEvent;
  protected
    procedure ActiveChanged; override;
    procedure RecordChanged(Field: TField); override;
  end;

  TDelayedImageProbe = class(TComponent)
  private
    FModule: TDataModule2;
    FLink: TDelayedImageLink;
    FGeneration, FCapturedGeneration: QWord;
    FCapturedResult: string;
    FRequestsBlocked: Boolean;
    FUseDepth: Boolean;
    FRequestDepth: Integer;
    procedure Changed(Sender: TObject);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    NaiveResult, GuardedResult: string;
    constructor Create(AModule: TDataModule2; ASource: TDataSource); reintroduce;
    destructor Destroy; override;
    procedure Capture;
    function TryCapture(const AResult: string): Boolean;
    procedure Dispatch; reintroduce;
    function NaiveAccepts: Boolean;
    function GenerationAccepts: Boolean;
    function WrappedSearch(Number: LongInt; BlockRequests,
      FailBeforeSearch: Boolean): TConfiguredPersonNumberResult;
  end;

  TRemovalObserver = class(TComponent)
  public
    Removed: Boolean;
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
  end;

  TSessionReleaseProbe = class
  public
    ReleaseCount: Integer;
  end;

  TTrackingConfiguredTenantSession = class(TInterfacedObject,
    IConfiguredTenantSession)
  private
    FModule: TDataModule2;
    FDirectory: string;
    FProbe: TSessionReleaseProbe;
  public
    constructor Create(AModule: TDataModule2; const Directory: string;
      AProbe: TSessionReleaseProbe);
    destructor Destroy; override;
    function ActiveModule: TDataModule2;
    function ActiveDirectory: string;
    function Capabilities: TTenantSessionCapabilities;
  end;

  EPreviewSyntheticRefusal = class(Exception);
  EPreviewSyntheticFailure = class(Exception);

  TDelayedSearchCallback = class
    Probe: TDelayedImageProbe;
    Armed, Fired, RaiseOnDelivery: Boolean;
    ControlsWereDisabled, GenerationUnchanged, AcceptedDuringScan: Boolean;
    CaptureDuringScan, CapturedNewDuringScan: Boolean;
    InvokeNested, FailNested, NestedFailed: Boolean;
    GateBeforeNested, GateAfterNested: Boolean;
    ControlsDisabledAfterNested: Boolean;
    NestedNumber, NumberAfterNested: LongInt;
    NestedResult: TConfiguredPersonNumberResult;
    NestedNameSearch: Boolean;
    NestedNameResult: TConfiguredPersonNameResult;
    OtherModule: TDataModule2;
    OtherSource: TDataSource;
    procedure AfterScroll(DataSet: TDataSet);
  end;

  TFailOnceOnScroll = class
    Armed, Fired: Boolean;
    procedure AfterScroll(DataSet: TDataSet);
  end;

  TDirectSearchScroll = class
    Armed, Fired, MoveToFirst, RaiseAfterMove: Boolean;
    ControlsWereDisabled, AtEndAfterMove: Boolean;
    NumberAfterMove: LongInt;
    procedure AfterScroll(DataSet: TDataSet);
  end;

  TSeparateScanCursorProbe = class
    SelectionDataSet, ScanDataSet: TDataSet;
    SelectionMoved, ScanMoved: Boolean;
    procedure ScanAfterScroll(DataSet: TDataSet);
    procedure SelectionAfterScroll(DataSet: TDataSet);
  end;

  TParentDisplayFailModule = class(TDataModule2)
  public
    Armed, Fired: Boolean;
    SkipQueries: Integer;
    procedure QueryOpened(DataSet: TDataSet);
  protected
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
  end;

  TPreviewInstrumentedDataModule = class(TDataModule2)
  public
    Armed: Boolean;
    Mode: Integer;
    TargetFile, ReplacementFile, OriginalFile, SavedTableFile: string;
    OriginalMoved, ReplacementMoved, TableOriginalMoved, SawBoundary: Boolean;
    LockHeldDuringMoves, LockReleased: Boolean;
    WriterRejected, WriterAcquired: Boolean;
    AttemptError, CallbackCount: Integer;
    WriterLock: TDBParadoxFamilyLock;
    destructor Destroy; override;
    procedure PersonQueryOpened(DataSet: TDataSet);
  protected
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
  end;

  TSelectableSearchForm = class(TReadOnlyPersonSearchForm)
  public
    SelectedDirectory: string;
    SelectionAccepted: Boolean;
    ErrorCount: Integer;
    LastError: string;
  protected
    function SelectTenantDirectory(out Directory: string): Boolean; override;
    procedure ShowTenantError(const MessageText: string); override;
  end;

  TFailingBindMainForm = class(TForm1)
  public
    FailBinding: Boolean;
    FailNextBinding: Boolean;
  protected
    procedure DoBindReadOnlyTenantViews(ASource: TDataSource;
      AModule: TDataModule2); override;
  end;

  TObservedPersonSnapshot = class(TReadOnlyPersonSearch)
  public
    DestructionCount: PInteger;
    destructor Destroy; override;
  end;

  TFakeReadOnlyTenantSession = class(TInterfacedObject, IReadOnlyTenantSession)
  private
    FActiveDirectory: string;
  public
    FailOpen: Boolean;
    FailReset: Boolean;
    ReturnEmptySnapshot: Boolean;
    SnapshotDestructions: PInteger;
    ResetCount: Integer;
    ReentrantForm: TReadOnlyPersonSearchForm;
    OpenRejected, ResetRejected, ReplaceRejected, CloseRejected: Boolean;
    function ActiveDirectory: string;
    function Capabilities: TTenantSessionCapabilities;
    function Open(const Directory: string): TReadOnlyTenantSnapshot;
    procedure Reset;
  end;

  TSearchUI = class
    Form: TReadOnlyPersonSearchForm;
    Surname, GivenNames: TEdit;
    SearchButton, ResetButton: TButton;
    Candidates: TListBox;
    Status: TLabel;
    Detail: TMemo;
    constructor Create;
    destructor Destroy; override;
    procedure Search(const AName, AGivenNames: string);
  end;

procedure TDelayedImageLink.ActiveChanged;
begin
  inherited ActiveChanged;
  if Assigned(OnChange) then OnChange(Self);
end;

procedure TDelayedImageLink.RecordChanged(Field: TField);
begin
  inherited RecordChanged(Field);
  if Assigned(OnChange) then OnChange(Self);
end;

constructor TDelayedImageProbe.Create(AModule: TDataModule2;
  ASource: TDataSource);
begin
  inherited Create(nil);
  FModule := AModule;
  FModule.FreeNotification(Self);
  FLink := TDelayedImageLink.Create;
  FLink.OnChange := @Changed;
  FLink.DataSource := ASource;
end;

destructor TDelayedImageProbe.Destroy;
begin
  if FModule <> nil then FModule.RemoveFreeNotification(Self);
  FLink.OnChange := nil;
  FLink.Free;
  inherited Destroy;
end;

procedure TDelayedImageProbe.Changed(Sender: TObject);
begin
  Inc(FGeneration);
end;

procedure TDelayedImageProbe.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FModule) then
  begin
    FModule := nil;
    Inc(FGeneration);
  end;
end;

procedure TDelayedImageProbe.Capture;
begin
  FCapturedGeneration := FGeneration;
  FCapturedResult := 'synthetic image for A';
  NaiveResult := '';
  GuardedResult := '';
end;

function TDelayedImageProbe.TryCapture(const AResult: string): Boolean;
begin
  Result := not FRequestsBlocked and (FRequestDepth = 0);
  if not Result then Exit;
  Capture;
  FCapturedResult := AResult;
end;

procedure TDelayedImageProbe.Dispatch;
begin
  if NaiveAccepts then NaiveResult := FCapturedResult;
  if GenerationAccepts then GuardedResult := FCapturedResult;
end;

function TDelayedImageProbe.NaiveAccepts: Boolean;
begin
  Result := (FModule <> nil) and
    FModule.IsConfiguredPersonSelection(FLink.DataSource);
end;

function TDelayedImageProbe.GenerationAccepts: Boolean;
begin
  Result := NaiveAccepts and (FGeneration = FCapturedGeneration);
end;

function TDelayedImageProbe.WrappedSearch(Number: LongInt; BlockRequests,
  FailBeforeSearch: Boolean): TConfiguredPersonNumberResult;
begin
  Inc(FGeneration);
  if BlockRequests then
    if FUseDepth then Inc(FRequestDepth)
    else FRequestsBlocked := True;
  try
    if FailBeforeSearch then
      raise EPreviewSyntheticFailure.Create('Synthetic nested wrapper failure.');
    Result := FModule.SelectConfiguredPersonNumber(FLink.DataSource, Number);
  finally
    if BlockRequests then
      if FUseDepth then Dec(FRequestDepth)
      else FRequestsBlocked := False;
  end;
end;

procedure TDelayedSearchCallback.AfterScroll(DataSet: TDataSet);
begin
  if not Armed or DataSet.EOF or
     (DataSet.FieldByName('Nummer').AsInteger <> 20) then Exit;
  Armed := False;
  Fired := True;
  ControlsWereDisabled := DataSet.ControlsDisabled;
  if CaptureDuringScan then
  begin
    if InvokeNested then
    begin
      GateBeforeNested := Probe.FRequestsBlocked or (Probe.FRequestDepth > 0);
      NestedFailed := False;
      try
        if NestedNameSearch and (OtherModule <> nil) then
          NestedNameResult := OtherModule.SelectConfiguredPersonName(
            OtherSource, 'Al', 'Anna', False)
        else if NestedNameSearch then
          NestedNameResult := Probe.FModule.SelectConfiguredPersonName(
            Probe.FLink.DataSource, 'Al', 'Anna', False)
        else if OtherModule <> nil then
          NestedResult := OtherModule.SelectConfiguredPersonNumber(
            OtherSource, NestedNumber)
        else
          NestedResult := Probe.WrappedSearch(NestedNumber, True, FailNested);
      except
        on E: EPreviewSyntheticFailure do NestedFailed := True;
      end;
      GateAfterNested := Probe.FRequestsBlocked or (Probe.FRequestDepth > 0);
      ControlsDisabledAfterNested := DataSet.ControlsDisabled;
      NumberAfterNested := DataSet.FieldByName('Nummer').AsInteger;
    end;
    CapturedNewDuringScan := Probe.TryCapture('synthetic image for B');
    if CapturedNewDuringScan then Probe.Dispatch;
    AcceptedDuringScan := Probe.GuardedResult = 'synthetic image for B';
    if RaiseOnDelivery then
      raise EPreviewSyntheticFailure.Create('Synthetic delayed-result failure.');
    Exit;
  end;
  GenerationUnchanged := Probe.FGeneration = Probe.FCapturedGeneration;
  Probe.Dispatch;
  AcceptedDuringScan := Probe.GuardedResult = 'synthetic image for A';
  if RaiseOnDelivery then
    raise EPreviewSyntheticFailure.Create('Synthetic delayed-result failure.');
end;

procedure TPreviewInstrumentedDataModule.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Armed and (Operation = opInsert) and (AComponent is TSQLQuery) then
    TSQLQuery(AComponent).AfterOpen := @PersonQueryOpened;
end;

procedure TFailOnceOnScroll.AfterScroll(DataSet: TDataSet);
begin
  if DataSet = nil then ;
  if Armed then
  begin
    Armed := False;
    Fired := True;
    raise EPreviewSyntheticFailure.Create('Synthetic scroll failure.');
  end;
end;

procedure TDirectSearchScroll.AfterScroll(DataSet: TDataSet);
begin
  if not Armed or DataSet.EOF or
     (DataSet.FieldByName('Nummer').AsInteger <> 20) then Exit;
  Armed := False;
  Fired := True;
  ControlsWereDisabled := DataSet.ControlsDisabled;
  if MoveToFirst then DataSet.First else DataSet.Next;
  AtEndAfterMove := DataSet.EOF;
  if not AtEndAfterMove then
    NumberAfterMove := DataSet.FieldByName('Nummer').AsInteger;
  if RaiseAfterMove then
    raise EPreviewSyntheticFailure.Create('Synthetic direct cursor failure.');
end;

procedure TSeparateScanCursorProbe.ScanAfterScroll(DataSet: TDataSet);
begin
  if DataSet = nil then ;
  if SelectionMoved then Exit;
  SelectionMoved := True;
  SelectionDataSet.First;
end;

procedure TSeparateScanCursorProbe.SelectionAfterScroll(DataSet: TDataSet);
begin
  if DataSet = nil then ;
  if ScanMoved then Exit;
  ScanMoved := True;
  ScanDataSet.First;
end;

procedure TParentDisplayFailModule.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Armed and (Operation = opInsert) and (AComponent is TSQLQuery) then
    TSQLQuery(AComponent).AfterOpen := @QueryOpened;
end;

procedure TParentDisplayFailModule.QueryOpened(DataSet: TDataSet);
begin
  if DataSet = nil then ;
  if SkipQueries > 0 then
  begin
    Dec(SkipQueries);
    Exit;
  end;
  Fired := True;
  raise EPreviewSyntheticFailure.Create('Synthetic parent lookup failure.');
end;

destructor TPreviewInstrumentedDataModule.Destroy;
begin
  WriterLock.Free;
  inherited Destroy;
end;

procedure TPreviewInstrumentedDataModule.PersonQueryOpened(DataSet: TDataSet);
var
  AttemptedWriter: TDBParadoxFamilyLock;
begin
  if not SameText(Trim(TSQLQuery(DataSet).SQL.Text), 'SELECT * FROM AWD.DB') then
    Exit;
  Inc(CallbackCount);
  SawBoundary := DataSet.Active and (PreviewMarriageQuery = nil);
  if Mode = 2 then
    raise EPreviewSyntheticFailure.Create('Synthetic preview-open failure.');
  if Mode = 3 then
  begin
    WriterLock := TDBParadoxFamilyLock.Create(TargetFile);
    Exit;
  end;
  if Mode in [5, 6, 7] then
  begin
    if Mode in [6, 7] then
    begin
      OriginalMoved := RenameFile(TargetFile + '.dbparadox.lock', OriginalFile);
      if not OriginalMoved then
        AttemptError := GetLastOSError;
    end;
    AttemptedWriter := nil;
    try
      try
        AttemptedWriter := TDBParadoxFamilyLock.Create(TargetFile);
        WriterAcquired := AttemptedWriter.Locked;
      except
        on EDBParadoxFamilyLockError do WriterRejected := True;
      end;
      if (Mode = 7) and OriginalMoved and WriterAcquired then
      begin
        LockHeldDuringMoves := AttemptedWriter.Locked;
        TableOriginalMoved := RenameFile(TargetFile, SavedTableFile);
        if not TableOriginalMoved then
        begin
          AttemptError := GetLastOSError;
          raise EPreviewSyntheticRefusal.Create('Synthetic table move refused.');
        end;
        ReplacementMoved := RenameFile(ReplacementFile, TargetFile);
        if not ReplacementMoved then
        begin
          AttemptError := GetLastOSError;
          raise EPreviewSyntheticRefusal.Create('Synthetic replacement refused.');
        end;
      end;
    finally
      AttemptedWriter.Free;
      if Mode = 7 then LockReleased := True;
    end;
    Exit;
  end;
  if not (Mode in [1, 4]) then Exit;
  if Mode = 4 then
    WriterLock := TDBParadoxFamilyLock.Create(TargetFile);
  try
    if Mode = 4 then
      LockHeldDuringMoves := (WriterLock <> nil) and WriterLock.Locked;
    OriginalMoved := RenameFile(TargetFile, OriginalFile);
    if not OriginalMoved then
    begin
      AttemptError := GetLastOSError;
      raise EPreviewSyntheticRefusal.Create('Synthetic original move refused.');
    end;
    ReplacementMoved := RenameFile(ReplacementFile, TargetFile);
    if not ReplacementMoved then
    begin
      AttemptError := GetLastOSError;
      raise EPreviewSyntheticRefusal.Create('Synthetic replacement move refused.');
    end;
  finally
    if Mode = 4 then
    begin
      FreeAndNil(WriterLock);
      LockReleased := True;
    end;
  end;
end;

procedure TRemovalObserver.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation = opRemove then
    Removed := True;
end;

constructor TTrackingConfiguredTenantSession.Create(
  AModule: TDataModule2; const Directory: string;
  AProbe: TSessionReleaseProbe);
begin
  inherited Create;
  FModule := AModule;
  FDirectory := ExpandFileName(Directory);
  FProbe := AProbe;
end;

destructor TTrackingConfiguredTenantSession.Destroy;
begin
  if FProbe <> nil then Inc(FProbe.ReleaseCount);
  inherited Destroy;
end;

function TTrackingConfiguredTenantSession.ActiveModule: TDataModule2;
begin
  Result := FModule;
end;

function TTrackingConfiguredTenantSession.ActiveDirectory: string;
begin
  if FModule = nil then Exit('');
  Result := FDirectory;
end;

function TTrackingConfiguredTenantSession.Capabilities:
  TTenantSessionCapabilities;
begin
  Result.CanRead := FModule <> nil;
  Result.CanEdit := False;
  Result.CanSwitch := False;
  Result.CanCreate := False;
end;

function TSelectableSearchForm.SelectTenantDirectory(
  out Directory: string): Boolean;
begin
  Directory := SelectedDirectory;
  Result := SelectionAccepted;
end;

procedure TSelectableSearchForm.ShowTenantError(const MessageText: string);
begin
  Inc(ErrorCount);
  LastError := MessageText;
end;

procedure WriteSyntheticPreviewTable(const FileName: string;
  const BirthYear: RawByteString = '1980';
  const BirthMonth: RawByteString = '';
  const BirthDay: RawByteString = '';
  const SortOrder: RawByteString = 'DBWINUS0';
  const Surname: RawByteString = 'Alpha';
  const GivenNames: RawByteString = 'Anna'; Empty: Boolean = False);
const
  HeaderSize = $800;
  BlockSize = $800;
  FieldCount = 9;
  RecordSize = 60;
  FieldNames: array[0..FieldCount - 1] of string = ('Nummer', 'Name',
    'Vornamen', 'Gebjahr', 'Gebmonat', 'Gebtag', 'Taufjahr', 'Taufmonat',
    'Tauftag');
  FieldWidths: array[0..FieldCount - 1] of Byte = (4, 20, 20, 4, 2, 2, 4, 2, 2);
var
  Data: TBytes;
  Stream: TFileStream;
  Index, Offset: Integer;
begin
  Data := nil;
  SetLength(Data, HeaderSize + BlockSize);
  Data[0] := RecordSize;
  Data[3] := HeaderSize shr 8;
  Data[5] := 2;
  Data[6] := 1;
  Data[$0C] := 1;
  Data[$0E] := 1;
  Data[$10] := 1;
  if Empty then
  begin
    Data[6] := 0;
    Data[$0C] := 0;
    Data[$0E] := 0;
    Data[$10] := 0;
  end;
  Data[$21] := FieldCount;
  Data[$39] := $0C;
  for Index := 0 to FieldCount - 1 do
  begin
    if Index = 0 then
      Data[$78 + Index * 2] := $04
    else
      Data[$78 + Index * 2] := $01;
    Data[$79 + Index * 2] := FieldWidths[Index];
  end;
  Offset := $78 + FieldCount * 6 + 4 + 261;
  for Index := 0 to FieldCount - 1 do
  begin
    Move(FieldNames[Index][1], Data[Offset], Length(FieldNames[Index]));
    Inc(Offset, Length(FieldNames[Index]) + 1);
  end;
  Inc(Offset, FieldCount * SizeOf(Word));
  Move(SortOrder[1], Data[Offset], Length(SortOrder));
  Offset := HeaderSize + 6;
  Data[Offset] := $80;
  Data[Offset + 3] := 10;
  if Surname <> '' then Move(Surname[1], Data[Offset + 4], Length(Surname));
  if GivenNames <> '' then Move(GivenNames[1], Data[Offset + 24], Length(GivenNames));
  if BirthYear <> '' then Move(BirthYear[1], Data[Offset + 44], Length(BirthYear));
  if BirthMonth <> '' then Move(BirthMonth[1], Data[Offset + 48], Length(BirthMonth));
  if BirthDay <> '' then Move(BirthDay[1], Data[Offset + 50], Length(BirthDay));
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticAddressTable(const FileName: string;
  const Address: RawByteString; IncludePreviewDates: Boolean = False;
  const SortOrder: RawByteString = 'intl850');
const
  HeaderSize = $800;
  BlockSize = $800;
  FieldNames: array[0..15] of string =
    ('Nummer', 'Name', 'Vornamen', 'Adr1', 'Adr2', 'PLZ', 'Ort', 'Adrzus',
     'Tel', 'Ema', 'Gebjahr', 'Gebmonat', 'Gebtag', 'Taufjahr', 'Taufmonat',
     'Tauftag');
  Widths: array[0..15] of Byte =
    (4, 20, 20, 20, 20, 20, 20, 20, 4, 20, 4, 2, 2, 4, 2, 2);
var
  Data: TBytes;
  Stream: TFileStream;
  I, Offset, P, RecordSize, FieldCount: Integer;
begin
  RecordSize := 168;
  FieldCount := 10;
  if IncludePreviewDates then
  begin
    Inc(RecordSize, 16);
    Inc(FieldCount, 6);
  end;
  Data := nil;
  SetLength(Data, HeaderSize + BlockSize);
  Data[0] := RecordSize;
  Data[3] := HeaderSize shr 8;
  Data[5] := 2;
  Data[6] := 2;
  Data[$0C] := 1;
  Data[$0E] := 1;
  Data[$10] := 1;
  Data[$21] := FieldCount;
  Data[$39] := $0C;
  for I := 0 to FieldCount - 1 do
  begin
    if I in [0, 8] then Data[$78 + I * 2] := $04
    else Data[$78 + I * 2] := $01;
    Data[$79 + I * 2] := Widths[I];
  end;
  Offset := $78 + FieldCount * 6 + 4 + 261;
  for I := 0 to FieldCount - 1 do
  begin
    Move(FieldNames[I][1], Data[Offset], Length(FieldNames[I]));
    Inc(Offset, Length(FieldNames[I]) + 1);
  end;
  Inc(Offset, FieldCount * SizeOf(Word));
  Move(SortOrder[1], Data[Offset], Length(SortOrder));
  Data[HeaderSize + 4] := RecordSize;
  for I := 0 to 1 do
  begin
    P := HeaderSize + 6 + I * RecordSize;
    Data[P] := $80;
    Data[P + 3] := (I + 1) * 10;
    Move('Alpha', Data[P + 4], 5);
    Move('Anna', Data[P + 24], 4);
  end;
  P := HeaderSize + 6;
  Move(Address[1], Data[P + 44], Length(Address));
  Move('12345', Data[P + 84], 5);
  Move('K'#$94'ln', Data[P + 104], 4);
  Move('test@example.invalid', Data[P + 148], 20);
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticPersonMemoTable(const FileName: string; FieldType: Byte);
const
  HeaderSize = $800;
  BlockSize = $800;
  RecordSize = 76;
  FieldCount = 4;
  FieldNames: array[0..3] of string = ('Nummer', 'Name', 'Vornamen', 'Kommentar');
  Widths: array[0..3] of Byte = (4, 20, 20, 32);
  LongText: RawByteString =
    '!UID: synthetic'#13#10 +
    'Known synthetic sidecar text long enough to exceed the inline memo capacity. '#$BD;
  ShortText: RawByteString = 'Kurz '#$82;
var
  Data, Payload, FieldData, MemoImage: TBytes;
  Writer: TDBParadoxMemoWriter;
  Stream: TFileStream;
  I, Offset, P: Integer;

  procedure PutMemo(Row: Integer; const Text: RawByteString);
  begin
    SetLength(Payload, Length(Text));
    if Length(Text) > 0 then Move(Text[1], Payload[0], Length(Text));
    FieldData := Writer.EncodeBinary(Payload, Widths[3], 'Kommentar');
    Move(FieldData[0], Data[HeaderSize + 6 + Row * RecordSize + 44],
      Length(FieldData));
  end;

begin
  Data := nil;
  SetLength(Data, HeaderSize + BlockSize);
  Data[0] := RecordSize;
  Data[3] := HeaderSize shr 8;
  Data[5] := 2;
  Data[6] := 3;
  Data[$0C] := 1;
  Data[$0E] := 1;
  Data[$10] := 1;
  Data[$21] := FieldCount;
  Data[$39] := $0C;
  for I := 0 to FieldCount - 1 do
  begin
    if I = 0 then Data[$78 + I * 2] := $04
    else if I = 3 then Data[$78 + I * 2] := FieldType
    else Data[$78 + I * 2] := $01;
    Data[$79 + I * 2] := Widths[I];
  end;
  Offset := $78 + FieldCount * 6 + 4 + 261;
  for I := 0 to FieldCount - 1 do
  begin
    Move(FieldNames[I][1], Data[Offset], Length(FieldNames[I]));
    Inc(Offset, Length(FieldNames[I]) + 1);
  end;
  Inc(Offset, FieldCount * SizeOf(Word));
  Move('DBWINUS0', Data[Offset], Length('DBWINUS0'));
  Data[HeaderSize + 4] := RecordSize * 2;
  for I := 0 to 2 do
  begin
    P := HeaderSize + 6 + I * RecordSize;
    Data[P] := $80;
    Data[P + 3] := (I + 1) * 10;
    Move('Alpha', Data[P + 4], 5);
    Move('Anna', Data[P + 24], 4);
  end;
  Writer := TDBParadoxMemoWriter.Create(NewDBParadoxMemoImage(0), 0);
  try
    PutMemo(0, LongText);
    PutMemo(1, ShortText);
    MemoImage := Writer.CopyMemoFile;
  finally
    Writer.Free;
  end;
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
  Stream := TFileStream.Create(ChangeFileExt(FileName, '.MB'), fmCreate);
  try
    Stream.WriteBuffer(MemoImage[0], Length(MemoImage));
  finally
    Stream.Free;
  end;
end;

procedure WriteLegacyTenantCaption(const FileName, Caption: string);
var
  RecordBytes: array[0..AHW52TenantCaptionMaxLength] of Byte;
  Stream: TFileStream;
  LengthByte: Integer;
begin
  RecordBytes[0] := 0;
  FillChar(RecordBytes, SizeOf(RecordBytes), 0);
  LengthByte := Length(Caption);
  if LengthByte > AHW52TenantCaptionMaxLength then
    LengthByte := AHW52TenantCaptionMaxLength;
  RecordBytes[0] := LengthByte;
  if LengthByte > 0 then
    Move(Caption[1], RecordBytes[1], LengthByte);
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(RecordBytes, SizeOf(RecordBytes));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticMarriageTable(const FileName: string;
  const Year: RawByteString = '1950';
  OwnerNumber: LongInt = 10; PartnerNumber: LongInt = 20);
const
  HeaderSize = $800;
  BlockSize = $800;
  FieldCount = 23;
  FieldNames: array[0..FieldCount - 1] of string = ('Numr', 'Nummer', 'Epnum',
    'Verbind', 'Hjahr', 'Hmonat', 'Htag', 'Hort', 'Trauz', 'Sajahr',
    'Samonat', 'Satag', 'Saort', 'Satrauz', 'Hqu', 'Saqu', 'Schqu',
    'Schjahr', 'Schmonat', 'Schtag', 'Schort', 'Indj', 'Indm');
  Widths: array[0..FieldCount - 1] of Byte = (4, 4, 4, 20, 4, 2, 2, 40,
    120, 4, 2, 2, 40, 120, 150, 150, 150, 4, 2, 2, 40, 4, 2);
var
  Data: TBytes;
  Stream: TFileStream;
  I, Offset, RecordSize, RowOffset: Integer;

  procedure PutRowNumber(AOffset: Integer; ANumber: LongInt);
  var
    U: LongWord;
  begin
    U := LongWord(ANumber) xor $80000000;
    Data[AOffset] := Byte(U shr 24);
    Data[AOffset + 1] := Byte(U shr 16);
    Data[AOffset + 2] := Byte(U shr 8);
    Data[AOffset + 3] := Byte(U);
  end;

begin
  Data := nil;
  SetLength(Data, HeaderSize + BlockSize);
  RecordSize := 0;
  for I := 0 to High(Widths) do Inc(RecordSize, Widths[I]);
  Data[0] := RecordSize and $FF;
  Data[1] := RecordSize shr 8;
  Data[3] := HeaderSize shr 8;
  Data[5] := 2;
  Data[6] := 1;
  Data[$0C] := 1;
  Data[$0E] := 1;
  Data[$10] := 1;
  Data[$21] := FieldCount;
  Data[$39] := $0C;
  for I := 0 to FieldCount - 1 do
  begin
    if I < 3 then Data[$78 + I * 2] := $04
    else Data[$78 + I * 2] := $01;
    Data[$79 + I * 2] := Widths[I];
  end;
  Offset := $78 + FieldCount * 6 + 4 + 261;
  for I := 0 to FieldCount - 1 do
  begin
    Move(FieldNames[I][1], Data[Offset], Length(FieldNames[I]));
    Inc(Offset, Length(FieldNames[I]) + 1);
  end;
  Inc(Offset, FieldCount * SizeOf(Word));
  Move('DBWINUS0', Data[Offset], 8);
  Data[HeaderSize + 4] := 0;
  Data[HeaderSize + 5] := 0;
  RowOffset := HeaderSize + 6;
  PutRowNumber(RowOffset, 1);
  PutRowNumber(RowOffset + 4, OwnerNumber);
  PutRowNumber(RowOffset + 8, PartnerNumber);
  Offset := RowOffset + 12;
  Move('Ehe', Data[Offset], Length('Ehe'));
  Inc(Offset, 20);
  Move(Year[1], Data[Offset], 4);
  Inc(Offset, 4);
  Move('01', Data[Offset], 2);
  Inc(Offset, 2);
  Move('02', Data[Offset], 2);
  Inc(Offset, 2 + 40 + 120 + 4 + 2 + 2 + 40 + 120);
  Move('Quelle A', Data[Offset], Length('Quelle A'));
  Inc(Offset, 150 + 150 + 150 + 4 + 2 + 2 + 40);
  Move(Year[1], Data[Offset], 4);
  Inc(Offset, 4);
  Move('01', Data[Offset], 2);
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticPartnershipTable(const FileName: string;
  MissingOptional: Boolean = False; InvalidOwner: Boolean = False);
const
  HeaderSize = $800;
  BlockSize = $800;
  RecordSize = 36;
  FieldCount = 5;
  Widths: array[0..FieldCount - 1] of Byte = (4, 4, 4, 20, 4);
var
  Data: TBytes;
  Stream: TFileStream;
  Names: array[0..FieldCount - 1] of string;
  I, Offset: Integer;

  procedure PutNumber(P: Integer; N: LongInt);
  var
    U: LongWord;
  begin
    U := LongWord(N) xor $80000000;
    Data[P] := Byte(U shr 24);
    Data[P + 1] := Byte(U shr 16);
    Data[P + 2] := Byte(U shr 8);
    Data[P + 3] := Byte(U);
  end;

  procedure PutRow(Row, Owner, Partner: Integer; const Kind, Year: string);
  var
    P: Integer;
  begin
    P := HeaderSize + 6 + Row * RecordSize;
    PutNumber(P, Row + 1);
    if InvalidOwner then Move('10  ', Data[P + 4], 4)
    else PutNumber(P + 4, Owner);
    PutNumber(P + 8, Partner);
    if Kind <> '' then Move(Kind[1], Data[P + 12], Length(Kind));
    if Year <> '' then Move(Year[1], Data[P + 32], Length(Year));
  end;

begin
  Names[0] := 'Numr';
  Names[1] := 'Nummer';
  Names[2] := 'Epnum';
  Names[3] := 'Verbind';
  Names[4] := 'Hjahr';
  if MissingOptional then
  begin
    Names[2] := 'Xpart';
    Names[3] := 'Xkind';
    Names[4] := 'Xyear';
  end;
  Data := nil;
  SetLength(Data, HeaderSize + BlockSize);
  Data[0] := RecordSize;
  Data[3] := HeaderSize shr 8;
  Data[5] := 2;
  Data[6] := 8;
  Data[$0C] := 1;
  Data[$0E] := 1;
  Data[$10] := 1;
  Data[$21] := FieldCount;
  Data[$39] := $0C;
  for I := 0 to FieldCount - 1 do
  begin
    if I < 3 then Data[$78 + I * 2] := $04
    else Data[$78 + I * 2] := $01;
    Data[$79 + I * 2] := Widths[I];
  end;
  if InvalidOwner then Data[$78 + 2] := $01;
  Offset := $78 + FieldCount * 6 + 4 + 261;
  for I := 0 to FieldCount - 1 do
  begin
    Move(Names[I][1], Data[Offset], Length(Names[I]));
    Inc(Offset, Length(Names[I]) + 1);
  end;
  Inc(Offset, FieldCount * SizeOf(Word));
  Move('DBWINUS0', Data[Offset], 8);
  Data[HeaderSize + 4] := Byte((RecordSize * 7) and $FF);
  Data[HeaderSize + 5] := Byte((RecordSize * 7) shr 8);
  PutRow(0, 10, 20, 'Ehe', '1950');
  PutRow(1, 10, 50, 'Verbindung', '');
  PutRow(2, 10, 70, '', '1980');
  PutRow(3, 10, 99, '', '');
  PutRow(4, 10, 0, '', '');
  PutRow(5, 10, -1, '', '');
  PutRow(6, 10, 10, '', '');
  PutRow(7, 40, 10, 'Ehe', '1950');
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticSourceTable(const FileName: string;
  NumberType, NumberWidth: Byte; const Title1: RawByteString = 'Quelle A';
  const Title2: RawByteString = 'Quelle A');
const
  HeaderSize = $800;
  BlockSize = $800;
  FieldCount = 12;
  FieldNames: array[0..FieldCount - 1] of string = ('N', 'Titel', 'Abk',
    'Ereig', 'Von', 'Bis', 'Standort', 'Publ', 'Rep', 'Bem', 'Bestand', 'Med');
  FieldWidths: array[0..FieldCount - 1] of Byte =
    (4, 80, 80, 40, 10, 10, 40, 20, 60, 20, 40, 20);
var
  Data: TBytes;
  Stream: TFileStream;
  Index, Offset, RecordSize: Integer;

  procedure WriteRow(RowIndex, Number: Integer; const Abbreviation: string;
    const Title: RawByteString);
  var
    P: Integer;
  begin
    P := HeaderSize + 6 + RowIndex * RecordSize;
    if NumberWidth >= 4 then
    begin
      Data[P] := $80;
      Data[P + 3] := Number;
    end;
    Inc(P, NumberWidth);
    if Title <> '' then Move(Title[1], Data[P], Length(Title));
    Inc(P, 80);
    Move(Abbreviation[1], Data[P], Length(Abbreviation));
    Inc(P, 80);
    Move('Kirchenbuch', Data[P], Length('Kirchenbuch'));
    Inc(P, 40);
    Move('1700', Data[P], 4);
    Inc(P, 10);
    Move('1900', Data[P], 4);
    Inc(P, 10);
    Move('Bonn', Data[P], 4);
    Inc(P, 40 + 20);
    Move('Archiv', Data[P], 6);
    Inc(P, 60 + 20);
    Move('B-1', Data[P], 3);
    Inc(P, 40);
    Move('Papier', Data[P], 6);
  end;

begin
  Data := nil;
  SetLength(Data, HeaderSize + BlockSize);
  RecordSize := 420 + NumberWidth;
  Data[0] := RecordSize and $FF;
  Data[1] := RecordSize shr 8;
  Data[3] := HeaderSize shr 8;
  Data[5] := 2;
  Data[6] := 2;
  Data[$0C] := 1;
  Data[$0E] := 1;
  Data[$10] := 1;
  Data[$21] := FieldCount;
  Data[$39] := $0C;
  for Index := 0 to FieldCount - 1 do
  begin
    if Index = 0 then
    begin
      Data[$78 + Index * 2] := NumberType;
      Data[$79 + Index * 2] := NumberWidth;
    end
    else
    begin
      if Index in [7, 9] then
        Data[$78 + Index * 2] := $0C
      else
        Data[$78 + Index * 2] := $01;
      Data[$79 + Index * 2] := FieldWidths[Index];
    end;
  end;
  Offset := $78 + FieldCount * 6 + 4 + 261;
  for Index := 0 to FieldCount - 1 do
  begin
    Move(FieldNames[Index][1], Data[Offset], Length(FieldNames[Index]));
    Inc(Offset, Length(FieldNames[Index]) + 1);
  end;
  Inc(Offset, FieldCount * SizeOf(Word));
  Move('ANSIINTL'#0, Data[Offset], Length('ANSIINTL') + 1);
  Data[HeaderSize + 4] := RecordSize and $FF;
  Data[HeaderSize + 5] := RecordSize shr 8;
  WriteRow(0, 20, 'LATE', Title1);
  WriteRow(1, 10, 'EARLY', Title2);
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure WriteWritableSourceRegistry(const FileName: string);
const
  Names: array[0..11] of string = ('N', 'Titel', 'Abk', 'Ereig', 'Von',
    'Bis', 'Standort', 'Publ', 'Rep', 'Bem', 'Bestand', 'Med');
  Widths: array[0..11] of Byte = (4, 80, 80, 40, 10, 10, 40, 20, 60, 20, 40, 20);
var
  Header, Primary, IndexData, IndexTree, Memo: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Built: TDBParadoxBuiltFiles;
  IndexBuilt: TDBParadoxBuiltSecondaryIndex;
  Records: TDBParadoxSecondaryRecords;
  Factory: TDBParadoxComparatorFactory;
  MemoWriter: TDBParadoxMemoWriter;
  Stream: TFileStream;
  I, Offset: Integer;
  Titles: array[0..1] of AnsiString = ('Kirchenbuch', 'Standesamt');

  procedure Save(const AName: string; const ABytes: TBytes);
  begin
    Stream := TFileStream.Create(AName, fmCreate);
    try
      if Length(ABytes) > 0 then Stream.WriteBuffer(ABytes[0], Length(ABytes));
    finally
      Stream.Free;
    end;
  end;

  procedure PutName(const AValue: AnsiString);
  begin
    Move(AValue[1], IndexData[Offset], Length(AValue));
    Inc(Offset, Length(AValue) + 1);
  end;

begin
  Header := nil;
  Primary := nil;
  IndexData := nil;
  IndexTree := nil;
  Fields := nil;
  Rows := nil;
  Records := nil;
  WriteSyntheticSourceTable(FileName, $16, 4);
  SetLength(Header, $800);
  Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
  try
    Stream.ReadBuffer(Header[0], Length(Header));
  finally
    Stream.Free;
  end;
  FillChar(Header[6], $10 - 6 + 1, 0);
  Header[$23] := 1;
  SetLength(Primary, $800);
  Primary[0] := 10; Primary[3] := 8; Primary[4] := 1; Primary[5] := 2;
  Primary[$21] := 1; Primary[$58] := $16; Primary[$59] := 4;
  SetLength(Fields, Length(Names));
  for I := Low(Names) to High(Names) do
  begin
    Fields[I].Name := Names[I];
    Fields[I].Length := Widths[I];
    if I = 0 then Fields[I].TypeCode := $16
    else if I in [7, 9] then Fields[I].TypeCode := $0C
    else Fields[I].TypeCode := $01;
  end;
  SetLength(Rows, 2);
  for I := 0 to High(Rows) do
  begin
    SetLength(Rows[I], Length(Names));
    Rows[I][1] := UnicodeString(Titles[I]);
  end;
  Rows[0][7] := UnicodeString(StringOfChar('X', 120));
  Memo := NewDBParadoxMemoImage(0);
  MemoWriter := TDBParadoxMemoWriter.Create(Memo, 0);
  try
    Built := BuildDBParadoxTableFiles(Header, Primary, Fields, 0, Rows,
      MemoWriter, 1252);
    Memo := MemoWriter.CopyMemoFile;
  finally
    MemoWriter.Free;
  end;
  Save(FileName, Built.DatabaseFile);
  Save(ChangeFileExt(FileName, '.PX'), Built.PrimaryIndexFile);
  Save(ChangeFileExt(FileName, '.MB'), Memo);

  SetLength(IndexData, $800);
  SetLength(IndexTree, $800);
  IndexData[0] := 86; IndexData[3] := 8;
  IndexData[4] := 8; IndexData[5] := 2;
  IndexData[$21] := 3; IndexData[$23] := 2;
  IndexData[$39] := $0C; IndexData[$55] := 1;
  IndexData[$78] := $01; IndexData[$79] := 80;
  IndexData[$7A] := $16; IndexData[$7B] := 4;
  IndexData[$7C] := $03; IndexData[$7D] := 2;
  IndexTree[0] := 90; IndexTree[3] := 8;
  IndexTree[4] := 7; IndexTree[5] := 2;
  IndexTree[$21] := 2; IndexTree[$23] := 2;
  Move(IndexData[$78], IndexTree[$58], 4);
  Offset := $78 + 3 * 6 + 4 + 261;
  PutName('Titel'); PutName('N'); PutName('Blk Num');
  Inc(Offset, 3 * SizeOf(Word));
  PutName('ANSIINTL'); PutName('tit');
  SetLength(Records, 2);
  for I := 0 to 1 do
  begin
    SetLength(Records[I].Key, 84);
    Move(Titles[I][1], Records[I].Key[0], Length(Titles[I]));
    Records[I].Key[80] := $80;
    Records[I].Key[83] := I + 1;
    Records[I].DataBlockNumber := 1;
  end;
  Factory := TDBParadoxComparatorFactory.Create;
  try
    Factory.RegisterComparatorForSortOrder('ANSIINTL',
      TDBParadoxAnsiIntlExperimentalComparator.Create);
    IndexBuilt := BuildDBParadoxSecondaryIndexFilesWithComparators(
      IndexData, IndexTree, 1, Records, Factory);
  finally
    Factory.Free;
  end;
  Save(ChangeFileExt(FileName, '.XG0'), IndexBuilt.DataFile);
  Save(ChangeFileExt(FileName, '.YG0'), IndexBuilt.IndexFile);
end;

procedure WriteSyntheticPlaceTable(const FileName: string);
const
  HeaderSize = $800;
  Width = 40;
var
  Data: TBytes;
  Stream: TFileStream;
  Offset: Integer;
begin
  Data := nil;
  SetLength(Data, $1000);
  Data[0] := Width;
  Data[3] := HeaderSize shr 8;
  Data[5] := 2;
  Data[6] := 2;
  Data[$0C] := 1;
  Data[$0E] := 1;
  Data[$10] := 1;
  Data[$21] := 1;
  Data[$39] := $0C;
  Data[$78] := $01;
  Data[$79] := Width;
  Offset := $78 + 6 + 4 + 261;
  Move('Ort', Data[Offset], 3);
  Inc(Offset, 4 + SizeOf(Word));
  Move('intl850', Data[Offset], 7);
  Data[HeaderSize + 4] := Width;
  Move('Bonn', Data[HeaderSize + 6], 4);
  Move('K'#148'ln', Data[HeaderSize + 6 + Width], 4);
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticSwitchTable(const FileName, Surname, ChildName,
  FatherName: string; SecondNumber: Integer = 20;
  const SortOrder: RawByteString = 'DBWINUS0');
const
  HeaderSize = $800;
  BlockSize = $800;
  FieldCount = 10;
  RecordSize = 64;
  FieldNames: array[0..FieldCount - 1] of string = ('Nummer', 'Vater', 'Name',
    'Vornamen', 'Gebjahr', 'Gebmonat', 'Gebtag', 'Taufjahr', 'Taufmonat',
    'Tauftag');
  FieldWidths: array[0..FieldCount - 1] of Byte = (4, 4, 20, 20, 4, 2, 2, 4, 2, 2);
var
  Data: TBytes;
  Stream: TFileStream;
  Index, Offset: Integer;

  procedure WriteRow(RowIndex, Number, Father: Integer; const GivenName: string);
  var
    P: Integer;
  begin
    P := HeaderSize + 6 + RowIndex * RecordSize;
    Data[P] := $80;
    Data[P + 3] := Number;
    if Father <> 0 then
    begin
      Data[P + 4] := $80;
      Data[P + 7] := Father;
    end;
    Move(Surname[1], Data[P + 8], Length(Surname));
    Move(GivenName[1], Data[P + 28], Length(GivenName));
  end;

begin
  Data := nil;
  SetLength(Data, HeaderSize + BlockSize);
  Data[0] := RecordSize;
  Data[3] := HeaderSize shr 8;
  Data[5] := 2;
  Data[6] := 2;
  Data[$0C] := 1;
  Data[$0E] := 1;
  Data[$10] := 1;
  Data[$21] := FieldCount;
  Data[$39] := $0C;
  for Index := 0 to FieldCount - 1 do
  begin
    if Index < 2 then
      Data[$78 + Index * 2] := $04
    else
      Data[$78 + Index * 2] := $01;
    Data[$79 + Index * 2] := FieldWidths[Index];
  end;
  Offset := $78 + FieldCount * 6 + 4 + 261;
  for Index := 0 to FieldCount - 1 do
  begin
    Move(FieldNames[Index][1], Data[Offset], Length(FieldNames[Index]));
    Inc(Offset, Length(FieldNames[Index]) + 1);
  end;
  Inc(Offset, FieldCount * SizeOf(Word));
  Move(SortOrder[1], Data[Offset], Length(SortOrder));
  Data[HeaderSize + 4] := RecordSize;
  WriteRow(0, 10, 20, ChildName);
  WriteRow(1, SecondNumber, 0, FatherName);
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticRelativesTable(const FileName: string);
const
  HeaderSize = $800;
  BlockSize = $800;
  FieldCount = 10;
  RecordSize = 91;
  RowCount = 8;
  FieldNames: array[0..FieldCount - 1] of string = ('Nummer', 'Vater',
    'Mutter', 'Name', 'Vornamen', 'Gebjahr', 'Stjahr', 'Geschlecht',
    'Gebort', 'IDNR');
  FieldWidths: array[0..FieldCount - 1] of Byte = (4, 4, 4, 20, 20, 4, 4, 1,
    20, 10);
var
  Data: TBytes;
  Stream: TFileStream;
  Index, Offset: Integer;

  procedure PutNumber(P: Integer; N: LongInt);
  var
    U: LongWord;
  begin
    U := LongWord(N) xor $80000000;
    Data[P] := Byte(U shr 24);
    Data[P + 1] := Byte(U shr 16);
    Data[P + 2] := Byte(U shr 8);
    Data[P + 3] := Byte(U);
  end;

  procedure PutText(P: Integer; const S: string);
  begin
    if S <> '' then Move(S[1], Data[P], Length(S));
  end;

  procedure PutRow(Row, Number, Father, Mother: LongInt;
    const Surname, Given, BirthYear, DeathYear, Gender: string);
  var
    P: Integer;
  begin
    P := HeaderSize + 6 + Row * RecordSize;
    PutNumber(P, Number);
    if Father <> 0 then PutNumber(P + 4, Father);
    if Mother <> 0 then PutNumber(P + 8, Mother);
    PutText(P + 12, Surname);
    PutText(P + 32, Given);
    PutText(P + 52, BirthYear);
    PutText(P + 56, DeathYear);
    PutText(P + 60, Gender);
  end;

begin
  Data := nil;
  SetLength(Data, HeaderSize + BlockSize);
  Data[0] := RecordSize;
  Data[3] := HeaderSize shr 8;
  Data[5] := 2;
  Data[6] := RowCount;
  Data[$0C] := 1;
  Data[$0E] := 1;
  Data[$10] := 1;
  Data[$21] := FieldCount;
  Data[$39] := $0C;
  for Index := 0 to FieldCount - 1 do
  begin
    if Index < 3 then Data[$78 + Index * 2] := $04
    else Data[$78 + Index * 2] := $01;
    Data[$79 + Index * 2] := FieldWidths[Index];
  end;
  Offset := $78 + FieldCount * 6 + 4 + 261;
  for Index := 0 to FieldCount - 1 do
  begin
    Move(FieldNames[Index][1], Data[Offset], Length(FieldNames[Index]));
    Inc(Offset, Length(FieldNames[Index]) + 1);
  end;
  Inc(Offset, FieldCount * SizeOf(Word));
  Move('DBWINUS0'[1], Data[Offset], 8);
  Data[HeaderSize + 4] := Byte((RecordSize * (RowCount - 1)) and $FF);
  Data[HeaderSize + 5] := Byte((RecordSize * (RowCount - 1)) shr 8);
  PutRow(0, 6, 18, 17, 'Schuechter', 'Markus', '1963', '', 'm');
  PutRow(1, 18, 100, 101, 'Schuechter', 'Wilhelm', '1938', '', 'm');
  PutRow(2, 17, 0, 0, 'Mustermann', 'Mathilde', '1940', '', 'w');
  PutRow(3, 100, 0, 0, 'Schuechter', 'Altvater', '1900', '', 'm');
  PutRow(4, 101, 0, 0, 'Schuechter', 'Altmutter', '1902', '', 'w');
  PutRow(5, 1, 100, 101, 'Mustermann', 'Max, Manfred', '1943', '', 'm');
  PutRow(6, 9, 100, 101, 'Mustermann', 'Hans', '1942', '', 'm');
  PutRow(7, 11, 1, 0, 'Mustermann', 'Erwin', '1972', '', 'm');
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticAdoptionTable(const FileName: string);
const
  HeaderSize = $800;
  BlockSize = $800;
  FieldCount = 3;
  RecordSize = 12;
  FieldNames: array[0..FieldCount - 1] of string = ('Nummer', 'Av', 'Am');
  FieldWidths: array[0..FieldCount - 1] of Byte = (4, 4, 4);
var
  Data: TBytes;
  Stream: TFileStream;
  Index, Offset: Integer;

  procedure PutNumber(P: Integer; N: LongInt);
  var
    U: LongWord;
  begin
    U := LongWord(N) xor $80000000;
    Data[P] := Byte(U shr 24);
    Data[P + 1] := Byte(U shr 16);
    Data[P + 2] := Byte(U shr 8);
    Data[P + 3] := Byte(U);
  end;

  procedure PutRow(Row, Number, AdoptiveFather, AdoptiveMother: LongInt);
  var
    P: Integer;
  begin
    P := HeaderSize + 6 + Row * RecordSize;
    PutNumber(P, Number);
    if AdoptiveFather <> 0 then PutNumber(P + 4, AdoptiveFather);
    if AdoptiveMother <> 0 then PutNumber(P + 8, AdoptiveMother);
  end;

begin
  Data := nil;
  SetLength(Data, HeaderSize + BlockSize);
  Data[0] := RecordSize;
  Data[3] := HeaderSize shr 8;
  Data[5] := 2;
  Data[6] := 2;
  Data[$0C] := 1;
  Data[$0E] := 1;
  Data[$10] := 1;
  Data[$21] := FieldCount;
  Data[$39] := $0C;
  for Index := 0 to FieldCount - 1 do
  begin
    Data[$78 + Index * 2] := $04;
    Data[$79 + Index * 2] := FieldWidths[Index];
  end;
  Offset := $78 + FieldCount * 6 + 4 + 261;
  for Index := 0 to FieldCount - 1 do
  begin
    Move(FieldNames[Index][1], Data[Offset], Length(FieldNames[Index]));
    Inc(Offset, Length(FieldNames[Index]) + 1);
  end;
  Inc(Offset, FieldCount * SizeOf(Word));
  Move('DBWINUS0'[1], Data[Offset], 8);
  Data[HeaderSize + 4] := RecordSize;
  PutRow(0, 6, 1, 17);
  PutRow(1, 9, 0, 0);
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticIndexedSwitchTable(const FileName: string);
const
  Names: array[0..9] of string = ('Nummer', 'Vater', 'Name', 'Vornamen',
    'Gebjahr', 'Gebmonat', 'Gebtag', 'Taufjahr', 'Taufmonat', 'Tauftag');
  Widths: array[0..9] of Byte = (4, 4, 20, 20, 4, 2, 2, 4, 2, 2);
var
  DatabaseTemplate, IndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Built: TDBParadoxBuiltFiles;
  Stream: TFileStream;
  Index: Integer;
begin
  DatabaseTemplate := nil;
  IndexTemplate := nil;
  Fields := nil;
  WriteSyntheticSwitchTable(FileName, 'Adler', 'Anna', 'Anton', 20, 'intl850');
  SetLength(DatabaseTemplate, $800);
  Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
  try
    Stream.ReadBuffer(DatabaseTemplate[0], Length(DatabaseTemplate));
  finally
    Stream.Free;
  end;
  FillChar(DatabaseTemplate[6], $10 - 6 + 1, 0);
  DatabaseTemplate[$23] := 1;
  SetLength(IndexTemplate, $800);
  IndexTemplate[0] := 10;
  IndexTemplate[3] := 8;
  IndexTemplate[4] := 1;
  IndexTemplate[5] := 2;
  IndexTemplate[$21] := 1;
  IndexTemplate[$58] := $04;
  IndexTemplate[$59] := 4;
  SetLength(Fields, Length(Names));
  for Index := Low(Names) to High(Names) do
  begin
    Fields[Index].Name := Names[Index];
    Fields[Index].Length := Widths[Index];
    if Index < 2 then Fields[Index].TypeCode := $04
    else Fields[Index].TypeCode := $01;
  end;
  Built := BuildDBParadoxTableFiles(DatabaseTemplate, IndexTemplate, Fields,
    0, [['10', '20', 'Adler', 'Anna', '', '', '', '', '', ''],
        ['20', '', 'Adler', 'Anton', '', '', '', '', '', '']]);
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Built.DatabaseFile[0], Length(Built.DatabaseFile));
  finally
    Stream.Free;
  end;
  Stream := TFileStream.Create(ChangeFileExt(FileName, '.PX'), fmCreate);
  try
    Stream.WriteBuffer(Built.PrimaryIndexFile[0], Length(Built.PrimaryIndexFile));
  finally
    Stream.Free;
  end;
end;

procedure AddSyntheticNameIndex(const FileName: string);
var
  DataTemplate, TreeTemplate: TBytes;
  Records: TDBParadoxSecondaryRecords;
  Built: TDBParadoxBuiltSecondaryIndex;
  Factory: TDBParadoxComparatorFactory;
  Stream: TFileStream;
  Offset, I: Integer;
  Names: array[0..3] of AnsiString = ('Name', 'Vornamen', 'Nummer', 'Blk Num');
  Given: array[0..1] of AnsiString = ('Anna', 'Anton');

  procedure PutString(const Value: AnsiString);
  begin
    Move(Value[1], DataTemplate[Offset], Length(Value));
    Inc(Offset, Length(Value) + 1);
  end;

begin
  DataTemplate := nil;
  TreeTemplate := nil;
  Records := nil;
  SetLength(DataTemplate, $800);
  SetLength(TreeTemplate, $800);
  DataTemplate[0] := 46;
  DataTemplate[3] := 8;
  DataTemplate[4] := 8;
  DataTemplate[5] := 2;
  DataTemplate[$21] := 4;
  DataTemplate[$23] := 3;
  DataTemplate[$39] := $0C;
  DataTemplate[$55] := 1;
  DataTemplate[$78] := $01; DataTemplate[$79] := 20;
  DataTemplate[$7A] := $01; DataTemplate[$7B] := 20;
  DataTemplate[$7C] := $04; DataTemplate[$7D] := 4;
  DataTemplate[$7E] := $03; DataTemplate[$7F] := 2;
  TreeTemplate[0] := 50;
  TreeTemplate[3] := 8;
  TreeTemplate[4] := 7;
  TreeTemplate[5] := 2;
  TreeTemplate[$21] := 3;
  TreeTemplate[$23] := 3;
  Move(DataTemplate[$78], TreeTemplate[$58], 6);
  Offset := $78 + 4 * 6 + 4 + 261;
  for I := Low(Names) to High(Names) do PutString(Names[I]);
  Inc(Offset, 4 * SizeOf(Word));
  PutString('intl850');
  PutString('PersonName');
  SetLength(Records, 2);
  for I := 0 to 1 do
  begin
    SetLength(Records[I].Key, 44);
    Move('Adler'[1], Records[I].Key[0], 5);
    Move(Given[I][1], Records[I].Key[20], Length(Given[I]));
    Records[I].Key[40] := $80;
    Records[I].Key[43] := (I + 1) * 10;
    Records[I].DataBlockNumber := 1;
  end;
  Factory := TDBParadoxComparatorFactory.Create;
  try
    Factory.RegisterComparatorForSortOrder('intl850',
      TDBParadoxIntl850ExperimentalComparator.Create);
    Built := BuildDBParadoxSecondaryIndexFilesWithComparators(DataTemplate,
      TreeTemplate, 1, Records, Factory);
  finally
    Factory.Free;
  end;
  Stream := TFileStream.Create(ChangeFileExt(FileName, '.XG0'), fmCreate);
  try
    Stream.WriteBuffer(Built.DataFile[0], Length(Built.DataFile));
  finally
    Stream.Free;
  end;
  Stream := TFileStream.Create(ChangeFileExt(FileName, '.YG0'), fmCreate);
  try
    Stream.WriteBuffer(Built.IndexFile[0], Length(Built.IndexFile));
  finally
    Stream.Free;
  end;
end;

procedure WriteSyntheticParentTable(const FileName: string;
  DuplicateParent: Boolean = False; InvalidField: Boolean = False;
  AccentMother: Boolean = False; SiblingCase: Boolean = False;
  AmbiguousSiblingCase: Boolean = False; MissingFather: Boolean = False);
const
  HeaderSize = $800;
  BlockSize = $800;
  FieldCount = 5;
  RecordSize = 52;
  FieldNames: array[0..FieldCount - 1] of string =
    ('Nummer', 'Vater', 'Mutter', 'Name', 'Vornamen');
  Widths: array[0..FieldCount - 1] of Byte = (4, 4, 4, 20, 20);
var
  Data: TBytes;
  Stream: TFileStream;
  I, Offset: Integer;

  procedure PutNumber(P: Integer; N: LongInt);
  var
    U: LongWord;
  begin
    U := LongWord(N) xor $80000000;
    Data[P] := Byte(U shr 24);
    Data[P + 1] := Byte(U shr 16);
    Data[P + 2] := Byte(U shr 8);
    Data[P + 3] := Byte(U);
  end;

  procedure PutRow(Row, Number, Father, Mother: LongInt; const Given: string);
  var
    P: Integer;
  begin
    P := HeaderSize + 6 + Row * RecordSize;
    PutNumber(P, Number);
    if InvalidField then
    begin
      Data[P + 4] := Ord('2');
      Data[P + 5] := Ord('0');
    end
    else if Father <> Low(LongInt) then PutNumber(P + 4, Father);
    PutNumber(P + 8, Mother);
    Move('Alpha', Data[P + 12], 5);
    Move(Given[1], Data[P + 32], Length(Given));
  end;

begin
  Data := nil;
  SetLength(Data, HeaderSize + BlockSize);
  Data[0] := RecordSize;
  Data[3] := HeaderSize shr 8;
  Data[5] := 2;
  if SiblingCase then Data[6] := 8
  else if AmbiguousSiblingCase then Data[6] := 6
  else Data[6] := 3;
  Data[$0C] := 1;
  Data[$0E] := 1;
  Data[$10] := 1;
  Data[$21] := FieldCount;
  Data[$39] := $0C;
  for I := 0 to FieldCount - 1 do
  begin
    if (I < 3) and not (InvalidField and (I = 1)) then
      Data[$78 + I * 2] := $04
    else Data[$78 + I * 2] := $01;
    Data[$79 + I * 2] := Widths[I];
  end;
  Offset := $78 + FieldCount * 6 + 4 + 261;
  for I := 0 to FieldCount - 1 do
  begin
    if MissingFather and (I = 1) then Move('Other', Data[Offset], 5)
    else Move(FieldNames[I][1], Data[Offset], Length(FieldNames[I]));
    Inc(Offset, Length(FieldNames[I]) + 1);
  end;
  Inc(Offset, FieldCount * SizeOf(Word));
  if AccentMother or SiblingCase then
    Move('intl850', Data[Offset], Length('intl850'))
  else
    Move('DBWINUS0', Data[Offset], Length('DBWINUS0'));
  if SiblingCase then
  begin
    Data[HeaderSize + 4] := Byte((RecordSize * 7) and $FF);
    Data[HeaderSize + 5] := Byte((RecordSize * 7) shr 8);
  end
  else if AmbiguousSiblingCase then
  begin
    Data[HeaderSize + 4] := Byte((RecordSize * 5) and $FF);
    Data[HeaderSize + 5] := Byte((RecordSize * 5) shr 8);
  end
  else Data[HeaderSize + 4] := RecordSize * 2;
  PutRow(0, 10, 20, 30, 'Anna');
  if SiblingCase then
  begin
    PutRow(1, 20, 0, 0, 'Vater');
    PutRow(2, 30, 0, 0, 'Mutter');
    PutRow(3, 40, 20, 30, 'Beide');
    PutRow(4, 50, 20, -1, 'Vaterkind');
    Data[HeaderSize + 6 + 4 * RecordSize + 33] := $84;
    PutRow(5, 60, 60, 30, 'Mutterkind');
    PutRow(6, 70, 20, 30, 'Doppelt');
    PutRow(7, 70, 0, 0, 'Anders');
  end
  else if AmbiguousSiblingCase then
  begin
    PutRow(1, 20, 0, 0, 'Vater');
    PutRow(2, 20, 0, 0, 'Doppelt');
    PutRow(3, 30, 0, 0, 'Mutter');
    PutRow(4, 40, 0, 30, 'Mutterkind');
    PutRow(5, 50, 20, 30, 'Beide');
  end
  else if DuplicateParent then
  begin
    PutRow(1, 20, Low(LongInt), 0, 'Anton');
    PutRow(2, 20, 0, 0, 'Berta');
  end
  else
  begin
    PutRow(1, 20, 0, 40, 'Anton');
    PutRow(2, 30, -1, 30, 'Berta');
    if AccentMother then Data[HeaderSize + 6 + 2 * RecordSize + 33] := $82;
  end;
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    Stream.WriteBuffer(Data[0], Length(Data));
  finally
    Stream.Free;
  end;
end;

function SamplePerson(Number: LongInt; const Surname, GivenNames,
  BirthYear: string): TSearchPerson;
begin
  Result := Default(TSearchPerson);
  Result.Number := Number;
  Result.Surname := Surname;
  Result.GivenNames := GivenNames;
  Result.BirthYear := BirthYear;
end;

procedure TFailingBindMainForm.DoBindReadOnlyTenantViews(ASource: TDataSource;
  AModule: TDataModule2);
begin
  if FailBinding or FailNextBinding then
  begin
    FailNextBinding := False;
    AuswahlFrame.BindReadOnlySelection(ASource);
    DetailsFrame.BindReadOnlySelection(ASource);
    BearbeitenFrame.BindReadOnlyChildren(ASource, AModule);
    raise EPreviewSyntheticFailure.Create('injected binding failure');
  end;
  inherited DoBindReadOnlyTenantViews(ASource, AModule);
end;

function TFakeReadOnlyTenantSession.Open(
  const Directory: string): TReadOnlyTenantSnapshot;
var
  Form: TReadOnlyPersonSearchForm;
  Observed: TObservedPersonSnapshot;
begin
  if ReentrantForm <> nil then
  begin
    Form := ReentrantForm;
    ReentrantForm := nil;
    try
      Form.OpenTenantDirectory('nested');
    except
      on E: EReadOnlyPersonSearch do OpenRejected := True;
    end;
    try
      Form.SetPeople([]);
    except
      on E: EReadOnlyPersonSearch do ResetRejected := True;
    end;
    try
      Form.SetTenantSession(nil);
    except
      on E: EReadOnlyPersonSearch do ReplaceRejected := True;
    end;
    try
      Form.CloseTenant;
    except
      on E: EReadOnlyPersonSearch do CloseRejected := True;
    end;
    ReentrantForm := Form;
  end;
  if FailOpen then
    raise Exception.Create('candidate failed');
  if ReturnEmptySnapshot then
    Result.People := nil
  else
  begin
    Observed := TObservedPersonSnapshot.Create(
      [SamplePerson(42, 'Sitzung', 'Anna', '')]);
    Observed.DestructionCount := SnapshotDestructions;
    Result.People := Observed;
  end;
  Result.PartnershipsAvailable := False;
  Result.SourceMetadataAvailable := False;
  if Result.People <> nil then
    FActiveDirectory := ExpandFileName(Directory);
end;

function TFakeReadOnlyTenantSession.ActiveDirectory: string;
begin
  Result := FActiveDirectory;
end;

function TFakeReadOnlyTenantSession.Capabilities:
  TTenantSessionCapabilities;
begin
  Result.CanRead := FActiveDirectory <> '';
  Result.CanEdit := False;
  Result.CanSwitch := True;
  Result.CanCreate := False;
end;

destructor TObservedPersonSnapshot.Destroy;
begin
  if DestructionCount <> nil then Inc(DestructionCount^);
  inherited Destroy;
end;

procedure TFakeReadOnlyTenantSession.Reset;
var
  Form: TReadOnlyPersonSearchForm;
begin
  Inc(ResetCount);
  if ReentrantForm <> nil then
  begin
    Form := ReentrantForm;
    ReentrantForm := nil;
    try
      Form.OpenTenantDirectory('nested');
    except
      on E: EReadOnlyPersonSearch do OpenRejected := True;
    end;
    try
      Form.SetPeople([]);
    except
      on E: EReadOnlyPersonSearch do ResetRejected := True;
    end;
    try
      Form.SetTenantSession(nil);
    except
      on E: EReadOnlyPersonSearch do ReplaceRejected := True;
    end;
    try
      Form.CloseTenant;
    except
      on E: EReadOnlyPersonSearch do CloseRejected := True;
    end;
    ReentrantForm := Form;
  end;
  if FailReset then
    raise Exception.Create('reset failed');
  FActiveDirectory := '';
end;

constructor TSearchUI.Create;
begin
  inherited Create;
  Form := TSelectableSearchForm.Create(nil);
  Form.SetPeople([SamplePerson(20, 'Muster', 'Anna', '1950'),
    SamplePerson(10, 'Alpha', 'Anna', '1980'),
    SamplePerson(30, 'Muster', 'Anna', '1900'),
    SamplePerson(15, 'Muster', 'Berta', '1940')]);
  Surname := Form.FindComponent('edtSurname') as TEdit;
  GivenNames := Form.FindComponent('edtGivenNames') as TEdit;
  SearchButton := Form.FindComponent('btnSearch') as TButton;
  ResetButton := Form.FindComponent('btnReset') as TButton;
  Candidates := Form.FindComponent('lstCandidates') as TListBox;
  Status := Form.FindComponent('lblStatus') as TLabel;
  Detail := Form.FindComponent('memDetail') as TMemo;
end;

destructor TSearchUI.Destroy;
begin
  Form.Free;
  inherited Destroy;
end;

procedure TSearchUI.Search(const AName, AGivenNames: string);
begin
  Surname.Text := AName;
  GivenNames.Text := AGivenNames;
  SearchButton.Click;
end;

procedure TTestAHW52ReadOnlyPersonSearch.InjectedTenantSessionPreservesStateOnFailure;
var
  UI: TSearchUI;
  Fake: TFakeReadOnlyTenantSession;
  Session: IReadOnlyTenantSession;
  Failed: Boolean;
begin
  UI := TSearchUI.Create;
  Fake := TFakeReadOnlyTenantSession.Create;
  Session := Fake;
  try
    UI.Form.SetTenantSession(Session);
    UI.Form.OpenTenantDirectory('synthetic-a');
    UI.Search('42', '');
    AssertTrue(Pos('Sitzung, Anna', UI.Detail.Text) > 0);
    Failed := False;
    try
      UI.Form.SetTenantSession(nil);
    except
      on E: EReadOnlyPersonSearch do Failed := True;
    end;
    AssertTrue('An active tenant must not lose its session.', Failed);
    Fake.FailOpen := True;
    Failed := False;
    try
      UI.Form.OpenTenantDirectory('synthetic-b');
    except
      on E: EReadOnlyPersonSearch do Failed := True;
    end;
    AssertTrue(Failed);
    AssertTrue(Pos('Sitzung, Anna', UI.Detail.Text) > 0);
    AssertEquals('Mandant: ' + ExpandFileName('synthetic-a'),
      (UI.Form.FindComponent('lblActiveTenant') as TLabel).Caption);
    UI.Form.SetPeople([]);
    AssertEquals(1, Fake.ResetCount);
  finally
    UI.Free;
    Session := nil;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.SnapshotReferencesFollowTenantLifecycle;
var
  UI: TSearchUI;
  Fake: TFakeReadOnlyTenantSession;
  Session: IReadOnlyTenantSession;
  Destroyed: Integer;
  Failed: Boolean;
begin
  Destroyed := 0;
  UI := TSearchUI.Create;
  Fake := TFakeReadOnlyTenantSession.Create;
  Fake.SnapshotDestructions := @Destroyed;
  Session := Fake;
  try
    UI.Form.SetTenantSession(Session);
    UI.Form.OpenTenantDirectory('synthetic-a');
    UI.Search('42', '');
    AssertEquals(0, Destroyed);
    Fake.ReturnEmptySnapshot := True;
    Failed := False;
    try
      UI.Form.OpenTenantDirectory('synthetic-b');
    except
      on E: EReadOnlyPersonSearch do Failed := True;
    end;
    AssertTrue('A missing snapshot must not replace the displayed selection.', Failed);
    AssertEquals(0, Destroyed);
    AssertTrue(Pos('Sitzung, Anna', UI.Detail.Text) > 0);
    AssertEquals('Mandant: ' + ExpandFileName('synthetic-a'),
      (UI.Form.FindComponent('lblActiveTenant') as TLabel).Caption);
    UI.Search('42', '');
    AssertTrue(Pos('Sitzung, Anna', UI.Detail.Text) > 0);
    Fake.ReturnEmptySnapshot := False;
    UI.Form.OpenTenantDirectory('synthetic-b');
    AssertEquals(1, Destroyed);
    UI.Search('42', '');
    Fake.FailReset := True;
    Failed := False;
    try
      UI.Form.CloseTenant;
    except
      on E: Exception do Failed := E.Message = 'reset failed';
    end;
    AssertTrue(Failed);
    AssertEquals(1, Destroyed);
    AssertTrue(Pos('Sitzung, Anna', UI.Detail.Text) > 0);
    Fake.FailReset := False;
    UI.Form.CloseTenant;
    AssertEquals(2, Destroyed);
    UI.Form.OpenTenantDirectory('synthetic-c');
    UI.Form.SetPeople([]);
    AssertEquals(3, Destroyed);
  finally
    UI.Free;
    Session := nil;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.SnapshotSurvivesSessionResetAndDestruction;
var
  Id: TGUID;
  Directory, TableFile: string;
  Session: IReadOnlyTenantSession;
  Snapshot: TReadOnlyTenantSnapshot;
  Person: TSearchPerson;
  Capabilities: TTenantSessionCapabilities;
begin
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-snapshot-lifetime-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  TableFile := IncludeTrailingPathDelimiter(Directory) + 'AWD.DB';
  try
    WriteSyntheticPreviewTable(TableFile);
    Session := CreateReadOnlyTenantSession;
    Capabilities := Session.Capabilities;
    AssertEquals('', Session.ActiveDirectory);
    AssertFalse(Capabilities.CanRead);
    AssertFalse(Capabilities.CanEdit);
    AssertTrue(Capabilities.CanSwitch);
    AssertFalse(Capabilities.CanCreate);
    Snapshot := Session.Open(Directory);
    AssertEquals(ExpandFileName(Directory), Session.ActiveDirectory);
    Capabilities := Session.Capabilities;
    AssertTrue(Capabilities.CanRead);
    Session.Reset;
    AssertEquals('', Session.ActiveDirectory);
    AssertFalse(Session.Capabilities.CanRead);
    Session := nil;
    AssertTrue('The detached snapshot must outlive its tenant session.',
      Snapshot.People.TryGetPerson(10, Person));
    AssertEquals('Alpha', Person.Surname);
    Snapshot.People := nil;
    AssertFalse(FileExists(TableFile + '.dbparadox.lock'));
  finally
    Snapshot.People := nil;
    Session := nil;
    DeleteFile(TableFile);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.SnapshotDoesNotSharePartnershipArrays;
var
  SourcePeople: TSearchPeople;
  Person: TSearchPerson;
  Snapshot: IReadOnlyPersonSnapshot;
begin
  SourcePeople := nil;
  SetLength(SourcePeople, 1);
  SourcePeople[0] := SamplePerson(42, 'Sitzung', 'Anna', '');
  SetLength(SourcePeople[0].Partnerships, 1);
  SourcePeople[0].Partnerships[0].Year := '1920';
  Snapshot := TReadOnlyPersonSearch.Create(SourcePeople);

  SourcePeople[0].Partnerships[0].Year := 'changed at source';
  AssertTrue(Snapshot.TryGetPerson(42, Person));
  AssertEquals('1920', Person.Partnerships[0].Year);

  Person.Partnerships[0].Year := 'changed in returned copy';
  AssertTrue(Snapshot.TryGetPerson(42, Person));
  AssertEquals('1920', Person.Partnerships[0].Year);
end;

procedure TTestAHW52ReadOnlyPersonSearch.SnapshotResultArraysAreDetached;
var
  People: TSearchPeople;
  Search: TReadOnlyPersonSearch;
  Overview, GivenNameMatches: TTable9RecordNumbers;
  Children, Siblings: TSearchFamilyMembers;
  Request: TIndexedLookupRequest;
  Lookup: TIndexedLookupResult;
  Expected: LongInt;
begin
  People := [
    SamplePerson(42, 'Muster', 'Anna', '1900'),
    SamplePerson(10, 'Vater', 'Karl', '1870'),
    SamplePerson(30, 'Muster', 'Berta', '1902'),
    SamplePerson(50, 'Kind', 'Clara', '1920'),
    SamplePerson(60, 'Muster', 'Anna', '1905')
  ];
  People[0].FatherNumber := 10;
  People[2].FatherNumber := 10;
  People[3].MotherNumber := 42;
  Search := TReadOnlyPersonSearch.Create(People);
  try
    Overview := Search.GetOverview(42);
    AssertTrue(Length(Overview) > 0);
    Expected := Overview[0];
    Overview[0] := -1;
    Overview := Search.GetOverview(42);
    AssertEquals(Expected, Overview[0]);

    GivenNameMatches := Search.FindPreviewGivenNameMatches('Anna');
    AssertEquals(2, Length(GivenNameMatches));
    Expected := GivenNameMatches[0];
    GivenNameMatches[0] := -1;
    GivenNameMatches := Search.FindPreviewGivenNameMatches('Anna');
    AssertEquals(Expected, GivenNameMatches[0]);

    Search.GetFamily(42, Children, Siblings);
    AssertEquals(1, Length(Children));
    AssertEquals(50, Children[0].Number);
    AssertEquals(1, Length(Siblings));
    AssertEquals(30, Siblings[0].Number);
    Children[0].Number := -1;
    Siblings[0].Number := -1;
    Search.GetFamily(42, Children, Siblings);
    AssertEquals(50, Children[0].Number);
    AssertEquals(30, Siblings[0].Number);

    Request := CreateIndexedLookupRequest('geba', ['Muster', 'Anna']);
    Lookup := Search.FindCandidates(Request);
    AssertEquals(2, Length(Lookup.CandidateRecordNumbers));
    Expected := Lookup.CandidateRecordNumbers[0];
    Lookup.CandidateRecordNumbers[0] := -1;
    Lookup := Search.FindCandidates(Request);
    AssertEquals(Expected, Lookup.CandidateRecordNumbers[0]);
  finally
    Search.Free;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.TenantSwitchRejectsReentrantChanges;
var
  UI: TSearchUI;
  Fake: TFakeReadOnlyTenantSession;
  Session: IReadOnlyTenantSession;
  Failed: Boolean;
begin
  UI := TSearchUI.Create;
  Fake := TFakeReadOnlyTenantSession.Create;
  Session := Fake;
  try
    UI.Form.SetTenantSession(Session);
    Fake.ReentrantForm := UI.Form;
    UI.Form.OpenTenantDirectory('synthetic-a');
    AssertTrue(Fake.OpenRejected);
    AssertTrue(Fake.ResetRejected);
    AssertTrue(Fake.ReplaceRejected);
    AssertTrue(Fake.CloseRejected);
    AssertEquals(0, Fake.ResetCount);
    UI.Search('42', '');
    AssertTrue(Pos('Sitzung, Anna', UI.Detail.Text) > 0);

    Fake.FailOpen := True;
    Failed := False;
    try
      UI.Form.OpenTenantDirectory('synthetic-b');
    except
      on E: EReadOnlyPersonSearch do Failed := True;
    end;
    AssertTrue(Failed);
    Fake.FailOpen := False;
    Fake.ReentrantForm := nil;
    UI.Form.OpenTenantDirectory('synthetic-c');
    AssertEquals('Mandant: ' + ExpandFileName('synthetic-c'),
      (UI.Form.FindComponent('lblActiveTenant') as TLabel).Caption);
  finally
    UI.Free;
    Session := nil;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.TenantResetRejectsReentrantChanges;
var
  UI: TSearchUI;
  Fake: TFakeReadOnlyTenantSession;
  Session: IReadOnlyTenantSession;
  Failed: Boolean;
begin
  UI := TSearchUI.Create;
  Fake := TFakeReadOnlyTenantSession.Create;
  Session := Fake;
  try
    UI.Form.SetTenantSession(Session);
    UI.Form.OpenTenantDirectory('synthetic-a');
    UI.Search('42', '');
    Fake.ReentrantForm := UI.Form;
    Fake.FailReset := True;
    Failed := False;
    try
      UI.Form.SetPeople([SamplePerson(99, 'Neu', 'Berta', '')]);
    except
      on E: Exception do Failed := E.Message = 'reset failed';
    end;
    AssertTrue(Failed);
    AssertTrue(Fake.OpenRejected);
    AssertTrue(Fake.ResetRejected);
    AssertTrue(Fake.ReplaceRejected);
    AssertTrue(Fake.CloseRejected);
    AssertTrue(Pos('Sitzung, Anna', UI.Detail.Text) > 0);
    AssertEquals('Mandant: ' + ExpandFileName('synthetic-a'),
      (UI.Form.FindComponent('lblActiveTenant') as TLabel).Caption);

    Fake.FailReset := False;
    Fake.ReentrantForm := nil;
    UI.Form.SetPeople([SamplePerson(99, 'Neu', 'Berta', '')]);
    UI.Search('99', '');
    AssertTrue(Pos('Neu, Berta', UI.Detail.Text) > 0);
    AssertEquals(2, Fake.ResetCount);
    Fake.OpenRejected := False;
    Fake.ResetRejected := False;
    Fake.ReplaceRejected := False;
    Fake.CloseRejected := False;
    Fake.ReentrantForm := UI.Form;
    UI.Form.SetPeople([]);
    AssertTrue(Fake.OpenRejected);
    AssertTrue(Fake.ResetRejected);
    AssertTrue(Fake.ReplaceRejected);
    AssertTrue(Fake.CloseRejected);
    AssertEquals(3, Fake.ResetCount);
  finally
    UI.Free;
    Session := nil;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ClosingTenantPreservesStateOnResetFailure;
var
  UI: TSearchUI;
  Fake: TFakeReadOnlyTenantSession;
  Session: IReadOnlyTenantSession;
  CloseItem: TMenuItem;
  Failed: Boolean;
begin
  UI := TSearchUI.Create;
  Fake := TFakeReadOnlyTenantSession.Create;
  Session := Fake;
  try
    UI.Form.SetTenantSession(Session);
    CloseItem := UI.Form.Menu.FindComponent('miCloseTenant') as TMenuItem;
    AssertNotNull(CloseItem);
    AssertFalse(CloseItem.Enabled);
    UI.Form.OpenTenantDirectory('synthetic-a');
    UI.Search('42', '');
    AssertTrue(CloseItem.Enabled);
    Fake.ReentrantForm := UI.Form;
    Fake.FailReset := True;
    Failed := False;
    try
      UI.Form.CloseTenant;
    except
      on E: Exception do Failed := E.Message = 'reset failed';
    end;
    AssertTrue(Failed);
    CloseItem.Click;
    AssertEquals(1, TSelectableSearchForm(UI.Form).ErrorCount);
    AssertTrue(Pos('nicht geschlossen',
      TSelectableSearchForm(UI.Form).LastError) > 0);
    AssertTrue(Pos('reset failed',
      TSelectableSearchForm(UI.Form).LastError) > 0);
    AssertTrue(Fake.CloseRejected);
    AssertTrue(CloseItem.Enabled);
    AssertTrue(UI.SearchButton.Enabled);
    AssertTrue(Pos('Sitzung, Anna', UI.Detail.Text) > 0);
    AssertEquals('Mandant: ' + ExpandFileName('synthetic-a'),
      (UI.Form.FindComponent('lblActiveTenant') as TLabel).Caption);

    Fake.FailReset := False;
    Fake.ReentrantForm := nil;
    CloseItem.Click;
    AssertFalse(CloseItem.Enabled);
    AssertFalse(UI.SearchButton.Enabled);
    AssertFalse(UI.Surname.Enabled);
    AssertEquals('', UI.Detail.Text);
    AssertEquals(0, UI.Candidates.Count);
    AssertEquals('Mandant: (keiner geöffnet)',
      (UI.Form.FindComponent('lblActiveTenant') as TLabel).Caption);
    UI.Form.OpenTenantDirectory('synthetic-b');
    AssertTrue(CloseItem.Enabled);
    UI.Search('42', '');
    AssertTrue(Pos('Sitzung, Anna', UI.Detail.Text) > 0);
  finally
    UI.Free;
    Session := nil;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredCandidatePreparesSelectionBeforeActivation;
var
  Id: TGUID;
  Root, TenantA, TenantB: string;
  Paths: array[0..3] of string;
  Before: array[0..3] of TMemoryStream;
  After: TMemoryStream;
  Corrupt: TFileStream;
  InvalidData: array[0..7] of Byte;
  Owner: TComponent;
  Existing, Candidate: TDataModule2;
  Source: TDataSource;
  I: Integer;
  Failed: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-configured-candidate-' + GUIDToString(Id);
  TenantA := IncludeTrailingPathDelimiter(Root) + 'A';
  TenantB := IncludeTrailingPathDelimiter(Root) + 'B';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(TenantA));
  AssertTrue(CreateDir(TenantB));
  Paths[0] := IncludeTrailingPathDelimiter(TenantA) + 'AWD.DB';
  Paths[1] := IncludeTrailingPathDelimiter(TenantA) + 'MRG.DB';
  Paths[2] := IncludeTrailingPathDelimiter(TenantB) + 'AWD.DB';
  Paths[3] := IncludeTrailingPathDelimiter(TenantB) + 'MRG.DB';
  WriteSyntheticSwitchTable(Paths[0], 'Adler', 'Anna', 'Anton');
  WriteSyntheticMarriageTable(Paths[1]);
  WriteSyntheticMarriageTable(Paths[2]);
  WriteSyntheticMarriageTable(Paths[3]);
  for I := Low(Before) to High(Before) do
  begin
    Before[I] := TMemoryStream.Create;
    Before[I].LoadFromFile(Paths[I]);
  end;
  After := TMemoryStream.Create;
  Owner := TComponent.Create(nil);
  Existing := nil;
  Candidate := nil;
  try
    Existing := TDataModule2.PrepareConfiguredTenantWithSelection(
      Owner, TenantA);
    Source := Existing.OpenConfiguredPersonSelection;
    AssertTrue(Existing.IsConfiguredPersonSelection(Source));
    AssertEquals('Adler', Source.DataSet.FieldByName('Name').AsString);
    Failed := False;
    try
      Candidate := TDataModule2.PrepareConfiguredTenantWithSelection(
        Owner, TenantB);
    except
      on E: Exception do Failed := True;
    end;
    AssertTrue('Invalid person schema must reject the candidate.', Failed);
    AssertTrue(Candidate = nil);
    AssertEquals(1, Owner.ComponentCount);
    AssertTrue(Existing.IsConfiguredPersonSelection(Source));
    AssertEquals('Adler', Source.DataSet.FieldByName('Name').AsString);
    for I := Low(Paths) to High(Paths) do
    begin
      After.LoadFromFile(Paths[I]);
      AssertEquals(Before[I].Size, After.Size);
      AssertTrue(CompareMem(Before[I].Memory, After.Memory, After.Size));
      AssertFalse(FileExists(Paths[I] + '.dbparadox.lock'));
      AssertFalse(FileExists(Paths[I] + '.dbparadox-journal'));
    end;
    WriteSyntheticSwitchTable(Paths[2], 'Berg', 'Berta', 'Bruno');
    InvalidData[0] := $FF;
    InvalidData[1] := $FE;
    InvalidData[2] := $FD;
    InvalidData[3] := $FC;
    InvalidData[4] := $FB;
    InvalidData[5] := $FA;
    InvalidData[6] := $F9;
    InvalidData[7] := $F8;
    Corrupt := TFileStream.Create(Paths[3], fmCreate);
    try
      Corrupt.WriteBuffer(InvalidData[0], SizeOf(InvalidData));
    finally
      Corrupt.Free;
    end;
    Failed := False;
    try
      Candidate := TDataModule2.PrepareConfiguredTenantWithSelection(
        Owner, TenantB);
    except
      on E: Exception do Failed := True;
    end;
    AssertTrue('An unreadable required marriage table must reject the candidate.',
      Failed);
    AssertTrue(Candidate = nil);
    AssertEquals(1, Owner.ComponentCount);
    AssertTrue(Existing.IsConfiguredPersonSelection(Source));
    AssertEquals('Adler', Source.DataSet.FieldByName('Name').AsString);
    After.LoadFromFile(Paths[3]);
    AssertEquals(SizeOf(InvalidData), After.Size);
    AssertTrue(CompareMem(After.Memory, @InvalidData[0], SizeOf(InvalidData)));
    AssertFalse(FileExists(Paths[3] + '.dbparadox.lock'));
    AssertFalse(FileExists(Paths[3] + '.dbparadox-journal'));

    WriteSyntheticMarriageTable(Paths[3]);
    Candidate := TDataModule2.PrepareConfiguredTenantWithSelection(
      Owner, TenantB);
    AssertTrue(Candidate.IsConfiguredPersonSelection(
      Candidate.OpenConfiguredPersonSelection));
    AssertEquals('Berg', Candidate.OpenConfiguredPersonSelection.DataSet.
      FieldByName('Name').AsString);
    AssertEquals('Adler', Source.DataSet.FieldByName('Name').AsString);
  finally
    Candidate.Free;
    Existing.Free;
    Owner.Free;
    After.Free;
    for I := Low(Before) to High(Before) do Before[I].Free;
    for I := Low(Paths) to High(Paths) do DeleteFile(Paths[I]);
    RemoveDir(TenantA);
    RemoveDir(TenantB);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.SingleHitShowsPerson;
var UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Search('alpha', 'ANNA');
    AssertEquals(4, UI.Candidates.Count);
    AssertEquals(0, UI.Candidates.ItemIndex);
    AssertTrue(Pos('Nr. 10', UI.Detail.Text) = 1);
    AssertTrue(Pos('1980', UI.Detail.Text) > 0);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.MultipleHitsAreOrderedAndSelectable;
var UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Search('Muster', 'Anna');
    AssertEquals(4, UI.Candidates.Count);
    AssertTrue(Pos('30', UI.Candidates.Items[1]) = 1);
    AssertTrue(Pos('20', UI.Candidates.Items[2]) = 1);
    AssertTrue(Pos('Nr. 30', UI.Detail.Text) = 1);
    UI.Candidates.ItemIndex := 2;
    UI.Candidates.OnSelectionChange(UI.Candidates, True);
    AssertTrue(Pos('Nr. 20', UI.Detail.Text) = 1);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.MissClearsPreviousResult;
var UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Search('Alpha', 'Anna');
    UI.Search('Muster', 'Clara');
    AssertEquals(0, UI.Candidates.Count);
    AssertEquals('', UI.Detail.Text);
    AssertEquals('Keine Person gefunden.', UI.Status.Caption);
    UI.Search('Muster', '');
    AssertEquals(4, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 30', UI.Detail.Text) = 1);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ResetClearsSearchAndSelection;
var UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Search('Alpha', 'Anna');
    UI.ResetButton.Click;
    AssertEquals('', UI.Surname.Text);
    AssertEquals('', UI.GivenNames.Text);
    AssertEquals(0, UI.Candidates.Count);
    AssertEquals('', UI.Detail.Text);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.PreviewTabsExposeOnlyAvailableReadOnlyViews;
const
  Names: array[0..7] of string = ('Auswahl', 'Bearbeiten', 'Details',
    'Ehen u.a.', 'Geschwister', 'Text', 'Adresse', 'Bilder');
  UnavailablePages: array[0..2] of string =
    ('tabEdit', 'tabText', 'tabPictures');
var
  Form: TReadOnlyPersonSearchForm;
  Pages: TPageControl;
  Memo: TMemo;
  MessageLabel: TLabel;
  Tab: TTabSheet;
  SearchPanel, TenantPanel: TPanel;
  I: Integer;
begin
  Form := TReadOnlyPersonSearchForm.Create(nil);
  try
    Pages := Form.FindComponent('pcPreview') as TPageControl;
    AssertNotNull('Preview tabs are missing.', Pages);
    AssertEquals(Length(Names), Pages.PageCount);
    for I := Low(Names) to High(Names) do
    begin
      AssertEquals(Names[I], Pages.Pages[I].Caption);
    end;
    AssertEquals(0, Pages.ActivePageIndex);
    SearchPanel := Form.FindComponent('pnlSelectionSearch') as TPanel;
    AssertNotNull(SearchPanel);
    AssertEquals('', SearchPanel.Caption);
    AssertTrue('The search area must belong to Auswahl.',
      SearchPanel.Parent = Pages.Pages[0]);
    AssertTrue((Form.FindComponent('edtSurname') as TEdit).Parent = SearchPanel);
    AssertTrue((Form.FindComponent('edtGivenNames') as TEdit).Parent = SearchPanel);
    AssertTrue((Form.FindComponent('btnSearch') as TButton).Parent = SearchPanel);
    AssertTrue((Form.FindComponent('btnReset') as TButton).Parent = SearchPanel);
    AssertTrue((Form.FindComponent('lblStatus') as TLabel).Parent = SearchPanel);
    TenantPanel := Form.FindComponent('pnlTenantStatus') as TPanel;
    AssertNotNull(TenantPanel);
    AssertEquals('', TenantPanel.Caption);
    AssertTrue('The tenant indicator must belong to Auswahl.',
      TenantPanel.Parent = Pages.Pages[0]);
    AssertTrue((Form.FindComponent('lblActiveTenant') as TLabel).Parent =
      TenantPanel);
    for I := Low(UnavailablePages) to High(UnavailablePages) do
    begin
      MessageLabel := Form.FindComponent(UnavailablePages[I] + 'Unavailable') as TLabel;
      AssertNotNull(MessageLabel);
      AssertTrue(Pos('noch nicht verfügbar', MessageLabel.Caption) > 0);
      Tab := Form.FindComponent(UnavailablePages[I]) as TTabSheet;
      AssertNotNull(Tab);
      AssertEquals('Unavailable tabs must not expose controls for editing.',
        1, Tab.ControlCount);
      AssertTrue(Tab.Controls[0] = MessageLabel);
      Pages.ActivePage := Tab;
      AssertTrue(Pages.ActivePage = Tab);
    end;
    Memo := Form.FindComponent('memPersonDetails') as TMemo;
    AssertNotNull(Memo);
    AssertTrue(Memo.ReadOnly);
    AssertEquals('', Memo.Text);
    Memo := Form.FindComponent('memPartnershipDetails') as TMemo;
    AssertNotNull(Memo);
    AssertTrue(Memo.ReadOnly);
    AssertEquals('', Memo.Text);
    Memo := Form.FindComponent('memSiblingDetails') as TMemo;
    AssertNotNull(Memo);
    AssertTrue(Memo.ReadOnly);
    AssertEquals('', Memo.Text);
    Memo := Form.FindComponent('memAddressDetails') as TMemo;
    AssertNotNull(Memo);
    AssertTrue(Memo.ReadOnly);
    AssertEquals('', Memo.Text);
  finally
    Form.Free;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.PreviewTabsFollowPersonSelectionAndReset;
var
  UI: TSearchUI;
  Person, Partner, Sibling, Child, Father: TSearchPerson;
  Detail, Partnerships, Siblings: TMemo;
  Pages: TPageControl;
begin
  UI := TSearchUI.Create;
  try
    Person := SamplePerson(10, 'Person', 'Anna', '1900');
    Person.FatherNumber := 20;
    SetLength(Person.Partnerships, 1);
    Person.Partnerships[0].PartnerNumber := 30;
    Person.Partnerships[0].Kind := 'Ehe';
    Person.Partnerships[0].Year := '1920';
    Person.Partnerships[0].ReverseReferenceCount := 1;
    Father := SamplePerson(20, 'Vater', 'Karl', '');
    Partner := SamplePerson(30, 'Partner', 'Paul', '');
    Sibling := SamplePerson(40, 'Schwester', 'Berta', '');
    Sibling.FatherNumber := 20;
    Child := SamplePerson(50, 'Kind', 'Clara', '');
    Child.MotherNumber := 10;
    UI.Form.SetPeople([Person, Father, Partner, Sibling, Child], True);
    Detail := UI.Form.FindComponent('memPersonDetails') as TMemo;
    Partnerships := UI.Form.FindComponent('memPartnershipDetails') as TMemo;
    Siblings := UI.Form.FindComponent('memSiblingDetails') as TMemo;
    Pages := UI.Form.FindComponent('pcPreview') as TPageControl;
    AssertNotNull(Detail);
    AssertNotNull(Partnerships);
    AssertNotNull(Siblings);
    AssertNotNull(Pages);

    UI.Search('10', '');
    Pages.ActivePageIndex := 2;
    AssertTrue(Pos('Nr. 10', Detail.Text) = 1);
    AssertTrue(Pos('1900', Detail.Text) > 0);
    AssertTrue(Pos('Vater Karl', Detail.Text) > 0);
    AssertEquals(0, Pos('Partner Paul', Detail.Text));
    AssertTrue(Pos('Nr. 10', Partnerships.Text) = 1);
    AssertTrue(Pos('Partner Paul', Partnerships.Text) > 0);
    AssertTrue(Pos('1920', Partnerships.Text) > 0);
    AssertTrue(Pos('Kind Clara', Partnerships.Text) > 0);
    AssertTrue(Pos('Schwester Berta', Siblings.Text) > 0);
    AssertTrue(Pos('gemeinsamer Vater', Siblings.Text) > 0);

    UI.Search('20', '');
    AssertTrue('A hidden search button must not change the selected person.',
      Pos('Nr. 10', Detail.Text) = 1);
    Pages.ActivePageIndex := 0;
    UI.Search('20', '');
    AssertTrue(Pos('Nr. 20', Detail.Text) = 1);
    AssertEquals(0, Pos('Partner Paul', Partnerships.Text));
    AssertEquals(0, Pos('Schwester Berta', Siblings.Text));
    UI.Search('9999', '');
    AssertEquals('', Detail.Text);
    AssertEquals('', Partnerships.Text);
    AssertEquals('', Siblings.Text);
    UI.Search('10', '');
    UI.ResetButton.Click;
    AssertEquals('', Detail.Text);
    AssertEquals('', Partnerships.Text);
    AssertEquals('', Siblings.Text);
  finally
    UI.Free;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.PreviewAddressTracksSelectionAndTenantSwitch;
var
  Id: TGUID;
  Root: string;
  Dirs, Files: array[0..2] of string;
  Before: array[0..2] of TMemoryStream;
  After: TMemoryStream;
  UI: TSearchUI;
  Address: TMemo;
  MemoryData: TBufDataset;
  Captured: TReadOnlyAddress;
  Entry: TSearchRec;
  I, Count: Integer;
  Rejected: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-preview-address-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  for I := 0 to 2 do
  begin
    Dirs[I] := IncludeTrailingPathDelimiter(Root) + IntToStr(I);
    AssertTrue(CreateDir(Dirs[I]));
    Files[I] := IncludeTrailingPathDelimiter(Dirs[I]) + 'AWD.DB';
    Before[I] := TMemoryStream.Create;
  end;
  After := TMemoryStream.Create;
  UI := nil;
  try
    WriteSyntheticAddressTable(Files[0], 'Adresse A', True);
    WriteSyntheticAddressTable(Files[1], 'Adresse B', True);
    WriteSyntheticAddressTable(Files[2], 'Adresse C', True, 'DBWINUS0');
    for I := 0 to 2 do Before[I].LoadFromFile(Files[I]);
    UI := TSearchUI.Create;
    Address := UI.Form.FindComponent('memAddressDetails') as TMemo;
    AssertNotNull(Address);
    UI.Form.OpenTenantDirectory(Dirs[0]);
    UI.Search('10', '');
    AssertTrue(Pos('Anschrift 1: Adresse A', Address.Text) > 0);
    AssertTrue(Pos('Ort: Köln', Address.Text) > 0);
    AssertTrue(Pos('Telefon: (Feldtyp nicht unterstützt)', Address.Text) > 0);
    AssertTrue(Pos('Web-Adresse: (Feld nicht verfügbar)', Address.Text) > 0);
    UI.Search('20', '');
    AssertTrue(Pos('Anschrift 1: (nicht eingetragen)', Address.Text) > 0);
    AssertEquals(0, Pos('Adresse A', Address.Text));
    UI.Search('10', '');
    UI.ResetButton.Click;
    AssertEquals('', Address.Text);
    UI.Search('10', '');
    UI.Form.OpenTenantDirectory(Dirs[1]);
    AssertEquals('', Address.Text);
    UI.Search('10', '');
    AssertTrue(Pos('Anschrift 1: Adresse B', Address.Text) > 0);
    AssertEquals(0, Pos('Adresse A', Address.Text));
    Rejected := False;
    try
      UI.Form.OpenTenantDirectory(Dirs[2]);
    except
      on E: EReadOnlyPersonSearch do Rejected := True;
    end;
    AssertTrue('The provider must retain its unverified encoding guard.', Rejected);
    AssertTrue(Pos('Anschrift 1: Adresse B', Address.Text) > 0);
    UI.Form.CloseTenant;
    AssertEquals('', Address.Text);
    FreeAndNil(UI);
    MemoryData := TAHW52BufDataset.Create(nil);
    try
      TFieldDef.Create(MemoryData.FieldDefs, 'Ort', ftString, 20, False, 1, 1252);
      MemoryData.CreateDataset;
      MemoryData.Append;
      MemoryData.FieldByName('Ort').AsString := 'Köln';
      MemoryData.Post;
      Captured := CaptureReadOnlyAddress(MemoryData);
      AssertEquals(Ord(rasUnsupportedEncoding), Ord(Captured[3].State));
      AssertEquals('', Captured[3].Value);
    finally
      MemoryData.Free;
    end;
    for I := 0 to 2 do
    begin
      After.Clear;
      After.LoadFromFile(Files[I]);
      AssertEquals(Before[I].Size, After.Size);
      AssertTrue(CompareMem(Before[I].Memory, After.Memory, Before[I].Size));
      Count := 0;
      if FindFirst(IncludeTrailingPathDelimiter(Dirs[I]) + '*', faAnyFile, Entry) = 0 then
      try
        repeat
          if (Entry.Name <> '.') and (Entry.Name <> '..') then Inc(Count);
        until FindNext(Entry) <> 0;
      finally
        FindClose(Entry);
      end;
      AssertEquals(1, Count);
    end;
  finally
    UI.Free;
    After.Free;
    for I := 0 to 2 do
    begin
      Before[I].Free;
      DeleteFile(Files[I]);
      RemoveDir(Dirs[I]);
    end;
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.PreviewSiblingsFrameUsesAndClearsSnapshot;
var
  UI: TSearchUI;
  Person, Father, Sibling, SiblingTwo: TSearchPerson;
  Frame: TGeschwisterFrame;
  Id: TGUID;
  Root: string;
  Failed: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-siblings-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  try
    WriteSyntheticPreviewTable(IncludeTrailingPathDelimiter(Root) + 'AWD.DB');
    UI := TSearchUI.Create;
    try
      Person := SamplePerson(10, 'Person', 'Anna', '');
      Person.FatherNumber := 20;
      Father := SamplePerson(20, 'Vater', 'Karl', '');
      Sibling := SamplePerson(30, 'Schwester', 'Berta', '1901');
      Sibling.FatherNumber := 20;
      Sibling.DeathYear := '1980';
      SiblingTwo := SamplePerson(40, 'Zweig', 'Clara', '');
      SiblingTwo.FatherNumber := 20;
      SiblingTwo.BaptismYear := '1902';
      SiblingTwo.BurialYear := '1999';
      UI.Form.SetPeople([Person, Father, Sibling, SiblingTwo]);
      Frame := UI.Form.FindComponent('previewSiblingsFrame') as TGeschwisterFrame;
      AssertNotNull(Frame);
      AssertTrue(Pos('unvollständig', Frame.lblWert26.Caption) > 0);
      AssertFalse(goEditing in Frame.grdGeschwister.Options);
      AssertFalse(Assigned(Frame.grdGeschwister.OnDblClick));
      UI.Search('10', '');
      AssertEquals('30', Frame.grdGeschwister.Cells[0, 0]);
      AssertEquals('Schwester Berta', Frame.grdGeschwister.Cells[1, 0]);
      AssertEquals('* 1901', Frame.grdGeschwister.Cells[2, 0]);
      AssertEquals('+ 1980', Frame.grdGeschwister.Cells[3, 0]);
      AssertEquals(2, Frame.grdGeschwister.RowCount);
      AssertEquals('40', Frame.grdGeschwister.Cells[0, 1]);
      AssertEquals('~ 1902', Frame.grdGeschwister.Cells[2, 1]);
      AssertEquals('# 1999', Frame.grdGeschwister.Cells[3, 1]);
      Failed := False;
      try
        UI.Form.OpenTenantDirectory(IncludeTrailingPathDelimiter(Root) + 'missing');
      except
        on E: EReadOnlyPersonSearch do Failed := True;
      end;
      AssertTrue(Failed);
      AssertEquals('30', Frame.grdGeschwister.Cells[0, 0]);
      UI.Search('9999', '');
      AssertEquals('', Frame.grdGeschwister.Cells[0, 0]);
      AssertEquals(1, Frame.grdGeschwister.RowCount);
      UI.Search('10', '');
      UI.ResetButton.Click;
      AssertEquals('', Frame.grdGeschwister.Cells[1, 0]);
      UI.Search('10', '');
      UI.Form.OpenTenantDirectory(Root);
      AssertEquals('', Frame.grdGeschwister.Cells[0, 0]);
      AssertEquals('', Frame.grdGeschwister.Cells[1, 0]);
    finally
      UI.Free;
    end;
  finally
    DeleteFile(IncludeTrailingPathDelimiter(Root) + 'AWD.DB');
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.PreviewReadsRejectPendingJournalsAndWriterLocks;
const
  Names: array[0..2] of string = ('AWD.DB', 'MRG.DB', 'sour2.DB');
var
  Id: TGUID;
  Directory, Path, Journal: string;
  I: Integer;
  People: TSearchPeople;
  Available, Rejected: Boolean;
  Guard: TDBParadoxFamilyLock;
  Marker: TFileStream;
  Before, After: TMemoryStream;

  procedure ReadSelected;
  begin
    case I of
      0: People := ReadSearchPeople(Directory);
      1: ReadSearchPartnerships(Directory, People, Available);
      2: ResolveSearchPartnershipSources(Directory, People, Available);
    end;
  end;

  procedure AssertRejected(const Expected: string);
  begin
    Rejected := False;
    try
      ReadSelected;
    except
      on E: EReadOnlyPersonSearch do
        Rejected := Pos(Expected, E.Message) > 0;
    end;
    AssertTrue('Expected guard rejection for ' + Names[I], Rejected);
  end;

  procedure AssertEntryCount(Expected: Integer);
  var
    Entry: TSearchRec;
    Count: Integer;
  begin
    Count := 0;
    if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile, Entry) = 0 then
    try
      repeat
        if (Entry.Name <> '.') and (Entry.Name <> '..') then Inc(Count);
      until FindNext(Entry) <> 0;
    finally
      FindClose(Entry);
    end;
    AssertEquals('Unexpected directory inventory', Expected, Count);
  end;

begin
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-guard-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  Before := TMemoryStream.Create;
  After := TMemoryStream.Create;
  try
    for I := Low(Names) to High(Names) do
    begin
      Path := IncludeTrailingPathDelimiter(Directory) + Names[I];
      Journal := Path + '.dbparadox-journal';
      WriteSyntheticPreviewTable(Path);
      Before.Clear;
      Before.LoadFromFile(Path);
      if I = 0 then
      begin
        ReadSelected;
        AssertEntryCount(1);
        After.Clear;
        After.LoadFromFile(Path);
        AssertEquals(Before.Size, After.Size);
        AssertTrue(CompareMem(Before.Memory, After.Memory, Before.Size));
      end;
      Marker := TFileStream.Create(Journal, fmCreate);
      try
        Marker.WriteByte(42);
      finally
        Marker.Free;
      end;
      AssertRejected('Wiederherstellung');
      After.Clear;
      After.LoadFromFile(Journal);
      AssertEquals(1, After.Size);
      AssertEquals(42, PByte(After.Memory)^);
      AssertFalse(FileExists(Path + '.dbparadox.lock'));
      AssertEntryCount(2);
      AssertTrue(DeleteFile(Journal));
      AssertTrue(CreateDir(Journal));
      try
        AssertRejected('Wiederherstellung');
        AssertEntryCount(2);
      finally
        AssertTrue(RemoveDir(Journal));
      end;
      Guard := TDBParadoxFamilyLock.Create(Path);
      try
        AssertRejected('lock');
        AssertEntryCount(2);
      finally
        Guard.Free;
      end;
      AssertTrue(FileExists(Path + '.dbparadox.lock'));
      After.Clear;
      After.LoadFromFile(Path + '.dbparadox.lock');
      AssertEquals(0, After.Size);
      if I = 0 then
      begin
        ReadSelected;
        AssertEntryCount(2);
        After.Clear;
        After.LoadFromFile(Path + '.dbparadox.lock');
        AssertEquals(0, After.Size);
      end;
      AssertFalse(FileExists(Journal));
      After.Clear;
      After.LoadFromFile(Path);
      AssertEquals(Before.Size, After.Size);
      AssertTrue('Table bytes changed', CompareMem(Before.Memory, After.Memory, Before.Size));
      AssertTrue(DeleteFile(Path + '.dbparadox.lock'));
      AssertTrue(DeleteFile(Path));
    end;
  finally
    After.Free;
    Before.Free;
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.PreviewFailedGuardRetainsPreviousTenant;
const
  Names: array[0..2] of string = ('AWD.DB', 'MRG.DB', 'sour2.DB');
var
  Id: TGUID;
  Root, TenantA, TenantB, Path, Journal, ErrorMessage: string;
  I: Integer;
  UI: TSearchUI;
  Marker: TFileStream;
  Failed: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-guard-switch-' + GUIDToString(Id);
  TenantA := IncludeTrailingPathDelimiter(Root) + 'A';
  TenantB := IncludeTrailingPathDelimiter(Root) + 'B';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(TenantA));
  AssertTrue(CreateDir(TenantB));
  try
    WriteSyntheticSwitchTable(IncludeTrailingPathDelimiter(TenantA) + 'AWD.DB',
      'Adler', 'Anna', 'Anton');
    WriteSyntheticPreviewTable(IncludeTrailingPathDelimiter(TenantB) + 'AWD.DB');
    UI := TSearchUI.Create;
    try
      UI.Form.OpenTenantDirectory(TenantA);
      UI.Search('Adler', 'Anna');
      for I := Low(Names) to High(Names) do
      begin
        Path := IncludeTrailingPathDelimiter(TenantB) + Names[I];
        if I > 0 then WriteSyntheticPreviewTable(Path);
        if I = 2 then
          WriteSyntheticMarriageTable(IncludeTrailingPathDelimiter(TenantB) + 'MRG.DB');
        Journal := Path + '.dbparadox-journal';
        Marker := TFileStream.Create(Journal, fmCreate);
        Marker.Free;
        Failed := False;
        ErrorMessage := '';
        try
          UI.Form.OpenTenantDirectory(TenantB);
        except
          on E: Exception do
          begin
            ErrorMessage := E.Message;
            Failed := (Pos('Wiederherstellung', E.Message) > 0) or
              (Pos('journal', LowerCase(E.Message)) > 0);
          end;
        end;
        AssertTrue('Candidate did not reject journal for ' + Names[I] +
          ': ' + ErrorMessage, Failed);
        AssertTrue('Previous selection lost for ' + Names[I],
          Pos('Adler, Anna', UI.Detail.Text) > 0);
        AssertEquals('Mandant: ' + ExpandFileName(TenantA),
          (UI.Form.FindComponent('lblActiveTenant') as TLabel).Caption);
        AssertTrue(FileExists(Journal));
        AssertFalse(FileExists(Path + '.dbparadox.lock'));
        AssertTrue(DeleteFile(Journal));
        if I > 0 then AssertTrue(DeleteFile(Path));
        if I = 2 then
          AssertTrue(DeleteFile(IncludeTrailingPathDelimiter(TenantB) + 'MRG.DB'));
      end;
    finally
      UI.Free;
    end;
  finally
    for I := Low(Names) to High(Names) do
    begin
      Path := IncludeTrailingPathDelimiter(TenantB) + Names[I];
      DeleteFile(Path + '.dbparadox-journal');
      DeleteFile(Path);
    end;
    DeleteFile(IncludeTrailingPathDelimiter(TenantA) + 'AWD.DB');
    RemoveDir(TenantA);
    RemoveDir(TenantB);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.EmptyGivenNameFindsSurname;
var UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Form.SetPeople([SamplePerson(20, 'Muster', 'Anna', '1950'),
      SamplePerson(30, 'Muster', '', '1900')]);
    UI.Search('Muster', '');
    AssertEquals(2, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 30', UI.Detail.Text) = 1);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.GivenNameOnlyFindsMatchingPeople;
var
  UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Search('  ', '  AnN  ');
    AssertEquals(3, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 10', UI.Detail.Text) = 1);
    AssertTrue(Pos('10 ', UI.Candidates.Items[0]) = 1);
    AssertTrue(Pos('30 ', UI.Candidates.Items[1]) = 1);
    AssertTrue(Pos('20 ', UI.Candidates.Items[2]) = 1);
    UI.Search('', 'ber');
    AssertEquals(1, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 15', UI.Detail.Text) = 1);
    UI.Search('', 'Nobody');
    AssertEquals(0, UI.Candidates.Count);
    AssertEquals('', UI.Detail.Text);
    AssertEquals('Keine Person gefunden.', UI.Status.Caption);
    UI.Search('', 'Москва');
    AssertEquals(0, UI.Candidates.Count);
    AssertEquals('Keine Person gefunden.', UI.Status.Caption);
    UI.Search(' ', ' ');
    AssertEquals(0, UI.Candidates.Count);
    AssertTrue(Pos('Namen', UI.Status.Caption) > 0);

    UI.Form.SetPeople([SamplePerson(1, 'Alpha', 'Änne', ''),
      SamplePerson(2, 'Beta', 'Anne', ''),
      SamplePerson(3, 'Gamma', 'ännelie', '')]);
    UI.Search('', 'ÄN');
    AssertEquals(2, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 1 ', UI.Detail.Text) = 1);
    AssertTrue(Pos('3 ', UI.Candidates.Items[1]) = 1);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.GivenNameOnlyMovesAcrossMatches;
var
  UI: TSearchUI;
  People: TSearchPeople;
  I: Integer;
begin
  UI := TSearchUI.Create;
  try
    People := nil;
    SetLength(People, 60);
    for I := 0 to High(People) do
      if Odd(I) then
        People[I] := SamplePerson(I + 1, Format('Name%.2d', [I + 1]), 'Berta', '')
      else
        People[I] := SamplePerson(I + 1, Format('Name%.2d', [I + 1]), 'Anna', '');
    UI.Form.SetPeople(People);
    UI.Search('', 'ann');
    AssertEquals(20, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 1 ', UI.Detail.Text) = 1);
    AssertTrue(Pos('39 ', UI.Candidates.Items[19]) = 1);
    for I := 0 to UI.Candidates.Count - 1 do
      AssertTrue(Pos(', Anna', UI.Candidates.Items[I]) > 0);
    UI.Candidates.ItemIndex := 19;
    UI.Candidates.OnSelectionChange(UI.Candidates, True);
    AssertTrue(Pos('Nr. 39 ', UI.Detail.Text) = 1);
    AssertTrue(Pos('57 ', UI.Candidates.Items[19]) = 1);
    UI.Candidates.ItemIndex := 19;
    UI.Candidates.OnSelectionChange(UI.Candidates, True);
    AssertTrue(Pos('Nr. 57 ', UI.Detail.Text) = 1);
    AssertTrue(Pos('59 ', UI.Candidates.Items[19]) = 1);
    UI.Candidates.ItemIndex := 0;
    UI.Candidates.OnSelectionChange(UI.Candidates, True);
    AssertTrue(Pos('Nr. 21 ', UI.Detail.Text) = 1);
    AssertTrue(Pos('1 ', UI.Candidates.Items[0]) = 1);
    for I := 0 to UI.Candidates.Count - 1 do
      AssertTrue(Pos(', Anna', UI.Candidates.Items[I]) > 0);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.GivenNameOnlyPreservesRelativeNavigation;
var
  UI: TSearchUI;
  Person, Father, Other: TSearchPerson;
  Related: TListBox;
  OpenButton, Back: TButton;
begin
  UI := TSearchUI.Create;
  try
    Person := SamplePerson(1, 'Alpha', 'Anna', '');
    Person.FatherNumber := 2;
    Father := SamplePerson(2, 'Beta', 'Bob', '');
    Other := SamplePerson(3, 'Gamma', 'Anna', '');
    UI.Form.SetPeople([Person, Father, Other]);
    UI.Search('', 'ann');
    AssertEquals(2, UI.Candidates.Count);
    Related := UI.Form.FindComponent('lstRelated') as TListBox;
    OpenButton := UI.Form.FindComponent('btnOpenRelated') as TButton;
    Back := UI.Form.FindComponent('btnBack') as TButton;
    Related.ItemIndex := 0;
    Related.OnSelectionChange(Related, True);
    OpenButton.Click;
    AssertTrue(Pos('Nr. 2 ', UI.Detail.Text) = 1);
    AssertEquals(2, UI.Candidates.Count);
    AssertEquals(-1, UI.Candidates.ItemIndex);
    Back.Click;
    AssertTrue(Pos('Nr. 1 ', UI.Detail.Text) = 1);
    AssertEquals(0, UI.Candidates.ItemIndex);
    AssertFalse(Back.Enabled);

    UI.Form.SetPeople([Father, Other]);
    UI.Search('2', '');
    AssertEquals(2, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 2 ', UI.Detail.Text) = 1);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.OverviewMovesAcrossCachedNeighbors;
var
  UI: TSearchUI;
  People: TSearchPeople;
  I: Integer;
begin
  UI := TSearchUI.Create;
  try
    People := nil;
    SetLength(People, 45);
    for I := 0 to High(People) do
      People[I] := SamplePerson(I + 1, Format('Name%.2d', [I + 1]), 'Anna', '');
    UI.Form.SetPeople(People);
    UI.Search('name23', '');
    AssertEquals(20, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 23', UI.Detail.Text) = 1);
    AssertTrue(Pos('23 ', UI.Candidates.Items[UI.Candidates.ItemIndex]) = 1);
    UI.Candidates.ItemIndex := 19;
    UI.Candidates.OnSelectionChange(UI.Candidates, True);
    AssertTrue(Pos('Nr. 32', UI.Detail.Text) = 1);
    AssertTrue(Pos('41 ', UI.Candidates.Items[19]) = 1);
    UI.Candidates.ItemIndex := 19;
    UI.Candidates.OnSelectionChange(UI.Candidates, True);
    AssertTrue(Pos('Nr. 41', UI.Detail.Text) = 1);
    AssertTrue(Pos('45 ', UI.Candidates.Items[19]) = 1);
    UI.Search('name0', 'ann');
    AssertTrue(Pos('Nr. 1 ', UI.Detail.Text) = 1);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NumberLookupShowsPerson;
var UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Search('15', '');
    AssertEquals(4, UI.Candidates.Count);
    AssertTrue(Pos('Berta', UI.Detail.Text) > 0);
    UI.Search('999', '');
    AssertEquals(0, UI.Candidates.Count);
    AssertEquals('', UI.Detail.Text);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.UTF8NamesSearchWithoutLegacyEncodingRestrictions;
var
  UI: TSearchUI;
  People: TSearchPeople;
  Search: TReadOnlyPersonSearch;
  Matches: TTable9RecordNumbers;
  Lookup: TIndexedLookupResult;
begin
  People := [SamplePerson(71, 'Иванова', 'Мария', ''),
    SamplePerson(72, '東京', '花', '')];
  Search := TReadOnlyPersonSearch.Create(People);
  try
    AssertEquals(71, Search.FindPreviewPerson('иван', 'мар'));
    Matches := Search.FindPreviewGivenNameMatches('мар');
    AssertEquals(1, Length(Matches));
    AssertEquals(71, Matches[0]);
    Lookup := Search.FindCandidates(CreateIndexedLookupRequest('geba',
      ['ИВАНОВА', 'МАРИЯ']));
    AssertEquals(1, Length(Lookup.CandidateRecordNumbers));
    AssertEquals(71, Lookup.CandidateRecordNumbers[0]);
    AssertEquals(0, Search.FindPreviewPerson('不存在', ''));
  finally
    Search.Free;
  end;
  UI := TSearchUI.Create;
  try
    UI.Form.SetPeople(People);
    UI.Search('東京', '花');
    AssertTrue(Pos('Nr. 72', UI.Detail.Text) = 1);
    UI.Search('不存在', '');
    AssertEquals(0, UI.Candidates.Count);
    AssertEquals('Keine Person gefunden.', UI.Status.Caption);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.AccentedNamesFoldCaseButKeepAccents;
var UI: TSearchUI;
begin
  UI := TSearchUI.Create;
  try
    UI.Form.SetPeople([SamplePerson(50, 'Müller', 'Änne', '1910'),
      SamplePerson(51, 'MÜLLER', 'äNNE', '1900'),
      SamplePerson(52, 'Muller', 'Anne', '1920'),
      SamplePerson(53, 'Mueller', 'Anne', '1930')]);
    UI.Search('müller', 'ÄNNE');
    AssertEquals(4, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 51', UI.Detail.Text) = 1);
    AssertTrue(Pos('50', UI.Candidates.Items[3]) = 1);
    UI.Search('Muller', 'Anne');
    AssertEquals(4, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 52', UI.Detail.Text) = 1);
    UI.Search('Müller', 'Anne');
    AssertEquals(0, UI.Candidates.Count);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ReadSyntheticParadoxFile;
var
  Directory: string;
  People: TSearchPeople;
  Provider: IIndexedLookupProvider;
  Matches: TIndexedLookupResult;
  PartnershipsAvailable: Boolean;
  UI: TSearchUI;
  ActiveTenant: TLabel;
  Failed: Boolean;
begin
  Directory := GetEnvironmentVariable('AHNWIN52_GEBA_TEST_FIXTURE');
  if Directory = '' then
    Ignore('Set AHNWIN52_GEBA_TEST_FIXTURE to the synthetic BDE probe directory.');
  People := ReadSearchPeople(Directory);
  AssertEquals(5, Length(People));
  AssertEquals('', People[0].Occupation);
  AssertEquals('', People[0].DeathYear);
  AssertTrue(People[0].FatherFieldUnavailable);
  AssertTrue(People[0].MotherFieldUnavailable);
  ReadSearchPartnerships(Directory, People, PartnershipsAvailable);
  AssertFalse(PartnershipsAvailable);
  Provider := TReadOnlyPersonSearch.Create(People);
  Matches := FindPersonSearchCandidates(Provider, 'Muster', 'Anna');
  AssertEquals(2, Length(Matches.CandidateRecordNumbers));
  AssertEquals(30, Matches.CandidateRecordNumbers[0]);
  AssertEquals(20, Matches.CandidateRecordNumbers[1]);
  Matches := FindPersonSearchCandidates(Provider, 'Alpha', 'Anna');
  AssertEquals(1, Length(Matches.CandidateRecordNumbers));
  AssertEquals(10, Matches.CandidateRecordNumbers[0]);
  Matches := FindPersonSearchCandidates(Provider, 'Niemals', 'Anna');
  AssertEquals(0, Length(Matches.CandidateRecordNumbers));
  UI := TSearchUI.Create;
  try
    UI.Form.SetPeople([SamplePerson(99, 'Vorherig', 'Mandant', '')]);
    UI.Search('99', '');
    AssertTrue(Pos('Nr. 99', UI.Detail.Text) = 1);
    UI.Form.OpenTenantDirectory(Directory);
    ActiveTenant := UI.Form.FindComponent('lblActiveTenant') as TLabel;
    AssertTrue(Pos(ExpandFileName(Directory), ActiveTenant.Caption) > 0);
    AssertEquals(0, UI.Candidates.Count);
    AssertEquals('', UI.Detail.Text);
    UI.Search('10', '');
    AssertEquals(5, UI.Candidates.Count);
    AssertTrue(Pos('Alpha', UI.Candidates.Items[UI.Candidates.ItemIndex]) > 0);
    Failed := False;
    try
      UI.Form.OpenTenantDirectory('');
    except
      on E: EReadOnlyPersonSearch do
        Failed := True;
    end;
    AssertTrue('The empty directory must be rejected.', Failed);
    AssertTrue(Pos(ExpandFileName(Directory), ActiveTenant.Caption) > 0);
    AssertEquals(5, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 10', UI.Detail.Text) = 1);
  finally
    UI.Free;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.PersonDetailsShowOnlyAvailableValues;
var
  UI: TSearchUI;
  Person: TSearchPerson;
begin
  UI := TSearchUI.Create;
  try
    Person := SamplePerson(50, 'Müller', 'Änne', '1910');
    Person.BirthPlace := 'Köln';
    Person.Occupation := 'Bäcker';
    Person.Residence := 'Köln';
    Person.DeathYear := '1985';
    Person.DeathMonth := '07';
    Person.DeathDay := '12';
    Person.BurialPlace := 'Brühl';
    UI.Form.SetPeople([Person, SamplePerson(10, 'Alpha', 'Anna', '')]);
    UI.Search('50', '');
    AssertTrue(UI.Detail.ReadOnly);
    AssertTrue(Pos('Geburt: 1910 – Köln', UI.Detail.Text) > 0);
    AssertTrue(Pos('Beruf: Bäcker', UI.Detail.Text) > 0);
    AssertTrue(Pos('Lebensort: Köln', UI.Detail.Text) > 0);
    AssertTrue(Pos('Tod: 1985 / 07 / 12 (J/M/T)', UI.Detail.Text) > 0);
    AssertTrue(Pos('Bestattung: Brühl', UI.Detail.Text) > 0);
    AssertEquals(0, Pos('Taufe:', UI.Detail.Text));
    UI.Search('10', '');
    AssertTrue(Pos('Nr. 10', UI.Detail.Text) = 1);
    AssertEquals(3, UI.Detail.Lines.Count);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ParentDetailsDistinguishMissingAndInvalidReferences;
var
  UI: TSearchUI;
  Child, Father, Mother: TSearchPerson;
begin
  UI := TSearchUI.Create;
  try
    Child := SamplePerson(10, 'Müller', 'Anna', '');
    Father := SamplePerson(20, 'Müller', 'Jörg', '');
    Mother := SamplePerson(30, 'Schäfer', 'Eva', '');
    Child.FatherNumber := 20;
    Child.MotherNumber := 30;
    Father.FatherNumber := 999;
    Father.MotherNumber := 20;
    Mother.MotherNumber := -1;
    UI.Form.SetPeople([Child, Father, Mother]);
    UI.Search('10', '');
    AssertTrue(Pos('Vater: Müller Jörg (Nr. 20)', UI.Detail.Text) > 0);
    AssertTrue(Pos('Mutter: Schäfer Eva (Nr. 30)', UI.Detail.Text) > 0);
    UI.Search('20', '');
    AssertTrue(Pos('Vater: Person nicht gefunden (Nr. 999)', UI.Detail.Text) > 0);
    AssertTrue(Pos('Mutter: ungültiger Selbstverweis (Nr. 20)', UI.Detail.Text) > 0);
    UI.Search('30', '');
    AssertTrue(Pos('Vater: nicht eingetragen', UI.Detail.Text) > 0);
    AssertTrue(Pos('Mutter: ungültige Personen-Nr. (-1)', UI.Detail.Text) > 0);
    AssertEquals(0, Pos('Schäfer Eva', UI.Detail.Text));
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ReadSyntheticIntl850File;
var
  Directory: string;
  People: TSearchPeople;
  Reader: TReadOnlyPersonSearch;
  Provider: IIndexedLookupProvider;
  Person: TSearchPerson;
  PartnershipsAvailable, SourceMetadataAvailable: Boolean;
  UI: TSearchUI;
  Children, Siblings: TSearchFamilyMembers;

  procedure CheckMatches(const LastName, GivenNames: string;
    const Expected: array of LongInt);
  var
    Matches: TIndexedLookupResult;
    I: Integer;
  begin
    Matches := FindPersonSearchCandidates(Provider, LastName, GivenNames);
    AssertEquals(Length(Expected), Length(Matches.CandidateRecordNumbers));
    for I := 0 to High(Expected) do
      AssertEquals(Expected[I], Matches.CandidateRecordNumbers[I]);
  end;

begin
  Directory := GetEnvironmentVariable('AHNWIN52_GEBA_INTL850_FIXTURE');
  if Directory = '' then
    Ignore('Set AHNWIN52_GEBA_INTL850_FIXTURE to the synthetic --intl850 directory.');
  People := ReadSearchPeople(Directory);
  AssertEquals(15, Length(People));
  ReadSearchPartnerships(Directory, People, PartnershipsAvailable);
  AssertTrue(PartnershipsAvailable);
  ResolveSearchPartnershipSources(Directory, People, SourceMetadataAvailable);
  AssertTrue(SourceMetadataAvailable);
  Reader := TReadOnlyPersonSearch.Create(People);
  Provider := Reader;
  AssertTrue(Reader.TryGetPerson(50, Person));
  AssertEquals('Müller', Person.Surname);
  AssertEquals('Änne', Person.GivenNames);
  AssertEquals('Köln', Person.BirthPlace);
  AssertEquals('Düsseldorf', Person.BaptismPlace);
  AssertEquals('Bäcker', Person.Occupation);
  AssertEquals('Köln', Person.Residence);
  AssertEquals('1985', Person.DeathYear);
  AssertEquals('07', Person.DeathMonth);
  AssertEquals('12', Person.DeathDay);
  AssertEquals('Bonn', Person.DeathPlace);
  AssertEquals('', Person.BurialYear);
  AssertEquals('Brühl', Person.BurialPlace);
  AssertEquals(51, Person.FatherNumber);
  AssertEquals(999, Person.MotherNumber);
  AssertEquals(5, Length(Person.Partnerships));
  AssertEquals(1, Person.Partnerships[0].RecordNumber);
  AssertEquals(15, Person.Partnerships[0].PartnerNumber);
  AssertEquals('1930', Person.Partnerships[0].SortYear);
  AssertEquals('1930', Person.Partnerships[0].Year);
  AssertEquals('Köln', Person.Partnerships[0].Place);
  AssertEquals('Kirche', Person.Partnerships[0].Ceremony);
  AssertEquals('1931', Person.Partnerships[0].CivilYear);
  AssertEquals('Bonn', Person.Partnerships[0].CivilPlace);
  AssertEquals('Standesamt', Person.Partnerships[0].CivilCeremony);
  AssertEquals('1940', Person.Partnerships[0].SeparationYear);
  AssertEquals('Aachen', Person.Partnerships[0].SeparationPlace);
  AssertEquals('Kirchenbuch Köln', Person.Partnerships[0].MarriageSource);
  AssertEquals('Standesamt Bonn', Person.Partnerships[0].CivilSource);
  AssertEquals('Trennungsakte Aachen', Person.Partnerships[0].SeparationSource);
  AssertEquals(2, Person.Partnerships[0].MarriageSourceMatchCount);
  AssertEquals('KBK', Person.Partnerships[0].MarriageSourceAbbreviation);
  AssertEquals('Kirchenbuch', Person.Partnerships[0].MarriageSourceEvent);
  AssertEquals('1800', Person.Partnerships[0].MarriageSourceFrom);
  AssertEquals('1900', Person.Partnerships[0].MarriageSourceTo);
  AssertEquals('Bonn', Person.Partnerships[0].MarriageSourceLocation);
  AssertEquals('Testbestand', Person.Partnerships[0].MarriageSourceRepository);
  AssertEquals('A 1', Person.Partnerships[0].MarriageSourceShelf);
  AssertEquals('Papier', Person.Partnerships[0].MarriageSourceMedia);
  AssertEquals(2, Person.Partnerships[0].ReverseReferenceCount);
  AssertEquals(6, Person.Partnerships[1].RecordNumber);
  AssertEquals(18, Person.Partnerships[1].PartnerNumber);
  AssertEquals('1930', Person.Partnerships[1].SortYear);
  AssertEquals('1932', Person.Partnerships[1].Year);
  AssertEquals('', Person.Partnerships[1].Place);
  AssertEquals(0, Person.Partnerships[1].ReverseReferenceCount);
  AssertEquals(5, Person.Partnerships[2].RecordNumber);
  AssertEquals(999, Person.Partnerships[2].PartnerNumber);
  AssertEquals(0, Person.Partnerships[2].ReverseReferenceCount);
  AssertEquals('1932', Person.Partnerships[2].SortYear);
  AssertEquals('', Person.Partnerships[2].Year);
  AssertEquals('Test ¢', Person.Partnerships[2].Place);
  AssertEquals(3, Person.Partnerships[3].RecordNumber);
  AssertEquals(15, Person.Partnerships[3].PartnerNumber);
  AssertEquals('1935', Person.Partnerships[3].SortYear);
  AssertEquals(9, Person.Partnerships[4].RecordNumber);
  AssertEquals(15, Person.Partnerships[4].PartnerNumber);
  AssertEquals('1936', Person.Partnerships[4].SortYear);
  AssertEquals('Einmalige Quelle', Person.Partnerships[4].MarriageSource);
  AssertEquals(1, Person.Partnerships[4].MarriageSourceMatchCount);
  AssertEquals('EQ', Person.Partnerships[4].MarriageSourceAbbreviation);
  AssertEquals(1, Person.Partnerships[4].ReverseReferenceCount);
  AssertTrue(Reader.TryGetPerson(15, Person));
  AssertEquals(4, Length(Person.Partnerships));
  AssertEquals(50, Person.Partnerships[0].PartnerNumber);
  AssertEquals(2, Person.Partnerships[0].RecordNumber);
  AssertEquals(1, Person.Partnerships[0].ReverseReferenceCount);
  AssertEquals(50, Person.Partnerships[1].PartnerNumber);
  AssertEquals(8, Person.Partnerships[1].RecordNumber);
  AssertEquals(1, Person.Partnerships[1].ReverseReferenceCount);
  AssertEquals(50, Person.Partnerships[2].PartnerNumber);
  AssertEquals(4, Person.Partnerships[2].RecordNumber);
  AssertEquals('1935', Person.Partnerships[2].SortYear);
  AssertEquals(50, Person.Partnerships[3].PartnerNumber);
  AssertEquals(10, Person.Partnerships[3].RecordNumber);
  AssertEquals('1936', Person.Partnerships[3].SortYear);
  AssertEquals(1, Person.Partnerships[3].ReverseReferenceCount);
  AssertTrue(Reader.TryGetPerson(20, Person));
  AssertEquals(1, Length(Person.Partnerships));
  AssertEquals(50, Person.Partnerships[0].PartnerNumber);
  AssertEquals(0, Person.Partnerships[0].ReverseReferenceCount);
  AssertTrue(Reader.TryGetPerson(50, Person));
  AssertFalse(Person.FatherFieldUnavailable);
  AssertFalse(Person.MotherFieldUnavailable);
  AssertTrue(Reader.TryGetPerson(51, Person));
  AssertEquals(0, Person.FatherNumber);
  AssertEquals(51, Person.MotherNumber);
  AssertTrue(Reader.TryGetPerson(10, Person));
  AssertEquals(0, Person.FatherNumber);
  AssertEquals(0, Person.MotherNumber);
  Reader.GetFamily(50, Children, Siblings);
  AssertEquals(0, Length(Children));
  AssertEquals(1, Length(Siblings));
  AssertEquals(52, Siblings[0].Number);
  AssertTrue(Siblings[0].SharedFather);
  AssertFalse(Siblings[0].SharedMother);
  Reader.GetFamily(51, Children, Siblings);
  AssertEquals(2, Length(Children));
  AssertEquals(0, Length(Siblings));
  UI := TSearchUI.Create;
  try
    UI.Form.SetPeople(People, True, SourceMetadataAvailable);
    UI.Search('50', '');
    AssertTrue(Pos('2 passende Gegenzeilen beim Partner; Zuordnung mehrdeutig',
      UI.Detail.Text) > 0);
    AssertEquals(0, Pos('keine passende Gegenzeile beim Partner gefunden',
      UI.Detail.Text));
  finally UI.Free; end;
  CheckMatches('müller', 'ÄNNE', [51, 50]);
  CheckMatches('Müller', 'Anne', [54]);
  CheckMatches('Muller', 'Anne', [52]);
  CheckMatches('Mueller', 'Anne', [53]);
  CheckMatches('Straße', 'Eva', [55]);
  CheckMatches('Strasse', 'Eva', [56]);
  CheckMatches('özil', 'René', [58, 57]);
  CheckMatches('Ozil', 'Rene', [59]);
  CheckMatches('Müller', 'Nichtvorhanden', []);
end;

procedure TTestAHW52ReadOnlyPersonSearch.
  SourceMetadataAcceptsAutoIncrementAndIntegerKeys;
const
  KeyTypes: array[0..1] of Byte = ($16, $04);
var
  Id: TGUID;
  Directory, TableFile: string;
  People: TSearchPeople;
  Available: Boolean;
  KeyType: Byte;
  {$IFDEF UNIX}
  LocaleName: string;
  {$ENDIF}
begin
  {$IFDEF UNIX}
  LocaleName := GetEnvironmentVariable('LC_COLLATE');
  if LocaleName = '' then LocaleName := GetEnvironmentVariable('LANG');
  if (LocaleName = '') or SameText(LocaleName, 'C') or
     SameText(LocaleName, 'POSIX') then
    Ignore('Source metadata requires an active non-C collation locale.');
  {$ENDIF}
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-sour2-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  TableFile := IncludeTrailingPathDelimiter(Directory) + 'sour2.DB';
  try
    for KeyType in KeyTypes do
    begin
      WriteSyntheticSourceTable(TableFile, KeyType, 4);
      People := nil;
      SetLength(People, 1);
      People[0] := SamplePerson(10, 'Alpha', 'Anna', '');
      SetLength(People[0].Partnerships, 1);
      People[0].Partnerships[0].MarriageSource := 'Quelle A';
      ResolveSearchPartnershipSources(Directory, People, Available);
      AssertTrue(Available);
      AssertTrue(People[0].Partnerships[0].SourceMetadataAvailable);
      AssertEquals(2, People[0].Partnerships[0].MarriageSourceMatchCount);
      AssertEquals('EARLY', People[0].Partnerships[0].MarriageSourceAbbreviation);
      AssertEquals('Kirchenbuch', People[0].Partnerships[0].MarriageSourceEvent);
      AssertEquals('1700', People[0].Partnerships[0].MarriageSourceFrom);
      AssertEquals('1900', People[0].Partnerships[0].MarriageSourceTo);
      AssertEquals('Bonn', People[0].Partnerships[0].MarriageSourceLocation);
      AssertEquals('Archiv', People[0].Partnerships[0].MarriageSourceRepository);
      AssertEquals('B-1', People[0].Partnerships[0].MarriageSourceShelf);
      AssertEquals('Papier', People[0].Partnerships[0].MarriageSourceMedia);
    end;
  finally
    DeleteFile(TableFile);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.SourceMetadataRejectsInvalidKeys;
const
  KeyTypes: array[0..1] of Byte = ($01, $16);
  KeyWidths: array[0..1] of Byte = (4, 3);
var
  Id: TGUID;
  Directory, TableFile: string;
  People: TSearchPeople;
  Available, Rejected: Boolean;
  Index: Integer;
begin
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-sour2-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  TableFile := IncludeTrailingPathDelimiter(Directory) + 'sour2.DB';
  try
    People := nil;
    SetLength(People, 1);
    for Index := 0 to High(KeyTypes) do
    begin
      WriteSyntheticSourceTable(TableFile, KeyTypes[Index], KeyWidths[Index]);
      Available := True;
      Rejected := False;
      try
        ResolveSearchPartnershipSources(Directory, People, Available);
      except
        on E: EReadOnlyPersonSearch do
          Rejected := Pos('Feld N', E.Message) > 0;
      end;
      AssertTrue('Unsupported source keys must be rejected.', Rejected);
      AssertFalse(Available);
    end;
  finally
    DeleteFile(TableFile);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.SourceMetadataMatchesExactDecodedTitles;
var
  Id: TGUID;
  Directory, TableFile: string;
  People: TSearchPeople;
  Available: Boolean;
  {$IFDEF UNIX}
  LocaleName: string;
  {$ENDIF}

  procedure CheckSource(const Requested: string; ExpectedCount: Integer;
    const ExpectedAbbreviation: string);
  begin
    People[0].Partnerships[0].MarriageSource := Requested;
    ResolveSearchPartnershipSources(Directory, People, Available);
    AssertTrue(Available);
    AssertEquals(ExpectedCount, People[0].Partnerships[0].MarriageSourceMatchCount);
    if ExpectedCount > 0 then
      AssertEquals(ExpectedAbbreviation,
        People[0].Partnerships[0].MarriageSourceAbbreviation);
  end;

begin
  {$IFDEF UNIX}
  LocaleName := GetEnvironmentVariable('LC_COLLATE');
  if LocaleName = '' then LocaleName := GetEnvironmentVariable('LANG');
  if (LocaleName = '') or SameText(LocaleName, 'C') or
     SameText(LocaleName, 'POSIX') then
    Ignore('Source metadata requires an active non-C collation locale.');
  {$ENDIF}
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-sour2-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  TableFile := IncludeTrailingPathDelimiter(Directory) + 'sour2.DB';
  try
    SetLength(People, 1);
    People[0] := SamplePerson(10, 'Alpha', 'Anna', '');
    SetLength(People[0].Partnerships, 1);
    WriteSyntheticSourceTable(TableFile, $04, 4,
      'M'#252'ller  ', 'M'#252'ller');
    CheckSource('Müller', 2, 'EARLY');
    CheckSource('Müller ', 0, '');
    CheckSource('müller', 0, '');
    CheckSource('Muller', 0, '');
    WriteSyntheticSourceTable(TableFile, $04, 4,
      'M'#252'ller', 'm'#252'ller');
    CheckSource('Müller', 1, 'LATE');
    CheckSource('müller', 1, 'EARLY');
  finally
    DeleteFile(TableFile);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.SourceMetadataRejectsCLocale;
{$IFDEF UNIX}
var
  Id: TGUID;
  Directory, TableFile, LocaleName: string;
  People: TSearchPeople;
  Available, Rejected: Boolean;
{$ENDIF}
begin
  {$IFDEF UNIX}
  LocaleName := GetEnvironmentVariable('LC_ALL');
  if LocaleName = '' then LocaleName := GetEnvironmentVariable('LC_COLLATE');
  if LocaleName = '' then LocaleName := GetEnvironmentVariable('LANG');
  if not (SameText(LocaleName, 'C') or SameText(LocaleName, 'POSIX') or
    (LocaleName = 'aw52_missing_locale')) then
    Ignore('Run with the C or deliberately unavailable locale.');
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-sour2-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  TableFile := IncludeTrailingPathDelimiter(Directory) + 'sour2.DB';
  try
    WriteSyntheticSourceTable(TableFile, $04, 4);
    People := nil;
    SetLength(People, 1);
    People[0] := SamplePerson(10, 'Alpha', 'Anna', '');
    SetLength(People[0].Partnerships, 1);
    People[0].Partnerships[0].MarriageSource := 'Quelle A';
    Available := True;
    Rejected := False;
    try
      ResolveSearchPartnershipSources(Directory, People, Available);
    except
      on E: EReadOnlyPersonSearch do
        Rejected := Pos('OS-Sortierlocale', E.Message) > 0;
    end;
    AssertTrue('C locale must be rejected for non-empty source metadata.', Rejected);
    AssertFalse(Available);
  finally
    DeleteFile(TableFile);
    RemoveDir(Directory);
  end;
  {$ELSE}
  Ignore('The C-locale guard is Unix-specific.');
  {$ENDIF}
end;

procedure TTestAHW52ReadOnlyPersonSearch.InvalidTenantSwitchRetainsCurrentData;
var
  UI: TSearchUI;
  Failed: Boolean;
begin
  UI := TSearchUI.Create;
  try
    UI.Search('Alpha', 'Anna');
    Failed := False;
    try
      UI.Form.OpenTenantDirectory('');
    except
      on E: EReadOnlyPersonSearch do
        Failed := True;
    end;
    AssertTrue('The empty directory must be rejected.', Failed);
    AssertEquals(4, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 10', UI.Detail.Text) = 1);
    AssertEquals('Mandant: (keiner geöffnet)',
      (UI.Form.FindComponent('lblActiveTenant') as TLabel).Caption);
  finally
    UI.Free;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.
  InvalidUnicodePathSwitchRetainsCurrentData;
var
  UI: TSearchUI;
  Id: TGUID;
  InvalidDirectory: string;
  Failed: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  InvalidDirectory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'missing tenant-' + #$E4#$B8#$AD + '-' + GUIDToString(Id);
  AssertFalse(DirectoryExists(InvalidDirectory));
  UI := TSearchUI.Create;
  try
    UI.Search('Alpha', 'Anna');
    Failed := False;
    try
      UI.Form.OpenTenantDirectory(InvalidDirectory);
    except
      on E: EReadOnlyPersonSearch do
        Failed := True;
    end;
    AssertTrue('The missing Unicode path must be rejected.', Failed);
    AssertEquals(4, UI.Candidates.Count);
    AssertTrue(Pos('Nr. 10', UI.Detail.Text) = 1);
    AssertEquals('Mandant: (keiner geöffnet)',
      (UI.Form.FindComponent('lblActiveTenant') as TLabel).Caption);
  finally
    UI.Free;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.
  StartsWithoutTenantAndOpensSelectedDirectory;
var
  Id: TGUID;
  Directory, TableFile: string;
  SearchForm: TSelectableSearchForm;
  OpenItem, CloseItem, CreateItem: TMenuItem;
  SearchEdit: TEdit;
  SearchButton: TButton;
  TenantLabel: TLabel;
  Detail: TMemo;
begin
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin tenant-' + #$E4#$B8#$AD + '-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  TableFile := IncludeTrailingPathDelimiter(Directory) + 'AWD.DB';
  try
    WriteSyntheticPreviewTable(TableFile);
    SearchForm := TSelectableSearchForm.Create(nil);
    try
      SearchEdit := SearchForm.FindComponent('edtSurname') as TEdit;
      SearchButton := SearchForm.FindComponent('btnSearch') as TButton;
      TenantLabel := SearchForm.FindComponent('lblActiveTenant') as TLabel;
      Detail := SearchForm.FindComponent('memDetail') as TMemo;
      OpenItem := SearchForm.Menu.Items.Items[0].Items[0];
      CloseItem := SearchForm.Menu.FindComponent('miCloseTenant') as TMenuItem;
      CreateItem := SearchForm.Menu.FindComponent('miCreateTenant') as TMenuItem;
      AssertNotNull(CloseItem);
      AssertNotNull(CreateItem);
      AssertFalse(CreateItem.Enabled);
      AssertFalse(CloseItem.Enabled);
      AssertTrue(OpenItem.Enabled);
      AssertFalse(SearchEdit.Enabled);
      AssertFalse(SearchButton.Enabled);
      AssertEquals('Mandant: (keiner geöffnet)', TenantLabel.Caption);
      AssertTrue(Pos('Mandanten',
        (SearchForm.FindComponent('lblStatus') as TLabel).Caption) > 0);

      SearchForm.SelectedDirectory := Directory;
      SearchForm.SelectionAccepted := False;
      OpenItem.Click;
      AssertEquals(0, SearchForm.ErrorCount);
      AssertFalse(SearchButton.Enabled);
      AssertEquals('Mandant: (keiner geöffnet)', TenantLabel.Caption);

      SearchForm.SelectedDirectory :=
        IncludeTrailingPathDelimiter(Directory) + 'missing';
      SearchForm.SelectionAccepted := True;
      OpenItem.Click;
      AssertEquals(1, SearchForm.ErrorCount);
      AssertTrue(Pos('nicht geöffnet', SearchForm.LastError) > 0);
      AssertFalse(SearchButton.Enabled);
      AssertEquals('Mandant: (keiner geöffnet)', TenantLabel.Caption);

      SearchForm.SelectedDirectory := Directory;
      OpenItem.Click;
      AssertEquals(1, SearchForm.ErrorCount);
      AssertTrue(SearchEdit.Enabled);
      AssertTrue(SearchButton.Enabled);
      AssertFalse(CreateItem.Enabled);
      AssertEquals('Mandant: ' + ExpandFileName(Directory), TenantLabel.Caption);
      SearchEdit.Text := '10';
      SearchButton.Click;
      AssertTrue(Pos('Nr. 10', Detail.Text) = 1);
      AssertTrue(Pos('Alpha', Detail.Text) > 0);

      SearchForm.SelectionAccepted := False;
      OpenItem.Click;
      AssertEquals(1, SearchForm.ErrorCount);
      AssertEquals('Mandant: ' + ExpandFileName(Directory), TenantLabel.Caption);
      AssertTrue(Pos('Nr. 10', Detail.Text) = 1);
      AssertFalse(FileExists(TableFile + '.dbparadox.lock'));
    finally
      SearchForm.Free;
    end;
  finally
    DeleteFile(TableFile);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.
  SwitchingTenantsResetsAndPreservesTheRightState;
var
  Id: TGUID;
  Root, TenantA, TenantB, InvalidTenant, TableA, TableB: string;
  SearchForm: TSelectableSearchForm;
  OpenItem, CloseItem: TMenuItem;
  Surname, GivenNames: TEdit;
  SearchButton, OpenRelated, Back: TButton;
  TenantLabel: TLabel;
  Candidates, Related: TListBox;
  Detail, TabDetail, TabPartnerships, TabSiblings: TMemo;
  Pages: TPageControl;
  BeforeA, BeforeB, After: TMemoryStream;

  procedure SearchGiven(const Prefix: string);
  begin
    Pages.ActivePageIndex := 0;
    Surname.Text := '';
    GivenNames.Text := Prefix;
    SearchButton.Click;
  end;

  procedure OpenFather;
  begin
    AssertEquals(1, Related.Count);
    Related.ItemIndex := 0;
    Related.OnSelectionChange(Related, True);
    AssertTrue(OpenRelated.Enabled);
    OpenRelated.Click;
    AssertTrue(Back.Enabled);
    AssertTrue(Pos('Nr. 20', Detail.Text) = 1);
  end;

  procedure AssertCleared(const Directory: string);
  begin
    AssertEquals('Mandant: ' + ExpandFileName(Directory), TenantLabel.Caption);
    AssertEquals('', Surname.Text);
    AssertEquals('', GivenNames.Text);
    AssertEquals(0, Candidates.Count);
    AssertEquals(0, Related.Count);
    AssertEquals('', Detail.Text);
    AssertEquals('', TabDetail.Text);
    AssertEquals('', TabPartnerships.Text);
    AssertEquals('', TabSiblings.Text);
    AssertFalse(Back.Enabled);
    AssertFalse(OpenRelated.Enabled);
  end;

  procedure AssertFixtureUnchanged(const Directory, FileName: string;
    Before: TMemoryStream);
  var
    Entry: TSearchRec;
    Count: Integer;
  begin
    Count := 0;
    if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile, Entry) = 0 then
    try
      repeat
        if (Entry.Name <> '.') and (Entry.Name <> '..') then Inc(Count);
      until FindNext(Entry) <> 0;
    finally
      FindClose(Entry);
    end;
    AssertEquals('Unexpected tenant directory entry', 1, Count);
    After.Clear;
    After.LoadFromFile(FileName);
    AssertEquals(Before.Size, After.Size);
    AssertTrue('Tenant table bytes changed',
      CompareMem(Before.Memory, After.Memory, Before.Size));
  end;

begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-switch-' + GUIDToString(Id);
  TenantA := IncludeTrailingPathDelimiter(Root) + 'tenant A';
  TenantB := IncludeTrailingPathDelimiter(Root) + 'tenant B';
  InvalidTenant := IncludeTrailingPathDelimiter(Root) + 'invalid';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(TenantA));
  AssertTrue(CreateDir(TenantB));
  AssertTrue(CreateDir(InvalidTenant));
  TableA := IncludeTrailingPathDelimiter(TenantA) + 'AWD.DB';
  TableB := IncludeTrailingPathDelimiter(TenantB) + 'AWD.DB';
  BeforeA := TMemoryStream.Create;
  BeforeB := TMemoryStream.Create;
  After := TMemoryStream.Create;
  try
    WriteSyntheticSwitchTable(TableA, 'Adler', 'Anna', 'Anton');
    WriteSyntheticSwitchTable(TableB, 'Berg', 'Berta', 'Bruno');
    WriteSyntheticPreviewTable(IncludeTrailingPathDelimiter(InvalidTenant) + 'AWD.DB');
    WriteSyntheticPreviewTable(IncludeTrailingPathDelimiter(InvalidTenant) + 'MRG.DB');
    BeforeA.LoadFromFile(TableA);
    BeforeB.LoadFromFile(TableB);
    SearchForm := TSelectableSearchForm.Create(nil);
    try
      OpenItem := SearchForm.Menu.Items.Items[0].Items[0];
      CloseItem := SearchForm.Menu.FindComponent('miCloseTenant') as TMenuItem;
      Surname := SearchForm.FindComponent('edtSurname') as TEdit;
      GivenNames := SearchForm.FindComponent('edtGivenNames') as TEdit;
      SearchButton := SearchForm.FindComponent('btnSearch') as TButton;
      OpenRelated := SearchForm.FindComponent('btnOpenRelated') as TButton;
      Back := SearchForm.FindComponent('btnBack') as TButton;
      TenantLabel := SearchForm.FindComponent('lblActiveTenant') as TLabel;
      Candidates := SearchForm.FindComponent('lstCandidates') as TListBox;
      Related := SearchForm.FindComponent('lstRelated') as TListBox;
      Detail := SearchForm.FindComponent('memDetail') as TMemo;
      TabDetail := SearchForm.FindComponent('memPersonDetails') as TMemo;
      TabPartnerships := SearchForm.FindComponent('memPartnershipDetails') as TMemo;
      TabSiblings := SearchForm.FindComponent('memSiblingDetails') as TMemo;
      Pages := SearchForm.FindComponent('pcPreview') as TPageControl;
      AssertNotNull(TabDetail);
      AssertNotNull(TabPartnerships);
      AssertNotNull(TabSiblings);
      AssertNotNull(Pages);

      SearchForm.SelectionAccepted := True;
      SearchForm.SelectedDirectory := TenantA;
      OpenItem.Click;
      SearchGiven('Anna');
      AssertEquals(1, Candidates.Count);
      AssertTrue(Pos('Adler, Anna', Detail.Text) > 0);
      OpenFather;
      AssertTrue(Pos('Adler, Anton', Detail.Text) > 0);
      AssertTrue(Pos('Adler, Anton', TabDetail.Text) > 0);
      AssertEquals(-1, Candidates.ItemIndex);
      Pages.ActivePageIndex := 2;

      SearchForm.SelectionAccepted := False;
      SearchForm.SelectedDirectory := TenantB;
      OpenItem.Click;
      AssertEquals(0, SearchForm.ErrorCount);
      AssertEquals('Mandant: ' + ExpandFileName(TenantA), TenantLabel.Caption);
      AssertEquals('Anna', GivenNames.Text);
      AssertEquals(1, Candidates.Count);
      AssertTrue(Pos('Adler, Anton', Detail.Text) > 0);
      AssertTrue(Pos('Adler, Anton', TabDetail.Text) > 0);
      AssertTrue(Back.Enabled);
      AssertEquals(2, Pages.ActivePageIndex);

      SearchForm.SelectionAccepted := True;
      SearchForm.SelectedDirectory := InvalidTenant;
      OpenItem.Click;
      AssertEquals(1, SearchForm.ErrorCount);
      AssertTrue(Pos('nicht geöffnet', SearchForm.LastError) > 0);
      AssertEquals('Mandant: ' + ExpandFileName(TenantA), TenantLabel.Caption);
      AssertEquals('Anna', GivenNames.Text);
      AssertEquals(1, Candidates.Count);
      AssertTrue(Pos('Adler, Anton', Detail.Text) > 0);
      AssertTrue(Pos('Adler, Anton', TabDetail.Text) > 0);
      AssertTrue(Back.Enabled);
      AssertEquals(2, Pages.ActivePageIndex);
      Pages.ActivePageIndex := 0;
      Back.Click;
      AssertTrue(Pos('Adler, Anna', Detail.Text) > 0);

      Pages.ActivePageIndex := 2;
      SearchForm.SelectedDirectory := TenantB;
      OpenItem.Click;
      AssertEquals(1, SearchForm.ErrorCount);
      AssertCleared(TenantB);
      AssertEquals(2, Pages.ActivePageIndex);
      SearchGiven('Anna');
      AssertEquals(0, Candidates.Count);
      SearchGiven('Berta');
      AssertEquals(1, Candidates.Count);
      AssertTrue(Pos('Berg, Berta', Detail.Text) > 0);
      OpenFather;
      AssertTrue(Pos('Berg, Bruno', Detail.Text) > 0);

      SearchForm.SelectedDirectory := TenantA;
      OpenItem.Click;
      AssertCleared(TenantA);
      SearchGiven('Berta');
      AssertEquals(0, Candidates.Count);
      SearchGiven('Anna');
      AssertEquals(1, Candidates.Count);
      AssertTrue(Pos('Adler, Anna', Detail.Text) > 0);
      AssertFalse(Back.Enabled);
      OpenFather;
      CloseItem.Click;
      AssertEquals('Mandant: (keiner geöffnet)', TenantLabel.Caption);
      AssertEquals('', Surname.Text);
      AssertEquals('', GivenNames.Text);
      AssertEquals(0, Candidates.Count);
      AssertEquals(0, Related.Count);
      AssertEquals('', Detail.Text);
      AssertEquals('', TabDetail.Text);
      AssertEquals('', TabPartnerships.Text);
      AssertEquals('', TabSiblings.Text);
      AssertFalse(Back.Enabled);
      AssertFalse(OpenRelated.Enabled);
      AssertFalse(SearchButton.Enabled);
      AssertFalse(CloseItem.Enabled);
      SearchForm.SelectedDirectory := TenantB;
      OpenItem.Click;
      AssertCleared(TenantB);
      AssertTrue(CloseItem.Enabled);
      SearchGiven('Berta');
      AssertTrue(Pos('Berg, Berta', Detail.Text) > 0);
    finally
      SearchForm.Free;
    end;
    AssertFixtureUnchanged(TenantA, TableA, BeforeA);
    AssertFixtureUnchanged(TenantB, TableB, BeforeB);
  finally
    BeforeA.Free;
    BeforeB.Free;
    After.Free;
    DeleteFile(TableA);
    DeleteFile(TableB);
    DeleteFile(IncludeTrailingPathDelimiter(InvalidTenant) + 'AWD.DB');
    DeleteFile(IncludeTrailingPathDelimiter(InvalidTenant) + 'MRG.DB');
    RemoveDir(TenantA);
    RemoveDir(TenantB);
    RemoveDir(InvalidTenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ChildrenAndSiblingsUseOnlyValidParentLinks;
var
  UI: TSearchUI;
  Person, FullSibling, FatherSibling, MotherSibling, Child, Father, Mother,
    Unrelated: TSearchPerson;
begin
  UI := TSearchUI.Create;
  try
    Person := SamplePerson(10, 'Person', 'Anna', '');
    Person.FatherNumber := 20;
    Person.MotherNumber := 30;
    Father := SamplePerson(20, 'Vater', '', '');
    Mother := SamplePerson(30, 'Mutter', '', '');
    FullSibling := SamplePerson(11, 'Voll', 'Berta', '');
    FullSibling.FatherNumber := 20;
    FullSibling.MotherNumber := 30;
    FatherSibling := SamplePerson(12, 'Halb', 'Carl', '');
    FatherSibling.FatherNumber := 20;
    MotherSibling := SamplePerson(13, 'Halb', 'Dora', '');
    MotherSibling.MotherNumber := 30;
    Child := SamplePerson(14, 'Kind', 'Eva', '');
    Child.MotherNumber := 10;
    Unrelated := SamplePerson(15, 'Ohne', 'Eltern', '');
    Father.FatherNumber := 999;
    Unrelated.FatherNumber := 999;
    UI.Form.SetPeople([Person, FullSibling, FatherSibling, MotherSibling,
      Child, Father, Mother, Unrelated]);
    UI.Search('10', '');
    AssertTrue(Pos('Kinder:', UI.Detail.Text) > 0);
    AssertTrue(Pos('Kind Eva (Nr. 14)', UI.Detail.Text) > 0);
    AssertTrue(Pos('Voll Berta (Nr. 11) – gemeinsamer Vater und gemeinsame Mutter',
      UI.Detail.Text) > 0);
    AssertTrue(Pos('Halb Carl (Nr. 12) – gemeinsamer Vater', UI.Detail.Text) > 0);
    AssertTrue(Pos('Halb Dora (Nr. 13) – gemeinsame Mutter', UI.Detail.Text) > 0);
    AssertEquals(0, Pos('Ohne Eltern', UI.Detail.Text));
    UI.Search('20', '');
    AssertTrue(Pos('Kinder:', UI.Detail.Text) > 0);
    AssertEquals(0, Pos('Geschwister:', UI.Detail.Text));
    AssertEquals(0, Pos('Ohne Eltern', UI.Detail.Text));
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.LegacyTextDatesRemainReadable;
var
  Id: TGUID;
  Directory, TableFile: string;
  People: TSearchPeople;
  UI: TSearchUI;
  Person: TSearchPerson;
  Rejected: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-dates-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  TableFile := IncludeTrailingPathDelimiter(Directory) + 'AWD.DB';
  UI := TSearchUI.Create;
  try
    WriteSyntheticPreviewTable(TableFile, '1900', 'r', 'vo');
    People := ReadSearchPeople(Directory);
    AssertEquals('vo', People[0].BirthDay);
    AssertEquals('r', People[0].BirthMonth);
    AssertEquals('1900', People[0].BirthYear);
    UI.Form.OpenTenantDirectory(Directory);
    UI.Search('10', '');
    AssertTrue(Pos('Geburt: vo.r.1900', UI.Detail.Text) > 0);
    AssertTrue(Pos('vo.r.1900', UI.Candidates.Items[0]) > 0);

    WriteSyntheticPreviewTable(TableFile, '1900', #$84, 'vo', 'intl850');
    People := ReadSearchPeople(Directory);
    AssertEquals('ä', People[0].BirthMonth);
    UI.Form.OpenTenantDirectory(Directory);
    UI.Search('10', '');
    AssertTrue(Pos('Geburt: vo.ä.1900', UI.Detail.Text) > 0);

    WriteSyntheticPreviewTable(TableFile, '1900', #$84, 'vo');
    Rejected := False;
    try
      ReadSearchPeople(Directory);
    except
      on E: EReadOnlyPersonSearch do Rejected := True;
    end;
    AssertTrue('Non-ASCII DBWINUS0 date data must remain unsupported.', Rejected);

    Person := SamplePerson(10, 'Alpha', 'Anna', '');
    Person.DeathYear := '2000';
    Person.DeathMonth := ' 3';
    Person.DeathDay := '05';
    SetLength(Person.Partnerships, 1);
    Person.Partnerships[0].Year := '1800';
    Person.Partnerships[0].Month := 'r';
    Person.Partnerships[0].Day := 'vo';
    UI.Form.SetPeople([Person], True);
    UI.Search('10', '');
    AssertTrue(Pos('Tod: 2000 /  3 / 05 (J/M/T)', UI.Detail.Text) > 0);
    AssertTrue(Pos('Heirat: vo.r.1800', UI.Detail.Text) > 0);
  finally
    UI.Free;
    DeleteFile(TableFile);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.PartnershipDetailsShowSeparateEvents;
var
  UI: TSearchUI;
  Person, Partner: TSearchPerson;
begin
  UI := TSearchUI.Create;
  try
    Person := SamplePerson(50, 'Müller', 'Änne', '');
    Partner := SamplePerson(15, 'Muster', 'Berta', '');
    SetLength(Person.Partnerships, 4);
    Person.Partnerships[0].PartnerNumber := 15;
    Person.Partnerships[0].Kind := 'Eheschliessung';
    Person.Partnerships[0].Year := '1930';
    Person.Partnerships[0].Place := 'Köln';
    Person.Partnerships[0].CivilYear := '1931';
    Person.Partnerships[0].CivilPlace := 'Bonn';
    Person.Partnerships[0].MarriageSource := 'Kirchenbuch Köln';
    Person.Partnerships[0].MarriageSourceMatchCount := 2;
    Person.Partnerships[0].SourceMetadataByLocale := True;
    Person.Partnerships[0].MarriageSourceAbbreviation := 'KBK';
    Person.Partnerships[0].MarriageSourceEvent := 'Kirchenbuch';
    Person.Partnerships[0].MarriageSourceFrom := '1800';
    Person.Partnerships[0].MarriageSourceTo := '1900';
    Person.Partnerships[0].MarriageSourceLocation := 'Bonn';
    Person.Partnerships[0].MarriageSourceRepository := 'Testbestand';
    Person.Partnerships[0].MarriageSourceShelf := 'A 1';
    Person.Partnerships[0].MarriageSourceMedia := 'Papier';
    Person.Partnerships[0].CivilSource := 'Standesamt Bonn';
    Person.Partnerships[0].CivilSourceMatchCount := 3;
    Person.Partnerships[0].SeparationSource := 'Trennungsakte Aachen';
    Person.Partnerships[0].SeparationYear := '1940';
    Person.Partnerships[0].SeparationPlace := 'Aachen';
    Person.Partnerships[1].PartnerNumber := 15;
    Person.Partnerships[1].Kind := 'andere Beziehung';
    Person.Partnerships[2].PartnerNumber := 999;
    Person.Partnerships[2].Kind := 'Eheschliessung';
    Person.Partnerships[2].Year := '1940';
    Person.Partnerships[2].ReverseReferenceCount := 0;
    Person.Partnerships[3].PartnerNumber := 15;
    Person.Partnerships[3].Kind := 'Eheschliessung';
    Person.Partnerships[3].Year := '1940';
    Person.Partnerships[3].ReverseReferenceCount := 0;
    Person.Partnerships[1].ReverseReferenceCount := 0;
    UI.Form.SetPeople([Person, Partner], True, True);
    UI.Search('50', '');
    AssertTrue(Pos('Eheschliessung: Muster Berta (Nr. 15)', UI.Detail.Text) > 0);
    AssertTrue(Pos('andere Beziehung: Muster Berta (Nr. 15)', UI.Detail.Text) > 0);
    AssertTrue(Pos('Heirat: 1930 – Köln', UI.Detail.Text) > 0);
    AssertTrue(Pos('Standesamt: 1931 – Bonn', UI.Detail.Text) > 0);
    AssertTrue(Pos('Trennung: 1940 – Aachen', UI.Detail.Text) > 0);
    AssertTrue(Pos('Heiratsquelle (Titel): Kirchenbuch Köln', UI.Detail.Text) > 0);
    AssertTrue(Pos('Quellentitel nicht eindeutig (2 Treffer)', UI.Detail.Text) > 0);
    AssertEquals(0, Pos('Kürzel: KBK', UI.Detail.Text));
    AssertEquals(0, Pos('Quellereignis: Kirchenbuch', UI.Detail.Text));
    AssertEquals(0, Pos('Zeitraum: 1800 – 1900', UI.Detail.Text));
    AssertEquals(0, Pos('Standort: Bonn', UI.Detail.Text));
    AssertEquals(0, Pos('Repository: Testbestand', UI.Detail.Text));
    AssertEquals(0, Pos('Bestand: A 1', UI.Detail.Text));
    AssertEquals(0, Pos('Medium: Papier', UI.Detail.Text));
    AssertTrue(Pos('Standesamtsquelle (Titel): Standesamt Bonn', UI.Detail.Text) > 0);
    AssertTrue(Pos('Quellentitel nicht eindeutig (3 Treffer)', UI.Detail.Text) > 0);
    AssertTrue(Pos('Trennungsquelle (Titel): Trennungsakte Aachen', UI.Detail.Text) > 0);
    AssertTrue(Pos('Eheschliessung: Person nicht gefunden (Nr. 999)', UI.Detail.Text) > 0);
    AssertTrue(Pos('keine passende Gegenzeile beim Partner gefunden', UI.Detail.Text) > 0);
    AssertTrue(Pos('Heirat: 1940', UI.Detail.Text) > 0);
    UI.Search('15', '');
    AssertTrue(Pos('Keine Verbindungen eingetragen.', UI.Detail.Text) > 0);
    AssertEquals(0, Pos('Köln', UI.Detail.Text));
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.RelatedNavigationPreservesSearchAndReturnsInOrder;
var
  UI: TSearchUI;
  Person, Father, Mother, Sibling: TSearchPerson;
  Related: TListBox;
  OpenButton, Back: TButton;
  Key: Word;
begin
  UI := TSearchUI.Create;
  try
    Person := SamplePerson(10, 'Müller', 'Anna', '');
    Person.FatherNumber := 20;
    Person.MotherNumber := 999;
    Father := SamplePerson(20, 'Müller', 'Jörg', '');
    Father.MotherNumber := 30;
    Mother := SamplePerson(30, 'Schäfer', 'Eva', '');
    Sibling := SamplePerson(11, 'Müller', 'Berta', '');
    Sibling.FatherNumber := 20;
    SetLength(Person.Partnerships, 2);
    Person.Partnerships[0].PartnerNumber := 30;
    Person.Partnerships[1].PartnerNumber := 30;
    UI.Form.SetPeople([Person, Father, Mother, Sibling], True);
    Related := UI.Form.FindComponent('lstRelated') as TListBox;
    OpenButton := UI.Form.FindComponent('btnOpenRelated') as TButton;
    Back := UI.Form.FindComponent('btnBack') as TButton;
    UI.Search('Müller', 'Anna');
    AssertEquals(3, Related.Count);
    AssertEquals('Vater: Müller Jörg (Nr. 20)', Related.Items[0]);
    AssertEquals('Partner: Schäfer Eva (Nr. 30)', Related.Items[1]);
    AssertEquals('Geschwister: Müller Berta (Nr. 11)', Related.Items[2]);
    AssertFalse(OpenButton.Enabled);
    AssertFalse(Back.Enabled);
    Related.ItemIndex := 0;
    Related.OnSelectionChange(Related, True);
    AssertTrue(OpenButton.Enabled);
    OpenButton.Click;
    AssertTrue(Pos('Nr. 20', UI.Detail.Text) = 1);
    AssertEquals('Mutter: Schäfer Eva (Nr. 30)', Related.Items[0]);
    AssertTrue(Back.Enabled);
    Related.ItemIndex := 0;
    Key := VK_RETURN;
    Related.OnKeyDown(Related, Key, []);
    AssertEquals(0, Key);
    AssertTrue(Pos('Nr. 30', UI.Detail.Text) = 1);
    AssertEquals('Müller', UI.Surname.Text);
    AssertEquals('Anna', UI.GivenNames.Text);
    AssertEquals(4, UI.Candidates.Count);
    AssertTrue(Pos('30 ', UI.Candidates.Items[UI.Candidates.ItemIndex]) = 1);
    Back.Click;
    AssertTrue(Pos('Nr. 20', UI.Detail.Text) = 1);
    Back.Click;
    AssertTrue(Pos('Nr. 10', UI.Detail.Text) = 1);
    AssertFalse(Back.Enabled);
    Related.ItemIndex := 0;
    Related.OnDblClick(Related);
    AssertTrue(Back.Enabled);
    UI.Search('999', '');
    AssertFalse(Back.Enabled);
    AssertEquals(0, Related.Count);
    AssertEquals('', UI.Detail.Text);
  finally UI.Free; end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredPersonNumberSearchPreservesSelection;
var
  Id: TGUID;
  Root: string;
  Directories: array[0..2] of string;
  Files: array[0..5] of string;
  Before: array[0..5] of TMemoryStream;
  After: TMemoryStream;
  Modules: array[0..2] of TDataModule2;
  MainForms: array[0..2] of TForm1;
  Sources: array[0..2] of TDataSource;
  OriginalDataSet: TDataSet;
  Observer: TFailOnceOnScroll;
  Details, PersonContext: TMemo;
  Entry: TSearchRec;
  I, Count: Integer;
  Key: Word;

  function Status(Index: Integer): string;
  begin
    Result := (MainForms[Index].AuswahlFrame.
      FindComponent('PersonNumberStatus') as TLabel).Caption;
  end;

  procedure Search(Index: Integer; const Text: string);
  begin
    (MainForms[Index].AuswahlFrame.
      FindComponent('PersonNumberEdit') as TEdit).Text := Text;
    (MainForms[Index].AuswahlFrame.
      FindComponent('FindPersonNumberButton') as TButton).Click;
  end;

  procedure SearchName(Index: Integer; const Surname, GivenNames: string;
    Next: Boolean = False);
  var
    Frame: TAuswahlFrame;
  begin
    Frame := MainForms[Index].AuswahlFrame;
    (Frame.FindComponent('PersonSurnameEdit') as TEdit).Text := Surname;
    (Frame.FindComponent('PersonGivenNamesEdit') as TEdit).Text := GivenNames;
    if Next then
      (Frame.FindComponent('FindNextPersonNameButton') as TButton).Click
    else
      (Frame.FindComponent('FindPersonNameButton') as TButton).Click;
  end;

  function NameStatus(Index: Integer): string;
  begin
    Result := (MainForms[Index].AuswahlFrame.
      FindComponent('PersonNameStatus') as TLabel).Caption;
  end;

  procedure CheckSearchLayout;
  var
    NumberLabel, StatusLabel, SurnameLabel, GivenLabel, NameStatusLabel: TLabel;
    NumberEdit, SurnameEdit, GivenEdit: TEdit;
    FindButton, FindNameButton, NextNameButton: TButton;
    Frame: TAuswahlFrame;
  begin
    Frame := MainForms[0].AuswahlFrame;
    NumberLabel := Frame.FindComponent('PersonNumberLabel') as TLabel;
    NumberEdit := Frame.FindComponent('PersonNumberEdit') as TEdit;
    FindButton := Frame.FindComponent('FindPersonNumberButton') as TButton;
    StatusLabel := Frame.FindComponent('PersonNumberStatus') as TLabel;
    AssertEquals('Personennummer eingeben', NumberEdit.TextHint);
    AssertTrue('The number label and edit must not overlap.',
      NumberLabel.Left + NumberLabel.Width <= NumberEdit.Left);
    AssertTrue('The number edit and button must not overlap.',
      NumberEdit.Left + NumberEdit.Width <= FindButton.Left);
    Frame.dbgPersonen.Canvas.Font.Assign(FindButton.Font);
    AssertTrue('The search button must fit its caption.',
      FindButton.Width >= Frame.dbgPersonen.Canvas.TextWidth('Suchen') + 8);
    AssertTrue('The status must be below the search controls.',
      StatusLabel.Top >= FindButton.Top + FindButton.Height);
    AssertTrue('The grid must be below the status.',
      Frame.dbgPersonen.Top >= StatusLabel.Top + StatusLabel.Height);
    SurnameLabel := Frame.FindComponent('PersonSurnameLabel') as TLabel;
    SurnameEdit := Frame.FindComponent('PersonSurnameEdit') as TEdit;
    GivenLabel := Frame.FindComponent('PersonGivenNamesLabel') as TLabel;
    GivenEdit := Frame.FindComponent('PersonGivenNamesEdit') as TEdit;
    AssertEquals('Name eingeben', SurnameEdit.TextHint);
    AssertEquals('Vorname (optional)', GivenEdit.TextHint);
    FindNameButton := Frame.FindComponent('FindPersonNameButton') as TButton;
    NextNameButton := Frame.FindComponent('FindNextPersonNameButton') as TButton;
    NameStatusLabel := Frame.FindComponent('PersonNameStatus') as TLabel;
    AssertTrue(StatusLabel.Top + StatusLabel.Height <= SurnameEdit.Top);
    AssertTrue(SurnameLabel.Left + SurnameLabel.Width <= SurnameEdit.Left);
    AssertTrue(SurnameEdit.Left + SurnameEdit.Width <= GivenLabel.Left);
    AssertTrue(GivenLabel.Left + GivenLabel.Width <= GivenEdit.Left);
    AssertTrue(GivenEdit.Left + GivenEdit.Width <= FindNameButton.Left);
    AssertTrue(FindNameButton.Left + FindNameButton.Width <= NextNameButton.Left);
    AssertTrue(NextNameButton.Left + NextNameButton.Width <= Frame.ClientWidth);
    AssertTrue(NextNameButton.Top + NextNameButton.Height <= NameStatusLabel.Top);
    AssertTrue(NameStatusLabel.Top + NameStatusLabel.Height <= Frame.dbgPersonen.Top);
  end;

  procedure CheckResizedSelection;
  var
    Frame: TAuswahlFrame;
    GridWidth, GridHeight, FontHeight, SelectedNumber: Integer;
  begin
    Frame := MainForms[0].AuswahlFrame;
    MainForms[0].OnActivate := nil;
    MainForms[0].TabSheet2.OnExit := nil;
    MainForms[0].Show;
    Application.ProcessMessages;
    MainForms[0].PageControl1.ActivePage := MainForms[0].TabSheet1;
    Application.ProcessMessages;
    AssertTrue('The selection frame must fit the visible tab.',
      Frame.Width <= MainForms[0].TabSheet1.ClientWidth);
    AssertTrue('The tab must fit the page control.',
      MainForms[0].TabSheet1.ClientWidth <= MainForms[0].PageControl1.ClientWidth);
    AssertTrue('The shown grid must fit the selection frame horizontally.',
      Frame.dbgPersonen.Left + Frame.dbgPersonen.Width <= Frame.ClientWidth);
    AssertTrue('The shown grid must fit the selection frame vertically.',
      Frame.dbgPersonen.Top + Frame.dbgPersonen.Height <= Frame.ClientHeight);
    Frame.Align := alNone;
    Frame.SetBounds(0, 0, 1100, 800);
    Frame.Realign;
    Application.ProcessMessages;
    GridWidth := Frame.dbgPersonen.Width;
    GridHeight := Frame.dbgPersonen.Height;
    FontHeight := Frame.dbgPersonen.Font.Height;
    SelectedNumber := Sources[0].DataSet.FieldByName('Nummer').AsInteger;
    Frame.SetBounds(0, 0, 800, 600);
    Frame.Realign;
    Application.ProcessMessages;
    AssertEquals('The grid follows the narrower selection frame.',
      GridWidth - 300, Frame.dbgPersonen.Width);
    AssertEquals('The grid follows the shorter selection frame.',
      GridHeight - 200, Frame.dbgPersonen.Height);
    AssertTrue('The grid remains within the narrower selection frame.',
      Frame.dbgPersonen.Left + Frame.dbgPersonen.Width <= Frame.ClientWidth);
    AssertTrue('The grid remains within the shorter selection frame.',
      Frame.dbgPersonen.Top + Frame.dbgPersonen.Height <= Frame.ClientHeight);
    AssertEquals('Resizing the selection frame does not shrink the grid font.',
      FontHeight, Frame.dbgPersonen.Font.Height);
    AssertEquals('Resizing does not change the selected person.',
      SelectedNumber, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    CheckSearchLayout;
    Frame.SetBounds(0, 0, 1100, 800);
    Frame.Realign;
    Application.ProcessMessages;
    AssertEquals('The grid grows back when the frame widens.',
      GridWidth, Frame.dbgPersonen.Width);
    AssertEquals('The grid grows back when the frame becomes taller.',
      GridHeight, Frame.dbgPersonen.Height);
    Frame.Align := alClient;
    MainForms[0].Hide;
  end;

begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-number-search-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  for I := 0 to 2 do
  begin
    Directories[I] := IncludeTrailingPathDelimiter(Root) + IntToStr(I);
    AssertTrue(CreateDir(Directories[I]));
    Files[I * 2] := IncludeTrailingPathDelimiter(Directories[I]) + 'AWD.DB';
    Files[I * 2 + 1] := IncludeTrailingPathDelimiter(Directories[I]) + 'MRG.DB';
    Modules[I] := nil;
    MainForms[I] := nil;
  end;
  WriteSyntheticSwitchTable(Files[0], 'Alpha', 'Anna', 'Anton');
  WriteSyntheticSwitchTable(Files[2], 'M' + #$81 + 'ller', 'Berta', 'Bernd',
    10, 'intl850');
  WriteSyntheticPreviewTable(Files[4], '', '', '', 'DBWINUS0', '', '', True);
  for I := 0 to 2 do WriteSyntheticMarriageTable(Files[I * 2 + 1]);
  After := TMemoryStream.Create;
  Observer := TFailOnceOnScroll.Create;
  for I := Low(Before) to High(Before) do
  begin
    Before[I] := TMemoryStream.Create;
    Before[I].LoadFromFile(Files[I]);
  end;
  try
    Application.Initialize;
    for I := 0 to 2 do
    begin
      Modules[I] := TDataModule2.PrepareConfiguredTenant(nil, Directories[I]);
      MainForms[I] := TForm1.Create(nil);
      Sources[I] := Modules[I].OpenConfiguredPersonSelection;
      MainForms[I].AuswahlFrame.BindReadOnlySelection(Sources[I]);
      MainForms[I].DetailsFrame.BindReadOnlySelection(Sources[I]);
      MainForms[I].AuswahlFrame.BindPersonNumberSearch(Modules[I]);
      if I = 0 then
        MainForms[I].BearbeitenFrame.BindReadOnlyChildren(Sources[I], Modules[I]);
    end;
    Details := MainForms[0].DetailsFrame.
      FindComponent('ReadOnlyPersonDetails') as TMemo;
    PersonContext := MainForms[0].BearbeitenFrame.
      FindComponent('ReadOnlyPersonContext') as TMemo;
    AssertEquals('', (MainForms[0].AuswahlFrame.
      FindComponent('PersonNumberEdit') as TEdit).Text);
    AssertEquals('', (MainForms[0].AuswahlFrame.
      FindComponent('PersonSurnameEdit') as TEdit).Text);
    AssertEquals('', (MainForms[0].AuswahlFrame.
      FindComponent('PersonGivenNamesEdit') as TEdit).Text);
    AssertEquals('', Status(0));
    CheckSearchLayout;
    MainForms[0].AuswahlFrame.SelectionTabShow(nil);
    with MainForms[0].AuswahlFrame.dbgPersonen do
    begin
      AssertTrue('The birth year column must fit four digits.',
        Columns[3].Width >= Canvas.TextWidth('0000') + 16);
      AssertTrue('The number column must fit a full positive integer.',
        Columns[0].Width >= Canvas.TextWidth('2147483647') + 16);
    end;
    AssertTrue(Pos('Vornamen: Anna', Details.Text) > 0);
    Search(0, ' 0020 ');
    AssertEquals('Person ausgewählt.', Status(0));
    AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Pos('Vornamen: Anton', Details.Text) > 0);
    AssertTrue(Pos('Nummer: 20', PersonContext.Text) > 0);
    CheckResizedSelection;

    SearchName(0, '  aLP ', ' aN ');
    AssertEquals('Passende Person ausgewählt.', NameStatus(0));
    AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Pos('Vornamen: Anna', Details.Text) > 0);
    AssertTrue(Pos('Nummer: 10', PersonContext.Text) > 0);
    SearchName(0, 'alp', 'an', True);
    AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Pos('Vornamen: Anton', Details.Text) > 0);
    SearchName(0, 'alp', 'an', True);
    AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    SearchName(0, '', 'ANT');
    AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    SearchName(0, 'alpha', '');
    AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    SearchName(0, 'absent', '');
    AssertEquals('Kein passender Name gefunden.', NameStatus(0));
    AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    SearchName(0, ' ', ' ');
    AssertEquals('Bitte einen gültigen Namen eingeben.', NameStatus(0));
    AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals(Ord(cnsInvalid), Ord(Modules[0].SelectConfiguredPersonName(
      Sources[0], #$FF, '', False)));
    Sources[0].AutoEdit := True;
    SearchName(0, 'alpha', '');
    AssertEquals('Personenauswahl ist nicht verfügbar.', NameStatus(0));
    AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    Sources[0].AutoEdit := False;
    SearchName(1, 'MÜL', 'ber');
    AssertEquals('Passende Person ausgewählt.', NameStatus(1));
    AssertEquals('Berta', Sources[1].DataSet.FieldByName('Vornamen').AsString);
    SearchName(1, 'mül', 'ber', True);
    AssertEquals('Bernd', Sources[1].DataSet.FieldByName('Vornamen').AsString);
    AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    SearchName(2, 'x', '');
    AssertEquals('Kein passender Name gefunden.', NameStatus(2));
    AssertTrue(Sources[2].DataSet.IsEmpty);
    Sources[0].DataSet.AfterScroll := @Observer.AfterScroll;
    Observer.Fired := False;
    Observer.Armed := True;
    SearchName(0, 'alpha', 'ant');
    Sources[0].DataSet.AfterScroll := nil;
    AssertTrue(Observer.Fired);
    AssertEquals('Namenssuche fehlgeschlagen.', NameStatus(0));
    AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Pos('Vornamen: Anna', Details.Text) > 0);
    (MainForms[0].AuswahlFrame.FindComponent('PersonGivenNamesEdit') as TEdit).
      Text := 'ant';
    Key := VK_RETURN;
    with MainForms[0].AuswahlFrame.FindComponent('PersonGivenNamesEdit') as TEdit do
      OnKeyDown(Self, Key, []);
    AssertEquals(0, Key);
    AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals('Anton', Sources[0].DataSet.FieldByName('Vornamen').AsString);

    Search(0, '999');
    AssertEquals('Personennummer nicht gefunden.', Status(0));
    CheckSearchLayout;
    AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Pos('Vornamen: Anton', Details.Text) > 0);
    for I := 0 to 5 do
    begin
      case I of
        0: Search(0, '');
        1: Search(0, '0');
        2: Search(0, '-1');
        3: Search(0, '+10');
        4: Search(0, '12x');
        5: Search(0, '2147483648');
      end;
      AssertEquals('Bitte eine positive Personennummer eingeben.', Status(0));
      AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
      AssertTrue(Pos('Vornamen: Anton', Details.Text) > 0);
    end;

    Sources[0].DataSet.AfterScroll := @Observer.AfterScroll;
    Observer.Fired := False;
    Observer.Armed := True;
    Search(0, '10');
    Sources[0].DataSet.AfterScroll := nil;
    AssertTrue('The scan must reach the injected failure.', Observer.Fired);
    AssertEquals('Personensuche fehlgeschlagen.', Status(0));
    AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Pos('Vornamen: Anton', Details.Text) > 0);

    (MainForms[0].AuswahlFrame.FindComponent('PersonNumberEdit') as TEdit).
      Text := '10';
    Key := VK_RETURN;
    with MainForms[0].AuswahlFrame.FindComponent('PersonNumberEdit') as TEdit do
      OnKeyDown(Self, Key, []);
    AssertEquals(0, Key);
    AssertEquals('Person ausgewählt.', Status(0));
    AssertTrue(Pos('Vornamen: Anna', Details.Text) > 0);
    Search(0, '10');
    AssertEquals('Person ausgewählt.', Status(0));
    AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Pos('Vornamen: Anna', Details.Text) > 0);

    Sources[1].DataSet.Next;
    AssertEquals('Bernd', Sources[1].DataSet.FieldByName('Vornamen').AsString);
    Search(1, '10');
    AssertEquals('Personennummer ist mehrfach vorhanden.', Status(1));
    AssertEquals('Bernd', Sources[1].DataSet.FieldByName('Vornamen').AsString);
    AssertTrue(Pos('Vornamen: Bernd',
      (MainForms[1].DetailsFrame.FindComponent('ReadOnlyPersonDetails') as TMemo).Text) > 0);
    Search(2, '10');
    AssertEquals('Personennummer nicht gefunden.', Status(2));
    AssertTrue(Sources[2].DataSet.IsEmpty);

    OriginalDataSet := Sources[0].DataSet;
    Sources[0].DataSet := Sources[1].DataSet;
    SearchName(0, 'mül', '');
    AssertEquals('Personenauswahl ist nicht verfügbar.', NameStatus(0));
    Search(0, '10');
    AssertEquals('Personenauswahl ist nicht verfügbar.', Status(0));
    AssertEquals('Bernd', Sources[0].DataSet.FieldByName('Vornamen').AsString);
    Sources[0].DataSet := OriginalDataSet;
    Modules[0].CloseDataAccess;
    SearchName(0, 'alpha', '');
    AssertEquals('Personenauswahl ist nicht verfügbar.', NameStatus(0));
    Search(0, '10');
    AssertEquals('Personenauswahl ist nicht verfügbar.', Status(0));
    AssertTrue(Pos('Keine Person ausgewählt.', Details.Text) > 0);
    FreeAndNil(Modules[0]);
    SearchName(0, 'alpha', '');
    AssertEquals('Personenauswahl ist nicht verfügbar.', NameStatus(0));
    Search(0, '10');
    AssertEquals('Personenauswahl ist nicht verfügbar.', Status(0));
    AssertEquals('Bernd', Sources[1].DataSet.FieldByName('Vornamen').AsString);
    FreeAndNil(MainForms[1]);
    AssertTrue(Sources[1].DataSet.Active);
  finally
    for I := 0 to 2 do
    begin
      MainForms[I].Free;
      Modules[I].Free;
    end;
    try
      for I := Low(Files) to High(Files) do
      begin
        After.Clear;
        After.LoadFromFile(Files[I]);
        AssertEquals(Before[I].Size, After.Size);
        AssertTrue(CompareMem(Before[I].Memory, After.Memory, Before[I].Size));
      end;
      for I := 0 to 2 do
      begin
        Count := 0;
        if FindFirst(IncludeTrailingPathDelimiter(Directories[I]) + '*',
          faAnyFile, Entry) = 0 then
        try
          repeat
            if (Entry.Name <> '.') and (Entry.Name <> '..') then Inc(Count);
          until FindNext(Entry) <> 0;
        finally
          FindClose(Entry);
        end;
        AssertEquals(2, Count);
      end;
    finally
      for I := Low(Before) to High(Before) do Before[I].Free;
      After.Free;
      Observer.Free;
      for I := Low(Files) to High(Files) do DeleteFile(Files[I]);
      for I := 0 to 2 do RemoveDir(Directories[I]);
      RemoveDir(Root);
    end;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredChildrenListPreservesSelection;
var
  Id: TGUID;
  Root: string;
  Directories: array[0..4] of string;
  Files: array[0..9] of string;
  Before: array[0..9] of TMemoryStream;
  Modules: array[0..4] of TDataModule2;
  Forms: array[0..4] of TForm1;
  Sources: array[0..4] of TDataSource;
  FailureModule: TParentDisplayFailModule;
  OriginalData: TDataSet;
  After: TMemoryStream;
  Edit: TFileStream;
  Grid: TStringGrid;
  Entry: TSearchRec;
  Details, Context, OtherContext: TMemo;
  Observer: TFailOnceOnScroll;
  Key: Word;
  R: TRect;
  Col, Row: Integer;
  SavedFile, ReplacementFile: string;
  Replacement: TFileStream;
  OriginalMoved, ReplacementMoved, ReplacementRestored, OriginalRestored: Boolean;
  FatherField, MotherField: TConfiguredChildFieldStatus;
  Children: TConfiguredChildren;
  ChildStatus: TConfiguredChildrenStatus;
  Ambiguous: Boolean;
  I, Count, ComponentsBefore: Integer;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-children-configured-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  for I := 0 to 4 do
  begin
    Directories[I] := IncludeTrailingPathDelimiter(Root) + IntToStr(I);
    AssertTrue(CreateDir(Directories[I]));
    Files[2 * I] := IncludeTrailingPathDelimiter(Directories[I]) + 'AWD.DB';
    Files[2 * I + 1] := IncludeTrailingPathDelimiter(Directories[I]) + 'MRG.DB';
    Modules[I] := nil;
    Forms[I] := nil;
  end;
  WriteSyntheticParentTable(Files[0], False, False, False, True);
  Edit := TFileStream.Create(Files[0], fmOpenReadWrite);
  try
    Edit.Position := $800 + 6 + 3 * 52 + 8;
    Edit.WriteByte($80);
    Edit.WriteByte(0);
    Edit.WriteByte(0);
    Edit.WriteByte(20);
  finally
    Edit.Free;
  end;
  WriteSyntheticParentTable(Files[2], False, True, False, True);
  WriteSyntheticPreviewTable(Files[4]);
  WriteSyntheticPreviewTable(Files[6], '', '', '', 'DBWINUS0', '', '', True);
  WriteSyntheticParentTable(Files[8], False, False, False, True, False, True);
  for I := 0 to 4 do WriteSyntheticMarriageTable(Files[2 * I + 1]);
  After := TMemoryStream.Create;
  Observer := TFailOnceOnScroll.Create;
  for I := Low(Before) to High(Before) do
  begin
    Before[I] := TMemoryStream.Create;
    Before[I].LoadFromFile(Files[I]);
  end;
  try
    Application.Initialize;
    for I := 0 to 4 do
    begin
      if I = 0 then
      begin
        FailureModule := TParentDisplayFailModule.Create(nil);
        Modules[I] := FailureModule;
        FailureModule.InitializeDataAccess(Directories[I]);
      end
      else Modules[I] := TDataModule2.PrepareConfiguredTenant(nil, Directories[I]);
      Sources[I] := Modules[I].OpenConfiguredPersonSelection;
      Forms[I] := TForm1.Create(nil);
      Forms[I].BearbeitenFrame.BindReadOnlyChildren(Sources[I], Modules[I]);
      if I = 0 then
      begin
        Forms[I].DetailsFrame.BindReadOnlySelection(Sources[I]);
        Forms[I].GeschwisterFrame.BindReadOnlySelection(Sources[I], Modules[I]);
        BindRelationshipsFrame(Forms[I].EheFrame, Sources[I],
          Modules[I]);
      end;
    end;
    Grid := Forms[0].BearbeitenFrame.grdKinder;
    Context := Forms[0].BearbeitenFrame.FindComponent('ReadOnlyPersonContext') as TMemo;
    OtherContext := Forms[1].BearbeitenFrame.FindComponent('ReadOnlyPersonContext') as TMemo;
    AssertNotNull(Context);
    AssertTrue(Context.ReadOnly);
    AssertTrue(Pos('Nummer: 10', Context.Text) > 0);
    AssertTrue(Pos('Name: Alpha', Context.Text) > 0);
    AssertTrue(Pos('Vornamen: Anna', Context.Text) > 0);
    AssertTrue(Pos('Nummer: 10', OtherContext.Text) > 0);
    AssertTrue(Pos('Keine Person ausgewählt.',
      (Forms[3].BearbeitenFrame.FindComponent('ReadOnlyPersonContext') as TMemo).Text) > 0);
    AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals(2, Grid.RowCount);
    AssertEquals('', Grid.Cells[0, 1]);
    AssertTrue(Pos('Kinder (unvollständig): 0', Forms[0].BearbeitenFrame.lblWert7.Caption) > 0);
    AssertFalse(goEditing in Grid.Options);
    AssertFalse(goRowMoving in Grid.Options);
    AssertFalse(Assigned(Grid.PopupMenu));
    AssertTrue(Assigned(Grid.OnDblClick));
    AssertTrue(Assigned(Grid.OnMouseDown));
    AssertTrue(Assigned(Grid.OnKeyDown));
    AssertTrue(Grid.TabStop);
    AssertEquals(Ord(cpnFound), Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 20)));
    AssertTrue(Pos('Nummer: 20', Context.Text) > 0);
    AssertTrue(Pos('Nummer: 10', OtherContext.Text) > 0);
    AssertEquals(4, Grid.RowCount);
    AssertEquals('10', Grid.Cells[0, 1]);
    AssertEquals('Alpha Anna', Grid.Cells[1, 1]);
    AssertEquals('Vater', Grid.Cells[2, 1]);
    AssertEquals('40', Grid.Cells[0, 2]);
    AssertEquals('Vater und Mutter', Grid.Cells[2, 2]);
    AssertEquals('50', Grid.Cells[0, 3]);
    AssertEquals('Alpha Väterkind', Grid.Cells[1, 3]);
    AssertTrue(Pos('Mehrdeutige ausgelassen', Forms[0].BearbeitenFrame.lblWert7.Caption) > 0);
    AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    ChildStatus := Modules[0].GetConfiguredChildren(Sources[0], FatherField,
      MotherField, Children, Ambiguous);
    AssertEquals(Ord(ccsAvailable), Ord(ChildStatus));
    AssertEquals(Ord(ccfAvailable), Ord(FatherField));
    AssertEquals(Ord(ccfAvailable), Ord(MotherField));
    AssertTrue(Ambiguous);
    AssertEquals(3, Length(Children));
    AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    Details := Forms[0].DetailsFrame.FindComponent('ReadOnlyPersonDetails') as TMemo;
    Forms[0].OnActivate := nil;
    Forms[0].TabSheet2.OnExit := nil;
    Forms[0].Show;
    Forms[0].PageControl1.ActivePage := Forms[0].TabSheet2;
    Application.ProcessMessages;
    Grid.Row := 1;
    R := Grid.CellRect(0, 0);
    Grid.OnMouseDown(Grid, mbLeft, [], (R.Left + R.Right) div 2,
      (R.Top + R.Bottom) div 2);
    Grid.OnDblClick(Grid);
    AssertEquals('Header must not activate a row.', 20,
      Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    Grid.MouseToCell(2, Grid.ClientHeight - 2, Col, Row);
    AssertTrue('The test point must be outside the populated rows.',
      (Col < 0) or (Row < 1) or (Row > 3) or
      not PtInRect(Grid.CellRect(Col, Row), Point(2, Grid.ClientHeight - 2)));
    Grid.OnMouseDown(Grid, mbLeft, [], 2, Grid.ClientHeight - 2);
    Grid.OnDblClick(Grid);
    AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    R := Grid.CellRect(0, 1);
    Grid.OnMouseDown(Grid, mbLeft, [], (R.Left + R.Right) div 2,
      (R.Top + R.Bottom) div 2);
    Forms[0].BearbeitenFrame.TabSheet2Enter(nil);
    Grid.OnDblClick(Grid);
    AssertEquals('Refresh invalidates the pending click.', 20,
      Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    R := Grid.CellRect(0, 1);
    Grid.OnMouseDown(Grid, mbLeft, [], (R.Left + R.Right) div 2,
      (R.Top + R.Bottom) div 2);
    Grid.OnDblClick(Grid);
    AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Pos('Nummer: 10', Context.Text) > 0);
    AssertTrue(Pos('Nummer: 10', Details.Text) > 0);
    AssertEquals('', Grid.Cells[0, 1]);
    AssertEquals(10, Sources[1].DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals(Ord(cpnFound), Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 20)));
    Grid.Row := 2;
    Grid.Cells[0, 2] := '10';
    Key := VK_RETURN;
    Grid.OnKeyDown(Grid, Key, []);
    AssertEquals(0, Key);
    AssertEquals('Cell text is not the navigation identity.', 40,
      Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Pos('Nummer: 40', Context.Text) > 0);
    AssertEquals(0, Pos('Nummer: 10', Context.Text));
    AssertEquals(Ord(cpnFound), Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 50)));
    AssertTrue(Pos('Vornamen: Väterkind', Context.Text) > 0);
    AssertEquals(Ord(cpnFound), Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 40)));
    AssertTrue(Pos('Nummer: 40', Details.Text) > 0);
    AssertEquals('10', Forms[0].GeschwisterFrame.grdGeschwister.Cells[0, 1]);
    AssertTrue(Pos('Keine Partnerschaften ermittelt',
      Forms[0].EheFrame.lblWert67.Hint) > 0);
    AssertEquals(Ord(cpnFound), Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 20)));
    Grid.Row := 1;
    Key := VK_RETURN;
    Grid.OnKeyDown(Grid, Key, [ssShift]);
    AssertEquals(VK_RETURN, Key);
    AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    Sources[0].DataSet.AfterScroll := @Observer.AfterScroll;
    Observer.Armed := True;
    Key := VK_RETURN;
    Grid.OnKeyDown(Grid, Key, []);
    Sources[0].DataSet.AfterScroll := nil;
    AssertTrue(Observer.Fired);
    AssertEquals('Kindernavigation fehlgeschlagen.', Forms[0].BearbeitenFrame.lblWert7.Caption);
    AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Pos('Nummer: 20', Details.Text) > 0);
    Sources[0].DataSet.DisableControls;
    try
      Sources[0].DataSet.Filter := 'Nummer <> 10';
      Sources[0].DataSet.Filtered := True;
      Key := VK_RETURN;
      Grid.OnKeyDown(Grid, Key, []);
      AssertEquals('Kindperson nicht gefunden.', Forms[0].BearbeitenFrame.lblWert7.Caption);
      AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    finally
      Sources[0].DataSet.Filtered := False;
      Sources[0].DataSet.Filter := '';
      Sources[0].DataSet.EnableControls;
    end;
    SavedFile := IncludeTrailingPathDelimiter(Root) + 'saved.db';
    ReplacementFile := IncludeTrailingPathDelimiter(Root) + 'replacement.db';
    Before[0].SaveToFile(ReplacementFile);
    Replacement := TFileStream.Create(ReplacementFile, fmOpenReadWrite);
    try
      Replacement.Position := $800 + 6 + 7 * 52;
      Replacement.WriteByte($80);
      Replacement.WriteByte(0);
      Replacement.WriteByte(0);
      Replacement.WriteByte(80);
    finally
      Replacement.Free;
    end;
    OriginalMoved := False;
    ReplacementMoved := False;
    try
      OriginalMoved := RenameFile(Files[0], SavedFile);
      AssertTrue('Move synthetic selection table aside.', OriginalMoved);
      ReplacementMoved := RenameFile(ReplacementFile, Files[0]);
      AssertTrue('Install synthetic lookup table.', ReplacementMoved);
      Forms[0].BearbeitenFrame.TabSheet2Enter(nil);
      AssertEquals('70', Grid.Cells[0, 4]);
      Grid.Row := 4;
      Key := VK_RETURN;
      Grid.OnKeyDown(Grid, Key, []);
      AssertEquals('Personennummer ist mehrfach vorhanden.', Forms[0].BearbeitenFrame.lblWert7.Caption);
      AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    finally
      ReplacementRestored := not ReplacementMoved;
      if ReplacementMoved then
        ReplacementRestored := RenameFile(Files[0], ReplacementFile);
      OriginalRestored := not OriginalMoved;
      if OriginalMoved then
        OriginalRestored := RenameFile(SavedFile, Files[0]);
      if ReplacementRestored and FileExists(ReplacementFile) then
        AssertTrue('Remove synthetic replacement.', DeleteFile(ReplacementFile));
      AssertTrue('Remove synthetic lookup table.', ReplacementRestored);
      AssertTrue('Restore synthetic selection table.', OriginalRestored);
    end;
    Forms[0].BearbeitenFrame.TabSheet2Enter(nil);
    Grid.Row := 1;
    Sources[0].AutoEdit := True;
    Key := VK_RETURN;
    Grid.OnKeyDown(Grid, Key, []);
    AssertEquals('Kinder: Personenauswahl nicht verfügbar.', Forms[0].BearbeitenFrame.lblWert7.Caption);
    AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    Sources[0].AutoEdit := False;
    Key := VK_RETURN;
    Forms[3].BearbeitenFrame.grdKinder.OnKeyDown(
      Forms[3].BearbeitenFrame.grdKinder, Key, []);
    AssertEquals(0, Key);
    AssertTrue(Sources[3].DataSet.IsEmpty);
    AssertEquals('Keine Kinderzeile ausgewählt.', Forms[3].BearbeitenFrame.lblWert7.Caption);
    Forms[3].BearbeitenFrame.TabSheet2Enter(nil);
    Forms[0].Hide;
    AssertEquals(Ord(cpnFound), Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 30)));
    AssertEquals(3, Grid.RowCount);
    AssertEquals('10', Grid.Cells[0, 1]);
    AssertEquals('Mutter', Grid.Cells[2, 1]);
    AssertEquals('60', Grid.Cells[0, 2]);
    AssertEquals(Ord(cpnFound), Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 60)));
    AssertEquals(2, Grid.RowCount);
    AssertEquals('', Grid.Cells[0, 1]);
    Sources[0].DataSet.Last;
    AssertEquals('Kinder: Personennummer mehrdeutig.', Forms[0].BearbeitenFrame.lblWert7.Caption);
    AssertEquals('', Grid.Cells[0, 1]);
    AssertEquals(Ord(cpnFound), Ord(Modules[1].SelectConfiguredPersonNumber(Sources[1], 30)));
    AssertTrue(Pos('Vater ungültig', Forms[1].BearbeitenFrame.lblWert7.Caption) > 0);
    AssertEquals('10', Forms[1].BearbeitenFrame.grdKinder.Cells[0, 1]);
    AssertEquals('Mutter', Forms[1].BearbeitenFrame.grdKinder.Cells[2, 1]);
    AssertTrue(Pos('Vater fehlt', Forms[2].BearbeitenFrame.lblWert7.Caption) > 0);
    AssertTrue(Pos('Mutter fehlt', Forms[2].BearbeitenFrame.lblWert7.Caption) > 0);
    AssertEquals('Kinder: Keine Person ausgewählt.', Forms[3].BearbeitenFrame.lblWert7.Caption);
    AssertEquals(Ord(cpnFound), Ord(Modules[4].SelectConfiguredPersonNumber(Sources[4], 30)));
    AssertTrue(Pos('Vater fehlt', Forms[4].BearbeitenFrame.lblWert7.Caption) > 0);
    AssertEquals('10', Forms[4].BearbeitenFrame.grdKinder.Cells[0, 1]);
    AssertEquals('Mutter', Forms[4].BearbeitenFrame.grdKinder.Cells[2, 1]);
    AssertEquals(Ord(cpnFound), Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 20)));
    AssertEquals('10', Grid.Cells[0, 1]);
    ComponentsBefore := FailureModule.ComponentCount;
    FailureModule.Fired := False;
    FailureModule.Armed := True;
    Forms[0].BearbeitenFrame.TabSheet2Enter(nil);
    FailureModule.Armed := False;
    AssertTrue(FailureModule.Fired);
    AssertEquals(ComponentsBefore, FailureModule.ComponentCount);
    AssertEquals('Kinderanzeige fehlgeschlagen.', Forms[0].BearbeitenFrame.lblWert7.Caption);
    AssertEquals('', Grid.Cells[0, 1]);
    AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    Forms[0].BearbeitenFrame.TabSheet2Enter(nil);
    AssertEquals(Ord(cpnFound), Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 20)));
    Sources[0].AutoEdit := True;
    Forms[0].BearbeitenFrame.TabSheet2Enter(nil);
    AssertEquals('Kinder: Personenauswahl nicht verfügbar.', Forms[0].BearbeitenFrame.lblWert7.Caption);
    AssertEquals('', Grid.Cells[0, 1]);
    Sources[0].AutoEdit := False;
    Forms[0].BearbeitenFrame.TabSheet2Enter(nil);
    OriginalData := Sources[0].DataSet;
    Sources[0].DataSet := Sources[1].DataSet;
    AssertEquals('Kinder: Personenauswahl nicht verfügbar.', Forms[0].BearbeitenFrame.lblWert7.Caption);
    AssertEquals('Personenauswahl nicht verfügbar.', Context.Text);
    AssertEquals('', Grid.Cells[0, 1]);
    Key := VK_RETURN;
    Grid.OnKeyDown(Grid, Key, []);
    AssertEquals(30, Sources[1].DataSet.FieldByName('Nummer').AsInteger);
    Sources[0].DataSet := OriginalData;
    AssertEquals('10', Grid.Cells[0, 1]);
    AssertTrue(Pos('Nummer: 20', Context.Text) > 0);
    FreeAndNil(Modules[0]);
    AssertEquals('Kinder: Personenauswahl nicht verfügbar.', Forms[0].BearbeitenFrame.lblWert7.Caption);
    AssertEquals('', Grid.Cells[0, 1]);
    AssertEquals('Personenauswahl nicht verfügbar.', Context.Text);
    Key := VK_RETURN;
    Grid.OnKeyDown(Grid, Key, []);
    AssertEquals('Kinder: Personenauswahl nicht verfügbar.', Forms[0].BearbeitenFrame.lblWert7.Caption);
    AssertTrue(Sources[1].DataSet.Active);
    Modules[1].CloseDataAccess;
    AssertEquals('Kinder: Personenauswahl nicht verfügbar.', Forms[1].BearbeitenFrame.lblWert7.Caption);
    AssertEquals('', Forms[1].BearbeitenFrame.grdKinder.Cells[0, 1]);
  finally
    for I := 0 to 4 do
    begin
      Forms[I].Free;
      Modules[I].Free;
    end;
    try
      for I := Low(Files) to High(Files) do
      begin
        After.Clear;
        After.LoadFromFile(Files[I]);
        AssertEquals(Before[I].Size, After.Size);
        AssertTrue(CompareMem(Before[I].Memory, After.Memory, Before[I].Size));
      end;
      for I := 0 to 4 do
      begin
        Count := 0;
        if FindFirst(IncludeTrailingPathDelimiter(Directories[I]) + '*',
          faAnyFile, Entry) = 0 then
        try
          repeat
            if (Entry.Name <> '.') and (Entry.Name <> '..') then Inc(Count);
          until FindNext(Entry) <> 0;
        finally
          FindClose(Entry);
        end;
        AssertEquals(2, Count);
      end;
    finally
      for I := Low(Before) to High(Before) do Before[I].Free;
      Observer.Free;
      After.Free;
      for I := Low(Files) to High(Files) do DeleteFile(Files[I]);
      for I := 0 to 4 do RemoveDir(Directories[I]);
      RemoveDir(Root);
    end;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredPersonAddressTracksSelection;
var
  Id: TGUID;
  Root: string;
  Dirs: array[0..2] of string;
  Files: array[0..5] of string;
  Before: array[0..5] of TMemoryStream;
  Modules: array[0..2] of TDataModule2;
  Forms: array[0..2] of TForm1;
  Sources: array[0..2] of TDataSource;
  Views: array[0..2] of TMemo;
  OriginalData: TDataSet;
  After: TMemoryStream;
  Entry: TSearchRec;
  I, Count: Integer;
  Rejected: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-address-configured-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  for I := 0 to 2 do
  begin
    Dirs[I] := IncludeTrailingPathDelimiter(Root) + IntToStr(I);
    AssertTrue(CreateDir(Dirs[I]));
    Files[I * 2] := IncludeTrailingPathDelimiter(Dirs[I]) + 'AWD.DB';
    Files[I * 2 + 1] := IncludeTrailingPathDelimiter(Dirs[I]) + 'MRG.DB';
    Modules[I] := nil;
    Forms[I] := nil;
  end;
  WriteSyntheticAddressTable(Files[0], 'Adresse A');
  WriteSyntheticAddressTable(Files[2], 'Adresse B');
  WriteSyntheticPreviewTable(Files[4], '', '', '', 'DBWINUS0', '', '', True);
  WriteSyntheticMarriageTable(Files[1]);
  WriteSyntheticMarriageTable(Files[3]);
  WriteSyntheticMarriageTable(Files[5]);
  After := TMemoryStream.Create;
  for I := 0 to 5 do
  begin
    Before[I] := TMemoryStream.Create;
    Before[I].LoadFromFile(Files[I]);
  end;
  try
    Application.Initialize;
    for I := 0 to 2 do
    begin
      Modules[I] := TDataModule2.PrepareConfiguredTenant(nil, Dirs[I]);
      Sources[I] := Modules[I].OpenConfiguredPersonSelection;
      Forms[I] := TForm1.Create(nil);
      Forms[I].AddressFrame.BindReadOnlySelection(Sources[I], Modules[I]);
      Views[I] := Forms[I].AddressFrame.FindComponent('ReadOnlyPersonAddress') as TMemo;
      AssertNotNull(Views[I]);
    end;
    AssertTrue(Pos('Adresse von: ALPHA Anna (nur Lesen)', Views[0].Text) > 0);
    AssertTrue(Pos('Anschrift 1: Adresse A', Views[0].Text) > 0);
    AssertTrue(Pos('Ort: Köln', Views[0].Text) > 0);
    AssertTrue(Pos('PLZ: 12345', Views[0].Text) > 0);
    AssertTrue(Pos('Telefon: (Feldtyp nicht unterstützt)', Views[0].Text) > 0);
    AssertTrue(Pos('Web-Adresse: (Feld nicht verfügbar)', Views[0].Text) > 0);
    AssertTrue(Pos('Email: test@example.invalid', Views[0].Text) > 0);
    AssertTrue(Pos('Adresse B', Views[1].Text) > 0);
    AssertTrue(Pos('Keine Person ausgewählt', Views[2].Text) > 0);
    Rejected := False;
    try
      Forms[0].AddressFrame.BindReadOnlySelection(Sources[1], Modules[0]);
    except
      on E: EInvalidOperation do Rejected := True;
    end;
    AssertTrue(Rejected);
    AssertTrue(Pos('Adresse A', Views[0].Text) > 0);
    AssertEquals(Ord(cpnFound),
      Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 20)));
    AssertTrue(Pos('Anschrift 1: (nicht eingetragen)', Views[0].Text) > 0);
    AssertTrue(Pos('Adresse A', Views[0].Text) = 0);
    AssertTrue(Pos('Adresse B', Views[1].Text) > 0);
    AssertEquals(Ord(cpnFound),
      Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 10)));
    OriginalData := Sources[0].DataSet;
    Sources[0].DataSet := Sources[1].DataSet;
    AssertTrue(Pos('nicht verfügbar', Views[0].Text) > 0);
    AssertTrue(Pos('Adresse A', Views[0].Text) = 0);
    Sources[0].DataSet := OriginalData;
    AssertTrue(Pos('Adresse A', Views[0].Text) > 0);
    FreeAndNil(Modules[0]);
    AssertTrue(Pos('nicht verfügbar', Views[0].Text) > 0);
    Modules[1].CloseDataAccess;
    AssertTrue(Pos('nicht verfügbar', Views[1].Text) > 0);
    AssertTrue(Pos('Adresse B', Views[1].Text) = 0);
  finally
    for I := 0 to 2 do
    begin
      Forms[I].Free;
      Modules[I].Free;
    end;
    try
      for I := 0 to 5 do
      begin
        After.Clear;
        After.LoadFromFile(Files[I]);
        AssertEquals(Before[I].Size, After.Size);
        AssertTrue(CompareMem(Before[I].Memory, After.Memory, Before[I].Size));
      end;
      for I := 0 to 2 do
      begin
        Count := 0;
        if FindFirst(IncludeTrailingPathDelimiter(Dirs[I]) + '*',
          faAnyFile, Entry) = 0 then
        try
          repeat
            if (Entry.Name <> '.') and (Entry.Name <> '..') then Inc(Count);
          until FindNext(Entry) <> 0;
        finally
          FindClose(Entry);
        end;
        AssertEquals(2, Count);
      end;
    finally
      for I := 0 to 5 do Before[I].Free;
      After.Free;
      for I := 0 to 5 do DeleteFile(Files[I]);
      for I := 0 to 2 do RemoveDir(Dirs[I]);
      RemoveDir(Root);
    end;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredPersonTextTracksSelection;
var
  Id: TGUID;
  Root: string;
  Directories: array[0..4] of string;
  Files: array[0..12] of string;
  Before: array[0..12] of TMemoryStream;
  Modules: array[0..4] of TDataModule2;
  Forms: array[0..4] of TForm1;
  Sources: array[0..4] of TDataSource;
  Memos: array[0..4] of TMemo;
  OriginalData: TDataSet;
  After: TMemoryStream;
  Entry: TSearchRec;
  Edit: TFileStream;
  Rejected: Boolean;
  I, Count: Integer;

  function Status(Index: Integer): string;
  begin
    Result := (Forms[Index].PersonTextFrame.FindComponent(
      'ReadOnlyPersonTextStatus') as TLabel).Caption;
  end;

begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-text-configured-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  for I := 0 to 4 do
  begin
    Directories[I] := IncludeTrailingPathDelimiter(Root) + IntToStr(I);
    AssertTrue(CreateDir(Directories[I]));
    Modules[I] := nil;
    Forms[I] := nil;
  end;
  for I := 0 to 2 do
  begin
    Files[I * 3] := IncludeTrailingPathDelimiter(Directories[I]) + 'AWD.DB';
    Files[I * 3 + 1] := IncludeTrailingPathDelimiter(Directories[I]) + 'AWD.MB';
    Files[I * 3 + 2] := IncludeTrailingPathDelimiter(Directories[I]) + 'MRG.DB';
    if I = 2 then WriteSyntheticPersonMemoTable(Files[I * 3], $0D)
    else WriteSyntheticPersonMemoTable(Files[I * 3], $0C);
    WriteSyntheticMarriageTable(Files[I * 3 + 2]);
  end;
  Files[9] := IncludeTrailingPathDelimiter(Directories[3]) + 'AWD.DB';
  Files[10] := IncludeTrailingPathDelimiter(Directories[3]) + 'MRG.DB';
  Files[11] := IncludeTrailingPathDelimiter(Directories[4]) + 'AWD.DB';
  Files[12] := IncludeTrailingPathDelimiter(Directories[4]) + 'MRG.DB';
  WriteSyntheticPreviewTable(Files[9]);
  WriteSyntheticMarriageTable(Files[10]);
  WriteSyntheticPreviewTable(Files[11], '', '', '', 'DBWINUS0', '', '', True);
  WriteSyntheticMarriageTable(Files[12]);
  After := TMemoryStream.Create;
  for I := Low(Before) to High(Before) do
  begin
    Before[I] := TMemoryStream.Create;
    Before[I].LoadFromFile(Files[I]);
  end;
  try
    Application.Initialize;
    for I := 0 to 4 do
    begin
      Modules[I] := TDataModule2.PrepareConfiguredTenant(nil, Directories[I]);
      Sources[I] := Modules[I].OpenConfiguredPersonSelection;
      Forms[I] := TForm1.Create(nil);
      Forms[I].PersonTextFrame.BindReadOnlySelection(Sources[I], Modules[I]);
      Memos[I] := Forms[I].PersonTextFrame.FindComponent('ReadOnlyPersonText') as TMemo;
      AssertNotNull(Memos[I]);
      AssertTrue(Memos[I].ReadOnly);
    end;
    AssertEquals('Text zu:  Alpha Anna (nur Lesen)', Status(0));
    AssertTrue(Pos('Known synthetic sidecar text', Memos[0].Text) > 0);
    AssertEquals(0, Pos('!UID: synthetic', Memos[0].Text));
    AssertEquals(0, Pos('!UID: synthetic', Memos[1].Text));
    AssertTrue(Pos('¢', Memos[0].Text) > 0);
    AssertTrue(Pos('¢', Memos[1].Text) > 0);
    AssertEquals('Der Feldtyp von Kommentar wird nicht unterstützt.', Status(2));
    AssertEquals('', Memos[2].Text);
    AssertEquals('Das Feld Kommentar ist nicht verfügbar.', Status(3));
    AssertEquals('Keine Person ausgewählt.', Status(4));
    AssertEquals(Ord(cpnFound),
      Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 20)));
    AssertTrue(Pos('Kurz é', Memos[0].Text) > 0);
    AssertTrue(Pos('¢', Memos[1].Text) > 0);
    AssertEquals(Ord(cpnFound),
      Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 30)));
    AssertEquals('Kein Personentext eingetragen.', Status(0));
    AssertEquals('', Memos[0].Text);
    AssertEquals(Ord(cpnFound),
      Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 10)));
    OriginalData := Sources[0].DataSet;
    Sources[0].DataSet := Sources[1].DataSet;
    AssertEquals('Personentext nicht verfügbar.', Status(0));
    AssertEquals('', Memos[0].Text);
    Sources[0].DataSet := OriginalData;
    AssertTrue(Pos('¢', Memos[0].Text) > 0);
    FreeAndNil(Modules[0]);
    AssertEquals('Personentext nicht verfügbar.', Status(0));
    AssertEquals('', Memos[0].Text);
    Modules[1].CloseDataAccess;
    AssertEquals('Personentext nicht verfügbar.', Status(1));
    AssertEquals('', Memos[1].Text);
    Edit := TFileStream.Create(Files[4], fmOpenReadWrite);
    try
      Edit.Position := 4096;
      Edit.WriteByte($FF);
    finally
      Edit.Free;
    end;
    try
      Modules[1].InitializeDataAccess(Directories[1]);
      Rejected := False;
      try
        Modules[1].OpenConfiguredPersonSelection;
      except
        on E: EDBParadoxMemoUnsupported do Rejected := True;
      end;
      AssertTrue('A damaged synthetic memo must reject the selection.', Rejected);
      AssertEquals('Personentext nicht verfügbar.', Status(1));
      AssertEquals('', Memos[1].Text);
    finally
      Modules[1].CloseDataAccess;
      Before[4].SaveToFile(Files[4]);
    end;
  finally
    for I := 0 to 4 do
    begin
      Forms[I].Free;
      Modules[I].Free;
    end;
    try
      for I := Low(Files) to High(Files) do
      begin
        After.Clear;
        After.LoadFromFile(Files[I]);
        AssertEquals(Before[I].Size, After.Size);
        AssertTrue(CompareMem(Before[I].Memory, After.Memory, Before[I].Size));
      end;
      for I := 0 to 4 do
      begin
        Count := 0;
        if FindFirst(IncludeTrailingPathDelimiter(Directories[I]) + '*',
          faAnyFile, Entry) = 0 then
        try
          repeat
            if (Entry.Name <> '.') and (Entry.Name <> '..') then Inc(Count);
          until FindNext(Entry) <> 0;
        finally
          FindClose(Entry);
        end;
        if I < 3 then AssertEquals(3, Count) else AssertEquals(2, Count);
      end;
    finally
      for I := Low(Before) to High(Before) do Before[I].Free;
      After.Free;
      for I := Low(Files) to High(Files) do DeleteFile(Files[I]);
      for I := 0 to 4 do RemoveDir(Directories[I]);
      RemoveDir(Root);
    end;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredPersonContextFormatsFieldStates;
var
  Data: TBufDataset;
  Text: string;
begin
  Data := TAHW52BufDataset.Create(nil);
  try
    Data.FieldDefs.Add('Nummer', ftInteger);
    TFieldDef.Create(Data.FieldDefs, 'Name', ftString, 20, False, 2, 1252);
    Data.CreateDataset;
    AssertTrue(Pos('Keine Person ausgewählt.', FormatReadOnlyPersonContext(Data)) > 0);
    Data.Append;
    Data.FieldByName('Nummer').AsInteger := 7;
    Data.Post;
    Text := FormatReadOnlyPersonContext(Data);
    AssertTrue(Pos('Nummer: 7', Text) > 0);
    AssertTrue(Pos('Name: (nicht eingetragen)', Text) > 0);
    AssertTrue(Pos('Vornamen: (Feld nicht verfügbar)', Text) > 0);
    Data.Edit;
    Data.FieldByName('Name').AsString := 'Müller';
    Data.Post;
    Text := FormatReadOnlyPersonContext(Data);
    AssertTrue(Pos('Name: (Zeichenkodierung nicht unterstützt)', Text) > 0);
    Data.Close;
    AssertTrue(Pos('Keine Person ausgewählt.', FormatReadOnlyPersonContext(Data)) > 0);
  finally
    Data.Free;
  end;
  Data := TAHW52BufDataset.Create(nil);
  try
    Data.FieldDefs.Add('Nummer', ftString, 10);
    Data.FieldDefs.Add('Name', ftInteger);
    Data.FieldDefs.Add('Vornamen', ftString, 20);
    Data.CreateDataset;
    Data.Append;
    Data.FieldByName('Nummer').AsString := '7';
    Data.FieldByName('Name').AsInteger := 42;
    Data.FieldByName('Vornamen').AsString := 'Anna';
    Data.Post;
    Text := FormatReadOnlyPersonContext(Data);
    AssertTrue(Pos('Nummer: (Feldtyp nicht unterstützt)', Text) > 0);
    AssertTrue(Pos('Name: (Feldtyp nicht unterstützt)', Text) > 0);
    AssertTrue(Pos('Vornamen: Anna', Text) > 0);
  finally
    Data.Free;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredPartnershipListPreservesSelection;
var
  Id: TGUID;
  Root, DirectoryName, AWDFile, MRGFile: string;
  DataModule: TParentDisplayFailModule;
  PersonSource: TDataSource;
  MainForm: TForm1;
  Grid: TStringGrid;
  Stream: TFileStream;
  Data: TBytes;
  RecordSize, ComponentsBefore: Integer;
  OriginalSettings: TFormatSettings;
  Details: TDataSet;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-partnership-details-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  DirectoryName := IncludeTrailingPathDelimiter(Root) + 'tenant';
  AssertTrue(CreateDir(DirectoryName));
  AWDFile := IncludeTrailingPathDelimiter(DirectoryName) + 'AWD.DB';
  MRGFile := IncludeTrailingPathDelimiter(DirectoryName) + 'MRG.DB';
  DataModule := nil;
  PersonSource := nil;
  MainForm := nil;
  OriginalSettings := DefaultFormatSettings;
  try
    DefaultFormatSettings.ShortDateFormat := 'dd.mm.yyyy';
    DefaultFormatSettings.DateSeparator := '.';
    WriteSyntheticParentTable(AWDFile, False, False, False, True);
    WriteSyntheticMarriageTable(MRGFile);
    Stream := TFileStream.Create(MRGFile, fmOpenReadWrite);
    try
      Data := nil;
      SetLength(Data, Stream.Size);
      Stream.ReadBuffer(Data[0], Length(Data));
      RecordSize := Data[0] + (Integer(Data[1]) shl 8);
      Data[6] := 2;
      Data[$804] := Byte(RecordSize and $FF);
      Data[$805] := Byte(RecordSize shr 8);
      Move('Eheschliessung', Data[$806 + 12], Length('Eheschliessung'));
      Move(Data[$806], Data[$806 + RecordSize], RecordSize);
      Data[$806 + RecordSize + 3] := 2;
      Data[$806 + RecordSize + 11] := 50;
      Move('1960', Data[$806 + RecordSize + 32], 4);
      Move('1988', Data[$806 + RecordSize + 200], 4);
      Stream.Position := 0;
      Stream.WriteBuffer(Data[0], Length(Data));
    finally
      Stream.Free;
    end;
    Application.Initialize;
    DataModule := TParentDisplayFailModule.Create(nil);
    DataModule.InitializeDataAccess(DirectoryName);
    PersonSource := DataModule.OpenConfiguredPersonSelection;
    MainForm := TForm1.Create(nil);
    MainForm.DetailsFrame.BindReadOnlySelection(PersonSource);
    BindRelationshipsFrame(MainForm.EheFrame, PersonSource,
      DataModule);
    AssertTrue('Missing source lists must not prevent the view from opening.',
      MainForm.EheFrame.cmbWert23.ShowHint);
    MainForm.EheFrame.OrtsfeldBetreten(
      MainForm.EheFrame.cmbWert20);
    AssertTrue('Missing place lists must not prevent editing.',
      MainForm.EheFrame.cmbWert20.ShowHint);

    Grid := MainForm.EheFrame.grdPartner;
    AssertEquals(MainForm.EheFrame.lblWert67.Hint, 2, Grid.RowCount);
    AssertEquals('    20', Grid.Cells[0, 0]);
    AssertEquals('Alpha Vater', Grid.Cells[1, 0]);
    AssertEquals('', Grid.Cells[2, 0]);
    AssertEquals('', Grid.Cells[3, 0]);
    AssertEquals('ooK1950', Grid.Cells[4, 0]);
    AssertEquals('1950', MainForm.EheFrame.dbeHjahr.Text);
    AssertTrue(MainForm.EheFrame.lblWochentagKirchlich.Visible);
    AssertEquals('Mo', MainForm.EheFrame.lblWochentagKirchlich.Caption);
    MainForm.EheFrame.HjahrExit(nil);
    AssertEquals('Mo', MainForm.EheFrame.lblWochentagKirchlich.Caption);
    Details := MainForm.EheFrame.dbeHtag.DataSource.DataSet;
    Details.Edit;
    Details.FieldByName('Satag').AsString := '01';
    Details.FieldByName('Samonat').AsString := '01';
    Details.FieldByName('Sajahr').AsString := '2001';
    Details.FieldByName('Schtag').AsString := '31';
    Details.FieldByName('Schmonat').AsString := '12';
    Details.FieldByName('Schjahr').AsString := '1999';
    MainForm.EheFrame.SajahrExit(nil);
    MainForm.EheFrame.SchjahrExit(nil);
    AssertEquals('Mo', MainForm.EheFrame.lblWochentagStandesamt.Caption);
    AssertEquals('Fr', MainForm.EheFrame.lblWochentagTrennung.Caption);
    Details.Cancel;
    AssertEquals('Eheschliessung', MainForm.EheFrame.dbcVerbind.Text);
    AssertTrue(MainForm.EheFrame.lblWert67.Visible);
    AssertTrue(MainForm.EheFrame.dbeHtag.Visible);
    AssertTrue(MainForm.EheFrame.dbcVerbind.Visible);
    AssertTrue(MainForm.EheFrame.shpWert8.Visible);
    AssertFalse(MainForm.EheFrame.ReadOnlyMode);
    AssertTrue(MainForm.EheFrame.cmbWert20.Enabled);
    AssertTrue(MainForm.EheFrame.dbeHtag.DataSource.DataSet.Active);
    AssertEquals(1, MainForm.EheFrame.dbeHtag.DataSource.DataSet.
      FieldByName('Numr').AsInteger);

    Grid.Row := 1;
    Grid.OnClick(Grid);
    AssertEquals(2, MainForm.EheFrame.dbeHtag.DataSource.DataSet.
      FieldByName('Numr').AsInteger);
    AssertEquals('1960', MainForm.EheFrame.dbeHjahr.Text);
    AssertEquals('Sa', MainForm.EheFrame.lblWochentagKirchlich.Caption);
    AssertEquals(10, PersonSource.DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals('ooS1988K1960', Grid.Cells[4, 1]);
    PersonSource.DataSet.Next;
    AssertEquals(20, PersonSource.DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals('', Grid.Cells[0, 0]);
    AssertFalse(MainForm.EheFrame.lblWochentagKirchlich.Visible);
    AssertTrue('No details of the preceding person may remain visible.',
      not MainForm.EheFrame.dbeHtag.DataSource.DataSet.Active or
      MainForm.EheFrame.dbeHtag.DataSource.DataSet.IsEmpty);
    PersonSource.DataSet.First;
    AssertEquals('    20', Grid.Cells[0, 0]);
    AssertEquals(1, MainForm.EheFrame.dbeHtag.DataSource.DataSet.
      FieldByName('Numr').AsInteger);
    AssertEquals('Quelle A', MainForm.EheFrame.cmbWert23.Text);
    PersonSource.AutoEdit := True;
    MainForm.EheFrame.TabSheet4Enter(nil);
    AssertEquals('Personenauswahl nicht verfügbar.',
      MainForm.EheFrame.lblWert67.Hint);
    AssertFalse(MainForm.EheFrame.dbeHtag.DataSource.DataSet.Active);
    AssertEquals('', MainForm.EheFrame.cmbWert23.Text);
    PersonSource.AutoEdit := False;
    MainForm.EheFrame.TabSheet4Enter(nil);
    AssertEquals('Quelle A', MainForm.EheFrame.cmbWert23.Text);
    ComponentsBefore := DataModule.ComponentCount;
    DataModule.SkipQueries := 1;
    DataModule.Armed := True;
    MainForm.EheFrame.TabSheet4Enter(nil);
    DataModule.Armed := False;
    AssertTrue(DataModule.Fired);
    AssertEquals(ComponentsBefore, DataModule.ComponentCount);
    AssertTrue(Pos('Partnerschaftsanzeige fehlgeschlagen:',
      MainForm.EheFrame.lblWert67.Hint) = 1);
    AssertFalse(MainForm.EheFrame.dbeHtag.DataSource.DataSet.Active);
    AssertEquals('', MainForm.EheFrame.cmbWert23.Text);
    MainForm.EheFrame.TabSheet4Enter(nil);
    AssertEquals('Quelle A', MainForm.EheFrame.cmbWert23.Text);
    MainForm.EheFrame.BindSelection(nil, nil, nil);
    AssertTrue('The DB field should stay bound to the frame DataSource.',
      MainForm.EheFrame.dbeHtag.DataSource = MainForm.EheFrame.dscEhe);
    AssertNull(MainForm.EheFrame.dscEhe.DataSet);
    AssertEquals('', Grid.Cells[0, 0]);
  finally
    DefaultFormatSettings := OriginalSettings;
    MainForm.Free;
    DataModule.Free;
    if FileExists(AWDFile) then DeleteFile(AWDFile);
    if FileExists(MRGFile) then DeleteFile(MRGFile);
    RemoveDir(DirectoryName);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.
  SourceRegistryUsesIndexComparatorAndPersistsTitles;
var
  Id: TGUID;
  Root, SourceFile: string;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Factory: TDBParadoxComparatorFactory;
  Count: Integer;
  Found, Rejected: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-source-registry-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  SourceFile := IncludeTrailingPathDelimiter(Root) + 'sour2.DB';
  Connection := nil;
  Transaction := nil;
  Query := nil;
  Factory := nil;
  try
    WriteWritableSourceRegistry(SourceFile);
    Factory := TDBParadoxComparatorFactory.Create;
    Factory.RegisterComparatorForSortOrder('ANSIINTL',
      TDBParadoxAnsiIntlExperimentalComparator.Create);
    Connection := TDBParadoxConnection.Create(nil);
    Connection.DatabaseName := Root;
    Connection.MemoReadCodePage := 1252;
    Connection.StrictAlphaCodePageWrites := True;
    Connection.SetSecondaryComparatorFactory(Factory);
    Transaction := TSQLTransaction.Create(nil);
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Connection.Connected := True;
    AssertFalse(EnsureSourceTitle(Connection, Root, 'sour2.DB', '  Kirchenbuch  ', Factory));
    AssertFalse(EnsureSourceTitle(Connection, Root, 'sour2.DB', 'KIRCHENBUCH', Factory));
    AssertTrue(EnsureSourceTitle(Connection, Root, 'sour2.DB', 'München', Factory));
    AssertFalse(EnsureSourceTitle(Connection, Root, 'sour2.DB', 'münchen', Factory));
    Rejected := False;
    try
      EnsureSourceTitle(Connection, Root, 'sour2.DB', 'Quelle 😀', Factory);
    except
      on E: EDBParadoxRecordEncodingError do Rejected := True;
    end;
    AssertTrue('An unrepresentable source title must be rejected.', Rejected);
    Query := TSQLQuery.Create(nil);
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Query.SQL.Text := 'SELECT * FROM sour2.DB';
    Query.Open;
    Count := 0;
    Found := False;
    while not Query.EOF do
    begin
      Inc(Count);
      if Query.FieldByName('Titel').AsUTF8String = UTF8String('München') then Found := True;
      if Query.FieldByName('Titel').AsUTF8String = 'Kirchenbuch' then
        AssertEquals('Existing memo text must survive registration.',
          StringOfChar('X', 120), Query.FieldByName('Publ').AsString);
      Query.Next;
    end;
    AssertEquals('Equivalent titles must not create duplicates.', 3, Count);
    AssertTrue('The new title must be readable after commit.', Found);
  finally
    Query.Free;
    Transaction.Free;
    Connection.Free;
    Factory.Free;
    DeleteFile(SourceFile);
    DeleteFile(ChangeFileExt(SourceFile, '.PX'));
    DeleteFile(ChangeFileExt(SourceFile, '.MB'));
    DeleteFile(ChangeFileExt(SourceFile, '.XG0'));
    DeleteFile(ChangeFileExt(SourceFile, '.YG0'));
    DeleteFile(SourceFile + '.dbparadox.lock');
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.
  SourceRegistryRejectsMissingIndexWithoutWriting;
var
  Id: TGUID;
  Root, SourceFile: string;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Factory: TDBParadoxComparatorFactory;
  BeforeData, AfterData: TMemoryStream;
  Rejected: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-source-no-index-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  SourceFile := IncludeTrailingPathDelimiter(Root) + 'sour2.DB';
  Connection := nil;
  Transaction := nil;
  Factory := nil;
  BeforeData := TMemoryStream.Create;
  AfterData := TMemoryStream.Create;
  try
    WriteSyntheticSourceTable(SourceFile, $16, 4);
    BeforeData.LoadFromFile(SourceFile);
    Factory := TDBParadoxComparatorFactory.Create;
    Factory.RegisterComparatorForSortOrder('ANSIINTL',
      TDBParadoxAnsiIntlExperimentalComparator.Create);
    Connection := TDBParadoxConnection.Create(nil);
    Connection.DatabaseName := Root;
    Connection.SetSecondaryComparatorFactory(Factory);
    Transaction := TSQLTransaction.Create(nil);
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Connection.Connected := True;
    EnsureSourceTitle(Connection, Root, 'sour2.DB', 'Quelle A', Factory);
    Rejected := False;
    try
      EnsureSourceTitle(Connection, Root, 'sour2.DB', 'Neue Quelle', Factory);
    except
      on E: Exception do Rejected := True;
    end;
    AssertTrue('New titles require an interpretable index.', Rejected);
    AfterData.LoadFromFile(SourceFile);
    AssertEquals(BeforeData.Size, AfterData.Size);
    AssertTrue('The source table must remain unchanged.',
      CompareMem(BeforeData.Memory, AfterData.Memory, BeforeData.Size));
  finally
    AfterData.Free;
    BeforeData.Free;
    Transaction.Free;
    Connection.Free;
    Factory.Free;
    DeleteFile(SourceFile);
    DeleteFile(SourceFile + '.dbparadox.lock');
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.
  ConfiguredPartnershipEditsPersistBothDirections;
var
  Id: TGUID;
  Root, PersonFile, MarriageFile, SourceFile, PlaceFile: string;
  Module: TDataModule2;
  Source: TDataSource;
  Main: TForm1;
  Details: TDataSet;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Count, Attributes: Integer;
  Rejected: Boolean;
  Titles: TStringList;
  Expected, Concurrent: TMarriageDetails;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-partnership-write-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  PersonFile := IncludeTrailingPathDelimiter(Root) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Root) + 'MRG.DB';
  SourceFile := IncludeTrailingPathDelimiter(Root) + 'sour2.DB';
  PlaceFile := IncludeTrailingPathDelimiter(Root) + 'LOC.db';
  Module := nil;
  Main := nil;
  Connection := nil;
  Transaction := nil;
  Query := nil;
  Attributes := -1;
  try
    WriteSyntheticParentTable(PersonFile, False, False, False, True);
    CreateSyntheticMarriageFamily(Root, '10', '20');
    WriteWritableSourceRegistry(SourceFile);
    WriteSyntheticPlaceTable(PlaceFile);
    Module := TDataModule2.Create(nil);
    Module.InitializeDataAccess(Root);
    Source := Module.OpenConfiguredPersonSelection;
    Main := TForm1.Create(nil);
    BindRelationshipsFrame(Main.EheFrame, Source, Module);
    AssertFalse(Main.EheFrame.ReadOnlyMode);
    AssertTrue(Main.EheFrame.cmbWert23.Items.IndexOf('Kirchenbuch') >= 0);
    AssertTrue(Main.EheFrame.cmbWert24.Items.IndexOf('Standesamt') >= 0);
    AssertEquals(Ord(csDropDown), Ord(Main.EheFrame.cmbWert20.Style));
    Main.EheFrame.OrtsfeldBetreten(Main.EheFrame.cmbWert20);
    AssertTrue(Main.EheFrame.cmbWert20.Items.IndexOf('Bonn') >= 0);
    AssertTrue(Main.EheFrame.cmbWert21.Items.IndexOf('Köln') >= 0);
    AssertEquals('', Main.EheFrame.cmbWert20.Text);
    Details := Main.EheFrame.dbeHjahr.DataSource.DataSet;
    Details.Edit;
    Details.FieldByName('Verbind').AsString := 'Eheschl';
    Main.EheFrame.VerbindExit(nil);
    AssertEquals('Eheschliessung', Details.FieldByName('Verbind').AsString);
    AssertEquals(Ord(dsBrowse), Ord(Details.State));
    Details.Edit;
    Details.FieldByName('Hjahr').AsString := '1953';
    Main.EheFrame.cmbWert20.Text := 'München';
    Main.EheFrame.OrtsfeldBetreten(Main.EheFrame.cmbWert20);
    AssertEquals('München', Main.EheFrame.cmbWert20.Text);
    Main.EheFrame.HeiratsortExit(Main.EheFrame.cmbWert20);
    Main.EheFrame.cmbWert23.Text := 'Münchner Kirchenbuch';
    {$IFDEF WINDOWS}
    Attributes := FileGetAttr(MarriageFile);
    AssertTrue(Attributes >= 0);
    AssertEquals(0, FileSetAttr(MarriageFile, Attributes or SysUtils.faReadOnly));
    Rejected := False;
    try
      Main.EheFrame.HeiratsquelleExit(Main.EheFrame.cmbWert23);
    except
      on E: EDataModuleWriteUnavailable do Rejected := True;
    end;
    AssertTrue('The source exit must report write failure.', Rejected);
    AssertEquals('Münchner Kirchenbuch', Details.FieldByName('Hqu').AsUTF8String);
    Details.FieldByName('Verbind').AsString := 'Eheschl';
    Rejected := False;
    try
      Main.EheFrame.VerbindExit(nil);
    except
      on E: EDataModuleWriteUnavailable do Rejected := True;
    end;
    AssertTrue('Normalization write failure must be reported.', Rejected);
    AssertEquals('The edit must remain available.', Ord(dsEdit), Ord(Details.State));
    AssertEquals('München', Details.FieldByName('Hort').AsUTF8String);
    AssertTrue('A failed post must offer a way to discard the edit.',
      TButton(Main.EheFrame.FindComponent(
        'DiscardRelationshipChangesButton')).Visible);
    Rejected := False;
    try
      Main.EheFrame.TabSheet4Exit(nil);
    except
      on E: EDataModuleWriteUnavailable do Rejected := True;
    end;
    AssertTrue('Tab exit must report the failed retry.', Rejected);
    AssertEquals(0, FileSetAttr(MarriageFile, Attributes));
    {$ENDIF}
    Main.EheFrame.HeiratsquelleExit(Main.EheFrame.cmbWert23);
    AssertEquals('A source exit must post the edit.', Ord(dsBrowse), Ord(Details.State));
    AssertTrue('The new title must be offered immediately.',
      Main.EheFrame.cmbWert24.Items.IndexOf('Münchner Kirchenbuch') >= 0);
    Main.EheFrame.TabSheet4Exit(nil);
    AssertEquals(Ord(dsBrowse), Ord(Details.State));
    {$IFDEF WINDOWS}
    AssertFalse('A successful retry hides the discard action.',
      TButton(Main.EheFrame.FindComponent(
        'DiscardRelationshipChangesButton')).Visible);
    {$ENDIF}
    Main.EheFrame.cmbWert23.Text := 'Quelle 😀';
    Rejected := False;
    try
      Main.EheFrame.HeiratsquelleExit(Main.EheFrame.cmbWert23);
    except
      on E: EDBParadoxRecordEncodingError do Rejected := True;
    end;
    AssertTrue('Unsupported source text must be rejected.', Rejected);
    AssertEquals('The rejected source must remain editable.',
      'Quelle 😀', Details.FieldByName('Hqu').AsUTF8String);
    AssertTrue('A rejected source must offer discard.',
      TButton(Main.EheFrame.FindComponent(
        'DiscardRelationshipChangesButton')).Visible);
    Main.EheFrame.DiscardPendingChanges;
    AssertEquals('Discard reloads the committed source.',
      'Münchner Kirchenbuch', Main.EheFrame.cmbWert23.Text);
    Details.Edit;
    Details.FieldByName('Hjahr').AsString := '1957';
    Main.EheFrame.grdPartner.OnClick(Main.EheFrame.grdPartner);
    AssertEquals(Main.EheFrame.lblWert67.Hint, '1957',
      Main.EheFrame.dbeHjahr.Text);
    Details.Edit;
    Details.FieldByName('Hjahr').AsString := '1953';
    Main.EheFrame.TabSheet4Exit(nil);

    Connection := TDBParadoxConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Connection.DatabaseName := Root;
    Connection.ReadOnlyAccess := True;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Query.SQL.Text := 'SELECT * FROM MRG.DB';
    Query.Open;
    Count := 0;
    while not Query.EOF do
    begin
      AssertEquals('1953', Query.FieldByName('Hjahr').AsString);
      AssertEquals('München', Query.FieldByName('Hort').AsUTF8String);
      AssertEquals('Münchner Kirchenbuch', Query.FieldByName('Hqu').AsUTF8String);
      AssertEquals('Eheschliessung', Query.FieldByName('Verbind').AsString);
      Inc(Count);
      Query.Next;
    end;
    AssertEquals(2, Count);
    Query.Close;
    Transaction.Rollback;
    Query.SQL.Text := 'SELECT * FROM sour2.DB';
    Query.Open;
    Count := 0;
    while not Query.EOF do
    begin
      if Query.FieldByName('Titel').AsUTF8String = UTF8String('Münchner Kirchenbuch') then
        Inc(Count);
      Query.Next;
    end;
    AssertEquals('The new source title must be registered once.', 1, Count);
    Query.Close;
    Transaction.Rollback;
    FreeAndNil(Query);
    FreeAndNil(Transaction);
    FreeAndNil(Connection);

    Details.Edit;
    Details.FieldByName('Sajahr').AsString := '1954';
    Source.DataSet.Next;
    AssertEquals('1954', Main.EheFrame.dbeSajahr.Text);
    Source.DataSet.First;
    AssertEquals('1953', Main.EheFrame.dbeHjahr.Text);
    AssertEquals('München', Main.EheFrame.cmbWert20.Text);
    AssertEquals('1954', Main.EheFrame.dbeSajahr.Text);
    Expected := Default(TMarriageDetails);
    Expected.Hjahr := '1953';
    Expected.Hort := 'München';
    Expected.Hqu := 'Münchner Kirchenbuch';
    Expected.Sajahr := '1954';
    Expected.Verbind := 'Eheschliessung';
    Concurrent := Expected;
    Concurrent.Hjahr := '1956';
    Module.SaveConfiguredPartnership(Source, Module.DataAccessGeneration,
      Details.FieldByName('Numr').AsInteger, 10, 20, Expected, Concurrent);
    Details.Edit;
    Details.FieldByName('Hjahr').AsString := '1955';
    Details.FieldByName('Hqu').AsUTF8String := 'Konfliktquelle';
    Source.DataSet.Next;
    AssertEquals(Ord(dsEdit), Ord(Details.State));
    AssertEquals('1955', Details.FieldByName('Hjahr').AsString);
    AssertTrue(Pos('Partnerschaftsanzeige fehlgeschlagen:',
      Main.EheFrame.lblWert67.Caption) = 1);
    AssertTrue('The partial registry commit must be reported.',
      Pos('Quellentitel wurden bereits', Main.EheFrame.lblWert67.Caption) > 0);
    Titles := TStringList.Create;
    try
      Module.ReadConfiguredSourceTitles(Titles);
      AssertTrue('The previously committed title remains visible.',
        Titles.IndexOf('Konfliktquelle') >= 0);
    finally
      Titles.Free;
    end;
    AssertTrue('The conflicting edit must offer a discard action.',
      TButton(Main.EheFrame.FindComponent(
        'DiscardRelationshipChangesButton')).Visible);
    Main.EheFrame.DiscardPendingChanges;
    AssertFalse('Discarding the edit must hide the action.',
      TButton(Main.EheFrame.FindComponent(
        'DiscardRelationshipChangesButton')).Visible);
    Source.DataSet.First;
    AssertEquals('1956', Main.EheFrame.dbeHjahr.Text);
    {$IFDEF WINDOWS}
    Attributes := FileGetAttr(MarriageFile);
    AssertTrue(Attributes >= 0);
    AssertEquals(0, FileSetAttr(MarriageFile, Attributes or SysUtils.faReadOnly));
    Main.EheFrame.TabSheet4Enter(nil);
    AssertTrue(Main.EheFrame.ReadOnlyMode);
    AssertFalse(Main.EheFrame.cmbWert20.Enabled);
    AssertEquals('1956', Main.EheFrame.dbeHjahr.Text);
    {$ENDIF}
  finally
    if Attributes >= 0 then FileSetAttr(MarriageFile, Attributes);
    Query.Free;
    Transaction.Free;
    Connection.Free;
    Main.Free;
    Module.Free;
    DeleteFile(PersonFile);
    DeleteFile(SourceFile);
    DeleteFile(ChangeFileExt(SourceFile, '.PX'));
    DeleteFile(ChangeFileExt(SourceFile, '.MB'));
    DeleteFile(ChangeFileExt(SourceFile, '.XG0'));
    DeleteFile(ChangeFileExt(SourceFile, '.YG0'));
    DeleteFile(SourceFile + '.dbparadox.lock');
    DeleteFile(PlaceFile);
    DeleteFile(MarriageFile);
    DeleteFile(ChangeFileExt(MarriageFile, '.PX'));
    DeleteFile(MarriageFile + '.dbparadox.lock');
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredSiblingListPreservesSelection;
var
  Id: TGUID;
  Root: string;
  Directories: array[0..4] of string;
  Files: array[0..9] of string;
  Before: array[0..9] of TMemoryStream;
  Modules: array[0..4] of TDataModule2;
  Forms: array[0..4] of TForm1;
  Sources: array[0..4] of TDataSource;
  FailureModule: TParentDisplayFailModule;
  Observer: TFailOnceOnScroll;
  OriginalData: TDataSet;
  After: TMemoryStream;
  Entry: TSearchRec;
  Grid: TStringGrid;
  Details: TMemo;
  Key: Word;
  R: TRect;
  Col, Row: Integer;
  SavedFile, ReplacementFile: string;
  Replacement: TFileStream;
  OriginalMoved, ReplacementMoved, ReplacementRestored, OriginalRestored: Boolean;
  I, Count, ComponentsBefore: Integer;

  function Status(Index: Integer): string;
  begin
    Result := (Forms[Index].GeschwisterFrame.FindComponent(
      'ReadOnlySiblingStatus') as TLabel).Caption;
  end;

begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-siblings-configured-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  for I := 0 to 4 do
  begin
    Directories[I] := IncludeTrailingPathDelimiter(Root) + IntToStr(I);
    AssertTrue(CreateDir(Directories[I]));
    Files[2 * I] := IncludeTrailingPathDelimiter(Directories[I]) + 'AWD.DB';
    Files[2 * I + 1] := IncludeTrailingPathDelimiter(Directories[I]) + 'MRG.DB';
    Modules[I] := nil;
    Forms[I] := nil;
  end;
  WriteSyntheticParentTable(Files[0], False, False, False, True);
  WriteSyntheticParentTable(Files[2], False, False, False, False, True);
  WriteSyntheticPreviewTable(Files[4]);
  WriteSyntheticParentTable(Files[6], False, True);
  WriteSyntheticPreviewTable(Files[8], '', '', '', 'DBWINUS0', '', '', True);
  for I := 0 to 4 do WriteSyntheticMarriageTable(Files[2 * I + 1]);
  After := TMemoryStream.Create;
  Observer := TFailOnceOnScroll.Create;
  for I := Low(Before) to High(Before) do
  begin
    Before[I] := TMemoryStream.Create;
    Before[I].LoadFromFile(Files[I]);
  end;
  try
    Application.Initialize;
    for I := 0 to 4 do
    begin
      if I = 0 then
      begin
        FailureModule := TParentDisplayFailModule.Create(nil);
        Modules[I] := FailureModule;
        FailureModule.InitializeDataAccess(Directories[I]);
      end
      else Modules[I] := TDataModule2.PrepareConfiguredTenant(nil, Directories[I]);
      Sources[I] := Modules[I].OpenConfiguredPersonSelection;
      Forms[I] := TForm1.Create(nil);
      Forms[I].GeschwisterFrame.BindReadOnlySelection(Sources[I], Modules[I]);
      Forms[I].DetailsFrame.BindReadOnlySelection(Sources[I]);
    end;
    Grid := Forms[0].GeschwisterFrame.grdGeschwister;
    Details := Forms[0].DetailsFrame.FindComponent('ReadOnlyPersonDetails') as TMemo;
    AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals(4, Grid.RowCount);
    AssertEquals('40', Grid.Cells[0, 1]);
    AssertEquals('Alpha Beide', Grid.Cells[1, 1]);
    AssertEquals('Vater und Mutter', Grid.Cells[2, 1]);
    AssertEquals('50', Grid.Cells[0, 2]);
    AssertEquals('Alpha Väterkind', Grid.Cells[1, 2]);
    AssertEquals('Vater', Grid.Cells[2, 2]);
    AssertEquals('60', Grid.Cells[0, 3]);
    AssertEquals('Mutter', Grid.Cells[2, 3]);
    AssertTrue(Pos('Mehrdeutige Personen ausgelassen', Status(0)) > 0);
    AssertFalse(goEditing in Grid.Options);
    AssertTrue(Assigned(Grid.OnDblClick));
    AssertTrue(Assigned(Grid.OnMouseDown));
    AssertTrue(Assigned(Grid.OnKeyDown));
    AssertTrue(Grid.TabStop);
    AssertTrue(Pos('Vater: mehrdeutig', Status(1)) > 0);
    AssertTrue(Pos('Mutter: verfügbar', Status(1)) > 0);
    AssertEquals(3, Forms[1].GeschwisterFrame.grdGeschwister.RowCount);
    AssertEquals('40', Forms[1].GeschwisterFrame.grdGeschwister.Cells[0, 1]);
    AssertEquals('Mutter', Forms[1].GeschwisterFrame.grdGeschwister.Cells[2, 1]);
    AssertEquals('50', Forms[1].GeschwisterFrame.grdGeschwister.Cells[0, 2]);
    AssertEquals('Mutter', Forms[1].GeschwisterFrame.grdGeschwister.Cells[2, 2]);
    AssertTrue(Pos('Vater: Feld fehlt', Status(2)) > 0);
    AssertTrue(Pos('Mutter: Feld fehlt', Status(2)) > 0);
    AssertTrue(Pos('Vater: ungültiger Verweis', Status(3)) > 0);
    AssertTrue(Pos('Mutter: verfügbar', Status(3)) > 0);
    Sources[3].DataSet.Next;
    AssertTrue(Pos('Mutter: nicht gefunden', Status(3)) > 0);
    AssertEquals('Keine Person ausgewählt.', Status(4));
    Forms[0].OnActivate := nil;
    Forms[0].TabSheet2.OnExit := nil;
    Forms[0].Show;
    Forms[0].PageControl1.ActivePage := Forms[0].TabSheet5;
    Application.ProcessMessages;
    AssertTrue(Grid.Width > 0);
    AssertTrue(Grid.Height > 0);
    AssertTrue('Sibling title must be visible.',
      Forms[0].GeschwisterFrame.lblWert26.Visible);
    AssertTrue('Sibling title must have height.',
      Forms[0].GeschwisterFrame.lblWert26.Height > 0);
    AssertTrue('Sibling status must have height.',
      (Forms[0].GeschwisterFrame.FindComponent('ReadOnlySiblingStatus') as TLabel).Height > 0);
    AssertTrue('Sibling title must precede its status.',
      Forms[0].GeschwisterFrame.lblWert26.Top + Forms[0].GeschwisterFrame.lblWert26.Height <=
      (Forms[0].GeschwisterFrame.FindComponent('ReadOnlySiblingStatus') as TLabel).Top);
    AssertTrue('Sibling title must precede the grid.',
      Forms[0].GeschwisterFrame.lblWert26.Top + Forms[0].GeschwisterFrame.lblWert26.Height <= Grid.Top);
    AssertTrue('Sibling status must precede the grid.',
      (Forms[0].GeschwisterFrame.FindComponent('ReadOnlySiblingStatus') as TLabel).Top +
      (Forms[0].GeschwisterFrame.FindComponent('ReadOnlySiblingStatus') as TLabel).Height <= Grid.Top);
    AssertTrue(Grid.ColWidths[0] > 0);
    AssertTrue(Grid.ColWidths[1] > Grid.ColWidths[0]);
    AssertEquals('40', Grid.Cells[0, 1]);
    Grid.Row := 1;
    R := Grid.CellRect(0, 0);
    Grid.OnMouseDown(Grid, mbLeft, [], (R.Left + R.Right) div 2,
      (R.Top + R.Bottom) div 2);
    Grid.OnDblClick(Grid);
    AssertEquals('Header must not activate the selected row.', 10,
      Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    Grid.MouseToCell(2, Grid.ClientHeight - 2, Col, Row);
    AssertTrue('The test point must be outside the populated rows.',
      (Col < 0) or (Row < 1) or (Row > 3) or
      not PtInRect(Grid.CellRect(Col, Row), Point(2, Grid.ClientHeight - 2)));
    Grid.OnMouseDown(Grid, mbLeft, [], 2, Grid.ClientHeight - 2);
    Grid.OnDblClick(Grid);
    AssertEquals('Empty space must not activate the selected row.', 10,
      Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    R := Grid.CellRect(0, 1);
    Grid.OnMouseDown(Grid, mbLeft, [], (R.Left + R.Right) div 2,
      (R.Top + R.Bottom) div 2);
    Forms[0].GeschwisterFrame.TabSheet5Enter(nil);
    Grid.OnDblClick(Grid);
    AssertEquals('A refresh must invalidate a pending click.', 10,
      Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    R := Grid.CellRect(0, 1);
    Grid.OnMouseDown(Grid, mbLeft, [], (R.Left + R.Right) div 2,
      (R.Top + R.Bottom) div 2);
    Grid.OnDblClick(Grid);
    AssertEquals(40, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Pos('Nummer: 40', Details.Text) > 0);
    AssertEquals('10', Grid.Cells[0, 1]);
    AssertEquals(10, Sources[1].DataSet.FieldByName('Nummer').AsInteger);
    Sources[0].DataSet.First;
    Grid.Row := 2;
    Grid.Cells[0, 2] := '60';
    Key := VK_RETURN;
    Grid.OnKeyDown(Grid, Key, []);
    AssertEquals(0, Key);
    AssertEquals('The displayed cell is not the navigation identity.', 50,
      Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Pos('Nummer: 50', Details.Text) > 0);
    Sources[0].DataSet.First;
    Grid.Row := 1;
    Sources[0].DataSet.AfterScroll := @Observer.AfterScroll;
    Observer.Armed := True;
    Key := VK_RETURN;
    Grid.OnKeyDown(Grid, Key, []);
    Sources[0].DataSet.AfterScroll := nil;
    AssertTrue(Observer.Fired);
    AssertEquals('Geschwisternavigation fehlgeschlagen.', Status(0));
    AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Pos('Nummer: 10', Details.Text) > 0);
    Sources[0].DataSet.DisableControls;
    try
      Sources[0].DataSet.Filter := 'Nummer <> 40';
      Sources[0].DataSet.Filtered := True;
      Key := VK_RETURN;
      Grid.OnKeyDown(Grid, Key, []);
      AssertEquals('Geschwisterperson nicht gefunden.', Status(0));
      AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    finally
      Sources[0].DataSet.Filtered := False;
      Sources[0].DataSet.Filter := '';
      Sources[0].DataSet.EnableControls;
    end;
    SavedFile := IncludeTrailingPathDelimiter(Root) + 'saved.db';
    ReplacementFile := IncludeTrailingPathDelimiter(Root) + 'replacement.db';
    Before[0].SaveToFile(ReplacementFile);
    Replacement := TFileStream.Create(ReplacementFile, fmOpenReadWrite);
    try
      Replacement.Position := $800 + 6 + 7 * 52;
      Replacement.WriteByte($80);
      Replacement.WriteByte(0);
      Replacement.WriteByte(0);
      Replacement.WriteByte(80);
    finally
      Replacement.Free;
    end;
    OriginalMoved := False;
    ReplacementMoved := False;
    try
      OriginalMoved := RenameFile(Files[0], SavedFile);
      AssertTrue('Move synthetic selection table aside.', OriginalMoved);
      ReplacementMoved := RenameFile(ReplacementFile, Files[0]);
      AssertTrue('Install synthetic lookup table.', ReplacementMoved);
      Forms[0].GeschwisterFrame.TabSheet5Enter(nil);
      AssertEquals('70', Grid.Cells[0, 4]);
      Grid.Row := 4;
      Key := VK_RETURN;
      Grid.OnKeyDown(Grid, Key, []);
      AssertEquals('Personennummer ist mehrfach vorhanden.', Status(0));
      AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
      AssertTrue(Pos('Nummer: 10', Details.Text) > 0);
    finally
      ReplacementRestored := not ReplacementMoved;
      if ReplacementMoved then
        ReplacementRestored := RenameFile(Files[0], ReplacementFile);
      OriginalRestored := not OriginalMoved;
      if OriginalMoved then
        OriginalRestored := RenameFile(SavedFile, Files[0]);
      if ReplacementRestored and FileExists(ReplacementFile) then
        AssertTrue('Remove synthetic replacement.', DeleteFile(ReplacementFile));
      AssertTrue('Remove synthetic lookup table.', ReplacementRestored);
      AssertTrue('Restore synthetic selection table.', OriginalRestored);
    end;
    Forms[0].GeschwisterFrame.TabSheet5Enter(nil);
    Grid.Row := 1;
    Sources[0].AutoEdit := True;
    Key := VK_RETURN;
    Grid.OnKeyDown(Grid, Key, []);
    AssertEquals('Personenauswahl nicht verfügbar.', Status(0));
    AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    Sources[0].AutoEdit := False;
    Key := VK_RETURN;
    Forms[4].GeschwisterFrame.grdGeschwister.OnKeyDown(
      Forms[4].GeschwisterFrame.grdGeschwister, Key, []);
    AssertEquals(0, Key);
    AssertTrue(Sources[4].DataSet.IsEmpty);
    Forms[0].Hide;

    ComponentsBefore := FailureModule.ComponentCount;
    FailureModule.Armed := True;
    Forms[0].GeschwisterFrame.BindReadOnlySelection(Sources[0], Modules[0]);
    FailureModule.Armed := False;
    AssertTrue(FailureModule.Fired);
    AssertEquals(ComponentsBefore, FailureModule.ComponentCount);
    AssertEquals('Geschwisteranzeige fehlgeschlagen.', Status(0));
    AssertEquals(2, Grid.RowCount);
    AssertEquals('', Grid.Cells[0, 1]);
    AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    Forms[0].GeschwisterFrame.BindReadOnlySelection(Sources[0], Modules[0]);
    AssertEquals('40', Grid.Cells[0, 1]);
    Sources[0].DataSet.Next;
    AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals(2, Grid.RowCount);
    AssertEquals('', Grid.Cells[0, 1]);
    AssertTrue(Pos('Keine Geschwister ermittelt', Status(0)) > 0);
    Sources[0].DataSet.First;
    AssertEquals('40', Grid.Cells[0, 1]);
    AssertEquals(10, Sources[1].DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals(Ord(cpnFound),
      Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 50)));
    AssertTrue(Pos('Mutter: ungültiger Verweis', Status(0)) > 0);
    AssertEquals(Ord(cpnFound),
      Ord(Modules[0].SelectConfiguredPersonNumber(Sources[0], 60)));
    AssertTrue(Pos('Vater: ungültiger Verweis', Status(0)) > 0);
    Sources[0].DataSet.Last;
    AssertEquals('Personennummer nicht eindeutig verfügbar.', Status(0));
    AssertEquals('', Grid.Cells[0, 1]);
    Sources[0].DataSet.First;
    AssertEquals('40', Grid.Cells[0, 1]);
    Sources[0].AutoEdit := True;
    Forms[0].GeschwisterFrame.TabSheet5Enter(Forms[0]);
    AssertEquals('Personenauswahl nicht verfügbar.', Status(0));
    AssertEquals('', Grid.Cells[0, 1]);
    Sources[0].AutoEdit := False;
    Forms[0].GeschwisterFrame.TabSheet5Enter(Forms[0]);
    AssertEquals('40', Grid.Cells[0, 1]);

    OriginalData := Sources[0].DataSet;
    Sources[0].DataSet := Sources[1].DataSet;
    AssertEquals('Personenauswahl nicht verfügbar.', Status(0));
    AssertEquals('', Grid.Cells[0, 1]);
    Key := VK_RETURN;
    Grid.OnKeyDown(Grid, Key, []);
    AssertEquals(10, Sources[1].DataSet.FieldByName('Nummer').AsInteger);
    Sources[0].DataSet := OriginalData;
    AssertEquals('40', Grid.Cells[0, 1]);
    Forms[0].GeschwisterFrame.BindReadOnlySelection(Sources[1], Modules[0]);
    FreeAndNil(Modules[0]);
    AssertEquals('Personenauswahl nicht verfügbar.', Status(0));
    AssertEquals('', Grid.Cells[0, 1]);
    Key := VK_RETURN;
    Grid.OnKeyDown(Grid, Key, []);
    AssertEquals('Personenauswahl nicht verfügbar.', Status(0));
    AssertTrue(Sources[1].DataSet.Active);
    Modules[1].CloseDataAccess;
    Key := VK_RETURN;
    Forms[1].GeschwisterFrame.grdGeschwister.OnKeyDown(
      Forms[1].GeschwisterFrame.grdGeschwister, Key, []);
    AssertEquals('Personenauswahl nicht verfügbar.', Status(1));
  finally
    for I := 0 to 4 do
    begin
      Forms[I].Free;
      Modules[I].Free;
    end;
    try
      for I := Low(Files) to High(Files) do
      begin
        After.Clear;
        After.LoadFromFile(Files[I]);
        AssertEquals(Before[I].Size, After.Size);
        AssertTrue(CompareMem(Before[I].Memory, After.Memory, Before[I].Size));
      end;
      for I := 0 to 4 do
      begin
        Count := 0;
        if FindFirst(IncludeTrailingPathDelimiter(Directories[I]) + '*',
          faAnyFile, Entry) = 0 then
        try
          repeat
            if (Entry.Name <> '.') and (Entry.Name <> '..') then Inc(Count);
          until FindNext(Entry) <> 0;
        finally
          FindClose(Entry);
        end;
        AssertEquals(2, Count);
      end;
    finally
      for I := Low(Before) to High(Before) do Before[I].Free;
      After.Free;
      Observer.Free;
      for I := Low(Files) to High(Files) do DeleteFile(Files[I]);
      for I := 0 to 4 do RemoveDir(Directories[I]);
      RemoveDir(Root);
    end;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredParentNavigationPreservesSelection;
var
  Id: TGUID;
  Root: string;
  Directories: array[0..4] of string;
  Files: array[0..9] of string;
  Before: array[0..9] of TMemoryStream;
  Modules: array[0..4] of TDataModule2;
  MainForms: array[0..4] of TForm1;
  Sources: array[0..4] of TDataSource;
  After: TMemoryStream;
  Observer: TFailOnceOnScroll;
  FailureModule: TParentDisplayFailModule;
  OriginalData: TDataSet;
  Entry: TSearchRec;
  I, Count, ComponentCountBefore: Integer;

  procedure Navigate(Index: Integer; Father: Boolean);
  var
    ButtonName: string;
  begin
    if Father then ButtonName := 'SelectFatherButton'
    else ButtonName := 'SelectMotherButton';
    (MainForms[Index].DetailsFrame.FindComponent(ButtonName) as TButton).Click;
  end;

  procedure CheckLayout;
  var
    Navigation: TPanel;
    FatherButton, MotherButton: TButton;
    StatusLabel: TLabel;
    Memo: TMemo;
  begin
    MainForms[0].OnActivate := nil;
    MainForms[0].TabSheet2.OnExit := nil;
    MainForms[0].Show;
    MainForms[0].PageControl1.ActivePage := MainForms[0].TabSheet3;
    Application.ProcessMessages;
    MainForms[0].DetailsFrame.Realign;
    Navigation := MainForms[0].DetailsFrame.
      FindComponent('ReadOnlyParentNavigation') as TPanel;
    AssertEquals('', Navigation.Caption);
    FatherButton := MainForms[0].DetailsFrame.
      FindComponent('SelectFatherButton') as TButton;
    MotherButton := MainForms[0].DetailsFrame.
      FindComponent('SelectMotherButton') as TButton;
    StatusLabel := MainForms[0].DetailsFrame.
      FindComponent('ParentNavigationStatus') as TLabel;
    Memo := MainForms[0].DetailsFrame.
      FindComponent('ReadOnlyPersonDetails') as TMemo;
    AssertTrue('Parent buttons overlap.',
      FatherButton.Left + FatherButton.Width <= MotherButton.Left);
    AssertTrue('Status overlaps parent buttons.',
      MotherButton.Top + MotherButton.Height <= StatusLabel.Top);
    AssertTrue('Status exceeds navigation panel.',
      StatusLabel.Top + StatusLabel.Height <= Navigation.ClientHeight);
    AssertTrue(Format('Navigation panel overlaps details: panel=%d+%d memo=%d frame=%d.',
      [Navigation.Top, Navigation.Height, Memo.Top,
       MainForms[0].DetailsFrame.ClientHeight]),
      Navigation.Top + Navigation.Height <= Memo.Top);
    MainForms[0].Hide;
  end;

  function Status(Index: Integer): string;
  begin
    Result := (MainForms[Index].DetailsFrame.
      FindComponent('ParentNavigationStatus') as TLabel).Caption;
  end;

  function Number(Index: Integer): Integer;
  begin
    Result := Sources[Index].DataSet.FieldByName('Nummer').AsInteger;
  end;

  function Details(Index: Integer): string;
  begin
    Result := (MainForms[Index].DetailsFrame.
      FindComponent('ReadOnlyPersonDetails') as TMemo).Text;
  end;

begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-parent-navigation-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  for I := 0 to 4 do
  begin
    Directories[I] := IncludeTrailingPathDelimiter(Root) + IntToStr(I);
    AssertTrue(CreateDir(Directories[I]));
    Files[2 * I] := IncludeTrailingPathDelimiter(Directories[I]) + 'AWD.DB';
    Files[2 * I + 1] := IncludeTrailingPathDelimiter(Directories[I]) + 'MRG.DB';
    Modules[I] := nil;
    MainForms[I] := nil;
  end;
  WriteSyntheticParentTable(Files[0]);
  WriteSyntheticParentTable(Files[2], True);
  WriteSyntheticPreviewTable(Files[4]);
  WriteSyntheticPreviewTable(Files[6], '', '', '', 'DBWINUS0', '', '', True);
  WriteSyntheticParentTable(Files[8], False, True, True);
  for I := 0 to 4 do WriteSyntheticMarriageTable(Files[2 * I + 1]);
  After := TMemoryStream.Create;
  Observer := TFailOnceOnScroll.Create;
  for I := Low(Before) to High(Before) do
  begin
    Before[I] := TMemoryStream.Create;
    Before[I].LoadFromFile(Files[I]);
  end;
  try
    Application.Initialize;
    for I := 0 to 4 do
    begin
      if I = 0 then
      begin
        FailureModule := TParentDisplayFailModule.Create(nil);
        Modules[I] := FailureModule;
        FailureModule.InitializeDataAccess(Directories[I]);
      end
      else
        Modules[I] := TDataModule2.PrepareConfiguredTenant(nil, Directories[I]);
      MainForms[I] := TForm1.Create(nil);
      Sources[I] := Modules[I].OpenConfiguredPersonSelection;
      MainForms[I].AuswahlFrame.BindReadOnlySelection(Sources[I]);
      MainForms[I].DetailsFrame.BindReadOnlySelection(Sources[I]);
      MainForms[I].DetailsFrame.BindParentNavigation(Modules[I]);
    end;
    CheckLayout;
    AssertTrue(Pos('Vornamen: Anna', Details(0)) > 0);
    AssertTrue(Pos('Vater: 20 Alpha Anton', Details(0)) > 0);
    AssertTrue(Pos('Mutter: 30 Alpha Berta', Details(0)) > 0);
    AssertEquals(10, Number(0));
    ComponentCountBefore := FailureModule.ComponentCount;
    FailureModule.Armed := True;
    MainForms[0].DetailsFrame.BindParentNavigation(Modules[0]);
    FailureModule.Armed := False;
    AssertTrue(FailureModule.Fired);
    AssertEquals(ComponentCountBefore, FailureModule.ComponentCount);
    AssertTrue(Pos('Vater: (Anzeige fehlgeschlagen)', Details(0)) > 0);
    AssertTrue(Pos('Mutter: (Anzeige fehlgeschlagen)', Details(0)) > 0);
    AssertEquals(0, Pos('Alpha Anton', Details(0)));
    AssertEquals(10, Number(0));
    MainForms[0].DetailsFrame.BindParentNavigation(Modules[0]);
    AssertTrue(Pos('Vater: 20 Alpha Anton', Details(0)) > 0);
    Navigate(0, True);
    AssertEquals('Elternteil ausgewählt.', Status(0));
    AssertEquals(20, Number(0));
    AssertTrue(Pos('Vornamen: Anton', Details(0)) > 0);
    AssertTrue(Pos('Vater: (nicht eingetragen)', Details(0)) > 0);
    AssertTrue(Pos('Mutter: 40 (Person nicht gefunden)', Details(0)) > 0);
    AssertEquals(10, Number(1));
    Navigate(0, True);
    AssertEquals('Kein Elternteil eingetragen.', Status(0));
    AssertEquals(20, Number(0));
    Navigate(0, False);
    AssertEquals('Elternteil nicht gefunden.', Status(0));
    AssertEquals(20, Number(0));
    Sources[0].DataSet.First;
    Navigate(0, False);
    AssertEquals('Elternteil ausgewählt.', Status(0));
    AssertEquals(30, Number(0));
    AssertTrue(Pos('Vornamen: Berta', Details(0)) > 0);
    AssertTrue(Pos('Vater: (ungültiger Verweis)', Details(0)) > 0);
    AssertTrue(Pos('Mutter: (ungültiger Verweis)', Details(0)) > 0);
    AssertEquals(0, Pos('Alpha Anton', Details(0)));
    Navigate(0, True);
    AssertEquals('Elternverweis ist ungültig.', Status(0));
    AssertEquals(30, Number(0));
    Navigate(0, False);
    AssertEquals('Elternverweis ist ungültig.', Status(0));
    AssertEquals(30, Number(0));

    MainForms[0].DetailsFrame.BindReadOnlySelection(Sources[1]);
    AssertTrue(Pos('Vater: (Personenauswahl nicht verfügbar)', Details(0)) > 0);
    Navigate(0, True);
    AssertEquals('Personenauswahl ist nicht verfügbar.', Status(0));
    AssertEquals(30, Number(0));
    MainForms[0].DetailsFrame.BindReadOnlySelection(Sources[0]);

    Navigate(1, True);
    AssertEquals('Elternnummer ist mehrfach vorhanden.', Status(1));
    AssertEquals(10, Number(1));
    AssertTrue(Pos('Vornamen: Anna', Details(1)) > 0);
    AssertTrue(Pos('Vater: 20 (Nummer mehrfach vorhanden)', Details(1)) > 0);
    AssertTrue(Pos('Mutter: 30 (Person nicht gefunden)', Details(1)) > 0);
    Sources[1].DataSet.Next;
    AssertTrue(Pos('Vater: (nicht eingetragen)', Details(1)) > 0);
    Navigate(1, True);
    AssertEquals('Kein Elternteil eingetragen.', Status(1));
    AssertEquals('Anton', Sources[1].DataSet.FieldByName('Vornamen').AsString);
    Navigate(2, True);
    AssertEquals('Elternfeld ist nicht verfügbar.', Status(2));
    AssertEquals(10, Number(2));
    AssertTrue(Pos('Vater: (Feld nicht verfügbar)', Details(2)) > 0);
    AssertTrue(Pos('Mutter: (Feld nicht verfügbar)', Details(2)) > 0);
    Navigate(3, True);
    AssertEquals('Keine Person ausgewählt.', Status(3));
    AssertTrue(Sources[3].DataSet.IsEmpty);
    Navigate(4, True);
    AssertEquals('Elternverweis ist ungültig.', Status(4));
    AssertEquals(10, Number(4));
    AssertTrue(Pos('Vater: (ungültiger Verweis)', Details(4)) > 0);
    AssertTrue(Pos('Mutter: 30 Alpha Bérta', Details(4)) > 0);

    Sources[0].DataSet.First;
    Sources[0].DataSet.AfterScroll := @Observer.AfterScroll;
    Observer.Armed := True;
    Navigate(0, True);
    Sources[0].DataSet.AfterScroll := nil;
    AssertTrue(Observer.Fired);
    AssertEquals('Elternnavigation fehlgeschlagen.', Status(0));
    AssertEquals(10, Number(0));
    AssertTrue(Pos('Vornamen: Anna', Details(0)) > 0);

    Sources[0].AutoEdit := True;
    Navigate(0, True);
    AssertEquals('Personenauswahl ist nicht verfügbar.', Status(0));
    AssertEquals(10, Number(0));
    Sources[0].AutoEdit := False;
    OriginalData := Sources[0].DataSet;
    Sources[0].DataSet := Sources[1].DataSet;
    Navigate(0, True);
    AssertEquals('Personenauswahl ist nicht verfügbar.', Status(0));
    Sources[0].DataSet := OriginalData;
    AssertEquals(10, Number(0));
    Modules[0].CloseDataAccess;
    Navigate(0, True);
    AssertEquals('Personenauswahl ist nicht verfügbar.', Status(0));
    AssertTrue(Pos('Keine Person ausgewählt.', Details(0)) > 0);
    MainForms[0].DetailsFrame.BindReadOnlySelection(Sources[1]);
    FreeAndNil(Modules[0]);
    AssertTrue(Pos('Vater: (Personenauswahl nicht verfügbar)', Details(0)) > 0);
    Navigate(0, True);
    AssertEquals('Personenauswahl ist nicht verfügbar.', Status(0));
    FreeAndNil(MainForms[1]);
    AssertTrue(Sources[1].DataSet.Active);
  finally
    for I := 0 to 4 do
    begin
      MainForms[I].Free;
      Modules[I].Free;
    end;
    try
      for I := Low(Files) to High(Files) do
      begin
        After.Clear;
        After.LoadFromFile(Files[I]);
        AssertEquals(Before[I].Size, After.Size);
        AssertTrue(CompareMem(Before[I].Memory, After.Memory, Before[I].Size));
      end;
      for I := 0 to 4 do
      begin
        Count := 0;
        if FindFirst(IncludeTrailingPathDelimiter(Directories[I]) + '*',
          faAnyFile, Entry) = 0 then
        try
          repeat
            if (Entry.Name <> '.') and (Entry.Name <> '..') then Inc(Count);
          until FindNext(Entry) <> 0;
        finally
          FindClose(Entry);
        end;
        AssertEquals(2, Count);
      end;
    finally
      for I := Low(Before) to High(Before) do Before[I].Free;
      After.Free;
      Observer.Free;
      for I := Low(Files) to High(Files) do DeleteFile(Files[I]);
      for I := 0 to 4 do RemoveDir(Directories[I]);
      RemoveDir(Root);
    end;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredMainSelectionUsesItsDataModule;
var
  Id: TGUID;
  Root, TenantA, TenantB, TenantBad: string;
  Files: array[0..5] of string;
  Before: array[0..5] of TMemoryStream;
  After: TMemoryStream;
  ModuleA, ModuleA2, ModuleB, BadModule: TDataModule2;
  MainA: TFailingBindMainForm;
  MainB: TForm1;
  SourceA: TDataSource;
  OriginalData: TDataSet;
  MemoryData: TBufDataset;
  UnsafeSource: TDataSource;
  DetailsA, DetailsB: TMemo;
  PreviousDataModule: IGenealogyDataModule;
  I: Integer;
  Failed: Boolean;
  Entry: TSearchRec;
  Count: Integer;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-configured-selection-' + GUIDToString(Id);
  TenantA := IncludeTrailingPathDelimiter(Root) + 'a';
  TenantB := IncludeTrailingPathDelimiter(Root) + 'b';
  TenantBad := IncludeTrailingPathDelimiter(Root) + 'bad';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(TenantA));
  AssertTrue(CreateDir(TenantB));
  AssertTrue(CreateDir(TenantBad));
  Files[0] := IncludeTrailingPathDelimiter(TenantA) + 'AWD.DB';
  Files[1] := IncludeTrailingPathDelimiter(TenantA) + 'MRG.DB';
  Files[2] := IncludeTrailingPathDelimiter(TenantB) + 'AWD.DB';
  Files[3] := IncludeTrailingPathDelimiter(TenantB) + 'MRG.DB';
  Files[4] := IncludeTrailingPathDelimiter(TenantBad) + 'AWD.DB';
  Files[5] := IncludeTrailingPathDelimiter(TenantBad) + 'MRG.DB';
  WriteSyntheticSwitchTable(Files[0], 'Alpha', 'Anna', 'Anton');
  WriteSyntheticMarriageTable(Files[1]);
  WriteSyntheticPreviewTable(Files[2], '1980', '05', '11', 'intl850',
    'M' + #$81 + 'ller', 'Berta');
  WriteSyntheticMarriageTable(Files[3]);
  WriteSyntheticMarriageTable(Files[4]);
  WriteSyntheticMarriageTable(Files[5]);
  After := TMemoryStream.Create;
  for I := Low(Before) to High(Before) do
  begin
    Before[I] := TMemoryStream.Create;
    Before[I].LoadFromFile(Files[I]);
  end;
  ModuleA := nil;
  ModuleA2 := nil;
  ModuleB := nil;
  BadModule := nil;
  MainA := nil;
  MainB := nil;
  try
    Application.Initialize;
    ModuleA := TDataModule2.PrepareConfiguredTenant(nil, TenantA);
    MainA := TFailingBindMainForm.Create(nil);
    SourceA := ModuleA.OpenConfiguredPersonSelection;
    MainA.DetailsFrame.BindReadOnlySelection(nil);
    DetailsA := MainA.DetailsFrame.FindComponent('ReadOnlyPersonDetails') as TMemo;
    AssertNotNull(DetailsA);
    AssertTrue(DetailsA.ReadOnly);
    AssertTrue(Pos('Keine Person ausgewählt.', DetailsA.Text) > 0);
    for I := 0 to MainA.DetailsFrame.ControlCount - 1 do
      if MainA.DetailsFrame.Controls[I] <> DetailsA then
        AssertFalse(MainA.DetailsFrame.Controls[I].Visible);
    MainA.AuswahlFrame.BindReadOnlySelection(SourceA);
    MainA.DetailsFrame.BindReadOnlySelection(SourceA);
    MainA.AuswahlFrame.IndicateReadOnlyDetailsConnected;
    AssertTrue(Pos('Name: Alpha', DetailsA.Text) > 0);
    AssertTrue(Pos('Vornamen: Anna', DetailsA.Text) > 0);
    AssertTrue(Pos('Geburtsjahr: (nicht eingetragen)', DetailsA.Text) > 0);
    AssertTrue(Pos('Geburtsort: (Feld nicht verfügbar)', DetailsA.Text) > 0);
    AssertTrue(Pos('Beruf: (Feld nicht verfügbar)', DetailsA.Text) > 0);
    AssertTrue(SourceA = ModuleA.OpenConfiguredPersonSelection);
    AssertTrue(SourceA.DataSet.Active);
    AssertTrue(TSQLQuery(SourceA.DataSet).ReadOnly);
    AssertFalse(SourceA.DataSet.CanModify);
    AssertFalse(SourceA.AutoEdit);
    AssertTrue(MainA.AuswahlFrame.dbgPersonen.ReadOnly);
    AssertTrue(MainA.AuswahlFrame.dbgPersonen.DataSource = SourceA);
    AssertNotNull(MainA.AuswahlFrame.FindComponent('ReadOnlySelectionNotice'));
    AssertTrue(MainA.AuswahlFrame.dbgPersonen.Columns[1].Visible);
    AssertFalse(MainA.AuswahlFrame.dbgPersonen.Columns[4].Visible);
    AssertFalse(MainA.AuswahlFrame.dbgPersonen.Columns[8].Visible);
    AssertEquals('Alpha', SourceA.DataSet.FieldByName('Name').AsString);
    AssertEquals('Anna', SourceA.DataSet.FieldByName('Vornamen').AsString);
    SourceA.DataSet.Next;
    AssertEquals(20, SourceA.DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals('Anton', SourceA.DataSet.FieldByName('Vornamen').AsString);
    AssertTrue(Pos('Nummer: 20', DetailsA.Text) > 0);
    AssertTrue(Pos('Vornamen: Anton', DetailsA.Text) > 0);
    AssertEquals(0, Pos('Vornamen: Anna', DetailsA.Text));
    OriginalData := SourceA.DataSet;
    SourceA.DataSet := nil;
    AssertTrue(Pos('Keine Person ausgewählt.', DetailsA.Text) > 0);
    AssertEquals(0, Pos('Anton', DetailsA.Text));
    SourceA.DataSet := OriginalData;
    AssertTrue(Pos('Vornamen: Anton', DetailsA.Text) > 0);
    SourceA.DataSet.First;
    AssertTrue(Pos('Vornamen: Anna', DetailsA.Text) > 0);
    SourceA.DataSet.Next;

    UnsafeSource := TDataSource.Create(nil);
    try
      UnsafeSource.DataSet := SourceA.DataSet;
      UnsafeSource.AutoEdit := True;
      Failed := False;
      try
        MainA.DetailsFrame.BindReadOnlySelection(UnsafeSource);
      except
        on E: EInvalidOperation do Failed := True;
      end;
      AssertTrue('Writable data source must be refused.', Failed);
      AssertTrue(Pos('Vornamen: Anton', DetailsA.Text) > 0);
      MemoryData := TAHW52BufDataset.Create(nil);
      try
        MemoryData.FieldDefs.Add('Nummer', ftInteger);
        TFieldDef.Create(MemoryData.FieldDefs, 'Name', ftString, 20, False, 2, 1252);
        MemoryData.FieldDefs.Add('Vornamen', ftString, 20);
        MemoryData.CreateDataset;
        MemoryData.Append;
        MemoryData.FieldByName('Nummer').AsInteger := 30;
        MemoryData.FieldByName('Name').AsString := 'Müller';
        MemoryData.FieldByName('Vornamen').AsString := 'Berta';
        MemoryData.Post;
        UnsafeSource.DataSet := MemoryData;
        UnsafeSource.AutoEdit := False;
        Failed := False;
        try
          MainA.DetailsFrame.BindReadOnlySelection(UnsafeSource);
        except
          on E: EInvalidOperation do Failed := True;
        end;
        AssertTrue('Writable dataset must be refused.', Failed);
        AssertTrue(Pos('Vornamen: Anton', DetailsA.Text) > 0);
        MemoryData.ReadOnly := True;
        AssertEquals(1252, TStringField(MemoryData.FieldByName('Name')).CodePage);
        MainA.DetailsFrame.BindReadOnlySelection(UnsafeSource);
        AssertTrue(Pos('Name: (Zeichenkodierung nicht unterstützt)', DetailsA.Text) > 0);
        AssertTrue(Pos('Vornamen: Berta', DetailsA.Text) > 0);
        MainA.DetailsFrame.BindReadOnlySelection(SourceA);
        AssertTrue(Pos('Vornamen: Anton', DetailsA.Text) > 0);
      finally
        UnsafeSource.DataSet := nil;
        MemoryData.Free;
      end;
    finally
      UnsafeSource.Free;
    end;

    BadModule := TDataModule2.PrepareConfiguredTenant(nil, TenantBad);
    Failed := False;
    try
      BadModule.OpenConfiguredPersonSelection;
    except
      on E: Exception do Failed := True;
    end;
    AssertTrue('Invalid candidate must fail before binding.', Failed);
    AssertTrue(MainA.AuswahlFrame.dbgPersonen.DataSource = SourceA);
    AssertEquals('Anton', SourceA.DataSet.FieldByName('Vornamen').AsString);
    AssertTrue(Pos('Vornamen: Anton', DetailsA.Text) > 0);

    ModuleB := TDataModule2.PrepareConfiguredTenant(nil, TenantB);
    MainB := TForm1.Create(nil);
    MainB.AuswahlFrame.BindReadOnlySelection(
      ModuleB.OpenConfiguredPersonSelection);
    MainB.DetailsFrame.BindReadOnlySelection(
      ModuleB.OpenConfiguredPersonSelection);
    DetailsB := MainB.DetailsFrame.FindComponent('ReadOnlyPersonDetails') as TMemo;
    AssertTrue(Pos('Name: Müller', DetailsB.Text) > 0);
    AssertTrue(Pos('Vornamen: Berta', DetailsB.Text) > 0);
    AssertTrue(Pos('Geburtstag: 11', DetailsB.Text) > 0);
    AssertTrue(Pos('Geburtsmonat: 05', DetailsB.Text) > 0);
    AssertTrue(Pos('Geburtsjahr: 1980', DetailsB.Text) > 0);
    SourceA.DataSet := ModuleB.OpenConfiguredPersonSelection.DataSet;
    AssertTrue(Pos('Name: Müller', DetailsA.Text) > 0);
    AssertEquals(0, Pos('Anton', DetailsA.Text));
    SourceA.DataSet := OriginalData;
    AssertTrue(Pos('Vornamen: Anton', DetailsA.Text) > 0);
    AssertEquals('Müller', MainB.AuswahlFrame.dbgPersonen.DataSource.DataSet.
      FieldByName('Name').AsString);
    AssertEquals('Anton', SourceA.DataSet.FieldByName('Vornamen').AsString);
    MainA.AuswahlFrame.BindPersonNumberSearch(ModuleA);
    MainA.DetailsFrame.BindParentNavigation(ModuleA);
    MainA.BearbeitenFrame.BindReadOnlyChildren(SourceA, ModuleA);
    MainA.PersonTextFrame.BindReadOnlySelection(SourceA, ModuleA);
    MainA.AddressFrame.BindReadOnlySelection(SourceA, ModuleA);
    MainA.GeschwisterFrame.BindReadOnlySelection(SourceA, ModuleA);
    BindRelationshipsFrame(MainA.EheFrame, SourceA, ModuleA);
    (MainA.AuswahlFrame.FindComponent('PersonNumberEdit') as TEdit).Text := '20';
    (MainA.AuswahlFrame.FindComponent('PersonSurnameEdit') as TEdit).Text := 'Alpha';
    MainA.UnbindReadOnlyTenantViews;
    AssertNull(MainA.AuswahlFrame.dbgPersonen.DataSource);
    AssertFalse(MainA.AuswahlFrame.dbgPersonen.Enabled);
    AssertFalse((MainA.AuswahlFrame.FindComponent('PersonNumberEdit') as TEdit).Enabled);
    AssertFalse((MainA.AuswahlFrame.FindComponent('FindPersonNumberButton') as TButton).Enabled);
    AssertEquals('', (MainA.AuswahlFrame.FindComponent('PersonNumberEdit') as TEdit).Text);
    AssertEquals('', (MainA.AuswahlFrame.FindComponent('PersonSurnameEdit') as TEdit).Text);
    AssertTrue(Pos('Keine Person ausgewählt.', DetailsA.Text) > 0);
    AssertTrue(Pos('Personenauswahl nicht verfügbar.',
      (MainA.BearbeitenFrame.FindComponent('ReadOnlyPersonContext') as TMemo).Text) > 0);
    AssertEquals('Personentext nicht verfügbar.',
      (MainA.PersonTextFrame.FindComponent('ReadOnlyPersonTextStatus') as TLabel).Caption);
    AssertEquals('Personenadresse nicht verfügbar.',
      (MainA.AddressFrame.FindComponent('ReadOnlyPersonAddress') as TMemo).Text);
    AssertEquals('Personenauswahl nicht verfügbar.',
      (MainA.GeschwisterFrame.FindComponent('ReadOnlySiblingStatus') as TLabel).Caption);
    AssertEquals('Personenauswahl nicht verfügbar.',
      MainA.EheFrame.lblWert67.Hint);
    AssertTrue(SourceA.DataSet.Active);
    Failed := False;
    try
      MainA.BindReadOnlyTenantViews(BadModule);
    except
      on E: Exception do Failed := True;
    end;
    AssertTrue('An invalid selection must be rejected before binding.', Failed);
    AssertNull(MainA.AuswahlFrame.dbgPersonen.DataSource);
    AssertFalse(MainA.AuswahlFrame.dbgPersonen.Enabled);
    AssertTrue(SourceA.DataSet.Active);
    MainA.FailBinding := True;
    Failed := False;
    try
      MainA.BindReadOnlyTenantViews(ModuleA);
    except
      on E: EPreviewSyntheticFailure do
        Failed := E.Message = 'injected binding failure';
    end;
    AssertTrue('A partial binding failure must propagate.', Failed);
    AssertNull(MainA.AuswahlFrame.dbgPersonen.DataSource);
    AssertFalse(MainA.AuswahlFrame.dbgPersonen.Enabled);
    AssertTrue(Pos('Keine Person ausgewählt.', DetailsA.Text) > 0);
    AssertTrue(Pos('Personenauswahl nicht verfügbar.',
      (MainA.BearbeitenFrame.FindComponent('ReadOnlyPersonContext') as TMemo).Text) > 0);
    AssertTrue(SourceA.DataSet.Active);
    MainA.FailBinding := False;
    MainA.BindReadOnlyTenantViews(ModuleA);
    PreviousDataModule := GenealogyDataModuleAccess.AHNDatenmodul;
    GenealogyDataModuleAccess.AHNDatenmodul := nil;
    try
      MainA.tabdisab(MainA);
      MainA.tabenab(MainA);
    finally
      GenealogyDataModuleAccess.AHNDatenmodul := PreviousDataModule;
    end;
    AssertTrue(MainA.AuswahlFrame.dbgPersonen.Enabled);
    AssertTrue((MainA.AuswahlFrame.FindComponent('FindPersonNumberButton') as TButton).Enabled);
    AssertTrue(Pos('Vornamen: Anton', DetailsA.Text) > 0);
    ModuleA.CloseDataAccess;
    AssertNull(MainA.AuswahlFrame.dbgPersonen.DataSource);
    AssertTrue(Pos('Keine Person ausgewählt.', DetailsA.Text) > 0);
    AssertEquals(0, Pos('Anton', DetailsA.Text));
    AssertTrue(Pos('Name: Müller', DetailsB.Text) > 0);
    AssertEquals('Müller', MainB.AuswahlFrame.dbgPersonen.DataSource.DataSet.
      FieldByName('Name').AsString);
    MainA.UnbindReadOnlyTenantViews;
    FreeAndNil(ModuleA);
    MainA.BindReadOnlyTenantViews(ModuleB);
    AssertTrue(Pos('Name: Müller', DetailsA.Text) > 0);
    (MainA.AuswahlFrame.FindComponent('PersonNumberEdit') as TEdit).Text := '10';
    (MainA.AuswahlFrame.FindComponent('FindPersonNumberButton') as TButton).Click;
    AssertEquals('Person ausgewählt.',
      (MainA.AuswahlFrame.FindComponent('PersonNumberStatus') as TLabel).Caption);
    MainA.UnbindReadOnlyTenantViews;
    ModuleA2 := TDataModule2.PrepareConfiguredTenant(nil, TenantA);
    MainA.BindReadOnlyTenantViews(ModuleA2);
    AssertTrue(Pos('Name: Alpha', DetailsA.Text) > 0);
    AssertTrue(Pos('Vornamen: Anna', DetailsA.Text) > 0);
    AssertEquals(0, Pos('Müller', DetailsA.Text));
    (MainA.AuswahlFrame.FindComponent('PersonNumberEdit') as TEdit).Text := '10';
    (MainA.AuswahlFrame.FindComponent('FindPersonNumberButton') as TButton).Click;
    AssertEquals('Person ausgewählt.',
      (MainA.AuswahlFrame.FindComponent('PersonNumberStatus') as TLabel).Caption);
    AssertTrue(Pos('Vornamen: Anna', DetailsA.Text) > 0);
    MainA.UnbindReadOnlyTenantViews;
    FreeAndNil(ModuleA2);
    FreeAndNil(MainB);
    AssertTrue(ModuleB.OpenConfiguredPersonSelection.DataSet.Active);
  finally
    MainB.Free;
    MainA.Free;
    BadModule.Free;
    ModuleA2.Free;
    ModuleB.Free;
    ModuleA.Free;
  end;
  try
    for I := Low(Files) to High(Files) do
    begin
      After.Clear;
      After.LoadFromFile(Files[I]);
      AssertEquals(Before[I].Size, After.Size);
      AssertTrue(CompareMem(Before[I].Memory, After.Memory, Before[I].Size));
      AssertFalse(FileExists(Files[I] + '.dbparadox.lock'));
    end;
    for I := 0 to 2 do
    begin
      case I of
        0: Root := TenantA;
        1: Root := TenantB;
        2: Root := TenantBad;
      end;
      Count := 0;
      if FindFirst(IncludeTrailingPathDelimiter(Root) + '*', faAnyFile, Entry) = 0 then
      try
        repeat
          if (Entry.Name <> '.') and (Entry.Name <> '..') then Inc(Count);
        until FindNext(Entry) <> 0;
      finally
        FindClose(Entry);
      end;
      AssertEquals(2, Count);
    end;
    for I := Low(Files) to High(Files) do
      AssertTrue(DeleteFile(Files[I]));
    AssertTrue(RemoveDir(TenantA));
    AssertTrue(RemoveDir(TenantB));
    AssertTrue(RemoveDir(TenantBad));
    AssertTrue(RemoveDir(ExtractFileDir(TenantA)));
  finally
    for I := Low(Before) to High(Before) do Before[I].Free;
    After.Free;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredDelayedImageResultTracksSelectionLifetime;
var
  Id: TGUID;
  Directory: string;
  Files: array[0..1] of string;
  Before: array[0..1] of TMemoryStream;
  After: TMemoryStream;
  Module, OtherModule: TDataModule2;
  Source, OtherSource: TDataSource;
  OriginalData: TDataSet;
  Probe: TDelayedImageProbe;
  Callback: TDelayedSearchCallback;
  Entry: TSearchRec;
  I, Count: Integer;

  function SearchWithPreInvalidation(Number: LongInt;
    BlockRequests: Boolean): TConfiguredPersonNumberResult;
  begin
    Result := Probe.WrappedSearch(Number, BlockRequests, False);
  end;

  procedure ExerciseSearch(Number: LongInt; RaiseOnDelivery, PreInvalidate: Boolean;
    Expected: TConfiguredPersonNumberResult; ExpectedNumber: LongInt);
  var
    Actual: TConfiguredPersonNumberResult;
    Failed: Boolean;
  begin
    Source.DataSet.First;
    Probe.Capture;
    Callback.Armed := True;
    Callback.Fired := False;
    Callback.RaiseOnDelivery := RaiseOnDelivery;
    Failed := False;
    Source.DataSet.AfterScroll := @Callback.AfterScroll;
    try
      try
        if PreInvalidate then
          Actual := SearchWithPreInvalidation(Number, False)
        else
          Actual := Module.SelectConfiguredPersonNumber(Source, Number);
        AssertFalse(RaiseOnDelivery);
        AssertEquals(Ord(Expected), Ord(Actual));
      except
        on E: EPreviewSyntheticFailure do Failed := True;
      end;
    finally
      Source.DataSet.AfterScroll := nil;
    end;
    AssertTrue(Callback.Fired);
    AssertEquals(RaiseOnDelivery, Failed);
    AssertTrue(Callback.ControlsWereDisabled);
    AssertEquals(not PreInvalidate, Callback.GenerationUnchanged);
    AssertEquals(not PreInvalidate, Callback.AcceptedDuringScan);
    AssertEquals('synthetic image for A', Probe.NaiveResult);
    AssertFalse(Source.DataSet.ControlsDisabled);
    AssertEquals(ExpectedNumber, Source.DataSet.FieldByName('Nummer').AsInteger);
    Probe.NaiveResult := '';
    Probe.GuardedResult := '';
    Probe.Dispatch;
    AssertEquals('synthetic image for A', Probe.NaiveResult);
    AssertEquals('', Probe.GuardedResult);
  end;

  procedure ExerciseNewRequest(Number: LongInt;
    RaiseOnDelivery, UseWrapper, BlockRequests: Boolean;
    Expected: TConfiguredPersonNumberResult; ExpectedNumber: LongInt);
  var
    Actual: TConfiguredPersonNumberResult;
    Failed: Boolean;
  begin
    Source.DataSet.First;
    Probe.Capture;
    Callback.Armed := True;
    Callback.Fired := False;
    Callback.CaptureDuringScan := True;
    Callback.CapturedNewDuringScan := False;
    Callback.AcceptedDuringScan := False;
    Callback.RaiseOnDelivery := RaiseOnDelivery;
    Failed := False;
    Source.DataSet.AfterScroll := @Callback.AfterScroll;
    try
      try
        if UseWrapper then
          Actual := SearchWithPreInvalidation(Number, BlockRequests)
        else
          Actual := Module.SelectConfiguredPersonNumber(Source, Number);
        AssertFalse(RaiseOnDelivery);
        AssertEquals(Ord(Expected), Ord(Actual));
      except
        on E: EPreviewSyntheticFailure do Failed := True;
      end;
    finally
      Source.DataSet.AfterScroll := nil;
    end;
    AssertTrue(Callback.Fired);
    AssertEquals(RaiseOnDelivery, Failed);
    AssertTrue(Callback.ControlsWereDisabled);
    AssertEquals(not BlockRequests, Callback.CapturedNewDuringScan);
    AssertEquals(not BlockRequests, Callback.AcceptedDuringScan);
    AssertFalse(Source.DataSet.ControlsDisabled);
    AssertFalse(Probe.FRequestsBlocked);
    AssertEquals(ExpectedNumber, Source.DataSet.FieldByName('Nummer').AsInteger);
    if Callback.CapturedNewDuringScan then
    begin
      Probe.GuardedResult := '';
      Probe.Dispatch;
      AssertEquals('', Probe.GuardedResult);
    end;
    AssertTrue(Probe.TryCapture('synthetic image after search'));
    Probe.Dispatch;
    AssertEquals('synthetic image after search', Probe.GuardedResult);
  end;

  procedure ExerciseNestedRequest(UseDepth, InnerFails, OuterFails: Boolean);
  var
    Actual: TConfiguredPersonNumberResult;
    Failed: Boolean;
  begin
    Source.DataSet.First;
    Probe.Capture;
    Probe.FUseDepth := UseDepth;
    Callback.Armed := True;
    Callback.Fired := False;
    Callback.CaptureDuringScan := True;
    Callback.CapturedNewDuringScan := False;
    Callback.AcceptedDuringScan := False;
    Callback.InvokeNested := True;
    Callback.FailNested := InnerFails;
    Callback.NestedNumber := 0;
    Callback.RaiseOnDelivery := OuterFails;
    Failed := False;
    Source.DataSet.AfterScroll := @Callback.AfterScroll;
    try
      try
        Actual := SearchWithPreInvalidation(999, True);
        AssertFalse(OuterFails);
        AssertEquals(Ord(cpnNotFound), Ord(Actual));
      except
        on E: EPreviewSyntheticFailure do Failed := True;
      end;
    finally
      Source.DataSet.AfterScroll := nil;
    end;
    AssertTrue(Callback.Fired);
    AssertTrue(Callback.ControlsWereDisabled);
    AssertTrue(Callback.GateBeforeNested);
    AssertEquals(InnerFails, Callback.NestedFailed);
    if not InnerFails then
      AssertEquals(Ord(cpnUnavailable), Ord(Callback.NestedResult));
    AssertEquals(UseDepth, Callback.GateAfterNested);
    AssertEquals(not UseDepth, Callback.CapturedNewDuringScan);
    AssertEquals(not UseDepth, Callback.AcceptedDuringScan);
    AssertEquals(OuterFails, Failed);
    AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertFalse(Source.DataSet.ControlsDisabled);
    AssertFalse(Probe.FRequestsBlocked);
    AssertEquals(0, Probe.FRequestDepth);
    AssertTrue(Probe.TryCapture('synthetic image after nested search'));
    Probe.Dispatch;
    AssertEquals('synthetic image after nested search', Probe.GuardedResult);
    Callback.InvokeNested := False;
    Probe.FUseDepth := False;
  end;

  procedure ExerciseNestedValidSearch(OuterNumber, InnerNumber: LongInt;
    ExpectedOuter, ExpectedInner: TConfiguredPersonNumberResult;
    ExpectedInnerPerson, ExpectedFinalPerson: LongInt; OuterFails: Boolean;
    Independent: TDataModule2);
  var
    Actual: TConfiguredPersonNumberResult;
    Failed: Boolean;
  begin
    Source.DataSet.First;
    Probe.Capture;
    Probe.FUseDepth := True;
    Callback.Armed := True;
    Callback.Fired := False;
    Callback.CaptureDuringScan := True;
    Callback.CapturedNewDuringScan := False;
    Callback.AcceptedDuringScan := False;
    Callback.InvokeNested := True;
    Callback.NestedNumber := InnerNumber;
    Callback.FailNested := False;
    Callback.RaiseOnDelivery := OuterFails;
    Callback.OtherModule := Independent;
    Callback.OtherSource := OtherSource;
    Failed := False;
    Source.DataSet.AfterScroll := @Callback.AfterScroll;
    try
      try
        Actual := SearchWithPreInvalidation(OuterNumber, True);
        AssertFalse(OuterFails);
        AssertEquals(Ord(ExpectedOuter), Ord(Actual));
      except
        on E: EPreviewSyntheticFailure do Failed := True;
      end;
    finally
      Source.DataSet.AfterScroll := nil;
    end;
    AssertTrue(Callback.Fired);
    AssertTrue(Callback.ControlsWereDisabled);
    AssertTrue(Callback.ControlsDisabledAfterNested);
    AssertTrue(Callback.GateBeforeNested);
    AssertTrue(Callback.GateAfterNested);
    AssertFalse(Callback.NestedFailed);
    AssertEquals(Ord(ExpectedInner), Ord(Callback.NestedResult));
    AssertEquals(ExpectedInnerPerson, Callback.NumberAfterNested);
    AssertFalse(Callback.CapturedNewDuringScan);
    AssertFalse(Callback.AcceptedDuringScan);
    AssertEquals(OuterFails, Failed);
    AssertEquals(ExpectedFinalPerson, Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertFalse(Source.DataSet.ControlsDisabled);
    AssertFalse(Probe.FRequestsBlocked);
    AssertEquals(0, Probe.FRequestDepth);
    AssertTrue(Probe.TryCapture('synthetic image after valid nested search'));
    Probe.Dispatch;
    AssertEquals('synthetic image after valid nested search', Probe.GuardedResult);
    Callback.InvokeNested := False;
    Callback.OtherModule := nil;
    Callback.OtherSource := nil;
    Probe.FUseDepth := False;
  end;

  procedure ExerciseMixedSearch(OuterIsNumber, InnerIsName, Independent,
    OuterFails: Boolean);
  var
    NumberResult: TConfiguredPersonNumberResult;
    NameResult: TConfiguredPersonNameResult;
    Failed: Boolean;
  begin
    Source.DataSet.First;
    if Independent then
    begin
      OtherSource.DataSet.First;
      OtherSource.DataSet.Next;
      Callback.OtherModule := OtherModule;
      Callback.OtherSource := OtherSource;
    end
    else
    begin
      Callback.OtherModule := nil;
      Callback.OtherSource := nil;
    end;
    Probe.Capture;
    Callback.Armed := True;
    Callback.Fired := False;
    Callback.CaptureDuringScan := True;
    Callback.InvokeNested := True;
    Callback.NestedNameSearch := InnerIsName;
    Callback.NestedNumber := 10;
    Callback.FailNested := False;
    Callback.RaiseOnDelivery := OuterFails;
    Failed := False;
    Source.DataSet.AfterScroll := @Callback.AfterScroll;
    try
      try
        if OuterIsNumber then
        begin
          NumberResult := Module.SelectConfiguredPersonNumber(Source, 10);
          AssertFalse(OuterFails);
          AssertEquals(Ord(cpnFound), Ord(NumberResult));
        end
        else
        begin
          NameResult := Module.SelectConfiguredPersonName(Source, 'Al', 'Anton', False);
          AssertFalse(OuterFails);
          AssertEquals(Ord(cnsFound), Ord(NameResult));
        end;
      except
        on E: EPreviewSyntheticFailure do Failed := True;
      end;
    finally
      Source.DataSet.AfterScroll := nil;
    end;
    AssertTrue(Callback.Fired);
    AssertTrue(Callback.ControlsWereDisabled);
    AssertTrue(Callback.ControlsDisabledAfterNested);
    AssertFalse(Callback.NestedFailed);
    if InnerIsName then
    begin
      if Independent then
        AssertEquals(Ord(cnsFound), Ord(Callback.NestedNameResult))
      else
        AssertEquals(Ord(cnsUnavailable), Ord(Callback.NestedNameResult));
    end
    else
    begin
      if Independent then
        AssertEquals(Ord(cpnFound), Ord(Callback.NestedResult))
      else
        AssertEquals(Ord(cpnUnavailable), Ord(Callback.NestedResult));
    end;
    if Independent then
    begin
      AssertEquals(20, Callback.NumberAfterNested);
      AssertEquals(10, OtherSource.DataSet.FieldByName('Nummer').AsInteger);
    end
    else
      AssertEquals(20, Callback.NumberAfterNested);
    AssertEquals(OuterFails, Failed);
    if OuterFails or OuterIsNumber then
      AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger)
    else
      AssertEquals(20, Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertFalse(Source.DataSet.ControlsDisabled);
    Callback.InvokeNested := False;
    Callback.NestedNameSearch := False;
    Callback.OtherModule := nil;
    Callback.OtherSource := nil;
  end;

  procedure ExerciseDirectMove(IsName, MoveToFirst, RaiseAfterMove: Boolean;
    Number: LongInt; const GivenName: string;
    ExpectedNumberResult: TConfiguredPersonNumberResult;
    ExpectedNameResult: TConfiguredPersonNameResult; ExpectedPerson: LongInt);
  var
    Direct: TDirectSearchScroll;
    Failed: Boolean;
  begin
    Source.DataSet.First;
    Direct := TDirectSearchScroll.Create;
    try
      Direct.Armed := True;
      Direct.MoveToFirst := MoveToFirst;
      Direct.RaiseAfterMove := RaiseAfterMove;
      Failed := False;
      Source.DataSet.AfterScroll := @Direct.AfterScroll;
      try
        try
          if IsName then
            AssertEquals(Ord(ExpectedNameResult),
              Ord(Module.SelectConfiguredPersonName(Source, 'Al', GivenName, False)))
          else
            AssertEquals(Ord(ExpectedNumberResult),
              Ord(Module.SelectConfiguredPersonNumber(Source, Number)));
          AssertFalse(RaiseAfterMove);
        except
          on E: EPreviewSyntheticFailure do Failed := True;
        end;
      finally
        Source.DataSet.AfterScroll := nil;
      end;
      AssertTrue(Direct.Fired);
      AssertTrue(Direct.ControlsWereDisabled);
      AssertEquals(not MoveToFirst, Direct.AtEndAfterMove);
      if MoveToFirst then AssertEquals(10, Direct.NumberAfterMove);
      AssertEquals(RaiseAfterMove, Failed);
      AssertFalse(Source.DataSet.ControlsDisabled);
      AssertEquals(ExpectedPerson, Source.DataSet.FieldByName('Nummer').AsInteger);
      AssertEquals(Ord(cpnFound),
        Ord(Module.SelectConfiguredPersonNumber(Source, 20)));
      AssertEquals(Ord(cnsFound),
        Ord(Module.SelectConfiguredPersonName(Source, 'Al', 'Anna', False)));
      AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger);
    finally
      Direct.Free;
    end;
  end;

begin
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-image-lifetime-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  Files[0] := IncludeTrailingPathDelimiter(Directory) + 'AWD.DB';
  Files[1] := IncludeTrailingPathDelimiter(Directory) + 'MRG.DB';
  WriteSyntheticSwitchTable(Files[0], 'Alpha', 'Anna', 'Anton');
  WriteSyntheticMarriageTable(Files[1]);
  After := TMemoryStream.Create;
  for I := Low(Before) to High(Before) do
  begin
    Before[I] := TMemoryStream.Create;
    Before[I].LoadFromFile(Files[I]);
  end;
  Module := nil;
  OtherModule := nil;
  OtherSource := nil;
  Probe := nil;
  Callback := nil;
  try
    Module := TDataModule2.PrepareConfiguredTenant(nil, Directory);
    Source := Module.OpenConfiguredPersonSelection;
    Probe := TDelayedImageProbe.Create(Module, Source);
    AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger);
    Probe.Capture;
    Probe.Dispatch;
    AssertEquals('synthetic image for A', Probe.GuardedResult);

    Probe.Capture;
    Source.DataSet.Next;
    AssertEquals(20, Source.DataSet.FieldByName('Nummer').AsInteger);
    Probe.Dispatch;
    AssertEquals('synthetic image for A', Probe.NaiveResult);
    AssertEquals('', Probe.GuardedResult);

    Source.DataSet.First;
    Probe.Capture;
    Source.DataSet.Next;
    Source.DataSet.First;
    AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger);
    Probe.Dispatch;
    AssertEquals('synthetic image for A', Probe.NaiveResult);
    AssertEquals('', Probe.GuardedResult);

    Source.DataSet.First;
    Probe.Capture;
    Source.DataSet.DisableControls;
    try
      Source.DataSet.Next;
      AssertEquals(20, Source.DataSet.FieldByName('Nummer').AsInteger);
      AssertTrue(Probe.FGeneration = Probe.FCapturedGeneration);
      Probe.Dispatch;
      AssertEquals('synthetic image for A', Probe.GuardedResult);
    finally
      Source.DataSet.EnableControls;
    end;
    Probe.NaiveResult := '';
    Probe.GuardedResult := '';
    Probe.Dispatch;
    AssertEquals('synthetic image for A', Probe.NaiveResult);
    AssertEquals('', Probe.GuardedResult);

    Source.DataSet.First;
    Probe.Capture;
    Source.DataSet.DisableControls;
    try
      Source.DataSet.Next;
      Source.DataSet.First;
      AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger);
      AssertTrue(Probe.FGeneration = Probe.FCapturedGeneration);
      Probe.Dispatch;
      AssertEquals('synthetic image for A', Probe.GuardedResult);
    finally
      Source.DataSet.EnableControls;
    end;
    Probe.NaiveResult := '';
    Probe.GuardedResult := '';
    Probe.Dispatch;
    AssertEquals('synthetic image for A', Probe.NaiveResult);
    AssertEquals('', Probe.GuardedResult);

    Probe.Capture;
    OriginalData := Source.DataSet;
    Source.DataSet := nil;
    Probe.Dispatch;
    AssertEquals('', Probe.NaiveResult);
    AssertEquals('', Probe.GuardedResult);
    Source.DataSet := OriginalData;
    Probe.Dispatch;
    AssertEquals('synthetic image for A', Probe.NaiveResult);
    AssertEquals('', Probe.GuardedResult);

    Callback := TDelayedSearchCallback.Create;
    Callback.Probe := Probe;
    ExerciseSearch(20, False, False, cpnFound, 20);
    ExerciseSearch(999, False, False, cpnNotFound, 10);
    ExerciseSearch(20, True, False, cpnUnavailable, 10);
    ExerciseSearch(20, False, True, cpnFound, 20);
    ExerciseSearch(999, False, True, cpnNotFound, 10);
    ExerciseSearch(20, True, True, cpnUnavailable, 10);
    ExerciseNewRequest(999, False, False, False, cpnNotFound, 10);
    ExerciseNewRequest(20, False, True, False, cpnFound, 20);
    ExerciseNewRequest(999, False, True, False, cpnNotFound, 10);
    ExerciseNewRequest(20, True, True, False, cpnUnavailable, 10);
    ExerciseNewRequest(20, False, True, True, cpnFound, 20);
    ExerciseNewRequest(999, False, True, True, cpnNotFound, 10);
    ExerciseNewRequest(20, True, True, True, cpnUnavailable, 10);
    ExerciseNestedRequest(False, False, False);
    ExerciseNestedRequest(True, False, False);
    ExerciseNestedRequest(True, True, False);
    ExerciseNestedRequest(True, True, True);
    Source.DataSet.First;
    AssertEquals(Ord(cpnFound),
      Ord(Module.SelectConfiguredPersonNumber(Source, 10)));
    ExerciseNestedValidSearch(10, 10, cpnFound, cpnUnavailable, 20, 10, False, nil);
    ExerciseNestedValidSearch(20, 10, cpnFound, cpnUnavailable, 20, 20, False, nil);
    ExerciseNestedValidSearch(999, 999, cpnNotFound, cpnUnavailable, 20, 10, False, nil);
    ExerciseNestedValidSearch(10, 10, cpnUnavailable, cpnUnavailable, 20, 10, True, nil);
    AssertEquals(Ord(cpnFound), Ord(Module.SelectConfiguredPersonNumber(Source, 20)));
    AssertEquals(20, Source.DataSet.FieldByName('Nummer').AsInteger);

    OtherModule := TDataModule2.PrepareConfiguredTenant(nil, Directory);
    OtherSource := OtherModule.OpenConfiguredPersonSelection;
    AssertEquals(Ord(cpnFound),
      Ord(OtherModule.SelectConfiguredPersonNumber(OtherSource, 20)));
    ExerciseNestedValidSearch(10, 10, cpnFound, cpnFound, 20, 10, False, OtherModule);
    AssertEquals(10, OtherSource.DataSet.FieldByName('Nummer').AsInteger);
    ExerciseMixedSearch(True, True, False, False);
    ExerciseMixedSearch(False, False, False, False);
    ExerciseMixedSearch(False, True, False, False);
    ExerciseMixedSearch(True, True, False, True);
    ExerciseMixedSearch(False, False, False, True);
    ExerciseMixedSearch(False, True, False, True);
    AssertEquals(Ord(cpnFound), Ord(Module.SelectConfiguredPersonNumber(Source, 20)));
    AssertEquals(Ord(cnsInvalid),
      Ord(Module.SelectConfiguredPersonName(Source, '', '', False)));
    AssertEquals(Ord(cnsNotFound),
      Ord(Module.SelectConfiguredPersonName(Source, 'Al', 'Missing', False)));
    AssertEquals(Ord(cnsFound),
      Ord(Module.SelectConfiguredPersonName(Source, 'Al', 'Anna', False)));
    ExerciseMixedSearch(True, True, True, False);
    ExerciseMixedSearch(False, False, True, False);
    ExerciseMixedSearch(False, True, True, False);
    ExerciseDirectMove(False, True, False, 10, '', cpnAmbiguous, cnsUnavailable, 10);
    ExerciseDirectMove(False, True, False, 20, '', cpnFound, cnsUnavailable, 20);
    ExerciseDirectMove(False, True, False, 999, '', cpnNotFound, cnsUnavailable, 10);
    ExerciseDirectMove(False, False, False, 20, '', cpnNotFound, cnsUnavailable, 10);
    ExerciseDirectMove(False, True, True, 10, '', cpnUnavailable, cnsUnavailable, 10);
    ExerciseDirectMove(True, False, False, 0, 'Anton', cpnUnavailable, cnsNotFound, 10);
    ExerciseDirectMove(True, False, False, 0, 'Missing', cpnUnavailable, cnsNotFound, 10);
    ExerciseDirectMove(True, True, False, 0, 'Anton', cpnUnavailable, cnsFound, 20);
    ExerciseDirectMove(True, False, True, 0, 'Anton', cpnUnavailable, cnsUnavailable, 10);
    FreeAndNil(OtherModule);
    OtherSource := nil;
    FreeAndNil(Callback);

    Source.DataSet.First;
    Probe.Capture;
    AssertEquals(Ord(cpnUnavailable), Ord(SearchWithPreInvalidation(0, False)));
    AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger);
    Probe.Dispatch;
    AssertEquals('synthetic image for A', Probe.NaiveResult);
    AssertEquals('', Probe.GuardedResult);

    Probe.Capture;
    Source.DataSet.Close;
    Probe.Dispatch;
    AssertEquals('', Probe.NaiveResult);
    AssertEquals('', Probe.GuardedResult);
    Source.DataSet.Open;
    Probe.Dispatch;
    AssertEquals('synthetic image for A', Probe.NaiveResult);
    AssertEquals('', Probe.GuardedResult);

    Probe.Capture;
    Module.CloseDataAccess;
    Probe.Dispatch;
    AssertEquals('', Probe.NaiveResult);
    AssertEquals('', Probe.GuardedResult);

    Module.Free;
    Module := TDataModule2.PrepareConfiguredTenant(nil, Directory);
    Source := Module.OpenConfiguredPersonSelection;
    Probe.Free;
    Probe := TDelayedImageProbe.Create(Module, Source);
    Probe.Capture;
    FreeAndNil(Module);
    Probe.Dispatch;
    AssertEquals('', Probe.NaiveResult);
    AssertEquals('', Probe.GuardedResult);
  finally
    Callback.Free;
    Probe.Free;
    OtherModule.Free;
    Module.Free;
    try
      for I := Low(Files) to High(Files) do
      begin
        After.Clear;
        After.LoadFromFile(Files[I]);
        AssertEquals(Before[I].Size, After.Size);
        AssertTrue(CompareMem(Before[I].Memory, After.Memory, Before[I].Size));
      end;
      Count := 0;
      if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile, Entry) = 0 then
      try
        repeat
          if (Entry.Name <> '.') and (Entry.Name <> '..') then Inc(Count);
        until FindNext(Entry) <> 0;
      finally
        FindClose(Entry);
      end;
      AssertEquals(2, Count);
    finally
      for I := Low(Before) to High(Before) do Before[I].Free;
      After.Free;
      for I := Low(Files) to High(Files) do DeleteFile(Files[I]);
      RemoveDir(Directory);
    end;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredMainSelectionShowsEmptyTable;
var
  Id: TGUID;
  Directory, PersonFile, MarriageFile: string;
  PersonBefore, MarriageBefore, After: TMemoryStream;
  DataModule: TDataModule2;
  MainForm: TForm1;
  Details: TMemo;
  Entry: TSearchRec;
  Count: Integer;
begin
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-empty-selection-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  PersonFile := IncludeTrailingPathDelimiter(Directory) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Directory) + 'MRG.DB';
  WriteSyntheticPreviewTable(PersonFile, '', '', '', 'DBWINUS0', '', '', True);
  WriteSyntheticMarriageTable(MarriageFile);
  PersonBefore := TMemoryStream.Create;
  MarriageBefore := TMemoryStream.Create;
  After := TMemoryStream.Create;
  try
    PersonBefore.LoadFromFile(PersonFile);
    MarriageBefore.LoadFromFile(MarriageFile);
    DataModule := TDataModule2.PrepareConfiguredTenant(nil, Directory);
    try
      MainForm := TForm1.Create(nil);
      try
        MainForm.AuswahlFrame.BindReadOnlySelection(
          DataModule.OpenConfiguredPersonSelection);
        MainForm.DetailsFrame.BindReadOnlySelection(
          DataModule.OpenConfiguredPersonSelection);
        Details := MainForm.DetailsFrame.FindComponent('ReadOnlyPersonDetails') as TMemo;
        AssertTrue(Pos('Keine Person ausgewählt.', Details.Text) > 0);
        AssertTrue(MainForm.AuswahlFrame.dbgPersonen.DataSource.DataSet.IsEmpty);
        AssertTrue(MainForm.AuswahlFrame.dbgPersonen.ReadOnly);
      finally
        MainForm.Free;
      end;
    finally
      DataModule.Free;
    end;
    After.LoadFromFile(PersonFile);
    AssertEquals(PersonBefore.Size, After.Size);
    AssertTrue(CompareMem(PersonBefore.Memory, After.Memory, PersonBefore.Size));
    After.Clear;
    After.LoadFromFile(MarriageFile);
    AssertEquals(MarriageBefore.Size, After.Size);
    AssertTrue(CompareMem(MarriageBefore.Memory, After.Memory, MarriageBefore.Size));
    Count := 0;
    if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile, Entry) = 0 then
    try
      repeat
        if (Entry.Name <> '.') and (Entry.Name <> '..') then Inc(Count);
      until FindNext(Entry) <> 0;
    finally
      FindClose(Entry);
    end;
    AssertEquals(2, Count);
  finally
    PersonBefore.Free;
    MarriageBefore.Free;
    After.Free;
    DeleteFile(PersonFile);
    DeleteFile(MarriageFile);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredSeparateScanQueryKeepsCursorsIndependent;
var
  Id: TGUID;
  Root: string;
  Directories: array[0..1] of string;
  Files: array[0..3] of string;
  Before: array[0..3] of TMemoryStream;
  After: TMemoryStream;
  InventoryBefore: array[0..1] of TStringList;
  InventoryAfter: TStringList;
  Modules: array[0..1] of TDataModule2;
  Sources: array[0..1] of TDataSource;
  ScanQuery: TSQLQuery;
  Probe: TSeparateScanCursorProbe;
  Fault, SelectionFault: TFailOnceOnScroll;
  I, Hits: Integer;
  Failed: Boolean;

  function ReadInventory(const Directory: string): TStringList;
  var
    Search: TSearchRec;
  begin
    Result := TStringList.Create;
    Result.Sorted := True;
    if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
      Search) = 0 then
    try
      repeat
        if (Search.Name <> '.') and (Search.Name <> '..') then
          Result.Add(Search.Name);
      until FindNext(Search) <> 0;
    finally
      FindClose(Search);
    end;
  end;

  function OpenScanQuery(Source: TDataSource): TSQLQuery;
  var
    SelectionQuery: TSQLQuery;
  begin
    if not Assigned(Source) or not (Source.DataSet is TSQLQuery) then
      raise EInvalidOperation.Create('Expected a configured SQL selection.');
    SelectionQuery := TSQLQuery(Source.DataSet);
    Result := TSQLQuery.Create(nil);
    try
      Result.SQLConnection := SelectionQuery.SQLConnection;
      Result.SQLTransaction := SelectionQuery.SQLTransaction;
      Result.ReadOnly := True;
      Result.SQL.Assign(SelectionQuery.SQL);
      Result.Open;
    except
      FreeAndNil(Result);
      raise;
    end;
  end;

  function CountMatches(Source: TDataSource; const FieldName,
    Expected: string): Integer;
  var
    Query: TSQLQuery;
  begin
    Result := 0;
    Query := OpenScanQuery(Source);
    try
      Query.First;
      while not Query.EOF do
      begin
        if Query.FieldByName(FieldName).AsString = Expected then
          Inc(Result);
        Query.Next;
      end;
    finally
      Query.Free;
    end;
  end;

  procedure RemoveFixtureDirectory(const Directory: string);
  var
    Search: TSearchRec;
    Path: string;
  begin
    if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
      Search) = 0 then
    try
      repeat
        if (Search.Name <> '.') and (Search.Name <> '..') and
           ((Search.Attr and faDirectory) = 0) then
        begin
          Path := IncludeTrailingPathDelimiter(Directory) + Search.Name;
          DeleteFile(Path);
        end;
      until FindNext(Search) <> 0;
    finally
      FindClose(Search);
    end;
    RemoveDir(Directory);
  end;

begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-separate-scan-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  After := TMemoryStream.Create;
  InventoryAfter := TStringList.Create;
  Probe := TSeparateScanCursorProbe.Create;
  Fault := TFailOnceOnScroll.Create;
  SelectionFault := TFailOnceOnScroll.Create;
  ScanQuery := nil;
  for I := 0 to 1 do
  begin
    Directories[I] := IncludeTrailingPathDelimiter(Root) + IntToStr(I);
    AssertTrue(CreateDir(Directories[I]));
    Files[I * 2] := IncludeTrailingPathDelimiter(Directories[I]) + 'AWD.DB';
    Files[I * 2 + 1] := IncludeTrailingPathDelimiter(Directories[I]) + 'MRG.DB';
    Modules[I] := nil;
    Sources[I] := nil;
    InventoryBefore[I] := nil;
  end;
  WriteSyntheticSwitchTable(Files[0], 'Alpha', 'Anna', 'Anton');
  WriteSyntheticMarriageTable(Files[1]);
  WriteSyntheticSwitchTable(Files[2], 'Beta', 'Berta', 'Bernd', 10,
    'intl850');
  WriteSyntheticMarriageTable(Files[3]);
  for I := Low(Before) to High(Before) do
  begin
    Before[I] := TMemoryStream.Create;
    Before[I].LoadFromFile(Files[I]);
  end;
  for I := Low(InventoryBefore) to High(InventoryBefore) do
    InventoryBefore[I] := ReadInventory(Directories[I]);

  try
    try
      Application.Initialize;
      for I := 0 to 1 do
      begin
        Modules[I] := TDataModule2.PrepareConfiguredTenant(nil,
          Directories[I]);
        Sources[I] := Modules[I].OpenConfiguredPersonSelection;
      end;

      Sources[0].DataSet.Next;
      Sources[1].DataSet.Next;
      AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
      AssertEquals(10, Sources[1].DataSet.FieldByName('Nummer').AsInteger);

      Probe.SelectionDataSet := Sources[0].DataSet;
      ScanQuery := OpenScanQuery(Sources[0]);
      AssertTrue(ScanQuery.SQLConnection =
        TSQLQuery(Sources[0].DataSet).SQLConnection);
      AssertTrue(ScanQuery.SQLTransaction =
        TSQLQuery(Sources[0].DataSet).SQLTransaction);
      ScanQuery.First;
      ScanQuery.AfterScroll := @Probe.ScanAfterScroll;
      ScanQuery.Next;
      AssertTrue('The scan callback directly moves the selection cursor.',
        Probe.SelectionMoved);
      AssertEquals(20, ScanQuery.FieldByName('Nummer').AsInteger);
      AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
      Hits := 0;
      while not ScanQuery.EOF do
      begin
        if ScanQuery.FieldByName('Nummer').AsInteger = 20 then Inc(Hits);
        ScanQuery.Next;
      end;
      AssertEquals('The scan remains on its own cursor after callback movement.',
        1, Hits);
      AssertEquals(10, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
      AssertEquals(10, Sources[1].DataSet.FieldByName('Nummer').AsInteger);

      ScanQuery.AfterScroll := nil;
      Probe.SelectionDataSet := Sources[0].DataSet;
      Probe.ScanDataSet := ScanQuery;
      Probe.ScanMoved := False;
      ScanQuery.Last;
      Sources[0].DataSet.First;
      Sources[0].DataSet.AfterScroll := @Probe.SelectionAfterScroll;
      Sources[0].DataSet.Next;
      Sources[0].DataSet.AfterScroll := nil;
      AssertTrue('The selection callback directly moves the scan cursor.',
        Probe.ScanMoved);
      AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
      AssertEquals(10, ScanQuery.FieldByName('Nummer').AsInteger);
      ScanQuery.Free;
      ScanQuery := nil;

      SelectionFault.Armed := True;
      SelectionFault.Fired := False;
      Sources[0].DataSet.AfterScroll := @SelectionFault.AfterScroll;
      Sources[1].DataSet.AfterScroll := @SelectionFault.AfterScroll;
      AssertEquals('Number hit', 1,
        CountMatches(Sources[0], 'Nummer', '10'));
      AssertEquals('Number miss', 0,
        CountMatches(Sources[0], 'Nummer', '999'));
      AssertEquals('Name hit', 1,
        CountMatches(Sources[0], 'Vornamen', 'Anna'));
      AssertEquals('Name miss', 0,
        CountMatches(Sources[0], 'Vornamen', 'Absent'));
      AssertFalse('Normal scans do not scroll the selection cursor.',
        SelectionFault.Fired);
      Sources[0].DataSet.AfterScroll := nil;
      Sources[1].DataSet.AfterScroll := nil;
      AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);

      ScanQuery := OpenScanQuery(Sources[0]);
      ScanQuery.First;
      Fault.Armed := True;
      Fault.Fired := False;
      SelectionFault.Armed := True;
      SelectionFault.Fired := False;
      Sources[0].DataSet.AfterScroll := @SelectionFault.AfterScroll;
      Sources[1].DataSet.AfterScroll := @SelectionFault.AfterScroll;
      ScanQuery.AfterScroll := @Fault.AfterScroll;
      Failed := False;
      try
        ScanQuery.Next;
      except
        on E: EPreviewSyntheticFailure do Failed := True;
      end;
      AssertTrue('The independent scan reaches the injected error.',
        Fault.Fired);
      AssertTrue('The independent scan reports its injected error.', Failed);
      AssertFalse('A scan error does not scroll either selection cursor.',
        SelectionFault.Fired);
      Sources[0].DataSet.AfterScroll := nil;
      Sources[1].DataSet.AfterScroll := nil;
      AssertEquals(20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
      ScanQuery.Free;
      ScanQuery := nil;

      AssertEquals('Duplicate number is counted in the second module.', 2,
        CountMatches(Sources[1], 'Nummer', '10'));
      AssertEquals('Name hit in the second module.', 1,
        CountMatches(Sources[1], 'Vornamen', 'Bernd'));
      AssertEquals('A scan in the second module does not move the first.',
        20, Sources[0].DataSet.FieldByName('Nummer').AsInteger);
      AssertEquals(10, Sources[1].DataSet.FieldByName('Nummer').AsInteger);
    finally
      if Assigned(ScanQuery) then
      begin
        ScanQuery.AfterScroll := nil;
        ScanQuery.Free;
      end;
      if Assigned(Sources[0]) and Assigned(Sources[0].DataSet) then
        Sources[0].DataSet.AfterScroll := nil;
      if Assigned(Sources[1]) and Assigned(Sources[1].DataSet) then
        Sources[1].DataSet.AfterScroll := nil;
      for I := 0 to 1 do
        FreeAndNil(Modules[I]);
    end;

    for I := Low(Before) to High(Before) do
    begin
      After.Clear;
      After.LoadFromFile(Files[I]);
      AssertEquals('Synthetic table size is unchanged.', Before[I].Size,
        After.Size);
      AssertTrue('Synthetic table bytes are unchanged.',
        CompareMem(Before[I].Memory, After.Memory, Before[I].Size));
    end;
    for I := Low(InventoryBefore) to High(InventoryBefore) do
    begin
      InventoryAfter.Free;
      InventoryAfter := ReadInventory(Directories[I]);
      AssertEquals('Synthetic tenant inventory is unchanged.',
        InventoryBefore[I].Text, InventoryAfter.Text);
    end;
  finally
    for I := Low(Before) to High(Before) do Before[I].Free;
    for I := Low(InventoryBefore) to High(InventoryBefore) do
      InventoryBefore[I].Free;
    After.Free;
    InventoryAfter.Free;
    Probe.Free;
    Fault.Free;
    SelectionFault.Free;
    for I := 0 to 1 do RemoveFixtureDirectory(Directories[I]);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.PersonSelectionLoadsFromReadOnlyDataModule;
var
  Id: TGUID;
  Directory, Path: string;
  DataModule: TDataModule2;
  People: TSearchPeople;
  PartnershipsAvailable, SourceMetadataAvailable: Boolean;
  Before, After, MarriageBefore, SourceBefore: TMemoryStream;
  FileNames: array[0..2] of string;
  Entry: TSearchRec;
  Count: Integer;
begin
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-datamodule-selection-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  Path := IncludeTrailingPathDelimiter(Directory) + 'AWD.DB';
  FileNames[0] := Path;
  FileNames[1] := IncludeTrailingPathDelimiter(Directory) + 'MRG.DB';
  FileNames[2] := IncludeTrailingPathDelimiter(Directory) + 'sour2.DB';
  WriteSyntheticMarriageTable(FileNames[1]);
  WriteSyntheticSourceTable(FileNames[2], $16, 4);
  Before := TMemoryStream.Create;
  After := TMemoryStream.Create;
  MarriageBefore := TMemoryStream.Create;
  SourceBefore := TMemoryStream.Create;
  try
    WriteSyntheticPreviewTable(Path);
    Before.LoadFromFile(Path);
    MarriageBefore.LoadFromFile(FileNames[1]);
    SourceBefore.LoadFromFile(FileNames[2]);
    DataModule := TDataModule2.Create(nil);
    try
      DataModule.InitializeReadOnlyPersonSelection(Directory);
      AssertTrue(DataModule.PreviewPersonQuery.Active);
      AssertTrue(DataModule.PreviewPersonQuery.ReadOnly);
      AssertNotNull(DataModule.PreviewPersonQuery.FindField('Name'));
      AssertTrue(DataModule.PreviewMarriageQuery.Active);
      AssertTrue(DataModule.PreviewMarriageQuery.ReadOnly);
      AssertTrue(DataModule.PreviewSourceQuery.Active);
      AssertTrue(DataModule.PreviewSourceQuery.ReadOnly);
      ReadSearchSnapshotFromDataModule(DataModule, People,
        PartnershipsAvailable, SourceMetadataAvailable);
      AssertEquals(1, Length(People));
      AssertEquals(10, People[0].Number);
      AssertEquals('Alpha', People[0].Surname);
      AssertEquals('Anna', People[0].GivenNames);
      AssertEquals('1980', People[0].BirthYear);
      AssertTrue(PartnershipsAvailable);
      AssertTrue(SourceMetadataAvailable);
      AssertEquals(1, Length(People[0].Partnerships));
      AssertEquals(20, People[0].Partnerships[0].PartnerNumber);
      AssertEquals('Ehe', People[0].Partnerships[0].Kind);
      AssertEquals('1950', People[0].Partnerships[0].Year);
      AssertEquals('Quelle A', People[0].Partnerships[0].MarriageSource);
      AssertEquals(2, People[0].Partnerships[0].MarriageSourceMatchCount);
      AssertEquals('EARLY',
        People[0].Partnerships[0].MarriageSourceAbbreviation);
    finally
      DataModule.Free;
    end;
    Count := 0;
    if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile, Entry) = 0 then
    try
      repeat
        if (Entry.Name <> '.') and (Entry.Name <> '..') then Inc(Count);
      until FindNext(Entry) <> 0;
    finally
      FindClose(Entry);
    end;
    AssertEquals(3, Count);
    for Count := Low(FileNames) to High(FileNames) do
    begin
      After.Clear;
      After.LoadFromFile(FileNames[Count]);
      case Count of
        0:
          begin
            AssertEquals(Before.Size, After.Size);
            AssertTrue(CompareMem(Before.Memory, After.Memory, Before.Size));
          end;
        1:
          begin
            AssertEquals(MarriageBefore.Size, After.Size);
            AssertTrue(CompareMem(MarriageBefore.Memory, After.Memory,
              MarriageBefore.Size));
          end;
        2:
          begin
            AssertEquals(SourceBefore.Size, After.Size);
            AssertTrue(CompareMem(SourceBefore.Memory, After.Memory,
              SourceBefore.Size));
          end;
      end;
    end;
  finally
    SourceBefore.Free;
    MarriageBefore.Free;
    After.Free;
    Before.Free;
    DeleteFile(Path);
    DeleteFile(FileNames[1]);
    DeleteFile(FileNames[2]);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.
  PreviewInitializationCharacterizesBetweenQueryReplacement;
const
  Names: array[0..2] of string = ('AWD.DB', 'MRG.DB', 'sour2.DB');
var
  Id: TGUID;
  Directories: array[0..1] of string;
  Before: array[0..1, 0..2] of TMemoryStream;
  After: TMemoryStream;
  Session: TGenealogyTenantSession;
  Prepared, OldModule, Baseline: TDataModule2;
  Candidate: TPreviewInstrumentedDataModule;
  People: TSearchPeople;
  PartnershipsAvailable, SourceMetadataAvailable: Boolean;
  Inventory: TStringList;
  Entry: TSearchRec;
  I, J, Scenario: Integer;
  TargetFile, ReplacementFile, OriginalFile, LockPath, Outcome: string;
  OriginalMoved, ReplacementMoved: Boolean;

  procedure CheckInventoryAndBytes(const Directory: string; Index: Integer);
  var
    EntryIndex: Integer;
  begin
    Inventory.Clear;
    if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
      Entry) = 0 then
    try
      repeat
        if (Entry.Name <> '.') and (Entry.Name <> '..') then
          Inventory.Add(Entry.Name);
      until FindNext(Entry) <> 0;
    finally
      FindClose(Entry);
    end;
    AssertEquals('Unexpected files or locks in synthetic directory.', 3,
      Inventory.Count);
    for EntryIndex := 0 to 2 do
    begin
      AssertTrue('Missing synthetic file ' + Names[EntryIndex],
        Inventory.IndexOf(Names[EntryIndex]) >= 0);
      After.Clear;
      After.LoadFromFile(IncludeTrailingPathDelimiter(Directory) +
        Names[EntryIndex]);
      AssertEquals('Synthetic file size changed.',
        Before[Index, EntryIndex].Size, After.Size);
      AssertTrue('Synthetic file bytes changed.',
        CompareMem(Before[Index, EntryIndex].Memory, After.Memory, After.Size));
    end;
  end;

  procedure CheckSnapshot(Module: TDataModule2;
    const Surname, Year: string);
  begin
    ReadSearchSnapshotFromDataModule(Module, People,
      PartnershipsAvailable, SourceMetadataAvailable);
    AssertEquals(1, Length(People));
    AssertEquals(Surname, People[0].Surname);
    AssertTrue(PartnershipsAvailable);
    AssertTrue(SourceMetadataAvailable);
    AssertEquals(1, Length(People[0].Partnerships));
    AssertEquals(Year, People[0].Partnerships[0].Year);
  end;

begin
  AssertEquals(0, CreateGUID(Id));
  Directories[0] := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-preview-a-' + GUIDToString(Id);
  Directories[1] := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-preview-b-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directories[0]));
  AssertTrue(CreateDir(Directories[1]));
  TargetFile := IncludeTrailingPathDelimiter(Directories[0]) + 'MRG.DB';
  ReplacementFile := IncludeTrailingPathDelimiter(Directories[1]) + 'MRG.DB';
  OriginalFile := IncludeTrailingPathDelimiter(Directories[0]) + 'original.db';
  LockPath := TargetFile + '.dbparadox.lock';
  OriginalMoved := False;
  ReplacementMoved := False;
  for I := 0 to 1 do
    for J := 0 to 2 do
      Before[I, J] := nil;
  After := nil;
  Inventory := nil;
  Session := nil;
  Baseline := nil;
  Candidate := nil;
  try
    WriteSyntheticPreviewTable(IncludeTrailingPathDelimiter(Directories[0]) +
      'AWD.DB', '1980', '', '', 'DBWINUS0', 'Alpha');
    WriteSyntheticPreviewTable(IncludeTrailingPathDelimiter(Directories[1]) +
      'AWD.DB', '1980', '', '', 'DBWINUS0', 'Beta');
    WriteSyntheticMarriageTable(TargetFile, '1950');
    WriteSyntheticMarriageTable(ReplacementFile, '1965');
    for I := 0 to 1 do
    begin
      WriteSyntheticSourceTable(IncludeTrailingPathDelimiter(Directories[I]) +
        'sour2.DB', $16, 4);
      for J := 0 to 2 do
      begin
        Before[I, J] := TMemoryStream.Create;
        Before[I, J].LoadFromFile(IncludeTrailingPathDelimiter(Directories[I]) +
          Names[J]);
      end;
    end;
    After := TMemoryStream.Create;
    Inventory := TStringList.Create;
    for I := 0 to 1 do
    begin
      CheckInventoryAndBytes(Directories[I], I);
      Baseline := TDataModule2.CreateNew(nil);
      try
        Baseline.InitializeReadOnlyPersonSelection(Directories[I]);
        if I = 0 then CheckSnapshot(Baseline, 'Alpha', '1950')
        else CheckSnapshot(Baseline, 'Beta', '1965');
      finally
        FreeAndNil(Baseline);
      end;
    end;
    Session := TGenealogyTenantSession.Create;
    Prepared := Session.PrepareReadOnlyTenant(Directories[0]);
    OldModule := Prepared;
    Session.ActivatePreparedTenant(Prepared);
    AssertTrue(Prepared = nil);
    CheckSnapshot(OldModule, 'Alpha', '1950');

    for Scenario := 0 to 3 do
    begin
      Candidate := TPreviewInstrumentedDataModule.CreateNew(nil);
      Candidate.Armed := True;
      if Scenario = 3 then Candidate.Mode := 4
      else Candidate.Mode := Scenario;
      Candidate.TargetFile := TargetFile;
      Candidate.ReplacementFile := ReplacementFile;
      Candidate.OriginalFile := OriginalFile;
      Outcome := 'opened';
      try
        Candidate.InitializeReadOnlyPersonSelection(Directories[0]);
      except
        on E: EPreviewSyntheticRefusal do Outcome := 'refused';
        on E: EPreviewSyntheticFailure do Outcome := 'injected-failure';
      end;
      OriginalMoved := Candidate.OriginalMoved;
      ReplacementMoved := Candidate.ReplacementMoved;
      AssertEquals('The person-open seam must run exactly once.', 1,
        Candidate.CallbackCount);
      AssertTrue('The seam must run after person open and before marriage open.',
        Candidate.SawBoundary);
      if Scenario = 0 then
      begin
        AssertEquals('opened', Outcome);
        CheckSnapshot(Candidate, 'Alpha', '1950');
      end
      else if Scenario in [1, 3] then
      begin
        if Scenario = 3 then
        begin
          AssertTrue('The writer lock must be held during the moves.',
            Candidate.LockHeldDuringMoves);
          AssertTrue('The writer lock must be released before marriage open.',
            Candidate.LockReleased and (Candidate.WriterLock = nil));
          AssertTrue('The synthetic lock artifact must exist.',
            FileExists(LockPath));
          After.Clear;
          After.LoadFromFile(LockPath);
          AssertEquals('The released lock file must be empty.', 0, After.Size);
        end;
        if Outcome = 'opened' then
        begin
          AssertTrue(Candidate.OriginalMoved and Candidate.ReplacementMoved);
          CheckSnapshot(Candidate, 'Alpha', '1965');
        end
        else
        begin
          AssertEquals('refused', Outcome);
          AssertFalse(Candidate.PreviewPersonQuery.Active);
          AssertTrue(Candidate.PreviewPersonQuery.SQLConnection = nil);
          AssertTrue(Candidate.PreviewPersonQuery.SQLTransaction = nil);
        end;
      end
      else
      begin
        AssertEquals('injected-failure', Outcome);
        AssertTrue(Candidate.PreviewPersonQuery = nil);
        AssertTrue(Candidate.PreviewMarriageQuery = nil);
      end;
      AssertTrue('The old session must remain active.',
        Session.ActiveDataModule = OldModule);
      CheckSnapshot(OldModule, 'Alpha', '1950');
      WriteLn(StdErr, 'Preview between-query replacement: scenario=', Scenario,
        ' outcome=', Outcome, ' original_moved=', OriginalMoved,
        ' replacement_moved=', ReplacementMoved,
        ' attempt_error=', Candidate.AttemptError);
      FreeAndNil(Candidate);
      if ReplacementMoved then
      begin
        AssertTrue('Could not restore synthetic replacement.',
          RenameFile(TargetFile, ReplacementFile));
        ReplacementMoved := False;
      end;
      if OriginalMoved then
      begin
        AssertTrue('Could not restore synthetic original.',
          RenameFile(OriginalFile, TargetFile));
        OriginalMoved := False;
      end;
      if Scenario = 3 then
        AssertTrue('Could not remove synthetic lock artifact.',
          DeleteFile(LockPath));
      for I := 0 to 1 do CheckInventoryAndBytes(Directories[I], I);
    end;
    FreeAndNil(Session);
    for I := 0 to 1 do CheckInventoryAndBytes(Directories[I], I);
  finally
    if Candidate <> nil then
    begin
      OriginalMoved := Candidate.OriginalMoved;
      ReplacementMoved := Candidate.ReplacementMoved;
    end;
    Candidate.Free;
    Baseline.Free;
    Session.Free;
    if ReplacementMoved and not RenameFile(TargetFile, ReplacementFile) then
      raise Exception.Create('Could not restore synthetic replacement.');
    if OriginalMoved and not RenameFile(OriginalFile, TargetFile) then
      raise Exception.Create('Could not restore synthetic original.');
    if FileExists(LockPath) and not DeleteFile(LockPath) then
      raise Exception.Create('Could not remove synthetic lock artifact.');
    Inventory.Free;
    After.Free;
    for I := 0 to 1 do
      for J := 0 to 2 do Before[I, J].Free;
    if FileExists(OriginalFile) and not DeleteFile(OriginalFile) then
      raise Exception.Create('Could not remove retained synthetic table.');
    for I := 0 to 1 do
    begin
      for J := 0 to 2 do
        if FileExists(IncludeTrailingPathDelimiter(Directories[I]) + Names[J]) and
          not DeleteFile(IncludeTrailingPathDelimiter(Directories[I]) + Names[J]) then
          raise Exception.Create('Could not remove synthetic preview file.');
      if not RemoveDir(Directories[I]) then
        raise Exception.Create('Could not remove synthetic preview directory.');
    end;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.
  PreviewInitializationRejectsLockBetweenQueryOpens;
const
  Names: array[0..2] of string = ('AWD.DB', 'MRG.DB', 'sour2.DB');
var
  Id: TGUID;
  Directories: array[0..1] of string;
  Before: array[0..1, 0..2] of TMemoryStream;
  After: TMemoryStream;
  Session: TGenealogyTenantSession;
  Prepared, OldModule, RetryModule: TDataModule2;
  Candidate: TPreviewInstrumentedDataModule;
  People: TSearchPeople;
  PartnershipsAvailable, SourceMetadataAvailable, Rejected: Boolean;
  Inventory: TStringList;
  Entry: TSearchRec;
  I, J: Integer;
  LockPath: string;

  procedure CheckInventoryAndBytes(const Directory: string; Index: Integer);
  var
    EntryIndex: Integer;
  begin
    Inventory.Clear;
    if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
      Entry) = 0 then
    try
      repeat
        if (Entry.Name <> '.') and (Entry.Name <> '..') then
          Inventory.Add(Entry.Name);
      until FindNext(Entry) <> 0;
    finally
      FindClose(Entry);
    end;
    AssertEquals('Unexpected files or locks in synthetic directory.', 3,
      Inventory.Count);
    for EntryIndex := 0 to 2 do
    begin
      AssertTrue('Missing synthetic file ' + Names[EntryIndex],
        Inventory.IndexOf(Names[EntryIndex]) >= 0);
      After.Clear;
      After.LoadFromFile(IncludeTrailingPathDelimiter(Directory) +
        Names[EntryIndex]);
      AssertEquals('Synthetic file size changed.',
        Before[Index, EntryIndex].Size, After.Size);
      AssertTrue('Synthetic file bytes changed.',
        CompareMem(Before[Index, EntryIndex].Memory, After.Memory, After.Size));
    end;
  end;

  procedure CheckSnapshot(Module: TDataModule2;
    const Surname, Year: string);
  begin
    ReadSearchSnapshotFromDataModule(Module, People,
      PartnershipsAvailable, SourceMetadataAvailable);
    AssertEquals(1, Length(People));
    AssertEquals(Surname, People[0].Surname);
    AssertTrue(PartnershipsAvailable);
    AssertTrue(SourceMetadataAvailable);
    AssertEquals(1, Length(People[0].Partnerships));
    AssertEquals(Year, People[0].Partnerships[0].Year);
  end;

begin
  AssertEquals(0, CreateGUID(Id));
  Directories[0] := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-lock-a-' + GUIDToString(Id);
  Directories[1] := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-lock-b-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directories[0]));
  AssertTrue(CreateDir(Directories[1]));
  LockPath := IncludeTrailingPathDelimiter(Directories[1]) +
    'MRG.DB.dbparadox.lock';
  for I := 0 to 1 do
    for J := 0 to 2 do Before[I, J] := nil;
  After := nil;
  Inventory := nil;
  Session := nil;
  Candidate := nil;
  RetryModule := nil;
  try
    WriteSyntheticPreviewTable(IncludeTrailingPathDelimiter(Directories[0]) +
      'AWD.DB', '1980', '', '', 'DBWINUS0', 'Alpha');
    WriteSyntheticPreviewTable(IncludeTrailingPathDelimiter(Directories[1]) +
      'AWD.DB', '1980', '', '', 'DBWINUS0', 'Beta');
    WriteSyntheticMarriageTable(IncludeTrailingPathDelimiter(Directories[0]) +
      'MRG.DB', '1950');
    WriteSyntheticMarriageTable(IncludeTrailingPathDelimiter(Directories[1]) +
      'MRG.DB', '1965');
    for I := 0 to 1 do
    begin
      WriteSyntheticSourceTable(IncludeTrailingPathDelimiter(Directories[I]) +
        'sour2.DB', $16, 4);
      for J := 0 to 2 do
      begin
        Before[I, J] := TMemoryStream.Create;
        Before[I, J].LoadFromFile(IncludeTrailingPathDelimiter(Directories[I]) +
          Names[J]);
      end;
    end;
    After := TMemoryStream.Create;
    Inventory := TStringList.Create;
    for I := 0 to 1 do CheckInventoryAndBytes(Directories[I], I);
    Session := TGenealogyTenantSession.Create;
    Prepared := Session.PrepareReadOnlyTenant(Directories[0]);
    OldModule := Prepared;
    Session.ActivatePreparedTenant(Prepared);
    AssertTrue(Prepared = nil);
    CheckSnapshot(OldModule, 'Alpha', '1950');
    RetryModule := TDataModule2.CreateNew(nil);
    RetryModule.InitializeReadOnlyPersonSelection(Directories[1]);
    CheckSnapshot(RetryModule, 'Beta', '1965');
    FreeAndNil(RetryModule);

    Candidate := TPreviewInstrumentedDataModule.CreateNew(nil);
    Candidate.Armed := True;
    Candidate.Mode := 3;
    Candidate.TargetFile := IncludeTrailingPathDelimiter(Directories[1]) +
      'MRG.DB';
    Rejected := False;
    try
      Candidate.InitializeReadOnlyPersonSelection(Directories[1]);
    except
      on EDBParadoxFamilyLockError do Rejected := True;
    end;
    AssertEquals(1, Candidate.CallbackCount);
    AssertTrue('The lock must be acquired between the query opens.',
      Candidate.SawBoundary);
    AssertTrue('The writer lock must be held.', (Candidate.WriterLock <> nil)
      and Candidate.WriterLock.Locked);
    AssertTrue('Preview initialization must reject the writer lock.', Rejected);
    AssertTrue('The opened person query must be closed on failure.',
      Candidate.PreviewPersonQuery <> nil);
    AssertFalse(Candidate.PreviewPersonQuery.Active);
    AssertTrue(Candidate.PreviewPersonQuery.SQLConnection = nil);
    AssertTrue(Candidate.PreviewPersonQuery.SQLTransaction = nil);
    AssertTrue(Candidate.PreviewMarriageQuery = nil);
    AssertTrue('The old session must remain active.',
      Session.ActiveDataModule = OldModule);
    CheckSnapshot(OldModule, 'Alpha', '1950');
    AssertTrue('The synthetic lock artifact must exist.', FileExists(LockPath));

    FreeAndNil(Candidate.WriterLock);
    After.Clear;
    After.LoadFromFile(LockPath);
    AssertEquals('The released lock file must be empty.', 0, After.Size);
    RetryModule := TDataModule2.CreateNew(nil);
    RetryModule.InitializeReadOnlyPersonSelection(Directories[1]);
    CheckSnapshot(RetryModule, 'Beta', '1965');
    FreeAndNil(RetryModule);
    AssertTrue('The released lock artifact must remain empty.',
      FileExists(LockPath));
    After.Clear;
    After.LoadFromFile(LockPath);
    AssertEquals(0, After.Size);
    AssertTrue(DeleteFile(LockPath));
    FreeAndNil(Candidate);
    FreeAndNil(Session);
    for I := 0 to 1 do CheckInventoryAndBytes(Directories[I], I);
  finally
    Candidate.Free;
    RetryModule.Free;
    Session.Free;
    Inventory.Free;
    After.Free;
    for I := 0 to 1 do
      for J := 0 to 2 do Before[I, J].Free;
    if FileExists(LockPath) and not DeleteFile(LockPath) then
      raise Exception.Create('Could not remove synthetic lock artifact.');
    for I := 0 to 1 do
    begin
      for J := 0 to 2 do
        if FileExists(IncludeTrailingPathDelimiter(Directories[I]) + Names[J]) and
          not DeleteFile(IncludeTrailingPathDelimiter(Directories[I]) + Names[J]) then
          raise Exception.Create('Could not remove synthetic preview file.');
      if not RemoveDir(Directories[I]) then
        raise Exception.Create('Could not remove synthetic preview directory.');
    end;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.
  PreviewExistingReadLocksCharacterizeLease;
const
  Names: array[0..2] of string = ('AWD.DB', 'MRG.DB', 'sour2.DB');
var
  Id: TGUID;
  Directory, Paths, ReplacementPath, SavedTablePath, Outcome: string;
  Before: array[0..2] of TMemoryStream;
  Locks: array[0..2] of TDBParadoxFamilyLock;
  Writer: TDBParadoxFamilyLock;
  Candidate: TPreviewInstrumentedDataModule;
  Session: TGenealogyTenantSession;
  Prepared, OldModule: TDataModule2;
  After, ReplacementBefore: TMemoryStream;
  Inventory: TStringList;
  Entry: TSearchRec;
  People: TSearchPeople;
  PartnershipsAvailable, SourceMetadataAvailable, Refused, OptionalMoved,
    LockMoved, TableMoved, ReplacementMoved: Boolean;
  I: Integer;

  function TablePath(Index: Integer): string;
  begin
    Result := IncludeTrailingPathDelimiter(Directory) + Names[Index];
  end;

  procedure ReleaseLocks;
  var
    Index: Integer;
  begin
    for Index := High(Locks) downto Low(Locks) do
      FreeAndNil(Locks[Index]);
  end;

  procedure AcquireExistingLocks;
  var
    Index: Integer;
  begin
    try
      for Index := Low(Locks) to High(Locks) do
      begin
        Locks[Index] := TDBParadoxFamilyLock.Create(TablePath(Index), True);
        if not Locks[Index].Locked then
          raise EPreviewSyntheticRefusal.Create('Synthetic lock file is absent.');
      end;
    except
      ReleaseLocks;
      raise;
    end;
  end;

  procedure AssertWriterCanLock(Index: Integer);
  begin
    Writer := TDBParadoxFamilyLock.Create(TablePath(Index));
    try
      AssertTrue(Writer.Locked);
    finally
      FreeAndNil(Writer);
    end;
  end;

  procedure AssertWriterIsBlocked(Index: Integer);
  begin
    Refused := False;
    try
      Writer := TDBParadoxFamilyLock.Create(TablePath(Index));
    except
      on EDBParadoxFamilyLockError do Refused := True;
    end;
    FreeAndNil(Writer);
    AssertTrue('The held synthetic read lock must exclude the writer.', Refused);
  end;

  procedure CreateEmptyLockFile(Index: Integer);
  var
    Stream: TFileStream;
  begin
    Stream := TFileStream.Create(TablePath(Index) + '.dbparadox.lock', fmCreate);
    Stream.Free;
  end;

  procedure RestoreMovedLock;
  var
    LockPath, SavedPath: string;
  begin
    if not LockMoved then Exit;
    LockPath := TablePath(1) + '.dbparadox.lock';
    SavedPath := LockPath + '.saved';
    if FileExists(LockPath) and not DeleteFile(LockPath) then
      raise Exception.Create('Could not remove synthetic replacement lock.');
    if not RenameFile(SavedPath, LockPath) then
      raise Exception.Create('Could not restore synthetic original lock.');
    LockMoved := False;
  end;

  procedure RestoreMovedTables;
  begin
    if ReplacementMoved then
    begin
      if not RenameFile(TablePath(1), ReplacementPath) then
        raise Exception.Create('Could not restore synthetic replacement table.');
      ReplacementMoved := False;
    end;
    if TableMoved then
    begin
      if not RenameFile(SavedTablePath, TablePath(1)) then
        raise Exception.Create('Could not restore synthetic original table.');
      TableMoved := False;
    end;
  end;

begin
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-read-lease-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  ReplacementPath := IncludeTrailingPathDelimiter(Directory) + 'replacement.db';
  SavedTablePath := IncludeTrailingPathDelimiter(Directory) + 'original.db';
  for I := 0 to 2 do
  begin
    Before[I] := nil;
    Locks[I] := nil;
  end;
  Candidate := nil;
  Session := nil;
  Writer := nil;
  Inventory := nil;
  After := nil;
  ReplacementBefore := nil;
  OptionalMoved := False;
  LockMoved := False;
  TableMoved := False;
  ReplacementMoved := False;
  try
    WriteSyntheticPreviewTable(TablePath(0), '1980', '', '', 'DBWINUS0', 'Alpha');
    WriteSyntheticMarriageTable(TablePath(1), '1950');
    WriteSyntheticMarriageTable(ReplacementPath, '1965');
    WriteSyntheticSourceTable(TablePath(2), $16, 4);
    ReplacementBefore := TMemoryStream.Create;
    ReplacementBefore.LoadFromFile(ReplacementPath);
    for I := 0 to 2 do
    begin
      Before[I] := TMemoryStream.Create;
      Before[I].LoadFromFile(TablePath(I));
      CreateEmptyLockFile(I);
    end;
    AssertTrue(DeleteFile(TablePath(1) + '.dbparadox.lock'));
    Refused := False;
    try
      AcquireExistingLocks;
    except
      on EPreviewSyntheticRefusal do Refused := True;
    end;
    AssertTrue('A missing lock file must not count as a lease.', Refused);
    AssertFalse(FileExists(TablePath(1) + '.dbparadox.lock'));
    AssertWriterCanLock(0);
    CreateEmptyLockFile(1);

    Writer := TDBParadoxFamilyLock.Create(TablePath(1));
    Refused := False;
    try
      AcquireExistingLocks;
    except
      on EDBParadoxFamilyLockError do Refused := True;
    end;
    AssertTrue('A held writer lock must refuse lease acquisition.', Refused);
    FreeAndNil(Writer);
    AssertWriterCanLock(0);

    AcquireExistingLocks;
    try
      for I := 0 to 2 do AssertWriterIsBlocked(I);
      Candidate := TPreviewInstrumentedDataModule.CreateNew(nil);
      Candidate.Armed := True;
      Candidate.Mode := 5;
      Candidate.TargetFile := TablePath(1);
      Candidate.InitializeReadOnlyPersonSelection(Directory);
      AssertEquals(1, Candidate.CallbackCount);
      AssertTrue(Candidate.SawBoundary);
      AssertTrue('The writer must be excluded between the query opens.',
        Candidate.WriterRejected);
      ReadSearchSnapshotFromDataModule(Candidate, People,
        PartnershipsAvailable, SourceMetadataAvailable);
      AssertEquals(1, Length(People));
      AssertEquals('Alpha', People[0].Surname);
      AssertTrue(PartnershipsAvailable);
      AssertTrue(SourceMetadataAvailable);
      AssertEquals(1, Length(People[0].Partnerships));
      AssertEquals('1950', People[0].Partnerships[0].Year);
      FreeAndNil(Candidate);
    finally
      ReleaseLocks;
    end;
    for I := 0 to 2 do AssertWriterCanLock(I);

    Session := TGenealogyTenantSession.Create;
    Prepared := Session.PrepareReadOnlyTenant(Directory);
    OldModule := Prepared;
    Session.ActivatePreparedTenant(Prepared);
    AssertTrue(Prepared = nil);
    After := TMemoryStream.Create;
    AcquireExistingLocks;
    try
      Candidate := TPreviewInstrumentedDataModule.CreateNew(nil);
      Candidate.Armed := True;
      Candidate.Mode := 6;
      Candidate.TargetFile := TablePath(1);
      Candidate.OriginalFile := TablePath(1) + '.dbparadox.lock.saved';
      Candidate.InitializeReadOnlyPersonSelection(Directory);
      LockMoved := Candidate.OriginalMoved;
      AssertEquals(1, Candidate.CallbackCount);
      AssertTrue(Candidate.SawBoundary);
      AssertTrue('The original read lock must remain held.', Locks[1].Locked);
      AssertTrue('The writer attempt must have exactly one outcome.',
        Candidate.WriterAcquired xor Candidate.WriterRejected);
      if LockMoved then
      begin
        AssertTrue(FileExists(Candidate.OriginalFile));
        After.LoadFromFile(Candidate.OriginalFile);
        AssertEquals(0, After.Size);
        if Candidate.WriterAcquired then
        begin
          AssertTrue(FileExists(TablePath(1) + '.dbparadox.lock'));
          After.Clear;
          After.LoadFromFile(TablePath(1) + '.dbparadox.lock');
          AssertEquals(0, After.Size);
        end;
      end
      else
        AssertTrue('The original lock must exclude the writer when not moved.',
          Candidate.WriterRejected);
      ReadSearchSnapshotFromDataModule(Candidate, People,
        PartnershipsAvailable, SourceMetadataAvailable);
      AssertEquals(1, Length(People));
      AssertEquals('Alpha', People[0].Surname);
      AssertTrue(PartnershipsAvailable and SourceMetadataAvailable);
      AssertEquals(1, Length(People[0].Partnerships));
      AssertEquals('1950', People[0].Partnerships[0].Year);
      AssertTrue(Session.ActiveDataModule = OldModule);
      ReadSearchSnapshotFromDataModule(OldModule, People,
        PartnershipsAvailable, SourceMetadataAvailable);
      AssertEquals(1, Length(People));
      AssertEquals('Alpha', People[0].Surname);
      AssertEquals(1, Length(People[0].Partnerships));
      AssertEquals('1950', People[0].Partnerships[0].Year);
      WriteLn(StdErr, 'Preview held lock pathname: moved=', LockMoved,
        ' writer_acquired=', Candidate.WriterAcquired,
        ' writer_rejected=', Candidate.WriterRejected,
        ' attempt_error=', Candidate.AttemptError);
    finally
      if Candidate <> nil then LockMoved := Candidate.OriginalMoved;
      FreeAndNil(Candidate);
      ReleaseLocks;
      RestoreMovedLock;
    end;

    AcquireExistingLocks;
    try
      Candidate := TPreviewInstrumentedDataModule.CreateNew(nil);
      Candidate.Armed := True;
      Candidate.Mode := 7;
      Candidate.TargetFile := TablePath(1);
      Candidate.OriginalFile := TablePath(1) + '.dbparadox.lock.saved';
      Candidate.SavedTableFile := SavedTablePath;
      Candidate.ReplacementFile := ReplacementPath;
      Outcome := 'opened';
      try
        Candidate.InitializeReadOnlyPersonSelection(Directory);
      except
        on EPreviewSyntheticRefusal do Outcome := 'refused-table-move';
      end;
      LockMoved := Candidate.OriginalMoved;
      TableMoved := Candidate.TableOriginalMoved;
      ReplacementMoved := Candidate.ReplacementMoved;
      AssertEquals(1, Candidate.CallbackCount);
      AssertTrue(Candidate.SawBoundary);
      AssertTrue('The original read lock must remain held.', Locks[1].Locked);
      AssertTrue('The writer attempt must have exactly one outcome.',
        Candidate.WriterAcquired xor Candidate.WriterRejected);
      if Candidate.WriterAcquired then
        AssertTrue('The new writer lock must be released before marriage open.',
          Candidate.LockReleased);
      if LockMoved then
      begin
        AssertTrue(FileExists(Candidate.OriginalFile));
        After.Clear;
        After.LoadFromFile(Candidate.OriginalFile);
        AssertEquals(0, After.Size);
        if Candidate.WriterAcquired then
        begin
          AssertTrue(FileExists(TablePath(1) + '.dbparadox.lock'));
          After.Clear;
          After.LoadFromFile(TablePath(1) + '.dbparadox.lock');
          AssertEquals(0, After.Size);
        end;
      end;
      if not LockMoved then
      begin
        AssertTrue(Candidate.WriterRejected);
        AssertFalse(TableMoved or ReplacementMoved);
      end;
      if TableMoved then
        AssertTrue('Table moves must occur under the new writer lock.',
          LockMoved and Candidate.WriterAcquired and
          Candidate.LockHeldDuringMoves);
      if ReplacementMoved then
        AssertTrue(TableMoved);
      if Outcome = 'opened' then
      begin
        ReadSearchSnapshotFromDataModule(Candidate, People,
          PartnershipsAvailable, SourceMetadataAvailable);
        AssertEquals(1, Length(People));
        AssertEquals('Alpha', People[0].Surname);
        AssertTrue(PartnershipsAvailable and SourceMetadataAvailable);
        AssertEquals(1, Length(People[0].Partnerships));
        if ReplacementMoved then
          AssertEquals('1965', People[0].Partnerships[0].Year)
        else
          AssertEquals('1950', People[0].Partnerships[0].Year);
      end
      else
      begin
        AssertEquals('refused-table-move', Outcome);
        AssertFalse(Candidate.PreviewPersonQuery.Active);
        AssertTrue(Candidate.PreviewPersonQuery.SQLConnection = nil);
        AssertTrue(Candidate.PreviewPersonQuery.SQLTransaction = nil);
      end;
      AssertTrue(Session.ActiveDataModule = OldModule);
      ReadSearchSnapshotFromDataModule(OldModule, People,
        PartnershipsAvailable, SourceMetadataAvailable);
      AssertEquals(1, Length(People));
      AssertEquals('Alpha', People[0].Surname);
      AssertEquals(1, Length(People[0].Partnerships));
      AssertEquals('1950', People[0].Partnerships[0].Year);
      WriteLn(StdErr, 'Preview replaced lock and table: outcome=', Outcome,
        ' lock_moved=', LockMoved, ' writer_acquired=', Candidate.WriterAcquired,
        ' table_moved=', TableMoved, ' replacement_moved=', ReplacementMoved,
        ' attempt_error=', Candidate.AttemptError);
    finally
      if Candidate <> nil then
      begin
        LockMoved := Candidate.OriginalMoved;
        TableMoved := Candidate.TableOriginalMoved;
        ReplacementMoved := Candidate.ReplacementMoved;
      end;
      FreeAndNil(Candidate);
      ReleaseLocks;
      RestoreMovedTables;
      RestoreMovedLock;
    end;
    FreeAndNil(Session);
    for I := 0 to 2 do AssertWriterCanLock(I);

    OptionalMoved := RenameFile(TablePath(2), TablePath(2) + '.saved');
    AssertTrue('Could not set up the missing optional source.', OptionalMoved);
    AcquireExistingLocks;
    try
      AssertWriterIsBlocked(2);
      Candidate := TPreviewInstrumentedDataModule.CreateNew(nil);
      Candidate.Armed := True;
      Candidate.Mode := 5;
      Candidate.TargetFile := TablePath(1);
      Candidate.InitializeReadOnlyPersonSelection(Directory);
      AssertTrue(Candidate.SawBoundary and Candidate.WriterRejected);
      ReadSearchSnapshotFromDataModule(Candidate, People,
        PartnershipsAvailable, SourceMetadataAvailable);
      AssertEquals(1, Length(People));
      AssertEquals('Alpha', People[0].Surname);
      AssertTrue(PartnershipsAvailable);
      AssertFalse(SourceMetadataAvailable);
      FreeAndNil(Candidate);
    finally
      ReleaseLocks;
    end;
    AssertTrue('Could not restore the synthetic optional source.',
      RenameFile(TablePath(2) + '.saved', TablePath(2)));
    OptionalMoved := False;
    for I := 0 to 2 do AssertWriterCanLock(I);

    Inventory := TStringList.Create;
    if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
      Entry) = 0 then
    try
      repeat
        if (Entry.Name <> '.') and (Entry.Name <> '..') then
          Inventory.Add(Entry.Name);
      until FindNext(Entry) <> 0;
    finally
      FindClose(Entry);
    end;
    AssertEquals('Unexpected files in synthetic directory.', 7, Inventory.Count);
    AssertTrue(Inventory.IndexOf('replacement.db') >= 0);
    After.Clear;
    After.LoadFromFile(ReplacementPath);
    AssertEquals(ReplacementBefore.Size, After.Size);
    AssertTrue(CompareMem(ReplacementBefore.Memory, After.Memory, After.Size));
    for I := 0 to 2 do
    begin
      AssertTrue(Inventory.IndexOf(Names[I]) >= 0);
      AssertTrue(Inventory.IndexOf(Names[I] + '.dbparadox.lock') >= 0);
      After.Clear;
      After.LoadFromFile(TablePath(I));
      AssertEquals(Before[I].Size, After.Size);
      AssertTrue(CompareMem(Before[I].Memory, After.Memory, After.Size));
      After.Clear;
      After.LoadFromFile(TablePath(I) + '.dbparadox.lock');
      AssertEquals('The synthetic lock file must remain empty.', 0, After.Size);
    end;
  finally
    if Candidate <> nil then
      if Candidate.Mode in [6, 7] then
      begin
        LockMoved := Candidate.OriginalMoved;
        TableMoved := Candidate.TableOriginalMoved;
        ReplacementMoved := Candidate.ReplacementMoved;
      end;
    Candidate.Free;
    Session.Free;
    Writer.Free;
    ReleaseLocks;
    RestoreMovedTables;
    RestoreMovedLock;
    if OptionalMoved and
      not RenameFile(TablePath(2) + '.saved', TablePath(2)) then
      raise Exception.Create('Could not restore the synthetic optional source.');
    Inventory.Free;
    After.Free;
    ReplacementBefore.Free;
    for I := 0 to 2 do Before[I].Free;
    for I := 0 to 2 do
    begin
      Paths := TablePath(I) + '.dbparadox.lock';
      if FileExists(Paths) and not DeleteFile(Paths) then
        raise Exception.Create('Could not remove synthetic lock file.');
      Paths := TablePath(I);
      if FileExists(Paths) and not DeleteFile(Paths) then
        raise Exception.Create('Could not remove synthetic preview file.');
    end;
    if FileExists(ReplacementPath) and not DeleteFile(ReplacementPath) then
      raise Exception.Create('Could not remove synthetic replacement table.');
    if not RemoveDir(Directory) then
      raise Exception.Create('Could not remove synthetic preview directory.');
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.
  PreviewCanObserveBetweenCooperativeFamilyUpdates;
const
  ProbeVariable = 'AHNWIN52_SYNTHETIC_TENANT_PROBE';
  OutcomeVariable = 'AHNWIN52_SYNTHETIC_TENANT_OUTCOME';
  DirectoryPrefix = 'ahnwin-family-sequence-';
  Names: array[0..4] of string =
    ('AWD.DB', 'MRG.DB', 'sour2.DB', 'new-person.db', 'new-marriage.db');
var
  Id: TGUID;
  Directory, Path, TenantAnchor, PendingMarker, Expected, ResultPath,
    DirectoryName: string;
  Authorization, PublicationData: RawByteString;
  Before: array[0..4] of TMemoryStream;
  Readers: array[0..2] of TDBParadoxFamilyLock;
  OriginalMoved, ReplacementMoved: array[0..1] of Boolean;
  Writer, TenantWriter, TenantReader: TDBParadoxFamilyLock;
  Candidate: TPreviewInstrumentedDataModule;
  Session: TGenealogyTenantSession;
  Prepared, OldModule, FinalModule: TDataModule2;
  After, AlternativeBefore: TMemoryStream;
  Inventory, RecordLines, VariantLines: TStringList;
  Entry: TSearchRec;
  ProbeProcess: TProcess;
  Stream, PublicationStream: TFileStream;
  People: TSearchPeople;
  PartnershipsAvailable, SourceMetadataAvailable, FirstDone, SecondDone,
    Refused, Failed, Interrupted, InterruptionAttempted, ChildRestored: Boolean;
  I, MoveError: Integer;

  function FilePath(Index: Integer): string;
  begin
    Result := IncludeTrailingPathDelimiter(Directory) + Names[Index];
  end;

  function SavedPath(Index: Integer): string;
  begin
    Result := FilePath(Index) + '.saved';
  end;

  procedure ReleaseReaders;
  var
    Index: Integer;
  begin
    for Index := High(Readers) downto Low(Readers) do
      FreeAndNil(Readers[Index]);
  end;

  function ReplaceUnderFamilyLock(Index: Integer): Boolean;
  begin
    Result := False;
    Writer := TDBParadoxFamilyLock.Create(FilePath(Index));
    try
      AssertTrue(Writer.Locked);
      OriginalMoved[Index] := RenameFile(FilePath(Index), SavedPath(Index));
      if not OriginalMoved[Index] then
      begin
        MoveError := GetLastOSError;
        Exit;
      end;
      ReplacementMoved[Index] := RenameFile(FilePath(Index + 3), FilePath(Index));
      if not ReplacementMoved[Index] then
      begin
        MoveError := GetLastOSError;
        Exit;
      end;
      Result := True;
    finally
      FreeAndNil(Writer);
    end;
  end;

  procedure RestoreTables(InjectFailure: Boolean = False);
  var
    Index: Integer;
  begin
    for Index := 1 downto 0 do
    begin
      if ReplacementMoved[Index] then
      begin
        if not RenameFile(FilePath(Index), FilePath(Index + 3)) then
        begin
          WriteLn(StdErr, 'Synthetic replacement restore refused: error=',
            GetLastOSError);
          raise Exception.Create('Could not restore synthetic replacement.');
        end;
        ReplacementMoved[Index] := False;
        if InjectFailure and (Index = 0) then
          raise EPreviewSyntheticFailure.Create('Synthetic partial restore failure.');
      end;
      if OriginalMoved[Index] then
      begin
        if not RenameFile(SavedPath(Index), FilePath(Index)) then
        begin
          WriteLn(StdErr, 'Synthetic original restore refused: error=',
            GetLastOSError);
          raise Exception.Create('Could not restore synthetic original.');
        end;
        OriginalMoved[Index] := False;
      end;
    end;
  end;

  procedure CheckSnapshot(Module: TDataModule2;
    const Surname, MarriageYear: string);
  begin
    ReadSearchSnapshotFromDataModule(Module, People,
      PartnershipsAvailable, SourceMetadataAvailable);
    AssertEquals(1, Length(People));
    AssertEquals(Surname, People[0].Surname);
    AssertTrue(PartnershipsAvailable and SourceMetadataAvailable);
    AssertEquals(1, Length(People[0].Partnerships));
    AssertEquals(MarriageYear, People[0].Partnerships[0].Year);
  end;

  function AcquireTenantReader: TDBParadoxFamilyLock;
  begin
    Result := TDBParadoxFamilyLock.Create(TenantAnchor, True);
    if not Result.Locked then
    begin
      FreeAndNil(Result);
      raise EPreviewSyntheticRefusal.Create('Synthetic tenant anchor is absent.');
    end;
  end;

  function AcquireCleanTenantReader: TDBParadoxFamilyLock;
  begin
    Result := AcquireTenantReader;
    if FileExists(PendingMarker) then
    begin
      FreeAndNil(Result);
      raise EPreviewSyntheticRefusal.Create('Synthetic operation is incomplete.');
    end;
  end;

  procedure VerifyRestoredTables(WithRecord: Boolean = False);
  var
    Index: Integer;
    Restored: TMemoryStream;
    Found: TStringList;
    Item: TSearchRec;
  begin
    Restored := TMemoryStream.Create;
    Found := TStringList.Create;
    try
      if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
        Item) = 0 then
      try
        repeat
          if (Item.Name <> '.') and (Item.Name <> '..') then
            Found.Add(Item.Name);
        until FindNext(Item) <> 0;
      finally
        FindClose(Item);
      end;
      if WithRecord then
      begin
        AssertEquals('The restored fixture must contain only expected files.',
          11, Found.Count);
        AssertTrue(Found.IndexOf('tenant-operation.record') >= 0);
      end
      else
        AssertEquals('The restored fixture must contain only expected files.',
          10, Found.Count);
      AssertTrue(Found.IndexOf('tenant-operation.pending') >= 0);
      AssertTrue(Found.IndexOf('tenant-operation.dbparadox.lock') >= 0);
      for Index := 0 to 4 do
      begin
        AssertTrue(Found.IndexOf(Names[Index]) >= 0);
        if Index <= 2 then
          AssertTrue(Found.IndexOf(Names[Index] + '.dbparadox.lock') >= 0);
        Restored.Clear;
        Restored.LoadFromFile(FilePath(Index));
        AssertEquals(Before[Index].Size, Restored.Size);
        AssertTrue(CompareMem(Before[Index].Memory, Restored.Memory,
          Restored.Size));
      end;
    finally
      Found.Free;
      Restored.Free;
    end;
  end;

  procedure CheckFixtureFile(const APath: string; AExpected: TMemoryStream);
  var
    Actual: TMemoryStream;
  begin
    Actual := TMemoryStream.Create;
    try
      Actual.LoadFromFile(APath);
      AssertEquals(AExpected.Size, Actual.Size);
      AssertTrue(CompareMem(AExpected.Memory, Actual.Memory, Actual.Size));
    finally
      Actual.Free;
    end;
  end;

  function RecordLine(const Role, RecordName, APath: string): string;
  var
    Data: TFileStream;
    Size: Int64;
  begin
    Data := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
    try
      Size := Data.Size;
    finally
      Data.Free;
    end;
    Result := Role + '=' + RecordName + '|' + IntToStr(Size) + '|' +
      MD5Print(MD5File(APath));
  end;

  function SyntheticRecordIsValid: Boolean;
  var
    Found, Lines: TStringList;
    Item: TSearchRec;
    Index: Integer;
  begin
    Result := False;
    Found := TStringList.Create;
    Lines := TStringList.Create;
    try
      if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
        Item) = 0 then
      try
        repeat
          if (Item.Name <> '.') and (Item.Name <> '..') then
            Found.Add(Item.Name);
        until FindNext(Item) <> 0;
      finally
        FindClose(Item);
      end;
      if (Found.Count <> 11) or (Found.IndexOf(Names[0]) >= 0) or
        (Found.IndexOf('AWD.DB.saved') < 0) or
        (Found.IndexOf('tenant-operation.pending') < 0) or
        (Found.IndexOf('tenant-operation.record') < 0) or
        (Found.IndexOf('tenant-operation.dbparadox.lock') < 0) then Exit;
      for Index := 1 to 4 do
        if Found.IndexOf(Names[Index]) < 0 then Exit;
      for Index := 0 to 2 do
        if Found.IndexOf(Names[Index] + '.dbparadox.lock') < 0 then Exit;
      Lines.LoadFromFile(TenantAnchor + '.record');
      if Lines.Count <> 7 then Exit;
      if (Lines[0] <> 'AW52-SYNTHETIC-OP-1') or
        (Lines[1] <> 'operation=' + GUIDToString(Id)) then Exit;
      if Lines[2] <> RecordLine('original', 'AWD.DB.saved', SavedPath(0)) then Exit;
      if Lines[3] <> RecordLine('replacement', Names[3], FilePath(3)) then Exit;
      if Lines[4] <> RecordLine('marriage', Names[1], FilePath(1)) then Exit;
      if Lines[5] <> RecordLine('source', Names[2], FilePath(2)) then Exit;
      if Lines[6] <> RecordLine('spare-marriage', Names[4], FilePath(4)) then Exit;
      Result := True;
    finally
      Lines.Free;
      Found.Free;
    end;
  end;

  procedure BuildSyntheticRecord(Lines: TStrings);
  begin
    Lines.Add('AW52-SYNTHETIC-OP-1');
    Lines.Add('operation=' + GUIDToString(Id));
    Lines.Add(RecordLine('original', 'AWD.DB.saved', FilePath(0)));
    Lines.Add(RecordLine('replacement', Names[3], FilePath(3)));
    Lines.Add(RecordLine('marriage', Names[1], FilePath(1)));
    Lines.Add(RecordLine('source', Names[2], FilePath(2)));
    Lines.Add(RecordLine('spare-marriage', Names[4], FilePath(4)));
  end;

  function PublishedRecordIsValid(AfterFirstChange: Boolean;
    WriterAuthorized: Boolean = True; RestoreAuthorized: Boolean = False): Boolean;
  var
    Found, Lines: TStringList;
    Item: TSearchRec;
    Index: Integer;
    OriginalPath, ReplacementPath: string;
  begin
    Result := False;
    Found := TStringList.Create;
    Lines := TStringList.Create;
    try
      if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
        Item) = 0 then
      try
        repeat
          if (Item.Name <> '.') and (Item.Name <> '..') then
            Found.Add(Item.Name);
        until FindNext(Item) <> 0;
      finally
        FindClose(Item);
      end;
      if AfterFirstChange then
      begin
        if (Found.IndexOf(Names[3]) >= 0) or
          (Found.IndexOf('AWD.DB.saved') < 0) then Exit;
        if RestoreAuthorized then
        begin
          if (Found.Count <> 12) or
            (Found.IndexOf('restore-authorized') < 0) then Exit;
        end
        else if (Found.Count <> 11) or
          (Found.IndexOf('restore-authorized') >= 0) then Exit;
        OriginalPath := SavedPath(0);
        ReplacementPath := FilePath(0);
      end
      else
      begin
        if (Found.IndexOf(Names[3]) < 0) or
          (Found.IndexOf('AWD.DB.saved') >= 0) then Exit;
        if WriterAuthorized then
        begin
          if (Found.Count <> 12) or
            (Found.IndexOf('writer-authorized') < 0) then Exit;
        end
        else if (Found.Count <> 11) or
          (Found.IndexOf('writer-authorized') >= 0) then Exit;
        OriginalPath := FilePath(0);
        ReplacementPath := FilePath(3);
      end;
      if (Found.IndexOf(Names[0]) < 0) or
        (Found.IndexOf('tenant-operation.pending') < 0) or
        (Found.IndexOf('tenant-operation.record') < 0) or
        (Found.IndexOf('tenant-operation.dbparadox.lock') < 0) then Exit;
      for Index := 1 to 2 do
        if Found.IndexOf(Names[Index]) < 0 then Exit;
      if Found.IndexOf(Names[4]) < 0 then Exit;
      for Index := 0 to 2 do
        if Found.IndexOf(Names[Index] + '.dbparadox.lock') < 0 then Exit;
      Lines.LoadFromFile(TenantAnchor + '.record');
      if Lines.Count <> 7 then Exit;
      if (Lines[0] <> 'AW52-SYNTHETIC-OP-1') or
        (Lines[1] <> 'operation=' + GUIDToString(Id)) then Exit;
      if Lines[2] <> RecordLine('original', 'AWD.DB.saved', OriginalPath) then Exit;
      if Lines[3] <> RecordLine('replacement', Names[3], ReplacementPath) then Exit;
      if Lines[4] <> RecordLine('marriage', Names[1], FilePath(1)) then Exit;
      if Lines[5] <> RecordLine('source', Names[2], FilePath(2)) then Exit;
      if Lines[6] <> RecordLine('spare-marriage', Names[4], FilePath(4)) then Exit;
      Result := True;
    finally
      Lines.Free;
      Found.Free;
    end;
  end;

  procedure SaveSyntheticRecord(Lines: TStrings);
  begin
    TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
    try
      Writer := TDBParadoxFamilyLock.Create(FilePath(0));
      try
        AssertTrue(TenantWriter.Locked and Writer.Locked);
        Lines.SaveToFile(TenantAnchor + '.record');
      finally
        FreeAndNil(Writer);
      end;
    finally
      FreeAndNil(TenantWriter);
    end;
  end;

  procedure RemoveSyntheticRecord;
  begin
    TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
    try
      Writer := TDBParadoxFamilyLock.Create(FilePath(0));
      try
        AssertTrue(TenantWriter.Locked and Writer.Locked);
        AssertTrue(DeleteFile(TenantAnchor + '.record'));
      finally
        FreeAndNil(Writer);
      end;
    finally
      FreeAndNil(TenantWriter);
    end;
  end;

  procedure ToggleFixtureByte(const APath: string);
  var
    Data: TFileStream;
    Value: Byte;
  begin
    TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
    try
      Writer := TDBParadoxFamilyLock.Create(FilePath(0));
      try
        AssertTrue(TenantWriter.Locked and Writer.Locked);
        Data := TFileStream.Create(APath, fmOpenReadWrite or fmShareExclusive);
        try
          AssertTrue(Data.Size > 0);
          Data.Position := Data.Size - 1;
          Value := 0;
          Data.ReadBuffer(Value, 1);
          Value := Value xor 1;
          Data.Position := Data.Size - 1;
          Data.WriteBuffer(Value, 1);
        finally
          Data.Free;
        end;
      finally
        FreeAndNil(Writer);
      end;
    finally
      FreeAndNil(TenantWriter);
    end;
  end;

  procedure InspectPartialInventory(WithAlternative: Boolean);
  var
    Found: TStringList;
    Item: TSearchRec;
    Index: Integer;
    Shape, ExpectedShape: string;
    HasCore: Boolean;
    Rejected: Boolean;
  begin
    Found := TStringList.Create;
    try
      if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
        Item) = 0 then
      try
        repeat
          if (Item.Name <> '.') and (Item.Name <> '..') then
            Found.Add(Item.Name);
        until FindNext(Item) <> 0;
      finally
        FindClose(Item);
      end;
      HasCore := (Found.IndexOf('tenant-operation.pending') >= 0) and
        (Found.IndexOf('tenant-operation.dbparadox.lock') >= 0) and
        (Found.IndexOf('AWD.DB.saved') >= 0) and (Found.IndexOf(Names[0]) < 0);
      for Index := 1 to 4 do
        HasCore := HasCore and (Found.IndexOf(Names[Index]) >= 0);
      for Index := 0 to 2 do
        HasCore := HasCore and
          (Found.IndexOf(Names[Index] + '.dbparadox.lock') >= 0);
      Shape := 'unrecognized';
      if HasCore and (Found.Count = 10) then
        Shape := 'partial-layout'
      else if HasCore and (Found.Count = 11) and
        (Found.IndexOf('alternative.db') >= 0) then
        Shape := 'ambiguous-extra';
      if WithAlternative then ExpectedShape := 'ambiguous-extra'
      else ExpectedShape := 'partial-layout';
      AssertEquals(ExpectedShape, Shape);
      Rejected := False;
      try
        if FileExists(PendingMarker) then
          raise EPreviewSyntheticRefusal.Create(
            'Synthetic inventory has no verified recovery record.');
      except
        on EPreviewSyntheticRefusal do Rejected := True;
      end;
      AssertTrue('The inventory alone must not authorize recovery.', Rejected);
    finally
      Found.Free;
    end;
  end;

  procedure AssertTenantWriterCanLock;
  var
    Probe: TDBParadoxFamilyLock;
  begin
    Probe := TDBParadoxFamilyLock.Create(TenantAnchor);
    try
      AssertTrue(Probe.Locked);
    finally
      Probe.Free;
    end;
  end;

  procedure AssertTenantWriterIsBlocked;
  var
    Probe: TDBParadoxFamilyLock;
    Blocked: Boolean;
  begin
    Probe := nil;
    Blocked := False;
    try
      try
        Probe := TDBParadoxFamilyLock.Create(TenantAnchor);
      except
        on EDBParadoxFamilyLockError do Blocked := True;
      end;
    finally
      Probe.Free;
    end;
    AssertTrue('The tenant reader must exclude the tenant writer.', Blocked);
  end;

  procedure RunChild(const Outcome: string);
  var
    EnvironmentIndex: Integer;
    AuthPath: string;
    AuthStream: TFileStream;
    AuthCreated: Boolean;
    Token: RawByteString;
  begin
    ResultPath := IncludeTrailingPathDelimiter(Directory) + Outcome + '.done';
    AssertFalse(FileExists(ResultPath));
    AuthCreated := False;
    AuthPath := IncludeTrailingPathDelimiter(Directory) + 'restore-authorized';
    try
      if (Outcome = 'restore-invalid') or (Outcome = 'restore-attempt') then
      begin
        AssertFalse(FileExists(AuthPath));
        Token := RawByteString(GUIDToString(Id));
        AuthStream := TFileStream.Create(AuthPath, fmCreate);
        AuthCreated := True;
        try
          AuthStream.WriteBuffer(Token[1], Length(Token));
        finally
          AuthStream.Free;
        end;
      end;
      ProbeProcess := TProcess.Create(nil);
      try
        ProbeProcess.Executable := ExpandFileName(ParamStr(0));
        ProbeProcess.Parameters.Add(
          '--suite=TTestAHW52ReadOnlyPersonSearch.PreviewCanObserveBetweenCooperativeFamilyUpdates');
        ProbeProcess.Parameters.Add('--format=plain');
        for EnvironmentIndex := 1 to GetEnvironmentVariableCount do
          ProbeProcess.Environment.Add(GetEnvironmentString(EnvironmentIndex));
        ProbeProcess.Environment.Values[ProbeVariable] := Directory;
        ProbeProcess.Environment.Values[OutcomeVariable] := Outcome;
        ProbeProcess.Options := [poWaitOnExit];
        ProbeProcess.Execute;
        AssertEquals('The separate tenant-anchor probe failed.', 0,
          ProbeProcess.ExitStatus);
        AssertTrue('The selected child test must confirm its result.',
          FileExists(ResultPath));
        AssertTrue(DeleteFile(ResultPath));
      finally
        FreeAndNil(ProbeProcess);
      end;
    finally
      if AuthCreated and FileExists(AuthPath) and not DeleteFile(AuthPath) then
        raise Exception.Create('Could not remove synthetic restore authorization.');
    end;
  end;

  procedure CheckRejectedRestore;
  var
    BeforeNames, AfterNames: TStringList;
    Copies: array of TMemoryStream;
    Item: TSearchRec;
    Index: Integer;

    procedure ReadNames(NamesFound: TStringList);
    begin
      if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
        Item) = 0 then
      try
        repeat
          if (Item.Name <> '.') and (Item.Name <> '..') then
            NamesFound.Add(Item.Name);
        until FindNext(Item) <> 0;
      finally
        FindClose(Item);
      end;
      NamesFound.Sort;
    end;

  begin
    Copies := nil;
    BeforeNames := TStringList.Create;
    AfterNames := TStringList.Create;
    try
      ToggleFixtureByte(SavedPath(0));
      try
        ReadNames(BeforeNames);
        AssertEquals(11, BeforeNames.Count);
        SetLength(Copies, BeforeNames.Count);
        for Index := 0 to BeforeNames.Count - 1 do
        begin
          Copies[Index] := TMemoryStream.Create;
          Copies[Index].LoadFromFile(IncludeTrailingPathDelimiter(Directory) +
            BeforeNames[Index]);
        end;
        RunChild('restore-invalid');
        ReadNames(AfterNames);
        AssertEquals(BeforeNames.Text, AfterNames.Text);
        for Index := 0 to BeforeNames.Count - 1 do
          CheckFixtureFile(IncludeTrailingPathDelimiter(Directory) +
            BeforeNames[Index], Copies[Index]);
      finally
        ToggleFixtureByte(SavedPath(0));
      end;
    finally
      for Index := 0 to High(Copies) do Copies[Index].Free;
      AfterNames.Free;
      BeforeNames.Free;
    end;
  end;

  function RunInterruptedWriter(const WriterMode: string;
    ExpectPreflightRefusal: Boolean = False): Boolean;
  var
    EnvironmentIndex, Status: Integer;
  begin
    AssertFalse(FileExists(IncludeTrailingPathDelimiter(Directory) +
      'writer-interrupted.done'));
    AssertFalse(FileExists(IncludeTrailingPathDelimiter(Directory) +
      'writer-refused.done'));
    Path := IncludeTrailingPathDelimiter(Directory) + 'writer-authorized';
    AssertFalse(FileExists(Path));
    Authorization := RawByteString(GUIDToString(Id));
    Stream := TFileStream.Create(Path, fmCreate);
    try
      Stream.WriteBuffer(Authorization[1], Length(Authorization));
    finally
      Stream.Free;
    end;
    ProbeProcess := TProcess.Create(nil);
    try
      ProbeProcess.Executable := ExpandFileName(ParamStr(0));
      ProbeProcess.Parameters.Add(
        '--suite=TTestAHW52ReadOnlyPersonSearch.PreviewCanObserveBetweenCooperativeFamilyUpdates');
      ProbeProcess.Parameters.Add('--format=plain');
      for EnvironmentIndex := 1 to GetEnvironmentVariableCount do
        ProbeProcess.Environment.Add(GetEnvironmentString(EnvironmentIndex));
      ProbeProcess.Environment.Values[ProbeVariable] := Directory;
      ProbeProcess.Environment.Values[OutcomeVariable] := WriterMode;
      ProbeProcess.Options := [poWaitOnExit];
      InterruptionAttempted := True;
      ProbeProcess.Execute;
      Status := ProbeProcess.ExitStatus;
    finally
      FreeAndNil(ProbeProcess);
      if FileExists(Path) and not DeleteFile(Path) then
        raise Exception.Create('Could not remove synthetic writer authorization.');
    end;
    OriginalMoved[0] := FileExists(SavedPath(0));
    ReplacementMoved[0] := OriginalMoved[0] and FileExists(FilePath(0)) and
      not FileExists(FilePath(3));
    if (WriterMode = 'writer-publish-partial') or
      (WriterMode = 'writer-publish-complete') then
    begin
      AssertEquals('The writer must exit during synthetic publication.', 74, Status);
      AssertFalse(OriginalMoved[0] or ReplacementMoved[0]);
      ResultPath := IncludeTrailingPathDelimiter(Directory) +
        'writer-publication.done';
      AssertTrue(FileExists(ResultPath));
      AssertTrue(DeleteFile(ResultPath));
      Result := True;
      Exit;
    end;
    Result := FileExists(IncludeTrailingPathDelimiter(Directory) +
      'writer-interrupted.done');
    if Result then
    begin
      AssertFalse('Incomplete publication must be refused before mutation.',
        ExpectPreflightRefusal);
      AssertEquals('The writer must exit abruptly at the boundary.', 73, Status);
      AssertTrue(OriginalMoved[0] and ReplacementMoved[0]);
      ResultPath := IncludeTrailingPathDelimiter(Directory) +
        'writer-interrupted.done';
    end
    else
    begin
      AssertEquals('The refused writer probe must exit normally.', 0, Status);
      if ExpectPreflightRefusal then
        ResultPath := IncludeTrailingPathDelimiter(Directory) +
          'writer-record-refused.done'
      else
        ResultPath := IncludeTrailingPathDelimiter(Directory) + 'writer-refused.done';
      AssertTrue('The writer must report the OS refusal.', FileExists(ResultPath));
    end;
    AssertTrue(DeleteFile(ResultPath));
  end;

  procedure VerifyPublicationRefusalAndCleanup;
  begin
    AssertFalse(OriginalMoved[0] or ReplacementMoved[0]);
    AssertTrue(FileExists(PendingMarker));
    Refused := False;
    try
      TenantReader := AcquireCleanTenantReader;
    except
      on EPreviewSyntheticRefusal do Refused := True;
    end;
    AssertTrue('The marker must block readers after refusal.', Refused);
    AssertTrue(TenantReader = nil);
    AssertTrue(Session.ActiveDataModule = OldModule);
    CheckSnapshot(OldModule, 'Alpha', '1950');
    if FileExists(TenantAnchor + '.record') then RemoveSyntheticRecord;
    TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
    try
      Writer := TDBParadoxFamilyLock.Create(FilePath(0));
      try
        AssertTrue(TenantWriter.Locked and Writer.Locked);
        VerifyRestoredTables;
        AssertTrue(DeleteFile(PendingMarker));
      finally
        FreeAndNil(Writer);
      end;
    finally
      FreeAndNil(TenantWriter);
    end;
    InterruptionAttempted := False;
  end;

  procedure CheckRefusedPublication;
  begin
    AssertFalse('Incomplete publication must not start a family change.',
      RunInterruptedWriter('writer-record', True));
    VerifyPublicationRefusalAndCleanup;
  end;

begin
  Directory := GetEnvironmentVariable(ProbeVariable);
  if Directory <> '' then
  begin
    Expected := GetEnvironmentVariable(OutcomeVariable);
    AssertTrue((Expected = 'reader-blocked') or
      (Expected = 'reader-available') or (Expected = 'reader-failure') or
      (Expected = 'writer-blocked') or (Expected = 'writer-available') or
      (Expected = 'writer-interrupted') or (Expected = 'writer-marked') or
      (Expected = 'writer-record') or (Expected = 'writer-publish-partial') or
      (Expected = 'writer-publish-complete') or (Expected = 'writer-publish-change') or
      (Expected = 'reader-pending') or
      (Expected = 'inspect-partial') or (Expected = 'inspect-ambiguous') or
      (Expected = 'record-valid') or (Expected = 'record-invalid') or
      (Expected = 'published-valid') or (Expected = 'published-invalid') or
      (Expected = 'publication-partial') or (Expected = 'publication-complete') or
      (Expected = 'restore-invalid') or (Expected = 'restore-attempt'));
    Directory := ExpandFileName(Directory);
    DirectoryName := ExtractFileName(Directory);
    AssertTrue(SameText(ExtractFileDir(Directory),
      ExcludeTrailingPathDelimiter(ExpandFileName(GetTempDir(False)))));
    AssertEquals(DirectoryPrefix, Copy(DirectoryName, 1, Length(DirectoryPrefix)));
    Id := StringToGUID(Copy(DirectoryName, Length(DirectoryPrefix) + 1, MaxInt));
    AssertEquals(DirectoryPrefix + GUIDToString(Id), DirectoryName);
    TenantAnchor := IncludeTrailingPathDelimiter(Directory) + 'tenant-operation';
    PendingMarker := TenantAnchor + '.pending';
    AssertTrue(FileExists(TenantAnchor + '.dbparadox.lock'));
    if (Expected = 'inspect-partial') or (Expected = 'inspect-ambiguous') or
      (Expected = 'record-valid') or (Expected = 'record-invalid') then
    begin
      AssertTrue(FileExists(FilePath(1)));
      AssertTrue(FileExists(FilePath(2)));
    end
    else
      for I := 0 to 2 do AssertTrue(FileExists(FilePath(I)));
    TenantReader := nil;
    TenantWriter := nil;
    Candidate := nil;
    ProbeProcess := nil;
    Writer := nil;
    if (Expected = 'restore-invalid') or (Expected = 'restore-attempt') then
    begin
      Path := IncludeTrailingPathDelimiter(Directory) + 'restore-authorized';
      AssertTrue(FileExists(Path));
      Stream := TFileStream.Create(Path, fmOpenRead or fmShareDenyNone);
      try
        AssertEquals(Length(GUIDToString(Id)), Stream.Size);
        SetLength(Authorization, Stream.Size);
        Stream.ReadBuffer(Authorization[1], Length(Authorization));
        AssertEquals(GUIDToString(Id), string(Authorization));
      finally
        Stream.Free;
      end;
      TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
      try
        AssertTrue(TenantWriter.Locked);
        Writer := TDBParadoxFamilyLock.Create(FilePath(0));
        try
          AssertTrue(Writer.Locked);
          Refused := not PublishedRecordIsValid(True, True, True);
          AssertEquals(Expected = 'restore-invalid', Refused);
          if not Refused then
          begin
            if not RenameFile(FilePath(0), FilePath(3)) then
              WriteLn(StdErr, 'Separate synthetic replacement move refused: error=',
                GetLastOSError)
            else if not RenameFile(SavedPath(0), FilePath(0)) then
              WriteLn(StdErr, 'Separate synthetic original move refused: error=',
                GetLastOSError);
          end;
          AssertTrue(FileExists(PendingMarker));
        finally
          FreeAndNil(Writer);
        end;
      finally
        FreeAndNil(TenantWriter);
      end;
      ResultPath := IncludeTrailingPathDelimiter(Directory) + Expected + '.done';
      AssertFalse(FileExists(ResultPath));
      Stream := TFileStream.Create(ResultPath, fmCreate);
      Stream.Free;
      Exit;
    end;
    if (Expected = 'record-valid') or (Expected = 'record-invalid') or
      (Expected = 'published-valid') or (Expected = 'published-invalid') or
      (Expected = 'publication-partial') or (Expected = 'publication-complete') then
    begin
      TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
      try
        AssertTrue(TenantWriter.Locked);
        Writer := TDBParadoxFamilyLock.Create(FilePath(0));
        try
          AssertTrue(Writer.Locked);
          if (Expected = 'publication-partial') or
            (Expected = 'publication-complete') then
          begin
            AssertEquals(Expected = 'publication-complete',
              PublishedRecordIsValid(False, False));
            AssertTrue(FileExists(PendingMarker));
            AssertTrue(FileExists(TenantAnchor + '.record'));
            if Expected = 'publication-partial' then
            begin
              RecordLines := TStringList.Create;
              try
                RecordLines.LoadFromFile(TenantAnchor + '.record');
                AssertTrue((RecordLines.Count >= 2) and (RecordLines.Count < 7));
                AssertEquals('AW52-SYNTHETIC-OP-1', RecordLines[0]);
                AssertEquals('operation=' + GUIDToString(Id), RecordLines[1]);
              finally
                RecordLines.Free;
              end;
            end;
          end
          else if (Expected = 'published-valid') or (Expected = 'published-invalid') then
            AssertEquals(Expected = 'published-valid', PublishedRecordIsValid(True))
          else
            AssertEquals(Expected = 'record-valid', SyntheticRecordIsValid);
        finally
          FreeAndNil(Writer);
        end;
      finally
        FreeAndNil(TenantWriter);
      end;
      ResultPath := IncludeTrailingPathDelimiter(Directory) + Expected + '.done';
      AssertFalse(FileExists(ResultPath));
      Stream := TFileStream.Create(ResultPath, fmCreate);
      Stream.Free;
      Exit;
    end;
    if (Expected = 'inspect-partial') or (Expected = 'inspect-ambiguous') then
    begin
      TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
      try
        AssertTrue(TenantWriter.Locked);
        Writer := TDBParadoxFamilyLock.Create(FilePath(0));
        try
          AssertTrue(Writer.Locked);
          InspectPartialInventory(Expected = 'inspect-ambiguous');
        finally
          FreeAndNil(Writer);
        end;
      finally
        FreeAndNil(TenantWriter);
      end;
      ResultPath := IncludeTrailingPathDelimiter(Directory) + Expected + '.done';
      AssertFalse(FileExists(ResultPath));
      Stream := TFileStream.Create(ResultPath, fmCreate);
      Stream.Free;
      Exit;
    end;
    if (Expected = 'writer-interrupted') or (Expected = 'writer-marked') or
      (Expected = 'writer-record') or (Expected = 'writer-publish-partial') or
      (Expected = 'writer-publish-complete') or (Expected = 'writer-publish-change') then
    begin
      Path := IncludeTrailingPathDelimiter(Directory) + 'writer-authorized';
      AssertTrue(FileExists(Path));
      Stream := TFileStream.Create(Path, fmOpenRead or fmShareDenyNone);
      try
        AssertEquals(Length(GUIDToString(Id)), Stream.Size);
        SetLength(Authorization, Stream.Size);
        Stream.ReadBuffer(Authorization[1], Length(Authorization));
        AssertEquals(GUIDToString(Id), string(Authorization));
      finally
        Stream.Free;
      end;
      AssertTrue(FileExists(FilePath(3)));
      AssertFalse(FileExists(SavedPath(0)));
      TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
      try
        AssertTrue(TenantWriter.Locked);
        if (Expected = 'writer-marked') or (Expected = 'writer-record') or
          (Expected = 'writer-publish-partial') or
          (Expected = 'writer-publish-complete') or
          (Expected = 'writer-publish-change') then
        begin
          AssertFalse(FileExists(PendingMarker));
          Stream := TFileStream.Create(PendingMarker, fmCreate);
          Stream.Free;
        end;
        if (Expected = 'writer-publish-partial') or
          (Expected = 'writer-publish-complete') or
          (Expected = 'writer-publish-change') then
        begin
          Writer := TDBParadoxFamilyLock.Create(FilePath(0));
          AssertTrue(Writer.Locked);
          AssertFalse(FileExists(TenantAnchor + '.record'));
          RecordLines := TStringList.Create;
          BuildSyntheticRecord(RecordLines);
          PublicationData := RawByteString(RecordLines.Text);
          AssertTrue(Length(PublicationData) > 2);
          PublicationStream := TFileStream.Create(TenantAnchor + '.record', fmCreate);
          if Expected = 'writer-publish-partial' then
            PublicationStream.WriteBuffer(PublicationData[1], Length(PublicationData) div 2)
          else
          begin
            PublicationStream.WriteBuffer(PublicationData[1], Length(PublicationData));
            PublicationStream.Free;
          end;
          if Expected <> 'writer-publish-change' then
          begin
            ResultPath := IncludeTrailingPathDelimiter(Directory) +
              'writer-publication.done';
            AssertFalse(FileExists(ResultPath));
            Stream := TFileStream.Create(ResultPath, fmCreate);
            Stream.Free;
            Halt(74);
          end;
          AssertTrue('The writer must validate its record before changing a table.',
            PublishedRecordIsValid(False));
          FreeAndNil(Writer);
          FreeAndNil(RecordLines);
        end;
        if Expected = 'writer-record' then
        begin
          Writer := TDBParadoxFamilyLock.Create(FilePath(0));
          try
            AssertTrue(Writer.Locked);
            Refused := not PublishedRecordIsValid(False);
          finally
            FreeAndNil(Writer);
          end;
          if Refused then
          begin
            ResultPath := IncludeTrailingPathDelimiter(Directory) +
              'writer-record-refused.done';
            AssertFalse(FileExists(ResultPath));
            Stream := TFileStream.Create(ResultPath, fmCreate);
            Stream.Free;
            Exit;
          end;
        end;
        if ReplaceUnderFamilyLock(0) then
        begin
          RunChild('reader-blocked');
          AssertTrue(TenantWriter.Locked);
          ResultPath := IncludeTrailingPathDelimiter(Directory) +
            'writer-interrupted.done';
          AssertFalse(FileExists(ResultPath));
          Stream := TFileStream.Create(ResultPath, fmCreate);
          Stream.Free;
          Halt(73);
        end;
        WriteLn(StdErr, 'Interrupted writer synthetic move refused: error=',
          MoveError);
        ResultPath := IncludeTrailingPathDelimiter(Directory) +
          'writer-refused.done';
        AssertFalse(FileExists(ResultPath));
        Stream := TFileStream.Create(ResultPath, fmCreate);
        Stream.Free;
      finally
        TenantWriter.Free;
      end;
      Exit;
    end;
    if Expected = 'reader-pending' then
    begin
      Refused := False;
      try
        TenantReader := AcquireCleanTenantReader;
      except
        on EPreviewSyntheticRefusal do Refused := True;
      end;
      AssertTrue('The marker must block the separate reader.', Refused);
      AssertTrue(TenantReader = nil);
      ResultPath := IncludeTrailingPathDelimiter(Directory) + Expected + '.done';
      AssertFalse(FileExists(ResultPath));
      Stream := TFileStream.Create(ResultPath, fmCreate);
      Stream.Free;
      Exit;
    end;
    Refused := False;
    try
      try
        if Copy(Expected, 1, 6) = 'reader' then
          TenantReader := AcquireTenantReader
        else
          TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
      except
        on EDBParadoxFamilyLockError do Refused := True;
      end;
      if (Expected = 'reader-blocked') or (Expected = 'writer-blocked') then
        AssertTrue('The child must be refused while the parent holds the lock.',
          Refused)
      else
      begin
        AssertFalse('The child must acquire the released lock.', Refused);
        if Expected = 'writer-available' then
          AssertTrue((TenantWriter <> nil) and TenantWriter.Locked)
        else
        begin
          AssertTrue((TenantReader <> nil) and TenantReader.Locked);
          Candidate := TPreviewInstrumentedDataModule.CreateNew(nil);
          if Expected = 'reader-failure' then
          begin
            Candidate.Armed := True;
            Candidate.Mode := 2;
            Failed := False;
            try
              Candidate.InitializeReadOnlyPersonSelection(Directory);
            except
              on EPreviewSyntheticFailure do Failed := True;
            end;
            AssertTrue('The child preview failure must be reached.', Failed);
          end
          else
          begin
            Candidate.InitializeReadOnlyPersonSelection(Directory);
            CheckSnapshot(Candidate, 'Beta', '1965');
          end;
        end;
      end;
    finally
      Candidate.Free;
      TenantReader.Free;
      TenantWriter.Free;
    end;
    ResultPath := IncludeTrailingPathDelimiter(Directory) + Expected + '.done';
    AssertFalse(FileExists(ResultPath));
    Stream := TFileStream.Create(ResultPath, fmCreate);
    Stream.Free;
    Exit;
  end;

  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    DirectoryPrefix + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  TenantAnchor := IncludeTrailingPathDelimiter(Directory) + 'tenant-operation';
  PendingMarker := TenantAnchor + '.pending';
  for I := 0 to 4 do Before[I] := nil;
  for I := 0 to 2 do Readers[I] := nil;
  for I := 0 to 1 do
  begin
    OriginalMoved[I] := False;
    ReplacementMoved[I] := False;
  end;
  Writer := nil;
  TenantWriter := nil;
  TenantReader := nil;
  Candidate := nil;
  Session := nil;
  FinalModule := nil;
  After := nil;
  AlternativeBefore := nil;
  Inventory := nil;
  RecordLines := nil;
  VariantLines := nil;
  ProbeProcess := nil;
  FirstDone := False;
  SecondDone := False;
  MoveError := 0;
  InterruptionAttempted := False;
  try
    WriteSyntheticPreviewTable(FilePath(0), '1980', '', '', 'DBWINUS0', 'Alpha');
    WriteSyntheticMarriageTable(FilePath(1), '1950');
    WriteSyntheticSourceTable(FilePath(2), $16, 4);
    WriteSyntheticPreviewTable(FilePath(3), '1980', '', '', 'DBWINUS0', 'Beta');
    WriteSyntheticMarriageTable(FilePath(4), '1965');
    for I := 0 to 4 do
    begin
      Before[I] := TMemoryStream.Create;
      Before[I].LoadFromFile(FilePath(I));
    end;
    for I := 0 to 2 do
    begin
      Writer := TDBParadoxFamilyLock.Create(FilePath(I));
      FreeAndNil(Writer);
    end;
    Session := TGenealogyTenantSession.Create;
    Prepared := Session.PrepareReadOnlyTenant(Directory);
    OldModule := Prepared;
    Session.ActivatePreparedTenant(Prepared);
    AssertTrue(Prepared = nil);
    CheckSnapshot(OldModule, 'Alpha', '1950');

    FirstDone := ReplaceUnderFamilyLock(0);
    if FirstDone then
    begin
      try
        for I := 0 to 2 do
        begin
          Readers[I] := TDBParadoxFamilyLock.Create(FilePath(I), True);
          AssertTrue(Readers[I].Locked);
        end;
        Candidate := TPreviewInstrumentedDataModule.CreateNew(nil);
        Candidate.Armed := True;
        Candidate.Mode := 5;
        Candidate.TargetFile := FilePath(1);
        Candidate.InitializeReadOnlyPersonSelection(Directory);
        AssertEquals(1, Candidate.CallbackCount);
        AssertTrue(Candidate.SawBoundary);
        AssertTrue('The second family writer is excluded during the read.',
          Candidate.WriterRejected);
        CheckSnapshot(Candidate, 'Beta', '1950');
        AssertTrue(Session.ActiveDataModule = OldModule);
        CheckSnapshot(OldModule, 'Alpha', '1950');
      finally
        FreeAndNil(Candidate);
        ReleaseReaders;
      end;
      SecondDone := ReplaceUnderFamilyLock(1);
      if SecondDone then
      begin
        FinalModule := TDataModule2.CreateNew(nil);
        FinalModule.InitializeReadOnlyPersonSelection(Directory);
        CheckSnapshot(FinalModule, 'Beta', '1965');
        FreeAndNil(FinalModule);
      end;
    end;
    AssertTrue(Session.ActiveDataModule = OldModule);
    CheckSnapshot(OldModule, 'Alpha', '1950');
    WriteLn(StdErr, 'Preview between cooperative family updates: first=',
      FirstDone, ' second=', SecondDone, ' attempt_error=', MoveError);
    RestoreTables;

    Refused := False;
    try
      TenantReader := AcquireTenantReader;
    except
      on EPreviewSyntheticRefusal do Refused := True;
    end;
    AssertTrue('A missing tenant anchor must fail closed.', Refused);
    AssertFalse(FileExists(TenantAnchor + '.dbparadox.lock'));
    AssertTrue(Session.ActiveDataModule = OldModule);
    CheckSnapshot(OldModule, 'Alpha', '1950');

    with TFileStream.Create(TenantAnchor + '.dbparadox.lock', fmCreate) do Free;
    Failed := False;
    TenantReader := AcquireTenantReader;
    try
      AssertTenantWriterIsBlocked;
      Candidate := TPreviewInstrumentedDataModule.CreateNew(nil);
      Candidate.Armed := True;
      Candidate.Mode := 2;
      try
        Candidate.InitializeReadOnlyPersonSelection(Directory);
      except
        on EPreviewSyntheticFailure do Failed := True;
      end;
      AssertTrue('The injected preview failure must be reached.', Failed);
    finally
      FreeAndNil(Candidate);
      FreeAndNil(TenantReader);
    end;
    AssertTenantWriterCanLock;
    AssertTrue(Session.ActiveDataModule = OldModule);
    CheckSnapshot(OldModule, 'Alpha', '1950');

    FirstDone := False;
    SecondDone := False;
    MoveError := 0;
    TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
    try
      AssertTrue(TenantWriter.Locked);
      FirstDone := ReplaceUnderFamilyLock(0);
      if FirstDone then
      begin
        Refused := False;
        try
          TenantReader := AcquireTenantReader;
        except
          on EDBParadoxFamilyLockError do Refused := True;
        end;
        AssertTrue('A reader between family updates must be refused.', Refused);
        AssertTrue(TenantReader = nil);
        RunChild('reader-blocked');
        AssertTrue(TenantWriter.Locked);
        AssertTrue(Session.ActiveDataModule = OldModule);
        CheckSnapshot(OldModule, 'Alpha', '1950');
        SecondDone := ReplaceUnderFamilyLock(1);
      end;
    finally
      FreeAndNil(TenantReader);
      FreeAndNil(TenantWriter);
    end;
    if FirstDone and SecondDone then
    begin
      RunChild('reader-available');
      RunChild('reader-failure');
      AssertTenantWriterCanLock;
      TenantReader := AcquireTenantReader;
      try
        AssertTenantWriterIsBlocked;
        RunChild('writer-blocked');
        AssertTrue(TenantReader.Locked);
        FinalModule := TDataModule2.CreateNew(nil);
        FinalModule.InitializeReadOnlyPersonSelection(Directory);
        CheckSnapshot(FinalModule, 'Beta', '1965');
      finally
        FreeAndNil(FinalModule);
        FreeAndNil(TenantReader);
      end;
      AssertTenantWriterCanLock;
      RunChild('writer-available');
    end;
    AssertTrue(Session.ActiveDataModule = OldModule);
    CheckSnapshot(OldModule, 'Alpha', '1950');
    WriteLn(StdErr, 'Preview tenant operation lease: first=', FirstDone,
      ' second=', SecondDone, ' attempt_error=', MoveError);
    RestoreTables;

    Interrupted := RunInterruptedWriter('writer-interrupted');
    if Interrupted then
    begin
      TenantReader := AcquireTenantReader;
      try
        FinalModule := TDataModule2.CreateNew(nil);
        FinalModule.InitializeReadOnlyPersonSelection(Directory);
        CheckSnapshot(FinalModule, 'Beta', '1950');
      finally
        FreeAndNil(FinalModule);
        FreeAndNil(TenantReader);
      end;
      AssertTenantWriterCanLock;
    end;
    AssertTrue(Session.ActiveDataModule = OldModule);
    CheckSnapshot(OldModule, 'Alpha', '1950');
    WriteLn(StdErr, 'Preview interrupted tenant writer: interrupted=',
      Interrupted);
    RestoreTables;
    InterruptionAttempted := False;

    RecordLines := TStringList.Create;
    BuildSyntheticRecord(RecordLines);
    AssertTrue(RunInterruptedWriter('writer-publish-partial'));
    RunChild('publication-partial');
    RunChild('reader-pending');
    VerifyPublicationRefusalAndCleanup;
    AssertTrue(RunInterruptedWriter('writer-publish-complete'));
    RunChild('publication-complete');
    RunChild('reader-pending');
    VerifyPublicationRefusalAndCleanup;
    Interrupted := RunInterruptedWriter('writer-publish-change');
    AssertTrue(FileExists(PendingMarker));
    AssertTrue(FileExists(TenantAnchor + '.record'));
    if Interrupted then
    begin
      RunChild('published-valid');
      RunChild('reader-pending');
      CheckFixtureFile(SavedPath(0), Before[0]);
      CheckFixtureFile(FilePath(0), Before[3]);
      CheckRejectedRestore;
      RunChild('published-valid');
      After := TMemoryStream.Create;
      After.LoadFromFile(TenantAnchor + '.record');
      RunChild('restore-attempt');
      OriginalMoved[0] := FileExists(SavedPath(0));
      ReplacementMoved[0] := OriginalMoved[0] and FileExists(FilePath(0)) and
        not FileExists(FilePath(3));
      ChildRestored := not OriginalMoved[0] and FileExists(FilePath(0)) and
        FileExists(FilePath(3));
      AssertTrue('The separate restore must leave a recognized fixture.',
        ChildRestored or OriginalMoved[0]);
      if ChildRestored then RunChild('reader-pending');
      WriteLn(StdErr, 'Separate synthetic restore: restored=', ChildRestored);
    end;
    AssertTrue(Session.ActiveDataModule = OldModule);
    CheckSnapshot(OldModule, 'Alpha', '1950');
    TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
    try
      AssertTrue(TenantWriter.Locked);
      Writer := TDBParadoxFamilyLock.Create(FilePath(0));
      try
        AssertTrue(Writer.Locked);
        RestoreTables;
        VerifyRestoredTables(True);
        if Assigned(After) then CheckFixtureFile(TenantAnchor + '.record', After);
        AssertTrue(DeleteFile(TenantAnchor + '.record'));
        AssertTrue(DeleteFile(PendingMarker));
      finally
        FreeAndNil(Writer);
      end;
    finally
      FreeAndNil(TenantWriter);
    end;
    WriteLn(StdErr, 'Writer-published record after first family change: interrupted=',
      Interrupted);
    FreeAndNil(After);
    InterruptionAttempted := False;
    CheckRefusedPublication;
    VariantLines := TStringList.Create;
    VariantLines.Assign(RecordLines);
    VariantLines.Delete(6);
    SaveSyntheticRecord(VariantLines);
    CheckRefusedPublication;
    SaveSyntheticRecord(RecordLines);
    Interrupted := RunInterruptedWriter('writer-record');
    AssertTrue('The incomplete-operation marker must remain.', FileExists(PendingMarker));
    if Interrupted then
    begin
      RunChild('published-valid');
      RemoveSyntheticRecord;
      RunChild('published-invalid');
      SaveSyntheticRecord(VariantLines);
      RunChild('published-invalid');
      SaveSyntheticRecord(RecordLines);
      ToggleFixtureByte(SavedPath(0));
      try
        RunChild('published-invalid');
      finally
        ToggleFixtureByte(SavedPath(0));
      end;
      ToggleFixtureByte(FilePath(0));
      try
        RunChild('published-invalid');
      finally
        ToggleFixtureByte(FilePath(0));
      end;
      RunChild('published-valid');
      CheckFixtureFile(SavedPath(0), Before[0]);
      CheckFixtureFile(FilePath(0), Before[3]);
    end;
    RemoveSyntheticRecord;
    Refused := False;
    try
      TenantReader := AcquireCleanTenantReader;
      FinalModule := TDataModule2.CreateNew(nil);
      FinalModule.InitializeReadOnlyPersonSelection(Directory);
    except
      on EPreviewSyntheticRefusal do Refused := True;
    end;
    AssertTrue('A marked operation must be refused before preview open.', Refused);
    AssertTrue((TenantReader = nil) and (FinalModule = nil));
    AssertTenantWriterCanLock;
    AssertTrue(Session.ActiveDataModule = OldModule);
    CheckSnapshot(OldModule, 'Alpha', '1950');

    Failed := False;
    try
      TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
      try
        AssertTrue(TenantWriter.Locked);
        raise EPreviewSyntheticFailure.Create('Synthetic recovery failure.');
      finally
        FreeAndNil(TenantWriter);
      end;
    except
      on EPreviewSyntheticFailure do Failed := True;
    end;
    AssertTrue('The synthetic recovery failure must be reached.', Failed);
    AssertTrue('A failed recovery must leave the marker.', FileExists(PendingMarker));
    Refused := False;
    try
      TenantReader := AcquireCleanTenantReader;
    except
      on EPreviewSyntheticRefusal do Refused := True;
    end;
    AssertTrue('The reader must remain blocked after recovery failure.', Refused);
    AssertTrue(TenantReader = nil);
    AssertTenantWriterCanLock;

    if Interrupted then
    begin
      Failed := False;
      try
        TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
        try
          AssertTrue(TenantWriter.Locked);
          Writer := TDBParadoxFamilyLock.Create(FilePath(0));
          try
            AssertTrue(Writer.Locked);
            RestoreTables(True);
          finally
            FreeAndNil(Writer);
          end;
        finally
          FreeAndNil(TenantWriter);
        end;
      except
        on EPreviewSyntheticFailure do Failed := True;
      end;
      AssertTrue('The partial restore failure must be reached.', Failed);
      AssertTrue(OriginalMoved[0]);
      AssertFalse(ReplacementMoved[0]);
      AssertFalse(FileExists(FilePath(0)));
      AssertTrue(FileExists(SavedPath(0)));
      AssertTrue(FileExists(FilePath(3)));
      AssertTrue(FileExists(PendingMarker));

      RunChild('record-invalid');
      SaveSyntheticRecord(RecordLines);
      RunChild('record-valid');
      VariantLines.Assign(RecordLines);
      VariantLines.Delete(6);
      SaveSyntheticRecord(VariantLines);
      RunChild('record-invalid');
      VariantLines.Assign(RecordLines);
      VariantLines[3] := VariantLines[2];
      SaveSyntheticRecord(VariantLines);
      RunChild('record-invalid');
      VariantLines.Assign(RecordLines);
      VariantLines[1] := 'operation={00000000-0000-0000-0000-000000000000}';
      SaveSyntheticRecord(VariantLines);
      RunChild('record-invalid');
      VariantLines.Assign(RecordLines);
      VariantLines[2] := VariantLines[2] + '0';
      SaveSyntheticRecord(VariantLines);
      RunChild('record-invalid');
      SaveSyntheticRecord(RecordLines);
      ToggleFixtureByte(FilePath(3));
      try
        RunChild('record-invalid');
      finally
        ToggleFixtureByte(FilePath(3));
      end;
      CheckFixtureFile(SavedPath(0), Before[0]);
      CheckFixtureFile(FilePath(3), Before[3]);
      RunChild('record-valid');
      RemoveSyntheticRecord;
      AssertTrue(FileExists(PendingMarker));
      Refused := False;
      try
        TenantReader := AcquireCleanTenantReader;
      except
        on EPreviewSyntheticRefusal do Refused := True;
      end;
      AssertTrue('A partial restore must remain blocked.', Refused);
      AssertTrue(TenantReader = nil);
      AssertTrue(Session.ActiveDataModule = OldModule);
      CheckSnapshot(OldModule, 'Alpha', '1950');
      AssertTenantWriterCanLock;
      CheckFixtureFile(SavedPath(0), Before[0]);
      CheckFixtureFile(FilePath(3), Before[3]);
      RunChild('inspect-partial');
      CheckFixtureFile(SavedPath(0), Before[0]);
      CheckFixtureFile(FilePath(3), Before[3]);

      Path := IncludeTrailingPathDelimiter(Directory) + 'alternative.db';
      AssertFalse(FileExists(Path));
      TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
      try
        AssertTrue(TenantWriter.Locked);
        Writer := TDBParadoxFamilyLock.Create(FilePath(0));
        try
          AssertTrue(Writer.Locked);
          WriteSyntheticPreviewTable(Path, '1980', '', '', 'DBWINUS0', 'Gamma');
        finally
          FreeAndNil(Writer);
        end;
      finally
        FreeAndNil(TenantWriter);
      end;
      AlternativeBefore := TMemoryStream.Create;
      AlternativeBefore.LoadFromFile(Path);
      RunChild('inspect-ambiguous');
      SaveSyntheticRecord(RecordLines);
      RunChild('record-invalid');
      RemoveSyntheticRecord;
      CheckFixtureFile(SavedPath(0), Before[0]);
      CheckFixtureFile(FilePath(3), Before[3]);
      CheckFixtureFile(Path, AlternativeBefore);
      TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
      try
        Writer := TDBParadoxFamilyLock.Create(FilePath(0));
        try
          AssertTrue(TenantWriter.Locked and Writer.Locked);
          AssertTrue(DeleteFile(Path));
        finally
          FreeAndNil(Writer);
        end;
      finally
        FreeAndNil(TenantWriter);
      end;
      AssertTrue(FileExists(PendingMarker));
    end;

    TenantWriter := TDBParadoxFamilyLock.Create(TenantAnchor);
    try
      AssertTrue(TenantWriter.Locked);
      Writer := TDBParadoxFamilyLock.Create(FilePath(0));
      try
        AssertTrue(Writer.Locked);
        RestoreTables;
        VerifyRestoredTables;
        AssertTrue('Only verified restored files permit marker removal.',
          DeleteFile(PendingMarker));
      finally
        FreeAndNil(Writer);
      end;
    finally
      FreeAndNil(TenantWriter);
    end;
    InterruptionAttempted := False;
    TenantReader := AcquireCleanTenantReader;
    try
      FinalModule := TDataModule2.CreateNew(nil);
      FinalModule.InitializeReadOnlyPersonSelection(Directory);
      CheckSnapshot(FinalModule, 'Alpha', '1950');
    finally
      FreeAndNil(FinalModule);
      FreeAndNil(TenantReader);
    end;
    AssertTrue(Session.ActiveDataModule = OldModule);
    CheckSnapshot(OldModule, 'Alpha', '1950');
    WriteLn(StdErr, 'Preview incomplete operation marker: interrupted=',
      Interrupted, ' partial_restore_tested=', Interrupted);
    FreeAndNil(Session);

    After := TMemoryStream.Create;
    Inventory := TStringList.Create;
    if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
      Entry) = 0 then
    try
      repeat
        if (Entry.Name <> '.') and (Entry.Name <> '..') then
          Inventory.Add(Entry.Name);
      until FindNext(Entry) <> 0;
    finally
      FindClose(Entry);
    end;
    AssertEquals('Unexpected files in synthetic directory.', 9, Inventory.Count);
    AssertTrue(Inventory.IndexOf('tenant-operation.dbparadox.lock') >= 0);
    After.LoadFromFile(TenantAnchor + '.dbparadox.lock');
    AssertEquals(0, After.Size);
    for I := 0 to 4 do
    begin
      AssertTrue(Inventory.IndexOf(Names[I]) >= 0);
      After.Clear;
      After.LoadFromFile(FilePath(I));
      AssertEquals(Before[I].Size, After.Size);
      AssertTrue(CompareMem(Before[I].Memory, After.Memory, After.Size));
      if I <= 2 then
      begin
        AssertTrue(Inventory.IndexOf(Names[I] + '.dbparadox.lock') >= 0);
        After.Clear;
        After.LoadFromFile(FilePath(I) + '.dbparadox.lock');
        AssertEquals(0, After.Size);
      end;
    end;
  finally
    Candidate.Free;
    FinalModule.Free;
    Session.Free;
    Writer.Free;
    TenantReader.Free;
    TenantWriter.Free;
    ProbeProcess.Free;
    ReleaseReaders;
    if InterruptionAttempted then
    begin
      OriginalMoved[0] := FileExists(SavedPath(0));
      ReplacementMoved[0] := OriginalMoved[0] and FileExists(FilePath(0)) and
        not FileExists(FilePath(3));
    end;
    RestoreTables;
    Inventory.Free;
    After.Free;
    AlternativeBefore.Free;
    RecordLines.Free;
    VariantLines.Free;
    for I := 0 to 4 do Before[I].Free;
    Path := IncludeTrailingPathDelimiter(Directory) + 'writer-authorized';
    if FileExists(Path) and not DeleteFile(Path) then
      raise Exception.Create('Could not remove synthetic writer authorization.');
    Path := IncludeTrailingPathDelimiter(Directory) + 'restore-authorized';
    if FileExists(Path) and not DeleteFile(Path) then
      raise Exception.Create('Could not remove synthetic restore authorization.');
    if FileExists(PendingMarker) and not DeleteFile(PendingMarker) then
      raise Exception.Create('Could not remove synthetic incomplete marker.');
    Path := TenantAnchor + '.record';
    if FileExists(Path) and not DeleteFile(Path) then
      raise Exception.Create('Could not remove synthetic operation record.');
    Path := IncludeTrailingPathDelimiter(Directory) + 'alternative.db';
    if FileExists(Path) and not DeleteFile(Path) then
      raise Exception.Create('Could not remove synthetic alternative table.');
    for I := 0 to 19 do
    begin
      case I of
        0: Expected := 'reader-blocked';
        1: Expected := 'reader-available';
        2: Expected := 'reader-failure';
        3: Expected := 'writer-blocked';
        4: Expected := 'writer-available';
        5: Expected := 'writer-interrupted';
        6: Expected := 'writer-refused';
        7: Expected := 'inspect-partial';
        8: Expected := 'inspect-ambiguous';
        9: Expected := 'record-valid';
        10: Expected := 'record-invalid';
        11: Expected := 'writer-record-refused';
        12: Expected := 'published-valid';
        13: Expected := 'published-invalid';
        14: Expected := 'writer-publication';
        15: Expected := 'publication-partial';
        16: Expected := 'publication-complete';
        17: Expected := 'reader-pending';
        18: Expected := 'restore-invalid';
        19: Expected := 'restore-attempt';
      end;
      ResultPath := IncludeTrailingPathDelimiter(Directory) + Expected + '.done';
      if FileExists(ResultPath) and not DeleteFile(ResultPath) then
        raise Exception.Create('Could not remove synthetic tenant probe result.');
    end;
    Path := TenantAnchor + '.dbparadox.lock';
    if FileExists(Path) and not DeleteFile(Path) then
      raise Exception.Create('Could not remove synthetic tenant anchor.');
    for I := 0 to 4 do
    begin
      if I <= 2 then
      begin
        Path := FilePath(I) + '.dbparadox.lock';
        if FileExists(Path) and not DeleteFile(Path) then
          raise Exception.Create('Could not remove synthetic lock file.');
      end;
      Path := FilePath(I);
      if FileExists(Path) and not DeleteFile(Path) then
        raise Exception.Create('Could not remove synthetic table file.');
    end;
    if not RemoveDir(Directory) then
      raise Exception.Create('Could not remove synthetic directory.');
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.PreviewReadLockExcludesSeparateWriter;
const
  ProbeVariable = 'AHNWIN52_SYNTHETIC_LOCK_PROBE';
  OutcomeVariable = 'AHNWIN52_SYNTHETIC_LOCK_OUTCOME';
  DirectoryPrefix = 'ahnwin-lock-process-';
  TableName = 'probe.db';
  FixtureText: RawByteString = 'synthetic lock fixture';
var
  Id: TGUID;
  Directory, TablePath, Expected, DirectoryName, ResultPath: string;
  Reader, Writer: TDBParadoxFamilyLock;
  Stream: TFileStream;
  ProbeProcess: TProcess;
  Refused: Boolean;
  I: Integer;
  Buffer: RawByteString;
  Inventory: TStringList;
  Entry: TSearchRec;

  procedure RunWriterProbe(const AExpected: string);
  var
    EnvironmentIndex: Integer;
  begin
    ResultPath := IncludeTrailingPathDelimiter(Directory) +
      'writer-' + AExpected + '.done';
    AssertFalse(FileExists(ResultPath));
    ProbeProcess := TProcess.Create(nil);
    try
      ProbeProcess.Executable := ExpandFileName(ParamStr(0));
      ProbeProcess.Parameters.Add(
        '--suite=TTestAHW52ReadOnlyPersonSearch.PreviewReadLockExcludesSeparateWriter');
      ProbeProcess.Parameters.Add('--format=plain');
      for EnvironmentIndex := 1 to GetEnvironmentVariableCount do
        ProbeProcess.Environment.Add(GetEnvironmentString(EnvironmentIndex));
      ProbeProcess.Environment.Values[ProbeVariable] := TablePath;
      ProbeProcess.Environment.Values[OutcomeVariable] := AExpected;
      ProbeProcess.Options := [poWaitOnExit];
      ProbeProcess.Execute;
      AssertEquals('The separate writer probe failed.', 0,
        ProbeProcess.ExitStatus);
      AssertTrue('The selected child test must run and confirm its result.',
        FileExists(ResultPath));
      AssertTrue(DeleteFile(ResultPath));
    finally
      FreeAndNil(ProbeProcess);
    end;
  end;

begin
  TablePath := GetEnvironmentVariable(ProbeVariable);
  if TablePath <> '' then
  begin
    Expected := GetEnvironmentVariable(OutcomeVariable);
    Directory := ExtractFileDir(ExpandFileName(TablePath));
    DirectoryName := ExtractFileName(Directory);
    AssertTrue((Expected = 'blocked') or (Expected = 'available'));
    AssertEquals(TableName, ExtractFileName(TablePath));
    AssertTrue(SameText(ExtractFileDir(Directory),
      ExcludeTrailingPathDelimiter(ExpandFileName(GetTempDir(False)))));
    AssertEquals(DirectoryPrefix, Copy(DirectoryName, 1, Length(DirectoryPrefix)));
    Id := StringToGUID(Copy(DirectoryName, Length(DirectoryPrefix) + 1, MaxInt));
    AssertEquals(DirectoryPrefix + GUIDToString(Id), DirectoryName);
    AssertTrue(FileExists(TablePath));
    AssertTrue(FileExists(TablePath + '.dbparadox.lock'));
    Writer := nil;
    Refused := False;
    try
      try
        Writer := TDBParadoxFamilyLock.Create(TablePath);
      except
        on EDBParadoxFamilyLockError do Refused := True;
      end;
      if Expected = 'blocked' then
        AssertTrue('The other process must be excluded.', Refused)
      else
        AssertTrue('The other process must acquire the released lock.',
          not Refused and (Writer <> nil) and Writer.Locked);
    finally
      Writer.Free;
    end;
    ResultPath := IncludeTrailingPathDelimiter(Directory) +
      'writer-' + Expected + '.done';
    Stream := TFileStream.Create(ResultPath, fmCreate);
    Stream.Free;
    Exit;
  end;

  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    DirectoryPrefix + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  TablePath := IncludeTrailingPathDelimiter(Directory) + TableName;
  Reader := nil;
  Writer := nil;
  ProbeProcess := nil;
  Inventory := nil;
  try
    Stream := TFileStream.Create(TablePath, fmCreate);
    try
      Stream.WriteBuffer(FixtureText[1], Length(FixtureText));
    finally
      Stream.Free;
    end;
    Writer := TDBParadoxFamilyLock.Create(TablePath);
    FreeAndNil(Writer);
    Reader := TDBParadoxFamilyLock.Create(TablePath, True);
    AssertTrue(Reader.Locked);
    RunWriterProbe('blocked');
    AssertTrue('The parent read lock must still be held.', Reader.Locked);
    FreeAndNil(Reader);
    RunWriterProbe('available');

    Stream := TFileStream.Create(TablePath, fmOpenRead or fmShareDenyNone);
    try
      AssertEquals(Length(FixtureText), Stream.Size);
      Buffer := '';
      SetLength(Buffer, Stream.Size);
      if Length(Buffer) <> 0 then Stream.ReadBuffer(Buffer[1], Length(Buffer));
      AssertEquals(string(FixtureText), string(Buffer));
    finally
      Stream.Free;
    end;
    Stream := TFileStream.Create(TablePath + '.dbparadox.lock',
      fmOpenRead or fmShareDenyNone);
    try
      AssertEquals('The lock file must remain empty.', 0, Stream.Size);
    finally
      Stream.Free;
    end;
    Inventory := TStringList.Create;
    if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile,
      Entry) = 0 then
    try
      repeat
        if (Entry.Name <> '.') and (Entry.Name <> '..') then
          Inventory.Add(Entry.Name);
      until FindNext(Entry) <> 0;
    finally
      FindClose(Entry);
    end;
    AssertEquals(2, Inventory.Count);
    AssertTrue(Inventory.IndexOf(TableName) >= 0);
    AssertTrue(Inventory.IndexOf(TableName + '.dbparadox.lock') >= 0);
  finally
    ProbeProcess.Free;
    Reader.Free;
    Writer.Free;
    Inventory.Free;
    for I := 0 to 1 do
    begin
      if I = 0 then Expected := 'blocked' else Expected := 'available';
      ResultPath := IncludeTrailingPathDelimiter(Directory) +
        'writer-' + Expected + '.done';
      if FileExists(ResultPath) and not DeleteFile(ResultPath) then
        raise Exception.Create('Could not remove synthetic writer result.');
    end;
    if FileExists(TablePath + '.dbparadox.lock') and
      not DeleteFile(TablePath + '.dbparadox.lock') then
      raise Exception.Create('Could not remove synthetic lock file.');
    if FileExists(TablePath) and not DeleteFile(TablePath) then
      raise Exception.Create('Could not remove synthetic probe file.');
    if not RemoveDir(Directory) then
      raise Exception.Create('Could not remove synthetic probe directory.');
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.PersonSelectionUsesProviderCodePageMapping;
var
  Id: TGUID;
  Directory, Path: string;
  Surname: RawByteString;
  DataModule: TDataModule2;
  People: TSearchPeople;
  PartnershipsAvailable, SourceMetadataAvailable: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-datamodule-codepage-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  Path := IncludeTrailingPathDelimiter(Directory) + 'AWD.DB';
  try
    Surname := 'M' + #129 + 'ller';
    WriteSyntheticPreviewTable(Path, '1980', '', '', 'intl850', Surname);
    DataModule := TDataModule2.Create(nil);
    try
      DataModule.InitializeReadOnlyPersonSelection(Directory);
      AssertTrue(DataModule.PreviewPersonQuery.FieldByName('Name') is
        TStringField);
      AssertEquals(CP_UTF8, TStringField(
        DataModule.PreviewPersonQuery.FieldByName('Name')).CodePage);
      ReadSearchSnapshotFromDataModule(DataModule, People,
        PartnershipsAvailable, SourceMetadataAvailable);
      AssertEquals(1, Length(People));
      AssertEquals('Müller', People[0].Surname);
    finally
      DataModule.Free;
    end;
    AssertFalse(FileExists(Path + '.dbparadox.lock'));
    AssertFalse(FileExists(Path + '.dbparadox-journal'));
  finally
    DeleteFile(Path);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.PersonSelectionPreservesCP437OnlyCharacter;
var
  Id: TGUID;
  Directory, Path: string;
  DataModule: TDataModule2;
  People: TSearchPeople;
  PartnershipsAvailable, SourceMetadataAvailable: Boolean;
  Surname: RawByteString;
begin
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-datamodule-cp437-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  Path := IncludeTrailingPathDelimiter(Directory) + 'AWD.DB';
  try
    Surname := #$9E;
    WriteSyntheticPreviewTable(Path, '1980', '', '', 'intl', Surname);
    DataModule := TDataModule2.Create(nil);
    try
      DataModule.InitializeReadOnlyPersonSelection(Directory);
      ReadSearchSnapshotFromDataModule(DataModule, People,
        PartnershipsAvailable, SourceMetadataAvailable);
      AssertEquals(1, Length(People));
      AssertEquals(3, Length(People[0].Surname));
      AssertEquals($E2, Ord(People[0].Surname[1]));
      AssertEquals($82, Ord(People[0].Surname[2]));
      AssertEquals($A7, Ord(People[0].Surname[3]));
    finally
      DataModule.Free;
    end;
  finally
    DeleteFile(Path);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.SessionRejectsActiveModuleAsCandidate;
var
  Id: TGUID;
  DirectoryA, DirectoryB, PathA, PathB: string;
  Session: TGenealogyTenantSession;
  Candidate, Active, Alias: TDataModule2;
  Observer: TRemovalObserver;
  Rejected: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  DirectoryA := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-session-a-' + GUIDToString(Id);
  DirectoryB := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-session-b-' + GUIDToString(Id);
  AssertTrue(CreateDir(DirectoryA));
  try
    AssertTrue(CreateDir(DirectoryB));
    try
      PathA := IncludeTrailingPathDelimiter(DirectoryA) + 'AWD.DB';
      PathB := IncludeTrailingPathDelimiter(DirectoryB) + 'AWD.DB';
      try
        WriteSyntheticPreviewTable(PathA);
        WriteSyntheticPreviewTable(PathB, '1980', '', '', 'DBWINUS0', 'Beta');
        Session := TGenealogyTenantSession.Create;
        Observer := TRemovalObserver.Create(nil);
        try
          Candidate := Session.PrepareReadOnlyTenant(DirectoryA);
          Session.ActivatePreparedTenant(Candidate);
          AssertNull(Candidate);
          Active := Session.ActiveDataModule;
          Active.FreeNotification(Observer);
          Alias := Active;
          Rejected := False;
          try
            Session.ActivatePreparedTenant(Alias);
          except
            on E: EArgumentException do
              Rejected := True;
          end;
          AssertTrue('The active module must not be reactivated.', Rejected);
          AssertTrue(Alias = Active);
          AssertTrue(Session.ActiveDataModule = Active);
          AssertFalse(Observer.Removed);
          AssertTrue(Active.PreviewPersonQuery.Active);
          AssertEquals('Alpha', Active.PreviewPersonQuery.FieldByName('Name').AsString);

          Candidate := Session.PrepareReadOnlyTenant(DirectoryB);
          try
            Session.ActivatePreparedTenant(Candidate);
            AssertNull(Candidate);
          finally
            Candidate.Free;
          end;
          AssertTrue('The replaced module must be released.', Observer.Removed);
          AssertEquals('Beta', Session.ActiveDataModule.PreviewPersonQuery.
            FieldByName('Name').AsString);
        finally
          Session.Free;
          Observer.Free;
        end;
      finally
        DeleteFile(PathA);
        DeleteFile(PathB);
      end;
    finally
      RemoveDir(DirectoryB);
    end;
  finally
    RemoveDir(DirectoryA);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.
  SessionActivationRejectsWritableCandidate;
var
  Id: TGUID;
  DirectoryA, DirectoryB, PathA, PathB: string;
  Session: TGenealogyTenantSession;
  Candidate, Active: TDataModule2;
  Rejected: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  DirectoryA := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-session-readonly-a-' + GUIDToString(Id);
  DirectoryB := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-session-readonly-b-' + GUIDToString(Id);
  AssertTrue(CreateDir(DirectoryA));
  try
    AssertTrue(CreateDir(DirectoryB));
    try
      PathA := IncludeTrailingPathDelimiter(DirectoryA) + 'AWD.DB';
      PathB := IncludeTrailingPathDelimiter(DirectoryB) + 'AWD.DB';
      try
        WriteSyntheticPreviewTable(PathA);
        WriteSyntheticPreviewTable(PathB, '1980', '', '', 'DBWINUS0', 'Beta');
        Session := TGenealogyTenantSession.Create;
        Candidate := nil;
        try
          Candidate := Session.PrepareReadOnlyTenant(DirectoryA);
          Session.ActivatePreparedTenant(Candidate);
          Active := Session.ActiveDataModule;
          Candidate := Session.PrepareReadOnlyTenant(DirectoryB);
          Candidate.PreviewPersonQuery.Close;
          Candidate.PreviewPersonQuery.ReadOnly := False;
          Candidate.PreviewPersonQuery.Open;
          Rejected := False;
          try
            Session.ActivatePreparedTenant(Candidate);
          except
            on E: EFOpenError do
              Rejected := True;
          end;
          AssertTrue('A writable person query must not be activated.',
            Rejected);
          AssertTrue(Candidate <> nil);
          AssertTrue(Session.ActiveDataModule = Active);
          AssertEquals('Alpha', Active.PreviewPersonQuery.FieldByName(
            'Name').AsString);

          Candidate.PreviewPersonQuery.Close;
          Candidate.PreviewPersonQuery.ReadOnly := True;
          Candidate.PreviewPersonQuery.Open;
          Session.ActivatePreparedTenant(Candidate);
          AssertNull(Candidate);
          AssertEquals('Beta', Session.ActiveDataModule.PreviewPersonQuery.
            FieldByName('Name').AsString);
        finally
          Candidate.Free;
          Session.Free;
        end;
      finally
        DeleteFile(PathA);
        DeleteFile(PathB);
      end;
    finally
      RemoveDir(DirectoryB);
    end;
  finally
    RemoveDir(DirectoryA);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.DelphiGoldenFixtureBindsTextAndAddress;
var
  Fixture, Directory, FileName, ExpectedText: string;
  Id: TGUID;
  Entry: TSearchRec;
  Files, Hashes: TStringList;
  Input, Output: TFileStream;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  Main: TForm1;
  Data: TDataSet;
  TextView, AddressView: TMemo;
  TextStatus: TLabel;
  ExpectedLines: TStringList;
  I, Count, TextCount, LineIndex: Integer;
begin
  Fixture := GetEnvironmentVariable('AHN_GOLDEN_DIR');
  if Fixture = '' then
    Ignore('Set AHN_GOLDEN_DIR to Delphi_Ahnenwin\Tests\Fixtures\M12.');
  Fixture := IncludeTrailingPathDelimiter(ExpandFileName(Fixture));
  AssertTrue('The Delphi Golden fixture must contain AWD.DB.',
    FileExists(Fixture + 'AWD.DB'));
  AssertTrue('The Delphi Golden fixture must contain Test.hej.',
    FileExists(Fixture + 'Test.hej'));
  AssertTrue('The Delphi Golden fixture must contain Data.hej.',
    FileExists(Fixture + 'Data.hej'));
  AssertEquals('The Golden expected file must match the M12 fixture.',
    '0699a874907c99da402e30a776cb4e51', MD5Print(MD5File(Fixture + 'Test.hej')));
  AssertEquals('The Golden input file must match the M12 fixture.',
    '0699a874907c99da402e30a776cb4e51', MD5Print(MD5File(Fixture + 'Data.hej')));
  AssertEquals(0, CreateGUID(Id));
  Directory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-delphi-golden-' + GUIDToString(Id);
  AssertTrue(CreateDir(Directory));
  Directory := IncludeTrailingPathDelimiter(Directory);
  Files := TStringList.Create;
  Hashes := TStringList.Create;
  ExpectedLines := TStringList.Create;
  Owner := TComponent.Create(nil);
  Main := nil;
  try
    if FindFirst(Fixture + '*', faAnyFile, Entry) = 0 then
    try
      repeat
        if ((Entry.Attr and faDirectory) <> 0) or
          SameText(Entry.Name, 'PDOXUSRS.NET') or
          SameText(Entry.Name, 'MANIFEST.md') or
          SameText(ExtractFileExt(Entry.Name), '.exe') or
          SameText(ExtractFileExt(Entry.Name), '.dll') then Continue;
        FileName := Entry.Name;
        Files.Add(FileName);
        Hashes.Add(MD5Print(MD5File(Fixture + FileName)));
        Input := TFileStream.Create(Fixture + FileName, fmOpenRead or fmShareDenyNone);
        try
          Output := TFileStream.Create(Directory + FileName, fmCreate);
          try
            Output.CopyFrom(Input, 0);
          finally
            Output.Free;
          end;
        finally
          Input.Free;
        end;
      until FindNext(Entry) <> 0;
    finally
      FindClose(Entry);
    end;
    Application.Initialize;
    Session := PrepareConfiguredTenantSession(Owner, Directory);
    Main := TForm1.Create(nil);
    Main.BindConfiguredTenant(Session);
    Data := Main.AuswahlFrame.dbgPersonen.DataSource.DataSet;
    TextView := Main.PersonTextFrame.FindComponent('ReadOnlyPersonText') as TMemo;
    TextStatus := Main.PersonTextFrame.FindComponent('ReadOnlyPersonTextStatus') as TLabel;
    AddressView := Main.AddressFrame.FindComponent('ReadOnlyPersonAddress') as TMemo;
    AssertNotNull(TextView);
    AssertNotNull(TextStatus);
    AssertNotNull(AddressView);
    AssertTrue(Data.Active and (Data is TSQLQuery) and TSQLQuery(Data).ReadOnly);
    Count := 0;
    TextCount := 0;
    Data.First;
    while not Data.EOF do
    begin
      Inc(Count);
      AssertTrue(Pos(TAdresseViewModel.Titel(Data.FieldByName('Name').AsString,
        Data.FieldByName('Vornamen').AsString) + ' (nur Lesen)',
        AddressView.Text) > 0);
      AssertEquals(Ord(ftMemo), Ord(Data.FieldByName('Kommentar').DataType));
      ExpectedText := SichtbarerKommentar(Data.FieldByName('Kommentar').AsString);
      if ExpectedText = '' then
      begin
        AssertEquals('Kein Personentext eingetragen.', TextStatus.Caption);
        AssertEquals('', TextView.Text);
      end
      else
      begin
        Inc(TextCount);
        ExpectedLines.Text := ExpectedText;
        AssertEquals(ExpectedLines.Count, TextView.Lines.Count);
        for LineIndex := 0 to ExpectedLines.Count - 1 do
          AssertEquals(ExpectedLines[LineIndex], TextView.Lines[LineIndex]);
        AssertEquals(TTextViewModel.Titel(Data.FieldByName('Name').AsString,
          Data.FieldByName('Vornamen').AsString, Data.FieldByName('Gebjahr').AsString,
          Data.FieldByName('Taufjahr').AsString, Data.FieldByName('Stjahr').AsString,
          Data.FieldByName('Begjahr').AsString) + ' (nur Lesen)', TextStatus.Caption);
      end;
      Data.Next;
    end;
    AssertTrue('The Golden fixture must contain multiple persons.', Count > 1);
    AssertTrue('The Golden fixture must contain a visible comment.', TextCount > 0);
    FreeAndNil(Main);
    Session := nil;
    FreeAndNil(Owner);
    for I := 0 to Files.Count - 1 do
    begin
      AssertEquals('The Golden source must not change.', Hashes[I],
        MD5Print(MD5File(Fixture + Files[I])));
      AssertEquals('Reading the copied fixture must not change its data.', Hashes[I],
        MD5Print(MD5File(Directory + Files[I])));
    end;
  finally
    Main.Free;
    Session := nil;
    Owner.Free;
    for I := 0 to Files.Count - 1 do DeleteFile(Directory + Files[I]);
    RemoveDir(ExcludeTrailingPathDelimiter(Directory));
    ExpectedLines.Free;
    Hashes.Free;
    Files.Free;
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredSessionOwnsStartupIdentity;
var
  Id: TGUID;
  Root, TenantA, TenantB: string;
  Files: array[0..3] of string;
  Owner: TComponent;
  SessionA, SessionB: IConfiguredTenantSession;
  SessionProbe: IConfiguredTenantSession;
  ModuleA, OtherModule, PreviousDataModule: TDataModule2;
  ExportFactory: IUnit18ExportSourceFactory;
  ExportSource: IUnit18ExportSource;
  ReleaseProbe: TSessionReleaseProbe;
  Query, QueryB: TSQLQuery;
  SelectionSource: TDataSource;
  Main: TForm1;
  Indicator: TLabel;
  SwitchItem, CreateItem: TMenuItem;
  Capabilities: TTenantSessionCapabilities;
  I: Integer;
  Rejected: Boolean;
  Digests: array[0..3] of TMD5Digest;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-configured-session-' + GUIDToString(Id);
  PreviousDataModule := DataModule2;
  TenantA := IncludeTrailingPathDelimiter(Root) + string('Mandant Ä');
  TenantB := IncludeTrailingPathDelimiter(Root) + 'Mandant B';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(TenantA));
  AssertTrue(CreateDir(TenantB));
  Files[0] := IncludeTrailingPathDelimiter(TenantA) + 'AWD.DB';
  Files[1] := IncludeTrailingPathDelimiter(TenantA) + 'MRG.DB';
  Files[2] := IncludeTrailingPathDelimiter(TenantB) + 'AWD.DB';
  Files[3] := IncludeTrailingPathDelimiter(TenantB) + 'MRG.DB';
  WriteSyntheticSwitchTable(Files[0], 'Adler', 'Anna', 'Anton');
  WriteSyntheticMarriageTable(Files[1]);
  WriteSyntheticSwitchTable(Files[2], 'Berg', 'Berta', 'Bruno');
  WriteSyntheticMarriageTable(Files[3]);
  Owner := TComponent.Create(nil);
  Main := nil;
  OtherModule := nil;
  ExportFactory := nil;
  ExportSource := nil;
  if ExportSource = nil then ;
  SessionProbe := nil;
  ReleaseProbe := nil;
  try
    for I := Low(Files) to High(Files) do
      Digests[I] := MD5File(Files[I]);
    SessionA := PrepareConfiguredTenantSession(Owner, TenantA);
    AssertEquals(ExpandFileName(TenantA), SessionA.ActiveDirectory);
    ModuleA := SessionA.ActiveModule;
    AssertNotNull(ModuleA);
    DataModule2 := ModuleA;
    AssertTrue(ModuleA.Owner = Owner);
    Capabilities := SessionA.Capabilities;
    AssertTrue(Capabilities.CanRead);
    AssertTrue(Capabilities.CanEdit);
    AssertTrue(Capabilities.CanSwitch);
    AssertFalse(Capabilities.CanCreate);
    Main := TForm1.Create(nil);
    OtherModule := TDataModule2.Create(nil);
    DataModule2 := OtherModule;
    Rejected := False;
    try
      Main.BindConfiguredTenant(SessionA);
    except
      on E: EInvalidOperation do Rejected := True;
    end;
    AssertTrue('A configured bind must reject another legacy-global module.',
      Rejected);
    OtherModule.Free;
    OtherModule := nil;
    DataModule2 := ModuleA;
    Main.BindConfiguredTenant(SessionA);
    Indicator := Main.FindComponent('ConfiguredTenantIndicator') as TLabel;
    SwitchItem := Main.FindComponent('ConfiguredTenantSwitch') as TMenuItem;
    CreateItem := Main.FindComponent('ConfiguredTenantCreate') as TMenuItem;
    AssertNotNull(Indicator);
    AssertTrue(Pos(ExpandFileName(TenantA), Indicator.Caption) > 0);
    AssertTrue(SwitchItem.Enabled);
    AssertFalse(CreateItem.Enabled);
    AssertEquals('Adler', Main.AuswahlFrame.dbgPersonen.DataSource.
      DataSet.FieldByName('Name').AsString);
    ExportFactory := TUnit18GlobalDataSetExportSourceFactory.Create;
    SelectionSource := Main.AuswahlFrame.dbgPersonen.DataSource;
    Query := TSQLQuery(Main.AuswahlFrame.dbgPersonen.DataSource.DataSet);
    Query.Close;
    Rejected := False;
    try
      Main.speich1(Main);
    except
      on EDataModuleInterfaceUnavailable do Rejected := True;
    end;
    AssertTrue('Closed selection data must not authorize main-form actions.',
      Rejected);
    Application.ProcessMessages;
    AssertTrue('Invalidating the selection must clear the legacy global.',
      DataModule2 = nil);
    Rejected := False;
    try
      ExportSource := ExportFactory.CreateSource;
    except
      on EUnit18ExportSourceUnavailable do Rejected := True;
    end;
    AssertTrue('An existing export factory must reject the invalid session.',
      Rejected);
    ExportFactory := nil;
    ExportSource := nil;
    AssertNull(SessionA.ActiveModule);
    AssertFalse(SessionA.Capabilities.CanRead);
    AssertEquals('Kein Mandant geöffnet.', Indicator.Caption);
    AssertNull(Main.AuswahlFrame.dbgPersonen.DataSource);
    AssertFalse(Main.PageControl1.Visible);
    AssertFalse(Main.Grafikalt1.Enabled);
    AssertFalse(Main.Grafik1.Enabled);
    AssertFalse(Main.GrafikI1.Enabled);
    AssertFalse(Main.Grafikneu1.Enabled);
    AssertFalse(Main.GrafikFaecher.Enabled);
    Query.Open;
    Application.ProcessMessages;
    AssertTrue(SessionA.ActiveModule = ModuleA);
    AssertTrue(SessionA.Capabilities.CanRead);
    AssertTrue('Restoring the validated selection restores the legacy global.',
      DataModule2 = ModuleA);
    AssertTrue(Pos(ExpandFileName(TenantA), Indicator.Caption) > 0);
    AssertTrue(Main.AuswahlFrame.dbgPersonen.DataSource = SelectionSource);
    AssertTrue(Main.PageControl1.Visible);
    AssertTrue(Main.Grafikalt1.Enabled);
    AssertTrue(Main.Grafik1.Enabled);
    AssertTrue(Main.GrafikI1.Enabled);
    AssertTrue(Main.Grafikneu1.Enabled);
    AssertTrue(Main.GrafikFaecher.Enabled);
    Query.Close;
    Query.Open;
    AssertFalse(
      'A restored source must remain hidden until its views are rebound.',
      Main.PageControl1.Visible);
    AssertFalse(Main.Grafikalt1.Enabled);
    AssertFalse(Main.Grafik1.Enabled);
    AssertFalse(Main.GrafikI1.Enabled);
    AssertFalse(Main.Grafikneu1.Enabled);
    AssertFalse(Main.GrafikFaecher.Enabled);
    Application.ProcessMessages;
    AssertTrue('The queued refresh must rebind views before showing the tenant.',
      Main.PageControl1.Visible);
    AssertTrue(DataModule2 = ModuleA);
    AssertTrue(Main.AuswahlFrame.dbgPersonen.DataSource = SelectionSource);
    Query.Close;
    Application.ProcessMessages;
    Query.ReadOnly := False;
    AssertNull(SessionA.ActiveModule);
    AssertEquals('', SessionA.ActiveDirectory);
    AssertTrue(DataModule2 = nil);
    AssertNull(Main.AuswahlFrame.dbgPersonen.DataSource);
    Query.ReadOnly := True;
    Query.Open;
    Application.ProcessMessages;
    AssertTrue(SessionA.ActiveModule = ModuleA);
    AssertTrue(DataModule2 = ModuleA);
    AssertTrue(Main.AuswahlFrame.dbgPersonen.DataSource = SelectionSource);

    Rejected := False;
    try
      SessionB := PrepareConfiguredTenantSession(Owner,
        IncludeTrailingPathDelimiter(Root) + 'missing');
    except
      on E: Exception do Rejected := True;
    end;
    AssertTrue(Rejected);
    AssertEquals(1, Owner.ComponentCount);
    AssertTrue(Pos(ExpandFileName(TenantA), Indicator.Caption) > 0);
    AssertEquals('Adler', Main.AuswahlFrame.dbgPersonen.DataSource.
      DataSet.FieldByName('Name').AsString);

    SessionB := PrepareConfiguredTenantSession(Owner, TenantB);
    QueryB := TSQLQuery(SessionB.ActiveModule.OpenConfiguredPersonSelection.
      DataSet);
    SelectionSource.DataSet := QueryB;
    Rejected := False;
    try
      Main.speich1(Main);
    except
      on EDataModuleInterfaceUnavailable do Rejected := True;
    end;
    AssertTrue('A replacement selection must not authorize main-form actions.',
      Rejected);
    Application.ProcessMessages;
    AssertNull(SessionA.ActiveModule);
    AssertEquals('', SessionA.ActiveDirectory);
    AssertTrue(DataModule2 = nil);
    AssertEquals('Kein Mandant geöffnet.', Indicator.Caption);
    AssertEquals('', Indicator.Hint);
    AssertNull(Main.AuswahlFrame.dbgPersonen.DataSource);
    AssertFalse(Main.PageControl1.Visible);
    AssertEquals('Keine Person ausgewählt.',
      Trim((Main.DetailsFrame.FindComponent('ReadOnlyPersonDetails') as
        TMemo).Text));
    AssertEquals('Personenauswahl nicht verfügbar.',
      Trim((Main.BearbeitenFrame.FindComponent('ReadOnlyPersonContext') as
        TMemo).Text));
    AssertEquals('', Trim((Main.PersonTextFrame.FindComponent('ReadOnlyPersonText')
      as TMemo).Text));
    AssertEquals('Personenadresse nicht verfügbar.',
      Trim((Main.AddressFrame.FindComponent('ReadOnlyPersonAddress') as
        TMemo).Text));
    AssertFalse(Main.Grafikalt1.Enabled);
    AssertFalse(Main.Grafik1.Enabled);
    AssertFalse(Main.GrafikI1.Enabled);
    AssertFalse(Main.Grafikneu1.Enabled);
    AssertFalse(Main.GrafikFaecher.Enabled);
    SelectionSource.DataSet := Query;
    Application.ProcessMessages;
    AssertTrue(SessionA.ActiveModule = ModuleA);
    AssertTrue(DataModule2 = ModuleA);
    AssertTrue(Pos(ExpandFileName(TenantA), Indicator.Caption) > 0);
    AssertTrue(Main.AuswahlFrame.dbgPersonen.DataSource = SelectionSource);
    AssertTrue(Main.PageControl1.Visible);
    AssertEquals('Adler', Main.AuswahlFrame.dbgPersonen.DataSource.
      DataSet.FieldByName('Name').AsString);
    AssertTrue(Main.Grafikalt1.Enabled);
    AssertTrue(Main.Grafik1.Enabled);
    AssertTrue(Main.GrafikI1.Enabled);
    AssertTrue(Main.Grafikneu1.Enabled);
    AssertTrue(Main.GrafikFaecher.Enabled);

    Rejected := False;
    try
      Main.BindConfiguredTenant(SessionB);
    except
      on E: EInvalidOperation do Rejected := True;
    end;
    AssertTrue('A direct bind must not bypass the explicit tenant transition.',
      Rejected);
    AssertTrue(Pos(ExpandFileName(TenantA), Indicator.Caption) > 0);
    AssertEquals('Adler', Main.AuswahlFrame.dbgPersonen.DataSource.
      DataSet.FieldByName('Name').AsString);
    SessionB := nil;
    AssertEquals('Releasing the interface must not free an application-owned module.',
      2, Owner.ComponentCount);

    ReleaseProbe := TSessionReleaseProbe.Create;
    SessionProbe := TTrackingConfiguredTenantSession.Create(ModuleA, TenantA,
      ReleaseProbe);
    Main.BindConfiguredTenant(SessionProbe);
    SessionProbe := nil;
    AssertEquals(0, ReleaseProbe.ReleaseCount);
    SelectionSource.DataSet := QueryB;
    ModuleA.CloseDataAccess;
    Application.ProcessMessages;
    AssertTrue(DataModule2 = nil);
    AssertEquals('Removing the active selection source must release its session.',
      1, ReleaseProbe.ReleaseCount);
    AssertNull(SessionA.ActiveModule);
    AssertEquals('', SessionA.ActiveDirectory);
    AssertEquals('Kein Mandant geöffnet.', Indicator.Caption);
    AssertEquals('', Indicator.Hint);
    AssertNull(Main.AuswahlFrame.dbgPersonen.DataSource);
    AssertFalse(Main.PageControl1.Visible);
    AssertFalse(Main.Grafikalt1.Enabled);
    AssertFalse(Main.Grafik1.Enabled);
    AssertFalse(Main.GrafikI1.Enabled);
    AssertFalse(Main.Grafikneu1.Enabled);
    AssertFalse(Main.GrafikFaecher.Enabled);
    SessionB := PrepareConfiguredTenantSession(Owner, TenantB);
    Rejected := False;
    try
      Main.BindConfiguredTenant(SessionB);
    except
      on E: EInvalidOperation do Rejected := True;
    end;
    AssertTrue('A teardown must not reopen the main-form tenant binding.',
      Rejected);
    SessionB := nil;
    SessionA := nil;
    DataModule2 := ModuleA;
    ModuleA.Free;
    AssertTrue('Destroying the active module must clear its legacy global.',
      DataModule2 = nil);
    ExportFactory := TUnit18GlobalDataSetExportSourceFactory.Create;
    Rejected := False;
    try
      ExportSource := ExportFactory.CreateSource;
    except
      on EUnit18ExportSourceUnavailable do Rejected := True;
    end;
    AssertTrue('The export factory must not adopt a module after teardown.',
      Rejected);
    ExportSource := nil;
    ExportFactory := nil;
  finally
    Main.Free;
    SessionA := nil;
    SessionB := nil;
    SessionProbe := nil;
    ExportSource := nil;
    ExportFactory := nil;
    ReleaseProbe.Free;
    OtherModule.Free;
    DataModule2 := PreviousDataModule;
    Owner.Free;
    for I := Low(Files) to High(Files) do
    begin
      AssertEquals(MD5Print(Digests[I]), MD5Print(MD5File(Files[I])));
      AssertFalse(FileExists(Files[I] + '.dbparadox.lock'));
      DeleteFile(Files[I]);
    end;
    RemoveDir(TenantA);
    RemoveDir(TenantB);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ActiveReadOnlyBindingsRequireExplicitDetach;
var
  Id: TGUID;
  Root, PersonFile, MarriageFile: string;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  Module: TDataModule2;
  Source: TDataSource;
  Details: TDetailsFrame;
  Address: TAdresseFrame;
  Text: TTextFrame;
  Data: TBufDataset;
  Rejected: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-binding-switch-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  PersonFile := IncludeTrailingPathDelimiter(Root) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Root) + 'MRG.DB';
  WriteSyntheticSwitchTable(PersonFile, 'Adler', 'Anna', 'Anton');
  WriteSyntheticMarriageTable(MarriageFile);
  Owner := TComponent.Create(nil);
  Details := nil;
  Address := nil;
  Text := nil;
  Data := nil;
  try
    Session := PrepareConfiguredTenantSession(Owner, Root);
    Module := Session.ActiveModule;
    Source := Module.OpenConfiguredPersonSelection;
    Details := TDetailsFrame.Create(nil);
    Address := TAdresseFrame.Create(nil);
    Text := TTextFrame.Create(nil);
    Data := TAHW52BufDataset.Create(nil);
    Details.BindReadOnlySelection(Source);
    Details.BindParentNavigation(Module);
    Address.BindReadOnlySelection(Source, Module);
    Text.BindReadOnlySelection(Source, Module);
    Rejected := False;
    try
      Details.BindePersonenDaten(Data);
    except
      on E: EInvalidOperation do Rejected := True;
    end;
    AssertTrue('Detach the details selection before binding another dataset.', Rejected);
    Rejected := False;
    try
      Address.BindeDaten(Data);
    except
      on E: EInvalidOperation do Rejected := True;
    end;
    AssertTrue('Detach the address selection before binding another dataset.', Rejected);
    Rejected := False;
    try
      Text.BindeDaten(Data);
    except
      on E: EInvalidOperation do Rejected := True;
    end;
    AssertTrue('Detach the text selection before binding another dataset.', Rejected);
    AssertNull(Address.dscAdresse.DataSet);
    AssertNull(Text.dscKommentar.DataSet);
    Details.BindReadOnlySelection(nil);
    Address.BindReadOnlySelection(nil, nil);
    Text.BindReadOnlySelection(nil, nil);
    Details.BindePersonenDaten(Data);
    Address.BindeDaten(Data);
    Text.BindeDaten(Data);
    AssertNull(Details.FindComponent('ReadOnlyParentNavigation'));
    AssertNull(Details.FindComponent('SelectFatherButton'));
    AssertNull(Details.FindComponent('SelectMotherButton'));
    AssertNull(Details.FindComponent('ParentNavigationStatus'));
    Details.BindReadOnlySelection(Source);
    Details.BindParentNavigation(Module);
    Address.BindReadOnlySelection(Source, Module);
    Text.BindReadOnlySelection(Source, Module);
    AssertNotNull(Details.FindComponent('ReadOnlyParentNavigation'));
    AssertNull(Address.dscAdresse.DataSet);
    AssertNull(Text.dscKommentar.DataSet);
  finally
    Details.Free;
    Address.Free;
    Text.Free;
    Data.Free;
    Session := nil;
    Owner.Free;
    DeleteFile(PersonFile);
    DeleteFile(MarriageFile);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredSessionOpensAclReadOnlyTenant;
{$IFDEF WINDOWS}
var
  Id: TGUID;
  Root, ProbeDirectory: string;
  Paths: array[0..3] of string;
  Digests: array[0..2] of TMD5Digest;
  Applied: array[0..3] of Boolean;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  NameWriter: IAHW52PersonNameWriter;
  Source: TDataSource;
  Writer: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Handle, I: Integer;
  CleanupFailed, Created, WriteDenied: Boolean;

  procedure CreateIndexedPersonFamily;
  const
    Names: array[0..9] of string = ('Nummer', 'Vater', 'Name', 'Vornamen',
      'Gebjahr', 'Gebmonat', 'Gebtag', 'Taufjahr', 'Taufmonat', 'Tauftag');
    Widths: array[0..9] of Byte = (4, 4, 20, 20, 4, 2, 2, 4, 2, 2);
  var
    DatabaseTemplate, IndexTemplate: TBytes;
    Fields: TDBParadoxRecordFields;
    Built: TDBParadoxBuiltFiles;
    Stream: TFileStream;
    Index: Integer;
  begin
    DatabaseTemplate := nil;
    IndexTemplate := nil;
    Fields := nil;
    WriteSyntheticSwitchTable(Paths[0], 'Adler', 'Anna', 'Anton');
    SetLength(DatabaseTemplate, $800);
    Stream := TFileStream.Create(Paths[0], fmOpenRead or fmShareDenyNone);
    try
      Stream.ReadBuffer(DatabaseTemplate[0], Length(DatabaseTemplate));
    finally
      Stream.Free;
    end;
    FillChar(DatabaseTemplate[6], $10 - 6 + 1, 0);
    DatabaseTemplate[$23] := 1;
    SetLength(IndexTemplate, $800);
    IndexTemplate[0] := 10;
    IndexTemplate[3] := 8;
    IndexTemplate[4] := 1;
    IndexTemplate[5] := 2;
    IndexTemplate[$21] := 1;
    IndexTemplate[$58] := $04;
    IndexTemplate[$59] := 4;
    SetLength(Fields, Length(Names));
    for Index := Low(Names) to High(Names) do
    begin
      Fields[Index].Name := Names[Index];
      Fields[Index].Length := Widths[Index];
      if Index < 2 then Fields[Index].TypeCode := $04
      else Fields[Index].TypeCode := $01;
    end;
    Built := BuildDBParadoxTableFiles(DatabaseTemplate, IndexTemplate, Fields,
      0, [['10', '20', 'Adler', 'Anna', '', '', '', '', '', ''],
          ['20', '', 'Adler', 'Anton', '', '', '', '', '', '']]);
    Stream := TFileStream.Create(Paths[0], fmCreate);
    try
      Stream.WriteBuffer(Built.DatabaseFile[0], Length(Built.DatabaseFile));
    finally
      Stream.Free;
    end;
    Stream := TFileStream.Create(Paths[2], fmCreate);
    try
      Stream.WriteBuffer(Built.PrimaryIndexFile[0], Length(Built.PrimaryIndexFile));
    finally
      Stream.Free;
    end;
  end;

  function SetAcl(const Path, Operation, Principal: string): Boolean;
  var
    Command: TProcess;
  begin
    Command := TProcess.Create(nil);
    try
      Command.Executable := IncludeTrailingPathDelimiter(
        GetEnvironmentVariable('SystemRoot')) + 'System32\icacls.exe';
      Command.Parameters.Add(Path);
      Command.Parameters.Add(Operation);
      Command.Parameters.Add(Principal);
      Command.Options := [poWaitOnExit, poUsePipes, poStderrToOutPut];
      Command.Execute;
      Result := Command.ExitStatus = 0;
    finally
      Command.Free;
    end;
  end;

begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-acl-readonly-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  Paths[0] := IncludeTrailingPathDelimiter(Root) + 'AWD.DB';
  Paths[1] := IncludeTrailingPathDelimiter(Root) + 'MRG.DB';
  Paths[2] := IncludeTrailingPathDelimiter(Root) + 'AWD.PX';
  Paths[3] := Root;
  ProbeDirectory := IncludeTrailingPathDelimiter(Root) + 'write-probe';
  Applied[0] := False;
  FillChar(Applied, SizeOf(Applied), 0);
  Owner := nil;
  Session := nil;
  Writer := nil;
  Transaction := nil;
  Query := nil;
  try
    CreateIndexedPersonFamily;
    WriteSyntheticMarriageTable(Paths[1]);
    Writer := TDBParadoxConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Writer.DatabaseName := Root;
    Writer.Transaction := Transaction;
    Transaction.Database := Writer;
    Transaction.Options := [stoExplicitStart];
    Query.SQLConnection := Writer;
    Query.SQLTransaction := Transaction;
    Writer.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text := 'SELECT * FROM AWD WHERE Nummer = :id';
    Query.UpdateSQL.Text :=
      'UPDATE AWD SET Vornamen = :Vornamen WHERE Nummer = :OLD_Nummer';
    Query.ParamByName('id').AsInteger := 10;
    Query.Open;
    AssertTrue(Query.CanModify);
    Query.Edit;
    Query.FieldByName('Vornamen').AsString := 'Ada';
    Query.Post;
    Query.ApplyUpdates;
    Query.Close;
    Transaction.Commit;
    AssertTrue(DeleteFile(Paths[0] + '.dbparadox.lock'));
    for I := Low(Digests) to High(Digests) do Digests[I] := MD5File(Paths[I]);
    Owner := TComponent.Create(nil);
    Session := PrepareConfiguredTenantSession(Owner, Root);
    Source := Session.ActiveModule.OpenConfiguredPersonSelection;
    AssertEquals('Adler', Source.DataSet.FieldByName('Name').AsString);
    AssertEquals('Ada', Source.DataSet.FieldByName('Vornamen').AsString);
    Transaction.StartTransaction;
    for I := Low(Paths) to High(Paths) do
    begin
      Applied[I] := SetAcl(Paths[I], '/deny', '*S-1-1-0:(WD,AD,WEA,WA)');
      AssertTrue('The temporary ACL must deny writes.', Applied[I]);
    end;
    for I := Low(Digests) to High(Digests) do
    begin
      Handle := FileOpen(Paths[I], fmOpenReadWrite or fmShareDenyNone);
      if Handle >= 0 then FileClose(Handle);
      AssertTrue('Write access must actually be denied.', Handle < 0);
    end;
    Created := CreateDir(ProbeDirectory);
    if Created then RemoveDir(ProbeDirectory);
    AssertFalse('Creating a directory inside the tenant must be denied.', Created);
    AssertEquals('Adler', Source.DataSet.FieldByName('Name').AsString);
    NameWriter := CreatePersonNameWriter(Session);
    WriteDenied := False;
    try
      NameWriter.Save(10, 'Adler', 'Ada', 'Berg', 'Ada');
    except
      on E: EDBParadoxFamilyLockError do WriteDenied := True;
    end;
    AssertTrue('The person writer must report denied access.', WriteDenied);
    NameWriter := nil;
    Query.SQL.Text := 'UPDATE AWD SET Name = :name WHERE Nummer = :id';
    Query.ParamByName('name').AsString := 'Berg';
    Query.ParamByName('id').AsInteger := 10;
    WriteDenied := False;
    try
      Query.ExecSQL;
    except
      on E: EDBParadoxFamilyLockError do WriteDenied := True;
    end;
    AssertTrue('The writer must report the revoked permission.', WriteDenied);
    Transaction.Rollback;
    AssertEquals('Adler', Source.DataSet.FieldByName('Name').AsString);
    Session := nil;
    FreeAndNil(Owner);
    Owner := TComponent.Create(nil);
    Session := PrepareConfiguredTenantSession(Owner, Root);
    AssertTrue(Session.Capabilities.CanRead);
    AssertFalse(Session.Capabilities.CanEdit);
    Source := Session.ActiveModule.OpenConfiguredPersonSelection;
    AssertEquals('Adler', Source.DataSet.FieldByName('Name').AsString);
    AssertEquals('Ada', Source.DataSet.FieldByName('Vornamen').AsString);
    Session := nil;
    FreeAndNil(Owner);
    for I := Low(Digests) to High(Digests) do
    begin
      AssertEquals(MD5Print(Digests[I]), MD5Print(MD5File(Paths[I])));
      AssertFalse(FileExists(Paths[I] + '.dbparadox.lock'));
    end;
  finally
    NameWriter := nil;
    Query.Free;
    Transaction.Free;
    Writer.Free;
    Session := nil;
    Owner.Free;
    CleanupFailed := False;
    for I := High(Paths) downto Low(Paths) do
      if Applied[I] and not SetAcl(Paths[I], '/remove:d', '*S-1-1-0') then
        CleanupFailed := True;
    DeleteFile(Paths[0]);
    DeleteFile(Paths[1]);
    DeleteFile(Paths[2]);
    DeleteFile(Paths[0] + '.dbparadox.lock');
    RemoveDir(Root);
    AssertFalse('The temporary ACLs must be restored.', CleanupFailed);
  end;
end;
{$ELSE}
begin
  Ignore('Windows ACLs are tested on Windows.');
end;
{$ENDIF}

procedure TTestAHW52ReadOnlyPersonSearch.
  PersonNameWriterCommitsAndRejectsStaleOrUnrepresentableData;
var
  Id: TGUID;
  Root, PersonFile, MarriageFile, IndexFile: string;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  Writer: IAHW52PersonNameWriter;
  Module: TDataModule2;
  Source: TDataSource;
  BeforeDB, BeforePX, BeforeXG, BeforeYG: TMD5Digest;
  IndexBytes: TBytes;
  IndexStream: TFileStream;
  Rejected: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-person-write-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  PersonFile := IncludeTrailingPathDelimiter(Root) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Root) + 'MRG.DB';
  IndexFile := ChangeFileExt(PersonFile, '.PX');
  Owner := nil;
  Session := nil;
  Writer := nil;
  try
    WriteSyntheticIndexedSwitchTable(PersonFile);
    AddSyntheticNameIndex(PersonFile);
    WriteSyntheticMarriageTable(MarriageFile);
    Owner := TComponent.Create(nil);
    Session := PrepareConfiguredTenantSession(Owner, Root);
    Module := Session.ActiveModule;
    Source := Module.OpenConfiguredPersonSelection;
    Writer := CreatePersonNameWriter(Session);
    Writer.Save(10, 'Adler', 'Anna', 'Müller', 'Béla');
    AssertEquals('Adler', Source.DataSet.FieldByName('Name').AsString);
    Module.RefreshConfiguredPersonSelection(Source, 10);
    AssertTrue(Session.ActiveModule = Module);
    AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals('Müller', Source.DataSet.FieldByName('Name').AsUTF8String);
    AssertEquals('Béla', Source.DataSet.FieldByName('Vornamen').AsUTF8String);
    IndexStream := TFileStream.Create(ChangeFileExt(PersonFile, '.XG0'),
      fmOpenRead or fmShareDenyNone);
    try
      IndexBytes := nil;
      SetLength(IndexBytes, IndexStream.Size);
      IndexStream.ReadBuffer(IndexBytes[0], Length(IndexBytes));
    finally
      IndexStream.Free;
    end;
    AssertEquals(Ord('A'), IndexBytes[$800 + 6]);
    AssertEquals(Ord('M'), IndexBytes[$800 + 6 + 46]);
    AssertEquals($81, IndexBytes[$800 + 6 + 46 + 1]);
    BeforeDB := MD5File(PersonFile);
    BeforePX := MD5File(IndexFile);
    BeforeXG := MD5File(ChangeFileExt(PersonFile, '.XG0'));
    BeforeYG := MD5File(ChangeFileExt(PersonFile, '.YG0'));
    Rejected := False;
    try
      Writer.Save(10, 'Adler', 'Anna', 'Berg', 'Berta');
    except
      on E: EPersonNameConflict do Rejected := True;
    end;
    AssertTrue('A stale edit must be rejected.', Rejected);
    Rejected := False;
    try
      Writer.Save(10, 'Müller', 'Béla', 'Euro €', 'Béla');
    except
      on E: EDBParadoxDMLValidationError do Rejected := True;
    end;
    AssertTrue('A character outside CP850 must be rejected.', Rejected);
    AssertEquals(MD5Print(BeforeDB), MD5Print(MD5File(PersonFile)));
    AssertEquals(MD5Print(BeforePX), MD5Print(MD5File(IndexFile)));
    AssertEquals(MD5Print(BeforeXG),
      MD5Print(MD5File(ChangeFileExt(PersonFile, '.XG0'))));
    AssertEquals(MD5Print(BeforeYG),
      MD5Print(MD5File(ChangeFileExt(PersonFile, '.YG0'))));
    Writer := nil;
    Session := nil;
    FreeAndNil(Owner);
    Owner := TComponent.Create(nil);
    Session := PrepareConfiguredTenantSession(Owner, Root);
    Source := Session.ActiveModule.OpenConfiguredPersonSelection;
    AssertEquals('Müller', Source.DataSet.FieldByName('Name').AsUTF8String);
    AssertEquals('Béla', Source.DataSet.FieldByName('Vornamen').AsUTF8String);
  finally
    Writer := nil;
    Session := nil;
    Owner.Free;
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(PersonFile);
    DeleteFile(IndexFile);
    DeleteFile(ChangeFileExt(PersonFile, '.XG0'));
    DeleteFile(ChangeFileExt(PersonFile, '.YG0'));
    DeleteFile(MarriageFile);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.PictureDataModuleAdapterTracksTenantLifecycle;
var
  Id: TGUID;
  Root: string;
  Dirs, Files, Marriages, Images: array[0..1] of string;
  Modules: array[0..1] of TDataModule2;
  Readers: array[0..1] of IAHW52PictureGalleryRepository;
  Pictures: TAHW52PictureImages;
  VM: IAHW52PicturesViewModel;
  Stream: TFileStream;
  I: Integer;
  Rejected: Boolean;
  Value: Byte;
  JPEG: TFPMemoryImage;
  Writer: TFPWriterJPEG;
  Sources: TAHW52ConfiguredGraphicSources;
  Ancestor: TAHW52AncestorGraphicSource;
  Photo: TBytes;
  PortraitHandle: IAHNGrafikBild;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-picture-dm-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  for I := 0 to 1 do
  begin
    Dirs[I] := Root + PathDelim + IntToStr(I);
    AssertTrue(CreateDir(Dirs[I]));
    AssertTrue(CreateDir(Dirs[I] + PathDelim + 'bilder'));
    Files[I] := Dirs[I] + PathDelim + 'AWD.DB';
    Marriages[I] := Dirs[I] + PathDelim + 'MRG.DB';
    Images[I] := Dirs[I] + PathDelim + 'bilder' + PathDelim + 'b10a.jpg';
    Modules[I] := nil;
    WriteSyntheticPreviewTable(Files[I]);
    WriteSyntheticMarriageTable(Marriages[I]);
    Stream := TFileStream.Create(Marriages[I], fmOpenReadWrite);
    try
      Value := 0;
      Stream.Position := 6; Stream.WriteBuffer(Value, 1);
      Stream.Position := $0C; Stream.WriteBuffer(Value, 1);
      Stream.Position := $0E; Stream.WriteBuffer(Value, 1);
      Stream.Position := $10; Stream.WriteBuffer(Value, 1);
    finally
      Stream.Free;
    end;
    Stream := TFileStream.Create(Images[I], fmCreate);
    try
      if I = 0 then
      begin
        JPEG := TFPMemoryImage.Create(2, 2);
        Writer := TFPWriterJPEG.Create;
        try
          JPEG.SaveToStream(Stream, Writer);
        finally
          Writer.Free;
          JPEG.Free;
        end;
      end
      else
      begin
        Value := 2;
        Stream.WriteBuffer(Value, 1);
      end;
    finally
      Stream.Free;
    end;
  end;
  try
    for I := 0 to 1 do
    begin
      Modules[I] := TDataModule2.PrepareConfiguredTenantWithSelection(
        nil, Dirs[I]);
      Readers[I] := CreateConfiguredPictureDataModuleAdapter(Modules[I]);
      Pictures := Readers[I].ReadPersonPictures(10);
      AssertEquals(1, Length(Pictures));
      AssertEquals(2, Pictures[0].Slot);
      if I = 0 then AssertEquals($FF, Integer(Pictures[0].Content[0]))
      else AssertEquals(2, Integer(Pictures[0].Content[0]));
      AssertEquals(0, Length(Readers[I].ReadPersonPictures(11)));
    end;
    VM := CreateAHW52PicturesViewModel(Readers[0]);
    Pictures := VM.LoadPersonPictures(10);
    AssertEquals('', Pictures[0].ErrorMessage);
    AssertTrue(Length(Pictures[0].Content) > 0);
    VM := CreateAHW52PicturesViewModel(Readers[1]);
    Pictures := VM.LoadPersonPictures(10);
    AssertTrue(Pictures[0].ErrorMessage <> '');
    AssertEquals(0, Length(Pictures[0].Content));
    Sources := TAHW52ConfiguredGraphicSources.Create(Modules[0],
      Modules[0].OpenConfiguredPersonSelection);
    try
      Ancestor := Sources.NewAncestorSource;
      try
        PortraitHandle := Ancestor.Bild(10);
        Photo := PortraitHandle.Laden;
        AssertTrue(Length(Photo) > 0);
        AssertEquals($FF, Integer(Photo[0]));
      finally
        Ancestor.Free;
      end;
    finally
      Sources.Free;
    end;
    Modules[0].CloseDataAccess;
    Modules[0].InitializeDataAccess(Dirs[0]);
    Modules[0].OpenConfiguredPersonSelection;
    Rejected := False;
    try
      Readers[0].ReadPersonPictures(10);
    except
      on EDataModuleInterfaceUnavailable do Rejected := True;
    end;
    AssertTrue('An old adapter must not follow a reopened tenant.', Rejected);
    Rejected := False;
    try
      Photo := PortraitHandle.Laden;
    except
      on EDataModuleInterfaceUnavailable do Rejected := True;
    end;
    AssertTrue('An old chart must not follow a reopened tenant.', Rejected);
    FreeAndNil(Modules[1]);
    Rejected := False;
    try
      Readers[1].ReadPersonPictures(10);
    except
      on EDataModuleInterfaceUnavailable do Rejected := True;
    end;
    AssertTrue('An old adapter must not outlive its data module.', Rejected);
  finally
    VM := nil;
    PortraitHandle := nil;
    for I := 0 to 1 do
    begin
      Readers[I] := nil;
      Modules[I].Free;
      DeleteFile(Images[I]);
      DeleteFile(Files[I]);
      DeleteFile(Marriages[I]);
      RemoveDir(Dirs[I] + PathDelim + 'bilder');
      RemoveDir(Dirs[I]);
    end;
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredMainSwitchesAndClosesTenant;
var
  Id: TGUID;
  Root, TenantA, TenantB: string;
  Files: array[0..3] of string;
  Digests: array[0..3] of TMD5Digest;
  Main: TFailingBindMainForm;
  ModuleA: TDataModule2;
  Indicator: TLabel;
  SwitchItem, CloseItem: TMenuItem;
  Details: TMemo;
  I: Integer;
  Rejected: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-main-switch-' + GUIDToString(Id);
  TenantA := IncludeTrailingPathDelimiter(Root) + 'Mandant A';
  TenantB := IncludeTrailingPathDelimiter(Root) + 'Mandant B';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(TenantA));
  AssertTrue(CreateDir(TenantB));
  Files[0] := IncludeTrailingPathDelimiter(TenantA) + 'AWD.DB';
  Files[1] := IncludeTrailingPathDelimiter(TenantA) + 'MRG.DB';
  Files[2] := IncludeTrailingPathDelimiter(TenantB) + 'AWD.DB';
  Files[3] := IncludeTrailingPathDelimiter(TenantB) + 'MRG.DB';
  WriteSyntheticSwitchTable(Files[0], 'Adler', 'Anna', 'Anton');
  WriteSyntheticMarriageTable(Files[1]);
  WriteSyntheticSwitchTable(Files[2], 'Berg', 'Berta', 'Bruno');
  WriteSyntheticMarriageTable(Files[3]);
  for I := Low(Files) to High(Files) do
    Digests[I] := MD5File(Files[I]);
  Application.Initialize;
  Main := TFailingBindMainForm.Create(nil);
  try
    Main.SwitchConfiguredTenant(TenantA);
    Indicator := Main.FindComponent('ConfiguredTenantIndicator') as TLabel;
    SwitchItem := Main.FindComponent('ConfiguredTenantSwitch') as TMenuItem;
    CloseItem := Main.FindComponent('ConfiguredTenantClose') as TMenuItem;
    Details := Main.DetailsFrame.FindComponent(
      'ReadOnlyPersonDetails') as TMemo;
    AssertNotNull(Indicator);
    AssertNotNull(SwitchItem);
    AssertNotNull(CloseItem);
    AssertTrue(SwitchItem.Enabled);
    AssertTrue(CloseItem.Enabled);
    AssertTrue(Pos(ExpandFileName(TenantA), Indicator.Caption) > 0);
    AssertEquals('Adler', Main.AuswahlFrame.dbgPersonen.DataSource.
      DataSet.FieldByName('Name').AsString);
    ModuleA := DataModule2;
    AssertNotNull(ModuleA);

    Rejected := False;
    try
      Main.SwitchConfiguredTenant(IncludeTrailingPathDelimiter(Root) + 'missing');
    except
      on E: Exception do Rejected := True;
    end;
    AssertTrue('An invalid candidate must be rejected.', Rejected);
    AssertTrue('An invalid candidate must retain the current module.',
      DataModule2 = ModuleA);
    AssertEquals('Adler', Main.AuswahlFrame.dbgPersonen.DataSource.
      DataSet.FieldByName('Name').AsString);
    AssertTrue(Pos(ExpandFileName(TenantA), Indicator.Caption) > 0);

    Main.FailNextBinding := True;
    Rejected := False;
    try
      Main.SwitchConfiguredTenant(TenantB);
    except
      on E: EPreviewSyntheticFailure do
        Rejected := E.Message = 'injected binding failure';
    end;
    AssertTrue('A failed binding must reject the switch.', Rejected);
    AssertTrue('A failed binding must restore the previous module.',
      DataModule2 = ModuleA);
    AssertEquals('Adler', Main.AuswahlFrame.dbgPersonen.DataSource.
      DataSet.FieldByName('Name').AsString);
    AssertTrue(Pos(ExpandFileName(TenantA), Indicator.Caption) > 0);

    Main.SwitchConfiguredTenant(TenantB);
    AssertTrue('A successful switch must replace the module.',
      (DataModule2 <> nil) and (DataModule2 <> ModuleA));
    AssertEquals('Berg', Main.AuswahlFrame.dbgPersonen.DataSource.
      DataSet.FieldByName('Name').AsString);
    AssertEquals(0, Pos('Adler', Details.Text));
    AssertTrue(Pos(ExpandFileName(TenantB), Indicator.Caption) > 0);

    Main.CloseConfiguredTenant;
    AssertNull('Closing must clear the legacy module global.', DataModule2);
    AssertEquals('Kein Mandant geöffnet.', Indicator.Caption);
    AssertEquals('', Indicator.Hint);
    AssertNull(Main.AuswahlFrame.dbgPersonen.DataSource);
    AssertFalse(Main.PageControl1.Visible);
    AssertFalse(CloseItem.Enabled);
    AssertTrue(SwitchItem.Enabled);
    AssertEquals('Keine Person ausgewählt.', Trim(Details.Text));

    Main.SwitchConfiguredTenant(TenantA);
    AssertNotNull(DataModule2);
    AssertEquals('Adler', Main.AuswahlFrame.dbgPersonen.DataSource.
      DataSet.FieldByName('Name').AsString);
    Main.CloseConfiguredTenant;
    AssertNull(DataModule2);
  finally
    try
      Main.CloseConfiguredTenant;
    except
      on E: Exception do ;
    end;
    Main.Free;
    for I := Low(Files) to High(Files) do
    begin
      AssertEquals(MD5Print(Digests[I]), MD5Print(MD5File(Files[I])));
      AssertFalse(FileExists(Files[I] + '.dbparadox.lock'));
      DeleteFile(Files[I]);
    end;
    RemoveDir(ExcludeTrailingPathDelimiter(TenantA));
    RemoveDir(ExcludeTrailingPathDelimiter(TenantB));
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NewMainWindowSwitchesAndClosesTenant;
var
  Id: TGUID;
  Root, TenantA, TenantB: string;
  Files: array[0..3] of string;
  Digests: array[0..3] of TMD5Digest;
  Main: TAHNHauptfenster;
  Selection: TAuswahlFrame;
  Status: TLabel;
  Page: TPageControl;
  CloseItem, SwitchItem, NameItem, SourceItem,
    ProfessionItem, HouseNameItem: TMenuItem;
  AddrMemo, TextMemo, EditMemo: TMemo;
  EditGrid, SiblingGrid: TStringGrid;
  I: Integer;
  Rejected, OldRequireResource: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-new-main-switch-' + GUIDToString(Id);
  TenantA := IncludeTrailingPathDelimiter(Root) + 'Mandant A';
  TenantB := IncludeTrailingPathDelimiter(Root) + 'Mandant B';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(TenantA));
  AssertTrue(CreateDir(TenantB));
  Files[0] := IncludeTrailingPathDelimiter(TenantA) + 'AWD.DB';
  Files[1] := IncludeTrailingPathDelimiter(TenantA) + 'MRG.DB';
  Files[2] := IncludeTrailingPathDelimiter(TenantB) + 'AWD.DB';
  Files[3] := IncludeTrailingPathDelimiter(TenantB) + 'MRG.DB';
  WriteSyntheticSwitchTable(Files[0], 'Adler', 'Anna', 'Anton');
  WriteSyntheticMarriageTable(Files[1]);
  WriteSyntheticSwitchTable(Files[2], 'Berg', 'Berta', 'Bruno');
  WriteSyntheticMarriageTable(Files[3]);
  for I := Low(Files) to High(Files) do
    Digests[I] := MD5File(Files[I]);
  Application.Initialize;
  OldRequireResource := RequireDerivedFormResource;
  RequireDerivedFormResource := True;
  Main := nil;
  try
    Main := TAHNHauptfenster.Create(nil);
  finally
    RequireDerivedFormResource := OldRequireResource;
  end;
  try
    Selection := Main.FindComponent('AuswahlFrame') as TAuswahlFrame;
    Status := Main.FindComponent('MandantStatus') as TLabel;
    Page := Main.FindComponent('pagWert1') as TPageControl;
    SwitchItem := Main.FindComponent('MandantOeffnenWechseln') as TMenuItem;
    CloseItem := Main.FindComponent('MandantSchliessen') as TMenuItem;
    NameItem := Main.FindComponent('Namensliste1') as TMenuItem;
    SourceItem := Main.FindComponent('Quellenliste1') as TMenuItem;
    ProfessionItem := Main.FindComponent('BerufeVerwaltung1') as TMenuItem;
    HouseNameItem := Main.FindComponent('HofnamenVerwaltung1') as TMenuItem;
    AssertNotNull(Selection);
    AssertNotNull(Status);
    AssertNotNull(Page);
    AssertNotNull(SwitchItem);
    AssertNotNull(CloseItem);
    AssertNotNull(NameItem);
    AssertNotNull(SourceItem);
    AssertNotNull(ProfessionItem);
    AssertNotNull(HouseNameItem);
    AssertEquals('Kein Mandant geöffnet.', Status.Caption);
    AssertFalse(Page.Visible);
    AssertFalse(CloseItem.Enabled);
    AssertFalse(NameItem.Enabled);
    AssertFalse(SourceItem.Enabled);
    AssertFalse(ProfessionItem.Enabled);
    AssertFalse(HouseNameItem.Enabled);

    Main.SwitchTenant(TenantA);
    AssertEquals(ExpandFileName(TenantA), Main.ActiveDirectory);
    AssertTrue(Page.Visible);
    AssertTrue(CloseItem.Enabled);
    AssertTrue(NameItem.Enabled);
    AssertTrue(SourceItem.Enabled);
    AssertTrue(ProfessionItem.Enabled);
    AssertTrue(HouseNameItem.Enabled);
    AssertTrue(Pos(ExpandFileName(TenantA), Status.Caption) > 0);
    AssertEquals('Adler', Selection.dbgPersonen.DataSource.DataSet.
      FieldByName('Name').AsString);

    AddrMemo := (Main.FindComponent('AdresseFrame') as TAdresseFrame).
      FindComponent('ReadOnlyPersonAddress') as TMemo;
    TextMemo := (Main.FindComponent('TextFrame') as TTextFrame).
      FindComponent('ReadOnlyPersonText') as TMemo;
    EditMemo := (Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame).
      FindComponent('ReadOnlyPersonContext') as TMemo;
    EditGrid := (Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame).
      FindComponent('grdKinder') as TStringGrid;
    SiblingGrid := (Main.FindComponent('GeschwisterFrame') as
      TGeschwisterFrame).FindComponent('grdGeschwister') as TStringGrid;
    AssertNotNull(AddrMemo);
    AssertNotNull(TextMemo);
    AssertNotNull(EditMemo);
    AssertNotNull(EditGrid);
    AssertNotNull(SiblingGrid);
    AssertFalse('The compatibility address memo must stay hidden.',
      AddrMemo.Visible);
    AssertFalse('The compatibility text memo must stay hidden.',
      TextMemo.Visible);
    AssertTrue('The production address panel must stay visible.',
      (Main.FindComponent('AdresseFrame') as TAdresseFrame).panAdresse.Visible);
    AssertTrue('The production address fields must stay read-only.',
      (Main.FindComponent('AdresseFrame') as TAdresseFrame).
        dbeAnschrift1.ReadOnly);
    AssertTrue('The production text memo must stay visible.',
      (Main.FindComponent('TextFrame') as TTextFrame).dbmKommentar.Visible);
    AssertTrue('The production text memo must stay read-only.',
      (Main.FindComponent('TextFrame') as TTextFrame).dbmKommentar.ReadOnly);
    AssertEquals(0, AddrMemo.Constraints.MaxWidth);
    AssertEquals(0, AddrMemo.Constraints.MaxHeight);
    AssertTrue(AddrMemo.Align = alClient);
    AssertEquals(0, TextMemo.Constraints.MaxWidth);
    AssertEquals(0, TextMemo.Constraints.MaxHeight);
    AssertTrue(TextMemo.Align = alClient);
    AssertTrue('Bearbeiten memo must fill the frame width.',
      EditMemo.Width > 300);
    AssertEquals(EditMemo.Width, EditGrid.Width);
    AssertTrue('Bearbeiten child grid must fill the frame height.',
      EditGrid.Height > 100);
    AssertTrue('Sibling parents column must be readable.',
      SiblingGrid.ColWidths[2] >= 100);

    Rejected := False;
    try
      Main.SwitchTenant(IncludeTrailingPathDelimiter(Root) + 'missing');
    except
      on E: Exception do Rejected := True;
    end;
    AssertTrue('An invalid candidate must be rejected.', Rejected);
    AssertEquals(ExpandFileName(TenantA), Main.ActiveDirectory);
    AssertEquals('Adler', Selection.dbgPersonen.DataSource.DataSet.
      FieldByName('Name').AsString);

    Main.SwitchTenant(TenantB);
    AssertEquals(ExpandFileName(TenantB), Main.ActiveDirectory);
    AssertEquals('Berg', Selection.dbgPersonen.DataSource.DataSet.
      FieldByName('Name').AsString);
    AssertEquals(0, Pos('Adler', Selection.dbgPersonen.DataSource.DataSet.
      FieldByName('Name').AsString));
    AssertTrue(Pos(ExpandFileName(TenantB), Status.Caption) > 0);

    Main.CloseTenant;
    AssertEquals('', Main.ActiveDirectory);
    AssertEquals('Kein Mandant geöffnet.', Status.Caption);
    AssertFalse(Page.Visible);
    AssertFalse(CloseItem.Enabled);
    AssertFalse(NameItem.Enabled);
    AssertFalse(SourceItem.Enabled);
    AssertFalse(ProfessionItem.Enabled);
    AssertFalse(HouseNameItem.Enabled);
    AssertNull(Selection.dbgPersonen.DataSource);
    AssertTrue(SwitchItem.Enabled);

    Main.SwitchTenant(TenantA);
    AssertEquals(ExpandFileName(TenantA), Main.ActiveDirectory);
    AssertEquals('Adler', Selection.dbgPersonen.DataSource.DataSet.
      FieldByName('Name').AsString);
    Main.CloseTenant;
    AssertEquals('', Main.ActiveDirectory);
  finally
    Main.CloseTenant;
    Main.Free;
    for I := Low(Files) to High(Files) do
    begin
      AssertEquals(MD5Print(Digests[I]), MD5Print(MD5File(Files[I])));
      AssertFalse(FileExists(Files[I] + '.dbparadox.lock'));
      DeleteFile(Files[I]);
    end;
    RemoveDir(ExcludeTrailingPathDelimiter(TenantA));
    RemoveDir(ExcludeTrailingPathDelimiter(TenantB));
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.
  NewMainWindowSurvivesExternalModuleRelease;
var
  Id: TGUID;
  Root, Tenant, PersonFile, MarriageFile: string;
  Main: TAHNHauptfenster;
  Module: TDataModule2;
  I: Integer;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-new-main-release-' + GUIDToString(Id);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  AssertTrue(ForceDirectories(Tenant));
  WriteSyntheticSwitchTable(PersonFile, 'Adler', 'Anna', 'Anton');
  WriteSyntheticMarriageTable(MarriageFile);
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    Main.SwitchTenant(Tenant);
    AssertEquals(ExpandFileName(Tenant), Main.ActiveDirectory);
    Module := nil;
    for I := 0 to Application.ComponentCount - 1 do
      if (Application.Components[I] is TDataModule2) and
         SameFileName(TDataModule2(Application.Components[I]).
           ReadOnlyPersonSelectionDirectory, Tenant) then
      begin
        Module := TDataModule2(Application.Components[I]);
        Break;
      end;
    AssertNotNull('The tenant module must be owned by the application.',
      Module);
    Module.Free;
    AssertEquals('', Main.ActiveDirectory);
    Main.CloseTenant;
  finally
    Main.Free;
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(MarriageFile);
    DeleteFile(ChangeFileExt(MarriageFile, '.PX'));
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(MarriageFile + '.dbparadox.lock');
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NewMainWindowTenantLineAndCaption;
var
  Id: TGUID;
  Root, TenantA, TenantB, CaptionA, CaptionB: string;
  Files: array[0..3] of string;
  DigestA, DigestB: TMD5Digest;
  Stream: TFileStream;
  Main: TAHNHauptfenster;
  Status: TLabel;
  I: Integer;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-new-main-caption-' + GUIDToString(Id);
  TenantA := IncludeTrailingPathDelimiter(Root) + 'Mandant A';
  TenantB := IncludeTrailingPathDelimiter(Root) + 'Mandant B';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(TenantA));
  AssertTrue(CreateDir(TenantB));
  Files[0] := IncludeTrailingPathDelimiter(TenantA) + 'AWD.DB';
  Files[1] := IncludeTrailingPathDelimiter(TenantA) + 'MRG.DB';
  Files[2] := IncludeTrailingPathDelimiter(TenantB) + 'AWD.DB';
  Files[3] := IncludeTrailingPathDelimiter(TenantB) + 'MRG.DB';
  WriteSyntheticSwitchTable(Files[0], 'Adler', 'Anna', 'Anton');
  WriteSyntheticMarriageTable(Files[1]);
  WriteSyntheticSwitchTable(Files[2], 'Berg', 'Berta', 'Bruno');
  WriteSyntheticMarriageTable(Files[3]);
  CaptionA := IncludeTrailingPathDelimiter(TenantA) + 'par.cfg';
  CaptionB := IncludeTrailingPathDelimiter(TenantB) + 'par.cfg';
  WriteLegacyTenantCaption(CaptionA, 'Muster-Mandant aus GedCom UTF8-2');
  DigestA := MD5File(CaptionA);
  Stream := TFileStream.Create(CaptionB, fmCreate);
  try
    Stream.WriteBuffer('kurz', 4);
  finally
    Stream.Free;
  end;
  DigestB := MD5File(CaptionB);
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    Status := Main.FindComponent('MandantStatus') as TLabel;
    AssertNotNull(Status);
    AssertTrue('The tenant line under the menu must be visible.',
      Status.Visible);
    AssertTrue(Status.Align = alTop);
    AssertEquals(AHW52DefaultCaption, Main.Caption);
    AssertEquals('Kein Mandant geöffnet.', Status.Caption);

    Main.SwitchTenant(TenantA);
    AssertEquals('Muster-Mandant aus GedCom UTF8-2', Main.Caption);
    AssertEquals('Muster-Mandant aus GedCom UTF8-2', Application.Title);
    AssertTrue(Status.Visible);
    AssertTrue(Pos(ExpandFileName(TenantA), Status.Caption) > 0);
    AssertTrue(Pos('(bearbeitbar)', Status.Caption) > 0);
    AssertEquals(MD5Print(DigestA), MD5Print(MD5File(CaptionA)));

    Main.SwitchTenant(TenantB);
    AssertEquals(AHW52DefaultCaption, Main.Caption);
    AssertEquals(AHW52DefaultCaption, Application.Title);
    AssertEquals(MD5Print(DigestB), MD5Print(MD5File(CaptionB)));

    Main.CloseTenant;
    AssertEquals(AHW52DefaultCaption, Main.Caption);
    AssertEquals(AHW52DefaultCaption, Application.Title);
    AssertEquals('Kein Mandant geöffnet.', Status.Caption);
    AssertTrue(Status.Visible);
  finally
    Main.CloseTenant;
    Main.Free;
    DeleteFile(CaptionA);
    DeleteFile(CaptionB);
    for I := Low(Files) to High(Files) do
      DeleteFile(Files[I]);
    RemoveDir(ExcludeTrailingPathDelimiter(TenantA));
    RemoveDir(ExcludeTrailingPathDelimiter(TenantB));
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NewMainWindowWritableTenantEditsName;
var
  Id: TGUID;
  Root, PersonFile, MarriageFile: string;
  Main: TAHNHauptfenster;
  Status: TLabel;
  Selection: TAuswahlFrame;
  Details: TDetailsFrame;
  Source: TDataSource;
  Button: TButton;
  Rejected: Boolean;
  {$IFDEF WINDOWS}
  PersonAttributes, MarriageAttributes: LongInt;
  {$ENDIF}
  {$IFDEF UNIX}
  FileInfo: Stat;
  OriginalMode: LongWord;
  {$ENDIF}
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-new-main-writable-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  PersonFile := IncludeTrailingPathDelimiter(Root) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Root) + 'MRG.DB';
  WriteSyntheticIndexedSwitchTable(PersonFile);
  AddSyntheticNameIndex(PersonFile);
  WriteSyntheticMarriageTable(MarriageFile);
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    Main.SwitchTenant(Root);
    Status := Main.FindComponent('MandantStatus') as TLabel;
    Selection := Main.FindComponent('AuswahlFrame') as TAuswahlFrame;
    Details := Main.FindComponent('DetailsFrame') as TDetailsFrame;
    AssertNotNull(Status);
    AssertNotNull(Selection);
    AssertNotNull(Details);
    AssertTrue('Writable tenant must be shown as editable.',
      Pos('(bearbeitbar)', Status.Caption) > 0);
    Button := Details.FindComponent('EditPersonNameButton') as TButton;
    AssertNotNull(Button);
    AssertTrue('Name edit button visible for writable tenant.', Button.Visible);
    AssertTrue('Name edit button enabled for writable tenant.', Button.Enabled);
    AssertTrue('Name edit button has a handler.', Assigned(Button.OnClick));
    Source := Selection.dbgPersonen.DataSource;
    Main.SaveSelectedPersonName(10, 'Adler', 'Anna', 'Müller', 'Béla');
    Application.ProcessMessages;
    AssertEquals('Müller', Source.DataSet.FieldByName('Name').AsUTF8String);
    AssertEquals('Béla', Source.DataSet.FieldByName('Vornamen').AsUTF8String);
    Rejected := False;
    try
      Main.SaveSelectedPersonName(10, 'Adler', 'Anna', 'Berg', 'Berta');
    except
      on E: EPersonNameConflict do Rejected := True;
    end;
    AssertTrue('A stale edit must not overwrite the committed name.', Rejected);

    Main.CloseTenant;
    {$IFDEF WINDOWS}
    PersonAttributes := FileGetAttr(PersonFile);
    MarriageAttributes := FileGetAttr(MarriageFile);
    AssertTrue((PersonAttributes >= 0) and (MarriageAttributes >= 0));
    try
      AssertEquals(0, FileSetAttr(PersonFile,
        PersonAttributes or SysUtils.faReadOnly));
      AssertEquals(0, FileSetAttr(MarriageFile,
        MarriageAttributes or SysUtils.faReadOnly));
      Main.SwitchTenant(Root);
      AssertTrue('Read-only files must be shown as read-only.',
        Pos('(nur Lesen)', Status.Caption) > 0);
      Button := Details.FindComponent('EditPersonNameButton') as TButton;
      AssertNotNull(Button);
      AssertFalse('Name edit must be disabled for read-only files.',
        Button.Enabled);
      Rejected := False;
      try
        Main.SaveSelectedPersonName(10, 'Müller', 'Béla', 'Berg', 'Berta');
      except
        on E: EPersonNameWrite do Rejected := True;
      end;
      AssertTrue('A read-only tenant must refuse name editing.', Rejected);
      Main.CloseTenant;
    finally
      FileSetAttr(PersonFile, PersonAttributes);
      FileSetAttr(MarriageFile, MarriageAttributes);
    end;
    {$ENDIF}
    {$IFDEF UNIX}
    if fpGetEUid <> 0 then
    begin
      FileInfo := Default(Stat);
      AssertEquals(0, fpStat(PChar(PersonFile), FileInfo));
      OriginalMode := FileInfo.st_mode and &7777;
      try
        AssertEquals(0, fpChmod(PChar(PersonFile), &444));
        AssertEquals(0, fpChmod(PChar(MarriageFile), &444));
        Main.SwitchTenant(Root);
        AssertTrue('Read-only files must be shown as read-only.',
          Pos('(nur Lesen)', Status.Caption) > 0);
        Button := Details.FindComponent('EditPersonNameButton') as TButton;
        AssertNotNull(Button);
        AssertFalse('Name edit must be disabled for read-only files.',
          Button.Enabled);
        Rejected := False;
        try
          Main.SaveSelectedPersonName(10, 'Müller', 'Béla', 'Berg', 'Berta');
        except
          on E: EPersonNameWrite do Rejected := True;
        end;
        AssertTrue('A read-only tenant must refuse name editing.', Rejected);
        Main.CloseTenant;
      finally
        fpChmod(PChar(PersonFile), OriginalMode);
        fpChmod(PChar(MarriageFile), OriginalMode);
      end;
    end;
    {$ENDIF}
  finally
    Main.CloseTenant;
    Main.Free;
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(ChangeFileExt(PersonFile, '.PX') + '.dbparadox.lock');
    DeleteFile(MarriageFile + '.dbparadox.lock');
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(ChangeFileExt(PersonFile, '.XG0'));
    DeleteFile(ChangeFileExt(PersonFile, '.YG0'));
    DeleteFile(MarriageFile);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.
  NewMainWindowSelectionListIndependentSortedAndOpensPerson;
var
  Id: TGUID;
  Root, Tenant, SourceFile, MarriageFile: string;
  Main: TAHNHauptfenster;
  Selection: TAuswahlFrame;
  EditFrame: TBearbeitenFrame;
  Page: TPageControl;
  AuswahlTab, BearbeitenTab: TTabSheet;
  ListSource, MainSource: TDataSource;
  ListData, MainData: TDataSet;
  NumberEdit, SurnameEdit, GivenEdit: TEdit;
  NumberButton, NameButton: TButton;
  NumberStatus, NameStatus: TLabel;
  Key: Word;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-new-main-selection-list-' + GUIDToString(Id);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  SourceFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  WriteSyntheticRelativesTable(SourceFile);
  WriteSyntheticMarriageTable(MarriageFile);
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    Selection := Main.FindComponent('AuswahlFrame') as TAuswahlFrame;
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    Page := Main.FindComponent('pagWert1') as TPageControl;
    AuswahlTab := Main.FindComponent('tabAuswahl') as TTabSheet;
    BearbeitenTab := Main.FindComponent('tabBearbeiten') as TTabSheet;
    AssertNotNull(Selection);
    AssertNotNull(EditFrame);
    AssertNotNull(Page);
    AssertNotNull(AuswahlTab);
    AssertNotNull(BearbeitenTab);

    Main.SwitchTenant(Tenant);
    ListSource := Selection.dbgPersonen.DataSource;
    MainSource := EditFrame.dbeVornamen.DataSource;
    AssertNotNull('The selection tab must have its own source.', ListSource);
    AssertNotNull('The other tabs must keep the main source.', MainSource);
    AssertTrue('The selection tab must not share the main cursor.',
      ListSource <> MainSource);
    AssertTrue('The selection list must be read-only.',
      ListSource.DataSet is TBufDataset);
    AssertTrue('The selection list must keep its read-only flag.',
      TBufDataset(ListSource.DataSet).ReadOnly);
    AssertFalse('The selection list must not be modifiable.',
      ListSource.DataSet.CanModify);
    AssertFalse('The selection list must keep AutoEdit off.',
      ListSource.AutoEdit);
    ListData := ListSource.DataSet;
    MainData := MainSource.DataSet;
    AssertEquals('The main cursor starts on the first table record.', 6,
      MainData.FieldByName('Nummer').AsInteger);
    AssertEquals('The selection list is sorted by name.', 'Mustermann',
      ListData.FieldByName('Name').AsString);
    AssertEquals('The selection list sorts given names as second key.',
      'Erwin', ListData.FieldByName('Vornamen').AsString);
    AssertEquals('The first selection row is person 11.', 11,
      ListData.FieldByName('Nummer').AsInteger);

    AssertTrue(ListData.Locate('Nummer', 18, []));
    AssertEquals('The independent list cursor moved.', 18,
      ListData.FieldByName('Nummer').AsInteger);
    AssertEquals('Moving the list must not move the main cursor.', 6,
      MainData.FieldByName('Nummer').AsInteger);
    AssertEquals('Other tabs must still show the main person.', 'Markus',
      EditFrame.dbeVornamen.DataSource.DataSet.
        FieldByName('Vornamen').AsString);

    Selection.GridTitleClick(Selection.dbgPersonen.Columns[1]);
    AssertEquals('Sorting keeps the selected list row.', 18,
      ListData.FieldByName('Nummer').AsInteger);
    ListData.First;
    AssertEquals('First header click sorts names descending.', 'Schuechter',
      ListData.FieldByName('Name').AsString);
    AssertEquals('Descending names keep given-name order as tie-break.',
      'Altmutter', ListData.FieldByName('Vornamen').AsString);
    AssertTrue(ListData.Locate('Nummer', 18, []));
    Selection.GridTitleClick(Selection.dbgPersonen.Columns[1]);
    AssertEquals('Sorting keeps the selected list row after the second click.',
      18, ListData.FieldByName('Nummer').AsInteger);
    ListData.First;
    AssertEquals('Second header click sorts names ascending again.',
      'Mustermann', ListData.FieldByName('Name').AsString);
    AssertEquals('Ascending first row is person 11 again.', 11,
      ListData.FieldByName('Nummer').AsInteger);
    Selection.GridTitleClick(Selection.dbgPersonen.Columns[0]);
    ListData.First;
    AssertEquals('Header click sorts numbers ascending.', 1,
      ListData.FieldByName('Nummer').AsInteger);
    Selection.GridTitleClick(Selection.dbgPersonen.Columns[0]);
    ListData.First;
    AssertEquals('Second number click sorts numbers descending.', 101,
      ListData.FieldByName('Nummer').AsInteger);
    Selection.GridTitleClick(Selection.dbgPersonen.Columns[1]);
    ListData.First;
    AssertEquals('Name sorting is restored with one click.', 11,
      ListData.FieldByName('Nummer').AsInteger);

    NumberEdit := Selection.FindComponent('PersonNumberEdit') as TEdit;
    NumberButton := Selection.FindComponent(
      'FindPersonNumberButton') as TButton;
    NumberStatus := Selection.FindComponent('PersonNumberStatus') as TLabel;
    NumberEdit.Text := '18';
    NumberButton.Click;
    AssertEquals('Person ausgewählt.', NumberStatus.Caption);
    AssertEquals('The number search positions the independent list.', 18,
      ListData.FieldByName('Nummer').AsInteger);
    AssertEquals('The number search must not move the main cursor.', 6,
      MainData.FieldByName('Nummer').AsInteger);
    SurnameEdit := Selection.FindComponent('PersonSurnameEdit') as TEdit;
    GivenEdit := Selection.FindComponent('PersonGivenNamesEdit') as TEdit;
    NameButton := Selection.FindComponent('FindPersonNameButton') as TButton;
    NameStatus := Selection.FindComponent('PersonNameStatus') as TLabel;
    SurnameEdit.Text := 'schue';
    GivenEdit.Text := 'wil';
    NameButton.Click;
    AssertEquals('Passende Person ausgewählt.', NameStatus.Caption);
    AssertEquals('The name search positions the independent list.', 18,
      ListData.FieldByName('Nummer').AsInteger);
    AssertEquals('The name search must not move the main cursor.', 6,
      MainData.FieldByName('Nummer').AsInteger);

    Page.ActivePage := AuswahlTab;
    Selection.GridDblClick(Selection.dbgPersonen);
    AssertEquals('Double click opens the selected list person.', 18,
      MainData.FieldByName('Nummer').AsInteger);
    AssertEquals('Double click activates the Bearbeiten tab.', 'tabBearbeiten',
      Page.ActivePage.Name);
    AssertEquals('The edit frame shows the opened person.', 'Wilhelm',
      EditFrame.dbeVornamen.DataSource.DataSet.
        FieldByName('Vornamen').AsString);

    Page.ActivePage := AuswahlTab;
    AssertTrue(ListData.Locate('Nummer', 11, []));
    Key := VK_RETURN;
    Selection.GridKeyDown(Selection.dbgPersonen, Key, []);
    AssertEquals(0, Key);
    AssertEquals('Enter opens the selected list person.', 11,
      MainData.FieldByName('Nummer').AsInteger);
    AssertEquals('Enter activates the Bearbeiten tab.', 'tabBearbeiten',
      Page.ActivePage.Name);
  finally
    Main.CloseTenant;
    Main.Free;
    DeleteFile(SourceFile);
    DeleteFile(MarriageFile);
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NewMainWindowFamilyJumpNavigation;
var
  Id: TGUID;
  Root, TenantA, TenantB: string;
  Main: TAHNHauptfenster;
  Selection: TAuswahlFrame;
  EditFrame: TBearbeitenFrame;
  Source: TDataSource;
  AdoptFather, AdoptMother: TEdit;
  Grid: TStringGrid;
  Number: LongInt;
  Key: Word;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-new-main-family-jump-' + GUIDToString(Id);
  TenantA := IncludeTrailingPathDelimiter(Root) + 'Mandant A';
  TenantB := IncludeTrailingPathDelimiter(Root) + 'Mandant B';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(TenantA));
  AssertTrue(CreateDir(TenantB));
  WriteSyntheticRelativesTable(IncludeTrailingPathDelimiter(TenantA) + 'AWD.DB');
  WriteSyntheticMarriageTable(IncludeTrailingPathDelimiter(TenantA) + 'MRG.DB');
  WriteSyntheticAdoptionTable(IncludeTrailingPathDelimiter(TenantA) + 'adp.DB');
  WriteSyntheticParentTable(IncludeTrailingPathDelimiter(TenantB) + 'AWD.DB',
    False, False, False, True);
  WriteSyntheticPartnershipTable(IncludeTrailingPathDelimiter(TenantB) +
    'MRG.DB');
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    Selection := Main.FindComponent('AuswahlFrame') as TAuswahlFrame;
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    AssertNotNull(Selection);
    AssertNotNull(EditFrame);
    Main.SwitchTenant(TenantA);
    Source := EditFrame.dbeVornamen.DataSource;
    AssertTrue(Source.DataSet.Locate('Nummer', 6, []));
    EditFrame.TabSheet2Enter(nil);
    AdoptFather := EditFrame.FindComponent('ReadOnlyAdoptFatherEdit') as TEdit;
    AdoptMother := EditFrame.FindComponent('ReadOnlyAdoptMotherEdit') as TEdit;
    AssertNotNull(AdoptFather);
    AssertNotNull(AdoptMother);
    AssertTrue('Biological father field is focusable.', EditFrame.edtName.TabStop);
    AssertTrue('Biological mother field is focusable.', EditFrame.edtVorname.TabStop);
    AssertTrue('Adoptive father field is focusable.', AdoptFather.TabStop);
    AssertTrue('Adoptive mother field is focusable.', AdoptMother.TabStop);
    AssertTrue('Father jump target missing.',
      EditFrame.ViewModel.ElternSprung(0, Number));
    AssertEquals(18, Number);
    AssertTrue('Mother jump target missing.',
      EditFrame.ViewModel.ElternSprung(1, Number));
    AssertEquals(17, Number);
    AssertTrue('Adoptive father jump target missing.',
      EditFrame.ViewModel.ElternSprung(2, Number));
    AssertEquals(1, Number);
    AssertTrue('Adoptive mother jump target missing.',
      EditFrame.ViewModel.ElternSprung(3, Number));
    AssertEquals(17, Number);

    EditFrame.ElternDoppelklick(EditFrame.edtName);
    AssertEquals(18, Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Source.DataSet.Locate('Nummer', 6, []));
    Key := VK_RETURN;
    EditFrame.edtName.OnKeyDown(EditFrame.edtName, Key, []);
    AssertEquals(0, Key);
    AssertEquals(18, Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Source.DataSet.Locate('Nummer', 6, []));
    EditFrame.ElternDoppelklick(EditFrame.edtVorname);
    AssertEquals(17, Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Source.DataSet.Locate('Nummer', 6, []));
    Key := VK_RETURN;
    EditFrame.edtVorname.OnKeyDown(EditFrame.edtVorname, Key, []);
    AssertEquals(0, Key);
    AssertEquals(17, Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Source.DataSet.Locate('Nummer', 6, []));
    EditFrame.ElternDoppelklick(AdoptFather);
    AssertEquals(1, Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Source.DataSet.Locate('Nummer', 6, []));
    Key := VK_RETURN;
    AdoptFather.OnKeyDown(AdoptFather, Key, []);
    AssertEquals(0, Key);
    AssertEquals(1, Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Source.DataSet.Locate('Nummer', 6, []));
    EditFrame.ElternDoppelklick(AdoptMother);
    AssertEquals(17, Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Source.DataSet.Locate('Nummer', 6, []));
    Key := VK_RETURN;
    AdoptMother.OnKeyDown(AdoptMother, Key, []);
    AssertEquals(0, Key);
    AssertEquals(17, Source.DataSet.FieldByName('Nummer').AsInteger);

    Main.SwitchTenant(TenantB);
    Source := EditFrame.dbeVornamen.DataSource;
    AssertTrue(Source.DataSet.Locate('Nummer', 10, []));
    EditFrame.TabSheet2Enter(nil);
    Grid := EditFrame.grdVerbindungen;
    AssertTrue('Partnership grid visible.', Grid.Visible);
    AssertTrue('Partnership grid is focusable.', Grid.TabStop);
    AssertTrue('Partnership grid rows: ' + IntToStr(Grid.RowCount) + ' / ' +
      EditFrame.lblWert6.Caption + ' / person ' +
      EditFrame.dbeVornamen.DataSource.DataSet.FieldByName('Nummer').AsString,
      Grid.RowCount >= 2);
    AssertTrue('First partnership jump target missing.',
      EditFrame.ViewModel.VerbindungsSprung(0, Number));
    AssertEquals(20, Number);
    AssertTrue('Second partnership jump target missing.',
      EditFrame.ViewModel.VerbindungsSprung(1, Number));
    AssertEquals(50, Number);
    Grid.Row := 0;
    Grid.OnDblClick(Grid);
    AssertEquals(20, Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Source.DataSet.Locate('Nummer', 10, []));
    Grid.Row := 1;
    Key := VK_RETURN;
    Grid.OnKeyDown(Grid, Key, []);
    AssertEquals(0, Key);
    AssertEquals(50, Source.DataSet.FieldByName('Nummer').AsInteger);
  finally
    Main.CloseTenant;
    Main.Free;
    DeleteFile(IncludeTrailingPathDelimiter(TenantA) + 'AWD.DB');
    DeleteFile(IncludeTrailingPathDelimiter(TenantA) + 'MRG.DB');
    DeleteFile(IncludeTrailingPathDelimiter(TenantA) + 'adp.DB');
    DeleteFile(IncludeTrailingPathDelimiter(TenantB) + 'AWD.DB');
    DeleteFile(IncludeTrailingPathDelimiter(TenantB) + 'MRG.DB');
    RemoveDir(ExcludeTrailingPathDelimiter(TenantA));
    RemoveDir(ExcludeTrailingPathDelimiter(TenantB));
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NewMainWindowAdoptiveChildrenWithoutDuplicates;
var
  Id: TGUID;
  Root, Tenant: string;
  Main: TAHNHauptfenster;
  Selection: TAuswahlFrame;
  EditFrame: TBearbeitenFrame;
  Source: TDataSource;
  ChildGrid: TStringGrid;
  Number: LongInt;
  Key: Word;
  R: TRect;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-new-main-adoptive-children-' + GUIDToString(Id);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  WriteSyntheticRelativesTable(IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB');
  WriteSyntheticMarriageTable(IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB');
  WriteSyntheticAdoptionTable(IncludeTrailingPathDelimiter(Tenant) + 'adp.DB');
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    Selection := Main.FindComponent('AuswahlFrame') as TAuswahlFrame;
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    AssertNotNull(Selection);
    AssertNotNull(EditFrame);
    Main.SwitchTenant(Tenant);
    Source := EditFrame.dbeVornamen.DataSource;
    ChildGrid := EditFrame.FindComponent('ReadOnlyChildGrid') as TStringGrid;
    AssertNotNull(ChildGrid);
    AssertTrue('Visible child grid is focusable.', ChildGrid.TabStop);
    AssertTrue('Visible child grid has double-click handler.',
      Assigned(ChildGrid.OnDblClick));
    AssertTrue('Visible child grid has key handler.',
      Assigned(ChildGrid.OnKeyDown));

    AssertTrue(Source.DataSet.Locate('Nummer', 1, []));
    EditFrame.TabSheet2Enter(nil);
    AssertEquals('Person 1 must show biological and adoptive child once.', 2,
      ChildGrid.RowCount);
    AssertEquals('    11', ChildGrid.Cells[1, 0]);
    AssertEquals('', ChildGrid.Cells[0, 0]);
    AssertEquals('Mustermann Erwin', ChildGrid.Cells[2, 0]);
    AssertEquals('* 1972', ChildGrid.Cells[3, 0]);
    AssertEquals('     6', ChildGrid.Cells[1, 1]);
    AssertEquals('A', ChildGrid.Cells[0, 1]);
    AssertEquals('Schuechter Markus', ChildGrid.Cells[2, 1]);
    AssertEquals('* 1963', ChildGrid.Cells[3, 1]);
    AssertTrue(EditFrame.ViewModel.KinderSprung(0, Number));
    AssertEquals(11, Number);
    AssertTrue(EditFrame.ViewModel.KinderSprung(1, Number));
    AssertEquals(6, Number);
    AssertEquals(2, EditFrame.ViewModel.KinderAnzahl);
    AssertTrue('Child grid shows its reference tooltip.',
      ChildGrid.ShowHint and (Pos('A = adoptiert', ChildGrid.Hint) = 1));
    AssertEquals('Adoptive marker column uses the reference width.',
      16, ChildGrid.ColWidths[0]);
    AssertEquals(EditFrame.dbeVornamen.Height - 2, ChildGrid.DefaultRowHeight);

    Main.Show;
    (Main.FindComponent('pagWert1') as TPageControl).ActivePage :=
      Main.FindComponent('tabBearbeiten') as TTabSheet;
    Application.ProcessMessages;
    AssertEquals('Number column width follows the reference proportion.',
      Round(ChildGrid.Width * 1.3 / 10), ChildGrid.ColWidths[1]);
    AssertEquals('Name column width follows the reference proportion.',
      Round(ChildGrid.Width * 4.5 / 10), ChildGrid.ColWidths[2]);
    AssertEquals('Birth column width follows the reference proportion.',
      Round(ChildGrid.Width * 1.1 / 10), ChildGrid.ColWidths[3]);
    AssertEquals('Death column width follows the reference proportion.',
      Round(ChildGrid.Width * 1.1 / 10), ChildGrid.ColWidths[4]);
    AssertEquals('Relationship column width follows the reference proportion.',
      Round(ChildGrid.Width * 1.4 / 10), ChildGrid.ColWidths[5]);
    R := ChildGrid.CellRect(1, 1);
    AssertTrue('Adoptive child row must be clickable: ' + IntToStr(R.Left) +
      ',' + IntToStr(R.Top) + ',' + IntToStr(R.Right) + ',' +
      IntToStr(R.Bottom), (R.Right > R.Left) and (R.Bottom > R.Top));
    ChildGrid.Row := 1;
    ChildGrid.OnMouseDown(ChildGrid, mbLeft, [],
      (R.Left + R.Right) div 2, (R.Top + R.Bottom) div 2);
    ChildGrid.OnDblClick(ChildGrid);
    AssertEquals('Double-click on adoptive child must jump.', 6,
      Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue(Source.DataSet.Locate('Nummer', 1, []));
    EditFrame.TabSheet2Enter(nil);
    ChildGrid.Row := 0;
    Key := VK_RETURN;
    ChildGrid.OnKeyDown(ChildGrid, Key, []);
    AssertEquals(0, Key);
    AssertEquals(11, Source.DataSet.FieldByName('Nummer').AsInteger);

    AssertTrue(Source.DataSet.Locate('Nummer', 17, []));
    EditFrame.TabSheet2Enter(nil);
    AssertEquals('Adoptive child already present must not be duplicated.', 1,
      ChildGrid.RowCount);
    AssertEquals('     6', ChildGrid.Cells[1, 0]);
    AssertEquals('A', ChildGrid.Cells[0, 0]);
    AssertEquals('* 1963', ChildGrid.Cells[3, 0]);
    AssertEquals(1, EditFrame.ViewModel.KinderAnzahl);
    AssertTrue(EditFrame.ViewModel.KinderSprung(0, Number));
    AssertEquals(6, Number);
  finally
    Main.CloseTenant;
    Main.Free;
    DeleteFile(IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB');
    DeleteFile(IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB');
    DeleteFile(IncludeTrailingPathDelimiter(Tenant) + 'adp.DB');
    RemoveDir(ExcludeTrailingPathDelimiter(Tenant));
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NewMainWindowTabShortcuts;
var
  Id: TGUID;
  Root, Tenant: string;
  Main: TAHNHauptfenster;
  Page: TPageControl;
  Pages: array[0..7] of TTabSheet;
  TabNames: array[0..7] of string;
  I: Integer;
  Key: Word;
  Msg: TLMKey;
  Handled: Boolean;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-new-main-shortcuts-' + GUIDToString(Id);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  WriteSyntheticSwitchTable(IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB',
    'Adler', 'Anna', 'Anton');
  WriteSyntheticMarriageTable(IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB');
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    Page := Main.FindComponent('pagWert1') as TPageControl;
    AssertNotNull(Page);
    AssertTrue('KeyPreview must be enabled.', Main.KeyPreview);
    AssertTrue('OnKeyDown must be assigned.', Assigned(Main.OnKeyDown));
    AssertTrue('OnShortCut must be assigned.', Assigned(Main.OnShortCut));
    TabNames[0] := 'tabAuswahl';
    TabNames[1] := 'tabBearbeiten';
    TabNames[2] := 'tabDetails';
    TabNames[3] := 'tabEhenua';
    TabNames[4] := 'tabGeschwister';
    TabNames[5] := 'tabText';
    TabNames[6] := 'tabAdresse';
    TabNames[7] := 'tabBilder';
    for I := 0 to 7 do
    begin
      Pages[I] := Main.FindComponent(TabNames[I]) as TTabSheet;
      AssertNotNull(Pages[I]);
    end;

    AssertFalse(Page.Visible);
    Key := Ord('2');
    Main.OnKeyDown(Main, Key, [ssAlt]);
    AssertEquals(0, Key);
    AssertSame(Pages[0], Page.ActivePage);

    Main.SwitchTenant(Tenant);
    AssertTrue(Page.Visible);
    for I := 1 to 8 do
    begin
      Key := Ord('0') + I;
      Main.OnKeyDown(Main, Key, [ssAlt]);
      AssertEquals(0, Key);
      AssertTrue('Alt+' + IntToStr(I), Pages[I - 1] = Page.ActivePage);
    end;

    Page.ActivePage := Pages[0];
    Key := Ord('2');
    Main.OnKeyDown(Main, Key, [ssAlt, ssCtrl]);
    AssertEquals(Ord('2'), Key);
    AssertSame(Pages[0], Page.ActivePage);
    Key := Ord('2');
    Main.OnKeyDown(Main, Key, [ssAlt, ssShift]);
    AssertEquals(Ord('2'), Key);
    AssertSame(Pages[0], Page.ActivePage);
    Key := Ord('0');
    Main.OnKeyDown(Main, Key, [ssAlt]);
    AssertEquals(Ord('0'), Key);
    Key := Ord('9');
    Main.OnKeyDown(Main, Key, [ssAlt]);
    AssertEquals(Ord('9'), Key);
    Key := VK_NUMPAD2;
    Main.OnKeyDown(Main, Key, [ssAlt]);
    AssertEquals(VK_NUMPAD2, Key);
    AssertSame(Pages[0], Page.ActivePage);

    Msg := Default(TLMKey);
    FillChar(Msg, SizeOf(Msg), 0);
    Msg.CharCode := Ord('3');
    Msg.KeyData := MK_ALT;
    Handled := False;
    Main.OnShortCut(Msg, Handled);
    AssertTrue('Alt+3 must be handled.', Handled);
    AssertEquals(0, Msg.CharCode);
    AssertSame(Pages[2], Page.ActivePage);

    FillChar(Msg, SizeOf(Msg), 0);
    Msg.CharCode := Ord('0');
    Msg.KeyData := MK_ALT;
    Handled := False;
    Main.OnShortCut(Msg, Handled);
    AssertFalse('Alt+0 stays available.', Handled);
    AssertEquals(Ord('0'), Msg.CharCode);
    Msg.CharCode := VK_NUMPAD2;
    Msg.KeyData := MK_ALT;
    Handled := False;
    Main.OnShortCut(Msg, Handled);
    AssertFalse('Alt+numpad stays available.', Handled);
    AssertEquals(VK_NUMPAD2, Msg.CharCode);

    Main.CloseTenant;
    Page.ActivePage := Pages[0];
    Key := Ord('2');
    Main.OnKeyDown(Main, Key, [ssAlt]);
    AssertEquals(0, Key);
    AssertSame(Pages[0], Page.ActivePage);
  finally
    Main.CloseTenant;
    Main.Free;
    DeleteFile(IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB');
    DeleteFile(IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB');
    RemoveDir(ExcludeTrailingPathDelimiter(Tenant));
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NewMainWindowRelativesList;
var
  Id: TGUID;
  Root, Tenant, SourceFile, MarriageFile: string;
  DigestBefore, DigestAfter: TMD5Digest;
  Main: TAHNHauptfenster;
  Selection: TAuswahlFrame;
  EditFrame: TBearbeitenFrame;
  DetailsFrame: TDetailsFrame;
  VetternItem, BasenItem: TMenuItem;
  Grid: TStringGrid;
  CloseButton: TSpeedButton;
  Source: TDataSource;
  Row: Integer;
  Key: Word;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-new-main-relatives-' + GUIDToString(Id);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  SourceFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  WriteSyntheticRelativesTable(SourceFile);
  WriteSyntheticMarriageTable(MarriageFile);
  DigestBefore := MD5File(SourceFile);
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    Selection := Main.FindComponent('AuswahlFrame') as TAuswahlFrame;
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    DetailsFrame := Main.FindComponent('DetailsFrame') as TDetailsFrame;
    VetternItem := Main.FindComponent('Vettern1') as TMenuItem;
    BasenItem := Main.FindComponent('Basen1') as TMenuItem;
    AssertNotNull(Selection);
    AssertNotNull(EditFrame);
    AssertNotNull(DetailsFrame);
    AssertNotNull(VetternItem);
    AssertNotNull(BasenItem);
    AssertFalse('Vettern initially disabled.', VetternItem.Enabled);
    AssertFalse('Basen initially disabled.', BasenItem.Enabled);

    Main.SwitchTenant(Tenant);
    AssertTrue('Vettern enabled after tenant open.', VetternItem.Enabled);
    AssertTrue('Basen enabled after tenant open.', BasenItem.Enabled);
    Source := EditFrame.dbeVornamen.DataSource;
    AssertTrue('Selected person 6 must exist.', Source.DataSet.Locate('Nummer', 6, []));

    // The visual Bearbeiten layout shows the target read-only fields.
    AssertTrue('Vornamen field visible/read-only.',
      EditFrame.dbeVornamen.Visible and EditFrame.dbeVornamen.ReadOnly);
    AssertTrue('Beruf field visible/read-only.',
      EditFrame.dbeBeruf.Visible and EditFrame.dbeBeruf.ReadOnly);
    AssertTrue('Hofname field visible/read-only.',
      EditFrame.dbeHausname.Visible and EditFrame.dbeHausname.ReadOnly);
    AssertTrue('Connections grid visible.', EditFrame.grdVerbindungen.Visible);
    AssertTrue('Children grid visible.',
      (EditFrame.FindComponent('ReadOnlyChildGrid') as TStringGrid).Visible);
    AssertEquals('Keine Kinder',
      (EditFrame.FindComponent('ReadOnlyChildCaption') as TLabel).Caption);
    AssertTrue('Birth year field visible/read-only.',
      EditFrame.dbeGebjahr.Visible and EditFrame.dbeGebjahr.ReadOnly);
    AssertEquals('Markus', EditFrame.dbeVornamen.DataSource.DataSet.
      FieldByName('Vornamen').AsString);

    // The visual Details layout shows the target read-only fields.
    AssertTrue('Details Vornamen field visible/read-only.',
      DetailsFrame.dbeVornamen.Visible and DetailsFrame.dbeVornamen.ReadOnly);
    AssertTrue('Details Beruf field visible/read-only.',
      DetailsFrame.dbeBeruf.Visible and DetailsFrame.dbeBeruf.ReadOnly);
    AssertTrue('Details Lebensort field visible/read-only.',
      DetailsFrame.dbeLebensort.Visible and DetailsFrame.dbeLebensort.ReadOnly);
    AssertTrue('Details Taufpat field visible/read-only.',
      DetailsFrame.dbeTaufpat.Visible and DetailsFrame.dbeTaufpat.ReadOnly);
    AssertTrue('Details Gebort combo visible/read-only.',
      DetailsFrame.cmbWert16.Visible and DetailsFrame.cmbWert16.ReadOnly);
    AssertTrue('Details Quellen combo visible/read-only.',
      DetailsFrame.cmbWert11.Visible and DetailsFrame.cmbWert11.ReadOnly);
    AssertNotNull(DetailsFrame.FindComponent('ReadOnlyTitleEdit'));
    AssertTrue('Details Titel edit visible.',
      (DetailsFrame.FindComponent('ReadOnlyTitleEdit') as TEdit).Visible);
    AssertTrue('Details Titel edit read-only.',
      (DetailsFrame.FindComponent('ReadOnlyTitleEdit') as TEdit).ReadOnly);

    VetternItem.Click;
    Grid := EditFrame.grdListe;
    AssertTrue('Vettern list must be visible.', Grid.Visible);
    AssertEquals(6, Grid.RowCount);
    AssertEquals('6', Grid.Cells[0, 0]);
    AssertEquals('Vetter(n) von Schuechter Markus', Grid.Cells[1, 0]);
    AssertEquals('* 1963', Grid.Cells[2, 0]);
    AssertEquals('Onkel:', Grid.Cells[1, 1]);
    AssertEquals('1', Grid.Cells[0, 2]);
    AssertEquals('Mustermann Max, Manfred', Grid.Cells[1, 2]);
    AssertEquals('* 1943', Grid.Cells[2, 2]);
    AssertEquals('9', Grid.Cells[0, 3]);
    AssertEquals('Mustermann Hans', Grid.Cells[1, 3]);
    AssertEquals('* 1942', Grid.Cells[2, 3]);
    AssertEquals('Cousin(s):', Grid.Cells[1, 4]);
    AssertEquals('11', Grid.Cells[0, 5]);
    AssertEquals('Mustermann Erwin', Grid.Cells[1, 5]);
    AssertEquals('* 1972', Grid.Cells[2, 5]);
    CloseButton := EditFrame.FindComponent('CloseRelativesButton') as TSpeedButton;
    AssertNotNull(CloseButton);
    AssertTrue(CloseButton.Visible);
    CloseButton.Click;
    AssertFalse('Close button must hide the list.', Grid.Visible);

    BasenItem.Click;
    AssertTrue('Basen list must be visible.', Grid.Visible);
    AssertEquals(2, Grid.RowCount);
    AssertEquals('Base(n) von Schuechter Markus', Grid.Cells[1, 0]);
    AssertEquals('Tante(n):', Grid.Cells[1, 1]);
    Key := VK_ESCAPE;
    Grid.OnKeyDown(Grid, Key, []);
    AssertFalse('Escape must hide the list.', Grid.Visible);

    // Re-open the male list and select a cousin with a double click.
    VetternItem.Click;
    AssertTrue('Vettern list must reopen.', Grid.Visible);
    Row := 5;
    Grid.OnMouseDown(Grid, mbLeft, [],
      (Grid.CellRect(0, Row).Left + Grid.CellRect(0, Row).Right) div 2,
      (Grid.CellRect(0, Row).Top + Grid.CellRect(0, Row).Bottom) div 2);
    Grid.OnDblClick(Grid);
    AssertEquals(11, Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertFalse('Double click must hide the list.', Grid.Visible);
    AssertFalse('Read-only source must stay unmodifiable.', Source.DataSet.CanModify);
    AssertFalse('Read-only source must keep AutoEdit off.', Source.AutoEdit);
    DigestAfter := MD5File(SourceFile);
    AssertTrue('Synthetic table must remain unchanged.',
      CompareMem(@DigestBefore, @DigestAfter, SizeOf(DigestBefore)));

    Main.CloseTenant;
    AssertFalse('Vettern must be disabled without tenant.', VetternItem.Enabled);
    AssertFalse('Basen must be disabled without tenant.', BasenItem.Enabled);
  finally
    Main.CloseTenant;
    Main.Free;
    DeleteFile(SourceFile);
    DeleteFile(MarriageFile);
    RemoveDir(ExcludeTrailingPathDelimiter(Tenant));
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NewMainWindowDatasetMenuDynamicActions;
var
  Id: TGUID;
  Root, Tenant, SourceFile, MarriageFile: string;
  Main: TAHNHauptfenster;
  DetailsFrame: TDetailsFrame;
  Page: TPageControl;
  Source: TDataSource;
  DatensatzMenu, NeuMenu, NeuAllgemein, NeuVater, NeuMutter, NeuKind,
    NeuPartner, NeuGeschwister, VerbindenMenu, VerbindenVater, VerbindenMutter,
    VerbindenKind, VerbindenPartner, TrennenMenu, GeheZuMenu, LoeschenItem,
    EntryItem: TMenuItem;
  TopNames: array[0..11] of string = ('Datei1', 'Datenaustausch1',
    'Datensatz1', 'Suchen1', 'Listen1', 'Vorfahren1', 'Nachfahren1',
    'Kalender1', 'Bilder1', 'Datenprfung1', 'Info1', 'Datensicherung1');
  I: Integer;
  Entry: TAHW52MenuEintrag;
  CancelButton: TButton;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-new-main-menu-' + GUIDToString(Id);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  SourceFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  WriteSyntheticRelativesTable(SourceFile);
  WriteSyntheticMarriageTable(MarriageFile);
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    for I := Low(TopNames) to High(TopNames) do
      AssertNotNull('Missing top-level menu ' + TopNames[I],
        Main.FindComponent(TopNames[I]) as TMenuItem);
    DatensatzMenu := Main.FindComponent('Datensatz1') as TMenuItem;
    NeuMenu := Main.FindComponent('neu1') as TMenuItem;
    NeuAllgemein := Main.FindComponent('mniNeuAllgemein') as TMenuItem;
    NeuVater := Main.FindComponent('mniNeuVater') as TMenuItem;
    NeuMutter := Main.FindComponent('mniNeuMutter') as TMenuItem;
    NeuKind := Main.FindComponent('mniNeuKind') as TMenuItem;
    NeuPartner := Main.FindComponent('mniNeuPartner') as TMenuItem;
    NeuGeschwister := Main.FindComponent('mniNeuGeschwister') as TMenuItem;
    VerbindenMenu := Main.FindComponent('mniVerbinden') as TMenuItem;
    VerbindenVater := Main.FindComponent('mniVerbindenVater') as TMenuItem;
    VerbindenMutter := Main.FindComponent('mniVerbindenMutter') as TMenuItem;
    VerbindenKind := Main.FindComponent('mniVerbindenKind') as TMenuItem;
    VerbindenPartner := Main.FindComponent('mniVerbindenPartner') as TMenuItem;
    TrennenMenu := Main.FindComponent('mniTrennen') as TMenuItem;
    GeheZuMenu := Main.FindComponent('mniGeheZu') as TMenuItem;
    LoeschenItem := Main.FindComponent('schen1') as TMenuItem;
    AssertNotNull(DatensatzMenu);
    AssertNotNull(NeuMenu);
    AssertNotNull(NeuAllgemein);
    AssertNotNull(NeuVater);
    AssertNotNull(NeuMutter);
    AssertNotNull(NeuKind);
    AssertNotNull(NeuPartner);
    AssertNotNull(NeuGeschwister);
    AssertNotNull(VerbindenMenu);
    AssertNotNull(VerbindenVater);
    AssertNotNull(VerbindenMutter);
    AssertNotNull(VerbindenKind);
    AssertNotNull(VerbindenPartner);
    AssertNotNull(TrennenMenu);
    AssertNotNull(GeheZuMenu);
    AssertNotNull(LoeschenItem);
    AssertFalse('No tenant: Datensatz menu disabled.', DatensatzMenu.Enabled);
    AssertFalse('No tenant: new enabled.', NeuAllgemein.Enabled);

    Main.SwitchTenant(Tenant);
    DetailsFrame := Main.FindComponent('DetailsFrame') as TDetailsFrame;
    Page := Main.FindComponent('pagWert1') as TPageControl;
    Source := (Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame).
      dbeVornamen.DataSource;
    AssertEquals(6, Source.DataSet.FieldByName('Nummer').AsInteger);
    DatensatzMenu.OnClick(DatensatzMenu);
    AssertTrue('Writable tenant enables Datensatz menu.', DatensatzMenu.Enabled);
    AssertTrue('Free new person is enabled.', NeuAllgemein.Enabled);
    AssertFalse('Person 6 already has a father.', NeuVater.Enabled);
    AssertFalse('Person 6 already has a mother.', NeuMutter.Enabled);
    AssertTrue('Person 6 has a known gender.', NeuKind.Enabled);
    AssertTrue('Partner can be created.', NeuPartner.Enabled);
    AssertTrue('Sibling can be created with known parents.',
      NeuGeschwister.Enabled);
    AssertTrue('Delete enabled for selected person.', LoeschenItem.Enabled);
    AssertTrue('Connect menu enabled for selected person.',
      VerbindenMenu.Enabled);
    AssertTrue('Connect father disabled for occupied slot.',
      not VerbindenVater.Enabled);
    AssertTrue('Connect mother disabled for occupied slot.',
      not VerbindenMutter.Enabled);
    AssertTrue('Connect child enabled for known gender.',
      VerbindenKind.Enabled);
    AssertTrue('Connect partner enabled.', VerbindenPartner.Enabled);

    AssertEquals('Gehe zu has father and mother entries.', 2,
      GeheZuMenu.Count);
    AssertEquals('Trennen has father and mother entries.', 2,
      TrennenMenu.Count);
    AssertTrue('Gehe zu entry has reference action type.',
      GeheZuMenu.Items[0] is TAHW52MenuEintrag);
    Entry := TAHW52MenuEintrag(GeheZuMenu.Items[0]);
    AssertEquals(18, Entry.Aktion.Ziel);
    AssertEquals(Ord(fmVater), Ord(Entry.Aktion.Art));
    AssertEquals('V: Schuechter Wilhelm (18)', Entry.Caption);
    EntryItem := GeheZuMenu.Items[0];
    EntryItem.OnClick(EntryItem);
    AssertEquals('Gehe zu must select the target person.', 18,
      Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals('Gehe zu activates the edit tab.', 'tabBearbeiten',
      Page.ActivePage.Name);
    AssertEquals('Person 18 has parents and one child as targets.', 3,
      GeheZuMenu.Count);

    AssertTrue(Source.DataSet.Locate('Nummer', 100, []));
    AssertTrue('Selection change refreshes new-father state.',
      NeuVater.Enabled);
    AssertTrue('Selection change refreshes new-mother state.',
      NeuMutter.Enabled);
    AssertFalse('Person 100 has no known parents for a sibling.',
      NeuGeschwister.Enabled);
    AssertEquals('Person 100 has three child targets.', 3, GeheZuMenu.Count);

    AssertTrue(Source.DataSet.Locate('Nummer', 6, []));
    NeuAllgemein.OnClick(NeuAllgemein);
    AssertTrue('Free draft is active in details.',
      DetailsFrame.PersonenEntwurfAktiv);
    AssertEquals('New draft activates details tab.', 'tabDetails',
      Page.ActivePage.Name);
    AssertFalse('New menu is disabled during draft.', NeuAllgemein.Enabled);
    AssertFalse('Delete is disabled during draft.', LoeschenItem.Enabled);
    CancelButton := DetailsFrame.FindComponent('btnPersonAbbrechen') as TButton;
    AssertNotNull('Draft cancel button is available.', CancelButton);
    CancelButton.Click;
    AssertFalse('Cancel ends the draft.', DetailsFrame.PersonenEntwurfAktiv);
    AssertTrue('New menu returns after cancel.', NeuAllgemein.Enabled);
    AssertTrue('Delete returns after cancel.', LoeschenItem.Enabled);
  finally
    Main.CloseTenant;
    Main.Free;
    DeleteFile(SourceFile);
    DeleteFile(MarriageFile);
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NewMainWindowEditContextMenus;
var
  Id: TGUID;
  Root, Tenant, SourceFile, MarriageFile: string;
  Main: TAHNHauptfenster;
  Selection: TAuswahlFrame;
  EditFrame: TBearbeitenFrame;
  DetailsFrame: TDetailsFrame;
  Source: TDataSource;
  CancelButton: TButton;
  PartnerPopup, ChildPopup, FatherPopup, MotherPopup: TPopupMenu;
  Verbindungeinfgen1, mniPartnerWaehlen, Verbindunglschen1,
    Kindereinfgen1, mniKindWaehlen, Kinderentfernen1,
    Vatereinfgen1, mniVaterWaehlen, Vaterentfernen1,
    Muttereinfgen1, mniMutterWaehlen, Mutterentfernen1: TMenuItem;
  NameEdit: TEdit;
  ChildGrid: TStringGrid;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-edit-context-' + GUIDToString(Id);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  SourceFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  WriteSyntheticRelativesTable(SourceFile);
  WriteSyntheticMarriageTable(MarriageFile, '1950', 18, 17);
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    Selection := Main.FindComponent('AuswahlFrame') as TAuswahlFrame;
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    DetailsFrame := Main.FindComponent('DetailsFrame') as TDetailsFrame;
    AssertNotNull(Selection);
    AssertNotNull(EditFrame);
    AssertNotNull(DetailsFrame);

    PartnerPopup := Main.FindComponent('mnuVerbindungeinf252gen') as TPopupMenu;
    ChildPopup := Main.FindComponent('mnuKindeinf252gen') as TPopupMenu;
    FatherPopup := Main.FindComponent('mnuVatereinf252gen') as TPopupMenu;
    MotherPopup := Main.FindComponent('mnuMuttereinf252gen') as TPopupMenu;
    AssertNotNull(PartnerPopup);
    AssertNotNull(ChildPopup);
    AssertNotNull(FatherPopup);
    AssertNotNull(MotherPopup);
    AssertTrue(Assigned(PartnerPopup.OnPopup));
    AssertTrue(Assigned(ChildPopup.OnPopup));
    AssertTrue(Assigned(FatherPopup.OnPopup));
    AssertTrue(Assigned(MotherPopup.OnPopup));

    Verbindungeinfgen1 := Main.FindComponent('Verbindungeinfgen1') as TMenuItem;
    mniPartnerWaehlen := Main.FindComponent('mniPartnerWaehlen') as TMenuItem;
    Verbindunglschen1 := Main.FindComponent('Verbindunglschen1') as TMenuItem;
    Kindereinfgen1 := Main.FindComponent('Kindereinfgen1') as TMenuItem;
    mniKindWaehlen := Main.FindComponent('mniKindWaehlen') as TMenuItem;
    Kinderentfernen1 := Main.FindComponent('Kinderentfernen1') as TMenuItem;
    Vatereinfgen1 := Main.FindComponent('Vatereinfgen1') as TMenuItem;
    mniVaterWaehlen := Main.FindComponent('mniVaterWaehlen') as TMenuItem;
    Vaterentfernen1 := Main.FindComponent('Vaterentfernen1') as TMenuItem;
    Muttereinfgen1 := Main.FindComponent('Muttereinfgen1') as TMenuItem;
    mniMutterWaehlen := Main.FindComponent('mniMutterWaehlen') as TMenuItem;
    Mutterentfernen1 := Main.FindComponent('Mutterentfernen1') as TMenuItem;
    AssertNotNull(Verbindungeinfgen1);
    AssertNotNull(mniPartnerWaehlen);
    AssertNotNull(Verbindunglschen1);
    AssertNotNull(Kindereinfgen1);
    AssertNotNull(mniKindWaehlen);
    AssertNotNull(Kinderentfernen1);
    AssertNotNull(Vatereinfgen1);
    AssertNotNull(mniVaterWaehlen);
    AssertNotNull(Vaterentfernen1);
    AssertNotNull(Muttereinfgen1);
    AssertNotNull(mniMutterWaehlen);
    AssertNotNull(Mutterentfernen1);
    AssertTrue(Assigned(Vaterentfernen1.OnClick));
    AssertTrue(Assigned(Mutterentfernen1.OnClick));
    AssertTrue(Assigned(Kinderentfernen1.OnClick));
    AssertTrue(Assigned(Verbindunglschen1.OnClick));

    Main.SwitchTenant(Tenant);
    Source := EditFrame.dbeVornamen.DataSource;
    NameEdit := EditFrame.FindComponent('ReadOnlyNameEdit') as TEdit;
    ChildGrid := EditFrame.FindComponent('ReadOnlyChildGrid') as TStringGrid;
    AssertNotNull(NameEdit);
    AssertNotNull(ChildGrid);
    AssertTrue('Partner popup attached to partnerships grid.',
      EditFrame.grdVerbindungen.PopupMenu = PartnerPopup);
    AssertTrue('Child popup attached to reference child grid.',
      EditFrame.grdKinder.PopupMenu = ChildPopup);
    AssertTrue('Child popup attached to visible child grid.',
      ChildGrid.PopupMenu = ChildPopup);
    AssertTrue('Father popup attached to reference name edit.',
      EditFrame.edtName.PopupMenu = FatherPopup);
    AssertTrue('Father popup attached to visible name edit.',
      NameEdit.PopupMenu = FatherPopup);
    AssertTrue('Mother popup attached to given name edit.',
      EditFrame.edtVorname.PopupMenu = MotherPopup);

    AssertTrue(Source.DataSet.Locate('Nummer', 6, []));
    EditFrame.TabSheet2Enter(nil);
    FatherPopup.OnPopup(FatherPopup);
    AssertTrue('Person 6 has a father to remove.', Vaterentfernen1.Enabled);
    AssertFalse('Person 6 cannot get a second father.', Vatereinfgen1.Enabled);
    AssertFalse('Person 6 cannot connect a second father.',
      mniVaterWaehlen.Enabled);
    AssertEquals('Vater entfernen', Vaterentfernen1.Caption);
    AssertTrue('Person 6 has a mother to remove.', Mutterentfernen1.Enabled);
    AssertFalse('Person 6 cannot get a second mother.', Muttereinfgen1.Enabled);
    AssertFalse('Person 6 cannot connect a second mother.',
      mniMutterWaehlen.Enabled);
    AssertEquals('Mutter entfernen', Mutterentfernen1.Caption);
    ChildPopup.OnPopup(ChildPopup);
    AssertTrue('Male person may get a child.', Kindereinfgen1.Enabled);
    AssertTrue('Male person may connect a child.', mniKindWaehlen.Enabled);
    AssertFalse('Person 6 has no selected child to remove.',
      Kinderentfernen1.Enabled);
    PartnerPopup.OnPopup(PartnerPopup);
    AssertTrue('Person 6 may get a partner.', Verbindungeinfgen1.Enabled);
    AssertTrue('Person 6 may connect a partner.', mniPartnerWaehlen.Enabled);
    AssertFalse('Person 6 has no stored partnership to remove.',
      Verbindunglschen1.Enabled);

    AssertTrue(Source.DataSet.Locate('Nummer', 18, []));
    EditFrame.TabSheet2Enter(nil);
    ChildPopup.OnPopup(ChildPopup);
    AssertTrue('Person 18 has selected child 6 to remove.',
      Kinderentfernen1.Enabled);
    PartnerPopup.OnPopup(PartnerPopup);
    AssertTrue('Person 18 has stored partnership to remove.',
      Verbindunglschen1.Enabled);
    FatherPopup.OnPopup(FatherPopup);
    AssertTrue('Person 18 has a father to remove.', Vaterentfernen1.Enabled);
    AssertFalse('Person 18 cannot get a second father.',
      Vatereinfgen1.Enabled);

    AssertTrue(Source.DataSet.Locate('Nummer', 100, []));
    EditFrame.TabSheet2Enter(nil);
    FatherPopup.OnPopup(FatherPopup);
    AssertTrue('Person 100 may get a new father.', Vatereinfgen1.Enabled);
    AssertFalse('Person 100 has no father to remove.',
      Vaterentfernen1.Enabled);
    Vatereinfgen1.OnClick(Vatereinfgen1);
    AssertTrue('Popup new-father starts a draft in details.',
      DetailsFrame.PersonenEntwurfAktiv);
    CancelButton := DetailsFrame.FindComponent('btnPersonAbbrechen') as TButton;
    AssertNotNull(CancelButton);
    CancelButton.Click;
    AssertFalse('Cancel ends the popup draft.',
      DetailsFrame.PersonenEntwurfAktiv);
  finally
    Main.CloseTenant;
    Main.Free;
    DeleteFile(SourceFile);
    DeleteFile(MarriageFile);
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NewMainWindowGraphicMenuActions;
var
  Id: TGUID;
  Root, Tenant, SourceFile, MarriageFile: string;
  Main: TAHNHauptfenster;
  Grafikalt1, Grafik1, GrafikFaecher, GrafikI1, Grafikneu1: TMenuItem;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-graphic-menu-' + GUIDToString(Id);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  SourceFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  WriteSyntheticRelativesTable(SourceFile);
  WriteSyntheticMarriageTable(MarriageFile);
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    Grafikalt1 := Main.FindComponent('Grafikalt1') as TMenuItem;
    Grafik1 := Main.FindComponent('Grafik1') as TMenuItem;
    GrafikFaecher := Main.FindComponent('GrafikFaecher') as TMenuItem;
    GrafikI1 := Main.FindComponent('GrafikI1') as TMenuItem;
    Grafikneu1 := Main.FindComponent('Grafikneu1') as TMenuItem;
    AssertNotNull(Grafikalt1);
    AssertNotNull(Grafik1);
    AssertNotNull(GrafikFaecher);
    AssertNotNull(GrafikI1);
    AssertNotNull(Grafikneu1);
    AssertTrue(Assigned(Grafikalt1.OnClick));
    AssertTrue(Assigned(Grafik1.OnClick));
    AssertTrue(Assigned(GrafikFaecher.OnClick));
    AssertTrue(Assigned(GrafikI1.OnClick));
    AssertTrue(Assigned(Grafikneu1.OnClick));
    AssertFalse('Ancestor chart menu is disabled without tenant.',
      Grafikalt1.Enabled);
    AssertFalse('Descendant chart menu is disabled without tenant.',
      GrafikI1.Enabled);

    Main.SwitchTenant(Tenant);
    AssertTrue('Ancestor chart horizontal enabled with tenant.',
      Grafikalt1.Enabled);
    AssertTrue('Ancestor chart vertical enabled with tenant.',
      Grafik1.Enabled);
    AssertTrue('Fan chart enabled with tenant.', GrafikFaecher.Enabled);
    AssertTrue('Descendant chart horizontal enabled with tenant.',
      GrafikI1.Enabled);
    AssertTrue('Descendant chart vertical enabled with tenant.',
      Grafikneu1.Enabled);
  finally
    Main.CloseTenant;
    Main.Free;
    DeleteFile(SourceFile);
    DeleteFile(MarriageFile);
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NewMainWindowListAndInfoActions;
var
  Id: TGUID;
  Root, Tenant, SourceFile, MarriageFile: string;
  Main: TAHNHauptfenster;
  Listenaktualisieren1, Hilfe1, Fenstertitelndern1: TMenuItem;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-list-info-menu-' + GUIDToString(Id);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  SourceFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  WriteSyntheticRelativesTable(SourceFile);
  WriteSyntheticMarriageTable(MarriageFile);
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    Listenaktualisieren1 :=
      Main.FindComponent('Listenaktualisieren1') as TMenuItem;
    Hilfe1 := Main.FindComponent('Hilfe1') as TMenuItem;
    Fenstertitelndern1 :=
      Main.FindComponent('Fenstertitelndern1') as TMenuItem;
    AssertNotNull(Listenaktualisieren1);
    AssertNotNull(Hilfe1);
    AssertNotNull(Fenstertitelndern1);
    AssertTrue(Assigned(Listenaktualisieren1.OnClick));
    AssertTrue(Assigned(Hilfe1.OnClick));
    AssertTrue(Assigned(Fenstertitelndern1.OnClick));
    AssertFalse('List refresh is disabled without tenant.',
      Listenaktualisieren1.Enabled);
    AssertTrue('Help is available without tenant.', Hilfe1.Enabled);
    AssertTrue('Window title action is available without tenant.',
      Fenstertitelndern1.Enabled);

    Main.SwitchTenant(Tenant);
    AssertTrue('List refresh is enabled with tenant.',
      Listenaktualisieren1.Enabled);
  finally
    Main.CloseTenant;
    Main.Free;
    DeleteFile(SourceFile);
    DeleteFile(MarriageFile);
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NewMainWindowPictureMenuActions;
var
  Id: TGUID;
  Root, Tenant, SourceFile, MarriageFile, SourceDir, SourceJpg: string;
  ImageDir, ImageFile, ArchiveFile: string;
  Main: TAHNHauptfenster;
  EditFrame: TBearbeitenFrame;
  GalleryFrame: TBilderGalerieFrame;
  Einfgen1, Entfernen1: TMenuItem;
  Res: TAHW52PictureWriteResult;
  Stream: TFileStream;
  JPEG: TFPMemoryImage;
  Writer: TFPWriterJPEG;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-picture-menu-' + GUIDToString(Id);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  SourceFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  SourceDir := IncludeTrailingPathDelimiter(Root) + 'source';
  SourceJpg := IncludeTrailingPathDelimiter(SourceDir) + 'neu.jpg';
  ImageDir := IncludeTrailingPathDelimiter(Tenant) + 'bilder';
  ImageFile := IncludeTrailingPathDelimiter(ImageDir) + 'b6a.jpg';
  ArchiveFile := IncludeTrailingPathDelimiter(ImageDir) + '_6a.jpg';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  AssertTrue(CreateDir(SourceDir));
  WriteSyntheticRelativesTable(SourceFile);
  WriteSyntheticMarriageTable(MarriageFile);
  Stream := TFileStream.Create(SourceJpg, fmCreate);
  try
    JPEG := TFPMemoryImage.Create(2, 2);
    Writer := TFPWriterJPEG.Create;
    try
      JPEG.SaveToStream(Stream, Writer);
    finally
      Writer.Free;
      JPEG.Free;
    end;
  finally
    Stream.Free;
  end;
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    Einfgen1 := Main.FindComponent('einfgen1') as TMenuItem;
    Entfernen1 := Main.FindComponent('entfernen1') as TMenuItem;
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    GalleryFrame := Main.FindComponent('BilderGalerieFrame') as
      TBilderGalerieFrame;
    AssertNotNull(Einfgen1);
    AssertNotNull(Entfernen1);
    AssertNotNull(EditFrame);
    AssertNotNull(GalleryFrame);
    AssertTrue(Assigned(Einfgen1.OnClick));
    AssertTrue(Assigned(Entfernen1.OnClick));
    AssertFalse('Insert picture is disabled without tenant.',
      Einfgen1.Enabled);
    AssertFalse('Remove picture is disabled without tenant.',
      Entfernen1.Enabled);

    Main.SwitchTenant(Tenant);
    AssertTrue('Insert picture is enabled for a writable tenant.',
      Einfgen1.Enabled);
    AssertFalse('Remove picture is disabled without a picture.',
      Entfernen1.Enabled);

    Res := Main.BildHinzufuegen(SourceJpg);
    AssertTrue(Res.Success);
    AssertEquals(1, Res.Slot);
    AssertEquals('b6a.jpg', Res.FileName);
    AssertTrue('The added picture must be stored by the data module.',
      FileExists(ImageFile));
    AssertTrue('Remove picture is enabled after adding.',
      Entfernen1.Enabled);
    AssertNotNull('The edit frame must show the added picture.',
      EditFrame.imgPersonenbild.Picture.Graphic);
    AssertEquals(1, EditFrame.SelectedPictureSlot);
    AssertTrue('The gallery must show the added picture.',
      GalleryFrame.imgGalerie.Visible);

    Res := Main.BildEntfernen;
    AssertTrue(Res.Success);
    AssertEquals('_6a.jpg', Res.FileName);
    AssertFalse('The original picture file must be removed.',
      FileExists(ImageFile));
    AssertTrue('The picture must be archived without deletion.',
      FileExists(ArchiveFile));
    AssertNull('The edit frame must clear the removed picture.',
      EditFrame.imgPersonenbild.Picture.Graphic);
    AssertFalse('Remove picture is disabled after removing.',
      Entfernen1.Enabled);
    AssertTrue('Insert picture stays enabled after removing.',
      Einfgen1.Enabled);
  finally
    Main.CloseTenant;
    Main.Free;
    if FileExists(SourceJpg) then SysUtils.DeleteFile(SourceJpg);
    if FileExists(ImageFile) then SysUtils.DeleteFile(ImageFile);
    if FileExists(ArchiveFile) then SysUtils.DeleteFile(ArchiveFile);
    RemoveDir(ImageDir);
    RemoveDir(SourceDir);
    DeleteFile(SourceFile);
    DeleteFile(MarriageFile);
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NewMainWindowPictureBatchActions;
var
  Id: TGUID;
  Root, Tenant, SourceFile, MarriageFile, ImageDir, ArchiveDir: string;
  ConvertDir, ConvertBmp, ImportDir, ImportBmp, ImportJpg: string;
  Main: TAHNHauptfenster;
  EditFrame: TBearbeitenFrame;
  GalleryFrame: TBilderGalerieFrame;
  Bmpjpg1, AlleBilderentfernen1, Bernehmen1, Entfernen1,
    Einfgen1: TMenuItem;
  SingleRes: TAHW52PictureWriteResult;
  BatchRes: TAHW52PictureBatchResult;
  Image: TFPMemoryImage;
  BmpWriter: TFPWriterBMP;
  JPEGWriter: TFPWriterJPEG;
  Stream: TFileStream;
  Header: array[0..1] of Byte;
  ByteValue: Byte;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-picture-batch-menu-' + GUIDToString(Id);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  SourceFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  ImageDir := IncludeTrailingPathDelimiter(Tenant) + 'bilder';
  ArchiveDir := IncludeTrailingPathDelimiter(Tenant) + 'Altbilder';
  ConvertDir := IncludeTrailingPathDelimiter(Root) + 'convert';
  ConvertBmp := IncludeTrailingPathDelimiter(ConvertDir) + 'einzel.bmp';
  ImportDir := IncludeTrailingPathDelimiter(Root) + 'import';
  ImportBmp := IncludeTrailingPathDelimiter(ImportDir) + 'foto.bmp';
  ImportJpg := IncludeTrailingPathDelimiter(ImportDir) + 'kopie.JPG';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  AssertTrue(CreateDir(ImageDir));
  AssertTrue(CreateDir(ConvertDir));
  AssertTrue(CreateDir(ImportDir));
  WriteSyntheticRelativesTable(SourceFile);
  WriteSyntheticMarriageTable(MarriageFile);
  Image := TFPMemoryImage.Create(4, 3);
  BmpWriter := TFPWriterBMP.Create;
  JPEGWriter := TFPWriterJPEG.Create;
  try
    Image.SaveToFile(ConvertBmp, BmpWriter);
    Image.SaveToFile(ImportBmp, BmpWriter);
    Stream := TFileStream.Create(ImageDir + PathDelim + 'b6a.jpg', fmCreate);
    try
      Image.SaveToStream(Stream, JPEGWriter);
    finally
      Stream.Free;
    end;
  finally
    JPEGWriter.Free;
    BmpWriter.Free;
    Image.Free;
  end;
  Stream := TFileStream.Create(ImportJpg, fmCreate);
  try
    ByteValue := 55;
    Stream.WriteBuffer(ByteValue, 1);
  finally
    Stream.Free;
  end;
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    Bmpjpg1 := Main.FindComponent('bmpjpg1') as TMenuItem;
    AlleBilderentfernen1 :=
      Main.FindComponent('alleBilderentfernen1') as TMenuItem;
    Bernehmen1 := Main.FindComponent('bernehmen1') as TMenuItem;
    Einfgen1 := Main.FindComponent('einfgen1') as TMenuItem;
    Entfernen1 := Main.FindComponent('entfernen1') as TMenuItem;
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    GalleryFrame := Main.FindComponent('BilderGalerieFrame') as
      TBilderGalerieFrame;
    AssertNotNull(Bmpjpg1);
    AssertNotNull(AlleBilderentfernen1);
    AssertNotNull(Bernehmen1);
    AssertNotNull(Einfgen1);
    AssertNotNull(Entfernen1);
    AssertNotNull(EditFrame);
    AssertNotNull(GalleryFrame);
    AssertTrue(Assigned(Bmpjpg1.OnClick));
    AssertTrue(Assigned(AlleBilderentfernen1.OnClick));
    AssertTrue(Assigned(Bernehmen1.OnClick));
    AssertFalse('BMP conversion is disabled without tenant.',
      Bmpjpg1.Enabled);
    AssertFalse('Remove all is disabled without tenant.',
      AlleBilderentfernen1.Enabled);
    AssertFalse('Import is disabled without tenant.', Bernehmen1.Enabled);

    Main.SwitchTenant(Tenant);
    AssertTrue('BMP conversion is enabled with tenant.', Bmpjpg1.Enabled);
    AssertTrue('Remove all is enabled with tenant.',
      AlleBilderentfernen1.Enabled);
    AssertTrue('Import is enabled with tenant.', Bernehmen1.Enabled);
    AssertNotNull('The existing person picture must be visible.',
      EditFrame.imgPersonenbild.Picture.Graphic);
    AssertTrue('The existing person picture must be in the gallery.',
      GalleryFrame.imgGalerie.Visible);

    SingleRes := Main.BildKonvertieren(ConvertBmp);
    AssertTrue('BMP conversion must succeed: ' + SingleRes.Message,
      SingleRes.Success);
    AssertEquals('einzel.jpg', SingleRes.FileName);
    AssertTrue(FileExists(ImageDir + PathDelim + 'einzel.jpg'));
    AssertTrue('The converted BMP source must remain.', FileExists(ConvertBmp));
    Stream := TFileStream.Create(ImageDir + PathDelim + 'einzel.jpg',
      fmOpenRead or fmShareDenyNone);
    try
      Header[0] := 0;
      Stream.ReadBuffer(Header[0], 2);
    finally
      Stream.Free;
    end;
    AssertEquals($FF, Integer(Header[0]));
    AssertEquals($D8, Integer(Header[1]));

    BatchRes := Main.BilderUebernehmen(ImportDir);
    AssertTrue('Directory import must succeed: ' + BatchRes.Message,
      BatchRes.Success);
    AssertEquals(2, BatchRes.ProcessedCount);
    AssertEquals(0, BatchRes.FailedCount);
    AssertTrue(Pos('OK: foto.bmp -> fotoba.jpg', BatchRes.Message) > 0);
    AssertTrue(Pos('OK: kopie.JPG -> kopie.jpg', BatchRes.Message) > 0);
    AssertTrue(FileExists(ImageDir + PathDelim + 'fotoba.jpg'));
    AssertTrue(FileExists(ImageDir + PathDelim + 'kopie.jpg'));
    AssertTrue(FileExists(ImportBmp));
    AssertTrue(FileExists(ImportJpg));

    BatchRes := Main.AlleBilderEntfernen('Altbilder');
    AssertTrue('Remove all must succeed: ' + BatchRes.Message,
      BatchRes.Success);
    AssertEquals(4, BatchRes.ProcessedCount);
    AssertEquals(0, BatchRes.FailedCount);
    AssertEquals('Altbilder', BatchRes.TargetName);
    AssertTrue(Pos('Ziel: Altbilder', BatchRes.Message) > 0);
    AssertTrue(FileExists(ArchiveDir + PathDelim + 'b6a.jpg'));
    AssertTrue(FileExists(ArchiveDir + PathDelim + 'einzel.jpg'));
    AssertTrue(FileExists(ArchiveDir + PathDelim + 'fotoba.jpg'));
    AssertTrue(FileExists(ArchiveDir + PathDelim + 'kopie.jpg'));
    AssertFalse(FileExists(ImageDir + PathDelim + 'b6a.jpg'));
    AssertNull('The edit frame must clear all removed pictures.',
      EditFrame.imgPersonenbild.Picture.Graphic);
    AssertFalse('The gallery must clear all removed pictures.',
      GalleryFrame.imgGalerie.Visible);
    AssertTrue('BMP conversion stays enabled after remove all.',
      Bmpjpg1.Enabled);
    AssertTrue('Import stays enabled after remove all.', Bernehmen1.Enabled);
    AssertFalse('Remove picture is disabled after remove all.',
      Entfernen1.Enabled);
    AssertTrue('Insert picture stays enabled after remove all.',
      Einfgen1.Enabled);
  finally
    Main.CloseTenant;
    Main.Free;
    if FileExists(ImageDir + PathDelim + 'b6a.jpg') then
      SysUtils.DeleteFile(ImageDir + PathDelim + 'b6a.jpg');
    if FileExists(ImageDir + PathDelim + 'einzel.jpg') then
      SysUtils.DeleteFile(ImageDir + PathDelim + 'einzel.jpg');
    if FileExists(ImageDir + PathDelim + 'fotoba.jpg') then
      SysUtils.DeleteFile(ImageDir + PathDelim + 'fotoba.jpg');
    if FileExists(ImageDir + PathDelim + 'kopie.jpg') then
      SysUtils.DeleteFile(ImageDir + PathDelim + 'kopie.jpg');
    if FileExists(ArchiveDir + PathDelim + 'b6a.jpg') then
      SysUtils.DeleteFile(ArchiveDir + PathDelim + 'b6a.jpg');
    if FileExists(ArchiveDir + PathDelim + 'einzel.jpg') then
      SysUtils.DeleteFile(ArchiveDir + PathDelim + 'einzel.jpg');
    if FileExists(ArchiveDir + PathDelim + 'fotoba.jpg') then
      SysUtils.DeleteFile(ArchiveDir + PathDelim + 'fotoba.jpg');
    if FileExists(ArchiveDir + PathDelim + 'kopie.jpg') then
      SysUtils.DeleteFile(ArchiveDir + PathDelim + 'kopie.jpg');
    if FileExists(ConvertBmp) then SysUtils.DeleteFile(ConvertBmp);
    if FileExists(ImportBmp) then SysUtils.DeleteFile(ImportBmp);
    if FileExists(ImportJpg) then SysUtils.DeleteFile(ImportJpg);
    RemoveDir(ArchiveDir);
    RemoveDir(ImageDir);
    RemoveDir(ConvertDir);
    RemoveDir(ImportDir);
    DeleteFile(SourceFile);
    DeleteFile(MarriageFile);
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredGraphicSourcesCreateChart;
const
  Modi: array[0..4] of TGrafikmodus = (gmVorfahrenHorizontal,
    gmVorfahrenVertikal, gmNachfahrenHorizontal, gmNachfahrenVertikal,
    gmFaecher);
var
  Id: TGUID;
  Root, Tenant, SourceFile, MarriageFile: string;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  Module: TDataModule2;
  Source: TDataSource;
  Sources: TAHW52ConfiguredGraphicSources;
  Options: TGrafikoptionen;
  Chart: TForm13;
  I: Integer;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-graphic-chart-' + GUIDToString(Id);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  SourceFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  WriteSyntheticRelativesTable(SourceFile);
  WriteSyntheticMarriageTable(MarriageFile, '1950', 18, 17);
  Application.Initialize;
  Owner := TComponent.Create(nil);
  Chart := nil;
  Sources := nil;
  try
    Session := PrepareConfiguredTenantSession(Owner, Tenant);
    Module := Session.ActiveModule;
    Source := Module.OpenConfiguredPersonSelection;
    AssertTrue(Source.DataSet.Locate('Nummer', 18, []));
    for I := 0 to High(Modi) do
    begin
      Sources := TAHW52ConfiguredGraphicSources.Create(Module, Source);
      AssertEquals(18, Sources.CurrentPerson);
      Options := Default(TGrafikoptionen);
      Options.Modus := Modi[I];
      Options.Generationen := 3;
      Options.KekuleStart := 1;
      try
        Chart := TForm13.CreateChart(nil, Sources, Options);
      except
        Sources.Free;
        raise;
      end;
      Sources := nil;
      try
        Chart.pntGrafikPaint(nil);
        AssertTrue('Chart must not report an error: ' +
          Chart.lblStatus.Caption,
          Pos('Grafikfehler', Chart.lblStatus.Caption) = 0);
        AssertTrue('Chart must find matching persons: ' +
          Chart.lblStatus.Caption,
          Pos('Generationen', Chart.lblStatus.Caption) > 0);
      finally
        FreeAndNil(Chart);
      end;
    end;
  finally
    Chart.Free;
    Sources.Free;
    Session := nil;
    Owner.Free;
    DeleteFile(SourceFile);
    DeleteFile(MarriageFile);
    RemoveDir(Tenant);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.NewMainWindowAdoptionAndPictureDisplay;
var
  Id: TGUID;
  Root, Tenant, SourceFile, MarriageFile, AdoptionFile: string;
  ImageDir, ImageA, ImageB: string;
  Main: TAHNHauptfenster;
  Selection: TAuswahlFrame;
  EditFrame: TBearbeitenFrame;
  Source: TDataSource;
  AdoptFather, AdoptMother: TEdit;
  Bitmap: TBitmap;
  FullParentWidth: Integer;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-new-main-adoption-' + GUIDToString(Id);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  SourceFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Tenant) + 'MRG.DB';
  AdoptionFile := IncludeTrailingPathDelimiter(Tenant) + 'adp.DB';
  ImageDir := IncludeTrailingPathDelimiter(Tenant) + 'bilder';
  ImageA := IncludeTrailingPathDelimiter(ImageDir) + 'b6a.bmp';
  ImageB := IncludeTrailingPathDelimiter(ImageDir) + 'b6b.bmp';
  AssertTrue(CreateDir(Root));
  AssertTrue(CreateDir(Tenant));
  AssertTrue(CreateDir(ImageDir));
  WriteSyntheticRelativesTable(SourceFile);
  WriteSyntheticMarriageTable(MarriageFile);
  WriteSyntheticAdoptionTable(AdoptionFile);
  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(40, 20);
    Bitmap.Canvas.Brush.Color := clRed;
    Bitmap.Canvas.FillRect(Rect(0, 0, 40, 20));
    Bitmap.SaveToFile(ImageA);
    Bitmap.Canvas.Brush.Color := clBlue;
    Bitmap.Canvas.FillRect(Rect(0, 0, 40, 20));
    Bitmap.SaveToFile(ImageB);
  finally
    Bitmap.Free;
  end;
  Application.Initialize;
  Main := TAHNHauptfenster.Create(nil);
  try
    Selection := Main.FindComponent('AuswahlFrame') as TAuswahlFrame;
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    AssertNotNull(Selection);
    AssertNotNull(EditFrame);
    Main.SwitchTenant(Tenant);
    Source := EditFrame.dbeVornamen.DataSource;
    AssertTrue('Person 6 must exist.', Source.DataSet.Locate('Nummer', 6, []));
    EditFrame.TabSheet2Enter(nil);

    AdoptFather := EditFrame.FindComponent('ReadOnlyAdoptFatherEdit') as TEdit;
    AdoptMother := EditFrame.FindComponent('ReadOnlyAdoptMotherEdit') as TEdit;
    AssertNotNull(AdoptFather);
    AssertNotNull(AdoptMother);
    AssertTrue('Adoptive father edit visible.', AdoptFather.Visible);
    AssertEquals('A: 1 Mustermann Max, Manfred', AdoptFather.Text);
    AssertTrue('Adoptive mother edit visible.', AdoptMother.Visible);
    AssertEquals('A: 17 Mustermann Mathilde', AdoptMother.Text);
    FullParentWidth := AdoptFather.Left + AdoptFather.Width - EditFrame.edtName.Left;
    AssertTrue('Biological father edit shrinks for adoptive father.',
      EditFrame.edtName.Width = AdoptFather.Left - EditFrame.edtName.Left - 4);
    AssertTrue('Biological mother edit shrinks for adoptive mother.',
      EditFrame.edtVorname.Width = AdoptMother.Left - EditFrame.edtVorname.Left - 4);
    AssertTrue('Adoptive father edit stays read-only.', AdoptFather.ReadOnly);
    AssertTrue('Adoptive mother edit stays read-only.', AdoptMother.ReadOnly);

    AssertTrue('Person image control visible.', EditFrame.imgPersonenbild.Visible);
    AssertNotNull('Person 6 image must load.', EditFrame.imgPersonenbild.Picture.Graphic);
    AssertTrue('Image switch control visible with image.', EditFrame.updWert1.Visible);
    EditFrame.updWert1Click(EditFrame.updWert1, btNext);
    AssertNotNull('Next image must load.', EditFrame.imgPersonenbild.Picture.Graphic);
    EditFrame.updWert1Click(EditFrame.updWert1, btPrev);
    AssertNotNull('Previous image must load.', EditFrame.imgPersonenbild.Picture.Graphic);

    AssertTrue('Person 9 must exist.', Source.DataSet.Locate('Nummer', 9, []));
    EditFrame.TabSheet2Enter(nil);
    AssertFalse('No adoptive father for person 9.', AdoptFather.Visible);
    AssertFalse('No adoptive mother for person 9.', AdoptMother.Visible);
    AssertEquals('Biological father edit expands without adoption.',
      FullParentWidth, EditFrame.edtName.Width);
    AssertEquals('Biological mother edit expands without adoption.',
      FullParentWidth, EditFrame.edtVorname.Width);
    AssertNull('Person 9 has no image.', EditFrame.imgPersonenbild.Picture.Graphic);
    AssertFalse('Image switch hidden without image.', EditFrame.updWert1.Visible);
    AssertFalse('Read-only source stays unmodifiable.', Source.DataSet.CanModify);
    AssertFalse('Read-only source keeps AutoEdit off.', Source.AutoEdit);
  finally
    Main.CloseTenant;
    Main.Free;
    DeleteFile(ImageA);
    DeleteFile(ImageB);
    RemoveDir(ImageDir);
    DeleteFile(AdoptionFile);
    DeleteFile(SourceFile);
    DeleteFile(MarriageFile);
    RemoveDir(ExcludeTrailingPathDelimiter(Tenant));
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.StartupUsesConfiguredOrSelectedTenant;
var
  Directory: string;
begin
  StartupPickCount := 0;
  StartupPickValue := 'selected';
  StartupPickAccepted := True;
  AssertTrue(ResolveStartupDirectory('configured', @TestStartupPicker, Directory));
  AssertEquals('configured', Directory);
  AssertEquals(0, StartupPickCount);
  AssertTrue(ResolveStartupDirectory('', @TestStartupPicker, Directory));
  AssertEquals('selected', Directory);
  AssertEquals(1, StartupPickCount);
  StartupPickAccepted := False;
  AssertFalse(ResolveStartupDirectory('', @TestStartupPicker, Directory));
  AssertEquals('', Directory);
  StartupPickAccepted := True;
  StartupPickValue := ' ';
  AssertFalse(ResolveStartupDirectory('', @TestStartupPicker, Directory));
  AssertEquals('', Directory);
end;

procedure TTestAHW52ReadOnlyPersonSearch.
  ConfiguredMainFormEditsNamesAndHonoursReadOnlyFiles;
var
  Id: TGUID;
  Root, PersonFile, MarriageFile: string;
  Owner: TComponent;
  Session, OtherSession: IConfiguredTenantSession;
  Main: TForm1;
  Module: TDataModule2;
  Source: TDataSource;
  Button: TButton;
  Rejected: Boolean;
  {$IFDEF WINDOWS}
  Attributes: LongInt;
  {$ENDIF}
  {$IFDEF UNIX}
  FileInfo: Stat;
  OriginalMode: LongWord;
  {$ENDIF}
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-main-name-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  PersonFile := IncludeTrailingPathDelimiter(Root) + 'AWD.DB';
  MarriageFile := IncludeTrailingPathDelimiter(Root) + 'MRG.DB';
  Owner := nil;
  Main := nil;
  Session := nil;
  try
    WriteSyntheticIndexedSwitchTable(PersonFile);
    AddSyntheticNameIndex(PersonFile);
    WriteSyntheticMarriageTable(MarriageFile);
    Owner := TComponent.Create(nil);
    Session := PrepareConfiguredTenantSession(Owner, Root);
    Module := Session.ActiveModule;
    AssertTrue(Module.CanWriteConfiguredPerson);
    Application.Initialize;
    DataModule2 := Module;
    Main := TForm1.Create(nil);
    OtherSession := PrepareConfiguredTenantSession(Owner, Root);
    Rejected := False;
    try
      Main.BindConfiguredTenant(Session, CreatePersonNameWriter(OtherSession));
    except
      on E: EInvalidOperation do Rejected := True;
    end;
    AssertTrue('A writer bound to another session must be rejected.', Rejected);
    OtherSession := nil;
    Main.BindConfiguredTenant(Session);
    Button := Main.DetailsFrame.FindComponent('EditPersonNameButton') as TButton;
    AssertNotNull(Button);
    AssertFalse('Name editing requires an injected writer.', Button.Visible);
    Main.BindConfiguredTenant(Session, CreatePersonNameWriter(Session));
    Button := Main.DetailsFrame.FindComponent('EditPersonNameButton') as TButton;
    AssertNotNull(Button);
    AssertTrue(Button.Visible and Button.Enabled and Assigned(Button.OnClick));
    Main.SaveSelectedPersonName(10, 'Adler', 'Anna', 'Müller', 'Béla');
    Application.ProcessMessages;
    Source := Main.AuswahlFrame.dbgPersonen.DataSource;
    AssertEquals(10, Source.DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals('Müller', Source.DataSet.FieldByName('Name').AsUTF8String);
    AssertEquals('Béla', Source.DataSet.FieldByName('Vornamen').AsUTF8String);
    Rejected := False;
    try
      Main.SaveSelectedPersonName(10, 'Adler', 'Anna', 'Berg', 'Berta');
    except
      on E: EPersonNameConflict do Rejected := True;
    end;
    AssertTrue('A stale edit must not overwrite the committed name.', Rejected);
    {$IFDEF WINDOWS}
    Attributes := FileGetAttr(PersonFile);
    AssertTrue(Attributes >= 0);
    try
      AssertEquals(0, FileSetAttr(PersonFile, Attributes or SysUtils.faReadOnly));
      AssertFalse(Module.CanWriteConfiguredPerson);
      Main.DetailsFrame.BindParentNavigation(Module);
      AssertFalse(Button.Enabled);
      Rejected := False;
      try
        Main.SaveSelectedPersonName(10, 'Müller', 'Béla', 'Berg', 'Berta');
      except
        on E: EPersonNameWrite do Rejected := True;
      end;
      AssertTrue('A read-only person file must refuse name editing.', Rejected);
      AssertEquals('Müller', Source.DataSet.FieldByName('Name').AsUTF8String);
    finally
      FileSetAttr(PersonFile, Attributes);
    end;
    {$ENDIF}
    {$IFDEF UNIX}
    if fpGetEUid <> 0 then
    begin
      FileInfo := Default(Stat);
      AssertEquals(0, fpStat(PChar(PersonFile), FileInfo));
      OriginalMode := FileInfo.st_mode and &7777;
      try
        AssertEquals(0, fpChmod(PChar(PersonFile), &444));
        AssertFalse(Module.CanWriteConfiguredPerson);
        Main.DetailsFrame.BindParentNavigation(Module);
        AssertFalse(Button.Enabled);
        Rejected := False;
        try
          Main.SaveSelectedPersonName(10, 'Müller', 'Béla', 'Berg', 'Berta');
        except
          on E: EPersonNameWrite do Rejected := True;
        end;
        AssertTrue('A read-only person file must refuse name editing.', Rejected);
        AssertEquals('Müller', Source.DataSet.FieldByName('Name').AsUTF8String);
      finally
        fpChmod(PChar(PersonFile), OriginalMode);
      end;
    end;
    {$ENDIF}
  finally
    if Main <> nil then Main.UnbindReadOnlyTenantViews;
    Main.Free;
    OtherSession := nil;
    Session := nil;
    Owner.Free;
    DataModule2 := nil;
    DeleteFile(PersonFile + '.dbparadox.lock');
    DeleteFile(PersonFile);
    DeleteFile(ChangeFileExt(PersonFile, '.PX'));
    DeleteFile(ChangeFileExt(PersonFile, '.XG0'));
    DeleteFile(ChangeFileExt(PersonFile, '.YG0'));
    DeleteFile(MarriageFile);
    RemoveDir(Root);
  end;
end;

procedure TTestAHW52ReadOnlyPersonSearch.ConfiguredSessionOpensReadOnlyFiles;
{$IFDEF WINDOWS}
var
  Id: TGUID;
  Root: string;
  Files: array[0..1] of string;
  Attributes: array[0..1] of LongInt;
  Digests: array[0..1] of TMD5Digest;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  Source: TDataSource;
  I: Integer;
begin
  AssertEquals(0, CreateGUID(Id));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'ahnwin-readonly-files-' + GUIDToString(Id);
  AssertTrue(CreateDir(Root));
  Files[0] := IncludeTrailingPathDelimiter(Root) + 'AWD.DB';
  Files[1] := IncludeTrailingPathDelimiter(Root) + 'MRG.DB';
  WriteSyntheticSwitchTable(Files[0], 'Adler', 'Anna', 'Anton');
  WriteSyntheticMarriageTable(Files[1]);
  Owner := TComponent.Create(nil);
  Attributes[0] := 0;
  FillChar(Attributes, SizeOf(Attributes), 0);
  try
    for I := Low(Files) to High(Files) do
    begin
      Attributes[I] := FileGetAttr(Files[I]);
      AssertTrue(Attributes[I] >= 0);
      Digests[I] := MD5File(Files[I]);
    end;
    for I := Low(Files) to High(Files) do
    begin
      AssertEquals(0, FileSetAttr(Files[I], Attributes[I] or SysUtils.faReadOnly));
      AssertTrue((FileGetAttr(Files[I]) and SysUtils.faReadOnly) <> 0);
    end;
    Session := PrepareConfiguredTenantSession(Owner, Root);
    AssertTrue(Session.Capabilities.CanRead);
    AssertFalse(Session.Capabilities.CanEdit);
    Source := Session.ActiveModule.OpenConfiguredPersonSelection;
    AssertEquals('Adler', Source.DataSet.FieldByName('Name').AsString);
    Session := nil;
    Owner.Free;
    Owner := nil;
    for I := Low(Files) to High(Files) do
      AssertEquals(MD5Print(Digests[I]), MD5Print(MD5File(Files[I])));
  finally
    Session := nil;
    Owner.Free;
    for I := Low(Files) to High(Files) do
      if FileExists(Files[I]) then
      begin
        FileSetAttr(Files[I], Attributes[I]);
        DeleteFile(Files[I]);
      end;
    RemoveDir(Root);
  end;
end;
{$ELSE}
begin
  Ignore('Windows file attributes are tested on Windows.');
end;
{$ENDIF}

initialization
  RegisterTest(TTestAHW52ReadOnlyPersonSearch);

end.
