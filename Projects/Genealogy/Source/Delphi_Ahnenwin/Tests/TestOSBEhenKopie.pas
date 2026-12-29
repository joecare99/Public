unit TestOSBEhenKopie;

interface

implementation

uses
  Windows, SysUtils, DB, DBClient, DBTables, TestFramework, AHNOSBKopie;

type
  TOSBEhenKopieTests = class(TTestCase)
  private
    procedure ErstelleQuelle(ADataSet: TDataSet);
    procedure ErstelleZiel(ADataSet: TDataSet);
    procedure SetzeNachheiratsdaten(Sender: TDataSet);
    procedure FehlerBeimPost(Sender: TDataSet);
    procedure KopiereOriginalOSBEhe(AQuelle, AZiel: TDataSet;
      AIndex, AOffset: Integer);
    procedure PruefeGleicheEhe(ABaseline, ANachher: TDataSet);
  published
    procedure TestVierSlotsUndIndexwerte;
    procedure TestLeereSlots;
    procedure TestUngueltigePartnernummer;
    procedure TestPostfehler;
    procedure TestPhasenOhneDatenquelle;
    procedure TestBdeDBFNachParadox;
  end;

procedure TOSBEhenKopieTests.ErstelleQuelle(ADataSet: TDataSet);
var
  i: Integer;
begin
  ADataSet.FieldDefs.Add('num', ftInteger);
  ADataSet.FieldDefs.Add('ehen', ftString, 24);
  for i := 1 to 4 do
  begin
    ADataSet.FieldDefs.Add('htag' + IntToStr(i), ftString, 2);
    ADataSet.FieldDefs.Add('hmonat' + IntToStr(i), ftString, 2);
    ADataSet.FieldDefs.Add('hjahr' + IntToStr(i), ftString, 4);
    ADataSet.FieldDefs.Add('hort' + IntToStr(i), ftString, 40);
    ADataSet.FieldDefs.Add('trauz' + IntToStr(i), ftString, 120);
  end;
end;

procedure TOSBEhenKopieTests.ErstelleZiel(ADataSet: TDataSet);
begin
  ADataSet.FieldDefs.Add('Nummer', ftInteger);
  ADataSet.FieldDefs.Add('Epnum', ftInteger);
  ADataSet.FieldDefs.Add('Htag', ftString, 2);
  ADataSet.FieldDefs.Add('Hmonat', ftString, 2);
  ADataSet.FieldDefs.Add('Hjahr', ftString, 4);
  ADataSet.FieldDefs.Add('Hort', ftString, 40);
  ADataSet.FieldDefs.Add('Trauz', ftString, 120);
  ADataSet.FieldDefs.Add('Satag', ftString, 2);
  ADataSet.FieldDefs.Add('Samonat', ftString, 2);
  ADataSet.FieldDefs.Add('Sajahr', ftString, 4);
  ADataSet.FieldDefs.Add('Saort', ftString, 40);
  ADataSet.FieldDefs.Add('Satrauz', ftString, 120);
  ADataSet.FieldDefs.Add('Verbind', ftString, 30);
  ADataSet.FieldDefs.Add('Schtag', ftString, 2);
  ADataSet.FieldDefs.Add('Schmonat', ftString, 2);
  ADataSet.FieldDefs.Add('Schjahr', ftString, 4);
  ADataSet.FieldDefs.Add('Schort', ftString, 40);
  ADataSet.FieldDefs.Add('Hqu', ftString, 150);
  ADataSet.FieldDefs.Add('Saqu', ftString, 150);
  ADataSet.FieldDefs.Add('Schqu', ftString, 150);
  ADataSet.FieldDefs.Add('Indj', ftString, 4);
  ADataSet.FieldDefs.Add('Indm', ftString, 2);
end;

procedure TOSBEhenKopieTests.SetzeNachheiratsdaten(Sender: TDataSet);
begin
  Sender.FieldByName('Sajahr').AsString := '1888';
  Sender.FieldByName('Samonat').AsString := '09';
end;

procedure TOSBEhenKopieTests.KopiereOriginalOSBEhe(AQuelle,
  AZiel: TDataSet; AIndex, AOffset: Integer);
