unit TestSuche;

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, Grids, DBGrids,
  DB, DBTables, AHNSuche, AHNSucheVM, AHNSucheAktionen;

type
  TSucheTests = class(TTestCase)
  private
    FFrame: TSucheFrame;
    procedure PruefeTitel(AArt: TSucheTitelArt; const AErwartet: AnsiString);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestFrameDfmUndControls;
    procedure TestSpaltenUndOptionen;
    procedure TestTitelTexte;
    procedure TestTitelDirektAmFrame;
    procedure TestLokaleDatenbindung;
    procedure TestSuchtrefferFokussieren;
    procedure TestDoppelklickAktion;
    procedure TestDoppelklickOhneAktion;
    procedure TestTastaturaktionen;
  end;

implementation

type
  TSucheAktionenProbe = class(TInterfacedObject, ISucheAktionen)
  public
    Anzahl: Integer;
    Abbrueche, Filter: Integer;
    procedure SuchtrefferAuswaehlen;
    procedure SucheAbbrechen;
    procedure SuchfilterOeffnen;
  end;

procedure TSucheAktionenProbe.SuchtrefferAuswaehlen;
begin
  Inc(Anzahl);
end;

procedure TSucheAktionenProbe.SucheAbbrechen;
begin
  Inc(Abbrueche);
end;

procedure TSucheAktionenProbe.SuchfilterOeffnen;
begin
  Inc(Filter);
end;

procedure TSucheTests.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FFrame := TSucheFrame.Create(nil);
end;

procedure TSucheTests.TearDown;
begin
  FFrame.Free;
  FFrame := nil;
  inherited TearDown;
end;

procedure TSucheTests.TestFrameDfmUndControls;
begin
  CheckEquals(3, FFrame.ComponentCount, 'Grid, Titel und lokale DataSource');
  CheckNull(FFrame.FindComponent('DBGrid2'), 'Alter Grid-Name entfernt');
  CheckNull(FFrame.FindComponent('Label27'), 'Alter Titel-Name entfernt');
  Check(FFrame.FindComponent('grdSuchtreffer') is TDBGrid);
  Check(FFrame.FindComponent('lblSuchTitel') is TLabel);
  Check(FFrame.FindComponent('dscSuche') is TDataSource);
  CheckEquals(716, FFrame.grdSuchtreffer.Width);
  CheckEquals(433, FFrame.grdSuchtreffer.Height);
  CheckEquals(0, FFrame.grdSuchtreffer.TabOrder);
  Check(Pos('Auswahl durch Doppelclick', FFrame.grdSuchtreffer.Hint) = 1);
  Check(Assigned(FFrame.grdSuchtreffer.OnDblClick));
  Check(TMethod(FFrame.grdSuchtreffer.OnDblClick).Data = FFrame);
end;

procedure TSucheTests.TestSpaltenUndOptionen;
begin
  CheckEquals(9, FFrame.grdSuchtreffer.Columns.Count);
  CheckEquals('Nummer', FFrame.grdSuchtreffer.Columns[0].FieldName);
  CheckEquals(54, FFrame.grdSuchtreffer.Columns[0].Width);
  CheckEquals('*', FFrame.grdSuchtreffer.Columns[3].Title.Caption);
  CheckEquals('~', FFrame.grdSuchtreffer.Columns[5].Title.Caption);
  CheckEquals('+', FFrame.grdSuchtreffer.Columns[7].Title.Caption);
  Check(dgRowSelect in FFrame.grdSuchtreffer.Options);
  Check(dgConfirmDelete in FFrame.grdSuchtreffer.Options);
end;

procedure TSucheTests.TestTitelTexte;
begin
  CheckEquals('namgeb', TSucheViewModel.IndexName);
  CheckEquals('namgeb', SUCHE_INDEX_NAME);
  CheckEquals('Ist CARE Joe blutsverwandt mit:',
    TSucheViewModel.TitelVerwandt('CARE', 'Joe'));
  CheckEquals('Verbindung von CARE Joe',
    TSucheViewModel.TitelVerbindung('CARE', 'Joe'));
  CheckEquals('Kind von CARE Joe u. MAYER Susanne',
    TSucheViewModel.TitelKind('CARE', 'Joe', 'MAYER', 'Susanne', True));
  CheckEquals('Kind von CARE Joe',
    TSucheViewModel.TitelKind('CARE', 'Joe', '', '', False));
  CheckEquals('Vater von CARE Joe', TSucheViewModel.TitelVater('CARE', 'Joe'));
  CheckEquals('Mutter von CARE Joe', TSucheViewModel.TitelMutter('CARE', 'Joe'));
  CheckEquals('Verbindung von CARE Joe', TSucheViewModel.TitelAus(
    staVerbindung, 'CARE', 'Joe', '', '', False));
  CheckEquals('', TSucheViewModel.TitelAus(TSucheTitelArt(255),
    'CARE', 'Joe', '', '', False), 'Unbekannte Titelart bleibt leer');
