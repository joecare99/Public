unit AHW52FamilyOrderTests;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52FamilyOrder = class(TTestCase)
  published
    procedure TestConfiguredTenantOrdersMarriagesAndChildren;
    procedure TestConfiguredTenantFamilyOrderRejectsMissingRules;
    procedure TestConfiguredTenantFamilyOrderRejectsReadOnly;
    procedure TestFamilyOrderCompensatesMarriagesOnPersonWriteFailure;
    procedure TestMainWindowFamilyOrderMenuAndAction;
  end;

implementation

uses
  Classes, SysUtils, DB, SQLDB, Forms, Menus, Controls, Dialogs,
  {$IFDEF UNIX}BaseUnix,{$ENDIF}
  AHNFamilienVerknuepfungVertrag, AHNWinModel,
  GenealogyDataModuleAccess, AHNDatenmodul, DBParadoxRecordEncoder,
  DBParadoxTableFileBuilder, DBParadoxConnection, DBParadoxFamilyPublisher,
  AHW52FamilyOrderWriter, AHNHauptfenster, AHNBearbeiten;

type
  TSyntheticRow = array of string;
  TSyntheticRows = array of TSyntheticRow;

  TProgressProbe = class
  public
    Werte: string;
    procedure Fortschritt(ANummer: Integer);
  end;

  TFailingPublishConnection = class(TDBParadoxConnection)
  public
    FailArmed: Boolean;
    FailTableFileName: string;
  protected
    procedure PublishFamily(const ATableFileName: string;
      const ABuilder: IDBParadoxFamilyStageBuilder;
      const AValidator: IDBParadoxFamilyValidator;
      const AExpectedMembers: TDBParadoxExpectedFamilyMembers); override;
  end;

const
  PersonFieldNames: array[0..46] of string = (
    'Nummer', 'Vater', 'Mutter', 'Name', 'Vornamen', 'Rufname',
    'Geschlecht', 'Religion', 'Beruf', 'Gebtag', 'Gebmonat', 'Gebjahr',
    'Gebort', 'Tauftag', 'Taufmonat', 'Taufjahr', 'Taufort', 'Taufpat',
    'Lebensort', 'Sttag', 'Stmonat', 'Stjahr', 'Stort', 'Todesurs',
    'Begtag', 'Begmonat', 'Begjahr', 'Begort', 'Quelle', 'Quelleg',
    'Quellet', 'Quelles', 'Quelleb', 'Lebt', 'Namex', 'IDNR', 'Kistat',
    'Hausname', 'Adr1', 'Adr2', 'PLZ', 'Ort', 'Adrzus', 'Alter',
    'Indj', 'Indm', 'Indt');
  PersonFieldWidths: array[0..46] of Byte = (
    4, 4, 4, 15, 15, 20, 1, 2, 20, 2, 2, 4, 20, 2, 2, 4, 20, 20, 20,
    2, 2, 4, 20, 20, 2, 2, 4, 20, 20, 20, 20, 20, 20, 1, 20, 10, 2, 20,
    30, 30, 10, 30, 30, 10, 4, 2, 2);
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

procedure TProgressProbe.Fortschritt(ANummer: Integer);
begin
  Werte := Werte + IntToStr(ANummer) + ';';
end;

procedure TFailingPublishConnection.PublishFamily(const ATableFileName: string;
  const ABuilder: IDBParadoxFamilyStageBuilder;
  const AValidator: IDBParadoxFamilyValidator;
  const AExpectedMembers: TDBParadoxExpectedFamilyMembers);
begin
  if FailArmed and SameText(ExtractFileName(ATableFileName),
    FailTableFileName) then
  begin
    FailArmed := False;
    raise EDBParadoxPublicationError.Create(
      'Injected publication failure for family-order compensation test.');
  end;
  inherited PublishFamily(ATableFileName, ABuilder, AValidator,
    AExpectedMembers);
end;

