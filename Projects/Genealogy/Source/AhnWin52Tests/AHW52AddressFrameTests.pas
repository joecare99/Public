unit AHW52AddressFrameTests;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  AHNAdresse, AHNAdresseAktionen, AHNTextHint, StdCtrls, fpcunit, testregistry;

type
  TTestAHW52AddressFrame = class(TTestCase)
  private
    FEnterCount: Integer;
    procedure OrtsfeldBetreten(Sender: TObject);
  published
    procedure TestMainFormStreamsAddressFrameAndPreservesBindings;
    procedure TestReadOnlyHostKeepsLegacyInputsReadOnly;
    procedure TestDelphiAddressTitle;
    procedure TestReadOnlyBindingDetachesLegacyDataSource;
    procedure TestInjectedAddressExit;
    procedure TestEditableAddressBinding;
    procedure TestAddressTextHints;
  end;

implementation

uses
  Classes, Controls, ComCtrls, DB, Forms, BufDataset, AHNHauptfenster,
  AHNAdresseVM, AHW52BufDataset;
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
  mainForm: TAHNHauptfenster;
  addressFrame: TAdresseFrame;
  pageControl: TPageControl;
  tab: TTabSheet;
begin
  Application.Initialize;
  mainForm := TAHNHauptfenster.Create(nil);
  try
    addressFrame := mainForm.FindComponent('AdresseFrame') as TAdresseFrame;
    AssertNotNull('The production main form should own the address frame.',
      addressFrame);
    tab := addressFrame.Parent as TTabSheet;
    pageControl := mainForm.FindComponent('pagWert1') as TPageControl;
    AssertNotNull('The production main form should expose its tab control.',
      pageControl);
    AssertTrue('The address frame should be parented by the address tab.',
      tab.PageControl = pageControl);
    AssertEquals('The address tab caption should remain unchanged.',
      'Adresse', tab.Caption);
    AssertEquals('The address tab image index should remain unchanged.',
      7, tab.ImageIndex);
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
      tab.OnEnter = @addressFrame.TabSheet8Enter);

    pageControl.Visible := True;
    mainForm.Show;
    pageControl.ActivePage := tab;
    Application.ProcessMessages;
    AssertTrue('The address panel must fit horizontally in the production frame.',
      addressFrame.panAdresse.Left + addressFrame.panAdresse.Width <=
        addressFrame.ClientWidth);
    AssertTrue('The address panel must fit vertically in the production frame.',
      addressFrame.panAdresse.Top + addressFrame.panAdresse.Height <=
        addressFrame.ClientHeight);
    mainForm.Hide;
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52AddressFrame.TestReadOnlyHostKeepsLegacyInputsReadOnly;
var
  MainForm: TAHNHauptfenster;
  PageControl: TPageControl;
  Frame: TAdresseFrame;
  View: TMemo;
begin
  Application.Initialize;
  MainForm := TAHNHauptfenster.Create(nil);
  try
    Frame := MainForm.FindComponent('AdresseFrame') as TAdresseFrame;
    PageControl := MainForm.FindComponent('pagWert1') as TPageControl;
    PageControl.Visible := True;
    MainForm.Show;
    PageControl.ActivePage := Frame.Parent as TTabSheet;
    Application.ProcessMessages;
    MainForm.ActiveControl := Frame.dbeAnschrift1;
    AssertTrue(MainForm.ActiveControl = Frame.dbeAnschrift1);
    Frame.BindReadOnlySelection(nil, nil);
    View := Frame.FindComponent('ReadOnlyPersonAddress') as TMemo;
    AssertNotNull(View);
    AssertTrue(View.ReadOnly);
    AssertFalse('The compatibility memo must stay hidden.', View.Visible);
    AssertTrue('The production address panel must stay visible.',
      Frame.panAdresse.Visible);
    AssertTrue('The production address panel must remain enabled for viewing.',
      Frame.panAdresse.Enabled);
    AssertTrue(Frame.dbeAnschrift1.ReadOnly and Frame.dbeAnschrift2.ReadOnly and
      Frame.dbePostleitzahl.ReadOnly and Frame.dbeAdresszusatz.ReadOnly and
      Frame.dbeTelefon.ReadOnly and Frame.dbeEmail.ReadOnly and
      Frame.dbeWebAdresse.ReadOnly and Frame.cmbAdressort.ReadOnly);
    AssertTrue(Pos('nicht verfügbar', View.Text) > 0);
    MainForm.Hide;
  finally
    MainForm.Free;
  end;
end;

procedure TTestAHW52AddressFrame.TestAddressTextHints;
var
  Frame: TAdresseFrame;
begin
  Application.Initialize;
  Frame := TAdresseFrame.Create(nil);
  try
    AssertTrue('Address edits stream as reference text-hint edits.',
      Frame.dbeAnschrift1 is TTextHintDBEdit);
    AssertEquals('Straße und Hausnummer', Frame.dbeAnschrift1.TextHint);
    AssertEquals('Weitere Anschrift', Frame.dbeAnschrift2.TextHint);
    AssertEquals('Postleitzahl eingeben', Frame.dbePostleitzahl.TextHint);
    AssertEquals('Adresszusatz eingeben', Frame.dbeAdresszusatz.TextHint);
    AssertEquals('Telefonnummer eingeben', Frame.dbeTelefon.TextHint);
    AssertEquals('name@beispiel.de', Frame.dbeEmail.TextHint);
    AssertEquals('https://beispiel.de', Frame.dbeWebAdresse.TextHint);
    AssertEquals('Ort eingeben', Frame.cmbAdressort.TextHint);
  finally
    Frame.Free;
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
  Extra: TLabel;
