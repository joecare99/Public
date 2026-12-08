program DBParadoxSecondaryIndexBDEProbe;

{$APPTYPE CONSOLE}

uses
  Classes, SysUtils, Windows, DB, DBTables;

type
  TProbeTable = class(TTable)
  public
    function LanguageDriver: string;
  end;

const
  MultiBlockRowCount = 75;
  CapacityRowCount = 770;
  CapacityGroupWidth = 200;
  CapacitySuffixWidth = 30;

function TProbeTable.LanguageDriver: string;
begin
  Result := GetLanguageDriverName;
end;

function CreateDirectory(const Prefix: string): string;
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
    raise Exception.CreateFmt('Cannot create directory: %s', [Candidate]);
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

procedure ValidateFixtureDirectory(const FixtureDirectory: string);
var
  TempDirectory: string;
  FullDirectory: string;
  Search: TSearchRec;
  Extension: string;
begin
  TempDirectory := GetEnvironmentVariable('TEMP');
  if TempDirectory = '' then
    raise Exception.Create('TEMP is not set');
  TempDirectory := IncludeTrailingPathDelimiter(ExpandFileName(TempDirectory));
  FullDirectory := IncludeTrailingPathDelimiter(ExpandFileName(FixtureDirectory));
  if CompareText(Copy(FullDirectory, 1, Length(TempDirectory)),
    TempDirectory) <> 0 then
    raise Exception.Create('The probe accepts only a fixture under TEMP');
  if Pos('AhnWin52-SecondaryIndex-', ExtractFileName(
    ExcludeTrailingPathDelimiter(FullDirectory))) <> 1 then
    raise Exception.Create('The probe accepts only its named fixture');

  if SysUtils.FindFirst(FullDirectory + '*', faAnyFile, Search) <> 0 then
    raise Exception.Create('Cannot enumerate the synthetic fixture directory');
  try
    repeat
      if (Search.Name <> '.') and (Search.Name <> '..') then
      begin
        if (Search.Attr and faDirectory) <> 0 then
          raise Exception.Create('Unexpected subdirectory in fixture');
        if Pos('Synthetic.', Search.Name) <> 1 then
          raise Exception.CreateFmt('Unexpected fixture file: %s',
            [Search.Name]);
        Extension := UpperCase(ExtractFileExt(Search.Name));
        if (Extension <> '.DB') and (Extension <> '.PX') and
          (Extension <> '.X02') and (Extension <> '.Y02') and
          (Extension <> '.XG0') and (Extension <> '.YG0') and
          (Extension <> '.XG1') and (Extension <> '.YG1') and
          (Extension <> '.XG2') and (Extension <> '.YG2') then
          raise Exception.CreateFmt('Unexpected fixture extension: %s',
            [Search.Name]);
      end;
    until SysUtils.FindNext(Search) <> 0;
  finally
    SysUtils.FindClose(Search);
  end;
end;

procedure ValidateDeletionFixtureDirectory(const FixtureDirectory: string);
const
  RequiredFiles: array[0..5] of string = (
    'Synthetic.DB', 'Synthetic.PX', 'Synthetic.XG0',
    'Synthetic.YG0', 'Synthetic.XG1', 'Synthetic.YG1');
var
  FixtureName: string;
  Search: TSearchRec;
  FileCount: Integer;
  FileIndex: Integer;
begin
  ValidateFixtureDirectory(FixtureDirectory);
  FixtureName := ExtractFileName(ExcludeTrailingPathDelimiter(
    ExpandFileName(FixtureDirectory)));
  if (Pos('AhnWin52-SecondaryIndex-Pascal-Delete-', FixtureName) <> 1) and
    (Pos('AhnWin52-SecondaryIndex-CSharp-Delete-', FixtureName) <> 1) and
    (Pos('AhnWin52-SecondaryIndex-Reference-Delete-', FixtureName) <> 1) then
    raise Exception.Create('Deletion probes accept only named Pascal, C#, or reference fixture copies.');

  for FileIndex := Low(RequiredFiles) to High(RequiredFiles) do
    if not FileExists(IncludeTrailingPathDelimiter(FixtureDirectory) +
      RequiredFiles[FileIndex]) then
      raise Exception.CreateFmt('Missing deletion-fixture file: %s',
        [RequiredFiles[FileIndex]]);

  FileCount := 0;
  if SysUtils.FindFirst(IncludeTrailingPathDelimiter(FixtureDirectory) + '*',
    faAnyFile, Search) <> 0 then
    raise Exception.Create('Cannot enumerate the deletion fixture directory');
  try
    repeat
      if (Search.Name <> '.') and (Search.Name <> '..') then
        Inc(FileCount);
    until SysUtils.FindNext(Search) <> 0;
  finally
    SysUtils.FindClose(Search);
  end;
  if FileCount <> Length(RequiredFiles) then
    raise Exception.CreateFmt(
      'Expected exactly %d files in the deletion fixture, got %d',
      [Length(RequiredFiles), FileCount]);
end;

procedure ValidateMultiBlockFixtureDirectory(const FixtureDirectory: string);
const
  RequiredFiles: array[0..5] of string = (
    'Synthetic.DB', 'Synthetic.PX', 'Synthetic.XG0',
    'Synthetic.YG0', 'Synthetic.XG1', 'Synthetic.YG1');
var
  FixtureName: string;
  Search: TSearchRec;
  FileCount, FileIndex: Integer;
begin
  ValidateFixtureDirectory(FixtureDirectory);
  FixtureName := ExtractFileName(ExcludeTrailingPathDelimiter(
    ExpandFileName(FixtureDirectory)));
  if (Pos('AhnWin52-SecondaryIndex-Pascal-Multi-', FixtureName) <> 1) and
    (Pos('AhnWin52-SecondaryIndex-CSharp-Multi-', FixtureName) <> 1) and
    (Pos('AhnWin52-SecondaryIndex-Reference-Multi-', FixtureName) <> 1) then
    raise Exception.Create(
      'Multi-block probes accept only named Pascal, C#, or BDE reference fixtures.');

  for FileIndex := Low(RequiredFiles) to High(RequiredFiles) do
    if not FileExists(IncludeTrailingPathDelimiter(FixtureDirectory) +
      RequiredFiles[FileIndex]) then
      raise Exception.CreateFmt('Missing multi-block fixture file: %s',
        [RequiredFiles[FileIndex]]);

  FileCount := 0;
  if SysUtils.FindFirst(IncludeTrailingPathDelimiter(FixtureDirectory) + '*',
    faAnyFile, Search) <> 0 then
    raise Exception.Create('Cannot enumerate the multi-block fixture directory');
  try
    repeat
      if (Search.Name <> '.') and (Search.Name <> '..') then
        Inc(FileCount);
    until SysUtils.FindNext(Search) <> 0;
  finally
    SysUtils.FindClose(Search);
  end;
  if FileCount <> Length(RequiredFiles) then
    raise Exception.CreateFmt(
      'Expected exactly %d files in the multi-block fixture, got %d',
      [Length(RequiredFiles), FileCount]);
end;

procedure AddRow(Table: TTable; ID: Integer; const GroupKey, Suffix: string);
begin
  Table.Append;
  Table.FieldByName('ID').AsInteger := ID;
  Table.FieldByName('GroupKey').AsString := GroupKey;
  Table.FieldByName('Suffix').AsString := Suffix;
  Table.Post;
end;

procedure AddAndReportIndex(Table: TTable; const IndexName, Fields: string;
  Options: TIndexOptions);
var
  IndexDef: TIndexDef;
begin
  Table.AddIndex(IndexName, Fields, Options);
  Table.IndexDefs.Update;
  IndexDef := Table.IndexDefs.Find(IndexName);
  if (IndexDef = nil) or (CompareText(IndexDef.Fields, Fields) <> 0) or
    (IndexDef.Options <> Options) then
    raise Exception.CreateFmt('Unexpected index definition: %s', [IndexName]);
  WriteLn('INDEX=', IndexDef.Name, '|FIELDS=', IndexDef.Fields,
    '|UNIQUE=', Ord(ixUnique in IndexDef.Options),
    '|DESC=', Ord(ixDescending in IndexDef.Options),
    '|CASE_INSENSITIVE=', Ord(ixCaseInsensitive in IndexDef.Options));
end;

function MultiBlockGroup(ID: Integer): string;
begin
  Result := Format('Group%.2d', [(ID - 1) mod 5]);
end;

function MultiBlockSuffix(ID: Integer): string;
begin
  Result := Chr(Ord('A') + (ID - 1) mod 3);
end;

function CapacityGroup(ID: Integer): string;
begin
  Result := Format('Group%.2d', [(ID - 1) mod 17]);
end;

function CapacitySuffix(ID: Integer): string;
begin
  Result := Format('Suffix%.2d', [(ID - 1) mod 11]);
end;

procedure AddCapacityRows(Table: TTable);
var
  ID: Integer;
begin
  for ID := 1 to CapacityRowCount do
    AddRow(Table, ID, CapacityGroup(ID), CapacitySuffix(ID));
end;

procedure CreateCapacityFixture(EmptyTemplate: Boolean);
var
  FixtureDirectory, NetDirectory, Prefix: string;
  Database: TDatabase;
  Table: TProbeTable;