begin
  if Copy(AQuelle.FieldByName('ehen').AsString,
          (AIndex - 1) * 6 + 1, 5) > '00000' then
  begin
    AZiel.Append;
    AZiel.FieldByName('Nummer').AsInteger :=
      AQuelle.FieldByName('num').AsInteger + AOffset;
    AZiel.FieldByName('Epnum').AsInteger :=
      StrToInt(Copy(AQuelle.FieldByName('ehen').AsString,
        (AIndex - 1) * 6 + 1, 5)) + AOffset;
    AZiel.FieldByName('Htag').AsString :=
      AQuelle.FieldByName('htag' + IntToStr(AIndex)).AsString;
    AZiel.FieldByName('Hmonat').AsString :=
      AQuelle.FieldByName('hmonat' + IntToStr(AIndex)).AsString;
    AZiel.FieldByName('Hjahr').AsString :=
      AQuelle.FieldByName('hjahr' + IntToStr(AIndex)).AsString;
    AZiel.FieldByName('Hort').AsString :=
      AQuelle.FieldByName('hort' + IntToStr(AIndex)).AsString;
    AZiel.FieldByName('Hqu').AsString := '';
    AZiel.FieldByName('Trauz').AsString :=
      AQuelle.FieldByName('trauz' + IntToStr(AIndex)).AsString;
    AZiel.FieldByName('Verbind').AsString := 'Eheschliessung';
    if AZiel.FieldByName('Hjahr').AsString <> '' then
    begin
      AZiel.FieldByName('Indj').AsString := AZiel.FieldByName('Hjahr').AsString;
      AZiel.FieldByName('Indm').AsString := AZiel.FieldByName('Hmonat').AsString;
    end
    else
    begin
      AZiel.FieldByName('Indj').AsString := AZiel.FieldByName('Sajahr').AsString;
      AZiel.FieldByName('Indm').AsString := AZiel.FieldByName('Samonat').AsString;
    end;
    try
      AZiel.Post;
    except
    end;
  end;
end;

procedure TOSBEhenKopieTests.PruefeGleicheEhe(ABaseline,
  ANachher: TDataSet);
const
  Felder: array[0..8] of string = ('Nummer', 'Epnum', 'Htag', 'Hmonat',
    'Hjahr', 'Hort', 'Hqu', 'Trauz', 'Verbind');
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
    CheckEquals(ABaseline.FieldByName('Indj').AsString,
      ANachher.FieldByName('Indj').AsString, 'Indj');
    CheckEquals(ABaseline.FieldByName('Indm').AsString,
      ANachher.FieldByName('Indm').AsString, 'Indm');
    ABaseline.Next;
    ANachher.Next;
  end;
end;

procedure TOSBEhenKopieTests.TestVierSlotsUndIndexwerte;
var
  Quelle, Alt, Neu: TClientDataSet;
  i: Integer;
begin
  Quelle := TClientDataSet.Create(nil);
  Alt := TClientDataSet.Create(nil);
  Neu := TClientDataSet.Create(nil);
  try
    ErstelleQuelle(Quelle);
    ErstelleZiel(Alt);
    ErstelleZiel(Neu);
    Quelle.CreateDataSet;
    Alt.CreateDataSet;
    Neu.CreateDataSet;
    Alt.OnNewRecord := SetzeNachheiratsdaten;
    Neu.OnNewRecord := SetzeNachheiratsdaten;
    Quelle.Append;
    Quelle.FieldByName('num').AsInteger := 12;
    Quelle.FieldByName('ehen').AsString := '00002 00000 00007 00009';
    for i := 1 to 4 do
    begin
      Quelle.FieldByName('htag' + IntToStr(i)).AsString := IntToStr(i);
      Quelle.FieldByName('hmonat' + IntToStr(i)).AsString := '0' + IntToStr(i);
      if i <> 3 then
        Quelle.FieldByName('hjahr' + IntToStr(i)).AsString := '190' + IntToStr(i);
      Quelle.FieldByName('hort' + IntToStr(i)).AsString := 'Ort ' + IntToStr(i);
      Quelle.FieldByName('trauz' + IntToStr(i)).AsString := 'Zeuge ' + IntToStr(i);
    end;
    Quelle.Post;
    Quelle.First;
    for i := 1 to 4 do
    begin
      KopiereOriginalOSBEhe(Quelle, Alt, i, 100);
      KopiereOSBEhe(Quelle, Neu, i, 100);
    end;
    PruefeGleicheEhe(Alt, Neu);
    CheckEquals(3, Neu.RecordCount);
    Neu.First;
    CheckEquals(112, Neu.FieldByName('Nummer').AsInteger);
    CheckEquals(102, Neu.FieldByName('Epnum').AsInteger);
    CheckEquals('1901', Neu.FieldByName('Indj').AsString);
    Neu.Next;
    CheckEquals(107, Neu.FieldByName('Epnum').AsInteger);
    CheckEquals('1888', Neu.FieldByName('Indj').AsString);
    CheckEquals('09', Neu.FieldByName('Indm').AsString);
    Neu.Next;
    CheckEquals(109, Neu.FieldByName('Epnum').AsInteger);
    CheckEquals(1, Quelle.RecNo);
  finally
    Neu.Free;
    Alt.Free;
    Quelle.Free;
  end;
