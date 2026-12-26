unit Unit18DataSetExportSource;

{$IFDEF FPC}
{$MODE DELPHI}
{$H+}
{$ENDIF}

interface

uses
  Classes, DB, SysUtils, Unit18ExportWorkflow, GenealogyDataModule;

type
  EUnit18ExportSourceUnavailable = class(EDatabaseError);

  TUnit18DataSetExportSource = class(TInterfacedObject,
    IUnit18ExportSource)
  private
    FDataSet: TDataSet;
    FDataModule: TGenealogyDataModule;
    FDataAccessGeneration: QWord;
    FHasDataModuleGuard: Boolean;
    FDataSetObserver: TComponent;
    function RequireDataSet: TDataSet;
  public
    constructor Create(DataSet: TDataSet;
      ADataModule: TGenealogyDataModule = nil);
    destructor Destroy; override;
    procedure First;
    function EOF: Boolean;
    function CurrentRow: TUnit18ExportRow;
    procedure Next;
  end;

implementation

type
  TUnit18DataSetObserver = class(TComponent)
  private
    FSource: TUnit18DataSetExportSource;
  protected
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
  public
    constructor CreateForSource(ASource: TUnit18DataSetExportSource);
  end;

constructor TUnit18DataSetObserver.CreateForSource(ASource: TUnit18DataSetExportSource);
begin
  inherited Create(nil);
  FSource := ASource;
end;

procedure TUnit18DataSetObserver.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FSource.FDataSet) then
    FSource.FDataSet := nil;
  if (Operation = opRemove) and (AComponent = FSource.FDataModule) then
    FSource.FDataModule := nil;
end;

constructor TUnit18DataSetExportSource.Create(DataSet: TDataSet;
  ADataModule: TGenealogyDataModule);
begin
  inherited Create;
  if DataSet = nil then
    raise EUnit18ExportArgumentError.Create('DataSet must not be nil.');
  if ADataModule <> nil then
  begin
    if not ADataModule.DataAccessGenerationAvailable then
      raise EUnit18ExportSourceUnavailable.Create(
        'The export data module generation is unavailable.');
    if ADataModule.Table16 <> DataSet then
      raise EUnit18ExportArgumentError.Create(
        'The export dataset must belong to the supplied data module.');
  end;
  FDataSet := DataSet;
  FDataModule := ADataModule;
  FHasDataModuleGuard := ADataModule <> nil;
  if FHasDataModuleGuard then
    FDataAccessGeneration := ADataModule.DataAccessGeneration;
  FDataSetObserver := TUnit18DataSetObserver.CreateForSource(Self);
  FDataSet.FreeNotification(FDataSetObserver);
  if FDataModule <> nil then
    FDataModule.FreeNotification(FDataSetObserver);
end;

destructor TUnit18DataSetExportSource.Destroy;
begin
  if (FDataSet <> nil) and (FDataSetObserver <> nil) then
    FDataSet.RemoveFreeNotification(FDataSetObserver);
  if (FDataModule <> nil) and (FDataSetObserver <> nil) then
    FDataModule.RemoveFreeNotification(FDataSetObserver);
  FDataSetObserver.Free;
  inherited Destroy;
end;

function TUnit18DataSetExportSource.RequireDataSet: TDataSet;
begin
  Result := FDataSet;
  if Result = nil then
    raise EUnit18ExportSourceUnavailable.Create(
      'The export dataset is no longer available.');
  if FHasDataModuleGuard then
  begin
    if FDataModule = nil then
      raise EUnit18ExportSourceUnavailable.Create(
        'The export data module is no longer available.');
    if not FDataModule.DataAccessGenerationAvailable or
       (FDataModule.DataAccessGeneration <> FDataAccessGeneration) or
       (FDataModule.Table16 <> Result) then
      raise EUnit18ExportSourceUnavailable.Create(
        'The export tenant has been reinitialized.');
  end;
end;

procedure TUnit18DataSetExportSource.First;
begin
  RequireDataSet.First;
end;

function TUnit18DataSetExportSource.EOF: Boolean;
begin
  Result := RequireDataSet.EOF;
end;

function TUnit18DataSetExportSource.CurrentRow: TUnit18ExportRow;
var
  DataSet: TDataSet;
begin
  DataSet := RequireDataSet;
  Result.Number := DataSet.FieldByName('Nummer').AsInteger;
  Result.Name := DataSet.FieldByName('Name').AsString;
  Result.BirthDay := DataSet.FieldByName('Gebtag').AsString;
  Result.BirthMonth := DataSet.FieldByName('Gebmonat').AsString;
  Result.BirthYear := DataSet.FieldByName('Gebjahr').AsString;
  Result.BirthPlace := DataSet.FieldByName('Gebort').AsString;
  Result.DeathDay := DataSet.FieldByName('Sttag').AsString;
  Result.DeathMonth := DataSet.FieldByName('Stmonat').AsString;
  Result.DeathYear := DataSet.FieldByName('Stjahr').AsString;
  Result.DeathPlace := DataSet.FieldByName('Stort').AsString;
  Result.HDay := DataSet.FieldByName('Htag').AsString;
  Result.HMonth := DataSet.FieldByName('Hmonat').AsString;
  Result.HYear := DataSet.FieldByName('Hjahr').AsString;
  Result.HPlace := DataSet.FieldByName('Hort').AsString;
  Result.HName := DataSet.FieldByName('Hname').AsString;
end;

procedure TUnit18DataSetExportSource.Next;
begin
  RequireDataSet.Next;
end;

end.