function NewPersonRow: TSyntheticRow;
begin
  Result := nil;
  SetLength(Result, 47);
end;

function MakePersonRow(ANummer, AVater, AMutter: Integer;
  const AName, AVorname, AGender, AGebtag, AGebmonat, AGebjahr,
  ATaufjahr: string): TSyntheticRow;
begin
  Result := NewPersonRow;
  Result[0] := IntToStr(ANummer);
  Result[1] := IntToStr(AVater);
  Result[2] := IntToStr(AMutter);
  Result[3] := AName;
  Result[4] := AVorname;
  Result[5] := AVorname;
  Result[6] := AGender;
  Result[7] := 'rk';
  Result[8] := 'Beruf';
  Result[9] := AGebtag;
  Result[10] := AGebmonat;
  Result[11] := AGebjahr;
  Result[12] := 'Bonn';
  Result[15] := ATaufjahr;
  Result[16] := 'Bonn';
  Result[18] := 'Bonn';
  Result[28] := 'Q';
  Result[29] := 'QG';
  Result[30] := 'QT';
  Result[31] := 'QS';
  Result[32] := 'QB';
  Result[33] := 'N';
  Result[34] := AName;
  Result[35] := 'ID' + IntToStr(ANummer);
  Result[36] := 'rk';
  Result[37] := 'Hof';
  Result[38] := 'Hauptstr. 1';
  Result[40] := '53111';
  Result[41] := 'Bonn';
  Result[43] := '30';
  Result[44] := '0000';
  Result[45] := '';
  Result[46] := '99';
end;

function NewMarriageRow: TSyntheticRow;
begin
  Result := nil;
  SetLength(Result, 23);
end;

function MakeMarriageRow(ANummer, AEpnum: Integer; const AHtag, AHmonat,
  AHjahr, AIndm: string): TSyntheticRow;
begin
  Result := NewMarriageRow;
  Result[0] := '';
  Result[1] := IntToStr(ANummer);
  Result[2] := IntToStr(AEpnum);
  Result[3] := AHtag;
  Result[4] := AHmonat;
  Result[5] := AHjahr;
  Result[6] := 'Bonn';
  Result[13] := 'Eheschliessung';
  Result[22] := AIndm;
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

procedure CreateSyntheticOrderTenant(const ATenant: string);
var
  PersonTypes: array[0..46] of Byte;
  MarriageTypes: array[0..22] of Byte;
  PlaceTypes: array[0..12] of Byte;
  PersonRows, MarriageRows, PlaceRows: TSyntheticRows;
  Row: TSyntheticRow;
  I: Integer;
begin
  if not ForceDirectories(ATenant) then
    raise Exception.Create('Could not create synthetic family-order tenant.');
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
  PersonRows[0] := MakePersonRow(10, 0, 0, 'Mueller', 'Anna', 'W',
    '01', '01', '1880', '1881');
  PersonRows[1] := MakePersonRow(20, 0, 0, 'Schmidt', 'Paul', 'M',
    '02', '02', '1878', '1877');
  PersonRows[2] := MakePersonRow(30, 10, 20, 'Mueller', 'Lena', 'W',
    '03', '03', '1905', '1900');
  PersonRows[3] := MakePersonRow(40, 10, 20, 'Mueller', 'Karl', 'M',
    '04', '04', '1901', '1902');
  PersonRows[4] := MakePersonRow(50, 0, 20, 'Schmidt', 'Eva', 'W',
    '05', '05', '1903', '1903');
  PersonRows[5] := MakePersonRow(60, 0, 0, 'Mueller', 'Otto', 'M',
    '06', '06', '1890', '1890');

  MarriageRows := nil;
  SetLength(MarriageRows, 4);
  MarriageRows[0] := MakeMarriageRow(10, 20, '15', '06', '1900', '71');
  MarriageRows[1] := MakeMarriageRow(20, 10, '15', '06', '1900', '72');
  MarriageRows[2] := MakeMarriageRow(10, 30, '01', '02', '1910', '73');
  MarriageRows[3] := MakeMarriageRow(30, 10, '01', '02', '1910', '74');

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
    'SyntheticOrderPerson', PersonFieldNames, PersonTypes,
    PersonFieldWidths, 0, PersonRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'MRG.DB',
    'SyntheticOrderMarriage', MarriageFieldNames, MarriageTypes,
    MarriageFieldWidths, 0, MarriageRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'LOC.db',
    'SyntheticOrderPlace', PlaceFieldNames, PlaceTypes, PlaceFieldWidths, 0,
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

