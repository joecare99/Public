unit TestSuche;

{ W3-Fortsetzung 2026-12-10: DUnit-Gates fuer den versteckten Such-Tab.

  Reine Frame- und ViewModel-Faelle: echtes Frame-DFM, keine BDE, keine
  Produktivdaten. Das Frame-DFM enthaelt bewusst keine DataSource-Bindung;
  die injiziert der Host (Tests/TestSucheHost.pas im Golden-Rumpf). }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, Grids, DBGrids,
  AHNSuche, AHNSucheVM, AHNSucheSignale;

type
  TSucheTests = class(TTestCase)
  private
    FFrame: TSucheFrame;
    FRufAnzahl: Integer;
    FRufSender: TObject;
    FAktionRufe: Integer;
    FAktion: TSucheAktion;
    procedure GridDoppelklick(Sender: TObject);
    procedure AktionMelder(Sender: TObject; AAktion: TSucheAktion);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestFrameDfmUndControls;
    procedure TestSpaltenUndOptionen;
    procedure TestTitelTexte;
    procedure TestSetzeTitel;
    procedure TestGridDblClickCallback;
    procedure TestViewModelMeldetAktion;
    procedure TestViewAbonniertViewModel;
  end;

implementation

procedure TSucheTests.GridDoppelklick(Sender: TObject);
begin
  Inc(FRufAnzahl);
  FRufSender := Sender;
end;

procedure TSucheTests.AktionMelder(Sender: TObject; AAktion: TSucheAktion);
begin
  Inc(FAktionRufe);
  FAktion := AAktion;
end;

procedure TSucheTests.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FFrame := TSucheFrame.Create(nil);
  FRufAnzahl := 0;
  FRufSender := nil;
end;

procedure TSucheTests.TearDown;
begin
  FFrame.Free;
  FFrame := nil;
  inherited TearDown;
end;

procedure TSucheTests.TestFrameDfmUndControls;
begin
  Check(FFrame.ComponentCount = 2, 'Genau zwei Controls im Frame-DFM');
  Check(FFrame.FindComponent('DBGrid2') is TDBGrid, 'DBGrid2 ist ein TDBGrid');
  Check(FFrame.FindComponent('Label27') is TLabel, 'Label27 ist ein TLabel');
  Check(FFrame.DBGrid2.Width = 716, 'Grid-Breite unveraendert');
  Check(FFrame.DBGrid2.Height = 433, 'Grid-Hoehe unveraendert');
  Check(FFrame.DBGrid2.TabOrder = 0, 'TabOrder unveraendert');
  Check(Pos('Auswahl durch Doppelclick', FFrame.DBGrid2.Hint) = 1,
    'Hinweistext unveraendert');
  Check(Assigned(FFrame.DBGrid2.OnDblClick), 'GridDblClick ist im Frame verdrahtet');
  Check(TMethod(FFrame.DBGrid2.OnDblClick).Data = FFrame,
    'GridDblClick gehoert zum Frame, nicht zum Host');
  Check(FFrame.DBGrid2.DataSource = nil,
    'Keine DataSource im Frame (Host injiziert sie)');
end;

procedure TSucheTests.TestSpaltenUndOptionen;
begin
  Check(FFrame.DBGrid2.Columns.Count = 9, 'Neun Spalten wie im Original');
  Check(FFrame.DBGrid2.Columns[0].FieldName = 'Nummer', 'ERSTE Spalte Nummer');
  Check(FFrame.DBGrid2.Columns[0].Width = 54, 'Breite der Nummernspalte');
  Check(FFrame.DBGrid2.Columns[3].Title.Caption = '*', 'Gebjahr-Titel *');
  Check(FFrame.DBGrid2.Columns[5].Title.Caption = '~', 'Taufjahr-Titel ~');
  Check(FFrame.DBGrid2.Columns[7].Title.Caption = '+', 'Stjahr-Titel +');
  Check(dgRowSelect in FFrame.DBGrid2.Options, 'dgRowSelect unveraendert');
  Check(dgConfirmDelete in FFrame.DBGrid2.Options, 'dgConfirmDelete unveraendert');
end;

procedure TSucheTests.TestTitelTexte;
begin
  CheckEquals('namgeb', TSucheViewModel.IndexName, 'Indexname des Suchgrids');
  CheckEquals('Ist CARE Joe blutsverwandt mit:',
    TSucheViewModel.TitelVerwandt('CARE', 'Joe'), 'Verwandtschafts-Titel');
  CheckEquals('Verbindung von CARE Joe',
    TSucheViewModel.TitelVerbindung('CARE', 'Joe'), 'Verbindungs-Titel');
  CheckEquals('Kind von CARE Joe u. MAYER Susanne',
    TSucheViewModel.TitelKind('CARE', 'Joe', 'MAYER', 'Susanne', True),
    'Kind-Titel mit zweitem Elternteil');
  CheckEquals('Kind von CARE Joe',
    TSucheViewModel.TitelKind('CARE', 'Joe', '', '', False),
    'Kind-Titel ohne zweites Elternteil');
  CheckEquals('Vater von CARE Joe',
    TSucheViewModel.TitelVater('CARE', 'Joe'), 'Vater-Titel');
  CheckEquals('Mutter von CARE Joe',
    TSucheViewModel.TitelMutter('CARE', 'Joe'), 'Mutter-Titel');
end;

procedure TSucheTests.TestSetzeTitel;
begin
  FFrame.SetzeTitel('Verbindung von CARE Joe');
  CheckEquals('Verbindung von CARE Joe', FFrame.Label27.Caption,
    'Titel steht im Label des Frames');
end;

procedure TSucheTests.TestGridDblClickCallback;
begin
  FFrame.OnGridDblClick := GridDoppelklick;
  FFrame.DBGrid2.OnDblClick(FFrame);
  Check(FRufAnzahl = 1, 'Ein Doppelklick meldet genau einmal');
  Check(FRufSender = FFrame, 'Sender ist das Grid bzw. der Frame');
  FFrame.OnGridDblClick := nil;
  FFrame.DBGrid2.OnDblClick(FFrame);
  Check(FRufAnzahl = 1, 'Ohne Host-Callback bleibt es still');
end;

procedure TSucheTests.TestViewModelMeldetAktion;
var
  vm: TSucheViewModel;
begin
  vm := TSucheViewModel.Create(0);
  try
    FAktionRufe := 0;
    vm.OnAktion := AktionMelder;
    vm.ZustandGeaendert(nil, szGridFokus);
    Check(FAktionRufe = 1, 'Eine Zustandsaenderung meldet genau eine Aktion');
    Check(FAktion = saGridFokusieren, 'Die Aktion ist der Grid-Fokus');
  finally
    vm.Free;
  end;
end;

procedure TSucheTests.TestViewAbonniertViewModel;
var
  vm: TSucheViewModel;
begin
  vm := TSucheViewModel.Create(0);
  { Der Frame besitzt das ViewModel und gibt es in Destroy frei. }
  FFrame.VerbindeViewModel(vm);
  Check(FFrame.VM = vm, 'Der View kennt sein ViewModel');
  Check(TMethod(vm.OnAktion).Data = FFrame,
    'Die Aktionsmeldung gehoert zum View, nicht zum ViewModel');
  Check(TMethod(vm.OnAktion).Code <> nil, 'Aktion ist verdrahtet');
end;

initialization
  RegisterTest(TSucheTests.Suite);
end.
