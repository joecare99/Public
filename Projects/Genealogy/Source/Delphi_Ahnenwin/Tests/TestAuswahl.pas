unit TestAuswahl;

{ Frame-Gates der bewussten Abweichung vom Auswahl-Dialog (2026-12-13).
  Echtes Frame-DFM, keine BDE, keine Produktivdaten: Panel-Geometrie,
  Original-Captions, Grid-Spalten, Meldungen und die VM-Aktionen. }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, ExtCtrls,
  Grids, DBGrids, DB, AHNAuswahl, AHNAuswahlVM, AHNAuswahlSignale;

type
  TAuswahlTests = class(TTestCase)
  private
    FFrame: TAuswahlFrame;
    FSuchRufe: Integer;
    FSuchBegriff: TAuswahlSuchbegriff;
    FBuchstabenRufe: Integer;
    FBuchstabe: Word;
    FEscapeRufe: Integer;
    FNummerRufe: Integer;
    FNummer: Integer;
    procedure SuchMelder(Sender: TObject; const ABegriff: TAuswahlSuchbegriff);
    procedure BuchstabenMelder(Sender: TObject; AKey: Word);
    procedure AktivMelder(Sender: TObject);
    procedure NummerMelder(Sender: TObject; ANummer: Integer);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestFrameDfmUndPanel;
    procedure TestOriginalCaptions;
    procedure TestGridSpaltenUndPosition;
    procedure TestSuchenMeldung;
    procedure TestEditExitMeldungen;
    procedure TestUebernahmeMeldung;
    procedure TestTastenMeldungen;
    procedure TestVerbindeViewModel;
    procedure TestFelderAktionErreichtFrame;
  end;

implementation

procedure TAuswahlTests.SuchMelder(Sender: TObject;
  const ABegriff: TAuswahlSuchbegriff);
begin
  Inc(FSuchRufe);
  FSuchBegriff := ABegriff;
end;

procedure TAuswahlTests.BuchstabenMelder(Sender: TObject; AKey: Word);
begin
  Inc(FBuchstabenRufe);
  FBuchstabe := AKey;
end;

procedure TAuswahlTests.AktivMelder(Sender: TObject);
begin
  Inc(FEscapeRufe);
end;

procedure TAuswahlTests.NummerMelder(Sender: TObject; ANummer: Integer);
begin
  Inc(FNummerRufe);
  FNummer := ANummer;
end;

procedure TAuswahlTests.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FFrame := TAuswahlFrame.Create(nil);
  FSuchRufe := 0;
  FBuchstabenRufe := 0;
  FEscapeRufe := 0;
  FNummerRufe := 0;
  FSuchBegriff.NameOderNummer := '';
  FSuchBegriff.Vorname := '';
  FSuchBegriff.Quelle := asqButton;
end;

procedure TAuswahlTests.TearDown;
begin
  FFrame.Free;
  FFrame := nil;
  inherited TearDown;
end;

procedure TAuswahlTests.TestFrameDfmUndPanel;
begin
  CheckEquals(8, FFrame.ComponentCount, 'Acht Controls im Frame-DFM');
  Check(FFrame.FindComponent('panFilter') is TPanel, 'panFilter ist ein TPanel');
  CheckEquals(40, FFrame.panFilter.Height, 'Panel ist 40 px hoch');
  CheckEquals('', FFrame.panFilter.Caption, 'Panel-Caption ist leer');
  Check(FFrame.FindComponent('edtNameOderNummer') is TEdit, 'Erstes Edit vorhanden');
  Check(FFrame.FindComponent('edtVornamen') is TEdit, 'Zweites Edit vorhanden');
  Check(FFrame.FindComponent('btnSuchen') is TButton, 'suchen-Button vorhanden');
  Check(FFrame.FindComponent('DBGrid1') is TDBGrid, 'DBGrid1 ist im Frame');
  Check(Assigned(FFrame.btnSuchen.OnClick), 'btnSuchenClick ist verdrahtet');
  Check(Assigned(FFrame.DBGrid1.OnDblClick), 'GridDblClick ist verdrahtet');
  Check(FFrame.DBGrid1.DataSource = nil,
    'Keine DataSource im Frame-DFM (Host injiziert sie)');
end;

procedure TAuswahlTests.TestOriginalCaptions;
begin
  CheckEquals('Name  oder', FFrame.lblNameOder.Caption, 'Label des ersten Edits');
  CheckEquals('Datensatz-Nr.', FFrame.lblDatensatzNr.Caption, 'Zweites Label');
  CheckEquals('Vornamen', FFrame.lblVornamen.Caption, 'Label des zweiten Edits');
  CheckEquals('suchen', FFrame.btnSuchen.Caption, 'Button-Caption unveraendert');
end;

