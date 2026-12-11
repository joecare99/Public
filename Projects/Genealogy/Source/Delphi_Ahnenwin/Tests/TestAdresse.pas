unit TestAdresse;

{ W3-Fortsetzung 2026-12-10: DUnit-Gates fuer den Adress-Tab.

  Reine Frame- und ViewModel-Faelle: echtes Frame-DFM, keine BDE, keine
  Produktivdaten. DataSource/DataField werden vom Host injiziert
  (Tests/TestAdresseHost.pas im Golden-Rumpf). }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, ExtCtrls, DBCtrls,
  AHNAdresse, AHNAdresseVM;

type
  TAdresseTests = class(TTestCase)
  private
    FFrame: TAdresseFrame;
    FRufAnzahl: Integer;
    FRufSender: TObject;
    procedure OrtVerlassen(Sender: TObject);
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
    procedure TestComboExitCallback;
  end;

implementation

procedure TAdresseTests.OrtVerlassen(Sender: TObject);
begin
  Inc(FRufAnzahl);
  FRufSender := Sender;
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

procedure TAdresseTests.TestComboExitCallback;
begin
  FFrame.OnOrtExit := OrtVerlassen;
  FFrame.ComboBox26.OnExit(FFrame.ComboBox26);
  Check(FRufAnzahl = 1, 'Ein Exit meldet genau einmal');
  Check(FRufSender = FFrame.ComboBox26, 'Sender ist die Ort-Kombo');
  FFrame.OnOrtExit := nil;
  FFrame.OrtExit(nil);
  Check(FRufAnzahl = 1, 'Ohne Host-Callback bleibt es still');
end;

initialization
  RegisterTest(TAdresseTests.Suite);
end.
