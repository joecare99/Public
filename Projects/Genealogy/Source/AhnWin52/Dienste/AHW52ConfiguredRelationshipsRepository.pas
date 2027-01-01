unit AHW52ConfiguredRelationshipsRepository;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  DB, AHW52RelationshipsViewModel, AHNDatenmodul;

function CreateAHW52ConfiguredRelationshipsViewModel(
  ADataSource: TDataSource; ADataModule: TDataModule2;
  out APartnershipDataSource: TDataSource):
  IAHW52RelationshipsViewModel;

implementation

uses
  Classes, SysUtils, BufDataset, GenealogyDataModuleAccess,
  cmp_SQLTable, AHW52RelationshipsContracts, AHW52BufDataset,
  AHNPersonenBezeichnung;
const
  DetailNames: array[0..17] of string =
    ('Htag', 'Hmonat', 'Hjahr', 'Hort', 'Trauz', 'Satag', 'Samonat',
     'Sajahr', 'Saort', 'Satrauz', 'Verbind', 'Schtag', 'Schmonat',
     'Schjahr', 'Schort', 'Hqu', 'Saqu', 'Schqu');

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
    IAHW52RelationshipsRepository, IAHW52RelationshipSuggestions,
    IAHW52RelationshipsCacheControl)
  private
    FDataSource: TDataSource;
    FDataModule: TDataModule2;
    FPartnershipTable: TSQLTable;
    FPartnershipBuffer: TBufDataset;
    FPartnershipDataSource: TDataSource;
    FObserver: TComponent;
    FLoading: Boolean;
    FGeneration: QWord;
    FExpected: TMarriageDetails;
    procedure LoadBuffer;
    procedure SaveBuffer(Sender: TDataSet);
  public
    constructor Create(ADataSource: TDataSource;
      ADataModule: TDataModule2);
    destructor Destroy; override;
    function ReadPartnerships(out ARows: TAHW52RelationshipRows):
      TAHW52RelationshipsStatus;
    function SelectRelationship(ARecordNumber: LongInt): Boolean;
    procedure ReadPlaces(AValues: TStrings);
    procedure ReadSources(AValues: TStrings);
    procedure InvalidateDerivedCaches;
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
  if AComponent = FRepository.FPartnershipBuffer then
    FRepository.FPartnershipBuffer := nil;
  if AComponent = FRepository.FPartnershipDataSource then
    FRepository.FPartnershipDataSource := nil;
end;

constructor TAHW52ConfiguredRelationshipsRepository.Create(
  ADataSource: TDataSource; ADataModule: TDataModule2);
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
    FGeneration := FDataModule.DataAccessGeneration;
    FPartnershipBuffer := TAHW52BufDataset.Create(FDataModule);
    FPartnershipBuffer.BeforePost := @SaveBuffer;
    FPartnershipDataSource := TDataSource.Create(FDataModule);
    FPartnershipDataSource.DataSet := FPartnershipBuffer;
    FObserver := TAHW52RelationshipsObserver.CreateForRepository(Self);
    FDataSource.FreeNotification(FObserver);
    FDataModule.FreeNotification(FObserver);
    FPartnershipTable.FreeNotification(FObserver);
    FPartnershipBuffer.FreeNotification(FObserver);
    FPartnershipDataSource.FreeNotification(FObserver);
  except
    FreeAndNil(FObserver);
    FreeAndNil(FPartnershipDataSource);
    FreeAndNil(FPartnershipBuffer);
    FreeAndNil(FPartnershipTable);
    raise;
  end;
end;

destructor TAHW52ConfiguredRelationshipsRepository.Destroy;
var
  Source: TDataSource;
  Table: TSQLTable;
  Buffer: TBufDataset;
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
    if FPartnershipBuffer <> nil then
      FPartnershipBuffer.RemoveFreeNotification(FObserver);
    if FPartnershipDataSource <> nil then
      FPartnershipDataSource.RemoveFreeNotification(FObserver);
  end;
  Source := FPartnershipDataSource;
  Table := FPartnershipTable;
  Buffer := FPartnershipBuffer;
  if not OwnerDestroying then
  begin
    if (Source <> nil) and not (csDestroying in Source.ComponentState) then
      Source.DataSet := nil;
    if (Table <> nil) and not (csDestroying in Table.ComponentState) then
      Table.Free;
    if (Buffer <> nil) and not (csDestroying in Buffer.ComponentState) then
      Buffer.Free;
    if (Source <> nil) and not (csDestroying in Source.ComponentState) then
      Source.Free;
  end;
  FObserver.Free;
  inherited Destroy;
end;

