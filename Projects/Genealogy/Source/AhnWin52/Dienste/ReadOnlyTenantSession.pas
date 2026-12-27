unit ReadOnlyTenantSession;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  ReadOnlyPersonSearch, TenantSessionContracts;

type
  TReadOnlyTenantSnapshot = record
    People: IReadOnlyPersonSnapshot;
    PartnershipsAvailable: Boolean;
    SourceMetadataAvailable: Boolean;
  end;

  IReadOnlyTenantSession = interface(ITenantSessionIdentity)
    ['{67F7C534-0A42-4EBE-8D9A-2790A6D5927D}']
    function Open(const Directory: string): TReadOnlyTenantSnapshot;
    procedure Reset;
  end;

function CreateReadOnlyTenantSession: IReadOnlyTenantSession;

implementation

uses
  SysUtils, GenealogyDataModule;

type
  TReadOnlyTenantSession = class(TInterfacedObject, IReadOnlyTenantSession)
  private
    FSession: TGenealogyTenantSession;
    FOpening: Boolean;
  public
    destructor Destroy; override;
    function ActiveDirectory: string;
    function Capabilities: TTenantSessionCapabilities;
    function Open(const Directory: string): TReadOnlyTenantSnapshot;
    procedure Reset;
  end;

function CreateReadOnlyTenantSession: IReadOnlyTenantSession;
begin
  Result := TReadOnlyTenantSession.Create;
end;

destructor TReadOnlyTenantSession.Destroy;
begin
  FreeAndNil(FSession);
  inherited Destroy;
end;

function TReadOnlyTenantSession.ActiveDirectory: string;
var
  DataModule: TGenealogyDataModule;
begin
  Result := '';
  if FSession = nil then Exit;
  DataModule := FSession.ActiveDataModule;
  if DataModule <> nil then
    Result := DataModule.ReadOnlyPersonSelectionDirectory;
end;

function TReadOnlyTenantSession.Capabilities: TTenantSessionCapabilities;
begin
  Result.CanRead := ActiveDirectory <> '';
  Result.CanEdit := False;
  Result.CanSwitch := True;
  Result.CanCreate := False;
end;

procedure TReadOnlyTenantSession.Reset;
begin
  if FOpening then
    raise EReadOnlyPersonSearch.Create('Ein Mandantenwechsel läuft bereits.');
  FOpening := True;
  try
    FreeAndNil(FSession);
  finally
    FOpening := False;
  end;
end;

function TReadOnlyTenantSession.Open(
  const Directory: string): TReadOnlyTenantSnapshot;
var
  Candidate: TGenealogyDataModule;
  Session, NewSession: TGenealogyTenantSession;
  People: TSearchPeople;
  Snapshot: TReadOnlyTenantSnapshot;
begin
  if FOpening then
    raise EReadOnlyPersonSearch.Create('Ein Mandantenwechsel läuft bereits.');
  FOpening := True;
  try
    NewSession := nil;
    Session := FSession;
    if Session = nil then
    begin
      NewSession := TGenealogyTenantSession.Create;
      Session := NewSession;
    end;
    Candidate := nil;
    try
      Candidate := Session.PrepareReadOnlyTenant(Directory);
      ReadSearchSnapshotFromDataModule(Candidate, People,
        Snapshot.PartnershipsAvailable, Snapshot.SourceMetadataAvailable);
      Snapshot.People := TReadOnlyPersonSearch.Create(People);
      Session.ActivatePreparedTenant(Candidate);
      if NewSession <> nil then
      begin
        FSession := NewSession;
        NewSession := nil;
      end;
      Result := Snapshot;
    finally
      Candidate.Free;
      NewSession.Free;
    end;
  finally
    FOpening := False;
  end;
end;

end.
