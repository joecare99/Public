unit tst_AHW52_Unit18SaveDialogWorkflowTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52Unit18SaveDialogWorkflow = class(TTestCase)
  published
    procedure TestCancellationStopsAfterFilterIndex;
    procedure TestAcceptedTextPathPreservesExtension;
    procedure TestAcceptedPathWithoutExtensionAddsTextExtension;
    procedure TestExtensionCheckIsCaseSensitiveAndUsesFileExtension;
    procedure TestAcceptedWorkflowWritesHeaderAndClosesWriter;
    procedure TestCancelledWorkflowCreatesNoSourceOrWriter;
    procedure TestSourceCreationFailurePreservesExistingOutput;
    procedure TestGlobalFactoryRejectsChangedSourceBeforeWriter;
    procedure TestGlobalFactoryPreservesCancellationWithoutModule;
    procedure TestGlobalFactoryRejectsDestroyedModule;
    procedure TestGlobalFactoryExportsFromUnchangedModule;
    procedure TestGlobalFactoryRejectsInactiveSourceBeforeWriter;
    procedure TestGlobalFactoryCharacterizesInPlaceRebinding;
    procedure TestGlobalFactoryRejectsDestroyedBinding;
    procedure TestGlobalFactoryCharacterizesConnectionTargetChange;
    procedure TestGlobalFactoryCharacterizesSamePathReplacement;
    procedure TestMissingSourceDoesNotCreateOutput;
    procedure TestStagedExportPreservesOutputOnIterationFailure;
    procedure TestStagedExportPreservesOutputOnWriteFailure;
    procedure TestStagedExportReplacesOutputOnSuccess;
    procedure TestStagedExportCleansUpAfterPublicationFailure;
    procedure TestStagedWriterMatchesDirectWriterBytes;
    procedure TestFormSaveUsesInjectedWorkflowWithoutDialogOrFile;
  end;

implementation

uses
  Classes, SysUtils, Forms, Cmp_SQLTable, SQLite3Conn, SQLDB,
  GenealogyDataModule, Unit18, Unit18DataSetExportSource,
  Unit18GlobalDataSetExportSource, Unit18ExportWorkflow,
  Unit18SaveDialogWorkflow, Unit18SaveWorkflow;

type
  TFakeUnit18SaveDialog = class(TInterfacedObject, IUnit18SaveDialog)
  public
    Accepted: Boolean;
    CurrentFileName: string;
    CurrentFilterIndex: Integer;
    CurrentDefaultExt: string;
    Calls: string;
    OnExecute: TNotifyEvent;
    FilterIndexWhenExecuted: Integer;
    DefaultExtWhenExecuted: string;
    procedure SetFilterIndex(Value: Integer);
    function Execute: Boolean;
    procedure SetDefaultExt(const Value: string);
    function GetFileName: string;
    procedure SetFileName(const Value: string);
  end;

  TEmptyUnit18ExportSource = class(TInterfacedObject, IUnit18ExportSource)
  public
    procedure First;
    function EOF: Boolean;
    function CurrentRow: TUnit18ExportRow;
    procedure Next;
  end;

  TFailingUnit18ExportSource = class(TInterfacedObject, IUnit18ExportSource)
  public
    procedure First;
    function EOF: Boolean;
    function CurrentRow: TUnit18ExportRow;
    procedure Next;
  end;

  TFakeUnit18ExportSourceFactory = class(TInterfacedObject,
    IUnit18ExportSourceFactory)
  public
    CreateCount: Integer;
    RaiseOnCreate: Boolean;
    ReturnNil: Boolean;
    FailDuringIteration: Boolean;
    function CreateSource: IUnit18ExportSource;
  end;

  TCollectingUnit18TextWriter = class(TInterfacedObject, IUnit18TextWriter)
  public
    Lines: TStringList;
    Closed: Boolean;
    CloseCount: Integer;
    constructor Create;
    destructor Destroy; override;
    procedure WriteLine(const LineText: string);
    procedure Close;
  end;

  TFakeUnit18TextWriterFactory = class(TInterfacedObject,
    IUnit18TextWriterFactory)
  private
    FWriter: IUnit18TextWriter;
  public
    FileName: string;
    Writer: TCollectingUnit18TextWriter;
    CreateCount: Integer;
    function CreateWriter(const OutputFileName: string): IUnit18TextWriter;
  end;

  TFailingUnit18Writer = class(TInterfacedObject, IUnit18TextWriter,
    IUnit18PublishWriter)
  private
    FInner: IUnit18TextWriter;
  public
    constructor Create(const Inner: IUnit18TextWriter);
    procedure WriteLine(const LineText: string);
    procedure Close;
    procedure Publish;
  end;

  TFailingUnit18WriterFactory = class(TInterfacedObject, IUnit18TextWriterFactory)
  public
    function CreateWriter(const FileName: string): IUnit18TextWriter;
  end;

  TTestableUnit18Form = class(TForm18)
  public
    DialogBoundary: IUnit18SaveDialog;
    SourceFactory: IUnit18ExportSourceFactory;
    WriterFactory: IUnit18TextWriterFactory;
  protected
    function CreateSaveDialogBoundary: IUnit18SaveDialog; override;
    function CreateExportSourceFactory: IUnit18ExportSourceFactory; override;
    function CreateTextWriterFactory: IUnit18TextWriterFactory; override;
  end;

  TDialogModuleChange = class
    OldModule: TGenealogyDataModule;
    NewModule: TGenealogyDataModule;
    ChangeKind: Integer;
    procedure Execute(Sender: TObject);
  end;

  TDialogDataSetRebind = class
    DataSet: Cmp_SQLTable.TSQLTable;
    OriginalConnection, OtherConnection: TSQLite3Connection;
    OriginalTransaction, OtherTransaction: TSQLTransaction;
    AlternateTransaction: TSQLTransaction;
    ChangeKind: Integer;
    ReturnToOriginal: Boolean;
    RebindCount: Integer;
    procedure Bind(Connection: TSQLite3Connection; Transaction: TSQLTransaction);
    procedure Execute(Sender: TObject);
  end;

  TDialogConnectionTargetChange = class
    DataSet: Cmp_SQLTable.TSQLTable;
    Connection: TSQLite3Connection;
    Transaction: TSQLTransaction;
    OriginalTarget, OtherTarget: string;
    ReturnToOriginal: Boolean;
    ChangeCount: Integer;
    procedure Retarget(const Target: string);
    procedure Execute(Sender: TObject);
  end;

  TDialogDatabaseFileReplacement = class
    DataSet: Cmp_SQLTable.TSQLTable;
    Connection: TSQLite3Connection;
    Transaction: TSQLTransaction;
    TargetPath, ReplacementPath, OriginalPath: string;
    procedure Execute(Sender: TObject);
  end;

procedure TDialogDatabaseFileReplacement.Execute(Sender: TObject);
begin
  DataSet.Close;
  if Transaction.Active then Transaction.Commit;
  Connection.Connected := False;
  if not RenameFile(TargetPath, OriginalPath) then
    raise Exception.Create('Could not retain the synthetic original database.');
  if not RenameFile(ReplacementPath, TargetPath) then
    raise Exception.Create('Could not install the synthetic replacement database.');
  Connection.Connected := True;
  DataSet.Open;
end;

procedure TDialogConnectionTargetChange.Retarget(const Target: string);
begin
  DataSet.Close;
  if Transaction.Active then Transaction.Commit;
  Connection.Connected := False;
  Connection.DatabaseName := Target;
  Connection.Connected := True;
  DataSet.Open;
  Inc(ChangeCount);
end;

procedure TDialogConnectionTargetChange.Execute(Sender: TObject);
begin
  Retarget(OtherTarget);
  if ReturnToOriginal then Retarget(OriginalTarget);
end;

procedure TDialogDataSetRebind.Bind(Connection: TSQLite3Connection;
  Transaction: TSQLTransaction);
begin
  DataSet.Close;
  if (DataSet.Transaction <> nil) and
    (DataSet.Transaction <> Transaction) and DataSet.Transaction.Active then
    TSQLTransaction(DataSet.Transaction).Commit;
  DataSet.Transaction := nil;
  DataSet.Database := Connection;
  DataSet.Transaction := Transaction;
  DataSet.Open;
  Inc(RebindCount);
end;

procedure TDialogDataSetRebind.Execute(Sender: TObject);
begin
  case ChangeKind of
    0:
      begin
        Bind(OtherConnection, OtherTransaction);
        if ReturnToOriginal then
          Bind(OriginalConnection, OriginalTransaction);
      end;
    1: Bind(OriginalConnection, AlternateTransaction);
    2:
      begin
        DataSet.Close;
        DataSet.TableName := 'synthetic_alternate';
        DataSet.Open;
        Inc(RebindCount);
      end;
    3: Bind(OriginalConnection, OriginalTransaction);
  end;
end;