function ReadDetails(ADataSet: TDataSet): TMarriageDetails;
begin
  Result.Htag := ADataSet.FieldByName('Htag').AsUTF8String;
  Result.Hmonat := ADataSet.FieldByName('Hmonat').AsUTF8String;
  Result.Hjahr := ADataSet.FieldByName('Hjahr').AsUTF8String;
  Result.Hort := ADataSet.FieldByName('Hort').AsUTF8String;
  Result.Trauz := ADataSet.FieldByName('Trauz').AsUTF8String;
  Result.Satag := ADataSet.FieldByName('Satag').AsUTF8String;
  Result.Samonat := ADataSet.FieldByName('Samonat').AsUTF8String;
  Result.Sajahr := ADataSet.FieldByName('Sajahr').AsUTF8String;
  Result.Saort := ADataSet.FieldByName('Saort').AsUTF8String;
  Result.Satrauz := ADataSet.FieldByName('Satrauz').AsUTF8String;
  Result.Verbind := ADataSet.FieldByName('Verbind').AsUTF8String;
  Result.Schtag := ADataSet.FieldByName('Schtag').AsUTF8String;
  Result.Schmonat := ADataSet.FieldByName('Schmonat').AsUTF8String;
  Result.Schjahr := ADataSet.FieldByName('Schjahr').AsUTF8String;
  Result.Schort := ADataSet.FieldByName('Schort').AsUTF8String;
  Result.Hqu := ADataSet.FieldByName('Hqu').AsUTF8String;
  Result.Saqu := ADataSet.FieldByName('Saqu').AsUTF8String;
  Result.Schqu := ADataSet.FieldByName('Schqu').AsUTF8String;
end;

procedure TAHW52ConfiguredRelationshipsRepository.LoadBuffer;
var
  I: Integer;
  Field: TField;
begin
  FLoading := True;
  try
    FPartnershipBuffer.Close;
    FPartnershipBuffer.ReadOnly := False;
    FPartnershipBuffer.FieldDefs.Clear;
    FPartnershipBuffer.FieldDefs.Add('Numr', ftInteger);
    FPartnershipBuffer.FieldDefs.Add('Nummer', ftInteger);
    FPartnershipBuffer.FieldDefs.Add('Epnum', ftInteger);
    for I := Low(DetailNames) to High(DetailNames) do
    begin
      Field := FPartnershipTable.FieldByName(DetailNames[I]);
      if not (Field is TStringField) then
        raise EDataModuleWriteUnavailable.CreateFmt(
          'Das Beziehungsfeld %s ist kein Textfeld.', [DetailNames[I]]);
      FPartnershipBuffer.FieldDefs.Add(DetailNames[I], ftString, Field.Size * 4);
    end;
    FPartnershipBuffer.CreateDataset;
    FPartnershipBuffer.Append;
    FPartnershipBuffer.FieldByName('Numr').AsInteger :=
      FPartnershipTable.FieldByName('Numr').AsInteger;
    FPartnershipBuffer.FieldByName('Nummer').AsInteger :=
      FPartnershipTable.FieldByName('Nummer').AsInteger;
    FPartnershipBuffer.FieldByName('Epnum').AsInteger :=
      FPartnershipTable.FieldByName('Epnum').AsInteger;
    for I := Low(DetailNames) to High(DetailNames) do
      FPartnershipBuffer.FieldByName(DetailNames[I]).AsUTF8String :=
        FPartnershipTable.FieldByName(DetailNames[I]).AsUTF8String;
    FPartnershipBuffer.Post;
    FExpected := ReadDetails(FPartnershipBuffer);
    FPartnershipBuffer.ReadOnly := not FDataModule.CanWriteConfiguredPartnership;
  finally
    FLoading := False;
  end;
end;

procedure TAHW52ConfiguredRelationshipsRepository.SaveBuffer(Sender: TDataSet);
var
  Details: TMarriageDetails;
begin
  if FLoading then Exit;
  if (FDataModule = nil) or (FDataSource = nil) then
    raise EDataModuleWriteUnavailable.Create('Der Mandant ist nicht mehr verfügbar.');
  Details := ReadDetails(Sender);
  FDataModule.SaveConfiguredPartnership(FDataSource, FGeneration,
    Sender.FieldByName('Numr').AsInteger,
    Sender.FieldByName('Nummer').AsInteger,
    Sender.FieldByName('Epnum').AsInteger, FExpected, Details);
  FExpected := Details;
end;

function TAHW52ConfiguredRelationshipsRepository.ReadPartnerships(
  out ARows: TAHW52RelationshipRows): TAHW52RelationshipsStatus;