begin
  if EmptyTemplate then
    Prefix := 'AhnWin52-SecondaryIndex-Capacity-Template-'
  else
    Prefix := 'AhnWin52-SecondaryIndex-Capacity-Reference-';
  FixtureDirectory := CreateDirectory(Prefix);
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  WriteLn('FIXTURE=', FixtureDirectory);
  WriteLn('NET_DIRECTORY=', NetDirectory);
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecIdxCapacity';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('ID', ftInteger, 0, False);
    Table.FieldDefs.Add('GroupKey', ftString, CapacityGroupWidth, False);
    Table.FieldDefs.Add('Suffix', ftString, CapacitySuffixWidth, False);
    Table.IndexDefs.Add('', 'ID', [ixPrimary, ixUnique]);
    Table.CreateTable;
    Table.Open;
    AddCapacityRows(Table);
    AddAndReportIndex(Table, 'GrpC', 'GroupKey;Suffix', []);
    AddAndReportIndex(
      Table, 'GrpI', 'GroupKey;Suffix', [ixCaseInsensitive]);
    if EmptyTemplate then
    begin
      Table.EmptyTable;
      Table.Close;
      Table.Open;
      if not Table.IsEmpty or (Table.RecordCount <> 0) then
        raise Exception.Create('The capacity template retained table rows.');
    end;
    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('ROWS=', Ord(not EmptyTemplate) * CapacityRowCount);
    if EmptyTemplate then
      WriteLn('RESULT=CAPACITY_TEMPLATE_CREATED')
    else
      WriteLn('RESULT=CAPACITY_REFERENCE_CREATED');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure AddMultiBlockRows(Table: TTable);
var
  ID: Integer;
begin
  for ID := 1 to MultiBlockRowCount do
    AddRow(Table, ID, MultiBlockGroup(ID), MultiBlockSuffix(ID));
end;

procedure CreateMultiBlockReferenceFixture;
var
  FixtureDirectory, NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
begin
  FixtureDirectory := CreateDirectory(
    'AhnWin52-SecondaryIndex-Reference-Multi-');
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  WriteLn('FIXTURE=', FixtureDirectory);
  WriteLn('NET_DIRECTORY=', NetDirectory);
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecondaryIndexMultiReference';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('ID', ftInteger, 0, False);
    Table.FieldDefs.Add('GroupKey', ftString, 20, False);
    Table.FieldDefs.Add('Suffix', ftString, 8, False);
    Table.IndexDefs.Add('', 'ID', [ixPrimary, ixUnique]);
    Table.CreateTable;
    Table.Open;
    AddMultiBlockRows(Table);
    AddAndReportIndex(Table, 'GrpC', 'GroupKey;Suffix', []);
    AddAndReportIndex(
      Table, 'GrpI', 'GroupKey;Suffix', [ixCaseInsensitive]);
    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('ROWS=', MultiBlockRowCount);
    WriteLn('RESULT=MULTIBLOCK_REFERENCE_CREATED');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure CreateMultiBlockEmptyTemplate;
var
  FixtureDirectory, NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
begin
  FixtureDirectory := CreateDirectory(
    'AhnWin52-SecondaryIndex-Empty-Multi-');
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  WriteLn('FIXTURE=', FixtureDirectory);
  WriteLn('NET_DIRECTORY=', NetDirectory);
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecondaryIndexMultiEmpty';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('ID', ftInteger, 0, False);
    Table.FieldDefs.Add('GroupKey', ftString, 20, False);
    Table.FieldDefs.Add('Suffix', ftString, 8, False);
    Table.IndexDefs.Add('', 'ID', [ixPrimary, ixUnique]);
    Table.CreateTable;
    Table.Open;
    AddMultiBlockRows(Table);
    AddAndReportIndex(Table, 'GrpC', 'GroupKey;Suffix', []);
    AddAndReportIndex(
      Table, 'GrpI', 'GroupKey;Suffix', [ixCaseInsensitive]);
    Table.Close;
    Table.EmptyTable;
    Table.Open;
    if not Table.IsEmpty or (Table.RecordCount <> 0) then
      raise Exception.Create('The empty multi-block template retained rows.');
    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('ROWS=0');
    WriteLn('RESULT=MULTIBLOCK_EMPTY_TEMPLATE_CREATED');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure CreateFixture(IncludeRecords: Boolean);
var
  FixtureDirectory: string;
  NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
begin
  FixtureDirectory := CreateDirectory('AhnWin52-SecondaryIndex-');
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  WriteLn('FIXTURE=', FixtureDirectory);
  WriteLn('NET_DIRECTORY=', NetDirectory);
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecondaryIndexSynthetic';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('ID', ftInteger, 0, False);
    Table.FieldDefs.Add('GroupKey', ftString, 20, False);
    Table.FieldDefs.Add('Suffix', ftString, 8, False);
    Table.IndexDefs.Add('', 'ID', [ixPrimary, ixUnique]);
    Table.CreateTable;
    Table.Open;
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);

    if IncludeRecords then
    begin
      AddRow(Table, 1, 'Alpha', 'B');
      AddRow(Table, 2, 'Alpha', 'A');
      AddRow(Table, 3, 'Alpha', 'A');
      AddRow(Table, 4, 'alpha', 'A');
      AddRow(Table, 5, 'Beta', 'A');
      AddRow(Table, 6, 'Beta', 'C');
    end;

    AddAndReportIndex(Table, 'GroupKey', 'GroupKey', []);
    AddAndReportIndex(Table, 'GrpI', 'GroupKey', [ixCaseInsensitive]);
    AddAndReportIndex(Table, 'GrpS', 'GroupKey;Suffix', []);

    if IncludeRecords then
    begin
      Table.IndexName := '';
      if not Table.FindKey([6]) then
        raise Exception.Create('Could not locate row for BDE deletion');
      Table.Delete;
    end;
    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    if IncludeRecords then
      WriteLn('DELETED_SYNTHETIC_ID=6');
    if IncludeRecords then
      WriteLn('RESULT=FIXTURE_CREATED')
    else
      WriteLn('RESULT=EMPTY_FIXTURE_CREATED');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure CreateCaseOptionFixture;
var
  FixtureDirectory: string;
  NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;

  procedure AddCaseRow(ID: Integer; const GroupKey, Suffix: string);
  begin
    Table.Append;
    Table.FieldByName('ID').AsInteger := ID;
    Table.FieldByName('GroupKey').AsString := GroupKey;
    Table.FieldByName('Suffix').AsString := Suffix;
    Table.Post;
  end;
begin
  FixtureDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Case-');
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  WriteLn('FIXTURE=', FixtureDirectory);
  WriteLn('NET_DIRECTORY=', NetDirectory);
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecondaryIndexCaseSynthetic';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('ID', ftInteger, 0, False);
    Table.FieldDefs.Add('GroupKey', ftString, 20, False);
    Table.FieldDefs.Add('Suffix', ftString, 8, False);
    Table.IndexDefs.Add('', 'ID', [ixPrimary, ixUnique]);
    Table.CreateTable;
    Table.Open;
    AddCaseRow(1, 'Alpha', 'A');
    AddCaseRow(2, 'alpha', 'A');
    AddCaseRow(3, 'Beta', 'A');
    AddAndReportIndex(Table, 'GrpC', 'GroupKey;Suffix', []);
    AddAndReportIndex(Table, 'GrpI', 'GroupKey;Suffix', [ixCaseInsensitive]);
    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('RESULT=CASE_OPTION_FIXTURE_CREATED');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure CreateCaseOptionReferenceFixture;
var
  FixtureDirectory: string;
  NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
begin
  FixtureDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Reference-');
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  WriteLn('FIXTURE=', FixtureDirectory);
  WriteLn('NET_DIRECTORY=', NetDirectory);
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecondaryIndexReference';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('ID', ftInteger, 0, False);
    Table.FieldDefs.Add('GroupKey', ftString, 20, False);
    Table.FieldDefs.Add('Suffix', ftString, 8, False);
    Table.IndexDefs.Add('', 'ID', [ixPrimary, ixUnique]);
    Table.CreateTable;
    Table.Open;
    AddRow(Table, 1, 'Alpha', 'B');
    AddRow(Table, 2, 'Alpha', 'A');
    AddRow(Table, 3, 'Alpha', 'A');
    AddRow(Table, 4, 'alpha', 'A');
    AddRow(Table, 5, 'Beta', 'A');
    AddAndReportIndex(Table, 'GrpC', 'GroupKey;Suffix', []);
    AddAndReportIndex(Table, 'GrpI', 'GroupKey;Suffix', [ixCaseInsensitive]);
    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('RESULT=BDE_REFERENCE_CREATED');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure CreateDeletionTemplate;
var
  FixtureDirectory: string;
  NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