function ReadMarriageIndm(const ATenant: string; ANummer,
  AEpnum: Integer): string;
var
  Connection: TDBParadoxConnection;
  Transaction: TSQLTransaction;
  Query: TSQLQuery;
  NumberField, PartnerField, IndmField: TField;
begin
  Result := '<missing>';
  Connection := TDBParadoxConnection.Create(nil);
  Transaction := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Connection.DatabaseName := ATenant;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Transaction.Options := [stoExplicitStart];
    Query.SQLConnection := Connection;
    Query.SQLTransaction := Transaction;
    Connection.Connected := True;
    Transaction.StartTransaction;
    Query.SQL.Text := 'SELECT * FROM MRG';
    Query.Open;
    NumberField := Query.FieldByName('Nummer');
    PartnerField := Query.FieldByName('Epnum');
    IndmField := Query.FieldByName('Indm');
    while not Query.EOF do
    begin
      if (NumberField.AsInteger = ANummer) and
         (PartnerField.AsInteger = AEpnum) then
      begin
        Result := IndmField.AsString;
        Break;
      end;
      Query.Next;
    end;
    Query.Close;
    Transaction.Rollback;
  finally
    Query.Free;
    Transaction.Free;
    Connection.Free;
  end;
end;

procedure TTestAHW52FamilyOrder.TestConfiguredTenantOrdersMarriagesAndChildren;
var
  Root, Tenant: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Selection: TDataSource;
  Probe: TProgressProbe;
  Nummerierung: TFamilienNummerierung;
  Regeln: TFamiliennummerierungsRegeln;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52FamilyOrder-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticOrderTenant(Tenant);
  Module := nil;
  Adapter := nil;
  Probe := TProgressProbe.Create;
  Nummerierung := TFamilienNummerierung.Create;
  try
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Selection := Module.OpenConfiguredPersonSelection;
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    Adapter.SelectPersonNumber(30);
    AssertEquals(30, Selection.DataSet.FieldByName('Nummer').AsInteger);
    Regeln := ErzeugeFamiliennummerierungsRegeln(Nummerierung);

    Adapter.OrdneEhenUndKinder(@Probe.Fortschritt, Regeln);
    AssertEquals('1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;', Probe.Werte);
    AssertEquals('The current person must be restored.', 30,
      Selection.DataSet.FieldByName('Nummer').AsInteger);

    AssertTrue(Selection.DataSet.Locate('Nummer', 10, []));
    AssertEquals('1881', Selection.DataSet.FieldByName('Indj').AsString);
    AssertEquals('02', Selection.DataSet.FieldByName('Indt').AsString);
    AssertTrue(Selection.DataSet.Locate('Nummer', 20, []));
    AssertEquals('1878', Selection.DataSet.FieldByName('Indj').AsString);
    AssertEquals('01', Selection.DataSet.FieldByName('Indt').AsString);
    AssertTrue(Selection.DataSet.Locate('Nummer', 30, []));
    AssertEquals('1905', Selection.DataSet.FieldByName('Indj').AsString);
    AssertEquals('02', Selection.DataSet.FieldByName('Indt').AsString);
    AssertTrue(Selection.DataSet.Locate('Nummer', 40, []));
    AssertEquals('1902', Selection.DataSet.FieldByName('Indj').AsString);
    AssertEquals('01', Selection.DataSet.FieldByName('Indt').AsString);
    AssertTrue(Selection.DataSet.Locate('Nummer', 50, []));
    AssertEquals('1903', Selection.DataSet.FieldByName('Indj').AsString);
    AssertEquals('01', Selection.DataSet.FieldByName('Indt').AsString);
    AssertTrue(Selection.DataSet.Locate('Nummer', 60, []));
    AssertEquals('1890', Selection.DataSet.FieldByName('Indj').AsString);
    AssertEquals('03', Selection.DataSet.FieldByName('Indt').AsString);

    AssertEquals('01', ReadMarriageIndm(Tenant, 10, 20));
    AssertEquals('01', ReadMarriageIndm(Tenant, 20, 10));
    AssertEquals('02', ReadMarriageIndm(Tenant, 10, 30));
    AssertEquals('01', ReadMarriageIndm(Tenant, 30, 10));
  finally
    Nummerierung.Free;
    Probe.Free;
    Adapter := nil;
    if Module <> nil then Module.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52FamilyOrder.
  TestConfiguredTenantFamilyOrderRejectsMissingRules;
