unit AHW52GlobalSearchTests;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52GlobalSearch = class(TTestCase)
  published
    procedure TestGlobalSearchModelRules;
    procedure TestGlobalSearchDruckDienst;
    procedure TestConfiguredTenantGlobalSearch;
    procedure TestConfiguredTenantGlobalSearchExportAndPreview;
    procedure TestForm18GlobalSearchDialog;
    procedure TestMainWindowGlobalSearchMenuAndResults;
  end;

implementation

uses
  Classes, SysUtils, DB, Forms, Menus, Controls, StdCtrls, Graphics, Dialogs,
  AHNGlobaleSucheVertrag, AHNGlobaleSucheModell, AHNGlobaleSuche,
  AHNTextHint, AHW52GlobaleSucheViewModel, AHNGlobaleSucheDruckDienst,
  AHNGlobaleSucheDruckVM, AHNGlobaleSucheVorschauSeiten,
  GenealogyDataModuleAccess, AHNDatenmodul, DBParadoxRecordEncoder,
  DBParadoxTableFileBuilder, AHNHauptfenster, AHNBearbeiten,
  AHW52LegacySharedState, ReportPdfContracts;

type
  TSyntheticRow = array of string;
  TSyntheticRows = array of TSyntheticRow;

  TGlobalSearchVmProbe = class(TInterfacedObject,
    IAHW52GlobaleSucheViewModel)
  public
    Auftrag: TGlobaleSucheAuftrag;
    SuchCalls: Integer;
    Ergebnis: Integer;
    ExportFile: string;
    ExportCalls: Integer;
    function FuehreGlobaleSucheAus(
      const AAuftrag: TGlobaleSucheAuftrag): Integer;
    function GlobaleSuchergebnisseAnzahl: Integer;
    procedure LeseGlobaleSuchergebnisse(
      out AErgebnisse: TGlobaleSucheErgebnisse);
    procedure SchreibeGlobaleSucheExport(const ADateiname: string);
  end;

  TTestForm18 = class(TForm18)
  public
    SaveFileName: string;
    AcceptSave: Boolean;
    HintCalls: Integer;
    function FrageSpeicherdatei(var ADateiname: string): Boolean; override;
    procedure ZeigeSpeicherhinweis; override;
  end;

  TGlobalSearchEventProbe = class
  public
    Ort: string;
    Calls: Integer;
    procedure Abgeschlossen(Sender: TObject; const AOrtFilter: string);
  end;

  TGlobaleSucheDruckPortProbe = class(TInterfacedObject,
    IGlobaleSucheDruckPort)
  public
    Ablauf: string;
    Anzahl: Integer;
    AbbruchTitel: Boolean;
    Daten: TDataSet;
    Titel: string;
    Untertitel: string;
    Meldung: string;
    DialogTitel: string;
    DialogPrompt: string;
    VorschauDatenStimmt: Boolean;
    procedure SetzeDruckmodus;
    function Trefferzahl: Integer;
    procedure ZeigeMeldung(const AText: string);
    function FrageBerichtstitel(const ATitel, APrompt: string;
      var AWert: string): Boolean;
    procedure MerkeBerichtstitel(const ATitel, AUntertitel: string);
    function Druckdaten: TDataSet;
    procedure OeffneDruckdaten;
    procedure BereiteVorschauVor(ADataSet: TDataSet;
      const ATitel, AUntertitel: string);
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

function TGlobalSearchVmProbe.FuehreGlobaleSucheAus(
  const AAuftrag: TGlobaleSucheAuftrag): Integer;
begin
  Auftrag := AAuftrag;
  Inc(SuchCalls);
  Result := Ergebnis;
end;

function TGlobalSearchVmProbe.GlobaleSuchergebnisseAnzahl: Integer;
begin
  Result := Ergebnis;
end;

procedure TGlobalSearchVmProbe.LeseGlobaleSuchergebnisse(
  out AErgebnisse: TGlobaleSucheErgebnisse);
begin
  AErgebnisse := nil;
end;

procedure TGlobalSearchVmProbe.SchreibeGlobaleSucheExport(
  const ADateiname: string);
begin
  ExportFile := ADateiname;
  Inc(ExportCalls);
end;

function TTestForm18.FrageSpeicherdatei(var ADateiname: string): Boolean;
begin
  ADateiname := SaveFileName;
  Result := AcceptSave;
end;

procedure TTestForm18.ZeigeSpeicherhinweis;
begin
  Inc(HintCalls);
end;

procedure TGlobalSearchEventProbe.Abgeschlossen(Sender: TObject;
  const AOrtFilter: string);
begin
  Inc(Calls);
  Ort := AOrtFilter;
end;

procedure TGlobaleSucheDruckPortProbe.SetzeDruckmodus;
begin
  Ablauf := Ablauf + 'Modus;';
end;

