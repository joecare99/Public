program NullableDeletedBDEProbe;

{$APPTYPE CONSOLE}

uses
  SysUtils, DB, DBTables;

function CreatePrivateDirectory(const Prefix: string): string;
var
  TempDirectory: string;
  Candidate: string;
begin
  TempDirectory := GetEnvironmentVariable('TEMP');
  if TempDirectory = '' then
    raise Exception.Create('TEMP is not set');
  TempDirectory := IncludeTrailingPathDelimiter(TempDirectory);
  repeat
    Candidate := TempDirectory + Prefix +
      FormatDateTime('yyyymmddhhnnsszzz', Now);
  until not DirectoryExists(Candidate);
  if not ForceDirectories(Candidate) then
    raise Exception.CreateFmt('Cannot create fixture directory: %s',
      [Candidate]);
  Result := Candidate;
end;

procedure ConfigureSession(const FixtureDirectory, NetDirectory: string);
begin
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;
end;

procedure CreateFixture(IncludeDeletedRow: Boolean);
var
  FixtureDirectory: string;
  NetDirectory: string;
  Database: TDatabase;
  Table: TTable;
begin
  FixtureDirectory := CreatePrivateDirectory(
    'AhnWin52-NullableDeleted-');
  NetDirectory := CreatePrivateDirectory(
    'AhnWin52-NullableDeleted-Net-');
  ConfigureSession(FixtureDirectory, NetDirectory);

  Database := TDatabase.Create(nil);
  Table := TTable.Create(nil);
  try
    Database.DatabaseName := 'NullableDeletedFixture';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;

    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.db';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('ID', ftInteger, 0, True);
    Table.FieldDefs.Add('OptionalText', ftString, 24, False);
    Table.IndexDefs.Add('', 'ID', [ixPrimary, ixUnique]);
    Table.CreateTable;
    Table.Open;

    Table.Append;
    Table.FieldByName('ID').AsInteger := 1;
    Table.FieldByName('OptionalText').AsString := 'SyntheticLive';
    Table.Post;

    Table.Append;
    Table.FieldByName('ID').AsInteger := 2;
    Table.FieldByName('OptionalText').Clear;
    Table.Post;

    if IncludeDeletedRow then
    begin
      Table.Append;
      Table.FieldByName('ID').AsInteger := 3;
      Table.FieldByName('OptionalText').AsString := 'SyntheticDeleted';
      Table.Post;
      Table.Append;
      Table.FieldByName('ID').AsInteger := 4;
      Table.FieldByName('OptionalText').AsString := 'SyntheticAfterDelete';
      Table.Post;
      if not Table.Locate('ID', 3, []) then
        raise Exception.Create('Could not locate the synthetic deletion row');
      Table.Delete;
    end;

    Table.Close;
    Database.Close;
    WriteLn('FIXTURE=', FixtureDirectory);
    WriteLn('NET_DIRECTORY=', NetDirectory);
    WriteLn('RESULT=FIXTURE_CREATED');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure ProbeFixture(const FixtureDirectory: string;
  ExpectAfterDelete: Boolean);
var
  NetDirectory: string;
  Database: TDatabase;
  Table: TTable;
  RowCount: Integer;
begin
  if not DirectoryExists(FixtureDirectory) then
    raise Exception.Create('Fixture directory does not exist');
  NetDirectory := CreatePrivateDirectory(
    'AhnWin52-NullableDeleted-Net-');
  ConfigureSession(FixtureDirectory, NetDirectory);

  Database := TDatabase.Create(nil);
  Table := TTable.Create(nil);
  try
    Database.DatabaseName := 'NullableDeletedReadOnly';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;

    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.db';
    Table.TableType := ttParadox;
    Table.ReadOnly := True;
    Table.Open;
    RowCount := 0;
    Table.First;
    while not Table.EOF do
    begin
      Inc(RowCount);
      case Table.FieldByName('ID').AsInteger of
        1:
          begin
            if Table.FieldByName('OptionalText').IsNull or
              (Table.FieldByName('OptionalText').AsString <>
                'SyntheticLive') then
              raise Exception.Create('The live text row differs');
          end;
        2:
          if not Table.FieldByName('OptionalText').IsNull then
            raise Exception.Create('The nullable row is not NULL');
        3:
          raise Exception.Create('The deleted row was returned by BDE');
        4:
          begin
            if not ExpectAfterDelete or
              Table.FieldByName('OptionalText').IsNull or
              (Table.FieldByName('OptionalText').AsString <>
                'SyntheticAfterDelete') then
              raise Exception.Create('The post-delete row differs');
          end;
      else
        raise Exception.Create('Unexpected synthetic record ID');
      end;
      WriteLn('ROW_ID=', Table.FieldByName('ID').AsInteger,
        ' OPTIONAL_IS_NULL=',
        Ord(Table.FieldByName('OptionalText').IsNull));
      Table.Next;
    end;
    if RowCount <> 2 + Ord(ExpectAfterDelete) then
      raise Exception.CreateFmt('Unexpected live row count: %d', [RowCount]);
    Table.Close;
    Database.Close;
    WriteLn('LIVE_ROW_COUNT=', RowCount);
    WriteLn('RESULT=PASS');
  finally
    Table.Free;
    Database.Free;
  end;
end;

var
  Mode: string;
begin
  try
    if ParamCount = 1 then
    begin
      Mode := ParamStr(1);
      if SameText(Mode, '--create') then
        CreateFixture(True)
      else if SameText(Mode, '--create-live') then
        CreateFixture(False)
      else
        raise Exception.Create(
          'Use --create or --create-live');
    end
    else if (ParamCount = 2) and SameText(ParamStr(1), '--probe') then
      ProbeFixture(ExpandFileName(ParamStr(2)), False)
    else if (ParamCount = 2) and
      SameText(ParamStr(1), '--probe-deleted') then
      ProbeFixture(ExpandFileName(ParamStr(2)), True)
    else
      raise Exception.Create(
        'Use --create, --create-live, --probe, or --probe-deleted');
  except
    on E: Exception do
    begin
      WriteLn('ERROR=', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
