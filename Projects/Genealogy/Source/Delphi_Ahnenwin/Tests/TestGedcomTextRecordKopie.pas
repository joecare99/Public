unit TestGedcomTextRecordKopie;

interface

implementation

uses
  Windows, SysUtils, DB, DBTables, TestFramework,
  AHNGedcomTextRecordKopie;

type
  TGedcomTextRecordKopieTests = class(TTestCase)
  private
    FAlt, FNeu: TTable;
    FVerzeichnis: string;
    procedure ErstelleTabelle(ATabelle: TTable; const AName: string);
    procedure SchreibeOriginal(const ADatensatz: TAhnenGedcomTextDatensatz);
    procedure VergleicheTabellen;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestRepositoryMehrzeilig;
    procedure TestNotizMitFortsetzung;
  end;

procedure SchreibeOriginalDatensatz(AZiel: TTable;
  const ADatensatz: TAhnenGedcomTextDatensatz);
begin
  AZiel.Append;
  AZiel.FieldByName('Nr').AsInteger := ADatensatz.Nummer;
  AZiel.FieldByName('Alt').AsString := ADatensatz.AlteKennung;
  if ADatensatz.Art = gtdaRepository then
    AZiel.FieldByName('Inh').AsString := ADatensatz.Inhalt
  else
  begin
    AZiel.FieldByName('Inh').AsString := ADatensatz.Inhalt;
    AZiel.FieldByName('Inh2').AsString := ADatensatz.Volltext;
  end;
  AZiel.Post;
end;

procedure TGedcomTextRecordKopieTests.ErstelleTabelle(ATabelle: TTable;
  const AName: string);
begin
  ATabelle.DatabaseName := FVerzeichnis;
  ATabelle.TableName := AName;
  ATabelle.TableType := ttParadox;
  ATabelle.FieldDefs.Add('Nr', ftInteger);
  ATabelle.FieldDefs.Add('Alt', ftString, 30);
  ATabelle.FieldDefs.Add('Inh', ftString, 255);
  ATabelle.FieldDefs.Add('Inh2', ftMemo);
  ATabelle.IndexDefs.Add('Nr', 'Nr', [ixPrimary]);
  ATabelle.CreateTable;
  ATabelle.Open;
end;

procedure TGedcomTextRecordKopieTests.SchreibeOriginal(
  const ADatensatz: TAhnenGedcomTextDatensatz);
begin
  SchreibeOriginalDatensatz(FAlt, ADatensatz);
end;

procedure TGedcomTextRecordKopieTests.VergleicheTabellen;
const
  Felder: array[0..3] of string = ('Nr', 'Alt', 'Inh', 'Inh2');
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

procedure TGedcomTextRecordKopieTests.SetUp;
var
  TempPfad: array[0..MAX_PATH] of Char;
begin
  inherited SetUp;
  Check(GetTempPath(Length(TempPfad), TempPfad) > 0);
  FVerzeichnis := IncludeTrailingPathDelimiter(TempPfad) +
    Format('gdtext_%d_%d', [GetCurrentProcessId, GetTickCount]);
  Check(CreateDir(FVerzeichnis), 'Synthetisches Testverzeichnis erstellen');
  FAlt := TTable.Create(nil);
  FNeu := TTable.Create(nil);
  ErstelleTabelle(FAlt, 'alt.db');
  ErstelleTabelle(FNeu, 'neu.db');
end;

procedure TGedcomTextRecordKopieTests.TearDown;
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

procedure TGedcomTextRecordKopieTests.TestRepositoryMehrzeilig;
var
  Datensatz: TAhnenGedcomTextDatensatz;
begin
  Datensatz.Art := gtdaRepository;
  Datensatz.Nummer := 7;
  Datensatz.AlteKennung := '@R1@';
  Datensatz.Inhalt := #13#10 + 'NAME Kirchenarchiv' + #13#10 +
    'ADDR Musterstrasse';
  Datensatz.Volltext := '';
  SchreibeOriginal(Datensatz);
  SchreibeAhnenGedcomTextDatensatz(FNeu, Datensatz);
  VergleicheTabellen;
  CheckEquals('', FNeu.FieldByName('Inh2').AsString,
    'Repository veraendert das Memo-Feld nicht ausdruecklich');
end;

procedure TGedcomTextRecordKopieTests.TestNotizMitFortsetzung;
var
  Datensatz: TAhnenGedcomTextDatensatz;
begin
  Datensatz.Art := gtdaNotiz;
  Datensatz.Nummer := 8;
  Datensatz.AlteKennung := 'N1';
  Datensatz.Inhalt := 'Erste Notizzeile';
  Datensatz.Volltext := 'Erste Notizzeile mit Fortsetzung';
  SchreibeOriginal(Datensatz);
  SchreibeAhnenGedcomTextDatensatz(FNeu, Datensatz);
  VergleicheTabellen;
  CheckEquals(Datensatz.Inhalt, FNeu.FieldByName('Inh').AsString);
  CheckEquals(Datensatz.Volltext, FNeu.FieldByName('Inh2').AsString);
end;

initialization
  RegisterTest(TGedcomTextRecordKopieTests.Suite);

end.
