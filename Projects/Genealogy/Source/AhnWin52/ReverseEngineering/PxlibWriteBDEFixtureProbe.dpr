program PxlibWriteBDEFixtureProbe;

{$APPTYPE CONSOLE}

uses
  SysUtils, DB, DBTables;

function NewTempDirectory(const Prefix: string): string;
var
  Base, Candidate: string;
begin
  Base := GetEnvironmentVariable('TEMP');
  if Base = '' then
    raise Exception.Create('TEMP is not set');
  Base := IncludeTrailingPathDelimiter(Base);
  repeat
    Candidate := Base + Prefix +
      FormatDateTime('yyyymmddhhnnsszzz', Now);
  until not DirectoryExists(Candidate);
  if not ForceDirectories(Candidate) then
    raise Exception.CreateFmt('Cannot create directory: %s', [Candidate]);
  Result := Candidate;
end;

procedure Configure(const Path, Suffix: string; out Database: TDatabase;
  out Table: TTable);
begin
  Database := TDatabase.Create(nil);
  Table := TTable.Create(nil);
  Database.DatabaseName := 'PxlibWrite' + Suffix;
  Database.DriverName := 'STANDARD';
  Database.LoginPrompt := False;
  Database.Params.Values['PATH'] := Path;
  Database.Connected := True;
  Table.DatabaseName := Database.DatabaseName;
  Table.TableName := 'Table.db';
  Table.TableType := ttParadox;
end;

procedure AddRow(Table: TTable; ID: Integer; const Value: string);
begin
  Table.Append;
  Table.FieldByName('ID').AsInteger := ID;
  Table.FieldByName('Value').AsString := Value;
  Table.Post;
end;

procedure CreateOneFixture(const Root, Name: string; FirstID, SecondID: Integer;
  const FirstValue, SecondValue: string);
var
  Path: string;
  Database: TDatabase;
  Table: TTable;
begin
  Path := IncludeTrailingPathDelimiter(Root) + Name;
  if not ForceDirectories(Path) then
    raise Exception.CreateFmt('Cannot create fixture subdirectory: %s', [Path]);
  Configure(Path, Name, Database, Table);
  try
    Table.Exclusive := True;
    Table.FieldDefs.Add('ID', ftInteger, 0, True);
    Table.FieldDefs.Add('Value', ftString, 24, False);
    Table.IndexDefs.Add('', 'ID', [ixPrimary, ixUnique]);
    Table.CreateTable;
    Table.Open;
    AddRow(Table, FirstID, FirstValue);
    AddRow(Table, SecondID, SecondValue);
    Table.AddIndex('Value_', 'Value', [ixCaseInsensitive]);
    Table.Close;
    Database.Close;
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure CreateFixtures;
var
  Root: string;
begin
  Root := NewTempDirectory('AhnWin52-PxlibWrite-');
  CreateOneFixture(Root, 'Insert', 1, 2, 'First', 'Second');
  CreateOneFixture(Root, 'Update', 1, 2, 'Before', 'Other');
  CreateOneFixture(Root, 'Delete', 1, 2, 'Keep', 'DeleteMe');
  WriteLn('FIXTURE_ROOT=', Root);
  WriteLn('RESULT=FIXTURES_CREATED');
end;

procedure VerifyOneFixture(const Root, Name: string);
var
  Database: TDatabase;
  Table: TTable;
  Path: string;
begin
  Path := IncludeTrailingPathDelimiter(Root) + Name;
  Configure(Path, Name + 'Verify', Database, Table);
  try
    Table.ReadOnly := True;
    Table.Open;
    Table.IndexDefs.Update;
    Table.IndexName := '';
    if Name = 'Insert' then
    begin
      if Table.RecordCount <> 3 then
        raise Exception.CreateFmt('Insert fixture has %d rows, expected 3',
          [Table.RecordCount]);
      if not Table.FindKey([3]) or
        (Table.FieldByName('Value').AsString <> 'Inserted') then
        raise Exception.Create('Inserted row or primary index is missing');
      Table.IndexName := 'Value_';
      if not Table.FindKey(['Inserted']) or
        (Table.FieldByName('ID').AsInteger <> 3) then
        raise Exception.Create('Secondary index did not find inserted row');
      WriteLn('INSERT_VERIFY=PASS COUNT=', Table.RecordCount);
    end
    else if Name = 'Update' then
    begin
      if Table.RecordCount <> 2 then
        raise Exception.CreateFmt('Update fixture has %d rows, expected 2',
          [Table.RecordCount]);
      if not Table.FindKey([1]) or
        (Table.FieldByName('Value').AsString <> 'Updated') then
        raise Exception.Create('Updated row or primary index is wrong');
      Table.IndexName := 'Value_';
      if not Table.FindKey(['Updated']) or
        (Table.FieldByName('ID').AsInteger <> 1) then
        raise Exception.Create('Secondary index did not find updated value');
      if Table.FindKey(['Before']) then
        raise Exception.Create('Old secondary-index key still exists');
      WriteLn('UPDATE_VERIFY=PASS COUNT=', Table.RecordCount);
    end
    else if Name = 'Delete' then
    begin
      if Table.RecordCount <> 1 then
        raise Exception.CreateFmt('Delete fixture has %d rows, expected 1',
          [Table.RecordCount]);
      if Table.FindKey([2]) then
        raise Exception.Create('Deleted row is still in the primary index');
      Table.IndexName := 'Value_';
      if Table.FindKey(['DeleteMe']) then
        raise Exception.Create('Deleted row is still in the secondary index');
      if not Table.FindKey(['Keep']) or
        (Table.FieldByName('ID').AsInteger <> 1) then
        raise Exception.Create('Unrelated row was not preserved');
      WriteLn('DELETE_VERIFY=PASS COUNT=', Table.RecordCount);
    end
    else
      raise Exception.CreateFmt('Unknown fixture: %s', [Name]);
    Table.Close;
    Database.Close;
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure VerifyOneBaseline(const Root, Name: string);
var
  Database: TDatabase;
  Table: TTable;
  Path: string;
  FirstValue, SecondValue: string;
  FirstID, SecondID: Integer;
