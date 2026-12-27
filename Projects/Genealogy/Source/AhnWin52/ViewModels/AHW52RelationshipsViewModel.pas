unit AHW52RelationshipsViewModel;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  AHW52RelationshipsContracts;

type
  IAHW52RelationshipsViewModel = interface
    ['{81168318-6778-450B-91E7-7A10D2F92F47}']
    procedure Refresh;
    function Status: TAHW52RelationshipsStatus;
    function Rows: TAHW52RelationshipRows;
    function SelectPartner(ARowIndex: Integer):
      TAHW52PartnerNavigationStatus;
  end;

function CreateAHW52RelationshipsViewModel(
  const ARepository: IAHW52RelationshipsRepository):
  IAHW52RelationshipsViewModel;

implementation

uses
  SysUtils;

type
  TAHW52RelationshipsViewModel = class(TInterfacedObject,
    IAHW52RelationshipsViewModel)
  private
    FRepository: IAHW52RelationshipsRepository;
    FStatus: TAHW52RelationshipsStatus;
    FRows: TAHW52RelationshipRows;
  public
    constructor Create(const ARepository: IAHW52RelationshipsRepository);
    procedure Refresh;
    function Status: TAHW52RelationshipsStatus;
    function Rows: TAHW52RelationshipRows;
    function SelectPartner(ARowIndex: Integer):
      TAHW52PartnerNavigationStatus;
  end;

constructor TAHW52RelationshipsViewModel.Create(
  const ARepository: IAHW52RelationshipsRepository);
begin
  inherited Create;
  if ARepository = nil then
    raise EArgumentNilException.Create('ARepository');
  FRepository := ARepository;
  FStatus := arsUnavailable;
end;

procedure TAHW52RelationshipsViewModel.Refresh;
begin
  FRows := nil;
  FStatus := arsUnavailable;
  FStatus := FRepository.ReadPartnerships(FRows);
end;

function TAHW52RelationshipsViewModel.Status: TAHW52RelationshipsStatus;
begin
  Result := FStatus;
end;

function TAHW52RelationshipsViewModel.Rows: TAHW52RelationshipRows;
begin
  Result := Copy(FRows, 0, Length(FRows));
end;

function TAHW52RelationshipsViewModel.SelectPartner(ARowIndex: Integer):
  TAHW52PartnerNavigationStatus;
var
  Row: TAHW52RelationshipRow;
begin
  if (ARowIndex < 0) or (ARowIndex >= Length(FRows)) then
    Exit(apnsUnavailable);
  Row := FRows[ARowIndex];
  if (Row.PartnerStatus <> arpsFound) or (Row.PartnerNumber <= 0) then
    Exit(apnsUnavailable);
  Result := FRepository.SelectPartner(Row.PartnerNumber);
end;

function CreateAHW52RelationshipsViewModel(
  const ARepository: IAHW52RelationshipsRepository):
  IAHW52RelationshipsViewModel;
begin
  Result := TAHW52RelationshipsViewModel.Create(ARepository);
end;

end.
