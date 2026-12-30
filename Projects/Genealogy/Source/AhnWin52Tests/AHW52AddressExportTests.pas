unit AHW52AddressExportTests;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52AddressExport = class(TTestCase)
  published
    procedure TestAdressenExportZeile;
    procedure TestConfiguredTenantAdressenExport;
    procedure TestMainWindowAddressExportMenuAndAction;
  end;

implementation

uses
  Classes, SysUtils, Forms, Menus, Controls, Dialogs,
  AHNAdressenVertrag, AHNAdressenExport, AHNZeichenHelfer,
  GenealogyDataModuleAccess, AHNDatenmodul, DBParadoxRecordEncoder,
  DBParadoxTableFileBuilder, AHNHauptfenster, PrivacyModeState;

type
  TSyntheticRow = array of string;
  TSyntheticRows = array of TSyntheticRow;

  TAdressenProgressProbe = class
  public
    Werte: string;
    procedure Fortschritt(ASatz: Integer);
  end;

const
  PersonFieldNames: array[0..43] of string = (
    'Nummer', 'Vater', 'Mutter', 'Name', 'Vornamen', 'Rufname',
    'Geschlecht', 'Religion', 'Beruf', 'Gebtag', 'Gebmonat', 'Gebjahr',
    'Gebort', 'Tauftag', 'Taufmonat', 'Taufjahr', 'Taufort', 'Taufpat',
    'Lebensort', 'Sttag', 'Stmonat', 'Stjahr', 'Stort', 'Todesurs',
    'Begtag', 'Begmonat', 'Begjahr', 'Begort', 'Quelle', 'Quelleg',
    'Quellet', 'Quelles', 'Quelleb', 'Lebt', 'Namex', 'IDNR', 'Kistat',
    'Hausname', 'Adr1', 'Adr2', 'PLZ', 'Ort', 'Adrzus', 'Alter');
  PersonFieldWidths: array[0..43] of Byte = (
    4, 4, 4, 15, 15, 20, 1, 2, 20, 2, 2, 4, 20, 2, 2, 4, 20, 20, 20,
    2, 2, 4, 20, 20, 2, 2, 4, 20, 20, 20, 20, 20, 20, 1, 20, 10, 2, 20,
    30, 30, 10, 30, 30, 10);
  MarriageFieldNames: array[0..22] of string = (
    'Numr', 'Nummer', 'Epnum', 'Htag', 'Hmonat', 'Hjahr', 'Hort', 'Trauz',
    'Satag', 'Samonat', 'Sajahr', 'Saort', 'Satrauz', 'Verbind', 'Schtag',
    'Schmonat', 'Schjahr', 'Schort', 'Hqu', 'Saqu', 'Schqu', 'Indj', 'Indm');
  MarriageFieldWidths: array[0..22] of Byte = (
    4, 4, 4, 2, 2, 4, 40, 120, 2, 2, 4, 40, 120, 20, 2, 2, 4, 40,
    150, 150, 150, 4, 2);
  PlaceFieldNames: array[0..12] of string =
    ('Ort', 'PLZ', 'Land', 'RegBez', 'Gov', 'Bland', 'Gde', 'Pfr', 'Lkr',
     'Abk', 'Lg', 'Bg', 'Maid');
  PlaceFieldWidths: array[0..12] of Byte =
    (40, 10, 50, 50, 30, 50, 50, 50, 50, 30, 30, 30, 10);

procedure TAdressenProgressProbe.Fortschritt(ASatz: Integer);
begin
  if Werte <> '' then Werte := Werte + ';';
  Werte := Werte + IntToStr(ASatz);
end;

procedure WriteSyntheticTable(const AFileName, ATableName: string;
  const AFieldNames: array of string; const AFieldTypes: array of Byte;
  const AFieldWidths: array of Byte; APrimaryIndex: Integer;
  const ARows: TSyntheticRows);
