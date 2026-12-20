unit TestGedcomEheKopie;

interface

implementation

uses
  Windows, SysUtils, DB, DBTables, TestFramework, AHNGedcomEheKopie;

const
  EheFelder: array[0..19] of string = (
    'Nummer', 'Epnum', 'Verbind', 'Htag', 'Hmonat', 'Hjahr', 'Hort',
    'Trauz', 'Hqu', 'Satag', 'Samonat', 'Sajahr', 'Saort', 'Satrauz',
    'Saqu', 'Schtag', 'Schmonat', 'Schjahr', 'Schort', 'Schqu');

type
  TGedcomEheKopieTests = class(TTestCase)
  private
    FAlt, FNeu: TTable;
    FVerzeichnis: string;
    procedure ErstelleTabelle(ATabelle: TTable; const AName: string);
    procedure FuegeEheHinzu(ATabelle: TTable; ANummer, APartner: Integer;
      const AHqu, ASaqu, ASchqu: string);
    procedure VergleicheTabellen;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestVollstaendigesReziprokesEhepaar;
    procedure TestFehlendeFelderUndQuellendubletten;
  end;

procedure ParseTestDatum(const AText: AnsiString;
  out ATag, AMonat, AJahr: AnsiString);
var
  Trenn1, Trenn2: Integer;
  Monat: AnsiString;
begin
  Trenn1 := Pos(' ', AText);
  Trenn2 := Pos(' ', Copy(AText, Trenn1 + 1, Length(AText)));
  if (Trenn1 = 0) or (Trenn2 = 0) then
    raise Exception.Create('Unerwartetes synthetisches Datum');
  Trenn2 := Trenn1 + Trenn2;
  ATag := Copy(AText, 1, Trenn1 - 1);
  Monat := Copy(AText, Trenn1 + 1, Trenn2 - Trenn1 - 1);
  if Monat = 'JAN' then AMonat := '01'
  else if Monat = 'FEB' then AMonat := '02'
  else if Monat = 'MAR' then AMonat := '03'
  else raise Exception.Create('Unerwarteter synthetischer Monat');
  AJahr := Copy(AText, Trenn2 + 1, Length(AText));
end;

function LoeseTestQuelle(const AReferenz: AnsiString): AnsiString;
begin
  if AReferenz = '@S1@' then Result := 'Kirchenbuch'
  else if AReferenz = '@S2@' then Result := 'Standesamt'
  else if AReferenz = '@S3@' then Result := 'Archiv'
  else Result := '';
end;

procedure SchreibeOriginalEhe(AZiel: TTable; ANummer, APartner: Integer;
  AVerheiratet: Integer; const ADatum1, AOrt1, AZeuge1, ADatum2, AOrt2,
  AZeuge2, AScheidungDatum, AScheidungOrt, AQuelle1, AQuelle2,
  AScheidungQuelle: AnsiString; AQuellen: Boolean);
var
  Tag, Monat, Jahr, Text: AnsiString;
  procedure SchreibeQuelle(const AFeld: string; const AReferenz: AnsiString);
  begin
    if Pos('2 SOUR @', AReferenz) > 0 then
    begin
      Text := LoeseTestQuelle(Trim(Copy(AReferenz, 8, Length(AReferenz))));
      if Pos(Text, AZiel.FieldByName(AFeld).AsString) = 0 then
      begin
        AZiel.Edit;
        if Length(Trim(AZiel.FieldByName(AFeld).AsString)) > 0 then
          AZiel.FieldByName(AFeld).AsString :=
            Trim(AZiel.FieldByName(AFeld).AsString + '; ' + Text)
        else
          AZiel.FieldByName(AFeld).AsString := Text;
      end;
    end;
  end;
