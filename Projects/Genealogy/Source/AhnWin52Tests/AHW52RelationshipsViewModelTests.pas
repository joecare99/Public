unit AHW52RelationshipsViewModelTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52RelationshipsViewModel = class(TTestCase)
  published
    procedure RefreshCopiesRowsAndSelectionUsesRelationshipRecord;
    procedure AmbiguousPartnerRelationshipCanStillBeDisplayed;
    procedure FailedRefreshClearsStaleRows;
    procedure SuggestionsAreObtainedThroughRepository;
    procedure RelationshipKindFollowsDelphiNormalization;
  end;

implementation

uses
  Classes, SysUtils, AHW52RelationshipsContracts, AHW52RelationshipsViewModel;

type
  TFakeRelationshipsRepository = class(TInterfacedObject,
    IAHW52RelationshipsRepository, IAHW52RelationshipSuggestions)
  public
    Status: TAHW52RelationshipsStatus;
    PartnerRows: TAHW52RelationshipRows;
    SelectedRecordNumber: LongInt;
    SelectionCount: Integer;
    RaiseOnRead: Boolean;
    function ReadPartnerships(out ARows: TAHW52RelationshipRows):
      TAHW52RelationshipsStatus;
    function SelectRelationship(ARecordNumber: LongInt): Boolean;
    procedure ReadPlaces(AValues: TStrings);
    procedure ReadSources(AValues: TStrings);
  end;

  procedure TFakeRelationshipsRepository.ReadPlaces(AValues: TStrings);
  begin
    AValues.Add('Bonn');
  end;

  procedure TFakeRelationshipsRepository.ReadSources(AValues: TStrings);
  begin
    AValues.Add('Kirchenbuch');
  end;

function TFakeRelationshipsRepository.ReadPartnerships(
  out ARows: TAHW52RelationshipRows): TAHW52RelationshipsStatus;
begin
  if RaiseOnRead then
    raise Exception.Create('synthetic read failure');
  ARows := Copy(PartnerRows, 0, Length(PartnerRows));
  Result := Status;
end;

function TFakeRelationshipsRepository.SelectRelationship(
  ARecordNumber: LongInt): Boolean;
begin
  Inc(SelectionCount);
  SelectedRecordNumber := ARecordNumber;
  Result := True;
end;

procedure TTestAHW52RelationshipsViewModel.
  RefreshCopiesRowsAndSelectionUsesRelationshipRecord;
var
  Repository: TFakeRelationshipsRepository;
  RepositoryInterface: IAHW52RelationshipsRepository;
  ViewModel: IAHW52RelationshipsViewModel;
  Rows: TAHW52RelationshipRows;
begin
  Repository := TFakeRelationshipsRepository.Create;
  RepositoryInterface := Repository;
  Repository.Status := arsAvailable;
  SetLength(Repository.PartnerRows, 1);
  Repository.PartnerRows[0].RecordNumber := 17;
  Repository.PartnerRows[0].PartnerNumber := 42;
  Repository.PartnerRows[0].Surname := 'Beispiel';
  Repository.PartnerRows[0].BirthDisplay := '* 1842';
  Repository.PartnerRows[0].DeathDisplay := '# 1901';
  Repository.PartnerRows[0].RelationshipDisplay := 'ooS1900';
  Repository.PartnerRows[0].PartnerStatus := arpsFound;
  ViewModel := CreateAHW52RelationshipsViewModel(RepositoryInterface);

  ViewModel.Refresh;
  AssertEquals(Ord(arsAvailable), Ord(ViewModel.Status));
  Rows := ViewModel.Rows;
  AssertEquals(1, Length(Rows));
  AssertEquals('Beispiel', Rows[0].Surname);
  AssertEquals('* 1842', Rows[0].BirthDisplay);
  AssertEquals('# 1901', Rows[0].DeathDisplay);
  AssertEquals('ooS1900', Rows[0].RelationshipDisplay);
  Rows[0].Surname := 'changed';
  AssertEquals('Beispiel', ViewModel.Rows[0].Surname);
  AssertTrue(ViewModel.SelectRelationship(0));
  AssertEquals(17, Repository.SelectedRecordNumber);
  AssertEquals(1, Repository.SelectionCount);