procedure TDialogModuleChange.Execute(Sender: TObject);
begin
  case ChangeKind of
    0: DataModule2 := NewModule;
    1: OldModule.Table16 := NewModule.Table16;
    2: FreeAndNil(OldModule.Table16);
    3:
      begin
        DataModule2 := nil;
        FreeAndNil(OldModule);
      end;
    4: OldModule.Table16.Close;
  end;
end;

procedure TFakeUnit18SaveDialog.SetFilterIndex(Value: Integer);
begin
  Calls := Calls + 'F';
  CurrentFilterIndex := Value;
end;

function TFakeUnit18SaveDialog.Execute: Boolean;
begin
  Calls := Calls + 'E';
  FilterIndexWhenExecuted := CurrentFilterIndex;
  DefaultExtWhenExecuted := CurrentDefaultExt;
  if Assigned(OnExecute) then
    OnExecute(Self);
  Result := Accepted;
end;

procedure TFakeUnit18SaveDialog.SetDefaultExt(const Value: string);
begin
  Calls := Calls + 'D';
  CurrentDefaultExt := Value;
end;

function TFakeUnit18SaveDialog.GetFileName: string;
begin
  Calls := Calls + 'G';
  Result := CurrentFileName;
end;

procedure TFakeUnit18SaveDialog.SetFileName(const Value: string);
begin
  Calls := Calls + 'S';
  CurrentFileName := Value;
end;

procedure TEmptyUnit18ExportSource.First;
begin
end;

function TEmptyUnit18ExportSource.EOF: Boolean;
begin
  Result := True;
end;

function TEmptyUnit18ExportSource.CurrentRow: TUnit18ExportRow;
begin
  raise Exception.Create('An empty source has no current row.');
end;

procedure TEmptyUnit18ExportSource.Next;
begin
  raise Exception.Create('An empty source cannot advance.');
end;

procedure TFailingUnit18ExportSource.First;
begin
end;

function TFailingUnit18ExportSource.EOF: Boolean;
begin
  Result := False;
end;

function TFailingUnit18ExportSource.CurrentRow: TUnit18ExportRow;
begin
  Result := Default(TUnit18ExportRow);
end;

procedure TFailingUnit18ExportSource.Next;
begin
  raise Exception.Create('Synthetic iteration failure.');
end;

function TFakeUnit18ExportSourceFactory.CreateSource:
  IUnit18ExportSource;
begin
  Inc(CreateCount);
  if RaiseOnCreate then
    raise Exception.Create('Synthetic source initialization failure.');
  if ReturnNil then
    Exit(nil);
  if FailDuringIteration then
    Exit(TFailingUnit18ExportSource.Create);
  Result := TEmptyUnit18ExportSource.Create;
end;

procedure PreserveDate(InputText: AnsiString; var OutputText: AnsiString);
begin
  OutputText := InputText;
end;

function CreateExportTestDirectory: string;
var
  Id: TGUID;
begin
  if CreateGUID(Id) <> 0 then
    raise Exception.Create('Could not generate the synthetic directory name.');
  Result := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'U18-' + GUIDToString(Id) + ' '#$C3#$A4'.dir';
  if not CreateDir(Result) then
    raise Exception.Create('Could not create the synthetic export directory.');
end;

function ExportDirectoryEntryCount(const Directory: string): Integer;
var
  Search: TSearchRec;
begin
  Result := 0;
  if FindFirst(IncludeTrailingPathDelimiter(Directory) + '*', faAnyFile, Search) = 0 then
  try
    repeat
      if (Search.Name <> '.') and (Search.Name <> '..') then
        Inc(Result);
    until FindNext(Search) <> 0;
  finally
    FindClose(Search);
  end;
end;

constructor TCollectingUnit18TextWriter.Create;
begin
  inherited Create;
  Lines := TStringList.Create;
end;

destructor TCollectingUnit18TextWriter.Destroy;
begin
  Lines.Free;
  inherited Destroy;
end;

procedure TCollectingUnit18TextWriter.WriteLine(const LineText: string);
begin
  if Closed then
    raise Exception.Create('The fake writer has been closed.');
  Lines.Add(LineText);
end;

procedure TCollectingUnit18TextWriter.Close;
begin
  Inc(CloseCount);
  Closed := True;
end;

function TFakeUnit18TextWriterFactory.CreateWriter(
  const OutputFileName: string): IUnit18TextWriter;
begin
  Inc(CreateCount);
  FileName := OutputFileName;
  Writer := TCollectingUnit18TextWriter.Create;
  FWriter := Writer;
  Result := FWriter;
end;

constructor TFailingUnit18Writer.Create(const Inner: IUnit18TextWriter);
begin
  inherited Create;
  FInner := Inner;
end;

procedure TFailingUnit18Writer.WriteLine(const LineText: string);
begin
  FInner.WriteLine(LineText);
  raise Exception.Create('Synthetic write failure.');
end;

procedure TFailingUnit18Writer.Close;
begin
  FInner.Close;
end;

procedure TFailingUnit18Writer.Publish;
var
  Publisher: IUnit18PublishWriter;
begin
  if not Supports(FInner, IUnit18PublishWriter, Publisher) then
    raise Exception.Create('The synthetic writer cannot publish.');
  Publisher.Publish;
end;

function TFailingUnit18WriterFactory.CreateWriter(
  const FileName: string): IUnit18TextWriter;
var
  Factory: IUnit18TextWriterFactory;
begin
  Factory := TUnit18TextFileWriterFactory.Create;
  Result := TFailingUnit18Writer.Create(Factory.CreateWriter(FileName));
end;

function TTestableUnit18Form.CreateSaveDialogBoundary:
  IUnit18SaveDialog;
begin
  Result := DialogBoundary;
end;

function TTestableUnit18Form.CreateExportSourceFactory:
  IUnit18ExportSourceFactory;
begin
  Result := SourceFactory;
end;

function TTestableUnit18Form.CreateTextWriterFactory:
  IUnit18TextWriterFactory;
begin
  Result := WriterFactory;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestCancellationStopsAfterFilterIndex;
var
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
begin
  Dialog := TFakeUnit18SaveDialog.Create;
  DialogInterface := Dialog;
  try
    Dialog.Accepted := False;
    Dialog.CurrentFileName := 'family';

    AssertFalse(PrepareUnit18SavePath(DialogInterface));
    AssertEquals('FE', Dialog.Calls);
    AssertEquals(1, Dialog.FilterIndexWhenExecuted);
    AssertEquals('', Dialog.CurrentDefaultExt);
    AssertEquals('family', Dialog.CurrentFileName);
  finally
    DialogInterface := nil;
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestAcceptedTextPathPreservesExtension;
var
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
begin
  Dialog := TFakeUnit18SaveDialog.Create;
  DialogInterface := Dialog;
  try
    Dialog.Accepted := True;
    Dialog.CurrentFileName := 'family.txt';

    AssertTrue(PrepareUnit18SavePath(DialogInterface));
    AssertEquals('FEDG', Dialog.Calls);
    AssertEquals(1, Dialog.FilterIndexWhenExecuted);
    AssertEquals('', Dialog.DefaultExtWhenExecuted);
    AssertEquals('txt', Dialog.CurrentDefaultExt);
    AssertEquals('family.txt', Dialog.CurrentFileName);
  finally
    DialogInterface := nil;
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestAcceptedPathWithoutExtensionAddsTextExtension;
var
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
begin
  Dialog := TFakeUnit18SaveDialog.Create;
  DialogInterface := Dialog;
  try
    Dialog.Accepted := True;
    Dialog.CurrentFileName := 'family';

    AssertTrue(PrepareUnit18SavePath(DialogInterface));
    AssertEquals('FEDGS', Dialog.Calls);
    AssertEquals('family.txt', Dialog.CurrentFileName);
  finally
    DialogInterface := nil;
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestExtensionCheckIsCaseSensitiveAndUsesFileExtension;
var
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
begin
  Dialog := TFakeUnit18SaveDialog.Create;
  DialogInterface := Dialog;
  try
    Dialog.Accepted := True;
    Dialog.CurrentFileName := 'family.TXT';
    AssertTrue(PrepareUnit18SavePath(DialogInterface));
    AssertEquals('family.TXT.txt', Dialog.CurrentFileName);

    Dialog.Calls := '';
    Dialog.CurrentFileName := 'family.txt.backup';
    AssertTrue(PrepareUnit18SavePath(DialogInterface));
    AssertEquals('family.txt.backup.txt', Dialog.CurrentFileName);
  finally
    DialogInterface := nil;
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestAcceptedWorkflowWritesHeaderAndClosesWriter;
var
  SourceForm: TTestableUnit18Form;
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
  SourceFactory: TFakeUnit18ExportSourceFactory;
  SourceFactoryInterface: IUnit18ExportSourceFactory;
  WriterFactory: TFakeUnit18TextWriterFactory;
  WriterFactoryInterface: IUnit18TextWriterFactory;
