unit TestGedcomSourceTitleRecordKopie;

interface

implementation

uses
  Windows, SysUtils, DB, DBTables, TestFramework,
  AHNGedcomSourceTitleRecordKopie;

var
  TestVerzeichnisZaehler: Integer = 0;

type
  TGedcomSourceTitleRecordKopieTests = class(TTestCase)
  private
    FAlt, FNeu: TTable;
    FVerzeichnis: string;
    FNeuPostCount: Integer;
    procedure ErstelleTabelle(ATabelle: TTable; const AName: string);
    procedure ZaehleNeuesPost(ADataSet: TDataSet);
    procedure SchreibeOriginalzeile(const AZeile: AnsiString);
    procedure SchreibeOriginaltitel(const ATitel: AnsiString);
    procedure FuegeInitialtitelHinzu(ATabelle: TTable);
    procedure VergleicheTabellen;
    procedure SchreibeNeuenTitel(const ATitel: AnsiString;
      const AZeilen: array of AnsiString);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestNeuenTitelMitAllenAngaben;
    procedure TestNeuenTitelOhneZusatzangabenAnlegen;
    procedure TestVorhandenenTitelTeilweiseAktualisieren;
    procedure TestVorhandenenTitelOhneZusatzangabenUnveraendert;
  end;

  procedure TGedcomSourceTitleRecordKopieTests.ZaehleNeuesPost(
    ADataSet: TDataSet);
  begin
    Inc(FNeuPostCount);
  end;

procedure TGedcomSourceTitleRecordKopieTests.ErstelleTabelle(
  ATabelle: TTable; const AName: string);
begin
  ATabelle.DatabaseName := FVerzeichnis;
  ATabelle.TableName := AName;
  ATabelle.TableType := ttParadox;
  ATabelle.FieldDefs.Add('Titel', ftString, 80);
  ATabelle.FieldDefs.Add('Abk', ftString, 20);
  ATabelle.FieldDefs.Add('Ereig', ftString, 40);
  ATabelle.FieldDefs.Add('Von', ftString, 20);
  ATabelle.FieldDefs.Add('Bis', ftString, 20);
  ATabelle.FieldDefs.Add('Standort', ftString, 80);
  ATabelle.FieldDefs.Add('Publ', ftMemo, 0);
  ATabelle.FieldDefs.Add('Bestand', ftString, 40);
  ATabelle.FieldDefs.Add('Bem', ftMemo, 0);
  ATabelle.FieldDefs.Add('Med', ftString, 30);
  ATabelle.IndexDefs.Add('Titel', 'Titel', [ixPrimary]);
  ATabelle.CreateTable;
  ATabelle.Open;
end;

procedure TGedcomSourceTitleRecordKopieTests.SchreibeOriginalzeile(
  const AZeile: AnsiString);
