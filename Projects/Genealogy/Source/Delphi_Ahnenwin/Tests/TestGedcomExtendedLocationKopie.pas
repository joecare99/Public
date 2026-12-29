unit TestGedcomExtendedLocationKopie;

interface

implementation

uses
  Windows, SysUtils, DB, DBTables, TestFramework,
  AHNGedcomExtendedLocationKopie;

type
  TGedcomExtendedLocationKopieTests = class(TTestCase)
  private
    FAlt, FNeu: TTable;
    FVerzeichnis: string;
    procedure ErstelleTabelle(ATabelle: TTable; const AName: string);
    procedure SchreibeOriginalzeile(const AZeile: AnsiString);
    procedure SchreibeOriginalort(const AOrt: AnsiString);
    procedure FuegeInitialortHinzu(ATabelle: TTable);
    procedure VergleicheTabellen;
    procedure SetzeFelderLeer(var ADatensatz: TAhnenGedcomErweiterterOrt);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestNeuenOrtMitAlleAngaben;
    procedure TestVorhandenenOrtNurTeilweiseAktualisieren;
  end;

procedure TGedcomExtendedLocationKopieTests.ErstelleTabelle(
  ATabelle: TTable; const AName: string);
begin
  ATabelle.DatabaseName := FVerzeichnis;
  ATabelle.TableName := AName;
  ATabelle.TableType := ttParadox;
  ATabelle.FieldDefs.Add('Ort', ftString, 40);
  ATabelle.FieldDefs.Add('PLZ', ftString, 10);
  ATabelle.FieldDefs.Add('Land', ftString, 50);
  ATabelle.FieldDefs.Add('Lkr', ftString, 50);
  ATabelle.FieldDefs.Add('Abk', ftString, 10);
  ATabelle.FieldDefs.Add('Bland', ftString, 50);
  ATabelle.FieldDefs.Add('Maid', ftString, 10);
  ATabelle.IndexDefs.Add('ort_', 'Ort', [ixPrimary]);
  ATabelle.CreateTable;
  ATabelle.Open;
end;

procedure TGedcomExtendedLocationKopieTests.SetzeFelderLeer(
  var ADatensatz: TAhnenGedcomErweiterterOrt);
begin
  ADatensatz.Ort := '';
  ADatensatz.HatLkr := False;
  ADatensatz.HatLand := False;
  ADatensatz.HatPLZ := False;
  ADatensatz.HatAbk := False;
  ADatensatz.HatBland := False;
  ADatensatz.HatMaid := False;
  ADatensatz.Lkr := '';
  ADatensatz.Land := '';
  ADatensatz.PLZ := '';
  ADatensatz.Abk := '';
  ADatensatz.Bland := '';
  ADatensatz.Maid := '';
end;

procedure TGedcomExtendedLocationKopieTests.SchreibeOriginalzeile(
  const AZeile: AnsiString);
begin
  if Pos('1 _FCNTY', AZeile) > 0 then
    FAlt.FieldByName('Lkr').AsString := Copy(AZeile, 10, Length(AZeile));
  if Pos('1 _FCTRY', AZeile) > 0 then
    FAlt.FieldByName('Land').AsString := Copy(AZeile, 10, Length(AZeile));
  if Pos('1 POST', AZeile) > 0 then
    FAlt.FieldByName('PLZ').AsString := Copy(AZeile, 8, Length(AZeile));
  if Pos('1 _ABBR', AZeile) > 0 then
    FAlt.FieldByName('Abk').AsString := Copy(AZeile, 9, Length(AZeile));
  if Pos('1 _FSTAE', AZeile) > 0 then
    FAlt.FieldByName('Bland').AsString := Copy(AZeile, 10, Length(AZeile));
  if Pos('1 _GOV', AZeile) > 0 then
    FAlt.FieldByName('Maid').AsString := Copy(AZeile, 17, Length(AZeile));
end;

procedure TGedcomExtendedLocationKopieTests.SchreibeOriginalort(
  const AOrt: AnsiString);
begin
  if FAlt.FindKey([AOrt]) then
    FAlt.Edit
  else
    FAlt.Append;
  FAlt.FieldByName('Ort').AsString := AOrt;
end;

procedure TGedcomExtendedLocationKopieTests.FuegeInitialortHinzu(
  ATabelle: TTable);