begin
  Dialog := TFakeUnit18SaveDialog.Create;
  DialogInterface := Dialog;
  SourceFactory := TFakeUnit18ExportSourceFactory.Create;
  SourceFactoryInterface := SourceFactory;
  WriterFactory := TFakeUnit18TextWriterFactory.Create;
  WriterFactoryInterface := WriterFactory;
  SourceForm := TTestableUnit18Form.CreateNew(nil);
  try
    SourceForm.DialogBoundary := DialogInterface;
    SourceForm.SourceFactory := SourceFactoryInterface;
    SourceForm.WriterFactory := WriterFactoryInterface;
    Dialog.Accepted := True;
    Dialog.CurrentFileName := 'synthetic-family';

    SourceForm.speichern(SourceForm);
    AssertEquals('synthetic-family.txt', Dialog.CurrentFileName);
    AssertEquals('FEDGSG', Dialog.Calls);
    AssertEquals('synthetic-family.txt', WriterFactory.FileName);
    AssertEquals(1, WriterFactory.CreateCount);
    AssertEquals(1, SourceFactory.CreateCount);
    AssertTrue(WriterFactory.Writer.Closed);
    AssertEquals(1, WriterFactory.Writer.CloseCount);
    AssertEquals(2, WriterFactory.Writer.Lines.Count);
    AssertEquals(Unit18ExportHeader, WriterFactory.Writer.Lines[0]);
    AssertEquals(' ', WriterFactory.Writer.Lines[1]);
  finally
    SourceForm.Free;
    WriterFactoryInterface := nil;
    SourceFactoryInterface := nil;
    DialogInterface := nil;
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestCancelledWorkflowCreatesNoSourceOrWriter;
var
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
begin
  Dialog := TFakeUnit18SaveDialog.Create;
  DialogInterface := Dialog;
  try
    Dialog.Accepted := False;
    Dialog.CurrentFileName := 'synthetic-family';

    AssertFalse(RunUnit18SaveWorkflow(DialogInterface, nil, nil, nil));
    AssertEquals('FE', Dialog.Calls);
  finally
    DialogInterface := nil;
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestSourceCreationFailurePreservesExistingOutput;
var
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
  SourceFactory: TFakeUnit18ExportSourceFactory;
  SourceFactoryInterface: IUnit18ExportSourceFactory;
  WriterFactory: IUnit18TextWriterFactory;
  Directory, OutputFile: string;
  Contents: TStringList;
  Raised, OutputCreated: Boolean;
begin
  Directory := CreateExportTestDirectory;
  OutputFile := IncludeTrailingPathDelimiter(Directory) + 'output.txt';
  Contents := TStringList.Create;
  Dialog := TFakeUnit18SaveDialog.Create;
  DialogInterface := Dialog;
  SourceFactory := TFakeUnit18ExportSourceFactory.Create;
  SourceFactoryInterface := SourceFactory;
  WriterFactory := TUnit18TextFileWriterFactory.Create;
  OutputCreated := False;
  try
    if FileExists(OutputFile) then
      raise Exception.Create('Refusing to overwrite an existing fixture.');
    Contents.Add('Existing output must be preserved.');
    OutputCreated := True;
    Contents.SaveToFile(OutputFile);
    Dialog.Accepted := True;
    Dialog.CurrentFileName := OutputFile;
    SourceFactory.RaiseOnCreate := True;
    Raised := False;
    try
      RunUnit18SaveWorkflow(DialogInterface, SourceFactoryInterface,
        WriterFactory, nil);
    except
      on E: Exception do
        Raised := E.Message = 'Synthetic source initialization failure.';
    end;
    AssertTrue('The source initialization error must propagate.', Raised);
    Contents.LoadFromFile(OutputFile);
    AssertEquals(1, Contents.Count);
    AssertEquals('Existing output must be preserved.', Contents[0]);
  finally
    WriterFactory := nil;
    SourceFactoryInterface := nil;
    DialogInterface := nil;
    Contents.Free;
    if OutputCreated then
      DeleteFile(OutputFile);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestMissingSourceDoesNotCreateOutput;
var
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
  SourceFactory: TFakeUnit18ExportSourceFactory;
  SourceFactoryInterface: IUnit18ExportSourceFactory;
  WriterFactory: TFakeUnit18TextWriterFactory;
  WriterFactoryInterface: IUnit18TextWriterFactory;
  Raised: Boolean;
begin
  Dialog := TFakeUnit18SaveDialog.Create;
  DialogInterface := Dialog;
  SourceFactory := TFakeUnit18ExportSourceFactory.Create;
  SourceFactoryInterface := SourceFactory;
  WriterFactory := TFakeUnit18TextWriterFactory.Create;
  WriterFactoryInterface := WriterFactory;
  try
    Dialog.Accepted := True;
    Dialog.CurrentFileName := 'synthetic-family.txt';
    SourceFactory.ReturnNil := True;
    Raised := False;
    try
      RunUnit18SaveWorkflow(DialogInterface, SourceFactoryInterface,
        WriterFactoryInterface, nil);
    except
      on E: EUnit18ExportArgumentError do
        Raised := True;
    end;
    AssertTrue('A missing source must fail explicitly.', Raised);
    AssertEquals('The writer must not be created.', 0,
      WriterFactory.CreateCount);
  finally
    WriterFactoryInterface := nil;
    SourceFactoryInterface := nil;
    DialogInterface := nil;
  end;
end;

function CreateSyntheticExportModule: TGenealogyDataModule;
begin
  Result := TGenealogyDataModule.CreateNew(nil);
  try
    Result.Table16 := Cmp_SQLTable.TSQLTable.Create(Result);
  except
    Result.Free;
    raise;
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestGlobalFactoryRejectsChangedSourceBeforeWriter;
var
  PreviousModule, OldModule, NewModule: TGenealogyDataModule;
  OriginalDataSet: Cmp_SQLTable.TSQLTable;
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
  Factory: IUnit18ExportSourceFactory;
  Source: IUnit18ExportSource;
  Writer: TFakeUnit18TextWriterFactory;
  WriterInterface: IUnit18TextWriterFactory;
  Change: TDialogModuleChange;
  Connection: TSQLite3Connection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Kind: Integer;
  Rejected: Boolean;
begin
  Application.Initialize;
  PreviousModule := DataModule2;
  Connection := nil;
  Transaction := nil;
  Query := nil;
  try
    Connection := TSQLite3Connection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Connection.DatabaseName := ':memory:';
    Connection.OpenFlags := [sofReadWrite, sofCreate, sofMemory];
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Connection.Connected := True;
    Query.Database := Connection;
    Query.Transaction := Transaction;
    Query.SQL.Text := 'create table original_source (value integer)';
    Query.ExecSQL;
    Transaction.Commit;
    for Kind := 0 to 3 do
    begin
      OldModule := nil;
      NewModule := nil;
      Change := nil;
      DialogInterface := nil;
      Factory := nil;
      WriterInterface := nil;
      Source := nil;
      try
        OldModule := CreateSyntheticExportModule;
        NewModule := CreateSyntheticExportModule;
        if Kind < 2 then
        begin
          OldModule.Table16.Database := Connection;
          OldModule.Table16.Transaction := Transaction;
          OldModule.Table16.TableName := 'original_source';
          OldModule.Table16.Open;
        end;
        if Kind = 3 then
          FreeAndNil(OldModule.Table16);
        OriginalDataSet := OldModule.Table16;
        DataModule2 := OldModule;
        Factory := TUnit18GlobalDataSetExportSourceFactory.Create;
        Change := TDialogModuleChange.Create;
        Change.OldModule := OldModule;
        Change.NewModule := NewModule;
        if Kind = 3 then Change.ChangeKind := 1
        else Change.ChangeKind := Kind;
        Dialog := TFakeUnit18SaveDialog.Create;
        DialogInterface := Dialog;
        Dialog.Accepted := True;
        Dialog.CurrentFileName := 'synthetic.txt';
        Dialog.OnExecute := @Change.Execute;
        Writer := TFakeUnit18TextWriterFactory.Create;
        WriterInterface := Writer;
        Rejected := False;
        try
          RunUnit18SaveWorkflow(DialogInterface, Factory, WriterInterface, nil);
        except
          on EUnit18ExportSourceUnavailable do Rejected := True;
        end;
        AssertTrue('Changed source must be rejected, case ' + IntToStr(Kind),
          Rejected);
        AssertEquals('A rejected source must not create a writer.', 0,
          Writer.CreateCount);
        if Kind < 2 then
        begin
          DataModule2 := OldModule;
          OldModule.Table16 := OriginalDataSet;
          Source := Factory.CreateSource;
          AssertTrue('The restored original source must remain usable.',
            Source <> nil);
        end;
      finally
        DataModule2 := nil;
        Source := nil;
        WriterInterface := nil;
        Factory := nil;
        DialogInterface := nil;
        Change.Free;
        OldModule.Free;
        NewModule.Free;
      end;
    end;
  finally
    DataModule2 := PreviousModule;
    Query.Free;
    Transaction.Free;
    Connection.Free;
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestGlobalFactoryRejectsInactiveSourceBeforeWriter;
var
  PreviousModule, Module: TGenealogyDataModule;
  Connection: TSQLite3Connection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
  Factory: IUnit18ExportSourceFactory;
  Writer: TFakeUnit18TextWriterFactory;
  WriterInterface: IUnit18TextWriterFactory;
  Change: TDialogModuleChange;
  Scenario: Integer;
  Rejected, Cancelled: Boolean;
