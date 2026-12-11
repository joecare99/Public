unit TestText;

{ W3-Fortsetzung 2026-12-10: DUnit-Gates fuer den Text-Tab.

  Reine Frame- und ViewModel-Faelle: echtes Frame-DFM, keine BDE, keine
  Produktivdaten. Das Frame-DFM enthaelt bewusst keine DataSource-Bindung;
  die injiziert der Host (Tests/TestTextHost.pas im Golden-Rumpf). Schritt 5
  prueft Titel und Memo-Exit ueber die Ereigniskette ohne Form1. }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, DBCtrls,
  AHNText, AHNTextVM, AHNTextSignale;

type
  TTextTests = class(TTestCase)
  private
    FFrame: TTextFrame;
    FRufAnzahl: Integer;
    FRufSender: TObject;
    FTitelRufe: Integer;
    FTitelText: AnsiString;
    FKlickRufe: Integer;
    FKlickSender: TObject;
    procedure MemoVerlassen(Sender: TObject);
    procedure TitelMelder(Sender: TObject; const AText: AnsiString);
    procedure KlickMelder(Sender: TObject);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestFrameDfmUndControls;
    procedure TestTitelPrioritaet;
    procedure TestTitelTrimUndRohwert;
    procedure TestSetzeTitel;
    procedure TestMemoExitMeldung;
    procedure TestTitelRohdatenWerdenZurAktion;
    procedure TestTitelAktionErreichtView;
    procedure TestMemoExitKette;
  end;

implementation

procedure TTextTests.MemoVerlassen(Sender: TObject);
begin
  Inc(FRufAnzahl);
  FRufSender := Sender;
end;

procedure TTextTests.TitelMelder(Sender: TObject; const AText: AnsiString);
begin
  Inc(FTitelRufe);
  FTitelText := AText;
end;

procedure TTextTests.KlickMelder(Sender: TObject);
begin
  Inc(FKlickRufe);
  FKlickSender := Sender;
end;

procedure TTextTests.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FFrame := TTextFrame.Create(nil);
  FRufAnzahl := 0;
  FRufSender := nil;
  FTitelRufe := 0;
  FTitelText := '';
  FKlickRufe := 0;
  FKlickSender := nil;
end;

procedure TTextTests.TearDown;
begin
  FFrame.Free;
  FFrame := nil;
  inherited TearDown;
end;

procedure TTextTests.TestFrameDfmUndControls;
begin
  Check(FFrame.ComponentCount = 2, 'Genau zwei Controls im Frame-DFM');
  Check(FFrame.FindComponent('DBMemo1') is TDBMemo, 'DBMemo1 ist ein TDBMemo');
  Check(FFrame.FindComponent('Label21') is TLabel, 'Label21 ist ein TLabel');
  Check(FFrame.DBMemo1.Hint = 'Zeilenumbruch mit [Strg][Eingabetaste]',
    'Hinweistext unveraendert');
  Check(FFrame.DBMemo1.ScrollBars = ssVertical, 'Scrollbalken unveraendert');
  Check(FFrame.DBMemo1.WantTabs = True, 'WantTabs unveraendert');
  Check(FFrame.DBMemo1.TabOrder = 0, 'TabOrder unveraendert');
  Check(FFrame.DBMemo1.Width = 617, 'Memo-Breite unveraendert');
  Check(FFrame.DBMemo1.Height = 433, 'Memo-Hoehe unveraendert');
  Check(Assigned(FFrame.DBMemo1.OnExit), 'MemoExit ist im Frame verdrahtet');
  Check(TMethod(FFrame.DBMemo1.OnExit).Data = FFrame,
    'MemoExit gehoert zum Frame, nicht zum Host');
  Check(FFrame.DBMemo1.DataSource = nil,
    'Keine DataSource im Frame (Host injiziert sie)');
  Check(FFrame.DBMemo1.DataField = '',
    'Kein DataField im Frame (Host injiziert es)');
end;

procedure TTextTests.TestTitelPrioritaet;
begin
  Check(TTextViewModel.Titel('CARE', 'Joe', '1971', '1972', '2020', '2021') =
    'Text zu:  CARE Joe * 1971', 'Geburtsjahr hat Vorrang');
  Check(TTextViewModel.Titel('CARE', 'Joe', '', '1972', '2020', '2021') =
    'Text zu:  CARE Joe ~ 1972', 'Taufjahr folgt dem leeren Geburtsjahr');
  Check(TTextViewModel.Titel('CARE', 'Joe', '', '', '2020', '2021') =
    'Text zu:  CARE Joe + 2020', 'Sterbejahr folgt dem leeren Taufjahr');
  Check(TTextViewModel.Titel('CARE', 'Joe', '', '', '', '2021') =
    'Text zu:  CARE Joe # 2021', 'Begraebnisjahr folgt dem leeren Sterbejahr');
  Check(TTextViewModel.Titel('CARE', 'Joe', '', '', '', '') =
    'Text zu:  CARE Joe', 'Ohne Jahr bleibt der reine Namenskopf');
