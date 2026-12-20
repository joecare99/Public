unit TestGedcomPlaceRecordKopie;

interface

implementation

uses
  Windows, SysUtils, DB, DBTables, TestFramework,
  AHNGedcomPlaceRecordKopie;

var
  TestVerzeichnisZaehler: Integer = 0;

type
  TGedcomPlaceRecordKopieTests = class(TTestCase)
  private
    FAlt, FNeu: TTable;
    FVerzeichnis: string;
    FNeuPostCount: Integer;
    procedure ErstelleTabelle(ATabelle: TTable; const AName: string);
    procedure ZaehleNeuesPost(ADataSet: TDataSet);
    procedure SchreibeOriginalzeile(const AZeile: AnsiString);
    procedure SchreibeOriginalort(const AOrt: AnsiString);
    procedure FuegeInitialortHinzu(ATabelle: TTable);
    procedure VergleicheTabellen;
    procedure SchreibeNeuenOrt(const AOrt: AnsiString;
      const AZeilen: array of AnsiString);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestNeuenOrtMitAlleAngaben;
    procedure TestVorhandenenOrtTeilweiseAktualisieren;
    procedure TestNeuenOrtOhneZusatzangabenAnlegen;
    procedure TestVorhandenenOrtOhneZusatzangabenNichtPosten;
  end;

procedure TGedcomPlaceRecordKopieTests.ZaehleNeuesPost(
  ADataSet: TDataSet);
begin
  Inc(FNeuPostCount);
end;

procedure TGedcomPlaceRecordKopieTests.ErstelleTabelle(
  ATabelle: TTable; const AName: string);
begin
  ATabelle.DatabaseName := FVerzeichnis;
  ATabelle.TableName := AName;
  ATabelle.TableType := ttParadox;
  ATabelle.FieldDefs.Add('Ort', ftString, 40);
  ATabelle.FieldDefs.Add('PLZ', ftString, 10);
  ATabelle.FieldDefs.Add('Land', ftString, 50);
  ATabelle.FieldDefs.Add('Gov', ftString, 30);
  ATabelle.FieldDefs.Add('Bland', ftString, 50);
  ATabelle.FieldDefs.Add('Lkr', ftString, 50);
  ATabelle.FieldDefs.Add('Abk', ftString, 40);
  ATabelle.FieldDefs.Add('Lg', ftString, 30);
  ATabelle.FieldDefs.Add('Bg', ftString, 30);
  ATabelle.FieldDefs.Add('Maid', ftString, 10);
  ATabelle.IndexDefs.Add('Ort', 'Ort', [ixPrimary]);
  ATabelle.CreateTable;
  ATabelle.Open;
end;

procedure TGedcomPlaceRecordKopieTests.SchreibeOriginalzeile(
  const AZeile: AnsiString);
begin
  if (Pos('1 _ABBR', AZeile) > 0) or (Pos('2 LATI', AZeile) > 0) or
    (Pos('2 LONG', AZeile) > 0) or (Pos('1 _FSTAE', AZeile) > 0) or
    (Pos('1 _FCTRY', AZeile) > 0) or (Pos('1 _FCNTY', AZeile) > 0) or
    (Pos('1 _POST', AZeile) > 0) or (Pos('1 _FPOST', AZeile) > 0) or
    (Pos('1 POST', AZeile) > 0) or (Pos('1 _MAIDENHEAD', AZeile) > 0) or
    (Pos('1 _GOV', AZeile) > 0) then
    if FAlt.State = dsBrowse then
      FAlt.Edit;

  if Pos('1 _ABBR', AZeile) > 0 then
    FAlt.FieldByName('Abk').AsString := Copy(AZeile, 9, Length(AZeile))
  else if Pos('2 LATI', AZeile) > 0 then
    FAlt.FieldByName('Bg').AsString := Copy(AZeile, 8, Length(AZeile))
  else if Pos('2 LONG', AZeile) > 0 then
    FAlt.FieldByName('Lg').AsString := Copy(AZeile, 8, Length(AZeile))
  else if Pos('1 _FSTAE', AZeile) > 0 then
    FAlt.FieldByName('Bland').AsString := Copy(AZeile, 10, Length(AZeile))
  else if Pos('1 _FCTRY', AZeile) > 0 then
    FAlt.FieldByName('Land').AsString := Copy(AZeile, 10, Length(AZeile))
  else if Pos('1 _FCNTY', AZeile) > 0 then
    FAlt.FieldByName('Lkr').AsString := Copy(AZeile, 10, Length(AZeile))
  else if Pos('1 _POST', AZeile) > 0 then
    FAlt.FieldByName('PLZ').AsString := Copy(AZeile, 9, Length(AZeile))
  else if Pos('1 _FPOST', AZeile) > 0 then
    FAlt.FieldByName('PLZ').AsString := Copy(AZeile, 10, Length(AZeile))
  else if Pos('1 POST', AZeile) > 0 then
    FAlt.FieldByName('PLZ').AsString := Copy(AZeile, 8, Length(AZeile))
  else if Pos('1 _MAIDENHEAD', AZeile) > 0 then
    FAlt.FieldByName('Maid').AsString := Copy(AZeile, 15, Length(AZeile))
  else if Pos('1 _GOV', AZeile) > 0 then
    FAlt.FieldByName('Gov').AsString := Copy(AZeile, 8, Length(AZeile));
