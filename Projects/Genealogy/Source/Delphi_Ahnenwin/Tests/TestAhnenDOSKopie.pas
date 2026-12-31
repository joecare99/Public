unit TestAhnenDOSKopie;

interface

implementation

uses
  Windows, SysUtils, Classes, DB, DBClient, DBTables, TestFramework,
  AHNAhnenDOSKopie, AHNDatenmodul, AHNOSBKopie,
  AHNZeichenHelfer;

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
  PersonenZielfelder: array[0..35] of string = (
    'Nummer', 'Vater', 'Mutter', 'Name', 'Vornamen', 'Beruf', 'Geschlecht',
    'Religion', 'Gebtag', 'Gebmonat', 'Gebjahr', 'Gebort', 'Quelleg',
    'Tauftag', 'Taufmonat', 'Taufjahr', 'Taufort', 'Taufpat', 'Quellet',
    'Sttag', 'Stmonat', 'Stjahr', 'Stort', 'Quelles', 'Todesurs', 'Begtag',
    'Begmonat', 'Begjahr', 'Begort', 'Quelleb', 'Kommentar', 'Lebensort',
    'Lebt', 'Indj', 'Indm', 'Indt');

type
  TAhnenDOSKopieTests = class(TTestCase)
  private
    FQuelle, FZiel: TClientDataSet;
    FKommentarMeldung: AnsiString;
    FFortschritt: string;
    procedure ErstelleDaten(ADataSet: TClientDataSet);
    procedure ErstellePersonenZiel(ADataSet: TDataSet);
    procedure KopiereOriginalAhnenDOSPerson(AQuelle, AZiel: TDataSet;
      AKommentar: TStrings; AOffset: Integer;
      AOnKommentar: TOnAhnenDOSPersonKommentar);
    procedure ErfasseKommentar(const AText: AnsiString);
    procedure ErfasseFortschritt(AZaehler, AMaxNummer: Integer);
    procedure FehlerBeimPost(Sender: TDataSet);
    function ErwarteterText(const AText: AnsiString; AIndex: Integer): AnsiString;
    function ErstelleEheZiel: TClientDataSet;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestAlleFelderUndZweiDatensaetze;
    procedure TestImportAblauf;
    procedure TestNullUndLeerzeichen;
    procedure TestPostfehler;
    procedure TestFehlendesEingabefeld;
    procedure TestEinzelnerDatensatzOhneDatenquelle;
    procedure TestBdeDBFNachParadox;
    procedure TestEheDatensaetze;
    procedure TestEhePostfehler;
    procedure TestEheUngueltigePartnernummer;
    procedure TestEhePhasenOhneDatenquelle;
    procedure TestPersonenZuordnung;
    procedure TestPersonenUngueltigeElternnummer;
    procedure TestPersonenPostfehler;
    procedure TestPersonenPhasenOhneDatenquelle;
    procedure TestBdePersonenNachParadox;
  end;

procedure TAhnenDOSKopieTests.ErfasseFortschritt(AZaehler,
  AMaxNummer: Integer);
begin
  FFortschritt := FFortschritt + IntToStr(AZaehler) + '/' +
    IntToStr(AMaxNummer) + ';';
end;

procedure TAhnenDOSKopieTests.TestImportAblauf;
var
  Personen, Ehen: TClientDataSet;
  Kommentar: TStringList;