begin
  if Name = 'Insert' then
  begin
    FirstID := 1;
    SecondID := 2;
    FirstValue := 'First';
    SecondValue := 'Second';
  end
  else if Name = 'Update' then
  begin
    FirstID := 1;
    SecondID := 2;
    FirstValue := 'Before';
    SecondValue := 'Other';
  end
  else if Name = 'Delete' then
  begin
    FirstID := 1;
    SecondID := 2;
    FirstValue := 'Keep';
    SecondValue := 'DeleteMe';
  end
  else
    raise Exception.CreateFmt('Unknown baseline fixture: %s', [Name]);

  Path := IncludeTrailingPathDelimiter(Root) + Name;
  Configure(Path, Name + 'Baseline', Database, Table);
  try
    Table.ReadOnly := True;
    Table.Open;
    if Table.RecordCount <> 2 then
      raise Exception.CreateFmt('%s baseline has %d rows, expected 2',
        [Name, Table.RecordCount]);

    Table.IndexName := '';
    if not Table.FindKey([FirstID]) or
      (Table.FieldByName('Value').AsString <> FirstValue) then
      raise Exception.CreateFmt('%s primary index baseline failed', [Name]);
    if not Table.FindKey([SecondID]) or
      (Table.FieldByName('Value').AsString <> SecondValue) then
      raise Exception.CreateFmt('%s second primary-key lookup failed', [Name]);

    Table.IndexName := 'Value_';
    if not Table.FindKey([FirstValue]) or
      (Table.FieldByName('ID').AsInteger <> FirstID) then
      raise Exception.CreateFmt('%s first secondary-index lookup failed', [Name]);
    if not Table.FindKey([SecondValue]) or
      (Table.FieldByName('ID').AsInteger <> SecondID) then
      raise Exception.CreateFmt('%s second secondary-index lookup failed', [Name]);

    Table.Close;
    Database.Close;
    WriteLn('BASELINE_', UpperCase(Name), '=PASS COUNT=2');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure VerifyFixtures(const Root: string);
var
  TempRoot: string;
  FullRoot: string;
begin
  TempRoot := IncludeTrailingPathDelimiter(
    ExpandFileName(GetEnvironmentVariable('TEMP')));
  FullRoot := IncludeTrailingPathDelimiter(ExpandFileName(Root));
  if CompareText(Copy(FullRoot, 1, Length(TempRoot)), TempRoot) <> 0 then
    raise Exception.Create('The probe accepts only a fixture below TEMP');
  VerifyOneFixture(Root, 'Insert');
  VerifyOneFixture(Root, 'Update');
  VerifyOneFixture(Root, 'Delete');
  WriteLn('RESULT=PASS');
end;

procedure VerifyOneFixtureRoot(const Root, Name: string);
var
  TempRoot: string;
  FullRoot: string;
begin
  TempRoot := IncludeTrailingPathDelimiter(
    ExpandFileName(GetEnvironmentVariable('TEMP')));
  FullRoot := IncludeTrailingPathDelimiter(ExpandFileName(Root));
  if CompareText(Copy(FullRoot, 1, Length(TempRoot)), TempRoot) <> 0 then
    raise Exception.Create('The probe accepts only a fixture below TEMP');
  VerifyOneFixture(Root, Name);
  WriteLn('RESULT=PASS');
end;

procedure VerifyBaseline(const Root, Name: string);
var
  TempRoot: string;
  FullRoot: string;
begin
  TempRoot := IncludeTrailingPathDelimiter(
    ExpandFileName(GetEnvironmentVariable('TEMP')));
  FullRoot := IncludeTrailingPathDelimiter(ExpandFileName(Root));
  if CompareText(Copy(FullRoot, 1, Length(TempRoot)), TempRoot) <> 0 then
    raise Exception.Create('The probe accepts only a fixture below TEMP');
  VerifyOneBaseline(Root, Name);
  WriteLn('RESULT=BASELINE_PASS');
end;

begin
  try
    if (ParamCount = 1) and SameText(ParamStr(1), '--create') then
      CreateFixtures
    else if (ParamCount = 2) and SameText(ParamStr(1), '--verify') then
      VerifyFixtures(ExpandFileName(ParamStr(2)))
    else if (ParamCount = 3) and SameText(ParamStr(1), '--verify-one') then
      VerifyOneFixtureRoot(ExpandFileName(ParamStr(2)), ParamStr(3))
    else if (ParamCount = 3) and SameText(ParamStr(1), '--baseline') then
      VerifyBaseline(ExpandFileName(ParamStr(2)), ParamStr(3))
    else
      raise Exception.Create(
        'Use --create, --verify <fixture-root>, --verify-one <fixture-root> <name>, or --baseline <fixture-root> <Insert|Update|Delete>');
  except
    on E: Exception do
    begin
      WriteLn('ERROR=', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