end;

procedure TOSBEhenKopieTests.TestLeereSlots;
var
  Quelle, Neu: TClientDataSet;
  Ehe: TOSBEheDatensatz;
begin
  Quelle := TClientDataSet.Create(nil);
  Neu := TClientDataSet.Create(nil);
  try
    ErstelleQuelle(Quelle);
    ErstelleZiel(Neu);
    Quelle.CreateDataSet;
    Neu.CreateDataSet;
    Quelle.Append;
    Quelle.FieldByName('num').AsInteger := 12;
    Quelle.FieldByName('ehen').AsString := '00000 00000 00000 00000';
    Quelle.Post;
    Quelle.First;
    Check(not LeseOSBEhe(Quelle, 2, Ehe));
    KopiereOSBEhe(Quelle, Neu, 2, 100);
    CheckEquals(0, Neu.RecordCount);
    CheckEquals(1, Quelle.RecNo);
  finally
    Neu.Free;
    Quelle.Free;
  end;
end;

procedure TOSBEhenKopieTests.TestUngueltigePartnernummer;
var
  Quelle, Alt, Neu: TClientDataSet;
begin
  Quelle := TClientDataSet.Create(nil);
  Alt := TClientDataSet.Create(nil);
  Neu := TClientDataSet.Create(nil);
  try
    ErstelleQuelle(Quelle);
    ErstelleZiel(Alt);
    ErstelleZiel(Neu);
    Quelle.CreateDataSet;
    Alt.CreateDataSet;
    Neu.CreateDataSet;
    Quelle.Append;
    Quelle.FieldByName('num').AsInteger := 12;
    Quelle.FieldByName('ehen').AsString := 'ABCD1';
    Quelle.Post;
    Quelle.First;
    try
      KopiereOriginalOSBEhe(Quelle, Alt, 1, 100);
      Fail('Originalzuordnung muss die ungueltige Nummer ablehnen');
    except
      on E: EConvertError do ;
    end;
    try
      KopiereOSBEhe(Quelle, Neu, 1, 100);
      Fail('Datensatzverarbeitung muss die ungueltige Nummer ablehnen');
    except
      on E: EConvertError do ;
    end;
    Check(Alt.State = dsInsert);
    CheckEquals(112, Alt.FieldByName('Nummer').AsInteger);
    Check(Neu.State = dsBrowse);
    CheckEquals(0, Neu.RecordCount);
  finally
    if Alt.State = dsInsert then Alt.Cancel;
    Alt.Free;
    Neu.Free;
    Quelle.Free;
  end;
end;

procedure TOSBEhenKopieTests.TestPostfehler;
var
  Quelle, Alt, Neu: TClientDataSet;
begin
  Quelle := TClientDataSet.Create(nil);
  Alt := TClientDataSet.Create(nil);
  Neu := TClientDataSet.Create(nil);
  try
    ErstelleQuelle(Quelle);
    ErstelleZiel(Alt);
    ErstelleZiel(Neu);
    Quelle.CreateDataSet;
    Alt.CreateDataSet;
    Neu.CreateDataSet;
    Quelle.Append;
    Quelle.FieldByName('num').AsInteger := 12;
    Quelle.FieldByName('ehen').AsString := '00002';
    Quelle.Post;
    Quelle.First;
    Alt.BeforePost := FehlerBeimPost;
    Neu.BeforePost := FehlerBeimPost;
    KopiereOriginalOSBEhe(Quelle, Alt, 1, 100);
    KopiereOSBEhe(Quelle, Neu, 1, 100);
    Check(Alt.State = dsInsert);
    Check(Neu.State = dsInsert);
    CheckEquals(Alt.FieldByName('Nummer').AsInteger,
      Neu.FieldByName('Nummer').AsInteger);
    CheckEquals(Alt.FieldByName('Epnum').AsInteger,
      Neu.FieldByName('Epnum').AsInteger);
    Alt.BeforePost := nil;
    Neu.BeforePost := nil;
    Alt.Cancel;
    Neu.Cancel;
  finally
    Neu.Free;
    Alt.Free;
    Quelle.Free;
  end;
end;

procedure TOSBEhenKopieTests.TestPhasenOhneDatenquelle;
var
  Quelle, Ziel: TClientDataSet;
  Ehe: TOSBEheDatensatz;
