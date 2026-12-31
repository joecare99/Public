unit AHW52VerwandtschaftTests;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52Verwandtschaft = class(TTestCase)
  published
    procedure TestSpeicherQuelleUndGemeinsameVorfahren;
    procedure TestConfiguredTenantVerwandtschaft;
    procedure TestForm3Suchdialog;
    procedure TestHauptfensterVerwandtschaftAblauf;
  end;

implementation

uses
  Classes, SysUtils, Forms, Controls, DB, Menus, Dialogs, ComCtrls,
  AHNVerwandtschaftsPruefung, AHNVerwandtschaftsQuelle,
  AHNAuswahlVM, AHNGrafikoptionen,
  GenealogyDataModuleAccess, AHNDatenmodul, DBParadoxRecordEncoder,
  DBParadoxTableFileBuilder, AHNHauptfenster, AHNSuche,
  AHNImportExport, AHNBearbeiten;

type
  TSyntheticRow = array of string;
  TSyntheticRows = array of TSyntheticRow;

  TTestHauptfenster = class(TAHNHauptfenster)
  public
    Meldungen: string;
    SuchdialogAufrufe: Integer;
  protected
    procedure OeffneSuchdialog; override;
    procedure ZeigeVerwandtschaftsMeldung(const AText: string); override;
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

procedure TTestHauptfenster.OeffneSuchdialog;
begin
  Inc(SuchdialogAufrufe);
end;

procedure TTestHauptfenster.ZeigeVerwandtschaftsMeldung(
  const AText: string);
begin
  if Meldungen <> '' then Meldungen := Meldungen + #10;
  Meldungen := Meldungen + AText;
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

function MakePerson(ANummer, AVater, AMutter: Integer; const AName,
  AVorname, AGeschlecht, AGebjahr: string): TSyntheticRow;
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
  Result[12] := 'Bonn';
  Result[15] := AGebjahr;
  Result[18] := 'Bonn';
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
  PersonRows, MarriageRows, PlaceRows: TSyntheticRows;
  Row: TSyntheticRow;
  I: Integer;
begin
  if not ForceDirectories(ATenant) then
    raise Exception.Create('Could not create synthetic related-person tenant.');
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
  PersonRows[0] := MakePerson(10, 0, 0, 'Vater', 'Karl', 'M', '1900');
  PersonRows[1] := MakePerson(20, 0, 0, 'Mutter', 'Maria', 'W', '1901');
  PersonRows[2] := MakePerson(30, 10, 20, 'KindA', 'Anna', 'W', '1930');
  PersonRows[3] := MakePerson(40, 10, 20, 'KindB', 'Berta', 'W', '1932');
  PersonRows[4] := MakePerson(50, 0, 0, 'Fremd', 'Fritz', 'M', '1910');
  PersonRows[5] := MakePerson(60, 30, 0, 'Enkel', 'Emil', 'M', '1955');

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
    'SyntheticRelatedPerson', PersonFieldNames, PersonTypes,
    PersonFieldWidths, 0, PersonRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'MRG.DB',
    'SyntheticRelatedMarriage', MarriageFieldNames, MarriageTypes,
    MarriageFieldWidths, 0, MarriageRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'LOC.db',
    'SyntheticRelatedPlace', PlaceFieldNames, PlaceTypes, PlaceFieldWidths,
    0, PlaceRows);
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

procedure TTestAHW52Verwandtschaft.TestSpeicherQuelleUndGemeinsameVorfahren;
var
  Personen: TAHW52VerwandtschaftsPersonen;
  Ehen: TAHW52VerwandtschaftsEhen;
  Quelle: TAHW52VerwandtschaftsQuelle;
  Person: TVerwandtschaftPerson;
  Anzeige: TVerwandtschaftAnzeigePerson;