begin
  FixtureDirectory := CreateDirectory(
    'AhnWin52-SecondaryIndex-Delete-Template-');
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  WriteLn('FIXTURE=', FixtureDirectory);
  WriteLn('NET_DIRECTORY=', NetDirectory);
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecondaryIndexDeleteTemplate';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('ID', ftInteger, 0, False);
    Table.FieldDefs.Add('GroupKey', ftString, 20, False);
    Table.FieldDefs.Add('Suffix', ftString, 8, False);
    Table.IndexDefs.Add('', 'ID', [ixPrimary, ixUnique]);
    Table.CreateTable;
    Table.Open;
    AddAndReportIndex(Table, 'GrpC', 'GroupKey;Suffix', []);
    AddAndReportIndex(Table, 'GrpI', 'GroupKey;Suffix', [ixCaseInsensitive]);
    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('RESULT=DELETION_TEMPLATE_CREATED');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure CreatePublishedPrimaryTemplate;
var
  FixtureDirectory: string;
  NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
begin
  FixtureDirectory := CreateDirectory(
    'AhnWin52-SecondaryIndex-Published-Primary-Template-');
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  WriteLn('FIXTURE=', FixtureDirectory);
  WriteLn('NET_DIRECTORY=', NetDirectory);
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'PublishedPrimaryTemplate';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('ID', ftInteger, 0, False);
    Table.FieldDefs.Add('Label', ftString, 8, False);
    Table.IndexDefs.Add('', 'ID', [ixPrimary, ixUnique]);
    Table.CreateTable;
    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('RESULT=PUBLISHED_PRIMARY_TEMPLATE_CREATED');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure CreateSQLDBPrimaryTemplate;
var
  FixtureDirectory, NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
begin
  FixtureDirectory := CreateDirectory(
    'AhnWin52-SecondaryIndex-SQLDB-Primary-Template-');
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-SQLDB-Net-');
  WriteLn('FIXTURE=', FixtureDirectory);
  WriteLn('NET_DIRECTORY=', NetDirectory);
  Session.PrivateDir := NetDirectory;
  Session.NetFileDir := NetDirectory;

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SQLDBPrimaryTemplate';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Writable.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('ID', ftInteger, 0, False);
    Table.FieldDefs.Add('Tag', ftString, 4, False);
    Table.IndexDefs.Add('', 'ID', [ixPrimary, ixUnique]);
    Table.CreateTable;
    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('RESULT=SQLDB_PRIMARY_TEMPLATE_CREATED');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure CreatePublishedSecondaryTemplate;
var
  FixtureDirectory: string;
  NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
begin
  FixtureDirectory := CreateDirectory(
    'AhnWin52-SecondaryIndex-Published-Secondary-Template-');
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  WriteLn('FIXTURE=', FixtureDirectory);
  WriteLn('NET_DIRECTORY=', NetDirectory);
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'PubSecondaryTemplate';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('ID', ftInteger, 0, False);
    Table.FieldDefs.Add('GroupKey', ftString, 20, False);
    Table.FieldDefs.Add('Suffix', ftString, 8, False);
    Table.IndexDefs.Add('', 'ID', [ixPrimary, ixUnique]);
    Table.CreateTable;
    Table.Open;
    AddAndReportIndex(Table, 'GrpC', 'GroupKey;Suffix', []);
    AddAndReportIndex(Table, 'GrpI', 'GroupKey;Suffix', [ixCaseInsensitive]);
    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('RESULT=PUBLISHED_SECONDARY_TEMPLATE_CREATED');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure ReportRow(Table: TTable; const CaseName: string);
begin
  Write(CaseName, '|BOF=', Ord(Table.BOF), '|EOF=', Ord(Table.EOF),
    '|RECNO=', Table.RecNo, '|ID=');
  if Table.IsEmpty or Table.EOF then
    Write('<none>')
  else
    Write(Table.FieldByName('ID').AsInteger);
  Write('|GROUP=', Table.FieldByName('GroupKey').AsString,
    '|SUFFIX=', Table.FieldByName('Suffix').AsString);
  WriteLn;
end;

procedure DumpIndex(Table: TTable; const IndexName: string);
var
  RowCount: Integer;
begin
  Table.IndexName := IndexName;
  Table.First;
  RowCount := 0;
  while not Table.EOF do
  begin
    Inc(RowCount);
    Write('TRAVERSE=', IndexName, '|POSITION=', RowCount, '|ID=',
      Table.FieldByName('ID').AsInteger, '|GROUP=',
      Table.FieldByName('GroupKey').AsString, '|SUFFIX=',
      Table.FieldByName('Suffix').AsString);
    WriteLn;
    Table.Next;
  end;
  WriteLn('TRAVERSE_COUNT=', IndexName, '|', RowCount);
  if RowCount <> 5 then
    raise Exception.CreateFmt('Expected five live rows in %s, got %d',
      [IndexName, RowCount]);
end;

procedure ReportSeek(Table: TTable; const CaseName: string;
  const Keys: array of const; ExpectedFound: Boolean);
var
  Found: Boolean;
begin
  Table.First;
  Found := Table.FindKey(Keys);
  Write('SEEK=', CaseName, '|FOUND=', Ord(Found));
  ReportRow(Table, '');
  if Found <> ExpectedFound then
    raise Exception.CreateFmt('%s: expected FOUND=%d, got FOUND=%d',
      [CaseName, Ord(ExpectedFound), Ord(Found)]);
end;

procedure ProbeFixture(const FixtureDirectory: string);
var
  NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
  IndexDef: TIndexDef;
begin
  ValidateFixtureDirectory(FixtureDirectory);
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;
  WriteLn('NET_DIRECTORY=', NetDirectory);

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecondaryIndexReadOnly';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.ReadOnly := True;
    Table.Open;
    Table.IndexDefs.Update;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('LIVE_RECORD_COUNT=', Table.RecordCount);

    IndexDef := Table.IndexDefs.Find('GroupKey');
    if IndexDef = nil then
      raise Exception.Create('Missing GroupKey index');
    if ixCaseInsensitive in IndexDef.Options then
      raise Exception.Create('GroupKey should be case-sensitive');
    WriteLn('INDEX=GroupKey|FIELDS=', IndexDef.Fields, '|UNIQUE=',
      Ord(ixUnique in IndexDef.Options), '|CASE_INSENSITIVE=',
      Ord(ixCaseInsensitive in IndexDef.Options));
    IndexDef := Table.IndexDefs.Find('GrpI');
    if IndexDef = nil then
      raise Exception.Create('Missing GrpI index');
    if not (ixCaseInsensitive in IndexDef.Options) then
      raise Exception.Create('GrpI should be case-insensitive');
    WriteLn('INDEX=GrpI|FIELDS=', IndexDef.Fields, '|UNIQUE=',
      Ord(ixUnique in IndexDef.Options), '|CASE_INSENSITIVE=',
      Ord(ixCaseInsensitive in IndexDef.Options));
    IndexDef := Table.IndexDefs.Find('GrpS');
    if IndexDef = nil then
      raise Exception.Create('Missing GrpS index');
    if ixCaseInsensitive in IndexDef.Options then
      raise Exception.Create('GrpS should be case-sensitive');
    WriteLn('INDEX=GrpS|FIELDS=', IndexDef.Fields, '|UNIQUE=',
      Ord(ixUnique in IndexDef.Options), '|CASE_INSENSITIVE=',
      Ord(ixCaseInsensitive in IndexDef.Options));

    DumpIndex(Table, 'GroupKey');
    DumpIndex(Table, 'GrpI');
    DumpIndex(Table, 'GrpS');

    Table.IndexName := 'GroupKey';
    ReportSeek(Table, 'case-sensitive-uppercase-miss', ['ALPHA'], False);
    Table.IndexName := 'GrpI';
    ReportSeek(Table, 'case-insensitive-uppercase', ['ALPHA'], True);
    Table.IndexName := 'GrpS';
    ReportSeek(Table, 'composite-leading-prefix', ['Alpha'], True);
    ReportSeek(Table, 'composite-full-duplicate', ['Alpha', 'A'], True);
    ReportSeek(Table, 'composite-deleted-row-key', ['Beta', 'C'], False);
    ReportSeek(Table, 'composite-missing-key', ['Missing', 'Z'], False);

    Table.IndexName := 'GrpS';
    Table.First;
    if not Table.FindKey(['Alpha', 'A']) then
      raise Exception.Create('The full duplicate-key lookup missed');
    ReportRow(Table, 'duplicate-hit-first');
    Table.First;
    if not Table.FindKey(['Alpha', 'A']) then
      raise Exception.Create('Repeated full duplicate-key lookup missed');
    ReportRow(Table, 'duplicate-hit-repeat');
    Table.Close;
    Database.Close;
    WriteLn('RESULT=PASS');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure ProbePrimary(const FixtureDirectory: string);
var
  NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
  RowCount: Integer;
begin
  ValidateFixtureDirectory(FixtureDirectory);
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;
  WriteLn('NET_DIRECTORY=', NetDirectory);

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecondaryIndexPrimaryReadOnly';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.ReadOnly := True;
    Table.Open;
    Table.IndexName := '';
    Table.First;
    RowCount := 0;
    while not Table.EOF do
    begin
      Inc(RowCount);
      Write('PRIMARY_ROW=', RowCount, '|RECNO=', Table.RecNo,
        '|ID=', Table.FieldByName('ID').AsInteger,
        '|GROUP=', Table.FieldByName('GroupKey').AsString,
        '|SUFFIX=', Table.FieldByName('Suffix').AsString);
      WriteLn;
      Table.Next;
    end;

    WriteLn('PRIMARY_ROW_COUNT=', RowCount);
    if RowCount <> 5 then
      raise Exception.CreateFmt('Expected five primary rows, got %d', [RowCount]);
    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('RESULT=PRIMARY_PASS');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure ProbePublishedPrimaryFamily(const FixtureDirectory: string);
