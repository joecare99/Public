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
    function ErstelleEheZiel: TClientDataSet;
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
    procedure TestEheDatensaetze;
    procedure TestEhePostfehler;
    procedure TestEheUngueltigePartnernummer;
    procedure TestEhePhasenOhneDatenquelle;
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
  Quelle, Ziel, Ehe: TTable;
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
  Ehe := TTable.Create(nil);
  try
    Quelle.DatabaseName := Verzeichnis;
    Quelle.TableName := 'ahnen.dbf';
    Quelle.TableType := ttDBase;
    Ziel.DatabaseName := Verzeichnis;
    Ziel.TableName := 'ahntest.db';
    Ziel.TableType := ttParadox;
    Ehe.DatabaseName := Verzeichnis;
    Ehe.TableName := 'ehetest.db';
    Ehe.TableType := ttParadox;
    Ehe.FieldDefs.Add('Nummer', ftInteger);
    Ehe.FieldDefs.Add('Epnum', ftInteger);
    Ehe.FieldDefs.Add('Htag', ftString, 2);
    Ehe.FieldDefs.Add('Hmonat', ftString, 2);
    Ehe.FieldDefs.Add('Hjahr', ftString, 4);
    Ehe.FieldDefs.Add('Hort', ftString, 40);
    Ehe.FieldDefs.Add('Hqu', ftString, 40);
    Ehe.FieldDefs.Add('Trauz', ftString, 55);
    Ehe.FieldDefs.Add('Verbind', ftString, 30);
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
    Ehe.CreateTable;
    Quelle.Open;
    Ziel.Open;
    Ehe.Open;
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
    Quelle.FieldByName('code').AsString := '0000000000000002 0000 0007 ';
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
    for i := 1 to 3 do
      KopiereAhnenDOSEhe(Ziel, Ehe, i, 100);
    Ehe.Close;
    Ehe.Open;
    CheckEquals(2, Ehe.RecordCount);
    Ehe.First;
    for i := 1 to 3 do
      if i <> 2 then
      begin
        CheckEquals(142, Ehe.FieldByName('Nummer').AsInteger);
        if i = 1 then
          CheckEquals(102, Ehe.FieldByName('Epnum').AsInteger)
        else
          CheckEquals(107, Ehe.FieldByName('Epnum').AsInteger);
        CheckEquals(Ziel.FieldByName('htag' + IntToStr(i)).AsString,
          Ehe.FieldByName('Htag').AsString);
        CheckEquals(Ziel.FieldByName('hmonat' + IntToStr(i)).AsString,
          Ehe.FieldByName('Hmonat').AsString);
        CheckEquals(Ziel.FieldByName('hjahr' + IntToStr(i)).AsString,
          Ehe.FieldByName('Hjahr').AsString);
        CheckEquals(Ziel.FieldByName('hort' + IntToStr(i)).AsString,
          Ehe.FieldByName('Hort').AsString);
        CheckEquals('', Ehe.FieldByName('Hqu').AsString);
        CheckEquals(Ziel.FieldByName('trauz' + IntToStr(i)).AsString,
          Ehe.FieldByName('Trauz').AsString);
        CheckEquals('Eheschliessung', Ehe.FieldByName('Verbind').AsString);
        Ehe.Next;
      end;
  finally
    Ehe.Close;
    Ziel.Close;
    Quelle.Close;
    if FileExists(IncludeTrailingPathDelimiter(Verzeichnis) + 'ehetest.db') then
      Ehe.DeleteTable;
    if FileExists(IncludeTrailingPathDelimiter(Verzeichnis) + 'ahntest.db') then
      Ziel.DeleteTable;
    if FileExists(IncludeTrailingPathDelimiter(Verzeichnis) + 'ahnen.dbf') then
      Quelle.DeleteTable;
    Ziel.Free;
    Quelle.Free;
    Ehe.Free;
    Check(RemoveDir(Verzeichnis), 'Testverzeichnis entfernen');
  end;
end;

function TAhnenDOSKopieTests.ErstelleEheZiel: TClientDataSet;
begin
  Result := TClientDataSet.Create(nil);
  Result.FieldDefs.Add('Nummer', ftInteger);
  Result.FieldDefs.Add('Epnum', ftInteger);
  Result.FieldDefs.Add('Htag', ftString, 10);
  Result.FieldDefs.Add('Hmonat', ftString, 10);
  Result.FieldDefs.Add('Hjahr', ftString, 10);
  Result.FieldDefs.Add('Hort', ftString, 40);
  Result.FieldDefs.Add('Hqu', ftString, 40);
  Result.FieldDefs.Add('Trauz', ftString, 55);
  Result.FieldDefs.Add('Verbind', ftString, 30);
  Result.CreateDataSet;
end;

procedure TAhnenDOSKopieTests.TestEheDatensaetze;
var
  Ziel: TClientDataSet;
  i: Integer;