begin
  Quelle := TClientDataSet.Create(nil);
  Ziel := TClientDataSet.Create(nil);
  try
    ErstelleQuelle(Quelle);
    ErstelleZiel(Ziel);
    Quelle.CreateDataSet;
    Ziel.CreateDataSet;
    Quelle.Append;
    Quelle.FieldByName('num').AsInteger := 12;
    Quelle.FieldByName('ehen').AsString := '00002';
    Quelle.FieldByName('hjahr1').AsString := '1900';
    Quelle.Post;
    Quelle.First;
    Check(LeseOSBEhe(Quelle, 1, Ehe));
    Quelle.Close;
    VerarbeiteOSBEhe(Ehe, 100);
    SchreibeOSBEhe(Ziel, Ehe);
    CheckEquals(112, Ziel.FieldByName('Nummer').AsInteger);
    CheckEquals(102, Ziel.FieldByName('Epnum').AsInteger);
    CheckEquals('1900', Ziel.FieldByName('Indj').AsString);
  finally
    Ziel.Free;
    Quelle.Free;
  end;
end;

procedure TOSBEhenKopieTests.TestBdeDBFNachParadox;
var
  Quelle, Alt, Neu: TTable;
  TempPuffer: array[0..MAX_PATH] of Char;
  Verzeichnis: AnsiString;
  i: Integer;
begin
  Check(GetTempPath(Length(TempPuffer), TempPuffer) > 0);
  Verzeichnis := IncludeTrailingPathDelimiter(TempPuffer) +
    Format('osbmar_%d_%d', [GetCurrentProcessId, GetTickCount]);
  Check(CreateDir(Verzeichnis), 'Eindeutiges Testverzeichnis erstellen');
  Quelle := TTable.Create(nil);
  Alt := TTable.Create(nil);
  Neu := TTable.Create(nil);
  try
    Quelle.DatabaseName := Verzeichnis;
    Quelle.TableName := 'kibu.dbf';
    Quelle.TableType := ttDBase;
    ErstelleQuelle(Quelle);
    Alt.DatabaseName := Verzeichnis;
    Alt.TableName := 'oldmar.db';
    Alt.TableType := ttParadox;
    ErstelleZiel(Alt);
    Neu.DatabaseName := Verzeichnis;
    Neu.TableName := 'newmar.db';
    Neu.TableType := ttParadox;
    ErstelleZiel(Neu);
    Quelle.CreateTable;
    Alt.CreateTable;
    Neu.CreateTable;
    Quelle.Open;
    Alt.Open;
    Neu.Open;
    Quelle.Append;
    Quelle.FieldByName('num').AsInteger := 12;
    Quelle.FieldByName('ehen').AsString := '00002 00000 00007 00009';
    for i := 1 to 4 do
    begin
      Quelle.FieldByName('htag' + IntToStr(i)).AsString := IntToStr(i);
      Quelle.FieldByName('hmonat' + IntToStr(i)).AsString := '0' + IntToStr(i);
      Quelle.FieldByName('hjahr' + IntToStr(i)).AsString := '190' + IntToStr(i);
      Quelle.FieldByName('hort' + IntToStr(i)).AsString := 'Ort ' + IntToStr(i);
      Quelle.FieldByName('trauz' + IntToStr(i)).AsString := 'Zeuge ' + IntToStr(i);
    end;
    Quelle.Post;
    Quelle.First;
    for i := 1 to 4 do
    begin
      KopiereOriginalOSBEhe(Quelle, Alt, i, 100);
      KopiereOSBEhe(Quelle, Neu, i, 100);
    end;
    Alt.Close;
    Neu.Close;
    Quelle.Close;
    Alt.Open;
    Neu.Open;
    PruefeGleicheEhe(Alt, Neu);
    CheckEquals(3, Neu.RecordCount);
  finally
    Neu.Close;
    Alt.Close;
    Quelle.Close;
    if FileExists(IncludeTrailingPathDelimiter(Verzeichnis) + 'newmar.db') then
      Neu.DeleteTable;
    if FileExists(IncludeTrailingPathDelimiter(Verzeichnis) + 'oldmar.db') then
      Alt.DeleteTable;
    if FileExists(IncludeTrailingPathDelimiter(Verzeichnis) + 'kibu.dbf') then
      Quelle.DeleteTable;
    Neu.Free;
    Alt.Free;
    Quelle.Free;
    Check(RemoveDir(Verzeichnis), 'Testverzeichnis entfernen');
  end;
end;

procedure TOSBEhenKopieTests.FehlerBeimPost(Sender: TDataSet);
begin
  raise Exception.Create('Postfehler');
end;

initialization
  RegisterTest(TOSBEhenKopieTests.Suite);
end.