const
  ExpectedLabels: array[1..3] of string = ('Updated', 'Old-two', 'Added');
var
  NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
  Seen: array[1..3] of Boolean;
  RowID, RowCount: Integer;
  LabelValue: string;
begin
  ValidateFixtureDirectory(FixtureDirectory);
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;
  WriteLn('NET_DIRECTORY=', NetDirectory);

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'PubPrimaryReadOnly';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.ReadOnly := True;
    Table.Open;
    if Table.RecordCount <> Length(ExpectedLabels) then
      raise Exception.CreateFmt('Expected %d published rows, got %d',
        [Length(ExpectedLabels), Table.RecordCount]);
    FillChar(Seen, SizeOf(Seen), 0);
    RowCount := 0;
    Table.First;
    while not Table.EOF do
    begin
      RowID := Table.FieldByName('ID').AsInteger;
      LabelValue := Table.FieldByName('Label').AsString;
      if (RowID < Low(ExpectedLabels)) or (RowID > High(ExpectedLabels)) then
        raise Exception.CreateFmt('Unexpected published primary key %d',
          [RowID]);
      if Seen[RowID] then
        raise Exception.CreateFmt('Duplicate published primary key %d', [RowID]);
      Seen[RowID] := True;
      if LabelValue <> ExpectedLabels[RowID] then
        raise Exception.CreateFmt(
          'Published key %d has label "%s", expected "%s".',
          [RowID, LabelValue, ExpectedLabels[RowID]]);
      Inc(RowCount);
      WriteLn('PUBLISHED_ROW=', RowCount, '|ID=', RowID, '|LABEL=', LabelValue);
      Table.Next;
    end;
    if RowCount <> Length(ExpectedLabels) then
      raise Exception.CreateFmt('Expected %d traversed rows, got %d',
        [Length(ExpectedLabels), RowCount]);
    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('RESULT=PUBLISHED_PRIMARY_PASS');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure CheckIndexTraversal(Table: TTable; const IndexName: string;
  const ExpectedIDs: array of Integer); forward;

procedure ProbePublishedSecondaryFamily(const FixtureDirectory: string);
var
  NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
  IndexDef: TIndexDef;
  HasClassicIndex: Boolean;
  SeenRows: array[1..3] of Boolean;
  RowID: Integer;
begin
  ValidateFixtureDirectory(FixtureDirectory);
  HasClassicIndex := FileExists(IncludeTrailingPathDelimiter(
    FixtureDirectory) + 'Synthetic.X02');
  if HasClassicIndex <>
    FileExists(IncludeTrailingPathDelimiter(FixtureDirectory) +
      'Synthetic.Y02') then
    raise Exception.Create('The classic .X02/.Y02 pair is incomplete.');
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;
  WriteLn('NET_DIRECTORY=', NetDirectory);

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'PubSecondaryRead';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.ReadOnly := True;
    Table.Open;
    Table.IndexDefs.Update;
    if Table.RecordCount <> 3 then
      raise Exception.CreateFmt('Expected three published rows, got %d',
        [Table.RecordCount]);

    if HasClassicIndex then
    begin
      IndexDef := Table.IndexDefs.Find('GroupKey');
      if (IndexDef = nil) or not SameText(IndexDef.Fields, 'GroupKey') or
        (ixCaseInsensitive in IndexDef.Options) then
        raise Exception.Create(
          'Published classic GroupKey metadata is invalid.');
      IndexDef := Table.IndexDefs.Find('GrpI');
      if (IndexDef = nil) or not SameText(IndexDef.Fields, 'GroupKey') or
        not (ixCaseInsensitive in IndexDef.Options) then
        raise Exception.Create('Published GrpI metadata is invalid.');
      IndexDef := Table.IndexDefs.Find('GrpS');
      if (IndexDef = nil) or
        not SameText(IndexDef.Fields, 'GroupKey;Suffix') or
        (ixCaseInsensitive in IndexDef.Options) then
        raise Exception.Create('Published GrpS metadata is invalid.');
    end
    else
    begin
      IndexDef := Table.IndexDefs.Find('GrpC');
      if (IndexDef = nil) or
        not SameText(IndexDef.Fields, 'GroupKey;Suffix') or
        (ixCaseInsensitive in IndexDef.Options) then
        raise Exception.Create('Published GrpC metadata is invalid.');
      IndexDef := Table.IndexDefs.Find('GrpI');
      if (IndexDef = nil) or
        not SameText(IndexDef.Fields, 'GroupKey;Suffix') or
        not (ixCaseInsensitive in IndexDef.Options) then
        raise Exception.Create('Published GrpI metadata is invalid.');
    end;

    Table.IndexName := '';
    FillChar(SeenRows, SizeOf(SeenRows), 0);
    Table.First;
    while not Table.EOF do
    begin
      RowID := Table.FieldByName('ID').AsInteger;
      if (RowID < Low(SeenRows)) or (RowID > High(SeenRows)) then
        raise Exception.CreateFmt('Unexpected published primary key %d.',
          [RowID]);
      if SeenRows[RowID] then
        raise Exception.CreateFmt('Published primary key %d occurs twice.',
          [RowID]);
      SeenRows[RowID] := True;
      case RowID of
        1:
          if (Table.FieldByName('GroupKey').AsString <> 'Alpha') or
            (Table.FieldByName('Suffix').AsString <> 'A') then
            raise Exception.Create('Published row 1 differs from expectation.');
        2:
          if (Table.FieldByName('GroupKey').AsString <> 'alpha') or
            (Table.FieldByName('Suffix').AsString <> 'B') then
            raise Exception.Create('Published row 2 differs from expectation.');
        3:
          if (Table.FieldByName('GroupKey').AsString <> 'Beta') or
            (Table.FieldByName('Suffix').AsString <> 'A') then
            raise Exception.Create('Published row 3 differs from expectation.');
      end;
      Table.Next;
    end;
    if not (SeenRows[1] and SeenRows[2] and SeenRows[3]) then
      raise Exception.Create('Published table is missing an expected row.');
    if HasClassicIndex then
    begin
      CheckIndexTraversal(Table, 'GroupKey', [1, 3, 2]);
      CheckIndexTraversal(Table, 'GrpI', [1, 2, 3]);
      CheckIndexTraversal(Table, 'GrpS', [1, 3, 2]);
    end
    else
    begin
      CheckIndexTraversal(Table, 'GrpC', [1, 3, 2]);
      CheckIndexTraversal(Table, 'GrpI', [1, 2, 3]);
    end;
    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    if HasClassicIndex then
      WriteLn('RESULT=PUBLISHED_SECONDARY_PASS|SHAPE=CLASSIC_XG')
    else
      WriteLn('RESULT=PUBLISHED_SECONDARY_PASS|SHAPE=XG_ONLY');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure ValidateSQLDBAfterImageDirectory(const FixtureDirectory,
  Family: string);
var
  TempDirectory, FullDirectory, BaseName: string;
  ExpectedMembers: array[0..7] of string;
  ExpectedCount, Index: Integer;
  ExpectedSeen: array[0..7] of Boolean;
  Search: TSearchRec;
  SearchResult: Integer;
  MemberFound: Boolean;
