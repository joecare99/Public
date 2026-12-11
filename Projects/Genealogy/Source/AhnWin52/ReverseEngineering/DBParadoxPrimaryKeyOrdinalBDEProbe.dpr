program DBParadoxPrimaryKeyOrdinalBDEProbe;

{$APPTYPE CONSOLE}

uses
  SysUtils, Windows, Classes, DB, DBTables;

const
  DBIErrorOutOfRange = 9985; { DBIERR_OUTOFRANGE }

function CreateFixtureDirectory: string;
var
  TempDirectory: string;
  Candidate: string;
begin
  TempDirectory := GetEnvironmentVariable('TEMP');
  if TempDirectory = '' then
    raise Exception.Create('TEMP is not set');
  TempDirectory := IncludeTrailingPathDelimiter(ExpandFileName(TempDirectory));
  repeat
    Candidate := TempDirectory + 'DBParadox-PrimaryKeyOrdinal-' +
      FormatDateTime('yyyymmddhhnnsszzz', Now);
    if DirectoryExists(Candidate) then
      Sleep(1);
  until not DirectoryExists(Candidate);
  if not ForceDirectories(Candidate) then
    raise Exception.CreateFmt('Cannot create fixture directory: %s',
      [Candidate]);
  Result := Candidate;
end;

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

procedure AppendSyntheticRow(Table: TTable; FirstValue, SecondValue,
  ThirdValue: Integer);
begin
  Table.Append;
  Table.FieldByName('FirstValue').AsInteger := FirstValue;
  Table.FieldByName('SecondValue').AsInteger := SecondValue;
  Table.FieldByName('ThirdValue').AsInteger := ThirdValue;
  Table.Post;
end;

procedure CreateFirstFieldPrimaryControl(Database: TDatabase);
var
  Table: TTable;
begin
  Table := TTable.Create(nil);
  try
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'PrimaryKeyControl.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('FirstValue', ftInteger, 0, False);
    Table.FieldDefs.Add('SecondValue', ftInteger, 0, False);
    Table.FieldDefs.Add('ThirdValue', ftInteger, 0, False);
    Table.IndexDefs.Add('', 'FirstValue', [ixPrimary, ixUnique]);
    Table.CreateTable;
    Table.Open;
    AppendSyntheticRow(Table, 101, 201, 301);
    Table.Close;
  finally
    Table.Free;
  end;
end;

function ReadWordLE(const Data: array of Byte; Offset: Integer): Word;
begin
  Result := Word(Data[Offset]) or (Word(Data[Offset + 1]) shl 8);
end;

procedure ReportRawMetadata(const DatabaseFileName, IndexFileName: string);
var
  DatabaseStream, IndexStream: TFileStream;
  DatabaseHeader: array[0..$7F] of Byte;
  IndexHeader: array[0..$59] of Byte;
  FieldIndex: Integer;
begin
  DatabaseStream := TFileStream.Create(DatabaseFileName,
    fmOpenRead or fmShareDenyNone);
  try
    if DatabaseStream.Size < SizeOf(DatabaseHeader) then
      raise Exception.Create('The BDE-created DB header is truncated');
    DatabaseStream.ReadBuffer(DatabaseHeader, SizeOf(DatabaseHeader));
  finally
    DatabaseStream.Free;
  end;

  WriteLn('DB_FIELD_COUNT=', ReadWordLE(DatabaseHeader, $21));
  WriteLn('DB_PRIMARY_KEY_FIELD_COUNT=', ReadWordLE(DatabaseHeader, $23));
  Write('DB_FIELD_DESCRIPTORS=');
  for FieldIndex := 0 to 2 do
  begin
    if FieldIndex > 0 then
      Write(',');
    Write(DatabaseHeader[$78 + FieldIndex * 2], ':',
      DatabaseHeader[$79 + FieldIndex * 2]);
  end;
  WriteLn;

  IndexStream := TFileStream.Create(IndexFileName,
    fmOpenRead or fmShareDenyNone);
  try
    if IndexStream.Size < SizeOf(IndexHeader) then
      raise Exception.Create('The BDE-created PX header is truncated');
    IndexStream.ReadBuffer(IndexHeader, SizeOf(IndexHeader));
  finally
    IndexStream.Free;
  end;
  WriteLn('PX_KEY_DESCRIPTOR=', IndexHeader[$58], ':', IndexHeader[$59]);
end;

procedure CreateAndProbe;
var
  FixtureDirectory, PrivateDirectory: string;
  Database: TDatabase;
  Table: TTable;
  IndexDef: TIndexDef;
  IndexNumber: Integer;
  Found: Boolean;
  DatabaseFileName, IndexFileName: string;