var
  SourceRows: TConfiguredPartnerships;
  SourceStatus: TConfiguredPartnershipStatus;
  I: Integer;
  Name, BirthYear, DeathYear, Beruf, Ort, BerufOrt: string;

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
  if (FPartnershipBuffer <> nil) and FPartnershipBuffer.Active then
  begin
    FPartnershipBuffer.CheckBrowseMode;
    FPartnershipBuffer.Close;
  end;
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
          ARows[I].Familienname := SourceRows[I].Familienname;
          ErzeugePersonenKursbezeichnung(SourceRows[I].Surname,
            SourceRows[I].GivenNames, SourceRows[I].Familienname,
            SourceRows[I].PartnerBirthYear, SourceRows[I].PartnerBaptismYear,
            SourceRows[I].PartnerDeathYear, SourceRows[I].PartnerBurialYear,
            SourceRows[I].Beruf, SourceRows[I].Lebensort,
            SourceRows[I].Sterbeort, SourceRows[I].Geburtsort,
            Name, BirthYear, DeathYear, Beruf, Ort);
          BerufOrt := PersonenBerufOrt(Beruf, Ort);
          ARows[I].Personenname := Name;
          if BerufOrt <> '' then
            ARows[I].Personenname := ARows[I].Personenname + ' ' + BerufOrt;
          ARows[I].BirthDisplay := BirthYear;
          ARows[I].DeathDisplay := DeathYear;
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
var
  OwnerNumber, PartnerNumber, MainOwner, MirrorOwner: LongInt;
begin
  if (FPartnershipTable = nil) or not FPartnershipTable.Active or
    (ARecordNumber <= 0) then Exit(False);
  if (FPartnershipBuffer <> nil) and FPartnershipBuffer.Active then
    FPartnershipBuffer.CheckBrowseMode;
  try
    FPartnershipTable.Close;
    FPartnershipTable.Open;
    if not FPartnershipTable.Locate('Numr', ARecordNumber, []) then
    begin
      FPartnershipTable.Close;
      if FPartnershipBuffer <> nil then FPartnershipBuffer.Close;
      Exit(False);
    end;
    OwnerNumber := FPartnershipTable.FieldByName('Nummer').AsInteger;
    PartnerNumber := FPartnershipTable.FieldByName('Epnum').AsInteger;
    if (OwnerNumber > 0) and (PartnerNumber > 0) and
      (OwnerNumber <> PartnerNumber) then
    begin
      if OwnerNumber < PartnerNumber then
      begin
        MainOwner := OwnerNumber;
        MirrorOwner := PartnerNumber;
      end
      else
      begin
        MainOwner := PartnerNumber;
        MirrorOwner := OwnerNumber;
      end;
      { Die Ehe-DataSource arbeitet immer auf dem Hauptsatz mit der
        kleineren 1. Personennummer. Der Ruecksatz bleibt in der Tabelle. }
      if (MainOwner <> OwnerNumber) or (MirrorOwner <> PartnerNumber) then
      begin
        FPartnershipTable.First;
        Result := False;
        while not FPartnershipTable.EOF do
        begin
          if (FPartnershipTable.FieldByName('Nummer').AsInteger = MainOwner) and
             (FPartnershipTable.FieldByName('Epnum').AsInteger = MirrorOwner) then
          begin
            Result := True;
            Break;
          end;
          FPartnershipTable.Next;
        end;
        if not Result then
        begin
          FPartnershipTable.First;
          Result := FPartnershipTable.Locate('Numr', ARecordNumber, []);
        end;
      end
      else
        Result := True;
    end
    else
      Result := True;
    if Result then
      LoadBuffer
    else
    begin
      FPartnershipTable.Close;
      if FPartnershipBuffer <> nil then FPartnershipBuffer.Close;
    end;
  except
    FPartnershipTable.Close;
    if FPartnershipBuffer <> nil then FPartnershipBuffer.Close;
    raise;
  end;
end;

procedure TAHW52ConfiguredRelationshipsRepository.InvalidateDerivedCaches;
begin
  if FDataModule <> nil then
    FDataModule.InvalidateConfiguredPartnershipCache;
end;

procedure TAHW52ConfiguredRelationshipsRepository.ReadPlaces(AValues: TStrings);
begin
  if (FDataModule = nil) or (FDataSource = nil) or
    not FDataModule.IsConfiguredPersonSelection(FDataSource) then
    raise EDataModuleInterfaceUnavailable.Create('Der Mandant ist nicht verfügbar.');
  FDataModule.ReadConfiguredPlaceSuggestions(AValues);
end;

procedure TAHW52ConfiguredRelationshipsRepository.ReadSources(AValues: TStrings);
begin
  if (FDataModule = nil) or (FDataSource = nil) or
    not FDataModule.IsConfiguredPersonSelection(FDataSource) then
    raise EDataModuleInterfaceUnavailable.Create('Der Mandant ist nicht verfügbar.');
  FDataModule.ReadConfiguredSourceTitles(AValues);
end;

function CreateAHW52ConfiguredRelationshipsViewModel(
  ADataSource: TDataSource; ADataModule: TDataModule2;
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