begin
  Application.Initialize;
  PreviousModule := DataModule2;
  Module := nil;
  Connection := nil;
  Transaction := nil;
  Query := nil;
  Change := nil;
  DialogInterface := nil;
  Factory := nil;
  WriterInterface := nil;
  try
    Module := CreateSyntheticExportModule;
    Connection := TSQLite3Connection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Connection.DatabaseName := ':memory:';
    Connection.OpenFlags := [sofReadWrite, sofCreate, sofMemory];
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Connection.Connected := True;
    Query.Database := Connection;
    Query.Transaction := Transaction;
    Query.SQL.Text := 'create table synthetic_export (value integer)';
    Query.ExecSQL;
    Transaction.Commit;
    Module.Table16.Database := Connection;
    Module.Table16.Transaction := Transaction;
    Module.Table16.TableName := 'synthetic_export';
    DataModule2 := Module;
    Change := TDialogModuleChange.Create;
    Change.OldModule := Module;
    Change.ChangeKind := 4;
    for Scenario := 0 to 3 do
    begin
      if Scenario >= 2 then
        Module.Table16.Open
      else
        Module.Table16.Close;
      Factory := TUnit18GlobalDataSetExportSourceFactory.Create;
      Dialog := TFakeUnit18SaveDialog.Create;
      DialogInterface := Dialog;
      Dialog.Accepted := (Scenario mod 2) = 0;
      Dialog.CurrentFileName := 'synthetic.txt';
      if Scenario >= 2 then Dialog.OnExecute := @Change.Execute;
      Writer := TFakeUnit18TextWriterFactory.Create;
      WriterInterface := Writer;
      Rejected := False;
      Cancelled := False;
      try
        Cancelled := not RunUnit18SaveWorkflow(DialogInterface, Factory,
          WriterInterface, @PreserveDate);
      except
        on EUnit18ExportSourceUnavailable do Rejected := True;
      end;
      AssertEquals('No writer may be created for an inactive source.',
        0, Writer.CreateCount);
      if Dialog.Accepted then
        AssertTrue('The inactive source must be rejected.', Rejected)
      else
        AssertTrue('Cancellation must remain possible.',
          Cancelled and not Rejected);
      AssertFalse(Module.Table16.Active);
      WriterInterface := nil;
      DialogInterface := nil;
      Factory := nil;
    end;
  finally
    DataModule2 := PreviousModule;
    WriterInterface := nil;
    DialogInterface := nil;
    Factory := nil;
    Change.Free;
    if Module <> nil then
    begin
      Module.Table16.Close;
      Module.Table16.Transaction := nil;
      Module.Table16.Database := nil;
    end;
    Module.Free;
    Query.Free;
    Transaction.Free;
    Connection.Free;
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestGlobalFactoryPreservesCancellationWithoutModule;
var
  PreviousModule, NewModule: TGenealogyDataModule;
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
  Factory: IUnit18ExportSourceFactory;
  Writer: TFakeUnit18TextWriterFactory;
  WriterInterface: IUnit18TextWriterFactory;
  Change: TDialogModuleChange;
  Rejected: Boolean;
begin
  Application.Initialize;
  PreviousModule := DataModule2;
  NewModule := nil;
  Change := nil;
  DialogInterface := nil;
  Factory := nil;
  WriterInterface := nil;
  try
    DataModule2 := nil;
    Factory := TUnit18GlobalDataSetExportSourceFactory.Create;
    NewModule := CreateSyntheticExportModule;
    Change := TDialogModuleChange.Create;
    Change.NewModule := NewModule;
    Change.ChangeKind := 0;
    Dialog := TFakeUnit18SaveDialog.Create;
    DialogInterface := Dialog;
    Dialog.OnExecute := @Change.Execute;
    Dialog.Accepted := False;
    Writer := TFakeUnit18TextWriterFactory.Create;
    WriterInterface := Writer;
    AssertFalse('Cancellation must work without an initial module.',
      RunUnit18SaveWorkflow(DialogInterface, Factory, WriterInterface, nil));
    AssertEquals(0, Writer.CreateCount);
    Dialog.Accepted := True;
    Dialog.CurrentFileName := 'synthetic.txt';
    Rejected := False;
    try
      RunUnit18SaveWorkflow(DialogInterface, Factory, WriterInterface, nil);
    except
      on EUnit18ExportSourceUnavailable do Rejected := True;
    end;
    AssertTrue('A factory without an original module must not adopt a later one.',
      Rejected);
    AssertEquals(0, Writer.CreateCount);
  finally
    DataModule2 := PreviousModule;
    WriterInterface := nil;
    Factory := nil;
    DialogInterface := nil;
    Change.Free;
    NewModule.Free;
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.TestGlobalFactoryRejectsDestroyedModule;
var
  PreviousModule, OldModule: TGenealogyDataModule;
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
  Factory: IUnit18ExportSourceFactory;
  Writer: TFakeUnit18TextWriterFactory;
  WriterInterface: IUnit18TextWriterFactory;
  Change: TDialogModuleChange;
  Rejected: Boolean;
begin
  Application.Initialize;
  PreviousModule := DataModule2;
  OldModule := nil;
  Change := nil;
  DialogInterface := nil;
  Factory := nil;
  WriterInterface := nil;
  try
    OldModule := CreateSyntheticExportModule;
    DataModule2 := OldModule;
    Factory := TUnit18GlobalDataSetExportSourceFactory.Create;
    Change := TDialogModuleChange.Create;
    Change.OldModule := OldModule;
    Change.ChangeKind := 3;
    Dialog := TFakeUnit18SaveDialog.Create;
    DialogInterface := Dialog;
    Dialog.Accepted := True;
    Dialog.CurrentFileName := 'synthetic.txt';
    Dialog.OnExecute := @Change.Execute;
    Writer := TFakeUnit18TextWriterFactory.Create;
    WriterInterface := Writer;
    Rejected := False;
    try
      RunUnit18SaveWorkflow(DialogInterface, Factory, WriterInterface, nil);
    except
      on EUnit18ExportSourceUnavailable do Rejected := True;
    end;
    AssertTrue('A destroyed original module must be rejected.', Rejected);
    AssertEquals(0, Writer.CreateCount);
  finally
    if Change <> nil then OldModule := Change.OldModule;
    DataModule2 := PreviousModule;
    WriterInterface := nil;
    Factory := nil;
    DialogInterface := nil;
    Change.Free;
    OldModule.Free;
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.TestGlobalFactoryExportsFromUnchangedModule;
var
  PreviousModule, Module: TGenealogyDataModule;
  Connection: TSQLite3Connection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
  Factory: IUnit18ExportSourceFactory;
  Writer: TFakeUnit18TextWriterFactory;
  WriterInterface: IUnit18TextWriterFactory;