function TGlobaleSucheDruckPortProbe.Trefferzahl: Integer;
begin
  Ablauf := Ablauf + 'Treffer;';
  Result := Anzahl;
end;

procedure TGlobaleSucheDruckPortProbe.ZeigeMeldung(const AText: string);
begin
  Meldung := AText;
  Ablauf := Ablauf + 'Meldung;';
end;

function TGlobaleSucheDruckPortProbe.FrageBerichtstitel(const ATitel,
  APrompt: string; var AWert: string): Boolean;
begin
  DialogTitel := ATitel;
  DialogPrompt := APrompt;
  Ablauf := Ablauf + 'Titelabfrage;';
  AWert := 'Trefferliste';
  Result := not AbbruchTitel;
end;

procedure TGlobaleSucheDruckPortProbe.MerkeBerichtstitel(const ATitel,
  AUntertitel: string);
begin
  Titel := ATitel;
  Untertitel := AUntertitel;
  Ablauf := Ablauf + 'Titelmerken;';
end;

function TGlobaleSucheDruckPortProbe.Druckdaten: TDataSet;
begin
  Ablauf := Ablauf + 'Datenquelle;';
  Result := Daten;
end;

procedure TGlobaleSucheDruckPortProbe.OeffneDruckdaten;
begin
  Ablauf := Ablauf + 'DatenOeffnen;';
end;

procedure TGlobaleSucheDruckPortProbe.BereiteVorschauVor(ADataSet: TDataSet;
  const ATitel, AUntertitel: string);
begin
  VorschauDatenStimmt := (ADataSet = Daten) and (ATitel = Titel) and
    (AUntertitel = Untertitel);
  Ablauf := Ablauf + 'Vorschau;';
end;

function NewPersonRow: TSyntheticRow;
begin
  Result := nil;
  SetLength(Result, 44);
end;

function MakePersonRow(ANummer: Integer; const AName, AVorname, AGender,
  AGebtag, AGebmonat, AGebjahr, AGebort, ATaufjahr, ATaufort,
  ALebensort, ASttag, AStmonat, AStjahr, AStort, ABeruf, ALebt,
  ANamex, AHausname: string): TSyntheticRow;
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
  Result[8] := ABeruf;
  Result[9] := AGebtag;
  Result[10] := AGebmonat;
  Result[11] := AGebjahr;
  Result[12] := AGebort;
  Result[15] := ATaufjahr;
  Result[16] := ATaufort;
  Result[18] := ALebensort;
  Result[19] := ASttag;
  Result[20] := AStmonat;
  Result[21] := AStjahr;
  Result[22] := AStort;
  Result[33] := ALebt;
  Result[34] := ANamex;
  Result[35] := '';
  Result[36] := 'rk';
  Result[37] := AHausname;
  Result[38] := 'Hauptstr. 1';
  Result[40] := '53111';
  Result[41] := AGebort;
  Result[43] := '30';
end;

function NewMarriageRow: TSyntheticRow;
begin
  Result := nil;
  SetLength(Result, 23);
end;

function MakeMarriageRow(ANummer, AEpnum: Integer; const AHtag, AHmonat,
  AHjahr, AHort, ASajahr, ASaort, AVerbind: string): TSyntheticRow;
begin
  Result := NewMarriageRow;
  Result[0] := '';
  Result[1] := IntToStr(ANummer);
  Result[2] := IntToStr(AEpnum);
  Result[3] := AHtag;
  Result[4] := AHmonat;
  Result[5] := AHjahr;
  Result[6] := AHort;
  Result[10] := ASajahr;
  Result[11] := ASaort;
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

procedure CreateSyntheticSearchTenant(const ATenant: string);
var
  PersonTypes: array[0..43] of Byte;
  MarriageTypes: array[0..22] of Byte;
  PlaceTypes: array[0..12] of Byte;
  PersonRows, MarriageRows, PlaceRows: TSyntheticRows;
  Row: TSyntheticRow;
  I: Integer;