begin
  TempDirectory := GetEnvironmentVariable('TEMP');
  if TempDirectory = '' then
    raise Exception.Create('TEMP is not set');
  TempDirectory := IncludeTrailingPathDelimiter(ExpandFileName(TempDirectory));
  FullDirectory := IncludeTrailingPathDelimiter(ExpandFileName(FixtureDirectory));
  if CompareText(Copy(FullDirectory, 1, Length(TempDirectory)),
    TempDirectory) <> 0 then
    raise Exception.Create('The SQLDB probe accepts only a fixture under TEMP');
  BaseName := ExtractFileName(ExcludeTrailingPathDelimiter(FullDirectory));
  if Pos('AhnWin52-SecondaryIndex-SQLDB-', BaseName) <> 1 then
    raise Exception.Create('The SQLDB probe accepts only its named fixture');

  if SameText(Family, 'primary') or SameText(Family, 'primary-cleanup') or
    SameText(Family, 'primary-recovered') then
  begin
    ExpectedCount := 2;
    ExpectedMembers[0] := 'Writable.DB';
    ExpectedMembers[1] := 'Writable.PX';
  end
  else if SameText(Family, 'secondary') then
  begin
    ExpectedCount := 6;
    ExpectedMembers[0] := 'Synthetic.DB';
    ExpectedMembers[1] := 'Synthetic.PX';
    ExpectedMembers[2] := 'Synthetic.XG0';
    ExpectedMembers[3] := 'Synthetic.YG0';
    ExpectedMembers[4] := 'Synthetic.XG1';
    ExpectedMembers[5] := 'Synthetic.YG1';
  end
  else if SameText(Family, 'classic') then
  begin
    ExpectedCount := 8;
    ExpectedMembers[0] := 'Synthetic.DB';
    ExpectedMembers[1] := 'Synthetic.PX';
    ExpectedMembers[2] := 'Synthetic.XG0';
    ExpectedMembers[3] := 'Synthetic.YG0';
    ExpectedMembers[4] := 'Synthetic.XG1';
    ExpectedMembers[5] := 'Synthetic.YG1';
    ExpectedMembers[6] := 'Synthetic.X02';
    ExpectedMembers[7] := 'Synthetic.Y02';
  end
  else
    raise Exception.CreateFmt('Unknown SQLDB family "%s".', [Family]);

  FillChar(ExpectedSeen, SizeOf(ExpectedSeen), 0);
  SearchResult := SysUtils.FindFirst(FullDirectory + '*', faAnyFile, Search);
  if SearchResult <> 0 then
    raise Exception.Create('Cannot enumerate the SQLDB output directory');
  try
    repeat
      if (Search.Name <> '.') and (Search.Name <> '..') then
      begin
        if (Search.Attr and faDirectory) <> 0 then
          raise Exception.Create('Unexpected subdirectory in SQLDB output');
        MemberFound := False;
        for Index := 0 to ExpectedCount - 1 do
          if SameText(Search.Name, ExpectedMembers[Index]) then
          begin
            if ExpectedSeen[Index] then
              raise Exception.CreateFmt('Duplicate SQLDB family member: %s',
                [Search.Name]);
            ExpectedSeen[Index] := True;
            MemberFound := True;
            Break;
          end;
        if not MemberFound then
          raise Exception.CreateFmt('Unexpected SQLDB family member: %s',
            [Search.Name]);
      end;
    until SysUtils.FindNext(Search) <> 0;
  finally
    SysUtils.FindClose(Search);
  end;
  for Index := 0 to ExpectedCount - 1 do
    if not ExpectedSeen[Index] then
      raise Exception.CreateFmt('Missing SQLDB family member: %s',
        [ExpectedMembers[Index]]);
end;

procedure ProbeSQLDBAfterImage(const FixtureDirectory, Family: string);
var
  NetDirectory, TableFileName: string;
  Database: TDatabase;
  Table: TProbeTable;
  IndexDef: TIndexDef;
  HasClassic: Boolean;
  IsPrimary: Boolean;
  SeenPrimaryRows: array[2..4] of Boolean;
  ExpectedPrimaryRows, Index, RowID, RowCount: Integer;
  ExpectedIDs: array[0..2] of Integer;
  ExpectedTags: array[0..2] of string;
begin
  ValidateSQLDBAfterImageDirectory(FixtureDirectory, Family);
  IsPrimary := SameText(Family, 'primary') or
    SameText(Family, 'primary-cleanup') or
    SameText(Family, 'primary-recovered');
  HasClassic := SameText(Family, 'classic');
  if IsPrimary then
    TableFileName := 'Writable.DB'
  else
    TableFileName := 'Synthetic.DB';

  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-SQLDB-Net-');
  Session.PrivateDir := NetDirectory;
  Session.NetFileDir := NetDirectory;
  WriteLn('NET_DIRECTORY=', NetDirectory);

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SQLDBAfterImageReadOnly';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := TableFileName;
    Table.TableType := ttParadox;
    Table.ReadOnly := True;
    Table.Open;
    Table.IndexDefs.Update;

    if IsPrimary then
    begin
      if (Table.FieldCount <> 2) or
        not SameText(Table.Fields[0].FieldName, 'ID') or
        not SameText(Table.Fields[1].FieldName, 'Tag') or
        (Table.Fields[0].DataType <> ftInteger) or
        (Table.Fields[1].DataType <> ftString) then
        raise Exception.Create('SQLDB primary after-image schema differs.');
      if SameText(Family, 'primary') then
      begin
        ExpectedPrimaryRows := 2;
        ExpectedIDs[0] := 2;
        ExpectedIDs[1] := 3;
        ExpectedTags[0] := 'BB';
        ExpectedTags[1] := 'C';
      end
      else
      begin
        ExpectedPrimaryRows := 3;
        ExpectedIDs[0] := 2;
        ExpectedIDs[1] := 3;
        ExpectedIDs[2] := 4;
        ExpectedTags[0] := 'BB';
        ExpectedTags[1] := 'C';
        ExpectedTags[2] := 'D';
      end;
      if Table.RecordCount <> ExpectedPrimaryRows then
        raise Exception.CreateFmt('Expected %d SQLDB primary rows, got %d',
          [ExpectedPrimaryRows, Table.RecordCount]);
      Table.IndexName := '';
      Table.First;
      for Index := 0 to ExpectedPrimaryRows - 1 do
      begin
        if Table.EOF or
          (Table.FieldByName('ID').AsInteger <> ExpectedIDs[Index]) or
          (Table.FieldByName('Tag').AsString <> ExpectedTags[Index]) then
          raise Exception.CreateFmt('Unexpected SQLDB primary row %d.',
            [Index + 1]);
        Table.Next;
      end;
      if not Table.EOF then
        raise Exception.Create('SQLDB primary after-image has extra rows.');
      if not Table.FindKey([2]) or
        (Table.FieldByName('Tag').AsString <> 'BB') then
        raise Exception.Create('SQLDB primary after-image seek for 2 failed.');
      if not Table.FindKey([3]) or
        (Table.FieldByName('Tag').AsString <> 'C') then
        raise Exception.Create('SQLDB primary after-image seek for 3 failed.');
      if ExpectedPrimaryRows = 3 then
        if not Table.FindKey([4]) or
          (Table.FieldByName('Tag').AsString <> 'D') then
          raise Exception.Create('SQLDB primary after-image seek for 4 failed.');
      if Table.FindKey([1]) then
        raise Exception.Create('Deleted primary key 1 unexpectedly exists.');
      if SameText(Family, 'primary-cleanup') then
        WriteLn('RESULT=SQLDB_CLEANUP_RECOVERY_AFTERIMAGE_PASS')
      else if SameText(Family, 'primary-recovered') then
        WriteLn('RESULT=SQLDB_UNCERTAIN_RECOVERY_AFTERIMAGE_PASS')
      else
        WriteLn('RESULT=SQLDB_PRIMARY_AFTERIMAGE_PASS');
    end
    else
    begin
      if (Table.FieldCount <> 3) or
        not SameText(Table.Fields[0].FieldName, 'ID') or
        not SameText(Table.Fields[1].FieldName, 'GroupKey') or
        not SameText(Table.Fields[2].FieldName, 'Suffix') then
        raise Exception.Create('SQLDB secondary after-image schema differs.');
      if Table.RecordCount <> 3 then
        raise Exception.CreateFmt('Expected three SQLDB secondary rows, got %d',
          [Table.RecordCount]);

      if HasClassic then
      begin
        IndexDef := Table.IndexDefs.Find('GroupKey');
        if (IndexDef = nil) or not SameText(IndexDef.Fields, 'GroupKey') or
          (ixCaseInsensitive in IndexDef.Options) then
          raise Exception.Create('SQLDB classic GroupKey metadata is invalid.');
        IndexDef := Table.IndexDefs.Find('GrpI');
        if (IndexDef = nil) or not SameText(IndexDef.Fields, 'GroupKey') or
          not (ixCaseInsensitive in IndexDef.Options) then
          raise Exception.Create('SQLDB classic GrpI metadata is invalid.');
        IndexDef := Table.IndexDefs.Find('GrpS');
        if (IndexDef = nil) or
          not SameText(IndexDef.Fields, 'GroupKey;Suffix') or
          (ixCaseInsensitive in IndexDef.Options) then
          raise Exception.Create('SQLDB classic GrpS metadata is invalid.');
      end
      else
      begin
        IndexDef := Table.IndexDefs.Find('GrpC');
        if (IndexDef = nil) or
          not SameText(IndexDef.Fields, 'GroupKey;Suffix') or
          (ixCaseInsensitive in IndexDef.Options) then
          raise Exception.Create('SQLDB GrpC metadata is invalid.');
        IndexDef := Table.IndexDefs.Find('GrpI');
        if (IndexDef = nil) or
          not SameText(IndexDef.Fields, 'GroupKey;Suffix') or
          not (ixCaseInsensitive in IndexDef.Options) then
          raise Exception.Create('SQLDB GrpI metadata is invalid.');
      end;

      FillChar(SeenPrimaryRows, SizeOf(SeenPrimaryRows), 0);
      Table.IndexName := '';
      Table.First;
      RowCount := 0;
      while not Table.EOF do
      begin
        RowID := Table.FieldByName('ID').AsInteger;
        if (RowID < Low(SeenPrimaryRows)) or
          (RowID > High(SeenPrimaryRows)) or SeenPrimaryRows[RowID] then
          raise Exception.CreateFmt('Invalid SQLDB primary key %d.', [RowID]);
        SeenPrimaryRows[RowID] := True;
        case RowID of
          2:
            if (Table.FieldByName('GroupKey').AsString <> 'Gamma') or
              (Table.FieldByName('Suffix').AsString <> 'B') then
              raise Exception.Create('Unexpected SQLDB row ID 2.');
          3:
            if (Table.FieldByName('GroupKey').AsString <> 'Beta') or
              (Table.FieldByName('Suffix').AsString <> 'A') then
              raise Exception.Create('Unexpected SQLDB row ID 3.');
          4:
            if (Table.FieldByName('GroupKey').AsString <> 'Delta') or
              (Table.FieldByName('Suffix').AsString <> 'C') then
              raise Exception.Create('Unexpected SQLDB row ID 4.');
        end;
        Inc(RowCount);
        Table.Next;
      end;
      if (RowCount <> 3) or not SeenPrimaryRows[2] or
        not SeenPrimaryRows[3] or not SeenPrimaryRows[4] then
        raise Exception.Create('SQLDB secondary after-image row set differs.');
      if HasClassic then
      begin
        CheckIndexTraversal(Table, 'GroupKey', [3, 4, 2]);
        CheckIndexTraversal(Table, 'GrpI', [3, 4, 2]);
        CheckIndexTraversal(Table, 'GrpS', [3, 4, 2]);
      end
      else
      begin
        CheckIndexTraversal(Table, 'GrpC', [3, 4, 2]);
        CheckIndexTraversal(Table, 'GrpI', [3, 4, 2]);
      end;
      if HasClassic then
        WriteLn('RESULT=SQLDB_CLASSIC_AFTERIMAGE_PASS')
      else
        WriteLn('RESULT=SQLDB_SECONDARY_AFTERIMAGE_PASS');
    end;

    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure ReportExpectedSeek(Table: TTable; const CaseName: string;
  const Keys: array of const; ExpectedFound: Boolean; ExpectedID: Integer);