begin
  Personen := nil;
  SetLength(Personen, 5);
  Personen[0].Nummer := 1; Personen[0].Vater := 0; Personen[0].Mutter := 0;
  Personen[1].Nummer := 2; Personen[1].Vater := 0; Personen[1].Mutter := 0;
  Personen[2].Nummer := 3; Personen[2].Vater := 1; Personen[2].Mutter := 2;
  Personen[3].Nummer := 4; Personen[3].Vater := 1; Personen[3].Mutter := 2;
  Personen[4].Nummer := 5; Personen[4].Vater := 0; Personen[4].Mutter := 0;
  Ehen := nil;
  SetLength(Ehen, 2);
  Ehen[0].Nummer := 1; Ehen[0].Epnum := 2;
  Ehen[1].Nummer := 1; Ehen[1].Epnum := 99;
  Quelle := TAHW52VerwandtschaftsQuelle.Create(Personen, Ehen);
  try
    AssertTrue(Quelle.SuchePerson(3, Person));
    AssertEquals(3, Person.Nummer);
    AssertEquals(1, Person.Vater);
    AssertEquals(2, Person.Mutter);
    AssertFalse(Quelle.SuchePerson(77, Person));
    AssertTrue(Quelle.SucheVerbindungen(1));
    AssertTrue(Quelle.VerbindungVerfuegbar);
    AssertEquals(1, Quelle.VerbindungsPerson);
    AssertEquals(2, Quelle.VerbindungsPartner);
    Quelle.NaechsteVerbindung;
    AssertTrue(Quelle.VerbindungVerfuegbar);
    AssertEquals(99, Quelle.VerbindungsPartner);
    Quelle.NaechsteVerbindung;
    AssertFalse(Quelle.VerbindungVerfuegbar);
    AssertTrue(HabenGemeinsameVorfahren(Quelle, 3, 4));
    AssertTrue(HabenGemeinsameVorfahren(Quelle, 1, 3));
    AssertFalse(HabenGemeinsameVorfahren(Quelle, 3, 5));
  finally
    Quelle.Free;
  end;
  Anzeige := Default(TVerwandtschaftAnzeigePerson);
  Anzeige.Nummer := 3;
  Anzeige.Name := 'KindA';
  Anzeige.Vornamen := 'Anna';
  Anzeige.Geburtsjahr := '1930';
  AssertEquals('KindA Anna * 1930 [DS: 3]',
    FormatiereVerwandtschaftsperson(Anzeige));
  Anzeige.Geburtsjahr := '';
  Anzeige.Taufjahr := '1931';
  AssertEquals('KindA Anna ~ 1931 [DS: 3]',
    FormatiereVerwandtschaftsperson(Anzeige));
  AssertEquals('Müller', TAuswahlViewModel.Namensteil('müller'));
end;

procedure TTestAHW52Verwandtschaft.TestConfiguredTenantVerwandtschaft;
var
  Root, Tenant: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Person: TVerwandtschaftAnzeigePerson;
  ListSource: TDataSource;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52Verwandtschaft-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticTenant(Tenant);
  Module := nil;
  Adapter := nil;
  try
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    ListSource := Module.OpenConfiguredPersonList;
    Adapter := CreateGenealogyDataModuleAdapter(Module);

    AssertTrue(Adapter.LeseVerwandtschaftAnzeigePerson(30, Person));
    AssertEquals(30, Person.Nummer);
    AssertEquals('KindA', Person.Name);
    AssertEquals('Anna', Person.Vornamen);
    AssertEquals('1930', Person.Geburtsjahr);
    AssertFalse(Adapter.LeseVerwandtschaftAnzeigePerson(999, Person));
    AssertEquals(6, Adapter.VerwandtschaftspersonenAnzahl);
    AssertTrue(Adapter.SindBlutsverwandte(30, 40));
    AssertTrue(Adapter.SindBlutsverwandte(30, 60));
    AssertTrue(Adapter.SindBlutsverwandte(40, 60));
    AssertFalse(Adapter.SindBlutsverwandte(30, 50));

    Module.SucheAuswahlNummer(40);
    AssertEquals(40, ListSource.DataSet.FieldByName('Nummer').AsInteger);
    Module.SucheAuswahlNamen('geba', 'KindA', 'Anna');
    AssertEquals(30, ListSource.DataSet.FieldByName('Nummer').AsInteger);
  finally
    Adapter := nil;
    if Module <> nil then Module.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52Verwandtschaft.TestForm3Suchdialog;
var
  Root, Tenant: string;
  Module: TDataModule2;
  ListSource: TDataSource;
  Form: TForm3;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52VerwandtschaftForm3-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticTenant(Tenant);
  Module := nil;
  Form := nil;
  try
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    ListSource := Module.OpenConfiguredPersonList;
    Form := TForm3.Create(nil);
    Form.BindeDaten(Module);
    AssertNotNull(Form.edtNameOderNummer);
    AssertNotNull(Form.edtVornamen);
    AssertNotNull(Form.btnSuchen);
    AssertNotNull(Form.bbtSchonGefunden);
    AssertEquals('Name oder Nummer eingeben',
      Form.edtNameOderNummer.TextHint);
    AssertEquals('Vorname (optional)', Form.edtVornamen.TextHint);
    AssertEquals('suchen', Form.btnSuchen.Caption);
    AssertEquals('schon gefunden', Form.bbtSchonGefunden.Caption);

    AHNGrafikoptionen.gModus := 'Verw';
    Form.edtNameOderNummer.Text := 'KindB';
    Form.edtVornamen.Text := '';
    Form.btnSuchenClick(nil);
    AssertEquals(40, ListSource.DataSet.FieldByName('Nummer').AsInteger);

    Module.SucheAuswahlNummer(30);
    AssertEquals(30, ListSource.DataSet.FieldByName('Nummer').AsInteger);
    Form.edtNameOderNummer.Text := '40';
    Form.edtNameOderNummerExit(nil);
    AssertEquals(40, ListSource.DataSet.FieldByName('Nummer').AsInteger);

    Form.ModalResult := mrNone;
    Form.bbtSchonGefundenClick(nil);
    AssertEquals(mrAbort, Form.ModalResult);
    AHNGrafikoptionen.gModus := '';
    Form.ModalResult := mrNone;
    Form.bbtSchonGefundenClick(nil);
    AssertEquals(mrCancel, Form.ModalResult);
  finally
    AHNGrafikoptionen.gModus := '';
    Form.Free;
    if Module <> nil then Module.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52Verwandtschaft.TestHauptfensterVerwandtschaftAblauf;
