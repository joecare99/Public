unit AHW52AddressFrameTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  AHNAdresse, AHNAdresseAktionen, StdCtrls, fpcunit, testregistry;

type
  TTestAHW52AddressFrame = class(TTestCase)
  private
    FEnterCount: Integer;
    procedure OrtsfeldBetreten(Sender: TObject);
  published
    procedure TestMainFormStreamsAddressFrameAndPreservesBindings;
    procedure TestReadOnlyHostHidesLegacyInputs;
    procedure TestDelphiAddressTitle;
    procedure TestReadOnlyBindingDetachesLegacyDataSource;
    procedure TestInjectedAddressExit;
  end;

implementation

uses
  Classes, Forms, BufDataset, frmAhnenWinMain, AHNAdresseVM;

type
  TAdresseAktionenProbe = class(TInterfacedObject, IAdresseAktionen)
  public
    Count: Integer;
    procedure AdressortVerlassen;
  end;

procedure TAdresseAktionenProbe.AdressortVerlassen;
begin
  Inc(Count);
end;

procedure TTestAHW52AddressFrame.OrtsfeldBetreten(Sender: TObject);
begin
  Inc(FEnterCount);
end;

procedure TTestAHW52AddressFrame.
  TestMainFormStreamsAddressFrameAndPreservesBindings;
var
  mainForm: TForm1;
  addressFrame: TAdresseFrame;
begin
  Application.Initialize;
  mainForm := TForm1.Create(nil);
  try
    addressFrame := mainForm.AddressFrame;
    AssertTrue('TabSheet8 should stream its production address frame.',
      Assigned(addressFrame));
    AssertTrue('The address frame should be parented by TabSheet8.',
      addressFrame.Parent = mainForm.TabSheet8);
    AssertEquals('The address tab caption should remain unchanged.',
      'Adresse', mainForm.TabSheet8.Caption);
    AssertEquals('The address tab image index should remain unchanged.',
      7, mainForm.TabSheet8.ImageIndex);
    AssertEquals('The frame should own 30 controls and a local data source.',
      31, addressFrame.ComponentCount);
    AssertEquals('The address panel should retain its original width.',
      839, addressFrame.panAdresse.Width);
    AssertEquals('The address panel should retain its original height.',
      492, addressFrame.panAdresse.Height);
    AssertEquals('The address panel should retain its original help context.',
      103, addressFrame.panAdresse.HelpContext);

    AssertEquals('The first address field binding should be preserved.',
      'Adr1', addressFrame.dbeAnschrift1.DataField);
    AssertEquals('The second address field binding should be preserved.',
      'Adr2', addressFrame.dbeAnschrift2.DataField);
    AssertEquals('The postal-code field binding should be preserved.',
      'PLZ', addressFrame.dbePostleitzahl.DataField);
    AssertEquals('The address supplement binding should be preserved.',
      'Adrzus', addressFrame.dbeAdresszusatz.DataField);
    AssertEquals('The telephone field binding should be preserved.',
      'Tel', addressFrame.dbeTelefon.DataField);
    AssertEquals('The email field binding should be preserved.',
      'Ema', addressFrame.dbeEmail.DataField);
    AssertEquals('The web-address field binding should be preserved.',
      'Ur', addressFrame.dbeWebAdresse.DataField);
    AssertEquals('The town field uses the Delphi drop-down behavior.',
      Ord(csDropDown), Ord(addressFrame.cmbAdressort.Style));
    AssertEquals('Ort', addressFrame.cmbAdressort.DataField);
    AssertTrue(addressFrame.dscAdresse.DataSet = nil);
    AssertTrue('Address controls must use the local data source.',
      (addressFrame.dbeAnschrift1.DataSource = addressFrame.dscAdresse) and
      (addressFrame.dbeAnschrift2.DataSource = addressFrame.dscAdresse) and
      (addressFrame.dbePostleitzahl.DataSource = addressFrame.dscAdresse) and
      (addressFrame.dbeAdresszusatz.DataSource = addressFrame.dscAdresse) and
      (addressFrame.dbeTelefon.DataSource = addressFrame.dscAdresse) and
      (addressFrame.dbeEmail.DataSource = addressFrame.dscAdresse) and
      (addressFrame.dbeWebAdresse.DataSource = addressFrame.dscAdresse) and
      (addressFrame.cmbAdressort.DataSource = addressFrame.dscAdresse));
    AssertTrue(addressFrame.dbeAnschrift1.ReadOnly and
      addressFrame.dbeAnschrift2.ReadOnly and
      addressFrame.dbePostleitzahl.ReadOnly and
      addressFrame.dbeAdresszusatz.ReadOnly and
      addressFrame.dbeTelefon.ReadOnly and addressFrame.dbeEmail.ReadOnly and
      addressFrame.dbeWebAdresse.ReadOnly and addressFrame.cmbAdressort.ReadOnly);
    AssertTrue('The city-combo exit event should belong to the frame.',
      addressFrame.cmbAdressort.OnExit = @addressFrame.cmbAdressortExit);
    AssertTrue('Tab enter should route through the address frame.',
      mainForm.TabSheet8.OnEnter = @addressFrame.TabSheet8Enter);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52AddressFrame.TestReadOnlyHostHidesLegacyInputs;
