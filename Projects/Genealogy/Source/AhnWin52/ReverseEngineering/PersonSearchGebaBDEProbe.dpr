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
  Driver: array[0..31] of Char;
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

procedure CreatePartnerships(Database: TDatabase; IncludeSortProbe: Boolean);
var
  Table: TProbeTable;

  procedure AddLink(ID, Owner, Partner: Integer; const Kind, Year, Month,
    Day, Place, SortYear, SortMonth: string);
  begin
    Table.Append;
    Table.FieldByName('Numr').AsInteger := ID;
    Table.FieldByName('Nummer').AsInteger := Owner;
    Table.FieldByName('Epnum').AsInteger := Partner;
    Table.FieldByName('Verbind').AsString := Kind;
    Table.FieldByName('Hjahr').AsString := Year;
    Table.FieldByName('Hmonat').AsString := Month;
    Table.FieldByName('Htag').AsString := Day;
    Table.FieldByName('Hort').AsString := Place;
    Table.FieldByName('Indj').AsString := SortYear;
    Table.FieldByName('Indm').AsString := SortMonth;
    if ID = 1 then
    begin
      Table.FieldByName('Trauz').AsString := 'Kirche';
      Table.FieldByName('Satag').AsString := '02';
      Table.FieldByName('Samonat').AsString := '07';
      Table.FieldByName('Sajahr').AsString := '1931';
      Table.FieldByName('Saort').AsString := 'Bonn';
      Table.FieldByName('Satrauz').AsString := 'Standesamt';
      Table.FieldByName('Schtag').AsString := '03';
      Table.FieldByName('Schmonat').AsString := '08';
      Table.FieldByName('Schjahr').AsString := '1940';
      Table.FieldByName('Schort').AsString := 'Aachen';
      Table.FieldByName('Hqu').AsString := 'Kirchenbuch K' + #246 + 'ln';
      Table.FieldByName('Saqu').AsString := 'Standesamt Bonn';
      Table.FieldByName('Schqu').AsString := 'Trennungsakte Aachen';
    end;
    if ID = 9 then
    begin
      Table.FieldByName('Hqu').AsString := 'Einmalige Quelle';
    end;
    if ID = 7 then
    begin
      Table.FieldByName('Trauz').AsString := 'Kirche';
      Table.FieldByName('Satag').AsString := '02';
      Table.FieldByName('Samonat').AsString := '07';
      Table.FieldByName('Sajahr').AsString := '1931';
      Table.FieldByName('Saort').AsString := 'Bonn';
      Table.FieldByName('Satrauz').AsString := 'Standesamt';
      Table.FieldByName('Schtag').AsString := '03';
      Table.FieldByName('Schmonat').AsString := '08';
      Table.FieldByName('Schjahr').AsString := '1940';
      Table.FieldByName('Schort').AsString := 'Aachen';
    end;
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
    Table.FieldDefs.Add('Htag', ftString, 2, False);
    Table.FieldDefs.Add('Hmonat', ftString, 2, False);
    Table.FieldDefs.Add('Hjahr', ftString, 4, False);
    Table.FieldDefs.Add('Hort', ftString, 40, False);
    Table.FieldDefs.Add('Trauz', ftString, 120, False);
    Table.FieldDefs.Add('Satag', ftString, 2, False);
    Table.FieldDefs.Add('Samonat', ftString, 2, False);
    Table.FieldDefs.Add('Sajahr', ftString, 4, False);
    Table.FieldDefs.Add('Saort', ftString, 40, False);
    Table.FieldDefs.Add('Satrauz', ftString, 120, False);
    Table.FieldDefs.Add('Verbind', ftString, 20, False);
    Table.FieldDefs.Add('Schtag', ftString, 2, False);
    Table.FieldDefs.Add('Schmonat', ftString, 2, False);
    Table.FieldDefs.Add('Schjahr', ftString, 4, False);
    Table.FieldDefs.Add('Schort', ftString, 40, False);
    Table.FieldDefs.Add('Hqu', ftString, 150, False);
    Table.FieldDefs.Add('Saqu', ftString, 150, False);
    Table.FieldDefs.Add('Schqu', ftString, 150, False);
    Table.FieldDefs.Add('Indj', ftString, 4, False);
    Table.FieldDefs.Add('Indm', ftString, 2, False);
    Table.CreateWithLanguageDriver(Database, 'intl');
    Table.Open;
    if not SameText(Table.LanguageDriver, 'intl') then
      raise Exception.Create('BDE did not create an intl relationship table.');
    Table.AddIndex('num', 'Nummer;Indj;Indm', [ixCaseInsensitive]);
    Table.IndexName := 'num';
    AddLink(1, 50, 15, 'Eheschliessung', '1930', '06', '01', 'K' + #246 + 'ln', '1930', '01');
    AddLink(2, 15, 50, 'Eheschliessung', '1930', '06', '01', 'K' + #246 + 'ln', '1930', '01');
    AddLink(3, 50, 15, 'andere Beziehung', '', '', '', '', '1935', '01');
    AddLink(4, 15, 50, 'andere Beziehung', '', '', '', '', '1935', '01');
    AddLink(5, 50, 999, 'andere Beziehung', '', '', '', 'Test ' + #162, '1932', '02');
    AddLink(6, 50, 18, 'Eheschliessung', '1932', '05', '04', '', '1930', '01');
    AddLink(7, 20, 50, 'Eheschliessung', '1930', '06', '01', 'K' + #246 + 'ln', '1930', '01');
    // Duplicate reverse row: owner 50 must report the ambiguity, not pick one.
    AddLink(8, 15, 50, 'Eheschliessung', '1930', '06', '01', 'K' + #246 + 'ln', '1930', '01');
    // A separate event on the same pair must remain a distinct single match.
    AddLink(9, 50, 15, 'andere Beziehung', '', '', '', 'Test ' + #162, '1936', '02');
    AddLink(10, 15, 50, 'andere Beziehung', '', '', '', 'Test ' + #162, '1936', '02');
    if IncludeSortProbe then
    begin
      // Deliberately non-date sort keys probe BDE collation; these are not dates.
      AddLink(11, 50, 999, 'SortProbe', '', '', '', '', '19' + #129 + '0', '01');
      AddLink(12, 50, 999, 'SortProbe', '', '', '', '', '19a0', '01');
      AddLink(13, 50, 999, 'SortProbe', '', '', '', '', '19z0', '01');
      AddLink(14, 50, 999, 'SortProbe', '', '', '', '', '1937', '0' + #129);
      AddLink(15, 50, 999, 'SortProbe', '', '', '', '', '1937', '0z');
    end;
    Table.IndexName := 'num';
    if not Table.FindKey([50]) then
      raise Exception.Create('BDE num index did not find owner 50.');
    Write('MRG_NUM_ORDER_50=');
    while not Table.Eof and (Table.FieldByName('Nummer').AsInteger = 50) do
    begin
      Write(' ', Table.FieldByName('Numr').AsInteger);
      Table.Next;
    end;
    WriteLn;
    if not Table.FindKey([50]) then
      raise Exception.Create('BDE num index did not find owner 50 for sort values.');
    Write('MRG_SORT_VALUES_50=');
    while not Table.Eof and (Table.FieldByName('Nummer').AsInteger = 50) do
    begin
      Write(' ', Table.FieldByName('Numr').AsInteger, ':',
        Table.FieldByName('Indj').AsString, '/',
        Table.FieldByName('Indm').AsString);
      Table.Next;
    end;
    WriteLn;
    if not Table.FindKey([15]) then
      raise Exception.Create('BDE num index did not find owner 15.');
    Write('MRG_NUM_ORDER_15=');
    while not Table.Eof and (Table.FieldByName('Nummer').AsInteger = 15) do
    begin
      Write(' ', Table.FieldByName('Numr').AsInteger);
      Table.Next;
    end;
    WriteLn;
  finally
    Table.Free;
  end;
end;

procedure CreateSources(Database: TDatabase);
var
  Table: TProbeTable;

  procedure AddSource(ID: Integer; const Title, Abbreviation: string);
  begin
    Table.Append;
    Table.FieldByName('N').AsInteger := ID;
    Table.FieldByName('Titel').AsString := Title;
    Table.FieldByName('Abk').AsString := Abbreviation;
    Table.FieldByName('Ereig').AsString := 'Kirchenbuch';
    Table.FieldByName('Von').AsString := '1800';
    Table.FieldByName('Bis').AsString := '1900';
    Table.FieldByName('Standort').AsString := 'Bonn';
    Table.FieldByName('Rep').AsString := 'Testbestand';
    Table.FieldByName('Bestand').AsString := 'A 1';
    Table.FieldByName('Med').AsString := 'Papier';
    Table.Post;
  end;

  procedure ProbeTitle(const LabelText, Title: string);
  var
    Found: Boolean;
    FirstNumber: Integer;
  begin
    Table.IndexName := 'tit';
    Found := Table.FindKey([Title]);
    if not Found then
    begin
      WriteLn(LabelText, '_FINDKEY=0');
      Exit;
    end;
    FirstNumber := Table.FieldByName('N').AsInteger;
    Write(LabelText, '_FINDKEY=1 FIRST=', FirstNumber, ' IDS=');
    Table.IndexName := '';
    Table.First;
    while not Table.Eof do
    begin
      if SameText(Table.FieldByName('Titel').AsString, Title) then
        Write(' ', Table.FieldByName('N').AsInteger);
      Table.Next;
    end;
    WriteLn;
    Table.IndexName := 'tit';
    if not Table.FindKey([Title]) or
       (Table.FieldByName('N').AsInteger <> FirstNumber) then
      raise Exception.CreateFmt('%s FindKey did not return the first tit-index row',
        [LabelText]);
  end;

begin
  Table := TProbeTable.Create(nil);
  try
    Table.DatabaseName := Database.DatabaseName;
    Table.TableName := 'sour2.DB';
    Table.TableType := ttParadox;
    Table.Exclusive := True;
    Table.FieldDefs.Add('N', ftInteger, 0, True);
    Table.FieldDefs.Add('Titel', ftString, 80, False);
    Table.FieldDefs.Add('Abk', ftString, 80, False);
    Table.FieldDefs.Add('Ereig', ftString, 40, False);
    Table.FieldDefs.Add('Von', ftString, 10, False);
    Table.FieldDefs.Add('Bis', ftString, 10, False);
    Table.FieldDefs.Add('Standort', ftString, 40, False);
    Table.FieldDefs.Add('Publ', ftMemo, 10, False);
    Table.FieldDefs.Add('Rep', ftString, 60, False);
    Table.FieldDefs.Add('Bem', ftMemo, 10, False);
    Table.FieldDefs.Add('Bestand', ftString, 40, False);
    Table.FieldDefs.Add('Med', ftString, 20, False);
    Table.CreateWithLanguageDriver(Database, 'ANSIINTL');
    Table.Open;
    if not SameText(Table.LanguageDriver, 'ANSIINTL') then
      raise Exception.CreateFmt('Unexpected sour2 language driver: %s',
        [Table.LanguageDriver]);
    WriteLn('SOUR2_LANGUAGE_DRIVER=', Table.LanguageDriver);
    Table.AddIndex('tit', 'Titel', [ixCaseInsensitive]);
    AddSource(1, 'Kirchenbuch K' + #246 + 'ln', 'KBK');
    AddSource(2, 'Doppelt', 'D1');
    AddSource(3, 'Doppelt', 'D2');
    AddSource(4, 'doppelt', 'D3');
    AddSource(5, 'Oertliche Sammlung', 'OS');
    AddSource(6, #214 + 'rtliche Sammlung', 'OES');
    AddSource(7, 'a', 'LOW');
    AddSource(8, 'A', 'UP');
    AddSource(9, 'a ', 'SPACE');
    AddSource(10, 'a' + #223, 'SHARP-S');
    AddSource(11, 'a' + #230, 'LIGATURE');
    AddSource(12, 'a' + #188, 'FRACTION');
    AddSource(13, 'e', 'E');
    AddSource(14, 'e' + #233, 'E-ACUTE');
    AddSource(15, 'oe', 'OE');
    AddSource(16, #248, 'O-STROKE');
    AddSource(17, 'Kirchenbuch K' + #246 + 'ln', 'KBK2');
    AddSource(18, 'Einmalige Quelle', 'EQ');
    Table.IndexName := 'tit';
    if not Table.FindKey(['DOPPELT']) or
       (Table.FieldByName('N').AsInteger <> 2) then
      raise Exception.Create('BDE sour2 tit index did not position at first duplicate.');
    if not Table.FindKey(['Kirchenbuch K' + #246 + 'ln']) or
       (Table.FieldByName('N').AsInteger <> 1) then
      raise Exception.Create('BDE sour2 tit index did not position at accented duplicate.');
    Table.First;
    Write('SOUR2_TIT_ORDER=');
    while not Table.Eof do
    begin
      Write(' ', Table.FieldByName('N').AsInteger, ':',
        Table.FieldByName('Titel').AsString);
      Table.Next;
    end;
    WriteLn;
    ProbeTitle('SOUR2_EXACT_DUPLICATE', 'Doppelt');
    ProbeTitle('SOUR2_CASE_VARIANT', 'DOPPELT');
    ProbeTitle('SOUR2_TRAILING_SPACE', 'a ');
    ProbeTitle('SOUR2_ACCENTED', #214 + 'rtliche Sammlung');
    ProbeTitle('SOUR2_PLAIN', 'Oertliche Sammlung');
    ProbeTitle('SOUR2_UNIQUE', 'Kirchenbuch K' + #246 + 'ln');
    ProbeTitle('SOUR2_LOWERCASE', 'a');
    ProbeTitle('SOUR2_SHARP_S', 'a' + #223);
    ProbeTitle('SOUR2_LIGATURE', 'a' + #230);
    ProbeTitle('SOUR2_FRACTION', 'a' + #188);
    ProbeTitle('SOUR2_E_ACUTE', 'e' + #233);
    ProbeTitle('SOUR2_OE', 'oe');
    ProbeTitle('SOUR2_O_STROKE', #248);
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
  UseIntl850, IncludeSortProbe: Boolean;
begin
  UseIntl850 := (ParamCount >= 2) and (ParamStr(2) = '--intl850');
  IncludeSortProbe := UseIntl850 and (ParamCount = 3) and
    (ParamStr(3) = '--sort-probe');
  if not (((ParamCount = 1) and not UseIntl850) or
     ((ParamCount = 2) and UseIntl850) or
     IncludeSortProbe) then
    raise Exception.Create(
      'Usage: PersonSearchGebaBDEProbe <new-directory> [--intl850 [--sort-probe]]');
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
    if UseIntl850 then
    begin
      CreatePartnerships(Database, IncludeSortProbe);
      CreateSources(Database);
    end;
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