begin
  if not AZiel.FindKey([ANummer]) then
  begin
    AZiel.Append;
    AZiel.FieldByName('Nummer').AsInteger := ANummer;
    AZiel.FieldByName('Epnum').AsInteger := APartner;
  end;
  AZiel.Edit;
  if AVerheiratet = 1 then
    AZiel.FieldByName('Verbind').AsString := 'Eheschliessung'
  else if AVerheiratet = 0 then
    AZiel.FieldByName('Verbind').AsString := 'andere Beziehung';

  if Length(Trim(ADatum1)) > 0 then
  begin
    if Pos(',', ADatum1) > 0 then
      ParseTestDatum(Copy(ADatum1, 8, Pos(',', ADatum1) - 8),
        Tag, Monat, Jahr)
    else
      ParseTestDatum(Copy(ADatum1, 8, Length(TrimRight(ADatum1))),
        Tag, Monat, Jahr);
    AZiel.FieldByName('Htag').AsString := Tag;
    AZiel.FieldByName('Hmonat').AsString := Monat;
    AZiel.FieldByName('Hjahr').AsString := Jahr;
  end;
  if Length(Trim(ADatum2)) > 0 then
  begin
    if Pos(',', ADatum2) > 0 then
      ParseTestDatum(Copy(ADatum2, 8, Pos(',', ADatum2) - 8),
        Tag, Monat, Jahr)
    else
      ParseTestDatum(Copy(ADatum2, 8, Length(TrimRight(ADatum2))),
        Tag, Monat, Jahr);
    AZiel.FieldByName('Satag').AsString := Tag;
    AZiel.FieldByName('Samonat').AsString := Monat;
    AZiel.FieldByName('Sajahr').AsString := Jahr;
  end;
  if Length(Trim(AScheidungDatum)) > 0 then
  begin
    if Pos(',', AScheidungDatum) > 0 then
      ParseTestDatum(Copy(AScheidungDatum, 8,
        Pos(',', AScheidungDatum) - 8), Tag, Monat, Jahr)
    else
      ParseTestDatum(Copy(AScheidungDatum, 8,
        Length(TrimRight(AScheidungDatum))), Tag, Monat, Jahr);
    AZiel.FieldByName('Schtag').AsString := Tag;
    AZiel.FieldByName('Schmonat').AsString := Monat;
    AZiel.FieldByName('Schjahr').AsString := Jahr;
  end;

  if Length(Trim(AOrt1)) > 0 then
    if Pos(',', AOrt1) > 0 then
      AZiel.FieldByName('Hort').AsString :=
        Copy(AOrt1, 8, Pos(',', AOrt1) - 8)
    else
      AZiel.FieldByName('Hort').AsString := Copy(AOrt1, 8, Length(AOrt1));
  if Length(Trim(AOrt2)) > 0 then
    if Pos(',', AOrt2) > 0 then
      AZiel.FieldByName('Saort').AsString :=
        Copy(AOrt2, 8, Pos(',', AOrt2) - 8)
    else
      AZiel.FieldByName('Saort').AsString := Copy(AOrt2, 8, Length(AOrt2));
  if Length(Trim(AScheidungOrt)) > 0 then
    if Pos(',', AScheidungOrt) > 0 then
      AZiel.FieldByName('Schort').AsString :=
        Copy(AScheidungOrt, 8, Pos(',', AScheidungOrt) - 8)
    else
      AZiel.FieldByName('Schort').AsString :=
        Copy(AScheidungOrt, 8, Length(AScheidungOrt));
  if Length(Trim(AZeuge1)) > 0 then
    AZiel.FieldByName('Trauz').AsString :=
      Copy(AZeuge1, 9, Length(AZeuge1));
  if Length(Trim(AZeuge2)) > 0 then
    AZiel.FieldByName('Satrauz').AsString :=
      Copy(AZeuge2, 9, Length(AZeuge2));

  if AQuellen then
  begin
    SchreibeQuelle('Hqu', AQuelle1);
    SchreibeQuelle('Saqu', AQuelle2);
    SchreibeQuelle('Schqu', AScheidungQuelle);
  end;
  AZiel.Post;
end;

procedure SchreibeOriginalPaar(AZiel: TTable; AEhemann, AEhefrau,
  AVerheiratet: Integer; const ADatum1, AOrt1, AZeuge1, ADatum2, AOrt2,
  AZeuge2, AScheidungDatum, AScheidungOrt, AQuelle1, AQuelle2,
  AScheidungQuelle: AnsiString);
begin
  SchreibeOriginalEhe(AZiel, AEhemann, AEhefrau, AVerheiratet, ADatum1,
    AOrt1, AZeuge1, ADatum2, AOrt2, AZeuge2, AScheidungDatum,
    AScheidungOrt, AQuelle1, AQuelle2, AScheidungQuelle, True);
  SchreibeOriginalEhe(AZiel, AEhefrau, AEhemann, AVerheiratet, ADatum1,
    AOrt1, AZeuge1, ADatum2, AOrt2, AZeuge2, AScheidungDatum,
    AScheidungOrt, AQuelle1, AQuelle2, AScheidungQuelle, False);
