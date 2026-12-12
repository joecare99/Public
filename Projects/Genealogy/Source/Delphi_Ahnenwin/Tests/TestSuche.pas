unit TestSuche;

{ W3-Fortsetzung 2026-12-10: DUnit-Gates fuer den versteckten Such-Tab.

  Reine Frame- und ViewModel-Faelle: echtes Frame-DFM, keine BDE, keine
  Produktivdaten. Das Frame-DFM enthaelt bewusst keine DataSource-Bindung;
  die injiziert der Host ueber die Ereigniskette (Tests/TestSucheHost.pas
  im Golden-Rumpf). Schritt 3 prueft Titel, Datenquelle und Doppelklick
  ohne Form1 und ohne DataModule2. }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, Grids, DBGrids,
  DB, AHNSuche, AHNSucheVM, AHNSucheSignale;

type
  TSucheTests = class(TTestCase)
  private
    FFrame: TSucheFrame;
    FRufAnzahl: Integer;
    FRufSender: TObject;
    FAktionRufe: Integer;
    FAktion: TSucheAktion;
    FTitelRufe: Integer;
    FTitelText: AnsiString;
    FKlickRufe: Integer;
    FKlickSender: TObject;
    procedure GridDoppelklick(Sender: TObject);
    procedure AktionMelder(Sender: TObject; AAktion: TSucheAktion);
    procedure TitelMelder(Sender: TObject; const AText: AnsiString);
    procedure KlickMelder(Sender: TObject);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestFrameDfmUndControls;
    procedure TestSpaltenUndOptionen;
    procedure TestTitelTexte;
    procedure TestSetzeTitel;
    procedure TestGridDblClickMeldung;
    procedure TestViewModelMeldetAktion;
    procedure TestViewAbonniertViewModel;
    procedure TestAbonnementUndAbbestellung;
    procedure TestTitelRohdatenWerdenZurAktion;
    procedure TestTitelAktionErreichtView;
    procedure TestQuellenAktionErreichtView;
    procedure TestDoppelklickKette;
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

procedure TSucheTests.TitelMelder(Sender: TObject; const AText: AnsiString);
begin
  Inc(FTitelRufe);
  FTitelText := AText;
end;

procedure TSucheTests.KlickMelder(Sender: TObject);
begin
  Inc(FKlickRufe);
  FKlickSender := Sender;
end;

procedure TSucheTests.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FFrame := TSucheFrame.Create(nil);
  FRufAnzahl := 0;
  FRufSender := nil;
  FAktionRufe := 0;
  FTitelRufe := 0;
  FTitelText := '';
  FKlickRufe := 0;
  FKlickSender := nil;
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
    'Keine DataSource im Frame-DFM (Host meldet sie)');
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
  CheckEquals('namgeb', SUCHE_INDEX_NAME, 'Neutrale Indexkonstante');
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

procedure TSucheTests.TestGridDblClickMeldung;
var
  m: TSucheDoppelklickEreignis;
begin
  FFrame.DoppelklickEreignisse.Abonnieren(GridDoppelklick);
  FFrame.DBGrid2.OnDblClick(FFrame);
  CheckEquals(1, FRufAnzahl, 'Ein Doppelklick meldet genau einmal');
  Check(FRufSender = FFrame.DBGrid2, 'Sender ist das Grid');
  FFrame.DoppelklickEreignisse.Abbestellen(GridDoppelklick);
  FFrame.DBGrid2.OnDblClick(FFrame);
  CheckEquals(1, FRufAnzahl, 'Abbestellter Empfaenger wird nicht mehr gerufen');
  m := GridDoppelklick;
  CheckEquals(0, FFrame.DoppelklickEreignisse.Anzahl,
    'Liste ist nach Abbestellung leer');
  Check(TMethod(m).Code <> nil, 'Handler ist eine Delphi-Methode');
end;

procedure TSucheTests.TestViewModelMeldetAktion;
var
  vm: TSucheViewModel;
begin
  vm := TSucheViewModel.Create(0);
  try
    FAktionRufe := 0;
    vm.AktionEreignisse.Abonnieren(AktionMelder);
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
  handler: TSucheAktionEreignis;
  textHandler: TSucheTextEreignis;
  quellenHandler: TSucheQuellenEreignis;