begin
  Application.Initialize;
  PreviousModule := DataModule2;
  Module := nil;
  Connection := nil;
  Transaction := nil;
  Query := nil;
  DialogInterface := nil;
  Factory := nil;
  WriterInterface := nil;
  try
    Module := CreateSyntheticExportModule;
    Connection := TSQLite3Connection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Connection.DatabaseName := ':memory:';
    Connection.OpenFlags := [sofReadWrite, sofCreate, sofMemory];
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Connection.Connected := True;
    Query.Database := Connection;
    Query.Transaction := Transaction;
    Query.SQL.Text := 'create table synthetic_export (Nummer integer, ' +
      'Name varchar(40), Gebtag varchar(10), Gebmonat varchar(10), ' +
      'Gebjahr varchar(10), Gebort varchar(40), Sttag varchar(10), ' +
      'Stmonat varchar(10), Stjahr varchar(10), Stort varchar(40), ' +
      'Htag varchar(10), Hmonat varchar(10), Hjahr varchar(10), ' +
      'Hort varchar(40), Hname varchar(40))';
    Query.ExecSQL;
    Query.SQL.Text := 'insert into synthetic_export (Nummer, Name) ' +
      'values (101, ''synthetic-old'')';
    Query.ExecSQL;
    Transaction.Commit;
    Module.Table16.Database := Connection;
    Module.Table16.Transaction := Transaction;
    Module.Table16.TableName := 'synthetic_export';
    Module.Table16.Open;
    DataModule2 := Module;
    Factory := TUnit18GlobalDataSetExportSourceFactory.Create;
    Dialog := TFakeUnit18SaveDialog.Create;
    DialogInterface := Dialog;
    Dialog.Accepted := True;
    Dialog.CurrentFileName := 'synthetic.txt';
    Writer := TFakeUnit18TextWriterFactory.Create;
    WriterInterface := Writer;
    AssertTrue('The unchanged source must still export.',
      RunUnit18SaveWorkflow(DialogInterface, Factory, WriterInterface, @PreserveDate));
    AssertEquals(1, Writer.CreateCount);
    AssertEquals(3, Writer.Writer.Lines.Count);
    AssertEquals(Unit18ExportHeader, Writer.Writer.Lines[0]);
    AssertTrue('The original synthetic row must reach the writer.',
      Pos('synthetic-old', Writer.Writer.Lines[2]) > 0);
    AssertTrue(Writer.Writer.Closed);
    Factory := nil;
    AssertTrue('Releasing the factory must not close its borrowed dataset.',
      Module.Table16.Active);
  finally
    DataModule2 := PreviousModule;
    WriterInterface := nil;
    Factory := nil;
    DialogInterface := nil;
    if Module <> nil then
    begin
      Module.Table16.Close;
      Module.Table16.Transaction := nil;
      Module.Table16.Database := nil;
    end;
    Module.Free;
    Query.Free;
    Transaction.Free;
    Connection.Free;
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestGlobalFactoryCharacterizesInPlaceRebinding;
var
  PreviousModule, Module: TGenealogyDataModule;
  OriginalDataSet: Cmp_SQLTable.TSQLTable;
  Connections: array[0..1] of TSQLite3Connection;
  Transactions: array[0..1] of TSQLTransaction;
  AlternateTransaction: TSQLTransaction;
  Query: TSQLQuery;
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
  Factory: IUnit18ExportSourceFactory;
  Writer: TFakeUnit18TextWriterFactory;
  WriterInterface: IUnit18TextWriterFactory;
  Change: TDialogDataSetRebind;
  I, Scenario: Integer;
  Rejected, Cancelled: Boolean;
begin
  Application.Initialize;
  PreviousModule := DataModule2;
  Module := nil;
  Query := nil;
  Change := nil;
  AlternateTransaction := nil;
  DialogInterface := nil;
  Factory := nil;
  WriterInterface := nil;
  for I := 0 to 1 do
  begin
    Connections[I] := nil;
    Transactions[I] := nil;
  end;
  try
    Module := CreateSyntheticExportModule;
    OriginalDataSet := Module.Table16;
    Query := TSQLQuery.Create(nil);
    for I := 0 to 1 do
    begin
      Connections[I] := TSQLite3Connection.Create(nil);
      Transactions[I] := TSQLTransaction.Create(nil);
      Connections[I].DatabaseName := ':memory:';
      Connections[I].OpenFlags := [sofReadWrite, sofCreate, sofMemory];
      Connections[I].Transaction := Transactions[I];
      Transactions[I].Database := Connections[I];
      Connections[I].Connected := True;
      Query.Database := Connections[I];
      Query.Transaction := Transactions[I];
      Query.SQL.Text := 'create table synthetic_export (Nummer integer, ' +
        'Name varchar(40), Gebtag varchar(10), Gebmonat varchar(10), ' +
        'Gebjahr varchar(10), Gebort varchar(40), Sttag varchar(10), ' +
        'Stmonat varchar(10), Stjahr varchar(10), Stort varchar(40), ' +
        'Htag varchar(10), Hmonat varchar(10), Hjahr varchar(10), ' +
        'Hort varchar(40), Hname varchar(40))';
      Query.ExecSQL;
      if I = 0 then
        Query.SQL.Text := 'insert into synthetic_export (Nummer, Name) ' +
          'values (101, ''synthetic-old'')'
      else
        Query.SQL.Text := 'insert into synthetic_export (Nummer, Name) ' +
          'values (202, ''synthetic-new'')';
      Query.ExecSQL;
      if I = 0 then
      begin
        Query.SQL.Text := 'create table synthetic_alternate as ' +
          'select * from synthetic_export';
        Query.ExecSQL;
      end;
      Transactions[I].Commit;
      Query.Transaction := nil;
      Query.Database := nil;
    end;
    Module.Table16.TableName := 'synthetic_export';
    Change := TDialogDataSetRebind.Create;
    Change.DataSet := Module.Table16;
    Change.OriginalConnection := Connections[0];
    Change.OriginalTransaction := Transactions[0];
    Change.OtherConnection := Connections[1];
    Change.OtherTransaction := Transactions[1];
    AlternateTransaction := TSQLTransaction.Create(nil);
    AlternateTransaction.Database := Connections[0];
    Change.AlternateTransaction := AlternateTransaction;
    DataModule2 := Module;
    for Scenario := 0 to 8 do
    begin
      Module.Table16.Close;
      Module.Table16.TableName := 'synthetic_export';
      Change.Bind(Connections[0], Transactions[0]);
      if Scenario in [5, 8] then
      begin
        Module.Table16.Close;
        Module.Table16.Transaction := nil;
        Module.Table16.Database := nil;
      end
      else if Scenario = 7 then Module.Table16.Close;
      Change.RebindCount := 0;
      Change.ReturnToOriginal := Scenario = 1;
      case Scenario of
        3: Change.ChangeKind := 1;
        4, 6: Change.ChangeKind := 2;
        5, 7, 8: Change.ChangeKind := 3;
      else
        Change.ChangeKind := 0;
      end;
      Factory := TUnit18GlobalDataSetExportSourceFactory.Create;
      Dialog := TFakeUnit18SaveDialog.Create;
      DialogInterface := Dialog;
      Dialog.Accepted := not (Scenario in [2, 6, 8]);
      Dialog.CurrentFileName := 'synthetic.txt';
      Dialog.OnExecute := @Change.Execute;
      Writer := TFakeUnit18TextWriterFactory.Create;
      WriterInterface := Writer;
      Rejected := False;
      Cancelled := False;
      try
        Cancelled := not RunUnit18SaveWorkflow(DialogInterface, Factory,
          WriterInterface, @PreserveDate);
      except
        on EUnit18ExportSourceUnavailable do Rejected := True;
      end;
      if Scenario in [2, 6, 8] then
      begin
        AssertTrue('Cancel must not validate the changed binding.',
          Cancelled and not Rejected);
        AssertEquals(0, Writer.CreateCount);
      end
      else if Scenario in [1, 7] then
      begin
        AssertFalse(Cancelled or Rejected);
        AssertEquals(1, Writer.CreateCount);
        AssertEquals(3, Writer.Writer.Lines.Count);
        AssertTrue('The original source must be used.',
          Pos('synthetic-old', Writer.Writer.Lines[2]) > 0);
      end
      else
      begin
        AssertTrue('Changed binding must be rejected, case ' +
          IntToStr(Scenario), Rejected);
        AssertEquals('No writer for a changed binding.', 0, Writer.CreateCount);
      end;
      AssertTrue('The module and dataset identities must remain unchanged.',
        (DataModule2 = Module) and (Module.Table16 = OriginalDataSet));
      if Scenario = 1 then
      begin
        AssertEquals(2, Change.RebindCount);
        AssertTrue(Module.Table16.Database = Connections[0]);
      end
      else if Scenario in [0, 2] then
      begin
        AssertEquals(1, Change.RebindCount);
        AssertTrue(Module.Table16.Database = Connections[1]);
      end
      else AssertEquals(1, Change.RebindCount);
      WriterInterface := nil;
      DialogInterface := nil;
      Factory := nil;
    end;
  finally
    DataModule2 := PreviousModule;
    WriterInterface := nil;
    DialogInterface := nil;
    Factory := nil;
    Change.Free;
    if Module <> nil then
    begin
      Module.Table16.Close;
      Module.Table16.Transaction := nil;
      Module.Table16.Database := nil;
    end;
    Module.Free;
    Query.Free;
    AlternateTransaction.Free;
    for I := 0 to 1 do
    begin
      Transactions[I].Free;
      Connections[I].Free;
    end;
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestGlobalFactoryCharacterizesConnectionTargetChange;
var
  PreviousModule, Module: TGenealogyDataModule;
  OriginalDataSet: Cmp_SQLTable.TSQLTable;
  Connection: TSQLite3Connection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
  Factory: IUnit18ExportSourceFactory;
  Writer: TFakeUnit18TextWriterFactory;
  WriterInterface: IUnit18TextWriterFactory;
  Change: TDialogConnectionTargetChange;
  Directory: string;
  Paths: array[0..1] of string;
  I, Scenario: Integer;
  Rejected, Cancelled: Boolean;
