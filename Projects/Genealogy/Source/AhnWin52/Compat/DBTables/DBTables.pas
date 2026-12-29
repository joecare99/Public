unit DBTables;

{$IFDEF FPC}{$MODE DELPHI}{$ENDIF}

interface

uses
  Classes, SQLDB, cmp_SQLTable, DBTablesCompatErrors;

type
  /// Non-I/O compatibility surface for legacy BDE query components.
  TQuery = class(TSQLQuery)
  protected
    procedure OpenCursor(InfoQuery: Boolean); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure ExecSQL; override;
    procedure Prepare; override;
  end;

  /// BDE-only methods exposed on the SQLDB table class fail explicitly.
  TSQLTableBDECompatibilityHelper = class helper for TSQLTable
  public
    function FindKey(const KeyValues: array of const): Boolean;
    procedure EmptyTable;
  end;

implementation

constructor TQuery.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
end;

procedure TQuery.OpenCursor(InfoQuery: Boolean);
begin
  if InfoQuery then ;
  RaiseDBTablesCompatibilityUnsupported('TQuery.OpenCursor');
end;

procedure TQuery.ExecSQL;
begin
  RaiseDBTablesCompatibilityUnsupported('TQuery.ExecSQL');
end;

procedure TQuery.Prepare;
begin
  RaiseDBTablesCompatibilityUnsupported('TQuery.Prepare');
end;

function TSQLTableBDECompatibilityHelper.FindKey(
  const KeyValues: array of const): Boolean;
begin
  if Length(KeyValues) = 0 then ;
  Result := False;
  raise EDBTablesCompatibilityUnsupported.Create('TTable.FindKey');
end;

procedure TSQLTableBDECompatibilityHelper.EmptyTable;
begin
  RaiseDBTablesCompatibilityUnsupported('TTable.EmptyTable');
end;

initialization
  RegisterClass(TQuery);

end.
