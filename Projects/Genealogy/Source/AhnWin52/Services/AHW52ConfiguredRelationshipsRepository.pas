unit AHW52ConfiguredRelationshipsRepository;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  DB, AHW52RelationshipsViewModel, GenealogyDataModule;

function CreateAHW52ConfiguredRelationshipsViewModel(
  ADataSource: TDataSource; ADataModule: TGenealogyDataModule):
  IAHW52RelationshipsViewModel;

implementation

uses
  Classes, SysUtils, GenealogyDataModuleAccess,
  AHW52RelationshipsContracts;

type
  TAHW52ConfiguredRelationshipsRepository = class;

  TAHW52RelationshipsObserver = class(TComponent)
  private
    FRepository: TAHW52ConfiguredRelationshipsRepository;
  protected
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
  public
    constructor CreateForRepository(
      ARepository: TAHW52ConfiguredRelationshipsRepository);
  end;

  TAHW52ConfiguredRelationshipsRepository = class(TInterfacedObject,
    IAHW52RelationshipsRepository)
  private
    FDataSource: TDataSource;
    FDataModule: TGenealogyDataModule;
    FObserver: TComponent;
  public
    constructor Create(ADataSource: TDataSource;
      ADataModule: TGenealogyDataModule);
    destructor Destroy; override;
    function ReadPartnerships(out ARows: TAHW52RelationshipRows):
      TAHW52RelationshipsStatus;
    function SelectPartner(APartnerNumber: LongInt):
      TAHW52PartnerNavigationStatus;
  end;

constructor TAHW52RelationshipsObserver.CreateForRepository(
  ARepository: TAHW52ConfiguredRelationshipsRepository);
begin
  inherited Create(nil);
  FRepository := ARepository;
end;

procedure TAHW52RelationshipsObserver.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation <> opRemove then Exit;
  if AComponent = FRepository.FDataSource then
    FRepository.FDataSource := nil;
  if AComponent = FRepository.FDataModule then
    FRepository.FDataModule := nil;
end;

constructor TAHW52ConfiguredRelationshipsRepository.Create(
  ADataSource: TDataSource; ADataModule: TGenealogyDataModule);
begin
  inherited Create;
  if ADataSource = nil then
    raise EArgumentNilException.Create('ADataSource');
  if ADataModule = nil then
    raise EArgumentNilException.Create('ADataModule');
  FDataSource := ADataSource;
  FDataModule := ADataModule;
  FObserver := TAHW52RelationshipsObserver.CreateForRepository(Self);
  FDataSource.FreeNotification(FObserver);
  FDataModule.FreeNotification(FObserver);
end;

destructor TAHW52ConfiguredRelationshipsRepository.Destroy;
begin
  if FObserver <> nil then
  begin
    if FDataSource <> nil then
      FDataSource.RemoveFreeNotification(FObserver);
    if FDataModule <> nil then
      FDataModule.RemoveFreeNotification(FObserver);
  end;
  FObserver.Free;
  inherited Destroy;
end;

function TAHW52ConfiguredRelationshipsRepository.ReadPartnerships(
  out ARows: TAHW52RelationshipRows): TAHW52RelationshipsStatus;
var
  SourceRows: TConfiguredPartnerships;
  SourceStatus: TConfiguredPartnershipStatus;
  I: Integer;

  function MapPartnerStatus(
    AStatus: TConfiguredParentResult): TAHW52RelationshipPartnerStatus;
  begin
    case AStatus of
      cprFound: Result := arpsFound;
      cprFieldMissing: Result := arpsFieldMissing;
      cprNotEntered: Result := arpsNotEntered;
      cprInvalid: Result := arpsInvalid;
      cprNotFound: Result := arpsNotFound;
      cprAmbiguous: Result := arpsAmbiguous;
      else Result := arpsUnavailable;
    end;
  end;

begin
  ARows := nil;
  if (FDataSource = nil) or (FDataModule = nil) then
    Exit(arsUnavailable);
  SourceStatus := FDataModule.GetConfiguredPartnerships(FDataSource,
    SourceRows);
  case SourceStatus of
    cpsNoPerson: Exit(arsNoPerson);
    cpsInvalidPerson: Exit(arsInvalidPerson);
    cpsAmbiguousPerson: Exit(arsAmbiguousPerson);
    cpsInvalidTable: Exit(arsInvalidTable);
    cpsAvailable:
      begin
        SetLength(ARows, Length(SourceRows));
        for I := 0 to High(SourceRows) do
        begin
          ARows[I].PartnerNumber := SourceRows[I].PartnerNumber;
          ARows[I].Surname := SourceRows[I].Surname;
          ARows[I].GivenNames := SourceRows[I].GivenNames;
          ARows[I].Kind := SourceRows[I].Kind;
          ARows[I].Year := SourceRows[I].Year;
          ARows[I].KindAvailable := SourceRows[I].KindAvailable;
          ARows[I].YearAvailable := SourceRows[I].YearAvailable;
          ARows[I].PartnerStatus :=
            MapPartnerStatus(SourceRows[I].PartnerStatus);
        end;
        Result := arsAvailable;
      end;
    else
      Result := arsUnavailable;
  end;
end;

function TAHW52ConfiguredRelationshipsRepository.SelectPartner(
  APartnerNumber: LongInt): TAHW52PartnerNavigationStatus;
var
  SelectStatus: TConfiguredPersonNumberResult;
begin
  if (FDataSource = nil) or (FDataModule = nil) or (APartnerNumber <= 0) then
    Exit(apnsUnavailable);
  SelectStatus := FDataModule.SelectConfiguredPersonNumber(FDataSource,
    APartnerNumber);
  case SelectStatus of
    cpnFound: Result := apnsSelected;
    cpnNotFound: Result := apnsNotFound;
    cpnAmbiguous: Result := apnsAmbiguous;
    else Result := apnsUnavailable;
  end;
end;

function CreateAHW52ConfiguredRelationshipsViewModel(
  ADataSource: TDataSource; ADataModule: TGenealogyDataModule):
  IAHW52RelationshipsViewModel;
var
  Repository: IAHW52RelationshipsRepository;
begin
  Repository := TAHW52ConfiguredRelationshipsRepository.Create(ADataSource,
    ADataModule);
  Result := CreateAHW52RelationshipsViewModel(Repository);
end;

end.