begin
  Application.Initialize;
  PreviousModule := DataModule2;
  Directory := CreateExportTestDirectory;
  Paths[0] := IncludeTrailingPathDelimiter(Directory) + 'first.sqlite';
  Paths[1] := IncludeTrailingPathDelimiter(Directory) + 'second.sqlite';
  Module := nil;
  Connection := nil;
  Transaction := nil;
  Query := nil;
  Change := nil;
  DialogInterface := nil;
  Factory := nil;
  WriterInterface := nil;
  try
    Module := CreateSyntheticExportModule;
    OriginalDataSet := Module.Table16;
    Connection := TSQLite3Connection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Connection.OpenFlags := [sofReadWrite, sofCreate];
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Query.Database := Connection;
    Query.Transaction := Transaction;
    for I := 0 to 1 do
    begin
      Connection.DatabaseName := Paths[I];
      Connection.Connected := True;
      Query.SQL.Text := 'create table synthetic_export (Nummer integer, ' +
        'Name varchar(40), Gebtag varchar(10), Gebmonat varchar(10), ' +
        'Gebjahr varchar(10), Gebort varchar(40), Sttag varchar(10), ' +
        'Stmonat varchar(10), Stjahr varchar(10), Stort varchar(40), ' +
        'Htag varchar(10), Hmonat varchar(10), Hjahr varchar(10), ' +
        'Hort varchar(40), Hname varchar(40))';
      Query.ExecSQL;
      if I = 0 then
        Query.SQL.Text := 'insert into synthetic_export (Nummer, Name) ' +
          'values (101, ''synthetic-old'')'
      else
        Query.SQL.Text := 'insert into synthetic_export (Nummer, Name) ' +
          'values (202, ''synthetic-new'')';
      Query.ExecSQL;
      Transaction.Commit;
      Connection.Connected := False;
    end;
    Query.Free;
    Query := nil;
    Connection.OpenFlags := [sofReadWrite];
    Connection.DatabaseName := Paths[0];
    Connection.Connected := True;
    Module.Table16.Database := Connection;
    Module.Table16.Transaction := Transaction;
    Module.Table16.TableName := 'synthetic_export';
    Module.Table16.Open;
    DataModule2 := Module;
    Change := TDialogConnectionTargetChange.Create;
    Change.DataSet := Module.Table16;
    Change.Connection := Connection;
    Change.Transaction := Transaction;
    Change.OriginalTarget := Paths[0];
    Change.OtherTarget := Paths[1];
    for Scenario := 0 to 5 do
    begin
      if Connection.DatabaseName <> Paths[0] then Change.Retarget(Paths[0]);
      if Scenario in [3, 4] then
      begin
        Module.Table16.Close;
        if Transaction.Active then Transaction.Commit;
        Connection.Connected := False;
        Connection.DatabaseName := '';
      end;
      Change.ChangeCount := 0;
      Change.ReturnToOriginal := Scenario = 1;
      Factory := TUnit18GlobalDataSetExportSourceFactory.Create;
      Dialog := TFakeUnit18SaveDialog.Create;
      DialogInterface := Dialog;
      Dialog.Accepted := not (Scenario in [2, 4]);
      Dialog.CurrentFileName := 'synthetic.txt';
      if Scenario <> 5 then Dialog.OnExecute := @Change.Execute;
      Writer := TFakeUnit18TextWriterFactory.Create;
      WriterInterface := Writer;
      Rejected := False;
      Cancelled := False;
      try
        Cancelled := not RunUnit18SaveWorkflow(DialogInterface, Factory,
          WriterInterface, @PreserveDate);
      except
        on EUnit18ExportSourceUnavailable do Rejected := True;
      end;
      if Scenario in [2, 4] then
      begin
        AssertTrue('Cancellation must not validate the target.',
          Cancelled and not Rejected);
        AssertEquals(0, Writer.CreateCount);
      end
      else if Scenario in [1, 5] then
      begin
        AssertFalse(Cancelled or Rejected);
        AssertEquals(1, Writer.CreateCount);
        AssertEquals(3, Writer.Writer.Lines.Count);
        AssertTrue('The original target row must be exported.',
          Pos('synthetic-old', Writer.Writer.Lines[2]) > 0);
      end
      else
      begin
        AssertTrue('Changed target must be rejected, case ' +
          IntToStr(Scenario), Rejected);
        AssertEquals('No writer for a changed target.', 0, Writer.CreateCount);
      end;
      AssertTrue((DataModule2 = Module) and (Module.Table16 = OriginalDataSet));
      AssertTrue(Module.Table16.Database = Connection);
      AssertTrue(Module.Table16.Transaction = Transaction);
      if Scenario = 5 then AssertEquals(0, Change.ChangeCount)
      else if Scenario = 1 then AssertEquals(2, Change.ChangeCount)
      else AssertEquals(1, Change.ChangeCount);
      if Scenario in [1, 5] then AssertEquals(Paths[0], Connection.DatabaseName)
      else AssertEquals(Paths[1], Connection.DatabaseName);
      WriterInterface := nil;
      DialogInterface := nil;
      Factory := nil;
    end;
  finally
    DataModule2 := PreviousModule;
    WriterInterface := nil;
    DialogInterface := nil;
    Factory := nil;
    Change.Free;
    if Module <> nil then
    begin
      Module.Table16.Close;
      Module.Table16.Transaction := nil;
      Module.Table16.Database := nil;
    end;
    Module.Free;
    Query.Free;
    Transaction.Free;
    Connection.Free;
    for I := 0 to 1 do
      if FileExists(Paths[I]) and not DeleteFile(Paths[I]) then
        raise Exception.Create('Could not remove a synthetic SQLite database.');
    if not RemoveDir(Directory) then
      raise Exception.Create('Could not remove the synthetic SQLite directory.');
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestGlobalFactoryCharacterizesSamePathReplacement;
var
  PreviousModule, Module: TGenealogyDataModule;
  OriginalDataSet: Cmp_SQLTable.TSQLTable;
  Connection: TSQLite3Connection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
  Factory: IUnit18ExportSourceFactory;
  Writer: TFakeUnit18TextWriterFactory;
  WriterInterface: IUnit18TextWriterFactory;
  Replacement: TDialogDatabaseFileReplacement;
  Directory: string;
  Paths: array[0..2] of string;
  BeforeBytes: array[0..1] of TMemoryStream;
  AfterBytes: TMemoryStream;
  I, Scenario: Integer;
