unit TestGedcomPhase3EheKopie;

interface

implementation

uses
  Windows, SysUtils, DB, DBTables, TestFramework,
  AHNGedcomPhase3EheKopie;

const
  EheFelder: array[0..21] of string = (
    'Nummer', 'Epnum', 'Verbind', 'Htag', 'Hmonat', 'Hjahr', 'Hort',
    'Hqu', 'Satag', 'Samonat', 'Sajahr', 'Saort', 'Saqu', 'Satrauz',
    'Schtag', 'Schmonat', 'Schjahr', 'Schort', 'Schqu', 'Trauz',
    'Indj', 'Indm');

type
  TGedcomPhase3EheKopieTests = class(TTestCase)
  private
    FAltEhen, FNeuEhen, FAltPersonen, FNeuPersonen: TTable;
    FVerzeichnis: string;
    procedure ErstelleEhetabelle(ATabelle: TTable; const AName: string);
    procedure ErstellePersonentabelle(ATabelle: TTable; const AName: string);
    procedure FuegePersonHinzu(ATabelle: TTable; ANummer: Integer;
      const AKommentar: string);
    procedure SchreibeOriginalEhe(ANummer, APartner: Integer;
      const AFamilie: TAhnenGedcomPhase3Familie);
    procedure SchreibeOriginalPaar(const AFamilie: TAhnenGedcomPhase3Familie);
    procedure VergleicheErgebnis;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestVollstaendigesReziprokesPaarUndIndexfallback;
    procedure TestUnvollstaendigeFamilieSchreibtNichts;
  end;

procedure SchreibeOriginalPersonenkommentar(Personen: TTable;
  ANummer: Integer; const AKommentar: AnsiString);
begin
  Personen.FindKey([ANummer]);
  Personen.Edit;
  if Trim(AKommentar) <> '' then
    Personen.FieldByName('Kommentar').AsString :=
      Personen.FieldByName('Kommentar').AsString + AKommentar + #13#10;
  try
    Personen.Post;
  except
  end;
  Personen.Edit;
end;

procedure SchreibeOriginalEheDatensatz(AEhen, Personen: TTable;
  ANummer, APartner: Integer; const AFamilie: TAhnenGedcomPhase3Familie);
begin
  AEhen.Append;
  AEhen.FieldByName('Nummer').AsInteger := ANummer;
  if APartner > 0 then
    AEhen.FieldByName('Epnum').AsInteger := APartner
  else
    AEhen.FieldByName('Epnum').AsInteger := 0;
  if APartner > 0 then
  begin
    AEhen.Edit;
    AEhen.FieldByName('Verbind').AsString := AFamilie.Verbindung;
    AEhen.FieldByName('Htag').AsString := AFamilie.ReliTag;
    AEhen.FieldByName('Hmonat').AsString := AFamilie.ReliMonat;
    AEhen.FieldByName('Hjahr').AsString := AFamilie.ReliJahr;
    AEhen.FieldByName('Hort').AsString := AFamilie.ReliOrt;
    AEhen.FieldByName('Hqu').AsString := AFamilie.ReliQuelle;
    AEhen.FieldByName('Satag').AsString := AFamilie.ZivilTag;
    AEhen.FieldByName('Samonat').AsString := AFamilie.ZivilMonat;
    AEhen.FieldByName('Sajahr').AsString := AFamilie.ZivilJahr;
    AEhen.FieldByName('Saort').AsString := AFamilie.ZivilOrt;
    AEhen.FieldByName('Saqu').AsString := AFamilie.ZivilQuelle;
    AEhen.FieldByName('Satrauz').AsString := AFamilie.ZivilZeugen;
    AEhen.FieldByName('Schtag').AsString := AFamilie.ScheidungTag;
    AEhen.FieldByName('Schmonat').AsString := AFamilie.ScheidungMonat;
    AEhen.FieldByName('Schjahr').AsString := AFamilie.ScheidungJahr;
    AEhen.FieldByName('Schort').AsString := AFamilie.ScheidungOrt;
    AEhen.FieldByName('Schqu').AsString := AFamilie.ScheidungQuelle;
    AEhen.FieldByName('Trauz').AsString := AFamilie.Trauzeugen;
    SchreibeOriginalPersonenkommentar(Personen, ANummer, AFamilie.Kommentar);
    if AEhen.FieldByName('Hjahr').AsString <> '' then
    begin
      AEhen.FieldByName('Indj').AsString := AEhen.FieldByName('Hjahr').AsString;
      AEhen.FieldByName('Indm').AsString := AEhen.FieldByName('Hmonat').AsString;
    end
    else
    begin
      AEhen.FieldByName('Indj').AsString := AEhen.FieldByName('Sajahr').AsString;
      AEhen.FieldByName('Indm').AsString := AEhen.FieldByName('Samonat').AsString;
    end;
  end;
  AEhen.Post;
end;

