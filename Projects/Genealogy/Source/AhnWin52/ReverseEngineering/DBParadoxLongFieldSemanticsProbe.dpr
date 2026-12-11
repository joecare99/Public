program DBParadoxLongFieldSemanticsProbe;

{$APPTYPE CONSOLE}

uses
  SysUtils, Windows, DB, DBTables;

procedure RequireDirectory(const DirectoryName: string);
begin
  if not DirectoryExists(DirectoryName) and
    not ForceDirectories(DirectoryName) then
    raise Exception.CreateFmt('Cannot create directory "%s".',
      [DirectoryName]);
end;

procedure AppendValue(Table: TTable; RowID: Integer; IsNull: Boolean;
  Value: LongInt);
begin
  Table.Append;
  Table.FieldByName('ID').AsInteger := RowID;
  if IsNull then
    Table.FieldByName('Value').Clear
  else
    Table.FieldByName('Value').AsInteger := Value;
  Table.Post;
end;

procedure CreateAndProbe(const FixtureDirectory, PrivateDirectory: string);
const
  Values: array[0..6] of LongInt =
    (0, 0, -1, Low(LongInt), Low(LongInt) + 1, High(LongInt), 1);
  NullFlags: array[0..6] of Boolean =
    (True, False, False, False, False, False, False);
var
  Database: TDatabase;
  Table: TTable;
  RowIndex: Integer;
  ValueField: TField;
begin
  RequireDirectory(FixtureDirectory);
  RequireDirectory(PrivateDirectory);
  Session.PrivateDir := PrivateDirectory;
  Session.NetFileDir := PrivateDirectory;

  Database := TDatabase.Create(nil);
  Table := TTable.Create(nil);
  try
    Database.DatabaseName := 'LongFieldSemantics';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;

    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('ID', ftInteger, 0, True);
    Table.FieldDefs.Add('Value', ftInteger, 0, False);
    Table.IndexDefs.Add('', 'ID', [ixPrimary, ixUnique]);
    Table.CreateTable;
    Table.Open;
    for RowIndex := Low(Values) to High(Values) do
      AppendValue(Table, RowIndex + 1, NullFlags[RowIndex],
        Values[RowIndex]);
    Table.Close;

    Table.ReadOnly := True;
    Table.Open;
    ValueField := Table.FieldByName('Value');
    WriteLn('ROW_COUNT=', Table.RecordCount);
    Table.First;
    while not Table.EOF do
    begin
      if ValueField.IsNull then
        WriteLn('ROW=', Table.FieldByName('ID').AsInteger, '|NULL')
      else
        WriteLn('ROW=', Table.FieldByName('ID').AsInteger, '|',
          ValueField.AsInteger);
      Table.Next;
    end;
    Table.Close;
    Database.Close;
  finally
    Table.Free;
    Database.Free;
  end;
end;

begin
  try
    if ParamCount <> 2 then
      raise Exception.Create(
        'Usage: DBParadoxLongFieldSemanticsProbe <fixture-directory> ' +
        '<private-directory>');
    CreateAndProbe(ExpandFileName(ParamStr(1)), ExpandFileName(ParamStr(2)));
    WriteLn('RESULT=PASS');
  except
    on E: Exception do
    begin
      WriteLn(ErrOutput, 'ERROR=', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