var
  Template, IndexTemplate: TBytes;
  Fields: TDBParadoxRecordFields;
  Rows: TDBParadoxTableRows;
  Built: TDBParadoxBuiltFiles;
  Stream: TFileStream;
  I, J, RecordSize: SizeInt;
  TableNameOffset, FieldNamesOffset: SizeInt;
begin
  Template := nil;
  IndexTemplate := nil;
  Fields := nil;
  Rows := nil;
  RecordSize := 0;
  for I := 0 to High(AFieldNames) do
    Inc(RecordSize, AFieldWidths[I]);
  SetLength(Template, $800);
  FillChar(Template[0], Length(Template), 0);
  Template[0] := Byte(RecordSize);
  Template[1] := Byte(RecordSize shr 8);
  Template[3] := 8;
  Template[5] := 2;
  Template[$21] := Length(AFieldNames);
  Template[$23] := 1;
  Template[$39] := $0C;
  TableNameOffset := $78 + Length(AFieldNames) * 2 + 4 +
    Length(AFieldNames) * 4;
  Move(ATableName[1], Template[TableNameOffset], Length(ATableName));
  FieldNamesOffset := TableNameOffset + 261;
  for I := 0 to High(AFieldNames) do
  begin
    Template[$78 + I * 2] := AFieldTypes[I];
    Template[$79 + I * 2] := AFieldWidths[I];
    Move(AFieldNames[I][1], Template[FieldNamesOffset],
      Length(AFieldNames[I]));
    Inc(FieldNamesOffset, Length(AFieldNames[I]) + 1);
  end;
  Inc(FieldNamesOffset, Length(AFieldNames) * SizeOf(Word));
  Move('intl850', Template[FieldNamesOffset], Length('intl850'));

  SetLength(IndexTemplate, $800);
  FillChar(IndexTemplate[0], Length(IndexTemplate), 0);
  IndexTemplate[0] := Byte(AFieldWidths[APrimaryIndex] + 6);
  IndexTemplate[1] := Byte((AFieldWidths[APrimaryIndex] + 6) shr 8);
  IndexTemplate[3] := 8;
  IndexTemplate[4] := 1;
  IndexTemplate[5] := 2;
  IndexTemplate[$21] := 1;
  IndexTemplate[$58] := AFieldTypes[APrimaryIndex];
  IndexTemplate[$59] := AFieldWidths[APrimaryIndex];

  SetLength(Fields, Length(AFieldNames));
  for I := 0 to High(AFieldNames) do
  begin
    Fields[I].Name := AFieldNames[I];
    Fields[I].TypeCode := AFieldTypes[I];
    Fields[I].Length := AFieldWidths[I];
  end;
  SetLength(Rows, Length(ARows));
  for I := 0 to High(ARows) do
  begin
    SetLength(Rows[I], Length(AFieldNames));
    for J := 0 to High(AFieldNames) do
      if J < Length(ARows[I]) then
        Rows[I][J] := UTF8Decode(ARows[I][J])
      else
        Rows[I][J] := '';
  end;
  Built := BuildDBParadoxTableFiles(Template, IndexTemplate, Fields,
    APrimaryIndex, Rows);

  Stream := TFileStream.Create(AFileName, fmCreate);
  try
    Stream.WriteBuffer(Built.DatabaseFile[0], Length(Built.DatabaseFile));
  finally
    Stream.Free;
  end;
  Stream := TFileStream.Create(ChangeFileExt(AFileName, '.PX'), fmCreate);
  try
    Stream.WriteBuffer(Built.PrimaryIndexFile[0],
      Length(Built.PrimaryIndexFile));
  finally
    Stream.Free;
  end;
end;

function MakePerson(ANummer: Integer; const AName, AVorname, AGender,
  ALebt, AAdr1, AAdr2, APLZ, AOrt, AAdrzus, AGebjahr, ATaufjahr: string):
  TSyntheticRow;
