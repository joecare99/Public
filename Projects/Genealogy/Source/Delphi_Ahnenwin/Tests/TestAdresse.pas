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
    procedure TestDatenfelderHabenTextHints;
    procedure TestTextHintsZeichnenOhneDatenZuAendern;
  end;

implementation

uses
  Windows, Messages, SysUtils, Graphics, DB, DBClient, AHNTextHint,
  AHNCodeCombo, AHNEhe;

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

procedure TAdresseTests.TestDatenfelderHabenTextHints;
var
  Ehe: TEheFrame;

  procedure PruefeFrame(AFrame: TFrame);
  var
    I: Integer;
    C: TComponent;
  begin
    for I := 0 to AFrame.ComponentCount - 1 do
    begin
      C := AFrame.Components[I];
      if (C is TDBEdit) and (C.Name <> 'dbeNummer') then
      begin
        Check(C is TTextHintDBEdit, AFrame.Name + '.' + C.Name);
        Check(TTextHintDBEdit(C).TextHint <> '', C.Name + ': Hinweis fehlt');
      end
      else if (C is TDBComboBox) and not (C is TCodeComboBox) then
      begin
        Check(C is TTextHintDBComboBox, AFrame.Name + '.' + C.Name);
        Check(TTextHintDBComboBox(C).TextHint <> '', C.Name + ': Hinweis fehlt');
      end;
    end;
  end;

begin
  Ehe := TEheFrame.Create(nil);
  try
    PruefeFrame(Ehe);
    PruefeFrame(FFrame);
    CheckEquals('JJJJ', Ehe.dbeHjahr.TextHint);
    CheckEquals('Ort eingeben', FFrame.cmbAdressort.TextHint);
  finally
    Ehe.Free;
  end;
end;

procedure TAdresseTests.TestTextHintsZeichnenOhneDatenZuAendern;
var
  Host: TForm;
  Daten: TClientDataSet;
  EditFenster: HWND;
  AktivesFenster, Fokus: HWND;

  function HinweisSichtbar(AHandle: HWND): Boolean;
  var
    DC: HDC;
    R: TRect;
    X, Y: Integer;
  begin
    Result := False;
    DC := GetDC(AHandle);
    if DC = 0 then Exit;
    try
      Windows.GetClientRect(AHandle, R);
      for Y := 1 to R.Bottom - 2 do
        for X := 1 to R.Right - 2 do
          if GetPixel(DC, X, Y) = GetSysColor(COLOR_GRAYTEXT) then
          begin
            Result := True;
            Exit;
          end;
    finally
      ReleaseDC(AHandle, DC);
    end;
  end;

begin
  AktivesFenster := GetActiveWindow;
  Fokus := GetFocus;
  Host := TForm.Create(nil);
  Daten := TClientDataSet.Create(nil);
  try
    Daten.FieldDefs.Add('Adr1', ftString, 80);
    Daten.FieldDefs.Add('Adr2', ftString, 80);
    Daten.FieldDefs.Add('PLZ', ftString, 20);
    Daten.FieldDefs.Add('Ort', ftString, 80);
    Daten.FieldDefs.Add('Adrzus', ftString, 80);
    Daten.FieldDefs.Add('Tel', ftString, 80);
    Daten.FieldDefs.Add('Ema', ftString, 80);
    Daten.FieldDefs.Add('Ur', ftString, 80);
    Daten.CreateDataSet;
    Daten.Append;
    Daten.Post;
    FFrame.Parent := Host;
    FFrame.BindeDaten(Daten);
    Host.ClientWidth := 800;
    Host.ClientHeight := 600;
    Host.Show;

    FFrame.dbeAnschrift1.SetFocus;
    InvalidateRect(FFrame.dbeAnschrift1.Handle, nil, True);
    UpdateWindow(FFrame.dbeAnschrift1.Handle);
    Check(HinweisSichtbar(FFrame.dbeAnschrift1.Handle), 'Leeres DBEdit zeigt Hinweis');
    Check(Daten.FieldByName('Adr1').IsNull);
    Check(Daten.State = dsBrowse, 'Zeichnen und Fokus bearbeiten keinen Datensatz');

    SendMessage(FFrame.dbeAnschrift1.Handle, WM_CHAR, Ord('A'), 0);
    UpdateWindow(FFrame.dbeAnschrift1.Handle);
    CheckEquals('A', FFrame.dbeAnschrift1.Text);
    Check(not HinweisSichtbar(FFrame.dbeAnschrift1.Handle), 'Text ersetzt den Hinweis');
    FFrame.cmbAdressort.SetFocus;
    CheckEquals('A', Daten.FieldByName('Adr1').AsString);

    EditFenster := GetWindow(FFrame.cmbAdressort.Handle, GW_CHILD);
    Check(EditFenster <> 0, 'ComboBox besitzt ein Eingabefenster');
    InvalidateRect(EditFenster, nil, True);
    UpdateWindow(EditFenster);
    Check(HinweisSichtbar(EditFenster), 'Leere DBComboBox zeigt Hinweis');
    Check(Daten.FieldByName('Ort').IsNull);
    SendMessage(EditFenster, WM_CHAR, Ord('B'), 0);
    UpdateWindow(EditFenster);
    CheckEquals('B', FFrame.cmbAdressort.Text);
    Check(not HinweisSichtbar(EditFenster), 'Ortseingabe ersetzt den Hinweis');
    FFrame.dbeAnschrift1.SetFocus;
    CheckEquals('B', Daten.FieldByName('Ort').AsString);
    Daten.Cancel;

    FFrame.cmbAdressort.SetFocus;
    EditFenster := GetWindow(FFrame.cmbAdressort.Handle, GW_CHILD);
    InvalidateRect(EditFenster, nil, True);
    UpdateWindow(EditFenster);
    Check(HinweisSichtbar(EditFenster), 'Abbrechen zeigt den Hinweis erneut');
    Check(Daten.FieldByName('Adr1').IsNull);
    Check(Daten.FieldByName('Ort').IsNull);
    Check(Daten.State = dsBrowse);
  finally
    FFrame.dscAdresse.DataSet := nil;
    FFrame.Parent := nil;
    Host.Free;
    Daten.Free;
    if AktivesFenster <> 0 then SetActiveWindow(AktivesFenster);
    if Fokus <> 0 then Windows.SetFocus(Fokus);
  end;
end;

initialization
  RegisterTest(TAdresseTests.Suite);
end.