end;

procedure TTestAHW52RelationshipsViewModel.
  AmbiguousPartnerRelationshipCanStillBeDisplayed;
var
  Repository: TFakeRelationshipsRepository;
  RepositoryInterface: IAHW52RelationshipsRepository;
  ViewModel: IAHW52RelationshipsViewModel;
begin
  Repository := TFakeRelationshipsRepository.Create;
  RepositoryInterface := Repository;
  Repository.Status := arsAvailable;
  SetLength(Repository.PartnerRows, 1);
  Repository.PartnerRows[0].RecordNumber := 99;
  Repository.PartnerRows[0].PartnerNumber := 42;
  Repository.PartnerRows[0].PartnerStatus := arpsAmbiguous;
  ViewModel := CreateAHW52RelationshipsViewModel(RepositoryInterface);
  ViewModel.Refresh;

  AssertTrue(ViewModel.SelectRelationship(0));
  AssertEquals(99, Repository.SelectedRecordNumber);
  AssertEquals(1, Repository.SelectionCount);
end;

procedure TTestAHW52RelationshipsViewModel.FailedRefreshClearsStaleRows;
var
  Repository: TFakeRelationshipsRepository;
  RepositoryInterface: IAHW52RelationshipsRepository;
  ViewModel: IAHW52RelationshipsViewModel;
  Failed: Boolean;
begin
  Repository := TFakeRelationshipsRepository.Create;
  RepositoryInterface := Repository;
  Repository.Status := arsAvailable;
  SetLength(Repository.PartnerRows, 1);
  Repository.PartnerRows[0].PartnerNumber := 42;
  Repository.PartnerRows[0].PartnerStatus := arpsFound;
  ViewModel := CreateAHW52RelationshipsViewModel(RepositoryInterface);
  ViewModel.Refresh;

  Repository.RaiseOnRead := True;
  Failed := False;
  try
    ViewModel.Refresh;
  except
    on E: Exception do
      Failed := E.Message = 'synthetic read failure';
  end;
  AssertTrue('Repository failures must be surfaced to the view.', Failed);
  AssertEquals(Ord(arsUnavailable), Ord(ViewModel.Status));
  AssertEquals(0, Length(ViewModel.Rows));
end;

procedure TTestAHW52RelationshipsViewModel.SuggestionsAreObtainedThroughRepository;
var
  Repository: IAHW52RelationshipsRepository;
  ViewModel: IAHW52RelationshipsViewModel;
  Values: TStringList;
begin
  Repository := TFakeRelationshipsRepository.Create;
  ViewModel := CreateAHW52RelationshipsViewModel(Repository);
  Values := TStringList.Create;
  try
    Values.Add('stale');
    ViewModel.ReadPlaces(Values);
    AssertEquals(1, Values.Count);
    AssertEquals('Bonn', Values[0]);
    ViewModel.ReadSources(Values);
    AssertEquals(1, Values.Count);
    AssertEquals('Kirchenbuch', Values[0]);
  finally
    Values.Free;
  end;
end;

procedure TTestAHW52RelationshipsViewModel.RelationshipKindFollowsDelphiNormalization;
var
  Value: string;
begin
  AssertTrue(NormalizeRelationshipKind('Eheschl', Value));
  AssertEquals('Eheschliessung', Value);
  AssertTrue(NormalizeRelationshipKind('andere Bez', Value));
  AssertEquals('andere Beziehung', Value);
  AssertTrue(NormalizeRelationshipKind('andere Beziehung Eheschl', Value));
  AssertEquals('Eheschliessung', Value);
  AssertFalse(NormalizeRelationshipKind('EHESCHL', Value));
  AssertEquals('EHESCHL', Value);
  AssertFalse(NormalizeRelationshipKind('', Value));
  AssertEquals('', Value);
end;

initialization
  RegisterTest(TTestAHW52RelationshipsViewModel);

end.