begin
  Personen := TClientDataSet.Create(nil);
  Ehen := ErstelleEheZiel;
  Kommentar := TStringList.Create;
  try
    ErstellePersonenZiel(Personen);
    Personen.CreateDataSet;
    FQuelle.Append;
    FQuelle.FieldByName('num').AsInteger := 42;
    FQuelle.FieldByName('code').AsString := '0000000000000002 0000 0007 ';
    FQuelle.FieldByName('name').AsString := 'Test';
    FQuelle.Post;
    FQuelle.Append;
    FQuelle.FieldByName('num').AsInteger := 43;
    FQuelle.FieldByName('code').AsString := '0000000000000000 0000 0000 ';
    FQuelle.Post;
    FQuelle.First;
    KopiereAhnenDOSQuelle(FQuelle, FZiel);
    Check(FQuelle.Eof);
    CheckEquals(2, FZiel.RecordCount);
    FZiel.First;
    FFortschritt := '';
    KopiereAhnenDOSImport(FZiel, Personen, Ehen, Kommentar, 100, 2,
      ErfasseFortschritt, ErfasseKommentar);
    CheckEquals('0/2;1/2;', FFortschritt);
    Check(FZiel.Eof);
    CheckEquals(2, Personen.RecordCount);
    CheckEquals(2, Ehen.RecordCount);
    Personen.First;
    CheckEquals(142, Personen.FieldByName('Nummer').AsInteger);
    CheckEquals('Test', Personen.FieldByName('Name').AsString);
    Ehen.First;
    CheckEquals(102, Ehen.FieldByName('Epnum').AsInteger);
    Ehen.Next;
    CheckEquals(107, Ehen.FieldByName('Epnum').AsInteger);
    KopiereAhnenDOSImport(FZiel, Personen, Ehen, Kommentar, 100, 2,
      ErfasseFortschritt, ErfasseKommentar);
    CheckEquals('0/2;1/2;', FFortschritt);
  finally
    Kommentar.Free;
    Ehen.Free;
    Personen.Free;
  end;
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

procedure TAhnenDOSKopieTests.ErstellePersonenZiel(ADataSet: TDataSet);
begin
  ADataSet.FieldDefs.Add('Nummer', ftInteger);
  ADataSet.FieldDefs.Add('Vater', ftInteger);
  ADataSet.FieldDefs.Add('Mutter', ftInteger);
  ADataSet.FieldDefs.Add('Name', ftString, 30);
  ADataSet.FieldDefs.Add('Vornamen', ftString, 30);
  ADataSet.FieldDefs.Add('Beruf', ftString, 30);
  ADataSet.FieldDefs.Add('Geschlecht', ftString, 1);
  ADataSet.FieldDefs.Add('Religion', ftString, 2);
  ADataSet.FieldDefs.Add('Gebtag', ftString, 2);
  ADataSet.FieldDefs.Add('Gebmonat', ftString, 2);
  ADataSet.FieldDefs.Add('Gebjahr', ftString, 4);
  ADataSet.FieldDefs.Add('Gebort', ftString, 40);
  ADataSet.FieldDefs.Add('Quelleg', ftString, 60);
  ADataSet.FieldDefs.Add('Tauftag', ftString, 2);
  ADataSet.FieldDefs.Add('Taufmonat', ftString, 2);
  ADataSet.FieldDefs.Add('Taufjahr', ftString, 4);
  ADataSet.FieldDefs.Add('Taufort', ftString, 40);
  ADataSet.FieldDefs.Add('Taufpat', ftString, 55);
  ADataSet.FieldDefs.Add('Quellet', ftString, 60);
  ADataSet.FieldDefs.Add('Sttag', ftString, 2);
  ADataSet.FieldDefs.Add('Stmonat', ftString, 2);
  ADataSet.FieldDefs.Add('Stjahr', ftString, 4);
  ADataSet.FieldDefs.Add('Stort', ftString, 40);
  ADataSet.FieldDefs.Add('Quelles', ftString, 60);
  ADataSet.FieldDefs.Add('Todesurs', ftString, 15);
  ADataSet.FieldDefs.Add('Begtag', ftString, 2);
  ADataSet.FieldDefs.Add('Begmonat', ftString, 2);
  ADataSet.FieldDefs.Add('Begjahr', ftString, 4);
  ADataSet.FieldDefs.Add('Begort', ftString, 40);
  ADataSet.FieldDefs.Add('Quelleb', ftString, 60);
  ADataSet.FieldDefs.Add('Kommentar', ftMemo);
  ADataSet.FieldDefs.Add('Lebensort', ftString, 80);
  ADataSet.FieldDefs.Add('Lebt', ftString, 1);
  ADataSet.FieldDefs.Add('Indj', ftString, 4);
  ADataSet.FieldDefs.Add('Indm', ftString, 2);
  ADataSet.FieldDefs.Add('Indt', ftString, 2);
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
      if not OemToCharA(PAnsiChar(Result), PAnsiChar(Result)) then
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

procedure TAhnenDOSKopieTests.ErfasseKommentar(const AText: AnsiString);
begin
  FKommentarMeldung := AText;
end;

procedure TAhnenDOSKopieTests.KopiereOriginalAhnenDOSPerson(AQuelle,
  AZiel: TDataSet; AKommentar: TStrings; AOffset: Integer;
  AOnKommentar: TOnAhnenDOSPersonKommentar);
