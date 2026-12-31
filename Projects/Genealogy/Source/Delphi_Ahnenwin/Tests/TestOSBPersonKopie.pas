unit TestOSBPersonKopie;

interface

implementation

uses
  Windows, SysUtils, Classes, DB, DBClient, DBTables, TestFramework,
  AHNOSBKopie, AHNDatenmodul, AHNZeichenHelfer;

type
  TOSBPersonKopieTests = class(TTestCase)
  private
    FFortschritt: string;
    procedure ErfasseFortschritt(AZaehler, AMaxNummer: Integer);
    procedure ErstelleQuelle(ADataSet: TDataSet);
    procedure ErstelleZiel(ADataSet: TDataSet);
    procedure Fuellen(AQuelle: TDataSet);
    procedure KopiereOriginalOSBPerson(AQuelle, AZiel: TDataSet;
      AKommentar: TStrings; AOffset: Integer);
    procedure FehlerBeimPost(Sender: TDataSet);
    procedure PruefeGleichePerson(ABaseline, ANachher: TDataSet);
  published
    procedure TestDatensatzweiseZuordnung;
    procedure TestImportAblauf;
    procedure TestUCaseUmlaute;
    procedure TestPhasenOhneQuellbindung;
    procedure TestUngueltigeElternnummer;
    procedure TestPostfehler;
    procedure TestBdeDBFNachParadox;
  end;

procedure TOSBPersonKopieTests.ErfasseFortschritt(AZaehler,
  AMaxNummer: Integer);
begin
  FFortschritt := FFortschritt + IntToStr(AZaehler) + '/' +
    IntToStr(AMaxNummer) + ';';
end;

procedure TOSBPersonKopieTests.TestImportAblauf;
var
  Quelle, Personen, Ehen: TClientDataSet;
  Kommentar: TStringList;
begin
  Quelle := TClientDataSet.Create(nil);
  Personen := TClientDataSet.Create(nil);
  Ehen := TClientDataSet.Create(nil);
  Kommentar := TStringList.Create;
  try
    ErstelleQuelle(Quelle);
    Quelle.FieldDefs.Add('ehen', ftString, 24);
    Quelle.FieldDefs.Add('htag4', ftString, 2);
    Quelle.FieldDefs.Add('hmonat4', ftString, 2);
    Quelle.FieldDefs.Add('hjahr4', ftString, 4);
    Quelle.FieldDefs.Add('hort4', ftString, 40);
    Quelle.FieldDefs.Add('trauz4', ftString, 120);
    ErstelleZiel(Personen);
    Ehen.FieldDefs.Add('Nummer', ftInteger);
    Ehen.FieldDefs.Add('Epnum', ftInteger);
    Ehen.FieldDefs.Add('Htag', ftString, 2);
    Ehen.FieldDefs.Add('Hmonat', ftString, 2);
    Ehen.FieldDefs.Add('Hjahr', ftString, 4);
    Ehen.FieldDefs.Add('Hort', ftString, 40);
    Ehen.FieldDefs.Add('Hqu', ftString, 150);
    Ehen.FieldDefs.Add('Trauz', ftString, 120);
    Ehen.FieldDefs.Add('Verbind', ftString, 30);
    Ehen.FieldDefs.Add('Indj', ftString, 4);
    Ehen.FieldDefs.Add('Indm', ftString, 2);
    Ehen.FieldDefs.Add('Sajahr', ftString, 4);
    Ehen.FieldDefs.Add('Samonat', ftString, 2);
    Quelle.CreateDataSet;
    Personen.CreateDataSet;
    Ehen.CreateDataSet;
    Fuellen(Quelle);
    Quelle.Edit;
    Quelle.FieldByName('ehen').AsString := '00000#00000#00000#00009';
    Quelle.FieldByName('hjahr4').AsString := '1905';
    Quelle.Post;
    FFortschritt := '';
    KopiereOSBImport(Quelle, Personen, Ehen, Kommentar, 100, 3,
      ErfasseFortschritt);
    CheckEquals('0/3;1/3;', FFortschritt);
    Check(Quelle.Eof);
    CheckEquals(2, Personen.RecordCount);
    CheckEquals(1, Ehen.RecordCount);
    Ehen.First;
    CheckEquals(101, Ehen.FieldByName('Nummer').AsInteger);
    CheckEquals(109, Ehen.FieldByName('Epnum').AsInteger);
    CheckEquals('1905', Ehen.FieldByName('Hjahr').AsString);
    KopiereOSBImport(Quelle, Personen, Ehen, Kommentar, 100, 3,
      ErfasseFortschritt);
    CheckEquals('0/3;1/3;', FFortschritt);
  finally
    Kommentar.Free;
    Ehen.Free;
    Personen.Free;
    Quelle.Free;
  end;
