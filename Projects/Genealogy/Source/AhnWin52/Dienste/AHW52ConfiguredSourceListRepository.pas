unit AHW52ConfiguredSourceListRepository;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  AHW52SourceListContracts, ConfiguredTenantSession;

function CreateAHW52ConfiguredSourceListRepository(
  const ASession: IConfiguredTenantSession): IAHW52SourceListRepository;

implementation

uses
  Classes, SysUtils, GenealogyDataModule;

type
  TAHW52ConfiguredSourceListRepository = class(TInterfacedObject,
    IAHW52SourceListRepository)
  private
    FSession: IConfiguredTenantSession;
  public
    constructor Create(const ASession: IConfiguredTenantSession);
    function ReadSourceTitles: TAHW52SourceTitles;
  end;

constructor TAHW52ConfiguredSourceListRepository.Create(
  const ASession: IConfiguredTenantSession);
begin
  inherited Create;
  if ASession = nil then raise EArgumentNilException.Create('ASession');
  FSession := ASession;
end;

function TAHW52ConfiguredSourceListRepository.ReadSourceTitles: TAHW52SourceTitles;
var
  Module: TGenealogyDataModule;
  Values: TStringList;
  I: Integer;
begin
  Result := nil;
  Module := FSession.ActiveModule;
  if Module = nil then
    raise EInvalidOperation.Create('Kein aktiver Mandant verfügbar.');
  Values := TStringList.Create;
  try
    Module.ReadConfiguredSourceTitles(Values);
    SetLength(Result, Values.Count);
    for I := 0 to Values.Count - 1 do Result[I] := Values[I];
  finally
    Values.Free;
  end;
end;

function CreateAHW52ConfiguredSourceListRepository(
  const ASession: IConfiguredTenantSession): IAHW52SourceListRepository;
begin
  Result := TAHW52ConfiguredSourceListRepository.Create(ASession);
end;

end.
