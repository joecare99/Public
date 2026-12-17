unit TestGedcomPersonSourceKopie;

interface

implementation

uses
  Windows, SysUtils, DB, DBTables, TestFramework,
  AHNGedcomPersonSourceKopie;

type
  TGedcomPersonSourceKopieTests = class(TTestCase)
  private
    FAlt, FNeu: TTable;
    FVerzeichnis: string;
    procedure ErstelleTabelle(ATabelle: TTable; const AName: string);
    procedure BeginneBestehendenDatensatz(ATabelle: TTable;
      const AQuelle: AnsiString);
    procedure FuegeOriginaleQuelleHinzu(const AQuellentext: AnsiString);
    procedure VergleicheQuelle;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestAnhaengenUndSubstringDeduplizieren;
    procedure TestLeereUndDoppelteQuelleAendertNichts;
    procedure TestErsteQuelleWirdOhnePraefixGeschrieben;
    procedure TestQuellenpufferBleibtPersonenbezogen;
  end;

procedure TGedcomPersonSourceKopieTests.ErstelleTabelle(ATabelle: TTable;
  const AName: string);
begin
  ATabelle.DatabaseName := FVerzeichnis;
  ATabelle.TableName := AName;
  ATabelle.TableType := ttParadox;
  ATabelle.FieldDefs.Add('Nummer', ftInteger);
  ATabelle.FieldDefs.Add('Quelle', ftString, 150);
  ATabelle.IndexDefs.Add('Nummer', 'Nummer', [ixPrimary]);
  ATabelle.CreateTable;
  ATabelle.Open;
end;

procedure TGedcomPersonSourceKopieTests.BeginneBestehendenDatensatz(
  ATabelle: TTable; const AQuelle: AnsiString);
begin
  ATabelle.Append;
  ATabelle.FieldByName('Nummer').AsInteger := 1;
  ATabelle.FieldByName('Quelle').AsString := AQuelle;
  ATabelle.Post;
  ATabelle.Edit;
end;

procedure TGedcomPersonSourceKopieTests.FuegeOriginaleQuelleHinzu(
  const AQuellentext: AnsiString);
begin
  if Pos(AQuellentext, FAlt.FieldByName('Quelle').AsString) = 0 then
  begin
    if Length(Trim(FAlt.FieldByName('Quelle').AsString)) > 0 then
    begin
      FAlt.Edit;
      FAlt.FieldByName('Quelle').AsString := Trim(
        FAlt.FieldByName('Quelle').AsString + '; ' + AQuellentext);
    end
    else
    begin
      FAlt.Edit;
      FAlt.FieldByName('Quelle').AsString := AQuellentext;
    end;
  end;
end;

procedure TGedcomPersonSourceKopieTests.VergleicheQuelle;
begin
  CheckEquals(Ord(FAlt.State), Ord(FNeu.State));
  CheckEquals(FAlt.FieldByName('Quelle').AsString,
    FNeu.FieldByName('Quelle').AsString);
end;

procedure TGedcomPersonSourceKopieTests.SetUp;
var
  TempPfad: array[0..MAX_PATH] of Char;
begin
  inherited SetUp;
  Check(GetTempPath(Length(TempPfad), TempPfad) > 0);
  FVerzeichnis := IncludeTrailingPathDelimiter(TempPfad) +
    Format('gdpsrc_%d_%d', [GetCurrentProcessId, GetTickCount]);
  Check(CreateDir(FVerzeichnis), 'Synthetisches Testverzeichnis erstellen');
  FAlt := TTable.Create(nil);
  FNeu := TTable.Create(nil);
  ErstelleTabelle(FAlt, 'alt.db');
  ErstelleTabelle(FNeu, 'neu.db');
end;

procedure TGedcomPersonSourceKopieTests.TearDown;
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

procedure TGedcomPersonSourceKopieTests.
  TestAnhaengenUndSubstringDeduplizieren;
var
  Datensatz: TAhnenGedcomPersonQuelle;