end;

procedure TOSBPersonKopieTests.ErstelleQuelle(ADataSet: TDataSet);
begin
  ADataSet.FieldDefs.Add('num', ftInteger);
  ADataSet.FieldDefs.Add('vater', ftString, 5);
  ADataSet.FieldDefs.Add('mutter', ftString, 5);
  ADataSet.FieldDefs.Add('name', ftString, 30);
  ADataSet.FieldDefs.Add('vornamen', ftString, 30);
  ADataSet.FieldDefs.Add('beruf', ftString, 30);
  ADataSet.FieldDefs.Add('geschlecht', ftString, 1);
  ADataSet.FieldDefs.Add('religion', ftString, 20);
  ADataSet.FieldDefs.Add('herkunft', ftString, 40);
  ADataSet.FieldDefs.Add('gebtag', ftString, 2);
  ADataSet.FieldDefs.Add('gebmonat', ftString, 2);
  ADataSet.FieldDefs.Add('gebjahr', ftString, 4);
  ADataSet.FieldDefs.Add('gebort', ftString, 40);
  ADataSet.FieldDefs.Add('tauftag', ftString, 10);
  ADataSet.FieldDefs.Add('taufort', ftString, 40);
  ADataSet.FieldDefs.Add('taufpat', ftString, 80);
  ADataSet.FieldDefs.Add('sttag', ftString, 2);
  ADataSet.FieldDefs.Add('stmonat', ftString, 2);
  ADataSet.FieldDefs.Add('stjahr', ftString, 4);
  ADataSet.FieldDefs.Add('stort', ftString, 40);
  ADataSet.FieldDefs.Add('todesurs', ftString, 80);
  ADataSet.FieldDefs.Add('begrtag', ftString, 10);
  ADataSet.FieldDefs.Add('begrort', ftString, 40);
  ADataSet.FieldDefs.Add('kommentar', ftMemo);
  ADataSet.FieldDefs.Add('quelle', ftString, 120);
  ADataSet.FieldDefs.Add('sonstiges', ftString, 120);
end;

procedure TOSBPersonKopieTests.ErstelleZiel(ADataSet: TDataSet);
begin
  ADataSet.FieldDefs.Add('Nummer', ftInteger);
  ADataSet.FieldDefs.Add('Vater', ftInteger);
  ADataSet.FieldDefs.Add('Mutter', ftInteger);
  ADataSet.FieldDefs.Add('Name', ftString, 30);
  ADataSet.FieldDefs.Add('Vornamen', ftString, 30);
  ADataSet.FieldDefs.Add('Beruf', ftString, 30);
  ADataSet.FieldDefs.Add('Geschlecht', ftString, 1);
  ADataSet.FieldDefs.Add('Religion', ftString, 20);
  ADataSet.FieldDefs.Add('Lebensort', ftString, 40);
  ADataSet.FieldDefs.Add('Gebtag', ftString, 2);
  ADataSet.FieldDefs.Add('Gebmonat', ftString, 2);
  ADataSet.FieldDefs.Add('Gebjahr', ftString, 4);
  ADataSet.FieldDefs.Add('Gebort', ftString, 40);
  ADataSet.FieldDefs.Add('Quelleg', ftString, 120);
  ADataSet.FieldDefs.Add('Tauftag', ftString, 2);
  ADataSet.FieldDefs.Add('Taufmonat', ftString, 2);
  ADataSet.FieldDefs.Add('Taufjahr', ftString, 4);
  ADataSet.FieldDefs.Add('Taufort', ftString, 40);
  ADataSet.FieldDefs.Add('Taufpat', ftString, 80);
  ADataSet.FieldDefs.Add('Quellet', ftString, 120);
  ADataSet.FieldDefs.Add('Sttag', ftString, 2);
  ADataSet.FieldDefs.Add('Stmonat', ftString, 2);
  ADataSet.FieldDefs.Add('Stjahr', ftString, 4);
  ADataSet.FieldDefs.Add('Stort', ftString, 40);
  ADataSet.FieldDefs.Add('Quelles', ftString, 120);
  ADataSet.FieldDefs.Add('Todesurs', ftString, 80);
  ADataSet.FieldDefs.Add('Begtag', ftString, 2);
  ADataSet.FieldDefs.Add('Begmonat', ftString, 2);
  ADataSet.FieldDefs.Add('Begjahr', ftString, 4);
  ADataSet.FieldDefs.Add('Begort', ftString, 40);
  ADataSet.FieldDefs.Add('Quelleb', ftString, 120);
  ADataSet.FieldDefs.Add('Kommentar', ftMemo);
  ADataSet.FieldDefs.Add('Lebt', ftString, 1);
  ADataSet.FieldDefs.Add('Indj', ftString, 4);
  ADataSet.FieldDefs.Add('Indm', ftString, 2);
  ADataSet.FieldDefs.Add('Indt', ftString, 2);
