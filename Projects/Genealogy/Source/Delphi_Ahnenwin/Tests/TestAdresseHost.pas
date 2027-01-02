unit TestAdresseHost;

interface

uses
  TestFramework, DB;

type
  TAdresseHostTests = class(TTestCase)
  private
    procedure StoppePosting(ADataSet: TDataSet);
  published
    procedure TestFrameDfmUndDatenbindung;
    procedure TestTabEintrittSetztTitel;
    procedure TestOrtExitErreichtAdressfeld;
    procedure TestEreignisortLeertNurBeiLeerzeichen;
    procedure TestOrtEingabeMitDbExit;
    procedure TestUnveraenderterOrtPostetKeineAndereAenderung;
    procedure TestListeAustauschenAendertKeinenDatensatz;
    procedure TestAufklappenNutztStabilenZwischenstand;
    procedure TestEingabeFiltertOhneFeldwertZuVerlieren;
    procedure TestOrtseingabeLoestControlVerbindungen;
    procedure TestQuellenortIstGebundenUndHatOrtsvorschlaege;
    procedure TestEheentwurfSchreibtNichtInBestehendeEhe;
    procedure TestEheortExitBeachtetAenderungUndAndereFelder;
    procedure TestEheortSpeichertUndRegistriertOrt;
    procedure TestPersonenortSpeichertUndRegistriertOrt;
    procedure TestPersonennameSpeichertUndSynchronisiert;
    procedure TestEntwurfsortLoestKeinenPostBeimNamensExitAus;
  end;

implementation

uses
  SysUtils, Classes, Windows, Messages, Controls, DBCtrls, ExtCtrls, Forms,
  AHNAdresse, AHNAdresseVM, AHNDatenmodul, AHNHauptfenster, AHNOrtVorschlaege,
  AHNQuelleBearbeiten, AHNQuellenliste, AHNGlobals, AHNPersonenNummern, AHNPersonenEntwurfVM,
  AHNOrtEingabe;

type
  EAdressPostingProbe = class(Exception);

  TQuelleOrtAutomation = class(TComponent)
  public
    Timer: TTimer;
    Gesehen: Boolean;
    Fehler: string;
    constructor Create(AOwner: TComponent); override;
    procedure Pruefen(Sender: TObject);
  end;

constructor TQuelleOrtAutomation.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Timer := TTimer.Create(Self);
  Timer.Enabled := False;
  Timer.Interval := 50;
  Timer.OnTimer := Pruefen;
end;

procedure TQuelleOrtAutomation.Pruefen(Sender: TObject);
begin
  if not Form30.Visible then Exit;
  Timer.Enabled := False;
  Gesehen := True;
  try
    if Form30.dbeStandort.Field <> DataModule2.tblGedcomQuellenTitelStandort then
      raise Exception.Create('Quellenort ist nicht gebunden');
    if not Assigned(Form30.dbeStandort.OnDropDown) or
       not Assigned(Form30.dbeStandort.OnExit) then
      raise Exception.Create('Ortsvorschlaege sind nicht verbunden');
    Form30.dbeStandort.OnDropDown(Form30.dbeStandort);
    if Form30.dbeStandort.Text <> DataModule2.tblGedcomQuellenTitelStandort.AsString then
      raise Exception.Create('Aufklappen veraendert den Quellenort');
  except
    on E: Exception do Fehler := E.Message;
  end;
  Form30.Close;
end;

procedure TAdresseHostTests.TestFrameDfmUndDatenbindung;
var
  frame: TAdresseFrame;
begin
  Check(Form1.FindComponent('AdresseFrame') is TAdresseFrame);
  frame := Form1.AdresseFrame;
  Check(Form1.AdresseFrame.dbeTelefon = frame.dbeTelefon, 'Offset-Alias Telefon');
  Check(Form1.AdresseFrame.cmbAdressort = frame.cmbAdressort, 'Offset-Alias Adressort');
  Check(frame.dscAdresse.DataSet = DataModule2.tblPersonen);
  Check(frame.dbeAnschrift1.Field = DataModule2.tblPersonenAdr1);
  Check(frame.dbeAnschrift2.Field = DataModule2.tblPersonenAdr2);
  Check(frame.dbePostleitzahl.Field = DataModule2.tblPersonenPLZ);
  Check(frame.cmbAdressort.Field = DataModule2.tblPersonenOrt);
  Check(frame.dbeAdresszusatz.Field = DataModule2.tblPersonenAdrzus);
  Check(frame.dbeTelefon.Field = DataModule2.tblPersonenTel);
  Check(frame.dbeEmail.Field = DataModule2.tblPersonenEma);
  Check(frame.dbeWebAdresse.Field = DataModule2.tblPersonenUr);
end;

procedure TAdresseHostTests.TestTabEintrittSetztTitel;
var
  erwartet: string;
begin
  Form1.tabAdresseEnter(nil);
  erwartet := TAdresseViewModel.Titel(DataModule2.tblPersonenName.AsString,
    DataModule2.tblPersonenVornamen.AsString);
  CheckEquals(erwartet, Form1.AdresseFrame.lblAdresseTitel.Caption);
end;

procedure TAdresseHostTests.StoppePosting(ADataSet: TDataSet);
begin
  raise EAdressPostingProbe.Create('Adressort vor Post pruefen');
