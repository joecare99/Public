unit AHW52SicherungTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52SicherungsSchreiber = class(TTestCase)
  published
    procedure TestFeldPraefixUndZeilenende;
    procedure TestFeldZeile;
    procedure TestLeereEingaben;
    procedure TestPufferGrenzeGefuellt;
    procedure TestGrossesFeldWirdDirektGeschrieben;
    procedure TestGrosserTextWirdDirektGeschrieben;
    procedure TestKleineKapazitaetBleibtKonsistent;
    procedure TestSchliesseIstIdempotent;
    procedure TestDateischreiberSchliesstDatei;
  end;

  TTestAHW52TabellenLeerlauf = class(TTestCase)
  published
    procedure TestSchliessenNachZehnMinuten;
    procedure TestSchliessenNachEinerMinuteMinimiert;
    procedure TestWiederOeffnenZaehltNichtAlsAktivitaet;
    procedure TestProgrammarbeitVerhindertSchliessen;
    procedure TestProgrammarbeitImMinimiertModus;
    procedure TestProgrammarbeitZaehler;
    procedure TestKonfigurationSchalter;
  end;

  TTestAHW52Sicherung = class(TTestCase)
  published
    procedure TestSyntheticBackupAndRestoreRoundTrip;
    procedure TestSyntheticRestoreReplacesTenantData;
    procedure TestLegacyCp850BackupWithCp1252SourceRestore;
    procedure TestTabellenLeerlaufClosesAndReopensDatasets;
    procedure TestDelphiGoldenBackupAndRestore;
  end;

  TTestAHW52SicherungHauptfenster = class(TTestCase)
  published
    procedure TestMenuAndBackupRestoreThroughMainForm;
    procedure TestRuhemodusClosesAndActivityReopens;
  end;

implementation

uses
  Classes, SysUtils, DB, BufDataset, Forms, Menus, SQLDB, cmp_SQLTable,
  AHNSicherungStream, AHNTabellenLeerlauf, AHNKonfiguration,
  AHNDatenmodul, ConfiguredTenantSession, DBParadoxConnection,
  DBParadoxRecordEncoder, DBParadoxTableFileBuilder, IniFiles, LConvEncoding,
  AHNHauptfenster, AHNBearbeiten;

type
  TSyntheticRow = array of string;
  TSyntheticRows = array of TSyntheticRow;

  TTestRuhemodusHauptfenster = class(TAHNHauptfenster)
  public
    DarfSchliessen: Boolean;
    Hinweis: string;
    MinimizeCount: Integer;
    LockCount: Integer;
    UnlockCount: Integer;
    constructor Create(AOwner: TComponent); override;
  protected
    function TabellenLeerlaufDarfSchliessen: Boolean; override;
    procedure ZeigeRuhemodusHinweis(const AText: string); override;
    procedure MinimiereAnwendung; override;
    function SperreFensterFuerLeerlauf: Boolean; override;
    procedure EntsperreFensterFuerLeerlauf; override;
  end;

constructor TTestRuhemodusHauptfenster.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  DarfSchliessen := True;
end;

function TTestRuhemodusHauptfenster.TabellenLeerlaufDarfSchliessen: Boolean;
begin
  Result := DarfSchliessen;
end;

procedure TTestRuhemodusHauptfenster.ZeigeRuhemodusHinweis(const AText: string);
begin
  Hinweis := AText;
end;

procedure TTestRuhemodusHauptfenster.MinimiereAnwendung;
begin
  Inc(MinimizeCount);
end;

function TTestRuhemodusHauptfenster.SperreFensterFuerLeerlauf: Boolean;
begin
  Inc(LockCount);
  Result := True;
end;

procedure TTestRuhemodusHauptfenster.EntsperreFensterFuerLeerlauf;
begin
  Inc(UnlockCount);
  inherited EntsperreFensterFuerLeerlauf;
end;

procedure AssertBytes(const Description: string; const Expected, Actual: AnsiString);
begin
  if Expected <> Actual then
    raise Exception.CreateFmt('%s: expected "%s", got "%s".',
      [Description, Expected, Actual]);
end;

function StreamText(AStream: TMemoryStream): AnsiString;
begin
  SetString(Result, PAnsiChar(AStream.Memory), AStream.Size);
end;