end;

procedure TOSBPersonKopieTests.Fuellen(AQuelle: TDataSet);
begin
  AQuelle.Append;
  AQuelle.FieldByName('num').AsInteger := 1;
  AQuelle.FieldByName('vater').AsString := '2';
  AQuelle.FieldByName('mutter').AsString := '0';
  AQuelle.FieldByName('name').AsString := 'Mustermann';
  AQuelle.FieldByName('vornamen').AsString := 'Anna';
  AQuelle.FieldByName('beruf').AsString := 'Lehrerin';
  AQuelle.FieldByName('geschlecht').AsString := 'F';
  AQuelle.FieldByName('religion').AsString := 'evangelisch';
  AQuelle.FieldByName('herkunft').AsString := 'Bonn';
  AQuelle.FieldByName('gebtag').AsString := '03';
  AQuelle.FieldByName('gebmonat').AsString := '04';
  AQuelle.FieldByName('gebjahr').AsString := '1880';
  AQuelle.FieldByName('gebort').AsString := 'Koblenz';
  AQuelle.FieldByName('tauftag').AsString := '05.06.1880';
  AQuelle.FieldByName('taufort').AsString := 'Bonn';
  AQuelle.FieldByName('taufpat').AsString := 'Patin';
  AQuelle.FieldByName('sttag').AsString := '07';
  AQuelle.FieldByName('stmonat').AsString := '08';
  AQuelle.FieldByName('stjahr').AsString := '1940';
  AQuelle.FieldByName('stort').AsString := 'Koeln';
  AQuelle.FieldByName('todesurs').AsString := 'Altersschwäche';
  AQuelle.FieldByName('begrtag').AsString := '09.08.1940';
  AQuelle.FieldByName('begrort').AsString := 'Koeln';
  AQuelle.FieldByName('kommentar').AsString :=
    'erste Zeile' + #$EC + #13 + #10 + 'zweite Zeile' + #$EC;
  AQuelle.FieldByName('quelle').AsString := 'Kirchenbuch A';
  AQuelle.FieldByName('sonstiges').AsString := 'Zusatz';
  AQuelle.Post;

  AQuelle.Append;
  AQuelle.FieldByName('num').AsInteger := 3;
  AQuelle.FieldByName('vater').AsString := '0';
  AQuelle.FieldByName('mutter').AsString := '4';
  AQuelle.FieldByName('name').AsString := 'Beispiel';
  AQuelle.FieldByName('vornamen').AsString := 'Max';
  AQuelle.FieldByName('beruf').AsString := 'Schreiner';
  AQuelle.FieldByName('geschlecht').AsString := 'm';
  AQuelle.FieldByName('religion').AsString := 'katholisch';
  AQuelle.FieldByName('herkunft').AsString := 'Trier';
  AQuelle.FieldByName('gebtag').AsString := '';
  AQuelle.FieldByName('gebmonat').AsString := '';
  AQuelle.FieldByName('gebjahr').AsString := '';
  AQuelle.FieldByName('gebort').AsString := '';
  AQuelle.FieldByName('tauftag').AsString := '11.12.1900';
  AQuelle.FieldByName('taufort').AsString := 'Trier';
  AQuelle.FieldByName('taufpat').AsString := '';
  AQuelle.FieldByName('sttag').AsString := '';
  AQuelle.FieldByName('stmonat').AsString := '';
  AQuelle.FieldByName('stjahr').AsString := '';
  AQuelle.FieldByName('stort').AsString := '';
  AQuelle.FieldByName('todesurs').AsString := '';
  AQuelle.FieldByName('begrtag').AsString := '';
  AQuelle.FieldByName('begrort').AsString := '';
  AQuelle.FieldByName('kommentar').AsString := '';
  AQuelle.FieldByName('quelle').AsString := '';
  AQuelle.FieldByName('sonstiges').AsString := 'Nur Bemerkung';
  AQuelle.Post;
  AQuelle.First;
