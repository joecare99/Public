unit TestGedcomPersonEreignisQuelleKopie;

interface

implementation

uses
  Windows, SysUtils, DB, DBTables, TestFramework,
  AHNGedcomPersonEreignisQuelleKopie;

type
  TGedcomPersonEreignisQuelleTests = class(TTestCase)
  private
    FAlt, FNeu: TTable;
    FVerzeichnis: string;
    procedure ErstelleTabelle(ATabelle: TTable; const AName: string);
    procedure BeginneBestehendenDatensatz(ATabelle: TTable;
      const AGeburt, ATaufe, ATod, ABestattung: AnsiString);
    procedure FuegeOriginaleQuelleHinzu(
      AQuellenart: TAhnenGedcomPersonQuellenart;
      const AQuellentext: AnsiString);
    procedure VergleicheQuellen;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestBIRTABAPTDEATUndBURIBleibenGetrennt;
    procedure TestSubstringUndLeereAufloesung;
    procedure TestEreigniszuordnungUndUnbekannteEreignisse;
    procedure TestPufferBleibtPersonenbezogen;
  end;

procedure TGedcomPersonEreignisQuelleTests.ErstelleTabelle(
  ATabelle: TTable; const AName: string);
begin
  ATabelle.DatabaseName := FVerzeichnis;
  ATabelle.TableName := AName;
  ATabelle.TableType := ttParadox;
  ATabelle.FieldDefs.Add('Nummer', ftInteger);
  ATabelle.FieldDefs.Add('Quelleg', ftString, 150);
  ATabelle.FieldDefs.Add('Quellet', ftString, 150);
  ATabelle.FieldDefs.Add('Quelles', ftString, 150);
  ATabelle.FieldDefs.Add('Quelleb', ftString, 150);
  ATabelle.IndexDefs.Add('Nummer', 'Nummer', [ixPrimary]);
  ATabelle.CreateTable;
  ATabelle.Open;
end;

procedure TGedcomPersonEreignisQuelleTests.BeginneBestehendenDatensatz(
  ATabelle: TTable; const AGeburt, ATaufe, ATod, ABestattung: AnsiString);
begin
  ATabelle.Append;
  ATabelle.FieldByName('Nummer').AsInteger := 1;
  ATabelle.FieldByName('Quelleg').AsString := AGeburt;
  ATabelle.FieldByName('Quellet').AsString := ATaufe;
  ATabelle.FieldByName('Quelles').AsString := ATod;
  ATabelle.FieldByName('Quelleb').AsString := ABestattung;
  ATabelle.Post;
  ATabelle.Edit;
end;

procedure TGedcomPersonEreignisQuelleTests.FuegeOriginaleQuelleHinzu(
  AQuellenart: TAhnenGedcomPersonQuellenart;
  const AQuellentext: AnsiString);
var
  Feldname: string;
begin
  case AQuellenart of
    pgqGeburt: Feldname := 'Quelleg';
    pgqTaufe: Feldname := 'Quellet';
    pgqTod: Feldname := 'Quelles';
    pgqBestattung: Feldname := 'Quelleb';
  end;

  if Pos(AQuellentext, FAlt.FieldByName(Feldname).AsString) <> 0 then
    Exit;
  if Length(Trim(FAlt.FieldByName(Feldname).AsString)) > 0 then
  begin
    FAlt.Edit;
    FAlt.FieldByName(Feldname).AsString := Trim(
      FAlt.FieldByName(Feldname).AsString + '; ' + AQuellentext);
  end
  else
  begin
    FAlt.Edit;
    FAlt.FieldByName(Feldname).AsString := AQuellentext;
  end;
end;

procedure TGedcomPersonEreignisQuelleTests.VergleicheQuellen;
const
  Feldnamen: array[0..3] of string =
    ('Quelleg', 'Quellet', 'Quelles', 'Quelleb');
var
  I: Integer;
