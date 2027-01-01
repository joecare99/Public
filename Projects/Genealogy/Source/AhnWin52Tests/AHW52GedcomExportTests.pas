unit AHW52GedcomExportTests;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses fpcunit, testregistry;

type
  TGedcomExportTests = class(TTestCase)
  published
    procedure ToleranteNamen;
    procedure ToleranteDatumsangaben;
    procedure ExportAllePersonen;
    procedure ExportVorfahren;
    procedure DialogeStreamenReferenzKomponenten;
    procedure HauptfensterMenueUndExport;
  end;

implementation

uses
  Classes, SysUtils, Forms, Controls, Menus, LCLType, AHNHelpers,
  AHNGedcomExportModell,
  AHW52GedcomExport, AHNDatenmodul, DBParadoxRecordEncoder,
  DBParadoxTableFileBuilder, AHNGedcomSchreiben, AHNGedcomParameter,
  AHNHauptfenster;

type
  TSyntheticRow = array of string;
  TSyntheticRows = array of TSyntheticRow;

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
  SourceFieldNames: array[0..10] of string =
    ('N', 'Titel', 'Abk', 'Ereig', 'Von', 'Bis', 'Standort', 'Publ',
     'Bestand', 'Bem', 'Med');
  SourceFieldWidths: array[0..10] of Byte =
    (4, 40, 20, 20, 10, 10, 30, 30, 20, 40, 20);
  AdoptionFieldNames: array[0..2] of string = ('Nummer', 'Av', 'Am');
  AdoptionFieldWidths: array[0..2] of Byte = (4, 4, 4);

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
  Move('ANSIINTL', Template[FieldNamesOffset], Length('ANSIINTL'));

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

function MakePerson(ANummer, AVater, AMutter: Integer; const AName,
  AVorname, AGeschlecht, AGebjahr, AGebort: string): TSyntheticRow;
begin
  Result := nil;
  SetLength(Result, 44);
  Result[0] := IntToStr(ANummer);
  Result[1] := IntToStr(AVater);
  Result[2] := IntToStr(AMutter);
  Result[3] := AName;
  Result[4] := AVorname;
  Result[5] := AVorname;
  Result[6] := AGeschlecht;
  Result[7] := 'rk';
  Result[11] := AGebjahr;
  Result[12] := AGebort;
  Result[15] := AGebjahr;
  Result[18] := AGebort;
  Result[28] := 'Testquelle';
  Result[33] := 'j';
  Result[34] := AName;
  Result[37] := 'Hof';
  Result[43] := '30';
end;

procedure CreateSyntheticTenant(const ATenant: string);
var
  PersonTypes: array[0..43] of Byte;
  MarriageTypes: array[0..22] of Byte;
  PlaceTypes: array[0..12] of Byte;
  SourceTypes: array[0..10] of Byte;
  AdoptionTypes: array[0..2] of Byte;
  PersonRows, MarriageRows, PlaceRows, SourceRows, AdoptionRows:
    TSyntheticRows;
  Row: TSyntheticRow;
  I: Integer;
