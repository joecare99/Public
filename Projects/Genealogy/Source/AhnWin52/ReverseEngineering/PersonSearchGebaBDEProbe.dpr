program PersonSearchGebaBDEProbe;

{$APPTYPE CONSOLE}

uses
  SysUtils, DB, DBTables, BDE;

const
  GebaFields = 'Name;Vornamen;Gebjahr;Gebmonat;Gebtag;Taufjahr;' +
    'Taufmonat;Tauftag;Nummer';

type
  TProbeTable = class(TTable)
    function LanguageDriver: string;
    procedure CreateWithLanguageDriver(Database: TDatabase; const DriverName: string);
  end;

function TProbeTable.LanguageDriver: string;
begin
  Result := GetLanguageDriverName;
end;

procedure TProbeTable.CreateWithLanguageDriver(Database: TDatabase; const DriverName: string);
var
  Desc: CRTblDesc;
  Fields, NativeFields: array of FLDDesc;
  Primary: IDXDesc;
  Option: FLDDesc;
  Driver: array[0..7] of Char;
  I: Integer;
begin
  FillChar(Desc, SizeOf(Desc), 0);
  SetLength(Fields, FieldDefs.Count);
  SetLength(NativeFields, FieldDefs.Count);
  FillChar(Primary, SizeOf(Primary), 0);
  FillChar(Option, SizeOf(Option), 0);
  StrPCopy(Desc.szTblName, TableName);
  StrPCopy(Desc.szTblType, 'PARADOX');
  Desc.iFldCount := Length(Fields);
  for I := 0 to High(Fields) do
    with FieldDefs[I] do
      EncodeFieldDesc(Fields[I], Name, DataType, Size, Precision);
  Check(DbiTranslateRecordStructure(nil, Desc.iFldCount, @Fields[0],
    Desc.szTblType, nil, @NativeFields[0], False));
  Desc.pfldDesc := @NativeFields[0];
  Primary.bPrimary := True;
  Primary.bUnique := True;
  Primary.iFldsInKey := 1;
  Primary.aiKeyFld[0] := 1;
  Desc.iIdxCount := 1;
  Desc.pidxDesc := @Primary;
  StrPCopy(Option.szName, 'LANGDRIVER');
  FillChar(Driver, SizeOf(Driver), 0);
  StrPLCopy(Driver, DriverName, High(Driver));
  Option.iLen := SizeOf(Driver);
  Desc.iOptParams := 1;
  Desc.pfldOptParams := @Option;
  Desc.pOptData := @Driver;
  Check(DbiCreateTable(Database.Handle, False, Desc));
end;

procedure CreatePartnerships(Database: TDatabase);
var
  Table: TProbeTable;

  procedure AddLink(ID, Owner, Partner: Integer; const Kind, Year, Place: string);
  begin
    Table.Append;
    Table.FieldByName('Numr').AsInteger := ID;
    Table.FieldByName('Nummer').AsInteger := Owner;
    Table.FieldByName('Epnum').AsInteger := Partner;
    Table.FieldByName('Verbind').AsString := Kind;
    Table.FieldByName('Hjahr').AsString := Year;
    Table.FieldByName('Hort').AsString := Place;
    Table.Post;
  end;