begin
  CheckEquals(Ord(FAlt.State), Ord(FNeu.State));
  for I := Low(Feldnamen) to High(Feldnamen) do
    CheckEquals(FAlt.FieldByName(Feldnamen[I]).AsString,
      FNeu.FieldByName(Feldnamen[I]).AsString);
end;

procedure TGedcomPersonEreignisQuelleTests.SetUp;
var
  TempPfad: array[0..MAX_PATH] of Char;
begin
  inherited SetUp;
  Check(GetTempPath(Length(TempPfad), TempPfad) > 0);
  FVerzeichnis := IncludeTrailingPathDelimiter(TempPfad) +
    Format('gdeq_%d_%d', [GetCurrentProcessId, GetTickCount]);
  Check(CreateDir(FVerzeichnis), 'Synthetisches Testverzeichnis erstellen');
  FAlt := TTable.Create(nil);
  FNeu := TTable.Create(nil);
  ErstelleTabelle(FAlt, 'alt.db');
  ErstelleTabelle(FNeu, 'neu.db');
end;

procedure TGedcomPersonEreignisQuelleTests.TearDown;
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

procedure TGedcomPersonEreignisQuelleTests.
  TestBIRTABAPTDEATUndBURIBleibenGetrennt;
var
  Ereignisquellen: TAhnenGedcomPersonEreignisquellen;
begin
  BeginneBestehendenDatensatz(FAlt, 'Geburt alt', 'Taufe alt',
    'Tod alt', 'Bestattung alt');
  BeginneBestehendenDatensatz(FNeu, 'Geburt alt', 'Taufe alt',
    'Tod alt', 'Bestattung alt');
  BeginneAhnenGedcomPersonEreignisquellen(
    FNeu.FieldByName('Quelleg').AsString,
    FNeu.FieldByName('Quellet').AsString,
    FNeu.FieldByName('Quelles').AsString,
    FNeu.FieldByName('Quelleb').AsString,
    Ereignisquellen);

  FuegeOriginaleQuelleHinzu(pgqGeburt, 'Quelle A');
  FuegeOriginaleQuelleHinzu(pgqGeburt, 'Quelle A');
  FuegeOriginaleQuelleHinzu(pgqTaufe, 'Quelle A');
  FuegeOriginaleQuelleHinzu(pgqTod, 'Quelle C');
  FuegeOriginaleQuelleHinzu(pgqBestattung, 'Quelle D');
  FuegeAhnenGedcomPersonEreignisquelleHinzu(
    Ereignisquellen, pgqGeburt, 'Quelle A');
  FuegeAhnenGedcomPersonEreignisquelleHinzu(
    Ereignisquellen, pgqGeburt, 'Quelle A');
  FuegeAhnenGedcomPersonEreignisquelleHinzu(
    Ereignisquellen, pgqTaufe, 'Quelle A');
  FuegeAhnenGedcomPersonEreignisquelleHinzu(
    Ereignisquellen, pgqTod, 'Quelle C');
  FuegeAhnenGedcomPersonEreignisquelleHinzu(
    Ereignisquellen, pgqBestattung, 'Quelle D');
  SchreibeAhnenGedcomPersonEreignisquellen(FNeu, Ereignisquellen);
  VergleicheQuellen;

  CheckEquals('Geburt alt; Quelle A',
    FNeu.FieldByName('Quelleg').AsString);
  CheckEquals('Taufe alt; Quelle A',
    FNeu.FieldByName('Quellet').AsString);
  CheckEquals('Tod alt; Quelle C',
    FNeu.FieldByName('Quelles').AsString);
  CheckEquals('Bestattung alt; Quelle D',
    FNeu.FieldByName('Quelleb').AsString);
end;

procedure TGedcomPersonEreignisQuelleTests.TestSubstringUndLeereAufloesung;
var
  Ereignisquellen: TAhnenGedcomPersonEreignisquellen;
