unit TestAhnenDOSKopie;

interface

implementation

uses
  Windows, SysUtils, DB, DBClient, DBTables, TestFramework, AHNAhnenDOSKopie;

const
  Feldnamen: array[0..40] of string = (
    'code', 'name', 'vornamen', 'geschlecht', 'religion', 'beruf',
    'lebensorte', 'gebtag', 'gebmonat', 'gebjahr', 'gebort', 'tauftag',
    'taufort', 'taufpat', 'htag1', 'hmonat1', 'hjahr1', 'hort1', 'trauz1',
    'htag2', 'hmonat2', 'hjahr2', 'hort2', 'trauz2', 'htag3', 'hmonat3',
    'hjahr3', 'hort3', 'trauz3', 'sttag', 'stmonat', 'stjahr', 'stort',
    'stalter', 'todesurs', 'begrtag', 'begrort', 'quelle', 'sonstiges',
    'kommentar', 'tx');
  Konvertiert: set of 0..40 = [1, 2, 5, 6, 10, 12, 13, 17, 18, 22, 23,
    27, 28, 32, 34, 36, 37, 38, 39];
  Feldgroessen: array[0..40] of Integer = (
    30, 30, 30, 1, 2, 30, 80, 2, 2, 4, 40, 10, 40, 55,
    2, 2, 4, 40, 55, 2, 2, 4, 40, 55, 2, 2, 4, 40, 55,
    2, 2, 4, 40, 3, 15, 10, 40, 60, 60, 0, 1);

type
  TAhnenDOSKopieTests = class(TTestCase)
  private
    FQuelle, FZiel: TClientDataSet;
    procedure ErstelleDaten(ADataSet: TClientDataSet);
    procedure FehlerBeimPost(Sender: TDataSet);
    function ErwarteterText(const AText: AnsiString; AIndex: Integer): AnsiString;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestAlleFelderUndZweiDatensaetze;
    procedure TestNullUndLeerzeichen;
    procedure TestPostfehler;
    procedure TestFehlendesEingabefeld;
    procedure TestEinzelnerDatensatzOhneDatenquelle;
    procedure TestBdeDBFNachParadox;
  end;

procedure TAhnenDOSKopieTests.ErstelleDaten(ADataSet: TClientDataSet);
var
  i: Integer;
begin
  ADataSet.FieldDefs.Add('num', ftInteger);
  for i := Low(Feldnamen) to High(Feldnamen) do
    if Feldnamen[i] = 'kommentar' then
      ADataSet.FieldDefs.Add(Feldnamen[i], ftMemo)
    else
      ADataSet.FieldDefs.Add(Feldnamen[i], ftString, 120);
  ADataSet.CreateDataSet;
end;

procedure TAhnenDOSKopieTests.SetUp;
begin
  inherited SetUp;
  FQuelle := TClientDataSet.Create(nil);
  FZiel := TClientDataSet.Create(nil);
  ErstelleDaten(FQuelle);
  ErstelleDaten(FZiel);
end;

procedure TAhnenDOSKopieTests.TearDown;
begin
  FZiel.Free;
  FQuelle.Free;
  inherited TearDown;
end;

function TAhnenDOSKopieTests.ErwarteterText(const AText: AnsiString;
  AIndex: Integer): AnsiString;
begin
  Result := AText;
  if AIndex in Konvertiert then
  begin
    if Trim(Result) = '' then
      Result := ''
    else
    begin
      UniqueString(Result);
      if not OemToCharA(PChar(Result), PChar(Result)) then
        Result := '';
    end;
  end;
end;

procedure TAhnenDOSKopieTests.TestAlleFelderUndZweiDatensaetze;
var
  i, nr: Integer;
  text: AnsiString;
  Erwartet: array[0..40] of AnsiString;
begin
  for nr := 1 to 2 do
  begin
    FQuelle.Append;
    FQuelle.FieldByName('num').AsInteger := 100 + nr;
    for i := Low(Feldnamen) to High(Feldnamen) do
    begin
      text := ' ' + IntToStr(nr) + '_' + Feldnamen[i] + '_' + #$84 + ' ';
      if Feldnamen[i] = 'kommentar' then
        text := text + #13#10 + 'Zeile zwei';
      FQuelle.FieldByName(Feldnamen[i]).AsString := text;
    end;
    FQuelle.Post;
  end;
  FQuelle.First;
  for nr := 1 to 2 do
  begin
    for i := Low(Feldnamen) to High(Feldnamen) do
      Erwartet[i] := ErwarteterText(
        FQuelle.FieldByName(Feldnamen[i]).AsString, i);
    KopiereAhnenDOSDatensatz(FQuelle, FZiel);
    CheckEquals(nr, FZiel.RecordCount);
    CheckEquals(nr, FQuelle.RecNo);
    CheckEquals(100 + nr, FZiel.FieldByName('num').AsInteger);
    for i := Low(Feldnamen) to High(Feldnamen) do
    begin
      CheckEquals(Erwartet[i], FZiel.FieldByName(Feldnamen[i]).AsString,
        Feldnamen[i]);
    end;
    FQuelle.Next;
  end;
  Check(FQuelle.EOF);