end;

procedure TOSBPersonKopieTests.KopiereOriginalOSBPerson(AQuelle,
  AZiel: TDataSet; AKommentar: TStrings; AOffset: Integer);
var
  s, suchText: AnsiString;
  i: Integer;
begin
  AZiel.Append;
  AZiel.FieldByName('Nummer').AsInteger :=
    AQuelle.FieldByName('num').AsInteger + AOffset;
  if AQuelle.FieldByName('vater').AsString > '0' then
    AZiel.FieldByName('Vater').AsInteger :=
      StrToInt(AQuelle.FieldByName('vater').AsString) + AOffset;
  if AQuelle.FieldByName('mutter').AsString > '0' then
    AZiel.FieldByName('Mutter').AsInteger :=
      StrToInt(AQuelle.FieldByName('mutter').AsString) + AOffset;
  AZiel.FieldByName('Name').AsString := AQuelle.FieldByName('name').AsString;
  AZiel.FieldByName('Vornamen').AsString := AQuelle.FieldByName('vornamen').AsString;
  AZiel.FieldByName('Beruf').AsString := AQuelle.FieldByName('beruf').AsString;
  AZiel.FieldByName('Geschlecht').AsString :=
    LowerCase(AQuelle.FieldByName('geschlecht').AsString);
  suchText := UpperCase(AZiel.FieldByName('Geschlecht').AsString);
  if suchText = 'F' then
    AZiel.FieldByName('Geschlecht').AsString := 'w';
  AZiel.FieldByName('Religion').AsString := AQuelle.FieldByName('religion').AsString;
  AZiel.FieldByName('Lebensort').AsString := AQuelle.FieldByName('herkunft').AsString;
  AZiel.FieldByName('Gebtag').AsString := AQuelle.FieldByName('gebtag').AsString;
  AZiel.FieldByName('Gebmonat').AsString := AQuelle.FieldByName('gebmonat').AsString;
  AZiel.FieldByName('Gebjahr').AsString := AQuelle.FieldByName('gebjahr').AsString;
  AZiel.FieldByName('Gebort').AsString := AQuelle.FieldByName('gebort').AsString;
  AZiel.FieldByName('Quelleg').AsString := '';
  AZiel.FieldByName('Tauftag').AsString := Copy(AQuelle.FieldByName('tauftag').AsString, 1, 2);
  AZiel.FieldByName('Taufmonat').AsString := Copy(AQuelle.FieldByName('tauftag').AsString, 4, 2);
  AZiel.FieldByName('Taufjahr').AsString := Copy(AQuelle.FieldByName('tauftag').AsString, 7, 4);
  AZiel.FieldByName('Taufort').AsString := AQuelle.FieldByName('taufort').AsString;
  AZiel.FieldByName('Taufpat').AsString := AQuelle.FieldByName('taufpat').AsString;
  AZiel.FieldByName('Quellet').AsString := '';
  AZiel.FieldByName('Sttag').AsString := AQuelle.FieldByName('sttag').AsString;
  AZiel.FieldByName('Stmonat').AsString := AQuelle.FieldByName('stmonat').AsString;
  AZiel.FieldByName('Stjahr').AsString := AQuelle.FieldByName('stjahr').AsString;
  AZiel.FieldByName('Stort').AsString := AQuelle.FieldByName('stort').AsString;
  AZiel.FieldByName('Quelles').AsString := '';
  AZiel.FieldByName('Todesurs').AsString := AQuelle.FieldByName('todesurs').AsString;
  AZiel.FieldByName('Begtag').AsString := Copy(AQuelle.FieldByName('begrtag').AsString, 1, 2);
  AZiel.FieldByName('Begmonat').AsString := Copy(AQuelle.FieldByName('begrtag').AsString, 4, 2);
  AZiel.FieldByName('Begjahr').AsString := Copy(AQuelle.FieldByName('begrtag').AsString, 7, 4);
  AZiel.FieldByName('Begort').AsString := AQuelle.FieldByName('begrort').AsString;
  AZiel.FieldByName('Quelleb').AsString := '';
  AKommentar.Clear;
  AKommentar.Assign(AQuelle.FieldByName('kommentar'));
  for i := 0 to AKommentar.Count - 1 do
    if Copy(AKommentar[i], Length(AKommentar[i]), 1) = #$EC then
      AKommentar[i] := Copy(AKommentar[i], 1, Length(AKommentar[i]) - 1);
  AZiel.FieldByName('Kommentar').Assign(AKommentar);
  if Trim(AZiel.FieldByName('Kommentar').AsString) <> '' then
    AZiel.FieldByName('Kommentar').AsString :=
      AZiel.FieldByName('Kommentar').AsString + #13 + #10 + #13 + #10;
  s := '';
  if AQuelle.FieldByName('quelle').AsString <> '' then
    s := s + 'Qu.: ' + AQuelle.FieldByName('quelle').AsString + #13 + #10;
  if AQuelle.FieldByName('sonstiges').AsString <> '' then
    s := s + 'Bemerk.: ' + AQuelle.FieldByName('sonstiges').AsString;
  AZiel.FieldByName('Kommentar').AsString :=
    AZiel.FieldByName('Kommentar').AsString + s;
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

