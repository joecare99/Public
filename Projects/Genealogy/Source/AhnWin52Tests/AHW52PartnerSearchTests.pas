unit AHW52PartnerSearchTests;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52PartnerSearch = class(TTestCase)
  published
    procedure TestPartnersucheRulesAndZeile;
    procedure TestConfiguredTenantPartnerSearch;
    procedure TestMainWindowPartnerSearchMenuAndAction;
  end;

implementation

uses
  Classes, SysUtils, DB, Forms, Menus, Controls, Dialogs,
  AHNPersonenDaten, AHNWinModel, AHNAnzeigeVM,
  GenealogyDataModuleAccess, AHNDatenmodul, DBParadoxRecordEncoder,
  DBParadoxTableFileBuilder, AHNHauptfenster, AHNBearbeiten;

type
  TSyntheticRow = array of string;
  TSyntheticRows = array of TSyntheticRow;

  TPartnerProbe = class
  public
    Anzahl: Integer;
    Letzte: TPartnersucheDaten;
    Nummern: string;
    procedure Empfangen(const ADaten: TPartnersucheDaten);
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

procedure TPartnerProbe.Empfangen(const ADaten: TPartnersucheDaten);
begin
  Inc(Anzahl);
  Letzte := ADaten;
  if Nummern <> '' then Nummern := Nummern + ';';
  Nummern := Nummern + IntToStr(ADaten.Nummer);
end;

function KeinPartnersucheMann(const ASuche, AName,
  AGeschlecht: string): Boolean;
begin
  if (ASuche = ASuche) and (AName = AName) and (AGeschlecht = AGeschlecht) then ;
  Result := False;
end;

function KeinPartnersucheVorname(const ASuche, AVorname: string): Boolean;
begin
  if (ASuche = ASuche) and (AVorname = AVorname) then ;
  Result := False;
end;

function NewPersonRow: TSyntheticRow;
begin
  Result := nil;
  SetLength(Result, 44);
end;

function MakePersonRow(ANummer: Integer; const AName, AVorname, AGender,
  AGebjahr, ATaufjahr: string): TSyntheticRow;
begin
  Result := NewPersonRow;
  Result[0] := IntToStr(ANummer);
  Result[1] := '0';
  Result[2] := '0';
  Result[3] := AName;
  Result[4] := AVorname;
  Result[5] := AVorname;
  Result[6] := AGender;
  Result[7] := 'rk';
  Result[8] := 'Beruf';
  Result[11] := AGebjahr;
  Result[12] := 'Bonn';
  Result[15] := ATaufjahr;
  Result[16] := 'Bonn';
  Result[18] := 'Bonn';
  Result[33] := 'N';
  Result[34] := AName;
  Result[35] := '';
  Result[36] := 'rk';
  Result[37] := 'Hof';
  Result[38] := 'Hauptstr. 1';
  Result[40] := '53111';
  Result[41] := 'Bonn';
  Result[43] := '30';
end;

function NewMarriageRow: TSyntheticRow;
begin
  Result := nil;
  SetLength(Result, 23);
end;

function MakeMarriageRow(ANummer, AEpnum: Integer; const AHjahr, ASajahr,
  AVerbind: string): TSyntheticRow;
begin
  Result := NewMarriageRow;
  Result[0] := '';
  Result[1] := IntToStr(ANummer);
  Result[2] := IntToStr(AEpnum);
  Result[5] := AHjahr;
  Result[10] := ASajahr;
  Result[13] := AVerbind;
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

procedure CreateSyntheticPartnerTenant(const ATenant: string);
var
  PersonTypes: array[0..43] of Byte;
  MarriageTypes: array[0..22] of Byte;
  PlaceTypes: array[0..12] of Byte;
  PersonRows, MarriageRows, PlaceRows: TSyntheticRows;
  Row: TSyntheticRow;
  I: Integer;