begin
  Application.Initialize;
  PreviousModule := DataModule2;
  Directory := CreateExportTestDirectory;
  Paths[0] := IncludeTrailingPathDelimiter(Directory) + 'target.sqlite';
  Paths[1] := IncludeTrailingPathDelimiter(Directory) + 'replacement.sqlite';
  Paths[2] := IncludeTrailingPathDelimiter(Directory) + 'original.sqlite';
  Module := nil;
  Connection := nil;
  Transaction := nil;
  Query := nil;
  Replacement := nil;
  DialogInterface := nil;
  Factory := nil;
  WriterInterface := nil;
  BeforeBytes[0] := nil;
  BeforeBytes[1] := nil;
  AfterBytes := nil;
  try
    Module := CreateSyntheticExportModule;
    OriginalDataSet := Module.Table16;
    Connection := TSQLite3Connection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Query := TSQLQuery.Create(nil);
    Connection.OpenFlags := [sofReadWrite, sofCreate];
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Query.Database := Connection;
    Query.Transaction := Transaction;
    for I := 0 to 1 do
    begin
      Connection.DatabaseName := Paths[I];
      Connection.Connected := True;
      Query.SQL.Text := 'create table synthetic_export (Nummer integer, ' +
        'Name varchar(40), Gebtag varchar(10), Gebmonat varchar(10), ' +
        'Gebjahr varchar(10), Gebort varchar(40), Sttag varchar(10), ' +
        'Stmonat varchar(10), Stjahr varchar(10), Stort varchar(40), ' +
        'Htag varchar(10), Hmonat varchar(10), Hjahr varchar(10), ' +
        'Hort varchar(40), Hname varchar(40))';
      Query.ExecSQL;
      if I = 0 then
        Query.SQL.Text := 'insert into synthetic_export (Nummer, Name) ' +
          'values (101, ''synthetic-old'')'
      else
        Query.SQL.Text := 'insert into synthetic_export (Nummer, Name) ' +
          'values (202, ''synthetic-new'')';
      Query.ExecSQL;
      Transaction.Commit;
      Connection.Connected := False;
      BeforeBytes[I] := TMemoryStream.Create;
      BeforeBytes[I].LoadFromFile(Paths[I]);
    end;
    Query.Free;
    Query := nil;
    AfterBytes := TMemoryStream.Create;
    Connection.OpenFlags := [sofReadWrite];
    Connection.DatabaseName := Paths[0];
    Connection.Connected := True;
    Module.Table16.Database := Connection;
    Module.Table16.Transaction := Transaction;
    Module.Table16.TableName := 'synthetic_export';
    Module.Table16.Open;
    DataModule2 := Module;
    Replacement := TDialogDatabaseFileReplacement.Create;
    Replacement.DataSet := Module.Table16;
    Replacement.Connection := Connection;
    Replacement.Transaction := Transaction;
    Replacement.TargetPath := Paths[0];
    Replacement.ReplacementPath := Paths[1];
    Replacement.OriginalPath := Paths[2];
    for Scenario := 0 to 1 do
    begin
      Factory := TUnit18GlobalDataSetExportSourceFactory.Create;
      Dialog := TFakeUnit18SaveDialog.Create;
      DialogInterface := Dialog;
      Dialog.Accepted := Scenario = 0;
      Dialog.CurrentFileName := 'synthetic.txt';
      Dialog.OnExecute := @Replacement.Execute;
      Writer := TFakeUnit18TextWriterFactory.Create;
      WriterInterface := Writer;
      if Scenario = 0 then
      begin
        AssertTrue(RunUnit18SaveWorkflow(DialogInterface, Factory,
          WriterInterface, @PreserveDate));
        AssertEquals(1, Writer.CreateCount);
        AssertEquals(3, Writer.Writer.Lines.Count);
        AssertTrue('The replacement row is exported at the unchanged path.',
          Pos('synthetic-new', Writer.Writer.Lines[2]) > 0);
      end
      else
      begin
        AssertFalse(RunUnit18SaveWorkflow(DialogInterface, Factory,
          WriterInterface, @PreserveDate));
        AssertEquals(0, Writer.CreateCount);
        AssertEquals('synthetic-new', Module.Table16.FieldByName('Name').AsString);
      end;
      AssertTrue((DataModule2 = Module) and (Module.Table16 = OriginalDataSet));
      AssertTrue((Module.Table16.Database = Connection) and
        (Module.Table16.Transaction = Transaction));
      AssertEquals(Paths[0], Connection.DatabaseName);
      WriterInterface := nil;
      DialogInterface := nil;
      Factory := nil;
      Module.Table16.Close;
      if Transaction.Active then Transaction.Commit;
      Connection.Connected := False;
      for I := 0 to 1 do
      begin
        AfterBytes.Clear;
        if I = 0 then AfterBytes.LoadFromFile(Paths[2])
        else AfterBytes.LoadFromFile(Paths[0]);
        AssertEquals('Synthetic database size changed.', BeforeBytes[I].Size,
          AfterBytes.Size);
        AssertTrue('Synthetic database bytes changed.',
          CompareMem(BeforeBytes[I].Memory, AfterBytes.Memory, AfterBytes.Size));
      end;
      if not RenameFile(Paths[0], Paths[1]) or
        not RenameFile(Paths[2], Paths[0]) then
        raise Exception.Create('Could not restore the synthetic test files.');
      Connection.Connected := True;
      Module.Table16.Open;
      AssertEquals('synthetic-old', Module.Table16.FieldByName('Name').AsString);
    end;
  finally
    DataModule2 := PreviousModule;
    WriterInterface := nil;
    DialogInterface := nil;
    Factory := nil;
    Replacement.Free;
    if Module <> nil then
    begin
      Module.Table16.Close;
      Module.Table16.Transaction := nil;
      Module.Table16.Database := nil;
    end;
    Module.Free;
    Query.Free;
    Transaction.Free;
    Connection.Free;
    BeforeBytes[0].Free;
    BeforeBytes[1].Free;
    AfterBytes.Free;
    for I := 0 to 2 do
      if FileExists(Paths[I]) and not DeleteFile(Paths[I]) then
        raise Exception.Create('Could not remove a synthetic SQLite database.');
    if not RemoveDir(Directory) then
      raise Exception.Create('Could not remove the synthetic SQLite directory.');
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestGlobalFactoryRejectsDestroyedBinding;
var
  PreviousModule, Module: TGenealogyDataModule;
  Connection, ReplacementConnection: TSQLite3Connection;
  Transaction, ReplacementTransaction: TSQLTransaction;
  Query: TSQLQuery;
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
  Factory: IUnit18ExportSourceFactory;
  Writer: TFakeUnit18TextWriterFactory;
  WriterInterface: IUnit18TextWriterFactory;
  Scenario: Integer;
  Rejected: Boolean;
begin
  Application.Initialize;
  PreviousModule := DataModule2;
  try
    for Scenario := 0 to 1 do
    begin
      Module := nil;
      Connection := nil;
      ReplacementConnection := nil;
      Transaction := nil;
      ReplacementTransaction := nil;
      Query := nil;
      Factory := nil;
      DialogInterface := nil;
      WriterInterface := nil;
      try
        Module := CreateSyntheticExportModule;
        Connection := TSQLite3Connection.Create(nil);
        Transaction := TSQLTransaction.Create(nil);
        Query := TSQLQuery.Create(nil);
        Connection.DatabaseName := ':memory:';
        Connection.OpenFlags := [sofReadWrite, sofCreate, sofMemory];
        Connection.Transaction := Transaction;
        Transaction.Database := Connection;
        Connection.Connected := True;
        Query.Database := Connection;
        Query.Transaction := Transaction;
        Query.SQL.Text := 'create table synthetic_export (value integer)';
        Query.ExecSQL;
        Transaction.Commit;
        Query.Free;
        Query := nil;
        Module.Table16.Database := Connection;
        Module.Table16.Transaction := Transaction;
        Module.Table16.TableName := 'synthetic_export';
        Module.Table16.Open;
        DataModule2 := Module;
        Factory := TUnit18GlobalDataSetExportSourceFactory.Create;
        Module.Table16.Close;
        Module.Table16.Transaction := nil;
        Module.Table16.Database := nil;
        if Transaction.Active then Transaction.Commit;
        if Scenario = 0 then
        begin
          FreeAndNil(Connection);
          ReplacementConnection := TSQLite3Connection.Create(nil);
          ReplacementConnection.DatabaseName := ':memory:';
          ReplacementConnection.OpenFlags := [sofReadWrite, sofCreate, sofMemory];
          ReplacementTransaction := TSQLTransaction.Create(nil);
          ReplacementConnection.Transaction := ReplacementTransaction;
          ReplacementTransaction.Database := ReplacementConnection;
          ReplacementConnection.Connected := True;
          Query := TSQLQuery.Create(nil);
          Query.Database := ReplacementConnection;
          Query.Transaction := ReplacementTransaction;
          Query.SQL.Text := 'create table synthetic_export (value integer)';
          Query.ExecSQL;
          ReplacementTransaction.Commit;
          Module.Table16.Database := ReplacementConnection;
        end
        else
        begin
          Connection.Transaction := nil;
          FreeAndNil(Transaction);
          ReplacementTransaction := TSQLTransaction.Create(nil);
          Connection.Transaction := ReplacementTransaction;
          ReplacementTransaction.Database := Connection;
          Module.Table16.Database := Connection;
        end;
        Module.Table16.Transaction := ReplacementTransaction;
        Module.Table16.Open;
        Dialog := TFakeUnit18SaveDialog.Create;
        DialogInterface := Dialog;
        Dialog.Accepted := True;
        Dialog.CurrentFileName := 'synthetic.txt';
        Writer := TFakeUnit18TextWriterFactory.Create;
        WriterInterface := Writer;
        Rejected := False;
        try
          RunUnit18SaveWorkflow(DialogInterface, Factory, WriterInterface, nil);
        except
          on EUnit18ExportSourceUnavailable do Rejected := True;
        end;
        AssertTrue('Destroyed binding must be rejected, case ' +
          IntToStr(Scenario), Rejected);
        AssertEquals(0, Writer.CreateCount);
        Factory := nil;
        AssertTrue('Factory destruction must leave the new dataset active.',
          Module.Table16.Active);
      finally
        DataModule2 := nil;
        WriterInterface := nil;
        DialogInterface := nil;
        Factory := nil;
        if Module <> nil then
        begin
          Module.Table16.Close;
          Module.Table16.Transaction := nil;
          Module.Table16.Database := nil;
        end;
        Module.Free;
        Query.Free;
        ReplacementTransaction.Free;
        Transaction.Free;
        ReplacementConnection.Free;
        Connection.Free;
      end;
    end;
  finally
    DataModule2 := PreviousModule;
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestStagedExportPreservesOutputOnIterationFailure;
var
  Directory, OutputFile: string;
  Dialog: TFakeUnit18SaveDialog;
  DialogIntf: IUnit18SaveDialog;
  SourceFactory: TFakeUnit18ExportSourceFactory;
  SourceFactoryIntf: IUnit18ExportSourceFactory;
  WriterFactory: IUnit18TextWriterFactory;
  Contents: TStringList;
  Raised: Boolean;