end;

procedure TGedcomPlaceRecordKopieTests.SchreibeOriginalort(
  const AOrt: AnsiString);
begin
  if FAlt.FindKey([AOrt]) then
    FAlt.Edit
  else
    FAlt.Append;
  FAlt.FieldByName('Ort').AsString := AOrt;
end;

procedure TGedcomPlaceRecordKopieTests.FuegeInitialortHinzu(
  ATabelle: TTable);
begin
  ATabelle.Append;
  ATabelle.FieldByName('Ort').AsString := 'Koblenz';
  ATabelle.FieldByName('PLZ').AsString := '11111';
  ATabelle.FieldByName('Land').AsString := 'Altes Land';
  ATabelle.FieldByName('Gov').AsString := 'Alter Bezirk';
  ATabelle.FieldByName('Bland').AsString := 'Altes Bundesland';
  ATabelle.FieldByName('Lkr').AsString := 'Alter Kreis';
  ATabelle.FieldByName('Abk').AsString := 'ALT';
  ATabelle.FieldByName('Lg').AsString := '7.000';
  ATabelle.FieldByName('Bg').AsString := '50.000';
  ATabelle.FieldByName('Maid').AsString := 'AA00';
  ATabelle.Post;
end;

procedure TGedcomPlaceRecordKopieTests.VergleicheTabellen;
const
  Felder: array[0..9] of string =
    ('Ort', 'PLZ', 'Land', 'Gov', 'Bland', 'Lkr', 'Abk', 'Lg', 'Bg',
     'Maid');
var
  i: Integer;
begin
  CheckEquals(FAlt.RecordCount, FNeu.RecordCount);
  FAlt.First;
  FNeu.First;
  while not FAlt.Eof do
  begin
    for i := Low(Felder) to High(Felder) do
      CheckEquals(FAlt.FieldByName(Felder[i]).AsString,
        FNeu.FieldByName(Felder[i]).AsString, Felder[i]);
    FAlt.Next;
    FNeu.Next;
  end;
end;

procedure TGedcomPlaceRecordKopieTests.SchreibeNeuenOrt(
  const AOrt: AnsiString; const AZeilen: array of AnsiString);
var
  i: Integer;
  Datensatz: TAhnenGedcomReferenzortDatensatz;
begin
  SchreibeOriginalort(AOrt);
  BeginneAhnenGedcomReferenzort(FNeu, AOrt, Datensatz);
  for i := Low(AZeilen) to High(AZeilen) do
  begin
    SchreibeOriginalzeile(AZeilen[i]);
    LeseAhnenGedcomReferenzortzeile(Datensatz, AZeilen[i]);
  end;
  FAlt.Post;
  SchreibeAhnenGedcomReferenzort(FNeu, Datensatz);
end;

procedure TGedcomPlaceRecordKopieTests.SetUp;
var
  TempPfad: array[0..MAX_PATH] of Char;
begin
  inherited SetUp;
  Check(GetTempPath(Length(TempPfad), TempPfad) > 0);
  Inc(TestVerzeichnisZaehler);
  FVerzeichnis := IncludeTrailingPathDelimiter(TempPfad) +
    Format('gdpr_%d_%d', [GetCurrentProcessId, TestVerzeichnisZaehler]);
  Check(CreateDir(FVerzeichnis), 'Synthetisches Testverzeichnis erstellen');
  FAlt := TTable.Create(nil);
  FNeu := TTable.Create(nil);
  ErstelleTabelle(FAlt, 'alt.db');
  ErstelleTabelle(FNeu, 'neu.db');
  FNeuPostCount := 0;
  FNeu.BeforePost := ZaehleNeuesPost;