begin
  if not ForceDirectories(ATenant) then
    raise Exception.Create('Could not create synthetic partner-search tenant.');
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
  SetLength(PersonRows, 5);
  PersonRows[0] := MakePersonRow(10, 'Mueller', 'Paul', 'M', '1880', '1881');
  PersonRows[1] := MakePersonRow(20, 'Schmidt', 'Anna', 'W', '1882', '1883');
  PersonRows[2] := MakePersonRow(30, 'Schmidt', 'Berta', 'W', '1884', '1885');
  PersonRows[3] := MakePersonRow(40, 'Mueller', 'Karl', 'M', '1879', '1880');
  PersonRows[4] := MakePersonRow(50, 'Lehmann', 'Clara', 'W', '1886', '1887');

  MarriageRows := nil;
  SetLength(MarriageRows, 3);
  MarriageRows[0] := MakeMarriageRow(10, 20, '1910', '', 'Ehes');
  MarriageRows[1] := MakeMarriageRow(10, 30, '1920', '1925', 'Ehes');
  MarriageRows[2] := MakeMarriageRow(40, 50, '1905', '', 'Verbindung');

  PlaceRows := nil;
  SetLength(PlaceRows, 1);
  Row := nil;
  SetLength(Row, 13);
  Row[0] := 'Bonn';
  Row[1] := '53111';
  Row[2] := 'Deutschland';
  Row[9] := 'BN';
  Row[10] := '7.10';
  Row[11] := '50.73';
  Row[12] := 'JO30';
  PlaceRows[0] := Row;

  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'AWD.DB',
    'SyntheticPartnerPerson', PersonFieldNames, PersonTypes,
    PersonFieldWidths, 0, PersonRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'MRG.DB',
    'SyntheticPartnerMarriage', MarriageFieldNames, MarriageTypes,
    MarriageFieldWidths, 0, MarriageRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'LOC.db',
    'SyntheticPartnerPlace', PlaceFieldNames, PlaceTypes, PlaceFieldWidths, 0,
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

procedure TTestAHW52PartnerSearch.TestPartnersucheRulesAndZeile;
var
  Daten: TPartnersucheDaten;
  Zeile: TVerwandtenRasterzeile;
begin
  AssertTrue(TAHNWinModel.PasstPartnersucheMann('name', 'EinName', 'M'));
  AssertFalse(TAHNWinModel.PasstPartnersucheMann('name', 'EinName', 'm'));
  AssertFalse(TAHNWinModel.PasstPartnersucheMann('fehlt', 'EinName', 'M'));
  AssertTrue(TAHNWinModel.PasstPartnersucheVorname('anna', 'JoAnna'));
  AssertFalse(TAHNWinModel.PasstPartnersucheVorname('anna', 'Berta'));
  AssertTrue(PartnersucheMann('name', 'EinName', 'M'));
  AssertFalse(PartnersucheVorname('anna', 'Berta'));

  Daten := Default(TPartnersucheDaten);
  Daten.Nummer := 42;
  Daten.Name := 'Muster';
  Daten.Vornamen := 'Anna';
  Daten.Familienname := 'Schmidt';
  Daten.Gebjahr := '';
  Daten.Taufjahr := '1900';
  Daten.Stjahr := '';
  Daten.Begjahr := '1980';
  Daten.Verbindung := 'Ehes';
  Daten.HJahr := '1920';
  Zeile := TAnzeigeViewModel.PartnersucheZeile(Daten);
  AssertEquals(42, Zeile.Nummer);
  AssertEquals('42', Zeile.Spalte[0]);
  AssertEquals('Muster, Anna v: Schmidt', Zeile.Spalte[1]);
  AssertEquals('(1900-1980)', Zeile.Spalte[2]);
  AssertEquals('ooK 1920', Zeile.Spalte[3]);

  Daten.Gebjahr := '1899';
  Daten.Stjahr := '1900';
  Daten.Begjahr := '1981';
  Daten.Sajahr := '1925';
  Zeile := TAnzeigeViewModel.PartnersucheZeile(Daten);
  AssertEquals('(1899-1900)', Zeile.Spalte[2]);
  AssertEquals('ooS 1925', Zeile.Spalte[3]);

  Daten.Sajahr := '';
  Daten.Verbindung := 'Verbindung';
  Daten.HJahr := '1911';
  Zeile := TAnzeigeViewModel.PartnersucheZeile(Daten);
  AssertEquals('o-o 1911', Zeile.Spalte[3]);
end;

