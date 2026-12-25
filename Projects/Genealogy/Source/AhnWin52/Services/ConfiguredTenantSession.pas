unit ConfiguredTenantSession;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, DB, GenealogyDataModule;

type
  IConfiguredTenantSession = interface
    ['{E6B9E526-DA68-4D56-8D5A-E42ABF2B4B20}']
    { Borrowed module; the application owner controls its lifetime. }
    function ActiveModule: TGenealogyDataModule;
    function ActiveDirectory: string;
  end;

function PrepareConfiguredTenantSession(AOwner: TComponent;
  const Directory: string): IConfiguredTenantSession;

implementation

uses
  SysUtils, SQLDB, DBParadoxConnection;

type
  TModuleObserver = class(TComponent)
  private
    FModule: TGenealogyDataModule;
    FSource: TDataSource;
  protected
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure Observe(AModule: TGenealogyDataModule; ASource: TDataSource);
    property Module: TGenealogyDataModule read FModule;
    property Source: TDataSource read FSource;
  end;

  TConfiguredTenantSession = class(TInterfacedObject, IConfiguredTenantSession)
  private
    FObserver: TModuleObserver;
    FDirectory: string;
  public
    constructor Create(AOwner: TComponent; const Directory: string);
    destructor Destroy; override;
    function ActiveModule: TGenealogyDataModule;
    function ActiveDirectory: string;
  end;

procedure TModuleObserver.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FModule) then
    FModule := nil;
  if (Operation = opRemove) and (AComponent = FSource) then
    FSource := nil;
end;

procedure TModuleObserver.Observe(AModule: TGenealogyDataModule;
  ASource: TDataSource);
begin
  if FModule <> nil then FModule.RemoveFreeNotification(Self);
  if FSource <> nil then FSource.RemoveFreeNotification(Self);
  FModule := AModule;
  FSource := ASource;
  if FModule <> nil then FModule.FreeNotification(Self);
  if FSource <> nil then FSource.FreeNotification(Self);
end;

destructor TModuleObserver.Destroy;
begin
  Observe(nil, nil);
  inherited Destroy;
end;

constructor TConfiguredTenantSession.Create(AOwner: TComponent;
  const Directory: string);
var
  DataModule: TGenealogyDataModule;
begin
  inherited Create;
  if AOwner = nil then
    raise EArgumentNilException.Create('AOwner');
  FObserver := TModuleObserver.Create(nil);
  DataModule := TGenealogyDataModule.PrepareConfiguredTenantWithSelection(
    AOwner, Directory);
  try
    FDirectory := ExpandFileName(Directory);
    FObserver.Observe(DataModule, DataModule.OpenConfiguredPersonSelection);
  except
    DataModule.Free;
    raise;
  end;
end;

destructor TConfiguredTenantSession.Destroy;
begin
  FObserver.Free;
  inherited Destroy;
end;

function TConfiguredTenantSession.ActiveModule: TGenealogyDataModule;
var
  Query: TSQLQuery;
begin
  Result := FObserver.Module;
  if (Result <> nil) and
    not Result.IsConfiguredPersonSelection(FObserver.Source) then
    Result := nil;
  if Result = nil then Exit;
  if not (FObserver.Source.DataSet is TSQLQuery) then Exit(nil);
  Query := TSQLQuery(FObserver.Source.DataSet);
  if not (Query.SQLConnection is TDBParadoxConnection) or
     not TDBParadoxConnection(Query.SQLConnection).ReadOnlyAccess or
     (Query.SQLConnection.DatabaseName <> FDirectory) then
    Result := nil;
end;

function TConfiguredTenantSession.ActiveDirectory: string;
begin
  if ActiveModule = nil then Exit('');
  Result := FDirectory;
end;

function PrepareConfiguredTenantSession(AOwner: TComponent;
  const Directory: string): IConfiguredTenantSession;
begin
  Result := TConfiguredTenantSession.Create(AOwner, Directory);
end;

end.
