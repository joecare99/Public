unit TestGedcomPersonStartKopie;

interface

implementation

uses
  Windows, SysUtils, DB, DBTables, TestFramework,
  AHNGedcomPersonStartKopie;

type
  TGedcomPersonStartKopieTests = class(TTestCase)
  private
    FAltHeader, FNeuHeader, FAltPersonen, FNeuPersonen: TTable;
    FVerzeichnis: string;
    procedure ErstelleHeader(ATabelle: TTable; const AName: string);
    procedure ErstellePersonen(ATabelle: TTable; const AName: string);
    procedure SchreibeOriginal(const ADatensatz: TAhnenGedcomPersonStart);
    procedure SchreibeNeu(const ADatensatz: TAhnenGedcomPersonStart);
    procedure BeginneOriginalPhase2Person(
      const ADatensatz: TAhnenGedcomPhase2PersonStart);
    procedure VergleichePhase2PersonStart;
    procedure VergleicheTabellen;
    procedure FehlerVorPost(DataSet: TDataSet);
    function Beispiel: TAhnenGedcomPersonStart;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestPersonenstartVergleich;
    procedure TestUngueltigeKennungErhaeltAppendZustand;
    procedure TestPersonPostFehlerBleibtImInsertZustand;
    procedure TestPhase2NeuenPersonensatzBeginnen;
    procedure TestPhase2EinzelnenErstenDatensatzEditieren;
    procedure TestPhase2NachVorhandenemDatensatzAppendieren;
    procedure TestGeschlechtAusGedcom;
  end;

procedure TGedcomPersonStartKopieTests.ErstelleHeader(ATabelle: TTable;
  const AName: string);
begin
  ATabelle.DatabaseName := FVerzeichnis;
  ATabelle.TableName := AName;
  ATabelle.TableType := ttParadox;
  ATabelle.FieldDefs.Add('A', ftInteger);
  ATabelle.FieldDefs.Add('N', ftInteger);
  ATabelle.CreateTable;
  ATabelle.Open;
end;

procedure TGedcomPersonStartKopieTests.ErstellePersonen(ATabelle: TTable;
  const AName: string);
begin
  ATabelle.DatabaseName := FVerzeichnis;
  ATabelle.TableName := AName;
  ATabelle.TableType := ttParadox;
  ATabelle.FieldDefs.Add('Nummer', ftInteger);
  ATabelle.FieldDefs.Add('Vornamen', ftString, 45);
  ATabelle.FieldDefs.Add('Quelle', ftString, 150);
  ATabelle.FieldDefs.Add('Quelleg', ftString, 150);
  ATabelle.FieldDefs.Add('Quellet', ftString, 150);
  ATabelle.FieldDefs.Add('Quelles', ftString, 150);
  ATabelle.FieldDefs.Add('Quelleb', ftString, 150);
  ATabelle.FieldDefs.Add('Lebt', ftString, 1);
  ATabelle.FieldDefs.Add('Vater', ftInteger);
  ATabelle.FieldDefs.Add('Mutter', ftInteger);
  ATabelle.IndexDefs.Add('Nummer', 'Nummer', [ixPrimary]);
  ATabelle.CreateTable;
  ATabelle.Open;
end;

procedure TGedcomPersonStartKopieTests.SchreibeOriginal(
  const ADatensatz: TAhnenGedcomPersonStart);
begin
  FAltHeader.Append;
  FAltHeader.FieldByName('A').AsInteger := StrToInt(ADatensatz.GedcomNummer);
  FAltHeader.FieldByName('N').AsInteger := ADatensatz.Nummer;
  FAltHeader.Post;

  FAltPersonen.Append;
  FAltPersonen.FieldByName('Nummer').AsInteger := ADatensatz.Nummer;
  FAltPersonen.FieldByName('Vornamen').AsString := ADatensatz.Vornamen;
  FAltPersonen.FieldByName('Quelle').AsString := ADatensatz.Quelle;
  FAltPersonen.FieldByName('Quelleg').AsString := ADatensatz.Quelleg;
  FAltPersonen.FieldByName('Quellet').AsString := ADatensatz.Quellet;
  FAltPersonen.FieldByName('Quelles').AsString := ADatensatz.Quelles;
  FAltPersonen.FieldByName('Quelleb').AsString := ADatensatz.Quelleb;
  FAltPersonen.FieldByName('Lebt').AsString := ADatensatz.Lebt;
  try
    FAltPersonen.Post;
  except
  end;