var
  Root, Tenant: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Selection: TDataSource;
  Regeln: TFamiliennummerierungsRegeln;
  Rejected: Boolean;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52FamilyOrderRules-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticOrderTenant(Tenant);
  Module := nil;
  Adapter := nil;
  Regeln := Default(TFamiliennummerierungsRegeln);
  try
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Selection := Module.OpenConfiguredPersonSelection;
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    Rejected := False;
    try
      Module.OrdneEhenUndKinder(nil, Regeln);
    except
      on E: EDataModuleWriteRequestInvalid do Rejected := True;
    end;
    AssertTrue('Missing family numbering rules must be rejected.', Rejected);
    Rejected := False;
    try
      Adapter.OrdneEhenUndKinder(nil, Regeln);
    except
      on E: EDataModuleWriteRequestInvalid do Rejected := True;
    end;
    AssertTrue('Adapter must forward missing family rules.', Rejected);
    AssertTrue(Selection.DataSet.Locate('Nummer', 10, []));
    AssertEquals('99', Selection.DataSet.FieldByName('Indt').AsString);
  finally
    Adapter := nil;
    if Module <> nil then Module.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52FamilyOrder.TestConfiguredTenantFamilyOrderRejectsReadOnly;
var
  Root, Tenant, PersonFile: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Selection: TDataSource;
  Nummerierung: TFamilienNummerierung;
  Regeln: TFamiliennummerierungsRegeln;
  Rejected: Boolean;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52FamilyOrderReadOnly-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  PersonFile := IncludeTrailingPathDelimiter(Tenant) + 'AWD.DB';
  CreateSyntheticOrderTenant(Tenant);
  Module := nil;
  Adapter := nil;
  Nummerierung := TFamilienNummerierung.Create;
  try
    SetTenantReadOnly(PersonFile, True);
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Selection := Module.OpenConfiguredPersonSelection;
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    Regeln := ErzeugeFamiliennummerierungsRegeln(Nummerierung);
    Rejected := False;
    try
      Adapter.OrdneEhenUndKinder(nil, Regeln);
    except
      on E: EDataModuleWriteUnavailable do Rejected := True;
    end;
    AssertTrue('A read-only tenant must reject family ordering.', Rejected);
    AssertTrue(Selection.DataSet.Locate('Nummer', 10, []));
    AssertEquals('99', Selection.DataSet.FieldByName('Indt').AsString);
  finally
    Nummerierung.Free;
    Adapter := nil;
    if Module <> nil then Module.Free;
    SetTenantReadOnly(PersonFile, False);
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52FamilyOrder.
  TestFamilyOrderCompensatesMarriagesOnPersonWriteFailure;