var
  MainForm: TForm1;
  Frame: TAdresseFrame;
  View: TMemo;
begin
  Application.Initialize;
  MainForm := TForm1.Create(nil);
  try
    Frame := MainForm.AddressFrame;
    MainForm.OnActivate := nil;
    MainForm.Show;
    MainForm.PageControl1.ActivePage := MainForm.TabSheet8;
    Application.ProcessMessages;
    MainForm.ActiveControl := Frame.dbeAnschrift1;
    AssertTrue(MainForm.ActiveControl = Frame.dbeAnschrift1);
    Frame.BindReadOnlySelection(nil, nil);
    View := Frame.FindComponent('ReadOnlyPersonAddress') as TMemo;
    AssertNotNull(View);
    AssertTrue(View.ReadOnly);
    AssertFalse(Frame.panAdresse.Visible);
    AssertFalse(Frame.panAdresse.Enabled);
    AssertTrue(Pos('nicht verfügbar', View.Text) > 0);
    MainForm.Hide;
  finally
    MainForm.Free;
  end;
end;

procedure TTestAHW52AddressFrame.TestDelphiAddressTitle;
var
  Frame: TAdresseFrame;
begin
  AssertEquals('Adresse von: CARE Joe', TAdresseViewModel.Titel('care', 'Joe'));
  AssertEquals('Adresse von: CARE ', TAdresseViewModel.Titel('care', ''));
  AssertEquals('Adresse von: MÜLLER Anna',
    TAdresseViewModel.Titel('Müller', 'Anna'));
  Application.Initialize;
  Frame := TAdresseFrame.Create(nil);
  try
    Frame.ZeigeTitel('care', 'Joe');
    AssertEquals('Adresse von: CARE Joe', Frame.lblAdresseTitel.Caption);
  finally
    Frame.Free;
  end;
end;

procedure TTestAHW52AddressFrame.TestReadOnlyBindingDetachesLegacyDataSource;
var
  Frame: TAdresseFrame;
  Data: TBufDataset;
  Rejected: Boolean;
begin
  Application.Initialize;
  Frame := TAdresseFrame.Create(nil);
  Data := TBufDataset.Create(nil);
  try
    Frame.BindeDaten(Data);
    AssertTrue(Frame.dscAdresse.DataSet = Data);
    Frame.BindReadOnlySelection(nil, nil);
    AssertTrue(Frame.dscAdresse.DataSet = nil);
    Rejected := False;
    try
      Frame.BindeDaten(Data);
    except
      on E: EInvalidOperation do Rejected := True;
    end;
    AssertTrue('The legacy data source must not be reattached.', Rejected);
  finally
    Frame.Free;
    Data.Free;
  end;
end;

procedure TTestAHW52AddressFrame.TestInjectedAddressExit;
var
  Frame: TAdresseFrame;
  Probe: TAdresseAktionenProbe;
  Aktionen: IAdresseAktionen;
begin
  Application.Initialize;
  Probe := TAdresseAktionenProbe.Create;
  Aktionen := Probe;
  Frame := TAdresseFrame.Create(nil);
  try
    FEnterCount := 0;
    Frame.SetzeOrtsfeldBetreten(@OrtsfeldBetreten);
    Frame.OrtsfeldBetreten(Frame.cmbAdressort);
    AssertEquals(1, FEnterCount);
    Frame.cmbAdressortExit(Frame.cmbAdressort);
    Frame.SetzeAdresseAktionen(Aktionen);
    Frame.cmbAdressortExit(Frame.cmbAdressort);
    AssertEquals(1, Probe.Count);
    Frame.BindReadOnlySelection(nil, nil);
    Frame.OrtsfeldBetreten(Frame.cmbAdressort);
    Frame.cmbAdressortExit(Frame.cmbAdressort);
    AssertEquals(1, Probe.Count);
    AssertEquals(1, FEnterCount);
  finally
    Frame.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52AddressFrame);

end.
