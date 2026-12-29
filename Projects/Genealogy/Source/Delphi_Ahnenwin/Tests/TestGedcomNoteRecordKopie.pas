unit TestGedcomNoteRecordKopie;

interface

implementation

uses
  SysUtils, DB, DBClient, TestFramework, AHNGedcomNoteRecordKopie;

type
  TGedcomNoteRecordKopieTests = class(TTestCase)
  private
    FAlt, FNeu: TClientDataSet;
    FNeuPostCount: Integer;
    procedure ZaehleNeuesPost(ADataSet: TDataSet);
    procedure ErstelleTabelle(ATabelle: TClientDataSet);
    procedure FuegeNotizHinzu(ATabelle: TClientDataSet; ANummer: Integer;
      const AAlteKennung, AInhalt: AnsiString);
    procedure SchreibeOriginalnotiz(const AKennung: AnsiString;
      ANummer: Integer; const AAlteKennung: AnsiString);
    procedure SchreibeOriginalfortsetzung(const AZeile: AnsiString);
    procedure VergleicheTabellen;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestNeueNotizOhneFortsetzung;
    procedure TestNeueNotizMitFortsetzungen;
    procedure TestVorhandeneNotizMitFortsetzung;
    procedure TestVorhandeneNotizOhneFortsetzungNichtPosten;
  end;

procedure TGedcomNoteRecordKopieTests.ZaehleNeuesPost(ADataSet: TDataSet);
begin
  Inc(FNeuPostCount);
end;

procedure TGedcomNoteRecordKopieTests.ErstelleTabelle(
  ATabelle: TClientDataSet);
begin
  ATabelle.FieldDefs.Add('nr', ftInteger);
  ATabelle.FieldDefs.Add('inh', ftString, 255);
  ATabelle.FieldDefs.Add('alt', ftString, 30);
  ATabelle.IndexDefs.Add('ih', 'inh', []);
  ATabelle.CreateDataSet;
  ATabelle.IndexName := 'ih';
end;

procedure TGedcomNoteRecordKopieTests.FuegeNotizHinzu(
  ATabelle: TClientDataSet; ANummer: Integer; const AAlteKennung,
  AInhalt: AnsiString);
begin
  ATabelle.Append;
  ATabelle.FieldByName('nr').AsInteger := ANummer;
  ATabelle.FieldByName('inh').AsString := AInhalt;
  ATabelle.FieldByName('alt').AsString := AAlteKennung;
  ATabelle.Post;
end;

procedure TGedcomNoteRecordKopieTests.SchreibeOriginalnotiz(
  const AKennung: AnsiString; ANummer: Integer;
  const AAlteKennung: AnsiString);
begin
  if not FAlt.FindKey([AKennung]) then
  begin
    FAlt.Append;
    FAlt.FieldByName('nr').AsInteger := ANummer;
    FAlt.FieldByName('inh').AsString := AKennung;
    FAlt.FieldByName('alt').AsString := AAlteKennung;
    FAlt.Post;
  end;
end;

procedure TGedcomNoteRecordKopieTests.SchreibeOriginalfortsetzung(
  const AZeile: AnsiString);
begin
  FAlt.Edit;
  FAlt.FieldByName('inh').AsString :=
    FAlt.FieldByName('inh').AsString + #13#10 +
    Copy(AZeile, 8, Length(AZeile));
  FAlt.Post;
end;

procedure TGedcomNoteRecordKopieTests.VergleicheTabellen;
const
  Felder: array[0..2] of string = ('nr', 'inh', 'alt');
var
  i: Integer;
begin
  CheckEquals(FAlt.RecordCount, FNeu.RecordCount);
  FAlt.First;
  FNeu.First;
  while not FAlt.Eof do
  begin
    for i := Low(Felder) to High(Felder) do
      CheckEquals(FAlt.FieldByName(Felder[i]).AsString,
        FNeu.FieldByName(Felder[i]).AsString, Felder[i]);
    FAlt.Next;
    FNeu.Next;
  end;
end;

procedure TGedcomNoteRecordKopieTests.SetUp;
begin
  inherited SetUp;
  FAlt := TClientDataSet.Create(nil);
  FNeu := TClientDataSet.Create(nil);
  ErstelleTabelle(FAlt);
  ErstelleTabelle(FNeu);
  FNeuPostCount := 0;
  FNeu.BeforePost := ZaehleNeuesPost;