procedure TOSBPersonKopieTests.PruefeGleichePerson(ABaseline,
  ANachher: TDataSet);
const
  Felder: array[0..35] of string = ('Nummer', 'Vater', 'Mutter', 'Name',
    'Vornamen', 'Beruf', 'Geschlecht', 'Religion', 'Lebensort', 'Gebtag',
    'Gebmonat', 'Gebjahr', 'Gebort', 'Quelleg', 'Tauftag', 'Taufmonat',
    'Taufjahr', 'Taufort', 'Taufpat', 'Quellet', 'Sttag', 'Stmonat', 'Stjahr',
    'Stort', 'Quelles', 'Todesurs', 'Begtag', 'Begmonat', 'Begjahr', 'Begort',
    'Quelleb', 'Kommentar', 'Lebt', 'Indj', 'Indm', 'Indt');
var
  i: Integer;
begin
  CheckEquals(ABaseline.RecordCount, ANachher.RecordCount);
  ABaseline.First;
  ANachher.First;
  while not ABaseline.Eof do
  begin
    for i := Low(Felder) to High(Felder) do
      CheckEquals(ABaseline.FieldByName(Felder[i]).AsString,
        ANachher.FieldByName(Felder[i]).AsString, Felder[i]);
    ABaseline.Next;
    ANachher.Next;
  end;
end;

procedure TOSBPersonKopieTests.TestDatensatzweiseZuordnung;
var
  Quelle, Alt, Neu: TClientDataSet;
  KommentarAlt, KommentarNeu: TStringList;
begin
  Quelle := TClientDataSet.Create(nil);
  Alt := TClientDataSet.Create(nil);
  Neu := TClientDataSet.Create(nil);
  KommentarAlt := TStringList.Create;
  KommentarNeu := TStringList.Create;
  try
    ErstelleQuelle(Quelle);
    ErstelleZiel(Alt);
    ErstelleZiel(Neu);
    Quelle.CreateDataSet;
    Alt.CreateDataSet;
    Neu.CreateDataSet;
    Fuellen(Quelle);
    while not Quelle.Eof do
    begin
      KopiereOriginalOSBPerson(Quelle, Alt, KommentarAlt, 100);
      KopiereOSBPerson(Quelle, Neu, KommentarNeu, 100);
      Quelle.Next;
    end;
    PruefeGleichePerson(Alt, Neu);
    CheckEquals(2, Neu.RecordCount);
    Neu.First;
    CheckEquals(101, Neu.FieldByName('Nummer').AsInteger);
    CheckEquals(102, Neu.FieldByName('Vater').AsInteger);
    CheckEquals(0, Neu.FieldByName('Mutter').AsInteger);
    CheckEquals('w', Neu.FieldByName('Geschlecht').AsString);
    CheckEquals('1880', Neu.FieldByName('Indj').AsString);
    CheckEquals('erste Zeile' + #13 + #10 + 'zweite Zeile' + #13 + #10 +
      #13 + #10 + #13 + #10 + 'Qu.: Kirchenbuch A' + #13 + #10 + 'Bemerk.: Zusatz',
      Neu.FieldByName('Kommentar').AsString);
    Neu.Next;
    CheckEquals(103, Neu.FieldByName('Nummer').AsInteger);
    CheckEquals(104, Neu.FieldByName('Mutter').AsInteger);
    CheckEquals('1900', Neu.FieldByName('Indj').AsString);
    Check(Pos('Bemerk.: Nur Bemerkung',
      Neu.FieldByName('Kommentar').AsString) > 0);
  finally
    KommentarNeu.Free;
    KommentarAlt.Free;
    Neu.Free;
    Alt.Free;
    Quelle.Free;
  end;