var
  s: AnsiString;
  Code: AnsiString;
  i: Integer;
begin
  AZiel.Append;
  AZiel.FieldByName('Nummer').AsInteger :=
    AQuelle.FieldByName('num').AsInteger + AOffset;
  Code := AQuelle.FieldByName('code').AsString;
  if (Copy(Code, 5, 4) > '00000') and (Copy(Code, 5, 4) <> '') then
    AZiel.FieldByName('Vater').AsInteger :=
      StrToInt(Trim(Copy(Code, 5, 4))) + AOffset;
  if (Copy(Code, 9, 4) > '00000') and (Copy(Code, 9, 4) <> '') then
    AZiel.FieldByName('Mutter').AsInteger :=
      StrToInt(Trim(Copy(Code, 9, 4))) + AOffset;
  AZiel.FieldByName('Name').AsString := AQuelle.FieldByName('name').AsString;
  AZiel.FieldByName('Vornamen').AsString :=
    AQuelle.FieldByName('vornamen').AsString;
  AZiel.FieldByName('Beruf').AsString := AQuelle.FieldByName('beruf').AsString;
  AZiel.FieldByName('Geschlecht').AsString :=
    LowerCase(AQuelle.FieldByName('geschlecht').AsString);
  if UCaseOSB(AZiel.FieldByName('Geschlecht').AsString) = 'F' then
    AZiel.FieldByName('Geschlecht').AsString := 'w';
  AZiel.FieldByName('Religion').AsString :=
    AQuelle.FieldByName('religion').AsString;
  AZiel.FieldByName('Gebtag').AsString := AQuelle.FieldByName('gebtag').AsString;
  AZiel.FieldByName('Gebmonat').AsString :=
    AQuelle.FieldByName('gebmonat').AsString;
  AZiel.FieldByName('Gebjahr').AsString := AQuelle.FieldByName('gebjahr').AsString;
  AZiel.FieldByName('Gebort').AsString := AQuelle.FieldByName('gebort').AsString;
  AZiel.FieldByName('Quelleg').AsString := '';
  AZiel.FieldByName('Tauftag').AsString :=
    Copy(AQuelle.FieldByName('tauftag').AsString, 1, 2);
  AZiel.FieldByName('Taufmonat').AsString :=
    Copy(AQuelle.FieldByName('tauftag').AsString, 4, 2);
  AZiel.FieldByName('Taufjahr').AsString :=
    Copy(AQuelle.FieldByName('tauftag').AsString, 7, 4);
  AZiel.FieldByName('Taufort').AsString := AQuelle.FieldByName('taufort').AsString;
  AZiel.FieldByName('Taufpat').AsString := AQuelle.FieldByName('taufpat').AsString;
  AZiel.FieldByName('Quellet').AsString := '';
  AZiel.FieldByName('Sttag').AsString := AQuelle.FieldByName('sttag').AsString;
  AZiel.FieldByName('Stmonat').AsString :=
    AQuelle.FieldByName('stmonat').AsString;
  AZiel.FieldByName('Stjahr').AsString := AQuelle.FieldByName('stjahr').AsString;
  AZiel.FieldByName('Stort').AsString := AQuelle.FieldByName('stort').AsString;
  AZiel.FieldByName('Quelles').AsString := '';
  AZiel.FieldByName('Todesurs').AsString :=
    AQuelle.FieldByName('todesurs').AsString;
  AZiel.FieldByName('Begtag').AsString :=
    Copy(AQuelle.FieldByName('begrtag').AsString, 1, 2);
  AZiel.FieldByName('Begmonat').AsString :=
    Copy(AQuelle.FieldByName('begrtag').AsString, 4, 2);
  AZiel.FieldByName('Begjahr').AsString :=
    Copy(AQuelle.FieldByName('begrtag').AsString, 7, 4);
  AZiel.FieldByName('Begort').AsString := AQuelle.FieldByName('begrort').AsString;
  AZiel.FieldByName('Quelleb').AsString := '';
  AKommentar.Clear;
  AKommentar.Assign(AQuelle.FieldByName('kommentar'));
  for i := 0 to AKommentar.Count - 1 do
    if Copy(AKommentar[i], Length(AKommentar[i]), 1) = #$EC then
      AKommentar[i] := Copy(AKommentar[i], 1, Length(AKommentar[i]) - 1);
  AZiel.FieldByName('Kommentar').Assign(AKommentar);
  if Trim(AZiel.FieldByName('Kommentar').AsString) <> '' then
  begin
    AZiel.FieldByName('Kommentar').AsString :=
      AZiel.FieldByName('Kommentar').AsString + #13#10#13#10;
    if Assigned(AOnKommentar) then
      AOnKommentar(AZiel.FieldByName('Kommentar').AsString);
  end;
  s := '';
  if AQuelle.FieldByName('sonstiges').AsString <> '' then
    s := s + 'Bemerk.: ' + AQuelle.FieldByName('sonstiges').AsString + #13#10;
  if AQuelle.FieldByName('quelle').AsString <> '' then
    s := s + 'Qu.: ' + AQuelle.FieldByName('quelle').AsString + #13#10;
  AZiel.FieldByName('Kommentar').AsString :=
    AZiel.FieldByName('Kommentar').AsString + s;
  AZiel.FieldByName('Lebensort').AsString :=
    AQuelle.FieldByName('lebensorte').AsString;
  AZiel.FieldByName('Lebt').AsString := 'n';
  if AZiel.FieldByName('Gebjahr').AsString <> '' then
  begin
    AZiel.FieldByName('Indj').AsString := AZiel.FieldByName('Gebjahr').AsString;
    AZiel.FieldByName('Indm').AsString := AZiel.FieldByName('Gebmonat').AsString;
    AZiel.FieldByName('Indt').AsString := AZiel.FieldByName('Gebtag').AsString;
  end
  else
  begin
    AZiel.FieldByName('Indj').AsString := AZiel.FieldByName('Taufjahr').AsString;
    AZiel.FieldByName('Indm').AsString := AZiel.FieldByName('Taufmonat').AsString;
    AZiel.FieldByName('Indt').AsString := AZiel.FieldByName('Tauftag').AsString;
  end;
  try
    AZiel.Post;
  except
  end;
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
    for i := Low(Feldnamen) to High(Feldnamen) do
      if Feldnamen[i] = 'kommentar' then
      begin
        Quelle.FieldDefs.Add(Feldnamen[i], ftMemo, 10);
      end
      else
      begin
        Quelle.FieldDefs.Add(Feldnamen[i], ftString, Feldgroessen[i]);
      end;
    Quelle.CreateTable;
    TDataModule2.ErstelleAhnenDOSHilfstabelleTabelle(Ziel, Verzeichnis);
    CheckEquals(43, Ziel.FieldDefs.Count);
    CheckEquals('ein', Ziel.IndexName);
    Ehe.CreateTable;
    Quelle.Open;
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
    TDataModule2.OeffneAhnenDOSImportQuelleTabelle(Quelle,
      IncludeTrailingPathDelimiter(Verzeichnis) + 'ahnen.dbf');
    CheckEquals(42, Quelle.FieldByName('num').AsInteger);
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
    if FileExists(IncludeTrailingPathDelimiter(Verzeichnis) + 'ahntab.db') then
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