end;

procedure TAdresseHostTests.TestEreignisortLeertNurBeiLeerzeichen;
var
  Tabelle: TDataSet;
  Vorher: TDataSetNotifyEvent;
  Handler: array[0..7] of TKeyPressEvent;
  Felder: array[0..3] of TField;
  I, J, AlterSatz: Integer;
  Taste: Char;
  Erreicht: Boolean;
begin
  Tabelle := DataModule2.tblPersonen;
  if Tabelle.State in [dsEdit, dsInsert] then Tabelle.Cancel;
  AlterSatz := DataModule2.tblPersonenNummer.AsInteger;
  Vorher := Tabelle.BeforePost;
  Handler[0] := Form1.DBLookupComboBox4KeyPress;
  Handler[1] := Form1.DBLookupComboBox5KeyPress;
  Handler[2] := Form1.DBLookupComboBox6KeyPress;
  Handler[3] := Form1.DBLookupComboBox7KeyPress;
  Handler[4] := Form1.DBLookupComboBox8KeyPress;
  Handler[5] := Form1.DBLookupComboBox9KeyPress;
  Handler[6] := Form1.DBLookupComboBox10KeyPress;
  Handler[7] := Form1.DBLookupComboBox11KeyPress;
  Felder[0] := DataModule2.tblPersonenGebort;
  Felder[1] := DataModule2.tblPersonenTaufort;
  Felder[2] := DataModule2.tblPersonenStort;
  Felder[3] := DataModule2.tblPersonenBegort;
  try
    Check(Tabelle.Locate('Nummer', 1, []));
    Tabelle.BeforePost := StoppePosting;
    for I := 0 to 7 do
    begin
      Tabelle.Edit;
      for J := 0 to 3 do Felder[J].AsString := 'Probe' + IntToStr(J);
      Taste := 'x';
      Handler[I](nil, Taste);
      CheckEquals('x', Taste);
      Check(Tabelle.State = dsEdit);
      for J := 0 to 3 do CheckEquals('Probe' + IntToStr(J), Felder[J].AsString);
      Taste := ' ';
      Erreicht := False;
      try
        Handler[I](nil, Taste);
      except
        on E: EAdressPostingProbe do Erreicht := True;
      end;
      Check(Erreicht, 'Leerzeichen loest Post aus');
      CheckEquals(' ', Taste);
      for J := 0 to 3 do
        if J = I mod 4 then CheckEquals('', Felder[J].AsString)
        else CheckEquals('Probe' + IntToStr(J), Felder[J].AsString);
      Tabelle.Cancel;
    end;
  finally
    if Tabelle.State in [dsEdit, dsInsert] then Tabelle.Cancel;
    Tabelle.BeforePost := Vorher;
    Tabelle.Locate('Nummer', AlterSatz, []);
    Form1.anzeigen;
  end;
end;

procedure TAdresseHostTests.TestOrtseingabeLoestControlVerbindungen;
var
  Steuerung: TOrtEingabe;
  Combo: TDBComboBox;
begin
  Steuerung := TOrtEingabe.Create(nil, nil, nil, nil);
  Combo := TDBComboBox.Create(nil);
  try
    Steuerung.RegistriereOrtsfeld(Combo);
    Check(TMethod(Combo.OnChange).Data = Steuerung);
    Steuerung.Free;
    Steuerung := nil;
    Check(not Assigned(Combo.OnChange));
    Check(not Assigned(Combo.OnDropDown));
    Steuerung := TOrtEingabe.Create(nil, nil, nil, nil);
    Steuerung.RegistriereOrtsfeld(Combo);
    Combo.Free;
    Combo := nil;
  finally
    Combo.Free;
    Steuerung.Free;
  end;
end;

procedure TAdresseHostTests.TestOrtExitErreichtAdressfeld;
const
  ProbeOrt = 'Testort';
var
  table: TDataSet;
  vorher: TDataSetNotifyEvent;
  alterOrtText, alterOrt: string;
  alterSatz: Integer;
  erreicht: Boolean;