end;

procedure TOSBPersonKopieTests.TestPhasenOhneQuellbindung;
var
  Quelle, Ziel: TClientDataSet;
  Kommentar: TStringList;
  QuellePerson: TOSBPersonQuelle;
  Person: TOSBPersonDatensatz;
begin
  Quelle := TClientDataSet.Create(nil);
  Ziel := TClientDataSet.Create(nil);
  Kommentar := TStringList.Create;
  try
    ErstelleQuelle(Quelle);
    ErstelleZiel(Ziel);
    Quelle.CreateDataSet;
    Ziel.CreateDataSet;
    Fuellen(Quelle);
    LeseOSBPerson(Quelle, QuellePerson);
    Quelle.Close;
    VerarbeiteOSBPerson(QuellePerson, Person, 50);
    SchreibeOSBPerson(Ziel, Person, Kommentar);
    CheckEquals(51, Ziel.FieldByName('Nummer').AsInteger);
    CheckEquals(52, Ziel.FieldByName('Vater').AsInteger);
    CheckEquals('w', Ziel.FieldByName('Geschlecht').AsString);
  finally
    Kommentar.Free;
    Ziel.Free;
    Quelle.Free;
  end;
end;

procedure TOSBPersonKopieTests.TestUCaseUmlaute;
begin
  CheckEquals(Chr(196) + Chr(214) + Chr(220) + 'ABC',
    UCaseOSB(Chr(228) + Chr(246) + Chr(252) + 'abc'));
end;

procedure TOSBPersonKopieTests.TestUngueltigeElternnummer;
var
  Quelle, Alt, Neu: TClientDataSet;
  KommentarAlt, KommentarNeu: TStringList;
begin
  Quelle := TClientDataSet.Create(nil);
  Alt := TClientDataSet.Create(nil);
  Neu := TClientDataSet.Create(nil);
  KommentarAlt := TStringList.Create;
  KommentarNeu := TStringList.Create;
  try
    ErstelleQuelle(Quelle);
    ErstelleZiel(Alt);
    ErstelleZiel(Neu);
    Quelle.CreateDataSet;
    Alt.CreateDataSet;
    Neu.CreateDataSet;
    Quelle.Append;
    Quelle.FieldByName('num').AsInteger := 12;
    Quelle.FieldByName('vater').AsString := 'ABCD1';
    Quelle.Post;
    Quelle.First;
    try
      KopiereOriginalOSBPerson(Quelle, Alt, KommentarAlt, 100);
      Fail('Originalzuordnung muss die ungueltige Nummer ablehnen');
    except
      on E: EConvertError do ;
    end;
    try
      KopiereOSBPerson(Quelle, Neu, KommentarNeu, 100);
      Fail('Datensatzverarbeitung muss die ungueltige Nummer ablehnen');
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
    Quelle.Free;
  end;
end;

procedure TOSBPersonKopieTests.TestPostfehler;
var
  Quelle, Alt, Neu: TClientDataSet;
  KommentarAlt, KommentarNeu: TStringList;
