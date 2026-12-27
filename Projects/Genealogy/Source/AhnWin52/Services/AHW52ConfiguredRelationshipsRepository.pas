unit AHW52ConfiguredRelationshipsRepository;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  DB, AHW52RelationshipsViewModel, GenealogyDataModule;

function CreateAHW52ConfiguredRelationshipsViewModel(
  ADataSource: TDataSource; ADataModule: TGenealogyDataModule;
  out APartnershipDataSource: TDataSource):
  IAHW52RelationshipsViewModel;

implementation

uses
  Classes, SysUtils, GenealogyDataModuleAccess,
  cmp_SQLTable, AHW52RelationshipsContracts;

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
    FPartnershipTable: TSQLTable;
    FPartnershipDataSource: TDataSource;
    FObserver: TComponent;
  public
    constructor Create(ADataSource: TDataSource;
      ADataModule: TGenealogyDataModule);
    destructor Destroy; override;
    function ReadPartnerships(out ARows: TAHW52RelationshipRows):
      TAHW52RelationshipsStatus;
    function SelectRelationship(ARecordNumber: LongInt): Boolean;
    property PartnershipDataSource: TDataSource read FPartnershipDataSource;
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
  if AComponent = FRepository.FPartnershipTable then
    FRepository.FPartnershipTable := nil;
  if AComponent = FRepository.FPartnershipDataSource then
    FRepository.FPartnershipDataSource := nil;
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
  try
    FPartnershipTable := TSQLTable.Create(FDataModule);
    FPartnershipTable.TableName := FDataModule.Table5.TableName;
    FPartnershipTable.Database := FDataModule.Table5.Database;
    FPartnershipTable.Transaction := FDataModule.Table5.Transaction;
    FPartnershipTable.ReadOnly := FDataModule.Table5.ReadOnly;
    FPartnershipDataSource := TDataSource.Create(FDataModule);
    FPartnershipDataSource.DataSet := FPartnershipTable;
    FObserver := TAHW52RelationshipsObserver.CreateForRepository(Self);
    FDataSource.FreeNotification(FObserver);
    FDataModule.FreeNotification(FObserver);
    FPartnershipTable.FreeNotification(FObserver);
    FPartnershipDataSource.FreeNotification(FObserver);
  except
    FreeAndNil(FObserver);
    FreeAndNil(FPartnershipDataSource);
    FreeAndNil(FPartnershipTable);
    raise;
  end;
end;

destructor TAHW52ConfiguredRelationshipsRepository.Destroy;
var
  Source: TDataSource;
  Table: TSQLTable;
  OwnerDestroying: Boolean;
begin
  OwnerDestroying := (FDataModule <> nil) and
    (csDestroying in FDataModule.ComponentState);
  if FObserver <> nil then
  begin
    if FDataSource <> nil then
      FDataSource.RemoveFreeNotification(FObserver);
    if FDataModule <> nil then
      FDataModule.RemoveFreeNotification(FObserver);
    if FPartnershipTable <> nil then
      FPartnershipTable.RemoveFreeNotification(FObserver);
    if FPartnershipDataSource <> nil then
      FPartnershipDataSource.RemoveFreeNotification(FObserver);
  end;
  Source := FPartnershipDataSource;
  Table := FPartnershipTable;
  if not OwnerDestroying then
  begin
    if (Source <> nil) and not (csDestroying in Source.ComponentState) then
      Source.DataSet := nil;
    if (Table <> nil) and not (csDestroying in Table.ComponentState) then
      Table.Free;
    if (Source <> nil) and not (csDestroying in Source.ComponentState) then
      Source.Free;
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
  if (FPartnershipTable <> nil) and FPartnershipTable.Active then
    FPartnershipTable.Close;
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
          ARows[I].RecordNumber := SourceRows[I].RecordNumber;
          ARows[I].Surname := SourceRows[I].Surname;
          ARows[I].GivenNames := SourceRows[I].GivenNames;
          if SourceRows[I].PartnerBirthYear <> '' then
            ARows[I].BirthDisplay := '* ' + SourceRows[I].PartnerBirthYear
          else if SourceRows[I].PartnerBaptismYear <> '' then
            ARows[I].BirthDisplay := '~ ' + SourceRows[I].PartnerBaptismYear;
          if SourceRows[I].PartnerHasDeathEvent then
            ARows[I].DeathDisplay := '+ ' + SourceRows[I].PartnerDeathYear
          else if SourceRows[I].PartnerHasBurialEvent then
            ARows[I].DeathDisplay := '# ' + SourceRows[I].PartnerBurialYear;
          if Pos('Ehes', SourceRows[I].Kind) > 0 then
            ARows[I].RelationshipDisplay := 'oo'
          else
            ARows[I].RelationshipDisplay := 'o-o';
          if SourceRows[I].CivilYear <> '' then
            ARows[I].RelationshipDisplay :=
              ARows[I].RelationshipDisplay + 'S' + SourceRows[I].CivilYear;
          if SourceRows[I].Year <> '' then
          begin
            if Pos('Ehes', SourceRows[I].Kind) > 0 then
              ARows[I].RelationshipDisplay :=
                ARows[I].RelationshipDisplay + 'K'
            else
              ARows[I].RelationshipDisplay :=
                ARows[I].RelationshipDisplay + ' ';
            ARows[I].RelationshipDisplay :=
              ARows[I].RelationshipDisplay + SourceRows[I].Year;
          end;
          ARows[I].PartnerStatus :=
            MapPartnerStatus(SourceRows[I].PartnerStatus);
        end;
        Result := arsAvailable;
        if (Length(ARows) > 0) and (FPartnershipTable <> nil) then
          FPartnershipTable.Open;
      end;
    else
      Result := arsUnavailable;
  end;
end;

function TAHW52ConfiguredRelationshipsRepository.SelectRelationship(
  ARecordNumber: LongInt): Boolean;
begin
  if (FPartnershipTable = nil) or not FPartnershipTable.Active or
    (ARecordNumber <= 0) then Exit(False);
  try
    Result := FPartnershipTable.Locate('Numr', ARecordNumber, []);
    if not Result then FPartnershipTable.Close;
  except
    FPartnershipTable.Close;
    raise;
  end;
end;

function CreateAHW52ConfiguredRelationshipsViewModel(
  ADataSource: TDataSource; ADataModule: TGenealogyDataModule;
  out APartnershipDataSource: TDataSource):
  IAHW52RelationshipsViewModel;
var
  RepositoryObject: TAHW52ConfiguredRelationshipsRepository;
  Repository: IAHW52RelationshipsRepository;
begin
  RepositoryObject := TAHW52ConfiguredRelationshipsRepository.Create(
    ADataSource, ADataModule);
  APartnershipDataSource := RepositoryObject.PartnershipDataSource;
  Repository := RepositoryObject;
  Result := CreateAHW52RelationshipsViewModel(Repository);
end;

end.
