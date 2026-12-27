unit ConfiguredTenantSession;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, DB, GenealogyDataModule, TenantSessionContracts;

type
  IConfiguredTenantSession = interface(ITenantSessionIdentity)
    ['{E6B9E526-DA68-4D56-8D5A-E42ABF2B4B20}']
    { Borrowed module; the application owner controls its lifetime. }
    function ActiveModule: TGenealogyDataModule;
  end;

function PrepareConfiguredTenantSession(AOwner: TComponent;
  const Directory: string): IConfiguredTenantSession;

implementation

uses
  SysUtils;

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
    function Capabilities: TTenantSessionCapabilities;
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
  Observer: TModuleObserver;
begin
  inherited Create;
  if AOwner = nil then
    raise EArgumentNilException.Create('AOwner');
  DataModule := nil;
  Observer := nil;
  try
    DataModule := TGenealogyDataModule.PrepareConfiguredTenantWithSelection(
      AOwner, Directory);
    FDirectory := ExpandFileName(Directory);
    Observer := TModuleObserver.Create(nil);
    Observer.Observe(DataModule, DataModule.OpenConfiguredPersonSelection);
    FObserver := Observer;
    Observer := nil;
  except
    try
      Observer.Free;
    finally
      DataModule.Free;
    end;
    raise;
  end;
end;

destructor TConfiguredTenantSession.Destroy;
begin
  FObserver.Free;
  inherited Destroy;
end;

function TConfiguredTenantSession.ActiveModule: TGenealogyDataModule;
begin
  Result := FObserver.Module;
  if (Result <> nil) and
    not Result.IsConfiguredPersonSelection(FObserver.Source) then
    Result := nil;
  if (Result <> nil) and
     (Result.ReadOnlyPersonSelectionDirectory <> FDirectory) then
    Result := nil;
end;

function TConfiguredTenantSession.ActiveDirectory: string;
begin
  if ActiveModule = nil then Exit('');
  Result := FDirectory;
end;

function TConfiguredTenantSession.Capabilities: TTenantSessionCapabilities;
var
  Module: TGenealogyDataModule;
begin
  Module := ActiveModule;
  Result.CanRead := Module <> nil;
  Result.CanEdit := (Module <> nil) and Module.IsConfiguredTenantWritable;
  Result.CanSwitch := Result.CanRead;
  Result.CanCreate := False;
end;

function PrepareConfiguredTenantSession(AOwner: TComponent;
  const Directory: string): IConfiguredTenantSession;
begin
  Result := TConfiguredTenantSession.Create(AOwner, Directory);
end;

end.