begin
  table := DataModule2.tblPersonen;
  if table.State = dsEdit then
    table.Cancel;
  Check(table.State = dsBrowse, 'Fixture muss im Browse-Modus sein');
  alterSatz := DataModule2.tblPersonenNummer.AsInteger;
  alterOrtText := Form1.AdresseFrame.cmbAdressort.Text;
  vorher := table.BeforePost;
  try
    Check(table.Locate('Nummer', 1, []), 'Person 1 in M12');
    alterOrt := DataModule2.tblPersonenOrt.AsString;
    Check(alterOrt <> ProbeOrt, 'Probe unterscheidet sich von den Fixture-Daten');
    { Der Legacy-Handler funktioniert fuer mehrere Felder. Fuer die
      unveraenderte Adresse muessen auch seine anderen Combos synchron sein. }
    Form1.anzeigen;
    Form1.BearbeitenFrame.cmbWert4.Text := DataModule2.tblPersonenName.AsString;
    Form1.DetailsFrame.cmbWert10.Text := DataModule2.tblPersonenName.AsString;
    Form1.BearbeitenFrame.cmbWert6.Text := DataModule2.tblPersonenGebort.AsString;
    Form1.BearbeitenFrame.cmbWert7.Text := DataModule2.tblPersonenTaufort.AsString;
    Form1.BearbeitenFrame.cmbWert8.Text := DataModule2.tblPersonenStort.AsString;
    Form1.BearbeitenFrame.cmbWert9.Text := DataModule2.tblPersonenBegort.AsString;
    Form1.DetailsFrame.cmbWert16.Text := Form1.BearbeitenFrame.cmbWert6.Text;
    Form1.DetailsFrame.cmbWert17.Text := Form1.BearbeitenFrame.cmbWert7.Text;
    Form1.DetailsFrame.cmbWert18.Text := Form1.BearbeitenFrame.cmbWert8.Text;
    Form1.DetailsFrame.cmbWert19.Text := Form1.BearbeitenFrame.cmbWert9.Text;
    Form1.AdresseFrame.cmbAdressort.Text := alterOrt;
    table.BeforePost := StoppePosting;
    Form1.AdresseFrame.cmbAdressort.OnExit(Form1.AdresseFrame.cmbAdressort);

    Form1.AdresseFrame.cmbAdressort.Text := ProbeOrt;
    erreicht := False;
    try
      Form1.AdresseFrame.cmbAdressort.OnExit(Form1.AdresseFrame.cmbAdressort);
    except
      on E: EAdressPostingProbe do erreicht := True;
    end;
    Check(erreicht, 'Legacy-Handler hat Post erreicht');
    CheckEquals(ProbeOrt, DataModule2.tblPersonenOrt.AsString, 'Richtiges Ortsfeld');
    table.Cancel;
    CheckEquals(alterOrt, DataModule2.tblPersonenOrt.AsString, 'Nicht gespeichert');
  finally
    table.Cancel;
    table.BeforePost := vorher;
    table.Locate('Nummer', alterSatz, []);
    Form1.anzeigen;
    Form1.AdresseFrame.cmbAdressort.Text := alterOrtText;
  end;
end;

procedure TAdresseHostTests.TestOrtEingabeMitDbExit;
var
  Tabelle: TDataSet;
  Combo: TDBComboBox;
  EditFenster: HWND;
  AlterSatz: Integer;
  Vorher: TDataSetNotifyEvent;
  Erreicht: Boolean;
begin
  Tabelle := DataModule2.tblPersonen;
  if Tabelle.State in [dsEdit, dsInsert] then Tabelle.Cancel;
  AlterSatz := DataModule2.tblPersonenNummer.AsInteger;
  Vorher := Tabelle.BeforePost;
  Combo := Form1.AdresseFrame.cmbAdressort;
  try
    Check(Tabelle.Locate('Nummer', 1, []));
    EditFenster := GetWindow(Combo.Handle, GW_CHILD);
    Check(EditFenster <> 0, 'Editfenster der Ortsauswahl');
    Combo.Perform(CM_ENTER, 0, 0);
    SendMessage(EditFenster, EM_SETSEL, 0, -1);
    SendMessage(EditFenster, WM_CHAR, Ord('X'), 0);
    Tabelle.BeforePost := StoppePosting;
    Erreicht := False;
    try
      Combo.Perform(CM_EXIT, 0, 0);
    except
      on E: EAdressPostingProbe do Erreicht := True;
    end;
    Check(Erreicht, 'DB-Exit uebertraegt die Benutzereingabe vor dem Post');
    CheckEquals('X', DataModule2.tblPersonenOrt.AsString);
  finally
    Tabelle.BeforePost := Vorher;
    if Tabelle.State in [dsEdit, dsInsert] then Tabelle.Cancel;
    Tabelle.Locate('Nummer', AlterSatz, []);
    Form1.anzeigen;
  end;
end;

procedure TAdresseHostTests.TestUnveraenderterOrtPostetKeineAndereAenderung;
var
  Tabelle: TDataSet;
  Vorher: TDataSetNotifyEvent;
  AlterSatz: Integer;
begin
  Tabelle := DataModule2.tblPersonen;
  if Tabelle.State in [dsEdit, dsInsert] then Tabelle.Cancel;
  AlterSatz := DataModule2.tblPersonenNummer.AsInteger;
  Vorher := Tabelle.BeforePost;
  try
    Check(Tabelle.Locate('Nummer', 1, []));
    Tabelle.Edit;
    DataModule2.tblPersonenAdr1.AsString := 'Ungespeicherte Anschrift';
    Tabelle.BeforePost := StoppePosting;
    Form1.AdresseFrame.cmbAdressort.Perform(CM_ENTER, 0, 0);
    Form1.AdresseFrame.cmbAdressort.Perform(CM_EXIT, 0, 0);
    Check(Tabelle.State = dsEdit, 'Andere Aenderung bleibt ungespeichert');
  finally
    Tabelle.BeforePost := Vorher;
    if Tabelle.State in [dsEdit, dsInsert] then Tabelle.Cancel;
    Tabelle.Locate('Nummer', AlterSatz, []);
    Form1.anzeigen;
  end;
end;

procedure TAdresseHostTests.TestListeAustauschenAendertKeinenDatensatz;
var
  Tabelle: TDataSet;
  Combo: TDBComboBox;
  Vorher: TStringList;
  AlterSatz: Integer;
  AlterText: string;
