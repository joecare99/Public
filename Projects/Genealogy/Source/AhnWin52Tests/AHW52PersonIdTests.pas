unit AHW52PersonIdTests;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52PersonId = class(TTestCase)
  published
    procedure TestIDNummernRules;
    procedure TestConfiguredTenantIDActions;
    procedure TestConfiguredTenantIDRollbackOnRuleFailure;
    procedure TestConfiguredTenantIDRejectsInvalidRuleAndOverlongID;
    procedure TestConfiguredTenantIDWriteRejectedWhenReadOnly;
    procedure TestMainWindowIDMenuAndAction;
  end;

implementation

uses
  Classes, SysUtils, DB, Forms, Menus, Controls, Dialogs,
  {$IFDEF UNIX}BaseUnix,{$ENDIF}
  AHNPersonenDaten, AHNListenFortschrittVertrag, AHNPersonenNummern,
  GenealogyDataModuleAccess, AHNDatenmodul, DBParadoxRecordEncoder,
  DBParadoxTableFileBuilder, AHNHauptfenster, AHNBearbeiten;

type
  TSyntheticRow = array of string;
  TSyntheticRows = array of TSyntheticRow;

  TIDProbe = class
  public
    ID, Nummer: string;
    function Lesen(AFeld: TIDNummernFeld): string;
  end;

  TProgressProbe = class
  public
    Werte: string;
    procedure Fortschritt(ANummer: Integer);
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

var
  GFailingIDRuleCalls: Integer;

function TIDProbe.Lesen(AFeld: TIDNummernFeld): string;
begin
  case AFeld of
    idfID: Result := ID;
    idfNummer: Result := Nummer;
  else
    Result := '';
  end;
end;

procedure TProgressProbe.Fortschritt(ANummer: Integer);
begin
  Werte := Werte + IntToStr(ANummer) + ';';
end;

function FailingIDRule(AAktion: TIDNummernAktion;
  ALesen: TIDNummernLesen): string;
begin
  Inc(GFailingIDRuleCalls);
  if GFailingIDRuleCalls = 2 then
    raise Exception.Create('Injected ID rule failure.');
  if AAktion = inaLoeschen then Exit('');
  Result := ALesen(idfID) + '-' + ALesen(idfNummer);
end;

function OverlongIDRule(AAktion: TIDNummernAktion;
  ALesen: TIDNummernLesen): string;
begin
  if (AAktion = AAktion) and (ALesen = ALesen) then ;
  Result := '12345678901';
end;

function NewPersonRow: TSyntheticRow;
begin
  Result := nil;
  SetLength(Result, 44);
end;

function SyntheticPerson10: TSyntheticRow;
begin
  Result := NewPersonRow;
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
  Result[35] := 'ALT';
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
  Result := NewPersonRow;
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
  Result[35] := '';
  Result[37] := 'Lindenhof';
  Result[38] := 'Dorfstr. 2';
  Result[40] := '10115';
  Result[41] := 'Berlin';
  Result[43] := '72';
end;

function SyntheticPerson30: TSyntheticRow;
begin
  Result := NewPersonRow;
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
  Result[35] := 'X';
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

procedure CreateSyntheticIDTenant(const ATenant: string);
var
  PersonTypes: array[0..43] of Byte;
  MarriageTypes: array[0..22] of Byte;
  PlaceTypes: array[0..12] of Byte;
  PersonRows, MarriageRows, PlaceRows: TSyntheticRows;
  Row: TSyntheticRow;
  I: Integer;