end;

procedure TGedcomEheKopieTests.ErstelleTabelle(ATabelle: TTable;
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
  ATabelle.FieldDefs.Add('Trauz', ftString, 55);
  ATabelle.FieldDefs.Add('Hqu', ftString, 60);
  ATabelle.FieldDefs.Add('Satag', ftString, 2);
  ATabelle.FieldDefs.Add('Samonat', ftString, 2);
  ATabelle.FieldDefs.Add('Sajahr', ftString, 4);
  ATabelle.FieldDefs.Add('Saort', ftString, 40);
  ATabelle.FieldDefs.Add('Satrauz', ftString, 55);
  ATabelle.FieldDefs.Add('Saqu', ftString, 60);
  ATabelle.FieldDefs.Add('Schtag', ftString, 2);
  ATabelle.FieldDefs.Add('Schmonat', ftString, 2);
  ATabelle.FieldDefs.Add('Schjahr', ftString, 4);
  ATabelle.FieldDefs.Add('Schort', ftString, 40);
  ATabelle.FieldDefs.Add('Schqu', ftString, 60);
  ATabelle.IndexDefs.Add('Nummer', 'Nummer', [ixPrimary]);
  ATabelle.CreateTable;
  ATabelle.Open;
end;

procedure TGedcomEheKopieTests.FuegeEheHinzu(ATabelle: TTable;
  ANummer, APartner: Integer; const AHqu, ASaqu, ASchqu: string);
begin
  ATabelle.Append;
  ATabelle.FieldByName('Nummer').AsInteger := ANummer;
  ATabelle.FieldByName('Epnum').AsInteger := APartner;
  ATabelle.FieldByName('Htag').AsString := '11';
  ATabelle.FieldByName('Hort').AsString := 'Vorhanden';
  ATabelle.FieldByName('Hqu').AsString := AHqu;
  ATabelle.FieldByName('Saqu').AsString := ASaqu;
  ATabelle.FieldByName('Schqu').AsString := ASchqu;
  ATabelle.Post;
end;

procedure TGedcomEheKopieTests.VergleicheTabellen;
var
  i: Integer;
begin
  CheckEquals(FAlt.RecordCount, FNeu.RecordCount);
  FAlt.First;
  FNeu.First;
  while not FAlt.Eof do
  begin
    for i := Low(EheFelder) to High(EheFelder) do
      CheckEquals(FAlt.FieldByName(EheFelder[i]).AsString,
        FNeu.FieldByName(EheFelder[i]).AsString, EheFelder[i]);
    FAlt.Next;
    FNeu.Next;
  end;
end;

procedure TGedcomEheKopieTests.SetUp;
var
  TempPfad: array[0..MAX_PATH] of Char;
begin
  inherited SetUp;
  Check(GetTempPath(Length(TempPfad), TempPfad) > 0);
  FVerzeichnis := IncludeTrailingPathDelimiter(TempPfad) +
    Format('gdehe_%d_%d', [GetCurrentProcessId, GetTickCount]);
  Check(CreateDir(FVerzeichnis), 'Synthetisches Testverzeichnis erstellen');
  FAlt := TTable.Create(nil);
  FNeu := TTable.Create(nil);
  ErstelleTabelle(FAlt, 'alt.db');
  ErstelleTabelle(FNeu, 'neu.db');
end;

procedure TGedcomEheKopieTests.TearDown;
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

procedure TGedcomEheKopieTests.TestVollstaendigesReziprokesEhepaar;
var
  Ehe: TAhnenGedcomEhe;
begin
  SchreibeOriginalPaar(FAlt, 101, 202, 1, '1 MARR 03 JAN 1900, x',
    '2 PLAC Koeln, Germany', '2 WITN: Anna', '1 MARR 14 FEB 1910',
    '2 PLAC Bonn', '2 WITN: Bernd', '1 DIV 05 MAR 1920',
    '2 PLAC Berlin, Germany', '2 SOUR @S1@', '2 SOUR @S2@',
    '2 SOUR @S3@');

  Ehe.Ehemann := 101;
  Ehe.Ehefrau := 202;
  Ehe.RelN := 2;
  Ehe.Verheiratet := 1;
  Ehe.Datum1 := '1 MARR 03 JAN 1900, x';
  Ehe.Ort1 := '2 PLAC Koeln, Germany';
  Ehe.Zeuge1 := '2 WITN: Anna';
  Ehe.Datum2 := '1 MARR 14 FEB 1910';
  Ehe.Ort2 := '2 PLAC Bonn';
  Ehe.Zeuge2 := '2 WITN: Bernd';
  Ehe.ScheidungDatum := '1 DIV 05 MAR 1920';
  Ehe.ScheidungOrt := '2 PLAC Berlin, Germany';
  Ehe.Quelle1 := '2 SOUR @S1@';
  Ehe.Quelle2 := '2 SOUR @S2@';
  Ehe.ScheidungQuelle := '2 SOUR @S3@';
  VerarbeiteAhnenGedcomEhe(Ehe, ParseTestDatum);
  SchreibeAhnenGedcomEhepaar(FNeu, Ehe, LoeseTestQuelle);
  VergleicheTabellen;

  Check(FNeu.FindKey([101]));
  CheckEquals('Eheschliessung', FNeu.FieldByName('Verbind').AsString);
  CheckEquals('03', FNeu.FieldByName('Htag').AsString);
  CheckEquals('01', FNeu.FieldByName('Hmonat').AsString);
  CheckEquals('1900', FNeu.FieldByName('Hjahr').AsString);
  CheckEquals('Koeln', FNeu.FieldByName('Hort').AsString);
  CheckEquals('Anna', FNeu.FieldByName('Trauz').AsString);
  CheckEquals('Kirchenbuch', FNeu.FieldByName('Hqu').AsString);
  CheckEquals('Standesamt', FNeu.FieldByName('Saqu').AsString);
  CheckEquals('Archiv', FNeu.FieldByName('Schqu').AsString);
  Check(FNeu.FindKey([202]));
  CheckEquals('', FNeu.FieldByName('Hqu').AsString,
    'Quellen werden nur in den ersten reziproken Satz geschrieben');
end;

procedure TGedcomEheKopieTests.TestFehlendeFelderUndQuellendubletten;
var
  Ehe: TAhnenGedcomEhe;
begin
  FuegeEheHinzu(FAlt, 101, 202, 'Kirchenbuch', '', '');
  FuegeEheHinzu(FAlt, 202, 101, 'Nur Partner', '', '');
  FuegeEheHinzu(FNeu, 101, 202, 'Kirchenbuch', '', '');
  FuegeEheHinzu(FNeu, 202, 101, 'Nur Partner', '', '');
  SchreibeOriginalPaar(FAlt, 101, 202, 1, '', '', '', '', '', '', '',
    '', '2 SOUR @S1@', '2 SOUR @S2@', '2 SOUR @S3@');

  Ehe.Ehemann := 101;
  Ehe.Ehefrau := 202;
  Ehe.RelN := 1;
  Ehe.Verheiratet := 1;
  Ehe.Datum1 := '';
  Ehe.Ort1 := '';
  Ehe.Zeuge1 := '';
  Ehe.Datum2 := '';
  Ehe.Ort2 := '';
  Ehe.Zeuge2 := '';
  Ehe.ScheidungDatum := '';
  Ehe.ScheidungOrt := '';
  Ehe.Quelle1 := '2 SOUR @S1@';
  Ehe.Quelle2 := '2 SOUR @S2@';
  Ehe.ScheidungQuelle := '2 SOUR @S3@';
  VerarbeiteAhnenGedcomEhe(Ehe, ParseTestDatum);
  SchreibeAhnenGedcomEhepaar(FNeu, Ehe, LoeseTestQuelle);
  VergleicheTabellen;

  Check(FNeu.FindKey([101]));
  CheckEquals('11', FNeu.FieldByName('Htag').AsString);
  CheckEquals('Vorhanden', FNeu.FieldByName('Hort').AsString);
  CheckEquals('Kirchenbuch', FNeu.FieldByName('Hqu').AsString);
  CheckEquals('Standesamt', FNeu.FieldByName('Saqu').AsString);
  CheckEquals('Archiv', FNeu.FieldByName('Schqu').AsString);
  Check(FNeu.FindKey([202]));
  CheckEquals('Nur Partner', FNeu.FieldByName('Hqu').AsString);
end;

initialization
  RegisterTest(TGedcomEheKopieTests.Suite);

end.
