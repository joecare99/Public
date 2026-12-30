unit AHW52ConfiguredOrtslisteRepository;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses GenealogyDataModuleAccess, AHW52OrtslisteContracts, ConfiguredTenantSession;

function CreateAHW52ConfiguredOrtslisteRepository(
  const ASession: IConfiguredTenantSession): IAHW52OrtslisteRepository;

implementation

uses Classes, SysUtils, AHNDatenmodul, AHW52ChangeEvents;

type
  TOrtsModuleObserver = class(TComponent)
  private
    FModule: TDataModule2;
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    procedure Observe(AModule: TDataModule2);
    property Module: TDataModule2 read FModule;
  end;

  TConfiguredOrtslisteRepository = class(TInterfacedObject,
    IAHW52OrtslisteRepository)
  private
    FSession: IConfiguredTenantSession;
    FObserver: TOrtsModuleObserver;
    FChanges: TAHW52ChangeEvents;
    function ActiveModule: TDataModule2;
    procedure ModuleChanged(Sender: TObject);
  public
    constructor Create(const ASession: IConfiguredTenantSession);
    destructor Destroy; override;
    function ReadOrte: TAHW52OrtslisteItems;
    function CanEdit: Boolean;
    function LeseOrtsdetails(const AOrt: string;
      out ADetails: TAHW52OrtDetails): Boolean;
    procedure SpeichereOrt(const AAlterName, ANeuerName: string;
      const ADetails: TAHW52OrtDetails; AAlleVorkommen: Boolean;
      AAktuellePersonNummer: LongInt);
    procedure SubscribeChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeChanged(AHandler: TNotifyEvent);
  end;

procedure TOrtsModuleObserver.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FModule) then FModule := nil;
end;

procedure TOrtsModuleObserver.Observe(AModule: TDataModule2);
begin
  if FModule = AModule then Exit;
  if FModule <> nil then FModule.RemoveFreeNotification(Self);
  FModule := AModule;
  if FModule <> nil then FModule.FreeNotification(Self);
end;

constructor TConfiguredOrtslisteRepository.Create(
  const ASession: IConfiguredTenantSession);
begin
  inherited Create;
  if ASession = nil then raise EArgumentNilException.Create('ASession');
  FSession := ASession;
  FChanges := TAHW52ChangeEvents.Create;
  FObserver := TOrtsModuleObserver.Create(nil);
  FObserver.Observe(FSession.ActiveModule);
end;

destructor TConfiguredOrtslisteRepository.Destroy;
begin
  FObserver.Free;
  FChanges.Free;
  inherited Destroy;
end;

function TConfiguredOrtslisteRepository.ActiveModule: TDataModule2;
begin
  Result := FSession.ActiveModule;
  FObserver.Observe(Result);
end;

procedure TConfiguredOrtslisteRepository.ModuleChanged(Sender: TObject);
begin
  FChanges.Notify(Self);
end;

function TConfiguredOrtslisteRepository.CanEdit: Boolean;
begin
  { Die Ortsdatei (LOC.db) hat einen Alpha-Primaerschluessel (Ort) und
    einen fallfaltenden Sekundaerindex (ort_). DBParadox kann solche
    Tabellen derzeit nicht sicher veroeffentlichen
    (Alpha-Primaerschluessel mit expliziter Sortierkollation). Bis die
    Komponente das unterstuetzt, bleibt die Orts-Verwaltung lesend. }
  Result := False;
end;

function TConfiguredOrtslisteRepository.ReadOrte: TAHW52OrtslisteItems;
var
  Module: TDataModule2;
  Values: TStringList;
  I: Integer;
begin
  Result := nil;
  Module := ActiveModule;
  if Module = nil then
    raise EInvalidOperation.Create('Kein aktiver Mandant verfügbar.');
  Values := TStringList.Create;
  try
    Module.LeseOrtsliste(Values);
    SetLength(Result, Values.Count);
    for I := 0 to Values.Count - 1 do Result[I] := Values[I];
  finally
    Values.Free;
  end;
end;

function TConfiguredOrtslisteRepository.LeseOrtsdetails(const AOrt: string;
  out ADetails: TAHW52OrtDetails): Boolean;
var
  Module: TDataModule2;
begin
  ADetails := Default(TAHW52OrtDetails);
  Module := ActiveModule;
  if Module = nil then
    raise EInvalidOperation.Create('Kein aktiver Mandant verfügbar.');
  Result := Module.LeseOrtDetails(AOrt, ADetails);
end;

procedure TConfiguredOrtslisteRepository.SpeichereOrt(
  const AAlterName, ANeuerName: string;
  const ADetails: TAHW52OrtDetails; AAlleVorkommen: Boolean;
  AAktuellePersonNummer: LongInt);
begin
  if (AAlterName = AAlterName) and (ANeuerName = ANeuerName) and
     (AAlleVorkommen = AAlleVorkommen) and
     (AAktuellePersonNummer = AAktuellePersonNummer) then ;
  if not (ADetails.Ort = ADetails.Ort) then ;
  raise EInvalidOperation.Create(
    'Die Ortsdatei kann in dieser Portierung noch nicht geändert werden.');
end;

procedure TConfiguredOrtslisteRepository.SubscribeChanged(AHandler: TNotifyEvent);
begin
  ActiveModule;
  FChanges.Subscribe(AHandler);
end;

procedure TConfiguredOrtslisteRepository.UnsubscribeChanged(AHandler: TNotifyEvent);
begin
  FChanges.Unsubscribe(AHandler);
end;

function CreateAHW52ConfiguredOrtslisteRepository(
  const ASession: IConfiguredTenantSession): IAHW52OrtslisteRepository;
begin
  Result := TConfiguredOrtslisteRepository.Create(ASession);
end;

end.