begin
  Result := nil;
  SetLength(Result, 44);
  Result[0] := IntToStr(ANummer);
  Result[1] := '0';
  Result[2] := '0';
  Result[3] := AName;
  Result[4] := AVorname;
  Result[5] := AVorname;
  Result[6] := AGender;
  Result[7] := 'rk';
  Result[11] := AGebjahr;
  Result[12] := 'Bonn';
  Result[15] := ATaufjahr;
  Result[18] := 'Bonn';
  Result[33] := ALebt;
  Result[34] := AName;
  Result[35] := '';
  Result[36] := 'rk';
  Result[37] := 'Hof';
  Result[38] := AAdr1;
  Result[39] := AAdr2;
  Result[40] := APLZ;
  Result[41] := AOrt;
  Result[42] := AAdrzus;
  Result[43] := '30';
end;

procedure CreateSyntheticTenant(const ATenant: string);
var
  PersonTypes: array[0..43] of Byte;
  MarriageTypes: array[0..22] of Byte;
  PlaceTypes: array[0..12] of Byte;
  PersonRows, MarriageRows, PlaceRows: TSyntheticRows;
  Row: TSyntheticRow;
  I: Integer;
begin
  if not ForceDirectories(ATenant) then
    raise Exception.Create('Could not create synthetic address tenant.');
  for I := 0 to High(PersonTypes) do PersonTypes[I] := $01;
  PersonTypes[0] := $04;
  PersonTypes[1] := $04;
  PersonTypes[2] := $04;
  for I := 0 to High(MarriageTypes) do MarriageTypes[I] := $01;
  MarriageTypes[0] := $16;
  MarriageTypes[1] := $04;
  MarriageTypes[2] := $04;
  for I := 0 to High(PlaceTypes) do PlaceTypes[I] := $01;

  PersonRows := nil;
  SetLength(PersonRows, 6);
  PersonRows[0] := MakePerson(10, 'Test', 'Max', 'M', 'j', 'Weg 1', '', '',
    'Bonn', '', '1900', '1900');
  PersonRows[1] := MakePerson(20, 'Beispiel', 'Anna', 'W', 'j', '',
    'Haus 2', '53111', 'Bonn', 'bei X', '1901', '1901');
  PersonRows[2] := MakePerson(30, 'Tot', 'Person', 'M', 'n', 'Weg 3', '',
    '', 'Bonn', '', '1902', '1902');
  PersonRows[3] := MakePerson(40, 'Ohne', 'Adresse', 'W', 'j', '', '', '',
    '', '', '1903', '1903');
  PersonRows[4] := MakePerson(50, 'Fremd', 'Ort', 'W', 'j', 'Weg 5', '', '',
    'Nirgendwo', '', '1904', '1904');
  PersonRows[5] := MakePerson(60, 'Jung', 'Kind', 'W', 'j', 'Weg 6', '',
    '10115', 'Bonn', '', '1960', '1960');

  MarriageRows := nil;
  SetLength(MarriageRows, 1);
  Row := nil;
  SetLength(Row, 23);
  Row[1] := '10';
  Row[2] := '20';
  Row[5] := '1925';
  Row[13] := 'Ehes';
  MarriageRows[0] := Row;

  PlaceRows := nil;
  SetLength(PlaceRows, 1);
  Row := nil;
  SetLength(Row, 13);
  Row[0] := 'Bonn';
  Row[1] := '53111';
  Row[2] := 'Deutschland';
  PlaceRows[0] := Row;

  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'AWD.DB',
    'SyntheticAddressPerson', PersonFieldNames, PersonTypes,
    PersonFieldWidths, 0, PersonRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'MRG.DB',
    'SyntheticAddressMarriage', MarriageFieldNames, MarriageTypes,
    MarriageFieldWidths, 0, MarriageRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'LOC.db',
    'SyntheticAddressPlace', PlaceFieldNames, PlaceTypes, PlaceFieldWidths, 0,
    PlaceRows);
end;

procedure RemoveSyntheticTenant(const ARoot, ATenant: string);
var
  Search: TSearchRec;