begin
  Quelle := TClientDataSet.Create(nil);
  Alt := TClientDataSet.Create(nil);
  Neu := TClientDataSet.Create(nil);
  KommentarAlt := TStringList.Create;
  KommentarNeu := TStringList.Create;
  try
    ErstelleQuelle(Quelle);
    ErstelleZiel(Alt);
    ErstelleZiel(Neu);
    Quelle.CreateDataSet;
    Alt.CreateDataSet;
    Neu.CreateDataSet;
    Fuellen(Quelle);
    Quelle.First;
    Alt.BeforePost := FehlerBeimPost;
    Neu.BeforePost := FehlerBeimPost;
    KopiereOriginalOSBPerson(Quelle, Alt, KommentarAlt, 100);
    KopiereOSBPerson(Quelle, Neu, KommentarNeu, 100);
    Check(Alt.State = dsInsert);
    Check(Neu.State = dsInsert);
    CheckEquals(Alt.FieldByName('Nummer').AsInteger,
      Neu.FieldByName('Nummer').AsInteger);
    CheckEquals(Alt.FieldByName('Kommentar').AsString,
      Neu.FieldByName('Kommentar').AsString);
    Alt.BeforePost := nil;
    Neu.BeforePost := nil;
    Alt.Cancel;
    Neu.Cancel;
  finally
    if Alt.State = dsInsert then Alt.Cancel;
    if Neu.State = dsInsert then Neu.Cancel;
    KommentarNeu.Free;
    KommentarAlt.Free;
    Neu.Free;
    Alt.Free;
    Quelle.Free;
  end;
end;

procedure TOSBPersonKopieTests.TestBdeDBFNachParadox;
var
  Quelle, Alt, Neu: TTable;
  KommentarAlt, KommentarNeu: TStringList;
  TempPuffer: array[0..MAX_PATH] of Char;
  Verzeichnis: AnsiString;
begin
  Check(GetTempPath(Length(TempPuffer), TempPuffer) > 0);
  Verzeichnis := IncludeTrailingPathDelimiter(TempPuffer) +
    Format('osbper_%d_%d', [GetCurrentProcessId, GetTickCount]);
  Check(CreateDir(Verzeichnis), 'Eindeutiges Testverzeichnis erstellen');
  Quelle := TTable.Create(nil);
  Alt := TTable.Create(nil);
  Neu := TTable.Create(nil);
  KommentarAlt := TStringList.Create;
  KommentarNeu := TStringList.Create;
  try
    Quelle.DatabaseName := Verzeichnis;
    Quelle.TableName := 'kibu.dbf';
    Quelle.TableType := ttDBase;
    ErstelleQuelle(Quelle);
    Alt.DatabaseName := Verzeichnis;
    Alt.TableName := 'oldper.db';
    Alt.TableType := ttParadox;
    ErstelleZiel(Alt);
    Neu.DatabaseName := Verzeichnis;
    Neu.TableName := 'newper.db';
    Neu.TableType := ttParadox;
    ErstelleZiel(Neu);
    Quelle.CreateTable;
    Alt.CreateTable;
    Neu.CreateTable;
    Quelle.Open;
    Alt.Open;
    Neu.Open;
    Fuellen(Quelle);
    CheckEquals(3, TDataModule2.OeffneOSBImportQuelleTabelle(Quelle,
      IncludeTrailingPathDelimiter(Verzeichnis) + 'kibu.dbf'));
    CheckEquals(1, Quelle.FieldByName('num').AsInteger);
    while not Quelle.Eof do
    begin
      KopiereOriginalOSBPerson(Quelle, Alt, KommentarAlt, 100);
      KopiereOSBPerson(Quelle, Neu, KommentarNeu, 100);
      Quelle.Next;
    end;
    Alt.Close;
    Neu.Close;
    Quelle.Close;
    Alt.Open;
    Neu.Open;
    PruefeGleichePerson(Alt, Neu);
    CheckEquals(2, Neu.RecordCount);
  finally
    Neu.Close;
    Alt.Close;
    Quelle.Close;
    if FileExists(IncludeTrailingPathDelimiter(Verzeichnis) + 'newper.db') then
      Neu.DeleteTable;
    if FileExists(IncludeTrailingPathDelimiter(Verzeichnis) + 'oldper.db') then
      Alt.DeleteTable;
    if FileExists(IncludeTrailingPathDelimiter(Verzeichnis) + 'kibu.dbf') then
      Quelle.DeleteTable;
    KommentarNeu.Free;
    KommentarAlt.Free;
    Neu.Free;
    Alt.Free;
    Quelle.Free;
    Check(RemoveDir(Verzeichnis), 'Testverzeichnis entfernen');
  end;
end;

procedure TOSBPersonKopieTests.FehlerBeimPost(Sender: TDataSet);
begin
  raise Exception.Create('Postfehler');
end;

initialization
  RegisterTest(TOSBPersonKopieTests.Suite);
end.