begin
  if not ForceDirectories(ATenant) then
    raise Exception.Create('Could not create synthetic GEDCOM tenant.');
  for I := 0 to High(PersonTypes) do PersonTypes[I] := $01;
  PersonTypes[0] := $04;
  PersonTypes[1] := $04;
  PersonTypes[2] := $04;
  for I := 0 to High(MarriageTypes) do MarriageTypes[I] := $01;
  MarriageTypes[0] := $16;
  MarriageTypes[1] := $04;
  MarriageTypes[2] := $04;
  for I := 0 to High(PlaceTypes) do PlaceTypes[I] := $01;
  for I := 0 to High(SourceTypes) do SourceTypes[I] := $01;
  SourceTypes[0] := $04;
  for I := 0 to High(AdoptionTypes) do AdoptionTypes[I] := $04;

  PersonRows := nil;
  SetLength(PersonRows, 3);
  PersonRows[0] := MakePerson(10, 0, 0, 'Müller/Meier', 'Max, Franz',
    'M', '1900', 'Bonn');
  PersonRows[0][34] := 'AKA marr. Mu, Me';
  PersonRows[1] := MakePerson(20, 0, 0, 'Muster', 'Anna Maria',
    'W', '1901', 'Bonn');
  PersonRows[2] := MakePerson(30, 10, 20, 'Kind', 'Berta',
    'W', '1930', 'Kommaort, Oberteil');

  MarriageRows := nil;
  SetLength(MarriageRows, 1);
  Row := nil;
  SetLength(Row, 23);
  Row[1] := '10';
  Row[2] := '20';
  Row[3] := '12';
  Row[4] := '5';
  Row[5] := '1925';
  Row[6] := 'Bonn';
  Row[13] := 'Ehes';
  MarriageRows[0] := Row;

  PlaceRows := nil;
  SetLength(PlaceRows, 1);
  Row := nil;
  SetLength(Row, 13);
  Row[0] := 'Kommaort, Oberteil';
  Row[1] := '53111';
  Row[2] := 'DE';
  Row[5] := 'Testland';
  Row[8] := 'Testkreis';
  PlaceRows[0] := Row;

  SourceRows := nil;
  SetLength(SourceRows, 1);
  Row := nil;
  SetLength(Row, 11);
  Row[0] := '1';
  Row[1] := 'Testquelle';
  Row[2] := 'TQ';
  SourceRows[0] := Row;

  AdoptionRows := nil;
  SetLength(AdoptionRows, 1);
  Row := nil;
  SetLength(Row, 3);
  Row[0] := '30';
  Row[1] := '10';
  Row[2] := '20';
  AdoptionRows[0] := Row;

  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'AWD.DB',
    'SyntheticGedcomPerson', PersonFieldNames, PersonTypes,
    PersonFieldWidths, 0, PersonRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'MRG.DB',
    'SyntheticGedcomMarriage', MarriageFieldNames, MarriageTypes,
    MarriageFieldWidths, 0, MarriageRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'LOC.db',
    'SyntheticGedcomPlace', PlaceFieldNames, PlaceTypes, PlaceFieldWidths,
    0, PlaceRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'sour2.DB',
    'SyntheticGedcomSource', SourceFieldNames, SourceTypes,
    SourceFieldWidths, 0, SourceRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'adp.DB',
    'SyntheticGedcomAdoption', AdoptionFieldNames, AdoptionTypes,
    AdoptionFieldWidths, 0, AdoptionRows);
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

procedure TGedcomExportTests.ToleranteNamen;
var
  Feld: string;
  Zeichen: Char;
  Position: Integer;
begin
  AssertEquals('Max Franz', GedcomVornamenNormalisieren('Max, Franz'));
  AssertEquals('Max Franz', GedcomVornamenNormalisieren(' Max ,  Franz '));
  AssertEquals('Max Franz', GedcomVornamenNormalisieren(',Max,, Franz,'));
  AssertEquals('', GedcomVornamenNormalisieren(', , '));
  AssertEquals('Max  Franz', GedcomVornamenNormalisieren('Max  Franz'));
  AssertEquals('Maria Sabina', GedcomVornamenNormalisieren('Maria /Sabina'));
  AssertEquals('Maria Rosina Sabina verh Pfeiffenberger',
    string(GedcomExportVornamen(
      'Maria Rosina /Sabina verh Pfeiffenberger', True)));
  AssertEquals('Max Franz', string(GedcomExportVornamen(' Max, Franz ', True)));
  AssertEquals('Max Franz', string(GedcomExportVornamen('Max ,  Franz', False)));
  AssertEquals('Ada', string(GedcomExportVornamen('  !Ada', True)));
  AssertEquals('!Aa', string(GedcomExportVornamen('  !Ada', False)));
  AssertEquals('Müller Meier', string(GedcomExportName('Müller/Meier')));
  AssertEquals('Bargen, Asbach', string(GedcomExportName('Bargen, Asbach')));
  AssertFalse(GedcomNamensSonderzeichen('Müller', 'Max', '/', Feld, Zeichen,
    Position));
  AssertTrue(GedcomNamensSonderzeichen('Müller',
    'Maria Rosina /Sabina verh Pfeiffenberger', '/', Feld, Zeichen, Position));
  AssertEquals('Vorname', Feld);
  AssertEquals('/', Zeichen);
  AssertEquals(14, Position);
  AssertTrue(GedcomNamensSonderzeichen('A/B', 'Max', '/', Feld, Zeichen,
    Position));
  AssertEquals('Name', Feld);
  AssertEquals('/', Zeichen);
  AssertEquals(2, Position);
  AssertTrue(GedcomNamensSonderzeichen('A,B', 'Max, Franz', ',/', Feld,
    Zeichen, Position));
  AssertEquals('Name', Feld);
  AssertEquals(',', Zeichen);
  AssertEquals(2, Position);
