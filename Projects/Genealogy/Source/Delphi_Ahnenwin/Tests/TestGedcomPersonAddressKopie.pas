unit TestGedcomPersonAddressKopie;

interface

implementation

uses
  Windows, SysUtils, DB, DBTables, TestFramework,
  AHNGedcomPersonAddressKopie;

type
  TGedcomPersonAddressKopieTests = class(TTestCase)
  private
    FAlt, FNeu: TTable;
    FVerzeichnis: string;
    procedure ErstelleTabelle(ATabelle: TTable; const AName: string);
    procedure BeginneBestehendenDatensatz(ATabelle: TTable);
    procedure VerarbeiteOriginalzeile(const AZeile: AnsiString;
      AFormat4: Boolean);
    procedure VergleicheAdresse;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestAhnenWin4Adresszuordnung;
    procedure TestLegacyAdresszuordnung;
    procedure TestNichtGelieferteFelderBleibenErhalten;
    procedure TestUnbekannteZeileWirdNichtErfasst;
    procedure TestAdresspufferBleibtPersonenbezogen;
  end;

procedure TGedcomPersonAddressKopieTests.ErstelleTabelle(ATabelle: TTable;
  const AName: string);
begin
  ATabelle.DatabaseName := FVerzeichnis;
  ATabelle.TableName := AName;
  ATabelle.TableType := ttParadox;
  ATabelle.FieldDefs.Add('Nummer', ftInteger);
  ATabelle.FieldDefs.Add('Adr1', ftString, 30);
  ATabelle.FieldDefs.Add('Adr2', ftString, 30);
  ATabelle.FieldDefs.Add('PLZ', ftString, 30);
  ATabelle.FieldDefs.Add('Ort', ftString, 40);
  ATabelle.FieldDefs.Add('Adrzus', ftString, 30);
  ATabelle.IndexDefs.Add('Nummer', 'Nummer', [ixPrimary]);
  ATabelle.CreateTable;
  ATabelle.Open;
end;

procedure TGedcomPersonAddressKopieTests.BeginneBestehendenDatensatz(
  ATabelle: TTable);
begin
  ATabelle.Append;
  ATabelle.FieldByName('Nummer').AsInteger := 1;
  ATabelle.FieldByName('Adr1').AsString := 'Alte Strasse';
  ATabelle.FieldByName('Adr2').AsString := 'Alte Wohnung';
  ATabelle.FieldByName('PLZ').AsString := '11111';
  ATabelle.FieldByName('Ort').AsString := 'Altstadt';
  ATabelle.FieldByName('Adrzus').AsString := 'Alter Zusatz';
  ATabelle.Post;
  ATabelle.Edit;
end;

procedure TGedcomPersonAddressKopieTests.VerarbeiteOriginalzeile(
  const AZeile: AnsiString; AFormat4: Boolean);
begin
  if Pos('ADR1', AZeile) > 0 then
    FAlt.FieldByName('Adr1').AsString :=
      Trim(Copy(AZeile, 7, Length(AZeile)))
  else if Pos('ADR2', AZeile) > 0 then
    FAlt.FieldByName('Adr2').AsString :=
      Trim(Copy(AZeile, 7, Length(AZeile)))
  else if Pos('ADR3', AZeile) > 0 then
  begin
    if AFormat4 then
      FAlt.FieldByName('PLZ').AsString :=
        Trim(Copy(AZeile, 7, Length(AZeile)))
    else
      FAlt.FieldByName('Adrzus').AsString :=
        Trim(Copy(AZeile, 7, Length(AZeile)));
  end
  else if Pos('ADR4', AZeile) > 0 then
  begin
    if AFormat4 then
      FAlt.FieldByName('Ort').AsString :=
        Trim(Copy(AZeile, 7, Length(AZeile)));
  end
  else if Pos('ADR5', AZeile) > 0 then
  begin
    if AFormat4 then
      FAlt.FieldByName('Ort').AsString :=
        Trim(Copy(AZeile, 7, Length(AZeile)));
  end
  else if Pos('CITY', AZeile) > 0 then
    FAlt.FieldByName('Ort').AsString :=
      Trim(Copy(AZeile, 7, Length(AZeile)))
  else if Pos('POST', AZeile) > 0 then
    FAlt.FieldByName('PLZ').AsString :=
      Trim(Copy(AZeile, 7, Length(AZeile)));
