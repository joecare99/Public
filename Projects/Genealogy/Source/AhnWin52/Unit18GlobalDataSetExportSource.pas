unit Unit18GlobalDataSetExportSource;

{$IFDEF FPC}
{$MODE DELPHI}
{$H+}
{$ENDIF}

interface

uses
  Classes, DB, Unit18ExportWorkflow;

type
  TUnit18GlobalDataSetExportSourceFactory = class(TInterfacedObject,
    IUnit18ExportSourceFactory)
  private
    FDataModule: TComponent;
    FDataSet: TDataSet;
    FObserver: TComponent;
  public
    constructor Create;
    destructor Destroy; override;
    function CreateSource: IUnit18ExportSource;
  end;

implementation

uses
  Unit18DataSetExportSource, GenealogyDataModule;

type
  TUnit18FactoryObserver = class(TComponent)
  private
    FFactory: TUnit18GlobalDataSetExportSourceFactory;
  protected
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
  public
    constructor CreateForFactory(AFactory: TUnit18GlobalDataSetExportSourceFactory);
  end;

constructor TUnit18FactoryObserver.CreateForFactory(
  AFactory: TUnit18GlobalDataSetExportSourceFactory);
begin
  inherited Create(nil);
  FFactory := AFactory;
end;

procedure TUnit18FactoryObserver.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation = opRemove then
  begin
    if AComponent = FFactory.FDataModule then
      FFactory.FDataModule := nil;
    if AComponent = FFactory.FDataSet then
      FFactory.FDataSet := nil;
  end;
end;

constructor TUnit18GlobalDataSetExportSourceFactory.Create;
begin
  inherited Create;
  FDataModule := DataModule2;
  if FDataModule <> nil then
    FDataSet := TGenealogyDataModule(FDataModule).Table16;
  FObserver := TUnit18FactoryObserver.CreateForFactory(Self);
  if FDataModule <> nil then
    FDataModule.FreeNotification(FObserver);
  if FDataSet <> nil then
    FDataSet.FreeNotification(FObserver);
end;

destructor TUnit18GlobalDataSetExportSourceFactory.Destroy;
begin
  if FObserver <> nil then
  begin
    if FDataModule <> nil then
      FDataModule.RemoveFreeNotification(FObserver);
    if FDataSet <> nil then
      FDataSet.RemoveFreeNotification(FObserver);
  end;
  FObserver.Free;
  inherited Destroy;
end;

function TUnit18GlobalDataSetExportSourceFactory.CreateSource:
  IUnit18ExportSource;
begin
  if (FDataModule = nil) or (FDataSet = nil) or
    (DataModule2 <> FDataModule) then
    raise EUnit18ExportSourceUnavailable.Create(
      'The original export data module or dataset is no longer available.');
  if TGenealogyDataModule(FDataModule).Table16 <> FDataSet then
    raise EUnit18ExportSourceUnavailable.Create(
      'The original export dataset has changed.');
  if not FDataSet.Active then
    raise EUnit18ExportSourceUnavailable.Create(
      'The original export dataset is not active.');
  Result := TUnit18DataSetExportSource.Create(FDataSet);
end;

end.