procedure TAhnenDOSKopieTests.TestPersonenZuordnung;
var
  Alt, Neu: TClientDataSet;
  KommentarAlt, KommentarNeu: TStringList;
  ErwarteteMeldung: AnsiString;
  i, nr: Integer;
begin
  Alt := TClientDataSet.Create(nil);
  Neu := TClientDataSet.Create(nil);
  KommentarAlt := TStringList.Create;
  KommentarNeu := TStringList.Create;
  try
    ErstellePersonenZiel(Alt);
    ErstellePersonenZiel(Neu);
    Alt.CreateDataSet;
    Neu.CreateDataSet;
    for nr := 1 to 2 do
    begin
      FQuelle.Append;
      FQuelle.FieldByName('num').AsInteger := 10 + nr;
      if nr = 1 then
        FQuelle.FieldByName('code').AsString := '00000002000300000000'
      else
        FQuelle.FieldByName('code').AsString := '00000000000000000000';
      for i := Low(Feldnamen) to High(Feldnamen) do
        if Feldnamen[i] <> 'code' then
          FQuelle.FieldByName(Feldnamen[i]).AsString :=
              Copy('x' + IntToStr(nr) + '_' + Feldnamen[i], 1,
                Feldgroessen[i]);
      FQuelle.FieldByName('geschlecht').AsString := 'F';
      FQuelle.FieldByName('religion').AsString := 'ev';
      FQuelle.FieldByName('gebtag').AsString := '03';
      FQuelle.FieldByName('gebmonat').AsString := '04';
      if nr = 1 then
        FQuelle.FieldByName('gebjahr').AsString := '1880'
      else
        FQuelle.FieldByName('gebjahr').AsString := '';
      FQuelle.FieldByName('tauftag').AsString := '05.06.1900';
      FQuelle.FieldByName('begrtag').AsString := '07.08.1940';
      FQuelle.FieldByName('quelle').AsString := 'Quelle A';
      FQuelle.FieldByName('sonstiges').AsString := 'Bemerkung A';
      if nr = 1 then
        FQuelle.FieldByName('kommentar').AsString :=
          'Zeile eins' + #$EC + #13#10 + 'Zeile zwei' + #$EC
      else
        FQuelle.FieldByName('kommentar').AsString := '';
      FQuelle.Post;
    end;
    FQuelle.First;
    for nr := 1 to 2 do
    begin
      FKommentarMeldung := '';
      KopiereOriginalAhnenDOSPerson(FQuelle, Alt, KommentarAlt, 100,
        ErfasseKommentar);
      ErwarteteMeldung := FKommentarMeldung;
      FKommentarMeldung := '';
      KopiereAhnenDOSPerson(FQuelle, Neu, KommentarNeu, 100,
        ErfasseKommentar);
      CheckEquals(ErwarteteMeldung, FKommentarMeldung,
        'ShowMessage-Inhalt vor Quell-/Bemerkungstext');
      FQuelle.Next;
    end;
    CheckEquals(Alt.RecordCount, Neu.RecordCount);
    Alt.First;
    Neu.First;
    while not Alt.Eof do
    begin
      for i := Low(PersonenZielfelder) to High(PersonenZielfelder) do
        CheckEquals(Alt.FieldByName(PersonenZielfelder[i]).AsString,
          Neu.FieldByName(PersonenZielfelder[i]).AsString,
          PersonenZielfelder[i]);
      Alt.Next;
      Neu.Next;
    end;
    Neu.First;
    CheckEquals(111, Neu.FieldByName('Nummer').AsInteger);
    CheckEquals(102, Neu.FieldByName('Vater').AsInteger);
    CheckEquals(103, Neu.FieldByName('Mutter').AsInteger);
    CheckEquals('w', Neu.FieldByName('Geschlecht').AsString);
    CheckEquals('1880', Neu.FieldByName('Indj').AsString);
    Check(Pos('Bemerk.: Bemerkung A', Neu.FieldByName('Kommentar').AsString) > 0);
    Check(Pos('Qu.: Quelle A', Neu.FieldByName('Kommentar').AsString) > 0);
    Neu.Next;
    CheckEquals(112, Neu.FieldByName('Nummer').AsInteger);
    CheckEquals(0, Neu.FieldByName('Vater').AsInteger);
    CheckEquals(0, Neu.FieldByName('Mutter').AsInteger);
    CheckEquals('1900', Neu.FieldByName('Indj').AsString);
    CheckEquals('', FKommentarMeldung, 'Leerer Kommentar zeigt keine Meldung');
  finally
    KommentarNeu.Free;
    KommentarAlt.Free;
    Neu.Free;
    Alt.Free;
  end;