begin
  if not FAlt.FindKey(['Testquelle']) then
  begin
    FAlt.Append;
    FAlt.FieldByName('Titel').AsString := 'Testquelle';
    FAlt.Post;
  end;
  if FAlt.FindKey(['Testquelle']) then
  begin
    if Pos('1 ABBR', AZeile) > 0 then
    begin
      FAlt.Edit;
      FAlt.FieldByName('Abk').AsString := Copy(AZeile, 8, Length(AZeile));
      FAlt.Post;
    end
    else if Pos('2 EVEN', AZeile) > 0 then
    begin
      FAlt.Edit;
      FAlt.FieldByName('Ereig').AsString := Copy(AZeile, 8, Length(AZeile));
      FAlt.Post;
    end
    else if Pos('3 DATE', AZeile) > 0 then
    begin
      if Pos('FROM', AZeile) > 0 then
      begin
        if Pos('TO', AZeile) > 0 then
        begin
          FAlt.Edit;
          FAlt.FieldByName('Von').AsString :=
            Copy(AZeile, 13, Pos('TO', AZeile) - 13);
          FAlt.Post;
        end
        else
        begin
          FAlt.Edit;
          FAlt.FieldByName('Von').AsString := Copy(AZeile, 13, Length(AZeile));
          FAlt.Post;
        end;
      end;
      if Pos('TO', AZeile) > 0 then
      begin
        FAlt.Edit;
        FAlt.FieldByName('Bis').AsString :=
          Copy(AZeile, Pos('TO', AZeile) + 3, Length(AZeile));
        FAlt.Post;
      end;
    end
    else if Pos('3 PLAC', AZeile) > 0 then
    begin
      FAlt.Edit;
      FAlt.FieldByName('Standort').AsString := Copy(AZeile, 8, Length(AZeile));
      FAlt.Post;
    end
    else if Pos('1 PUBL', AZeile) > 0 then
    begin
      FAlt.Edit;
      FAlt.FieldByName('Publ').AsString := Copy(AZeile, 8, Length(AZeile));
      FAlt.Post;
    end
    else if Pos('2 CALN', AZeile) > 0 then
    begin
      FAlt.Edit;
      FAlt.FieldByName('Bestand').AsString := Copy(AZeile, 8, Length(AZeile));
      FAlt.Post;
    end
    else if Pos('2 NOTE', AZeile) > 0 then
    begin
      FAlt.Edit;
      FAlt.FieldByName('Bem').AsString := Copy(AZeile, 8, Length(AZeile));
      FAlt.Post;
    end
    else if Pos('3 CONC', AZeile) > 0 then
    begin
      FAlt.Edit;
      FAlt.FieldByName('Bem').AsString :=
        FAlt.FieldByName('Bem').AsString + Copy(AZeile, 8, Length(AZeile));
      FAlt.Post;
    end
    else if Pos('3 CONT', AZeile) > 0 then
    begin
      FAlt.Edit;
      FAlt.FieldByName('Bem').AsString :=
        FAlt.FieldByName('Bem').AsString + #13 + #10 +
        Copy(AZeile, 8, Length(AZeile));
      FAlt.Post;
    end
    else if Pos('3 MEDI', AZeile) > 0 then
    begin
      FAlt.Edit;
      FAlt.FieldByName('Med').AsString := Copy(AZeile, 8, Length(AZeile));
      FAlt.Post;
    end
    else if Pos('AUTH', AZeile) > 0 then
    begin
      FAlt.Edit;
      if Trim(FAlt.FieldByName('Bem').AsString) = '' then
        FAlt.FieldByName('Bem').AsString := Copy(AZeile, 8, Length(AZeile))
      else
        FAlt.FieldByName('Bem').AsString :=
          FAlt.FieldByName('Bem').AsString + #13#10 +
          Copy(AZeile, 8, Length(AZeile));
      FAlt.Post;
    end;
  end;
end;

procedure TGedcomSourceTitleRecordKopieTests.SchreibeOriginaltitel(
  const ATitel: AnsiString);
begin
  if not FAlt.FindKey([ATitel]) then
  begin
    FAlt.Append;
    FAlt.FieldByName('Titel').AsString := ATitel;
    FAlt.Post;
  end;
end;

procedure TGedcomSourceTitleRecordKopieTests.FuegeInitialtitelHinzu(
  ATabelle: TTable);
begin
  ATabelle.Append;
  ATabelle.FieldByName('Titel').AsString := 'Testquelle';
  ATabelle.FieldByName('Abk').AsString := 'ALT';
  ATabelle.FieldByName('Ereig').AsString := 'Altes Ereignis';
  ATabelle.FieldByName('Von').AsString := '1800';
  ATabelle.FieldByName('Bis').AsString := '1810';
  ATabelle.FieldByName('Standort').AsString := 'Alter Ort';
  ATabelle.FieldByName('Publ').AsString := 'Alte Publikation';
  ATabelle.FieldByName('Bestand').AsString := 'Alter Bestand';
  ATabelle.FieldByName('Bem').AsString := 'Alter Hinweis';
  ATabelle.FieldByName('Med').AsString := 'Altes Medium';
  ATabelle.Post;
end;

procedure TGedcomSourceTitleRecordKopieTests.VergleicheTabellen;
const
  Felder: array[0..9] of string =
    ('Titel', 'Abk', 'Ereig', 'Von', 'Bis', 'Standort', 'Publ',
     'Bestand', 'Bem', 'Med');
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

procedure TGedcomSourceTitleRecordKopieTests.SchreibeNeuenTitel(
  const ATitel: AnsiString; const AZeilen: array of AnsiString);
var
  i: Integer;
  Datensatz: TAhnenGedcomQuellentitelDatensatz;
begin
  SchreibeOriginaltitel(ATitel);
  BeginneAhnenGedcomQuellentitel(FNeu, ATitel, Datensatz);
  for i := Low(AZeilen) to High(AZeilen) do
  begin
    SchreibeOriginalzeile(AZeilen[i]);
    LeseAhnenGedcomQuellentitelzeile(Datensatz, AZeilen[i]);
  end;
  SchreibeAhnenGedcomQuellentitel(FNeu, Datensatz);
end;

procedure TGedcomSourceTitleRecordKopieTests.SetUp;
var
  TempPfad: array[0..MAX_PATH] of Char;
