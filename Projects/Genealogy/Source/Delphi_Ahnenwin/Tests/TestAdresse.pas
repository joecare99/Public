unit TestAdresse;

interface

uses
  TestFramework, Classes, Forms, StdCtrls, ExtCtrls, DBCtrls, AHNAdresse,
  AHNAdresseVM, AHNAdresseAktionen;

type
  TAdresseTests = class(TTestCase)
  private
    FFrame: TAdresseFrame;
    procedure PruefeBindung(AEdit: TDBEdit; const AFeld: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestFrameDfmUndControls;
    procedure TestCaptionsUndTabOrder;
    procedure TestLokaleDatenbindung;
    procedure TestTitel;
    procedure TestZeigeTitel;
    procedure TestOrtExit;
  end;

implementation

type
  TAdresseAktionenProbe = class(TInterfacedObject, IAdresseAktionen)
  public
    Anzahl: Integer;
    procedure AdressortVerlassen;
  end;

procedure TAdresseAktionenProbe.AdressortVerlassen;
begin
  Inc(Anzahl);
end;

procedure TAdresseTests.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FFrame := TAdresseFrame.Create(nil);
end;

procedure TAdresseTests.TearDown;
begin
  FFrame.Free;
  inherited TearDown;
end;

procedure TAdresseTests.TestFrameDfmUndControls;
const
  AlteNamen: array[0..29] of string = (
    'Label78', 'Panel2', 'Label73', 'Label74', 'Label75', 'Label76', 'Label77',
    'DBEdit64', 'DBEdit65', 'DBEdit66', 'DBEdit68', 'Shape9', 'Label82',
    'Label83', 'Label84', 'DBEdit1', 'DBEdit11', 'DBEdit15', 'Shape10',
    'Shape11', 'Label86', 'Label87', 'Label85', 'Label88', 'Label89',
    'Label90', 'Label91', 'Label92', 'Label93', 'ComboBox26');
  NeueNamen: array[0..29] of string = (
    'lblAdresseTitel', 'panAdresse', 'lblAnschrift1', 'lblAnschrift2',
    'lblPostleitzahl', 'lblOrt', 'lblAdresszusatz', 'dbeAnschrift1',
    'dbeAnschrift2', 'dbePostleitzahl', 'dbeAdresszusatz', 'shpAdressrahmen',
    'lblTelefon', 'lblEmail', 'lblWebAdresse', 'dbeTelefon', 'dbeEmail',
    'dbeWebAdresse', 'shpKontaktTrennlinie', 'shpKontaktRahmen',
    'lblBeispielEmail', 'lblBeispielWebAdresse', 'lblBeispielTelefon',
    'lblBeispielAnschrift1', 'lblBeispielAnschrift2', 'lblBeispielPostleitzahl',
    'lblBeispielOrt', 'lblBeispielAdresszusatz', 'lblBeispiele', 'cmbAdressort');
var
  i: Integer;
begin
  CheckEquals(31, FFrame.ComponentCount, '30 Controls und eine DataSource');
  for i := Low(AlteNamen) to High(AlteNamen) do
  begin
    CheckNull(FFrame.FindComponent(AlteNamen[i]), AlteNamen[i]);
    CheckNotNull(FFrame.FindComponent(NeueNamen[i]), NeueNamen[i]);
  end;
  CheckEquals(103, FFrame.panAdresse.HelpContext);
  Check(FFrame.cmbAdressort.Style = csDropDown);
  Check(Assigned(FFrame.cmbAdressort.OnExit));
  Check(TMethod(FFrame.cmbAdressort.OnExit).Data = FFrame);
end;

procedure TAdresseTests.TestCaptionsUndTabOrder;
begin
  CheckEquals('Anschrift 1', FFrame.lblAnschrift1.Caption);
  CheckEquals('PLZ', FFrame.lblPostleitzahl.Caption);
  CheckEquals('Web-Adresse', FFrame.lblWebAdresse.Caption);
  CheckEquals('08190-123456', FFrame.lblBeispielTelefon.Caption);
  CheckEquals('Beispiele:', FFrame.lblBeispiele.Caption);
  CheckEquals(0, FFrame.dbeAnschrift1.TabOrder);
  CheckEquals(4, FFrame.dbeAdresszusatz.TabOrder);
  CheckEquals(3, FFrame.cmbAdressort.TabOrder);
  CheckEquals(629, FFrame.panAdresse.Width);
  CheckEquals(369, FFrame.panAdresse.Height);
end;

procedure TAdresseTests.PruefeBindung(AEdit: TDBEdit; const AFeld: string);
begin
  Check(AEdit.DataSource = FFrame.dscAdresse, AEdit.Name);
  CheckEquals(AFeld, AEdit.DataField, AEdit.Name);
end;

procedure TAdresseTests.TestLokaleDatenbindung;
begin
  Check(FFrame.dscAdresse.Owner = FFrame);
  CheckNull(FFrame.dscAdresse.DataSet, 'Kein externes Dataset im DFM');
  PruefeBindung(FFrame.dbeAnschrift1, 'Adr1');
  PruefeBindung(FFrame.dbeAnschrift2, 'Adr2');
  PruefeBindung(FFrame.dbePostleitzahl, 'PLZ');
  PruefeBindung(FFrame.dbeAdresszusatz, 'Adrzus');
  PruefeBindung(FFrame.dbeTelefon, 'Tel');
  PruefeBindung(FFrame.dbeEmail, 'Ema');
  PruefeBindung(FFrame.dbeWebAdresse, 'Ur');
end;

procedure TAdresseTests.TestTitel;
begin
  CheckEquals('Adresse von: CARE Joe', TAdresseViewModel.Titel('care', 'Joe'));
  CheckEquals('Adresse von: CARE ', TAdresseViewModel.Titel('care', ''));
end;

procedure TAdresseTests.TestZeigeTitel;
begin
  FFrame.ZeigeTitel('care', 'Joe');
  CheckEquals('Adresse von: CARE Joe', FFrame.lblAdresseTitel.Caption);
end;

procedure TAdresseTests.TestOrtExit;
var
  probe: TAdresseAktionenProbe;
  aktionen: IAdresseAktionen;
begin
  FFrame.cmbAdressort.OnExit(FFrame.cmbAdressort);
  probe := TAdresseAktionenProbe.Create;
  aktionen := probe;
  FFrame.SetzeAdresseAktionen(aktionen);
  FFrame.cmbAdressort.OnExit(FFrame.cmbAdressort);
  CheckEquals(1, probe.Anzahl, 'Genau ein fachlicher Aufruf');
  FFrame.SetzeAdresseAktionen(nil);
  FFrame.cmbAdressort.OnExit(FFrame.cmbAdressort);
  CheckEquals(1, probe.Anzahl, 'Nach Trennung kein weiterer Aufruf');
end;

initialization
  RegisterTest(TAdresseTests.Suite);
end.