end;

procedure TAhnenDOSKopieTests.TestPersonenUngueltigeElternnummer;
var
  Alt, Neu: TClientDataSet;
  KommentarAlt, KommentarNeu: TStringList;
begin
  Alt := TClientDataSet.Create(nil);
  Neu := TClientDataSet.Create(nil);
  KommentarAlt := TStringList.Create;
  KommentarNeu := TStringList.Create;
  try
    ErstellePersonenZiel(Alt);
    ErstellePersonenZiel(Neu);
    Alt.CreateDataSet;
    Neu.CreateDataSet;
    FQuelle.Append;
    FQuelle.FieldByName('num').AsInteger := 12;
    FQuelle.FieldByName('code').AsString := '0000ABCD000000000000';
    FQuelle.Post;
    FQuelle.First;
    try
      KopiereOriginalAhnenDOSPerson(FQuelle, Alt, KommentarAlt, 100, nil);
      Fail('Originalzuordnung muss die ungueltige Elternnummer ablehnen');
    except
      on E: EConvertError do ;
    end;
    try
      KopiereAhnenDOSPerson(FQuelle, Neu, KommentarNeu, 100, nil);
      Fail('Datensatzverarbeitung muss die ungueltige Elternnummer ablehnen');
    except
      on E: EConvertError do ;
    end;
    Check(Alt.State = dsInsert);
    Check(Neu.State = dsInsert);
    CheckEquals(112, Alt.FieldByName('Nummer').AsInteger);
    CheckEquals(112, Neu.FieldByName('Nummer').AsInteger);
  finally
    if Alt.State = dsInsert then Alt.Cancel;
    if Neu.State = dsInsert then Neu.Cancel;
    KommentarNeu.Free;
    KommentarAlt.Free;
    Neu.Free;
    Alt.Free;
  end;