procedure TGedcomPhase3EheKopieTests.ErstelleEhetabelle(ATabelle: TTable;
  const AName: string);
begin
  ATabelle.DatabaseName := FVerzeichnis;
  ATabelle.TableName := AName;
  ATabelle.TableType := ttParadox;
  ATabelle.FieldDefs.Add('Nummer', ftInteger);
  ATabelle.FieldDefs.Add('Epnum', ftInteger);
  ATabelle.FieldDefs.Add('Verbind', ftString, 30);
  ATabelle.FieldDefs.Add('Htag', ftString, 2);
  ATabelle.FieldDefs.Add('Hmonat', ftString, 2);
  ATabelle.FieldDefs.Add('Hjahr', ftString, 4);
  ATabelle.FieldDefs.Add('Hort', ftString, 40);
  ATabelle.FieldDefs.Add('Hqu', ftString, 60);
  ATabelle.FieldDefs.Add('Satag', ftString, 2);
  ATabelle.FieldDefs.Add('Samonat', ftString, 2);
  ATabelle.FieldDefs.Add('Sajahr', ftString, 4);
  ATabelle.FieldDefs.Add('Saort', ftString, 40);
  ATabelle.FieldDefs.Add('Saqu', ftString, 60);
  ATabelle.FieldDefs.Add('Satrauz', ftString, 55);
  ATabelle.FieldDefs.Add('Schtag', ftString, 2);
  ATabelle.FieldDefs.Add('Schmonat', ftString, 2);
  ATabelle.FieldDefs.Add('Schjahr', ftString, 4);
  ATabelle.FieldDefs.Add('Schort', ftString, 40);
  ATabelle.FieldDefs.Add('Schqu', ftString, 60);
  ATabelle.FieldDefs.Add('Trauz', ftString, 55);
  ATabelle.FieldDefs.Add('Indj', ftString, 4);
  ATabelle.FieldDefs.Add('Indm', ftString, 2);
  ATabelle.IndexDefs.Add('Nummer', 'Nummer', [ixPrimary]);
  ATabelle.CreateTable;
  ATabelle.Open;
end;

procedure TGedcomPhase3EheKopieTests.ErstellePersonentabelle(
  ATabelle: TTable; const AName: string);
begin
  ATabelle.DatabaseName := FVerzeichnis;
  ATabelle.TableName := AName;
  ATabelle.TableType := ttParadox;
  ATabelle.FieldDefs.Add('Nummer', ftInteger);
  ATabelle.FieldDefs.Add('Kommentar', ftMemo);
  ATabelle.IndexDefs.Add('Nummer', 'Nummer', [ixPrimary]);
  ATabelle.CreateTable;
  ATabelle.Open;
end;

procedure TGedcomPhase3EheKopieTests.FuegePersonHinzu(ATabelle: TTable;
  ANummer: Integer; const AKommentar: string);
begin
  ATabelle.Append;
  ATabelle.FieldByName('Nummer').AsInteger := ANummer;
  ATabelle.FieldByName('Kommentar').AsString := AKommentar;
  ATabelle.Post;
end;

procedure TGedcomPhase3EheKopieTests.SchreibeOriginalEhe(ANummer,
  APartner: Integer; const AFamilie: TAhnenGedcomPhase3Familie);
begin
  SchreibeOriginalEheDatensatz(FAltEhen, FAltPersonen, ANummer, APartner,
    AFamilie);
end;

procedure TGedcomPhase3EheKopieTests.SchreibeOriginalPaar(
  const AFamilie: TAhnenGedcomPhase3Familie);
begin
  if (AFamilie.Ehemann <= 0) or (AFamilie.Ehefrau <= 0) then Exit;
  SchreibeOriginalEhe(AFamilie.Ehefrau, AFamilie.Ehemann, AFamilie);
  SchreibeOriginalEhe(AFamilie.Ehemann, AFamilie.Ehefrau, AFamilie);
end;

procedure TGedcomPhase3EheKopieTests.VergleicheErgebnis;
var
  i: Integer;
begin
  CheckEquals(FAltEhen.RecordCount, FNeuEhen.RecordCount);
  FAltEhen.First;
  FNeuEhen.First;
  while not FAltEhen.Eof do
  begin
    for i := Low(EheFelder) to High(EheFelder) do
      CheckEquals(FAltEhen.FieldByName(EheFelder[i]).AsString,
        FNeuEhen.FieldByName(EheFelder[i]).AsString, EheFelder[i]);
    FAltEhen.Next;
    FNeuEhen.Next;
  end;

  FAltPersonen.First;
  FNeuPersonen.First;
  while not FAltPersonen.Eof do
  begin
    CheckEquals(FAltPersonen.FieldByName('Nummer').AsInteger,
      FNeuPersonen.FieldByName('Nummer').AsInteger);
    CheckEquals(FAltPersonen.FieldByName('Kommentar').AsString,
      FNeuPersonen.FieldByName('Kommentar').AsString);
    FAltPersonen.Next;
    FNeuPersonen.Next;
  end;