end;

procedure TSucheTests.PruefeTitel(AArt: TSucheTitelArt;
  const AErwartet: AnsiString);
begin
  FFrame.SetzeTitel(AArt, 'CARE', 'Joe', 'MAYER', 'Susanne', True);
  CheckEquals(AErwartet, FFrame.lblSuchTitel.Caption);
end;

procedure TSucheTests.TestTitelDirektAmFrame;
begin
  PruefeTitel(staVerwandt, 'Ist CARE Joe blutsverwandt mit:');
  PruefeTitel(staVerbindung, 'Verbindung von CARE Joe');
  PruefeTitel(staKind, 'Kind von CARE Joe u. MAYER Susanne');
  PruefeTitel(staVater, 'Vater von CARE Joe');
  PruefeTitel(staMutter, 'Mutter von CARE Joe');
end;

procedure TSucheTests.TestLokaleDatenbindung;
var
  ds: TTable;
begin
  Check(FFrame.dscSuche.Owner = FFrame);
  Check(FFrame.grdSuchtreffer.DataSource = FFrame.dscSuche);
  CheckNull(FFrame.dscSuche.DataSet, 'Im DFM noch kein Dataset injiziert');
  FFrame.BindeDaten(nil);
  CheckNull(FFrame.dscSuche.DataSet);
  ds := TTable.Create(nil);
  try
    FFrame.BindeDaten(ds);
    Check(FFrame.dscSuche.DataSet = ds,
      'Das Frame bindet das injizierte Dataset an die lokale Quelle');
  finally
    ds.Free;
  end;
end;

procedure TSucheTests.TestSuchtrefferFokussieren;
var
  host: TForm;
begin
  host := TForm.Create(nil);
  try
    FFrame.Parent := host;
    host.Show;
    FFrame.FokussiereSuchtreffer;
    Check(host.ActiveControl = FFrame.grdSuchtreffer,
      'Der Frame setzt den Fokus auf sein Suchgrid');
  finally
    FFrame.Parent := nil;
    host.Free;
  end;
end;

procedure TSucheTests.TestDoppelklickAktion;
var
  probe: TSucheAktionenProbe;
  aktionen: ISucheAktionen;
begin
  probe := TSucheAktionenProbe.Create;
  aktionen := probe;
  FFrame.SetzeSuchAktionen(aktionen);
  FFrame.grdSuchtreffer.OnDblClick(FFrame.grdSuchtreffer);
  FFrame.SetzeSuchAktionen(nil);
  FFrame.grdSuchtreffer.OnDblClick(FFrame.grdSuchtreffer);
  CheckEquals(1, probe.Anzahl, 'Ein Klick ruft die fachliche Aktion genau einmal');
end;

procedure TSucheTests.TestDoppelklickOhneAktion;
begin
  { Kein Interface gesetzt: der DFM-Handler muss gefahrlos zurueckkehren. }
  FFrame.grdSuchtreffer.OnDblClick(FFrame.grdSuchtreffer);
end;

procedure TSucheTests.TestTastaturaktionen;
var
  Probe: TSucheAktionenProbe;
  Aktionen: ISucheAktionen;
  Taste: Word;
begin
  Probe := TSucheAktionenProbe.Create;
  Aktionen := Probe;
  FFrame.SetzeSuchAktionen(Aktionen);
  Check(Assigned(FFrame.grdSuchtreffer.OnKeyDown));
  Taste := 13;
  FFrame.grdSuchtreffer.OnKeyDown(FFrame.grdSuchtreffer, Taste, []);
  CheckEquals(0, Taste);
  CheckEquals(1, Probe.Anzahl);
  Taste := 27;
  FFrame.grdSuchtreffer.OnKeyDown(FFrame.grdSuchtreffer, Taste, []);
  CheckEquals(0, Taste);
  CheckEquals(1, Probe.Abbrueche);
  Taste := 114;
  FFrame.grdSuchtreffer.OnKeyDown(FFrame.grdSuchtreffer, Taste, []);
  CheckEquals(0, Taste);
  CheckEquals(1, Probe.Filter);
  Taste := 40;
  FFrame.grdSuchtreffer.OnKeyDown(FFrame.grdSuchtreffer, Taste, []);
  CheckEquals(40, Taste);
end;

initialization
  RegisterTest(TSucheTests.Suite);
end.
