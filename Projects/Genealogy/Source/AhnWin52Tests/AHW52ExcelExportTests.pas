unit AHW52ExcelExportTests;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52ExcelExport = class(TTestCase)
  published
    procedure TestHeaderAndPersonFieldFormat;
    procedure TestMarriageFieldFormatWithAndWithoutPartner;
    procedure TestConfiguredTenantExportWritesReferenceFormat;
    procedure TestConfiguredTenantExportHonorsFilterAndKeepsSelection;
    procedure TestMainWindowExcelExportMenuAndAction;
  end;

implementation

uses
  Classes, SysUtils, DB, Forms, Menus, Controls, Dialogs,
  AHNExcelVertrag, AHNExcelExport,
  GenealogyDataModuleAccess, AHNDatenmodul, DBParadoxRecordEncoder,
  DBParadoxTableFileBuilder, AHNHauptfenster;

type
  TSyntheticRow = array of string;
  TSyntheticRows = array of TSyntheticRow;

  TExcelEheProbe = class
  public
    Partner: Boolean;
    Lesefolge: string;
    function Lesen(AFeld: TExcelEhefeld): string;
    function PartnerVorhanden: Boolean;
  end;

  TExcelPersonenProbe = class
  public
    Leseanzahl: Integer;
    function Lesen(AFeld: TExcelPersonenfeld): string;
  end;

  TExcelProgressProbe = class
  public
    Werte: string;
    procedure Fortschritt(ANummer: Integer);
  end;