begin
  if not ForceDirectories(ATenant) then
    raise Exception.Create('Could not create synthetic ID tenant.');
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
  SetLength(MarriageRows, 2);
  Row := nil;
  SetLength(Row, 23);
  Row[0] := '';
  Row[1] := '10';
  Row[2] := '20';
  Row[13] := 'Eheschliessung';
  MarriageRows[0] := Row;
  Row := nil;
  SetLength(Row, 23);
  Row[0] := '';
  Row[1] := '20';
  Row[2] := '10';
  Row[13] := 'Eheschliessung';
  MarriageRows[1] := Row;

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
    'SyntheticIDPerson', PersonFieldNames, PersonTypes, PersonFieldWidths,
    0, PersonRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'MRG.DB',
    'SyntheticIDMarriage', MarriageFieldNames, MarriageTypes,
    MarriageFieldWidths, 0, MarriageRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'LOC.db',
    'SyntheticIDPlace', PlaceFieldNames, PlaceTypes, PlaceFieldWidths, 0,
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

procedure SetTenantReadOnly(const AFileName: string; AReadOnly: Boolean);
{$IFDEF WINDOWS}
var
  Attributes: Integer;
{$ENDIF}
begin
  {$IFDEF WINDOWS}
  Attributes := FileGetAttr(AFileName);
  if Attributes < 0 then
    raise Exception.Create('Could not read file attributes.');
  if AReadOnly then
    Attributes := Attributes or SysUtils.faReadOnly
  else
    Attributes := Attributes and not SysUtils.faReadOnly;
  if FileSetAttr(AFileName, Attributes) <> 0 then
    raise Exception.Create('Could not set file attributes.');
  {$ELSE}
  if AReadOnly then
  begin
    if fpChmod(PChar(AFileName), &444) <> 0 then
      raise Exception.Create('Could not set file mode.');
  end
  else if fpChmod(PChar(AFileName), &644) <> 0 then
    raise Exception.Create('Could not restore file mode.');
  {$ENDIF}
end;

procedure TTestAHW52PersonId.TestIDNummernRules;
var
  Probe: TIDProbe;
begin
  Probe := TIDProbe.Create;
  try
    Probe.ID := 'ALT';
    Probe.Nummer := '10';
    AssertEquals('10', BerechneAktualisierteID(inaErsetzen, @Probe.Lesen));
    AssertEquals('ALT 10', BerechneAktualisierteID(inaErgaenzen, @Probe.Lesen));
    AssertEquals('', BerechneAktualisierteID(inaLoeschen, @Probe.Lesen));
    Probe.ID := '';
    AssertEquals('10', BerechneAktualisierteID(inaErgaenzen, @Probe.Lesen));
    Probe.ID := '   ';
    AssertEquals('10', BerechneAktualisierteID(inaErgaenzen, @Probe.Lesen));
  finally
    Probe.Free;
  end;
  AssertEquals(Ord(pnvKeine), Ord(DetailsNummernvergabe(False, 0)));
  AssertEquals(Ord(pnvNeu), Ord(DetailsNummernvergabe(True, 0)));
  AssertEquals(Ord(pnvNeu), Ord(DetailsNummernvergabe(True, -1)));
  AssertEquals(Ord(pnvReserve), Ord(DetailsNummernvergabe(True, 7)));
  AssertEquals(Ord(pnvNeu), Ord(EintragNummernvergabe(False, 0)));
  AssertEquals(Ord(pnvKeine), Ord(EintragNummernvergabe(True, 0)));
  AssertEquals(Ord(pnvKeine), Ord(EintragNummernvergabe(True, -1)));
  AssertEquals(Ord(pnvReserve), Ord(EintragNummernvergabe(True, 7)));
end;