end;

procedure TGedcomExportTests.ToleranteDatumsangaben;
var
  Tag, Monat, Jahr: string;
  Verlust: Boolean;
  I: Integer;
const
  Quelle: array[0..4] of string = ('BEF', 'AFT', 'ABT', 'CAL', 'EST');
  Kuerzel: array[0..4] of string = ('vo', 'na', 'um', 'er', 'gs');
  Ungueltig: array[0..12] of string = ('BET 1900', 'BET 1900 AND',
    'FROM 1900 TO', 'FROM TO 1901', 'BET ABT 1900 AND 1901',
    'FROM 1900 TO 31 FEB 1901', 'FROM FROM 1900', 'TO 1965',
    'INT 24 OCT 1794 (3. Brumaire III)', '@#DJULIAN@ 1 JAN 1700',
    'ABT 29 FEB 1900', 'ABT', 'ABT 12345');
begin
  AssertEquals('21 JAN 1971', string(GedcomDatum('21', '1', '1971')));
  AssertEquals('ABT MAR 1971', string(GedcomDatum('um 21', '3', '1971')));
  AssertEquals('21.  .1971', string(GedcomDatum('21', '', '1971')));
  AssertEquals('1971', string(GedcomDatum('', '', '1971')));
  AssertEquals('21.13.1971', string(GedcomDatum('21', '13', '1971')));
  AssertEquals('ABT 1971', string(GedcomDatum('ca 21', '', '1971')));
  AssertEquals('EST 1971', string(GedcomDatum('gs', '', '1971')));
  AssertEquals('EST MAR 1971', string(GedcomDatum('gs', '03', '1971')));
  AssertEquals('CAL 1971', string(GedcomDatum('er', '', '1971')));
  AssertEquals('ABT 1971', string(GedcomDatum('um', '', '1971')));
  for I := 0 to 4 do
  begin
    AssertTrue(Quelle[I], GedcomDatumAufteilen(Quelle[I] + ' 21 MAR 1971',
      Tag, Monat, Jahr, Verlust));
    AssertEquals(Kuerzel[I], Tag);
    AssertEquals('03', Monat);
    AssertEquals('1971', Jahr);
    AssertTrue(Quelle[I], Verlust);
    AssertEquals(Quelle[I] + ' MAR 1971', string(GedcomDatum(Tag, Monat, Jahr)));
    AssertTrue(Quelle[I], GedcomDatumAufteilen(Quelle[I] + ' 1971', Tag,
      Monat, Jahr, Verlust));
    AssertFalse(Quelle[I], Verlust);
    AssertEquals(Quelle[I] + ' 1971', string(GedcomDatum(Tag, Monat, Jahr)));
  end;
  AssertTrue(GedcomDatumAufteilen('29 FEB 2000', Tag, Monat, Jahr, Verlust));
  AssertEquals('29', Tag);
  AssertEquals('02', Monat);
  AssertEquals('2000', Jahr);
  AssertFalse(Verlust);
  AssertTrue(GedcomDatumAufteilen('oct 1936', Tag, Monat, Jahr, Verlust));
  AssertEquals('', Tag);
  AssertEquals('10', Monat);
  AssertEquals('1936', Jahr);
  AssertTrue(GedcomDatumAufteilen('900', Tag, Monat, Jahr, Verlust));
  AssertEquals('900', Jahr);
  for I := 0 to High(Ungueltig) do
  begin
    AssertFalse(Ungueltig[I], GedcomDatumAufteilen(Ungueltig[I], Tag, Monat,
      Jahr, Verlust));
    AssertEquals('', Tag);
    AssertEquals('', Monat);
    AssertEquals('', Jahr);
  end;
  AssertTrue(GedcomDatumAufteilen('FROM APR 1958 TO MAR 1961', Tag, Monat,
    Jahr, Verlust));
  AssertEquals('ab', Tag);
  AssertEquals('04', Monat);
  AssertEquals('1958', Jahr);
  AssertTrue(Verlust);
  AssertEquals('FROM APR 1958', string(GedcomDatum(Tag, Monat, Jahr)));
  AssertTrue(GedcomDatumAufteilen('BET 1 APR 1961 AND MAR 1964', Tag, Monat,
    Jahr, Verlust));
  AssertEquals('na', Tag);
  AssertEquals('04', Monat);
  AssertEquals('1961', Jahr);
  AssertTrue(Verlust);
  AssertEquals('AFT APR 1961', string(GedcomDatum(Tag, Monat, Jahr)));