begin
  if not ForceDirectories(ATenant) then
    raise Exception.Create('Could not create synthetic search tenant.');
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
  PersonRows[0] := MakePersonRow(10, 'Mueller', 'Paul', 'M', '01', '01',
    '1880', 'Bonn', '1881', 'Bonn', 'Bonn', '03', '04', '1950', 'Koeln',
    'Lehrer', 'N', 'Mueller', 'Eichenhof');
  PersonRows[1] := MakePersonRow(20, 'Schmidt', 'Anna', 'W', '02', '02',
    '1882', 'Koeln', '', '', 'Bonn', '', '', '', '', 'Aerztin', 'N',
    'Schmidt', 'Linden');
  PersonRows[2] := MakePersonRow(30, 'Schmidt', 'Berta', 'W', '03', '03',
    '1884', 'Berlin', '1885', 'Berlin', 'Hamburg', '05', '05', '1960',
    'Berlin', 'Naeherin', 'N', 'Schmidt', 'Linden');
  PersonRows[3] := MakePersonRow(40, 'Mueller', 'Karl', 'M', '04', '04',
    '1879', 'Bonn', '1880', 'Bonn', 'Bonn', '06', '06', '1940', 'Bonn',
    'Schreiner', 'N', 'Mueller', 'Eichenhof');
  PersonRows[4] := MakePersonRow(50, 'Lehmann', 'Clara', 'W', '07', '07',
    '1886', 'Trier', '', '', 'Trier', '', '', '', '', 'Naeherin', 'N',
    'Lehmann', 'Sonnenhof');

  MarriageRows := nil;
  SetLength(MarriageRows, 3);
  MarriageRows[0] := MakeMarriageRow(10, 20, '05', '05', '1910', 'Bonn',
    '', '', 'Ehes');
  MarriageRows[1] := MakeMarriageRow(10, 30, '06', '06', '1920', '',
    '1925', 'Koeln', 'Ehes');
  MarriageRows[2] := MakeMarriageRow(40, 50, '08', '08', '1905', 'Berlin',
    '', '', 'Verbindung');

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
    'SyntheticSearchPerson', PersonFieldNames, PersonTypes,
    PersonFieldWidths, 0, PersonRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'MRG.DB',
    'SyntheticSearchMarriage', MarriageFieldNames, MarriageTypes,
    MarriageFieldWidths, 0, MarriageRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'LOC.db',
    'SyntheticSearchPlace', PlaceFieldNames, PlaceTypes, PlaceFieldWidths, 0,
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

function EingabenMit(AName, ABedingung, AWert: string):
  TGlobaleSucheZeilenEingaben;
begin
  Result := Default(TGlobaleSucheZeilenEingaben);
  Result[0].Feld := AName;
  Result[0].Bedingung := ABedingung;
  Result[0].Wert := AWert;
end;

procedure TTestAHW52GlobalSearch.TestGlobalSearchModelRules;
var
  Eingaben: TGlobaleSucheZeilenEingaben;
  Auftrag: TGlobaleSucheAuftrag;
  Person: TGlobaleSuchePerson;
  Ehe: TGlobaleSucheEhe;
  GehoertZuEhe: Boolean;
  Text: string;
