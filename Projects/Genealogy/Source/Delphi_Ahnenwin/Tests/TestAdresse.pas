unit TestAdresse;

{ W3-Fortsetzung 2026-12-10: DUnit-Gates fuer den Adress-Tab.

  Reine Frame- und ViewModel-Faelle: echtes Frame-DFM, keine BDE, keine
  Produktivdaten. DataSource/DataField werden vom Host injiziert
  (Tests/TestAdresseHost.pas im Golden-Rumpf). Schritt 4 prueft Titel und
  Ort-Exit ohne Form1 und ohne DataModule2. }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, ExtCtrls, DBCtrls,
  AHNAdresse, AHNAdresseVM, AHNAdresseSignale;

type
  TAdresseTests = class(TTestCase)
  private
    FFrame: TAdresseFrame;
    FRufAnzahl: Integer;
    FRufSender: TObject;
    FTitelRufe: Integer;
    FTitelText: AnsiString;
    FKlickRufe: Integer;
    FKlickSender: TObject;
    procedure OrtVerlassen(Sender: TObject);
    procedure TitelMelder(Sender: TObject; const AText: AnsiString);
    procedure KlickMelder(Sender: TObject);
    procedure PruefeLeereBindung(AEdit: TDBEdit; const AName: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestFrameDfmUndControls;
    procedure TestCaptionsUndTabOrder;
    procedure TestKeineBdeBindungImFrame;
    procedure TestTitel;
    procedure TestSetzeTitel;
    procedure TestOrtExitMeldung;
    procedure TestTitelRohdatenWerdenZurAktion;
    procedure TestTitelAktionErreichtView;
    procedure TestOrtExitKette;
  end;

implementation

procedure TAdresseTests.OrtVerlassen(Sender: TObject);
begin
  Inc(FRufAnzahl);
  FRufSender := Sender;
end;

procedure TAdresseTests.TitelMelder(Sender: TObject; const AText: AnsiString);
begin
  Inc(FTitelRufe);
  FTitelText := AText;
end;

procedure TAdresseTests.KlickMelder(Sender: TObject);
begin
  Inc(FKlickRufe);
  FKlickSender := Sender;
end;

procedure TAdresseTests.PruefeLeereBindung(AEdit: TDBEdit; const AName: string);
begin
  Check(Assigned(AEdit), AName + ' vorhanden');
  if not Assigned(AEdit) then
    Exit;
  Check(AEdit.DataSource = nil, AName + ': keine DataSource im Frame');
  Check(AEdit.DataField = '', AName + ': kein DataField im Frame');
end;

procedure TAdresseTests.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FFrame := TAdresseFrame.Create(nil);
  FRufAnzahl := 0;
  FRufSender := nil;
  FTitelRufe := 0;
  FTitelText := '';
  FKlickRufe := 0;
  FKlickSender := nil;
end;

procedure TAdresseTests.TearDown;
begin
  FFrame.Free;
  FFrame := nil;
  inherited TearDown;
end;

procedure TAdresseTests.TestFrameDfmUndControls;
begin
  Check(FFrame.ComponentCount = 30, '30 Controls im Frame-DFM');
  Check(FFrame.FindComponent('Panel2') is TPanel, 'Panel2 ist ein TPanel');
  Check(FFrame.FindComponent('Label78') is TLabel, 'Label78 ist ein TLabel');
  Check(FFrame.FindComponent('DBEdit64') is TDBEdit, 'DBEdit64 ist ein TDBEdit');
  Check(FFrame.FindComponent('DBEdit1') is TDBEdit, 'DBEdit1 ist ein TDBEdit');
  Check(FFrame.FindComponent('ComboBox26') is TComboBox, 'ComboBox26 ist ein TComboBox');
  Check(FFrame.Panel2.HelpContext = 103, 'HelpContext des Panels unveraendert');
  Check(FFrame.ComboBox26.Style = csSimple, 'Ort-Kombo bleibt csSimple');
  Check(Assigned(FFrame.ComboBox26.OnExit), 'OrtExit ist im Frame verdrahtet');
  Check(TMethod(FFrame.ComboBox26.OnExit).Data = FFrame,
    'OrtExit gehoert zum Frame, nicht zum Host');
end;

procedure TAdresseTests.TestCaptionsUndTabOrder;
begin
  CheckEquals('Anschrift 1', FFrame.Label73.Caption, 'Label73-Caption');
  CheckEquals('PLZ', FFrame.Label75.Caption, 'Label75-Caption');
  CheckEquals('Web-Adresse', FFrame.Label84.Caption, 'Label84-Caption');
  CheckEquals('08190-123456', FFrame.Label85.Caption, 'Label85-Caption');
  CheckEquals('Beispiele:', FFrame.Label93.Caption, 'Label93-Caption');
  CheckEquals(0, FFrame.DBEdit64.TabOrder, 'TabOrder Adr1');
  CheckEquals(4, FFrame.DBEdit68.TabOrder, 'TabOrder Zusatz');
  CheckEquals(3, FFrame.ComboBox26.TabOrder, 'TabOrder Ort');
  CheckEquals(629, FFrame.Panel2.Width, 'Panelbreite unveraendert');
  CheckEquals(369, FFrame.Panel2.Height, 'Panelhoehe unveraendert');
end;

procedure TAdresseTests.TestKeineBdeBindungImFrame;
begin
  PruefeLeereBindung(FFrame.DBEdit64, 'DBEdit64');
  PruefeLeereBindung(FFrame.DBEdit65, 'DBEdit65');
  PruefeLeereBindung(FFrame.DBEdit66, 'DBEdit66');
  PruefeLeereBindung(FFrame.DBEdit68, 'DBEdit68');
  PruefeLeereBindung(FFrame.DBEdit1, 'DBEdit1');
  PruefeLeereBindung(FFrame.DBEdit11, 'DBEdit11');
  PruefeLeereBindung(FFrame.DBEdit15, 'DBEdit15');
end;

procedure TAdresseTests.TestTitel;
begin
  CheckEquals('Adresse von: CARE Joe',
    TAdresseViewModel.Titel('care', 'Joe'), 'UpperCase und doppelter Leerraum');
  CheckEquals('Adresse von: CARE ',
    TAdresseViewModel.Titel('care', ''), 'Leerer Vorname laesst das Leerzeichen stehen');
end;

procedure TAdresseTests.TestSetzeTitel;
begin
  FFrame.SetzeTitel('Adresse von: CARE Joe');
  CheckEquals('Adresse von: CARE Joe', FFrame.Label78.Caption,
    'Titel steht im Label des Frames');
end;

procedure TAdresseTests.TestOrtExitMeldung;
begin
  FFrame.OrtExitEreignisse.Abonnieren(OrtVerlassen);
  FFrame.ComboBox26.OnExit(FFrame.ComboBox26);
  Check(FRufAnzahl = 1, 'Ein Exit meldet genau einmal');
  Check(FRufSender = FFrame.ComboBox26, 'Sender ist die Ort-Kombo');
  FFrame.OrtExitEreignisse.Abbestellen(OrtVerlassen);
  FFrame.OrtExit(nil);
  Check(FRufAnzahl = 1, 'Abbestellter Empfaenger wird nicht mehr gerufen');
  CheckEquals(0, FFrame.OrtExitEreignisse.Anzahl, 'Liste ist danach leer');
end;

procedure TAdresseTests.TestTitelRohdatenWerdenZurAktion;
var
  vm: TAdresseViewModel;
begin
  vm := TAdresseViewModel.Create(0);
  try
    vm.AktionTexte.Abonnieren(TitelMelder);
    vm.TitelEingetroffen(nil, 'care', 'Joe');
    CheckEquals(1, FTitelRufe, 'Genau eine Titel-Aktion gemeldet');
    CheckEquals('Adresse von: CARE Joe', FTitelText, 'Satz wurde im VM gebaut');
    vm.TitelEingetroffen(nil, 'mayer', '');
    CheckEquals('Adresse von: MAYER ', FTitelText, 'Leerzeichen bleibt erhalten');
  finally
    vm.Free;
  end;
end;

procedure TAdresseTests.TestTitelAktionErreichtView;
var
  vm: TAdresseViewModel;
  textHandler: TAdresseTextEreignis;
begin
  vm := TAdresseViewModel.Create(0);
  FFrame.VerbindeViewModel(vm);
  Check(FFrame.VM = vm, 'Der View kennt sein ViewModel');
  textHandler := FFrame.ViewTitelAusfuehren;
  Check(vm.AktionTexte.Enthaelt(TMethod(textHandler).Code,
    TMethod(textHandler).Data), 'Der View steht in der Titel-Aktionsliste');
  vm.TitelEingetroffen(nil, 'care', 'Joe');
  CheckEquals('Adresse von: CARE Joe', FFrame.Label78.Caption,
    'Der View setzt den gemeldeten Titel selbst in sein Label');
end;

procedure TAdresseTests.TestOrtExitKette;
var
  vm: TAdresseViewModel;
  vmKlick: TAdresseOrtExitEreignis;
begin
  vm := TAdresseViewModel.Create(0);
  FFrame.VerbindeViewModel(vm);
  vm.AbonniereOrtExit(FFrame.OrtExitEreignisse);
  vm.AktionOrtExits.Abonnieren(KlickMelder);
  FFrame.ComboBox26.OnExit(FFrame.ComboBox26);
  CheckEquals(1, FKlickRufe, 'Der Exit erreicht die Aktionsliste des VMs');
  Check(FKlickSender = FFrame.ComboBox26, 'Der Sender bleibt die Ort-Kombo');
  vmKlick := vm.OrtExitEingetroffen;
  Check(FFrame.OrtExitEreignisse.Enthaelt(TMethod(vmKlick).Code,
    TMethod(vmKlick).Data), 'Das ViewModel steht in der Exit-Liste des Views');
end;

initialization
  RegisterTest(TAdresseTests.Suite);
end.