var
  Root, Tenant: string;
  Main: TTestHauptfenster;
  Item: TMenuItem;
  Tab: TTabSheet;
  Frame: TSucheFrame;
  EditFrame: TBearbeitenFrame;
  Data: TDataSet;
  Key: Word;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52VerwandtschaftMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticTenant(Tenant);
  Main := nil;
  try
    Main := TTestHauptfenster.Create(nil);
    Item := Main.FindComponent('Verwandtschaft1') as TMenuItem;
    AssertNotNull(Item);
    AssertEquals('Verwandtschaft', Item.Caption);
    AssertEquals('Suchen1', Item.Parent.Name);
    AssertTrue(Assigned(Item.OnClick));
    AssertFalse(Item.Enabled);

    Main.SwitchTenant(Tenant);
    AssertTrue(Item.Enabled);
    Tab := Main.FindComponent('TabSheet7') as TTabSheet;
    Frame := Main.FindComponent('SucheFrame') as TSucheFrame;
    AssertNotNull(Tab);
    AssertNotNull(Frame);
    AssertTrue(Frame.Parent = Tab);
    AssertFalse(Tab.TabVisible);
    AssertEquals(6, Tab.ImageIndex);
    AssertEquals(9, Frame.grdSuchtreffer.Columns.Count);
    AssertNotNull(Frame.dscSuche.DataSet);

    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    AssertNotNull(EditFrame);
    Data := EditFrame.dbeVornamen.DataSource.DataSet;
    AssertTrue(Data.Locate('Nummer', 30, []));
    AssertEquals(30, Data.FieldByName('Nummer').AsInteger);

    Item.OnClick(Item);
    AssertEquals(1, Main.SuchdialogAufrufe);
    AssertTrue(Tab.TabVisible);
    AssertEquals('Verw', AHNGrafikoptionen.gModus);
    AssertEquals('Ist KINDA Anna blutsverwandt mit:',
      Frame.lblSuchTitel.Caption);

    AssertTrue(Frame.dscSuche.DataSet.Locate('Nummer', 40, []));
    Frame.grdSuchtrefferDblClick(Frame.grdSuchtreffer);
    AssertTrue(Pos('KindA Anna * 1930 [DS: 30]', Main.Meldungen) > 0);
    AssertTrue(Pos('KindB Berta * 1932 [DS: 40]', Main.Meldungen) > 0);
    AssertTrue(Pos('sind blutsverwandt.', Main.Meldungen) > 0);
    AssertFalse(Tab.TabVisible);
    AssertEquals('', AHNGrafikoptionen.gModus);
    AssertEquals(30, Data.FieldByName('Nummer').AsInteger);

    Main.Meldungen := '';
    AssertFalse(Main.VerwandtschaftPruefen(50));
    AssertTrue(Pos('sind nicht blutsverwandt.', Main.Meldungen) > 0);
    AssertEquals(30, Data.FieldByName('Nummer').AsInteger);

    Main.Meldungen := '';
    AssertFalse(Main.VerwandtschaftPruefen(999));
    AssertEquals('Datensatz-Nummer nicht vorhanden', Main.Meldungen);

    Main.Meldungen := '';
    AssertFalse(Main.VerwandtschaftPruefen(30));
    AssertEquals('Die beiden Personen sind identisch.', Main.Meldungen);

    Main.Meldungen := '';
    AssertTrue(Main.VerwandtschaftPruefen(60));
    AssertTrue(Pos('Enkel Emil * 1955 [DS: 60]', Main.Meldungen) > 0);
    AssertTrue(Pos('sind blutsverwandt.', Main.Meldungen) > 0);

    Item.OnClick(Item);
    AssertTrue(Tab.TabVisible);
    Key := 27;
    Frame.grdSuchtrefferKeyDown(Frame.grdSuchtreffer, Key, []);
    AssertEquals(0, Key);
    AssertFalse(Tab.TabVisible);
    AssertEquals('', AHNGrafikoptionen.gModus);
  finally
    AHNGrafikoptionen.gModus := '';
    if Main <> nil then
    begin
      Main.CloseTenant;
      Main.Free;
    end;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

initialization
  RegisterTest(TTestAHW52Verwandtschaft);
end.
