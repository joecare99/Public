unit tst_DBParadoxFamilyPublisher;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestDBParadoxFamilyPublisher = class(TTestCase)
  private
    procedure CheckSourceFamily(const ADirectory, APrefix: string);
    procedure CheckNoStagingDirectories(const ADirectory: string);
    procedure ExerciseSQLDBCommit(const ATableFileName: string;
      AExpectedMemberCount: Integer);
  published
    procedure PublishesAllowlistedEightFileFamily;
    procedure PublishesFamilyWithActualLowercaseExtensionCase;
    procedure PrePublicationFailuresKeepSourceUnchanged;
    procedure ReplacementFailureRestoresPriorFamily;
    procedure CompensationFailurePreservesRecoveryImages;
    procedure UnknownSidecarIsRejectedBeforeBuilding;
    procedure PublisherFailsFastWhenFamilyLockIsContended;
    procedure CleanupFailureReportsPublishedState;
    procedure PreparedJournalRestoresOldFamilyIdempotently;
    procedure CommittedJournalKeepsNewFamilyIdempotently;
    procedure RemovesUnjournaledPrepublicationStage;
    procedure MissingPreparedStateCleansPrepublicationStage;
    procedure MissingPreparedStateWithChangesFailsClosed;
    procedure InterruptedRecoveryResumesFromVerifiedImages;
    procedure CorruptJournalFailsClosed;
    procedure ProcessTerminationRecoversEveryPublishBoundary;
    procedure RecoveryProcessTerminationIsRepeatable;
    procedure PrimaryAdapterBuildsAndValidatesPublishedFamily;
    procedure PrimaryAdapterPublishesExplicitCodePage;
    procedure SQLDBPublishesExplicitCP850Alpha;
    procedure SQLDBPublishesExplicitCP437AndCP1252Alpha;
    procedure SQLDBPublishesAlphaPrimaryKeyWithComparator;
    procedure SQLDBWritesAsciiAlphaPrimaryKeyFixtureFamily;
    procedure SQLDBDatasetFieldsFollowConnectionAccess;
    procedure SQLDBStrictCodePageRejectsAmbiguousSort;
    procedure PrimaryAdapterRejectsMismatchedMemoMembership;
    procedure SecondaryAdapterBuildsAndValidatesTwoXgFamily;
    procedure SecondaryAdapterPublishesExplicitCodePage;
    procedure SQLDBUsesRegisteredSecondaryComparator;
    procedure SecondaryAdapterRejectsCaseInsensitiveAlphaPrimaryKey;
    procedure SecondaryAdapterPublishesCaseInsensitiveAlphaPrimaryKeyWithComparator;
    procedure SecondaryAdapterCharacterizesMixedNumericAlphaKeys;
    procedure SecondaryAdapterRejectsTruncatedKeyDescriptors;
    procedure SecondaryAdapterPublishesEightXgPairs;
    procedure SecondaryAdapterBuildsAndValidatesClassicAndXgFamily;
    procedure SecondaryAdapterPublishesAndRecoversNineFileMemoFamily;
    procedure ZProcessTerminationRecoversBdeFamilyImages;
    procedure ZProductionPublisherTerminationUsesBdeFamilies;
  end;

procedure RunPublisherCrashChild(const ATableFileName: string;
  AEventValue, AMemberIndex: Integer);
procedure RunRecoveryCrashChild(const ATableFileName: string;
  AMemberIndex: Integer);
procedure RunBdePublisherCrashChild(const ATableFileName: string;
  AFamilyIndex, AEventValue, AMemberIndex: Integer);

implementation

uses
  Classes, DB, SQLDB, SysUtils, process, DBParadoxConnection,
  DBParadoxFamilyLock, DBParadoxFamilyPublisher,
  DBParadoxFamilyJournal, DBParadoxMemo,
  DBParadoxPrimaryFamilyAdapter, DBParadoxRecordEncoder,
  DBParadoxTableFileBuilder, DBParadoxFileReader,
  DBParadoxSecondaryFamilyAdapter, DBParadoxSecondaryIndexBuilder,
  DBParadoxSecondaryIndexValidator,
  DBParadoxFamilySnapshot, DBParadoxDMLExecutor, DBParadoxComparator,
  DBParadoxIntl850Comparator, DBParadoxIntlDriversComparator,
  DBParadoxAsciiComparator;

const
  EightFileMembers: array[0..7] of string = (
    '.DB', '.PX', '.XG0', '.YG0', '.XG1', '.YG1', '.X02', '.Y02');

type
  ETestLockedStageFailure = class(Exception);

  TTestBoundaryConnection = class(TDBParadoxConnection)
  protected
    procedure PublishFamily(const ATableFileName: string;
      const ABuilder: IDBParadoxFamilyStageBuilder;
      const AValidator: IDBParadoxFamilyValidator;
      const AExpectedMembers: TDBParadoxExpectedFamilyMembers); override;
  public
    BeforePublish: TNotifyEvent;
    BoundaryCount: Integer;
  end;

  TTestBoundaryWriter = class
  public
    Directory: string;
    Called, Committed: Boolean;
    CommittedFiles: array[0..3] of TBytes;
    procedure CommitAtBoundary(Sender: TObject);
  end;

  TTestLockedStageBuilder = class(TInterfacedObject, IDBParadoxFamilyStageBuilder)
  private
    FDelegate: IDBParadoxFamilyStageBuilder;
    FOnLocked, FOnStagedMember: TNotifyEvent;
    FStagedFile: string;
  public
    constructor Create(const ADelegate: IDBParadoxFamilyStageBuilder;
      AOnLocked, AOnStagedMember: TNotifyEvent);
    procedure BeginBuild(const AStageDirectory, ATableBaseName: string;
      const AMembers: TDBParadoxFamilyMembers);
    procedure BuildMember(const AStageDirectory, ATableBaseName, AMember: string);
    procedure EndBuild;
    procedure AbortBuild;
    property StagedFile: string read FStagedFile;
  end;

  TTestPostValidationWrapper = class(TInterfacedObject, IDBParadoxFamilyValidator)
  private
    FDelegate: IDBParadoxFamilyValidator;
    FOnValidated: TNotifyEvent;
  public
    StageDirectory, TableBaseName: string;
    MemberCount: Integer;
    constructor Create(const ADelegate: IDBParadoxFamilyValidator;
      AOnValidated: TNotifyEvent);
    procedure Validate(const AStageDirectory, ATableBaseName: string;
      const AMembers: TDBParadoxFamilyMembers);
  end;

  TTestSnapshotFaultInjector = class(TInterfacedObject,
    IDBParadoxPublicationFaultInjector)
  private
    FOnSnapshotRechecked, FOnJournalPrepared, FOnFirstReplacement: TNotifyEvent;
  public
    constructor Create(AOnSnapshotRechecked, AOnJournalPrepared,
      AOnFirstReplacement: TNotifyEvent);
    procedure Checkpoint(AEvent: TDBParadoxPublicationEvent;
      AMemberIndex: Integer);
  end;

  TTestLockedConnection = class(TDBParadoxConnection)
  protected
    procedure PublishFamily(const ATableFileName: string;
      const ABuilder: IDBParadoxFamilyStageBuilder;
      const AValidator: IDBParadoxFamilyValidator;
      const AExpectedMembers: TDBParadoxExpectedFamilyMembers); override;
  public
    OnLocked, OnStagedMember, OnStageValidated, OnSnapshotRechecked,
      OnJournalPrepared, OnFirstReplacement: TNotifyEvent;
  end;

  TTestCompetingCommit = class
  public
    Directory: string;
    Transaction: TSQLTransaction;
    Called, Succeeded, ActiveAfter, FailAfterAttempt: Boolean;
    StageSeen, ValidationSeen, SnapshotSeen, SnapshotLockRefused, JournalSeen,
      JournalLockRefused, ReplacementSeen, ReplacementLockRefused,
      FailAfterValidate, FailAtSnapshot, FailAtJournal: Boolean;
    StagedFile, LockError: string;
    StageCount, FailAtStageMember: Integer;
    StagedSizes: array[0..3] of Integer;
    BeforeAttempt, AfterAttempt, StagedImages: array[0..3] of TBytes;
    procedure Attempt(Sender: TObject);
    procedure FailAfterStagedMember(Sender: TObject);
    procedure ObserveValidation(Sender: TObject);
    function FamilyLockRefused: Boolean;
    procedure ObserveSnapshot(Sender: TObject);
    procedure ObserveJournal(Sender: TObject);
    procedure FailAfterFirstReplacement(Sender: TObject);
  end;

  TTestStageBuilder = class(TInterfacedObject, IDBParadoxFamilyStageBuilder)
  private
    FTableFileName: string;
    FBuildCount: Integer;
  public
    constructor Create(const ATableFileName: string);
    procedure BeginBuild(const AStageDirectory, ATableBaseName: string;
      const AMembers: TDBParadoxFamilyMembers);
    procedure BuildMember(const AStageDirectory, ATableBaseName,
      AMember: string);
    procedure EndBuild;
    procedure AbortBuild;
    property BuildCount: Integer read FBuildCount;
  end;

  TTestValidator = class(TInterfacedObject, IDBParadoxFamilyValidator)
  public
    procedure Validate(const AStageDirectory, ATableBaseName: string;
      const AMembers: TDBParadoxFamilyMembers);
  end;

  TCorruptStageValidator = class(TInterfacedObject, IDBParadoxFamilyValidator)
  private
    FDelegate: IDBParadoxFamilyValidator;
    FSourceDirectory: string;
  public
    Called: Boolean;
    constructor Create(const ADelegate: IDBParadoxFamilyValidator;
      const ASourceDirectory: string);
    procedure Validate(const AStageDirectory, ATableBaseName: string;
      const AMembers: TDBParadoxFamilyMembers);
  end;

  TTestFaultInjector = class(TInterfacedObject,
    IDBParadoxPublicationFaultInjector)
  private
    FEvent: TDBParadoxPublicationEvent;
    FMemberIndex: Integer;
    FSecondEvent: TDBParadoxPublicationEvent;
    FSecondMemberIndex: Integer;
    FHasSecondEvent: Boolean;
    FFiredFirst: Boolean;
    FFiredSecond: Boolean;
  public
    constructor Create(AEvent: TDBParadoxPublicationEvent;
      AMemberIndex: Integer);
    constructor Create(AEvent: TDBParadoxPublicationEvent;
      AMemberIndex: Integer; ASecondEvent: TDBParadoxPublicationEvent;
      ASecondMemberIndex: Integer);
    procedure Checkpoint(AEvent: TDBParadoxPublicationEvent;
      AMemberIndex: Integer);
  end;

  TProcessCrashFaultInjector = class(TInterfacedObject,
    IDBParadoxPublicationFaultInjector)
  private
    FEvent: TDBParadoxPublicationEvent;
    FMemberIndex: Integer;
  public
    constructor Create(AEvent: TDBParadoxPublicationEvent;
      AMemberIndex: Integer);
    procedure Checkpoint(AEvent: TDBParadoxPublicationEvent;
      AMemberIndex: Integer);
  end;

  TProcessRecoveryCrashFaultInjector = class(TInterfacedObject,
    IDBParadoxRecoveryFaultInjector)
  private
    FMemberIndex: Integer;
  public
    constructor Create(AMemberIndex: Integer);
    procedure Checkpoint(AEvent: TDBParadoxRecoveryEvent;
      AMemberIndex: Integer);
  end;

function NewScratchDirectory: string;
var
  Guid: TGUID;
begin
  Result := '';
  if CreateGUID(Guid) <> 0 then
    raise Exception.Create('Cannot create unique test directory name.');
  Result := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'DBParadoxFamilyPublisher-' + Copy(GUIDToString(Guid), 2, 36);
  if not ForceDirectories(Result) then
    raise Exception.CreateFmt('Cannot create test directory "%s".', [Result]);
end;

procedure RemoveDirectoryTree(const ADirectory: string);
var
  Search: TSearchRec;
  SearchResult: Integer;
  EntryPath: string;
begin
  if not DirectoryExists(ADirectory) then
    Exit;
  SearchResult := FindFirst(IncludeTrailingPathDelimiter(ADirectory) + '*',
    faAnyFile, Search);
  if SearchResult = 0 then
  begin
    try
      repeat
        if (Search.Name = '.') or (Search.Name = '..') then
          Continue;
        EntryPath := IncludeTrailingPathDelimiter(ADirectory) + Search.Name;
        if (Search.Attr and faDirectory) <> 0 then
          RemoveDirectoryTree(EntryPath)
        else if not DeleteFile(EntryPath) then
          raise Exception.CreateFmt('Cannot delete test file "%s".',
            [EntryPath]);
      until FindNext(Search) <> 0;
    finally
      FindClose(Search);
    end;
  end;
  if not RemoveDir(ADirectory) then
    raise Exception.CreateFmt('Cannot remove test directory "%s".',
      [ADirectory]);
end;

procedure WriteTextFile(const AFileName, AValue: string);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(AFileName, fmCreate);
  try
    if AValue <> '' then
      Stream.WriteBuffer(AValue[1], Length(AValue));
  finally
    Stream.Free;
  end;
end;

function ReadTextFile(const AFileName: string): string;
var
  Stream: TFileStream;
begin
  Result := '';
  Stream := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[1], Stream.Size);
  finally
    Stream.Free;
  end;
end;

procedure CreateSourceFamily(const ADirectory: string);
var
  Index: Integer;
begin
  for Index := Low(EightFileMembers) to High(EightFileMembers) do
    WriteTextFile(IncludeTrailingPathDelimiter(ADirectory) +
      'Synthetic' + EightFileMembers[Index],
      'old:' + EightFileMembers[Index]);
end;

function MakePrimaryDatabaseTemplate: TBytes;
var
  TableNameOffset, FieldNamesOffset: SizeInt;
begin
  Result := nil;
  SetLength(Result, $800);
  Result[0] := 12;
  Result[2] := 0;
  Result[3] := 8;
  Result[4] := 0;
  Result[5] := 2;
  Result[$21] := 2;
  Result[$23] := 1;
  Result[$39] := $0C;
  Result[$78] := $04;
  Result[$79] := 4;
  Result[$7A] := $01;
  Result[$7B] := 8;
  TableNameOffset := $78 + 2 * 2 + 4 + 2 * 4;
  FieldNamesOffset := TableNameOffset + 261;
  Move('Synthetic'#0, Result[TableNameOffset], Length('Synthetic') + 1);
  Move('ID'#0, Result[FieldNamesOffset], Length('ID') + 1);
  Move('Label'#0, Result[FieldNamesOffset + Length('ID') + 1],
    Length('Label') + 1);
end;

function MakePrimaryIndexTemplate: TBytes;
begin
  Result := nil;
  SetLength(Result, $800);
  Result[0] := 10;
  Result[2] := 0;
  Result[3] := 8;
  Result[4] := 1;
  Result[5] := 2;
  Result[$21] := 1;
  Result[$58] := $04;
  Result[$59] := 4;
end;

function MakePrimaryFields: TDBParadoxRecordFields;
begin
  Result := nil;
  SetLength(Result, 2);
  Result[0].Name := 'ID';
  Result[0].TypeCode := $04;
  Result[0].Length := 4;
  Result[1].Name := 'Label';
  Result[1].TypeCode := $01;
  Result[1].Length := 8;
end;

procedure WriteUInt16LE(var Data: TBytes; AOffset: SizeInt; AValue: Word);
begin
  Data[AOffset] := Byte(AValue);
  Data[AOffset + 1] := Byte(AValue shr 8);
end;

procedure WriteAscii(var Data: TBytes; var AOffset: SizeInt;
  const AValue: AnsiString);
begin
  if Length(AValue) > 0 then
    Move(AValue[1], Data[AOffset], Length(AValue));
  Inc(AOffset, Length(AValue) + 1);
end;

function MakeSecondaryDatabaseTemplate: TBytes;
var
  TableNameOffset, FieldNamesOffset: SizeInt;
begin
  Result := nil;
  SetLength(Result, $800);
  WriteUInt16LE(Result, 0, 32);
  WriteUInt16LE(Result, 2, $800);
  Result[4] := 0;
  Result[5] := 2;
  WriteUInt16LE(Result, $21, 3);
  WriteUInt16LE(Result, $23, 1);
  Result[$39] := $0C;
  Result[$78] := $04;
  Result[$79] := 4;
  Result[$7A] := $01;
  Result[$7B] := 20;
  Result[$7C] := $01;
  Result[$7D] := 8;
  TableNameOffset := $78 + 3 * 2 + 4 + 3 * 4;
  FieldNamesOffset := TableNameOffset + 261;
  Move('Synthetic'#0, Result[TableNameOffset], Length('Synthetic') + 1);
  Move('ID'#0, Result[FieldNamesOffset], Length('ID') + 1);
  Move('GroupKey'#0, Result[FieldNamesOffset + 3],
    Length('GroupKey') + 1);
  Move('Suffix'#0, Result[FieldNamesOffset + 12], Length('Suffix') + 1);
end;

function MakeSecondaryPrimaryIndexTemplate: TBytes;
begin
  Result := nil;
  SetLength(Result, $800);
  WriteUInt16LE(Result, 0, 10);
  WriteUInt16LE(Result, 2, $800);
  Result[4] := 1;
  Result[5] := 2;
  WriteUInt16LE(Result, $21, 1);
  Result[$58] := $04;
  Result[$59] := 4;
end;

function MakeXgTemplate(CaseInsensitive: Boolean;
  const AIndexName: AnsiString): TBytes;
var
  NamesOffset, FieldMapEnd: SizeInt;
begin
  Result := nil;
  SetLength(Result, $800);
  WriteUInt16LE(Result, 0, 34);
  WriteUInt16LE(Result, 2, $800);
  Result[4] := 8;
  Result[5] := 2;
  Result[$39] := $0C;
  WriteUInt16LE(Result, $21, 4);
  WriteUInt16LE(Result, $23, 3);
  if CaseInsensitive then
    Result[$55] := 1;
  Result[$78] := $01;
  Result[$79] := 20;
  Result[$7A] := $01;
  Result[$7B] := 8;
  Result[$7C] := $04;
  Result[$7D] := 4;
  Result[$7E] := $03;
  Result[$7F] := 2;
  NamesOffset := $78 + 4 * 2 + 4 + 4 * 4 + 261;
  WriteAscii(Result, NamesOffset, 'GroupKey');
  WriteAscii(Result, NamesOffset, 'Suffix');
  WriteAscii(Result, NamesOffset, 'ID');
  WriteAscii(Result, NamesOffset, 'Blk Num');
  FieldMapEnd := NamesOffset + 4 * SizeOf(Word);
  WriteAscii(Result, FieldMapEnd, 'DBWINUS0');
  WriteAscii(Result, FieldMapEnd, AIndexName);
end;

function MakeYgTemplate: TBytes;
begin
  Result := nil;
  SetLength(Result, $800);
  WriteUInt16LE(Result, 0, 38);
  WriteUInt16LE(Result, 2, $800);
  Result[4] := 7;
  Result[5] := 2;
  WriteUInt16LE(Result, $21, 3);
  WriteUInt16LE(Result, $23, 3);
  Result[$58] := $01;
  Result[$59] := 20;
  Result[$5A] := $01;
  Result[$5B] := 8;
  Result[$5C] := $04;
  Result[$5D] := 4;
end;

function MakeClassicX02Template: TBytes;
var
  NamesOffset, FieldMapEnd: SizeInt;
begin
  Result := nil;
  SetLength(Result, $800);
  WriteUInt16LE(Result, 0, 26);
  WriteUInt16LE(Result, 2, $800);
  Result[4] := 5;
  Result[5] := 2;
  Result[$39] := $0C;
  WriteUInt16LE(Result, $21, 3);
  WriteUInt16LE(Result, $23, 2);
  Result[$78] := $01;
  Result[$79] := 20;
  Result[$7A] := $04;
  Result[$7B] := 4;
  Result[$7C] := $03;
  Result[$7D] := 2;
  NamesOffset := $78 + 3 * 2 + 4 + 3 * 4 + 261;
  WriteAscii(Result, NamesOffset, 'GroupKey');
  WriteAscii(Result, NamesOffset, 'ID');
  WriteAscii(Result, NamesOffset, 'Hint');
  FieldMapEnd := NamesOffset + 3 * SizeOf(Word);
  WriteAscii(Result, FieldMapEnd, 'DBWINUS0');
  WriteAscii(Result, FieldMapEnd, 'GroupKey');
end;

function MakeClassicY02Template: TBytes;
begin
  Result := nil;
  SetLength(Result, $800);
  WriteUInt16LE(Result, 0, 30);
  WriteUInt16LE(Result, 2, $800);
  Result[4] := 4;
  Result[5] := 2;
  WriteUInt16LE(Result, $21, 2);
  WriteUInt16LE(Result, $23, 2);
  Result[$58] := $01;
  Result[$59] := 20;
  Result[$5A] := $04;
  Result[$5B] := 4;
end;

procedure WriteBytesFile(const AFileName: string; const AData: TBytes);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(AFileName, fmCreate);
  try
    if Length(AData) > 0 then
      Stream.WriteBuffer(AData[0], Length(AData));
  finally
    Stream.Free;
  end;
end;

function LoadTestFileBytes(const AFileName: string): TBytes;
var
  Stream: TFileStream;
begin
  Result := nil;
  Stream := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[0], Stream.Size);
  finally
    Stream.Free;
  end;
end;

procedure TTestBoundaryConnection.PublishFamily(const ATableFileName: string;
  const ABuilder: IDBParadoxFamilyStageBuilder;
  const AValidator: IDBParadoxFamilyValidator;
  const AExpectedMembers: TDBParadoxExpectedFamilyMembers);
var
  Hook: TNotifyEvent;
begin
  Hook := BeforePublish;
  BeforePublish := nil;
  if Assigned(Hook) then
  begin
    Inc(BoundaryCount);
    Hook(Self);
  end;
  inherited PublishFamily(ATableFileName, ABuilder, AValidator, AExpectedMembers);
end;

procedure TTestBoundaryWriter.CommitAtBoundary(Sender: TObject);
const
  Ext: array[0..3] of string = ('.DB', '.PX', '.XG0', '.YG0');
var
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  I: Integer;
begin
  Called := True;
  Connection := TDBParadoxConnection.Create(nil);
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Connection.DatabaseName := Directory;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Transaction.Options := [stoExplicitStart];
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Transaction.StartTransaction;
    Query.SQL.Text := 'UPDATE FirstSupported SET Suffix = :s WHERE ID = :id';
    Query.ParamByName('s').AsString := 'h';
    Query.ParamByName('id').AsInteger := 3;
    Query.ExecSQL;
    if Query.RowsAffected <> 1 then
      raise Exception.Create('Synthetic boundary update did not affect one row.');
    Transaction.Commit;
    Committed := True;
    Connection.Connected := False;
    for I := 0 to 3 do
      CommittedFiles[I] := LoadTestFileBytes(
        IncludeTrailingPathDelimiter(Directory) + 'FirstSupported' + Ext[I]);
  finally
    Query.Free;
    if Transaction.Active then Transaction.Rollback;
    Transaction.Free;
    Connection.Free;
  end;
end;

constructor TTestLockedStageBuilder.Create(
  const ADelegate: IDBParadoxFamilyStageBuilder;
  AOnLocked, AOnStagedMember: TNotifyEvent);
begin
  inherited Create;
  FDelegate := ADelegate;
  FOnLocked := AOnLocked;
  FOnStagedMember := AOnStagedMember;
end;

procedure TTestLockedStageBuilder.BeginBuild(const AStageDirectory,
  ATableBaseName: string; const AMembers: TDBParadoxFamilyMembers);
begin
  if Assigned(FOnLocked) then FOnLocked(Self);
  FDelegate.BeginBuild(AStageDirectory, ATableBaseName, AMembers);
end;

procedure TTestLockedStageBuilder.BuildMember(const AStageDirectory,
  ATableBaseName, AMember: string);
begin
  FDelegate.BuildMember(AStageDirectory, ATableBaseName, AMember);
  FStagedFile := IncludeTrailingPathDelimiter(AStageDirectory) +
    ATableBaseName + AMember;
  if Assigned(FOnStagedMember) then FOnStagedMember(Self);
end;

procedure TTestLockedStageBuilder.EndBuild;
begin
  FDelegate.EndBuild;
end;

procedure TTestLockedStageBuilder.AbortBuild;
begin
  FDelegate.AbortBuild;
end;

constructor TTestPostValidationWrapper.Create(
  const ADelegate: IDBParadoxFamilyValidator; AOnValidated: TNotifyEvent);
begin
  inherited Create;
  FDelegate := ADelegate;
  FOnValidated := AOnValidated;
end;

procedure TTestPostValidationWrapper.Validate(const AStageDirectory,
  ATableBaseName: string; const AMembers: TDBParadoxFamilyMembers);
begin
  FDelegate.Validate(AStageDirectory, ATableBaseName, AMembers);
  StageDirectory := AStageDirectory;
  TableBaseName := ATableBaseName;
  MemberCount := Length(AMembers);
  if Assigned(FOnValidated) then FOnValidated(Self);
end;

constructor TTestSnapshotFaultInjector.Create(AOnSnapshotRechecked,
  AOnJournalPrepared, AOnFirstReplacement: TNotifyEvent);
begin
  inherited Create;
  FOnSnapshotRechecked := AOnSnapshotRechecked;
  FOnJournalPrepared := AOnJournalPrepared;
  FOnFirstReplacement := AOnFirstReplacement;
end;

procedure TTestSnapshotFaultInjector.Checkpoint(AEvent: TDBParadoxPublicationEvent;
  AMemberIndex: Integer);
begin
  if (AEvent = dpeSnapshotRechecked) and Assigned(FOnSnapshotRechecked) then
    FOnSnapshotRechecked(Self);
  if (AEvent = dpeJournalPrepared) and Assigned(FOnJournalPrepared) then
    FOnJournalPrepared(Self);
  if (AEvent = dpeAfterReplacement) and (AMemberIndex = 0) and
    Assigned(FOnFirstReplacement) then
    FOnFirstReplacement(Self);
end;

procedure TTestLockedConnection.PublishFamily(const ATableFileName: string;
  const ABuilder: IDBParadoxFamilyStageBuilder;
  const AValidator: IDBParadoxFamilyValidator;
  const AExpectedMembers: TDBParadoxExpectedFamilyMembers);
var
  Wrapped: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  Injector: IDBParadoxPublicationFaultInjector;
begin
  Wrapped := TTestLockedStageBuilder.Create(ABuilder, OnLocked, OnStagedMember);
  Validator := AValidator;
  if Assigned(OnStageValidated) then
    Validator := TTestPostValidationWrapper.Create(AValidator, OnStageValidated);
  if Assigned(OnSnapshotRechecked) or Assigned(OnJournalPrepared) or
    Assigned(OnFirstReplacement) then
  begin
    Injector := TTestSnapshotFaultInjector.Create(OnSnapshotRechecked,
      OnJournalPrepared, OnFirstReplacement);
    TDBParadoxFamilyPublisher.Publish(ATableFileName, Wrapped, Validator,
      AExpectedMembers, Injector);
  end
  else
    inherited PublishFamily(ATableFileName, Wrapped, Validator, AExpectedMembers);
end;

procedure TTestCompetingCommit.Attempt(Sender: TObject);
const
  Ext: array[0..3] of string = ('.DB', '.PX', '.XG0', '.YG0');
var
  I: Integer;
begin
  if Called then raise Exception.Create('Competing commit callback ran twice.');
  Called := True;
  for I := 0 to 3 do
    BeforeAttempt[I] := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(Directory) + 'FirstSupported' + Ext[I]);
  try
    Transaction.Commit;
    Succeeded := True;
  except
    on E: EDBParadoxFamilyLockError do LockError := E.Message;
  end;
  ActiveAfter := Transaction.Active;
  for I := 0 to 3 do
    AfterAttempt[I] := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(Directory) + 'FirstSupported' + Ext[I]);
  if FailAfterAttempt then
    raise ETestLockedStageFailure.Create('Injected failure before stage build.');
end;

procedure TTestCompetingCommit.FailAfterStagedMember(Sender: TObject);
const
  Ext: array[0..3] of string = ('.DB', '.PX', '.XG0', '.YG0');
var
  Data: TBytes;
  I: Integer;
begin
  if StageSeen or not (Sender is TTestLockedStageBuilder) then
    raise Exception.Create('Invalid staged-member callback.');
  Inc(StageCount);
  if StageCount < FailAtStageMember then Exit;
  StagedFile := TTestLockedStageBuilder(Sender).StagedFile;
  for I := 0 to StageCount - 1 do
  begin
    Data := LoadTestFileBytes(IncludeTrailingPathDelimiter(
      ExtractFileDir(StagedFile)) + 'FirstSupported' + Ext[I]);
    StagedSizes[I] := Length(Data);
  end;
  StageSeen := True;
  raise ETestLockedStageFailure.CreateFmt(
    'Injected failure after staged member %d.', [StageCount]);
end;

procedure TTestCompetingCommit.ObserveValidation(Sender: TObject);
const
  Ext: array[0..3] of string = ('.DB', '.PX', '.XG0', '.YG0');
var
  Validator: TTestPostValidationWrapper;
  Data: TBytes;
  I: Integer;
begin
  if ValidationSeen or not (Sender is TTestPostValidationWrapper) then
    raise Exception.Create('Invalid post-validation callback.');
  Validator := TTestPostValidationWrapper(Sender);
  if (Validator.MemberCount <> 4) or
    not SameText(Validator.TableBaseName, 'FirstSupported') then
    raise Exception.Create('Unexpected validated synthetic family.');
  StageCount := Validator.MemberCount;
  StagedFile := IncludeTrailingPathDelimiter(Validator.StageDirectory) +
    Validator.TableBaseName + Ext[3];
  for I := 0 to 3 do
  begin
    Data := LoadTestFileBytes(IncludeTrailingPathDelimiter(
      Validator.StageDirectory) + Validator.TableBaseName + Ext[I]);
    StagedImages[I] := Data;
    StagedSizes[I] := Length(Data);
  end;
  ValidationSeen := True;
  if FailAfterValidate then
    raise ETestLockedStageFailure.Create('Injected failure after stage validation.');
end;

function TTestCompetingCommit.FamilyLockRefused: Boolean;
var
  Lock: TDBParadoxFamilyLock;
begin
  Result := False;
  Lock := nil;
  try
    try
      Lock := TDBParadoxFamilyLock.Create(
        IncludeTrailingPathDelimiter(Directory) + 'FirstSupported.DB');
    except
      on E: EDBParadoxFamilyLockError do Result := True;
    end;
  finally
    Lock.Free;
  end;
end;

procedure TTestCompetingCommit.ObserveSnapshot(Sender: TObject);
const
  Ext: array[0..3] of string = ('.DB', '.PX', '.XG0', '.YG0');
var
  Data: TBytes;
  I: Integer;
begin
  if SnapshotSeen or not ValidationSeen or
    not (Sender is TTestSnapshotFaultInjector) then
    raise Exception.Create('Invalid snapshot-recheck callback.');
  for I := 0 to 3 do
  begin
    Data := LoadTestFileBytes(IncludeTrailingPathDelimiter(
      ExtractFileDir(StagedFile)) + 'FirstSupported' + Ext[I]);
    if (Length(Data) = 0) or (Length(Data) <> StagedSizes[I]) then
      raise Exception.Create('Validated synthetic stage missing or size changed.');
  end;
  SnapshotLockRefused := FamilyLockRefused;
  if not SnapshotLockRefused then
    raise Exception.Create('Publisher family lock was not held.');
  SnapshotSeen := True;
  if FailAtSnapshot then
    raise ETestLockedStageFailure.Create('Injected failure after snapshot recheck.');
end;

procedure TTestCompetingCommit.ObserveJournal(Sender: TObject);
const
  Ext: array[0..3] of string = ('.DB', '.PX', '.XG0', '.YG0');
var
  JournalPath: string;
  Lines: TStringList;
  Data: TBytes;
  I: Integer;
begin
  if JournalSeen or not SnapshotSeen or
    not (Sender is TTestSnapshotFaultInjector) then
    raise Exception.Create('Invalid prepared-journal callback.');
  JournalPath := IncludeTrailingPathDelimiter(Directory) +
    'FirstSupported.DB.dbparadox-journal';
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(IncludeTrailingPathDelimiter(JournalPath) + 'state');
    if (Lines.Count <> 2) or (Lines[0] <> 'STATE=PREPARED') or
      (Pos('CHECKSUM=', Lines[1]) <> 1) then
      raise Exception.Create('Unexpected synthetic journal state.');
    Lines.LoadFromFile(IncludeTrailingPathDelimiter(JournalPath) + 'manifest');
    if (Lines.Count <> 8) or (Lines[0] <> 'DBPARADOX-WAL=1') or
      (Lines[1] <> 'STAGE=' + ExtractFileName(ExtractFileDir(StagedFile))) or
      (Lines[2] <> 'COUNT=4') or (Pos('CHECKSUM=', Lines[7]) <> 1) then
      raise Exception.Create('Unexpected synthetic journal manifest.');
    for I := 0 to 3 do
      if Pos('MEMBER=' + Ext[I] + #9, Lines[I + 3]) <> 1 then
        raise Exception.Create('Unexpected synthetic journal member.');
  finally
    Lines.Free;
  end;
  for I := 0 to 3 do
  begin
    Data := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
      'FirstSupported' + Ext[I]);
    if (Length(Data) <> Length(BeforeAttempt[I])) or
      ((Length(Data) > 0) and
       not CompareMem(@Data[0], @BeforeAttempt[I][0], Length(Data))) then
      raise Exception.Create('Live synthetic family changed before replacement.');
  end;
  JournalLockRefused := FamilyLockRefused;
  if not JournalLockRefused then
    raise Exception.Create('Publisher family lock was not held.');
  JournalSeen := True;
  if FailAtJournal then
    raise ETestLockedStageFailure.Create('Injected failure after journal preparation.');
end;

procedure TTestCompetingCommit.FailAfterFirstReplacement(Sender: TObject);
const
  Ext: array[0..3] of string = ('.DB', '.PX', '.XG0', '.YG0');
var
  Data: TBytes;
  Lines: TStringList;
  I: Integer;
begin
  if ReplacementSeen or not JournalSeen or
    not (Sender is TTestSnapshotFaultInjector) then
    raise Exception.Create('Invalid first-replacement callback.');
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(IncludeTrailingPathDelimiter(Directory) +
      'FirstSupported.DB.dbparadox-journal' + PathDelim + 'state');
    if (Lines.Count <> 2) or (Lines[0] <> 'STATE=PREPARED') then
      raise Exception.Create('Prepared journal not retained during replacement.');
  finally
    Lines.Free;
  end;
  Data := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
    'FirstSupported.DB');
  if (Length(Data) = 0) or (Length(Data) <> Length(StagedImages[0])) or
    not CompareMem(@Data[0], @StagedImages[0][0], Length(Data)) then
    raise Exception.Create('First live member differs from validated stage.');
  if (Length(Data) = Length(BeforeAttempt[0])) and
    CompareMem(@Data[0], @BeforeAttempt[0][0], Length(Data)) then
    raise Exception.Create('First live member did not change.');
  if FileExists(IncludeTrailingPathDelimiter(ExtractFileDir(StagedFile)) +
    'FirstSupported.DB') then
    raise Exception.Create('First staged member was not moved.');
  for I := 1 to 3 do
  begin
    Data := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
      'FirstSupported' + Ext[I]);
    if (Length(Data) <> Length(BeforeAttempt[I])) or
      ((Length(Data) > 0) and
       not CompareMem(@Data[0], @BeforeAttempt[I][0], Length(Data))) then
      raise Exception.Create('Later live member changed before replacement.');
    Data := LoadTestFileBytes(IncludeTrailingPathDelimiter(ExtractFileDir(
      StagedFile)) + 'FirstSupported' + Ext[I]);
    if (Length(Data) = 0) or (Length(Data) <> Length(StagedImages[I])) or
      not CompareMem(@Data[0], @StagedImages[I][0], Length(Data)) then
      raise Exception.Create('Later staged member changed before replacement.');
  end;
  ReplacementLockRefused := FamilyLockRefused;
  if not ReplacementLockRefused then
    raise Exception.Create('Publisher family lock was not held.');
  ReplacementSeen := True;
  raise ETestLockedStageFailure.Create('Injected failure after first replacement.');
end;

constructor TCorruptStageValidator.Create(
  const ADelegate: IDBParadoxFamilyValidator; const ASourceDirectory: string);
begin
  inherited Create;
  FDelegate := ADelegate;
  FSourceDirectory := ExpandFileName(ASourceDirectory);
end;

procedure TCorruptStageValidator.Validate(const AStageDirectory,
  ATableBaseName: string; const AMembers: TDBParadoxFamilyMembers);
var
  Name: string;
  Data: TBytes;
begin
  if ExpandFileName(AStageDirectory) = FSourceDirectory then
    raise Exception.Create('Refusing to corrupt the source family.');
  Name := IncludeTrailingPathDelimiter(AStageDirectory) + ATableBaseName + '.YG0';
  Data := LoadTestFileBytes(Name);
  if Length(Data) <= $806 + 20 + 15 then
    raise Exception.Create('Synthetic YG stage is too short.');
  Data[$806 + 20 + 15] := Data[$806 + 20 + 15] xor 1;
  WriteBytesFile(Name, Data);
  Called := True;
  FDelegate.Validate(AStageDirectory, ATableBaseName, AMembers);
end;

procedure CopyTestFile(const ASource, ADestination: string);
var
  SourceStream, DestinationStream: TFileStream;
begin
  SourceStream := TFileStream.Create(ASource, fmOpenRead or fmShareDenyNone);
  try
    DestinationStream := TFileStream.Create(ADestination, fmCreate);
    try
      DestinationStream.CopyFrom(SourceStream, 0);
    finally
      DestinationStream.Free;
    end;
  finally
    SourceStream.Free;
  end;
end;

procedure OpenTableThroughSQLDB(const ADirectory: string);
var
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
begin
  Connection := TDBParadoxConnection.Create(nil);
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Connection.DatabaseName := ADirectory;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Query.SQL.Text := 'SELECT * FROM Synthetic.DB';
    Query.ReadOnly := True;
    Query.Open;
    try
      while not Query.EOF do
        Query.Next;
    finally
      Query.Close;
    end;
    if Transaction.Active then
      Transaction.Commit;
    Connection.Connected := False;
  finally
    Query.Free;
    Transaction.Free;
    Connection.Free;
  end;
end;

procedure TTestDBParadoxFamilyPublisher.CheckSourceFamily(
  const ADirectory, APrefix: string);
var
  Index: Integer;
begin
  for Index := Low(EightFileMembers) to High(EightFileMembers) do
    CheckEquals(APrefix + EightFileMembers[Index],
      ReadTextFile(IncludeTrailingPathDelimiter(ADirectory) +
        'Synthetic' + EightFileMembers[Index]));
end;

procedure TTestDBParadoxFamilyPublisher.CheckNoStagingDirectories(
  const ADirectory: string);
var
  Search: TSearchRec;
  SearchResult: Integer;
begin
  SearchResult := FindFirst(IncludeTrailingPathDelimiter(ADirectory) +
    '.dbparadox-stage-*', faAnyFile, Search);
  if SearchResult = 0 then
  begin
    FindClose(Search);
    Fail('Publication left a staging directory behind.');
  end;
end;

procedure TTestDBParadoxFamilyPublisher.ExerciseSQLDBCommit(
  const ATableFileName: string; AExpectedMemberCount: Integer);
var
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Snapshot: TDBParadoxFamilySnapshot;
  Indexes: TDBParadoxSecondaryFamilyIndexes;
  RowIndex: Integer;
  ExpectedIDs: array[0..2] of Integer = (2, 3, 4);
  ExpectedGroups: array[0..2] of string = ('Gamma', 'Beta', 'Delta');
  ExpectedSuffixes: array[0..2] of string = ('B', 'A', 'C');
begin
  Connection := TDBParadoxConnection.Create(nil);
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Connection.DatabaseName := ExtractFileDir(ATableFileName);
    Connection.Connected := True;
    Transaction.Database := Connection;
    Transaction.Options := [stoExplicitStart];
    Query.Database := Connection;
    Query.Transaction := Transaction;

    Transaction.StartTransaction;
    Query.SQL.Text :=
      'INSERT INTO Synthetic (ID, GroupKey, Suffix) VALUES (:NewID, :NewGroup, :NewSuffix)';
    Query.ParamByName('NewID').AsInteger := 4;
    Query.ParamByName('NewGroup').AsString := 'Delta';
    Query.ParamByName('NewSuffix').AsString := 'C';
    Query.ExecSQL;
    CheckEquals(1, Query.RowsAffected);

    Query.SQL.Text :=
      'UPDATE Synthetic SET GroupKey = :NewGroup WHERE ID = :TargetID';
    Query.ParamByName('NewGroup').AsString := 'Gamma';
    Query.ParamByName('TargetID').AsInteger := 2;
    Query.ExecSQL;
    CheckEquals(1, Query.RowsAffected);

    Query.SQL.Text := 'DELETE FROM Synthetic WHERE ID = :TargetID';
    Query.ParamByName('TargetID').AsInteger := 1;
    Query.ExecSQL;
    CheckEquals(1, Query.RowsAffected);
    Transaction.Commit;

    Connection.Connected := False;
    Connection.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text :=
      'SELECT ID, GroupKey, Suffix FROM Synthetic ORDER BY ID';
    Query.Open;
    try
      RowIndex := 0;
      while not Query.EOF do
      begin
        CheckTrue(RowIndex < Length(ExpectedIDs),
          'The committed secondary-family table returned too many rows.');
        CheckEquals(ExpectedIDs[RowIndex],
          Query.FieldByName('ID').AsInteger);
        CheckEquals(ExpectedGroups[RowIndex],
          Query.FieldByName('GroupKey').AsString);
        CheckEquals(ExpectedSuffixes[RowIndex],
          Query.FieldByName('Suffix').AsString);
        Inc(RowIndex);
        Query.Next;
      end;
      CheckEquals(Length(ExpectedIDs), RowIndex);
    finally
      Query.Close;
    end;
    Transaction.Rollback;

    Snapshot := TDBParadoxFamilySnapshot.Capture(ATableFileName);
    try
      CheckEquals(AExpectedMemberCount, Snapshot.MemberCount);
      CheckTrue(Snapshot.MatchesCurrentFiles);
      Indexes := Snapshot.CopySecondaryIndexes;
      CheckEquals((AExpectedMemberCount - 2) div 2, Length(Indexes));
      if AExpectedMemberCount = 8 then
        CheckEquals('.X02', Indexes[2].DataExtension);
    finally
      Snapshot.Free;
    end;
    Connection.Connected := False;
  finally
    Query.Free;
    Transaction.Free;
    Connection.Free;
  end;
end;

constructor TTestStageBuilder.Create(const ATableFileName: string);
begin
  inherited Create;
  FTableFileName := ATableFileName;
end;

procedure TTestStageBuilder.BeginBuild(const AStageDirectory,
  ATableBaseName: string;
  const AMembers: TDBParadoxFamilyMembers);
var
  ContendingLock: TDBParadoxFamilyLock;
  LockContentionDetected: Boolean;
begin
  Inc(FBuildCount);
  LockContentionDetected := False;
  ContendingLock := nil;
  try
    try
      ContendingLock := TDBParadoxFamilyLock.Create(FTableFileName);
    except
      on E: EDBParadoxFamilyLockError do
        LockContentionDetected := True;
    end;
    if not LockContentionDetected then
      raise Exception.Create(
        'The publisher did not hold its cooperative family lock.');
  finally
    ContendingLock.Free;
  end;
end;

procedure TTestStageBuilder.BuildMember(const AStageDirectory,
  ATableBaseName, AMember: string);
begin
  WriteTextFile(IncludeTrailingPathDelimiter(AStageDirectory) +
    ATableBaseName + AMember, 'new:' + AMember);
end;

procedure TTestStageBuilder.EndBuild;
begin
end;

procedure TTestStageBuilder.AbortBuild;
begin
end;

procedure TTestValidator.Validate(const AStageDirectory, ATableBaseName: string;
  const AMembers: TDBParadoxFamilyMembers);
var
  Index: Integer;
  FileName: string;
begin
  for Index := 0 to High(AMembers) do
  begin
    FileName := IncludeTrailingPathDelimiter(AStageDirectory) +
      ATableBaseName + AMembers[Index];
    if not FileExists(FileName) or
      (ReadTextFile(FileName) <> 'new:' + AMembers[Index]) then
      raise Exception.CreateFmt('Invalid staged member "%s".', [AMembers[Index]]);
  end;
end;

constructor TTestFaultInjector.Create(AEvent: TDBParadoxPublicationEvent;
  AMemberIndex: Integer);
begin
  inherited Create;
  FEvent := AEvent;
  FMemberIndex := AMemberIndex;
  FHasSecondEvent := False;
end;

constructor TTestFaultInjector.Create(AEvent: TDBParadoxPublicationEvent;
  AMemberIndex: Integer; ASecondEvent: TDBParadoxPublicationEvent;
  ASecondMemberIndex: Integer);
begin
  inherited Create;
  FEvent := AEvent;
  FMemberIndex := AMemberIndex;
  FSecondEvent := ASecondEvent;
  FSecondMemberIndex := ASecondMemberIndex;
  FHasSecondEvent := True;
end;

procedure TTestFaultInjector.Checkpoint(AEvent: TDBParadoxPublicationEvent;
  AMemberIndex: Integer);
begin
  if not FFiredFirst and (AEvent = FEvent) and
    ((FMemberIndex < 0) or (AMemberIndex = FMemberIndex)) then
  begin
    FFiredFirst := True;
    raise Exception.CreateFmt('Injected publication fault at event %d, member %d.',
      [Ord(AEvent), AMemberIndex]);
  end;
  if FHasSecondEvent and not FFiredSecond and (AEvent = FSecondEvent) and
    ((FSecondMemberIndex < 0) or
     (AMemberIndex = FSecondMemberIndex)) then
  begin
    FFiredSecond := True;
    raise Exception.CreateFmt('Injected publication fault at event %d, member %d.',
      [Ord(AEvent), AMemberIndex]);
  end;
end;

constructor TProcessCrashFaultInjector.Create(
  AEvent: TDBParadoxPublicationEvent; AMemberIndex: Integer);
begin
  inherited Create;
  FEvent := AEvent;
  FMemberIndex := AMemberIndex;
end;

procedure TProcessCrashFaultInjector.Checkpoint(
  AEvent: TDBParadoxPublicationEvent; AMemberIndex: Integer);
begin
  if (AEvent = FEvent) and (AMemberIndex = FMemberIndex) then
    Halt(73);
end;

constructor TProcessRecoveryCrashFaultInjector.Create(AMemberIndex: Integer);
begin
  inherited Create;
  FMemberIndex := AMemberIndex;
end;

procedure TProcessRecoveryCrashFaultInjector.Checkpoint(
  AEvent: TDBParadoxRecoveryEvent; AMemberIndex: Integer);
begin
  if (AEvent = dreAfterMember) and (AMemberIndex = FMemberIndex) then
    Halt(79);
end;

procedure RunPublisherCrashChild(const ATableFileName: string;
  AEventValue, AMemberIndex: Integer);
var
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  FaultInjector: IDBParadoxPublicationFaultInjector;
begin
  if (AEventValue < Ord(Low(TDBParadoxPublicationEvent))) or
    (AEventValue > Ord(High(TDBParadoxPublicationEvent))) then
    raise Exception.Create('Invalid child-process crash event.');
  Builder := TTestStageBuilder.Create(ATableFileName);
  Validator := TTestValidator.Create;
  FaultInjector := TProcessCrashFaultInjector.Create(
    TDBParadoxPublicationEvent(AEventValue), AMemberIndex);
  TDBParadoxFamilyPublisher.Publish(ATableFileName, Builder, Validator,
    FaultInjector);
end;

procedure RunRecoveryCrashChild(const ATableFileName: string;
  AMemberIndex: Integer);
var
  FaultInjector: IDBParadoxRecoveryFaultInjector;
begin
  FaultInjector := TProcessRecoveryCrashFaultInjector.Create(AMemberIndex);
  TDBParadoxFamilyJournal.Recover(ATableFileName, FaultInjector);
end;

procedure RunBdePublisherCrashChild(const ATableFileName: string;
  AFamilyIndex, AEventValue, AMemberIndex: Integer);
var
  TemplateDirectory: string;
  DatabaseTemplate, PrimaryTemplate, XgTemplate, YgTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Indexes: TDBParadoxSecondaryFamilyIndexes;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  FaultInjector: IDBParadoxPublicationFaultInjector;
begin
  if (AFamilyIndex < 0) or (AFamilyIndex > 2) then
    raise Exception.Create('Invalid BDE family index.');
  if (AEventValue < Ord(Low(TDBParadoxPublicationEvent))) or
    (AEventValue > Ord(High(TDBParadoxPublicationEvent))) then
    raise Exception.Create('Invalid child-process crash event.');
  case AFamilyIndex of
    0:
      TemplateDirectory := GetEnvironmentVariable(
        'DBPARADOX_PUBLISHER_BDE_TEMPLATE_DIR');
    1:
      TemplateDirectory := GetEnvironmentVariable(
        'DBPARADOX_SECONDARY_PUBLISHER_BDE_TEMPLATE_DIR');
  else
    TemplateDirectory := GetEnvironmentVariable(
      'DBPARADOX_CLASSIC_PUBLISHER_BDE_TEMPLATE_DIR');
  end;
  if TemplateDirectory = '' then
    raise Exception.Create('The BDE template directory is not configured.');

  DatabaseTemplate := LoadTestFileBytes(
    IncludeTrailingPathDelimiter(TemplateDirectory) + 'Synthetic.DB');
  PrimaryTemplate := LoadTestFileBytes(
    IncludeTrailingPathDelimiter(TemplateDirectory) + 'Synthetic.PX');

  if AFamilyIndex = 0 then
  begin
    Fields := MakePrimaryFields;
    SetLength(Rows, 3);
    Rows[0] := ['1', 'Updated'];
    Rows[1] := ['2', 'Old-two'];
    Rows[2] := ['3', 'Added'];
    Builder := TDBParadoxPrimaryFamilyStageBuilder.Create(
      DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows);
    Validator := TDBParadoxPrimaryFamilyValidator.Create(Fields, 0, Rows);
  end
  else
  begin
    SetLength(Fields, 3);
    Fields[0].Name := 'ID';
    Fields[0].TypeCode := $04;
    Fields[0].Length := 4;
    Fields[1].Name := 'GroupKey';
    Fields[1].TypeCode := $01;
    Fields[1].Length := 20;
    Fields[2].Name := 'Suffix';
    Fields[2].TypeCode := $01;
    Fields[2].Length := 8;
    SetLength(Rows, 3);
    Rows[0] := ['1', 'Alpha', 'A'];
    Rows[1] := ['2', 'alpha', 'B'];
    Rows[2] := ['3', 'Beta', 'A'];

    if AFamilyIndex = 1 then
    begin
      XgTemplate := LoadTestFileBytes(
        IncludeTrailingPathDelimiter(TemplateDirectory) + 'Synthetic.XG0');
      YgTemplate := LoadTestFileBytes(
        IncludeTrailingPathDelimiter(TemplateDirectory) + 'Synthetic.YG0');
      SetLength(Indexes, 2);
      Indexes[0].DataExtension := '.XG0';
      Indexes[0].IndexExtension := '.YG0';
      Indexes[0].DataTemplate := XgTemplate;
      Indexes[0].IndexTemplate := YgTemplate;
      Indexes[0].KeyFieldIndexes := [1, 2, 0];
      Indexes[1].DataExtension := '.XG1';
      Indexes[1].IndexExtension := '.YG1';
      Indexes[1].DataTemplate := LoadTestFileBytes(
        IncludeTrailingPathDelimiter(TemplateDirectory) + 'Synthetic.XG1');
      Indexes[1].IndexTemplate := LoadTestFileBytes(
        IncludeTrailingPathDelimiter(TemplateDirectory) + 'Synthetic.YG1');
      Indexes[1].KeyFieldIndexes := [1, 2, 0];
    end
    else
    begin
      SetLength(Indexes, 3);
      Indexes[0].DataExtension := '.XG0';
      Indexes[0].IndexExtension := '.YG0';
      Indexes[0].DataTemplate := LoadTestFileBytes(
        IncludeTrailingPathDelimiter(TemplateDirectory) + 'Synthetic.XG0');
      Indexes[0].IndexTemplate := LoadTestFileBytes(
        IncludeTrailingPathDelimiter(TemplateDirectory) + 'Synthetic.YG0');
      Indexes[0].KeyFieldIndexes := [1, 0];
      Indexes[1].DataExtension := '.XG1';
      Indexes[1].IndexExtension := '.YG1';
      Indexes[1].DataTemplate := LoadTestFileBytes(
        IncludeTrailingPathDelimiter(TemplateDirectory) + 'Synthetic.XG1');
      Indexes[1].IndexTemplate := LoadTestFileBytes(
        IncludeTrailingPathDelimiter(TemplateDirectory) + 'Synthetic.YG1');
      Indexes[1].KeyFieldIndexes := [1, 2, 0];
      Indexes[2].DataExtension := '.X02';
      Indexes[2].IndexExtension := '.Y02';
      Indexes[2].DataTemplate := LoadTestFileBytes(
        IncludeTrailingPathDelimiter(TemplateDirectory) + 'Synthetic.X02');
      Indexes[2].IndexTemplate := LoadTestFileBytes(
        IncludeTrailingPathDelimiter(TemplateDirectory) + 'Synthetic.Y02');
      Indexes[2].KeyFieldIndexes := [1, 0];
    end;
    Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
      DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
    Validator := TDBParadoxSecondaryFamilyValidator.Create(
      DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
  end;

  FaultInjector := TProcessCrashFaultInjector.Create(
    TDBParadoxPublicationEvent(AEventValue), AMemberIndex);
  TDBParadoxFamilyPublisher.Publish(ATableFileName, Builder, Validator,
    FaultInjector);
end;

procedure TTestDBParadoxFamilyPublisher.PublishesAllowlistedEightFileFamily;
var
  Directory: string;
  TableFileName: string;
  LockFileName: string;
  Index: Integer;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  Search: TSearchRec;
  SearchResult: Integer;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  LockFileName := TableFileName + '.dbparadox.lock';
  Builder := TTestStageBuilder.Create(TableFileName);
  Validator := TTestValidator.Create;
  try
    CreateSourceFamily(Directory);
    TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator);
    for Index := Low(EightFileMembers) to High(EightFileMembers) do
      CheckEquals('new:' + EightFileMembers[Index],
        ReadTextFile(IncludeTrailingPathDelimiter(Directory) +
          'Synthetic' + EightFileMembers[Index]));
    CheckTrue(FileExists(LockFileName));
    SearchResult := FindFirst(IncludeTrailingPathDelimiter(Directory) +
      '.dbparadox-stage-*', faAnyFile, Search);
    if SearchResult = 0 then
    begin
      FindClose(Search);
      Fail('Successful publication left a staging directory behind.');
    end;
  finally
    Validator := nil;
    Builder := nil;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  PublishesFamilyWithActualLowercaseExtensionCase;
var
  Directory, TableFileName, Member: string;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  Index: Integer;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.db';
  Builder := TTestStageBuilder.Create(TableFileName);
  Validator := TTestValidator.Create;
  try
    for Index := Low(EightFileMembers) to High(EightFileMembers) do
    begin
      Member := EightFileMembers[Index];
      if SameText(Member, '.DB') then Member := '.db';
      WriteTextFile(IncludeTrailingPathDelimiter(Directory) +
        'Synthetic' + Member, 'old:' + Member);
    end;
    TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator);
    for Index := Low(EightFileMembers) to High(EightFileMembers) do
    begin
      Member := EightFileMembers[Index];
      if SameText(Member, '.DB') then Member := '.db';
      CheckEquals('new:' + Member,
        ReadTextFile(IncludeTrailingPathDelimiter(Directory) +
          'Synthetic' + Member));
    end;
  finally
    Validator := nil;
    Builder := nil;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  PrePublicationFailuresKeepSourceUnchanged;
const
  FailureEvents: array[0..7] of TDBParadoxPublicationEvent = (
    dpeStageDirectoryCreated,
    dpeBeforeImageCopied,
    dpeBeforeStageMember,
    dpeAfterStageMember,
    dpeStageBuilt,
    dpeStageValidated,
    dpeSnapshotRechecked,
    dpeBeforeReplacement);
var
  RootDirectory: string;
  Directory: string;
  TableFileName: string;
  Index: Integer;
  MemberIndex: Integer;
  StageEventIndex: Integer;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  FaultInjector: IDBParadoxPublicationFaultInjector;
  RaisedExpectedError: Boolean;
begin
  RootDirectory := NewScratchDirectory;
  try
    for Index := Low(FailureEvents) to High(FailureEvents) do
    begin
      Directory := IncludeTrailingPathDelimiter(RootDirectory) +
        'Case' + IntToStr(Index);
      if not ForceDirectories(Directory) then
        raise Exception.CreateFmt('Cannot create test directory "%s".',
          [Directory]);
      TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
      Builder := TTestStageBuilder.Create(TableFileName);
      Validator := TTestValidator.Create;
      MemberIndex := -1;
      if FailureEvents[Index] in [dpeBeforeImageCopied,
        dpeBeforeStageMember, dpeAfterStageMember] then
        MemberIndex := 3;
      FaultInjector := TTestFaultInjector.Create(FailureEvents[Index],
        MemberIndex);
      try
        CreateSourceFamily(Directory);
        RaisedExpectedError := False;
        try
          TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator,
            FaultInjector);
        except
          on E: Exception do
            RaisedExpectedError := True;
        end;
        CheckTrue(RaisedExpectedError);
        CheckSourceFamily(Directory, 'old:');
        CheckNoStagingDirectories(Directory);
      finally
        FaultInjector := nil;
        Validator := nil;
        Builder := nil;
      end;
    end;
    for StageEventIndex := 0 to 1 do
      for MemberIndex := Low(EightFileMembers) to High(EightFileMembers) do
      begin
        Directory := IncludeTrailingPathDelimiter(RootDirectory) +
          'Stage' + IntToStr(StageEventIndex) + 'Member' +
          IntToStr(MemberIndex);
        if not ForceDirectories(Directory) then
          raise Exception.CreateFmt('Cannot create test directory "%s".',
            [Directory]);
        TableFileName := IncludeTrailingPathDelimiter(Directory) +
          'Synthetic.DB';
        Builder := TTestStageBuilder.Create(TableFileName);
        Validator := TTestValidator.Create;
        if StageEventIndex = 0 then
          FaultInjector := TTestFaultInjector.Create(dpeBeforeStageMember,
            MemberIndex)
        else
          FaultInjector := TTestFaultInjector.Create(dpeAfterStageMember,
            MemberIndex);
        try
          CreateSourceFamily(Directory);
          RaisedExpectedError := False;
          try
            TDBParadoxFamilyPublisher.Publish(TableFileName, Builder,
              Validator, FaultInjector);
          except
            on E: Exception do
              RaisedExpectedError := True;
          end;
          CheckTrue(RaisedExpectedError);
          CheckSourceFamily(Directory, 'old:');
          CheckNoStagingDirectories(Directory);
        finally
          FaultInjector := nil;
          Validator := nil;
          Builder := nil;
        end;
      end;
  finally
    RemoveDirectoryTree(RootDirectory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  ReplacementFailureRestoresPriorFamily;
var
  RootDirectory: string;
  Directory: string;
  TableFileName: string;
  MemberIndex: Integer;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  FaultInjector: IDBParadoxPublicationFaultInjector;
  RaisedExpectedError: Boolean;
begin
  RootDirectory := NewScratchDirectory;
  try
    for MemberIndex := Low(EightFileMembers) to High(EightFileMembers) do
    begin
      Directory := IncludeTrailingPathDelimiter(RootDirectory) +
        'Case' + IntToStr(MemberIndex);
      if not ForceDirectories(Directory) then
        raise Exception.CreateFmt('Cannot create test directory "%s".',
          [Directory]);
      TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
      Builder := TTestStageBuilder.Create(TableFileName);
      Validator := TTestValidator.Create;
      FaultInjector := TTestFaultInjector.Create(dpeAfterReplacement,
        MemberIndex);
      try
        CreateSourceFamily(Directory);
        RaisedExpectedError := False;
        try
          TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator,
            FaultInjector);
        except
          on E: EDBParadoxPublicationError do
            RaisedExpectedError := True;
        end;
        CheckTrue(RaisedExpectedError);
        CheckSourceFamily(Directory, 'old:');
        CheckNoStagingDirectories(Directory);
      finally
        FaultInjector := nil;
        Validator := nil;
        Builder := nil;
      end;
    end;
  finally
    RemoveDirectoryTree(RootDirectory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  CompensationFailurePreservesRecoveryImages;
var
  RootDirectory: string;
  Directory: string;
  TableFileName: string;
  RecoveryDirectory: string;
  MemberIndex: Integer;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  FaultInjector: IDBParadoxPublicationFaultInjector;
  RaisedExpectedError: Boolean;
begin
  RootDirectory := NewScratchDirectory;
  try
    for MemberIndex := Low(EightFileMembers) to High(EightFileMembers) do
    begin
      Directory := IncludeTrailingPathDelimiter(RootDirectory) +
        'Case' + IntToStr(MemberIndex);
      if not ForceDirectories(Directory) then
        raise Exception.CreateFmt('Cannot create test directory "%s".',
          [Directory]);
      TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
      Builder := TTestStageBuilder.Create(TableFileName);
      Validator := TTestValidator.Create;
      FaultInjector := TTestFaultInjector.Create(dpeAfterReplacement,
        MemberIndex, dpeBeforeCompensation, MemberIndex);
      try
        CreateSourceFamily(Directory);
        RaisedExpectedError := False;
        RecoveryDirectory := '';
        try
          TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator,
            FaultInjector);
        except
          on E: EDBParadoxUncertainPublicationError do
          begin
            RaisedExpectedError := True;
            RecoveryDirectory := E.RecoveryDirectory;
          end;
        end;
        CheckTrue(RaisedExpectedError);
        CheckTrue(DirectoryExists(RecoveryDirectory));
        CheckTrue(FileExists(IncludeTrailingPathDelimiter(RecoveryDirectory) +
          '.before' + PathDelim + IntToStr(MemberIndex) + '.snapshot'));
      finally
        FaultInjector := nil;
        Validator := nil;
        Builder := nil;
      end;
    end;
  finally
    RemoveDirectoryTree(RootDirectory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  PublisherFailsFastWhenFamilyLockIsContended;
var
  Directory: string;
  TableFileName: string;
  Lock: TDBParadoxFamilyLock;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  RaisedExpectedError: Boolean;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  Lock := nil;
  Builder := TTestStageBuilder.Create(TableFileName);
  Validator := TTestValidator.Create;
  try
    CreateSourceFamily(Directory);
    Lock := TDBParadoxFamilyLock.Create(TableFileName);
    RaisedExpectedError := False;
    try
      TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator);
    except
      on E: EDBParadoxFamilyLockError do
        RaisedExpectedError := True;
    end;
    CheckTrue(RaisedExpectedError);
    CheckSourceFamily(Directory, 'old:');
    CheckNoStagingDirectories(Directory);
  finally
    Lock.Free;
    Validator := nil;
    Builder := nil;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.CleanupFailureReportsPublishedState;
var
  Directory: string;
  TableFileName: string;
  StageDirectory: string;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  FaultInjector: IDBParadoxPublicationFaultInjector;
  Lock: TDBParadoxFamilyLock;
  RaisedExpectedError: Boolean;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  Builder := TTestStageBuilder.Create(TableFileName);
  Validator := TTestValidator.Create;
  FaultInjector := TTestFaultInjector.Create(dpeBeforeCleanup, -1);
  Lock := nil;
  try
    CreateSourceFamily(Directory);
    RaisedExpectedError := False;
    StageDirectory := '';
    try
      TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator,
        FaultInjector);
    except
      on E: EDBParadoxPublishedCleanupError do
      begin
        RaisedExpectedError := True;
        StageDirectory := E.StageDirectory;
      end;
    end;
    CheckTrue(RaisedExpectedError);
    CheckTrue(DirectoryExists(StageDirectory));
    CheckSourceFamily(Directory, 'new:');
    Lock := TDBParadoxFamilyLock.Create(TableFileName);
  finally
    Lock.Free;
    FaultInjector := nil;
    Validator := nil;
    Builder := nil;
    if (StageDirectory <> '') and DirectoryExists(StageDirectory) then
      RemoveDirectoryTree(StageDirectory);
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  PreparedJournalRestoresOldFamilyIdempotently;
var
  Directory, TableFileName, StageDirectory, BeforeDirectory: string;
  Members: TDBParadoxFamilyMembers;
  Index: Integer;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  StageDirectory := IncludeTrailingPathDelimiter(Directory) +
    '.dbparadox-stage-Synthetic-recovery';
  BeforeDirectory := IncludeTrailingPathDelimiter(StageDirectory) + '.before';
  SetLength(Members, Length(EightFileMembers));
  try
    CreateSourceFamily(Directory);
    CheckTrue(CreateDir(StageDirectory));
    CheckTrue(CreateDir(BeforeDirectory));
    for Index := Low(EightFileMembers) to High(EightFileMembers) do
    begin
      Members[Index] := EightFileMembers[Index];
      WriteTextFile(IncludeTrailingPathDelimiter(BeforeDirectory) +
        IntToStr(Index) + '.snapshot', 'old:' + EightFileMembers[Index]);
      WriteTextFile(IncludeTrailingPathDelimiter(StageDirectory) +
        'Synthetic' + EightFileMembers[Index], 'new:' + EightFileMembers[Index]);
    end;
    TDBParadoxFamilyJournal.Prepare(TableFileName, StageDirectory,
      'Synthetic', Members);
    WriteTextFile(TableFileName, 'new:.DB');

    TDBParadoxFamilyJournal.RecoverWhileLocked(TableFileName);
    CheckSourceFamily(Directory, 'old:');
    TDBParadoxFamilyJournal.RecoverWhileLocked(TableFileName);
    CheckSourceFamily(Directory, 'old:');
    CheckFalse(DirectoryExists(StageDirectory));
  finally
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  CommittedJournalKeepsNewFamilyIdempotently;
var
  Directory, TableFileName, StageDirectory, BeforeDirectory: string;
  Members: TDBParadoxFamilyMembers;
  Index: Integer;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  StageDirectory := IncludeTrailingPathDelimiter(Directory) +
    '.dbparadox-stage-Synthetic-recovery';
  BeforeDirectory := IncludeTrailingPathDelimiter(StageDirectory) + '.before';
  SetLength(Members, Length(EightFileMembers));
  try
    CreateSourceFamily(Directory);
    CheckTrue(CreateDir(StageDirectory));
    CheckTrue(CreateDir(BeforeDirectory));
    for Index := Low(EightFileMembers) to High(EightFileMembers) do
    begin
      Members[Index] := EightFileMembers[Index];
      WriteTextFile(IncludeTrailingPathDelimiter(BeforeDirectory) +
        IntToStr(Index) + '.snapshot', 'old:' + EightFileMembers[Index]);
      WriteTextFile(IncludeTrailingPathDelimiter(StageDirectory) +
        'Synthetic' + EightFileMembers[Index], 'new:' + EightFileMembers[Index]);
    end;
    TDBParadoxFamilyJournal.Prepare(TableFileName, StageDirectory,
      'Synthetic', Members);
    for Index := Low(EightFileMembers) to High(EightFileMembers) do
      WriteTextFile(IncludeTrailingPathDelimiter(Directory) +
        'Synthetic' + EightFileMembers[Index],
        'new:' + EightFileMembers[Index]);
    TDBParadoxFamilyJournal.MarkCommitted(TableFileName);
    RemoveDirectoryTree(StageDirectory);

    TDBParadoxFamilyJournal.RecoverWhileLocked(TableFileName);
    CheckSourceFamily(Directory, 'new:');
    TDBParadoxFamilyJournal.RecoverWhileLocked(TableFileName);
    CheckSourceFamily(Directory, 'new:');
    CheckFalse(DirectoryExists(StageDirectory));
  finally
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  RemovesUnjournaledPrepublicationStage;
var
  Directory, TableFileName, StageDirectory: string;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  StageDirectory := IncludeTrailingPathDelimiter(Directory) +
    '.dbparadox-stage-Synthetic-orphan';
  try
    CreateSourceFamily(Directory);
    CheckTrue(CreateDir(StageDirectory));
    WriteTextFile(IncludeTrailingPathDelimiter(StageDirectory) + 'partial',
      'incomplete prepublication work');
    TDBParadoxFamilyJournal.Recover(TableFileName);
    CheckSourceFamily(Directory, 'old:');
    CheckFalse(DirectoryExists(StageDirectory));
  finally
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  MissingPreparedStateCleansPrepublicationStage;
var
  Directory, TableFileName, StageDirectory, BeforeDirectory: string;
  JournalDirectory: string;
  Members: TDBParadoxFamilyMembers;
  Index: Integer;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  StageDirectory := IncludeTrailingPathDelimiter(Directory) +
    '.dbparadox-stage-Synthetic-recovery';
  BeforeDirectory := IncludeTrailingPathDelimiter(StageDirectory) + '.before';
  JournalDirectory := TableFileName + '.dbparadox-journal';
  SetLength(Members, Length(EightFileMembers));
  try
    CreateSourceFamily(Directory);
    CheckTrue(CreateDir(StageDirectory));
    CheckTrue(CreateDir(BeforeDirectory));
    for Index := Low(EightFileMembers) to High(EightFileMembers) do
    begin
      Members[Index] := EightFileMembers[Index];
      WriteTextFile(IncludeTrailingPathDelimiter(BeforeDirectory) +
        IntToStr(Index) + '.snapshot', 'old:' + EightFileMembers[Index]);
      WriteTextFile(IncludeTrailingPathDelimiter(StageDirectory) +
        'Synthetic' + EightFileMembers[Index],
        'new:' + EightFileMembers[Index]);
    end;
    TDBParadoxFamilyJournal.Prepare(TableFileName, StageDirectory,
      'Synthetic', Members);
    CheckTrue(DeleteFile(IncludeTrailingPathDelimiter(JournalDirectory) +
      'state'));

    TDBParadoxFamilyJournal.Recover(TableFileName);
    CheckSourceFamily(Directory, 'old:');
    CheckFalse(DirectoryExists(StageDirectory));
    CheckFalse(DirectoryExists(JournalDirectory));
  finally
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  MissingPreparedStateWithChangesFailsClosed;
var
  Directory, TableFileName, StageDirectory, BeforeDirectory: string;
  JournalDirectory: string;
  Members: TDBParadoxFamilyMembers;
  Index: Integer;
  RaisedExpectedError: Boolean;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  StageDirectory := IncludeTrailingPathDelimiter(Directory) +
    '.dbparadox-stage-Synthetic-recovery';
  BeforeDirectory := IncludeTrailingPathDelimiter(StageDirectory) + '.before';
  JournalDirectory := TableFileName + '.dbparadox-journal';
  SetLength(Members, Length(EightFileMembers));
  try
    CreateSourceFamily(Directory);
    CheckTrue(CreateDir(StageDirectory));
    CheckTrue(CreateDir(BeforeDirectory));
    for Index := Low(EightFileMembers) to High(EightFileMembers) do
    begin
      Members[Index] := EightFileMembers[Index];
      WriteTextFile(IncludeTrailingPathDelimiter(BeforeDirectory) +
        IntToStr(Index) + '.snapshot', 'old:' + EightFileMembers[Index]);
      WriteTextFile(IncludeTrailingPathDelimiter(StageDirectory) +
        'Synthetic' + EightFileMembers[Index],
        'new:' + EightFileMembers[Index]);
    end;
    TDBParadoxFamilyJournal.Prepare(TableFileName, StageDirectory,
      'Synthetic', Members);
    CheckTrue(DeleteFile(IncludeTrailingPathDelimiter(JournalDirectory) +
      'state'));
    WriteTextFile(TableFileName, 'new:.DB');

    RaisedExpectedError := False;
    try
      TDBParadoxFamilyJournal.Recover(TableFileName);
    except
      on E: EDBParadoxFamilyJournalError do
        RaisedExpectedError := True;
    end;
    CheckTrue(RaisedExpectedError);
    CheckEquals('new:.DB', ReadTextFile(TableFileName));
    CheckTrue(DirectoryExists(StageDirectory));
    CheckTrue(DirectoryExists(JournalDirectory));
  finally
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  InterruptedRecoveryResumesFromVerifiedImages;
var
  Directory, TableFileName, StageDirectory, BeforeDirectory: string;
  Members: TDBParadoxFamilyMembers;
  Index: Integer;
  RaisedExpectedError: Boolean;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  StageDirectory := IncludeTrailingPathDelimiter(Directory) +
    '.dbparadox-stage-Synthetic-recovery';
  BeforeDirectory := IncludeTrailingPathDelimiter(StageDirectory) + '.before';
  SetLength(Members, Length(EightFileMembers));
  try
    CreateSourceFamily(Directory);
    CheckTrue(CreateDir(StageDirectory));
    CheckTrue(CreateDir(BeforeDirectory));
    for Index := Low(EightFileMembers) to High(EightFileMembers) do
    begin
      Members[Index] := EightFileMembers[Index];
      WriteTextFile(IncludeTrailingPathDelimiter(BeforeDirectory) +
        IntToStr(Index) + '.snapshot', 'old:' + EightFileMembers[Index]);
      WriteTextFile(IncludeTrailingPathDelimiter(StageDirectory) +
        'Synthetic' + EightFileMembers[Index], 'new:' + EightFileMembers[Index]);
      WriteTextFile(IncludeTrailingPathDelimiter(Directory) +
        'Synthetic' + EightFileMembers[Index],
        'new:' + EightFileMembers[Index]);
    end;
    TDBParadoxFamilyJournal.Prepare(TableFileName, StageDirectory,
      'Synthetic', Members);
    WriteTextFile(IncludeTrailingPathDelimiter(BeforeDirectory) +
      '1.snapshot', 'corrupt image');

    RaisedExpectedError := False;
    try
      TDBParadoxFamilyJournal.RecoverWhileLocked(TableFileName);
    except
      on E: EDBParadoxFamilyJournalError do
        RaisedExpectedError := True;
    end;
    CheckTrue(RaisedExpectedError);
    CheckEquals('old:.DB', ReadTextFile(TableFileName));
    CheckEquals('new:.PX',
      ReadTextFile(ChangeFileExt(TableFileName, '.PX')));

    WriteTextFile(IncludeTrailingPathDelimiter(BeforeDirectory) +
      '1.snapshot', 'old:.PX');
    TDBParadoxFamilyJournal.RecoverWhileLocked(TableFileName);
    CheckSourceFamily(Directory, 'old:');
    CheckFalse(DirectoryExists(StageDirectory));
  finally
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.CorruptJournalFailsClosed;
var
  Directory, TableFileName, StageDirectory, BeforeDirectory: string;
  Members: TDBParadoxFamilyMembers;
  Index: Integer;
  ManifestPath, ManifestText: string;
  RaisedExpectedError: Boolean;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  StageDirectory := IncludeTrailingPathDelimiter(Directory) +
    '.dbparadox-stage-Synthetic-recovery';
  BeforeDirectory := IncludeTrailingPathDelimiter(StageDirectory) + '.before';
  SetLength(Members, Length(EightFileMembers));
  try
    CreateSourceFamily(Directory);
    CheckTrue(CreateDir(StageDirectory));
    CheckTrue(CreateDir(BeforeDirectory));
    for Index := Low(EightFileMembers) to High(EightFileMembers) do
    begin
      Members[Index] := EightFileMembers[Index];
      WriteTextFile(IncludeTrailingPathDelimiter(BeforeDirectory) +
        IntToStr(Index) + '.snapshot', 'old:' + EightFileMembers[Index]);
      WriteTextFile(IncludeTrailingPathDelimiter(StageDirectory) +
        'Synthetic' + EightFileMembers[Index], 'new:' + EightFileMembers[Index]);
    end;
    TDBParadoxFamilyJournal.Prepare(TableFileName, StageDirectory,
      'Synthetic', Members);
    ManifestPath := IncludeTrailingPathDelimiter(
      ChangeFileExt(TableFileName, '') + '.DB.dbparadox-journal') + 'manifest';
    ManifestText := ReadTextFile(ManifestPath);
    ManifestText[1] := 'X';
    WriteTextFile(ManifestPath, ManifestText);

    RaisedExpectedError := False;
    try
      TDBParadoxFamilyJournal.RecoverWhileLocked(TableFileName);
    except
      on E: EDBParadoxFamilyJournalError do
        RaisedExpectedError := True;
    end;
    CheckTrue(RaisedExpectedError);
    CheckSourceFamily(Directory, 'old:');
    CheckTrue(DirectoryExists(StageDirectory));

    CheckTrue(DeleteFile(ManifestPath));
    RaisedExpectedError := False;
    try
      TDBParadoxFamilyJournal.RecoverWhileLocked(TableFileName);
    except
      on E: EDBParadoxFamilyJournalError do
        RaisedExpectedError := True;
    end;
    CheckTrue(RaisedExpectedError);
    CheckTrue(DirectoryExists(StageDirectory));
  finally
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  ProcessTerminationRecoversEveryPublishBoundary;
var
  Directory, TableFileName: string;
  Process: TProcess;
  EventValue, MemberIndex, BoundaryIndex: Integer;
  ExpectCommitted: Boolean;
  Events: array[0..9] of TDBParadoxPublicationEvent = (
    dpeJournalPrepared,
    dpeAfterReplacement, dpeAfterReplacement, dpeAfterReplacement,
    dpeAfterReplacement, dpeAfterReplacement, dpeAfterReplacement,
    dpeAfterReplacement, dpeAfterReplacement,
    dpeCommitDecisionPersisted);
  EventMembers: array[0..9] of Integer =
    (-1, 0, 1, 2, 3, 4, 5, 6, 7, -1);
begin
  for BoundaryIndex := Low(Events) to High(Events) do
  begin
    Directory := NewScratchDirectory;
    TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
    try
      CreateSourceFamily(Directory);
      EventValue := Ord(Events[BoundaryIndex]);
      MemberIndex := EventMembers[BoundaryIndex];
      Process := TProcess.Create(nil);
      try
        Process.Executable := ExpandFileName(ParamStr(0));
        Process.Parameters.Add('--dbparadox-crash-writer');
        Process.Parameters.Add(IntToStr(EventValue));
        Process.Parameters.Add(IntToStr(MemberIndex));
        Process.Parameters.Add(TableFileName);
        Process.Options := [poWaitOnExit];
        Process.Execute;
        CheckEquals(73, Process.ExitStatus,
          Format('Child did not terminate at publication event %d/member %d.',
            [EventValue, MemberIndex]));
      finally
        Process.Free;
      end;

      TDBParadoxFamilyJournal.Recover(TableFileName);
      ExpectCommitted := Events[BoundaryIndex] = dpeCommitDecisionPersisted;
      if ExpectCommitted then
        CheckSourceFamily(Directory, 'new:')
      else
        CheckSourceFamily(Directory, 'old:');
      TDBParadoxFamilyJournal.Recover(TableFileName);
      if ExpectCommitted then
        CheckSourceFamily(Directory, 'new:')
      else
        CheckSourceFamily(Directory, 'old:');
      CheckNoStagingDirectories(Directory);
    finally
      RemoveDirectoryTree(Directory);
    end;
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  RecoveryProcessTerminationIsRepeatable;
var
  Directory, TableFileName, StageDirectory, BeforeDirectory: string;
  Members: TDBParadoxFamilyMembers;
  Process: TProcess;
  Index: Integer;
  Scenario, RecoveryStatus: Integer;
  ExpectCommitted: Boolean;
begin
  for Scenario := 0 to 1 do
  begin
    ExpectCommitted := Scenario = 1;
    Directory := NewScratchDirectory;
    TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
    StageDirectory := IncludeTrailingPathDelimiter(Directory) +
      '.dbparadox-stage-Synthetic-recovery';
    BeforeDirectory := IncludeTrailingPathDelimiter(StageDirectory) + '.before';
    SetLength(Members, Length(EightFileMembers));
    try
      CreateSourceFamily(Directory);
      CheckTrue(CreateDir(StageDirectory));
      CheckTrue(CreateDir(BeforeDirectory));
      for Index := Low(EightFileMembers) to High(EightFileMembers) do
      begin
        Members[Index] := EightFileMembers[Index];
        WriteTextFile(IncludeTrailingPathDelimiter(BeforeDirectory) +
          IntToStr(Index) + '.snapshot', 'old:' + EightFileMembers[Index]);
        WriteTextFile(IncludeTrailingPathDelimiter(StageDirectory) +
          'Synthetic' + EightFileMembers[Index],
          'new:' + EightFileMembers[Index]);
      end;
      TDBParadoxFamilyJournal.Prepare(TableFileName, StageDirectory,
        'Synthetic', Members);
      for Index := Low(EightFileMembers) to High(EightFileMembers) do
        WriteTextFile(IncludeTrailingPathDelimiter(Directory) +
          'Synthetic' + EightFileMembers[Index],
          'new:' + EightFileMembers[Index]);
      if ExpectCommitted then
        TDBParadoxFamilyJournal.MarkCommitted(TableFileName);
      if ExpectCommitted then
        WriteTextFile(TableFileName, 'old:.DB');

      Process := TProcess.Create(nil);
      try
        Process.Executable := ExpandFileName(ParamStr(0));
        Process.Parameters.Add('--dbparadox-crash-recovery');
        Process.Parameters.Add('0');
        Process.Parameters.Add(TableFileName);
        Process.Options := [poWaitOnExit];
        Process.Execute;
        RecoveryStatus := Process.ExitStatus;
      finally
        Process.Free;
      end;
      CheckEquals(79, RecoveryStatus,
        'Recovery child did not terminate at the selected member boundary.');

      TDBParadoxFamilyJournal.Recover(TableFileName);
      if ExpectCommitted then
        CheckSourceFamily(Directory, 'new:')
      else
        CheckSourceFamily(Directory, 'old:');
      TDBParadoxFamilyJournal.Recover(TableFileName);
      if ExpectCommitted then
        CheckSourceFamily(Directory, 'new:')
      else
        CheckSourceFamily(Directory, 'old:');
      CheckNoStagingDirectories(Directory);
    finally
      RemoveDirectoryTree(Directory);
    end;
  end;
end;

procedure TTestDBParadoxFamilyPublisher.UnknownSidecarIsRejectedBeforeBuilding;
var
  Directory: string;
  TableFileName: string;
  BuilderObject: TTestStageBuilder;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  RaisedExpectedError: Boolean;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  BuilderObject := TTestStageBuilder.Create(TableFileName);
  Builder := BuilderObject;
  Validator := TTestValidator.Create;
  try
    WriteTextFile(TableFileName, 'old:.DB');
    WriteTextFile(ChangeFileExt(TableFileName, '.PX'), 'old:.PX');
    WriteTextFile(ChangeFileExt(TableFileName, '.FOO'), 'unsupported');
    RaisedExpectedError := False;
    try
      TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator);
    except
      on E: EDBParadoxPublicationError do
        RaisedExpectedError := True;
    end;
    CheckTrue(RaisedExpectedError);
    CheckEquals(0, BuilderObject.BuildCount);
  finally
    Validator := nil;
    Builder := nil;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  PrimaryAdapterRejectsMismatchedMemoMembership;
var
  Builder: IDBParadoxFamilyStageBuilder;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  MemoFile: TBytes;
  Rejected: Boolean;
begin
  SetLength(MemoFile, 1);
  Builder := TDBParadoxPrimaryFamilyStageBuilder.Create(
    nil, nil, Fields, 0, Rows, MemoFile);
  try
    Rejected := False;
    try
      Builder.BeginBuild(GetTempDir(False), 'Synthetic', ['.DB', '.PX']);
    except
      on E: EDBParadoxPublicationError do
        Rejected := Pos('memo', LowerCase(E.Message)) > 0;
    end;
    CheckTrue(Rejected, 'The builder must not omit a configured .MB.');
  finally
    Builder := nil;
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  SecondaryAdapterCharacterizesMixedNumericAlphaKeys;
var
  Directory, DataName, IndexName: string;
  DatabaseTemplate, PrimaryTemplate, Xg, Yg, Actual, Expected,
    MultiXg, MultiYg, PrimaryBytes, Corrupt: TBytes;
  Original: array[0..3] of TBytes;
  MemberNames: array[0..3] of string;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  ActualFields: TDBParadoxFileFields;
  ActualRows: TDBParadoxFileRows;
  Indexes: TDBParadoxSecondaryFamilyIndexes;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  NamesOffset, SortOffset, Mode, Sample, I, Block, Count,
    FirstValue, LastValue, Offset, CaseIndex, MemberIndex: SizeInt;
  RecordSize: Integer;
  Diagnostic: string;
  Refused: Boolean;

  procedure ExercisePublication;
  const
    Extensions: array[0..3] of string = ('.DB', '.PX', '.XG0', '.YG0');
  var
    SeedRows: TDBParadoxTableRows;
    SeedFiles: array[0..3] of TBytes;
    CorruptValidatorObject: TCorruptStageValidator;
    CorruptValidator, SeedValidator: IDBParadoxFamilyValidator;
    FaultObject: TTestFaultInjector;
    Fault: IDBParadoxPublicationFaultInjector;
    EntryNames, ExpectedNames: TStringList;
    Search: TSearchRec;
    Status, J, FaultCase, FaultIndex: Integer;
    LockName, MessageText: string;

    procedure CheckInventory(ExpectLock: Boolean);
    var
      K: Integer;
    begin
      EntryNames := TStringList.Create;
      ExpectedNames := TStringList.Create;
      try
        EntryNames.Sorted := True;
        ExpectedNames.Sorted := True;
        for K := 0 to 3 do
          ExpectedNames.Add('Synthetic' + Extensions[K]);
        if ExpectLock then
          ExpectedNames.Add('Synthetic.DB.dbparadox.lock');
        Status := FindFirst(IncludeTrailingPathDelimiter(Directory) + '*',
          faAnyFile, Search);
        if Status = 0 then
        try
          repeat
            if (Search.Name <> '.') and (Search.Name <> '..') then
              EntryNames.Add(Search.Name);
          until FindNext(Search) <> 0;
        finally
          FindClose(Search);
        end;
        CheckEquals(ExpectedNames.Text, EntryNames.Text);
        if ExpectLock then
          CheckEquals(0, Length(LoadTestFileBytes(LockName)));
      finally
        ExpectedNames.Free;
        EntryNames.Free;
      end;
    end;

    procedure ExerciseSQLDB;
    var
      Connection: TDBParadoxConnection;
      Transaction: TSQLTransaction;
      Query: TSQLQuery;
      Snapshot: TDBParadoxFamilySnapshot;
      BeforeRefusal, Committed: array[0..3] of TBytes;
      CleanRows: TDBParadoxTableRows;
      CleanBuilder: IDBParadoxFamilyStageBuilder;
      CleanValidator: IDBParadoxFamilyValidator;
      TableRows: TDBParadoxFileRows;
      TableFields: TDBParadoxFileFields;
      DbBytes, PxBytes, XgBytes, YgBytes, Key, RecordBytes, Bytes: TBytes;
      K, N, BlockIndex, BlockCount, FirstID, LastID, DataOffset,
        EntryOffset, Size: Integer;
      FirstChar, SecondChar, SuffixChar: Byte;
      RefusalMessage: string;

      function BoundaryKey(AID: Integer): TBytes;
      var
        A, B, S: Byte;
      begin
        A := Ord('a'); B := Ord('b'); S := Ord('x');
        if AID = 83 then
        begin
          A := Ord('c'); B := Ord('d');
        end
        else if AID = 201 then
        begin
          A := Ord('z'); B := Ord('z'); S := Ord('y');
        end;
        if Mode = 1 then
        begin
          Dec(A, 32); Dec(B, 32); Dec(S, 32);
        end;
        Result := [$80,0,0,Byte(AID), A,B,0,0, S,0,
          $80,0,0,Byte(AID)];
      end;


    begin
      Connection := TDBParadoxConnection.Create(nil);
      Transaction := TSQLTransaction.Create(nil);
      Query := TSQLQuery.Create(nil);
      try
        Connection.DatabaseName := Directory;
        Connection.Transaction := Transaction;
        Transaction.Database := Connection;
        Transaction.Options := [stoExplicitStart];
        Query.SQLConnection := Connection;
        Query.SQLTransaction := Transaction;
        for K := 0 to 3 do
          BeforeRefusal[K] := LoadTestFileBytes(MemberNames[K]);
        Transaction.StartTransaction;
        Query.SQL.Text := 'UPDATE Synthetic SET GroupKey = :g WHERE ID = :id';
        Query.ParamByName('g').AsString := 'cd';
        Query.ParamByName('id').AsInteger := 83;
        RefusalMessage := '';
        try
          Query.ExecSQL;
        except
          on E: EDBParadoxUnsupportedFeature do RefusalMessage := E.Message;
        end;
        CheckTrue(Pos('field values that cannot be rebuilt losslessly',
          RefusalMessage) > 0, RefusalMessage);
        Transaction.Rollback;
        Connection.Connected := False;
        CheckInventory(True);
        for K := 0 to 3 do
        begin
          Bytes := LoadTestFileBytes(MemberNames[K]);
          CheckEquals(Length(BeforeRefusal[K]), Length(Bytes));
          CheckTrue(CompareMem(@BeforeRefusal[K][0], @Bytes[0], Length(Bytes)));
        end;

        SetLength(CleanRows, 200);
        for K := 0 to 199 do
          CleanRows[K] := [UnicodeString(IntToStr(200 - K)),
            UnicodeString(IntToStr(200 - K)), 'ab', 'x'];
        CleanBuilder := TDBParadoxSecondaryFamilyStageBuilder.Create(
          DatabaseTemplate, PrimaryTemplate, Fields, 0, CleanRows, Indexes);
        CleanValidator := TDBParadoxSecondaryFamilyValidator.Create(
          DatabaseTemplate, PrimaryTemplate, Fields, 0, CleanRows, Indexes);
        TDBParadoxFamilyPublisher.Publish(MemberNames[0], CleanBuilder,
          CleanValidator);
        CleanValidator := nil;
        CleanBuilder := nil;
        CheckInventory(True);
        Transaction.StartTransaction;
        Query.SQL.Text := 'UPDATE Synthetic SET GroupKey = :g WHERE ID = :id';
        Query.ParamByName('g').AsString := 'cd';
        Query.ParamByName('id').AsInteger := 83;
        Query.ExecSQL;
        CheckEquals(1, Query.RowsAffected);
        Query.SQL.Text := 'DELETE FROM Synthetic WHERE ID = :id';
        Query.ParamByName('id').AsInteger := 1;
        Query.ExecSQL;
        CheckEquals(1, Query.RowsAffected);
        Query.SQL.Text := 'INSERT INTO Synthetic (Reference, GroupKey, Suffix) ' +
          'VALUES (:ref, :g, :s)';
        Query.ParamByName('ref').AsInteger := 201;
        Query.ParamByName('g').AsString := 'zz';
        Query.ParamByName('s').AsString := 'y';
        Query.ExecSQL;
        CheckEquals(1, Query.RowsAffected);
        Query.SQL.Text := 'SELECT ID FROM Synthetic WHERE Reference = :ref';
        Query.ParamByName('ref').AsInteger := 201;
        Query.Open;
        CheckFalse(Query.EOF);
        CheckEquals(201, Query.FieldByName('ID').AsInteger);
        Query.Next;
        CheckTrue(Query.EOF);
        Query.Close;
        Transaction.Commit;
        Connection.Connected := False;

        CheckInventory(True);
        for K := 0 to 3 do
          Committed[K] := LoadTestFileBytes(MemberNames[K]);
        DbBytes := Committed[0]; PxBytes := Committed[1];
        XgBytes := Committed[2]; YgBytes := Committed[3];
        CheckEquals(201, ReadDBParadoxAutoIncrementCounter(DbBytes));
        ReadDBParadoxTable(MemberNames[0], TableFields, TableRows, Size);
        CheckEquals(14, Size);
        CheckEquals(200, Length(TableRows));
        for K := 0 to 199 do
        begin
          N := K + 2;
          FirstChar := Ord('a'); SecondChar := Ord('b'); SuffixChar := Ord('x');
          if N = 83 then
          begin
            FirstChar := Ord('c'); SecondChar := Ord('d');
          end
          else if N = 201 then
          begin
            FirstChar := Ord('z'); SecondChar := Ord('z'); SuffixChar := Ord('y');
          end;
          RecordBytes := [$80,0,0,Byte(N), $80,0,0,Byte(N),
            FirstChar,SecondChar,0,0, SuffixChar,0];
          CheckEquals(14, Length(TableRows[K].Data));
          CheckTrue(CompareMem(@RecordBytes[0], @TableRows[K].Data[0], 14));
          CheckEquals((K div 144) + 1, TableRows[K].BlockNumber);
        end;
        CheckEquals($1000, Length(PxBytes));
        RecordBytes := [$80,0,0,2, $80,1, $80,144, $80,0,
          $80,0,0,146, $80,2, $80,56, $80,0];
        CheckTrue(CompareMem(@RecordBytes[0], @PxBytes[$806], Length(RecordBytes)));
        CheckEquals($2000, Length(XgBytes));
        CheckEquals($1000, Length(YgBytes));
        CheckEquals(3, Integer(XgBytes[$0C]));
        CheckEquals(3, Integer(YgBytes[6]));
        CheckEquals(1, Integer(YgBytes[$20]));
        for BlockIndex := 0 to 2 do
        begin
          BlockCount := 82;
          if BlockIndex = 2 then BlockCount := 36;
          FirstID := BlockIndex * 82 + 2;
          LastID := FirstID + BlockCount - 1;
          DataOffset := $800 + BlockIndex * $800;
          CheckEquals((BlockCount - 1) * 16,
            Integer(XgBytes[DataOffset + 4]) +
            (Integer(XgBytes[DataOffset + 5]) shl 8));
          Key := BoundaryKey(FirstID);
          CheckTrue(CompareMem(@Key[0], @XgBytes[DataOffset + 6], 14));
          EntryOffset := $806 + BlockIndex * 20;
          CheckTrue(CompareMem(@Key[0], @YgBytes[EntryOffset], 14));
          Key := BoundaryKey(LastID);
          CheckTrue(CompareMem(@Key[0],
            @XgBytes[DataOffset + 6 + (BlockCount - 1) * 16], 14));
          CheckEquals($80, Integer(YgBytes[EntryOffset + 14]));
          CheckEquals(BlockIndex + 1, Integer(YgBytes[EntryOffset + 15]));
          CheckEquals($80, Integer(YgBytes[EntryOffset + 16]));
          CheckEquals(BlockCount, Integer(YgBytes[EntryOffset + 17]));
          CheckEquals($80, Integer(YgBytes[EntryOffset + 18]));
          CheckEquals(0, Integer(YgBytes[EntryOffset + 19]));
        end;
        Snapshot := TDBParadoxFamilySnapshot.Capture(MemberNames[0]);
        try
          CheckEquals(4, Snapshot.MemberCount);
          CheckTrue(Snapshot.MatchesCurrentFiles);
        finally
          Snapshot.Free;
        end;
        Connection.Connected := True;
        Transaction.StartTransaction;
        Query.SQL.Text := 'SELECT ID, GroupKey, Suffix FROM Synthetic WHERE ID = :id';
        Query.ParamByName('id').AsInteger := 83;
        Query.Open;
        CheckFalse(Query.EOF);
        CheckEquals('cd', Query.FieldByName('GroupKey').AsString);
        Query.Next;
        CheckTrue(Query.EOF);
        Query.Close;
        Query.ParamByName('id').AsInteger := 201;
        Query.Open;
        CheckFalse(Query.EOF);
        CheckEquals('zz', Query.FieldByName('GroupKey').AsString);
        CheckEquals('y', Query.FieldByName('Suffix').AsString);
        Query.Next;
        CheckTrue(Query.EOF);
        Query.Close;
        Query.ParamByName('id').AsInteger := 1;
        Query.Open;
        CheckTrue(Query.EOF);
        Query.Close;
        Query.SQL.Text := 'UPDATE Synthetic SET GroupKey = :g WHERE ID = :id';
        Query.ParamByName('g').AsString := 'no';
        Query.ParamByName('id').AsInteger := 84;
        Query.ExecSQL;
        CheckEquals(1, Query.RowsAffected);
        Query.SQL.Text := 'INSERT INTO Synthetic (Reference, GroupKey, Suffix) ' +
          'VALUES (:ref, :g, :s)';
        Query.ParamByName('ref').AsInteger := 202;
        Query.ParamByName('g').AsString := 'qq';
        Query.ParamByName('s').AsString := 'z';
        Query.ExecSQL;
        CheckEquals(1, Query.RowsAffected);
        Query.SQL.Text := 'SELECT ID FROM Synthetic WHERE Reference = :ref';
        Query.ParamByName('ref').AsInteger := 202;
        Query.Open;
        CheckFalse(Query.EOF);
        CheckEquals(202, Query.FieldByName('ID').AsInteger);
        Query.Close;
        Transaction.Rollback;
        Connection.Connected := False;
        Connection.Connected := True;
        Transaction.StartTransaction;
        Query.SQL.Text := 'SELECT ID, GroupKey FROM Synthetic WHERE ID = :id';
        Query.ParamByName('id').AsInteger := 84;
        Query.Open;
        CheckFalse(Query.EOF);
        CheckEquals('ab', Query.FieldByName('GroupKey').AsString);
        Query.Next;
        CheckTrue(Query.EOF);
        Query.Close;
        Query.ParamByName('id').AsInteger := 202;
        Query.Open;
        CheckTrue(Query.EOF);
        Query.Close;
        Transaction.Rollback;
        Connection.Connected := False;
        CheckInventory(True);
        for K := 0 to 3 do
        begin
          Bytes := LoadTestFileBytes(MemberNames[K]);
          CheckEquals(Length(Committed[K]), Length(Bytes));
          CheckTrue(CompareMem(@Committed[K][0], @Bytes[0], Length(Bytes)));
        end;
      finally
        Query.Free;
        Transaction.Free;
        Connection.Free;
      end;
    end;

    procedure ExerciseSharedPrefix;
    var
      Connection: TDBParadoxConnection;
      Transaction: TSQLTransaction;
      Query: TSQLQuery;
      PrefixRows: TDBParadoxTableRows;
      PrefixBuilder: IDBParadoxFamilyStageBuilder;
      PrefixValidator: IDBParadoxFamilyValidator;
      Saved: array[0..3] of TBytes;
      IDs: array[0..199] of Integer;
      IDCount, K, N, BlockIndex, BlockCount, Offset, EntryOffset,
        TableSize: Integer;
      DbFields: TDBParadoxFileFields;
      DbRows: TDBParadoxFileRows;
      PxBytes, XgBytes, YgBytes, RecordBytes, Key, Bytes: TBytes;

      function GroupForID(AID: Integer; AfterUpdate: Boolean): AnsiString;
      begin
        if AfterUpdate and (AID = 1) then Exit('AB');
        case AID mod 4 of
          0: Result := 'AB';
          1: Result := 'ab';
          2: Result := 'Ab';
        else
          Result := 'aB';
        end;
      end;

      function SuffixForID(AID: Integer): AnsiString;
      begin
        if AID = 201 then Exit('y');
        if (AID mod 8) in [1, 2, 3, 4] then Result := 'x'
        else Result := 'y';
      end;

      procedure AddID(AID: Integer);
      begin
        CheckTrue(IDCount < Length(IDs));
        IDs[IDCount] := AID;
        Inc(IDCount);
      end;

      procedure AddSequence(First, Last: Integer);
      var
        Value: Integer;
      begin
        Value := First;
        while Value <= Last do
        begin
          AddID(Value);
          Inc(Value, 8);
        end;
      end;

      function ExpectedKey(AID: Integer): TBytes;
      var
        G, S: AnsiString;
      begin
        G := GroupForID(AID, True);
        S := SuffixForID(AID);
        if Mode = 1 then
        begin
          G := UpperCase(G);
          S := UpperCase(S);
        end;
        Result := [$80,0,0,7, Ord(G[1]),Ord(G[2]),0,0, Ord(S[1]),0,
          $80,0,0,Byte(AID)];
      end;

      procedure ExerciseNonAsciiSQLDB;
      var
        Connection: TDBParadoxConnection;
        Transaction: TSQLTransaction;
        Query: TSQLQuery;
        TestRows: TDBParadoxTableRows;
        TestBuilder: IDBParadoxFamilyStageBuilder;
        TestValidator: IDBParadoxFamilyValidator;
        Saved: array[0..3] of TBytes;
        Bytes: TBytes;
        TableFields: TDBParadoxFileFields;
        TableRows: TDBParadoxFileRows;
        Size, PrimaryCount, K, Attempt: Integer;
        NameOffset: SizeInt;
        TableSort, ErrorText: string;
      begin
        NameOffset := $78 + 4 * 6 + 4 + 261;
        Inc(NameOffset, Length('ID') + 1 + Length('Reference') + 1 +
          Length('GroupKey') + 1 + Length('Suffix') + 1 + 4 * SizeOf(Word));
        WriteAscii(DatabaseTemplate, NameOffset, 'ANSIINTL');
        TestRows := [['1', '1', 'ab', 'x'], ['2', '2', 'cd', 'y'],
          ['3', '3', 'ef', 'x']];
        TestBuilder := TDBParadoxSecondaryFamilyStageBuilder.Create(
          DatabaseTemplate, PrimaryTemplate, Fields, 0, TestRows, Indexes);
        TestValidator := TDBParadoxSecondaryFamilyValidator.Create(
          DatabaseTemplate, PrimaryTemplate, Fields, 0, TestRows, Indexes);
        TDBParadoxFamilyPublisher.Publish(MemberNames[0], TestBuilder, TestValidator);
        TestBuilder := nil;
        TestValidator := nil;
        CheckInventory(True);
        ReadDBParadoxTable(MemberNames[0], TableFields, TableRows, Size,
          PrimaryCount, TableSort);
        CheckEquals('ANSIINTL', TableSort);

        Connection := TDBParadoxConnection.Create(nil);
        Transaction := TSQLTransaction.Create(nil);
        Query := TSQLQuery.Create(nil);
        try
          Connection.DatabaseName := Directory;
          Connection.Transaction := Transaction;
          Transaction.Database := Connection;
          Transaction.Options := [stoExplicitStart];
          Query.SQLConnection := Connection;
          Query.SQLTransaction := Transaction;
          Transaction.StartTransaction;
          Query.SQL.Text := 'UPDATE Synthetic SET GroupKey = :g WHERE ID = :id';
          Query.ParamByName('g').AsString := 'ok';
          Query.ParamByName('id').AsInteger := 2;
          Query.ExecSQL;
          CheckEquals(1, Query.RowsAffected);
          Transaction.Commit;
          Connection.Connected := False;
          CheckInventory(True);
          for K := 0 to 3 do
            Saved[K] := LoadTestFileBytes(MemberNames[K]);
          for Attempt := 0 to 1 do
          begin
            Connection.Connected := True;
            Transaction.StartTransaction;
            Query.SQL.Text := 'UPDATE Synthetic SET GroupKey = :g WHERE ID = :id';
            Query.ParamByName('g').AsString := 'zz';
            Query.ParamByName('id').AsInteger := 3;
            Query.ExecSQL;
            CheckEquals(1, Query.RowsAffected);
            if Attempt = 0 then
            begin
              Query.SQL.Text := 'UPDATE Synthetic SET GroupKey = :g WHERE ID = :id';
              Query.ParamByName('id').AsInteger := 1;
            end
            else
            begin
              Query.SQL.Text := 'INSERT INTO Synthetic (Reference, GroupKey, Suffix) ' +
                'VALUES (:ref, :g, :s)';
              Query.ParamByName('ref').AsInteger := 4;
              Query.ParamByName('s').AsString := 'x';
            end;
            Query.ParamByName('g').AsUnicodeString := WideChar($00E4);
            ErrorText := '';
            try
              Query.ExecSQL;
            except
              on E: EDBParadoxDMLValidationError do ErrorText := E.Message;
            end;
            CheckTrue(Pos('not verified for the table code page', ErrorText) > 0,
              ErrorText);
            Transaction.Rollback;
            Connection.Connected := False;
            CheckInventory(True);
            for K := 0 to 3 do
            begin
              Bytes := LoadTestFileBytes(MemberNames[K]);
              CheckEquals(Length(Saved[K]), Length(Bytes));
              CheckTrue(CompareMem(@Saved[K][0], @Bytes[0], Length(Bytes)));
            end;
            Connection.Connected := True;
            Transaction.StartTransaction;
            Query.SQL.Text := 'SELECT ID, GroupKey FROM Synthetic WHERE ID = :id';
            for K := 1 to 4 do
            begin
              Query.ParamByName('id').AsInteger := K;
              Query.Open;
              if K = 4 then CheckTrue(Query.EOF)
              else
              begin
                CheckFalse(Query.EOF);
                case K of
                  1: CheckEquals('ab', Query.FieldByName('GroupKey').AsString);
                  2: CheckEquals('ok', Query.FieldByName('GroupKey').AsString);
                  3: CheckEquals('ef', Query.FieldByName('GroupKey').AsString);
                end;
                Query.Next;
                CheckTrue(Query.EOF);
              end;
              Query.Close;
            end;
            Transaction.Rollback;
            Connection.Connected := False;
            CheckInventory(True);
            for K := 0 to 3 do
            begin
              Bytes := LoadTestFileBytes(MemberNames[K]);
              CheckEquals(Length(Saved[K]), Length(Bytes));
              CheckTrue(CompareMem(@Saved[K][0], @Bytes[0], Length(Bytes)));
            end;
          end;
        finally
          Query.Free;
          Transaction.Free;
          Connection.Free;
          NameOffset := $78 + 4 * 6 + 4 + 261 +
            Length('ID') + 1 + Length('Reference') + 1 +
            Length('GroupKey') + 1 + Length('Suffix') + 1 + 4 * SizeOf(Word);
          FillChar(DatabaseTemplate[NameOffset], Length('ANSIINTL') + 1, 0);
        end;
      end;

      procedure ExerciseExistingNonAsciiSQLDB;
      var
        Connection: TDBParadoxConnection;
        Transaction: TSQLTransaction;
        Query: TSQLQuery;
        TestRows: TDBParadoxTableRows;
        TestBuilder: IDBParadoxFamilyStageBuilder;
        TestValidator: IDBParadoxFamilyValidator;
        Saved: array[0..3] of TBytes;
        Bytes, Key, ExpectedRow: TBytes;
        TableFields: TDBParadoxFileFields;
        TableRows: TDBParadoxFileRows;
        EncodingCase, K, Size, PrimaryCount: Integer;
        NameOffset: SizeInt;
        TableSort, ErrorText, ExpectedSort: string;
        RawByte: Byte;
      begin
        for EncodingCase := 0 to 1 do
        begin
          NameOffset := $78 + 4 * 6 + 4 + 261 +
            Length('ID') + 1 + Length('Reference') + 1 +
            Length('GroupKey') + 1 + Length('Suffix') + 1 + 4 * SizeOf(Word);
          if EncodingCase = 0 then ExpectedSort := 'ANSIINTL'
          else ExpectedSort := 'intl850';
          WriteAscii(DatabaseTemplate, NameOffset, AnsiString(ExpectedSort));
          TestRows := [['1', '1', WideChar($00E4), 'x'],
            ['2', '2', 'cd', 'y'], ['3', '3', 'ef', 'x']];
          if EncodingCase = 0 then RawByte := $E4
          else
          begin
            RawByte := $84;
            // The builder encodes CP1252; U+201E supplies CP850's $84 byte.
            TestRows[0][2] := WideChar($201E);
          end;
          TestBuilder := TDBParadoxSecondaryFamilyStageBuilder.Create(
            DatabaseTemplate, PrimaryTemplate, Fields, 0, TestRows, Indexes);
          TestValidator := TDBParadoxSecondaryFamilyValidator.Create(
            DatabaseTemplate, PrimaryTemplate, Fields, 0, TestRows, Indexes);
          TDBParadoxFamilyPublisher.Publish(MemberNames[0], TestBuilder,
            TestValidator);
          TestBuilder := nil;
          TestValidator := nil;
          CheckInventory(True);
          for K := 0 to 3 do
            Saved[K] := LoadTestFileBytes(MemberNames[K]);
          ReadDBParadoxTable(MemberNames[0], TableFields, TableRows, Size,
            PrimaryCount, TableSort);
          CheckEquals(ExpectedSort, TableSort);
          CheckEquals(3, Length(TableRows));
          ExpectedRow := [$80,0,0,1, $80,0,0,1, RawByte,0,0,0, Ord('x'),0];
          CheckEquals(14, Length(TableRows[0].Data));
          CheckTrue(CompareMem(@ExpectedRow[0], @TableRows[0].Data[0], 14));
          Bytes := LoadTestFileBytes(MemberNames[2]);
          CheckEquals($1000, Length(Bytes));
          Key := [$80,0,0,1, RawByte,0,0,0, Ord('x'),0, $80,0,0,1];
          CheckTrue(CompareMem(@Key[0], @Bytes[$806], Length(Key)));

          Connection := TDBParadoxConnection.Create(nil);
          Transaction := TSQLTransaction.Create(nil);
          Query := TSQLQuery.Create(nil);
          try
            Connection.DatabaseName := Directory;
            Connection.Transaction := Transaction;
            Transaction.Database := Connection;
            Transaction.Options := [stoExplicitStart];
            Query.SQLConnection := Connection;
            Query.SQLTransaction := Transaction;
            Transaction.StartTransaction;
            Query.SQL.Text := 'SELECT ID, GroupKey FROM Synthetic WHERE ID = :id';
            Query.ParamByName('id').AsInteger := 1;
            Query.Open;
            CheckFalse(Query.EOF);
            CheckTrue(Query.FieldByName('GroupKey').AsUnicodeString = WideChar($00E4));
            Query.Next;
            CheckTrue(Query.EOF);
            Query.Close;
            Transaction.Rollback;
            Connection.Connected := False;

            Transaction.StartTransaction;
            Query.SQL.Text := 'UPDATE Synthetic SET Suffix = :s WHERE ID = :id';
            Query.ParamByName('s').AsString := 'z';
            Query.ParamByName('id').AsInteger := 2;
            ErrorText := '';
            try
              Query.ExecSQL;
            except
              on E: EDBParadoxUnsupportedFeature do ErrorText := E.Message;
            end;
            if EncodingCase = 1 then
            begin
              CheckTrue(Pos('field values that cannot be rebuilt losslessly',
                ErrorText) > 0, ErrorText);
              Transaction.Rollback;
            end
            else
            begin
              CheckEquals('', ErrorText);
              CheckEquals(1, Query.RowsAffected);
              Transaction.Commit;
            end;
            Connection.Connected := False;
            CheckInventory(True);
            if EncodingCase = 1 then
              for K := 0 to 3 do
              begin
                Bytes := LoadTestFileBytes(MemberNames[K]);
                CheckEquals(Length(Saved[K]), Length(Bytes));
                CheckTrue(CompareMem(@Saved[K][0], @Bytes[0], Length(Bytes)));
              end
            else
            begin
              ReadDBParadoxTable(MemberNames[0], TableFields, TableRows, Size,
                PrimaryCount, TableSort);
              CheckEquals('ANSIINTL', TableSort);
              CheckEquals(3, Length(TableRows));
              for K := 0 to 2 do
                CheckEquals(14, Length(TableRows[K].Data));
              ExpectedRow := [$80,0,0,1, $80,0,0,1, $E4,0,0,0, Ord('x'),0];
              CheckTrue(CompareMem(@ExpectedRow[0], @TableRows[0].Data[0], 14));
              ExpectedRow := [$80,0,0,2, $80,0,0,2,
                Ord('c'),Ord('d'),0,0, Ord('z'),0];
              CheckTrue(CompareMem(@ExpectedRow[0], @TableRows[1].Data[0], 14));
              ExpectedRow := [$80,0,0,3, $80,0,0,3,
                Ord('e'),Ord('f'),0,0, Ord('x'),0];
              CheckTrue(CompareMem(@ExpectedRow[0], @TableRows[2].Data[0], 14));
              Bytes := LoadTestFileBytes(MemberNames[1]);
              CheckEquals($1000, Length(Bytes));
              Key := [$80,0,0,1, $80,1, $80,3, $80,0];
              CheckTrue(CompareMem(@Key[0], @Bytes[$806], Length(Key)));
              Bytes := LoadTestFileBytes(MemberNames[2]);
              CheckEquals($1000, Length(Bytes));
              Key := [$80,0,0,1, $E4,0,0,0, Ord('x'),0, $80,0,0,1, $80,1,
                $80,0,0,2, Ord('c'),Ord('d'),0,0, Ord('z'),0, $80,0,0,2, $80,1,
                $80,0,0,3, Ord('e'),Ord('f'),0,0, Ord('x'),0, $80,0,0,3, $80,1];
              CheckTrue(CompareMem(@Key[0], @Bytes[$806], Length(Key)));
              Bytes := LoadTestFileBytes(MemberNames[3]);
              CheckEquals($1000, Length(Bytes));
              Key := [$80,0,0,1, $E4,0,0,0, Ord('x'),0, $80,0,0,1,
                $80,1, $80,3, $80,0];
              CheckTrue(CompareMem(@Key[0], @Bytes[$806], Length(Key)));
              for K := 0 to 3 do
                Saved[K] := LoadTestFileBytes(MemberNames[K]);
            end;

            Connection.Connected := True;
            Transaction.StartTransaction;
            Query.SQL.Text := 'SELECT ID, GroupKey, Suffix FROM Synthetic WHERE ID = :id';
            Query.ParamByName('id').AsInteger := 1;
            Query.Open;
            CheckFalse(Query.EOF);
            CheckTrue(Query.FieldByName('GroupKey').AsUnicodeString = WideChar($00E4));
            Query.Close;
            Query.ParamByName('id').AsInteger := 2;
            Query.Open;
            CheckFalse(Query.EOF);
            if EncodingCase = 0 then
              CheckEquals('z', Query.FieldByName('Suffix').AsString)
            else
              CheckEquals('y', Query.FieldByName('Suffix').AsString);
            Query.Close;
            if EncodingCase = 0 then
            begin
              Query.SQL.Text := 'UPDATE Synthetic SET Suffix = :s WHERE ID = :id';
              Query.ParamByName('s').AsString := 'q';
              Query.ParamByName('id').AsInteger := 2;
              Query.ExecSQL;
              CheckEquals(1, Query.RowsAffected);
            end;
            Transaction.Rollback;
            Connection.Connected := False;
            CheckInventory(True);
            for K := 0 to 3 do
            begin
              Bytes := LoadTestFileBytes(MemberNames[K]);
              CheckEquals(Length(Saved[K]), Length(Bytes));
              CheckTrue(CompareMem(@Saved[K][0], @Bytes[0], Length(Bytes)));
            end;
            Connection.Connected := True;
            Transaction.StartTransaction;
            Query.SQL.Text := 'SELECT Suffix FROM Synthetic WHERE ID = :id';
            Query.ParamByName('id').AsInteger := 2;
            Query.Open;
            CheckFalse(Query.EOF);
            if EncodingCase = 0 then
              CheckEquals('z', Query.FieldByName('Suffix').AsString)
            else
              CheckEquals('y', Query.FieldByName('Suffix').AsString);
            Query.Close;
            Transaction.Rollback;
            Connection.Connected := False;
            CheckInventory(True);
            for K := 0 to 3 do
            begin
              Bytes := LoadTestFileBytes(MemberNames[K]);
              CheckEquals(Length(Saved[K]), Length(Bytes));
              CheckTrue(CompareMem(@Saved[K][0], @Bytes[0], Length(Bytes)));
            end;
          finally
            Query.Free;
            Transaction.Free;
            Connection.Free;
            TestValidator := nil;
            NameOffset := $78 + 4 * 6 + 4 + 261 +
              Length('ID') + 1 + Length('Reference') + 1 +
              Length('GroupKey') + 1 + Length('Suffix') + 1 + 4 * SizeOf(Word);
            FillChar(DatabaseTemplate[NameOffset], Length('ANSIINTL') + 1, 0);
          end;
        end;
      end;

      procedure ExerciseExistingNonAsciiMultiblock;
      var
        Connection: TDBParadoxConnection;
        Transaction: TSQLTransaction;
        Query: TSQLQuery;
        TestRows: TDBParadoxTableRows;
        TestBuilder: IDBParadoxFamilyStageBuilder;
        TestValidator: IDBParadoxFamilyValidator;
        Saved: array[0..3] of TBytes;
        Bytes: TBytes;
        EncodingCase, K: Integer;
        NameOffset: SizeInt;
        ErrorText, ExpectedSort: string;
        RawByte: Byte;

        procedure CheckFamily(Updated: Boolean);
        var
          TableFields: TDBParadoxFileFields;
          TableRows: TDBParadoxFileRows;
          Px, Xg, Yg, Key, Row: TBytes;
          Size, PrimaryCount, N, BlockIndex, BlockCount, Offset, Entry: Integer;
          G1, G2, S: Byte;
          SortOrder: string;

          procedure KeyParts(ID: Integer);
          begin
            G1 := Ord('a'); G2 := Ord('b'); S := Ord('x');
            if ID = 199 then
            begin
              G1 := RawByte;
              G2 := 0;
            end;
            if Updated and (ID = 1) then S := Ord('z');
          end;

          function MakeKey(ID: Integer): TBytes;
          begin
            KeyParts(ID);
            Result := [$80,0,0,Byte(ID), G1,G2,0,0, S,0,
              $80,0,0,Byte(ID)];
          end;

        begin
          CheckInventory(True);
          ReadDBParadoxTable(MemberNames[0], TableFields, TableRows, Size,
            PrimaryCount, SortOrder);
          CheckEquals(ExpectedSort, SortOrder);
          CheckEquals(14, Size);
          CheckEquals(200, Length(TableRows));
          for N := 1 to 200 do
          begin
            KeyParts(N);
            Row := [$80,0,0,Byte(N), $80,0,0,Byte(N), G1,G2,0,0, S,0];
            CheckEquals(14, Length(TableRows[N - 1].Data));
            CheckTrue(CompareMem(@Row[0], @TableRows[N - 1].Data[0], 14));
            CheckEquals(((N - 1) div 144) + 1, TableRows[N - 1].BlockNumber);
          end;
          Px := LoadTestFileBytes(MemberNames[1]);
          CheckEquals($1000, Length(Px));
          Key := [$80,0,0,1, $80,1, $80,144, $80,0,
            $80,0,0,145, $80,2, $80,56, $80,0];
          CheckTrue(CompareMem(@Key[0], @Px[$806], Length(Key)));
          Xg := LoadTestFileBytes(MemberNames[2]);
          Yg := LoadTestFileBytes(MemberNames[3]);
          CheckEquals($2000, Length(Xg));
          CheckEquals($1000, Length(Yg));
          CheckEquals(3, Integer(Xg[$0C]));
          CheckEquals(3, Integer(Yg[6]));
          CheckEquals(1, Integer(Yg[$20]));
          for BlockIndex := 0 to 2 do
          begin
            BlockCount := 82;
            if BlockIndex = 2 then BlockCount := 36;
            Offset := $800 + BlockIndex * $800;
            CheckEquals((BlockCount - 1) * 16,
              Integer(Xg[Offset + 4]) + (Integer(Xg[Offset + 5]) shl 8));
            for N := 0 to BlockCount - 1 do
            begin
              Entry := BlockIndex * 82 + N + 1;
              Key := MakeKey(Entry);
              CheckTrue(CompareMem(@Key[0], @Xg[Offset + 6 + N * 16], 14));
              CheckEquals($80, Integer(Xg[Offset + 20 + N * 16]));
              CheckEquals(((Entry - 1) div 144) + 1,
                Integer(Xg[Offset + 21 + N * 16]));
            end;
            Key := MakeKey(BlockIndex * 82 + 1);
            Offset := $806 + BlockIndex * 20;
            CheckTrue(CompareMem(@Key[0], @Yg[Offset], 14));
            CheckEquals($80, Integer(Yg[Offset + 14]));
            CheckEquals(BlockIndex + 1, Integer(Yg[Offset + 15]));
            CheckEquals($80, Integer(Yg[Offset + 16]));
            CheckEquals(BlockCount, Integer(Yg[Offset + 17]));
            CheckEquals($80, Integer(Yg[Offset + 18]));
            CheckEquals(0, Integer(Yg[Offset + 19]));
          end;
        end;

        procedure CheckSaved;
        var
          J: Integer;
        begin
          CheckInventory(True);
          for J := 0 to 3 do
          begin
            Bytes := LoadTestFileBytes(MemberNames[J]);
            CheckEquals(Length(Saved[J]), Length(Bytes));
            CheckTrue(CompareMem(@Saved[J][0], @Bytes[0], Length(Bytes)));
          end;
        end;

      begin
        for EncodingCase := 0 to 1 do
        begin
          NameOffset := $78 + 4 * 6 + 4 + 261 +
            Length('ID') + 1 + Length('Reference') + 1 +
            Length('GroupKey') + 1 + Length('Suffix') + 1 + 4 * SizeOf(Word);
          if EncodingCase = 0 then
          begin
            ExpectedSort := 'ANSIINTL';
            RawByte := $E4;
          end
          else
          begin
            ExpectedSort := 'intl850';
            RawByte := $84;
          end;
          WriteAscii(DatabaseTemplate, NameOffset, AnsiString(ExpectedSort));
          SetLength(TestRows, 200);
          for K := 0 to 199 do
            TestRows[K] := [UnicodeString(IntToStr(200 - K)),
              UnicodeString(IntToStr(200 - K)), 'ab', 'x'];
          if EncodingCase = 0 then TestRows[1][2] := WideChar($00E4)
          else TestRows[1][2] := WideChar($201E);
          TestBuilder := TDBParadoxSecondaryFamilyStageBuilder.Create(
            DatabaseTemplate, PrimaryTemplate, Fields, 0, TestRows, Indexes);
          TestValidator := TDBParadoxSecondaryFamilyValidator.Create(
            DatabaseTemplate, PrimaryTemplate, Fields, 0, TestRows, Indexes);
          TDBParadoxFamilyPublisher.Publish(MemberNames[0], TestBuilder, TestValidator);
          TestBuilder := nil;
          TestValidator := nil;
          CheckFamily(False);
          for K := 0 to 3 do
            Saved[K] := LoadTestFileBytes(MemberNames[K]);
          Connection := TDBParadoxConnection.Create(nil);
          Transaction := TSQLTransaction.Create(nil);
          Query := TSQLQuery.Create(nil);
          try
            Connection.DatabaseName := Directory;
            Connection.Transaction := Transaction;
            Transaction.Database := Connection;
            Transaction.Options := [stoExplicitStart];
            Query.SQLConnection := Connection;
            Query.SQLTransaction := Transaction;
            Transaction.StartTransaction;
            Query.SQL.Text := 'SELECT ID, GroupKey FROM Synthetic WHERE ID = :id';
            Query.ParamByName('id').AsInteger := 199;
            Query.Open;
            CheckFalse(Query.EOF);
            CheckTrue(Query.FieldByName('GroupKey').AsUnicodeString = WideChar($00E4));
            Query.Next;
            CheckTrue(Query.EOF);
            Query.Close;
            Transaction.Rollback;
            Connection.Connected := False;
            CheckSaved;

            Transaction.StartTransaction;
            Query.SQL.Text := 'UPDATE Synthetic SET Suffix = :s WHERE ID = :id';
            Query.ParamByName('s').AsString := 'z';
            Query.ParamByName('id').AsInteger := 1;
            ErrorText := '';
            try
              Query.ExecSQL;
            except
              on E: EDBParadoxUnsupportedFeature do ErrorText := E.Message;
            end;
            if EncodingCase = 1 then
            begin
              CheckTrue(Pos('field values that cannot be rebuilt losslessly',
                ErrorText) > 0, ErrorText);
              Transaction.Rollback;
            end
            else
            begin
              CheckEquals('', ErrorText);
              CheckEquals(1, Query.RowsAffected);
              Transaction.Commit;
            end;
            Connection.Connected := False;
            if EncodingCase = 1 then CheckSaved;
            CheckFamily(EncodingCase = 0);
            for K := 0 to 3 do
              Saved[K] := LoadTestFileBytes(MemberNames[K]);
            Connection.Connected := True;
            Transaction.StartTransaction;
            Query.SQL.Text := 'SELECT ID, GroupKey, Suffix FROM Synthetic WHERE ID = :id';
            Query.ParamByName('id').AsInteger := 199;
            Query.Open;
            CheckFalse(Query.EOF);
            CheckTrue(Query.FieldByName('GroupKey').AsUnicodeString = WideChar($00E4));
            Query.Close;
            Query.ParamByName('id').AsInteger := 1;
            Query.Open;
            CheckFalse(Query.EOF);
            if EncodingCase = 0 then
              CheckEquals('z', Query.FieldByName('Suffix').AsString)
            else
              CheckEquals('x', Query.FieldByName('Suffix').AsString);
            Query.Close;
            if EncodingCase = 0 then
            begin
              Query.SQL.Text := 'UPDATE Synthetic SET Suffix = :s WHERE ID = :id';
              Query.ParamByName('s').AsString := 'q';
              Query.ParamByName('id').AsInteger := 2;
              Query.ExecSQL;
              CheckEquals(1, Query.RowsAffected);
            end;
            Transaction.Rollback;
            Connection.Connected := False;
            CheckSaved;
            Connection.Connected := True;
            Transaction.StartTransaction;
            Query.SQL.Text := 'SELECT Suffix FROM Synthetic WHERE ID = :id';
            Query.ParamByName('id').AsInteger := 2;
            Query.Open;
            CheckFalse(Query.EOF);
            CheckEquals('x', Query.FieldByName('Suffix').AsString);
            Query.Close;
            Transaction.Rollback;
            Connection.Connected := False;
            CheckSaved;
          finally
            Query.Free;
            Transaction.Free;
            Connection.Free;
            TestValidator := nil;
            NameOffset := $78 + 4 * 6 + 4 + 261 +
              Length('ID') + 1 + Length('Reference') + 1 +
              Length('GroupKey') + 1 + Length('Suffix') + 1 + 4 * SizeOf(Word);
            FillChar(DatabaseTemplate[NameOffset], Length('ANSIINTL') + 1, 0);
          end;
        end;
      end;

      procedure ExerciseNonIndexedNonAscii;
      var
        Connection: TDBParadoxConnection;
        Transaction: TSQLTransaction;
        Query: TSQLQuery;
        TestRows: TDBParadoxTableRows;
        TestIndexes: TDBParadoxSecondaryFamilyIndexes;
        TestBuilder: IDBParadoxFamilyStageBuilder;
        TestValidator: IDBParadoxFamilyValidator;
        DataTemplate, TreeTemplate, Bytes: TBytes;
        Saved: array[0..3] of TBytes;
        NameOffset: SizeInt;
        EncodingCase, K: Integer;
        ExpectedSort, ErrorText: string;
        RawByte: Byte;

        procedure CheckFamily(Updated: Boolean);
        var
          TableFields: TDBParadoxFileFields;
          TableRows: TDBParadoxFileRows;
          Px, XgBytes, YgBytes, Expected: TBytes;
          Size, PrimaryCount, N: Integer;
          SortOrder: string;
          S, IndexSuffix: Byte;
        begin
          CheckInventory(True);
          ReadDBParadoxTable(MemberNames[0], TableFields, TableRows, Size,
            PrimaryCount, SortOrder);
          CheckEquals(ExpectedSort, SortOrder);
          CheckEquals(14, Size);
          CheckEquals(3, Length(TableRows));
          for N := 1 to 3 do
          begin
            S := Ord('x');
            if Updated and (N = 1) then S := Ord('w');
            if N = 2 then
            begin
              S := Ord('y');
              if Updated then S := Ord('z');
            end;
            if N = 1 then
              Expected := [$80,0,0,1, $80,0,0,1, RawByte,0,0,0, S,0]
            else
              Expected := [$80,0,0,Byte(N), $80,0,0,Byte(N),
                Ord('a'),Ord('b'),0,0, S,0];
            CheckEquals(14, Length(TableRows[N - 1].Data));
            CheckTrue(CompareMem(@Expected[0], @TableRows[N - 1].Data[0], 14));
          end;
          Px := LoadTestFileBytes(MemberNames[1]);
          XgBytes := LoadTestFileBytes(MemberNames[2]);
          YgBytes := LoadTestFileBytes(MemberNames[3]);
          CheckEquals($1000, Length(Px));
          CheckEquals($1000, Length(XgBytes));
          CheckEquals($1000, Length(YgBytes));
          Expected := [$80,0,0,1, $80,1, $80,3, $80,0];
          CheckTrue(CompareMem(@Expected[0], @Px[$806], Length(Expected)));
          for N := 1 to 3 do
          begin
            IndexSuffix := Ord('x');
            if Updated and (N = 1) then IndexSuffix := Ord('w');
            if N = 2 then
            begin
              IndexSuffix := Ord('y');
              if Updated then IndexSuffix := Ord('z');
            end;
            if Mode = 1 then Dec(IndexSuffix, 32);
            Expected := [$80,0,0,Byte(N), IndexSuffix,0,
              $80,0,0,Byte(N), $80,1];
            CheckTrue(CompareMem(@Expected[0],
              @XgBytes[$806 + (N - 1) * 12], Length(Expected)));
          end;
          IndexSuffix := Ord('x');
          if Updated then IndexSuffix := Ord('w');
          if Mode = 1 then Dec(IndexSuffix, 32);
          Expected := [$80,0,0,1, IndexSuffix,0, $80,0,0,1,
            $80,1, $80,3, $80,0];
          CheckTrue(CompareMem(@Expected[0], @YgBytes[$806], Length(Expected)));
        end;

        procedure CheckSaved;
        var
          J: Integer;
        begin
          CheckInventory(True);
          for J := 0 to 3 do
          begin
            Bytes := LoadTestFileBytes(MemberNames[J]);
            CheckEquals(Length(Saved[J]), Length(Bytes));
            CheckTrue(CompareMem(@Saved[J][0], @Bytes[0], Length(Bytes)));
          end;
        end;

        procedure RejectNonAsciiParameter;
        var
          MessageText: string;
        begin
          Query.SQL.Text := 'UPDATE Synthetic SET GroupKey = :g WHERE ID = :id';
          Query.ParamByName('g').AsUnicodeString := WideChar($00E4);
          Query.ParamByName('id').AsInteger := 3;
          MessageText := '';
          try
            Query.ExecSQL;
          except
            on E: EDBParadoxDMLValidationError do MessageText := E.Message;
          end;
          CheckTrue(Pos('not verified for the table code page', MessageText) > 0,
            MessageText);
          CheckTrue(Transaction.Active);
        end;

        procedure ExerciseSecondFamily;
        const
          Ext: array[0..3] of string = ('.DB', '.PX', '.XG0', '.YG0');
        var
          OtherRows: TDBParadoxTableRows;
          LocalBuilder: IDBParadoxFamilyStageBuilder;
          LocalValidator: IDBParadoxFamilyValidator;
          OtherName, MessageText: string;
          OtherSaved: array[0..3] of TBytes;
          A, J, N, Status: Integer;
          EntryNames, ExpectedNames: TStringList;
          Search: TSearchRec;
          TableFields: TDBParadoxFileFields;
          TableRows: TDBParadoxFileRows;
          Size, PrimaryCount: Integer;
          SortOrder: string;
          Expected, Data: TBytes;
          IndexSuffix: Byte;

          procedure CheckBoth;
          var
            M: Integer;
          begin
            EntryNames := TStringList.Create;
            ExpectedNames := TStringList.Create;
            try
              EntryNames.Sorted := True;
              ExpectedNames.Sorted := True;
              for M := 0 to 3 do
              begin
                ExpectedNames.Add('Synthetic' + Ext[M]);
                ExpectedNames.Add('Other' + Ext[M]);
              end;
              ExpectedNames.Add('Synthetic.DB.dbparadox.lock');
              ExpectedNames.Add('Other.DB.dbparadox.lock');
              Status := FindFirst(IncludeTrailingPathDelimiter(Directory) + '*',
                faAnyFile, Search);
              if Status = 0 then
              try
                repeat
                  if (Search.Name <> '.') and (Search.Name <> '..') then
                    EntryNames.Add(Search.Name);
                until FindNext(Search) <> 0;
              finally
                FindClose(Search);
              end;
              CheckEquals(ExpectedNames.Text, EntryNames.Text);
              CheckEquals(0, Length(LoadTestFileBytes(
                MemberNames[0] + '.dbparadox.lock')));
              CheckEquals(0, Length(LoadTestFileBytes(
                OtherName + '.dbparadox.lock')));
              for M := 0 to 3 do
              begin
                Data := LoadTestFileBytes(MemberNames[M]);
                CheckEquals(Length(Saved[M]), Length(Data));
                CheckTrue(CompareMem(@Saved[M][0], @Data[0], Length(Data)));
              end;
            finally
              ExpectedNames.Free;
              EntryNames.Free;
            end;
          end;

          procedure ExerciseNewTransactionFamily;
          const
            Names: array[0..1] of string = ('FirstSupported', 'NextSupported');
          var
            Before, After: array[0..1, 0..3] of TBytes;
            Builder: IDBParadoxFamilyStageBuilder;
            Validator: IDBParadoxFamilyValidator;
            HeldLock: TDBParadoxFamilyLock;
            FirstCommit, NextCommit, F, M, FindStatus: Integer;
            BasePath, ErrorText, ExpectedSuffix: string;
            Actual, Key: TBytes;
            LocalFields: TDBParadoxFileFields;
            LocalRows: TDBParadoxFileRows;
            RecordSize, KeyCount: Integer;
            OrderName: string;
            SuffixByte: Byte;
            FoundNames, WantedNames: TStringList;
            Found: TSearchRec;

            procedure CheckFamily(Family: Integer; const Suffixes: string);
            var
              Row: Integer;
            begin
              BasePath := IncludeTrailingPathDelimiter(Directory) + Names[Family];
              ReadDBParadoxTable(BasePath + '.DB', LocalFields, LocalRows,
                RecordSize, KeyCount, OrderName);
              CheckEquals(14, RecordSize);
              CheckEquals(3, Length(LocalRows));
              for Row := 1 to 3 do
              begin
                SuffixByte := Ord(Suffixes[Row]);
                Key := [$80,0,0,Byte(Row), $80,0,0,Byte(Row),
                  Ord('a'),Ord('b'),0,0, SuffixByte,0];
                CheckEquals(14, Length(LocalRows[Row-1].Data));
                CheckTrue(CompareMem(@Key[0], @LocalRows[Row-1].Data[0], 14));
              end;
              Actual := LoadTestFileBytes(BasePath + '.PX');
              CheckEquals($1000, Length(Actual));
              Key := [$80,0,0,1, $80,1, $80,3, $80,0];
              CheckTrue(CompareMem(@Key[0], @Actual[$806], Length(Key)));
              Actual := LoadTestFileBytes(BasePath + '.XG0');
              CheckEquals($1000, Length(Actual));
              for Row := 1 to 3 do
              begin
                SuffixByte := Ord(Suffixes[Row]);
                if Mode = 1 then Dec(SuffixByte, 32);
                Key := [$80,0,0,Byte(Row), SuffixByte,0,
                  $80,0,0,Byte(Row), $80,1];
                CheckTrue(CompareMem(@Key[0],
                  @Actual[$806 + (Row-1)*12], Length(Key)));
              end;
              Actual := LoadTestFileBytes(BasePath + '.YG0');
              CheckEquals($1000, Length(Actual));
              SuffixByte := Ord(Suffixes[1]);
              if Mode = 1 then Dec(SuffixByte, 32);
              Key := [$80,0,0,1, SuffixByte,0, $80,0,0,1,
                $80,1, $80,3, $80,0];
              CheckTrue(CompareMem(@Key[0], @Actual[$806], Length(Key)));
            end;

            procedure CheckAllNames(NextLockExists: Boolean);
            var
              F, M: Integer;
            begin
              FoundNames := TStringList.Create;
              WantedNames := TStringList.Create;
              try
                FoundNames.Sorted := True;
                WantedNames.Sorted := True;
                for M := 0 to 3 do
                begin
                  WantedNames.Add('Synthetic' + Ext[M]);
                  WantedNames.Add('Other' + Ext[M]);
                  for F := 0 to 1 do WantedNames.Add(Names[F] + Ext[M]);
                end;
                WantedNames.Add('Synthetic.DB.dbparadox.lock');
                WantedNames.Add('Other.DB.dbparadox.lock');
                WantedNames.Add(Names[0] + '.DB.dbparadox.lock');
                if NextLockExists then WantedNames.Add(Names[1] + '.DB.dbparadox.lock');
                FindStatus := FindFirst(IncludeTrailingPathDelimiter(Directory) + '*',
                  faAnyFile, Found);
                if FindStatus = 0 then
                try
                  repeat
                    if (Found.Name <> '.') and (Found.Name <> '..') then
                      FoundNames.Add(Found.Name);
                  until FindNext(Found) <> 0;
                finally
                  FindClose(Found);
                end;
                CheckEquals(WantedNames.Text, FoundNames.Text);
              finally
                WantedNames.Free;
                FoundNames.Free;
              end;
            end;

            procedure ExerciseChangedSnapshot;
            var
              Writer: TDBParadoxConnection;
              WriterTransaction: TSQLTransaction;
              WriterQuery: TSQLQuery;
              Changed, FinalBytes: array[0..1, 0..3] of TBytes;
              Reapplied: array[0..3] of TBytes;
              Attempt, Family, Member: Integer;
              ConflictText, Middle, FirstValue: string;
              Current: TBytes;
            begin
              Writer := nil;
              WriterTransaction := nil;
              WriterQuery := nil;
              try
                Connection.Connected := True;
                Transaction.StartTransaction;
                Query.SQL.Text := 'UPDATE FirstSupported SET Suffix = :s WHERE ID = :id';
                Query.ParamByName('s').AsString := 'd';
                Query.ParamByName('id').AsInteger := 1;
                Query.ExecSQL;
                CheckEquals(1, Query.RowsAffected);
                Writer := TDBParadoxConnection.Create(nil);
                WriterTransaction := TSQLTransaction.Create(nil);
                WriterQuery := TSQLQuery.Create(nil);
                Writer.DatabaseName := Directory;
                Writer.Transaction := WriterTransaction;
                WriterTransaction.Database := Writer;
                WriterTransaction.Options := [stoExplicitStart];
                WriterQuery.SQLConnection := Writer;
                WriterQuery.SQLTransaction := WriterTransaction;
                WriterTransaction.StartTransaction;
                WriterQuery.SQL.Text :=
                  'UPDATE FirstSupported SET Suffix = :s WHERE ID = :id';
                WriterQuery.ParamByName('s').AsString := 'c';
                WriterQuery.ParamByName('id').AsInteger := 3;
                WriterQuery.ExecSQL;
                CheckEquals(1, WriterQuery.RowsAffected);
                WriterTransaction.Commit;
                Writer.Connected := False;
                for Family := 0 to 1 do
                  for Member := 0 to 3 do
                    Changed[Family,Member] := LoadTestFileBytes(
                      IncludeTrailingPathDelimiter(Directory) + Names[Family] + Ext[Member]);
                for Attempt := 1 to 2 do
                begin
                  ConflictText := '';
                  try
                    Transaction.Commit;
                  except
                    on E: EDBParadoxProviderError do ConflictText := E.Message;
                  end;
                  CheckTrue(Pos('table family changed after the DBParadox transaction snapshot',
                    ConflictText) > 0, ConflictText);
                  CheckTrue(Transaction.Active);
                  CheckAllNames(True);
                  for Family := 0 to 1 do
                    for Member := 0 to 3 do
                    begin
                      Current := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                        Names[Family] + Ext[Member]);
                      CheckEquals(Length(Changed[Family,Member]), Length(Current));
                      CheckTrue(CompareMem(@Changed[Family,Member][0],
                        @Current[0], Length(Current)));
                    end;
                end;
                Query.SQL.Text := 'SELECT Suffix FROM FirstSupported WHERE ID = :id';
                Query.ParamByName('id').AsInteger := 1;
                ConflictText := '';
                try
                  Query.Open;
                except
                  on E: EDBParadoxProviderError do ConflictText := E.Message;
                end;
                CheckTrue(Pos('table family changed after the DBParadox transaction snapshot',
                  ConflictText) > 0, ConflictText);
                CheckTrue(Transaction.Active);
                Query.SQL.Text := 'UPDATE FirstSupported SET Suffix = :s WHERE ID = :id';
                Query.ParamByName('s').AsString := 'f';
                Query.ParamByName('id').AsInteger := 1;
                ConflictText := '';
                try
                  Query.ExecSQL;
                except
                  on E: EDBParadoxProviderError do ConflictText := E.Message;
                end;
                CheckTrue(Pos('table family changed after the DBParadox transaction snapshot',
                  ConflictText) > 0, ConflictText);
                CheckTrue(Transaction.Active);
                Query.SQL.Text := 'UPDATE NextSupported SET Suffix = :s WHERE ID = :id';
                Query.ParamByName('s').AsString := 'g';
                Query.ParamByName('id').AsInteger := 1;
                ConflictText := '';
                try
                  Query.ExecSQL;
                except
                  on E: EDBParadoxUnsupportedFeature do ConflictText := E.Message;
                end;
                CheckTrue(Pos('write transaction can modify only one table',
                  ConflictText) > 0, ConflictText);
                CheckTrue(Transaction.Active);
                Transaction.Rollback;
                CheckFalse(Transaction.Active);
                for Family := 0 to 1 do
                  for Member := 0 to 3 do
                  begin
                    Current := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                      Names[Family] + Ext[Member]);
                    CheckEquals(Length(Changed[Family,Member]), Length(Current));
                    CheckTrue(CompareMem(@Changed[Family,Member][0],
                      @Current[0], Length(Current)));
                  end;
                CheckTrue(Connection.Connected);
                Transaction.StartTransaction;
                Query.SQL.Text := 'SELECT Suffix FROM FirstSupported WHERE ID = :id';
                Query.ParamByName('id').AsInteger := 3;
                Query.Open;
                CheckFalse(Query.EOF);
                CheckEquals('c', Query.FieldByName('Suffix').AsString);
                Query.Close;
                Query.SQL.Text := 'UPDATE FirstSupported SET Suffix = :s WHERE ID = :id';
                Query.ParamByName('s').AsString := 'd';
                Query.ParamByName('id').AsInteger := 1;
                Query.ExecSQL;
                CheckEquals(1, Query.RowsAffected);
                Query.SQL.Text := 'SELECT Suffix FROM FirstSupported WHERE ID = :id';
                Query.ParamByName('id').AsInteger := 1;
                Query.Open;
                CheckFalse(Query.EOF);
                CheckEquals('d', Query.FieldByName('Suffix').AsString);
                Query.Close;
                Query.ParamByName('id').AsInteger := 3;
                Query.Open;
                CheckFalse(Query.EOF);
                CheckEquals('c', Query.FieldByName('Suffix').AsString);
                Query.Close;
                if FirstCommit = 0 then Transaction.Rollback else Transaction.Commit;
                CheckFalse(Transaction.Active);
                for Member := 0 to 3 do
                begin
                  Reapplied[Member] := LoadTestFileBytes(
                    IncludeTrailingPathDelimiter(Directory) + Names[0] + Ext[Member]);
                  if FirstCommit = 0 then
                  begin
                    CheckEquals(Length(Changed[0,Member]), Length(Reapplied[Member]));
                    CheckTrue(CompareMem(@Changed[0,Member][0], @Reapplied[Member][0],
                      Length(Reapplied[Member])));
                  end;
                end;
                CheckTrue(Connection.Connected);
                Transaction.StartTransaction;
                Query.SQL.Text := 'UPDATE NextSupported SET Suffix = :s WHERE ID = :id';
                Query.ParamByName('s').AsString := 'e';
                Query.ParamByName('id').AsInteger := 1;
                Query.ExecSQL;
                CheckEquals(1, Query.RowsAffected);
                if NextCommit = 0 then Transaction.Rollback else Transaction.Commit;
                Connection.Connected := False;
                for Family := 0 to 1 do
                  for Member := 0 to 3 do
                    FinalBytes[Family,Member] := LoadTestFileBytes(
                      IncludeTrailingPathDelimiter(Directory) + Names[Family] + Ext[Member]);
                Connection.Connected := True;
                Transaction.StartTransaction;
                Query.SQL.Text := 'SELECT Suffix FROM FirstSupported WHERE ID = :id';
                Query.ParamByName('id').AsInteger := 1;
                Query.Open;
                CheckFalse(Query.EOF);
                if FirstCommit = 0 then CheckEquals('x', Query.FieldByName('Suffix').AsString)
                else CheckEquals('d', Query.FieldByName('Suffix').AsString);
                Query.Close;
                Query.ParamByName('id').AsInteger := 3;
                Query.Open;
                CheckFalse(Query.EOF);
                CheckEquals('c', Query.FieldByName('Suffix').AsString);
                Query.Close;
                Query.SQL.Text := 'SELECT Suffix FROM NextSupported WHERE ID = :id';
                Query.ParamByName('id').AsInteger := 1;
                Query.Open;
                CheckFalse(Query.EOF);
                if NextCommit = 0 then CheckEquals('x', Query.FieldByName('Suffix').AsString)
                else CheckEquals('e', Query.FieldByName('Suffix').AsString);
                Query.Close;
                Transaction.Rollback;
                Connection.Connected := False;
                Middle := 'y';
                FirstValue := 'x';
                if FirstCommit = 1 then Middle := 'a';
                if FirstCommit = 1 then FirstValue := 'd';
                CheckFamily(0, FirstValue + Middle + 'c');
                Middle := 'y';
                FirstValue := 'x';
                if NextCommit = 1 then
                begin
                  Middle := 'b';
                  FirstValue := 'e';
                end;
                CheckFamily(1, FirstValue + Middle + 'x');
                for Family := 0 to 1 do
                  for Member := 0 to 3 do
                  begin
                    Current := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                      Names[Family] + Ext[Member]);
                    CheckEquals(Length(FinalBytes[Family,Member]), Length(Current));
                    CheckTrue(CompareMem(@FinalBytes[Family,Member][0],
                      @Current[0], Length(Current)));
                    if Family = 0 then
                    begin
                      CheckEquals(Length(Reapplied[Member]), Length(Current));
                      CheckTrue(CompareMem(@Reapplied[Member][0],
                        @Current[0], Length(Current)));
                    end
                    else if NextCommit = 0 then
                    begin
                      CheckEquals(Length(Changed[Family,Member]), Length(Current));
                      CheckTrue(CompareMem(@Changed[Family,Member][0],
                        @Current[0], Length(Current)));
                    end;
                  end;
                for Member := 0 to 3 do
                begin
                  Current := LoadTestFileBytes(MemberNames[Member]);
                  CheckEquals(Length(Saved[Member]), Length(Current));
                  CheckTrue(CompareMem(@Saved[Member][0], @Current[0], Length(Current)));
                  Current := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                    'Other' + Ext[Member]);
                  CheckEquals(Length(OtherSaved[Member]), Length(Current));
                  CheckTrue(CompareMem(@OtherSaved[Member][0], @Current[0], Length(Current)));
                end;
                for Family := 0 to 1 do
                  CheckEquals(0, Length(LoadTestFileBytes(
                    IncludeTrailingPathDelimiter(Directory) + Names[Family] +
                    '.DB.dbparadox.lock')));
                CheckEquals(0, Length(LoadTestFileBytes(MemberNames[0] + '.dbparadox.lock')));
                CheckEquals(0, Length(LoadTestFileBytes(OtherName + '.dbparadox.lock')));
                CheckAllNames(True);
              finally
                WriterQuery.Free;
                if Assigned(WriterTransaction) and WriterTransaction.Active then
                  WriterTransaction.Rollback;
                WriterTransaction.Free;
                Writer.Free;
              end;
            end;

            procedure ExercisePublishBoundary;
            var
              Boundary: TTestBoundaryConnection;
              BoundaryTransaction: TSQLTransaction;
              BoundaryQuery: TSQLQuery;
              BoundaryWriter: TTestBoundaryWriter;
              NextBefore: array[0..3] of TBytes;
              Item: Integer;
              ErrorMessage, Middle, FirstValue: string;
              Bytes: TBytes;

              procedure CheckBoundaryImages;
              var
                I: Integer;
              begin
                CheckAllNames(True);
                for I := 0 to 3 do
                begin
                  Bytes := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                    Names[0] + Ext[I]);
                  CheckEquals(Length(BoundaryWriter.CommittedFiles[I]), Length(Bytes));
                  CheckTrue(CompareMem(@BoundaryWriter.CommittedFiles[I][0],
                    @Bytes[0], Length(Bytes)));
                  Bytes := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                    Names[1] + Ext[I]);
                  CheckEquals(Length(NextBefore[I]), Length(Bytes));
                  CheckTrue(CompareMem(@NextBefore[I][0], @Bytes[0], Length(Bytes)));
                  Bytes := LoadTestFileBytes(MemberNames[I]);
                  CheckEquals(Length(Saved[I]), Length(Bytes));
                  CheckTrue(CompareMem(@Saved[I][0], @Bytes[0], Length(Bytes)));
                  Bytes := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                    'Other' + Ext[I]);
                  CheckEquals(Length(OtherSaved[I]), Length(Bytes));
                  CheckTrue(CompareMem(@OtherSaved[I][0], @Bytes[0], Length(Bytes)));
                end;
              end;

              procedure ExerciseCommitWhilePublisherLocked;
              var
                First: TTestLockedConnection;
                Second: TDBParadoxConnection;
                FirstTransaction, SecondTransaction: TSQLTransaction;
                FirstQuery, SecondQuery: TSQLQuery;
                Attempt: TTestCompetingCommit;
                FirstBefore, FirstPublished, NextBefore: array[0..3] of TBytes;
                Item: Integer;
                Bytes: TBytes;
                ErrorMessage, Middle, FirstValue: string;

                procedure CheckSameBytes(const Expected, ActualBytes: TBytes);
                begin
                  CheckEquals(Length(Expected), Length(ActualBytes));
                  if Length(Expected) > 0 then
                    CheckTrue(CompareMem(@Expected[0], @ActualBytes[0], Length(Expected)));
                end;

                procedure CheckPublishedImages;
                var
                  I: Integer;
                begin
                  CheckAllNames(True);
                  for I := 0 to 3 do
                  begin
                    Bytes := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                      Names[0] + Ext[I]);
                    CheckSameBytes(FirstPublished[I], Bytes);
                    Bytes := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                      Names[1] + Ext[I]);
                    CheckSameBytes(NextBefore[I], Bytes);
                    Bytes := LoadTestFileBytes(MemberNames[I]);
                    CheckSameBytes(Saved[I], Bytes);
                    Bytes := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                      'Other' + Ext[I]);
                    CheckSameBytes(OtherSaved[I], Bytes);
                  end;
                end;

                procedure ExerciseFailedPublicationBeforeReplacement;
                const
                  FirstValues: array[0..27] of string =
                    ('l', 'n', 'p', 'r', 't', 'v', 'x', 'z', 'c', 'e', 'g', 'i',
                     'k', 'm', 'o', 'q', 'a', 'b', 'c', 'd', 'f', 'g', 'h', 'i',
                     'l', 'm', 'n', 'o');
                  SecondValues: array[0..27] of string =
                    ('m', 'o', 'q', 's', 'u', 'w', 'y', 'a', 'd', 'f', 'h', 'j',
                     'l', 'n', 'p', 'r', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i',
                     'p', 'q', 'r', 's');
                var
                  First: TTestLockedConnection;
                  Second: TDBParadoxConnection;
                  FirstTransaction, SecondTransaction: TSQLTransaction;
                  FirstQuery, SecondQuery: TSQLQuery;
                  Attempt: TTestCompetingCommit;
                  Lock: TDBParadoxFamilyLock;
                  BeforeFirst, AfterSecond, FinalFirst, NextBefore:
                    array[0..3] of TBytes;
                  FailurePoint, SecondChoice, FirstChoice, CaseIndex, I: Integer;
                  Bytes: TBytes;
                  ExpectedFirst, ExpectedThird, Middle, NextFirst, NextMiddle,
                    ErrorMessage, ErrorClass: string;

                  procedure CheckBytes(const Expected, ActualBytes: TBytes);
                  begin
                    CheckEquals(Length(Expected), Length(ActualBytes));
                    if Length(Expected) > 0 then
                      CheckTrue(CompareMem(@Expected[0], @ActualBytes[0], Length(Expected)));
                  end;

                  procedure CheckImages(const Expected: array of TBytes);
                  var
                    Member: Integer;
                  begin
                    CheckAllNames(True);
                    for Member := 0 to 3 do
                    begin
                      Bytes := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                        Names[0] + Ext[Member]);
                      CheckBytes(Expected[Member], Bytes);
                      Bytes := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                        Names[1] + Ext[Member]);
                      CheckBytes(NextBefore[Member], Bytes);
                      Bytes := LoadTestFileBytes(MemberNames[Member]);
                      CheckBytes(Saved[Member], Bytes);
                      Bytes := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                        'Other' + Ext[Member]);
                      CheckBytes(OtherSaved[Member], Bytes);
                    end;
                    for Member := 0 to 1 do
                      CheckEquals(0, Length(LoadTestFileBytes(
                        IncludeTrailingPathDelimiter(Directory) + Names[Member] +
                        '.DB.dbparadox.lock')));
                    CheckEquals(0, Length(LoadTestFileBytes(MemberNames[0] + '.dbparadox.lock')));
                    CheckEquals(0, Length(LoadTestFileBytes(OtherName + '.dbparadox.lock')));
                  end;

                begin
                  ExpectedFirst := 'j';
                  ExpectedThird := 'h';
                  Middle := 'y';
                  if FirstCommit = 1 then Middle := 'a';
                  NextFirst := 'x';
                  NextMiddle := 'y';
                  if NextCommit = 1 then
                  begin
                    NextFirst := 'e';
                    NextMiddle := 'b';
                  end;
                  for I := 0 to 3 do
                    NextBefore[I] := LoadTestFileBytes(
                      IncludeTrailingPathDelimiter(Directory) + Names[1] + Ext[I]);
                  for FailurePoint := 0 to 6 do
                    for SecondChoice := 0 to 1 do
                      for FirstChoice := 0 to 1 do
                    begin
                      CaseIndex := FailurePoint * 4 + SecondChoice * 2 + FirstChoice;
                      First := nil;
                      Second := nil;
                      FirstTransaction := nil;
                      SecondTransaction := nil;
                      FirstQuery := nil;
                      SecondQuery := nil;
                      Attempt := nil;
                      Lock := nil;
                      try
                        for I := 0 to 3 do
                          BeforeFirst[I] := LoadTestFileBytes(
                            IncludeTrailingPathDelimiter(Directory) + Names[0] + Ext[I]);
                        First := TTestLockedConnection.Create(nil);
                        Second := TDBParadoxConnection.Create(nil);
                        FirstTransaction := TSQLTransaction.Create(nil);
                        SecondTransaction := TSQLTransaction.Create(nil);
                        FirstQuery := TSQLQuery.Create(nil);
                        SecondQuery := TSQLQuery.Create(nil);
                        Attempt := TTestCompetingCommit.Create;
                        First.DatabaseName := Directory;
                        Second.DatabaseName := Directory;
                        First.Transaction := FirstTransaction;
                        Second.Transaction := SecondTransaction;
                        FirstTransaction.Database := First;
                        SecondTransaction.Database := Second;
                        FirstTransaction.Options := [stoExplicitStart];
                        SecondTransaction.Options := [stoExplicitStart];
                        FirstQuery.SQLConnection := First;
                        FirstQuery.SQLTransaction := FirstTransaction;
                        SecondQuery.SQLConnection := Second;
                        SecondQuery.SQLTransaction := SecondTransaction;
                        FirstTransaction.StartTransaction;
                        SecondTransaction.StartTransaction;
                        FirstQuery.SQL.Text :=
                          'UPDATE FirstSupported SET Suffix = :s WHERE ID = :id';
                        FirstQuery.ParamByName('s').AsString := FirstValues[CaseIndex];
                        FirstQuery.ParamByName('id').AsInteger := 1;
                        FirstQuery.ExecSQL;
                        CheckEquals(1, FirstQuery.RowsAffected);
                        SecondQuery.SQL.Text :=
                          'UPDATE FirstSupported SET Suffix = :s WHERE ID = :id';
                        SecondQuery.ParamByName('s').AsString := SecondValues[CaseIndex];
                        SecondQuery.ParamByName('id').AsInteger := 3;
                        SecondQuery.ExecSQL;
                        CheckEquals(1, SecondQuery.RowsAffected);
                        Attempt.Directory := Directory;
                        Attempt.Transaction := SecondTransaction;
                        Attempt.FailAfterAttempt := FailurePoint = 0;
                        First.OnLocked := @Attempt.Attempt;
                        if FailurePoint in [1, 2] then
                        begin
                          if FailurePoint = 1 then
                            Attempt.FailAtStageMember := 1
                          else
                            Attempt.FailAtStageMember := 4;
                          First.OnStagedMember := @Attempt.FailAfterStagedMember;
                        end
                        else if FailurePoint in [3, 4, 5, 6] then
                        begin
                          Attempt.FailAfterValidate := FailurePoint = 3;
                          First.OnStageValidated := @Attempt.ObserveValidation;
                          if FailurePoint in [4, 5, 6] then
                          begin
                            Attempt.FailAtSnapshot := FailurePoint = 4;
                            First.OnSnapshotRechecked := @Attempt.ObserveSnapshot;
                          end;
                          if FailurePoint in [5, 6] then
                          begin
                            Attempt.FailAtJournal := FailurePoint = 5;
                            First.OnJournalPrepared := @Attempt.ObserveJournal;
                          end;
                          if FailurePoint = 6 then
                            First.OnFirstReplacement := @Attempt.FailAfterFirstReplacement;
                        end;
                        ErrorMessage := '';
                        ErrorClass := '';
                        try
                          FirstTransaction.Commit;
                        except
                          on E: ETestLockedStageFailure do
                          begin
                            ErrorMessage := E.Message;
                            ErrorClass := E.ClassName;
                          end;
                          on E: EDBParadoxPublicationError do
                          begin
                            ErrorMessage := E.Message;
                            ErrorClass := E.ClassName;
                          end;
                        end;
                        First.OnLocked := nil;
                        First.OnStagedMember := nil;
                        First.OnStageValidated := nil;
                        First.OnSnapshotRechecked := nil;
                        First.OnJournalPrepared := nil;
                        First.OnFirstReplacement := nil;
                        if FailurePoint < 4 then
                          CheckFalse(Attempt.SnapshotSeen);
                        if FailurePoint < 5 then
                          CheckFalse(Attempt.JournalSeen);
                        if FailurePoint <> 6 then
                          CheckFalse(Attempt.ReplacementSeen);
                        if FailurePoint = 0 then
                        begin
                          CheckEquals('Injected failure before stage build.', ErrorMessage);
                          CheckFalse(Attempt.StageSeen);
                          CheckFalse(Attempt.ValidationSeen);
                        end
                        else
                        begin
                          if FailurePoint in [3, 4, 5, 6] then
                          begin
                            if FailurePoint = 3 then
                              CheckEquals('Injected failure after stage validation.', ErrorMessage)
                            else
                            begin
                              if FailurePoint = 4 then
                                CheckEquals('Injected failure after snapshot recheck.', ErrorMessage)
                              else
                              begin
                                if FailurePoint = 5 then
                                  CheckEquals('Injected failure after journal preparation.', ErrorMessage)
                                else
                                begin
                                  CheckEquals('EDBParadoxPublicationError', ErrorClass);
                                  CheckEquals('Publication failed (ETestLockedStageFailure: ' +
                                    'Injected failure after first replacement.); ' +
                                    'all replaced members were restored.', ErrorMessage);
                                  CheckTrue(Attempt.ReplacementSeen);
                                  CheckTrue(Attempt.ReplacementLockRefused);
                                end;
                                CheckTrue(Attempt.JournalSeen);
                                CheckTrue(Attempt.JournalLockRefused);
                                CheckFalse(DirectoryExists(
                                  IncludeTrailingPathDelimiter(Directory) +
                                  'FirstSupported.DB.dbparadox-journal'));
                              end;
                              CheckTrue(Attempt.SnapshotSeen);
                              CheckTrue(Attempt.SnapshotLockRefused);
                            end;
                            CheckTrue(Attempt.ValidationSeen);
                            CheckFalse(Attempt.StageSeen);
                            CheckEquals(4, Attempt.StageCount);
                          end
                          else
                          begin
                            CheckEquals(Format('Injected failure after staged member %d.',
                              [Attempt.FailAtStageMember]), ErrorMessage);
                            CheckTrue(Attempt.StageSeen);
                            CheckFalse(Attempt.ValidationSeen);
                            CheckEquals(Attempt.FailAtStageMember, Attempt.StageCount);
                          end;
                          for I := 0 to Attempt.StageCount - 1 do
                            CheckTrue(Attempt.StagedSizes[I] > 0);
                          CheckTrue(SameText('FirstSupported' +
                            Ext[Attempt.StageCount - 1], ExtractFileName(Attempt.StagedFile)));
                          CheckTrue(SameText(
                            ExcludeTrailingPathDelimiter(ExpandFileName(Directory)),
                            ExcludeTrailingPathDelimiter(ExpandFileName(
                              ExtractFileDir(ExtractFileDir(Attempt.StagedFile))))));
                          CheckFalse(FileExists(Attempt.StagedFile));
                          CheckFalse(DirectoryExists(ExtractFileDir(Attempt.StagedFile)));
                        end;
                        CheckTrue(Attempt.Called);
                        CheckFalse(Attempt.Succeeded);
                        CheckTrue(Pos('DBParadox family lock', Attempt.LockError) > 0,
                          Attempt.LockError);
                        CheckTrue(Attempt.ActiveAfter);
                        CheckTrue(FirstTransaction.Active);
                        CheckTrue(SecondTransaction.Active);
                        for I := 0 to 3 do
                        begin
                          CheckBytes(BeforeFirst[I], Attempt.BeforeAttempt[I]);
                          CheckBytes(BeforeFirst[I], Attempt.AfterAttempt[I]);
                        end;
                        CheckImages(BeforeFirst);
                        Lock := TDBParadoxFamilyLock.Create(
                          IncludeTrailingPathDelimiter(Directory) + Names[0] + '.DB');
                        FreeAndNil(Lock);
                        FirstQuery.SQL.Text :=
                          'SELECT Suffix FROM FirstSupported WHERE ID = :id';
                        FirstQuery.ParamByName('id').AsInteger := 1;
                        FirstQuery.Open;
                        CheckFalse(FirstQuery.EOF);
                        CheckEquals(FirstValues[CaseIndex],
                          FirstQuery.FieldByName('Suffix').AsString);
                        FirstQuery.Close;
                        SecondQuery.SQL.Text :=
                          'SELECT Suffix FROM FirstSupported WHERE ID = :id';
                        SecondQuery.ParamByName('id').AsInteger := 3;
                        SecondQuery.Open;
                        CheckFalse(SecondQuery.EOF);
                        CheckEquals(SecondValues[CaseIndex],
                          SecondQuery.FieldByName('Suffix').AsString);
                        SecondQuery.Close;
                        CheckImages(BeforeFirst);
                        if SecondChoice = 0 then
                          SecondTransaction.Rollback
                        else
                        begin
                          SecondTransaction.Commit;
                          ExpectedThird := SecondValues[CaseIndex];
                        end;
                        CheckFalse(SecondTransaction.Active);
                        for I := 0 to 3 do
                        begin
                          AfterSecond[I] := LoadTestFileBytes(
                            IncludeTrailingPathDelimiter(Directory) + Names[0] + Ext[I]);
                          if SecondChoice = 0 then CheckBytes(BeforeFirst[I], AfterSecond[I]);
                        end;
                        CheckImages(AfterSecond);
                        if FirstChoice = 0 then
                          FirstTransaction.Rollback
                        else if SecondChoice = 0 then
                        begin
                          FirstTransaction.Commit;
                          ExpectedFirst := FirstValues[CaseIndex];
                        end
                        else
                        begin
                          ErrorMessage := '';
                          try
                            FirstTransaction.Commit;
                          except
                            on E: EDBParadoxProviderError do ErrorMessage := E.Message;
                          end;
                          CheckTrue(Pos('table family changed after the DBParadox transaction snapshot',
                            ErrorMessage) > 0, ErrorMessage);
                          CheckTrue(FirstTransaction.Active);
                          CheckImages(AfterSecond);
                          FirstTransaction.Rollback;
                        end;
                        CheckFalse(FirstTransaction.Active);
                        for I := 0 to 3 do
                        begin
                          FinalFirst[I] := LoadTestFileBytes(
                            IncludeTrailingPathDelimiter(Directory) + Names[0] + Ext[I]);
                          if (FirstChoice = 0) or (SecondChoice = 1) then
                            CheckBytes(AfterSecond[I], FinalFirst[I]);
                        end;
                        CheckImages(FinalFirst);
                        First.Connected := False;
                        Second.Connected := False;
                        Second.Connected := True;
                        SecondTransaction.StartTransaction;
                        SecondQuery.SQL.Text :=
                          'SELECT Suffix FROM FirstSupported WHERE ID = :id';
                        SecondQuery.ParamByName('id').AsInteger := 1;
                        SecondQuery.Open;
                        CheckFalse(SecondQuery.EOF);
                        CheckEquals(ExpectedFirst, SecondQuery.FieldByName('Suffix').AsString);
                        SecondQuery.Close;
                        SecondQuery.ParamByName('id').AsInteger := 3;
                        SecondQuery.Open;
                        CheckFalse(SecondQuery.EOF);
                        CheckEquals(ExpectedThird, SecondQuery.FieldByName('Suffix').AsString);
                        SecondQuery.Close;
                        SecondTransaction.Rollback;
                        Second.Connected := False;
                        CheckFamily(0, ExpectedFirst + Middle + ExpectedThird);
                        CheckFamily(1, NextFirst + NextMiddle + 'x');
                        CheckImages(FinalFirst);
                      finally
                        Lock.Free;
                        if Assigned(First) then
                        begin
                          First.OnLocked := nil;
                          First.OnStagedMember := nil;
                          First.OnStageValidated := nil;
                          First.OnSnapshotRechecked := nil;
                          First.OnJournalPrepared := nil;
                          First.OnFirstReplacement := nil;
                        end;
                        FirstQuery.Free;
                        SecondQuery.Free;
                        if Assigned(FirstTransaction) and FirstTransaction.Active then
                          FirstTransaction.Rollback;
                        if Assigned(SecondTransaction) and SecondTransaction.Active then
                          SecondTransaction.Rollback;
                        FirstTransaction.Free;
                        SecondTransaction.Free;
                        First.Free;
                        Second.Free;
                        Attempt.Free;
                      end;
                    end;
                end;

              begin
                First := nil;
                Second := nil;
                FirstTransaction := nil;
                SecondTransaction := nil;
                FirstQuery := nil;
                SecondQuery := nil;
                Attempt := nil;
                try
                  for Item := 0 to 3 do
                  begin
                    FirstBefore[Item] := LoadTestFileBytes(
                      IncludeTrailingPathDelimiter(Directory) + Names[0] + Ext[Item]);
                    NextBefore[Item] := LoadTestFileBytes(
                      IncludeTrailingPathDelimiter(Directory) + Names[1] + Ext[Item]);
                  end;
                  First := TTestLockedConnection.Create(nil);
                  Second := TDBParadoxConnection.Create(nil);
                  FirstTransaction := TSQLTransaction.Create(nil);
                  SecondTransaction := TSQLTransaction.Create(nil);
                  FirstQuery := TSQLQuery.Create(nil);
                  SecondQuery := TSQLQuery.Create(nil);
                  Attempt := TTestCompetingCommit.Create;
                  First.DatabaseName := Directory;
                  Second.DatabaseName := Directory;
                  First.Transaction := FirstTransaction;
                  Second.Transaction := SecondTransaction;
                  FirstTransaction.Database := First;
                  SecondTransaction.Database := Second;
                  FirstTransaction.Options := [stoExplicitStart];
                  SecondTransaction.Options := [stoExplicitStart];
                  FirstQuery.SQLConnection := First;
                  FirstQuery.SQLTransaction := FirstTransaction;
                  SecondQuery.SQLConnection := Second;
                  SecondQuery.SQLTransaction := SecondTransaction;
                  FirstTransaction.StartTransaction;
                  SecondTransaction.StartTransaction;
                  FirstQuery.SQL.Text :=
                    'UPDATE FirstSupported SET Suffix = :s WHERE ID = :id';
                  FirstQuery.ParamByName('s').AsString := 'j';
                  FirstQuery.ParamByName('id').AsInteger := 1;
                  FirstQuery.ExecSQL;
                  CheckEquals(1, FirstQuery.RowsAffected);
                  SecondQuery.SQL.Text :=
                    'UPDATE FirstSupported SET Suffix = :s WHERE ID = :id';
                  SecondQuery.ParamByName('s').AsString := 'k';
                  SecondQuery.ParamByName('id').AsInteger := 3;
                  SecondQuery.ExecSQL;
                  CheckEquals(1, SecondQuery.RowsAffected);
                  CheckTrue(FirstTransaction.Active);
                  CheckTrue(SecondTransaction.Active);
                  Attempt.Directory := Directory;
                  Attempt.Transaction := SecondTransaction;
                  First.OnLocked := @Attempt.Attempt;
                  FirstTransaction.Commit;
                  First.OnLocked := nil;
                  CheckFalse(FirstTransaction.Active);
                  CheckTrue(Attempt.Called);
                  CheckFalse(Attempt.Succeeded);
                  CheckTrue(Pos('DBParadox family lock', Attempt.LockError) > 0,
                    Attempt.LockError);
                  CheckTrue(Attempt.ActiveAfter);
                  CheckTrue(SecondTransaction.Active);
                  for Item := 0 to 3 do
                  begin
                    CheckSameBytes(FirstBefore[Item], Attempt.BeforeAttempt[Item]);
                    CheckSameBytes(FirstBefore[Item], Attempt.AfterAttempt[Item]);
                    FirstPublished[Item] := LoadTestFileBytes(
                      IncludeTrailingPathDelimiter(Directory) + Names[0] + Ext[Item]);
                  end;
                  CheckPublishedImages;
                  ErrorMessage := '';
                  try
                    SecondTransaction.Commit;
                  except
                    on E: EDBParadoxProviderError do ErrorMessage := E.Message;
                  end;
                  CheckTrue(Pos('table family changed after the DBParadox transaction snapshot',
                    ErrorMessage) > 0, ErrorMessage);
                  CheckTrue(SecondTransaction.Active);
                  CheckPublishedImages;
                  SecondTransaction.Rollback;
                  CheckFalse(SecondTransaction.Active);
                  CheckPublishedImages;
                  Second.Connected := False;
                  Second.Connected := True;
                  SecondTransaction.StartTransaction;
                  SecondQuery.SQL.Text :=
                    'SELECT Suffix FROM FirstSupported WHERE ID = :id';
                  SecondQuery.ParamByName('id').AsInteger := 1;
                  SecondQuery.Open;
                  CheckFalse(SecondQuery.EOF);
                  CheckEquals('j', SecondQuery.FieldByName('Suffix').AsString);
                  SecondQuery.Close;
                  SecondQuery.ParamByName('id').AsInteger := 3;
                  SecondQuery.Open;
                  CheckFalse(SecondQuery.EOF);
                  CheckEquals('h', SecondQuery.FieldByName('Suffix').AsString);
                  SecondQuery.Close;
                  SecondTransaction.Rollback;
                  Second.Connected := False;
                  First.Connected := False;
                  Middle := 'y';
                  if FirstCommit = 1 then Middle := 'a';
                  CheckFamily(0, 'j' + Middle + 'h');
                  Middle := 'y';
                  FirstValue := 'x';
                  if NextCommit = 1 then
                  begin
                    Middle := 'b';
                    FirstValue := 'e';
                  end;
                  CheckFamily(1, FirstValue + Middle + 'x');
                  CheckPublishedImages;
                  for Item := 0 to 1 do
                    CheckEquals(0, Length(LoadTestFileBytes(
                      IncludeTrailingPathDelimiter(Directory) + Names[Item] +
                      '.DB.dbparadox.lock')));
                  CheckEquals(0, Length(LoadTestFileBytes(MemberNames[0] + '.dbparadox.lock')));
                  CheckEquals(0, Length(LoadTestFileBytes(OtherName + '.dbparadox.lock')));
                  ExerciseFailedPublicationBeforeReplacement;
                finally
                  if Assigned(First) then First.OnLocked := nil;
                  FirstQuery.Free;
                  SecondQuery.Free;
                  if Assigned(FirstTransaction) and FirstTransaction.Active then
                    FirstTransaction.Rollback;
                  if Assigned(SecondTransaction) and SecondTransaction.Active then
                    SecondTransaction.Rollback;
                  FirstTransaction.Free;
                  SecondTransaction.Free;
                  First.Free;
                  Second.Free;
                  Attempt.Free;
                end;
              end;

            begin
              Boundary := nil;
              BoundaryTransaction := nil;
              BoundaryQuery := nil;
              BoundaryWriter := nil;
              try
                for Item := 0 to 3 do
                  NextBefore[Item] := LoadTestFileBytes(
                    IncludeTrailingPathDelimiter(Directory) + Names[1] + Ext[Item]);
                Boundary := TTestBoundaryConnection.Create(nil);
                BoundaryTransaction := TSQLTransaction.Create(nil);
                BoundaryQuery := TSQLQuery.Create(nil);
                BoundaryWriter := TTestBoundaryWriter.Create;
                BoundaryWriter.Directory := Directory;
                Boundary.DatabaseName := Directory;
                Boundary.Transaction := BoundaryTransaction;
                BoundaryTransaction.Database := Boundary;
                BoundaryTransaction.Options := [stoExplicitStart];
                BoundaryQuery.SQLConnection := Boundary;
                BoundaryQuery.SQLTransaction := BoundaryTransaction;
                BoundaryTransaction.StartTransaction;
                BoundaryQuery.SQL.Text :=
                  'UPDATE FirstSupported SET Suffix = :s WHERE ID = :id';
                BoundaryQuery.ParamByName('s').AsString := 'i';
                BoundaryQuery.ParamByName('id').AsInteger := 1;
                BoundaryQuery.ExecSQL;
                CheckEquals(1, BoundaryQuery.RowsAffected);
                Boundary.BeforePublish := @BoundaryWriter.CommitAtBoundary;
                ErrorMessage := '';
                try
                  BoundaryTransaction.Commit;
                except
                  on E: EDBParadoxPublicationError do ErrorMessage := E.Message;
                end;
                CheckTrue(BoundaryWriter.Called);
                CheckTrue(BoundaryWriter.Committed);
                CheckEquals(1, Boundary.BoundaryCount);
                CheckTrue(Pos('differs from the transaction snapshot',
                  ErrorMessage) > 0, ErrorMessage);
                CheckTrue(BoundaryTransaction.Active);
                CheckBoundaryImages;
                ErrorMessage := '';
                try
                  BoundaryTransaction.Commit;
                except
                  on E: EDBParadoxProviderError do ErrorMessage := E.Message;
                end;
                CheckTrue(Pos('table family changed after the DBParadox transaction snapshot',
                  ErrorMessage) > 0, ErrorMessage);
                CheckEquals(1, Boundary.BoundaryCount);
                CheckTrue(BoundaryTransaction.Active);
                CheckBoundaryImages;
                BoundaryQuery.SQL.Text :=
                  'SELECT Suffix FROM FirstSupported WHERE ID = :id';
                BoundaryQuery.ParamByName('id').AsInteger := 1;
                ErrorMessage := '';
                try
                  BoundaryQuery.Open;
                except
                  on E: EDBParadoxProviderError do ErrorMessage := E.Message;
                end;
                CheckTrue(Pos('table family changed after the DBParadox transaction snapshot',
                  ErrorMessage) > 0, ErrorMessage);
                CheckTrue(BoundaryTransaction.Active);
                BoundaryTransaction.Rollback;
                CheckFalse(BoundaryTransaction.Active);
                CheckBoundaryImages;
                Boundary.Connected := False;
                Boundary.Connected := True;
                BoundaryTransaction.StartTransaction;
                BoundaryQuery.SQL.Text :=
                  'SELECT Suffix FROM FirstSupported WHERE ID = :id';
                BoundaryQuery.ParamByName('id').AsInteger := 1;
                BoundaryQuery.Open;
                CheckFalse(BoundaryQuery.EOF);
                if FirstCommit = 0 then
                  CheckEquals('x', BoundaryQuery.FieldByName('Suffix').AsString)
                else CheckEquals('d', BoundaryQuery.FieldByName('Suffix').AsString);
                BoundaryQuery.Close;
                BoundaryQuery.ParamByName('id').AsInteger := 3;
                BoundaryQuery.Open;
                CheckFalse(BoundaryQuery.EOF);
                CheckEquals('h', BoundaryQuery.FieldByName('Suffix').AsString);
                BoundaryQuery.Close;
                BoundaryTransaction.Rollback;
                Boundary.Connected := False;
                Middle := 'y';
                FirstValue := 'x';
                if FirstCommit = 1 then
                begin
                  Middle := 'a';
                  FirstValue := 'd';
                end;
                CheckFamily(0, FirstValue + Middle + 'h');
                Middle := 'y';
                FirstValue := 'x';
                if NextCommit = 1 then
                begin
                  Middle := 'b';
                  FirstValue := 'e';
                end;
                CheckFamily(1, FirstValue + Middle + 'x');
                CheckBoundaryImages;
                for Item := 0 to 1 do
                  CheckEquals(0, Length(LoadTestFileBytes(
                    IncludeTrailingPathDelimiter(Directory) + Names[Item] +
                    '.DB.dbparadox.lock')));
                CheckEquals(0, Length(LoadTestFileBytes(MemberNames[0] + '.dbparadox.lock')));
                CheckEquals(0, Length(LoadTestFileBytes(OtherName + '.dbparadox.lock')));
                ExerciseCommitWhilePublisherLocked;
              finally
                if Assigned(Boundary) then Boundary.BeforePublish := nil;
                BoundaryQuery.Free;
                if Assigned(BoundaryTransaction) and BoundaryTransaction.Active then
                  BoundaryTransaction.Rollback;
                BoundaryTransaction.Free;
                Boundary.Free;
                BoundaryWriter.Free;
              end;
            end;

          begin
            for FirstCommit := 0 to 1 do
              for NextCommit := 0 to 1 do
              begin
                HeldLock := nil;
                try
                  for F := 0 to 1 do
                  begin
                    Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
                      DatabaseTemplate, PrimaryTemplate, Fields, 0, OtherRows,
                      TestIndexes);
                    Builder.BeginBuild(Directory, Names[F],
                      ['.DB', '.PX', '.XG0', '.YG0']);
                    for M := 0 to 3 do
                      Builder.BuildMember(Directory, Names[F], Ext[M]);
                    Builder.EndBuild;
                    Builder.AbortBuild;
                    Builder := nil;
                    Validator := TDBParadoxSecondaryFamilyValidator.Create(
                      DatabaseTemplate, PrimaryTemplate, Fields, 0, OtherRows,
                      TestIndexes);
                    Validator.Validate(Directory, Names[F],
                      ['.DB', '.PX', '.XG0', '.YG0']);
                    Validator := nil;
                    for M := 0 to 3 do
                      Before[F,M] := LoadTestFileBytes(
                        IncludeTrailingPathDelimiter(Directory) + Names[F] + Ext[M]);
                  end;
                  Connection.Connected := True;
                  Transaction.StartTransaction;
                  Query.SQL.Text := 'UPDATE FirstSupported SET Suffix = :s WHERE ID = :id';
                  Query.ParamByName('s').AsString := 'a';
                  Query.ParamByName('id').AsInteger := 2;
                  Query.ExecSQL;
                  CheckEquals(1, Query.RowsAffected);
                  Query.SQL.Text := 'UPDATE NextSupported SET Suffix = :s WHERE ID = :id';
                  Query.ParamByName('s').AsString := 'b';
                  Query.ParamByName('id').AsInteger := 2;
                  ErrorText := '';
                  try
                    Query.ExecSQL;
                  except
                    on E: EDBParadoxUnsupportedFeature do ErrorText := E.Message;
                  end;
                  CheckTrue(Pos('write transaction can modify only one table',
                    ErrorText) > 0, ErrorText);
                  CheckTrue(Transaction.Active);
                  HeldLock := TDBParadoxFamilyLock.Create(
                    IncludeTrailingPathDelimiter(Directory) + Names[0] + '.DB');
                  ErrorText := '';
                  try
                    Transaction.Commit;
                  except
                    on E: EDBParadoxFamilyLockError do ErrorText := E.Message;
                  end;
                  CheckTrue(Pos('DBParadox family lock', ErrorText) > 0, ErrorText);
                  CheckTrue(Transaction.Active);
                  CheckAllNames(False);
                  for F := 0 to 1 do
                    for M := 0 to 3 do
                    begin
                      Actual := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                        Names[F] + Ext[M]);
                      CheckEquals(Length(Before[F,M]), Length(Actual));
                      CheckTrue(CompareMem(@Before[F,M][0], @Actual[0], Length(Actual)));
                    end;
                  Query.SQL.Text := 'UPDATE NextSupported SET Suffix = :s WHERE ID = :id';
                  Query.ParamByName('s').AsString := 'b';
                  Query.ParamByName('id').AsInteger := 2;
                  ErrorText := '';
                  try
                    Query.ExecSQL;
                  except
                    on E: EDBParadoxUnsupportedFeature do ErrorText := E.Message;
                  end;
                  CheckTrue(Pos('write transaction can modify only one table',
                    ErrorText) > 0, ErrorText);
                  CheckTrue(Transaction.Active);
                  FreeAndNil(HeldLock);
                  Query.SQL.Text := 'SELECT Suffix FROM FirstSupported WHERE ID = :id';
                  Query.ParamByName('id').AsInteger := 2;
                  Query.Open;
                  CheckFalse(Query.EOF);
                  CheckEquals('a', Query.FieldByName('Suffix').AsString);
                  Query.Close;
                  if FirstCommit = 0 then Transaction.Rollback else Transaction.Commit;
                  CheckFalse(Transaction.Active);
                  CheckTrue(Connection.Connected);
                  for M := 0 to 3 do
                  begin
                    Actual := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                      Names[1] + Ext[M]);
                    CheckEquals(Length(Before[1,M]), Length(Actual));
                    CheckTrue(CompareMem(@Before[1,M][0], @Actual[0], Length(Actual)));
                  end;
                  Transaction.StartTransaction;
                  Query.SQL.Text := 'UPDATE NextSupported SET Suffix = :s WHERE ID = :id';
                  Query.ParamByName('s').AsString := 'b';
                  Query.ParamByName('id').AsInteger := 2;
                  Query.ExecSQL;
                  CheckEquals(1, Query.RowsAffected);
                  Query.SQL.Text := 'SELECT Suffix FROM NextSupported WHERE ID = :id';
                  Query.ParamByName('id').AsInteger := 2;
                  Query.Open;
                  CheckFalse(Query.EOF);
                  CheckEquals('b', Query.FieldByName('Suffix').AsString);
                  Query.Close;
                  if NextCommit = 0 then Transaction.Rollback else Transaction.Commit;
                  CheckFalse(Transaction.Active);
                  CheckTrue(Connection.Connected);
                  Transaction.StartTransaction;
                  for F := 0 to 1 do
                  begin
                    Query.SQL.Text := 'SELECT Suffix FROM ' + Names[F] + ' WHERE ID = :id';
                    Query.ParamByName('id').AsInteger := 2;
                    Query.Open;
                    CheckFalse(Query.EOF);
                    ExpectedSuffix := 'y';
                    if (F = 0) and (FirstCommit = 1) then ExpectedSuffix := 'a';
                    if (F = 1) and (NextCommit = 1) then ExpectedSuffix := 'b';
                    CheckEquals(ExpectedSuffix, Query.FieldByName('Suffix').AsString);
                    Query.Close;
                  end;
                  Transaction.Rollback;
                  Connection.Connected := False;
                  for F := 0 to 1 do
                    for M := 0 to 3 do
                      After[F,M] := LoadTestFileBytes(
                        IncludeTrailingPathDelimiter(Directory) + Names[F] + Ext[M]);
                  Connection.Connected := True;
                  Transaction.StartTransaction;
                  for F := 0 to 1 do
                  begin
                    Query.SQL.Text := 'SELECT Suffix FROM ' + Names[F] + ' WHERE ID = :id';
                    Query.ParamByName('id').AsInteger := 2;
                    Query.Open;
                    CheckFalse(Query.EOF);
                    ExpectedSuffix := 'y';
                    if (F = 0) and (FirstCommit = 1) then ExpectedSuffix := 'a';
                    if (F = 1) and (NextCommit = 1) then ExpectedSuffix := 'b';
                    CheckEquals(ExpectedSuffix, Query.FieldByName('Suffix').AsString);
                    Query.Close;
                  end;
                  Transaction.Rollback;
                  Connection.Connected := False;
                  for F := 0 to 1 do
                  begin
                    ExpectedSuffix := 'y';
                    if (F = 0) and (FirstCommit = 1) then ExpectedSuffix := 'a';
                    if (F = 1) and (NextCommit = 1) then ExpectedSuffix := 'b';
                    CheckFamily(F, 'x' + ExpectedSuffix + 'x');
                    for M := 0 to 3 do
                    begin
                      Actual := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                        Names[F] + Ext[M]);
                      CheckEquals(Length(After[F,M]), Length(Actual));
                      CheckTrue(CompareMem(@After[F,M][0], @Actual[0], Length(Actual)));
                    end;
                    if ((F = 0) and (FirstCommit = 0)) or
                      ((F = 1) and (NextCommit = 0)) then
                      for M := 0 to 3 do
                      begin
                        Actual := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                          Names[F] + Ext[M]);
                        CheckEquals(Length(Before[F,M]), Length(Actual));
                        CheckTrue(CompareMem(@Before[F,M][0], @Actual[0], Length(Actual)));
                      end;
                    CheckEquals(0, Length(LoadTestFileBytes(
                      IncludeTrailingPathDelimiter(Directory) + Names[F] +
                      '.DB.dbparadox.lock')));
                  end;
                  for M := 0 to 3 do
                  begin
                    Actual := LoadTestFileBytes(MemberNames[M]);
                    CheckEquals(Length(Saved[M]), Length(Actual));
                    CheckTrue(CompareMem(@Saved[M][0], @Actual[0], Length(Actual)));
                    Actual := LoadTestFileBytes(IncludeTrailingPathDelimiter(Directory) +
                      'Other' + Ext[M]);
                    CheckEquals(Length(OtherSaved[M]), Length(Actual));
                    CheckTrue(CompareMem(@OtherSaved[M][0], @Actual[0], Length(Actual)));
                  end;
                  CheckEquals(0, Length(LoadTestFileBytes(MemberNames[0] + '.dbparadox.lock')));
                  CheckEquals(0, Length(LoadTestFileBytes(OtherName + '.dbparadox.lock')));
                  CheckAllNames(True);
                  ExerciseChangedSnapshot;
                  ExercisePublishBoundary;
                finally
                  HeldLock.Free;
                  Validator := nil;
                  if Assigned(Builder) then Builder.AbortBuild;
                  Builder := nil;
                  if Transaction.Active then Transaction.Rollback;
                  Connection.Connected := False;
                  for F := 0 to 1 do
                  begin
                    for M := 0 to 3 do
                    begin
                      BasePath := IncludeTrailingPathDelimiter(Directory) + Names[F] + Ext[M];
                      if FileExists(BasePath) and not DeleteFile(BasePath) then
                        raise Exception.Create('Cannot remove synthetic family member.');
                    end;
                    BasePath := IncludeTrailingPathDelimiter(Directory) + Names[F] +
                      '.DB.dbparadox.lock';
                    if FileExists(BasePath) and not DeleteFile(BasePath) then
                      raise Exception.Create('Cannot remove synthetic family lock.');
                  end;
                end;
                CheckBoth;
              end;
          end;

        begin
          OtherName := IncludeTrailingPathDelimiter(Directory) + 'Other.DB';
          OtherRows := [['1', '1', 'ab', 'x'], ['2', '2', 'ab', 'y'],
            ['3', '3', 'ab', 'x']];
          try
            LocalBuilder := TDBParadoxSecondaryFamilyStageBuilder.Create(
              DatabaseTemplate, PrimaryTemplate, Fields, 0, OtherRows, TestIndexes);
            LocalBuilder.BeginBuild(Directory, 'Other', ['.DB', '.PX', '.XG0', '.YG0']);
            for J := 0 to 3 do LocalBuilder.BuildMember(Directory, 'Other', Ext[J]);
            LocalBuilder.EndBuild;
            LocalBuilder.AbortBuild;
            LocalBuilder := nil;
            LocalValidator := TDBParadoxSecondaryFamilyValidator.Create(
              DatabaseTemplate, PrimaryTemplate, Fields, 0, OtherRows, TestIndexes);
            LocalValidator.Validate(Directory, 'Other', ['.DB', '.PX', '.XG0', '.YG0']);
            LocalValidator := nil;
            for A := 0 to 1 do
            begin
              Transaction.StartTransaction;
              Query.SQL.Text := 'UPDATE Synthetic SET Suffix = :s WHERE ID = :id';
              Query.ParamByName('s').AsString := 'z';
              Query.ParamByName('id').AsInteger := 2;
              MessageText := '';
              try
                Query.ExecSQL;
              except
                on E: EDBParadoxUnsupportedFeature do MessageText := E.Message;
              end;
              CheckTrue(Pos('field values that cannot be rebuilt losslessly',
                MessageText) > 0, MessageText);
              CheckTrue(Transaction.Active);
              Query.SQL.Text := 'UPDATE Other SET Suffix = :s WHERE ID = :id';
              if A = 0 then Query.ParamByName('s').AsString := 'z'
              else Query.ParamByName('s').AsString := 'q';
              Query.ParamByName('id').AsInteger := 2;
              Query.ExecSQL;
              CheckEquals(1, Query.RowsAffected);
              Query.SQL.Text := 'UPDATE Synthetic SET Suffix = :s WHERE ID = :id';
              Query.ParamByName('s').AsString := 'n';
              Query.ParamByName('id').AsInteger := 1;
              MessageText := '';
              try
                Query.ExecSQL;
              except
                on E: EDBParadoxUnsupportedFeature do MessageText := E.Message;
              end;
              CheckTrue(Pos('write transaction can modify only one table',
                MessageText) > 0, MessageText);
              CheckTrue(Transaction.Active);
              Query.SQL.Text := 'SELECT Suffix FROM Other WHERE ID = :id';
              Query.ParamByName('id').AsInteger := 2;
              Query.Open;
              CheckFalse(Query.EOF);
              if A = 0 then CheckEquals('z', Query.FieldByName('Suffix').AsString)
              else CheckEquals('q', Query.FieldByName('Suffix').AsString);
              Query.Close;
              Query.SQL.Text := 'UPDATE Other SET Suffix = :s WHERE ID = :id';
              if A = 0 then Query.ParamByName('s').AsString := 'w'
              else Query.ParamByName('s').AsString := 'r';
              Query.ParamByName('id').AsInteger := 3;
              Query.ExecSQL;
              CheckEquals(1, Query.RowsAffected);
              Query.SQL.Text := 'SELECT Suffix FROM Other WHERE ID = :id';
              Query.ParamByName('id').AsInteger := 3;
              Query.Open;
              CheckFalse(Query.EOF);
              if A = 0 then CheckEquals('w', Query.FieldByName('Suffix').AsString)
              else CheckEquals('r', Query.FieldByName('Suffix').AsString);
              Query.Close;
              if A = 0 then Transaction.Commit else Transaction.Rollback;
              Connection.Connected := False;
              CheckBoth;
              if A = 0 then
              begin
                ReadDBParadoxTable(OtherName, TableFields, TableRows, Size,
                  PrimaryCount, SortOrder);
                CheckEquals('intl850', SortOrder);
                CheckEquals(3, Length(TableRows));
                for J := 1 to 3 do
                begin
                  if J = 2 then
                    Expected := [$80,0,0,2, $80,0,0,2,
                      Ord('a'),Ord('b'),0,0, Ord('z'),0]
                  else if J = 3 then
                    Expected := [$80,0,0,3, $80,0,0,3,
                      Ord('a'),Ord('b'),0,0, Ord('w'),0]
                  else
                    Expected := [$80,0,0,Byte(J), $80,0,0,Byte(J),
                      Ord('a'),Ord('b'),0,0, Ord('x'),0];
                  CheckEquals(14, Length(TableRows[J-1].Data));
                  CheckTrue(CompareMem(@Expected[0], @TableRows[J-1].Data[0], 14));
                end;
                Data := LoadTestFileBytes(ChangeFileExt(OtherName, '.PX'));
                CheckEquals($1000, Length(Data));
                Expected := [$80,0,0,1, $80,1, $80,3, $80,0];
                CheckTrue(CompareMem(@Expected[0], @Data[$806], Length(Expected)));
                Data := LoadTestFileBytes(ChangeFileExt(OtherName, '.XG0'));
                CheckEquals($1000, Length(Data));
                for J := 1 to 3 do
                begin
                  IndexSuffix := Ord('x');
                  if J = 2 then IndexSuffix := Ord('z');
                  if J = 3 then IndexSuffix := Ord('w');
                  if Mode = 1 then Dec(IndexSuffix, 32);
                  Expected := [$80,0,0,Byte(J), IndexSuffix,0,
                    $80,0,0,Byte(J), $80,1];
                  CheckTrue(CompareMem(@Expected[0],
                    @Data[$806 + (J-1)*12], Length(Expected)));
                end;
                Data := LoadTestFileBytes(ChangeFileExt(OtherName, '.YG0'));
                CheckEquals($1000, Length(Data));
                IndexSuffix := Ord('x');
                if Mode = 1 then IndexSuffix := Ord('X');
                Expected := [$80,0,0,1, IndexSuffix,0, $80,0,0,1,
                  $80,1, $80,3, $80,0];
                CheckTrue(CompareMem(@Expected[0], @Data[$806], Length(Expected)));
                for J := 0 to 3 do
                  OtherSaved[J] := LoadTestFileBytes(
                    IncludeTrailingPathDelimiter(Directory) + 'Other' + Ext[J]);
              end
              else
                for J := 0 to 3 do
                begin
                  Data := LoadTestFileBytes(
                    IncludeTrailingPathDelimiter(Directory) + 'Other' + Ext[J]);
                  CheckEquals(Length(OtherSaved[J]), Length(Data));
                  CheckTrue(CompareMem(@OtherSaved[J][0], @Data[0], Length(Data)));
                end;
              Connection.Connected := True;
              Transaction.StartTransaction;
              Query.SQL.Text := 'SELECT Suffix FROM Other WHERE ID = :id';
              Query.ParamByName('id').AsInteger := 2;
              Query.Open;
              CheckFalse(Query.EOF);
              CheckEquals('z', Query.FieldByName('Suffix').AsString);
              Query.Close;
              Query.ParamByName('id').AsInteger := 3;
              Query.Open;
              CheckFalse(Query.EOF);
              CheckEquals('w', Query.FieldByName('Suffix').AsString);
              Query.Close;
              Transaction.Rollback;
              Connection.Connected := False;
              CheckBoth;
              for J := 0 to 3 do
              begin
                Data := LoadTestFileBytes(
                  IncludeTrailingPathDelimiter(Directory) + 'Other' + Ext[J]);
                CheckEquals(Length(OtherSaved[J]), Length(Data));
                CheckTrue(CompareMem(@OtherSaved[J][0], @Data[0], Length(Data)));
              end;
            end;
            for A := 0 to 1 do
            begin
              Connection.Connected := True;
              Transaction.StartTransaction;
              Query.SQL.Text := 'UPDATE Other SET Suffix = :s WHERE ID = :id';
              Query.ParamByName('s').AsString := 'q';
              Query.ParamByName('id').AsInteger := 2;
              Query.ExecSQL;
              CheckEquals(1, Query.RowsAffected);
              Query.SQL.Text := 'UPDATE Synthetic SET Suffix = :s WHERE ID = :id';
              Query.ParamByName('s').AsString := 'n';
              Query.ParamByName('id').AsInteger := 1;
              MessageText := '';
              try
                Query.ExecSQL;
              except
                on E: EDBParadoxUnsupportedFeature do MessageText := E.Message;
              end;
              CheckTrue(Pos('write transaction can modify only one table',
                MessageText) > 0, MessageText);
              CheckTrue(Transaction.Active);
              Query.SQL.Text := 'DELETE FROM Other WHERE ID = :id';
              Query.ParamByName('id').AsInteger := 3;
              Query.ExecSQL;
              CheckEquals(1, Query.RowsAffected);
              Query.SQL.Text := 'SELECT Suffix FROM Other WHERE ID = :id';
              Query.ParamByName('id').AsInteger := 2;
              Query.Open;
              CheckFalse(Query.EOF);
              CheckEquals('q', Query.FieldByName('Suffix').AsString);
              Query.Close;
              Query.ParamByName('id').AsInteger := 3;
              Query.Open;
              CheckTrue(Query.EOF);
              Query.Close;
              if A = 0 then Transaction.Rollback else Transaction.Commit;
              Connection.Connected := False;
              CheckBoth;
              if A = 0 then
                for J := 0 to 3 do
                begin
                  Data := LoadTestFileBytes(
                    IncludeTrailingPathDelimiter(Directory) + 'Other' + Ext[J]);
                  CheckEquals(Length(OtherSaved[J]), Length(Data));
                  CheckTrue(CompareMem(@OtherSaved[J][0], @Data[0], Length(Data)));
                end
              else
              begin
                ReadDBParadoxTable(OtherName, TableFields, TableRows, Size,
                  PrimaryCount, SortOrder);
                CheckEquals(2, Length(TableRows));
                for J := 1 to 2 do
                begin
                  IndexSuffix := Ord('x');
                  if J = 2 then IndexSuffix := Ord('q');
                  Expected := [$80,0,0,Byte(J), $80,0,0,Byte(J),
                    Ord('a'),Ord('b'),0,0, IndexSuffix,0];
                  CheckEquals(14, Length(TableRows[J-1].Data));
                  CheckTrue(CompareMem(@Expected[0], @TableRows[J-1].Data[0], 14));
                end;
                Data := LoadTestFileBytes(ChangeFileExt(OtherName, '.PX'));
                CheckEquals($1000, Length(Data));
                Expected := [$80,0,0,1, $80,1, $80,2, $80,0];
                CheckTrue(CompareMem(@Expected[0], @Data[$806], Length(Expected)));
                Data := LoadTestFileBytes(ChangeFileExt(OtherName, '.XG0'));
                CheckEquals($1000, Length(Data));
                for J := 1 to 2 do
                begin
                  IndexSuffix := Ord('x');
                  if J = 2 then IndexSuffix := Ord('q');
                  if Mode = 1 then Dec(IndexSuffix, 32);
                  Expected := [$80,0,0,Byte(J), IndexSuffix,0,
                    $80,0,0,Byte(J), $80,1];
                  CheckTrue(CompareMem(@Expected[0],
                    @Data[$806 + (J-1)*12], Length(Expected)));
                end;
                Data := LoadTestFileBytes(ChangeFileExt(OtherName, '.YG0'));
                CheckEquals($1000, Length(Data));
                IndexSuffix := Ord('x');
                if Mode = 1 then IndexSuffix := Ord('X');
                Expected := [$80,0,0,1, IndexSuffix,0, $80,0,0,1,
                  $80,1, $80,2, $80,0];
                CheckTrue(CompareMem(@Expected[0], @Data[$806], Length(Expected)));
                for J := 0 to 3 do
                  OtherSaved[J] := LoadTestFileBytes(
                    IncludeTrailingPathDelimiter(Directory) + 'Other' + Ext[J]);
              end;
              Connection.Connected := True;
              Transaction.StartTransaction;
              Query.SQL.Text := 'SELECT Suffix FROM Other WHERE ID = :id';
              Query.ParamByName('id').AsInteger := 2;
              Query.Open;
              CheckFalse(Query.EOF);
              if A = 0 then CheckEquals('z', Query.FieldByName('Suffix').AsString)
              else CheckEquals('q', Query.FieldByName('Suffix').AsString);
              Query.Close;
              Query.ParamByName('id').AsInteger := 3;
              Query.Open;
              if A = 0 then
              begin
                CheckFalse(Query.EOF);
                CheckEquals('w', Query.FieldByName('Suffix').AsString);
              end
              else CheckTrue(Query.EOF);
              Query.Close;
              Transaction.Rollback;
              Connection.Connected := False;
              CheckBoth;
              for J := 0 to 3 do
              begin
                Data := LoadTestFileBytes(
                  IncludeTrailingPathDelimiter(Directory) + 'Other' + Ext[J]);
                CheckEquals(Length(OtherSaved[J]), Length(Data));
                CheckTrue(CompareMem(@OtherSaved[J][0], @Data[0], Length(Data)));
              end;
            end;
            CheckEquals(3, ReadDBParadoxAutoIncrementCounter(OtherSaved[0]));
            for A := 0 to 1 do
            begin
              Connection.Connected := True;
              Transaction.StartTransaction;
              Query.SQL.Text := 'UPDATE Other SET Suffix = :s WHERE ID = :id';
              Query.ParamByName('s').AsString := 'p';
              Query.ParamByName('id').AsInteger := 2;
              Query.ExecSQL;
              CheckEquals(1, Query.RowsAffected);
              Query.SQL.Text := 'UPDATE Synthetic SET Suffix = :s WHERE ID = :id';
              Query.ParamByName('s').AsString := 'n';
              Query.ParamByName('id').AsInteger := 1;
              MessageText := '';
              try
                Query.ExecSQL;
              except
                on E: EDBParadoxUnsupportedFeature do MessageText := E.Message;
              end;
              CheckTrue(Pos('write transaction can modify only one table',
                MessageText) > 0, MessageText);
              CheckTrue(Transaction.Active);
              Query.SQL.Text := 'INSERT INTO Other (Reference, GroupKey, Suffix) ' +
                'VALUES (:ref, :g, :s)';
              Query.ParamByName('ref').AsInteger := 4;
              Query.ParamByName('g').AsString := 'ab';
              Query.ParamByName('s').AsString := 'm';
              Query.ExecSQL;
              CheckEquals(1, Query.RowsAffected);
              Query.SQL.Text := 'SELECT ID, Suffix FROM Other WHERE Reference = :ref';
              Query.ParamByName('ref').AsInteger := 4;
              Query.Open;
              CheckFalse(Query.EOF);
              CheckEquals(4, Query.FieldByName('ID').AsInteger);
              CheckEquals('m', Query.FieldByName('Suffix').AsString);
              Query.Next;
              CheckTrue(Query.EOF);
              Query.Close;
              Query.SQL.Text := 'SELECT Suffix FROM Other WHERE ID = :id';
              Query.ParamByName('id').AsInteger := 2;
              Query.Open;
              CheckFalse(Query.EOF);
              CheckEquals('p', Query.FieldByName('Suffix').AsString);
              Query.Close;
              if A = 0 then Transaction.Rollback else Transaction.Commit;
              Connection.Connected := False;
              CheckBoth;
              if A = 0 then
                for J := 0 to 3 do
                begin
                  Data := LoadTestFileBytes(
                    IncludeTrailingPathDelimiter(Directory) + 'Other' + Ext[J]);
                  CheckEquals(Length(OtherSaved[J]), Length(Data));
                  CheckTrue(CompareMem(@OtherSaved[J][0], @Data[0], Length(Data)));
                end
              else
              begin
                Data := LoadTestFileBytes(OtherName);
                CheckEquals(4, ReadDBParadoxAutoIncrementCounter(Data));
                ReadDBParadoxTable(OtherName, TableFields, TableRows, Size,
                  PrimaryCount, SortOrder);
                CheckEquals(3, Length(TableRows));
                for J := 1 to 3 do
                begin
                  N := J;
                  IndexSuffix := Ord('x');
                  if J = 2 then IndexSuffix := Ord('p');
                  if J = 3 then
                  begin
                    N := 4;
                    IndexSuffix := Ord('m');
                  end;
                  Expected := [$80,0,0,Byte(N), $80,0,0,Byte(N),
                    Ord('a'),Ord('b'),0,0, IndexSuffix,0];
                  CheckEquals(14, Length(TableRows[J-1].Data));
                  CheckTrue(CompareMem(@Expected[0], @TableRows[J-1].Data[0], 14));
                end;
                Data := LoadTestFileBytes(ChangeFileExt(OtherName, '.PX'));
                CheckEquals($1000, Length(Data));
                Expected := [$80,0,0,1, $80,1, $80,3, $80,0];
                CheckTrue(CompareMem(@Expected[0], @Data[$806], Length(Expected)));
                Data := LoadTestFileBytes(ChangeFileExt(OtherName, '.XG0'));
                CheckEquals($1000, Length(Data));
                for J := 1 to 3 do
                begin
                  N := J;
                  IndexSuffix := Ord('x');
                  if J = 2 then IndexSuffix := Ord('p');
                  if J = 3 then
                  begin
                    N := 4;
                    IndexSuffix := Ord('m');
                  end;
                  if Mode = 1 then Dec(IndexSuffix, 32);
                  Expected := [$80,0,0,Byte(N), IndexSuffix,0,
                    $80,0,0,Byte(N), $80,1];
                  CheckTrue(CompareMem(@Expected[0],
                    @Data[$806 + (J-1)*12], Length(Expected)));
                end;
                Data := LoadTestFileBytes(ChangeFileExt(OtherName, '.YG0'));
                CheckEquals($1000, Length(Data));
                IndexSuffix := Ord('x');
                if Mode = 1 then IndexSuffix := Ord('X');
                Expected := [$80,0,0,1, IndexSuffix,0, $80,0,0,1,
                  $80,1, $80,3, $80,0];
                CheckTrue(CompareMem(@Expected[0], @Data[$806], Length(Expected)));
                for J := 0 to 3 do
                  OtherSaved[J] := LoadTestFileBytes(
                    IncludeTrailingPathDelimiter(Directory) + 'Other' + Ext[J]);
              end;
              Connection.Connected := True;
              Transaction.StartTransaction;
              Query.SQL.Text := 'SELECT Suffix FROM Other WHERE ID = :id';
              Query.ParamByName('id').AsInteger := 2;
              Query.Open;
              CheckFalse(Query.EOF);
              if A = 0 then CheckEquals('q', Query.FieldByName('Suffix').AsString)
              else CheckEquals('p', Query.FieldByName('Suffix').AsString);
              Query.Close;
              Query.ParamByName('id').AsInteger := 4;
              Query.Open;
              if A = 0 then CheckTrue(Query.EOF)
              else
              begin
                CheckFalse(Query.EOF);
                CheckEquals('m', Query.FieldByName('Suffix').AsString);
              end;
              Query.Close;
              Transaction.Rollback;
              Connection.Connected := False;
              CheckBoth;
              for J := 0 to 3 do
              begin
                Data := LoadTestFileBytes(
                  IncludeTrailingPathDelimiter(Directory) + 'Other' + Ext[J]);
                CheckEquals(Length(OtherSaved[J]), Length(Data));
                CheckTrue(CompareMem(@OtherSaved[J][0], @Data[0], Length(Data)));
              end;
            end;
            ExerciseNewTransactionFamily;
          finally
            LocalValidator := nil;
            if Assigned(LocalBuilder) then LocalBuilder.AbortBuild;
            LocalBuilder := nil;
            if Transaction.Active then Transaction.Rollback;
            Connection.Connected := False;
            for J := 0 to 3 do
              if FileExists(IncludeTrailingPathDelimiter(Directory) + 'Other' + Ext[J])
                and not DeleteFile(IncludeTrailingPathDelimiter(Directory) +
                  'Other' + Ext[J]) then
                raise Exception.Create('Cannot remove synthetic Other member.');
            if FileExists(OtherName + '.dbparadox.lock') and
              not DeleteFile(OtherName + '.dbparadox.lock') then
              raise Exception.Create('Cannot remove synthetic Other lock.');
          end;
          CheckSaved;
        end;

      begin
        DataTemplate := Copy(Xg, 0, Length(Xg));
        WriteUInt16LE(DataTemplate, 0, 12);
        WriteUInt16LE(DataTemplate, $21, 4);
        WriteUInt16LE(DataTemplate, $23, 3);
        FillChar(DataTemplate[$78], Length(DataTemplate) - $78, 0);
        DataTemplate[$78] := $04; DataTemplate[$79] := 4;
        DataTemplate[$7A] := $01; DataTemplate[$7B] := 2;
        DataTemplate[$7C] := $16; DataTemplate[$7D] := 4;
        DataTemplate[$7E] := $03; DataTemplate[$7F] := 2;
        NameOffset := $78 + 4 * 2 + 4 + 4 * 4 + 261;
        WriteAscii(DataTemplate, NameOffset, 'Reference');
        WriteAscii(DataTemplate, NameOffset, 'Suffix');
        WriteAscii(DataTemplate, NameOffset, 'ID');
        WriteAscii(DataTemplate, NameOffset, 'Blk Num');
        Inc(NameOffset, 4 * SizeOf(Word));
        WriteAscii(DataTemplate, NameOffset, 'DBWINUS0');
        WriteAscii(DataTemplate, NameOffset, 'NonIndexed');
        TreeTemplate := Copy(Yg, 0, Length(Yg));
        WriteUInt16LE(TreeTemplate, 0, 16);
        WriteUInt16LE(TreeTemplate, $21, 3);
        WriteUInt16LE(TreeTemplate, $23, 3);
        FillChar(TreeTemplate[$58], Length(TreeTemplate) - $58, 0);
        TreeTemplate[$58] := $04; TreeTemplate[$59] := 4;
        TreeTemplate[$5A] := $01; TreeTemplate[$5B] := 2;
        TreeTemplate[$5C] := $16; TreeTemplate[$5D] := 4;
        SetLength(TestIndexes, 1);
        TestIndexes[0].DataExtension := '.XG0';
        TestIndexes[0].IndexExtension := '.YG0';
        TestIndexes[0].DataTemplate := DataTemplate;
        TestIndexes[0].IndexTemplate := TreeTemplate;
        TestIndexes[0].KeyFieldIndexes := [1, 3, 0];

        for EncodingCase := 0 to 1 do
        begin
          NameOffset := $78 + 4 * 6 + 4 + 261 +
            Length('ID') + 1 + Length('Reference') + 1 +
            Length('GroupKey') + 1 + Length('Suffix') + 1 + 4 * SizeOf(Word);
          if EncodingCase = 0 then
          begin
            ExpectedSort := 'ANSIINTL'; RawByte := $E4;
          end
          else
          begin
            ExpectedSort := 'intl850'; RawByte := $84;
          end;
          WriteAscii(DatabaseTemplate, NameOffset, AnsiString(ExpectedSort));
          TestRows := [['1', '1', WideChar($00E4), 'x'],
            ['2', '2', 'ab', 'y'], ['3', '3', 'ab', 'x']];
          if EncodingCase = 1 then TestRows[0][2] := WideChar($201E);
          TestBuilder := TDBParadoxSecondaryFamilyStageBuilder.Create(
            DatabaseTemplate, PrimaryTemplate, Fields, 0, TestRows, TestIndexes);
          TestValidator := TDBParadoxSecondaryFamilyValidator.Create(
            DatabaseTemplate, PrimaryTemplate, Fields, 0, TestRows, TestIndexes);
          TDBParadoxFamilyPublisher.Publish(MemberNames[0], TestBuilder, TestValidator);
          TestBuilder := nil;
          TestValidator := nil;
          CheckFamily(False);
          for K := 0 to 3 do Saved[K] := LoadTestFileBytes(MemberNames[K]);
          Connection := TDBParadoxConnection.Create(nil);
          Transaction := TSQLTransaction.Create(nil);
          Query := TSQLQuery.Create(nil);
          try
            Connection.DatabaseName := Directory;
            Connection.Transaction := Transaction;
            Transaction.Database := Connection;
            Transaction.Options := [stoExplicitStart];
            Query.SQLConnection := Connection;
            Query.SQLTransaction := Transaction;
            Transaction.StartTransaction;
            Query.SQL.Text := 'SELECT ID, GroupKey FROM Synthetic WHERE ID = :id';
            Query.ParamByName('id').AsInteger := 1;
            Query.Open;
            CheckFalse(Query.EOF);
            CheckTrue(Query.FieldByName('GroupKey').AsUnicodeString = WideChar($00E4));
            Query.Close;
            Transaction.Rollback;
            Connection.Connected := False;
            CheckSaved;

            Transaction.StartTransaction;
            Query.SQL.Text := 'UPDATE Synthetic SET Suffix = :s WHERE ID = :id';
            Query.ParamByName('s').AsString := 'z';
            Query.ParamByName('id').AsInteger := 2;
            ErrorText := '';
            try
              Query.ExecSQL;
            except
              on E: EDBParadoxUnsupportedFeature do ErrorText := E.Message;
            end;
            if EncodingCase = 1 then
            begin
              CheckTrue(Pos('field values that cannot be rebuilt losslessly',
                ErrorText) > 0, ErrorText);
              CheckTrue(Transaction.Active);
              Query.SQL.Text := 'SELECT GroupKey, Suffix FROM Synthetic WHERE ID = :id';
              Query.ParamByName('id').AsInteger := 1;
              Query.Open;
              CheckFalse(Query.EOF);
              CheckTrue(Query.FieldByName('GroupKey').AsUnicodeString =
                WideChar($00E4));
              Query.Close;
              Transaction.Commit;
              Connection.Connected := False;
              CheckSaved;
              Transaction.StartTransaction;
              Query.SQL.Text := 'UPDATE Synthetic SET Suffix = :s WHERE ID = :id';
              Query.ParamByName('s').AsString := 'z';
              Query.ParamByName('id').AsInteger := 2;
              ErrorText := '';
              try
                Query.ExecSQL;
              except
                on E: EDBParadoxUnsupportedFeature do ErrorText := E.Message;
              end;
              CheckTrue(Pos('field values that cannot be rebuilt losslessly',
                ErrorText) > 0, ErrorText);
              Transaction.Rollback;
            end
            else
            begin
              CheckEquals('', ErrorText);
              CheckEquals(1, Query.RowsAffected);
              RejectNonAsciiParameter;
              Query.SQL.Text := 'SELECT GroupKey, Suffix FROM Synthetic WHERE ID = :id';
              Query.ParamByName('id').AsInteger := 2;
              Query.Open;
              CheckFalse(Query.EOF);
              CheckEquals('z', Query.FieldByName('Suffix').AsString);
              Query.Close;
              Query.SQL.Text := 'UPDATE Synthetic SET Suffix = :s WHERE ID = :id';
              Query.ParamByName('s').AsString := 'w';
              Query.ParamByName('id').AsInteger := 1;
              Query.ExecSQL;
              CheckEquals(1, Query.RowsAffected);
              Transaction.Commit;
            end;
            Connection.Connected := False;
            if EncodingCase = 1 then CheckSaved;
            CheckFamily(EncodingCase = 0);
            for K := 0 to 3 do Saved[K] := LoadTestFileBytes(MemberNames[K]);
            Connection.Connected := True;
            Transaction.StartTransaction;
            Query.SQL.Text := 'SELECT GroupKey, Suffix FROM Synthetic WHERE ID = :id';
            Query.ParamByName('id').AsInteger := 1;
            Query.Open;
            CheckFalse(Query.EOF);
            CheckTrue(Query.FieldByName('GroupKey').AsUnicodeString = WideChar($00E4));
            Query.Close;
            Query.ParamByName('id').AsInteger := 2;
            Query.Open;
            CheckFalse(Query.EOF);
            if EncodingCase = 0 then
              CheckEquals('z', Query.FieldByName('Suffix').AsString)
            else
              CheckEquals('y', Query.FieldByName('Suffix').AsString);
            Query.Close;
            if EncodingCase = 0 then
            begin
              Query.SQL.Text := 'UPDATE Synthetic SET Suffix = :s WHERE ID = :id';
              Query.ParamByName('s').AsString := 'q';
              Query.ParamByName('id').AsInteger := 3;
              Query.ExecSQL;
              CheckEquals(1, Query.RowsAffected);
              RejectNonAsciiParameter;
              Query.SQL.Text := 'SELECT GroupKey, Suffix FROM Synthetic WHERE ID = :id';
              Query.ParamByName('id').AsInteger := 3;
              Query.Open;
              CheckFalse(Query.EOF);
              CheckEquals('ab', Query.FieldByName('GroupKey').AsString);
              CheckEquals('q', Query.FieldByName('Suffix').AsString);
              Query.Close;
              Query.SQL.Text := 'UPDATE Synthetic SET Suffix = :s WHERE ID = :id';
              Query.ParamByName('s').AsString := 'n';
              Query.ParamByName('id').AsInteger := 1;
              Query.ExecSQL;
              CheckEquals(1, Query.RowsAffected);
            end;
            Transaction.Rollback;
            Connection.Connected := False;
            CheckSaved;
            Connection.Connected := True;
            Transaction.StartTransaction;
            Query.SQL.Text := 'SELECT Suffix FROM Synthetic WHERE ID = :id';
            Query.ParamByName('id').AsInteger := 3;
            Query.Open;
            CheckFalse(Query.EOF);
            CheckEquals('x', Query.FieldByName('Suffix').AsString);
            Query.Close;
            Transaction.Rollback;
            Connection.Connected := False;
            CheckSaved;
            if EncodingCase = 1 then ExerciseSecondFamily;
          finally
            Query.Free;
            Transaction.Free;
            Connection.Free;
            TestValidator := nil;
            NameOffset := $78 + 4 * 6 + 4 + 261 +
              Length('ID') + 1 + Length('Reference') + 1 +
              Length('GroupKey') + 1 + Length('Suffix') + 1 + 4 * SizeOf(Word);
            FillChar(DatabaseTemplate[NameOffset], Length('ANSIINTL') + 1, 0);
          end;
        end;
      end;

    begin
      SetLength(PrefixRows, 200);
      for K := 0 to 199 do
      begin
        N := 200 - K;
        PrefixRows[K] := [UnicodeString(IntToStr(N)), '7',
          UnicodeString(GroupForID(N, False)), UnicodeString(SuffixForID(N))];
      end;
      PrefixBuilder := TDBParadoxSecondaryFamilyStageBuilder.Create(
        DatabaseTemplate, PrimaryTemplate, Fields, 0, PrefixRows, Indexes);
      PrefixValidator := TDBParadoxSecondaryFamilyValidator.Create(
        DatabaseTemplate, PrimaryTemplate, Fields, 0, PrefixRows, Indexes);
      TDBParadoxFamilyPublisher.Publish(MemberNames[0], PrefixBuilder,
        PrefixValidator);
      PrefixBuilder := nil;
      PrefixValidator := nil;
      CheckInventory(True);

      Connection := TDBParadoxConnection.Create(nil);
      Transaction := TSQLTransaction.Create(nil);
      Query := TSQLQuery.Create(nil);
      try
        Connection.DatabaseName := Directory;
        Connection.Transaction := Transaction;
        Transaction.Database := Connection;
        Transaction.Options := [stoExplicitStart];
        Query.SQLConnection := Connection;
        Query.SQLTransaction := Transaction;
        Transaction.StartTransaction;
        Query.SQL.Text := 'UPDATE Synthetic SET GroupKey = :g WHERE ID = :id';
        Query.ParamByName('g').AsString := 'AB';
        Query.ParamByName('id').AsInteger := 1;
        Query.ExecSQL;
        CheckEquals(1, Query.RowsAffected);
        Query.SQL.Text := 'DELETE FROM Synthetic WHERE ID = :id';
        Query.ParamByName('id').AsInteger := 2;
        Query.ExecSQL;
        CheckEquals(1, Query.RowsAffected);
        Query.SQL.Text := 'INSERT INTO Synthetic (Reference, GroupKey, Suffix) ' +
          'VALUES (:ref, :g, :s)';
        Query.ParamByName('ref').AsInteger := 7;
        Query.ParamByName('g').AsString := 'ab';
        Query.ParamByName('s').AsString := 'y';
        Query.ExecSQL;
        CheckEquals(1, Query.RowsAffected);
        Query.SQL.Text := 'SELECT ID FROM Synthetic WHERE ID = :id';
        Query.ParamByName('id').AsInteger := 201;
        Query.Open;
        CheckFalse(Query.EOF);
        CheckEquals(201, Query.FieldByName('ID').AsInteger);
        Query.Next;
        CheckTrue(Query.EOF);
        Query.Close;
        Transaction.Commit;
        Connection.Connected := False;
        CheckInventory(True);
        for K := 0 to 3 do
          Saved[K] := LoadTestFileBytes(MemberNames[K]);
        CheckEquals(201, ReadDBParadoxAutoIncrementCounter(Saved[0]));
        ReadDBParadoxTable(MemberNames[0], DbFields, DbRows, TableSize);
        CheckEquals(14, TableSize);
        CheckEquals(200, Length(DbRows));
        for K := 0 to 199 do
        begin
          if K = 0 then N := 1 else N := K + 2;
          RecordBytes := [$80,0,0,Byte(N), $80,0,0,7,
            Ord(GroupForID(N, True)[1]),Ord(GroupForID(N, True)[2]),0,0,
            Ord(SuffixForID(N)[1]),0];
          CheckEquals(14, Length(DbRows[K].Data));
          CheckTrue(CompareMem(@RecordBytes[0], @DbRows[K].Data[0], 14));
          CheckEquals((K div 144) + 1, DbRows[K].BlockNumber);
        end;
        PxBytes := Saved[1]; XgBytes := Saved[2]; YgBytes := Saved[3];
        CheckEquals($1000, Length(PxBytes));
        RecordBytes := [$80,0,0,1, $80,1, $80,144, $80,0,
          $80,0,0,146, $80,2, $80,56, $80,0];
        CheckTrue(CompareMem(@RecordBytes[0], @PxBytes[$806], Length(RecordBytes)));
        CheckEquals($2000, Length(XgBytes));
        CheckEquals($1000, Length(YgBytes));
        CheckEquals(3, Integer(XgBytes[$0C]));
        CheckEquals(3, Integer(YgBytes[6]));
        CheckEquals(1, Integer(YgBytes[$20]));

        IDCount := 0;
        if Mode = 0 then
        begin
          AddID(1); AddSequence(4, 196); AddSequence(8, 200);
          AddSequence(10, 194); AddSequence(6, 198);
          AddSequence(3, 195); AddSequence(7, 199);
          AddSequence(9, 197); AddSequence(5, 197); AddID(201);
        end
        else
        begin
          for K := 1 to 200 do
            if (K <> 2) and ((K mod 8) in [1, 2, 3, 4]) then AddID(K);
          for K := 1 to 200 do
            if (K mod 8) in [0, 5, 6, 7] then AddID(K);
          AddID(201);
        end;
        CheckEquals(200, IDCount);
        for BlockIndex := 0 to 2 do
        begin
          BlockCount := 82;
          if BlockIndex = 2 then BlockCount := 36;
          Offset := $800 + BlockIndex * $800;
          CheckEquals((BlockCount - 1) * 16,
            Integer(XgBytes[Offset + 4]) + (Integer(XgBytes[Offset + 5]) shl 8));
          for K := 0 to BlockCount - 1 do
          begin
            N := IDs[BlockIndex * 82 + K];
            Key := ExpectedKey(N);
            EntryOffset := Offset + 6 + K * 16;
            CheckTrue(CompareMem(@Key[0], @XgBytes[EntryOffset], 14));
            CheckEquals($80, Integer(XgBytes[EntryOffset + 14]));
            if N <= 145 then
              CheckEquals(1, Integer(XgBytes[EntryOffset + 15]))
            else
              CheckEquals(2, Integer(XgBytes[EntryOffset + 15]));
          end;
          Key := ExpectedKey(IDs[BlockIndex * 82]);
          EntryOffset := $806 + BlockIndex * 20;
          CheckTrue(CompareMem(@Key[0], @YgBytes[EntryOffset], 14));
          CheckEquals($80, Integer(YgBytes[EntryOffset + 14]));
          CheckEquals(BlockIndex + 1, Integer(YgBytes[EntryOffset + 15]));
          CheckEquals($80, Integer(YgBytes[EntryOffset + 16]));
          CheckEquals(BlockCount, Integer(YgBytes[EntryOffset + 17]));
          CheckEquals($80, Integer(YgBytes[EntryOffset + 18]));
          CheckEquals(0, Integer(YgBytes[EntryOffset + 19]));
        end;
        Connection.Connected := True;
        Transaction.StartTransaction;
        Query.SQL.Text := 'SELECT ID, GroupKey, Suffix FROM Synthetic WHERE ID = :id';
        Query.ParamByName('id').AsInteger := 1;
        Query.Open;
        CheckFalse(Query.EOF);
        CheckEquals('AB', Query.FieldByName('GroupKey').AsString);
        Query.Close;
        Query.ParamByName('id').AsInteger := 2;
        Query.Open;
        CheckTrue(Query.EOF);
        Query.Close;
        Query.ParamByName('id').AsInteger := 201;
        Query.Open;
        CheckFalse(Query.EOF);
        CheckEquals('ab', Query.FieldByName('GroupKey').AsString);
        CheckEquals('y', Query.FieldByName('Suffix').AsString);
        Query.Close;
        Query.SQL.Text := 'UPDATE Synthetic SET GroupKey = :g WHERE ID = :id';
        Query.ParamByName('g').AsString := 'Ab';
        Query.ParamByName('id').AsInteger := 3;
        Query.ExecSQL;
        CheckEquals(1, Query.RowsAffected);
        Query.SQL.Text := 'INSERT INTO Synthetic (Reference, GroupKey, Suffix) ' +
          'VALUES (:ref, :g, :s)';
        Query.ParamByName('ref').AsInteger := 7;
        Query.ParamByName('g').AsString := 'ab';
        Query.ParamByName('s').AsString := 'x';
        Query.ExecSQL;
        CheckEquals(1, Query.RowsAffected);
        Query.SQL.Text := 'SELECT ID FROM Synthetic WHERE ID = :id';
        Query.ParamByName('id').AsInteger := 202;
        Query.Open;
        CheckFalse(Query.EOF);
        CheckEquals(202, Query.FieldByName('ID').AsInteger);
        Query.Close;
        Transaction.Rollback;
        Connection.Connected := False;
        Connection.Connected := True;
        Transaction.StartTransaction;
        Query.SQL.Text := 'SELECT ID, GroupKey FROM Synthetic WHERE ID = :id';
        Query.ParamByName('id').AsInteger := 3;
        Query.Open;
        CheckFalse(Query.EOF);
        CheckEquals('aB', Query.FieldByName('GroupKey').AsString);
        Query.Next;
        CheckTrue(Query.EOF);
        Query.Close;
        Query.ParamByName('id').AsInteger := 202;
        Query.Open;
        CheckTrue(Query.EOF);
        Query.Close;
        Transaction.Rollback;
        Connection.Connected := False;
        CheckInventory(True);
        for K := 0 to 3 do
        begin
          Bytes := LoadTestFileBytes(MemberNames[K]);
          CheckEquals(Length(Saved[K]), Length(Bytes));
          CheckTrue(CompareMem(@Saved[K][0], @Bytes[0], Length(Bytes)));
        end;
      finally
        Query.Free;
        Transaction.Free;
        Connection.Free;
      end;
      ExerciseNonAsciiSQLDB;
      if Mode = 0 then
      begin
        ExerciseExistingNonAsciiSQLDB;
        ExerciseExistingNonAsciiMultiblock;
      end;
      ExerciseNonIndexedNonAscii;
    end;

  begin
    LockName := MemberNames[0] + '.dbparadox.lock';
    SeedRows := [['1', '1', 'old', 'o']];
    try
      Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
        DatabaseTemplate, PrimaryTemplate, Fields, 0, SeedRows, Indexes);
      Builder.BeginBuild(Directory, 'Synthetic', ['.DB', '.PX', '.XG0', '.YG0']);
      for J := 0 to 3 do
        Builder.BuildMember(Directory, 'Synthetic', Extensions[J]);
      Builder.EndBuild;
      Builder.AbortBuild;
      Builder := nil;
      SeedValidator := TDBParadoxSecondaryFamilyValidator.Create(
        DatabaseTemplate, PrimaryTemplate, Fields, 0, SeedRows, Indexes);
      SeedValidator.Validate(Directory, 'Synthetic', ['.DB', '.PX', '.XG0', '.YG0']);
      for J := 0 to 3 do
      begin
        SeedFiles[J] := LoadTestFileBytes(MemberNames[J]);
        CheckTrue((Length(SeedFiles[J]) <> Length(Original[J])) or
          not CompareMem(@SeedFiles[J][0], @Original[J][0], Length(SeedFiles[J])),
          'Old and new family members must differ.');
      end;
      CheckInventory(False);

      Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
        DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
      Validator := TDBParadoxSecondaryFamilyValidator.Create(
        DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
      CorruptValidatorObject := TCorruptStageValidator.Create(Validator, Directory);
      CorruptValidator := CorruptValidatorObject;
      MessageText := '';
      try
        TDBParadoxFamilyPublisher.Publish(MemberNames[0], Builder,
          CorruptValidator);
      except
        on E: EDBParadoxSecondaryIndexValidationError do
          MessageText := E.Message;
      end;
      CheckTrue(CorruptValidatorObject.Called);
      CheckTrue(Pos('incorrect boundary key or record count', MessageText) > 0,
        MessageText);
      CorruptValidator := nil;
      CheckInventory(True);
      for J := 0 to 3 do
      begin
        Actual := LoadTestFileBytes(MemberNames[J]);
        CheckEquals(Length(SeedFiles[J]), Length(Actual));
        CheckTrue(CompareMem(@SeedFiles[J][0], @Actual[0], Length(Actual)));
      end;

      for FaultCase := 0 to 1 do
      begin
        if FaultCase = 0 then FaultIndex := 0 else FaultIndex := 3;
        FaultObject := TTestFaultInjector.Create(dpeAfterReplacement, FaultIndex);
        Fault := FaultObject;
        MessageText := '';
        try
          TDBParadoxFamilyPublisher.Publish(MemberNames[0], Builder,
            Validator, Fault);
        except
          on E: EDBParadoxUncertainPublicationError do raise;
          on E: EDBParadoxPublicationError do MessageText := E.Message;
        end;
        CheckTrue(FaultObject.FFiredFirst, 'Replacement fault was not reached.');
        CheckTrue(Pos(Format('member %d.', [FaultIndex]), MessageText) > 0,
          MessageText);
        CheckTrue(Pos('all replaced members were restored', MessageText) > 0,
          MessageText);
        Fault := nil;
        CheckInventory(True);
        SeedValidator.Validate(Directory, 'Synthetic', ['.DB', '.PX', '.XG0', '.YG0']);
        for J := 0 to 3 do
        begin
          Actual := LoadTestFileBytes(MemberNames[J]);
          CheckEquals(Length(SeedFiles[J]), Length(Actual));
          CheckTrue(CompareMem(@SeedFiles[J][0], @Actual[0], Length(Actual)));
        end;
        ReadDBParadoxTable(MemberNames[0], ActualFields, ActualRows, RecordSize);
        Expected := [$80,0,0,1, $80,0,0,1, Ord('o'),Ord('l'),Ord('d'),0,
          Ord('o'),0];
        CheckEquals(14, RecordSize);
        CheckEquals(1, Length(ActualRows));
        CheckEquals(14, Length(ActualRows[0].Data));
        CheckTrue(CompareMem(@Expected[0], @ActualRows[0].Data[0], 14));
      end;

      TDBParadoxFamilyPublisher.Publish(MemberNames[0], Builder, Validator);
      CheckInventory(True);
      Validator.Validate(Directory, 'Synthetic', ['.DB', '.PX', '.XG0', '.YG0']);
      for J := 0 to 3 do
      begin
        Actual := LoadTestFileBytes(MemberNames[J]);
        CheckEquals(Length(Original[J]), Length(Actual));
        CheckTrue(CompareMem(@Original[J][0], @Actual[0], Length(Actual)));
      end;
      ReadDBParadoxTable(MemberNames[0], ActualFields, ActualRows, RecordSize);
      CheckEquals(200, Length(ActualRows));
      CheckEquals(14, RecordSize);
      for J := 0 to 199 do
      begin
        Expected := [$80,0,0,Byte(J + 1), $80,0,0,Byte(J + 1),
          Ord('a'),Ord('b'),$20,0, Ord('x'),0];
        CheckEquals(14, Length(ActualRows[J].Data));
        CheckTrue(CompareMem(@Expected[0], @ActualRows[J].Data[0], 14));
      end;
      ExerciseSQLDB;
      ExerciseSharedPrefix;
    finally
      CorruptValidator := nil;
      SeedValidator := nil;
      Fault := nil;
      Validator := nil;
      Builder := nil;
      for J := 0 to 3 do
        if FileExists(MemberNames[J]) and not DeleteFile(MemberNames[J]) then
          raise Exception.CreateFmt('Cannot remove synthetic %s.', [MemberNames[J]]);
      if FileExists(LockName) and not DeleteFile(LockName) then
        raise Exception.Create('Cannot remove synthetic lock.');
    end;
  end;

begin
  DatabaseTemplate := MakeSecondaryDatabaseTemplate;
  WriteUInt16LE(DatabaseTemplate, 0, 14);
  WriteUInt16LE(DatabaseTemplate, $21, 4);
  DatabaseTemplate[$78] := $16; DatabaseTemplate[$79] := 4;
  DatabaseTemplate[$7A] := $04; DatabaseTemplate[$7B] := 4;
  DatabaseTemplate[$7C] := $01; DatabaseTemplate[$7D] := 4;
  DatabaseTemplate[$7E] := $01; DatabaseTemplate[$7F] := 2;
  NamesOffset := $78 + 4 * 2 + 4 + 4 * 4;
  FillChar(DatabaseTemplate[NamesOffset], Length(DatabaseTemplate) - NamesOffset, 0);
  WriteAscii(DatabaseTemplate, NamesOffset, 'Synthetic');
  NamesOffset := $78 + 4 * 2 + 4 + 4 * 4 + 261;
  WriteAscii(DatabaseTemplate, NamesOffset, 'ID');
  WriteAscii(DatabaseTemplate, NamesOffset, 'Reference');
  WriteAscii(DatabaseTemplate, NamesOffset, 'GroupKey');
  WriteAscii(DatabaseTemplate, NamesOffset, 'Suffix');
  PrimaryTemplate := MakeSecondaryPrimaryIndexTemplate;
  PrimaryTemplate[$58] := $16;
  SetLength(Fields, 4);
  Fields[0].Name := 'ID'; Fields[0].TypeCode := $16; Fields[0].Length := 4;
  Fields[1].Name := 'Reference'; Fields[1].TypeCode := $04; Fields[1].Length := 4;
  Fields[2].Name := 'GroupKey'; Fields[2].TypeCode := $01; Fields[2].Length := 4;
  Fields[3].Name := 'Suffix'; Fields[3].TypeCode := $01; Fields[3].Length := 2;
  Xg := MakeXgTemplate(False, 'Mixed');
  WriteUInt16LE(Xg, 0, 16);
  WriteUInt16LE(Xg, $21, 5);
  WriteUInt16LE(Xg, $23, 4);
  Xg[$78] := $04; Xg[$79] := 4;
  Xg[$7A] := $01; Xg[$7B] := 4;
  Xg[$7C] := $01; Xg[$7D] := 2;
  Xg[$7E] := $16; Xg[$7F] := 4;
  Xg[$80] := $03; Xg[$81] := 2;
  NamesOffset := $78 + 5 * 2 + 4 + 5 * 4 + 261;
  FillChar(Xg[NamesOffset], Length(Xg) - NamesOffset, 0);
  WriteAscii(Xg, NamesOffset, 'Reference');
  WriteAscii(Xg, NamesOffset, 'GroupKey');
  WriteAscii(Xg, NamesOffset, 'Suffix');
  WriteAscii(Xg, NamesOffset, 'ID');
  WriteAscii(Xg, NamesOffset, 'Blk Num');
  SortOffset := NamesOffset + 5 * SizeOf(Word);
  NamesOffset := SortOffset;
  WriteAscii(Xg, NamesOffset, 'DBWINUS0');
  WriteAscii(Xg, NamesOffset, 'Mixed');
  Yg := MakeYgTemplate;
  WriteUInt16LE(Yg, 0, 20);
  WriteUInt16LE(Yg, $21, 4);
  WriteUInt16LE(Yg, $23, 4);
  Yg[$58] := $04; Yg[$59] := 4;
  Yg[$5A] := $01; Yg[$5B] := 4;
  Yg[$5C] := $01; Yg[$5D] := 2;
  Yg[$5E] := $16; Yg[$5F] := 4;
  SetLength(Indexes, 1);
  Indexes[0].DataExtension := '.XG0';
  Indexes[0].IndexExtension := '.YG0';
  Indexes[0].IndexTemplate := Yg;
  Indexes[0].KeyFieldIndexes := [1, 2, 3, 0];
  Directory := NewScratchDirectory;
  DataName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.XG0';
  IndexName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.YG0';
  MemberNames[0] := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  MemberNames[1] := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.PX';
  MemberNames[2] := DataName;
  MemberNames[3] := IndexName;
  try
    for Mode := 0 to 1 do
    begin
      Xg[$55] := Mode;
      for Sample := 0 to 2 do
      begin
        case Sample of
          0: Rows := [['97', '97', '', '']];
          1: Rows := [['97', '97', 'ab ', 'x']];
        else
          Rows := [['97', '97', WideChar($00E4), '']];
        end;
        Indexes[0].DataTemplate := Xg;
        Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
          DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
        try
          Refused := False;
          try
            Builder.BeginBuild(Directory, 'Synthetic', ['.DB', '.PX', '.XG0', '.YG0']);
          except
            on E: EDBParadoxUnsupportedSecondaryIndexFeature do Refused := True;
          end;
          if (Mode = 1) and (Sample = 2) then
          begin
            CheckTrue(Refused, 'Non-ASCII case folding must be refused.');
            CheckFalse(FileExists(IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB'));
            CheckFalse(FileExists(IncludeTrailingPathDelimiter(Directory) + 'Synthetic.PX'));
            CheckFalse(FileExists(DataName));
            CheckFalse(FileExists(IndexName));
            Continue;
          end;
          CheckFalse(Refused, 'Supported mixed keys should build.');
          Builder.BuildMember(Directory, 'Synthetic', '.XG0');
          Builder.BuildMember(Directory, 'Synthetic', '.YG0');
          case Sample of
            0: Expected := [$80,0,0,$61, 0,0,0,0, 0,0, $80,0,0,$61];
            1: if Mode = 0 then
                Expected := [$80,0,0,$61, Ord('a'),Ord('b'),$20,0,
                  Ord('x'),0, $80,0,0,$61]
              else
                Expected := [$80,0,0,$61, Ord('A'),Ord('B'),$20,0,
                  Ord('X'),0, $80,0,0,$61];
          else
            Expected := [$80,0,0,$61, $E4,0,0,0, 0,0, $80,0,0,$61];
          end;
          Actual := LoadTestFileBytes(DataName);
          for I := 0 to High(Expected) do
            CheckEquals(Integer(Expected[I]), Integer(Actual[$806 + I]));
          Actual := LoadTestFileBytes(IndexName);
          for I := 0 to High(Expected) do
            CheckEquals(Integer(Expected[I]), Integer(Actual[$806 + I]));
        finally
          Builder.AbortBuild;
          Builder := nil;
          if FileExists(DataName) and not DeleteFile(DataName) then
            raise Exception.Create('Cannot remove synthetic XG.');
          if FileExists(IndexName) and not DeleteFile(IndexName) then
            raise Exception.Create('Cannot remove synthetic YG.');
        end;
      end;
      SetLength(Rows, 200);
      for I := 0 to High(Rows) do
        Rows[I] := [UnicodeString(IntToStr(200 - I)),
          UnicodeString(IntToStr(200 - I)), 'ab ', 'x'];
      Indexes[0].DataTemplate := Xg;
      Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
        DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
      try
        Builder.BeginBuild(Directory, 'Synthetic', ['.DB', '.PX', '.XG0', '.YG0']);
        Builder.BuildMember(Directory, 'Synthetic', '.XG0');
        Builder.BuildMember(Directory, 'Synthetic', '.YG0');
        MultiXg := LoadTestFileBytes(DataName);
        MultiYg := LoadTestFileBytes(IndexName);
        CheckEquals($800 + 3 * $800, Length(MultiXg));
        CheckEquals(3, Integer(MultiXg[$0C]));
        CheckEquals($1000, Length(MultiYg));
        CheckEquals(1, Integer(MultiYg[$20]));
        CheckEquals(3, Integer(MultiYg[6]));
        for Block := 0 to 2 do
        begin
          Count := 82;
          if Block = 2 then Count := 36;
          FirstValue := Block * 82 + 1;
          LastValue := FirstValue + Count - 1;
          Offset := $800 + Block * $800;
          CheckEquals((Count - 1) * 16,
            Integer(MultiXg[Offset + 4]) + (Integer(MultiXg[Offset + 5]) shl 8));
          for I := 0 to 1 do
          begin
            if I = 0 then Sample := FirstValue else Sample := LastValue;
            if Mode = 0 then
              Expected := [$80,0,0,Byte(Sample), Ord('a'),Ord('b'),$20,0,
                Ord('x'),0, $80,0,0,Byte(Sample)]
            else
              Expected := [$80,0,0,Byte(Sample), Ord('A'),Ord('B'),$20,0,
                Ord('X'),0, $80,0,0,Byte(Sample)];
            if I = 0 then
            begin
              CheckTrue(CompareMem(@Expected[0], @MultiXg[Offset + 6], 14));
              CheckTrue(CompareMem(@Expected[0],
                @MultiYg[$806 + Block * 20], 14));
            end
            else
              CheckTrue(CompareMem(@Expected[0],
                @MultiXg[Offset + 6 + (Count - 1) * 16], 14));
          end;
          Offset := $806 + Block * 20;
          CheckEquals($80, Integer(MultiYg[Offset + 14]));
          CheckEquals(Block + 1, Integer(MultiYg[Offset + 15]));
          CheckEquals($80, Integer(MultiYg[Offset + 16]));
          CheckEquals(Count, Integer(MultiYg[Offset + 17]));
          CheckEquals($80, Integer(MultiYg[Offset + 18]));
          CheckEquals(0, Integer(MultiYg[Offset + 19]));
        end;
        CheckFalse(FileExists(IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB'));
        CheckFalse(FileExists(IncludeTrailingPathDelimiter(Directory) + 'Synthetic.PX'));
        Builder.BuildMember(Directory, 'Synthetic', '.DB');
        Builder.BuildMember(Directory, 'Synthetic', '.PX');
        Builder.EndBuild;
        ReadDBParadoxTable(MemberNames[0], ActualFields, ActualRows, RecordSize);
        CheckEquals(14, RecordSize);
        CheckEquals(4, Length(ActualFields));
        CheckEquals(200, Length(ActualRows));
        for I := 0 to 199 do
        begin
          Expected := [$80,0,0,Byte(I + 1), $80,0,0,Byte(I + 1),
            Ord('a'),Ord('b'),$20,0, Ord('x'),0];
          CheckEquals(14, Length(ActualRows[I].Data));
          CheckTrue(CompareMem(@Expected[0], @ActualRows[I].Data[0], 14));
          CheckEquals((I div 144) + 1, ActualRows[I].BlockNumber);
        end;
        PrimaryBytes := LoadTestFileBytes(MemberNames[1]);
        CheckEquals($1000, Length(PrimaryBytes));
        CheckEquals(2, Integer(PrimaryBytes[6]));
        CheckEquals(1, Integer(PrimaryBytes[$20]));
        Expected := [$80,0,0,1, $80,1, $80,144, $80,0,
          $80,0,0,145, $80,2, $80,56, $80,0];
        CheckTrue(CompareMem(@Expected[0], @PrimaryBytes[$806], Length(Expected)));
        Validator := TDBParadoxSecondaryFamilyValidator.Create(
          DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
        Validator.Validate(Directory, 'Synthetic', ['.DB', '.PX', '.XG0', '.YG0']);
        for MemberIndex := 0 to 3 do
          Original[MemberIndex] := LoadTestFileBytes(MemberNames[MemberIndex]);
        for CaseIndex := 0 to 3 do
        begin
          Corrupt := Copy(Original[CaseIndex], 0, Length(Original[CaseIndex]));
          case CaseIndex of
            0: Offset := $806 + 8;
            1: Offset := $806 + 10 + 3;
            2: Offset := $800 + 2 * $800 + 6 + 35 * 16 + 13;
          else
            Offset := $806 + 20 + 15;
          end;
          Corrupt[Offset] := Corrupt[Offset] xor 1;
          WriteBytesFile(MemberNames[CaseIndex], Corrupt);
          Diagnostic := '';
          try
            Validator.Validate(Directory, 'Synthetic',
              ['.DB', '.PX', '.XG0', '.YG0']);
          except
            on E: EDBParadoxSecondaryFamilyValidationError do
              Diagnostic := E.Message;
            on E: EDBParadoxSecondaryIndexValidationError do
              Diagnostic := E.Message;
          end;
          case CaseIndex of
            0: CheckTrue(Pos('staged .DB differs', Diagnostic) > 0, Diagnostic);
            1: CheckTrue(Pos('staged .PX differs', Diagnostic) > 0, Diagnostic);
            2: CheckTrue(Pos('Staged member .XG0 differs', Diagnostic) > 0,
              Diagnostic);
            3: CheckTrue(Pos('incorrect boundary key or record count', Diagnostic) > 0,
              Diagnostic);
          end;
          for MemberIndex := 0 to 3 do
          begin
            Actual := LoadTestFileBytes(MemberNames[MemberIndex]);
            if MemberIndex = CaseIndex then
            begin
              CheckEquals(Length(Corrupt), Length(Actual));
              CheckTrue(CompareMem(@Corrupt[0], @Actual[0], Length(Actual)));
            end
            else
            begin
              CheckEquals(Length(Original[MemberIndex]), Length(Actual));
              CheckTrue(CompareMem(@Original[MemberIndex][0], @Actual[0],
                Length(Actual)));
            end;
          end;
          WriteBytesFile(MemberNames[CaseIndex], Original[CaseIndex]);
          Validator.Validate(Directory, 'Synthetic',
            ['.DB', '.PX', '.XG0', '.YG0']);
        end;
      finally
        Validator := nil;
        Builder.AbortBuild;
        Builder := nil;
        for MemberIndex := 0 to 3 do
          if FileExists(MemberNames[MemberIndex]) and
            not DeleteFile(MemberNames[MemberIndex]) then
            raise Exception.CreateFmt('Cannot remove synthetic %s.',
              [MemberNames[MemberIndex]]);
      end;
      ExercisePublication;
      if Mode = 1 then
      begin
        Rows[199][2] := WideChar($00E4);
        Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
          DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
        try
          Refused := False;
          try
            Builder.BeginBuild(Directory, 'Synthetic', ['.DB', '.PX', '.XG0', '.YG0']);
          except
            on E: EDBParadoxUnsupportedSecondaryIndexFeature do Refused := True;
          end;
          CheckTrue(Refused, 'Multiblock non-ASCII case folding must be refused.');
          CheckFalse(FileExists(DataName));
          CheckFalse(FileExists(IndexName));
        finally
          Builder.AbortBuild;
          Builder := nil;
        end;
      end;
      NamesOffset := SortOffset;
      FillChar(Xg[NamesOffset], Length(Xg) - NamesOffset, 0);
      WriteAscii(Xg, NamesOffset, 'intl');
      WriteAscii(Xg, NamesOffset, 'Mixed');
      Indexes[0].DataTemplate := Xg;
      Rows := [['97', '97', 'ab ', 'x']];
      Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
        DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
      try
        Refused := False;
        try
          Builder.BeginBuild(Directory, 'Synthetic', ['.DB', '.PX', '.XG0', '.YG0']);
        except
          on E: EDBParadoxUnsupportedSecondaryIndexFeature do
            Refused := Pos('intl', E.Message) > 0;
        end;
        CheckTrue(Refused, 'The intl template must be refused in both modes.');
        CheckFalse(FileExists(IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB'));
        CheckFalse(FileExists(IncludeTrailingPathDelimiter(Directory) + 'Synthetic.PX'));
        CheckFalse(FileExists(DataName));
        CheckFalse(FileExists(IndexName));
      finally
        Builder.AbortBuild;
        Builder := nil;
      end;
      NamesOffset := SortOffset;
      FillChar(Xg[NamesOffset], Length(Xg) - NamesOffset, 0);
      WriteAscii(Xg, NamesOffset, 'DBWINUS0');
      WriteAscii(Xg, NamesOffset, 'Mixed');
    end;
  finally
    if not RemoveDir(Directory) then
      raise Exception.Create('Cannot remove synthetic stage directory.');
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  SecondaryAdapterRejectsCaseInsensitiveAlphaPrimaryKey;
var
  Builder: IDBParadoxFamilyStageBuilder;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Indexes: TDBParadoxSecondaryFamilyIndexes;
  DatabaseTemplate, PrimaryTemplate: TBytes;
  Rejected: Boolean;
  KeyPosition, FieldIndex, NamesOffset: SizeInt;
begin
  DatabaseTemplate := MakeSecondaryDatabaseTemplate;
  DatabaseTemplate[$78] := $01;
  PrimaryTemplate := MakeSecondaryPrimaryIndexTemplate;
  PrimaryTemplate[$58] := $01;
  SetLength(Fields, 3);
  Fields[0].Name := 'ID'; Fields[0].TypeCode := $01; Fields[0].Length := 4;
  Fields[1].Name := 'GroupKey'; Fields[1].TypeCode := $01; Fields[1].Length := 20;
  Fields[2].Name := 'Suffix'; Fields[2].TypeCode := $01; Fields[2].Length := 8;
  Rows := [['Abc', 'Alpha', 'B'], ['abc', 'alpha', 'A']];
  SetLength(Indexes, 1);
  Indexes[0].DataExtension := '.XG0';
  Indexes[0].IndexExtension := '.YG0';
  Indexes[0].DataTemplate := MakeXgTemplate(True, 'GrpI');
  Indexes[0].DataTemplate[$7C] := $01;
  Indexes[0].IndexTemplate := MakeYgTemplate;
  Indexes[0].IndexTemplate[$5C] := $01;
  Indexes[0].KeyFieldIndexes := [1, 2, 0];

  for KeyPosition := 0 to 1 do
  begin
    if KeyPosition = 1 then
    begin
      Indexes[0].KeyFieldIndexes := [0, 1, 2];
      for FieldIndex := 0 to 2 do
      begin
        Indexes[0].DataTemplate[$78 + FieldIndex * 2] := $01;
        Indexes[0].DataTemplate[$79 + FieldIndex * 2] :=
          Fields[Indexes[0].KeyFieldIndexes[FieldIndex]].Length;
        Indexes[0].IndexTemplate[$58 + FieldIndex * 2] := $01;
        Indexes[0].IndexTemplate[$59 + FieldIndex * 2] :=
          Fields[Indexes[0].KeyFieldIndexes[FieldIndex]].Length;
      end;
      NamesOffset := $78 + 4 * 2 + 4 + 4 * 4 + 261;
      FillChar(Indexes[0].DataTemplate[NamesOffset],
        Length(Indexes[0].DataTemplate) - NamesOffset, 0);
      WriteAscii(Indexes[0].DataTemplate, NamesOffset, 'ID');
      WriteAscii(Indexes[0].DataTemplate, NamesOffset, 'GroupKey');
      WriteAscii(Indexes[0].DataTemplate, NamesOffset, 'Suffix');
      WriteAscii(Indexes[0].DataTemplate, NamesOffset, 'Blk Num');
      Inc(NamesOffset, 4 * SizeOf(Word));
      WriteAscii(Indexes[0].DataTemplate, NamesOffset, 'DBWINUS0');
      WriteAscii(Indexes[0].DataTemplate, NamesOffset, 'GrpI');
    end;
    Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
      DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
    Rejected := False;
    try
      try
        Builder.BeginBuild(GetTempDir(False), 'Synthetic',
          ['.DB', '.PX', '.XG0', '.YG0']);
      except
        on E: EDBParadoxSecondaryFamilyValidationError do
          Rejected := Pos('primary', LowerCase(E.Message)) > 0;
      end;
      CheckTrue(Rejected, 'Case-insensitive indexes must not fold alpha primary keys.');
    finally
      Builder.AbortBuild;
      Builder := nil;
    end;
  end;

  Indexes[0].DataTemplate[$55] := 0;
  Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
    DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
  try
    Builder.BeginBuild(GetTempDir(False), 'Synthetic',
      ['.DB', '.PX', '.XG0', '.YG0']);
  finally
    Builder.AbortBuild;
    Builder := nil;
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  SecondaryAdapterPublishesCaseInsensitiveAlphaPrimaryKeyWithComparator;
var
  Directory, TableFileName: string;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Indexes: TDBParadoxSecondaryFamilyIndexes;
  DatabaseTemplate, PrimaryTemplate: TBytes;
  Factory: TDBParadoxComparatorFactory;
  Offset: SizeInt;
  ActualFields: TDBParadoxFileFields;
  ActualRows: TDBParadoxFileRows;
  RecordSize: Integer;
  IndexData: TBytes;
  NamesOffset: SizeInt;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  DatabaseTemplate := MakeSecondaryDatabaseTemplate;
  DatabaseTemplate[$78] := $01;
  Offset := $78 + 3 * 6 + 4 + 261 + Length('ID') + 1 +
    Length('GroupKey') + 1 + Length('Suffix') + 1 + 3 * SizeOf(Word);
  WriteAscii(DatabaseTemplate, Offset, 'ascii');
  PrimaryTemplate := MakeSecondaryPrimaryIndexTemplate;
  PrimaryTemplate[$58] := $01;
  SetLength(Fields, 3);
  Fields[0].Name := 'ID'; Fields[0].TypeCode := $01; Fields[0].Length := 4;
  Fields[1].Name := 'GroupKey'; Fields[1].TypeCode := $01; Fields[1].Length := 20;
  Fields[2].Name := 'Suffix'; Fields[2].TypeCode := $01; Fields[2].Length := 8;
  Rows := [['Abc', 'Alpha', 'B'], ['abc', 'alpha', 'A']];
  SetLength(Indexes, 1);
  Indexes[0].DataExtension := '.XG0';
  Indexes[0].IndexExtension := '.YG0';
  Indexes[0].DataTemplate := MakeXgTemplate(True, 'GrpI');
  Indexes[0].DataTemplate[$7C] := $01;
  NamesOffset := $78 + 4 * 2 + 4 + 4 * 4 + 261 +
    Length('GroupKey') + 1 + Length('Suffix') + 1 + Length('ID') + 1 +
    Length('Blk Num') + 1 + 4 * SizeOf(Word);
  FillChar(Indexes[0].DataTemplate[NamesOffset], 32, 0);
  WriteAscii(Indexes[0].DataTemplate, NamesOffset, 'ascii');
  WriteAscii(Indexes[0].DataTemplate, NamesOffset, 'GrpI');
  Indexes[0].IndexTemplate := MakeYgTemplate;
  Indexes[0].IndexTemplate[$5C] := $01;
  Indexes[0].KeyFieldIndexes := [1, 2, 0];
  Factory := TDBParadoxComparatorFactory.Create;
  try
    Factory.RegisterComparatorForSortOrder('ascii',
      TDBParadoxAsciiComparator.Create);
    Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(DatabaseTemplate,
      PrimaryTemplate, Fields, 0, Rows, Indexes, nil, 437, Factory);
    Builder.BeginBuild(Directory, 'Synthetic',
      ['.DB', '.PX', '.XG0', '.YG0']);
    for RecordSize := 0 to 3 do
      case RecordSize of
        0: Builder.BuildMember(Directory, 'Synthetic', '.DB');
        1: Builder.BuildMember(Directory, 'Synthetic', '.PX');
        2: Builder.BuildMember(Directory, 'Synthetic', '.XG0');
        3: Builder.BuildMember(Directory, 'Synthetic', '.YG0');
      end;
    Builder.EndBuild;
    Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(DatabaseTemplate,
      PrimaryTemplate, Fields, 0, Rows, Indexes, nil, 437, Factory);
    Validator := TDBParadoxSecondaryFamilyValidator.Create(DatabaseTemplate,
      PrimaryTemplate, Fields, 0, Rows, Indexes, nil, 437, Factory);
    TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator);
    Builder := nil;
    Validator := nil;
    ReadDBParadoxTable(TableFileName, ActualFields, ActualRows, RecordSize);
    CheckEquals(2, Length(ActualRows));
    CheckEquals(Ord('A'), ActualRows[0].Data[0]);
    CheckEquals(Ord('a'), ActualRows[1].Data[0]);
    IndexData := LoadTestFileBytes(ChangeFileExt(TableFileName, '.XG0'));
    CheckEquals(Ord('a'), IndexData[$800 + 6]);
    CheckEquals(Ord('A'), IndexData[$800 + 6 + 20]);
  finally
    Validator := nil;
    Builder := nil;
    Factory.Free;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  SecondaryAdapterRejectsTruncatedKeyDescriptors;
var
  Builder: IDBParadoxFamilyStageBuilder;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Indexes: TDBParadoxSecondaryFamilyIndexes;
  DatabaseTemplate, PrimaryTemplate: TBytes;
  FieldIndex, TruncationCase: Integer;
  Rejected: Boolean;
begin
  DatabaseTemplate := MakeSecondaryDatabaseTemplate;
  PrimaryTemplate := MakeSecondaryPrimaryIndexTemplate;
  SetLength(Fields, 5);
  for FieldIndex := 0 to High(Fields) do
  begin
    Fields[FieldIndex].Name := 'Field' + IntToStr(FieldIndex);
    Fields[FieldIndex].TypeCode := $01;
    Fields[FieldIndex].Length := 4;
  end;
  Rows := nil;
  SetLength(Indexes, 1);
  Indexes[0].DataExtension := '.XG0';
  Indexes[0].IndexExtension := '.YG0';
  Indexes[0].DataTemplate := MakeXgTemplate(False, 'Grp');
  WriteUInt16LE(Indexes[0].DataTemplate, $21, 6);
  WriteUInt16LE(Indexes[0].DataTemplate, $23, 5);
  for FieldIndex := 0 to 3 do
  begin
    Indexes[0].DataTemplate[$78 + FieldIndex * 2] := $01;
    Indexes[0].DataTemplate[$79 + FieldIndex * 2] := 4;
  end;
  Indexes[0].IndexTemplate := MakeYgTemplate;
  Indexes[0].KeyFieldIndexes := [0, 1, 2, 3, 4];
  for TruncationCase := 0 to 1 do
  begin
    if TruncationCase = 0 then
      SetLength(Indexes[0].DataTemplate, $80)
    else
    begin
      SetLength(Indexes[0].DataTemplate, $800);
      WriteUInt16LE(Indexes[0].DataTemplate, 2, $80);
    end;
    Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
      DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
    Rejected := False;
    try
      try
        Builder.BeginBuild(GetTempDir(False), 'Synthetic',
          ['.DB', '.PX', '.XG0', '.YG0']);
      except
        on E: EDBParadoxSecondaryFamilyValidationError do
          Rejected := Pos('truncated', LowerCase(E.Message)) > 0;
      end;
      CheckTrue(Rejected, 'Truncated XG key descriptors must be rejected explicitly.');
    finally
      Builder.AbortBuild;
      Builder := nil;
    end;
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  SecondaryAdapterPublishesAndRecoversNineFileMemoFamily;
const
  Note = 'A memo longer than the inline leader';
  Names: AnsiString = 'ID'#0'GroupKey'#0'Suffix'#0'Note'#0;
var
  Directory, TableFileName, MemoFileName: string;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Indexes: TDBParadoxSecondaryFamilyIndexes;
  DatabaseTemplate, PrimaryTemplate, MemoFile: TBytes;
  Snapshot: TDBParadoxFamilySnapshot;
  ActualFields: TDBParadoxFileFields;
  ActualRows: TDBParadoxFileRows;
  Index, RecordSize: Integer;
  Fault: IDBParadoxPublicationFaultInjector;
  Tx: TSQLTransaction;
  Connection: TDBParadoxConnection;
  Query: TSQLQuery;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  MemoFileName := ChangeFileExt(TableFileName, '.MB');
  DatabaseTemplate := MakeSecondaryDatabaseTemplate;
  WriteUInt16LE(DatabaseTemplate, 0, 52);
  WriteUInt16LE(DatabaseTemplate, $21, 4);
  DatabaseTemplate[$7E] := $0C;
  DatabaseTemplate[$7F] := 20;
  Move('Synthetic'#0, DatabaseTemplate[$78 + 4 * 6 + 4], Length('Synthetic') + 1);
  Move(Names[1], DatabaseTemplate[$78 + 4 * 6 + 4 + 261], Length(Names));
  PrimaryTemplate := MakeSecondaryPrimaryIndexTemplate;
  SetLength(Fields, 4);
  Fields[0].Name := 'ID'; Fields[0].TypeCode := $04; Fields[0].Length := 4;
  Fields[1].Name := 'GroupKey'; Fields[1].TypeCode := $01; Fields[1].Length := 20;
  Fields[2].Name := 'Suffix'; Fields[2].TypeCode := $01; Fields[2].Length := 8;
  Fields[3].Name := 'Note'; Fields[3].TypeCode := $0C; Fields[3].Length := 20;
  Rows := [['1', 'Alpha', 'A', Note], ['2', 'Beta', 'B', '']];
  SetLength(Indexes, 3);
  for Index := 0 to 1 do
  begin
    Indexes[Index].DataExtension := '.XG' + IntToStr(Index);
    Indexes[Index].IndexExtension := '.YG' + IntToStr(Index);
    if Index = 0 then
      Indexes[Index].DataTemplate := MakeXgTemplate(False, 'GrpC')
    else
      Indexes[Index].DataTemplate := MakeXgTemplate(True, 'GrpI');
    Indexes[Index].IndexTemplate := MakeYgTemplate;
    Indexes[Index].KeyFieldIndexes := [1, 2, 0];
  end;
  Indexes[2].DataExtension := '.X02';
  Indexes[2].IndexExtension := '.Y02';
  Indexes[2].DataTemplate := MakeClassicX02Template;
  Indexes[2].IndexTemplate := MakeClassicY02Template;
  Indexes[2].KeyFieldIndexes := [1, 0];
  try
    WriteBytesFile(TableFileName, DatabaseTemplate);
    WriteBytesFile(ChangeFileExt(TableFileName, '.PX'), PrimaryTemplate);
    for Index := 0 to High(Indexes) do
    begin
      WriteBytesFile(ChangeFileExt(TableFileName, Indexes[Index].DataExtension),
        Indexes[Index].DataTemplate);
      WriteBytesFile(ChangeFileExt(TableFileName, Indexes[Index].IndexExtension),
        Indexes[Index].IndexTemplate);
    end;
    MemoFile := NewDBParadoxMemoImage(0);
    Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
      DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes, MemoFile);
    Validator := TDBParadoxSecondaryFamilyValidator.Create(
      DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes, MemoFile);
    TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator);
    TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator);
    Fault := TTestFaultInjector.Create(dpeBeforeCleanup, -1);
    try
      TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator, Fault);
      Fail('Expected cleanup interruption after commit');
    except
      on E: EDBParadoxPublishedCleanupError do ;
    end;
    TDBParadoxFamilyJournal.Recover(TableFileName);
    Snapshot := TDBParadoxFamilySnapshot.Capture(TableFileName);
    try
      CheckEquals(9, Snapshot.MemberCount);
      CheckEquals(3, Length(Snapshot.CopySecondaryIndexes));
      CheckTrue(Snapshot.HasMemoFile);
      CheckTrue(Snapshot.MatchesCurrentFiles);
    finally
      Snapshot.Free;
    end;
    ReadDBParadoxTable(TableFileName, ActualFields, ActualRows, RecordSize);
    CheckEquals(52, RecordSize);
    CheckEquals(Note, string(DecodeDBParadoxMemoText(ReadDBParadoxMemo(
      MemoFileName, 0, Copy(ActualRows[0].Data, ActualFields[3].Offset, 20)))));
    Connection := TDBParadoxConnection.Create(nil);
    Tx := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    try
      Connection.DatabaseName := Directory;
      Connection.Transaction := Tx;
      Tx.Database := Connection;
      Tx.Options := [stoExplicitStart];
      Query.Database := Connection;
      Query.Transaction := Tx;
      Connection.Open;
      Tx.StartTransaction;
      Query.SQL.Text := 'UPDATE Synthetic SET Note = :m WHERE ID = :id';
      Query.ParamByName('m').AsMemo := Note + ' updated';
      Query.ParamByName('id').AsInteger := 1;
      Query.ExecSQL;
      Tx.Commit;
      Tx.StartTransaction;
      Query.SQL.Text := 'SELECT Note FROM Synthetic WHERE ID = :id';
      Query.ParamByName('id').AsInteger := 1;
      Query.Open;
      CheckEquals(Note + ' updated', Query.Fields[0].AsString);
      Tx.Rollback;
    finally
      Query.Free;
      Tx.Free;
      Connection.Free;
    end;
  finally
    Validator := nil;
    Builder := nil;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.SQLDBStrictCodePageRejectsAmbiguousSort;
var
  Directory, TableFileName: string;
  DatabaseTemplate, IndexTemplate, Current: TBytes;
  Fields: TDBParadoxRecordFields;
  Built: TDBParadoxBuiltFiles;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Offset: SizeInt;
  Rejected: Boolean;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  DatabaseTemplate := MakePrimaryDatabaseTemplate;
  IndexTemplate := MakePrimaryIndexTemplate;
  Offset := $78 + 2 * 6 + 4 + 261 + Length('ID') + 1 +
    Length('Label') + 1 + 2 * SizeOf(Word);
  WriteAscii(DatabaseTemplate, Offset, 'unknown');
  Fields := MakePrimaryFields;
  Built := BuildDBParadoxTableFiles(DatabaseTemplate, IndexTemplate, Fields,
    0, [['1', 'Old']]);
  Connection := nil;
  Transaction := nil;
  Query := nil;
  try
    WriteBytesFile(TableFileName, Built.DatabaseFile);
    WriteBytesFile(ChangeFileExt(TableFileName, '.PX'), Built.PrimaryIndexFile);
    Connection := TDBParadoxConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Connection.StrictAlphaCodePageWrites := True;
    Connection.DatabaseName := Directory;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Transaction.Options := [stoExplicitStart];
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Connection.Connected := True;
    Rejected := False;
    try
      Connection.StrictAlphaCodePageWrites := False;
    except
      on E: EDBParadoxProviderError do Rejected := True;
    end;
    CheckTrue(Rejected, 'The write mode must not change while connected.');
    Transaction.StartTransaction;
    Query.SQL.Text := 'UPDATE Synthetic SET Label = :s WHERE ID = :id';
    Query.ParamByName('s').AsString := 'New';
    Query.ParamByName('id').AsInteger := 1;
    Rejected := False;
    try
      Query.ExecSQL;
    except
      on E: EDBParadoxUnsupportedFeature do Rejected := True;
    end;
    CheckTrue(Rejected, 'An unsupported sort order must fail closed.');
    Transaction.Rollback;
    Connection.Connected := False;
    Current := LoadTestFileBytes(TableFileName);
    CheckEquals(Length(Built.DatabaseFile), Length(Current));
    CheckTrue(CompareMem(@Built.DatabaseFile[0], @Current[0], Length(Current)));
    Current := LoadTestFileBytes(ChangeFileExt(TableFileName, '.PX'));
    CheckEquals(Length(Built.PrimaryIndexFile), Length(Current));
    CheckTrue(CompareMem(@Built.PrimaryIndexFile[0], @Current[0], Length(Current)));
  finally
    Query.Free;
    Transaction.Free;
    Connection.Free;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.SQLDBDatasetFieldsFollowConnectionAccess;
var
  Directory, TableFileName: string;
  DatabaseTemplate, IndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Built: TDBParadoxBuiltFiles;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Offset: SizeInt;
  WriteRejected: Boolean;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  DatabaseTemplate := MakePrimaryDatabaseTemplate;
  IndexTemplate := MakePrimaryIndexTemplate;
  Offset := $78 + 2 * 6 + 4 + 261 + Length('ID') + 1 +
    Length('Label') + 1 + 2 * SizeOf(Word);
  WriteAscii(DatabaseTemplate, Offset, 'intl850');
  Fields := MakePrimaryFields;
  Built := BuildDBParadoxTableFiles(DatabaseTemplate, IndexTemplate, Fields,
    0, [['1', 'Old']]);
  Connection := nil;
  Transaction := nil;
  Query := nil;
  try
    WriteBytesFile(TableFileName, Built.DatabaseFile);
    WriteBytesFile(ChangeFileExt(TableFileName, '.PX'), Built.PrimaryIndexFile);
    Connection := TDBParadoxConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Connection.StrictAlphaCodePageWrites := True;
    Connection.DatabaseName := Directory;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Transaction.Options := [stoExplicitStart];
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Query.SQL.Text := 'SELECT ID, Label FROM Synthetic WHERE ID = :id';
    Query.UpdateSQL.Text :=
      'UPDATE Synthetic SET Label = :Label WHERE ID = :OLD_ID';
    Connection.Connected := True;
    Transaction.StartTransaction;
    Query.ParamByName('id').AsInteger := 1;
    Query.Open;
    CheckTrue(Query.CanModify);
    CheckFalse(Query.FieldByName('Label').ReadOnly);
    Query.Edit;
    Query.FieldByName('Label').AsUnicodeString := WideChar($00E4);
    Query.Cancel;
    CheckEquals('Old', Query.FieldByName('Label').AsString);
    Query.Edit;
    Query.FieldByName('Label').AsUnicodeString := WideChar($00E4);
    Query.Post;
    Query.ApplyUpdates;
    Query.Close;
    Transaction.Commit;
    Connection.Connected := False;

    Connection.ReadOnlyAccess := True;
    Connection.Connected := True;
    Transaction.StartTransaction;
    Query.ReadOnly := False;
    Query.ParamByName('id').AsInteger := 1;
    Query.Open;
    CheckTrue(Query.FieldByName('Label').ReadOnly);
    CheckTrue(UTF8Decode(Query.FieldByName('Label').AsUTF8String) =
      WideChar($00E4));
    WriteRejected := False;
    try
      Query.Edit;
      Query.FieldByName('Label').AsString := 'Forbidden';
    except
      on E: EDatabaseError do WriteRejected := True;
    end;
    CheckTrue(WriteRejected);
    if Query.State in [dsEdit, dsInsert] then Query.Cancel;
    Query.Close;
    Query.ReadOnly := True;
    Query.ParamByName('id').AsInteger := 1;
    Query.Open;
    CheckFalse(Query.CanModify);
    CheckTrue(UTF8Decode(Query.FieldByName('Label').AsUTF8String) =
      WideChar($00E4));
    Query.Close;
    Transaction.Rollback;
    Connection.Connected := False;
  finally
    Query.Free;
    Transaction.Free;
    Connection.Free;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.SQLDBPublishesAlphaPrimaryKeyWithComparator;
var
  Directory, TableFileName: string;
  DatabaseTemplate, IndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Built: TDBParadoxBuiltFiles;
  Factory: TDBParadoxComparatorFactory;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Offset: SizeInt;
  ActualFields: TDBParadoxFileFields;
  ActualRows: TDBParadoxFileRows;
  RecordSize, I: Integer;
  Expected: array[0..3] of TBytes;
  Values: array[0..3] of UnicodeString;
  Labels: array[0..3] of UnicodeString;
  IndexData: TBytes;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  DatabaseTemplate := MakePrimaryDatabaseTemplate;
  DatabaseTemplate[0] := 16;
  DatabaseTemplate[$78] := $01;
  DatabaseTemplate[$79] := 8;
  DatabaseTemplate[$7A] := $01;
  DatabaseTemplate[$7B] := 8;
  Offset := $78 + 2 * 6 + 4 + 261 + Length('ID') + 1 +
    Length('Label') + 1 + 2 * SizeOf(Word);
  WriteAscii(DatabaseTemplate, Offset, 'intl850');
  IndexTemplate := MakePrimaryIndexTemplate;
  IndexTemplate[0] := 14;
  IndexTemplate[$58] := $01;
  IndexTemplate[$59] := 8;
  Fields := MakePrimaryFields;
  Fields[0].TypeCode := $01;
  Fields[0].Length := 8;
  Fields[1].TypeCode := $01;
  Fields[1].Length := 8;
  Values[0] := 'Koblenz';
  Labels[0] := 'First';
  Values[1] := UnicodeString('K') + WideChar($00F6) + 'ln';
  Labels[1] := 'New';
  Values[2] := 'Koln';
  Labels[2] := 'Updated';
  Values[3] := 'Kulmbach';
  Labels[3] := 'Old';
  Factory := TDBParadoxComparatorFactory.Create;
  Connection := nil;
  Transaction := nil;
  Query := nil;
  try
    Factory.RegisterComparatorForSortOrder('intl850',
      TDBParadoxIntl850Comparator.Create);
    Built := BuildDBParadoxTableFiles(DatabaseTemplate, IndexTemplate, Fields,
      0, [['Kulmbach', 'Old'], ['Koln', 'Keep']], nil, 850, Factory);
    WriteBytesFile(TableFileName, Built.DatabaseFile);
    WriteBytesFile(ChangeFileExt(TableFileName, '.PX'),
      Built.PrimaryIndexFile);
    Connection := TDBParadoxConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Connection.StrictAlphaCodePageWrites := True;
    Connection.DatabaseName := Directory;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Transaction.Options := [stoExplicitStart];
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Connection.SetSecondaryComparatorFactory(Factory);
    FreeAndNil(Factory);
    Connection.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text := 'INSERT INTO Synthetic (ID, Label) VALUES (:id, :label)';
    Query.ParamByName('id').AsUnicodeString := Values[1];
    Query.ParamByName('label').AsUnicodeString := Labels[1];
    Query.ExecSQL;
    Query.ParamByName('id').AsUnicodeString := Values[0];
    Query.ParamByName('label').AsUnicodeString := Labels[0];
    Query.ExecSQL;
    Query.SQL.Text := 'UPDATE Synthetic SET Label = :label WHERE ID = :id';
    Query.ParamByName('id').AsUnicodeString := Values[2];
    Query.ParamByName('label').AsUnicodeString := Labels[2];
    Query.ExecSQL;
    Transaction.Commit;
    Connection.Connected := False;
    ReadDBParadoxTable(TableFileName, ActualFields, ActualRows, RecordSize);
    CheckEquals(4, Length(ActualRows));
    for I := 0 to 3 do
      Expected[I] := EncodeDBParadoxRecord(Fields,
        [Values[I], Labels[I]], nil, 850);
    for I := 0 to 3 do
      CheckEquals(0, CompareByte(Expected[I][0],
        ActualRows[I].Data[0], 16),
        'Committed rows must be stored in comparator order.');
    IndexData := LoadTestFileBytes(ChangeFileExt(TableFileName, '.PX'));
    CheckEquals(0, CompareByte(Expected[0][0], IndexData[$800 + 6], 8));
    Connection.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text := 'SELECT ID, Label FROM Synthetic';
    Query.Open;
    I := 0;
    while not Query.EOF do
    begin
      CheckTrue(Query.FieldByName('ID').AsUnicodeString = Values[I]);
      CheckTrue(Query.FieldByName('Label').AsUnicodeString = Labels[I]);
      Inc(I);
      Query.Next;
    end;
    CheckEquals(4, I);
    Query.Close;
    Transaction.Rollback;
    Connection.Connected := False;
  finally
    Query.Free;
    Transaction.Free;
    Connection.Free;
    Factory.Free;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.SQLDBWritesAsciiAlphaPrimaryKeyFixtureFamily;
const
  SourceExtensions: array[0..3] of string = ('.db', '.PX', '.XG0', '.YG0');
  TargetExtensions: array[0..3] of string = ('.DB', '.PX', '.XG0', '.YG0');
var
  FixtureDirectory, Directory, Place: string;
  Factory: TDBParadoxComparatorFactory;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  I: Integer;
  Found: Boolean;
begin
  FixtureDirectory := GetEnvironmentVariable('DBPARADOX_LOC_FIXTURE_DIR');
  if FixtureDirectory = '' then
  begin
    Ignore('Set DBPARADOX_LOC_FIXTURE_DIR to run the ascii alpha fixture test.');
    Exit;
  end;
  Directory := NewScratchDirectory;
  Factory := nil;
  Connection := nil;
  Transaction := nil;
  Query := nil;
  try
    for I := 0 to High(SourceExtensions) do
      WriteBytesFile(IncludeTrailingPathDelimiter(Directory) + 'LOC' +
        TargetExtensions[I], LoadTestFileBytes(IncludeTrailingPathDelimiter(
        FixtureDirectory) + 'LOC' + SourceExtensions[I]));
    Factory := TDBParadoxComparatorFactory.Create;
    Factory.RegisterComparatorForSortOrder('ascii',
      TDBParadoxAsciiComparator.Create);
    Connection := TDBParadoxConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Connection.StrictAlphaCodePageWrites := True;
    Connection.DatabaseName := Directory;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Transaction.Options := [stoExplicitStart];
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Connection.SetSecondaryComparatorFactory(Factory);
    FreeAndNil(Factory);
    Connection.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text := 'SELECT Ort FROM LOC';
    Query.Open;
    CheckFalse(Query.EOF);
    Place := Query.FieldByName('Ort').AsUnicodeString;
    Query.Close;
    Query.SQL.Text := 'UPDATE LOC SET PLZ = :plz WHERE Ort = :ort';
    Query.ParamByName('plz').AsUnicodeString := '99999';
    Query.ParamByName('ort').AsUnicodeString := Place;
    Query.ExecSQL;
    CheckEquals(1, Query.RowsAffected);
    Transaction.Commit;
    Connection.Connected := False;
    Connection.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text := 'SELECT Ort, PLZ FROM LOC';
    Query.Open;
    Found := False;
    while not Query.EOF do
    begin
      if Query.FieldByName('Ort').AsUnicodeString = Place then
      begin
        CheckEquals('99999', Query.FieldByName('PLZ').AsUnicodeString);
        Found := True;
      end;
      Query.Next;
    end;
    CheckTrue(Found);
    Query.Close;
    Transaction.Rollback;
    Connection.Connected := False;
  finally
    Query.Free;
    Transaction.Free;
    Connection.Free;
    Factory.Free;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.SQLDBPublishesExplicitCP437AndCP1252Alpha;

  procedure CheckCodePage(const SortOrder: string; ExpectedChar: WideChar;
    ExpectedByte: Byte);
  var
    Directory, TableFileName: string;
    DatabaseTemplate, IndexTemplate, BeforeDatabase, BeforeIndex, Current: TBytes;
    Fields: TDBParadoxRecordFields;
    Built: TDBParadoxBuiltFiles;
    ActualFields: TDBParadoxFileFields;
    ActualRows: TDBParadoxFileRows;
    Connection: TDBParadoxConnection;
    Transaction: TSQLTransaction;
    Query: TSQLQuery;
    Offset: SizeInt;
    RecordSize: Integer;
    Rejected: Boolean;
  begin
    Directory := NewScratchDirectory;
    TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
    DatabaseTemplate := MakePrimaryDatabaseTemplate;
    IndexTemplate := MakePrimaryIndexTemplate;
    Offset := $78 + 2 * 6 + 4 + 261 + Length('ID') + 1 +
      Length('Label') + 1 + 2 * SizeOf(Word);
    WriteAscii(DatabaseTemplate, Offset, SortOrder);
    Fields := MakePrimaryFields;
    Built := BuildDBParadoxTableFiles(DatabaseTemplate, IndexTemplate,
      Fields, 0, [['1', 'Old']]);
    Connection := nil;
    Transaction := nil;
    Query := nil;
    try
      WriteBytesFile(TableFileName, Built.DatabaseFile);
      WriteBytesFile(ChangeFileExt(TableFileName, '.PX'), Built.PrimaryIndexFile);
      Connection := TDBParadoxConnection.Create(nil);
      Transaction := TSQLTransaction.Create(nil);
      Query := TSQLQuery.Create(nil);
      Connection.StrictAlphaCodePageWrites := True;
      Connection.DatabaseName := Directory;
      Connection.Transaction := Transaction;
      Transaction.Database := Connection;
      Transaction.Options := [stoExplicitStart];
      Query.SQLConnection := Connection;
      Query.SQLTransaction := Transaction;
      Connection.Connected := True;
      Transaction.StartTransaction;
      Query.SQL.Text := 'UPDATE Synthetic SET Label = :s WHERE ID = :id';
      Query.ParamByName('s').AsUnicodeString := ExpectedChar;
      Query.ParamByName('id').AsInteger := 1;
      Query.ExecSQL;
      CheckEquals(1, Query.RowsAffected);
      Transaction.Commit;
      Connection.Connected := False;

      ReadDBParadoxTable(TableFileName, ActualFields, ActualRows, RecordSize);
      CheckEquals(1, Length(ActualRows));
      CheckEquals(ExpectedByte, ActualRows[0].Data[ActualFields[1].Offset]);
      CheckEquals(0, ActualRows[0].Data[ActualFields[1].Offset + 1]);
      BeforeDatabase := LoadTestFileBytes(TableFileName);
      BeforeIndex := LoadTestFileBytes(ChangeFileExt(TableFileName, '.PX'));
      Connection.Connected := True;
      Transaction.StartTransaction;
      Query.SQL.Text := 'SELECT Label FROM Synthetic WHERE ID = :id';
      Query.ParamByName('id').AsInteger := 1;
      Query.Open;
      CheckFalse(Query.EOF);
      CheckTrue(Query.FieldByName('Label').AsUTF8String = UTF8Encode(ExpectedChar),
        SortOrder + ' UTF-8 bytes must survive reconnect.');
      CheckTrue(UTF8Decode(Query.FieldByName('Label').AsUTF8String) = ExpectedChar,
        SortOrder + ' must read back the committed character.');
      Query.Close;
      Query.SQL.Text := 'UPDATE Synthetic SET Label = :s WHERE ID = :id';
      Query.ParamByName('s').AsUnicodeString := 'Pending';
      Query.ParamByName('id').AsInteger := 1;
      Query.ExecSQL;
      Query.ParamByName('s').AsUnicodeString := WideChar($4E2D);
      Rejected := False;
      try
        Query.ExecSQL;
      except
        on E: EDBParadoxDMLValidationError do Rejected := True;
      end;
      CheckTrue(Rejected, SortOrder + ' must reject unrepresentable text.');
      Transaction.Rollback;
      Connection.Connected := False;
      Current := LoadTestFileBytes(TableFileName);
      CheckEquals(Length(BeforeDatabase), Length(Current));
      CheckTrue(CompareMem(@BeforeDatabase[0], @Current[0], Length(Current)),
        SortOrder + ' rollback must preserve the DB.');
      Current := LoadTestFileBytes(ChangeFileExt(TableFileName, '.PX'));
      CheckEquals(Length(BeforeIndex), Length(Current));
      CheckTrue(CompareMem(@BeforeIndex[0], @Current[0], Length(Current)),
        SortOrder + ' rollback must preserve the PX.');
    finally
      Query.Free;
      Transaction.Free;
      Connection.Free;
      RemoveDirectoryTree(Directory);
    end;
  end;

begin
  CheckCodePage('intl', WideChar($00A2), $9B);
  CheckCodePage('intl', WideChar($20A7), $9E);
  CheckCodePage('ANSIINTL', WideChar($00A2), $A2);
end;

procedure TTestDBParadoxFamilyPublisher.SQLDBPublishesExplicitCP850Alpha;
var
  Directory, TableFileName: string;
  DatabaseTemplate, IndexTemplate, BeforeDatabase, BeforeIndex, Current: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Built: TDBParadoxBuiltFiles;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Offset: SizeInt;
  Name: UnicodeString;
  Rejected: Boolean;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  DatabaseTemplate := MakePrimaryDatabaseTemplate;
  IndexTemplate := MakePrimaryIndexTemplate;
  Offset := $78 + 2 * 6 + 4 + 261 + Length('ID') + 1 +
    Length('Label') + 1 + 2 * SizeOf(Word);
  WriteAscii(DatabaseTemplate, Offset, 'intl850');
  Fields := MakePrimaryFields;
  Name := UnicodeString('M') + WideChar($00FC) + 'ller';
  Rows := [['1', Name], ['2', 'Old']];
  Connection := nil;
  Transaction := nil;
  Query := nil;
  try
    Built := BuildDBParadoxTableFiles(DatabaseTemplate, IndexTemplate,
      Fields, 0, Rows, nil, 850);
    WriteBytesFile(TableFileName, Built.DatabaseFile);
    WriteBytesFile(ChangeFileExt(TableFileName, '.PX'), Built.PrimaryIndexFile);
    Connection := TDBParadoxConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Connection.StrictAlphaCodePageWrites := True;
    Connection.DatabaseName := Directory;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Transaction.Options := [stoExplicitStart];
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Connection.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text := 'UPDATE Synthetic SET Label = :s WHERE ID = :id';
    Query.ParamByName('s').AsUnicodeString := WideChar($00E4);
    Query.ParamByName('id').AsInteger := 2;
    Query.ExecSQL;
    CheckEquals(1, Query.RowsAffected);
    Query.SQL.Text := 'SELECT ID, Label FROM Synthetic WHERE ID = :id';
    Query.ParamByName('id').AsInteger := 2;
    Query.Open;
    CheckFalse(Query.EOF);
    CheckTrue(Query.FieldByName('Label').AsUnicodeString = WideChar($00E4));
    Query.Close;
    Query.SQL.Text := 'INSERT INTO Synthetic (ID, Label) VALUES (:id, :s)';
    Query.ParamByName('id').AsInteger := 3;
    Query.ParamByName('s').AsUnicodeString := WideChar($00F6);
    Query.ExecSQL;
    CheckEquals(1, Query.RowsAffected);
    Transaction.Commit;
    Connection.Connected := False;
    BeforeDatabase := LoadTestFileBytes(TableFileName);
    BeforeIndex := LoadTestFileBytes(ChangeFileExt(TableFileName, '.PX'));
    Connection.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text := 'SELECT ID, Label FROM Synthetic WHERE ID = :id';
    Query.ParamByName('id').AsInteger := 1;
    Query.Open;
    CheckTrue(Query.FieldByName('Label').AsUnicodeString = Name);
    Query.Close;
    Query.ParamByName('id').AsInteger := 2;
    Query.Open;
    CheckTrue(Query.FieldByName('Label').AsUnicodeString = WideChar($00E4));
    Query.Close;
    Query.ParamByName('id').AsInteger := 3;
    Query.Open;
    CheckTrue(Query.FieldByName('Label').AsUnicodeString = WideChar($00F6));
    Query.Close;
    Query.SQL.Text := 'UPDATE Synthetic SET Label = :s WHERE ID = :id';
    Query.ParamByName('s').AsUnicodeString := 'Pending';
    Query.ParamByName('id').AsInteger := 1;
    Query.ExecSQL;
    CheckEquals(1, Query.RowsAffected);
    Query.ParamByName('s').AsUnicodeString := WideChar($20AC);
    Query.ParamByName('id').AsInteger := 2;
    Rejected := False;
    try
      Query.ExecSQL;
    except
      on E: EDBParadoxDMLValidationError do Rejected := True;
    end;
    CheckTrue(Rejected, 'The Euro sign is not representable in CP850.');
    Transaction.Rollback;
    Connection.Connected := False;
    Current := LoadTestFileBytes(TableFileName);
    CheckEquals(Length(BeforeDatabase), Length(Current));
    CheckTrue(CompareMem(@BeforeDatabase[0], @Current[0], Length(Current)));
    Current := LoadTestFileBytes(ChangeFileExt(TableFileName, '.PX'));
    CheckEquals(Length(BeforeIndex), Length(Current));
    CheckTrue(CompareMem(@BeforeIndex[0], @Current[0], Length(Current)));
  finally
    Query.Free;
    Transaction.Free;
    Connection.Free;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.SQLDBUsesRegisteredSecondaryComparator;
var
  Directory, TableFileName, Member: string;
  DatabaseTemplate, IndexTemplate, Current, IndexData: TBytes;
  BeforeFiles: array[0..3] of TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Indexes: TDBParadoxSecondaryFamilyIndexes;
  Members: TDBParadoxFamilyMembers;
  Builder: IDBParadoxFamilyStageBuilder;
  Factory: TDBParadoxComparatorFactory;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Offset, I: SizeInt;
  Refused: Boolean;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  DatabaseTemplate := MakeSecondaryDatabaseTemplate;
  Offset := $78 + 3 * 6 + 4 + 261 + Length('ID') + 1 +
    Length('GroupKey') + 1 + Length('Suffix') + 1 + 3 * SizeOf(Word);
  WriteAscii(DatabaseTemplate, Offset, 'intl850');
  IndexTemplate := MakeSecondaryPrimaryIndexTemplate;
  SetLength(Fields, 3);
  Fields[0].Name := 'ID'; Fields[0].TypeCode := $04; Fields[0].Length := 4;
  Fields[1].Name := 'GroupKey'; Fields[1].TypeCode := $01; Fields[1].Length := 20;
  Fields[2].Name := 'Suffix'; Fields[2].TypeCode := $01; Fields[2].Length := 8;
  SetLength(Indexes, 1);
  Indexes[0].DataExtension := '.XG0';
  Indexes[0].IndexExtension := '.YG0';
  Indexes[0].DataTemplate := MakeXgTemplate(True, 'GrpI');
  Indexes[0].IndexTemplate := MakeYgTemplate;
  Indexes[0].KeyFieldIndexes := [1, 2, 0];
  Offset := $78 + 4 * 6 + 4 + 261 + Length('GroupKey') + 1 +
    Length('Suffix') + 1 + Length('ID') + 1 + Length('Blk Num') + 1 +
    4 * SizeOf(Word);
  FillChar(Indexes[0].DataTemplate[Offset], 32, 0);
  WriteAscii(Indexes[0].DataTemplate, Offset, 'intl850');
  WriteAscii(Indexes[0].DataTemplate, Offset, 'GrpI');
  Members := ['.DB', '.PX', '.XG0', '.YG0'];
  Rows := [['1', 'Koblenz', 'A'],
    ['2', UnicodeString('K') + WideChar($00F6) + 'ln', 'A'],
    ['3', 'Koln', 'A']];
  Factory := TDBParadoxComparatorFactory.Create;
  Connection := nil;
  Transaction := nil;
  Query := nil;
  try
    Factory.RegisterComparatorForSortOrder('intl850',
      TDBParadoxIntl850Comparator.Create);
    Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(DatabaseTemplate,
      IndexTemplate, Fields, 0, Rows, Indexes, nil, 850, Factory);
    Builder.BeginBuild(Directory, 'Synthetic', Members);
    for Member in Members do Builder.BuildMember(Directory, 'Synthetic', Member);
    Builder.EndBuild;
    Builder := nil;
    for I := 0 to High(Members) do
      BeforeFiles[I] := LoadTestFileBytes(ChangeFileExt(TableFileName, Members[I]));
    Connection := TDBParadoxConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Connection.StrictAlphaCodePageWrites := True;
    Connection.DatabaseName := Directory;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Transaction.Options := [stoExplicitStart];
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Query.SQL.Text := 'UPDATE Synthetic SET GroupKey = :s WHERE ID = :id';
    Query.ParamByName('s').AsUnicodeString :=
      UnicodeString('K') + WideChar($00F6) + 'ln';
    Query.ParamByName('id').AsInteger := 1;
    Connection.Connected := True;
    Transaction.StartTransaction;
    Refused := False;
    try
      Query.ExecSQL;
    except
      on E: EDBParadoxSecondaryFamilyValidationError do Refused := True;
    end;
    CheckTrue(Refused, 'Unregistered index collations must be refused.');
    Transaction.Rollback;
    Connection.Connected := False;
    for I := 0 to High(Members) do
    begin
      Current := LoadTestFileBytes(ChangeFileExt(TableFileName, Members[I]));
      CheckEquals(Length(BeforeFiles[I]), Length(Current));
      CheckTrue(CompareMem(@BeforeFiles[I][0], @Current[0], Length(Current)));
    end;
    Connection.SetSecondaryComparatorFactory(Factory);
    FreeAndNil(Factory);
    Connection.Connected := True;
    Refused := False;
    try
      Connection.SetSecondaryComparatorFactory(nil);
    except
      on E: EDBParadoxProviderError do Refused := True;
    end;
    CheckTrue(Refused, 'Connected comparator registrations must not change.');
    Transaction.StartTransaction;
    Query.ExecSQL;
    Transaction.Rollback;
    for I := 0 to High(Members) do
    begin
      Current := LoadTestFileBytes(ChangeFileExt(TableFileName, Members[I]));
      CheckEquals(Length(BeforeFiles[I]), Length(Current));
      CheckTrue(CompareMem(@BeforeFiles[I][0], @Current[0], Length(Current)));
    end;
    Transaction.StartTransaction;
    Query.ExecSQL;
    CheckEquals(1, Query.RowsAffected);
    Transaction.Commit;
    Connection.Connected := False;
    IndexData := LoadTestFileBytes(ChangeFileExt(TableFileName, '.XG0'));
    CheckEquals(Ord('K'), IndexData[$800 + 6]);
    CheckEquals($94, IndexData[$800 + 7]);
    CheckEquals(1, IndexData[$800 + 6 + 31]);
    CheckEquals($94, IndexData[$800 + 6 + 34 + 1]);
    CheckEquals(2, IndexData[$800 + 6 + 34 + 31]);
    CheckEquals(Ord('o'), IndexData[$800 + 6 + 68 + 1]);
    Connection.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text := 'SELECT ID, GroupKey FROM Synthetic WHERE ID = :id';
    Query.ParamByName('id').AsInteger := 1;
    Query.Open;
    CheckTrue(UTF8Decode(Query.FieldByName('GroupKey').AsUTF8String) =
      UnicodeString('K') + WideChar($00F6) + 'ln');
    Query.Close;
    Transaction.Rollback;
    Connection.Connected := False;
    Factory := TDBParadoxComparatorFactory.Create;
    Factory.RegisterComparatorForSortOrder('intl850',
      TDBParadoxIntlComparator.Create);
    Connection.SetSecondaryComparatorFactory(Factory);
    FreeAndNil(Factory);
    Connection.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text := 'UPDATE Synthetic SET GroupKey = :s WHERE ID = :id';
    Query.ParamByName('s').AsUnicodeString :=
      UnicodeString('K') + WideChar($00F6) + 'ln';
    Query.ParamByName('id').AsInteger := 1;
    Query.ExecSQL;
    Transaction.Commit;
    Connection.Connected := False;
    IndexData := LoadTestFileBytes(ChangeFileExt(TableFileName, '.XG0'));
    CheckEquals($94, IndexData[$800 + 6 + 1],
      'The original key bytes must be preserved.');
  finally
    Query.Free;
    Transaction.Free;
    Connection.Free;
    Builder := nil;
    Factory.Free;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.SecondaryAdapterPublishesExplicitCodePage;
var
  Directory, TableFileName, Member: string;
  DatabaseTemplate, IndexTemplate, IndexData, IndexTree: TBytes;
  Fields: TDBParadoxRecordFields;
  InitialRows, Rows: TDBParadoxTableRows;
  Indexes: TDBParadoxSecondaryFamilyIndexes;
  Members: TDBParadoxFamilyMembers;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Offset: SizeInt;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  DatabaseTemplate := MakeSecondaryDatabaseTemplate;
  Offset := $78 + 3 * 6 + 4 + 261 + Length('ID') + 1 +
    Length('GroupKey') + 1 + Length('Suffix') + 1 + 3 * SizeOf(Word);
  WriteAscii(DatabaseTemplate, Offset, 'intl850');
  IndexTemplate := MakeSecondaryPrimaryIndexTemplate;
  SetLength(Fields, 3);
  Fields[0].Name := 'ID'; Fields[0].TypeCode := $04; Fields[0].Length := 4;
  Fields[1].Name := 'GroupKey'; Fields[1].TypeCode := $01; Fields[1].Length := 20;
  Fields[2].Name := 'Suffix'; Fields[2].TypeCode := $01; Fields[2].Length := 8;
  SetLength(Indexes, 1);
  Indexes[0].DataExtension := '.XG0';
  Indexes[0].IndexExtension := '.YG0';
  Indexes[0].DataTemplate := MakeXgTemplate(False, 'GrpC');
  Indexes[0].IndexTemplate := MakeYgTemplate;
  Indexes[0].KeyFieldIndexes := [1, 2, 0];
  Members := ['.DB', '.PX', '.XG0', '.YG0'];
  InitialRows := [['1', 'Old', 'A']];
  Rows := [['1', UnicodeString('M') + WideChar($00FC) + 'ller', 'A']];
  Connection := nil;
  Transaction := nil;
  Query := nil;
  try
    Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(DatabaseTemplate,
      IndexTemplate, Fields, 0, InitialRows, Indexes);
    Builder.BeginBuild(Directory, 'Synthetic', Members);
    for Member in Members do Builder.BuildMember(Directory, 'Synthetic', Member);
    Builder.EndBuild;
    Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(DatabaseTemplate,
      IndexTemplate, Fields, 0, Rows, Indexes, nil, 850);
    Validator := TDBParadoxSecondaryFamilyValidator.Create(DatabaseTemplate,
      IndexTemplate, Fields, 0, Rows, Indexes, nil, 850);
    TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator);
    IndexData := LoadTestFileBytes(ChangeFileExt(TableFileName, '.XG0'));
    IndexTree := LoadTestFileBytes(ChangeFileExt(TableFileName, '.YG0'));
    CheckEquals(Ord('M'), IndexData[$800 + 6]);
    CheckEquals($81, IndexData[$800 + 7]);
    CheckEquals(Ord('M'), IndexTree[$800 + 6]);
    CheckEquals($81, IndexTree[$800 + 7]);
    Connection := TDBParadoxConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Connection.StrictAlphaCodePageWrites := True;
    Connection.DatabaseName := Directory;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Transaction.Options := [stoExplicitStart];
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Connection.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text := 'UPDATE Synthetic SET GroupKey = :s WHERE ID = :id';
    Query.ParamByName('s').AsUnicodeString := WideChar($00E4);
    Query.ParamByName('id').AsInteger := 1;
    Query.ExecSQL;
    CheckEquals(1, Query.RowsAffected);
    Transaction.Commit;
    Connection.Connected := False;
    IndexData := LoadTestFileBytes(ChangeFileExt(TableFileName, '.XG0'));
    IndexTree := LoadTestFileBytes(ChangeFileExt(TableFileName, '.YG0'));
    CheckEquals($84, IndexData[$800 + 6]);
    CheckEquals($84, IndexTree[$800 + 6]);
    Connection.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text := 'SELECT ID, GroupKey FROM Synthetic WHERE ID = :id';
    Query.ParamByName('id').AsInteger := 1;
    Query.Open;
    CheckFalse(Query.EOF);
    CheckTrue(Query.FieldByName('GroupKey').AsUnicodeString = WideChar($00E4));
    Query.Close;
    Transaction.Rollback;
    Connection.Connected := False;
  finally
    Query.Free;
    Transaction.Free;
    Connection.Free;
    Validator := nil;
    Builder := nil;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  PrimaryAdapterPublishesExplicitCodePage;
var
  Directory, TableFileName: string;
  DatabaseTemplate, IndexTemplate, BeforeDatabase, BeforeIndex, Current: TBytes;
  Fields: TDBParadoxRecordFields;
  InitialRows, Rows: TDBParadoxTableRows;
  InitialFiles: TDBParadoxBuiltFiles;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator, WrongValidator: IDBParadoxFamilyValidator;
  ActualFields: TDBParadoxFileFields;
  ActualRows: TDBParadoxFileRows;
  RecordSize: Integer;
  Rejected: Boolean;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  DatabaseTemplate := MakePrimaryDatabaseTemplate;
  IndexTemplate := MakePrimaryIndexTemplate;
  Fields := MakePrimaryFields;
  InitialRows := [['1', 'Old']];
  Rows := [['1', UnicodeString('M') + WideChar($00FC) + 'ller']];
  try
    InitialFiles := BuildDBParadoxTableFiles(DatabaseTemplate, IndexTemplate,
      Fields, 0, InitialRows);
    WriteBytesFile(TableFileName, InitialFiles.DatabaseFile);
    WriteBytesFile(ChangeFileExt(TableFileName, '.PX'),
      InitialFiles.PrimaryIndexFile);
    Builder := TDBParadoxPrimaryFamilyStageBuilder.Create(DatabaseTemplate,
      IndexTemplate, Fields, 0, Rows, nil, 850);
    Validator := TDBParadoxPrimaryFamilyValidator.Create(Fields, 0, Rows,
      nil, 850);
    TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator);
    ReadDBParadoxTable(TableFileName, ActualFields, ActualRows, RecordSize);
    CheckEquals(1, Length(ActualRows));
    CheckEquals(Ord('M'), ActualRows[0].Data[4]);
    CheckEquals($81, ActualRows[0].Data[5]);
    WrongValidator := TDBParadoxPrimaryFamilyValidator.Create(Fields, 0,
      Rows, nil, 1252);
    Rejected := False;
    try
      WrongValidator.Validate(Directory, 'Synthetic', ['.DB', '.PX']);
    except
      on E: EDBParadoxPrimaryFamilyValidationError do Rejected := True;
    end;
    CheckTrue(Rejected,
      'A different code page must not validate the published row.');
    BeforeDatabase := LoadTestFileBytes(TableFileName);
    BeforeIndex := LoadTestFileBytes(ChangeFileExt(TableFileName, '.PX'));
    Rows[0][1] := WideChar($20AC);
    Builder := TDBParadoxPrimaryFamilyStageBuilder.Create(DatabaseTemplate,
      IndexTemplate, Fields, 0, Rows, nil, 850);
    Validator := TDBParadoxPrimaryFamilyValidator.Create(Fields, 0, Rows,
      nil, 850);
    Rejected := False;
    try
      TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator);
    except
      on E: EDBParadoxRecordEncodingError do Rejected := True;
    end;
    CheckTrue(Rejected, 'An unrepresentable value must fail before publication.');
    Current := LoadTestFileBytes(TableFileName);
    CheckEquals(Length(BeforeDatabase), Length(Current));
    CheckEquals(0, CompareByte(BeforeDatabase[0], Current[0], Length(Current)));
    Current := LoadTestFileBytes(ChangeFileExt(TableFileName, '.PX'));
    CheckEquals(Length(BeforeIndex), Length(Current));
    CheckEquals(0, CompareByte(BeforeIndex[0], Current[0], Length(Current)));
  finally
    WrongValidator := nil;
    Validator := nil;
    Builder := nil;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  PrimaryAdapterBuildsAndValidatesPublishedFamily;
var
  Directory: string;
  TableFileName: string;
  DatabaseTemplate: TBytes;
  PrimaryIndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  InitialRows, PublishedRows: TDBParadoxTableRows;
  InitialFiles: TDBParadoxBuiltFiles;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  FaultInjector: IDBParadoxPublicationFaultInjector;
  StagingFailureRaised: Boolean;
  ActualFields: TDBParadoxFileFields;
  ActualRows: TDBParadoxFileRows;
  ActualRecordSize: Integer;
  ExpectedRows: array[0..2] of TBytes;
  Index, RowIndex: Integer;
  Found: Boolean;
  BdeOutputDirectory: string;
  BdeTemplateDirectory: string;
  DatabaseFileName: string;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  BdeTemplateDirectory :=
    GetEnvironmentVariable('DBPARADOX_PUBLISHER_BDE_TEMPLATE_DIR');
  if BdeTemplateDirectory = '' then
  begin
    DatabaseTemplate := MakePrimaryDatabaseTemplate;
    PrimaryIndexTemplate := MakePrimaryIndexTemplate;
  end
  else
  begin
    DatabaseTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + 'Synthetic.DB');
    PrimaryIndexTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + 'Synthetic.PX');
  end;
  Fields := MakePrimaryFields;
  SetLength(InitialRows, 2);
  InitialRows[0] := ['1', 'Old-one'];
  InitialRows[1] := ['2', 'Old-two'];
  SetLength(PublishedRows, 3);
  PublishedRows[0] := ['1', 'Updated'];
  PublishedRows[1] := ['2', 'Old-two'];
  PublishedRows[2] := ['3', 'Added'];
  try
    InitialFiles := BuildDBParadoxTableFiles(DatabaseTemplate,
      PrimaryIndexTemplate, Fields, 0, InitialRows);
    WriteBytesFile(TableFileName, InitialFiles.DatabaseFile);
    WriteBytesFile(ChangeFileExt(TableFileName, '.PX'),
      InitialFiles.PrimaryIndexFile);
    Builder := TDBParadoxPrimaryFamilyStageBuilder.Create(DatabaseTemplate,
      PrimaryIndexTemplate, Fields, 0, PublishedRows);
    Validator := TDBParadoxPrimaryFamilyValidator.Create(Fields, 0,
      PublishedRows);

    FaultInjector := TTestFaultInjector.Create(dpeBeforeStageMember, 0);
    StagingFailureRaised := False;
    try
      try
        TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator,
          FaultInjector);
      except
        on E: Exception do
          StagingFailureRaised := True;
      end;
    finally
      FaultInjector := nil;
    end;
    CheckTrue(StagingFailureRaised);

    TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator);
    ReadDBParadoxTable(TableFileName, ActualFields, ActualRows,
      ActualRecordSize);
    CheckEquals(12, ActualRecordSize);
    CheckEquals(3, Length(ActualRows));
    CheckEquals(2, Length(ActualFields));
    ExpectedRows[0] := EncodeDBParadoxRecord(Fields, PublishedRows[0]);
    ExpectedRows[1] := EncodeDBParadoxRecord(Fields, PublishedRows[1]);
    ExpectedRows[2] := EncodeDBParadoxRecord(Fields, PublishedRows[2]);
    for Index := Low(ExpectedRows) to High(ExpectedRows) do
    begin
      Found := False;
      for RowIndex := 0 to High(ActualRows) do
        if CompareByte(ExpectedRows[Index][0], ActualRows[RowIndex].Data[0],
          Length(ExpectedRows[Index])) = 0 then
          Found := True;
      CheckTrue(Found);
    end;
    BdeOutputDirectory :=
      GetEnvironmentVariable('DBPARADOX_PUBLISHER_BDE_OUTPUT_DIR');
    if BdeOutputDirectory <> '' then
    begin
      if DirectoryExists(BdeOutputDirectory) then
        raise Exception.CreateFmt(
          'The requested BDE output directory already exists: "%s".',
          [BdeOutputDirectory]);
      if not ForceDirectories(BdeOutputDirectory) then
        raise Exception.CreateFmt(
          'Cannot create BDE output directory "%s".', [BdeOutputDirectory]);
      DatabaseFileName := IncludeTrailingPathDelimiter(Directory) +
        'Synthetic.DB';
      WriteBytesFile(IncludeTrailingPathDelimiter(BdeOutputDirectory) +
        'Synthetic.DB', LoadTestFileBytes(DatabaseFileName));
      WriteBytesFile(IncludeTrailingPathDelimiter(BdeOutputDirectory) +
        'Synthetic.PX',
        LoadTestFileBytes(ChangeFileExt(DatabaseFileName, '.PX')));
    end;
  finally
    Validator := nil;
    Builder := nil;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.SecondaryAdapterPublishesEightXgPairs;
const
  Note = 'A memo longer than the inline leader';
  Names: AnsiString = 'ID'#0'GroupKey'#0'Suffix'#0'Note'#0;
var
  Directory, TableFileName: string;
  DatabaseTemplate, PrimaryTemplate, MemoFile: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Indexes: TDBParadoxSecondaryFamilyIndexes;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  Fault: IDBParadoxPublicationFaultInjector;
  Snapshot: TDBParadoxFamilySnapshot;
  ActualFields: TDBParadoxFileFields;
  ActualRows: TDBParadoxFileRows;
  Index, VariantIndex, RecordSize, ExpectedMembers: Integer;
begin
  for VariantIndex := 0 to 1 do
  begin
    Directory := NewScratchDirectory;
    TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
    DatabaseTemplate := MakeSecondaryDatabaseTemplate;
    PrimaryTemplate := MakeSecondaryPrimaryIndexTemplate;
    SetLength(Fields, 3 + VariantIndex);
    Fields[0].Name := 'ID'; Fields[0].TypeCode := $04; Fields[0].Length := 4;
    Fields[1].Name := 'GroupKey'; Fields[1].TypeCode := $01; Fields[1].Length := 20;
    Fields[2].Name := 'Suffix'; Fields[2].TypeCode := $01; Fields[2].Length := 8;
    if VariantIndex = 0 then
      Rows := [['1', 'Alpha', 'A'], ['2', 'alpha', 'B'], ['3', 'Beta', 'A']]
    else
    begin
      WriteUInt16LE(DatabaseTemplate, 0, 52);
      WriteUInt16LE(DatabaseTemplate, $21, 4);
      DatabaseTemplate[$7E] := $0C;
      DatabaseTemplate[$7F] := 20;
      Move('Synthetic'#0, DatabaseTemplate[$78 + 4 * 6 + 4], Length('Synthetic') + 1);
      Move(Names[1], DatabaseTemplate[$78 + 4 * 6 + 4 + 261], Length(Names));
      Fields[3].Name := 'Note'; Fields[3].TypeCode := $0C; Fields[3].Length := 20;
      Rows := [['1', 'Alpha', 'A', ''], ['2', 'alpha', 'B', Note],
        ['3', 'Beta', 'A', '']];
    end;
    SetLength(Indexes, 8);
    for Index := 0 to High(Indexes) do
    begin
      Indexes[Index].DataExtension := '.XG' + IntToStr(Index);
      Indexes[Index].IndexExtension := '.YG' + IntToStr(Index);
      Indexes[Index].DataTemplate := MakeXgTemplate(False, 'Grp' + IntToStr(Index));
      Indexes[Index].IndexTemplate := MakeYgTemplate;
      Indexes[Index].KeyFieldIndexes := [1, 2, 0];
    end;
    try
      WriteBytesFile(TableFileName, DatabaseTemplate);
      WriteBytesFile(ChangeFileExt(TableFileName, '.PX'), PrimaryTemplate);
      for Index := 0 to High(Indexes) do
      begin
        WriteBytesFile(ChangeFileExt(TableFileName, Indexes[Index].DataExtension),
          Indexes[Index].DataTemplate);
        WriteBytesFile(ChangeFileExt(TableFileName, Indexes[Index].IndexExtension),
          Indexes[Index].IndexTemplate);
      end;
      if VariantIndex = 0 then
      begin
        Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
          DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
        Validator := TDBParadoxSecondaryFamilyValidator.Create(
          DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
      end
      else
      begin
        MemoFile := NewDBParadoxMemoImage(0);
        Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
          DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes, MemoFile);
        Validator := TDBParadoxSecondaryFamilyValidator.Create(
          DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes, MemoFile);
      end;
      TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator);
      if VariantIndex = 1 then
      begin
        Fault := TTestFaultInjector.Create(dpeBeforeCleanup, -1);
        try
          TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator, Fault);
          Fail('Expected cleanup interruption after commit');
        except
          on E: EDBParadoxPublishedCleanupError do ;
        end;
        Fault := nil;
        TDBParadoxFamilyJournal.Recover(TableFileName);
      end;
      ExpectedMembers := 18 + VariantIndex;
      Snapshot := TDBParadoxFamilySnapshot.Capture(TableFileName);
      try
        CheckEquals(ExpectedMembers, Snapshot.MemberCount);
        CheckEquals(8, Length(Snapshot.CopySecondaryIndexes));
        CheckEquals(VariantIndex = 1, Snapshot.HasMemoFile);
        CheckTrue(Snapshot.MatchesCurrentFiles);
      finally
        Snapshot.Free;
      end;
      ExerciseSQLDBCommit(TableFileName, ExpectedMembers);
      if VariantIndex = 1 then
      begin
        ReadDBParadoxTable(TableFileName, ActualFields, ActualRows, RecordSize);
        CheckEquals(Note, string(DecodeDBParadoxMemoText(ReadDBParadoxMemo(
          ChangeFileExt(TableFileName, '.MB'), 0,
          Copy(ActualRows[0].Data, ActualFields[3].Offset, 20)))));
      end;
    finally
      Fault := nil;
      Validator := nil;
      Builder := nil;
      RemoveDirectoryTree(Directory);
    end;
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  SecondaryAdapterBuildsAndValidatesTwoXgFamily;
var
  Directory, TableFileName: string;
  DatabaseTemplate, PrimaryTemplate, XgTemplate, YgTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Indexes: TDBParadoxSecondaryFamilyIndexes;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  ActualFields: TDBParadoxFileFields;
  ActualRows: TDBParadoxFileRows;
  RecordSize: Integer;
  MemberIndex, RowIndex: SizeInt;
  Members: array[0..5] of string =
    ('.DB', '.PX', '.XG0', '.YG0', '.XG1', '.YG1');
  ExpectedRecord: TBytes;
  BdeTemplateDirectory, BdeOutputDirectory: string;
  TemplateNames: array[0..5] of string =
    ('Synthetic.DB', 'Synthetic.PX', 'Synthetic.XG0', 'Synthetic.YG0',
     'Synthetic.XG1', 'Synthetic.YG1');
  Found: Boolean;
  Snapshot: TDBParadoxFamilySnapshot;
  SnapshotIndexes: TDBParadoxSecondaryFamilyIndexes;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  BdeTemplateDirectory :=
    GetEnvironmentVariable('DBPARADOX_SECONDARY_PUBLISHER_BDE_TEMPLATE_DIR');
  if BdeTemplateDirectory = '' then
  begin
    DatabaseTemplate := MakeSecondaryDatabaseTemplate;
    PrimaryTemplate := MakeSecondaryPrimaryIndexTemplate;
    XgTemplate := MakeXgTemplate(False, 'GrpC');
    YgTemplate := MakeYgTemplate;
  end
  else
  begin
    DatabaseTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + TemplateNames[0]);
    PrimaryTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + TemplateNames[1]);
    XgTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + TemplateNames[2]);
    YgTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + TemplateNames[3]);
  end;
  SetLength(Fields, 3);
  Fields[0].Name := 'ID';
  Fields[0].TypeCode := $04;
  Fields[0].Length := 4;
  Fields[1].Name := 'GroupKey';
  Fields[1].TypeCode := $01;
  Fields[1].Length := 20;
  Fields[2].Name := 'Suffix';
  Fields[2].TypeCode := $01;
  Fields[2].Length := 8;
  SetLength(Rows, 3);
  Rows[0] := ['1', 'Alpha', 'A'];
  Rows[1] := ['2', 'alpha', 'B'];
  Rows[2] := ['3', 'Beta', 'A'];
  SetLength(Indexes, 2);
  Indexes[0].DataExtension := '.XG0';
  Indexes[0].IndexExtension := '.YG0';
  Indexes[0].DataTemplate := Copy(XgTemplate, 0, Length(XgTemplate));
  Indexes[0].IndexTemplate := Copy(YgTemplate, 0, Length(YgTemplate));
  Indexes[0].KeyFieldIndexes := [1, 2, 0];
  Indexes[1].DataExtension := '.XG1';
  Indexes[1].IndexExtension := '.YG1';
  if BdeTemplateDirectory = '' then
    Indexes[1].DataTemplate := MakeXgTemplate(True, 'GrpI')
  else
    Indexes[1].DataTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + TemplateNames[4]);
  Indexes[1].IndexTemplate := Copy(YgTemplate, 0, Length(YgTemplate));
  if BdeTemplateDirectory <> '' then
    Indexes[1].IndexTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + TemplateNames[5]);
  Indexes[1].KeyFieldIndexes := [1, 2, 0];
  try
    WriteBytesFile(TableFileName, DatabaseTemplate);
    WriteBytesFile(ChangeFileExt(TableFileName, '.PX'), PrimaryTemplate);
    for MemberIndex := 0 to High(Indexes) do
    begin
      WriteBytesFile(IncludeTrailingPathDelimiter(Directory) +
        'Synthetic' + Indexes[MemberIndex].DataExtension,
        Indexes[MemberIndex].DataTemplate);
      WriteBytesFile(IncludeTrailingPathDelimiter(Directory) +
        'Synthetic' + Indexes[MemberIndex].IndexExtension,
        Indexes[MemberIndex].IndexTemplate);
    end;

    Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
      DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
    Validator := TDBParadoxSecondaryFamilyValidator.Create(
      DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
    TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator);

    Snapshot := TDBParadoxFamilySnapshot.Capture(TableFileName);
    try
      CheckEquals(6, Snapshot.MemberCount);
      SnapshotIndexes := Snapshot.CopySecondaryIndexes;
      CheckEquals(2, Length(SnapshotIndexes));
      CheckEquals('.XG0', SnapshotIndexes[0].DataExtension);
      CheckEquals('.YG0', SnapshotIndexes[0].IndexExtension);
      CheckEquals('.XG1', SnapshotIndexes[1].DataExtension);
      CheckEquals('.YG1', SnapshotIndexes[1].IndexExtension);
      CheckTrue(Snapshot.MatchesCurrentFiles);
    finally
      Snapshot.Free;
    end;

    ReadDBParadoxTable(TableFileName, ActualFields, ActualRows, RecordSize);
    CheckEquals(32, RecordSize);
    CheckEquals(3, Length(ActualFields));
    CheckEquals(3, Length(ActualRows));
    for RowIndex := 0 to High(Rows) do
    begin
      ExpectedRecord := EncodeDBParadoxRecord(Fields, Rows[RowIndex]);
      Found := False;
      for MemberIndex := 0 to High(ActualRows) do
        if CompareByte(ExpectedRecord[0], ActualRows[MemberIndex].Data[0],
          Length(ExpectedRecord)) = 0 then
          Found := True;
      CheckTrue(Found);
    end;
    for MemberIndex := Low(Members) to High(Members) do
      CheckTrue(FileExists(IncludeTrailingPathDelimiter(Directory) +
        'Synthetic' + Members[MemberIndex]));
    CheckEquals(8, LoadTestFileBytes(
      IncludeTrailingPathDelimiter(Directory) + 'Synthetic.XG0')[4]);
    CheckEquals(7, LoadTestFileBytes(
      IncludeTrailingPathDelimiter(Directory) + 'Synthetic.YG0')[4]);
    CheckEquals(8, LoadTestFileBytes(
      IncludeTrailingPathDelimiter(Directory) + 'Synthetic.XG1')[4]);
    CheckEquals(7, LoadTestFileBytes(
      IncludeTrailingPathDelimiter(Directory) + 'Synthetic.YG1')[4]);
    ExerciseSQLDBCommit(TableFileName, 6);
    BdeOutputDirectory := GetEnvironmentVariable(
      'DBPARADOX_SQLDB_SECONDARY_BDE_OUTPUT_DIR');
    if BdeOutputDirectory = '' then
      BdeOutputDirectory := GetEnvironmentVariable(
        'DBPARADOX_SECONDARY_PUBLISHER_BDE_OUTPUT_DIR');
    if BdeOutputDirectory <> '' then
    begin
      if DirectoryExists(BdeOutputDirectory) then
        raise Exception.CreateFmt(
          'The requested secondary BDE output directory already exists: "%s".',
          [BdeOutputDirectory]);
      if not ForceDirectories(BdeOutputDirectory) then
        raise Exception.CreateFmt(
          'Cannot create secondary BDE output directory "%s".',
          [BdeOutputDirectory]);
      for MemberIndex := Low(TemplateNames) to High(TemplateNames) do
        WriteBytesFile(IncludeTrailingPathDelimiter(BdeOutputDirectory) +
          TemplateNames[MemberIndex], LoadTestFileBytes(
            IncludeTrailingPathDelimiter(Directory) + TemplateNames[MemberIndex]));
    end;
  finally
    Validator := nil;
    Builder := nil;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  SecondaryAdapterBuildsAndValidatesClassicAndXgFamily;
var
  Directory, TableFileName: string;
  DatabaseTemplate, PrimaryTemplate, XgTemplate, YgTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Indexes: TDBParadoxSecondaryFamilyIndexes;
  Builder: IDBParadoxFamilyStageBuilder;
  Validator: IDBParadoxFamilyValidator;
  ActualFields: TDBParadoxFileFields;
  ActualRows: TDBParadoxFileRows;
  RecordSize: Integer;
  MemberIndex, RowIndex: SizeInt;
  Members: array[0..7] of string =
    ('.DB', '.PX', '.XG0', '.YG0', '.XG1', '.YG1', '.X02', '.Y02');
  ExpectedRecord: TBytes;
  BdeTemplateDirectory, BdeOutputDirectory: string;
  TemplateNames: array[0..7] of string =
    ('Synthetic.DB', 'Synthetic.PX', 'Synthetic.XG0', 'Synthetic.YG0',
     'Synthetic.XG1', 'Synthetic.YG1', 'Synthetic.X02', 'Synthetic.Y02');
  Found: Boolean;
  Snapshot: TDBParadoxFamilySnapshot;
  SnapshotIndexes: TDBParadoxSecondaryFamilyIndexes;
begin
  Directory := NewScratchDirectory;
  TableFileName := IncludeTrailingPathDelimiter(Directory) + 'Synthetic.DB';
  BdeTemplateDirectory :=
    GetEnvironmentVariable('DBPARADOX_CLASSIC_PUBLISHER_BDE_TEMPLATE_DIR');
  if BdeTemplateDirectory = '' then
  begin
    DatabaseTemplate := MakeSecondaryDatabaseTemplate;
    PrimaryTemplate := MakeSecondaryPrimaryIndexTemplate;
    XgTemplate := MakeXgTemplate(False, 'GrpC');
    YgTemplate := MakeYgTemplate;
  end
  else
  begin
    DatabaseTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + TemplateNames[0]);
    PrimaryTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + TemplateNames[1]);
  end;
  SetLength(Fields, 3);
  Fields[0].Name := 'ID';
  Fields[0].TypeCode := $04;
  Fields[0].Length := 4;
  Fields[1].Name := 'GroupKey';
  Fields[1].TypeCode := $01;
  Fields[1].Length := 20;
  Fields[2].Name := 'Suffix';
  Fields[2].TypeCode := $01;
  Fields[2].Length := 8;
  SetLength(Rows, 3);
  Rows[0] := ['1', 'Alpha', 'A'];
  Rows[1] := ['2', 'alpha', 'B'];
  Rows[2] := ['3', 'Beta', 'A'];
  SetLength(Indexes, 3);
  Indexes[0].DataExtension := '.XG0';
  Indexes[0].IndexExtension := '.YG0';
  if BdeTemplateDirectory = '' then
  begin
    Indexes[0].DataTemplate := Copy(XgTemplate, 0, Length(XgTemplate));
    Indexes[0].IndexTemplate := Copy(YgTemplate, 0, Length(YgTemplate));
    Indexes[0].KeyFieldIndexes := [1, 2, 0];
  end
  else
  begin
    Indexes[0].DataTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + TemplateNames[2]);
    Indexes[0].IndexTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + TemplateNames[3]);
    Indexes[0].KeyFieldIndexes := [1, 0];
  end;
  Indexes[1].DataExtension := '.XG1';
  Indexes[1].IndexExtension := '.YG1';
  if BdeTemplateDirectory = '' then
  begin
    Indexes[1].DataTemplate := MakeXgTemplate(True, 'GrpI');
    Indexes[1].IndexTemplate := Copy(YgTemplate, 0, Length(YgTemplate));
    Indexes[1].KeyFieldIndexes := [1, 2, 0];
  end
  else
  begin
    Indexes[1].DataTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + TemplateNames[4]);
    Indexes[1].IndexTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + TemplateNames[5]);
    Indexes[1].KeyFieldIndexes := [1, 2, 0];
  end;
  Indexes[2].DataExtension := '.X02';
  Indexes[2].IndexExtension := '.Y02';
  if BdeTemplateDirectory = '' then
  begin
    Indexes[2].DataTemplate := MakeClassicX02Template;
    Indexes[2].IndexTemplate := MakeClassicY02Template;
  end
  else
  begin
    Indexes[2].DataTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + TemplateNames[6]);
    Indexes[2].IndexTemplate := LoadTestFileBytes(
      IncludeTrailingPathDelimiter(BdeTemplateDirectory) + TemplateNames[7]);
  end;
  Indexes[2].KeyFieldIndexes := [1, 0];
  try
    WriteBytesFile(TableFileName, DatabaseTemplate);
    WriteBytesFile(ChangeFileExt(TableFileName, '.PX'), PrimaryTemplate);
    for MemberIndex := 0 to High(Indexes) do
    begin
      WriteBytesFile(IncludeTrailingPathDelimiter(Directory) +
        'Synthetic' + Indexes[MemberIndex].DataExtension,
        Indexes[MemberIndex].DataTemplate);
      WriteBytesFile(IncludeTrailingPathDelimiter(Directory) +
        'Synthetic' + Indexes[MemberIndex].IndexExtension,
        Indexes[MemberIndex].IndexTemplate);
    end;

    Builder := TDBParadoxSecondaryFamilyStageBuilder.Create(
      DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
    Validator := TDBParadoxSecondaryFamilyValidator.Create(
      DatabaseTemplate, PrimaryTemplate, Fields, 0, Rows, Indexes);
    TDBParadoxFamilyPublisher.Publish(TableFileName, Builder, Validator);

    Snapshot := TDBParadoxFamilySnapshot.Capture(TableFileName);
    try
      CheckEquals(8, Snapshot.MemberCount);
      SnapshotIndexes := Snapshot.CopySecondaryIndexes;
      CheckEquals(3, Length(SnapshotIndexes));
      CheckEquals('.XG0', SnapshotIndexes[0].DataExtension);
      CheckEquals('.YG0', SnapshotIndexes[0].IndexExtension);
      CheckEquals('.XG1', SnapshotIndexes[1].DataExtension);
      CheckEquals('.YG1', SnapshotIndexes[1].IndexExtension);
      CheckEquals('.X02', SnapshotIndexes[2].DataExtension);
      CheckEquals('.Y02', SnapshotIndexes[2].IndexExtension);
      CheckTrue(Snapshot.MatchesCurrentFiles);
    finally
      Snapshot.Free;
    end;

    ReadDBParadoxTable(TableFileName, ActualFields, ActualRows, RecordSize);
    CheckEquals(32, RecordSize);
    CheckEquals(3, Length(ActualFields));
    CheckEquals(3, Length(ActualRows));
    for RowIndex := 0 to High(Rows) do
    begin
      ExpectedRecord := EncodeDBParadoxRecord(Fields, Rows[RowIndex]);
      Found := False;
      for MemberIndex := 0 to High(ActualRows) do
        if CompareByte(ExpectedRecord[0], ActualRows[MemberIndex].Data[0],
          Length(ExpectedRecord)) = 0 then
          Found := True;
      CheckTrue(Found);
    end;
    for MemberIndex := Low(Members) to High(Members) do
      CheckTrue(FileExists(IncludeTrailingPathDelimiter(Directory) +
        'Synthetic' + Members[MemberIndex]));
    CheckEquals(5, LoadTestFileBytes(
      IncludeTrailingPathDelimiter(Directory) + 'Synthetic.X02')[4]);
    CheckEquals(4, LoadTestFileBytes(
      IncludeTrailingPathDelimiter(Directory) + 'Synthetic.Y02')[4]);
    ExerciseSQLDBCommit(TableFileName, 8);
    BdeOutputDirectory := GetEnvironmentVariable(
      'DBPARADOX_SQLDB_CLASSIC_BDE_OUTPUT_DIR');
    if BdeOutputDirectory = '' then
      BdeOutputDirectory := GetEnvironmentVariable(
        'DBPARADOX_CLASSIC_PUBLISHER_BDE_OUTPUT_DIR');
    if BdeOutputDirectory <> '' then
    begin
      if DirectoryExists(BdeOutputDirectory) then
        raise Exception.CreateFmt(
          'The requested classic BDE output directory already exists: "%s".',
          [BdeOutputDirectory]);
      if not ForceDirectories(BdeOutputDirectory) then
        raise Exception.CreateFmt(
          'Cannot create classic BDE output directory "%s".',
          [BdeOutputDirectory]);
      for MemberIndex := Low(TemplateNames) to High(TemplateNames) do
        WriteBytesFile(IncludeTrailingPathDelimiter(BdeOutputDirectory) +
          TemplateNames[MemberIndex], LoadTestFileBytes(
            IncludeTrailingPathDelimiter(Directory) + TemplateNames[MemberIndex]));
    end;
  finally
    Validator := nil;
    Builder := nil;
    RemoveDirectoryTree(Directory);
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  ZProcessTerminationRecoversBdeFamilyImages;
const
  MemberSets: array[0..2] of array[0..7] of string = (
    ('.DB', '.PX', '', '', '', '', '', ''),
    ('.DB', '.PX', '.XG0', '.YG0', '.XG1', '.YG1', '', ''),
    ('.DB', '.PX', '.XG0', '.YG0', '.XG1', '.YG1', '.X02', '.Y02'));
var
  FamilyIndex, Scenario, MemberIndex, MemberCount: Integer;
  TemplateDirectory, OutputDirectory: string;
  Directory, TableFileName, StageDirectory, BeforeDirectory: string;
  Members: TDBParadoxFamilyMembers;
  Process: TProcess;
  ExitStatus: Integer;
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  ActualFields: TDBParadoxFileFields;
  ActualRows: TDBParadoxFileRows;
  RecordSize: Integer;
  ActualBytes, ExpectedBytes: TBytes;
begin
  for FamilyIndex := Low(MemberSets) to High(MemberSets) do
  begin
    case FamilyIndex of
      0:
        begin
          TemplateDirectory := GetEnvironmentVariable(
            'DBPARADOX_PUBLISHER_BDE_TEMPLATE_DIR');
          OutputDirectory := GetEnvironmentVariable(
            'DBPARADOX_PUBLISHER_BDE_OUTPUT_DIR');
        end;
      1:
        begin
          TemplateDirectory := GetEnvironmentVariable(
            'DBPARADOX_SECONDARY_PUBLISHER_BDE_TEMPLATE_DIR');
          OutputDirectory := GetEnvironmentVariable(
            'DBPARADOX_SECONDARY_PUBLISHER_BDE_OUTPUT_DIR');
        end;
      2:
        begin
          TemplateDirectory := GetEnvironmentVariable(
            'DBPARADOX_CLASSIC_PUBLISHER_BDE_TEMPLATE_DIR');
          OutputDirectory := GetEnvironmentVariable(
            'DBPARADOX_CLASSIC_PUBLISHER_BDE_OUTPUT_DIR');
        end;
    end;

    if (TemplateDirectory = '') or (OutputDirectory = '') then
    begin
      Ignore('Set all BDE publisher template and output directories to run ' +
        'the BDE family recovery crash matrix.');
      Exit;
    end;
    if not DirectoryExists(OutputDirectory) then
      Fail(Format('The BDE publisher output directory was not created: "%s".',
        [OutputDirectory]));

    MemberCount := 0;
    while (MemberCount < Length(MemberSets[FamilyIndex])) and
      (MemberSets[FamilyIndex][MemberCount] <> '') do
      Inc(MemberCount);
    SetLength(Members, MemberCount);
    for MemberIndex := 0 to MemberCount - 1 do
      Members[MemberIndex] := MemberSets[FamilyIndex][MemberIndex];

    for Scenario := 0 to 1 do
    begin
      Directory := NewScratchDirectory;
      TableFileName := IncludeTrailingPathDelimiter(Directory) +
        'Synthetic.DB';
      StageDirectory := IncludeTrailingPathDelimiter(Directory) +
        '.dbparadox-stage-Synthetic-bde-recovery';
      BeforeDirectory := IncludeTrailingPathDelimiter(StageDirectory) +
        '.before';
      try
        CheckTrue(CreateDir(StageDirectory));
        CheckTrue(CreateDir(BeforeDirectory));
        for MemberIndex := 0 to MemberCount - 1 do
        begin
          CopyTestFile(
            IncludeTrailingPathDelimiter(TemplateDirectory) +
              'Synthetic' + Members[MemberIndex],
            IncludeTrailingPathDelimiter(Directory) +
              'Synthetic' + Members[MemberIndex]);
          CopyTestFile(
            IncludeTrailingPathDelimiter(TemplateDirectory) +
              'Synthetic' + Members[MemberIndex],
            IncludeTrailingPathDelimiter(BeforeDirectory) +
              IntToStr(MemberIndex) + '.snapshot');
          CopyTestFile(
            IncludeTrailingPathDelimiter(OutputDirectory) +
              'Synthetic' + Members[MemberIndex],
            IncludeTrailingPathDelimiter(StageDirectory) +
              'Synthetic' + Members[MemberIndex]);
        end;

        TDBParadoxFamilyJournal.Prepare(TableFileName, StageDirectory,
          'Synthetic', Members);
        if Scenario = 0 then
          CopyTestFile(
            IncludeTrailingPathDelimiter(StageDirectory) +
              'Synthetic' + Members[0],
            IncludeTrailingPathDelimiter(Directory) +
              'Synthetic' + Members[0])
        else
        begin
          for MemberIndex := 0 to MemberCount - 1 do
            CopyTestFile(
              IncludeTrailingPathDelimiter(StageDirectory) +
                'Synthetic' + Members[MemberIndex],
              IncludeTrailingPathDelimiter(Directory) +
                'Synthetic' + Members[MemberIndex]);
          TDBParadoxFamilyJournal.MarkCommitted(TableFileName);
          CopyTestFile(
            IncludeTrailingPathDelimiter(BeforeDirectory) + '0.snapshot',
            IncludeTrailingPathDelimiter(Directory) +
              'Synthetic' + Members[0]);
        end;

        Process := TProcess.Create(nil);
        try
          Process.Executable := ExpandFileName(ParamStr(0));
          Process.Parameters.Add('--dbparadox-crash-recovery');
          Process.Parameters.Add('0');
          Process.Parameters.Add(TableFileName);
          Process.Options := [poWaitOnExit];
          Process.Execute;
          ExitStatus := Process.ExitStatus;
        finally
          Process.Free;
        end;
        CheckEquals(79, ExitStatus,
          'BDE-family recovery child did not terminate after its first member.');

        Connection := TDBParadoxConnection.Create(nil);
        Transaction := TSQLTransaction.Create(nil);
        Query := TSQLQuery.Create(nil);
        try
          Connection.DatabaseName := Directory;
          Connection.Transaction := Transaction;
          Transaction.Database := Connection;
          Query.SQLConnection := Connection;
          Query.SQLTransaction := Transaction;
          Query.SQL.Text := 'SELECT * FROM Synthetic.DB';
          Query.ReadOnly := True;
          Query.Open;
          try
            CheckTrue(Query.FieldCount > 0);
            while not Query.EOF do
              Query.Next;
          finally
            Query.Close;
          end;
          if Transaction.Active then
            Transaction.Commit;
          Connection.Connected := False;
        finally
          Query.Free;
          Transaction.Free;
          Connection.Free;
        end;

        TDBParadoxFamilyJournal.Recover(TableFileName);
        for MemberIndex := 0 to MemberCount - 1 do
        begin
          if Scenario = 0 then
            ExpectedBytes := LoadTestFileBytes(
              IncludeTrailingPathDelimiter(TemplateDirectory) +
                'Synthetic' + Members[MemberIndex])
          else
            ExpectedBytes := LoadTestFileBytes(
              IncludeTrailingPathDelimiter(OutputDirectory) +
                'Synthetic' + Members[MemberIndex]);
          ActualBytes := LoadTestFileBytes(
            IncludeTrailingPathDelimiter(Directory) +
              'Synthetic' + Members[MemberIndex]);
          CheckEquals(Length(ExpectedBytes), Length(ActualBytes));
          if Length(ExpectedBytes) > 0 then
            CheckEquals(0, CompareByte(ExpectedBytes[0], ActualBytes[0],
              Length(ExpectedBytes)));
        end;
        ReadDBParadoxTable(TableFileName, ActualFields, ActualRows,
          RecordSize);
        CheckTrue(RecordSize > 0);
        TDBParadoxFamilyJournal.Recover(TableFileName);
        CheckNoStagingDirectories(Directory);
      finally
        RemoveDirectoryTree(Directory);
      end;
    end;
  end;
end;

procedure TTestDBParadoxFamilyPublisher.
  ZProductionPublisherTerminationUsesBdeFamilies;
const
  MemberSets: array[0..2] of array[0..7] of string = (
    ('.DB', '.PX', '', '', '', '', '', ''),
    ('.DB', '.PX', '.XG0', '.YG0', '.XG1', '.YG1', '', ''),
    ('.DB', '.PX', '.XG0', '.YG0', '.XG1', '.YG1', '.X02', '.Y02'));
var
  FamilyIndex, BoundaryIndex, MemberIndex, MemberCount: Integer;
  TemplateDirectory, OutputDirectory: string;
  Directory, TableFileName: string;
  Members: TDBParadoxFamilyMembers;
  EventValue, EventMember, ExitStatus: Integer;
  ExpectCommitted: Boolean;
  Process: TProcess;
  ActualFields: TDBParadoxFileFields;
  ActualRows: TDBParadoxFileRows;
  RecordSize: Integer;
  ActualBytes, ExpectedBytes: TBytes;
begin
  for FamilyIndex := Low(MemberSets) to High(MemberSets) do
  begin
    case FamilyIndex of
      0:
        begin
          TemplateDirectory := GetEnvironmentVariable(
            'DBPARADOX_PUBLISHER_BDE_TEMPLATE_DIR');
          OutputDirectory := GetEnvironmentVariable(
            'DBPARADOX_PUBLISHER_BDE_OUTPUT_DIR');
        end;
      1:
        begin
          TemplateDirectory := GetEnvironmentVariable(
            'DBPARADOX_SECONDARY_PUBLISHER_BDE_TEMPLATE_DIR');
          OutputDirectory := GetEnvironmentVariable(
            'DBPARADOX_SECONDARY_PUBLISHER_BDE_OUTPUT_DIR');
        end;
      2:
        begin
          TemplateDirectory := GetEnvironmentVariable(
            'DBPARADOX_CLASSIC_PUBLISHER_BDE_TEMPLATE_DIR');
          OutputDirectory := GetEnvironmentVariable(
            'DBPARADOX_CLASSIC_PUBLISHER_BDE_OUTPUT_DIR');
        end;
    end;

    if (TemplateDirectory = '') or (OutputDirectory = '') then
    begin
      Ignore('Set all BDE publisher template and output directories to run ' +
        'the production publisher crash matrix.');
      Exit;
    end;
    if not DirectoryExists(OutputDirectory) then
      Fail(Format('The BDE publisher output directory was not created: "%s".',
        [OutputDirectory]));

    MemberCount := 0;
    while (MemberCount < Length(MemberSets[FamilyIndex])) and
      (MemberSets[FamilyIndex][MemberCount] <> '') do
      Inc(MemberCount);
    SetLength(Members, MemberCount);
    for MemberIndex := 0 to MemberCount - 1 do
      Members[MemberIndex] := MemberSets[FamilyIndex][MemberIndex];

    for BoundaryIndex := 0 to MemberCount + 1 do
    begin
      Directory := NewScratchDirectory;
      TableFileName := IncludeTrailingPathDelimiter(Directory) +
        'Synthetic.DB';
      try
        for MemberIndex := 0 to MemberCount - 1 do
          CopyTestFile(
            IncludeTrailingPathDelimiter(TemplateDirectory) +
              'Synthetic' + Members[MemberIndex],
            IncludeTrailingPathDelimiter(Directory) +
              'Synthetic' + Members[MemberIndex]);

        if BoundaryIndex = 0 then
        begin
          EventValue := Ord(dpeJournalPrepared);
          EventMember := -1;
        end
        else if BoundaryIndex <= MemberCount then
        begin
          EventValue := Ord(dpeAfterReplacement);
          EventMember := BoundaryIndex - 1;
        end
        else
        begin
          EventValue := Ord(dpeCommitDecisionPersisted);
          EventMember := -1;
        end;

        Process := TProcess.Create(nil);
        try
          Process.Executable := ExpandFileName(ParamStr(0));
          Process.Parameters.Add('--dbparadox-crash-bde-writer');
          Process.Parameters.Add(IntToStr(FamilyIndex));
          Process.Parameters.Add(IntToStr(EventValue));
          Process.Parameters.Add(IntToStr(EventMember));
          Process.Parameters.Add(TableFileName);
          Process.Options := [poWaitOnExit];
          Process.Execute;
          ExitStatus := Process.ExitStatus;
        finally
          Process.Free;
        end;
        CheckEquals(73, ExitStatus,
          Format('Production child missed family %d event %d/member %d.',
            [FamilyIndex, EventValue, EventMember]));

        OpenTableThroughSQLDB(Directory);
        ExpectCommitted := EventValue = Ord(dpeCommitDecisionPersisted);
        for MemberIndex := 0 to MemberCount - 1 do
        begin
          if ExpectCommitted then
            ExpectedBytes := LoadTestFileBytes(
              IncludeTrailingPathDelimiter(OutputDirectory) +
                'Synthetic' + Members[MemberIndex])
          else
            ExpectedBytes := LoadTestFileBytes(
              IncludeTrailingPathDelimiter(TemplateDirectory) +
                'Synthetic' + Members[MemberIndex]);
          ActualBytes := LoadTestFileBytes(
            IncludeTrailingPathDelimiter(Directory) +
              'Synthetic' + Members[MemberIndex]);
          CheckEquals(Length(ExpectedBytes), Length(ActualBytes));
          if Length(ExpectedBytes) > 0 then
            CheckEquals(0, CompareByte(ExpectedBytes[0], ActualBytes[0],
              Length(ExpectedBytes)));
        end;
        ReadDBParadoxTable(TableFileName, ActualFields, ActualRows,
          RecordSize);
        CheckTrue(RecordSize > 0);
        TDBParadoxFamilyJournal.Recover(TableFileName);
        CheckNoStagingDirectories(Directory);
      finally
        RemoveDirectoryTree(Directory);
      end;
    end;
  end;
end;

initialization
  RegisterTest(TTestDBParadoxFamilyPublisher);

end.
