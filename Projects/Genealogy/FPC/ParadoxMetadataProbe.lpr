program ParadoxMetadataProbe;

{$mode objfpc}{$H+}

uses
  Classes,
  DB,
  SQLDB,
  DBParadoxConnection,
  SysUtils,
  TypInfo;

procedure RunProbe;
var
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  TablePath: string;
  fieldIndex: Integer;
begin
  if ParamCount <> 1 then
  begin
    WriteLn(StdErr, 'Usage: ParadoxMetadataProbe <table.db>');
    ExitCode := 2;
    Exit;
  end;

  if not FileExists(ParamStr(1)) then
  begin
    WriteLn(StdErr, 'Table file not found: ', ParamStr(1));
    ExitCode := 2;
    Exit;
  end;

  TablePath := ExpandFileName(ParamStr(1));
  Connection := TDBParadoxConnection.Create(nil);
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Connection.ReadOnlyAccess := True;
    Connection.DatabaseName := ExtractFileDir(TablePath);
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Query.ReadOnly := True;
    Query.SQL.Text := 'SELECT * FROM ' + ExtractFileName(TablePath);
    Query.Open;

    WriteLn('Table metadata');
    WriteLn('Field definitions (record contents are not displayed):');

    for fieldIndex := 0 to Query.FieldDefs.Count - 1 do
      WriteLn(
        fieldIndex + 1, #9,
        Query.FieldDefs[fieldIndex].Name, #9,
        GetEnumName(TypeInfo(TFieldType),
          Ord(Query.FieldDefs[fieldIndex].DataType)), #9,
        Query.FieldDefs[fieldIndex].Size
      );
  except
    on error: Exception do
    begin
      WriteLn(StdErr, 'Could not read Paradox table metadata: ', error.Message);
      ExitCode := 1;
    end;
  end;

  Query.Free;
  Transaction.Free;
  Connection.Free;
end;

begin
  RunProbe;
end.
