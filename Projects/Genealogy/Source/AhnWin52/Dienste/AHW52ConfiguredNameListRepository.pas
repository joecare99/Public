unit AHW52ConfiguredNameListRepository;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses AHW52NameListContracts, ConfiguredTenantSession;

function CreateAHW52ConfiguredNameListRepository(
  const ASession: IConfiguredTenantSession): IAHW52NameListRepository;

implementation

uses Classes, SysUtils, GenealogyDataModule, AHW52ChangeEvents;

type
  TNameModuleObserver = class(TComponent)
  private
    FModule: TGenealogyDataModule;
    FOnChanged: TNotifyEvent;
    procedure ModuleChanged(Sender: TObject);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure Observe(AModule: TGenealogyDataModule);
    property OnChanged: TNotifyEvent read FOnChanged write FOnChanged;
  end;

  TConfiguredNameListRepository = class(TInterfacedObject, IAHW52NameListRepository)
  private
    FSession: IConfiguredTenantSession;
    FObserver: TNameModuleObserver;
    FChanges: TAHW52ChangeEvents;
    function ActiveModule: TGenealogyDataModule;
    procedure ModuleChanged(Sender: TObject);
  public
    constructor Create(const ASession: IConfiguredTenantSession);
    destructor Destroy; override;
    function ReadNames: TAHW52Names;
    function CanRename: Boolean;
    procedure RenameName(const AOldName, ANewName: string);
    procedure SubscribeChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeChanged(AHandler: TNotifyEvent);
  end;

procedure TNameModuleObserver.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FModule) then FModule := nil;
end;

procedure TNameModuleObserver.Observe(AModule: TGenealogyDataModule);
begin
  if FModule = AModule then Exit;
  if FModule <> nil then
  begin
    FModule.UnsubscribeSurnamesChanged(@ModuleChanged);
    FModule.RemoveFreeNotification(Self);
  end;
  FModule := AModule;
  if FModule <> nil then
  begin
    FModule.FreeNotification(Self);
    FModule.SubscribeSurnamesChanged(@ModuleChanged);
  end;
end;

procedure TNameModuleObserver.ModuleChanged(Sender: TObject);
begin
  if Assigned(FOnChanged) then FOnChanged(Sender);
end;

destructor TNameModuleObserver.Destroy;
begin
  Observe(nil);
  inherited Destroy;
end;

constructor TConfiguredNameListRepository.Create(
  const ASession: IConfiguredTenantSession);
begin
  inherited Create;
  if ASession = nil then raise EArgumentNilException.Create('ASession');
  FSession := ASession;
  FChanges := TAHW52ChangeEvents.Create;
  FObserver := TNameModuleObserver.Create(nil);
  FObserver.OnChanged := @ModuleChanged;
  FObserver.Observe(FSession.ActiveModule);
end;

destructor TConfiguredNameListRepository.Destroy;
begin
  FObserver.Free;
  FChanges.Free;
  inherited Destroy;
end;

function TConfiguredNameListRepository.ActiveModule: TGenealogyDataModule;
begin
  Result := FSession.ActiveModule;
  FObserver.Observe(Result);
end;

procedure TConfiguredNameListRepository.ModuleChanged(Sender: TObject);
begin
  FChanges.Notify(Self);
end;

function TConfiguredNameListRepository.CanRename: Boolean;
var Module: TGenealogyDataModule;
begin
  Module := ActiveModule;
  Result := (Module <> nil) and FSession.Capabilities.CanEdit and
    Module.CanRenameConfiguredSurname;
end;

procedure TConfiguredNameListRepository.RenameName(
  const AOldName, ANewName: string);
var Module: TGenealogyDataModule;
begin
  Module := ActiveModule;
  if Module = nil then
    raise EInvalidOperation.Create('Kein aktiver Mandant verfügbar.');
  if not FSession.Capabilities.CanEdit then
    raise EInvalidOperation.Create('Der Mandant ist schreibgeschützt.');
  Module.RenameConfiguredSurname(AOldName, ANewName);
end;

procedure TConfiguredNameListRepository.SubscribeChanged(AHandler: TNotifyEvent);
begin
  ActiveModule;
  FChanges.Subscribe(AHandler);
end;

procedure TConfiguredNameListRepository.UnsubscribeChanged(AHandler: TNotifyEvent);
begin
  FChanges.Unsubscribe(AHandler);
end;

function TConfiguredNameListRepository.ReadNames: TAHW52Names;
var
  Module: TGenealogyDataModule;
  Values: TStringList;
  I: Integer;
begin
  Result := nil;
  Module := ActiveModule;
  if Module = nil then
    raise EInvalidOperation.Create('Kein aktiver Mandant verfügbar.');
  Values := TStringList.Create;
  try
    Module.ReadConfiguredSurnames(Values);
    SetLength(Result, Values.Count);
    for I := 0 to Values.Count - 1 do Result[I] := Values[I];
  finally
    Values.Free;
  end;
end;

function CreateAHW52ConfiguredNameListRepository(
  const ASession: IConfiguredTenantSession): IAHW52NameListRepository;
begin
  Result := TConfiguredNameListRepository.Create(ASession);
end;

end.