end;

procedure TGedcomPersonStartKopieTests.SchreibeNeu(
  const ADatensatz: TAhnenGedcomPersonStart);
begin
  SchreibeAhnenGedcomPersonStart(FNeuHeader, FNeuPersonen, ADatensatz);
  try
    FNeuPersonen.Post;
  except
  end;
end;

procedure TGedcomPersonStartKopieTests.BeginneOriginalPhase2Person(
  const ADatensatz: TAhnenGedcomPhase2PersonStart);
begin
  if (FAltPersonen.RecordCount = 1) and (ADatensatz.Nummer = 1) then
    FAltPersonen.Edit
  else
    FAltPersonen.Append;
  FAltPersonen.FieldByName('Nummer').AsInteger := ADatensatz.Nummer;
  FAltPersonen.FieldByName('Vater').AsInteger := ADatensatz.Vater;
  FAltPersonen.FieldByName('Mutter').AsInteger := ADatensatz.Mutter;
  FAltPersonen.FieldByName('Lebt').AsString := ADatensatz.Lebt;
end;

procedure TGedcomPersonStartKopieTests.VergleichePhase2PersonStart;
const
  Felder: array[0..3] of string = ('Nummer', 'Vater', 'Mutter', 'Lebt');
var
  i: Integer;
begin
  CheckEquals(Ord(FAltPersonen.State), Ord(FNeuPersonen.State));
  for i := Low(Felder) to High(Felder) do
    CheckEquals(FAltPersonen.FieldByName(Felder[i]).AsString,
      FNeuPersonen.FieldByName(Felder[i]).AsString, Felder[i]);
end;

procedure TGedcomPersonStartKopieTests.VergleicheTabellen;
const
  HeaderFelder: array[0..1] of string = ('A', 'N');
  PersonenFelder: array[0..9] of string = ('Nummer', 'Vornamen', 'Quelle',
    'Quelleg', 'Quellet', 'Quelles', 'Quelleb', 'Lebt', 'Vater', 'Mutter');
var
  i: Integer;
begin
  CheckEquals(FAltHeader.RecordCount, FNeuHeader.RecordCount);
  FAltHeader.First;
  FNeuHeader.First;
  while not FAltHeader.Eof do
  begin
    for i := Low(HeaderFelder) to High(HeaderFelder) do
      CheckEquals(FAltHeader.FieldByName(HeaderFelder[i]).AsString,
        FNeuHeader.FieldByName(HeaderFelder[i]).AsString, HeaderFelder[i]);
    FAltHeader.Next;
    FNeuHeader.Next;
  end;

  CheckEquals(FAltPersonen.RecordCount, FNeuPersonen.RecordCount);
  FAltPersonen.First;
  FNeuPersonen.First;
  while not FAltPersonen.Eof do
  begin
    for i := Low(PersonenFelder) to High(PersonenFelder) do
      CheckEquals(FAltPersonen.FieldByName(PersonenFelder[i]).AsString,
        FNeuPersonen.FieldByName(PersonenFelder[i]).AsString,
        PersonenFelder[i]);
    FAltPersonen.Next;
    FNeuPersonen.Next;
  end;
end;

procedure TGedcomPersonStartKopieTests.FehlerVorPost(DataSet: TDataSet);
begin
  raise Exception.Create('synthetischer BeforePost-Fehler');
end;