procedure TTestAHW52PartnerSearch.TestConfiguredTenantPartnerSearch;
var
  Root, Tenant: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Selection: TDataSource;
  Probe: TPartnerProbe;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52PartnerSearch-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticPartnerTenant(Tenant);
  Module := nil;
  Adapter := nil;
  Probe := TPartnerProbe.Create;
  try
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Selection := Module.OpenConfiguredPersonSelection;
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    Adapter.SelectPersonNumber(30);
    AssertEquals(30, Adapter.AktuellePersonNummer);
    AssertEquals(30, Selection.DataSet.FieldByName('Nummer').AsInteger);

    Adapter.BereitePartnersucheVor;
    Adapter.DurchlaufePartnersuche('mueller', 'ann', @Probe.Empfangen,
      @PartnersucheMann, @PartnersucheVorname);
    AssertEquals(1, Probe.Anzahl);
    AssertEquals('20', Probe.Nummern);
    AssertEquals(20, Probe.Letzte.Nummer);
    AssertEquals('Schmidt', Probe.Letzte.Name);
    AssertEquals('Anna', Probe.Letzte.Vornamen);
    AssertEquals('1882', Probe.Letzte.Gebjahr);
    AssertEquals('1883', Probe.Letzte.Taufjahr);
    AssertEquals('1910', Probe.Letzte.HJahr);
    AssertEquals('', Probe.Letzte.SaJahr);
    AssertEquals('Ehes', Probe.Letzte.Verbindung);

    Adapter.DurchlaufePartnersuche('mueller', 'fehlt', @Probe.Empfangen,
      @PartnersucheMann, @PartnersucheVorname);
    Adapter.DurchlaufePartnersuche('mueller', 'ann', @Probe.Empfangen,
      @KeinPartnersucheMann, @PartnersucheVorname);
    Adapter.DurchlaufePartnersuche('mueller', 'ann', @Probe.Empfangen,
      @PartnersucheMann, @KeinPartnersucheVorname);
    AssertEquals(1, Probe.Anzahl);

    Adapter.DurchlaufePartnersuche('mueller', 'ber', @Probe.Empfangen,
      @PartnersucheMann, @PartnersucheVorname);
    AssertEquals(2, Probe.Anzahl);
    AssertEquals('20;30', Probe.Nummern);
    AssertEquals(30, Probe.Letzte.Nummer);
    AssertEquals('1925', Probe.Letzte.SaJahr);

    Adapter.SchliessePartnersucheAb(30);
    AssertEquals(30, Selection.DataSet.FieldByName('Nummer').AsInteger);
  finally
    Adapter := nil;
    if Module <> nil then Module.Free;
    Probe.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52PartnerSearch.TestMainWindowPartnerSearchMenuAndAction;
var
  Root, Tenant: string;
  Main: TAHNHauptfenster;
  Item: TMenuItem;
  EditFrame: TBearbeitenFrame;
  Data: TDataSet;
  Number: Integer;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52PartnerSearchMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticPartnerTenant(Tenant);
  Main := nil;
  try
    Main := TAHNHauptfenster.Create(nil);
    Item := Main.FindComponent('Partnersuche1') as TMenuItem;
    AssertNotNull(Item);
    AssertEquals('Partnersuche', Item.Caption);
    AssertEquals('Suchen1', Item.Parent.Name);
    AssertTrue(Assigned(Item.OnClick));
    AssertFalse('Partner search must be disabled without a tenant.',
      Item.Enabled);

    Main.SwitchTenant(Tenant);
    AssertTrue('Partner search must be enabled with a tenant.', Item.Enabled);
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    AssertNotNull(EditFrame);
    Data := EditFrame.dbeVornamen.DataSource.DataSet;
    AssertTrue(Data.Locate('Nummer', 30, []));
    AssertEquals(30, Data.FieldByName('Nummer').AsInteger);

    Main.PartnersucheAusfuehren('Mueller', 'ann');
    AssertEquals('The current person must stay selected.', 30,
      Data.FieldByName('Nummer').AsInteger);
    AssertTrue('The partner-search result grid must be visible.',
      EditFrame.grdListe.Visible);
    AssertEquals(3, EditFrame.grdListe.RowCount);
    AssertEquals('"ann Mueller"', EditFrame.grdListe.Cells[1, 0]);
    AssertEquals('20', EditFrame.grdListe.Cells[0, 2]);
    AssertEquals('Schmidt, Anna', EditFrame.grdListe.Cells[1, 2]);
    AssertEquals('(1882-)', EditFrame.grdListe.Cells[2, 2]);
    AssertEquals('ooK 1910', EditFrame.grdListe.Cells[3, 2]);
    AssertTrue(EditFrame.ListenSprungnummer(2, Number));
    AssertEquals(20, Number);

    Main.PartnersucheAusfuehren('Mueller', 'xyz');
    AssertEquals('The current person must stay selected after no hits.', 30,
      Data.FieldByName('Nummer').AsInteger);
    AssertEquals(2, EditFrame.grdListe.RowCount);
    AssertEquals('"xyz Mueller"', EditFrame.grdListe.Cells[1, 0]);
    AssertEquals('nichts gefunden', EditFrame.grdListe.Cells[2, 1]);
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
  RegisterTest(TTestAHW52PartnerSearch);
end.