begin
  Application.Initialize;
  Frame := TAdresseFrame.Create(nil);
  Data := TAHW52BufDataset.Create(nil);
  try
    Frame.BindeDaten(Data);
    AssertTrue(Frame.dscAdresse.DataSet = Data);
    Frame.lblAdresseTitel.Visible := False;
    Frame.lblAdresseTitel.Enabled := False;
    Extra := TLabel.Create(Frame);
    Extra.Parent := Frame;
    Frame.BindReadOnlySelection(nil, nil);
    AssertTrue(Frame.dscAdresse.DataSet = nil);
    AssertTrue(Frame.panAdresse.Visible);
    AssertTrue(Frame.lblAdresseTitel.Visible);
    Extra.Free;
    Frame.BindeDaten(Data);
    AssertTrue(Frame.dscAdresse.DataSet = Data);
    AssertTrue(Frame.panAdresse.Visible);
    AssertTrue(Frame.panAdresse.Enabled);
    AssertTrue(Frame.lblAdresseTitel.Visible);
    AssertNull(Frame.FindComponent('ReadOnlyPersonAddress'));
    Frame.BindReadOnlySelection(nil, nil);
    AssertTrue(Frame.dscAdresse.DataSet = nil);
    AssertTrue(Frame.panAdresse.Visible);
    AssertTrue(Frame.dbeAnschrift1.ReadOnly);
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

procedure TTestAHW52AddressFrame.TestEditableAddressBinding;
const
  Fields: array[0..7] of string =
    ('Adr1', 'Adr2', 'PLZ', 'Adrzus', 'Tel', 'Ema', 'Ur', 'Ort');
var
  Host: TForm;
  Frame: TAdresseFrame;
  Data, Reopened: TBufDataset;
  Stream: TMemoryStream;
  FieldName: string;
begin
  Application.Initialize;
  Host := TForm.Create(nil);
  Data := TAHW52BufDataset.Create(nil);
  Reopened := TAHW52BufDataset.Create(nil);
  Stream := TMemoryStream.Create;
  try
    Frame := TAdresseFrame.Create(Host);
    Frame.Parent := Host;
    Frame.Align := alClient;
    for FieldName in Fields do
      Data.FieldDefs.Add(FieldName, ftString, 80);
    Frame.BindeDaten(Data);
    AssertTrue('Inactive datasets must not permit editing.',
      Frame.dbeAnschrift1.ReadOnly);
    Data.CreateDataset;
    Data.Append;
    Data.FieldByName('Adr1').AsString := 'Alt';
    Data.Post;
    AssertFalse(Frame.dbeAnschrift1.ReadOnly);
    AssertFalse(Frame.dbeAnschrift2.ReadOnly);
    AssertFalse(Frame.dbePostleitzahl.ReadOnly);
    AssertFalse(Frame.dbeAdresszusatz.ReadOnly);
    AssertFalse(Frame.dbeTelefon.ReadOnly);
    AssertFalse(Frame.dbeEmail.ReadOnly);
    AssertFalse(Frame.dbeWebAdresse.ReadOnly);
    AssertFalse(Frame.cmbAdressort.ReadOnly);
    Host.Show;
    Application.ProcessMessages;
    Frame.dbeAnschrift1.SetFocus;
    Data.Edit;
    Frame.dbeAnschrift1.Text := 'Neue Anschrift';
    Data.Post;
    AssertEquals('Neue Anschrift', Data.FieldByName('Adr1').AsString);
    Data.Edit;
    Data.FieldByName('Adr1').AsString := 'Verworfen';
    Data.Cancel;
    AssertEquals('Neue Anschrift', Data.FieldByName('Adr1').AsString);
    Data.SaveToStream(Stream);
    Stream.Position := 0;
    Reopened.LoadFromStream(Stream);
    AssertEquals('Neue Anschrift', Reopened.FieldByName('Adr1').AsString);
    Data.ReadOnly := True;
    Frame.BindeDaten(Data);
    AssertTrue('The dataset must remain readable without allowing edits.',
      Frame.dbeAnschrift1.ReadOnly);
    AssertEquals('Neue Anschrift', Data.FieldByName('Adr1').AsString);
    Data.ReadOnly := False;
    Frame.BindeDaten(Data);
    AssertFalse(Frame.dbeAnschrift1.ReadOnly);
    Frame.BindReadOnlySelection(nil, nil);
    Frame.BindeDaten(Data);
    Frame.dbeAnschrift1.SetFocus;
    Data.Edit;
    Frame.dbeAnschrift1.Text := 'Nach dem Wechsel';
    Data.Post;
    AssertEquals('Nach dem Wechsel', Data.FieldByName('Adr1').AsString);
    Data.Close;
    AssertTrue(Frame.dbeAnschrift1.ReadOnly);
    Frame.BindeDaten(nil);
    AssertTrue(Frame.cmbAdressort.ReadOnly);
    Host.Hide;
  finally
    Host.Free;
    Reopened.Free;
    Data.Free;
    Stream.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52AddressFrame);

end.