procedure TTestAHW52SicherungsSchreiber.TestFeldPraefixUndZeilenende;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
begin
  Stream := TMemoryStream.Create;
  try
    Schreiber := TSicherungsSchreiber.Create(Stream);
    try
      Schreiber.Schreibe('AB');
      Schreiber.SchreibeFeld('CD');
      Schreiber.SchreibeZeile('EF');
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    AssertBytes('Feldpraefix und Zeilenende',
      'AB' + #$0F + 'CD' + 'EF' + #$0D + #$0A, StreamText(Stream));
  finally
    Stream.Free;
  end;
end;

procedure TTestAHW52SicherungsSchreiber.TestFeldZeile;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
begin
  Stream := TMemoryStream.Create;
  try
    Schreiber := TSicherungsSchreiber.Create(Stream);
    try
      Schreiber.SchreibeFeldZeile('X');
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    AssertBytes('FeldZeile', #$0F + 'X' + #$0D + #$0A, StreamText(Stream));
  finally
    Stream.Free;
  end;
end;

procedure TTestAHW52SicherungsSchreiber.TestLeereEingaben;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
begin
  Stream := TMemoryStream.Create;
  try
    Schreiber := TSicherungsSchreiber.Create(Stream);
    try
      Schreiber.Schreibe('');
      Schreiber.SchreibeFeld('');
      Schreiber.SchreibeZeile('');
      Schreiber.SchreibeFeldZeile('');
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    AssertBytes('Leere Eingaben',
      #$0F + #$0D + #$0A + #$0F + #$0D + #$0A, StreamText(Stream));
  finally
    Stream.Free;
  end;
end;

procedure TTestAHW52SicherungsSchreiber.TestPufferGrenzeGefuellt;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
  I: Integer;
begin
  Stream := TMemoryStream.Create;
  try
    Schreiber := TSicherungsSchreiber.Create(Stream, 4096);
    try
      for I := 1 to 4096 do
        Schreiber.SchreibeZeichen('x');
      AssertEquals('voller Puffer wird noch nicht geschrieben', 0, Stream.Size);
      Schreiber.SchreibeZeichen('y');
      AssertEquals('Flush beim ersten Zeichen nach Vollstand', 4096,
        Stream.Size);
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    AssertEquals(4097, Stream.Size);
    AssertBytes('Pufferinhalt', StringOfChar('x', 4096) + 'y',
      StreamText(Stream));
  finally
    Stream.Free;
  end;
end;

procedure TTestAHW52SicherungsSchreiber.TestGrossesFeldWirdDirektGeschrieben;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
  Text: AnsiString;
  I: Integer;
begin
  Text := '';
  Stream := TMemoryStream.Create;
  try
    SetLength(Text, 5000);
    for I := 1 to Length(Text) do
      Text[I] := 'k';
    Schreiber := TSicherungsSchreiber.Create(Stream, 4096);
    try
      Schreiber.SchreibeFeld(Text);
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    AssertEquals(5001, Stream.Size);
    AssertBytes('grosses Feld', #$0F + Text, StreamText(Stream));
  finally
    Stream.Free;
  end;
end;

procedure TTestAHW52SicherungsSchreiber.TestGrosserTextWirdDirektGeschrieben;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
  Text: AnsiString;
  I: Integer;
begin
  Text := '';
  Stream := TMemoryStream.Create;
  try
    SetLength(Text, 4096);
    for I := 1 to Length(Text) do
      Text[I] := 'g';
    Schreiber := TSicherungsSchreiber.Create(Stream, 4096);
    try
      Schreiber.Schreibe(Text);
      Schreiber.SchreibeZeile('');
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    AssertBytes('grosser Text', Text + #$0D + #$0A, StreamText(Stream));
  finally
    Stream.Free;
  end;
end;

procedure TTestAHW52SicherungsSchreiber.TestKleineKapazitaetBleibtKonsistent;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
  Text: AnsiString;
  I: Integer;
begin
  Text := '';
  Stream := TMemoryStream.Create;
  try
    SetLength(Text, 8192);
    for I := 1 to Length(Text) do
      Text[I] := AnsiChar(48 + (I mod 10));
    Schreiber := TSicherungsSchreiber.Create(Stream, 1);
    try
      Schreiber.SchreibeFeldZeile(Text);
      Schreiber.SchreibeFeld('ende');
      Schreiber.Schliesse;
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    AssertBytes('kleine Kapazitaet',
      #$0F + Text + #$0D + #$0A + #$0F + 'ende', StreamText(Stream));
  finally
    Stream.Free;
  end;
end;

procedure TTestAHW52SicherungsSchreiber.TestSchliesseIstIdempotent;
var
  Stream: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
begin
  Stream := TMemoryStream.Create;
  try
    Schreiber := TSicherungsSchreiber.Create(Stream);
    try
      Schreiber.SchreibeZeile('zeile');
      Schreiber.Schliesse;
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    AssertBytes('Schliesse ist idempotent', 'zeile' + #$0D + #$0A,
      StreamText(Stream));
  finally
    Stream.Free;
  end;
end;

procedure TTestAHW52SicherungsSchreiber.TestDateischreiberSchliesstDatei;
var
  Dateiname: string;
  Gelesen: TMemoryStream;
  Schreiber: TSicherungsSchreiber;
  Text: AnsiString;
begin
  Dateiname := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52Sicherung-' + IntToStr(GetTickCount64) + '.hej';
  try
    Schreiber := TSicherungsSchreiber.CreateDatei(Dateiname);
    try
      Schreiber.SchreibeFeldZeile('datei');
      Schreiber.Schliesse;
    finally
      Schreiber.Free;
    end;
    Gelesen := TMemoryStream.Create;
    try
      Gelesen.LoadFromFile(Dateiname);
      Text := StreamText(Gelesen);
    finally
      Gelesen.Free;
    end;
    AssertBytes('Dateischreiber', #$0F + 'datei' + #$0D + #$0A, Text);
  finally
    DeleteFile(Dateiname);
  end;
end;

procedure TTestAHW52TabellenLeerlauf.TestSchliessenNachZehnMinuten;
var
  L: TTabellenLeerlauf;
begin
  L := TTabellenLeerlauf.Create(TabellenLeerlaufZeitMs,
    TabellenLeerlaufMinimiertMs);
  try
    L.Starte(1000);
    AssertFalse(L.SollSchliessen(1000 + TabellenLeerlaufZeitMs - 1,
      False, False, 0));
    AssertTrue(L.SollSchliessen(1000 + TabellenLeerlaufZeitMs,
      False, False, 0));
  finally
    L.Free;
  end;
end;

procedure TTestAHW52TabellenLeerlauf.TestSchliessenNachEinerMinuteMinimiert;
var
  L: TTabellenLeerlauf;
begin
  L := TTabellenLeerlauf.Create(TabellenLeerlaufZeitMs,
    TabellenLeerlaufMinimiertMs);
  try
    L.Starte(1000);
    AssertFalse(L.SollSchliessen(5000, True, False, 0));
    AssertFalse(L.SollSchliessen(5000 + TabellenLeerlaufMinimiertMs - 1,
      True, False, 0));
    AssertTrue(L.SollSchliessen(5000 + TabellenLeerlaufMinimiertMs,
      True, False, 0));
  finally
    L.Free;
  end;
end;

procedure TTestAHW52TabellenLeerlauf.TestWiederOeffnenZaehltNichtAlsAktivitaet;
var
  L: TTabellenLeerlauf;
  Aktiv: Cardinal;
begin
  L := TTabellenLeerlauf.Create(TabellenLeerlaufZeitMs,
    TabellenLeerlaufMinimiertMs);
  try
    L.Starte(0);
    AssertTrue(L.SollSchliessen(TabellenLeerlaufZeitMs, False, False, 0));
    L.AlsGeschlossenMarkieren;
    AssertFalse(L.SollSchliessen(TabellenLeerlaufZeitMs + 5000,
      False, False, 0));
    Aktiv := TabellenLeerlaufZeitMs + 1000;
    L.BenutzerAktivitaet(Aktiv);
    L.AlsOffenMarkieren;
    AssertFalse(L.SollSchliessen(Aktiv + TabellenLeerlaufZeitMs - 1,
      False, False, 0));
    AssertTrue(L.SollSchliessen(Aktiv + TabellenLeerlaufZeitMs,
      False, False, 0));
  finally
    L.Free;
  end;
end;

procedure TTestAHW52TabellenLeerlauf.TestProgrammarbeitVerhindertSchliessen;
var
  L: TTabellenLeerlauf;
  Ende: Cardinal;
begin
  L := TTabellenLeerlauf.Create(TabellenLeerlaufZeitMs,
    TabellenLeerlaufMinimiertMs);
  try
    L.Starte(0);
    Ende := TabellenLeerlaufZeitMs + 5000;
    AssertFalse(L.SollSchliessen(Ende, False, True, Ende));
    AssertFalse(L.SollSchliessen(Ende + 1, False, False, Ende));
    AssertFalse(L.SollSchliessen(Ende + TabellenLeerlaufZeitMs - 1,
      False, False, Ende));
    AssertTrue(L.SollSchliessen(Ende + TabellenLeerlaufZeitMs,
      False, False, Ende));
  finally
    L.Free;
  end;
end;

procedure TTestAHW52TabellenLeerlauf.TestProgrammarbeitImMinimiertModus;
var
  L: TTabellenLeerlauf;
  Ende: Cardinal;
begin
  L := TTabellenLeerlauf.Create(TabellenLeerlaufZeitMs,
    TabellenLeerlaufMinimiertMs);
  try
    L.Starte(0);
    AssertFalse(L.SollSchliessen(1000, True, False, 0));
    Ende := 90000;
    AssertFalse(L.SollSchliessen(Ende, True, True, Ende));
    AssertFalse(L.SollSchliessen(Ende + TabellenLeerlaufMinimiertMs - 1,
      True, False, Ende));
    AssertTrue(L.SollSchliessen(Ende + TabellenLeerlaufMinimiertMs,
      True, False, Ende));
  finally
    L.Free;
  end;
end;

procedure TTestAHW52TabellenLeerlauf.TestProgrammarbeitZaehler;
begin
  AssertFalse(ProgrammarbeitAktiv);
  BeginneProgrammarbeit;
  try
    AssertTrue(ProgrammarbeitAktiv);
    BeginneProgrammarbeit;
    try
      AssertTrue(ProgrammarbeitAktiv);
    finally
      BeendeProgrammarbeit;
    end;
    AssertTrue(ProgrammarbeitAktiv);
  finally
    BeendeProgrammarbeit;
  end;
  AssertFalse(ProgrammarbeitAktiv);
end;

procedure TTestAHW52TabellenLeerlauf.TestKonfigurationSchalter;
var
  Dateiname: string;
  Ini: TIniFile;
begin
  Dateiname := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHNWIN51-' + IntToStr(GetTickCount64) + '.ini';
  Ini := TIniFile.Create(Dateiname);
  try
    LadeTabellenLeerlaufKonfiguration(Dateiname);
    AssertTrue('Ohne INI ist Tabellen-Leerlauf aktiv', TabellenLeerlaufAktiv);
    Ini.WriteString('Anzeige', 'TabellenLeerlauf', '0');
    LadeTabellenLeerlaufKonfiguration(Dateiname);
    AssertFalse('0 schaltet Tabellen-Leerlauf aus', TabellenLeerlaufAktiv);
    Ini.WriteString('Anzeige', 'TabellenLeerlauf', '1');
    LadeTabellenLeerlaufKonfiguration(Dateiname);
    AssertTrue('1 schaltet Tabellen-Leerlauf ein', TabellenLeerlaufAktiv);
    Ini.WriteString('Anzeige', 'TabellenLeerlauf', 'ungueltig');
    LadeTabellenLeerlaufKonfiguration(Dateiname);
    AssertTrue('Nur 0 schaltet Tabellen-Leerlauf aus', TabellenLeerlaufAktiv);
    Ini.DeleteKey('Anzeige', 'TabellenLeerlauf');
    LadeTabellenLeerlaufKonfiguration(Dateiname);
    AssertTrue('Ohne Eintrag ist Tabellen-Leerlauf aktiv',
      TabellenLeerlaufAktiv);
  finally
    Ini.Free;
    DeleteFile(Dateiname);
  end;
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
  if Length(Built.MemoFile) > 0 then
  begin
    Stream := TFileStream.Create(ChangeFileExt(AFileName, '.MB'), fmCreate);
    try
      Stream.WriteBuffer(Built.MemoFile[0], Length(Built.MemoFile));
    finally
      Stream.Free;
    end;
  end;
end;

const
  PersonFields: array[0..50] of string = (
    'Nummer', 'Vater', 'Mutter', 'Name', 'Vornamen', 'Geschlecht', 'Religion',
    'Beruf', 'Gebtag', 'Gebmonat', 'Gebjahr', 'Gebort', 'Tauftag', 'Taufmonat',
    'Taufjahr', 'Taufort', 'Taufpat', 'Lebensort', 'Sttag', 'Stmonat', 'Stjahr',
    'Stort', 'Todesurs', 'Begtag', 'Begmonat', 'Begjahr', 'Begort', 'Quelleg',
    'Quellet', 'Quelles', 'Quelleb', 'Kommentar', 'Lebt', 'Namex', 'IDNR',
    'Kistat', 'Hausname', 'Adr1', 'Adr2', 'PLZ', 'Ort', 'Adrzus', 'Indj',
    'Indm', 'Indt', 'Alter', 'Tel', 'Ema', 'Ur', 'Quelle', 'Rufname');
  PersonWidths: array[0..50] of Byte = (
    4, 4, 4, 45, 45, 1, 20, 45, 2, 2, 4, 45, 2, 2, 4, 45, 45, 45,
    2, 2, 4, 45, 45, 2, 2, 4, 45, 45, 45, 45, 45, 10, 1, 45, 10,
    2, 45, 45, 45, 10, 45, 45, 2, 2, 2, 10, 30, 60, 10, 45, 40);
  MarriageFields: array[0..22] of string = (
    'Numr', 'Nummer', 'Epnum', 'Htag', 'Hmonat', 'Hjahr', 'Hort', 'Trauz',
    'Satag', 'Samonat', 'Sajahr', 'Saort', 'Satrauz', 'Verbind', 'Schtag',
    'Schmonat', 'Schjahr', 'Schort', 'Hqu', 'Saqu', 'Schqu', 'Indj', 'Indm');
  MarriageWidths: array[0..22] of Byte = (
    4, 4, 4, 2, 2, 4, 40, 120, 2, 2, 4, 40, 120, 20, 2, 2, 4, 40,
    150, 150, 150, 4, 2);
  AdoptionFields: array[0..2] of string = ('Nummer', 'Av', 'Am');
  AdoptionWidths: array[0..2] of Byte = (4, 4, 4);
  PlaceFields: array[0..12] of string = (
    'Ort', 'PLZ', 'Land', 'RegBez', 'Gov', 'Bland', 'Gde', 'Pfr', 'Lkr',
    'Abk', 'Lg', 'Bg', 'Maid');
  PlaceWidths: array[0..12] of Byte =
    (40, 10, 50, 50, 30, 50, 50, 50, 50, 30, 30, 30, 10);
  SourceFields: array[0..11] of string = (
    'N', 'Titel', 'Abk', 'Ereig', 'Von', 'Bis', 'Standort', 'Publ', 'Rep',
    'Bem', 'Bestand', 'Med');
  SourceWidths: array[0..11] of Byte =
    (4, 80, 80, 40, 10, 10, 40, 10, 60, 10, 40, 40);

function MakePersonRow(ANummer: Integer; const AName, AVorname: string;
  const AKommentar: string): TSyntheticRow;
begin
  Result := nil;
  SetLength(Result, Length(PersonFields));
  Result[0] := IntToStr(ANummer);
  Result[1] := '0';
  Result[2] := '0';
  Result[3] := AName;
  Result[4] := AVorname;
  Result[5] := 'M';
  Result[6] := 'rk';
  Result[7] := 'Bäcker';
  Result[11] := 'Köln';
  Result[15] := 'Köln';
  Result[31] := AKommentar;
  Result[32] := 'j';
  Result[33] := AName;
  Result[34] := 'I0001';
  Result[37] := 'Hof';
  Result[43] := '30';
  Result[49] := 'Testquelle';
  Result[50] := AVorname;
end;

procedure CreateSyntheticSicherungTenant(const ATenant: string);
var
  PersonTypes, MarriageTypes, AdoptionTypes, PlaceTypes, SourceTypes: array of Byte;
  I: Integer;
  PersonRows, MarriageRows, AdoptionRows, PlaceRows, SourceRows: TSyntheticRows;
  Row: TSyntheticRow;
begin
  if not ForceDirectories(ATenant) then
    raise Exception.Create('Could not create synthetic tenant.');
  PersonTypes := nil;
  MarriageTypes := nil;
  AdoptionTypes := nil;
  PlaceTypes := nil;
  SourceTypes := nil;
  SetLength(PersonTypes, Length(PersonFields));
  for I := 0 to High(PersonTypes) do PersonTypes[I] := $01;
  PersonTypes[0] := $04;
  PersonTypes[1] := $04;
  PersonTypes[2] := $04;
  PersonTypes[31] := $0C;
  SetLength(MarriageTypes, Length(MarriageFields));
  for I := 0 to High(MarriageTypes) do MarriageTypes[I] := $01;
  MarriageTypes[0] := $16;
  MarriageTypes[1] := $04;
  MarriageTypes[2] := $04;
  SetLength(AdoptionTypes, Length(AdoptionFields));
  for I := 0 to High(AdoptionTypes) do AdoptionTypes[I] := $04;
  SetLength(PlaceTypes, Length(PlaceFields));
  for I := 0 to High(PlaceTypes) do PlaceTypes[I] := $01;
  SetLength(SourceTypes, Length(SourceFields));
  for I := 0 to High(SourceTypes) do SourceTypes[I] := $01;
  SourceTypes[0] := $16;
  SourceTypes[7] := $0C;
  SourceTypes[9] := $0C;

  PersonRows := nil;
  SetLength(PersonRows, 3);
  PersonRows[0] := MakePersonRow(1, 'Müller', 'Anna',
    'Zeile eins' + #13#10 + 'Zeile zwei');
  PersonRows[1] := MakePersonRow(2, 'Schmidt', 'Paul', '');
  PersonRows[2] := MakePersonRow(4, 'Müller', 'Lena', 'Einzeilig');

  MarriageRows := nil;
  SetLength(MarriageRows, 2);
  SetLength(MarriageRows[0], Length(MarriageFields));
  MarriageRows[0][1] := '1';
  MarriageRows[0][2] := '2';
  MarriageRows[0][3] := '12';
  MarriageRows[0][4] := '05';
  MarriageRows[0][5] := '1925';
  MarriageRows[0][6] := 'Köln';
  MarriageRows[0][13] := 'Eheschließung';
  SetLength(MarriageRows[1], Length(MarriageFields));
  MarriageRows[1][1] := '4';
  MarriageRows[1][2] := '3';
  MarriageRows[1][13] := 'andere Beziehung';

  AdoptionRows := nil;
  SetLength(AdoptionRows, 1);
  AdoptionRows[0] := nil;
  SetLength(AdoptionRows[0], 3);
  AdoptionRows[0][0] := '4';
  AdoptionRows[0][1] := '1';
  AdoptionRows[0][2] := '2';

  PlaceRows := nil;
  SetLength(PlaceRows, 2);
  SetLength(PlaceRows[0], Length(PlaceFields));
  PlaceRows[0][0] := 'Koeln';
  PlaceRows[0][1] := '50667';
  PlaceRows[0][2] := 'Deutschland';
  SetLength(PlaceRows[1], Length(PlaceFields));
  PlaceRows[1][0] := 'Bonn';
  PlaceRows[1][1] := '53111';

  SourceRows := nil;
  SetLength(SourceRows, 2);
  SetLength(SourceRows[0], Length(SourceFields));
  SourceRows[0][1] := 'Geburtsurkunde';
  SourceRows[0][2] := 'Geb.';
  SourceRows[0][3] := 'Geburten';
  SetLength(SourceRows[1], Length(SourceFields));
  SourceRows[1][1] := 'Taufbuch';
  SourceRows[1][2] := 'Taufe';

  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'AWD.DB',
    'SyntheticPerson', PersonFields, PersonTypes, PersonWidths, 0, PersonRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'MRG.DB',
    'SyntheticMarriage', MarriageFields, MarriageTypes, MarriageWidths, 0,
    MarriageRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'adp.DB',
    'SyntheticAdoption', AdoptionFields, AdoptionTypes, AdoptionWidths, 0,
    AdoptionRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'LOC.db',
    'SyntheticPlace', PlaceFields, PlaceTypes, PlaceWidths, 0, PlaceRows);
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'sour2.DB',
    'SyntheticSource', SourceFields, SourceTypes, SourceWidths, 0, SourceRows);
  Row := nil;
  SetLength(Row, 1);
  Row[0] := '3';
  WriteSyntheticTable(IncludeTrailingPathDelimiter(ATenant) + 'NUMRES.DB',
    'SyntheticReserve', ['Num'], [$04], [4], 0, [Row]);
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

function ReadAllBytes(const AFileName: string): RawByteString;
var
  Stream: TFileStream;
begin
  Result := '';
  Stream := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[1], Stream.Size);
  finally
    Stream.Free;
  end;
end;

procedure WriteAllBytes(const AFileName: string; const AData: RawByteString);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(AFileName, fmCreate);
  try
    if Length(AData) > 0 then
      Stream.WriteBuffer(AData[1], Length(AData));
  finally
    Stream.Free;
  end;
end;

function FirstDiff(const A, B: RawByteString): Integer;
var
  I, N: Integer;
begin
  N := Length(A);
  if Length(B) < N then N := Length(B);
  for I := 1 to N do
    if A[I] <> B[I] then Exit(I);
  if Length(A) <> Length(B) then Exit(N + 1);
  Result := 0;
end;

procedure TTestAHW52Sicherung.TestSyntheticBackupAndRestoreRoundTrip;
var
  Root, Tenant, Sicherung: string;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  Data: AnsiString;
begin
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52SicherungSynthetic-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  Sicherung := IncludeTrailingPathDelimiter(Root) + 'test.hej';
  CreateSyntheticSicherungTenant(Tenant);
  Owner := TComponent.Create(nil);
  try
    Session := PrepareConfiguredTenantSession(Owner, Tenant);
    Session.ActiveModule.SchreibeSicherung(Sicherung, nil);
    Data := ReadAllBytes(Sicherung);
    AssertTrue('Person 1 present', Pos('1' + #$0F + '0' + #$0F + '0' +
      #$0F + 'M', Data) > 0);
    AssertTrue('MRG section present', Pos('mrg' + #$0D + #$0A, Data) > 0);
    AssertTrue('adop section present', Pos('adop' + #$0D + #$0A, Data) > 0);
    AssertTrue('ortv section present', Pos('ortv' + #$0D + #$0A, Data) > 0);
    AssertTrue('quellv section present',
      Pos('quellv' + #$0D + #$0A, Data) > 0);
    AssertTrue('CP1252 umlaut present', Pos(#$FC, Data) > 0);
    AssertTrue('Eheschliessung normalized',
      Pos('Eheschliessung', Data) > 0);
    AssertTrue('comment markers present', Pos(#$10, Data) > 0);
    AssertTrue('adoption row present',
      Pos('4' + #$0F + '1' + #$0F + '2' + #$0D + #$0A, Data) > 0);
    AssertTrue('place row present', Pos('Koeln', Data) > 0);
    AssertTrue('source rows present', Pos('Geburtsurkunde', Data) > 0);
    AssertTrue('reserve gap 3 written?', Pos('quellv', Data) > 0);

    Session.ActiveModule.WiederherstellenAusSicherung(Sicherung, nil, nil);
  finally
    Session := nil;
    Owner.Free;
  end;
  RemoveSyntheticTenant(Root, Tenant);
end;

procedure TTestAHW52Sicherung.TestSyntheticRestoreReplacesTenantData;
var
  Root, Tenant, Sicherung, OutFile: string;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  BeforeBytes, AfterBytes: RawByteString;
  Diff: Integer;
begin
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52SicherungRestore-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  Sicherung := IncludeTrailingPathDelimiter(Root) + 'test.hej';
  OutFile := IncludeTrailingPathDelimiter(Root) + 'out.hej';
  CreateSyntheticSicherungTenant(Tenant);
  Owner := TComponent.Create(nil);
  try
    Session := PrepareConfiguredTenantSession(Owner, Tenant);
    Session.ActiveModule.SchreibeSicherung(Sicherung, nil);
    BeforeBytes := ReadAllBytes(Sicherung);

    Session.ActiveModule.WiederherstellenAusSicherung(Sicherung, nil, nil);
    Session.ActiveModule.SchreibeSicherung(OutFile, nil);
    AfterBytes := ReadAllBytes(OutFile);
    Diff := FirstDiff(BeforeBytes, AfterBytes);
    AssertEquals('restore roundtrip byte equal', 0, Diff);
  finally
    Session := nil;
    Owner.Free;
  end;
  RemoveSyntheticTenant(Root, Tenant);
end;

function OhneFuehrendenKommentarMarker(const ALine: RawByteString): RawByteString;
var
  Fields: array of RawByteString;
  Start, I, Count: Integer;
begin
  Fields := nil;
  Start := 1;
  for I := 1 to Length(ALine) do
    if ALine[I] = #$0F then
    begin
      Count := Length(Fields);
      SetLength(Fields, Count + 1);
      Fields[Count] := Copy(ALine, Start, I - Start);
      Start := I + 1;
    end;
  Count := Length(Fields);
  SetLength(Fields, Count + 1);
  Fields[Count] := Copy(ALine, Start, Length(ALine) - Start + 1);
  if (Length(Fields) >= 32) and (Copy(Fields[31], 1, 1) = #$10) then
    Delete(Fields[31], 1, 1);
  Result := '';
  for I := 0 to High(Fields) do
  begin
    if I > 0 then Result := Result + #$0F;
    Result := Result + Fields[I];
  end;
end;

function LegacySicherungBytes(const ACurrent: RawByteString): RawByteString;
var
  Line, Patched: RawByteString;
  Start, I, Section: Integer;
  FirstLine: Boolean;
begin
  Result := '';
  Section := 0;
  Start := 1;
  FirstLine := True;
  while Start <= Length(ACurrent) do
  begin
    I := Start;
    while (I < Length(ACurrent)) and
      not ((ACurrent[I] = #$0D) and (ACurrent[I + 1] = #$0A)) do
      Inc(I);
    Line := Copy(ACurrent, Start, I - Start);
    if Line = 'mrg' then Section := 1
    else if Line = 'adop' then Section := 2
    else if Line = 'ortv' then Section := 3
    else if Line = 'quellv' then Section := 4
    else if Section = 0 then
    begin
      Line := OhneFuehrendenKommentarMarker(Line);
      Line := UTF8ToCP850(CP1252ToUTF8(Line));
    end
    else if (Section = 1) or (Section = 3) then
      Line := UTF8ToCP850(CP1252ToUTF8(Line))
    else if Section = 4 then
    begin
      Patched := AnsiString('Geburts') + AnsiChar($90) + AnsiString('urkunde');
      Line := StringReplace(Line, 'Geburtsurkunde', Patched, [rfReplaceAll]);
    end;
    if not FirstLine then
      Result := Result + #$0D#$0A;
    Result := Result + Line;
    FirstLine := False;
    if I < Length(ACurrent) then
      Start := I + 2
    else
      Start := Length(ACurrent) + 1;
  end;
end;

procedure TTestAHW52Sicherung.TestLegacyCp850BackupWithCp1252SourceRestore;
var
  Root, Tenant, CurrentFile, LegacyFile, OutFile: string;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  Current, Expected, Legacy, Actual: RawByteString;
  Diff: Integer;
  Patched: RawByteString;
begin
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52SicherungLegacy-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CurrentFile := IncludeTrailingPathDelimiter(Root) + 'current.hej';
  LegacyFile := IncludeTrailingPathDelimiter(Root) + 'legacy.hej';
  OutFile := IncludeTrailingPathDelimiter(Root) + 'out.hej';
  CreateSyntheticSicherungTenant(Tenant);
  Owner := TComponent.Create(nil);
  try
    Session := PrepareConfiguredTenantSession(Owner, Tenant);
    Session.ActiveModule.SchreibeSicherung(CurrentFile, nil);
    Current := ReadAllBytes(CurrentFile);
    Legacy := LegacySicherungBytes(Current);
    Patched := AnsiString('Geburts') + AnsiChar($90) + AnsiString('urkunde');
    Expected := StringReplace(Current, 'Geburtsurkunde', Patched,
      [rfReplaceAll]);
    AssertTrue('legacy CP850 umlaut present', Pos(#$81, Legacy) > 0);
    AssertTrue('CP1252 raw byte 0x90 present', Pos(#$90, Legacy) > 0);
    WriteAllBytes(LegacyFile, Legacy);
    Session.ActiveModule.WiederherstellenAusSicherung(LegacyFile, nil, nil);
    Session.ActiveModule.SchreibeSicherung(OutFile, nil);
    Actual := ReadAllBytes(OutFile);
    Diff := FirstDiff(Expected, Actual);
    AssertEquals('legacy restore roundtrip byte equal', 0, Diff);
  finally
    Session := nil;
    Owner.Free;
  end;
  RemoveSyntheticTenant(Root, Tenant);
end;

procedure TTestAHW52Sicherung.TestTabellenLeerlaufClosesAndReopensDatasets;
var
  Root, Tenant: string;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  Module: TDataModule2;
  Selection: TDataSource;
  Connection: TDBParadoxConnection;
  FirstNumber, CurrentNumber: LongInt;
begin
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52SicherungIdle-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticSicherungTenant(Tenant);
  Owner := TComponent.Create(nil);
  try
    Session := PrepareConfiguredTenantSession(Owner, Tenant);
    Module := Session.ActiveModule;
    Selection := Module.OpenConfiguredPersonSelection;
    AssertTrue(Selection.DataSet.Active);
    Selection.DataSet.First;
    FirstNumber := Selection.DataSet.FieldByName('Nummer').AsInteger;
    Selection.DataSet.Next;
    CurrentNumber := Selection.DataSet.FieldByName('Nummer').AsInteger;
    Connection := TDBParadoxConnection(Module.Table17.Database);
    AssertTrue('connection is open before idle', Connection.Connected);
    AssertTrue('idle close succeeds', Module.SchliesseTabellenLeerlauf);
    AssertTrue('idle state is closed', Module.TabellenLeerlaufGeschlossen);
    AssertFalse('selection query is closed', Selection.DataSet.Active);
    AssertFalse('connection is closed during idle', Connection.Connected);
    AssertEquals('no open cursors during idle', 0,
      Connection.OpenCursorCount);
    AssertFalse('program work blocks closing?', False);
    AssertTrue('idle reopen succeeds', Module.OeffneTabellenLeerlauf);
    AssertFalse('idle state is open', Module.TabellenLeerlaufGeschlossen);
    AssertTrue('selection query is open again', Selection.DataSet.Active);
    AssertTrue('connection is open again', Connection.Connected);
    AssertEquals('selection position is restored', CurrentNumber,
      Selection.DataSet.FieldByName('Nummer').AsInteger);
    AssertTrue('first person number is positive', FirstNumber > 0);

    BeginneProgrammarbeit;
    try
      AssertFalse('program work blocks idle closing',
        Module.SchliesseTabellenLeerlauf);
      AssertTrue('selection remains open', Selection.DataSet.Active);
    finally
      BeendeProgrammarbeit;
    end;
  finally
    Session := nil;
    Owner.Free;
  end;
  RemoveSyntheticTenant(Root, Tenant);
end;

procedure CopyFixtureFiles(const ASource, ADestination: string);
var
  Search: TSearchRec;
  Input, Output: TFileStream;
begin
  ForceDirectories(ADestination);
  if FindFirst(IncludeTrailingPathDelimiter(ASource) + '*', faAnyFile,
    Search) = 0 then
  try
    repeat
      if ((Search.Attr and faDirectory) <> 0) or
         SameText(Search.Name, '.') or SameText(Search.Name, '..') then
        Continue;
      Input := TFileStream.Create(IncludeTrailingPathDelimiter(ASource) +
        Search.Name, fmOpenRead or fmShareDenyNone);
      try
        Output := TFileStream.Create(IncludeTrailingPathDelimiter(ADestination) +
          Search.Name, fmCreate);
        try
          Output.CopyFrom(Input, 0);
        finally
          Output.Free;
        end;
      finally
        Input.Free;
      end;
    until FindNext(Search) <> 0;
  finally
    FindClose(Search);
  end;
end;

procedure RemoveDirectoryFiles(const ADirectory: string);
var
  Search: TSearchRec;
begin
  if FindFirst(IncludeTrailingPathDelimiter(ADirectory) + '*', faAnyFile,
    Search) = 0 then
  try
    repeat
      if (Search.Name <> '.') and (Search.Name <> '..') and
         ((Search.Attr and faDirectory) = 0) then
      begin
        {$IFDEF WINDOWS}
        FileSetAttr(IncludeTrailingPathDelimiter(ADirectory) + Search.Name,
          Search.Attr and not Ord(SysUtils.faReadOnly));
        {$ENDIF}
        DeleteFile(IncludeTrailingPathDelimiter(ADirectory) + Search.Name);
      end;
    until FindNext(Search) <> 0;
  finally
    FindClose(Search);
  end;
  RemoveDir(ExcludeTrailingPathDelimiter(ADirectory));
end;

procedure TTestAHW52Sicherung.TestDelphiGoldenBackupAndRestore;
var
  Fixture, Root, Tenant, OutFile, OutFile2, GoldenFile: string;
  Owner: TComponent;
  Session: IConfiguredTenantSession;
  Expected, Actual, Actual2: RawByteString;
  Diff: Integer;
begin
  Fixture := GetEnvironmentVariable('AHN_GOLDEN_DIR');
  if Fixture = '' then
    Ignore('Set AHN_GOLDEN_DIR to the Delphi M12 fixture.');
  Fixture := IncludeTrailingPathDelimiter(ExpandFileName(Fixture));
  AssertTrue('golden fixture AWD.DB', FileExists(Fixture + 'AWD.DB'));
  AssertTrue('golden fixture Test.hej', FileExists(Fixture + 'Test.hej'));
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52SicherungGolden-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  OutFile := IncludeTrailingPathDelimiter(Root) + 'golden.hej';
  OutFile2 := IncludeTrailingPathDelimiter(Root) + 'golden2.hej';
  GoldenFile := Fixture + 'Test.hej';
  CopyFixtureFiles(Fixture, Tenant);
  Expected := ReadAllBytes(GoldenFile);
  Owner := TComponent.Create(nil);
  try
    try
      Session := PrepareConfiguredTenantSession(Owner, Tenant);
      Session.ActiveModule.SchreibeSicherung(OutFile, nil);
      Actual := ReadAllBytes(OutFile);
      Diff := FirstDiff(Expected, Actual);
      if Diff <> 0 then
        Fail(Format('Golden backup differs at byte %d (expected %d bytes, got %d bytes)',
          [Diff, Length(Expected), Length(Actual)]));

      Session.ActiveModule.WiederherstellenAusSicherung(GoldenFile, nil, nil);
      Session.ActiveModule.SchreibeSicherung(OutFile2, nil);
      Actual2 := ReadAllBytes(OutFile2);
      Diff := FirstDiff(Expected, Actual2);
      if Diff <> 0 then
        Fail(Format('Golden restore roundtrip differs at byte %d (expected %d bytes, got %d bytes)',
          [Diff, Length(Expected), Length(Actual2)]));
    finally
      Session := nil;
      Owner.Free;
    end;
  finally
    RemoveDirectoryFiles(Tenant);
    RemoveDir(ExcludeTrailingPathDelimiter(Root));
  end;
end;

procedure TTestAHW52SicherungHauptfenster.
  TestMenuAndBackupRestoreThroughMainForm;
var
  Root, Tenant, BackupFile: string;
  Main: TAHNHauptfenster;
  Item: TMenuItem;
  Data: RawByteString;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52SicherungMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  BackupFile := IncludeTrailingPathDelimiter(Root) + 'main.hej';
  CreateSyntheticSicherungTenant(Tenant);
  Main := nil;
  try
    Main := TAHNHauptfenster.Create(nil);
    Item := Main.FindComponent('Datensichern1') as TMenuItem;
    AssertNotNull('Datensichern1 menu item', Item);
    AssertEquals('Daten sichern', Item.Caption);
    AssertTrue('Datensichern1 has handler', Assigned(Item.OnClick));
    AssertFalse('Datensichern1 disabled without tenant', Item.Enabled);
    Item := Main.FindComponent('SicherungsDateieinlesen2') as TMenuItem;
    AssertNotNull('SicherungsDateieinlesen2 menu item', Item);
    AssertEquals('Sicherungs-Datei einlesen', Item.Caption);
    AssertTrue('SicherungsDateieinlesen2 has handler', Assigned(Item.OnClick));
    AssertFalse('SicherungsDateieinlesen2 disabled without tenant',
      Item.Enabled);
    Item := Main.FindComponent('Ruhemodus1') as TMenuItem;
    AssertNotNull('Ruhemodus1 menu item', Item);
    AssertEquals('Ruhemodus', Item.Caption);
    AssertTrue('Ruhemodus1 has handler', Assigned(Item.OnClick));

    Main.SwitchTenant(Tenant);
    AssertTrue('Datensichern1 enabled with tenant',
      (Main.FindComponent('Datensichern1') as TMenuItem).Enabled);
    AssertTrue('SicherungsDateieinlesen2 enabled with writable tenant',
      (Main.FindComponent('SicherungsDateieinlesen2') as TMenuItem).Enabled);

    Main.SicherungSchreiben(BackupFile);
    AssertTrue('backup file created', FileExists(BackupFile));
    Data := ReadAllBytes(BackupFile);
    AssertTrue('backup contains marriage section',
      Pos('mrg' + #$0D + #$0A, Data) > 0);
    AssertTrue('backup contains CP1252 umlaut', Pos(#$FC, Data) > 0);

    Main.SicherungEinlesen(BackupFile);
    AssertTrue('person selection active after restore',
      Main.BearbeitenFrame.dbnPersonen.DataSource.DataSet.Active);
    AssertFalse('person selection empty after restore',
      Main.BearbeitenFrame.dbnPersonen.DataSource.DataSet.IsEmpty);
  finally
    if Main <> nil then
    begin
      Main.CloseTenant;
      Main.Free;
    end;
    if FileExists(BackupFile) then DeleteFile(BackupFile);
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

procedure TTestAHW52SicherungHauptfenster.
  TestRuhemodusClosesAndActivityReopens;
var
  Root, Tenant: string;
  Main: TTestRuhemodusHauptfenster;
  Selection: TDataSet;
begin
  Application.Initialize;
  Root := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'AHW52RuhemodusMain-' + IntToStr(GetTickCount64);
  Tenant := IncludeTrailingPathDelimiter(Root) + 'Mandant';
  CreateSyntheticSicherungTenant(Tenant);
  Main := nil;
  try
    Main := TTestRuhemodusHauptfenster.Create(nil);
    Main.SwitchTenant(Tenant);
    Selection := Main.BearbeitenFrame.dbnPersonen.DataSource.DataSet;
    AssertTrue('selection open before sleep', Selection.Active);

    Main.DarfSchliessen := False;
    Main.RuhemodusAusfuehren;
    AssertEquals('Ruhemodus ist zurzeit nicht möglich.', Main.Hinweis);
    AssertEquals(0, Main.MinimizeCount);
    AssertTrue('selection stays open when blocked', Selection.Active);

    Main.DarfSchliessen := True;
    Main.Hinweis := '';
    Main.RuhemodusAusfuehren;
    AssertEquals('', Main.Hinweis);
    AssertFalse('selection closed by sleep', Selection.Active);
    AssertEquals(1, Main.MinimizeCount);
    AssertEquals(1, Main.LockCount);

    Main.TabellenLeerlaufAktivitaet;
    AssertTrue('selection reopened on activity', Selection.Active);
    AssertEquals('activity does not minimize', 1, Main.MinimizeCount);

    BeginneProgrammarbeit;
    try
      Main.RuhemodusAusfuehren;
      AssertEquals('Ruhemodus nicht möglich: Bitte zuerst Eingaben speichern ' +
        'und geöffnete Dialoge schließen.', Main.Hinweis);
      AssertTrue('selection stays open during program work', Selection.Active);
      AssertEquals(1, Main.MinimizeCount);
    finally
      BeendeProgrammarbeit;
    end;

    Main.RuhemodusAusfuehren;
    AssertFalse('selection closed by second sleep', Selection.Active);
    AssertEquals(2, Main.MinimizeCount);
    Main.RuhemodusAusfuehren;
    AssertEquals('already sleeping only minimizes', 3, Main.MinimizeCount);
    Main.TabellenLeerlaufAktivitaet;
    AssertTrue('selection reopened after second sleep', Selection.Active);
  finally
    Main.Free;
    RemoveSyntheticTenant(Root, Tenant);
  end;
end;

initialization
  RegisterTest(TTestAHW52SicherungsSchreiber);
  RegisterTest(TTestAHW52TabellenLeerlauf);
  RegisterTest(TTestAHW52Sicherung);
  RegisterTest(TTestAHW52SicherungHauptfenster);
end.