end;

procedure TAhnenDOSKopieTests.TestPersonenPostfehler;
var
  Alt, Neu: TClientDataSet;
  KommentarAlt, KommentarNeu: TStringList;
begin
  Alt := TClientDataSet.Create(nil);
  Neu := TClientDataSet.Create(nil);
  KommentarAlt := TStringList.Create;
  KommentarNeu := TStringList.Create;
  try
    ErstellePersonenZiel(Alt);
    ErstellePersonenZiel(Neu);
    Alt.CreateDataSet;
    Neu.CreateDataSet;
    FQuelle.Append;
    FQuelle.FieldByName('num').AsInteger := 7;
    FQuelle.FieldByName('code').AsString := '00000002000300000000';
    FQuelle.FieldByName('kommentar').AsString := 'Notiz';
    FQuelle.Post;
    FQuelle.First;
    Alt.BeforePost := FehlerBeimPost;
    Neu.BeforePost := FehlerBeimPost;
    KopiereOriginalAhnenDOSPerson(FQuelle, Alt, KommentarAlt, 100, nil);
    KopiereAhnenDOSPerson(FQuelle, Neu, KommentarNeu, 100, nil);
    Check(Alt.State = dsInsert);
    Check(Neu.State = dsInsert);
    CheckEquals(Alt.FieldByName('Nummer').AsInteger,
      Neu.FieldByName('Nummer').AsInteger);
    CheckEquals(Alt.FieldByName('Kommentar').AsString,
      Neu.FieldByName('Kommentar').AsString);
  finally
    if Alt.State = dsInsert then Alt.Cancel;
    if Neu.State = dsInsert then Neu.Cancel;
    KommentarNeu.Free;
    KommentarAlt.Free;
    Neu.Free;
    Alt.Free;
  end;
end;

procedure TAhnenDOSKopieTests.TestPersonenPhasenOhneDatenquelle;
var
  Ziel: TClientDataSet;
  Kommentar: TStringList;
  Quelle: TAhnenDOSDatensatz;
  Person: TAhnenDOSPerson;
begin
  Ziel := TClientDataSet.Create(nil);
  Kommentar := TStringList.Create;
  try
    ErstellePersonenZiel(Ziel);
    Ziel.CreateDataSet;
    FQuelle.Append;
    FQuelle.FieldByName('num').AsInteger := 19;
    FQuelle.FieldByName('code').AsString := '00000002000300000000';
    FQuelle.FieldByName('name').AsString := 'Test';
    FQuelle.FieldByName('geschlecht').AsString := 'F';
    FQuelle.Post;
    FQuelle.First;
    LeseAhnenDOSDatensatz(FQuelle, Quelle);
    FQuelle.Close;
    VerarbeiteAhnenDOSPerson(Quelle, Person, 50);
    SchreibeAhnenDOSPerson(Ziel, Person, Kommentar, nil);
    CheckEquals(69, Ziel.FieldByName('Nummer').AsInteger);
    CheckEquals(52, Ziel.FieldByName('Vater').AsInteger);
    CheckEquals(53, Ziel.FieldByName('Mutter').AsInteger);
    CheckEquals('w', Ziel.FieldByName('Geschlecht').AsString);
  finally
    Kommentar.Free;
    Ziel.Free;
  end;
end;

procedure TAhnenDOSKopieTests.TestBdePersonenNachParadox;
var
  Quelle, Alt, Neu: TTable;
  KommentarAlt, KommentarNeu: TStringList;
  TempPuffer: array[0..MAX_PATH] of Char;
  Verzeichnis, Text: AnsiString;
  i: Integer;