begin
  if FindFirst(IncludeTrailingPathDelimiter(ATenant) + '*', faAnyFile,
    Search) = 0 then
  try
    repeat
      if (Search.Name <> '.') and (Search.Name <> '..') and
         ((Search.Attr and faDirectory) = 0) then
      begin
        {$IFDEF WINDOWS}
        FileSetAttr(IncludeTrailingPathDelimiter(ATenant) + Search.Name,
          Search.Attr and not Ord(SysUtils.faReadOnly));
        {$ENDIF}
        DeleteFile(IncludeTrailingPathDelimiter(ATenant) + Search.Name);
      end;
    until FindNext(Search) <> 0;
  finally
    FindClose(Search);
  end;
  RemoveDir(ExcludeTrailingPathDelimiter(ATenant));
  RemoveDir(ExcludeTrailingPathDelimiter(ARoot));
end;

procedure TTestAHW52AddressExport.TestAdressenExportZeile;
var
  Person: TAdressenExportPerson;
  Datei: TextFile;
  Dateiname: string;
  Lines: TStringList;
  Schreiber: TAdressenExportSchreiber;
begin
  Person := Default(TAdressenExportPerson);
  Person.Geschlecht := 'M';
  Person.Vornamen := 'Max';
  Person.Name := 'Test';
  Person.Adresse1 := 'Weg 1';
  AssertEquals('Herr'#9'Herrn'#9'Max'#9'Test'#9'Weg 1'#9#9#9#9,
    AdressenExportZeile(Person));
  Person.Geschlecht := 'W';
  Person.Adresse1 := '';
  Person.Adresse2 := 'Haus 2';
  Person.PLZ := '53111';
  Person.Ort := 'Bonn';
  Person.Zusatz := 'bei X';
  AssertEquals('Frau'#9'Frau'#9'Max'#9'Test'#9#9'Haus 2'#9'53111'#9'Bonn'#9'bei X',
    AdressenExportZeile(Person));
  Person.Geschlecht := '';
  AssertEquals(#9#9'Max'#9'Test'#9#9'Haus 2'#9'53111'#9'Bonn'#9'bei X',
    AdressenExportZeile(Person));
  AssertEquals('MÜLLER', UCaseOSB('müller'));
  AssertEquals('A&&B', MaskiereTastenkurzzeichen('A&B'));

  Dateiname := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52AdressenFormat-' + IntToStr(GetTickCount64) + '.txt';
  Lines := TStringList.Create;
  try
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      Schreiber := TAdressenExportSchreiber.Create(Datei);
      try
        Person.Geschlecht := 'M';
        Schreiber.Schreibe(Person);
        AssertEquals(1, Schreiber.Anzahl);
      finally
        Schreiber.Free;
      end;
    finally
      CloseFile(Datei);
    end;
    Lines.LoadFromFile(Dateiname);
    AssertEquals(2, Lines.Count);
    AssertEquals('Brf_Anr'#9'Adr_Anr'#9'Vorname'#9'Nachname'#9'Anschrift1'#9
      + 'Anschrift2'#9'PLZ'#9'Ort'#9'Adrzus', Lines[0]);
  finally
    Lines.Free;
    if FileExists(Dateiname) then DeleteFile(Dateiname);
  end;
end;

procedure TTestAHW52AddressExport.TestConfiguredTenantAdressenExport;
var
  Root, Tenant, Dateiname: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Probe: TAdressenProgressProbe;
  Lines: TStringList;
  Anzahl: Integer;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52AddressExport-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticTenant(Tenant);
  Dateiname := IncludeTrailingPathDelimiter(Root) + 'adressen.txt';
  Module := nil;
  Adapter := nil;
  Probe := TAdressenProgressProbe.Create;
  Lines := TStringList.Create;
  try
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Module.OpenConfiguredPersonSelection;
    Adapter := CreateGenealogyDataModuleAdapter(Module);

    Anzahl := Adapter.SchreibeAdressenExport(Dateiname, 0,
      @Probe.Fortschritt);
    AssertEquals(4, Anzahl);
    AssertEquals('1;2;3;4;5;6', Probe.Werte);
    AssertTrue(FileExists(Dateiname));
    Lines.LoadFromFile(Dateiname);
    AssertEquals(5, Lines.Count);
    AssertEquals('Brf_Anr'#9'Adr_Anr'#9'Vorname'#9'Nachname'#9'Anschrift1'#9
      + 'Anschrift2'#9'PLZ'#9'Ort'#9'Adrzus', Lines[0]);
    AssertTrue(Pos('Frau'#9'Frau'#9'Anna'#9'Beispiel'#9#9'Haus 2'#9'53111'#9
      + 'Bonn'#9'bei X', Lines[1]) = 1);
    AssertTrue(Pos('Frau'#9'Frau'#9'Ort'#9'Fremd'#9'Weg 5'#9#9#9#9,
      Lines[2]) = 1);
    AssertTrue(Pos('Frau'#9'Frau'#9'Kind'#9'Jung'#9'Weg 6'#9#9'10115'#9
      + 'Bonn'#9, Lines[3]) = 1);
    AssertTrue(Pos('Herr'#9'Herrn'#9'Max'#9'Test'#9'Weg 1'#9#9#9'Bonn'#9,
      Lines[4]) = 1);

    Probe.Werte := '';
    Anzahl := Adapter.SchreibeAdressenExport(Dateiname, 1950,
      @Probe.Fortschritt);
    AssertEquals(3, Anzahl);
    AssertEquals('1;2;3;4;5', Probe.Werte);
    Lines.LoadFromFile(Dateiname);
    AssertEquals(4, Lines.Count);
    AssertTrue(Pos('Jung', Lines.Text) = 0);
  finally
    Lines.Free;
    Adapter := nil;
    if Module <> nil then Module.Free;
    Probe.Free;
    if FileExists(Dateiname) then DeleteFile(Dateiname);
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52AddressExport.TestMainWindowAddressExportMenuAndAction;
var
  Root, Tenant, Dateiname: string;
  Main: TAHNHauptfenster;
  Item: TMenuItem;
  Lines: TStringList;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52AddressExportMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticTenant(Tenant);
  Dateiname := IncludeTrailingPathDelimiter(Root) + 'adressen-main.txt';
  Main := nil;
  Lines := TStringList.Create;
  try
    Main := TAHNHauptfenster.Create(nil);
    Item := Main.FindComponent('Adressendateischreiben1') as TMenuItem;
    AssertNotNull(Item);
    AssertEquals('Adressendatei schreiben', Item.Caption);
    AssertEquals('Datenaustausch1', Item.Parent.Name);
    AssertTrue(Assigned(Item.OnClick));
    AssertFalse(Item.Enabled);

    Main.SwitchTenant(Tenant);
    AssertTrue(Item.Enabled);
    AssertEquals(4, Main.AdressendateiSchreiben(Dateiname, 0));
    Lines.LoadFromFile(Dateiname);
    AssertEquals(5, Lines.Count);
    AssertTrue(Pos('Max'#9'Test', Lines.Text) > 0);
    AssertTrue(Pos('Anna'#9'Beispiel', Lines.Text) > 0);
    AssertTrue(Pos('Person'#9'Tot', Lines.Text) = 0);

    Main.DatenschutzEin(1950);
    AssertEquals(3, Main.AdressendateiSchreiben(Dateiname));
    Lines.LoadFromFile(Dateiname);
    AssertEquals(4, Lines.Count);
    AssertTrue(Pos('Jung', Lines.Text) = 0);
    PrivacyModeState.SetPrivacyBirthYearLimit(0);
  finally
    PrivacyModeState.SetPrivacyBirthYearLimit(0);
    Lines.Free;
    if Main <> nil then
    begin
      Main.CloseTenant;
      Main.Free;
    end;
    if FileExists(Dateiname) then DeleteFile(Dateiname);
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

initialization
  RegisterTest(TTestAHW52AddressExport);
end.
