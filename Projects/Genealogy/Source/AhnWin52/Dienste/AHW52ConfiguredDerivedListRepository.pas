unit AHW52ConfiguredDerivedListRepository;

{$mode objfpc}{$H+}

interface

uses AHW52DerivedListContracts, ConfiguredTenantSession;

function CreateAHW52ConfiguredDerivedListRepository(
  const ASession: IConfiguredTenantSession;
  AKind: TAHW52DerivedListKind): IAHW52DerivedListRepository;

implementation

uses Classes, SysUtils, GenealogyDataModule, AHW52ChangeEvents;

type
  TDerivedListObserver = class(TComponent)
  private
    FModule: TGenealogyDataModule;
    FKind: TAHW52DerivedListKind;
    FOnChanged: TNotifyEvent;
    procedure ModuleChanged(Sender: TObject);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure Observe(AModule: TGenealogyDataModule);
    property Kind: TAHW52DerivedListKind read FKind write FKind;
    property OnChanged: TNotifyEvent read FOnChanged write FOnChanged;
  end;

  TConfiguredDerivedListRepository = class(TInterfacedObject,
    IAHW52DerivedListRepository)
  private
    FSession: IConfiguredTenantSession;
    FKind: TAHW52DerivedListKind;
    FObserver: TDerivedListObserver;
    FChanges: TAHW52ChangeEvents;
    function ActiveModule: TGenealogyDataModule;
    procedure ModuleChanged(Sender: TObject);
  public
    constructor Create(const ASession: IConfiguredTenantSession;
      AKind: TAHW52DerivedListKind);
    destructor Destroy; override;
    function ReadItems: TAHW52DerivedListItems;
    function CanRename: Boolean;
    procedure RenameItem(const AOldValue, ANewValue: string);
    procedure SubscribeChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeChanged(AHandler: TNotifyEvent);
  end;

procedure TDerivedListObserver.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FModule) then FModule := nil;
end;

procedure TDerivedListObserver.Observe(AModule: TGenealogyDataModule);
begin
  if FModule = AModule then Exit;
  if FModule <> nil then
  begin
    FModule.UnsubscribeListChanged(FKind, @ModuleChanged);
    FModule.RemoveFreeNotification(Self);
  end;
  FModule := AModule;
  if FModule <> nil then
  begin
    FModule.FreeNotification(Self);
    FModule.SubscribeListChanged(FKind, @ModuleChanged);
  end;
end;

procedure TDerivedListObserver.ModuleChanged(Sender: TObject);
begin
  if Assigned(FOnChanged) then FOnChanged(Sender);
end;

destructor TDerivedListObserver.Destroy;
begin
  Observe(nil);
  inherited Destroy;
end;

constructor TConfiguredDerivedListRepository.Create(
  const ASession: IConfiguredTenantSession; AKind: TAHW52DerivedListKind);
begin
  inherited Create;
  if ASession = nil then raise EArgumentNilException.Create('ASession');
  FSession := ASession;
  FKind := AKind;
  FChanges := TAHW52ChangeEvents.Create;
  FObserver := TDerivedListObserver.Create(nil);
  FObserver.Kind := AKind;
  FObserver.OnChanged := @ModuleChanged;
  FObserver.Observe(FSession.ActiveModule);
end;

destructor TConfiguredDerivedListRepository.Destroy;
begin
  FObserver.Free;
  FChanges.Free;
  inherited Destroy;
end;

function TConfiguredDerivedListRepository.ActiveModule: TGenealogyDataModule;
begin
  Result := FSession.ActiveModule;
  FObserver.Observe(Result);
end;

procedure TConfiguredDerivedListRepository.ModuleChanged(Sender: TObject);
begin
  FChanges.Notify(Self);
end;

function TConfiguredDerivedListRepository.ReadItems: TAHW52DerivedListItems;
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
    case FKind of
      dlSurname: Module.ReadConfiguredSurnames(Values);
      dlProfession: Module.ReadConfiguredProfessions(Values);
      dlHouseName: Module.ReadConfiguredHouseNames(Values);
    end;
    SetLength(Result, Values.Count);
    for I := 0 to Values.Count - 1 do Result[I] := Values[I];
  finally
    Values.Free;
  end;
end;

function TConfiguredDerivedListRepository.CanRename: Boolean;
var Module: TGenealogyDataModule;
begin
  Module := ActiveModule;
  Result := (Module <> nil) and FSession.Capabilities.CanEdit and
    Module.CanRenameConfiguredSurname;
end;

procedure TConfiguredDerivedListRepository.RenameItem(const AOldValue,
  ANewValue: string);
var Module: TGenealogyDataModule;
begin
  Module := ActiveModule;
  if Module = nil then
    raise EInvalidOperation.Create('Kein aktiver Mandant verfügbar.');
  if not FSession.Capabilities.CanEdit then
    raise EInvalidOperation.Create('Der Mandant ist schreibgeschützt.');
  case FKind of
    dlSurname: Module.RenameConfiguredSurname(AOldValue, ANewValue);
    dlProfession: Module.RenameConfiguredProfession(AOldValue, ANewValue);
    dlHouseName: Module.RenameConfiguredHouseName(AOldValue, ANewValue);
  end;
end;

procedure TConfiguredDerivedListRepository.SubscribeChanged(AHandler: TNotifyEvent);
begin
  ActiveModule;
  FChanges.Subscribe(AHandler);
end;

procedure TConfiguredDerivedListRepository.UnsubscribeChanged(
  AHandler: TNotifyEvent);
begin
  FChanges.Unsubscribe(AHandler);
end;

function CreateAHW52ConfiguredDerivedListRepository(
  const ASession: IConfiguredTenantSession;
  AKind: TAHW52DerivedListKind): IAHW52DerivedListRepository;
begin
  Result := TConfiguredDerivedListRepository.Create(ASession, AKind);
end;

end.