begin
  Tabelle := DataModule2.tblPersonen;
  if Tabelle.State in [dsEdit, dsInsert] then Tabelle.Cancel;
  AlterSatz := DataModule2.tblPersonenNummer.AsInteger;
  Combo := Form1.AdresseFrame.cmbAdressort;
  Vorher := TStringList.Create;
  try
    Check(Tabelle.Locate('Nummer', 1, []));
    AlterText := Combo.Text;
    Vorher.Assign(Combo.Items);
    Combo.Items.Clear;
    Combo.Items.Add('Anderer Ort');
    CheckEquals(AlterText, Combo.Text, 'Feldtext bleibt erhalten');
    Check(Tabelle.State = dsBrowse, 'Vorschlagsliste bearbeitet den Datensatz nicht');
  finally
    Combo.Items.Assign(Vorher);
    Vorher.Free;
    if Tabelle.State in [dsEdit, dsInsert] then Tabelle.Cancel;
    Tabelle.Locate('Nummer', AlterSatz, []);
    Form1.anzeigen;
  end;
end;

procedure TAdresseHostTests.TestAufklappenNutztStabilenZwischenstand;
var
  Tabelle: TDataSet;
  Combo: TDBComboBox;
  Momentaufnahme: TStringList;
  AlterSatz, AuswahlSatz, I: Integer;
  AlterText, Geburtsort: string;
begin
  Tabelle := DataModule2.tblPersonen;
  if Tabelle.State in [dsEdit, dsInsert] then Tabelle.Cancel;
  AlterSatz := DataModule2.tblPersonenNummer.AsInteger;
  AuswahlSatz := DataModule2.tblPersonen6Nummer.AsInteger;
  Combo := Form1.AdresseFrame.cmbAdressort;
  Momentaufnahme := TStringList.Create;
  try
    Check(Tabelle.Locate('Nummer', 1, []));
    AlterText := Combo.Text;
    Geburtsort := Trim(DataModule2.tblPersonenGebort.AsString);
    DataModule2.StarteOrtsvorschlaege;
    DataModule2.PausiereOrtsvorschlaege(True);
    Check(Assigned(Combo.OnDropDown));
    Combo.OnDropDown(Combo);
    if Geburtsort <> '' then
      Check(Combo.Items.IndexOf(Geburtsort) >= 0, 'Orte der Person sind enthalten');
    CheckEquals(AlterText, Combo.Text);
    Check(Tabelle.State = dsBrowse, 'Aufklappen bearbeitet den Datensatz nicht');
    Momentaufnahme.Assign(Combo.Items);
    DataModule2.PausiereOrtsvorschlaege(False);
    I := 0;
    while not DataModule2.OrtsvorschlaegeFertig do
    begin
      DataModule2.VerarbeiteOrtsvorschlaege;
      Inc(I);
      if I > 1000 then Fail('Ortsberechnung wurde nicht beendet');
    end;
    CheckEquals(Momentaufnahme.Text, Combo.Items.Text,
      'Fortschritt veraendert die geoeffnete Momentaufnahme nicht');
    CheckEquals(AuswahlSatz, DataModule2.tblPersonen6Nummer.AsInteger);
    CheckEquals(1, DataModule2.tblPersonenNummer.AsInteger);
  finally
    Momentaufnahme.Free;
    Combo.Items.Clear;
    DataModule2.StoppeOrtsvorschlaege;
    DataModule2.StarteOrtsvorschlaege;
    if Tabelle.State in [dsEdit, dsInsert] then Tabelle.Cancel;
    Tabelle.Locate('Nummer', AlterSatz, []);
    Form1.anzeigen;
  end;
end;

procedure TAdresseHostTests.TestEingabeFiltertOhneFeldwertZuVerlieren;
var
  Tabelle: TDataSet;
  Host: TForm;
  Combo: TDBComboBox;
  Timer: TTimer;
  AlterParent: TWinControl;
  AlterExit: TNotifyEvent;
  VorherPost: TDataSetNotifyEvent;
  Vorschlag: TStringList;
  EditFenster: HWND;
  I, AlterSatz: Integer;
  Suchzeichen: Char;
  Ausgewaehlt, VorherText: string;
  Erreicht: Boolean;