function TGedcomPersonStartKopieTests.Beispiel: TAhnenGedcomPersonStart;
begin
  Result.GedcomNummer := '17';
  Result.Nummer := 402;
  Result.Vornamen := 'NN';
  Result.Quelle := '';
  Result.Quelleg := '';
  Result.Quellet := '';
  Result.Quelles := '';
  Result.Quelleb := '';
  Result.Lebt := 'n';
end;

procedure TGedcomPersonStartKopieTests.SetUp;
var
  TempPfad: array[0..MAX_PATH] of Char;
begin
  inherited SetUp;
  Check(GetTempPath(Length(TempPfad), TempPfad) > 0);
  FVerzeichnis := IncludeTrailingPathDelimiter(TempPfad) +
    Format('gdps_%d_%d', [GetCurrentProcessId, GetTickCount]);
  Check(CreateDir(FVerzeichnis), 'Synthetisches Testverzeichnis erstellen');
  FAltHeader := TTable.Create(nil);
  FNeuHeader := TTable.Create(nil);
  FAltPersonen := TTable.Create(nil);
  FNeuPersonen := TTable.Create(nil);
  ErstelleHeader(FAltHeader, 'ah.db');
  ErstelleHeader(FNeuHeader, 'nh.db');
  ErstellePersonen(FAltPersonen, 'ap.db');
  ErstellePersonen(FNeuPersonen, 'np.db');
end;

procedure TGedcomPersonStartKopieTests.TearDown;
begin
  if FAltHeader.Active then FAltHeader.Close;
  if FNeuHeader.Active then FNeuHeader.Close;
  if FAltPersonen.Active then FAltPersonen.Close;
  if FNeuPersonen.Active then FNeuPersonen.Close;
  if FAltHeader.Exists then FAltHeader.DeleteTable;
  if FNeuHeader.Exists then FNeuHeader.DeleteTable;
  if FAltPersonen.Exists then FAltPersonen.DeleteTable;
  if FNeuPersonen.Exists then FNeuPersonen.DeleteTable;
  FreeAndNil(FAltHeader);
  FreeAndNil(FNeuHeader);
  FreeAndNil(FAltPersonen);
  FreeAndNil(FNeuPersonen);
  RemoveDir(FVerzeichnis);
  inherited TearDown;
end;

procedure TGedcomPersonStartKopieTests.TestPersonenstartVergleich;
var
  Datensatz: TAhnenGedcomPersonStart;
begin
  Datensatz := Beispiel;
  SchreibeOriginal(Datensatz);
  SchreibeNeu(Datensatz);
  VergleicheTabellen;
end;

procedure TGedcomPersonStartKopieTests.TestUngueltigeKennungErhaeltAppendZustand;
var
  Datensatz: TAhnenGedcomPersonStart;
  AltFehler, NeuFehler: Boolean;
begin
  Datensatz := Beispiel;
  Datensatz.GedcomNummer := 'ungueltig';
  AltFehler := False;
  NeuFehler := False;
  try
    SchreibeOriginal(Datensatz);
  except
    on E: EConvertError do AltFehler := True;
  end;
  try
    SchreibeAhnenGedcomPersonStart(FNeuHeader, FNeuPersonen, Datensatz);
  except
    on E: EConvertError do NeuFehler := True;
  end;
  Check(AltFehler);
  Check(NeuFehler);
  Check(FAltHeader.State = dsInsert);
  Check(FNeuHeader.State = dsInsert);
  Check(FAltPersonen.State = dsBrowse);
  Check(FNeuPersonen.State = dsBrowse);
end;

procedure TGedcomPersonStartKopieTests.TestPersonPostFehlerBleibtImInsertZustand;
var
  Datensatz: TAhnenGedcomPersonStart;
