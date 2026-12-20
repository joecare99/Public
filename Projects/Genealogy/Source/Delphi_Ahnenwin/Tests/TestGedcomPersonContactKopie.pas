unit TestGedcomPersonContactKopie;

interface

implementation

uses
  Windows, SysUtils, DB, DBTables, TestFramework,
  AHNGedcomPersonContactKopie;

type
  TGedcomPersonContactKopieTests = class(TTestCase)
  private
    FAlt, FNeu: TTable;
    FVerzeichnis: string;
    procedure ErstelleTabelle(ATabelle: TTable; const AName: string);
    procedure BeginneBestehendenDatensatz(ATabelle: TTable);
    procedure VerarbeiteOriginalzeile(const AZeile: AnsiString);
    procedure VerarbeiteNeueZeile(var ADatensatz: TAhnenGedcomPersonKontakt;
      const AZeile: AnsiString);
    procedure VergleicheKontakt;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestKontaktTagsUndLetzteZuordnung;
    procedure TestNichtGelieferteFelderBleibenErhalten;
    procedure TestLeererKontaktSchreibtNichts;
    procedure TestKontaktpufferBleibtPersonenbezogen;
  end;

procedure TGedcomPersonContactKopieTests.ErstelleTabelle(ATabelle: TTable;
  const AName: string);
begin
  ATabelle.DatabaseName := FVerzeichnis;
  ATabelle.TableName := AName;
  ATabelle.TableType := ttParadox;
  ATabelle.FieldDefs.Add('Nummer', ftInteger);
  ATabelle.FieldDefs.Add('Ema', ftString, 50);
  ATabelle.FieldDefs.Add('Tel', ftString, 25);
  ATabelle.FieldDefs.Add('Ur', ftString, 50);
  ATabelle.IndexDefs.Add('Nummer', 'Nummer', [ixPrimary]);
  ATabelle.CreateTable;
  ATabelle.Open;
end;

procedure TGedcomPersonContactKopieTests.BeginneBestehendenDatensatz(
  ATabelle: TTable);
begin
  ATabelle.Append;
  ATabelle.FieldByName('Nummer').AsInteger := 1;
  ATabelle.FieldByName('Ema').AsString := 'alt@example.test';
  ATabelle.FieldByName('Tel').AsString := '111';
  ATabelle.FieldByName('Ur').AsString := 'https://alt.test';
  ATabelle.Post;
  ATabelle.Edit;
end;

procedure TGedcomPersonContactKopieTests.VerarbeiteOriginalzeile(
  const AZeile: AnsiString);
begin
  if Pos('2 EMAIL', AZeile) > 0 then
    FAlt.FieldByName('Ema').AsString :=
      Trim(Copy(AZeile, 9, Length(AZeile)))
  else if Pos('1 EMAIL', AZeile) > 0 then
    FAlt.FieldByName('Ema').AsString :=
      Trim(Copy(AZeile, 9, Length(AZeile)))
  else if Pos('1 EMA', AZeile) > 0 then
    FAlt.FieldByName('Ema').AsString :=
      Trim(Copy(AZeile, 7, Length(AZeile)))
  else if (Pos('2 PHON', AZeile) > 0) or (Pos('1 PHON', AZeile) > 0) then
    FAlt.FieldByName('Tel').AsString := Trim(Copy(AZeile, 8, 20))
  else if Pos('1 URL', AZeile) > 0 then
    FAlt.FieldByName('Ur').AsString :=
      Trim(Copy(AZeile, 7, Length(AZeile)))
  else if Pos('1 WWW', AZeile) > 0 then
    FAlt.FieldByName('Ur').AsString :=
      Trim(Copy(AZeile, 7, Length(AZeile)));
end;

procedure TGedcomPersonContactKopieTests.VerarbeiteNeueZeile(
  var ADatensatz: TAhnenGedcomPersonKontakt; const AZeile: AnsiString);
begin
  if Pos('2 EMAIL', AZeile) > 0 then
    SetzeAhnenGedcomPersonEmail(ADatensatz,
      Trim(Copy(AZeile, 9, Length(AZeile))))
  else if Pos('1 EMAIL', AZeile) > 0 then
    SetzeAhnenGedcomPersonEmail(ADatensatz,
      Trim(Copy(AZeile, 9, Length(AZeile))))
  else if Pos('1 EMA', AZeile) > 0 then
    SetzeAhnenGedcomPersonEmail(ADatensatz,
      Trim(Copy(AZeile, 7, Length(AZeile))))
  else if (Pos('2 PHON', AZeile) > 0) or (Pos('1 PHON', AZeile) > 0) then
    SetzeAhnenGedcomPersonTelefon(ADatensatz, Trim(Copy(AZeile, 8, 20)))
  else if Pos('1 URL', AZeile) > 0 then
    SetzeAhnenGedcomPersonWebadresse(ADatensatz,
      Trim(Copy(AZeile, 7, Length(AZeile))))
  else if Pos('1 WWW', AZeile) > 0 then
    SetzeAhnenGedcomPersonWebadresse(ADatensatz,
      Trim(Copy(AZeile, 7, Length(AZeile))));
end;

procedure TGedcomPersonContactKopieTests.VergleicheKontakt;
const
  Felder: array[0..2] of string = ('Ema', 'Tel', 'Ur');
var
  i: Integer;