begin
  Table := TProbeTable.Create(nil);
  try
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'MRG.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('Numr', ftInteger, 0, True);
    Table.FieldDefs.Add('Nummer', ftInteger, 0, False);
    Table.FieldDefs.Add('Epnum', ftInteger, 0, False);
    Table.FieldDefs.Add('Verbind', ftString, 24, False);
    Table.FieldDefs.Add('Hjahr', ftString, 4, False);
    Table.FieldDefs.Add('Hmonat', ftString, 2, False);
    Table.FieldDefs.Add('Htag', ftString, 2, False);
    Table.FieldDefs.Add('Hort', ftString, 40, False);
    Table.CreateWithLanguageDriver(Database, 'intl');
    Table.Open;
    if not SameText(Table.LanguageDriver, 'intl') then
      raise Exception.Create('BDE did not create an intl relationship table.');
    AddLink(1, 50, 15, 'Eheschliessung', '1930', 'K' + #246 + 'ln');
    AddLink(2, 15, 50, 'Eheschliessung', '1930', 'K' + #246 + 'ln');
    AddLink(3, 50, 15, 'andere Beziehung', '1935', '');
    AddLink(4, 15, 50, 'andere Beziehung', '1935', '');
    AddLink(5, 50, 999, 'andere Beziehung', '', 'Test ' + #162);
  finally
    Table.Free;
  end;
end;

procedure AddPerson(Table: TTable; Number: Integer;
  const Surname, GivenName, Year: string);
begin
  Table.Append;
  Table.FieldByName('Nummer').AsInteger := Number;
  Table.FieldByName('Name').AsString := Surname;
  Table.FieldByName('Vornamen').AsString := GivenName;
  Table.FieldByName('Gebjahr').AsString := Year;
  if Number = 50 then
  begin
    Table.FieldByName('Vater').AsInteger := 51;
    Table.FieldByName('Mutter').AsInteger := 999;
    Table.FieldByName('Gebort').AsString := 'K' + #246 + 'ln';
    Table.FieldByName('Taufort').AsString := 'D' + #252 + 'sseldorf';
    Table.FieldByName('Beruf').AsString := 'B' + #228 + 'cker';
    Table.FieldByName('Lebensort').AsString := 'K' + #246 + 'ln';
    Table.FieldByName('Stjahr').AsString := '1985';
    Table.FieldByName('Stmonat').AsString := '07';
    Table.FieldByName('Sttag').AsString := '12';
    Table.FieldByName('Stort').AsString := 'Bonn';
    Table.FieldByName('Begort').AsString := 'Br' + #252 + 'hl';
  end;
  if Number = 51 then
  begin
    Table.FieldByName('Vater').AsInteger := 0;
    Table.FieldByName('Mutter').AsInteger := 51;
  end;
  if Number = 52 then
    Table.FieldByName('Vater').AsInteger := 51;
  if Number = 53 then
    Table.FieldByName('Mutter').AsInteger := 999;
  Table.Post;
end;

function CurrentNumber(Table: TTable): Integer;
begin
  if Table.IsEmpty or Table.Eof then
    Result := 0
  else
    Result := Table.FieldByName('Nummer').AsInteger;
end;

procedure ProbeName(Table: TTable; const Scenario: string;
  const Keys: array of const);
var
  Found: Boolean;
begin
  Table.First;
  Found := Table.FindKey(Keys);
  WriteLn(Scenario, ' FindKey=', Ord(Found), ' Number=', CurrentNumber(Table),
    ' BOF=', Ord(Table.Bof), ' EOF=', Ord(Table.Eof));
  Table.First;
  Table.FindNearest(Keys);
  WriteLn(Scenario, ' FindNearest Number=', CurrentNumber(Table),
    ' BOF=', Ord(Table.Bof), ' EOF=', Ord(Table.Eof));
end;

procedure ProbeRange(Table: TTable; const Scenario, Surname, GivenName: string);
begin
  Table.SetRange([Surname, GivenName], [Surname, GivenName]);
  try
    Table.First;
    Write(Scenario, ' Range=');
    while not Table.Eof do
    begin
      Write(' ', CurrentNumber(Table));
      Table.Next;
    end;
    WriteLn;
  finally
    Table.CancelRange;
  end;
end;

procedure Run;
var
  Directory: string;
  Database: TDatabase;
  Table: TProbeTable;
  UseIntl850: Boolean;
begin
  UseIntl850 := (ParamCount = 2) and (ParamStr(2) = '--intl850');
  if (ParamCount <> 1) and not UseIntl850 then
    raise Exception.Create('Usage: PersonSearchGebaBDEProbe <new-directory> [--intl850]');
  Directory := ExpandFileName(ParamStr(1));
  if DirectoryExists(Directory) or FileExists(Directory) then
    raise Exception.Create('The synthetic fixture directory must not exist.');
  if not CreateDir(Directory) then
    raise Exception.Create('Cannot create synthetic fixture directory.');

  Session.PrivateDir := Directory;
  Session.NetFileDir := Directory;
  Database := TDatabase.Create(nil);
  try
    Database.DatabaseName := 'AhnWin52SyntheticGeba';
    Database.DriverName := 'STANDARD';
    Database.LoginPrompt := False;
    Database.Params.Values['PATH'] := Directory;
    Database.Connected := True;
    Table := TProbeTable.Create(nil);
    try
      Table.DatabaseName := Database.DatabaseName;
      Table.TableName := 'AWD.DB';
      Table.TableType := ttParadox;
      Table.Exclusive := True;
      Table.FieldDefs.Add('Nummer', ftInteger, 0, True);
      Table.FieldDefs.Add('Name', ftString, 40, False);
      Table.FieldDefs.Add('Vornamen', ftString, 40, False);
      Table.FieldDefs.Add('Gebjahr', ftString, 4, False);
      Table.FieldDefs.Add('Gebmonat', ftString, 2, False);
      Table.FieldDefs.Add('Gebtag', ftString, 2, False);
      Table.FieldDefs.Add('Taufjahr', ftString, 4, False);
      Table.FieldDefs.Add('Taufmonat', ftString, 2, False);
      Table.FieldDefs.Add('Tauftag', ftString, 2, False);
      Table.IndexDefs.Add('', 'Nummer', [ixPrimary, ixUnique]);
      if UseIntl850 then
      begin
        Table.FieldDefs.Add('Vater', ftInteger, 0, False);
        Table.FieldDefs.Add('Mutter', ftInteger, 0, False);
        Table.FieldDefs.Add('Gebort', ftString, 40, False);
        Table.FieldDefs.Add('Taufort', ftString, 40, False);
        Table.FieldDefs.Add('Beruf', ftString, 70, False);
        Table.FieldDefs.Add('Lebensort', ftString, 80, False);
        Table.FieldDefs.Add('Stjahr', ftString, 4, False);
        Table.FieldDefs.Add('Stmonat', ftString, 2, False);
        Table.FieldDefs.Add('Sttag', ftString, 2, False);
        Table.FieldDefs.Add('Stort', ftString, 40, False);
        Table.FieldDefs.Add('Begjahr', ftString, 4, False);
        Table.FieldDefs.Add('Begmonat', ftString, 2, False);
        Table.FieldDefs.Add('Begtag', ftString, 2, False);
        Table.FieldDefs.Add('Begort', ftString, 40, False);
        Table.CreateWithLanguageDriver(Database, 'intl850');
      end
      else
        Table.CreateTable;
      Table.Open;
      if UseIntl850 and not SameText(Table.LanguageDriver, 'intl850') then
        raise Exception.Create('BDE did not create an intl850 table.');
      AddPerson(Table, 10, 'Alpha', 'Anna', '1980');
      AddPerson(Table, 20, 'Muster', 'Anna', '1950');
      AddPerson(Table, 30, 'Muster', 'Anna', '1900');
      AddPerson(Table, 15, 'Muster', 'Berta', '1940');
      AddPerson(Table, 40, 'Zeta', 'Clara', '1930');
      if UseIntl850 then
      begin
        AddPerson(Table, 50, 'M' + #252 + 'ller', #196 + 'nne', '1910');
        AddPerson(Table, 51, 'M' + #220 + 'LLER', #228 + 'NNE', '1900');
        AddPerson(Table, 52, 'Muller', 'Anne', '1920');
        AddPerson(Table, 53, 'Mueller', 'Anne', '1930');
        AddPerson(Table, 54, 'M' + #252 + 'ller', 'Anne', '1940');
        AddPerson(Table, 55, 'Stra' + #223 + 'e', 'Eva', '1970');
        AddPerson(Table, 56, 'Strasse', 'Eva', '1960');
        AddPerson(Table, 57, #214 + 'zil', 'Ren' + #233, '1920');
        AddPerson(Table, 58, #246 + 'zil', 'REN' + #201, '1910');
        AddPerson(Table, 59, 'Ozil', 'Rene', '1900');
      end;
      Table.AddIndex('geba', GebaFields, [ixCaseInsensitive]);
      Table.IndexName := 'geba';
      Table.First;
      WriteLn('LANGUAGE_DRIVER=', Table.LanguageDriver);
      Write('INDEX_ORDER=');
      while not Table.Eof do
      begin
        Write(' ', CurrentNumber(Table));
        Table.Next;
      end;
      WriteLn;
      ProbeName(Table, 'single', ['Alpha', 'Anna']);
      ProbeName(Table, 'duplicate', ['Muster', 'Anna']);
      ProbeName(Table, 'surname-only-one-key', ['Muster']);
      ProbeName(Table, 'surname-with-empty-second-key', ['Muster', '']);
      ProbeName(Table, 'absent-surname', ['Niemals', 'Anna']);
      ProbeName(Table, 'absent-given-name', ['Muster', 'Clara']);
      ProbeName(Table, 'case-variant', ['muster', 'anna']);
      if UseIntl850 then
      begin
        ProbeName(Table, 'umlaut-case', ['m' + #252 + 'ller', #196 + 'NNE']);
        ProbeName(Table, 'umlaut-no-accent-in-given-name', ['M' + #252 + 'ller', 'Anne']);
        ProbeName(Table, 'plain-muller', ['Muller', 'Anne']);
        ProbeName(Table, 'transliterated-mueller', ['Mueller', 'Anne']);
        ProbeName(Table, 'sharp-s', ['Stra' + #223 + 'e', 'Eva']);
        ProbeName(Table, 'double-s', ['Strasse', 'Eva']);
        ProbeName(Table, 'accented-e', [#246 + 'zil', 'Ren' + #233]);
        ProbeName(Table, 'plain-e', ['Ozil', 'Rene']);
        ProbeRange(Table, 'umlaut-case', 'm' + #252 + 'ller', #196 + 'NNE');
        ProbeRange(Table, 'accented-e', #246 + 'zil', 'Ren' + #233);
      end;
    finally
      Table.Free;
    end;
    if UseIntl850 then CreatePartnerships(Database);
  finally
    Database.Free;
  end;
end;

begin
  try
    Run;
  except
    on E: Exception do
    begin
      WriteLn(ErrOutput, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