begin
  AssertEquals('name', GlobaleSucheFeld('Name', GehoertZuEhe));
  AssertFalse(GehoertZuEhe);
  AssertEquals('verbind', GlobaleSucheFeld('Verbindung', GehoertZuEhe));
  AssertTrue(GehoertZuEhe);
  AssertEquals('', GlobaleSucheFeld('Partner-Name', GehoertZuEhe));

  Eingaben := Default(TGlobaleSucheZeilenEingaben);
  Eingaben[0].Feld := 'Name';
  Eingaben[0].Bedingung := 'in';
  Eingaben[0].Wert := 'mu';
  Eingaben[1].Verknuepfung := 'nicht';
  Eingaben[1].Feld := 'Geschlecht';
  Eingaben[1].Bedingung := '=';
  Eingaben[1].Wert := 'W';
  Eingaben[2].Verknuepfung := 'oder';
  Eingaben[2].Feld := 'Verbindung';
  Eingaben[2].Bedingung := '=';
  Eingaben[2].Wert := 'Ehes';
  Eingaben[3].Verknuepfung := 'und';
  Eingaben[3].Feld := 'Partner-Name';
  Eingaben[3].Bedingung := '=';
  Eingaben[3].Wert := 'Schmidt';
  Auftrag := ErzeugeGlobaleSucheAuftrag(Eingaben, 'Bonn');
  AssertEquals('Bonn', Auftrag.OrtFilter);
  AssertEquals(3, Length(Auftrag.Kriterien));
  AssertEquals('and', Auftrag.Kriterien[0].Verknuepfung);
  AssertFalse(Auftrag.Kriterien[0].Negiert);
  AssertEquals('name', Auftrag.Kriterien[0].Feld);
  AssertEquals('and not', Auftrag.Kriterien[1].Verknuepfung);
  AssertTrue(Auftrag.Kriterien[1].Negiert);
  AssertEquals('or', Auftrag.Kriterien[2].Verknuepfung);
  AssertTrue(Auftrag.Kriterien[2].GehoertZuEhe);
  AssertEquals('Schmidt', Auftrag.PartnerName);
  AssertEquals('=', Auftrag.PartnerBedingung);
  AssertTrue(GlobaleSucheBrauchtEhe(Auftrag));

  Text := GlobaleSucheKriterienText(Eingaben, 'Bonn');
  AssertTrue(Pos('Bonn' + #$A7 + 'Name%in%mu', Text) = 1);
  AssertTrue(Pos(#$A7 + 'nicht%Geschlecht%=%W', Text) > 0);
  AssertTrue(Pos(#$A7 + 'und%Partner-Name%=%Schmidt', Text) > 0);

  AssertTrue(GlobaleSucheBedingungPasst('Mueller', 'mu', 'in'));
  AssertTrue(GlobaleSucheBedingungPasst('Mueller', 'mueller', '='));
  AssertFalse(GlobaleSucheBedingungPasst('Mueller', 'Schmidt', '='));
  AssertTrue(GlobaleSucheBedingungPasst('1900', '1899', '>'));
  AssertTrue(GlobaleSucheBedingungPasst('10', '2', '>', True));
  AssertFalse(GlobaleSucheBedingungPasst('10', '2', '>', False));
  AssertTrue(GlobaleSucheBedingungPasst('10', '10', '<>') = False);

  Person := Default(TGlobaleSuchePerson);
  Person.Nummer := 10;
  Person.Name := 'Mueller';
  Person.Vornamen := 'Paul';
  Person.Geschlecht := 'M';
  Person.Gebort := 'Bonn';
  Person.Lebensort := 'Bonn';
  Ehe := Default(TGlobaleSucheEhe);
  Ehe.Nummer := 10;
  Ehe.Epnum := 20;
  Ehe.Hort := 'Bonn';
  Ehe.Verbind := 'Ehes';
  AssertTrue(GlobaleSucheOrtPasst(Person, Ehe, 'Bonn'));
  AssertTrue(GlobaleSucheOrtPasst(Person, Ehe, 'onn'));
  AssertFalse(GlobaleSucheOrtPasst(Person, Ehe, 'Koeln'));
  AssertTrue(GlobaleSuchePartnerPasst('Schmidt', '=', 'Schmidt'));
  AssertFalse(GlobaleSuchePartnerPasst('Berta', '=', 'Schmidt'));
  AssertTrue(GlobaleSuchePartnerPasst('Schm', 'in', 'Schmidt'));
  AssertFalse(GlobaleSuchePartnerPasst('schm', 'in', 'Schmidt'));
  AssertFalse(GlobaleSuchePartnerPasst('ann', 'in', 'Anna'));
  AssertTrue(GlobaleSuchePartnerPasst('Ann', 'in', 'Anna'));

  Eingaben := Default(TGlobaleSucheZeilenEingaben);
  Eingaben[0].Feld := 'Name';
  Eingaben[0].Bedingung := '=';
  Eingaben[0].Wert := 'Mueller';
  Eingaben[1].Verknuepfung := 'nicht';
  Eingaben[1].Feld := 'Vornamen';
  Eingaben[1].Bedingung := '=';
  Eingaben[1].Wert := 'Karl';
  Auftrag := ErzeugeGlobaleSucheAuftrag(Eingaben, '');
  Person.Name := 'Mueller';
  Person.Vornamen := 'Paul';
  AssertTrue(GlobaleSucheAuftragPasst(Person, Ehe, Auftrag));
  Person.Vornamen := 'Karl';
  AssertFalse(GlobaleSucheAuftragPasst(Person, Ehe, Auftrag));

  AssertEquals('', GlobaleSucheExportDatum('..'));
  AssertEquals('HK 12.1990', GlobaleSucheExportDatum('HK 12.1990'));
  AssertEquals('01.02.1990', GlobaleSucheExportDatum('01.02.1990'));
end;

procedure TTestAHW52GlobalSearch.TestGlobalSearchDruckDienst;
var
  Probe: TGlobaleSucheDruckPortProbe;
  Port: IGlobaleSucheDruckPort;
  Dienst: TGlobaleSucheDruckDienst;
  VM: TGlobaleSucheDruckViewModel;
begin
  Probe := TGlobaleSucheDruckPortProbe.Create;
  Port := Probe;
  Dienst := nil;
  VM := nil;
  try
    Probe.Anzahl := 3;
    Dienst := TGlobaleSucheDruckDienst.Create(Port);
    VM := TGlobaleSucheDruckViewModel.Create(Dienst);
    AssertTrue(VM.Druckbefehl = gsdeVorschauVorbereitet);
    AssertEquals('Modus;Treffer;Titelabfrage;Titelmerken;Datenquelle;' +
      'DatenOeffnen;Vorschau;', Probe.Ablauf);
    AssertEquals('Trefferliste', Probe.Titel);
    AssertEquals('Nr.       Name geb.am in ...', Probe.Untertitel);
    AssertEquals('Globale Suche', Probe.DialogTitel);
    AssertEquals('Überschrift: ', Probe.DialogPrompt);
    AssertTrue(Probe.VorschauDatenStimmt);

    Probe.Ablauf := '';
    Probe.Anzahl := 0;
    AssertTrue(VM.Druckbefehl = gsdeKeineTreffer);
    AssertEquals('Modus;Treffer;Meldung;', Probe.Ablauf);
    AssertEquals('Keine Suchergebnisse vorhanden.', Probe.Meldung);

    Probe.Ablauf := '';
    Probe.Anzahl := 1;
    Probe.AbbruchTitel := True;
    AssertTrue(VM.Druckbefehl = gsdeAbgebrochen);
    AssertEquals('Modus;Treffer;Titelabfrage;', Probe.Ablauf);
  finally
    VM.Free;
    Dienst.Free;
    Port := nil;
  end;
end;

procedure TTestAHW52GlobalSearch.TestConfiguredTenantGlobalSearch;
var
  Root, Tenant: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Selection: TDataSource;
  Ergebnisse: TGlobaleSucheErgebnisse;
  Eingaben: TGlobaleSucheZeilenEingaben;
  Auftrag: TGlobaleSucheAuftrag;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52GlobalSearch-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticSearchTenant(Tenant);
  Module := nil;
  Adapter := nil;
  try
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Selection := Module.OpenConfiguredPersonSelection;
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    Adapter.SelectPersonNumber(30);

    Eingaben := EingabenMit('Name', 'in', 'mueller');
    Auftrag := ErzeugeGlobaleSucheAuftrag(Eingaben, '');
    AssertEquals(2, Adapter.FuehreGlobaleSucheAus(Auftrag));
    AssertEquals(30, Selection.DataSet.FieldByName('Nummer').AsInteger);
    Adapter.LeseGlobaleSuchergebnisse(Ergebnisse);
    AssertEquals(2, Length(Ergebnisse));
    AssertEquals(40, Ergebnisse[0].Nummer);
    AssertEquals('Mueller Karl', Ergebnisse[0].Name);
    AssertEquals('*04', Ergebnisse[0].Gebtag);
    AssertEquals('04', Ergebnisse[0].Gebmonat);
    AssertEquals('1879', Ergebnisse[0].Gebjahr);
    AssertEquals('Bonn', Ergebnisse[0].Gebort);
    AssertEquals('+06', Ergebnisse[0].Sttag);
    AssertEquals('1940', Ergebnisse[0].Stjahr);
    AssertEquals('o-o 08', Ergebnisse[0].Htag);
    AssertEquals('1905', Ergebnisse[0].Hjahr);
    AssertEquals('Berlin', Ergebnisse[0].Hort);
    AssertEquals('Lehmann Clara', Ergebnisse[0].Hname);
    AssertEquals(10, Ergebnisse[1].Nummer);
    AssertEquals('Mueller Paul', Ergebnisse[1].Name);
    AssertEquals('ooK 05', Ergebnisse[1].Htag);
    AssertEquals('1910', Ergebnisse[1].Hjahr);
    AssertEquals('Schmidt Anna', Ergebnisse[1].Hname);

    Auftrag := ErzeugeGlobaleSucheAuftrag(EingabenMit('Name', '=', 'Schmidt'),
      '');
    AssertEquals(2, Adapter.FuehreGlobaleSucheAus(Auftrag));
    Adapter.LeseGlobaleSuchergebnisse(Ergebnisse);
    AssertEquals(20, Ergebnisse[0].Nummer);
    AssertEquals(30, Ergebnisse[1].Nummer);

    Eingaben := Default(TGlobaleSucheZeilenEingaben);
    Eingaben[0].Feld := 'Name';
    Eingaben[0].Bedingung := '=';
    Eingaben[0].Wert := 'Schmidt';
    Eingaben[1].Verknuepfung := 'nicht';
    Eingaben[1].Feld := 'Vornamen';
    Eingaben[1].Bedingung := '=';
    Eingaben[1].Wert := 'Anna';
    Auftrag := ErzeugeGlobaleSucheAuftrag(Eingaben, '');
    AssertEquals(1, Adapter.FuehreGlobaleSucheAus(Auftrag));
    Adapter.LeseGlobaleSuchergebnisse(Ergebnisse);
    AssertEquals(30, Ergebnisse[0].Nummer);

    Auftrag := ErzeugeGlobaleSucheAuftrag(EingabenMit('Name', 'in', 'mueller'),
      'Bonn');
    AssertEquals(2, Adapter.FuehreGlobaleSucheAus(Auftrag));

    Auftrag := ErzeugeGlobaleSucheAuftrag(EingabenMit('K.Heiratsort', '=',
      'Bonn'), '');
    AssertEquals(1, Adapter.FuehreGlobaleSucheAus(Auftrag));
    Adapter.LeseGlobaleSuchergebnisse(Ergebnisse);
    AssertEquals(10, Ergebnisse[0].Nummer);
    AssertEquals('ooK 05', Ergebnisse[0].Htag);

    Auftrag := ErzeugeGlobaleSucheAuftrag(EingabenMit('S.Heiratsort', '=',
      'Koeln'), '');
    AssertEquals(1, Adapter.FuehreGlobaleSucheAus(Auftrag));
    Adapter.LeseGlobaleSuchergebnisse(Ergebnisse);
    AssertEquals(10, Ergebnisse[0].Nummer);
    AssertEquals('ooK 05', Ergebnisse[0].Htag);

    Eingaben := Default(TGlobaleSucheZeilenEingaben);
    Eingaben[0].Feld := 'Partner-Name';
    Eingaben[0].Bedingung := '=';
    Eingaben[0].Wert := 'Schmidt';
    Auftrag := ErzeugeGlobaleSucheAuftrag(Eingaben, '');
    AssertEquals(1, Adapter.FuehreGlobaleSucheAus(Auftrag));
    Adapter.LeseGlobaleSuchergebnisse(Ergebnisse);
    AssertEquals(10, Ergebnisse[0].Nummer);

    Eingaben[0].Wert := 'Berta';
    Auftrag := ErzeugeGlobaleSucheAuftrag(Eingaben, '');
    AssertEquals(0, Adapter.FuehreGlobaleSucheAus(Auftrag));

    Auftrag := ErzeugeGlobaleSucheAuftrag(EingabenMit('Name', 'in', 'mueller'),
      'Hamburg');
    AssertEquals(0, Adapter.FuehreGlobaleSucheAus(Auftrag));

    AssertEquals(30, Selection.DataSet.FieldByName('Nummer').AsInteger);
  finally
    Adapter := nil;
    if Module <> nil then Module.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52GlobalSearch.TestConfiguredTenantGlobalSearchExportAndPreview;
var
  Root, Tenant, Dateiname: string;
  Module: TDataModule2;
  Adapter: IGenealogyDataModule;
  Eingaben: TGlobaleSucheZeilenEingaben;
  Auftrag: TGlobaleSucheAuftrag;
  Data: TDataSet;
  Seiten: TGlobaleSucheVorschauSeiten;
  Quelle: IReportPageSource;
  Definition: TReportPageDefinition;
  Bitmap: TBitmap;
  Lines: TStringList;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52GlobalSearchPreview-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticSearchTenant(Tenant);
  Dateiname := IncludeTrailingPathDelimiter(Root) + 'suche.txt';
  Module := nil;
  Adapter := nil;
  try
    Module := TDataModule2.PrepareConfiguredTenantWithSelection(nil, Tenant);
    Module.OpenConfiguredPersonSelection;
    Adapter := CreateGenealogyDataModuleAdapter(Module);
    Eingaben := EingabenMit('Name', 'in', 'mueller');
    Auftrag := ErzeugeGlobaleSucheAuftrag(Eingaben, '');
    AssertEquals(2, Adapter.FuehreGlobaleSucheAus(Auftrag));
    Adapter.SchreibeGlobaleSucheExport(Dateiname);
    AssertTrue(FileExists(Dateiname));
    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(Dateiname);
      AssertEquals(4, Lines.Count);
      AssertEquals('Nr.'#9'Name'#9'geb.am'#9'in'#9'gest.am'#9'in'#9'geh.am'#9
        + 'in'#9'den/...', Lines[0]);
      AssertEquals(' ', Lines[1]);
      AssertTrue(Pos('   40', Lines[2]) = 1);
      AssertTrue(Pos('Mueller Karl', Lines[2]) > 0);
      AssertTrue(Pos('04.04.1879', Lines[2]) > 0);
      AssertTrue(Pos('06.06.1940', Lines[2]) > 0);
      AssertTrue(Pos('o-o 08.08.1905', Lines[2]) > 0);
      AssertTrue(Pos('Lehmann Clara', Lines[2]) > 0);
    finally
      Lines.Free;
    end;

    Data := Adapter.GlobaleSuchergebnisseDaten;
    AssertNotNull(Data);
    AssertTrue(Data.Active);
    AssertEquals(2, Adapter.GlobaleSuchergebnisseAnzahl);
    Seiten := TGlobaleSucheVorschauSeiten.Create(Data, 'Trefferliste',
      'Nr.       Name geb.am in ...', 1123, 794);
    try
      AssertEquals(2, Seiten.Zeilenanzahl);
      AssertEquals('40', Seiten.Zellenwert[0, 0]);
      AssertEquals('Mueller Karl', Seiten.Zellenwert[0, 1]);
      AssertEquals('Lehmann Clara', Seiten.Zellenwert[0, 14]);
      AssertEquals('10', Seiten.Zellenwert[1, 0]);
      AssertEquals(1123, Seiten.Seite(0).Width);
      AssertEquals(794, Seiten.Seite(0).Height);
      AssertTrue(Seiten.Anzahl >= 1);
      Bitmap := TBitmap.Create;
      try
        Bitmap.SetSize(1123, 794);
        Seiten.ZeichneSeite(Bitmap.Canvas, 1123, 794, 0);
      finally
        Bitmap.Free;
      end;
    finally
      Seiten.Free;
    end;

    Quelle := ErzeugeGlobaleSucheVorschauSeiten(Data, 'Trefferliste',
      'Nr.       Name geb.am in ...');
    try
      AssertTrue(Quelle.GetPageCount >= 1);
      Definition := Quelle.GetPageDefinition(0);
      AssertEquals(842, Integer(Definition.WidthPoints));
      AssertEquals(596, Integer(Definition.HeightPoints));
      AssertTrue(Definition.Orientation = rpoLandscape);
      Bitmap := TBitmap.Create;
      try
        Bitmap.SetSize(842, 596);
        Quelle.RenderPage(0, Bitmap.Canvas, Rect(0, 0, 842, 596));
      finally
        Bitmap.Free;
      end;
    finally
      Quelle := nil;
    end;
  finally
    Adapter := nil;
    if Module <> nil then Module.Free;
    if FileExists(Dateiname) then DeleteFile(Dateiname);
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52GlobalSearch.TestForm18GlobalSearchDialog;
var
  Form: TTestForm18;
  Probe: TGlobalSearchVmProbe;
  EventProbe: TGlobalSearchEventProbe;
  VM: IAHW52GlobaleSucheViewModel;
  CloseAction: TCloseAction;
begin
  Application.Initialize;
  Form := TTestForm18.Create(nil);
  Probe := TGlobalSearchVmProbe.Create;
  EventProbe := TGlobalSearchEventProbe.Create;
  VM := Probe;
  try
    Form.SetViewModel(VM);
    Form.OnSucheAbgeschlossen := @EventProbe.Abgeschlossen;
    AssertTrue(Form.edtName is TTextHintEdit);
    AssertEquals('Suchwert eingeben', Form.edtName.TextHint);
    AssertEquals('Ort eingeben', Form.edtWert23.TextHint);
    AssertEquals(47, Form.cmbWert1.Items.Count);
    AssertEquals(7, Form.cmbWert2.Items.Count);
    AssertEquals(3, Form.cmbWert15.Items.Count);
    Form.FormShow(nil);
    AssertFalse(Form.btnSpeichern.Enabled);
    AssertFalse(Form.btnGedcomschr.Enabled);

    Form.cmbWert1.Text := 'lebt';
    Form.cmbWert1Exit(nil);
    AssertEquals('=', Form.cmbWert2.Text);
    AssertEquals('j', Form.edtName.Text);
    Form.sbtWert2Click(nil);
    AssertEquals('', Form.cmbWert1.Text);
    AssertEquals('', Form.cmbWert2.Text);
    AssertEquals('', Form.edtName.Text);

    Form.cmbWert22.Text := 'lebt';
    Form.cmbWert22Exit(nil);
    AssertEquals('=', Form.cmbWert21.Text);
    AssertEquals('j', Form.edtWert8.Text);
    Form.sbtWert9Click(nil);
    AssertEquals('', Form.edtWert8.Text);

    Form.edtWert23.Text := 'Bonn';
    Form.cmbWert1.Text := 'Name';
    Form.cmbWert2.Text := 'in';
    Form.edtName.Text := 'mu';
    Form.cmbWert3.Text := 'Geschlecht';
    Form.cmbWert4.Text := '=';
    Form.edtVorname.Text := 'M';
    Form.cmbWert15.Text := 'und';
    Probe.Ergebnis := 2;
    Form.sbtSuchenClick(nil);
    AssertEquals(1, Probe.SuchCalls);
    AssertEquals('Bonn', Probe.Auftrag.OrtFilter);
    AssertEquals(2, Length(Probe.Auftrag.Kriterien));
    AssertEquals('name', Probe.Auftrag.Kriterien[0].Feld);
    AssertEquals('in', Probe.Auftrag.Kriterien[0].Bedingung);
    AssertEquals('mu', Probe.Auftrag.Kriterien[0].Wert);
    AssertEquals('and', Probe.Auftrag.Kriterien[1].Verknuepfung);
    AssertEquals('geschlecht', Probe.Auftrag.Kriterien[1].Feld);
    AssertTrue(Form.btnSpeichern.Enabled);
    AssertFalse(Form.btnGedcomschr.Enabled);
    AssertEquals(1, EventProbe.Calls);
    AssertEquals('Bonn', EventProbe.Ort);
    AssertTrue(Pos('Bonn' + #$A7 + 'Name%in%mu', gSuchKriterien) = 1);

    Form.SaveFileName := 'export';
    Form.AcceptSave := True;
    Form.btnSpeichernClick(nil);
    AssertEquals(1, Probe.ExportCalls);
    AssertEquals('export.txt', Probe.ExportFile);
    AssertEquals(1, Form.HintCalls);

    Form.SaveFileName := 'andere.txt';
    Form.btnSpeichernClick(nil);
    AssertEquals(2, Probe.ExportCalls);
    AssertEquals('andere.txt', Probe.ExportFile);

    Form.edtWert23.Text := 'Trier';
    CloseAction := caHide;
    Form.FormClose(nil, CloseAction);
    AssertEquals('Trier', gStrWert18);
  finally
    VM := nil;
    Form.Free;
    EventProbe.Free;
  end;
end;

procedure TTestAHW52GlobalSearch.TestMainWindowGlobalSearchMenuAndResults;
var
  Root, Tenant: string;
  Main: TAHNHauptfenster;
  GlobalItem, LastItem, ShowItem, PrintItem: TMenuItem;
  EditFrame: TBearbeitenFrame;
  Data: TDataSet;
  Eingaben: TGlobaleSucheZeilenEingaben;
  Auftrag: TGlobaleSucheAuftrag;
  Number: Integer;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52GlobalSearchMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticSearchTenant(Tenant);
  Main := nil;
  try
    Main := TAHNHauptfenster.Create(nil);
    GlobalItem := Main.FindComponent('GlobaleSuche1') as TMenuItem;
    LastItem := Main.FindComponent('LetzteSuche1') as TMenuItem;
    ShowItem := Main.FindComponent('anzeigen1') as TMenuItem;
    PrintItem := Main.FindComponent('drucken1') as TMenuItem;
    AssertNotNull(GlobalItem);
    AssertNotNull(LastItem);
    AssertNotNull(ShowItem);
    AssertNotNull(PrintItem);
    AssertEquals('Globale Suche', GlobalItem.Caption);
    AssertEquals('Suchen1', GlobalItem.Parent.Name);
    AssertEquals('Letzte Suche', LastItem.Caption);
    AssertEquals('anzeigen', ShowItem.Caption);
    AssertEquals('drucken', PrintItem.Caption);
    AssertEquals('LetzteSuche1', ShowItem.Parent.Name);
    AssertEquals('LetzteSuche1', PrintItem.Parent.Name);
    AssertTrue(Assigned(GlobalItem.OnClick));
    AssertTrue(Assigned(ShowItem.OnClick));
    AssertTrue(Assigned(PrintItem.OnClick));
    AssertFalse(GlobalItem.Enabled);
    AssertFalse(ShowItem.Enabled);

    Main.SwitchTenant(Tenant);
    AssertTrue(GlobalItem.Enabled);
    AssertTrue(LastItem.Enabled);
    AssertTrue(ShowItem.Enabled);
    AssertTrue(PrintItem.Enabled);
    EditFrame := Main.FindComponent('BearbeitenFrame') as TBearbeitenFrame;
    AssertNotNull(EditFrame);
    Data := EditFrame.dbeVornamen.DataSource.DataSet;
    AssertTrue(Data.Locate('Nummer', 30, []));

    Eingaben := EingabenMit('Name', 'in', 'mueller');
    Auftrag := ErzeugeGlobaleSucheAuftrag(Eingaben, '');
    AssertEquals(2, Main.GlobaleSucheAusfuehren(Auftrag, ''));
    AssertEquals(30, Data.FieldByName('Nummer').AsInteger);
    AssertTrue(EditFrame.grdListe.Visible);
    AssertEquals(5, EditFrame.grdListe.RowCount);
    AssertEquals('Globale Suche', EditFrame.grdListe.Cells[1, 0]);
    AssertEquals('40', EditFrame.grdListe.Cells[0, 2]);
    AssertEquals('Mueller Karl', EditFrame.grdListe.Cells[1, 2]);
    AssertEquals('* 1879', EditFrame.grdListe.Cells[2, 2]);
    AssertEquals('o-o1905', EditFrame.grdListe.Cells[3, 2]);
    AssertEquals('10', EditFrame.grdListe.Cells[0, 3]);
    AssertEquals('Mueller Paul', EditFrame.grdListe.Cells[1, 3]);
    AssertEquals('ooK1910', EditFrame.grdListe.Cells[3, 3]);
    AssertTrue(EditFrame.ListenSprungnummer(2, Number));
    AssertEquals(40, Number);
    AssertEquals(22, EditFrame.grdListe.HelpContext);

    EditFrame.grdListe.Visible := False;
    ShowItem.OnClick(ShowItem);
    AssertTrue(EditFrame.grdListe.Visible);

    Auftrag := ErzeugeGlobaleSucheAuftrag(EingabenMit('Name', 'in', 'mueller'),
      'Bonn');
    AssertEquals(2, Main.GlobaleSucheAusfuehren(Auftrag, 'Bonn'));
    AssertEquals('Ort = Bonn', EditFrame.grdListe.Cells[1, 0]);

    Auftrag := ErzeugeGlobaleSucheAuftrag(EingabenMit('Name', '=', 'fehlt'),
      '');
    AssertEquals(0, Main.GlobaleSucheAusfuehren(Auftrag, ''));
    AssertEquals('Ort = Bonn', EditFrame.grdListe.Cells[1, 0]);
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
  RegisterTest(TTestAHW52GlobalSearch);
end.