var
  Found: Boolean;
begin
  Table.First;
  Found := Table.FindKey(Keys);
  Write('SEEK=', CaseName, '|FOUND=', Ord(Found));
  ReportRow(Table, '');
  if Found <> ExpectedFound then
    raise Exception.CreateFmt('%s: expected FOUND=%d, got FOUND=%d',
      [CaseName, Ord(ExpectedFound), Ord(Found)]);
  if Table.IsEmpty or Table.EOF or
    (Table.FieldByName('ID').AsInteger <> ExpectedID) then
    raise Exception.CreateFmt('%s: unexpected current ID after seek.',
      [CaseName]);
end;

procedure CheckMultiBlockIndex(Table: TTable; const IndexName: string);
var
  Seen: array[1..MultiBlockRowCount] of Boolean;
  Position, ID: Integer;
  GroupKey, Suffix: string;
begin
  Table.IndexName := IndexName;
  Table.First;
  Position := 0;
  FillChar(Seen, SizeOf(Seen), 0);
  while not Table.EOF do
  begin
    Inc(Position);
    if Position > MultiBlockRowCount then
      raise Exception.CreateFmt('%s traversal returned extra rows.', [IndexName]);
    ID := Table.FieldByName('ID').AsInteger;
    if (ID < Low(Seen)) or (ID > High(Seen)) or Seen[ID] then
      raise Exception.CreateFmt('%s returned an invalid or duplicate ID %d.',
        [IndexName, ID]);
    Seen[ID] := True;
    GroupKey := Table.FieldByName('GroupKey').AsString;
    Suffix := Table.FieldByName('Suffix').AsString;
    if (GroupKey <> MultiBlockGroup(ID)) or
      (Suffix <> MultiBlockSuffix(ID)) then
      raise Exception.CreateFmt('%s returned unexpected values for ID %d.',
        [IndexName, ID]);
    Write('TRAVERSE=', IndexName, '|POSITION=', Position, '|ID=', ID,
      '|GROUP=', GroupKey, '|SUFFIX=', Suffix);
    WriteLn;
    Table.Next;
  end;
  if Position <> MultiBlockRowCount then
    raise Exception.CreateFmt(
      '%s traversal returned %d rows; expected %d.',
      [IndexName, Position, MultiBlockRowCount]);
  WriteLn('TRAVERSE_COUNT=', IndexName, '|', Position);
end;

procedure ProbeMultiBlockFixture(const FixtureDirectory: string);
var
  NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
  IndexDef: TIndexDef;
begin
  ValidateMultiBlockFixtureDirectory(FixtureDirectory);
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecondaryIndexMultiReadOnly';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.ReadOnly := True;
    Table.Open;
    Table.IndexDefs.Update;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('LIVE_RECORD_COUNT=', Table.RecordCount);
    if Table.RecordCount <> MultiBlockRowCount then
      raise Exception.CreateFmt('Expected %d live rows, got %d',
        [MultiBlockRowCount, Table.RecordCount]);

    IndexDef := Table.IndexDefs.Find('GrpC');
    if (IndexDef = nil) or
      (CompareText(IndexDef.Fields, 'GroupKey;Suffix') <> 0) or
      (ixUnique in IndexDef.Options) or
      (ixCaseInsensitive in IndexDef.Options) then
      raise Exception.Create('GrpC has an unexpected multi-block definition.');
    WriteLn('INDEX=GrpC|FIELDS=', IndexDef.Fields, '|UNIQUE=',
      Ord(ixUnique in IndexDef.Options), '|CASE_INSENSITIVE=',
      Ord(ixCaseInsensitive in IndexDef.Options));

    IndexDef := Table.IndexDefs.Find('GrpI');
    if (IndexDef = nil) or
      (CompareText(IndexDef.Fields, 'GroupKey;Suffix') <> 0) or
      (ixUnique in IndexDef.Options) or
      not (ixCaseInsensitive in IndexDef.Options) then
      raise Exception.Create('GrpI has an unexpected multi-block definition.');
    WriteLn('INDEX=GrpI|FIELDS=', IndexDef.Fields, '|UNIQUE=',
      Ord(ixUnique in IndexDef.Options), '|CASE_INSENSITIVE=',
      Ord(ixCaseInsensitive in IndexDef.Options));

    CheckMultiBlockIndex(Table, 'GrpC');
    CheckMultiBlockIndex(Table, 'GrpI');
    Table.IndexName := 'GrpC';
    ReportExpectedSeek(
      Table, 'multi-case-sensitive-prefix', ['Group00'], True, 1);
    ReportExpectedSeek(
      Table, 'multi-case-sensitive-miss', ['Missing'], False, 1);
    Table.IndexName := 'GrpI';
    ReportExpectedSeek(
      Table, 'multi-case-insensitive-prefix', ['group00'], True, 1);

    Table.Close;
    Database.Close;
    WriteLn('RESULT=MULTIBLOCK_PASS');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure ReportCapacityHeader(const FixtureDirectory, FileName: string);
var
  Stream: TFileStream;
  Header: array[0..$77] of Byte;
  FilePath: string;
  RecordSize, HeaderSize, BlockCount: Word;
begin
  FilePath := IncludeTrailingPathDelimiter(FixtureDirectory) + FileName;
  Stream := TFileStream.Create(FilePath, fmOpenRead or fmShareDenyNone);
  try
    if Stream.Size < SizeOf(Header) then
      raise Exception.CreateFmt('Capacity file is truncated: %s', [FilePath]);
    Stream.ReadBuffer(Header, SizeOf(Header));
  finally
    Stream.Free;
  end;
  RecordSize := Word(Header[0]) or (Word(Header[1]) shl 8);
  HeaderSize := Word(Header[2]) or (Word(Header[3]) shl 8);
  BlockCount := Word(Header[$0C]) or (Word(Header[$0D]) shl 8);
  Write('FILE_CAPACITY=', FileName, '|TYPE=', Header[4],
    '|RECORD_SIZE=', RecordSize, '|HEADER_SIZE=', HeaderSize,
    '|BLOCK_KB=', Header[5], '|BLOCKS=', BlockCount);
  if (Header[4] = 4) or (Header[4] = 7) then
    Write('|TREE_LEVELS=', Header[$20]);
  WriteLn;
end;

procedure ProbeCapacityFixture(const FixtureDirectory: string);
var
  FixtureName, NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;

  procedure CheckCapacityIndex(const IndexName: string);
  var
    Seen: array of Boolean;
    Position, ID: Integer;
    GroupKey, Suffix: string;
  begin
    SetLength(Seen, CapacityRowCount + 1);
    Table.IndexName := IndexName;
    Table.First;
    Position := 0;
    Write('CAPACITY_TRAVERSAL=', IndexName, '|IDS=');
    while not Table.EOF do
    begin
      ID := Table.FieldByName('ID').AsInteger;
      if (ID < 1) or (ID > CapacityRowCount) or Seen[ID] then
        raise Exception.CreateFmt(
          '%s returned an invalid or duplicate ID %d.', [IndexName, ID]);
      Seen[ID] := True;
      GroupKey := Table.FieldByName('GroupKey').AsString;
      Suffix := Table.FieldByName('Suffix').AsString;
      if (GroupKey <> CapacityGroup(ID)) or
        (Suffix <> CapacitySuffix(ID)) then
        raise Exception.CreateFmt(
          '%s returned unexpected values for ID %d.', [IndexName, ID]);
      if Position > 0 then
        Write(',');
      Write(ID);
      Inc(Position);
      Table.Next;
    end;
    WriteLn;
    if Position <> CapacityRowCount then
      raise Exception.CreateFmt(
        '%s traversal returned %d rows; expected %d.',
        [IndexName, Position, CapacityRowCount]);
    for ID := 1 to CapacityRowCount do
      if not Seen[ID] then
        raise Exception.CreateFmt(
          '%s traversal omitted ID %d.', [IndexName, ID]);
  end;
