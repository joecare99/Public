unit AHW52RelationshipsViewModel;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, AHW52RelationshipsContracts;

type
  IAHW52RelationshipsViewModel = interface
    ['{81168318-6778-450B-91E7-7A10D2F92F47}']
    procedure Refresh;
    function Status: TAHW52RelationshipsStatus;
    function Rows: TAHW52RelationshipRows;
    function SelectRelationship(ARowIndex: Integer): Boolean;
    procedure ReadPlaces(AValues: TStrings);
    procedure ReadSources(AValues: TStrings);
  end;

function CreateAHW52RelationshipsViewModel(
  const ARepository: IAHW52RelationshipsRepository):
  IAHW52RelationshipsViewModel;
function NormalizeRelationshipKind(const AValue: string;
  out ANormalized: string): Boolean;

implementation

uses
  SysUtils;

type
  TAHW52RelationshipsViewModel = class(TInterfacedObject,
    IAHW52RelationshipsViewModel, IAHW52RelationshipsCacheControl)
  private
    FRepository: IAHW52RelationshipsRepository;
    FStatus: TAHW52RelationshipsStatus;
    FRows: TAHW52RelationshipRows;
  public
    constructor Create(const ARepository: IAHW52RelationshipsRepository);
    procedure Refresh;
    function Status: TAHW52RelationshipsStatus;
    function Rows: TAHW52RelationshipRows;
    function SelectRelationship(ARowIndex: Integer): Boolean;
    procedure ReadPlaces(AValues: TStrings);
    procedure ReadSources(AValues: TStrings);
    procedure InvalidateDerivedCaches;
  end;

function NormalizeRelationshipKind(const AValue: string;
  out ANormalized: string): Boolean;
begin
  ANormalized := AValue;
  if Pos('heschl', AValue) > 0 then
    ANormalized := 'Eheschliessung'
  else if Pos('dere Bez', AValue) > 0 then
    ANormalized := 'andere Beziehung'
  else
    Exit(False);
  Result := True;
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

function TAHW52RelationshipsViewModel.SelectRelationship(
  ARowIndex: Integer): Boolean;
var
  Row: TAHW52RelationshipRow;
begin
  if (ARowIndex < 0) or (ARowIndex >= Length(FRows)) then
    Exit(False);
  Row := FRows[ARowIndex];
  if Row.RecordNumber <= 0 then Exit(False);
  Result := FRepository.SelectRelationship(Row.RecordNumber);
end;

procedure TAHW52RelationshipsViewModel.ReadPlaces(AValues: TStrings);
var
  Suggestions: IAHW52RelationshipSuggestions;
begin
  if AValues = nil then raise EArgumentNilException.Create('AValues');
  AValues.Clear;
  if Supports(FRepository, IAHW52RelationshipSuggestions, Suggestions) then
    Suggestions.ReadPlaces(AValues);
end;

procedure TAHW52RelationshipsViewModel.ReadSources(AValues: TStrings);
var
  Suggestions: IAHW52RelationshipSuggestions;
begin
  if AValues = nil then raise EArgumentNilException.Create('AValues');
  AValues.Clear;
  if Supports(FRepository, IAHW52RelationshipSuggestions, Suggestions) then
    Suggestions.ReadSources(AValues);
end;

procedure TAHW52RelationshipsViewModel.InvalidateDerivedCaches;
var
  Control: IAHW52RelationshipsCacheControl;
begin
  if Supports(FRepository, IAHW52RelationshipsCacheControl, Control) then
    Control.InvalidateDerivedCaches;
end;

function CreateAHW52RelationshipsViewModel(
  const ARepository: IAHW52RelationshipsRepository):
  IAHW52RelationshipsViewModel;
begin
  Result := TAHW52RelationshipsViewModel.Create(ARepository);
end;

end.