begin
  Directory := CreateExportTestDirectory;
  OutputFile := IncludeTrailingPathDelimiter(Directory) + 'output-'#$C3#$A4'.txt';
  Dialog := TFakeUnit18SaveDialog.Create;
  DialogIntf := Dialog;
  SourceFactory := TFakeUnit18ExportSourceFactory.Create;
  SourceFactoryIntf := SourceFactory;
  WriterFactory := TUnit18TextFileWriterFactory.Create;
  Contents := TStringList.Create;
  try
    Contents.Add('Existing output');
    Contents.SaveToFile(OutputFile);
    Dialog.Accepted := True;
    Dialog.CurrentFileName := OutputFile;
    SourceFactory.FailDuringIteration := True;
    Raised := False;
    try
      RunUnit18SaveWorkflow(DialogIntf, SourceFactoryIntf, WriterFactory,
        @PreserveDate);
    except
      on E: Exception do
        Raised := E.Message = 'Synthetic iteration failure.';
    end;
    AssertTrue('The iteration error must propagate.', Raised);
    Contents.LoadFromFile(OutputFile);
    AssertEquals(1, Contents.Count);
    AssertEquals('Existing output', Contents[0]);
    AssertEquals('The staged file must be removed.', 1,
      ExportDirectoryEntryCount(Directory));
  finally
    Contents.Free;
    WriterFactory := nil;
    SourceFactoryIntf := nil;
    DialogIntf := nil;
    DeleteFile(OutputFile);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestStagedExportPreservesOutputOnWriteFailure;
var
  Directory, OutputFile: string;
  Dialog: TFakeUnit18SaveDialog;
  DialogIntf: IUnit18SaveDialog;
  SourceFactory: IUnit18ExportSourceFactory;
  WriterFactory: IUnit18TextWriterFactory;
  Contents: TStringList;
  Raised: Boolean;
begin
  Directory := CreateExportTestDirectory;
  OutputFile := IncludeTrailingPathDelimiter(Directory) + 'output.txt';
  Dialog := TFakeUnit18SaveDialog.Create;
  DialogIntf := Dialog;
  SourceFactory := TFakeUnit18ExportSourceFactory.Create;
  WriterFactory := TFailingUnit18WriterFactory.Create;
  Contents := TStringList.Create;
  try
    Contents.Add('Existing output');
    Contents.SaveToFile(OutputFile);
    Dialog.Accepted := True;
    Dialog.CurrentFileName := OutputFile;
    Raised := False;
    try
      RunUnit18SaveWorkflow(DialogIntf, SourceFactory, WriterFactory,
        @PreserveDate);
    except
      on E: Exception do
        Raised := E.Message = 'Synthetic write failure.';
    end;
    AssertTrue('The write error must propagate.', Raised);
    Contents.LoadFromFile(OutputFile);
    AssertEquals(1, Contents.Count);
    AssertEquals('Existing output', Contents[0]);
    AssertEquals('The staged file must be removed.', 1,
      ExportDirectoryEntryCount(Directory));
    DeleteFile(OutputFile);
    Raised := False;
    try
      RunUnit18SaveWorkflow(DialogIntf, SourceFactory, WriterFactory,
        @PreserveDate);
    except
      on E: Exception do
        Raised := E.Message = 'Synthetic write failure.';
    end;
    AssertTrue(Raised);
    AssertFalse('Failed exports must not create output.', FileExists(OutputFile));
    AssertEquals(0, ExportDirectoryEntryCount(Directory));
  finally
    Contents.Free;
    WriterFactory := nil;
    SourceFactory := nil;
    DialogIntf := nil;
    DeleteFile(OutputFile);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestStagedExportReplacesOutputOnSuccess;
var
  Directory, OutputFile: string;
  Dialog: TFakeUnit18SaveDialog;
  DialogIntf: IUnit18SaveDialog;
  SourceFactory: IUnit18ExportSourceFactory;
  WriterFactory: IUnit18TextWriterFactory;
  Contents: TStringList;
begin
  Directory := CreateExportTestDirectory;
  OutputFile := IncludeTrailingPathDelimiter(Directory) + 'output-'#$C3#$A4'.txt';
  Dialog := TFakeUnit18SaveDialog.Create;
  DialogIntf := Dialog;
  SourceFactory := TFakeUnit18ExportSourceFactory.Create;
  WriterFactory := TUnit18TextFileWriterFactory.Create;
  Contents := TStringList.Create;
  try
    Contents.Add('Existing output');
    Contents.SaveToFile(OutputFile);
    Dialog.Accepted := True;
    Dialog.CurrentFileName := OutputFile;
    AssertTrue(RunUnit18SaveWorkflow(DialogIntf, SourceFactory, WriterFactory,
      @PreserveDate));
    Contents.LoadFromFile(OutputFile);
    AssertEquals(2, Contents.Count);
    AssertEquals(Unit18ExportHeader, Contents[0]);
    AssertEquals(' ', Contents[1]);
    AssertEquals('The staged file must be removed.', 1,
      ExportDirectoryEntryCount(Directory));
  finally
    Contents.Free;
    WriterFactory := nil;
    SourceFactory := nil;
    DialogIntf := nil;
    DeleteFile(OutputFile);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestStagedExportCleansUpAfterPublicationFailure;
var
  Directory, OutputDirectory: string;
  Dialog: TFakeUnit18SaveDialog;
  DialogIntf: IUnit18SaveDialog;
  SourceFactory: IUnit18ExportSourceFactory;
  WriterFactory: IUnit18TextWriterFactory;
  Raised: Boolean;
begin
  Directory := CreateExportTestDirectory;
  OutputDirectory := IncludeTrailingPathDelimiter(Directory) + 'output.txt';
  Dialog := TFakeUnit18SaveDialog.Create;
  DialogIntf := Dialog;
  SourceFactory := TFakeUnit18ExportSourceFactory.Create;
  WriterFactory := TUnit18TextFileWriterFactory.Create;
  try
    if not CreateDir(OutputDirectory) then
      raise Exception.Create('Could not create the synthetic destination.');
    Dialog.Accepted := True;
    Dialog.CurrentFileName := OutputDirectory;
    Raised := False;
    try
      RunUnit18SaveWorkflow(DialogIntf, SourceFactory, WriterFactory,
        @PreserveDate);
    except
      on E: EOSError do
        Raised := True;
    end;
    AssertTrue('Publication must fail rather than replace a directory.', Raised);
    AssertTrue(DirectoryExists(OutputDirectory));
    AssertEquals('The staged file must be removed.', 1,
      ExportDirectoryEntryCount(Directory));
  finally
    WriterFactory := nil;
    SourceFactory := nil;
    DialogIntf := nil;
    RemoveDir(OutputDirectory);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestStagedWriterMatchesDirectWriterBytes;
var
  Directory, DirectPath, StagedPath: string;
  DirectWriter, StagedWriter: IUnit18TextWriter;
  Factory: IUnit18TextWriterFactory;
  Publisher: IUnit18PublishWriter;
  DirectBytes, StagedBytes: TMemoryStream;
begin
  Directory := CreateExportTestDirectory;
  DirectPath := IncludeTrailingPathDelimiter(Directory) + 'direct.txt';
  StagedPath := IncludeTrailingPathDelimiter(Directory) + 'staged.txt';
  DirectBytes := TMemoryStream.Create;
  StagedBytes := TMemoryStream.Create;
  try
    DirectWriter := TUnit18TextFileWriter.Create(DirectPath);
    DirectWriter.WriteLine('Synthetic '#$C3#$A4#9'line');
    DirectWriter.Close;
    Factory := TUnit18TextFileWriterFactory.Create;
    StagedWriter := Factory.CreateWriter(StagedPath);
    StagedWriter.WriteLine('Synthetic '#$C3#$A4#9'line');
    StagedWriter.Close;
    AssertTrue(Supports(StagedWriter, IUnit18PublishWriter, Publisher));
    Publisher.Publish;
    DirectBytes.LoadFromFile(DirectPath);
    StagedBytes.LoadFromFile(StagedPath);
    AssertEquals(DirectBytes.Size, StagedBytes.Size);
    AssertTrue(CompareMem(DirectBytes.Memory, StagedBytes.Memory, DirectBytes.Size));
  finally
    Publisher := nil;
    StagedWriter := nil;
    DirectWriter := nil;
    Factory := nil;
    DirectBytes.Free;
    StagedBytes.Free;
    DeleteFile(DirectPath);
    DeleteFile(StagedPath);
    RemoveDir(Directory);
  end;
end;

procedure TTestAHW52Unit18SaveDialogWorkflow.
  TestFormSaveUsesInjectedWorkflowWithoutDialogOrFile;
var
  SourceForm: TTestableUnit18Form;
  Dialog: TFakeUnit18SaveDialog;
  DialogInterface: IUnit18SaveDialog;
begin
  SourceForm := TTestableUnit18Form.CreateNew(nil);
  Dialog := TFakeUnit18SaveDialog.Create;
  DialogInterface := Dialog;
  try
    SourceForm.DialogBoundary := DialogInterface;
    Dialog.Accepted := False;
    Dialog.CurrentFileName := 'synthetic-family';

    SourceForm.speichern(SourceForm);

    AssertEquals('FE', Dialog.Calls);
    AssertEquals('', Dialog.CurrentDefaultExt);
  finally
    SourceForm.Free;
    DialogInterface := nil;
  end;
end;

initialization
  RegisterTest(TTestAHW52Unit18SaveDialogWorkflow);

end.
