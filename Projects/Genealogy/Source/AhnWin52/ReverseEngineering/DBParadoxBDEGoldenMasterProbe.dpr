program DBParadoxBDEGoldenMasterProbe;

{$APPTYPE CONSOLE}

uses
  SysUtils, Windows, DB, DBTables;

function LoadedBDEModulePath: string;
var
  ModuleHandle: HMODULE;
  Buffer: array[0..MAX_PATH - 1] of Char;
  PathLength: DWORD;
begin
  ModuleHandle := GetModuleHandle('IDAPI32.DLL');
  if ModuleHandle = 0 then
    raise Exception.Create('IDAPI32.DLL is not loaded');
  PathLength := GetModuleFileName(ModuleHandle, Buffer, SizeOf(Buffer));
  if PathLength = 0 then
    RaiseLastOSError;
  SetString(Result, Buffer, PathLength);
end;

procedure VerifyFixture(const FixtureRoot, FixtureName: string);
var
  FixtureDirectory, DatabaseName: string;
  Database: TDatabase;
  Table: TTable;
begin
  FixtureDirectory := IncludeTrailingPathDelimiter(FixtureRoot) + FixtureName;
  DatabaseName := FixtureName + 'ParadoxGoldenMaster';
  if not FileExists(IncludeTrailingPathDelimiter(FixtureDirectory) +
    'Synthetic.DB') then
    raise Exception.CreateFmt('%s fixture database is missing', [FixtureName]);
  if not FileExists(IncludeTrailingPathDelimiter(FixtureDirectory) +
    'Synthetic.PX') then
    raise Exception.CreateFmt('%s fixture primary index is missing', [FixtureName]);

  Database := TDatabase.Create(nil);
  Table := TTable.Create(nil);
  try
    Database.DatabaseName := DatabaseName;
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;

    Table.DatabaseName := DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.ReadOnly := True;
    Table.Open;
    if FixtureName = 'Pascal' then
      WriteLn('BDE_DLL=', LoadedBDEModulePath);
    try
      if Table.FieldCount <> 1 then
        raise Exception.CreateFmt('%s field count is %d, expected 1',
          [FixtureName, Table.FieldCount]);
      if CompareText(Table.Fields[0].FieldName, 'ID') <> 0 then
        raise Exception.CreateFmt('%s primary-key field name is wrong',
          [FixtureName]);
      if Table.Fields[0].DataType <> ftInteger then
        raise Exception.CreateFmt('%s primary-key field is not an integer',
          [FixtureName]);
      if Table.RecordCount <> 3 then
        raise Exception.CreateFmt('%s record count is %d, expected 3',
          [FixtureName, Table.RecordCount]);
      WriteLn(FixtureName, '_COUNT=', Table.RecordCount);

      Table.IndexName := '';
      if not Table.FindKey([1]) or (Table.FieldByName('ID').AsInteger <> 1) then
        raise Exception.CreateFmt('%s primary-key seek for 1 failed',
          [FixtureName]);
      WriteLn(FixtureName, '_SEEK_1=PASS');
      if not Table.FindKey([10]) or (Table.FieldByName('ID').AsInteger <> 10) then
        raise Exception.CreateFmt('%s primary-key seek for 10 failed',
          [FixtureName]);
      WriteLn(FixtureName, '_SEEK_10=PASS');
      if Table.FindKey([3]) then
        raise Exception.CreateFmt('%s missing-key seek unexpectedly succeeded',
          [FixtureName]);
      WriteLn(FixtureName, '_SEEK_MISSING=MISS');

      Table.First;
      WriteLn(FixtureName, '_FIRST=', Table.FieldByName('ID').AsInteger);
      Table.Last;
      WriteLn(FixtureName, '_LAST=', Table.FieldByName('ID').AsInteger);
      Table.Close;
    finally
      if Table.Active then
        Table.Close;
    end;
    Database.Close;
  finally
    Table.Free;
    Database.Free;
  end;
end;

var
  FixtureRoot, PrivateDirectory: string;
begin
  try
    if ParamCount <> 2 then
      raise Exception.Create(
        'Usage: DBParadoxBDEGoldenMasterProbe <fixture-root> <private-directory>');
    FixtureRoot := ExpandFileName(ParamStr(1));
    PrivateDirectory := ExpandFileName(ParamStr(2));
    if not DirectoryExists(FixtureRoot) then
      raise Exception.Create('Fixture root does not exist');
    if not ForceDirectories(PrivateDirectory) then
      raise Exception.Create('Cannot create isolated BDE private directory');

    Session.PrivateDir := PrivateDirectory;
    Session.NetFileDir := PrivateDirectory;
    VerifyFixture(FixtureRoot, 'Pascal');
    VerifyFixture(FixtureRoot, 'CSharp');
    WriteLn('RESULT=PASS');
  except
    on E: Exception do
    begin
      WriteLn(ErrOutput, 'ERROR=', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