begin
  Tabelle := DataModule2.tblPersonen;
  if Tabelle.State in [dsEdit, dsInsert] then Tabelle.Cancel;
  AlterSatz := DataModule2.tblPersonenNummer.AsInteger;
  Combo := Form1.AdresseFrame.cmbAdressort;
  AlterParent := Form1.AdresseFrame.Parent;
  AlterExit := Combo.OnExit;
  VorherPost := Tabelle.BeforePost;
  Host := TForm.Create(nil);
  Vorschlag := TStringList.Create;
  try
    Check(Tabelle.Locate('Nummer', 1, []));
    DataModule2.StarteOrtsvorschlaege;
    I := 0;
    while not DataModule2.OrtsvorschlaegeFertig do
    begin
      DataModule2.VerarbeiteOrtsvorschlaege;
      Inc(I);
      if I > 1000 then Fail('Ortsberechnung wurde nicht beendet');
    end;
    DataModule2.OrtsvorschlagSnapshot('', nil, Vorschlag);
    Check(Vorschlag.Count > 0);
    Suchzeichen := Vorschlag[0][1];
    Timer := nil;
    Check(TMethod(Combo.OnChange).Data = Form1.OrtEingabe,
      'Filterverhalten liegt ausserhalb des Hauptfensters');
    for I := 0 to Form1.OrtEingabe.ComponentCount - 1 do
      if (Form1.OrtEingabe.Components[I] is TTimer) and
         (TTimer(Form1.OrtEingabe.Components[I]).Interval = 200) then
        Timer := TTimer(Form1.OrtEingabe.Components[I]);
    Check(Timer <> nil, 'Filter-Timer');
    Form1.AdresseFrame.Parent := Host;
    Host.Show;
    Combo.SetFocus;
    VorherText := Combo.Text;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    Check(Combo.DroppedDown, 'Liste kann aufgeklappt werden');
    CheckEquals(VorherText, Combo.Text, 'Aufklappen veraendert den Feldtext nicht');
    Combo.DroppedDown := False;
    EditFenster := GetWindow(Combo.Handle, GW_CHILD);
    Check(EditFenster <> 0);
    SendMessage(EditFenster, EM_SETSEL, 0, -1);
    SendMessage(EditFenster, WM_CHAR, Ord('~'), 0);
    Timer.Enabled := False;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    CheckEquals('~', Combo.Text, 'Freitext bleibt beim Aufklappen erhalten');
    Combo.DroppedDown := False;
    SendMessage(EditFenster, EM_SETSEL, 0, -1);
    SendMessage(EditFenster, WM_CHAR, Ord(Suchzeichen), 0);
    Check(Timer.Enabled, 'Eingabe startet den Filter-Timer');
    CheckEquals(Suchzeichen, Combo.Text, 'Eingabe vor dem Filtern');
    Timer.OnTimer(Timer);
    Check(Combo.DroppedDown, 'Gefilterte Liste wird geoeffnet');
    CheckEquals(Suchzeichen, Combo.Text, 'Eingabe bleibt erhalten');
    Check(Combo.Items.Count > 0, 'Filter liefert Treffer');
    for I := 0 to Combo.Items.Count - 1 do
      Check(Pos(NormalisiereOrtsfilter(Suchzeichen),
        NormalisiereOrtsfilter(Combo.Items[I])) > 0, 'Treffer passt zum Filter');
    Ausgewaehlt := Combo.Items[0];
    SendMessage(Combo.Handle, CB_SETCURSEL, 0, 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    Tabelle.BeforePost := StoppePosting;
    Erreicht := False;
    try
      Combo.Perform(CM_EXIT, 0, 0);
    except
      on E: EAdressPostingProbe do Erreicht := True;
    end;
    Check(Erreicht, 'Ausgewaehlter Ort erreicht Post');
    CheckEquals(Ausgewaehlt, DataModule2.tblPersonenOrt.AsString);
  finally
    Tabelle.BeforePost := VorherPost;
    Combo.OnExit := nil;
    Combo.DroppedDown := False;
    if Tabelle.State in [dsEdit, dsInsert] then Tabelle.Cancel;
    Host.ActiveControl := nil;
    Combo.OnExit := AlterExit;
    Form1.AdresseFrame.Parent := AlterParent;
    Host.Free;
    Vorschlag.Free;
    Tabelle.Locate('Nummer', AlterSatz, []);
    Form1.anzeigen;
  end;
end;

procedure TAdresseHostTests.TestQuellenortIstGebundenUndHatOrtsvorschlaege;
var
  Vorher: string;
  AlteListe: TStringList;
  AlterIndex: Integer;
  AktivesFenster, Fokus: HWND;
  Automation: TQuelleOrtAutomation;
begin
  Vorher := gListBoxAuswahl;
  AktivesFenster := GetActiveWindow;
  Fokus := GetFocus;
  AlteListe := TStringList.Create;
  Automation := TQuelleOrtAutomation.Create(nil);
  AlteListe.Assign(Form29.lstQuellen.Items);
  AlterIndex := Form29.lstQuellen.ItemIndex;
  try
    DataModule2.tblGedcomQuellenTitel.Open;
    DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
    DataModule2.tblGedcomQuellenTitel.First;
    Form29.lstQuellen.Items.Clear;
    Form29.lstQuellen.Items.Add(DataModule2.tblGedcomQuellenTitel.FieldByName('Titel').AsString);
    Form29.lstQuellen.ItemIndex := 0;
    DataModule2.StarteOrtsvorschlaege;
    Automation.Timer.Enabled := True;
    Form29.lstQuellenDblClick(nil);
    Check(Automation.Gesehen, 'Quelldialog geöffnet');
    CheckEquals('', Automation.Fehler);
  finally
    Automation.Timer.Enabled := False;
    if Form30.Visible then Form30.Close;
    Automation.Free;
    if AktivesFenster <> 0 then SetActiveWindow(AktivesFenster);
    if Fokus <> 0 then Windows.SetFocus(Fokus);
    Form29.lstQuellen.Items.Assign(AlteListe);
    Form29.lstQuellen.ItemIndex := AlterIndex;
    AlteListe.Free;
    gListBoxAuswahl := Vorher;
    Form30.dbeStandort.Items.Clear;
  end;
end;

procedure TAdresseHostTests.TestEheentwurfSchreibtNichtInBestehendeEhe;
var
  Combo: TDBComboBox;
  Kombos: array[0..2] of TDBComboBox;
  Orte: array[0..2] of string;
  Vorher: TDataSetNotifyEvent;
  EditFenster: HWND;
  I, AlterSatz: Integer;
begin
  if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
    DataModule2.tblPersonen.Cancel;
  if DataModule2.tblEhen.State in [dsEdit, dsInsert] then
    DataModule2.tblEhen.Cancel;
  AlterSatz := DataModule2.tblPersonenNummer.AsInteger;
  Vorher := DataModule2.tblEhen.BeforePost;
  try
    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    Form1.VerbindungAuswaehlen(2);
    Orte[0] := DataModule2.tblEhenHort.AsString;
    Orte[1] := DataModule2.tblEhenSaort.AsString;
    Orte[2] := DataModule2.tblEhenSchort.AsString;
    Form1.DetailsFrame.LeereEheEntwurf;
    Kombos[0] := Form1.DetailsFrame.cmbWert1;
    Kombos[1] := Form1.DetailsFrame.cmbWert2;
    Kombos[2] := Form1.DetailsFrame.cmbWert3;
    DataModule2.tblEhen.BeforePost := StoppePosting;
    for I := Low(Kombos) to High(Kombos) do
    begin
      Combo := Kombos[I];
      Check(Combo.Field.DataSet = Form1.DetailsFrame.EheEntwurf.Dataset,
        'Eheentwurf ist an das fluechtige ViewModel gebunden');
      Combo.Perform(CM_ENTER, 0, 0);
      EditFenster := GetWindow(Combo.Handle, GW_CHILD);
      Check(EditFenster <> 0);
      SendMessage(EditFenster, WM_CHAR, Ord('N'), 0);
      SendMessage(EditFenster, WM_CHAR, Ord(' '), 0);
      SendMessage(EditFenster, WM_CHAR, Ord('X'), 0);
      Combo.Perform(CM_EXIT, 0, 0);
      CheckEquals('N X', Combo.Field.AsString,
        'Freitext im Ehe-Entwurfsmodell');
    end;
    CheckEquals(Orte[0], DataModule2.tblEhenHort.AsString);
    CheckEquals(Orte[1], DataModule2.tblEhenSaort.AsString);
    CheckEquals(Orte[2], DataModule2.tblEhenSchort.AsString);
    Form1.DetailsFrame.LeereEheEntwurf;
    CheckEquals('', Kombos[0].Text);
    CheckEquals('', Kombos[1].Text);
    CheckEquals('', Kombos[2].Text);
  finally
    DataModule2.tblEhen.BeforePost := Vorher;
    Form1.DetailsFrame.LeereEheEntwurf;
    if DataModule2.tblEhen.State in [dsEdit, dsInsert] then
      DataModule2.tblEhen.Cancel;
    DataModule2.tblPersonen.Locate('Nummer', AlterSatz, []);
    Form1.anzeigen;
  end;
end;

procedure TAdresseHostTests.TestEheortExitBeachtetAenderungUndAndereFelder;
var
  Combo: TDBComboBox;
  Vorher: TDataSetNotifyEvent;
  EditFenster: HWND;
  AlterSatz: Integer;
  Erreicht: Boolean;
begin
  if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
    DataModule2.tblPersonen.Cancel;
  if DataModule2.tblEhen.State in [dsEdit, dsInsert] then
    DataModule2.tblEhen.Cancel;
  AlterSatz := DataModule2.tblPersonenNummer.AsInteger;
  Vorher := DataModule2.tblEhen.BeforePost;
  Combo := Form1.EheFrame.cmbWert20;
  try
    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    Form1.VerbindungAuswaehlen(2);
    Check(Combo.Field = DataModule2.tblEhenHort);
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenTrauz.AsString := 'Ungespeicherter Trauzeuge';
    DataModule2.tblEhen.BeforePost := StoppePosting;
    Combo.Perform(CM_ENTER, 0, 0);
    Combo.Perform(CM_EXIT, 0, 0);
    Check(DataModule2.tblEhen.State = dsEdit, 'Unveraenderter Ort postet nicht');
    DataModule2.tblEhen.Cancel;

    Combo.Perform(CM_ENTER, 0, 0);
    EditFenster := GetWindow(Combo.Handle, GW_CHILD);
    Check(EditFenster <> 0);
    SendMessage(EditFenster, EM_SETSEL, 0, -1);
    SendMessage(EditFenster, WM_CHAR, Ord('X'), 0);
    Erreicht := False;
    try
      Combo.Perform(CM_EXIT, 0, 0);
    except
      on E: EAdressPostingProbe do Erreicht := True;
    end;
    Check(Erreicht, 'Geaenderter Eheort erreicht Post');
    CheckEquals('X', DataModule2.tblEhenHort.AsString);
  finally
    DataModule2.tblEhen.BeforePost := Vorher;
    if DataModule2.tblEhen.State in [dsEdit, dsInsert] then
      DataModule2.tblEhen.Cancel;
    DataModule2.tblPersonen.Locate('Nummer', AlterSatz, []);
    Form1.anzeigen;
  end;
end;

procedure TAdresseHostTests.TestEheortSpeichertUndRegistriertOrt;
const
  TestOrt = 'ZZ_Eheort_Refactoring';
var
  Combo: TDBComboBox;
  AlterSatz, Anzahl: Integer;
  AlterOrt: Variant;
  AlterIndex: string;
  OrteOffen: Boolean;
  Vorschlag: TStringList;
begin
  if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
    DataModule2.tblPersonen.Cancel;
  if DataModule2.tblEhen.State in [dsEdit, dsInsert] then
    DataModule2.tblEhen.Cancel;
  AlterSatz := DataModule2.tblPersonenNummer.AsInteger;
  OrteOffen := DataModule2.tblOrte.Active;
  DataModule2.tblOrte.Open;
  AlterIndex := DataModule2.tblOrte.IndexName;
  DataModule2.tblOrte.IndexName := 'ort_';
  Check(not DataModule2.tblOrte.FindKey([TestOrt]), 'Testort muss neu sein');
  Vorschlag := TStringList.Create;
  try
    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    Form1.VerbindungAuswaehlen(2);
    CheckEquals(2, DataModule2.tblEhenEpnum.AsInteger);
    AlterOrt := DataModule2.tblEhenHort.Value;
    try
      DataModule2.SpeichereEheort(nil, TestOrt, False);
      DataModule2.SpeichereEheort(DataModule2.tblPersonenGebort, TestOrt, False);
      Check(not DataModule2.tblOrte.FindKey([TestOrt]),
        'Fremde Felder und nil registrieren keinen Ort');
      Combo := Form1.EheFrame.cmbWert20;
      Combo.Perform(CM_ENTER, 0, 0);
      Combo.Text := TestOrt;
      Form1.EheFrame.HeiratsortExit(Combo);
      CheckEquals(TestOrt, DataModule2.tblEhenHort.AsString);
      Check(DataModule2.tblEhen.State = dsBrowse, 'Eheort ist gespeichert');
      Check(DataModule2.tblOrte.FindKey([TestOrt]), 'Ort wurde registriert');
      DataModule2.OrtsvorschlagSnapshot(TestOrt, nil, Vorschlag);
      Check(Vorschlag.IndexOf(TestOrt) >= 0, 'Ort ist als Vorschlag verfuegbar');
      Anzahl := DataModule2.tblOrte.RecordCount;
      DataModule2.RegistriereOrt(TestOrt);
      DataModule2.RegistriereOrt('   ');
      CheckEquals(Anzahl, DataModule2.tblOrte.RecordCount,
        'Bestehende und leere Orte erzeugen keinen weiteren Eintrag');
    finally
      if DataModule2.tblEhen.State in [dsEdit, dsInsert] then
        DataModule2.tblEhen.Cancel;
      DataModule2.tblEhen.Edit;
      DataModule2.tblEhenHort.Value := AlterOrt;
      DataModule2.tblEhen.Post;
    end;
  finally
    DataModule2.tblOrte.IndexName := 'ort_';
    if DataModule2.tblOrte.FindKey([TestOrt]) then DataModule2.tblOrte.Delete;
    DataModule2.tblOrte.IndexName := AlterIndex;
    if not OrteOffen then DataModule2.tblOrte.Close;
    DataModule2.tblPersonen.Locate('Nummer', AlterSatz, []);
    Form1.anzeigen;
    DataModule2.StarteOrtsvorschlaege;
    Vorschlag.Free;
  end;
end;

procedure TAdresseHostTests.TestPersonenortSpeichertUndRegistriertOrt;
const
  TestOrt = 'ZZ_Personenort_Ref';
var
  AlterSatz, Hoechste: Integer;
  AlterOrt: Variant;
  AlterIndex: string;
  OrteOffen: Boolean;
  Vorher: TDataSetNotifyEvent;
  Combo: TDBComboBox;
begin
  if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
    DataModule2.tblPersonen.Cancel;
  AlterSatz := DataModule2.tblPersonenNummer.AsInteger;
  OrteOffen := DataModule2.tblOrte.Active;
  DataModule2.tblOrte.Open;
  AlterIndex := DataModule2.tblOrte.IndexName;
  DataModule2.tblOrte.IndexName := 'ort_';
  Check(not DataModule2.tblOrte.FindKey([TestOrt]));
  Vorher := DataModule2.tblPersonen.BeforePost;
  Hoechste := gIntWert120;
  try
    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    AlterOrt := DataModule2.tblPersonenGebort.Value;
    try
      DataModule2.tblPersonen.BeforePost := StoppePosting;
      DataModule2.SpeicherePersonenort(nil, TestOrt, False, Hoechste);
      DataModule2.SpeicherePersonenort(DataModule2.tblEhenHort, TestOrt, False, Hoechste);
      DataModule2.SpeicherePersonenort(DataModule2.tblPersonenGebort,
        DataModule2.tblPersonenGebort.AsString, True, Hoechste);
      DataModule2.tblPersonen.BeforePost := Vorher;
      Combo := Form1.BearbeitenFrame.cmbWert6;
      Combo.Perform(CM_ENTER, 0, 0);
      Combo.Text := TestOrt;
      Form1.AktualisierePersonennameOderOrt(Combo);
      CheckEquals(TestOrt, DataModule2.tblPersonenGebort.AsString);
      Check(DataModule2.tblPersonen.State = dsBrowse, 'Personenort ist gespeichert');
      Check(DataModule2.tblOrte.FindKey([TestOrt]), 'Ort wurde registriert');
    finally
      DataModule2.tblPersonen.BeforePost := Vorher;
      if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
        DataModule2.tblPersonen.Cancel;
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenGebort.Value := AlterOrt;
      DataModule2.tblPersonen.Post;
    end;
  finally
    DataModule2.tblOrte.IndexName := 'ort_';
    if DataModule2.tblOrte.FindKey([TestOrt]) then DataModule2.tblOrte.Delete;
    DataModule2.tblOrte.IndexName := AlterIndex;
    if not OrteOffen then DataModule2.tblOrte.Close;
    DataModule2.tblPersonen.Locate('Nummer', AlterSatz, []);
    Form1.anzeigen;
    DataModule2.StarteOrtsvorschlaege;
  end;
end;

procedure TAdresseHostTests.TestPersonennameSpeichertUndSynchronisiert;
const
  TestName = 'ZZ_Namenstest_Ref';
var
  AlterSatz, Index: Integer;
  AlterName: Variant;
  AlterIndex: string;
  NamenOffen: Boolean;
begin
  if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
    DataModule2.tblPersonen.Cancel;
  AlterSatz := DataModule2.tblPersonenNummer.AsInteger;
  NamenOffen := DataModule2.tblNachnamen.Active;
  DataModule2.tblNachnamen.Open;
  AlterIndex := DataModule2.tblNachnamen.IndexName;
  DataModule2.tblNachnamen.IndexName := '';
  Check(not DataModule2.tblNachnamen.FindKey([TestName]));
  try
    Check(DataModule2.tblPersonen.FindKey([1]));
    AlterName := DataModule2.tblPersonenName.Value;
    try
      Check(not DataModule2.tblNummernReserve.FindKey([1]));
      Form1.BearbeitenFrame.cmbWert4.Text := TestName;
      Form1.DetailsFrame.cmbWert10.Text := 'Abweichend';
      Form1.AktualisierePersonennameOderOrt(Form1.BearbeitenFrame.cmbWert4);
      CheckEquals(TestName, DataModule2.tblPersonenName.AsString);
      Check(DataModule2.tblPersonen.State = dsBrowse, 'Name ist gespeichert');
      CheckEquals(TestName, Form1.DetailsFrame.cmbWert10.Text);
      Check(DataModule2.tblNachnamen.FindKey([TestName]), 'Name ist registriert');
    finally
      if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
        DataModule2.tblPersonen.Cancel;
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenName.Value := AlterName;
      DataModule2.tblPersonen.Post;
    end;
  finally
    DataModule2.tblNachnamen.IndexName := '';
    if DataModule2.tblNachnamen.FindKey([TestName]) then DataModule2.tblNachnamen.Delete;
    DataModule2.tblNachnamen.IndexName := AlterIndex;
    if not NamenOffen then DataModule2.tblNachnamen.Close;
    Index := Form1.BearbeitenFrame.cmbWert4.Items.IndexOf(TestName);
    if Index >= 0 then Form1.BearbeitenFrame.cmbWert4.Items.Delete(Index);
    Index := Form1.DetailsFrame.cmbWert10.Items.IndexOf(TestName);
    if Index >= 0 then Form1.DetailsFrame.cmbWert10.Items.Delete(Index);
    DataModule2.tblPersonen.FindKey([AlterSatz]);
    Form1.anzeigen;
  end;
end;

procedure TAdresseHostTests.TestEntwurfsortLoestKeinenPostBeimNamensExitAus;
var
  Vorher: TDataSetNotifyEvent;
  AlterSatz: Integer;
begin
  if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
    DataModule2.tblPersonen.Cancel;
  AlterSatz := DataModule2.tblPersonenNummer.AsInteger;
  Vorher := DataModule2.tblPersonen.BeforePost;
  try
    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    Form1.anzeigen;
    Form1.BearbeitenFrame.cmbWert4.Text := DataModule2.tblPersonenName.AsString;
    Form1.DetailsFrame.cmbWert10.Text := DataModule2.tblPersonenName.AsString;
    Form1.DetailsFrame.BeginnePersonenEntwurf(
      DataModule2.tblPersonenNummer.AsInteger, npbVater,
      DataModule2.tblPersonenGeschlecht.AsString, 0, 0);
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Gebort').AsString :=
      'Nur im Entwurf';
    DataModule2.tblPersonen.BeforePost := StoppePosting;
    Form1.AktualisierePersonennameOderOrt(Form1.BearbeitenFrame.cmbWert4);
    Check(Form1.DetailsFrame.PersonenEntwurfAktiv);
    CheckEquals('Nur im Entwurf',
      Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Gebort').AsString);
  finally
    DataModule2.tblPersonen.BeforePost := Vorher;
    if Form1.DetailsFrame.PersonenEntwurfAktiv then
      Form1.DetailsFrame.VerwerfePersonenEntwurf;
    if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen.Cancel;
    DataModule2.tblPersonen.Locate('Nummer', AlterSatz, []);
    Form1.anzeigen;
  end;
end;

initialization
  RegisterTest(TAdresseHostTests.Suite);
end.