end;

procedure TGedcomPhase3EheKopieTests.SetUp;
var
  TempPfad: array[0..MAX_PATH] of Char;
begin
  inherited SetUp;
  Check(GetTempPath(Length(TempPfad), TempPfad) > 0);
  FVerzeichnis := IncludeTrailingPathDelimiter(TempPfad) +
    Format('gdp3_%d_%d', [GetCurrentProcessId, GetTickCount]);
  Check(CreateDir(FVerzeichnis), 'Synthetisches Testverzeichnis erstellen');
  FAltEhen := TTable.Create(nil);
  FNeuEhen := TTable.Create(nil);
  FAltPersonen := TTable.Create(nil);
  FNeuPersonen := TTable.Create(nil);
  ErstelleEhetabelle(FAltEhen, 'alte.db');
  ErstelleEhetabelle(FNeuEhen, 'neue.db');
  ErstellePersonentabelle(FAltPersonen, 'altp.db');
  ErstellePersonentabelle(FNeuPersonen, 'neup.db');
  FuegePersonHinzu(FAltPersonen, 101, 'Ehefrau vorher');
  FuegePersonHinzu(FAltPersonen, 202, 'Ehemann vorher');
  FuegePersonHinzu(FNeuPersonen, 101, 'Ehefrau vorher');
  FuegePersonHinzu(FNeuPersonen, 202, 'Ehemann vorher');
end;

procedure TGedcomPhase3EheKopieTests.TearDown;
begin
  if FAltEhen.Active then FAltEhen.Close;
  if FNeuEhen.Active then FNeuEhen.Close;
  if FAltPersonen.Active then FAltPersonen.Close;
  if FNeuPersonen.Active then FNeuPersonen.Close;
  if FAltEhen.Exists then FAltEhen.DeleteTable;
  if FNeuEhen.Exists then FNeuEhen.DeleteTable;
  if FAltPersonen.Exists then FAltPersonen.DeleteTable;
  if FNeuPersonen.Exists then FNeuPersonen.DeleteTable;
  FreeAndNil(FAltEhen);
  FreeAndNil(FNeuEhen);
  FreeAndNil(FAltPersonen);
  FreeAndNil(FNeuPersonen);
  RemoveDir(FVerzeichnis);
  inherited TearDown;
end;

procedure TGedcomPhase3EheKopieTests.TestVollstaendigesReziprokesPaarUndIndexfallback;
var
  Familie: TAhnenGedcomPhase3Familie;
begin
  Familie.Ehemann := 202;
  Familie.Ehefrau := 101;
  Familie.Verbindung := 'Eheschliessung';
  Familie.ReliTag := '';
  Familie.ReliMonat := '';
  Familie.ReliJahr := '';
  Familie.ReliOrt := 'Koeln';
  Familie.ReliQuelle := 'Kirchenbuch';
  Familie.ZivilTag := '12';
  Familie.ZivilMonat := '04';
  Familie.ZivilJahr := '1901';
  Familie.ZivilOrt := 'Bonn';
  Familie.ZivilQuelle := 'Standesamt';
  Familie.ZivilZeugen := 'Zeuge zivil';
  Familie.ScheidungTag := '03';
  Familie.ScheidungMonat := '05';
  Familie.ScheidungJahr := '1920';
  Familie.ScheidungOrt := 'Berlin';
  Familie.ScheidungQuelle := 'Archiv';
  Familie.Trauzeugen := 'Zeugen kirchlich';
  Familie.Kommentar := 'Familienhinweis';

  SchreibeOriginalPaar(Familie);
  SchreibeAhnenGedcomPhase3Ehepaar(FNeuEhen, FNeuPersonen, Familie);
  VergleicheErgebnis;

  CheckEquals(2, FNeuEhen.RecordCount);
  Check(FNeuEhen.FindKey([101]));
  CheckEquals(202, FNeuEhen.FieldByName('Epnum').AsInteger);
  CheckEquals('1901', FNeuEhen.FieldByName('Indj').AsString);
  CheckEquals('04', FNeuEhen.FieldByName('Indm').AsString);
  Check(FNeuEhen.FindKey([202]));
  CheckEquals(101, FNeuEhen.FieldByName('Epnum').AsInteger);
end;

procedure TGedcomPhase3EheKopieTests.TestUnvollstaendigeFamilieSchreibtNichts;
var
  Familie: TAhnenGedcomPhase3Familie;
begin
  Familie.Ehemann := 202;
  Familie.Ehefrau := 0;
  SchreibeOriginalPaar(Familie);
  SchreibeAhnenGedcomPhase3Ehepaar(FNeuEhen, FNeuPersonen, Familie);
  CheckEquals(0, FAltEhen.RecordCount);
  CheckEquals(0, FNeuEhen.RecordCount);
  VergleicheErgebnis;
end;

initialization
  RegisterTest(TGedcomPhase3EheKopieTests.Suite);

end.
