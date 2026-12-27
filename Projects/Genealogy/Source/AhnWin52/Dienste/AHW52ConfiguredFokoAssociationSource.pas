unit AHW52ConfiguredFokoAssociationSource;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  AHW52FokoAssociationSource, ConfiguredTenantSession;

function CreateAHW52ConfiguredFokoAssociationSource(
  const ASession: IConfiguredTenantSession): IAHW52FokoAssociationSource;

implementation

uses Classes, SysUtils, GenealogyDataModule;

type
  TConfiguredFokoAssociationSource = class(TInterfacedObject,
    IAHW52FokoAssociationSource)
  private
    FSession: IConfiguredTenantSession;
  public
    constructor Create(const ASession: IConfiguredTenantSession);
    procedure ReadAssociations(AValues: TStrings);
  end;

constructor TConfiguredFokoAssociationSource.Create(
  const ASession: IConfiguredTenantSession);
begin
  inherited Create;
  if ASession = nil then raise EArgumentNilException.Create('ASession');
  FSession := ASession;
end;

procedure TConfiguredFokoAssociationSource.ReadAssociations(AValues: TStrings);
var
  Module: TGenealogyDataModule;
begin
  Module := FSession.ActiveModule;
  if Module = nil then
    raise EInvalidOperation.Create('Kein lesender Mandant verfügbar.');
  Module.ReadConfiguredFokoAssociations(AValues);
end;

function CreateAHW52ConfiguredFokoAssociationSource(
  const ASession: IConfiguredTenantSession): IAHW52FokoAssociationSource;
begin
  Result := TConfiguredFokoAssociationSource.Create(ASession);
end;

end.