procedure TAuswahlTests.TestGridSpaltenUndPosition;
begin
  CheckEquals(44, FFrame.DBGrid1.Top, 'Grid beginnt unter dem 40px-Panel');
  CheckEquals(446, FFrame.DBGrid1.Height, 'Untere Kante bleibt bei 490');
  CheckEquals(740, FFrame.DBGrid1.Width, 'Grid-Breite unveraendert');
  CheckEquals(9, FFrame.DBGrid1.Columns.Count, 'Neun Spalten wie im Original');
  CheckEquals('Nummer', FFrame.DBGrid1.Columns[0].FieldName, 'ERSTE Spalte Nummer');
  CheckEquals('*', FFrame.DBGrid1.Columns[3].Title.Caption, 'Gebjahr-Titel *');
  CheckEquals('~', FFrame.DBGrid1.Columns[5].Title.Caption, 'Taufjahr-Titel ~');
  CheckEquals('+', FFrame.DBGrid1.Columns[7].Title.Caption, 'Stjahr-Titel +');
end;

procedure TAuswahlTests.TestSuchenMeldung;
begin
  FFrame.SuchEreignisse.Abonnieren(SuchMelder);
  FFrame.edtNameOderNummer.Text := '12';
  FFrame.edtVornamen.Text := 'Joe';
  FFrame.btnSuchenClick(FFrame);
  CheckEquals(1, FSuchRufe, 'Genau eine Such-Meldung');
  Check(FSuchBegriff.Quelle = asqButton, 'Quelle ist der Button');
  CheckEquals('12', FSuchBegriff.NameOderNummer, 'Erster Rohwert');
  CheckEquals('Joe', FSuchBegriff.Vorname, 'Zweiter Rohwert');
end;

procedure TAuswahlTests.TestEditExitMeldungen;
begin
  FFrame.SuchEreignisse.Abonnieren(SuchMelder);
  FFrame.edtNameOderNummerExit(FFrame);
  CheckEquals(1, FSuchRufe, 'Erster Exit meldet');
  Check(FSuchBegriff.Quelle = asqNameExit, 'Quelle ist der erste Edit');
  FFrame.edtVornamenExit(FFrame);
  CheckEquals(2, FSuchRufe, 'Zweiter Exit meldet');
  Check(FSuchBegriff.Quelle = asqVornameExit, 'Quelle ist der zweite Edit');
end;

procedure TAuswahlTests.TestUebernahmeMeldung;
begin
  FFrame.UebernahmeEreignisse.Abonnieren(NummerMelder);
  FFrame.UebernahmeEreignisse.Melden(FFrame, 42);
  CheckEquals(1, FNummerRufe, 'Genau eine Uebernahme-Meldung');
  CheckEquals(42, FNummer, 'Nummer ist unveraendert');
end;

procedure TAuswahlTests.TestTastenMeldungen;
var
  key: Word;
begin
  FFrame.BuchstabenEreignisse.Abonnieren(BuchstabenMelder);
  FFrame.EscapeEreignisse.Abonnieren(AktivMelder);
  key := Ord('A');
  FFrame.GridKeyDown(FFrame, key, []);
  CheckEquals(1, FBuchstabenRufe, 'Buchstabe gemeldet');
  CheckEquals(Ord('A'), FBuchstabe, 'Taste unveraendert');
  key := 27;
  FFrame.GridKeyDown(FFrame, key, []);
  CheckEquals(1, FEscapeRufe, 'Escape gemeldet');
end;

procedure TAuswahlTests.TestVerbindeViewModel;
var
  vm: TAuswahlViewModel;
  felder: TAuswahlFelderEreignis;
  fokus: TAuswahlAktivEreignis;
  grid: TAuswahlAktivEreignis;
begin
  vm := TAuswahlViewModel.Create(0);
  FFrame.VerbindeViewModel(vm);
  Check(FFrame.VM = vm, 'Der View kennt sein ViewModel');
  felder := FFrame.ViewFelderAusfuehren;
  fokus := FFrame.ViewFokusAusfuehren;
  grid := FFrame.ViewGridAusfuehren;
  Check(vm.AktionFelder.Enthaelt(felder), 'View in der Felder-Aktion');
  Check(vm.AktionFokus.Enthaelt(fokus), 'View in der Fokus-Aktion');
  Check(vm.AktionGrid.Enthaelt(grid), 'View in der Grid-Aktion');
  vm.AbonniereSuche(FFrame.SuchEreignisse);
  vm.AbonniereNummer(FFrame.UebernahmeEreignisse);
  vm.AbonniereBuchstaben(FFrame.BuchstabenEreignisse);
  Check(FFrame.SuchEreignisse.Enthaelt(vm.SucheEingetroffen),
    'VM abonniert die Suchliste des Frames');
  Check(FFrame.UebernahmeEreignisse.Enthaelt(vm.NummerEingetroffen),
    'VM abonniert die Uebernahmeliste des Frames');
  Check(FFrame.BuchstabenEreignisse.Enthaelt(vm.BuchstabeEingetroffen),
    'VM abonniert die Tastenliste des Frames');
end;

procedure TAuswahlTests.TestFelderAktionErreichtFrame;
var
  vm: TAuswahlViewModel;
begin
  vm := TAuswahlViewModel.Create(0);
  FFrame.VerbindeViewModel(vm);
  vm.AktionFelder.Melden(nil, 'CARE', 'JOE');
  CheckEquals('CARE', FFrame.edtNameOderNummer.Text, 'Name steht im Edit');
  CheckEquals('JOE', FFrame.edtVornamen.Text, 'Vorname steht im Edit');
end;

initialization
  RegisterTest(TAuswahlTests.Suite);
end.
