unit AHW52RelationshipsViewModelTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52RelationshipsViewModel = class(TTestCase)
  published
    procedure RefreshCopiesRowsAndNavigationUsesUniquePartner;
    procedure UnavailablePartnerCannotBeSelected;
    procedure FailedRefreshClearsStaleRows;
  end;

implementation

uses
  SysUtils, AHW52RelationshipsContracts, AHW52RelationshipsViewModel;

type
  TFakeRelationshipsRepository = class(TInterfacedObject,
    IAHW52RelationshipsRepository)
  public
    Status: TAHW52RelationshipsStatus;
    PartnerNavigation: TAHW52PartnerNavigationStatus;
    PartnerRows: TAHW52RelationshipRows;
    SelectedPartnerNumber: LongInt;
    SelectionCount: Integer;
    RaiseOnRead: Boolean;
    function ReadPartnerships(out ARows: TAHW52RelationshipRows):
      TAHW52RelationshipsStatus;
    function SelectPartner(APartnerNumber: LongInt):
      TAHW52PartnerNavigationStatus;
  end;

function TFakeRelationshipsRepository.ReadPartnerships(
  out ARows: TAHW52RelationshipRows): TAHW52RelationshipsStatus;
begin
  if RaiseOnRead then
    raise Exception.Create('synthetic read failure');
  ARows := Copy(PartnerRows, 0, Length(PartnerRows));
  Result := Status;
end;

function TFakeRelationshipsRepository.SelectPartner(
  APartnerNumber: LongInt): TAHW52PartnerNavigationStatus;
begin
  Inc(SelectionCount);
  SelectedPartnerNumber := APartnerNumber;
  Result := PartnerNavigation;
end;

procedure TTestAHW52RelationshipsViewModel.
  RefreshCopiesRowsAndNavigationUsesUniquePartner;
var
  Repository: TFakeRelationshipsRepository;
  RepositoryInterface: IAHW52RelationshipsRepository;
  ViewModel: IAHW52RelationshipsViewModel;
  Rows: TAHW52RelationshipRows;
begin
  Repository := TFakeRelationshipsRepository.Create;
  RepositoryInterface := Repository;
  Repository.Status := arsAvailable;
  Repository.PartnerNavigation := apnsSelected;
  SetLength(Repository.PartnerRows, 1);
  Repository.PartnerRows[0].PartnerNumber := 42;
  Repository.PartnerRows[0].Surname := 'Beispiel';
  Repository.PartnerRows[0].PartnerStatus := arpsFound;
  ViewModel := CreateAHW52RelationshipsViewModel(RepositoryInterface);

  ViewModel.Refresh;
  AssertEquals(Ord(arsAvailable), Ord(ViewModel.Status));
  Rows := ViewModel.Rows;
  AssertEquals(1, Length(Rows));
  AssertEquals('Beispiel', Rows[0].Surname);
  Rows[0].Surname := 'changed';
  AssertEquals('Beispiel', ViewModel.Rows[0].Surname);
  AssertEquals(Ord(apnsSelected), Ord(ViewModel.SelectPartner(0)));
  AssertEquals(42, Repository.SelectedPartnerNumber);
  AssertEquals(1, Repository.SelectionCount);
end;

procedure TTestAHW52RelationshipsViewModel.UnavailablePartnerCannotBeSelected;
var
  Repository: TFakeRelationshipsRepository;
  RepositoryInterface: IAHW52RelationshipsRepository;
  ViewModel: IAHW52RelationshipsViewModel;
begin
  Repository := TFakeRelationshipsRepository.Create;
  RepositoryInterface := Repository;
  Repository.Status := arsAvailable;
  SetLength(Repository.PartnerRows, 1);
  Repository.PartnerRows[0].PartnerNumber := 42;
  Repository.PartnerRows[0].PartnerStatus := arpsAmbiguous;
  ViewModel := CreateAHW52RelationshipsViewModel(RepositoryInterface);
  ViewModel.Refresh;

  AssertEquals(Ord(apnsUnavailable), Ord(ViewModel.SelectPartner(0)));
  AssertEquals(0, Repository.SelectionCount);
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

initialization
  RegisterTest(TTestAHW52RelationshipsViewModel);

end.