const
  ExcelPersonFieldNames: array[0..43] of string = (
    'Nummer', 'Vater', 'Mutter', 'Name', 'Vornamen', 'Rufname',
    'Geschlecht', 'Religion', 'Beruf', 'Gebtag', 'Gebmonat', 'Gebjahr',
    'Gebort', 'Tauftag', 'Taufmonat', 'Taufjahr', 'Taufort', 'Taufpat',
    'Lebensort', 'Sttag', 'Stmonat', 'Stjahr', 'Stort', 'Todesurs',
    'Begtag', 'Begmonat', 'Begjahr', 'Begort', 'Quelle', 'Quelleg',
    'Quellet', 'Quelles', 'Quelleb', 'Lebt', 'Namex', 'IDNR', 'Kistat',
    'Hausname', 'Adr1', 'Adr2', 'PLZ', 'Ort', 'Adrzus', 'Alter');
  ExcelPersonFieldWidths: array[0..43] of Byte = (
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

function TExcelEheProbe.Lesen(AFeld: TExcelEhefeld): string;
begin
  Lesefolge := Lesefolge + IntToStr(Ord(AFeld)) + ';';
  case AFeld of
    exeVerbindung: Result := 'V';
    exePartnerName: Result := 'Partner';
    exePartnerVornamen: Result := 'Vor';
    exePartnerNummer: Result := '12';
    exeHtag: Result := '2';
  else
    Result := '';
  end;
end;

function TExcelEheProbe.PartnerVorhanden: Boolean;
begin
  Result := Partner;
end;

function TExcelPersonenProbe.Lesen(AFeld: TExcelPersonenfeld): string;
begin
  Inc(Leseanzahl);
  case AFeld of
    expNummer: Result := '7';
    expVater: Result := '1';
    expName: Result := 'Aktuell';
  else
    Result := '';
  end;
end;

procedure TExcelProgressProbe.Fortschritt(ANummer: Integer);
begin
  Werte := Werte + IntToStr(ANummer) + ';';
end;

function NewExcelPersonRow: TSyntheticRow;
begin
  Result := nil;
  SetLength(Result, 44);
end;

function SyntheticPerson10: TSyntheticRow;
begin
  Result := NewExcelPersonRow;
  Result[0] := '10';
  Result[1] := '0';
  Result[2] := '0';
  Result[3] := 'Mueller';
  Result[4] := 'Anna';
  Result[5] := 'Anni';
  Result[6] := 'W';
  Result[7] := 'rk';
  Result[8] := 'Lehrerin';
  Result[9] := '01';
  Result[10] := '01';
  Result[11] := '1880';
  Result[12] := 'Bonn';
  Result[13] := '02';
  Result[14] := '01';
  Result[15] := '1880';
  Result[16] := 'Bonn';
  Result[17] := 'Pate A';
  Result[18] := 'Bonn';
  Result[19] := '03';
  Result[20] := '03';
  Result[21] := '1950';
  Result[22] := 'Koeln';
  Result[23] := 'Alter';
  Result[24] := '05';
  Result[25] := '03';
  Result[26] := '1950';
  Result[27] := 'Koeln';
  Result[28] := 'Q1';
  Result[29] := 'QG';
  Result[30] := 'QT';
  Result[31] := 'QS';
  Result[32] := 'QB';
  Result[33] := 'N';
  Result[34] := 'Muellerin';
  Result[35] := 'ID-10';
  Result[36] := 'rk';
  Result[37] := 'Eichenhof';
  Result[38] := 'Hauptstr. 1';
  Result[39] := 'Hinterhaus';
  Result[40] := '53111';
  Result[41] := 'Bonn';
  Result[42] := 'bei Mueller';
  Result[43] := '70';
end;

function SyntheticPerson20: TSyntheticRow;
begin
  Result := NewExcelPersonRow;
  Result[0] := '20';
  Result[1] := '0';
  Result[2] := '0';
  Result[3] := 'Schmidt';
  Result[4] := 'Paul';
  Result[5] := 'Pauli';
  Result[6] := 'M';
  Result[7] := 'ev';
  Result[8] := 'Schreiner';
  Result[9] := '10';
  Result[10] := '02';
  Result[11] := '1878';
  Result[12] := 'Berlin';
  Result[18] := 'Berlin';
  Result[33] := 'N';
  Result[35] := 'ID-20';
  Result[37] := 'Lindenhof';
  Result[38] := 'Dorfstr. 2';
  Result[40] := '10115';
  Result[41] := 'Berlin';
  Result[43] := '72';
end;

function SyntheticPerson30: TSyntheticRow;
begin
  Result := NewExcelPersonRow;
  Result[0] := '30';
  Result[1] := '0';
  Result[2] := '0';
  Result[3] := 'Mueller';
  Result[4] := 'Lena';
  Result[5] := 'Leni';
  Result[6] := 'W';
  Result[7] := 'rk';
  Result[8] := 'Naeherin';
  Result[9] := '20';
  Result[10] := '04';
  Result[11] := '1882';
  Result[12] := 'Bonn';
  Result[18] := 'Berlin';
  Result[33] := 'N';
  Result[35] := 'ID-30';
  Result[38] := 'Hauptstr. 1';
  Result[40] := '53111';
  Result[41] := 'Bonn';
  Result[43] := '68';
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
    begin
      if J < Length(ARows[I]) then
        Rows[I][J] := UTF8Decode(ARows[I][J])
      else
        Rows[I][J] := '';
    end;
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

procedure CreateSyntheticExcelTenant(const ATenant: string);
const
  PlaceFields: array[0..12] of string =
    ('Ort', 'PLZ', 'Land', 'RegBez', 'Gov', 'Bland', 'Gde', 'Pfr', 'Lkr',
     'Abk', 'Lg', 'Bg', 'Maid');
  PlaceWidths: array[0..12] of Byte =
    (40, 10, 50, 50, 30, 50, 50, 50, 50, 30, 30, 30, 10);
var
  PersonTypes: array[0..43] of Byte;
  MarriageTypes: array[0..22] of Byte;
  PlaceTypes: array[0..12] of Byte;
  PersonRows, MarriageRows, PlaceRows: TSyntheticRows;
  Row: TSyntheticRow;
  I: Integer;
begin
  if not ForceDirectories(ATenant) then
    raise Exception.Create('Could not create synthetic Excel tenant.');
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
  SetLength(PersonRows, 3);
  PersonRows[0] := SyntheticPerson10;
  PersonRows[1] := SyntheticPerson20;
  PersonRows[2] := SyntheticPerson30;

  MarriageRows := nil;
  SetLength(MarriageRows, 4);
  Row := nil;
  SetLength(Row, 23);
  Row[0] := '';
  Row[1] := '10';
  Row[2] := '20';
  Row[3] := '12';
  Row[4] := '05';
  Row[5] := '1900';
  Row[6] := 'Bonn';
  Row[7] := 'Zeuge A';
  Row[8] := '13';
  Row[9] := '05';
  Row[10] := '1900';
  Row[11] := 'Bonn';
  Row[12] := 'Zeuge B';
  Row[13] := 'Eheschliessung';
  Row[14] := '01';
  Row[15] := '06';
  Row[16] := '1920';
  Row[17] := 'Koeln';
  MarriageRows[0] := Row;

  Row := nil;
  SetLength(Row, 23);
  Row[0] := '';
  Row[1] := '10';
  Row[2] := '30';
  Row[3] := '01';
  Row[4] := '02';
  Row[5] := '1910';
  Row[6] := 'Berlin';
  Row[7] := 'Zeuge C';
  Row[8] := '02';
  Row[9] := '02';
  Row[10] := '1910';
  Row[11] := 'Berlin';
  Row[12] := 'Zeuge D';
  Row[13] := 'Ehe';
  MarriageRows[1] := Row;

  Row := nil;
  SetLength(Row, 23);
  Row[0] := '';
  Row[1] := '20';
  Row[2] := '10';
  Row[3] := '12';
  Row[4] := '05';
  Row[5] := '1900';
  Row[6] := 'Bonn';
  Row[7] := 'Zeuge A';
  Row[8] := '13';
  Row[9] := '05';
  Row[10] := '1900';
  Row[11] := 'Bonn';
  Row[12] := 'Zeuge B';
  Row[13] := 'Eheschliessung';
  Row[14] := '01';
  Row[15] := '06';
  Row[16] := '1920';
  Row[17] := 'Koeln';
  MarriageRows[2] := Row;

  Row := nil;
  SetLength(Row, 23);
  Row[0] := '';
  Row[1] := '30';
  Row[2] := '10';
  Row[3] := '01';
  Row[4] := '02';
  Row[5] := '1910';
  Row[6] := 'Berlin';
  Row[7] := 'Zeuge C';
  Row[8] := '02';
  Row[9] := '02';
  Row[10] := '1910';
  Row[11] := 'Berlin';
  Row[12] := 'Zeuge D';
  Row[13] := 'Ehe';
  MarriageRows[3] := Row;

  PlaceRows := nil;
  SetLength(PlaceRows, 1);
  Row := nil;
  SetLength(Row, 13);
  Row[0] := 'Bonn';
  Row[1] := '53111';
  Row[2] := 'Deutschland';
  Row[3] := 'Koeln';
  Row[4] := 'DEU';
  Row[5] := 'NRW';
  Row[6] := 'Bonn';
  Row[7] := 'St. Martin';
  Row[8] := 'Rhein-Sieg';
  Row[9] := 'BN';
  Row[10] := '7.10';
  Row[11] := '50.73';
  Row[12] := 'JO30';
  PlaceRows[0] := Row;

  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'AWD.DB',
    'SyntheticExcelPerson', ExcelPersonFieldNames, PersonTypes,
    ExcelPersonFieldWidths, 0, PersonRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'MRG.DB',
    'SyntheticExcelMarriage', MarriageFieldNames, MarriageTypes,
    MarriageFieldWidths, 0, MarriageRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'LOC.db',
    'SyntheticExcelPlace', PlaceFields, PlaceTypes, PlaceWidths, 0,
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
        DeleteFile(IncludeTrailingPathDelimiter(ATenant) + Search.Name);
    until FindNext(Search) <> 0;
  finally
    FindClose(Search);
  end;
  RemoveDir(ExcludeTrailingPathDelimiter(ATenant));
  RemoveDir(ExcludeTrailingPathDelimiter(ARoot));
end;

function TempFileName(const ASuffix: string): string;
begin
  Result := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52Excel-' + ASuffix + '-' + IntToStr(GetTickCount64) + '.txt';
end;

procedure SplitTabFields(const ALine: string; AFields: TStringList);
begin
  AFields.Clear;
  AFields.Delimiter := #9;
  AFields.StrictDelimiter := True;
  AFields.DelimitedText := ALine;
end;

procedure AssertPersonFields(const AFields: TStringList;
  const AExpected: TSyntheticRow; const ALine: string);
var
  I: Integer;
begin
  if AFields.Count < 44 then
    raise Exception.Create('Line must contain 44 person fields: ' + ALine);
  for I := 0 to 43 do
    if AExpected[I] <> AFields[I] then
      raise Exception.CreateFmt('Person field %d: expected "%s", got "%s".',
        [I, AExpected[I], AFields[I]]);
end;

procedure TTestAHW52ExcelExport.TestHeaderAndPersonFieldFormat;
const
  Header = 'Nr' + #9 + 'Vater' + #9 + 'Mutter' + #9 + 'Name' + #9 +
    'Vornamen' + #9 + 'Rufname' + #9 + 'Geschlecht' + #9 + 'Religion' + #9 +
    'Beruf' + #9 + 'GTag' + #9 + 'GMonat' + #9 + 'GJahr' + #9 + 'GOrt' + #9 +
    'TTag' + #9 + 'TMonat' + #9 + 'TJahr' + #9 + 'TOrt' + #9 + 'TPat' + #9 +
    'LebOrt' + #9 + 'STag' + #9 + 'SMonat' + #9 + 'SJahr' + #9 + 'SOrt' + #9 +
    'TU' + #9 + 'BTag' + #9 + 'BMonat' + #9 + 'BJahr' + #9 + 'BOrt' + #9 +
    'Qu' + #9 + 'GQu' + #9 + 'TQu' + #9 + 'SQu' + #9 + 'BQu' + #9 + 'lebt' +
    #9 + 'Schreibw' + #9 + 'ID' + #9 + 'Adopt' + #9 + 'Hausn' + #9 + 'Adr1' +
    #9 + 'Adr2' + #9 + 'PLZ' + #9 + 'AdrOrt' + #9 + 'AdrZus' + #9 +
    'StAlter' + #9 + 'Verbind.' + #9 + 'Partner' + #9 + 'HTag k' + #9 +
    'HMonat k' + #9 + 'HJahr k' + #9 + 'HOrt k' + #9 + 'Trauz. k' + #9 +
    'HTag s' + #9 + 'HMonat s' + #9 + 'HJahr s' + #9 + 'HOrt s' + #9 +
    'Trauz. s' + #9 + 'SchTag' + #9 + 'SchMonat' + #9 + 'SchJahr' + #9 +
    'SchOrt';
var
  Probe: TExcelPersonenProbe;
  Datei: TextFile;
  FileName: string;
  Lines: TStringList;
  I, Tabs: Integer;
begin
  FileName := TempFileName('format');
  Probe := TExcelPersonenProbe.Create;
  Lines := TStringList.Create;
  try
    AssignFile(Datei, FileName);
    Rewrite(Datei);
    try
      SchreibeExcelKopf(Datei);
      SchreibeExcelPersonenfelder(Datei, @Probe.Lesen);
    finally
      CloseFile(Datei);
    end;
    Lines.LoadFromFile(FileName);
    AssertEquals(3, Lines.Count);
    AssertEquals(Header, Lines[0]);
    AssertEquals('                                ', Lines[1]);
    AssertEquals(32, Length(Lines[1]));
    AssertEquals(44, Probe.Leseanzahl);
    AssertTrue('Person row must start with number, father and name: ' +
      Lines[2], Pos('7'#9'1'#9#9'Aktuell'#9, Lines[2]) = 1);
    Tabs := 0;
    for I := 1 to Length(Lines[2]) do
      if Lines[2][I] = #9 then Inc(Tabs);
    AssertEquals(43, Tabs);
  finally
    if FileExists(FileName) then DeleteFile(FileName);
    Lines.Free;
    Probe.Free;
  end;
end;

procedure TTestAHW52ExcelExport.
  TestMarriageFieldFormatWithAndWithoutPartner;
var
  Probe: TExcelEheProbe;
  Datei: TextFile;
  FileName: string;
  Lines: TStringList;
  MitPartner: Boolean;
begin
  FileName := TempFileName('ehe');
  Probe := TExcelEheProbe.Create;
  Lines := TStringList.Create;
  try
    for MitPartner := False to True do
    begin
      Probe.Partner := MitPartner;
      Probe.Lesefolge := '';
      AssignFile(Datei, FileName);
      Rewrite(Datei);
      try
        SchreibeExcelEhefelder(Datei, @Probe.Lesen, @Probe.PartnerVorhanden);
      finally
        CloseFile(Datei);
      end;
      Lines.LoadFromFile(FileName);
      AssertEquals(1, Lines.Count);
      if MitPartner then
      begin
        AssertTrue(Pos(#9'V'#9'Partner Vor (12)'#9'2'#9, Lines[0]) = 1);
        AssertEquals('0;1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;',
          Probe.Lesefolge);
      end
      else
      begin
        AssertTrue(Pos(#9'V'#9'2'#9, Lines[0]) = 1);
        AssertEquals('0;4;5;6;7;8;9;10;11;12;13;14;15;16;17;',
          Probe.Lesefolge);
      end;
    end;
  finally
    if FileExists(FileName) then DeleteFile(FileName);
    Lines.Free;
    Probe.Free;
  end;
end;

procedure TTestAHW52ExcelExport.
  TestConfiguredTenantExportWritesReferenceFormat;
var
  Root, Tenant, FileName: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Probe: TExcelProgressProbe;
  Lines, Fields: TStringList;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52ExcelTenant-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticExcelTenant(Tenant);
  FileName := TempFileName('tenant');
  Module := nil;
  Adapter := nil;
  Probe := TExcelProgressProbe.Create;
  Lines := TStringList.Create;
  Fields := TStringList.Create;
  try
    Module := TDataModule2.PrepareConfiguredTenant(nil, Tenant);
    Module.OpenConfiguredPersonSelection;
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    Adapter.SchreibeExcelExport(FileName, @Probe.Fortschritt);
    AssertEquals('0;1;2;', Probe.Werte);
    AssertTrue(FileExists(FileName));
    Lines.LoadFromFile(FileName);
    AssertEquals(6, Lines.Count);
    AssertTrue(Pos('Nr'#9'Vater'#9'Mutter'#9'Name', Lines[0]) = 1);
    AssertEquals('                                ', Lines[1]);

    SplitTabFields(Lines[2], Fields);
    AssertPersonFields(Fields, SyntheticPerson10, Lines[2]);
    AssertEquals(61, Fields.Count);
    AssertEquals('Eheschliessung', Fields[44]);
    AssertEquals('Schmidt Paul (20)', Fields[45]);
    AssertEquals('12', Fields[46]);
    AssertEquals('05', Fields[47]);
    AssertEquals('1900', Fields[48]);
    AssertEquals('Bonn', Fields[49]);
    AssertEquals('Zeuge A', Fields[50]);
    AssertEquals('13', Fields[51]);
    AssertEquals('05', Fields[52]);
    AssertEquals('1900', Fields[53]);
    AssertEquals('Bonn', Fields[54]);
    AssertEquals('Zeuge B', Fields[55]);
    AssertEquals('01', Fields[56]);
    AssertEquals('06', Fields[57]);
    AssertEquals('1920', Fields[58]);
    AssertEquals('Koeln', Fields[59]);
    AssertEquals(' ', Fields[60]);

    SplitTabFields(Lines[3], Fields);
    AssertPersonFields(Fields, SyntheticPerson10, Lines[3]);
    AssertEquals('Ehe', Fields[44]);
    AssertEquals('Mueller Lena (30)', Fields[45]);
    AssertEquals('01', Fields[46]);
    AssertEquals('02', Fields[47]);
    AssertEquals('1910', Fields[48]);
    AssertEquals('Berlin', Fields[49]);
    AssertEquals('Zeuge C', Fields[50]);
    AssertEquals('02', Fields[51]);
    AssertEquals('02', Fields[52]);
    AssertEquals('1910', Fields[53]);
    AssertEquals('Berlin', Fields[54]);
    AssertEquals('Zeuge D', Fields[55]);
    AssertEquals('', Fields[56]);
    AssertEquals('', Fields[59]);

    SplitTabFields(Lines[4], Fields);
    AssertPersonFields(Fields, SyntheticPerson20, Lines[4]);
    AssertEquals('Eheschliessung', Fields[44]);
    AssertEquals('Mueller Anna (10)', Fields[45]);

    SplitTabFields(Lines[5], Fields);
    AssertPersonFields(Fields, SyntheticPerson30, Lines[5]);
    AssertEquals('Ehe', Fields[44]);
    AssertEquals('Mueller Anna (10)', Fields[45]);
  finally
    Adapter := nil;
    if Module <> nil then Module.Free;
    if FileExists(FileName) then DeleteFile(FileName);
    Fields.Free;
    Lines.Free;
    Probe.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52ExcelExport.
  TestConfiguredTenantExportHonorsFilterAndKeepsSelection;
var
  Root, Tenant, FileName: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Selection: TDataSource;
  Probe: TExcelProgressProbe;
  Lines, Fields: TStringList;
  I: Integer;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52ExcelFilter-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticExcelTenant(Tenant);
  FileName := TempFileName('filter');
  Module := nil;
  Adapter := nil;
  Selection := nil;
  Probe := TExcelProgressProbe.Create;
  Lines := TStringList.Create;
  Fields := TStringList.Create;
  try
    Module := TDataModule2.PrepareConfiguredTenant(nil, Tenant);
    Selection := Module.OpenConfiguredPersonSelection;
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    Adapter.SetzePersonenfilter(pfaName, 'Mueller');
    Adapter.SelectPersonNumber(30);
    AssertEquals(30, Selection.DataSet.FieldByName('Nummer').AsInteger);

    Adapter.SchreibeExcelExport(FileName, @Probe.Fortschritt);
    AssertEquals('0;1;', Probe.Werte);
    AssertEquals('The export must keep the current selection.', 30,
      Selection.DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals(Ord(pfaName), Ord(Adapter.AktivePersonenfilterArt));
    AssertEquals('Mueller', Adapter.AktivePersonenfilterWert);
    Lines.LoadFromFile(FileName);
    AssertEquals(5, Lines.Count);

    SplitTabFields(Lines[2], Fields);
    AssertPersonFields(Fields, SyntheticPerson10, Lines[2]);
    AssertEquals('Schmidt Paul (20)', Fields[45]);

    SplitTabFields(Lines[3], Fields);
    AssertPersonFields(Fields, SyntheticPerson10, Lines[3]);

    SplitTabFields(Lines[4], Fields);
    AssertPersonFields(Fields, SyntheticPerson30, Lines[4]);
    AssertEquals('Mueller Anna (10)', Fields[45]);
    for I := 0 to Lines.Count - 1 do
      AssertFalse('Filtered-out person 20 must not be exported: ' + Lines[I],
        Pos('20'#9, Lines[I]) = 1);
  finally
    Adapter := nil;
    if Module <> nil then Module.Free;
    if FileExists(FileName) then DeleteFile(FileName);
    Fields.Free;
    Lines.Free;
    Probe.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52ExcelExport.TestMainWindowExcelExportMenuAndAction;
var
  Root, Tenant, FileName: string;
  Main: TAHNHauptfenster;
  Item: TMenuItem;
  Lines: TStringList;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52ExcelMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticExcelTenant(Tenant);
  FileName := TempFileName('main');
  Main := nil;
  Lines := TStringList.Create;
  try
    Main := TAHNHauptfenster.Create(nil);
    Item := Main.FindComponent('ExcelExport1') as TMenuItem;
    AssertNotNull(Item);
    AssertEquals('Excel-Export', Item.Caption);
    AssertEquals('Datei1', Item.Parent.Name);
    AssertTrue(Assigned(Item.OnClick));
    AssertFalse('Excel export must be disabled without a tenant.', Item.Enabled);
    Main.SwitchTenant(Tenant);
    AssertTrue('Excel export must be enabled with a tenant.', Item.Enabled);
    Main.ExcelExportieren(FileName);
    AssertTrue(FileExists(FileName));
    Lines.LoadFromFile(FileName);
    AssertEquals(6, Lines.Count);
    AssertTrue(Pos('Nr'#9'Vater'#9'Mutter'#9'Name', Lines[0]) = 1);
  finally
    if Main <> nil then
    begin
      Main.CloseTenant;
      Main.Free;
    end;
    if FileExists(FileName) then DeleteFile(FileName);
    Lines.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

initialization
  RegisterTest(TTestAHW52ExcelExport);
end.