begin
  Datensatz := Beispiel;
  FAltPersonen.BeforePost := FehlerVorPost;
  FNeuPersonen.BeforePost := FehlerVorPost;
  SchreibeOriginal(Datensatz);
  SchreibeNeu(Datensatz);
  Check(FAltPersonen.State = dsInsert);
  Check(FNeuPersonen.State = dsInsert);
  CheckEquals(FAltPersonen.FieldByName('Nummer').AsInteger,
    FNeuPersonen.FieldByName('Nummer').AsInteger);
  CheckEquals(FAltPersonen.FieldByName('Vornamen').AsString,
    FNeuPersonen.FieldByName('Vornamen').AsString);
end;

procedure TGedcomPersonStartKopieTests.TestPhase2NeuenPersonensatzBeginnen;
var
  Datensatz: TAhnenGedcomPhase2PersonStart;
begin
  Datensatz.Nummer := 2;
  Datensatz.Vater := 0;
  Datensatz.Mutter := 0;
  Datensatz.Lebt := 'n';
  BeginneOriginalPhase2Person(Datensatz);
  BeginneAhnenGedcomPhase2Person(FNeuPersonen, Datensatz);
  VergleichePhase2PersonStart;
  Check(FAltPersonen.State = dsInsert);
end;

procedure TGedcomPersonStartKopieTests.TestPhase2EinzelnenErstenDatensatzEditieren;
var
  Datensatz: TAhnenGedcomPhase2PersonStart;
begin
  Datensatz.Nummer := 1;
  Datensatz.Vater := 0;
  Datensatz.Mutter := 0;
  Datensatz.Lebt := 'n';
  FAltPersonen.Append;
  FNeuPersonen.Append;
  FAltPersonen.FieldByName('Nummer').AsInteger := 1;
  FNeuPersonen.FieldByName('Nummer').AsInteger := 1;
  FAltPersonen.FieldByName('Vater').AsInteger := 9;
  FNeuPersonen.FieldByName('Vater').AsInteger := 9;
  FAltPersonen.FieldByName('Mutter').AsInteger := 8;
  FNeuPersonen.FieldByName('Mutter').AsInteger := 8;
  FAltPersonen.FieldByName('Lebt').AsString := 'j';
  FNeuPersonen.FieldByName('Lebt').AsString := 'j';
  FAltPersonen.Post;
  FNeuPersonen.Post;
  BeginneOriginalPhase2Person(Datensatz);
  BeginneAhnenGedcomPhase2Person(FNeuPersonen, Datensatz);
  VergleichePhase2PersonStart;
  Check(FAltPersonen.State = dsEdit);
end;

procedure TGedcomPersonStartKopieTests.
  TestPhase2NachVorhandenemDatensatzAppendieren;
var
  Datensatz: TAhnenGedcomPhase2PersonStart;
begin
  Datensatz.Nummer := 2;
  Datensatz.Vater := 0;
  Datensatz.Mutter := 0;
  Datensatz.Lebt := 'n';
  FAltPersonen.Append;
  FNeuPersonen.Append;
  FAltPersonen.FieldByName('Nummer').AsInteger := 7;
  FNeuPersonen.FieldByName('Nummer').AsInteger := 7;
  FAltPersonen.Post;
  FNeuPersonen.Post;
  BeginneOriginalPhase2Person(Datensatz);
  BeginneAhnenGedcomPhase2Person(FNeuPersonen, Datensatz);
  VergleichePhase2PersonStart;
  Check(FAltPersonen.State = dsInsert);
end;

procedure TGedcomPersonStartKopieTests.TestGeschlechtAusGedcom;
begin
  CheckEquals('m', GedcomGeschlecht('M', ''));
  CheckEquals('m', GedcomGeschlecht(' m ', ''));
  CheckEquals('w', GedcomGeschlecht('F', ''));
  CheckEquals('w', GedcomGeschlecht('w', ''));
  CheckEquals('x', GedcomGeschlecht('U', ''));
  CheckEquals('x', GedcomGeschlecht('x', ''));
  CheckEquals('m', GedcomGeschlecht('', 'm'));
  CheckEquals('w', GedcomGeschlecht('unbekannt', 'w'));
end;

initialization
  RegisterTest(TGedcomPersonStartKopieTests.Suite);

end.