begin
  Ziel := ErstelleEheZiel;
  try
    FQuelle.Append;
    FQuelle.FieldByName('num').AsInteger := 12;
    FQuelle.FieldByName('code').AsString := '0000000000000002 0000 0007 ';
    for i := 1 to 3 do
    begin
      FQuelle.FieldByName('htag' + IntToStr(i)).AsString := IntToStr(i);
      FQuelle.FieldByName('hmonat' + IntToStr(i)).AsString := '0' + IntToStr(i);
      FQuelle.FieldByName('hjahr' + IntToStr(i)).AsString := '190' + IntToStr(i);
      FQuelle.FieldByName('hort' + IntToStr(i)).AsString := 'Ort ' + IntToStr(i);
      FQuelle.FieldByName('trauz' + IntToStr(i)).AsString := 'Zeuge ' + IntToStr(i);
    end;
    FQuelle.Post;
    FQuelle.First;
    for i := 1 to 3 do
      KopiereAhnenDOSEhe(FQuelle, Ziel, i, 100);
    CheckEquals(2, Ziel.RecordCount);
    CheckEquals(1, FQuelle.RecNo);
    Ziel.First;
    CheckEquals(112, Ziel.FieldByName('Nummer').AsInteger);
    CheckEquals(102, Ziel.FieldByName('Epnum').AsInteger);
    CheckEquals('1', Ziel.FieldByName('Htag').AsString);
    CheckEquals('01', Ziel.FieldByName('Hmonat').AsString);
    CheckEquals('1901', Ziel.FieldByName('Hjahr').AsString);
    CheckEquals('Ort 1', Ziel.FieldByName('Hort').AsString);
    CheckEquals('', Ziel.FieldByName('Hqu').AsString);
    CheckEquals('Zeuge 1', Ziel.FieldByName('Trauz').AsString);
    CheckEquals('Eheschliessung', Ziel.FieldByName('Verbind').AsString);
    Ziel.Next;
    CheckEquals(112, Ziel.FieldByName('Nummer').AsInteger);
    CheckEquals(107, Ziel.FieldByName('Epnum').AsInteger);
    CheckEquals('3', Ziel.FieldByName('Htag').AsString);
    CheckEquals('03', Ziel.FieldByName('Hmonat').AsString);
    CheckEquals('1903', Ziel.FieldByName('Hjahr').AsString);
    CheckEquals('Ort 3', Ziel.FieldByName('Hort').AsString);
    CheckEquals('', Ziel.FieldByName('Hqu').AsString);
    CheckEquals('Zeuge 3', Ziel.FieldByName('Trauz').AsString);
    CheckEquals('Eheschliessung', Ziel.FieldByName('Verbind').AsString);
  finally
    Ziel.Free;
  end;
end;

procedure TAhnenDOSKopieTests.TestEhePostfehler;
var
  Ziel: TClientDataSet;
begin
  Ziel := ErstelleEheZiel;
  try
    FQuelle.Append;
    FQuelle.FieldByName('num').AsInteger := 12;
    FQuelle.FieldByName('code').AsString := '0000000000000002';
    FQuelle.FieldByName('trauz1').AsString := 'Zeuge';
    FQuelle.Post;
    FQuelle.First;
    Ziel.BeforePost := FehlerBeimPost;
    KopiereAhnenDOSEhe(FQuelle, Ziel, 1, 100);
    Check(Ziel.State = dsInsert);
    CheckEquals(112, Ziel.FieldByName('Nummer').AsInteger);
    CheckEquals(102, Ziel.FieldByName('Epnum').AsInteger);
    CheckEquals('Zeuge', Ziel.FieldByName('Trauz').AsString);
    CheckEquals('Eheschliessung', Ziel.FieldByName('Verbind').AsString);
    Ziel.BeforePost := nil;
    Ziel.Cancel;
  finally
    Ziel.Free;
  end;
end;

procedure TAhnenDOSKopieTests.TestEheUngueltigePartnernummer;
var
  Ziel: TClientDataSet;
begin
  Ziel := ErstelleEheZiel;
  try
    FQuelle.Append;
    FQuelle.FieldByName('num').AsInteger := 12;
    FQuelle.FieldByName('code').AsString := '000000000000ABCD';
    FQuelle.Post;
    FQuelle.First;
    try
      KopiereAhnenDOSEhe(FQuelle, Ziel, 1, 100);
      Fail('Eine ungueltige Partnernummer muss gemeldet werden');
    except
      on E: EConvertError do ;
    end;
    Check(Ziel.State = dsBrowse);
    CheckEquals(0, Ziel.RecordCount);
  finally
    Ziel.Free;
  end;
end;

procedure TAhnenDOSKopieTests.TestEhePhasenOhneDatenquelle;
var
  Ziel: TClientDataSet;
  Ehe: TAhnenDOSEhe;
begin
  Ziel := ErstelleEheZiel;
  try
    FQuelle.Append;
    FQuelle.FieldByName('num').AsInteger := 12;
    FQuelle.FieldByName('code').AsString := '0000000000000002';
    FQuelle.FieldByName('hort1').AsString := 'Ort';
    FQuelle.Post;
    FQuelle.First;
    Check(LeseAhnenDOSEhe(FQuelle, 1, Ehe));
    FQuelle.Close;
    VerarbeiteAhnenDOSEhe(Ehe, 100);
    SchreibeAhnenDOSEhe(Ziel, Ehe);
    CheckEquals(112, Ziel.FieldByName('Nummer').AsInteger);
    CheckEquals(102, Ziel.FieldByName('Epnum').AsInteger);
    CheckEquals('Ort', Ziel.FieldByName('Hort').AsString);
  finally
    Ziel.Free;
  end;
end;

initialization
  RegisterTest(TAhnenDOSKopieTests.Suite);
end.