end;

procedure TGedcomNoteRecordKopieTests.TearDown;
begin
  FreeAndNil(FAlt);
  FreeAndNil(FNeu);
  inherited TearDown;
end;

procedure TGedcomNoteRecordKopieTests.TestNeueNotizOhneFortsetzung;
var
  Datensatz: TAhnenGedcomNotizDatensatz;
begin
  SchreibeOriginalnotiz('@N1@', 42, 'INDI-7');
  BeginneAhnenGedcomNotiz(FNeu, '@N1@', 42, 'INDI-7', Datensatz);
  SchreibeAhnenGedcomNotiz(FNeu, Datensatz);
  VergleicheTabellen;
  CheckEquals(1, FNeuPostCount);
  CheckEquals('@N1@', FNeu.FieldByName('inh').AsString);
end;

procedure TGedcomNoteRecordKopieTests.TestNeueNotizMitFortsetzungen;
const
  Zeilen: array[0..1] of AnsiString =
    ('1 CONT Erste Zeile', '1 CONT Zweite Zeile');
var
  i: Integer;
  Datensatz: TAhnenGedcomNotizDatensatz;
begin
  SchreibeOriginalnotiz('@N2@', 43, 'INDI-8');
  BeginneAhnenGedcomNotiz(FNeu, '@N2@', 43, 'INDI-8', Datensatz);
  for i := Low(Zeilen) to High(Zeilen) do
  begin
    SchreibeOriginalfortsetzung(Zeilen[i]);
    LeseAhnenGedcomNotizfortsetzung(Datensatz, Zeilen[i]);
  end;
  SchreibeAhnenGedcomNotiz(FNeu, Datensatz);
  VergleicheTabellen;
  CheckEquals(1, FNeuPostCount);
  CheckEquals('@N2@'#13#10'Erste Zeile'#13#10'Zweite Zeile',
    FNeu.FieldByName('inh').AsString);
end;

procedure TGedcomNoteRecordKopieTests.TestVorhandeneNotizMitFortsetzung;
const
  Zeilen: array[0..1] of AnsiString =
    ('1 CONT Nachtrag', '1 CONT Zweiter Nachtrag');
var
  i: Integer;
  Datensatz: TAhnenGedcomNotizDatensatz;
begin
  FuegeNotizHinzu(FAlt, 44, 'INDI-9', '@N3@');
  FuegeNotizHinzu(FNeu, 44, 'INDI-9', '@N3@');
  FNeuPostCount := 0;
  SchreibeOriginalnotiz('@N3@', 99, 'IGNORIERT');
  BeginneAhnenGedcomNotiz(FNeu, '@N3@', 99, 'IGNORIERT', Datensatz);
  for i := Low(Zeilen) to High(Zeilen) do
  begin
    SchreibeOriginalfortsetzung(Zeilen[i]);
    LeseAhnenGedcomNotizfortsetzung(Datensatz, Zeilen[i]);
  end;
  SchreibeAhnenGedcomNotiz(FNeu, Datensatz);
  VergleicheTabellen;
  CheckEquals(1, FNeuPostCount);
  CheckEquals('@N3@'#13#10'Nachtrag'#13#10'Zweiter Nachtrag',
    FNeu.FieldByName('inh').AsString);
  CheckEquals(44, FNeu.FieldByName('nr').AsInteger);
  CheckEquals('INDI-9', FNeu.FieldByName('alt').AsString);
end;

procedure TGedcomNoteRecordKopieTests.
  TestVorhandeneNotizOhneFortsetzungNichtPosten;
var
  Datensatz: TAhnenGedcomNotizDatensatz;
begin
  FuegeNotizHinzu(FAlt, 45, 'INDI-10', '@N4@');
  FuegeNotizHinzu(FNeu, 45, 'INDI-10', '@N4@');
  FNeuPostCount := 0;
  SchreibeOriginalnotiz('@N4@', 999, 'IGNORIERT');
  BeginneAhnenGedcomNotiz(FNeu, '@N4@', 999, 'IGNORIERT', Datensatz);
  SchreibeAhnenGedcomNotiz(FNeu, Datensatz);
  VergleicheTabellen;
  CheckEquals(0, FNeuPostCount);
end;

initialization
  RegisterTest(TGedcomNoteRecordKopieTests.Suite);

end.