begin
  inherited SetUp;
  Check(GetTempPath(Length(TempPfad), TempPfad) > 0);
  Inc(TestVerzeichnisZaehler);
  FVerzeichnis := IncludeTrailingPathDelimiter(TempPfad) +
    Format('gdst_%d_%d', [GetCurrentProcessId, TestVerzeichnisZaehler]);
  Check(CreateDir(FVerzeichnis), 'Synthetisches Testverzeichnis erstellen');
  FAlt := TTable.Create(nil);
  FNeu := TTable.Create(nil);
  ErstelleTabelle(FAlt, 'alt.db');
  ErstelleTabelle(FNeu, 'neu.db');
  FNeuPostCount := 0;
  FNeu.BeforePost := ZaehleNeuesPost;
end;

procedure TGedcomSourceTitleRecordKopieTests.TearDown;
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

procedure TGedcomSourceTitleRecordKopieTests.TestNeuenTitelMitAllenAngaben;
const
  Zeilen: array[0..12] of AnsiString = (
    '1 TITL Testquelle', '1 ABBR TQ', '2 EVEN Geburt',
    '3 DATE FROM 1890 TO 1899', '3 DATE FROM 1900',
    '3 DATE TO 1910', '3 PLAC Koblenz', '1 PUBL Kirchenbuch',
    '2 CALN Band 4', '2 NOTE Erste Notiz', '3 CONC angefuegt',
    '3 CONT Zweite Zeile', 'AUTH Bearbeiter');
begin
  SchreibeNeuenTitel('Testquelle', Zeilen);
  VergleicheTabellen;
  CheckEquals(1, FNeuPostCount);
  CheckEquals('Testquelle', FNeu.FieldByName('Titel').AsString);
  CheckEquals('1900', FNeu.FieldByName('Von').AsString);
  CheckEquals('1910', FNeu.FieldByName('Bis').AsString);
  CheckEquals('Erste Notizangefuegt' + #13#10 + 'Zweite Zeile' + #13#10 +
    'arbeiter', FNeu.FieldByName('Bem').AsString);
end;

procedure TGedcomSourceTitleRecordKopieTests.
  TestNeuenTitelOhneZusatzangabenAnlegen;
const
  Zeilen: array[0..0] of AnsiString = ('1 TITL Testquelle');
begin
  SchreibeNeuenTitel('Testquelle', Zeilen);
  VergleicheTabellen;
  CheckEquals(1, FNeuPostCount);
  CheckEquals(1, FNeu.RecordCount);
  CheckEquals('Testquelle', FNeu.FieldByName('Titel').AsString);
end;

procedure TGedcomSourceTitleRecordKopieTests.
  TestVorhandenenTitelTeilweiseAktualisieren;
const
  Zeilen: array[0..2] of AnsiString = (
    '1 TITL Testquelle', '2 NOTE Neue Notiz', '3 CONT Zusatz');
var
  i: Integer;
  Datensatz: TAhnenGedcomQuellentitelDatensatz;
begin
  FuegeInitialtitelHinzu(FAlt);
  FuegeInitialtitelHinzu(FNeu);
  FNeuPostCount := 0;
  BeginneAhnenGedcomQuellentitel(FNeu, 'Testquelle', Datensatz);
  for i := Low(Zeilen) to High(Zeilen) do
  begin
    SchreibeOriginalzeile(Zeilen[i]);
    LeseAhnenGedcomQuellentitelzeile(Datensatz, Zeilen[i]);
  end;
  SchreibeAhnenGedcomQuellentitel(FNeu, Datensatz);
  VergleicheTabellen;
  CheckEquals(1, FNeuPostCount);
  CheckEquals('ALT', FNeu.FieldByName('Abk').AsString);
  CheckEquals('Alte Publikation', FNeu.FieldByName('Publ').AsString);
  CheckEquals('Neue Notiz' + #13#10 + 'Zusatz',
    FNeu.FieldByName('Bem').AsString);
end;

procedure TGedcomSourceTitleRecordKopieTests.
  TestVorhandenenTitelOhneZusatzangabenUnveraendert;
const
  Zeilen: array[0..0] of AnsiString = ('1 TITL Testquelle');
var
  Datensatz: TAhnenGedcomQuellentitelDatensatz;
begin
  FuegeInitialtitelHinzu(FAlt);
  FuegeInitialtitelHinzu(FNeu);
  FNeuPostCount := 0;
  BeginneAhnenGedcomQuellentitel(FNeu, 'Testquelle', Datensatz);
  SchreibeOriginalzeile(Zeilen[0]);
  LeseAhnenGedcomQuellentitelzeile(Datensatz, Zeilen[0]);
  SchreibeAhnenGedcomQuellentitel(FNeu, Datensatz);
  VergleicheTabellen;
  CheckEquals(0, FNeuPostCount);
end;

initialization
  RegisterTest(TGedcomSourceTitleRecordKopieTests.Suite);

end.