begin
  BeginneBestehendenDatensatz(FAlt, 'Vorher');
  BeginneBestehendenDatensatz(FNeu, 'Vorher');
  BeginneAhnenGedcomPersonQuelle(
    FNeu.FieldByName('Quelle').AsString, Datensatz);
  FuegeOriginaleQuelleHinzu('Quelle A');
  FuegeOriginaleQuelleHinzu('Quelle A');
  FuegeOriginaleQuelleHinzu('Quelle A2');
  FuegeOriginaleQuelleHinzu('Quelle');
  FuegeAhnenGedcomPersonQuelleHinzu(Datensatz, 'Quelle A');
  FuegeAhnenGedcomPersonQuelleHinzu(Datensatz, 'Quelle A');
  FuegeAhnenGedcomPersonQuelleHinzu(Datensatz, 'Quelle A2');
  FuegeAhnenGedcomPersonQuelleHinzu(Datensatz, 'Quelle');
  SchreibeAhnenGedcomPersonQuelle(FNeu, Datensatz);
  VergleicheQuelle;
  CheckEquals('Vorher; Quelle A; Quelle A2',
    FNeu.FieldByName('Quelle').AsString);
end;

procedure TGedcomPersonSourceKopieTests.
  TestLeereUndDoppelteQuelleAendertNichts;
var
  Datensatz: TAhnenGedcomPersonQuelle;
begin
  BeginneBestehendenDatensatz(FAlt, 'Schon vorhanden');
  BeginneBestehendenDatensatz(FNeu, 'Schon vorhanden');
  BeginneAhnenGedcomPersonQuelle(
    FNeu.FieldByName('Quelle').AsString, Datensatz);
  FuegeOriginaleQuelleHinzu('');
  FuegeOriginaleQuelleHinzu('Schon vorhanden');
  FuegeAhnenGedcomPersonQuelleHinzu(Datensatz, '');
  FuegeAhnenGedcomPersonQuelleHinzu(Datensatz, 'Schon vorhanden');
  SchreibeAhnenGedcomPersonQuelle(FNeu, Datensatz);
  VergleicheQuelle;
  Check(FNeu.State = dsEdit);
end;

procedure TGedcomPersonSourceKopieTests.
  TestErsteQuelleWirdOhnePraefixGeschrieben;
var
  Datensatz: TAhnenGedcomPersonQuelle;
begin
  BeginneBestehendenDatensatz(FAlt, '');
  BeginneBestehendenDatensatz(FNeu, '');
  BeginneAhnenGedcomPersonQuelle(
    FNeu.FieldByName('Quelle').AsString, Datensatz);
  FuegeOriginaleQuelleHinzu('Neue Quelle');
  FuegeAhnenGedcomPersonQuelleHinzu(Datensatz, 'Neue Quelle');
  SchreibeAhnenGedcomPersonQuelle(FNeu, Datensatz);
  VergleicheQuelle;
  CheckEquals('Neue Quelle', FNeu.FieldByName('Quelle').AsString);
end;

procedure TGedcomPersonSourceKopieTests.TestQuellenpufferBleibtPersonenbezogen;
var
  Datensatz: TAhnenGedcomPersonQuelle;
begin
  FNeu.Append;
  FNeu.FieldByName('Nummer').AsInteger := 1;
  BeginneAhnenGedcomPersonQuelle(
    FNeu.FieldByName('Quelle').AsString, Datensatz);
  FuegeAhnenGedcomPersonQuelleHinzu(Datensatz, 'Quelle Eins');
  SchreibeAhnenGedcomPersonQuelle(FNeu, Datensatz);
  FNeu.Post;

  FNeu.Append;
  FNeu.FieldByName('Nummer').AsInteger := 2;
  BeginneAhnenGedcomPersonQuelle(
    FNeu.FieldByName('Quelle').AsString, Datensatz);
  SchreibeAhnenGedcomPersonQuelle(FNeu, Datensatz);
  FNeu.Post;

  FNeu.First;
  CheckEquals('Quelle Eins', FNeu.FieldByName('Quelle').AsString);
  FNeu.Next;
  CheckEquals('', FNeu.FieldByName('Quelle').AsString);
end;

initialization
  RegisterTest(TGedcomPersonSourceKopieTests.Suite);

end.