procedure TTestAHW52PersonId.TestConfiguredTenantIDActions;
var
  Root, Tenant: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Selection: TDataSource;
  Probe: TProgressProbe;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52PersonId-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticIDTenant(Tenant);
  Module := nil;
  Adapter := nil;
  Probe := TProgressProbe.Create;
  try
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Selection := Module.OpenConfiguredPersonSelection;
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    AssertEquals(10, Adapter.BereiteIDAktualisierungVor);
    AssertEquals(10, Selection.DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals('ALT', Selection.DataSet.FieldByName('IDNR').AsString);

    Adapter.AktualisiereIDs(inaErgaenzen, @Probe.Fortschritt,
      @BerechneAktualisierteID);
    AssertEquals('1;2;3;', Probe.Werte);
    AssertEquals('The current person must be restored.', 10,
      Selection.DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals('ALT 10', Selection.DataSet.FieldByName('IDNR').AsString);
    AssertTrue(Selection.DataSet.Locate('Nummer', 20, []));
    AssertEquals('20', Selection.DataSet.FieldByName('IDNR').AsString);
    AssertTrue(Selection.DataSet.Locate('Nummer', 30, []));
    AssertEquals('X 30', Selection.DataSet.FieldByName('IDNR').AsString);

    Adapter.StellePersonNachIDAktualisierungWieder(20);
    AssertEquals(20, Selection.DataSet.FieldByName('Nummer').AsInteger);
    Probe.Werte := '';
    Adapter.AktualisiereIDs(inaErsetzen, @Probe.Fortschritt,
      @BerechneAktualisierteID);
    AssertEquals('1;2;3;', Probe.Werte);
    AssertEquals(20, Selection.DataSet.FieldByName('Nummer').AsInteger);
    AssertEquals('20', Selection.DataSet.FieldByName('IDNR').AsString);
    AssertTrue(Selection.DataSet.Locate('Nummer', 10, []));
    AssertEquals('10', Selection.DataSet.FieldByName('IDNR').AsString);
    AssertTrue(Selection.DataSet.Locate('Nummer', 30, []));
    AssertEquals('30', Selection.DataSet.FieldByName('IDNR').AsString);

    Probe.Werte := '';
    Adapter.AktualisiereIDs(inaLoeschen, @Probe.Fortschritt,
      @BerechneAktualisierteID);
    AssertEquals('1;2;3;', Probe.Werte);
    AssertTrue(Selection.DataSet.Locate('Nummer', 10, []));
    AssertEquals('', Selection.DataSet.FieldByName('IDNR').AsString);
    AssertTrue(Selection.DataSet.Locate('Nummer', 20, []));
    AssertEquals('', Selection.DataSet.FieldByName('IDNR').AsString);
    AssertTrue(Selection.DataSet.Locate('Nummer', 30, []));
    AssertEquals('', Selection.DataSet.FieldByName('IDNR').AsString);
  finally
    Adapter := nil;
    if Module <> nil then Module.Free;
    Probe.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52PersonId.TestConfiguredTenantIDRollbackOnRuleFailure;
var
  Root, Tenant: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Selection: TDataSource;
  Rejected: Boolean;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52PersonIdRollback-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticIDTenant(Tenant);
  Module := nil;
  Adapter := nil;
  GFailingIDRuleCalls := 0;
  try
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Selection := Module.OpenConfiguredPersonSelection;
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    Rejected := False;
    try
      Adapter.AktualisiereIDs(inaErsetzen, nil, @FailingIDRule);
    except
      on E: Exception do Rejected := True;
    end;
    AssertTrue('A failing rule must abort the ID update.', Rejected);
    AssertEquals(2, GFailingIDRuleCalls);
    Module.RefreshConfiguredPersonSelection(Selection, 10);
    AssertTrue(Selection.DataSet.Locate('Nummer', 10, []));
    AssertEquals('ALT', Selection.DataSet.FieldByName('IDNR').AsString);
    AssertTrue(Selection.DataSet.Locate('Nummer', 20, []));
    AssertEquals('', Selection.DataSet.FieldByName('IDNR').AsString);
    AssertTrue(Selection.DataSet.Locate('Nummer', 30, []));
    AssertEquals('X', Selection.DataSet.FieldByName('IDNR').AsString);
  finally
    Adapter := nil;
    if Module <> nil then Module.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52PersonId.
  TestConfiguredTenantIDRejectsInvalidRuleAndOverlongID;
var
  Root, Tenant: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Selection: TDataSource;
  Rejected: Boolean;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52PersonIdInvalid-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticIDTenant(Tenant);
  Module := nil;
  Adapter := nil;
  try
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Selection := Module.OpenConfiguredPersonSelection;
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    Rejected := False;
    try
      Module.AktualisiereIDs(inaLoeschen, nil, nil);
    except
      on E: EDataModuleWriteRequestInvalid do Rejected := True;
    end;
    AssertTrue('A missing ID rule must be rejected.', Rejected);

    Rejected := False;
    try
      Adapter.AktualisiereIDs(inaErsetzen, nil, @OverlongIDRule);
    except
      on E: EDataModuleWriteRequestInvalid do Rejected := True;
    end;
    AssertTrue('An overlong ID result must be rejected.', Rejected);
    Module.RefreshConfiguredPersonSelection(Selection, 10);
    AssertTrue(Selection.DataSet.Locate('Nummer', 10, []));
    AssertEquals('ALT', Selection.DataSet.FieldByName('IDNR').AsString);
  finally
    Adapter := nil;
    if Module <> nil then Module.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52PersonId.TestConfiguredTenantIDWriteRejectedWhenReadOnly;
var
  Root, Tenant, PersonFile: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Selection: TDataSource;
  Rejected: Boolean;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52PersonIdReadOnly-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  CreateSyntheticIDTenant(Tenant);
  Module := nil;
  Adapter := nil;
  try
    SetTenantReadOnly(PersonFile, True);
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Selection := Module.OpenConfiguredPersonSelection;
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    Rejected := False;
    try
      Adapter.AktualisiereIDs(inaErsetzen, nil, @BerechneAktualisierteID);
    except
      on E: EDataModuleWriteUnavailable do Rejected := True;
    end;
    AssertTrue('A read-only tenant must reject ID writes.', Rejected);
    AssertTrue(Selection.DataSet.Locate('Nummer', 10, []));
    AssertEquals('ALT', Selection.DataSet.FieldByName('IDNR').AsString);
  finally
    Adapter := nil;
    if Module <> nil then Module.Free;
    SetTenantReadOnly(PersonFile, False);
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52PersonId.TestMainWindowIDMenuAndAction;
var
  Root, Tenant: string;
  Main: TAHNHauptfenster;
  SatzItem, LoeschenItem: TMenuItem;
  EditFrame: TBearbeitenFrame;
  Data: TDataSet;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52PersonIdMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticIDTenant(Tenant);
  Main := nil;
  try
    Main := TAHNHauptfenster.Create(nil);
    SatzItem := Main.FindComponent('IDSatznr1') as TMenuItem;
    LoeschenItem := Main.FindComponent('IDslschen1') as TMenuItem;
    AssertNotNull(SatzItem);
    AssertNotNull(LoeschenItem);
    AssertEquals('ID = Satznr.', SatzItem.Caption);
    AssertEquals('IDs löschen', LoeschenItem.Caption);
    AssertEquals('Datei1', SatzItem.Parent.Name);
    AssertEquals('Datei1', LoeschenItem.Parent.Name);
    AssertTrue(Assigned(SatzItem.OnClick));
    AssertTrue(Assigned(LoeschenItem.OnClick));
    AssertFalse('ID actions must be disabled without a tenant.',
      SatzItem.Enabled or LoeschenItem.Enabled);

    Main.SwitchTenant(Tenant);
    AssertTrue('ID = Satznr. must be enabled with a writable tenant.',
      SatzItem.Enabled);
    AssertTrue('IDs löschen must be enabled with a writable tenant.',
      LoeschenItem.Enabled);
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    AssertNotNull(EditFrame);
    Data := EditFrame.dbeVornamen.DataSource.DataSet;
    AssertEquals(10, Data.FieldByName('Nummer').AsInteger);
    AssertEquals('ALT', Data.FieldByName('IDNR').AsString);

    Main.IDAktualisieren(inaErsetzen);
    AssertEquals('10', Data.FieldByName('IDNR').AsString);
    AssertEquals('The current person must stay selected.', 10,
      Data.FieldByName('Nummer').AsInteger);

    Main.IDAktualisieren(inaLoeschen);
    AssertEquals('', Data.FieldByName('IDNR').AsString);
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
  RegisterTest(TTestAHW52PersonId);
end.