begin
  ValidateFixtureDirectory(FixtureDirectory);
  FixtureName := ExtractFileName(ExcludeTrailingPathDelimiter(
    ExpandFileName(FixtureDirectory)));
  if (Pos('AhnWin52-SecondaryIndex-Capacity-Reference-', FixtureName) <> 1) and
    (Pos('AhnWin52-SecondaryIndex-Capacity-Template-', FixtureName) <> 1) and
    (Pos('AhnWin52-SecondaryIndex-Pascal-Capacity-', FixtureName) <> 1) and
    (Pos('AhnWin52-SecondaryIndex-CSharp-Capacity-', FixtureName) <> 1) then
    raise Exception.Create(
      'Capacity probes accept only named synthetic capacity fixtures.');
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;

  ReportCapacityHeader(FixtureDirectory, 'Synthetic.DB');
  ReportCapacityHeader(FixtureDirectory, 'Synthetic.PX');
  ReportCapacityHeader(FixtureDirectory, 'Synthetic.XG0');
  ReportCapacityHeader(FixtureDirectory, 'Synthetic.YG0');
  ReportCapacityHeader(FixtureDirectory, 'Synthetic.XG1');
  ReportCapacityHeader(FixtureDirectory, 'Synthetic.YG1');

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecIdxCapacityRO';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.ReadOnly := True;
    Table.Open;
    if Table.RecordCount <> CapacityRowCount then
      raise Exception.CreateFmt('Expected %d rows, got %d.',
        [CapacityRowCount, Table.RecordCount]);
    Table.IndexDefs.Update;
    CheckCapacityIndex('GrpC');
    CheckCapacityIndex('GrpI');
    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('LIVE_RECORD_COUNT=', CapacityRowCount);
    WriteLn('RESULT=CAPACITY_PASS');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure CheckIndexTraversal(Table: TTable; const IndexName: string;
  const ExpectedIDs: array of Integer);
var
  Position, ID: Integer;
begin
  Table.IndexName := IndexName;
  Table.First;
  Position := 0;
  while not Table.EOF do
  begin
    Inc(Position);
    if Position > Length(ExpectedIDs) then
      raise Exception.CreateFmt('%s traversal returned extra rows.', [IndexName]);
    ID := Table.FieldByName('ID').AsInteger;
    if ID <> ExpectedIDs[Position - 1] then
      raise Exception.CreateFmt(
        '%s traversal position %d: expected ID=%d, got ID=%d.',
        [IndexName, Position, ExpectedIDs[Position - 1], ID]);
    Write('TRAVERSE=', IndexName, '|POSITION=', Position, '|ID=', ID,
      '|GROUP=', Table.FieldByName('GroupKey').AsString,
      '|SUFFIX=', Table.FieldByName('Suffix').AsString);
    WriteLn;
    Table.Next;
  end;
  if Position <> Length(ExpectedIDs) then
    raise Exception.CreateFmt(
      '%s traversal returned %d rows; expected %d.',
      [IndexName, Position, Length(ExpectedIDs)]);
  WriteLn('TRAVERSE_COUNT=', IndexName, '|', Position);
end;

procedure ProbePascalFixture(const FixtureDirectory: string);
var
  NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
  IndexDef: TIndexDef;
begin
  ValidateFixtureDirectory(FixtureDirectory);
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;
  WriteLn('NET_DIRECTORY=', NetDirectory);

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecondaryIndexPascalReadOnly';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.ReadOnly := True;
    Table.Open;
    Table.IndexDefs.Update;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('LIVE_RECORD_COUNT=', Table.RecordCount);
    if Table.RecordCount <> 5 then
      raise Exception.CreateFmt('Expected five live rows, got %d',
        [Table.RecordCount]);

    IndexDef := Table.IndexDefs.Find('GrpC');
    if IndexDef = nil then
      raise Exception.Create('Missing GrpC index');
    if ixCaseInsensitive in IndexDef.Options then
      raise Exception.Create('GrpC must be a case-sensitive index');
    WriteLn('INDEX=GrpC|FIELDS=', IndexDef.Fields, '|UNIQUE=',
      Ord(ixUnique in IndexDef.Options), '|CASE_INSENSITIVE=',
      Ord(ixCaseInsensitive in IndexDef.Options));

    IndexDef := Table.IndexDefs.Find('GrpI');
    if IndexDef = nil then
      raise Exception.Create('Missing GrpI index');
    if not (ixCaseInsensitive in IndexDef.Options) then
      raise Exception.Create('GrpI must be a case-insensitive index');
    WriteLn('INDEX=GrpI|FIELDS=', IndexDef.Fields, '|UNIQUE=',
      Ord(ixUnique in IndexDef.Options), '|CASE_INSENSITIVE=',
      Ord(ixCaseInsensitive in IndexDef.Options));

    CheckIndexTraversal(Table, 'GrpC', [2, 3, 1, 5, 4]);
    CheckIndexTraversal(Table, 'GrpI', [2, 3, 4, 1, 5]);

    Table.IndexName := 'GrpC';
    ReportExpectedSeek(
      Table, 'case-sensitive-uppercase-miss', ['ALPHA', 'A'], False, 2);
    ReportExpectedSeek(
      Table, 'case-sensitive-prefix-hit', ['Alpha', 'A'], True, 2);

    Table.IndexName := 'GrpI';
    ReportExpectedSeek(
      Table, 'case-insensitive-uppercase-prefix', ['ALPHA', 'A'], True, 2);
    ReportExpectedSeek(
      Table, 'case-insensitive-duplicate-repeat', ['Alpha', 'A'], True, 2);

    Table.Close;
    Database.Close;
    WriteLn('RESULT=PASS');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure DeleteSyntheticFixtureRow(const FixtureDirectory: string;
  SyntheticID: Integer);
var
  NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
begin
  ValidateDeletionFixtureDirectory(FixtureDirectory);
  if SyntheticID <> 5 then
    raise Exception.Create('This probe may delete only synthetic ID 5.');
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;
  WriteLn('NET_DIRECTORY=', NetDirectory);

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecondaryIndexPascalDelete';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.Open;
    Table.IndexName := '';
    if not Table.FindKey([SyntheticID]) or
      (Table.FieldByName('ID').AsInteger <> SyntheticID) then
      raise Exception.Create('Could not locate the explicitly selected synthetic row.');
    Table.Delete;
    Table.Close;
    Database.Close;
    WriteLn('DELETED_SYNTHETIC_ID=', SyntheticID);
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('RESULT=DELETE_PASS');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure ProbePascalDeletedFixture(const FixtureDirectory: string);
var
  NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;
  IndexDef: TIndexDef;
begin
  ValidateDeletionFixtureDirectory(FixtureDirectory);
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;
  WriteLn('NET_DIRECTORY=', NetDirectory);

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecIdxDelRO';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.ReadOnly := True;
    Table.Open;
    Table.IndexDefs.Update;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
    WriteLn('LIVE_RECORD_COUNT=', Table.RecordCount);
    if Table.RecordCount <> 4 then
      raise Exception.CreateFmt('Expected four live rows, got %d',
        [Table.RecordCount]);

    IndexDef := Table.IndexDefs.Find('GrpC');
    if IndexDef = nil then
      raise Exception.Create('Missing GrpC index after delete');
    if ixCaseInsensitive in IndexDef.Options then
      raise Exception.Create('GrpC must remain case-sensitive after delete');
    IndexDef := Table.IndexDefs.Find('GrpI');
    if IndexDef = nil then
      raise Exception.Create('Missing GrpI index after delete');
    if not (ixCaseInsensitive in IndexDef.Options) then
      raise Exception.Create('GrpI must remain case-insensitive after delete');

    CheckIndexTraversal(Table, 'GrpC', [2, 3, 1, 4]);
    CheckIndexTraversal(Table, 'GrpI', [2, 3, 4, 1]);
    Table.IndexName := 'GrpC';
    ReportExpectedSeek(
      Table, 'deleted-composite-key-case-sensitive', ['Beta', 'A'], False, 2);
    Table.IndexName := 'GrpI';
    ReportExpectedSeek(
      Table, 'deleted-composite-key-case-insensitive', ['Beta', 'A'], False, 2);
    ReportExpectedSeek(
      Table, 'remaining-case-insensitive-prefix', ['ALPHA', 'A'], True, 2);

    Table.Close;
    Database.Close;
    WriteLn('RESULT=DELETED_FIXTURE_PASS');
  finally
    Table.Free;
    Database.Free;
  end;
end;

procedure HoldReadOnlyFixture(const FixtureDirectory: string;
  HoldSeconds: Integer);
var
  NetDirectory: string;
  ReadyMarker: string;
  MarkerStream: TFileStream;
  Database: TDatabase;
  Table: TProbeTable;