begin
  FixtureDirectory := CreateFixtureDirectory;
  PrivateDirectory := IncludeTrailingPathDelimiter(FixtureDirectory) +
    'private';
  if not ForceDirectories(PrivateDirectory) then
    raise Exception.CreateFmt('Cannot create private directory: %s',
      [PrivateDirectory]);

  WriteLn('FIXTURE=', FixtureDirectory);
  Session.PrivateDir := PrivateDirectory;
  Session.NetFileDir := PrivateDirectory;

  Database := TDatabase.Create(nil);
  Table := TTable.Create(nil);
  try
    Database.DatabaseName := 'PrimaryKeyOrdinal';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    CreateFirstFieldPrimaryControl(Database);
    WriteLn('FIRST_FIELD_CONTROL_CREATED=1');
    ReportRawMetadata(
      IncludeTrailingPathDelimiter(FixtureDirectory) + 'PrimaryKeyControl.DB',
      IncludeTrailingPathDelimiter(FixtureDirectory) + 'PrimaryKeyControl.PX');

    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'PrimaryKeyOrdinal.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('FirstValue', ftInteger, 0, False);
    Table.FieldDefs.Add('SecondValue', ftInteger, 0, False);
    Table.FieldDefs.Add('ThirdValue', ftInteger, 0, False);
    Table.IndexDefs.Add('', 'ThirdValue', [ixPrimary, ixUnique]);
    try
      Table.CreateTable;
    except
      on E: EDBEngineError do
      begin
        if (E.ErrorCount > 0) and
          (E.Errors[0].ErrorCode = DBIErrorOutOfRange) then
        begin
          WriteLn('THIRD_FIELD_PRIMARY_KEY=REJECTED_OUT_OF_RANGE');
          WriteLn('CREATE_DBI_ERROR_CODE=', E.Errors[0].ErrorCode);
          Exit;
        end;
        raise;
      end;
    end;
    WriteLn('TABLE_CREATED=1');
    Table.Open;

    if (Table.FieldCount <> 3) or
      (Table.Fields[0].FieldName <> 'FirstValue') or
      (Table.Fields[1].FieldName <> 'SecondValue') or
      (Table.Fields[2].FieldName <> 'ThirdValue') then
      raise Exception.Create('BDE changed the declared field order');

    AppendSyntheticRow(Table, 101, 201, 301);
    AppendSyntheticRow(Table, 102, 202, 302);
    AppendSyntheticRow(Table, 103, 203, 303);

    Table.IndexDefs.Update;
    IndexDef := nil;
    for IndexNumber := 0 to Table.IndexDefs.Count - 1 do
      if ixPrimary in Table.IndexDefs[IndexNumber].Options then
      begin
        IndexDef := Table.IndexDefs[IndexNumber];
        Break;
      end;
    if (IndexDef = nil) or (IndexDef.Fields <> 'ThirdValue') then
      raise Exception.Create('BDE did not retain ThirdValue as primary key');

    Table.Close;
    Database.Close;

    DatabaseFileName := IncludeTrailingPathDelimiter(FixtureDirectory) +
      'PrimaryKeyOrdinal.DB';
    IndexFileName := IncludeTrailingPathDelimiter(FixtureDirectory) +
      'PrimaryKeyOrdinal.PX';
    ReportRawMetadata(DatabaseFileName, IndexFileName);

    Database.Connected := True;
    Table.ReadOnly := True;
    Table.Open;
    Table.IndexName := '';
    Found := Table.FindKey([302]);
    WriteLn('THIRD_FIELD_PRIMARY_KEY_HIT=', Ord(Found));
    if not Found or (Table.FieldByName('ThirdValue').AsInteger <> 302) then
      raise Exception.Create('BDE could not find the third-field key');
    Found := Table.FindKey([102]);
    WriteLn('FIRST_FIELD_VALUE_IS_NOT_PRIMARY_KEY=', Ord(not Found));
    if Found then
      raise Exception.Create('The first field unexpectedly matched as key');
    Table.Close;
    Database.Close;
  finally
    Table.Free;
    Database.Free;
  end;
end;

begin
  try
    CreateAndProbe;
    WriteLn('RESULT=PASS');
  except
    on E: EDBEngineError do
    begin
      WriteLn(ErrOutput, 'ERROR=', E.ClassName, ': ', E.Message);
      if E.ErrorCount > 0 then
        WriteLn(ErrOutput, 'DBI_ERROR_CODE=', E.Errors[0].ErrorCode,
          ' NATIVE_ERROR=', E.Errors[0].NativeError,
          ' CATEGORY=', E.Errors[0].Category,
          ' SUBCODE=', E.Errors[0].SubCode);
      Halt(1);
    end;
    on E: Exception do
    begin
      WriteLn(ErrOutput, 'ERROR=', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