begin
  vm := TSucheViewModel.Create(0);
  { Der Frame besitzt das ViewModel und gibt es in Destroy frei. }
  FFrame.VerbindeViewModel(vm);
  Check(FFrame.VM = vm, 'Der View kennt sein ViewModel');
  handler := FFrame.ViewAktionAusfuehren;
  textHandler := FFrame.ViewTitelAusfuehren;
  quellenHandler := FFrame.ViewQuelleAusfuehren;
  Check(vm.AktionEreignisse.Enthaelt(TMethod(handler).Code,
    TMethod(handler).Data), 'Der View steht in der Fokus-Aktionsliste');
  Check(vm.AktionTexte.Enthaelt(TMethod(textHandler).Code,
    TMethod(textHandler).Data), 'Der View steht in der Titel-Aktionsliste');
  Check(vm.AktionQuellen.Enthaelt(TMethod(quellenHandler).Code,
    TMethod(quellenHandler).Data), 'Der View steht in der Quellen-Aktionsliste');
  CheckEquals(1, vm.AktionEreignisse.Anzahl, 'Ein Fokus-Abonnent');
  CheckEquals(1, vm.AktionTexte.Anzahl, 'Ein Titel-Abonnent');
  CheckEquals(1, vm.AktionQuellen.Anzahl, 'Ein Quellen-Abonnent');
end;

procedure TSucheTests.TestAbonnementUndAbbestellung;
var
  vm: TSucheViewModel;
begin
  vm := TSucheViewModel.Create(0);
  try
    FAktionRufe := 0;
    vm.AktionEreignisse.Abonnieren(AktionMelder);
    CheckEquals(1, vm.AktionEreignisse.Anzahl, 'Ein Abonnent eingetragen');
    vm.ZustandGeaendert(nil, szGridFokus);
    CheckEquals(1, FAktionRufe, 'Abonnent wurde benachrichtigt');
    vm.AktionEreignisse.Abbestellen(AktionMelder);
    CheckEquals(0, vm.AktionEreignisse.Anzahl, 'Abonnent vor Deaktivierung ausgetragen');
    vm.ZustandGeaendert(nil, szGridFokus);
    CheckEquals(1, FAktionRufe, 'Abbestellter Abonnent wird nicht mehr gerufen');
  finally
    vm.Free;
  end;
end;

procedure TSucheTests.TestTitelRohdatenWerdenZurAktion;
var
  vm: TSucheViewModel;
begin
  vm := TSucheViewModel.Create(0);
  try
    vm.AktionTexte.Abonnieren(TitelMelder);
    vm.TitelEingetroffen(nil, staVerbindung, 'CARE', 'Joe', '', '', False);
    CheckEquals(1, FTitelRufe, 'Genau eine Titel-Aktion gemeldet');
    CheckEquals('Verbindung von CARE Joe', FTitelText, 'Satz wurde im VM gebaut');
    vm.TitelEingetroffen(nil, staKind, 'CARE', 'Joe', 'MAYER', 'Susanne', True);
    CheckEquals('Kind von CARE Joe u. MAYER Susanne', FTitelText,
      'Auch der Kind-Titel kommt aus der Regel des VMs');
  finally
    vm.Free;
  end;
end;

procedure TSucheTests.TestTitelAktionErreichtView;
var
  vm: TSucheViewModel;
begin
  vm := TSucheViewModel.Create(0);
  FFrame.VerbindeViewModel(vm);
  vm.TitelEingetroffen(nil, staMutter, 'CARE', 'Joe', '', '', False);
  CheckEquals('Mutter von CARE Joe', FFrame.Label27.Caption,
    'Der View setzt den gemeldeten Titel selbst in sein Label');
end;

procedure TSucheTests.TestQuellenAktionErreichtView;
var
  vm: TSucheViewModel;
  ds: TDataSource;
begin
  ds := TDataSource.Create(nil);
  try
    vm := TSucheViewModel.Create(0);
    FFrame.VerbindeViewModel(vm);
    vm.QuelleEingetroffen(nil, Pointer(ds));
    Check(FFrame.DBGrid2.DataSource = ds,
      'Der View bindet die gemeldete Datenquelle selbst');
    FFrame.DBGrid2.DataSource := nil;
  finally
    ds.Free;
  end;
end;

procedure TSucheTests.TestDoppelklickKette;
var
  vm: TSucheViewModel;
  aktionHandler: TSucheAktionEreignis;
begin
  vm := TSucheViewModel.Create(0);
  FFrame.VerbindeViewModel(vm);
  vm.AbonniereDoppelklick(FFrame.DoppelklickEreignisse);
  vm.AktionDoppelklicks.Abonnieren(KlickMelder);
  FFrame.DBGrid2.OnDblClick(FFrame);
  CheckEquals(1, FKlickRufe, 'Der Klick erreicht die Aktionsliste des VMs');
  Check(FKlickSender = FFrame.DBGrid2, 'Der Sender bleibt das Grid');
  Check(FFrame.DoppelklickEreignisse.Enthaelt(vm.DoppelklickEingetroffen),
    'Das ViewModel steht in der Klickliste des Views');
  aktionHandler := FFrame.ViewAktionAusfuehren;
  Check(TMethod(aktionHandler).Code <> nil, 'Abonnentenlisten nutzen echte TMethod-Zeiger');
end;

initialization
  RegisterTest(TSucheTests.Suite);
end.