end;

procedure TTextTests.TestTitelTrimUndRohwert;
begin
  { Das Original prueft mit Trim(...), haengt aber den Rohwert an. }
  Check(TTextViewModel.Titel('CARE', 'Joe', '   ', '1972', '', '') =
    'Text zu:  CARE Joe ~ 1972', 'Leerzeichen im Geburtsjahr zaehlen als leer');
  Check(TTextViewModel.Titel('CARE', 'Joe', ' 1971 ', '', '', '') =
    'Text zu:  CARE Joe *  1971 ', 'Der Rohwert wird unveraendert eingetragen');
end;

procedure TTextTests.TestSetzeTitel;
begin
  FFrame.SetzeTitel('Text zu:  CARE Joe * 1971');
  Check(FFrame.Label21.Caption = 'Text zu:  CARE Joe * 1971',
    'Titel steht im Label des Frames');
end;

procedure TTextTests.TestMemoExitMeldung;
begin
  FFrame.MemoExitEreignisse.Abonnieren(MemoVerlassen);
  FFrame.DBMemo1.OnExit(FFrame.DBMemo1);
  Check(FRufAnzahl = 1, 'Ein Exit meldet genau einmal');
  Check(FRufSender = FFrame.DBMemo1, 'Sender ist das Memo, nicht der Frame');
  FFrame.MemoExitEreignisse.Abbestellen(MemoVerlassen);
  FFrame.DBMemo1.OnExit(FFrame.DBMemo1);
  Check(FRufAnzahl = 1, 'Abbestellter Empfaenger wird nicht mehr gerufen');
  CheckEquals(0, FFrame.MemoExitEreignisse.Anzahl, 'Liste ist danach leer');
end;

procedure TTextTests.TestTitelRohdatenWerdenZurAktion;
var
  vm: TTextViewModel;
begin
  vm := TTextViewModel.Create(0);
  try
    vm.AktionTexte.Abonnieren(TitelMelder);
    vm.TitelEingetroffen(nil, 'CARE', 'Joe', '', '1972', '', '');
    CheckEquals(1, FTitelRufe, 'Genau eine Titel-Aktion gemeldet');
    CheckEquals('Text zu:  CARE Joe ~ 1972', FTitelText,
      'Satz wurde im VM gebaut (Trim-Regel, Rohwert)');
  finally
    vm.Free;
  end;
end;

procedure TTextTests.TestTitelAktionErreichtView;
var
  vm: TTextViewModel;
  textHandler: TTextTextEreignis;
begin
  vm := TTextViewModel.Create(0);
  FFrame.VerbindeViewModel(vm);
  Check(FFrame.VM = vm, 'Der View kennt sein ViewModel');
  textHandler := FFrame.ViewTitelAusfuehren;
  Check(vm.AktionTexte.Enthaelt(TMethod(textHandler).Code,
    TMethod(textHandler).Data), 'Der View steht in der Titel-Aktionsliste');
  vm.TitelEingetroffen(nil, 'CARE', 'Joe', ' 1971 ', '', '', '');
  CheckEquals('Text zu:  CARE Joe *  1971 ', FFrame.Label21.Caption,
    'Der View setzt den gemeldeten Titel selbst in sein Label');
end;

procedure TTextTests.TestMemoExitKette;
var
  vm: TTextViewModel;
  vmHandler: TTextMemoExitEreignis;
begin
  vm := TTextViewModel.Create(0);
  FFrame.VerbindeViewModel(vm);
  vm.AbonniereMemoExit(FFrame.MemoExitEreignisse);
  vm.AktionMemoExits.Abonnieren(KlickMelder);
  FFrame.MemoExitEreignisse.Melden(FFrame.DBMemo1);
  CheckEquals(1, FKlickRufe, 'Der Exit erreicht die Aktionsliste des VMs');
  Check(FKlickSender = FFrame.DBMemo1, 'Der Sender bleibt das Memo');
  vmHandler := vm.MemoExitEingetroffen;
  Check(FFrame.MemoExitEreignisse.Enthaelt(TMethod(vmHandler).Code,
    TMethod(vmHandler).Data), 'Das ViewModel steht in der Exit-Liste des Views');
end;

initialization
  RegisterTest(TTextTests.Suite);
end.