begin
  ValidateFixtureDirectory(FixtureDirectory);
  if (HoldSeconds < 1) or (HoldSeconds > 30) then
    raise Exception.Create('Read-only lock probe duration must be 1..30 seconds.');
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  ReadyMarker := IncludeTrailingPathDelimiter(NetDirectory) +
    'BDEReadOnlyOpen.ready';
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecondaryIndexLockProbe';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.ReadOnly := True;
    Table.Open;
    MarkerStream := TFileStream.Create(ReadyMarker, fmCreate);
    MarkerStream.Free;
    WriteLn('LOCK_PROBE_READY');
    Sleep(HoldSeconds * 1000);
    Table.Close;
    Database.Close;
    SysUtils.DeleteFile(ReadyMarker);
    WriteLn('RESULT=LOCK_PROBE_CLOSED');
  finally
    if SysUtils.FileExists(ReadyMarker) then
      SysUtils.DeleteFile(ReadyMarker);
    Table.Free;
    Database.Free;
  end;
end;

procedure RebuildFixtureIndexes(const FixtureDirectory, OnlyIndex: string);
var
  NetDirectory: string;
  Database: TDatabase;
  Table: TProbeTable;

  procedure RebuildIndex(const IndexName, Fields: string;
    Options: TIndexOptions);
  begin
    if (OnlyIndex <> '') and not SameText(OnlyIndex, IndexName) then
      Exit;
    if Table.IndexDefs.Find(IndexName) <> nil then
      Table.DeleteIndex(IndexName);
    Table.AddIndex(IndexName, Fields, Options);
    WriteLn('REBUILT_INDEX=', IndexName);
  end;
begin
  ValidateFixtureDirectory(FixtureDirectory);
  if (OnlyIndex <> '') and
    not (SameText(OnlyIndex, 'GroupKey') or SameText(OnlyIndex, 'GrpI') or
      SameText(OnlyIndex, 'GrpS')) then
    raise Exception.CreateFmt('Unsupported synthetic index: %s', [OnlyIndex]);
  NetDirectory := CreateDirectory('AhnWin52-SecondaryIndex-Net-');
  Session.PrivateDir := FixtureDirectory;
  Session.NetFileDir := NetDirectory;
  WriteLn('NET_DIRECTORY=', NetDirectory);

  Database := TDatabase.Create(nil);
  Table := TProbeTable.Create(nil);
  try
    Database.DatabaseName := 'SecondaryIndexRebuild';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := FixtureDirectory;
    Database.Connected := True;
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'Synthetic.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.Open;
    Table.IndexDefs.Update;
    Table.IndexName := '';
    RebuildIndex('GroupKey', 'GroupKey', []);
    RebuildIndex('GrpI', 'GroupKey', [ixCaseInsensitive]);
    RebuildIndex('GrpS', 'GroupKey;Suffix', []);
    Table.Close;
    Database.Close;
    WriteLn('BDE_MODULE=', LoadedBDEModulePath);
    if OnlyIndex = '' then
    WriteLn('RESULT=REBUILD_PASS')
    else
    WriteLn('RESULT=REBUILD_INDEX_PASS|', OnlyIndex);
  finally
    Table.Free;
    Database.Free;
  end;
end;

begin
  try
    if (ParamCount = 1) and SameText(ParamStr(1), '--create') then
      CreateFixture(True)
    else if (ParamCount = 1) and SameText(ParamStr(1), '--create-empty') then
      CreateFixture(False)
    else if (ParamCount = 1) and SameText(ParamStr(1), '--create-case-options') then
      CreateCaseOptionFixture
    else if (ParamCount = 1) and SameText(ParamStr(1), '--create-reference') then
      CreateCaseOptionReferenceFixture
    else if (ParamCount = 1) and SameText(ParamStr(1), '--create-deletion-template') then
      CreateDeletionTemplate
    else if (ParamCount = 1) and
      SameText(ParamStr(1), '--create-published-primary-template') then
      CreatePublishedPrimaryTemplate
    else if (ParamCount = 1) and
      SameText(ParamStr(1), '--create-sqldb-primary-template') then
      CreateSQLDBPrimaryTemplate
    else if (ParamCount = 1) and
      SameText(ParamStr(1), '--create-published-secondary-template') then
      CreatePublishedSecondaryTemplate
    else if (ParamCount = 1) and
      SameText(ParamStr(1), '--create-multiblock-reference') then
      CreateMultiBlockReferenceFixture
    else if (ParamCount = 1) and
      SameText(ParamStr(1), '--create-multiblock-empty-template') then
      CreateMultiBlockEmptyTemplate
    else if (ParamCount = 1) and
      SameText(ParamStr(1), '--create-capacity-reference') then
      CreateCapacityFixture(False)
    else if (ParamCount = 1) and
      SameText(ParamStr(1), '--create-capacity-template') then
      CreateCapacityFixture(True)
    else if (ParamCount = 2) and SameText(ParamStr(1), '--probe') then
      ProbeFixture(ExpandFileName(ParamStr(2)))
    else if (ParamCount = 2) and
      SameText(ParamStr(1), '--probe-multiblock') then
      ProbeMultiBlockFixture(ExpandFileName(ParamStr(2)))
    else if (ParamCount = 2) and
      SameText(ParamStr(1), '--probe-capacity') then
      ProbeCapacityFixture(ExpandFileName(ParamStr(2)))
    else if (ParamCount = 2) and SameText(ParamStr(1), '--probe-primary') then
      ProbePrimary(ExpandFileName(ParamStr(2)))
    else if (ParamCount = 2) and
      SameText(ParamStr(1), '--probe-published-primary') then
      ProbePublishedPrimaryFamily(ExpandFileName(ParamStr(2)))
    else if (ParamCount = 2) and
      SameText(ParamStr(1), '--probe-published-secondary') then
      ProbePublishedSecondaryFamily(ExpandFileName(ParamStr(2)))
    else if (ParamCount = 3) and
      SameText(ParamStr(1), '--probe-sqldb-afterimage') then
      ProbeSQLDBAfterImage(ExpandFileName(ParamStr(3)), ParamStr(2))
    else if (ParamCount = 2) and SameText(ParamStr(1), '--probe-pascal') then
      ProbePascalFixture(ExpandFileName(ParamStr(2)))
    else if (ParamCount = 2) and SameText(ParamStr(1), '--probe-pascal-deleted') then
      ProbePascalDeletedFixture(ExpandFileName(ParamStr(2)))
    else if (ParamCount = 3) and SameText(ParamStr(1), '--hold-readonly') then
      HoldReadOnlyFixture(ExpandFileName(ParamStr(2)), StrToInt(ParamStr(3)))
    else if (ParamCount = 2) and SameText(ParamStr(1), '--probe-deleted-active-rows') then
      ProbePascalDeletedFixture(ExpandFileName(ParamStr(2)))
    else if (ParamCount = 3) and SameText(ParamStr(1), '--delete-synthetic-row') then
      DeleteSyntheticFixtureRow(ExpandFileName(ParamStr(2)), StrToInt(ParamStr(3)))
    else if (ParamCount = 2) and SameText(ParamStr(1), '--rebuild-indexes') then
      RebuildFixtureIndexes(ExpandFileName(ParamStr(2)), '')
    else if (ParamCount = 3) and SameText(ParamStr(1), '--rebuild-index') then
      RebuildFixtureIndexes(ExpandFileName(ParamStr(2)), ParamStr(3))
    else
      raise Exception.Create(
        'Use --create, --create-empty, --create-case-options, ' +
        '--create-deletion-template, --create-published-primary-template, ' +
        '--create-sqldb-primary-template, ' +
        '--create-published-secondary-template, ' +
        '--create-multiblock-reference, --create-multiblock-empty-template, ' +
        '--create-capacity-reference, --create-capacity-template, ' +
        '--probe-multiblock <directory>, ' +
        '--probe-capacity <directory>, ' +
        '--create-reference, ' +
        '--probe <fixture-directory> or ' +
        '--probe-primary <fixture-directory> or ' +
        '--probe-published-primary <fixture-directory> or ' +
        '--probe-published-secondary <fixture-directory> or ' +
        '--probe-sqldb-afterimage <primary|primary-cleanup|primary-recovered|secondary|classic> <fixture-directory> or ' +
        '--probe-pascal <fixture-directory> or ' +
        '--probe-pascal-deleted <fixture-directory> or ' +
        '--hold-readonly <fixture-directory> <seconds> or ' +
        '--probe-deleted-active-rows <fixture-directory> or ' +
        '--delete-synthetic-row <fixture-directory> <synthetic-id> or ' +
        '--rebuild-indexes <fixture-directory> or ' +
        '--rebuild-index <fixture-directory> <index-name>');
  except
    on E: EDBEngineError do
    begin
      WriteLn('ERROR=', E.ClassName, ': ', E.Message);
      if E.ErrorCount > 0 then
        WriteLn('DBI_ERROR_CODE=', E.Errors[0].ErrorCode,
          ' NATIVE_ERROR=', E.Errors[0].NativeError,
          ' CATEGORY=', E.Errors[0].Category,
          ' SUBCODE=', E.Errors[0].SubCode);
      Halt(1);
    end;
    on E: Exception do
    begin
      WriteLn('ERROR=', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