begin
  CheckEquals(Ord(FAlt.State), Ord(FNeu.State));
  for i := Low(Felder) to High(Felder) do
    CheckEquals(FAlt.FieldByName(Felder[i]).AsString,
      FNeu.FieldByName(Felder[i]).AsString, Felder[i]);
end;

procedure TGedcomPersonContactKopieTests.SetUp;
var
  TempPfad: array[0..MAX_PATH] of Char;
begin
  inherited SetUp;
  Check(GetTempPath(Length(TempPfad), TempPfad) > 0);
  FVerzeichnis := IncludeTrailingPathDelimiter(TempPfad) +
    Format('gdpc_%d_%d', [GetCurrentProcessId, GetTickCount]);
  Check(CreateDir(FVerzeichnis), 'Synthetisches Testverzeichnis erstellen');
  FAlt := TTable.Create(nil);
  FNeu := TTable.Create(nil);
  ErstelleTabelle(FAlt, 'alt.db');
  ErstelleTabelle(FNeu, 'neu.db');
end;

procedure TGedcomPersonContactKopieTests.TearDown;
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

procedure TGedcomPersonContactKopieTests.TestKontaktTagsUndLetzteZuordnung;
var
  Datensatz: TAhnenGedcomPersonKontakt;
  Zeilen: array[0..6] of AnsiString;
  i: Integer;
begin
  BeginneBestehendenDatensatz(FAlt);
  BeginneBestehendenDatensatz(FNeu);
  LeereAhnenGedcomPersonKontakt(Datensatz);
  Zeilen[0] := '1 EMA kurz@example.test';
  Zeilen[1] := '1 EMAIL direkt@example.test';
  Zeilen[2] := '2 EMAIL untergeordnet@example.test';
  Zeilen[3] := '2 PHON 1234567890123456789012345';
  Zeilen[4] := '1 PHON 9876543210987654321098765';
  Zeilen[5] := '1 URL https://url.test';
  Zeilen[6] := '1 WWW https://www.test';
  for i := Low(Zeilen) to High(Zeilen) do
  begin
    VerarbeiteOriginalzeile(Zeilen[i]);
    VerarbeiteNeueZeile(Datensatz, Zeilen[i]);
  end;
  SchreibeAhnenGedcomPersonKontakt(FNeu, Datensatz);
  VergleicheKontakt;
  CheckEquals('untergeordnet@example.test', FNeu.FieldByName('Ema').AsString);
  CheckEquals('98765432109876543210', FNeu.FieldByName('Tel').AsString);
  CheckEquals('https://www.test', FNeu.FieldByName('Ur').AsString);
  Check(FNeu.State = dsEdit);
end;

procedure TGedcomPersonContactKopieTests.TestNichtGelieferteFelderBleibenErhalten;
var
  Datensatz: TAhnenGedcomPersonKontakt;
begin
  BeginneBestehendenDatensatz(FAlt);
  BeginneBestehendenDatensatz(FNeu);
  LeereAhnenGedcomPersonKontakt(Datensatz);
  VerarbeiteOriginalzeile('2 EMAIL neu@example.test');
  VerarbeiteNeueZeile(Datensatz, '2 EMAIL neu@example.test');
  SchreibeAhnenGedcomPersonKontakt(FNeu, Datensatz);
  VergleicheKontakt;
  CheckEquals('neu@example.test', FNeu.FieldByName('Ema').AsString);
  CheckEquals('111', FNeu.FieldByName('Tel').AsString);
  CheckEquals('https://alt.test', FNeu.FieldByName('Ur').AsString);
end;

procedure TGedcomPersonContactKopieTests.TestLeererKontaktSchreibtNichts;
var
  Datensatz: TAhnenGedcomPersonKontakt;
begin
  BeginneBestehendenDatensatz(FAlt);
  BeginneBestehendenDatensatz(FNeu);
  LeereAhnenGedcomPersonKontakt(Datensatz);
  SchreibeAhnenGedcomPersonKontakt(FNeu, Datensatz);
  VergleicheKontakt;
end;

procedure TGedcomPersonContactKopieTests.TestKontaktpufferBleibtPersonenbezogen;
var
  Datensatz: TAhnenGedcomPersonKontakt;
begin
  FNeu.Append;
  FNeu.FieldByName('Nummer').AsInteger := 1;
  LeereAhnenGedcomPersonKontakt(Datensatz);
  SetzeAhnenGedcomPersonEmail(Datensatz, 'eins@example.test');
  SchreibeAhnenGedcomPersonKontakt(FNeu, Datensatz);
  FNeu.Post;

  FNeu.Append;
  FNeu.FieldByName('Nummer').AsInteger := 2;
  LeereAhnenGedcomPersonKontakt(Datensatz);
  SetzeAhnenGedcomPersonTelefon(Datensatz, '222');
  SchreibeAhnenGedcomPersonKontakt(FNeu, Datensatz);
  FNeu.Post;

  FNeu.First;
  CheckEquals('eins@example.test', FNeu.FieldByName('Ema').AsString);
  CheckEquals('', FNeu.FieldByName('Tel').AsString);
  FNeu.Next;
  CheckEquals('', FNeu.FieldByName('Ema').AsString);
  CheckEquals('222', FNeu.FieldByName('Tel').AsString);
end;

initialization
  RegisterTest(TGedcomPersonContactKopieTests.Suite);

end.