var
  Root, Tenant: string;
  Connection: TFailingPublishConnection;
  Transaction: TSQLTransaction;
  Module: TDataModule2;
  Selection: TDataSource;
  Nummerierung: TFamilienNummerierung;
  Regeln: TFamiliennummerierungsRegeln;
  Rejected: Boolean;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52FamilyOrderCompensate-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticOrderTenant(Tenant);
  Connection := nil;
  Transaction := nil;
  Module := nil;
  Nummerierung := TFamilienNummerierung.Create;
  try
    Connection := TFailingPublishConnection.Create(nil);
    Transaction := TSQLTransaction.Create(nil);
    Connection.DatabaseName := Tenant;
    Connection.StrictAlphaCodePageWrites := True;
    Connection.Transaction := Transaction;
    Transaction.Database := Connection;
    Connection.Connected := True;
    Connection.FailTableFileName := 'AWD.DB';
    Connection.FailArmed := True;
    Regeln := ErzeugeFamiliennummerierungsRegeln(Nummerierung);
    Rejected := False;
    try
      AHW52FamilyOrderWriter.OrdneEhenUndKinder(Connection, 'AWD.DB',
        'MRG.DB', nil, Regeln);
    except
      on E: Exception do Rejected := True;
    end;
    AssertTrue('The injected AWD publication failure must abort ordering.',
      Rejected);
    AssertFalse('The injected failure must have fired.', Connection.FailArmed);
    Transaction.Free;
    Transaction := nil;
    Connection.Free;
    Connection := nil;

    AssertEquals('71', ReadMarriageIndm(Tenant, 10, 20));
    AssertEquals('72', ReadMarriageIndm(Tenant, 20, 10));
    AssertEquals('73', ReadMarriageIndm(Tenant, 10, 30));
    AssertEquals('74', ReadMarriageIndm(Tenant, 30, 10));

    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Selection := Module.OpenConfiguredPersonSelection;
    AssertTrue(Selection.DataSet.Locate('Nummer', 10, []));
    AssertEquals('0000', Selection.DataSet.FieldByName('Indj').AsString);
    AssertEquals('99', Selection.DataSet.FieldByName('Indt').AsString);
  finally
    if Module <> nil then Module.Free;
    Nummerierung.Free;
    if Connection <> nil then Connection.Free;
    if Transaction <> nil then Transaction.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52FamilyOrder.TestMainWindowFamilyOrderMenuAndAction;
var
  Root, Tenant: string;
  Main: TAHNHauptfenster;
  Item: TMenuItem;
  EditFrame: TBearbeitenFrame;
  Data: TDataSet;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52FamilyOrderMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticOrderTenant(Tenant);
  Main := nil;
  try
    Main := TAHNHauptfenster.Create(nil);
    Item := Main.FindComponent('EhenKiordnen1') as TMenuItem;
    AssertNotNull(Item);
    AssertEquals('Ehen/Kinder ordnen', Item.Caption);
    AssertEquals('Datei1', Item.Parent.Name);
    AssertTrue(Assigned(Item.OnClick));
    AssertFalse('Family ordering must be disabled without a tenant.',
      Item.Enabled);

    Main.SwitchTenant(Tenant);
    AssertTrue('Family ordering must be enabled with a writable tenant.',
      Item.Enabled);
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    AssertNotNull(EditFrame);
    Data := EditFrame.dbeVornamen.DataSource.DataSet;
    AssertTrue(Data.Locate('Nummer', 30, []));
    AssertEquals(30, Data.FieldByName('Nummer').AsInteger);
    AssertEquals('99', Data.FieldByName('Indt').AsString);

    Main.EhenKinderOrdnen;
    AssertEquals('The current person must stay selected.', 30,
      Data.FieldByName('Nummer').AsInteger);
    AssertEquals('1905', Data.FieldByName('Indj').AsString);
    AssertEquals('02', Data.FieldByName('Indt').AsString);
    AssertEquals('01', ReadMarriageIndm(Tenant, 10, 20));
    AssertEquals('02', ReadMarriageIndm(Tenant, 10, 30));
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
  RegisterTest(TTestAHW52FamilyOrder);
end.