end;

procedure TGedcomPersonAddressKopieTests.VergleicheAdresse;
const
  Felder: array[0..4] of string = ('Adr1', 'Adr2', 'PLZ', 'Ort', 'Adrzus');
var
  i: Integer;
begin
  CheckEquals(Ord(FAlt.State), Ord(FNeu.State));
  for i := Low(Felder) to High(Felder) do
    CheckEquals(FAlt.FieldByName(Felder[i]).AsString,
      FNeu.FieldByName(Felder[i]).AsString, Felder[i]);
end;

procedure TGedcomPersonAddressKopieTests.SetUp;
var
  TempPfad: array[0..MAX_PATH] of Char;
begin
  inherited SetUp;
  Check(GetTempPath(Length(TempPfad), TempPfad) > 0);
  FVerzeichnis := IncludeTrailingPathDelimiter(TempPfad) +
    Format('gdpa_%d_%d', [GetCurrentProcessId, GetTickCount]);
  Check(CreateDir(FVerzeichnis), 'Synthetisches Testverzeichnis erstellen');
  FAlt := TTable.Create(nil);
  FNeu := TTable.Create(nil);
  ErstelleTabelle(FAlt, 'alt.db');
  ErstelleTabelle(FNeu, 'neu.db');
end;

procedure TGedcomPersonAddressKopieTests.TearDown;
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

procedure TGedcomPersonAddressKopieTests.TestAhnenWin4Adresszuordnung;
var
  Datensatz: TAhnenGedcomPersonAdresse;
  Zeilen: array[0..6] of AnsiString;
  i: Integer;
begin
  BeginneBestehendenDatensatz(FAlt);
  BeginneBestehendenDatensatz(FNeu);
  LeereAhnenGedcomPersonAdresse(Datensatz);
  Zeilen[0] := '1 ADR1 Neue Strasse';
  Zeilen[1] := '1 ADR2 Neue Wohnung';
  Zeilen[2] := '1 ADR3 22222';
  Zeilen[3] := '1 ADR4 Neuer Ort';
  Zeilen[4] := '1 ADR5 Ueberschreibt Ort';
  Zeilen[5] := '1 CITY Letzter Ort';
  Zeilen[6] := '1 POST 33333';
  for i := Low(Zeilen) to High(Zeilen) do
  begin
    VerarbeiteOriginalzeile(Zeilen[i], True);
    Check(ErfasseAhnenGedcomPersonAdresszeile(
      Datensatz, Zeilen[i], True));
  end;
  SchreibeAhnenGedcomPersonAdresse(FNeu, Datensatz);
  VergleicheAdresse;
  CheckEquals('Neue Strasse', FNeu.FieldByName('Adr1').AsString);
  CheckEquals('Neue Wohnung', FNeu.FieldByName('Adr2').AsString);
  CheckEquals('33333', FNeu.FieldByName('PLZ').AsString);
  CheckEquals('Letzter Ort', FNeu.FieldByName('Ort').AsString);
  CheckEquals('Alter Zusatz', FNeu.FieldByName('Adrzus').AsString);
end;

procedure TGedcomPersonAddressKopieTests.TestLegacyAdresszuordnung;
var
  Datensatz: TAhnenGedcomPersonAdresse;
  Zeilen: array[0..4] of AnsiString;
  i: Integer;