begin
  Check(GetTempPath(Length(TempPuffer), TempPuffer) > 0);
  Verzeichnis := IncludeTrailingPathDelimiter(TempPuffer) +
    Format('ahnpers_%d_%d', [GetCurrentProcessId, GetTickCount]);
  Check(CreateDir(Verzeichnis), 'Eindeutiges Testverzeichnis erstellen');
  Quelle := TTable.Create(nil);
  Alt := TTable.Create(nil);
  Neu := TTable.Create(nil);
  KommentarAlt := TStringList.Create;
  KommentarNeu := TStringList.Create;
  try
    Quelle.DatabaseName := Verzeichnis;
    Quelle.TableName := 'local.db';
    Quelle.TableType := ttParadox;
    Quelle.FieldDefs.Add('num', ftInteger);
    for i := Low(Feldnamen) to High(Feldnamen) do
      if Feldnamen[i] = 'kommentar' then
        Quelle.FieldDefs.Add(Feldnamen[i], ftMemo, 10)
      else
        Quelle.FieldDefs.Add(Feldnamen[i], ftString, Feldgroessen[i]);
    Alt.DatabaseName := Verzeichnis;
    Alt.TableName := 'oldper.db';
    Alt.TableType := ttParadox;
    ErstellePersonenZiel(Alt);
    Neu.DatabaseName := Verzeichnis;
    Neu.TableName := 'newper.db';
    Neu.TableType := ttParadox;
    ErstellePersonenZiel(Neu);
    Quelle.CreateTable;
    Alt.CreateTable;
    Neu.CreateTable;
    Quelle.Open;
    Alt.Open;
    Neu.Open;
    Quelle.Append;
    Quelle.FieldByName('num').AsInteger := 42;
    Quelle.FieldByName('code').AsString := '00000002000300000000';
    for i := Low(Feldnamen) to High(Feldnamen) do
      if Feldnamen[i] <> 'code' then
      begin
        Text := IntToStr(i) + '_' + Feldnamen[i];
        if Feldnamen[i] = 'kommentar' then
          Text := 'Notiz' + #$EC + #13#10 + 'zweite Zeile' + #$EC
        else
          Text := Copy(Text, 1, Feldgroessen[i]);
        Quelle.FieldByName(Feldnamen[i]).AsString := Text;
      end;
    Quelle.FieldByName('geschlecht').AsString := 'F';
    Quelle.FieldByName('religion').AsString := 'ev';
    Quelle.FieldByName('gebjahr').AsString := '1880';
    Quelle.FieldByName('tauftag').AsString := '05.06.1881';
    Quelle.FieldByName('begrtag').AsString := '07.08.1940';
    Quelle.Post;
    Quelle.First;
    KopiereOriginalAhnenDOSPerson(Quelle, Alt, KommentarAlt, 100,
      ErfasseKommentar);
    FKommentarMeldung := '';
    KopiereAhnenDOSPerson(Quelle, Neu, KommentarNeu, 100,
      ErfasseKommentar);
    Alt.Close;
    Neu.Close;
    Quelle.Close;
    Alt.Open;
    Neu.Open;
    Alt.First;
    Neu.First;
    for i := Low(PersonenZielfelder) to High(PersonenZielfelder) do
      CheckEquals(Alt.FieldByName(PersonenZielfelder[i]).AsString,
        Neu.FieldByName(PersonenZielfelder[i]).AsString,
        PersonenZielfelder[i]);
  finally
    Neu.Close;
    Alt.Close;
    Quelle.Close;
    if FileExists(IncludeTrailingPathDelimiter(Verzeichnis) + 'newper.db') then
      Neu.DeleteTable;
    if FileExists(IncludeTrailingPathDelimiter(Verzeichnis) + 'oldper.db') then
      Alt.DeleteTable;
    if FileExists(IncludeTrailingPathDelimiter(Verzeichnis) + 'local.db') then
      Quelle.DeleteTable;
    KommentarNeu.Free;
    KommentarAlt.Free;
    Neu.Free;
    Alt.Free;
    Quelle.Free;
    Check(RemoveDir(Verzeichnis), 'Testverzeichnis entfernen');
  end;
end;

initialization
  RegisterTest(TAhnenDOSKopieTests.Suite);
end.