begin
  BeginneBestehendenDatensatz(FAlt, 'Quelle ABC', 'Vorhanden',
    '', 'Vorhanden');
  BeginneBestehendenDatensatz(FNeu, 'Quelle ABC', 'Vorhanden',
    '', 'Vorhanden');
  BeginneAhnenGedcomPersonEreignisquellen(
    FNeu.FieldByName('Quelleg').AsString,
    FNeu.FieldByName('Quellet').AsString,
    FNeu.FieldByName('Quelles').AsString,
    FNeu.FieldByName('Quelleb').AsString,
    Ereignisquellen);

  FuegeOriginaleQuelleHinzu(pgqGeburt, 'Quelle');
  FuegeOriginaleQuelleHinzu(pgqTaufe, '');
  FuegeOriginaleQuelleHinzu(pgqTod, '');
  FuegeOriginaleQuelleHinzu(pgqBestattung, 'Vorhanden');
  FuegeAhnenGedcomPersonEreignisquelleHinzu(
    Ereignisquellen, pgqGeburt, 'Quelle');
  FuegeAhnenGedcomPersonEreignisquelleHinzu(
    Ereignisquellen, pgqTaufe, '');
  FuegeAhnenGedcomPersonEreignisquelleHinzu(
    Ereignisquellen, pgqTod, '');
  FuegeAhnenGedcomPersonEreignisquelleHinzu(
    Ereignisquellen, pgqBestattung, 'Vorhanden');
  SchreibeAhnenGedcomPersonEreignisquellen(FNeu, Ereignisquellen);
  VergleicheQuellen;
  CheckEquals('Quelle ABC', FNeu.FieldByName('Quelleg').AsString);
  CheckEquals('', FNeu.FieldByName('Quelles').AsString);
end;

procedure TGedcomPersonEreignisQuelleTests.
  TestEreigniszuordnungUndUnbekannteEreignisse;
var
  Quellenart: TAhnenGedcomPersonQuellenart;
begin
  Check(ErmittleAhnenGedcomPersonQuellenart('BIRT', Quellenart));
  Check(Quellenart = pgqGeburt);
  Check(ErmittleAhnenGedcomPersonQuellenart('BAPT', Quellenart));
  Check(Quellenart = pgqTaufe);
  Check(ErmittleAhnenGedcomPersonQuellenart('DEAT', Quellenart));
  Check(Quellenart = pgqTod);
  Check(ErmittleAhnenGedcomPersonQuellenart('BURI', Quellenart));
  Check(Quellenart = pgqBestattung);
  Check(not ErmittleAhnenGedcomPersonQuellenart('RESI', Quellenart));
  Check(not ErmittleAhnenGedcomPersonQuellenart('', Quellenart));
end;

procedure TGedcomPersonEreignisQuelleTests.TestPufferBleibtPersonenbezogen;
var
  Ereignisquellen: TAhnenGedcomPersonEreignisquellen;
begin
  FNeu.Append;
  FNeu.FieldByName('Nummer').AsInteger := 1;
  BeginneAhnenGedcomPersonEreignisquellen('', '', '', '',
    Ereignisquellen);
  FuegeAhnenGedcomPersonEreignisquelleHinzu(
    Ereignisquellen, pgqGeburt, 'Quelle Eins');
  SchreibeAhnenGedcomPersonEreignisquellen(FNeu, Ereignisquellen);
  FNeu.Post;

  FNeu.Append;
  FNeu.FieldByName('Nummer').AsInteger := 2;
  BeginneAhnenGedcomPersonEreignisquellen('', '', '', '',
    Ereignisquellen);
  SchreibeAhnenGedcomPersonEreignisquellen(FNeu, Ereignisquellen);
  FNeu.Post;

  FNeu.First;
  CheckEquals('Quelle Eins', FNeu.FieldByName('Quelleg').AsString);
  FNeu.Next;
  CheckEquals('', FNeu.FieldByName('Quelleg').AsString);
end;

initialization
  RegisterTest(TGedcomPersonEreignisQuelleTests.Suite);

end.