end;

procedure TGedcomExportTests.ExportAllePersonen;
var
  Root, Tenant, Datei, Inhalt, Fehler: string;
  Module: TDataModule2;
  Optionen: TAHW52GedcomExportOptionen;
  Stream: TFileStream;
  Bytes: TBytes;
begin
  Bytes := nil;
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52GedcomAlle-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  Datei := IncludeTrailingPathDelimiter(Root) + 'export.ged';
  CreateSyntheticTenant(Tenant);
  Module := nil;
  try
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Optionen := Default(TAHW52GedcomExportOptionen);
    Optionen.Umfang := gguAlle;
    Optionen.Utf8 := True;
    Optionen.Absender.Name := 'Tester';
    AssertTrue(Fehler, SchreibeKonfigurierteGedcomDatei(Module, Datei,
      Optionen, Fehler));
    Inhalt := '';
    Stream := TFileStream.Create(Datei, fmOpenRead or fmShareDenyNone);
    try
      SetLength(Inhalt, Stream.Size);
      if Stream.Size > 0 then
        Stream.ReadBuffer(Inhalt[1], Stream.Size);
    finally
      Stream.Free;
    end;
    AssertTrue(Pos('0 HEAD', Inhalt) > 0);
    AssertTrue(Pos('1 CHAR UTF-8', Inhalt) > 0);
    AssertTrue(Pos('0 @I10@ INDI', Inhalt) > 0);
    AssertTrue('Toleranter Name: Schraegstrich wird zu Leerzeichen',
      Pos('1 NAME Max Franz /Müller Meier/', Inhalt) > 0);
    AssertTrue('Tolerante Vornamen: Komma wird zu Leerzeichen',
      Pos('1 NAME Anna Maria /Muster/', Inhalt) > 0);
    AssertTrue('Rufname als untergeordnetes _RUFNAME',
      Pos('2 _RUFNAME Max Franz', Inhalt) > 0);
    AssertTrue('Weiterer Name als aka-Variante',
      Pos('2 TYPE aka', Inhalt) > 0);
    AssertTrue('AKA bleibt eine eigene Namensvariante',
      Pos('1 NAME /AKA/'#13#10'2 TYPE aka', Inhalt) > 0);
    AssertTrue('Familiennamen werden als verheiratete Namensvarianten ausgegeben',
      (Pos('1 NAME Max Franz /Mu/'#13#10'2 TYPE married', Inhalt) > 0) and
      (Pos('1 NAME Max Franz /Me/'#13#10'2 TYPE married', Inhalt) > 0));
    AssertEquals('Interne Namex-Marker sind kein GEDCOM-Freitext',
      0, Pos('marr.', Inhalt));
    AssertTrue('Hausname als Besitzattribut', Pos('1 PROP Hof', Inhalt) > 0);
    AssertTrue('Absender als NAME', Pos('1 NAME Tester', Inhalt) > 0);
    AssertTrue('Ort mit Komma bleibt ungeteilt',
      Pos('2 PLAC Kommaort, Oberteil', Inhalt) > 0);
    AssertTrue('Quellenverweis',
      Pos('1 SOUR @S1@', Inhalt) > 0);
    AssertTrue('Familie', Pos('0 @F1@ FAM', Inhalt) > 0);
    AssertTrue(Pos('1 HUSB @I10@', Inhalt) > 0);
    AssertTrue(Pos('1 WIFE @I20@', Inhalt) > 0);
    AssertTrue(Pos('1 CHIL @I30@', Inhalt) > 0);
    AssertTrue('Quellendatensatz', Pos('0 @S1@ SOUR', Inhalt) > 0);
    AssertTrue(Pos('1 TITL Testquelle', Inhalt) > 0);
    AssertTrue(Pos('0 @P1@ _LOC', Inhalt) > 0);
    AssertTrue(Pos('1 _FCTRY DE', Inhalt) > 0);
    AssertTrue(Pos('0 TRLR', Inhalt) > 0);

    Optionen.Utf8 := False;
    AssertTrue(Fehler, SchreibeKonfigurierteGedcomDatei(Module, Datei,
      Optionen, Fehler));
    Stream := TFileStream.Create(Datei, fmOpenRead or fmShareDenyNone);
    try
      SetLength(Bytes, Stream.Size);
      Stream.ReadBuffer(Bytes[0], Length(Bytes));
    finally
      Stream.Free;
    end;
    Inhalt := '';
    SetLength(Inhalt, Length(Bytes));
    if Length(Bytes) > 0 then
      Move(Bytes[0], Inhalt[1], Length(Bytes));
    AssertTrue(Pos('1 CHAR ANSI', Inhalt) > 0);
    AssertTrue('ANSI-Ausgabe enthaelt CP1252-Umlaut',
      Pos('M' + #$FC + 'ller Meier', Inhalt) > 0);
  finally
    if Module <> nil then Module.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TGedcomExportTests.ExportVorfahren;
var
  Root, Tenant, Datei, Inhalt, Fehler: string;
  Module: TDataModule2;
  Optionen: TAHW52GedcomExportOptionen;
  Stream: TFileStream;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52GedcomVorfahren-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  Datei := IncludeTrailingPathDelimiter(Root) + 'vorfahren.ged';
  CreateSyntheticTenant(Tenant);
  Module := nil;
  try
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Optionen := Default(TAHW52GedcomExportOptionen);
    Optionen.Umfang := gguVorfahren;
    Optionen.Proband := 30;
    Optionen.Generationen := 3;
    Optionen.Utf8 := True;
    AssertTrue(Fehler, SchreibeKonfigurierteGedcomDatei(Module, Datei,
      Optionen, Fehler));
    Inhalt := '';
    Stream := TFileStream.Create(Datei, fmOpenRead or fmShareDenyNone);
    try
      SetLength(Inhalt, Stream.Size);
      if Stream.Size > 0 then
        Stream.ReadBuffer(Inhalt[1], Stream.Size);
    finally
      Stream.Free;
    end;
    AssertTrue(Pos('0 @I1@ INDI', Inhalt) > 0);
    AssertTrue(Pos('0 @I2@ INDI', Inhalt) > 0);
    AssertTrue(Pos('0 @I3@ INDI', Inhalt) > 0);
    AssertFalse('Nur Vorfahren, nicht die ganze Personentabelle',
      Pos('0 @I4@ INDI', Inhalt) > 0);
    AssertTrue('Elternfamilie', Pos('0 @F1@ FAM', Inhalt) > 0);
    AssertTrue(Pos('1 HUSB @I2@', Inhalt) > 0);
    AssertTrue(Pos('1 WIFE @I3@', Inhalt) > 0);
    AssertTrue(Pos('1 CHIL @I1@', Inhalt) > 0);
    AssertTrue(Pos('1 FAMC @F1@', Inhalt) > 0);
    AssertTrue(Pos('1 FAMS @F1@', Inhalt) > 0);
    AssertTrue(Pos('1 MARR', Inhalt) > 0);
    AssertTrue(Pos('2 DATE 12 MAY 1925', Inhalt) > 0);
    AssertTrue(Pos('0 TRLR', Inhalt) > 0);
  finally
    if Module <> nil then Module.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TGedcomExportTests.DialogeStreamenReferenzKomponenten;
var
  UmfangForm: TForm26;
  ParameterForm: TOKBottomDlg1;
begin
  Application.Initialize;
  UmfangForm := TForm26.Create(nil);
  try
    AssertNotNull('grpUmfang', UmfangForm.FindComponent('grpUmfang'));
    AssertNotNull('radVorfahren', UmfangForm.FindComponent('radVorfahren'));
    AssertNotNull('radNachfahren', UmfangForm.FindComponent('radNachfahren'));
    AssertNotNull('radAllePersonen',
      UmfangForm.FindComponent('radAllePersonen'));
    AssertNotNull('sbtNichtsDergleichen',
      UmfangForm.FindComponent('sbtNichtsDergleichen'));
    UmfangForm.FormActivate(nil);
    AssertFalse(UmfangForm.radVorfahren.Checked);
    AssertFalse(UmfangForm.radNachfahren.Checked);
    AssertFalse(UmfangForm.radAllePersonen.Checked);
    UmfangForm.radVorfahrenClick(nil);
    AssertEquals(Ord(gguVorfahren), Ord(UmfangForm.Umfang));
    AssertEquals(mrOk, UmfangForm.ModalResult);
    UmfangForm.sbtNichtsDergleichenClick(nil);
    AssertEquals(mrCancel, UmfangForm.ModalResult);
  finally
    UmfangForm.Free;
  end;
  ParameterForm := TOKBottomDlg1.Create(nil);
  try
    AssertNotNull('edtName', ParameterForm.FindComponent('edtName'));
    AssertNotNull('edtVorname', ParameterForm.FindComponent('edtVorname'));
    AssertNotNull('edtWert3', ParameterForm.FindComponent('edtWert3'));
    AssertNotNull('edtWert4', ParameterForm.FindComponent('edtWert4'));
    AssertNotNull('edtWert5', ParameterForm.FindComponent('edtWert5'));
    AssertNotNull('edtWert6', ParameterForm.FindComponent('edtWert6'));
    AssertNotNull('radANSI', ParameterForm.FindComponent('radANSI'));
    AssertNotNull('radUTF8', ParameterForm.FindComponent('radUTF8'));
    AssertNotNull('radUnicode', ParameterForm.FindComponent('radUnicode'));
    AssertNotNull('chkTexteausschliessen',
      ParameterForm.FindComponent('chkTexteausschliessen'));
    ParameterForm.FormShow(nil);
    AssertTrue(ParameterForm.radUTF8.Checked);
    AssertTrue(ParameterForm.Utf8);
    ParameterForm.radANSI.Checked := True;
    AssertFalse(ParameterForm.Utf8);
    ParameterForm.edtName.Text := 'Erika';
    ParameterForm.edtVorname.Text := 'Muster';
    AssertEquals('Erika', string(ParameterForm.Absender.Name));
    AssertEquals('Muster', string(ParameterForm.Absender.Vorname));
    ParameterForm.sbtAbbruchClick(nil);
    AssertEquals(mrCancel, ParameterForm.ModalResult);
  finally
    ParameterForm.Free;
  end;
end;

procedure TGedcomExportTests.HauptfensterMenueUndExport;
var
  Root, Tenant, Datei, Fehler: string;
  Main: TAHNHauptfenster;
  Item: TMenuItem;
  Optionen: TAHW52GedcomExportOptionen;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52GedcomHauptfenster-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  Datei := IncludeTrailingPathDelimiter(Root) + 'haupt.ged';
  CreateSyntheticTenant(Tenant);
  Main := nil;
  try
    Main := TAHNHauptfenster.Create(nil);
    Item := Main.FindComponent('GedcomDateischreiben1') as TMenuItem;
    AssertNotNull('GedcomDateischreiben1', Item);
    AssertEquals('Gedcom-Datei schreiben', Item.Caption);
    AssertTrue('GedcomDateischreiben1 hat Handler', Assigned(Item.OnClick));
    AssertFalse('GedcomDateischreiben1 ohne Mandant deaktiviert',
      Item.Enabled);
    Main.SwitchTenant(Tenant);
    AssertTrue('GedcomDateischreiben1 mit Mandant aktiv', Item.Enabled);
    Optionen := Default(TAHW52GedcomExportOptionen);
    Optionen.Umfang := gguAlle;
    Optionen.Utf8 := True;
    AssertTrue(Fehler, Main.GedcomExportieren(Datei, Optionen, Fehler));
    AssertTrue('GEDCOM-Datei geschrieben', FileExists(Datei));
    Main.CloseTenant;
    AssertFalse('GedcomDateischreiben1 nach Schliessen deaktiviert',
      Item.Enabled);
  finally
    if Main <> nil then
    begin
      Main.CloseTenant;
      Main.Free;
    end;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

initialization
  RegisterTest(TGedcomExportTests);

end.