end;

procedure TAhnenDOSKopieTests.TestNullUndLeerzeichen;
var
  i: Integer;
  Erwartet: array[0..40] of AnsiString;
begin
  FQuelle.Append;
  for i := Low(Feldnamen) to High(Feldnamen) do
    if (i mod 2) = 0 then
      FQuelle.FieldByName(Feldnamen[i]).AsString := #9;
  FQuelle.Post;
  FQuelle.First;
  for i := Low(Feldnamen) to High(Feldnamen) do
    Erwartet[i] := ErwarteterText(FQuelle.FieldByName(Feldnamen[i]).AsString, i);
  CheckEquals(#9, FQuelle.FieldByName('code').AsString);
  CheckEquals(#9, FQuelle.FieldByName('vornamen').AsString);
  KopiereAhnenDOSDatensatz(FQuelle, FZiel);
  CheckEquals(0, FZiel.FieldByName('num').AsInteger);
  for i := Low(Feldnamen) to High(Feldnamen) do
    CheckEquals(Erwartet[i], FZiel.FieldByName(Feldnamen[i]).AsString, Feldnamen[i]);
end;

procedure TAhnenDOSKopieTests.FehlerBeimPost(Sender: TDataSet);
begin
  raise Exception.Create('Postfehler');
end;

procedure TAhnenDOSKopieTests.TestPostfehler;
begin
  FQuelle.Append;
  FQuelle.FieldByName('num').AsInteger := 7;
  FQuelle.FieldByName('tx').AsString := 'X';
  FQuelle.Post;
  FQuelle.First;
  FZiel.BeforePost := FehlerBeimPost;
  try
    try
      KopiereAhnenDOSDatensatz(FQuelle, FZiel);
      Fail('Postfehler muss weitergegeben werden');
    except
      on E: Exception do
        CheckEquals('Postfehler', E.Message);
    end;
    Check(FZiel.State = dsInsert);
    CheckEquals(7, FZiel.FieldByName('num').AsInteger);
    CheckEquals('X', FZiel.FieldByName('tx').AsString);
    CheckEquals(1, FQuelle.RecNo);
  finally
    FZiel.BeforePost := nil;
    FZiel.Cancel;
  end;
end;

procedure TAhnenDOSKopieTests.TestFehlendesEingabefeld;
var
  Quelle: TClientDataSet;
  i: Integer;
begin
  Quelle := TClientDataSet.Create(nil);
  try
    Quelle.FieldDefs.Add('num', ftInteger);
    for i := Low(Feldnamen) to High(Feldnamen) - 1 do
      if Feldnamen[i] = 'kommentar' then
        Quelle.FieldDefs.Add(Feldnamen[i], ftMemo)
      else
        Quelle.FieldDefs.Add(Feldnamen[i], ftString, 120);
    Quelle.CreateDataSet;
    Quelle.Append;
    Quelle.FieldByName('num').AsInteger := 11;
    Quelle.Post;
    Quelle.First;
    try
      KopiereAhnenDOSDatensatz(Quelle, FZiel);
      Fail('Ein fehlendes Eingabefeld muss gemeldet werden');
    except
      on E: EDatabaseError do
        Check(Pos('tx', LowerCase(E.Message)) > 0);
    end;
    Check(FZiel.State = dsBrowse);
    CheckEquals(0, FZiel.RecordCount);
    CheckEquals(1, Quelle.RecNo);
  finally
    Quelle.Free;
  end;
end;

procedure TAhnenDOSKopieTests.TestEinzelnerDatensatzOhneDatenquelle;
var
  Datensatz: TAhnenDOSDatensatz;
  Original, Erwartet: AnsiString;
begin
  FQuelle.Append;
  FQuelle.FieldByName('num').AsInteger := 19;
  FQuelle.FieldByName('name').AsString := 'Test_' + #$84;
  FQuelle.FieldByName('code').AsString := 'Code_' + #$84;
  FQuelle.Post;
  FQuelle.First;
  Original := FQuelle.FieldByName('name').AsString;
  Erwartet := ErwarteterText(Original, 1);
  LeseAhnenDOSDatensatz(FQuelle, Datensatz);
  Original := Datensatz.Texte[adName];
  CheckEquals(1, FQuelle.RecNo);
  CheckEquals(0, FZiel.RecordCount);
  FQuelle.Close;
  VerarbeiteAhnenDOSDatensatz(Datensatz);
  CheckEquals('Test_' + #$84, Original);
  CheckEquals(Erwartet, Datensatz.Texte[adName]);
  SchreibeAhnenDOSDatensatz(FZiel, Datensatz);
  CheckEquals(19, FZiel.FieldByName('num').AsInteger);
  CheckEquals(Erwartet, FZiel.FieldByName('name').AsString);
  CheckEquals('Code_' + #$84, FZiel.FieldByName('code').AsString);
end;

procedure TAhnenDOSKopieTests.TestBdeDBFNachParadox;
var
  Quelle, Ziel: TTable;
  TempPuffer: array[0..MAX_PATH] of Char;
  Verzeichnis, Text: AnsiString;
  Erwartet: array[0..40] of AnsiString;
  i: Integer;
begin
  Check(GetTempPath(Length(TempPuffer), TempPuffer) > 0);
  Verzeichnis := IncludeTrailingPathDelimiter(TempPuffer) +
    Format('ahndos_%d_%d', [GetCurrentProcessId, GetTickCount]);
  Check(CreateDir(Verzeichnis), 'Eindeutiges Testverzeichnis erstellen');
  Quelle := TTable.Create(nil);
  Ziel := TTable.Create(nil);
  try
    Quelle.DatabaseName := Verzeichnis;
    Quelle.TableName := 'ahnen.dbf';
    Quelle.TableType := ttDBase;
    Ziel.DatabaseName := Verzeichnis;
    Ziel.TableName := 'ahntest.db';
    Ziel.TableType := ttParadox;
    Quelle.FieldDefs.Add('num', ftInteger);
    Ziel.FieldDefs.Add('num', ftInteger);
    for i := Low(Feldnamen) to High(Feldnamen) do
      if Feldnamen[i] = 'kommentar' then
      begin
        Quelle.FieldDefs.Add(Feldnamen[i], ftMemo, 10);
        Ziel.FieldDefs.Add(Feldnamen[i], ftMemo, 10);
      end
      else
      begin
        Quelle.FieldDefs.Add(Feldnamen[i], ftString, Feldgroessen[i]);
        Ziel.FieldDefs.Add(Feldnamen[i], ftString, Feldgroessen[i]);
      end;
    Quelle.CreateTable;
    Ziel.CreateTable;
    Quelle.Open;
    Ziel.Open;
    Quelle.Append;
    Quelle.FieldByName('num').AsInteger := 42;
    for i := Low(Feldnamen) to High(Feldnamen) do
    begin
      if Feldnamen[i] = 'kommentar' then
        Text := 'Memo ' + #$84 + #13#10 + 'Zeile'
      else
      begin
        Text := IntToStr(i) + #$84 + 'x';
        Text := Copy(Text, 1, Feldgroessen[i]);
      end;
      Quelle.FieldByName(Feldnamen[i]).AsString := Text;
    end;
    Quelle.Post;
    Quelle.First;
    for i := Low(Feldnamen) to High(Feldnamen) do
      Erwartet[i] := ErwarteterText(Quelle.FieldByName(Feldnamen[i]).AsString, i);
    KopiereAhnenDOSDatensatz(Quelle, Ziel);
    Ziel.Close;
    Ziel.Open;
    Ziel.First;
    CheckEquals(1, Ziel.RecordCount);
    CheckEquals(42, Ziel.FieldByName('num').AsInteger);
    for i := Low(Feldnamen) to High(Feldnamen) do
      CheckEquals(Erwartet[i], Ziel.FieldByName(Feldnamen[i]).AsString,
        Feldnamen[i]);
  finally
    Ziel.Close;
    Quelle.Close;
    if FileExists(IncludeTrailingPathDelimiter(Verzeichnis) + 'ahntest.db') then
      Ziel.DeleteTable;
    if FileExists(IncludeTrailingPathDelimiter(Verzeichnis) + 'ahnen.dbf') then
      Quelle.DeleteTable;
    Ziel.Free;
    Quelle.Free;
    Check(RemoveDir(Verzeichnis), 'Testverzeichnis entfernen');
  end;
end;

initialization
  RegisterTest(TAhnenDOSKopieTests.Suite);
end.