end;

procedure TGedcomPlaceRecordKopieTests.TearDown;
begin
  if Assigned(FAlt) then
  begin
    if FAlt.Active then FAlt.Close;
    if FAlt.Exists then FAlt.DeleteTable;
    FreeAndNil(FAlt);
  end;
  if Assigned(FNeu) then
  begin
    if FNeu.Active then FNeu.Close;
    if FNeu.Exists then FNeu.DeleteTable;
    FreeAndNil(FNeu);
  end;
  if FVerzeichnis <> '' then
    RemoveDir(FVerzeichnis);
  inherited TearDown;
end;

procedure TGedcomPlaceRecordKopieTests.TestNeuenOrtMitAlleAngaben;
const
  Zeilen: array[0..10] of AnsiString = (
    '1 _ABBR KOB', '2 LATI 50.123', '2 LONG 7.456',
    '1 _FSTAE Rheinland', '1 _FCTRY Deutschland',
    '1 _FCNTY Kreis A', '1 _POST 11111', '1 _FPOST 22222',
    '1 POST 33333', '1 _MAIDENHEAD JO30', '1 _GOV Stadt Koblenz');
begin
  SchreibeNeuenOrt('Koblenz', Zeilen);
  VergleicheTabellen;
  CheckEquals(1, FNeuPostCount);
  CheckEquals('33333', FNeu.FieldByName('PLZ').AsString);
  CheckEquals('JO30', FNeu.FieldByName('Maid').AsString);
  CheckEquals('Stadt Koblenz', FNeu.FieldByName('Gov').AsString);
end;

procedure TGedcomPlaceRecordKopieTests.TestVorhandenenOrtTeilweiseAktualisieren;
const
  Zeilen: array[0..1] of AnsiString =
    ('2 LATI 50.456', '1 _POST 54321');
var
  i: Integer;
  Datensatz: TAhnenGedcomReferenzortDatensatz;
begin
  FuegeInitialortHinzu(FAlt);
  FuegeInitialortHinzu(FNeu);
  FNeuPostCount := 0;
  BeginneAhnenGedcomReferenzort(FNeu, 'Koblenz', Datensatz);
  for i := Low(Zeilen) to High(Zeilen) do
  begin
    SchreibeOriginalzeile(Zeilen[i]);
    LeseAhnenGedcomReferenzortzeile(Datensatz, Zeilen[i]);
  end;
  FAlt.Post;
  SchreibeAhnenGedcomReferenzort(FNeu, Datensatz);
  VergleicheTabellen;
  CheckEquals(1, FNeuPostCount);
  CheckEquals('Altes Land', FNeu.FieldByName('Land').AsString);
  CheckEquals('Alter Bezirk', FNeu.FieldByName('Gov').AsString);
  CheckEquals('50.456', FNeu.FieldByName('Bg').AsString);
end;

procedure TGedcomPlaceRecordKopieTests.TestNeuenOrtOhneZusatzangabenAnlegen;
const
  Zeilen: array[0..0] of AnsiString = ('1 NAME Koblenz');
begin
  SchreibeNeuenOrt('Koblenz', Zeilen);
  VergleicheTabellen;
  CheckEquals(1, FNeuPostCount);
  CheckEquals(1, FNeu.RecordCount);
  CheckEquals('Koblenz', FNeu.FieldByName('Ort').AsString);
end;

procedure TGedcomPlaceRecordKopieTests.
  TestVorhandenenOrtOhneZusatzangabenNichtPosten;
const
  Zeilen: array[0..0] of AnsiString = ('1 NAME Koblenz');
var
  Datensatz: TAhnenGedcomReferenzortDatensatz;
begin
  FuegeInitialortHinzu(FAlt);
  FuegeInitialortHinzu(FNeu);
  FNeuPostCount := 0;
  BeginneAhnenGedcomReferenzort(FNeu, 'Koblenz', Datensatz);
  LeseAhnenGedcomReferenzortzeile(Datensatz, Zeilen[0]);
  SchreibeAhnenGedcomReferenzort(FNeu, Datensatz);
  VergleicheTabellen;
  CheckEquals(0, FNeuPostCount);
end;

initialization
  RegisterTest(TGedcomPlaceRecordKopieTests.Suite);

end.