begin
  ATabelle.Append;
  ATabelle.FieldByName('Ort').AsString := 'Beispielort';
  ATabelle.FieldByName('PLZ').AsString := '11111';
  ATabelle.FieldByName('Land').AsString := 'Altes Land';
  ATabelle.FieldByName('Lkr').AsString := 'Alter Kreis';
  ATabelle.FieldByName('Abk').AsString := 'ALT';
  ATabelle.FieldByName('Bland').AsString := 'Altes Bundesland';
  ATabelle.FieldByName('Maid').AsString := 'alte-ID';
  ATabelle.Post;
end;

procedure TGedcomExtendedLocationKopieTests.VergleicheTabellen;
const
  Felder: array[0..6] of string =
    ('Ort', 'PLZ', 'Land', 'Lkr', 'Abk', 'Bland', 'Maid');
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

procedure TGedcomExtendedLocationKopieTests.SetUp;
var
  TempPfad: array[0..MAX_PATH] of Char;
begin
  inherited SetUp;
  Check(GetTempPath(Length(TempPfad), TempPfad) > 0);
  FVerzeichnis := IncludeTrailingPathDelimiter(TempPfad) +
    Format('gdlc_%d_%d', [GetCurrentProcessId, GetTickCount]);
  Check(CreateDir(FVerzeichnis), 'Synthetisches Testverzeichnis erstellen');
  FAlt := TTable.Create(nil);
  FNeu := TTable.Create(nil);
  ErstelleTabelle(FAlt, 'alt.db');
  ErstelleTabelle(FNeu, 'neu.db');
end;

procedure TGedcomExtendedLocationKopieTests.TearDown;
begin
  if FAlt.Active then FAlt.Close;
  if FNeu.Active then FNeu.Close;
  if FAlt.Exists then FAlt.DeleteTable;
  if FNeu.Exists then FNeu.DeleteTable;
  FreeAndNil(FAlt);
  FreeAndNil(FNeu);
  RemoveDir(FVerzeichnis);
  inherited TearDown;
end;

procedure TGedcomExtendedLocationKopieTests.TestNeuenOrtMitAlleAngaben;
var
  Zeilen: array[0..5] of AnsiString;
  i: Integer;
  Datensatz: TAhnenGedcomErweiterterOrt;
begin
  Zeilen[0] := '1 _FCNTY Beispielkreis';
  Zeilen[1] := '1 _FCTRY Beispieland';
  Zeilen[2] := '1 POST 12345';
  Zeilen[3] := '1 _ABBR Bsp';
  Zeilen[4] := '1 _FSTAE Beispielstaat';
  Zeilen[5] := '1 _GOV' + StringOfChar(' ', 10) + 'Gov-123';
  SetzeFelderLeer(Datensatz);
  SchreibeOriginalort('Beispielort');
  for i := Low(Zeilen) to High(Zeilen) do
  begin
    SchreibeOriginalzeile(Zeilen[i]);
    LeseAhnenGedcomOrtsangabe(Datensatz, Zeilen[i]);
  end;
  FAlt.Post;
  Datensatz.Ort := 'Beispielort';
  SchreibeAhnenGedcomErweitertenOrt(FNeu, Datensatz);
  VergleicheTabellen;
  CheckEquals('Gov-123', FNeu.FieldByName('Maid').AsString);
end;

procedure TGedcomExtendedLocationKopieTests.
  TestVorhandenenOrtNurTeilweiseAktualisieren;
const
  Zeilen: array[0..1] of AnsiString = ('1 _FCNTY Neuer Kreis',
    '1 POST 54321');
var
  i: Integer;
  Datensatz: TAhnenGedcomErweiterterOrt;
begin
  FuegeInitialortHinzu(FAlt);
  FuegeInitialortHinzu(FNeu);
  SetzeFelderLeer(Datensatz);
  SchreibeOriginalort('Beispielort');
  for i := Low(Zeilen) to High(Zeilen) do
  begin
    SchreibeOriginalzeile(Zeilen[i]);
    LeseAhnenGedcomOrtsangabe(Datensatz, Zeilen[i]);
  end;
  FAlt.Post;
  Datensatz.Ort := 'Beispielort';
  SchreibeAhnenGedcomErweitertenOrt(FNeu, Datensatz);
  VergleicheTabellen;
  CheckEquals('Altes Land', FNeu.FieldByName('Land').AsString);
  CheckEquals('Altes Bundesland', FNeu.FieldByName('Bland').AsString);
  CheckEquals('alte-ID', FNeu.FieldByName('Maid').AsString);
end;

initialization
  RegisterTest(TGedcomExtendedLocationKopieTests.Suite);

end.