begin
  BeginneBestehendenDatensatz(FAlt);
  BeginneBestehendenDatensatz(FNeu);
  LeereAhnenGedcomPersonAdresse(Datensatz);
  Zeilen[0] := '1 ADR1 Legacy Strasse';
  Zeilen[1] := '1 ADR3 Zusatz aus ADR3';
  Zeilen[2] := '1 ADR4 Wird ignoriert';
  Zeilen[3] := '1 CITY Legacy Ort';
  Zeilen[4] := '1 POST 44444';
  for i := Low(Zeilen) to High(Zeilen) do
  begin
    VerarbeiteOriginalzeile(Zeilen[i], False);
    Check(ErfasseAhnenGedcomPersonAdresszeile(
      Datensatz, Zeilen[i], False));
  end;
  SchreibeAhnenGedcomPersonAdresse(FNeu, Datensatz);
  VergleicheAdresse;
  CheckEquals('Legacy Strasse', FNeu.FieldByName('Adr1').AsString);
  CheckEquals('44444', FNeu.FieldByName('PLZ').AsString);
  CheckEquals('Legacy Ort', FNeu.FieldByName('Ort').AsString);
  CheckEquals('Zusatz aus ADR3', FNeu.FieldByName('Adrzus').AsString);
end;

procedure TGedcomPersonAddressKopieTests.
  TestNichtGelieferteFelderBleibenErhalten;
var
  Datensatz: TAhnenGedcomPersonAdresse;
begin
  BeginneBestehendenDatensatz(FAlt);
  BeginneBestehendenDatensatz(FNeu);
  LeereAhnenGedcomPersonAdresse(Datensatz);
  VerarbeiteOriginalzeile('1 ADR2 Nur Feld Zwei', False);
  Check(ErfasseAhnenGedcomPersonAdresszeile(
    Datensatz, '1 ADR2 Nur Feld Zwei', False));
  SchreibeAhnenGedcomPersonAdresse(FNeu, Datensatz);
  VergleicheAdresse;
  CheckEquals('Alte Strasse', FNeu.FieldByName('Adr1').AsString);
  CheckEquals('Nur Feld Zwei', FNeu.FieldByName('Adr2').AsString);
  CheckEquals('11111', FNeu.FieldByName('PLZ').AsString);
end;

procedure TGedcomPersonAddressKopieTests.TestUnbekannteZeileWirdNichtErfasst;
var
  Datensatz: TAhnenGedcomPersonAdresse;
begin
  BeginneBestehendenDatensatz(FAlt);
  BeginneBestehendenDatensatz(FNeu);
  LeereAhnenGedcomPersonAdresse(Datensatz);
  Check(not ErfasseAhnenGedcomPersonAdresszeile(
    Datensatz, '2 CONT Kein Adressfeld', False));
  SchreibeAhnenGedcomPersonAdresse(FNeu, Datensatz);
  VergleicheAdresse;
end;

procedure TGedcomPersonAddressKopieTests.TestAdresspufferBleibtPersonenbezogen;
var
  Datensatz: TAhnenGedcomPersonAdresse;
begin
  FNeu.Append;
  FNeu.FieldByName('Nummer').AsInteger := 1;
  LeereAhnenGedcomPersonAdresse(Datensatz);
  Check(ErfasseAhnenGedcomPersonAdresszeile(
    Datensatz, '1 ADR1 Erste Person', False));
  SchreibeAhnenGedcomPersonAdresse(FNeu, Datensatz);
  FNeu.Post;

  FNeu.Append;
  FNeu.FieldByName('Nummer').AsInteger := 2;
  LeereAhnenGedcomPersonAdresse(Datensatz);
  Check(ErfasseAhnenGedcomPersonAdresszeile(
    Datensatz, '1 ADR2 Zweite Person', False));
  SchreibeAhnenGedcomPersonAdresse(FNeu, Datensatz);
  FNeu.Post;

  FNeu.First;
  CheckEquals('Erste Person', FNeu.FieldByName('Adr1').AsString);
  CheckEquals('', FNeu.FieldByName('Adr2').AsString);
  FNeu.Next;
  CheckEquals('', FNeu.FieldByName('Adr1').AsString);
  CheckEquals('Zweite Person', FNeu.FieldByName('Adr2').AsString);
end;

initialization
  RegisterTest(TGedcomPersonAddressKopieTests.Suite);

end.
