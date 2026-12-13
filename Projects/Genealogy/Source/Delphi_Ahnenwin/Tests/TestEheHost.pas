unit TestEheHost;

{ Host-Gate des Ehe-Tabs (W3-Zielarchitektur + Fehlerkorrektur) im
  AHNGoldenTests-Rumpf. TForm1 und DataModule2 stammen aus ihren echten
  DFMs auf der frischen M12-Temp-Kopie. Geprueft werden der DFM-Einbau
  des Frames, die lokale dscEhe, die unveraenderten Tab-Bindings
  und vor allem die Reparatur: Host-Zeilen erreichen ueber das VM das
  Partner-Gitter. BDE-Schreibproben nutzen nur die Wegwerfkopie. }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, AHNEhe, AHNEheSignale;

type
  TEheHostTests = class(TTestCase)
  published
    procedure TestFrameDfmUndDatenbindung;
    procedure TestTabBindingsUnveraendert;
    procedure TestTitelKette;
    procedure TestZeilenKetteRepariertGitter;
    procedure TestAktionKetteZumHost;
    procedure TestFeldExitVertragZumLegacyDispatcher;
    procedure TestPartnerAuswahlAmBdeDatensatz;
    procedure TestBearbeitenSpeichernUndVerwerfen;
  end;

implementation

uses
  AHNDatenmodul, AHNHauptfenster, GoldenKontext, Grids, DB;

procedure TEheHostTests.TestFrameDfmUndDatenbindung;
var
  frame: TEheFrame;
begin
  Check(Form1.FindComponent('EheFrame') is TEheFrame,
    'Hauptformular hostet TEheFrame');
  frame := Form1.FindComponent('EheFrame') as TEheFrame;
  Check(Form1.StringGrid3 = frame.grdPartner,
    'StringGrid3-Alias zeigt auf das Frame-Gitter');
  Check(Form1.Label67 = frame.Label67, 'Label67-Alias zeigt auf das Frame');
  Check(frame.DBEdit35.DataSource = frame.dscEhe, 'Frame besitzt die DataSource');
  Check(frame.dscEhe.DataSet = DataModule2.Table5, 'Originales BDE-DataSet');
  Check(DataModule2.Table5.MasterSource = DataModule2.DataSource1,
    'Person bleibt Master der Verbindungen');
  CheckEquals('Htag', frame.DBEdit35.DataField, 'DataField Htag');
  CheckEquals('Verbind', frame.DBComboBox1.DataField, 'DataField Verbind');
  Check(Assigned(frame.VM), 'Das ViewModel ist verdrahtet');
end;

procedure TEheHostTests.TestTabBindingsUnveraendert;
var
  enterEvent, exitEvent, showEvent: TNotifyEvent;
begin
  CheckEquals('Ehen u.a.', Form1.TabSheet4.Caption);
  enterEvent := Form1.TabSheet4Enter;
  exitEvent := Form1.TabSheet4Exit;
  showEvent := Form1.TabSheet4Show;
  Check(TMethod(Form1.TabSheet4.OnEnter).Code = TMethod(enterEvent).Code,
    'TabSheet4Enter bleibt der echte OnEnter-Handler');
  Check(TMethod(Form1.TabSheet4.OnExit).Code = TMethod(exitEvent).Code,
    'TabSheet4Exit bleibt der echte OnExit-Handler');
  Check(TMethod(Form1.TabSheet4.OnShow).Code = TMethod(showEvent).Code,
    'TabSheet4Show bleibt der echte OnShow-Handler');
end;

procedure TEheHostTests.TestTitelKette;
var
  frame: TEheFrame;
begin
  frame := Form1.FindComponent('EheFrame') as TEheFrame;
  Form1.EheTitelEreignisse.Melden(Form1, 'Mustermann', 'Max');
  CheckEquals('Verbindung(en) von : Mustermann Max', frame.Label67.Caption);
end;

procedure TEheHostTests.TestZeilenKetteRepariertGitter;
var
  frame: TEheFrame;
  zeilen: TEheZeilen;
begin
  frame := Form1.FindComponent('EheFrame') as TEheFrame;
  SetLength(zeilen, 2);
  zeilen[0].Spalte[0] := '';
  zeilen[0].Spalte[1] := '     12';
  zeilen[0].Spalte[2] := 'Meier Hans';
  zeilen[0].Spalte[3] := 'J';
  zeilen[0].Spalte[4] := '';
  zeilen[0].Spalte[5] := 'oo';
  zeilen[1].Spalte[1] := '     13';
  zeilen[1].Spalte[2] := 'Schulz Anna';
  zeilen[1].Spalte[5] := 'ooK1980';

  { Der vorher fehlende Block: Host -> VM -> View. }
  Form1.EheZeilenEreignisse.Melden(Form1, zeilen);

  CheckEquals(2, frame.grdPartner.RowCount);
  CheckEquals('     12', frame.grdPartner.Cells[0, 0],
    'Ehepartner-Nummer steht jetzt in Spalte 0');
  CheckEquals('Meier Hans', frame.grdPartner.Cells[1, 0]);
  CheckEquals('oo', frame.grdPartner.Cells[4, 0]);
  CheckEquals('     13', frame.grdPartner.Cells[0, 1]);
  CheckEquals('Schulz Anna', frame.grdPartner.Cells[1, 1]);
end;

procedure TEheHostTests.TestAktionKetteZumHost;
var
  frame: TEheFrame;
  aktionen: IEheAktionen;
begin
  frame := Form1.FindComponent('EheFrame') as TEheFrame;
  Check(Assigned(frame.VM), 'VM vorhanden');
  Check(Form1.GetInterface(IEheAktionen, aktionen),
    'Host implementiert den fachlichen Vertrag');
  Check(Assigned(aktionen), 'Interface-Referenz ist gesetzt');
  Check(DataModule2.Table5.Active, 'Legacy-Dataset bleibt aktiv');
  frame.HjahrExit(frame.DBEdit37);
  frame.SajahrExit(frame.DBEdit45);
  frame.SchjahrExit(frame.DBEdit63);
  frame.VerbindExit(frame.DBComboBox1);
  frame.HeiratsortExit(frame.ComboBox20);
  frame.StandesamtortExit(frame.ComboBox21);
  frame.ScheidungsortExit(frame.ComboBox22);
  frame.HeiratsquelleExit(frame.ComboBox23);
  frame.StandesamtsquelleExit(frame.ComboBox24);
  frame.ScheidungsquelleExit(frame.ComboBox25);
  Check(Form1.EheTitelEreignisse.Anzahl > 0,
    'Host-Titelliste hat mindestens den VM-Abonnenten');
  Check(Form1.EheZeilenEreignisse.Anzahl > 0,
    'Host-Zeilenliste hat mindestens den VM-Abonnenten');
end;

procedure TEheHostTests.TestFeldExitVertragZumLegacyDispatcher;
var
  frame: TEheFrame;
  aktionen: IEheAktionen;
begin
  frame := Form1.EheFrame;
  Check(Form1.GetInterface(IEheAktionen, aktionen),
    'Host implementiert den Fachvertrag');
  if not Assigned(aktionen) then
    Exit;
  aktionen.EheFeldVerlassen(eaHjahrExit);
  aktionen.EheFeldVerlassen(eaSajahrExit);
  aktionen.EheFeldVerlassen(eaSchjahrExit);
  aktionen.EheFeldVerlassen(eaVerbindExit);
  aktionen.EheFeldVerlassen(eaHeiratsortExit);
  aktionen.EheFeldVerlassen(eaStandesamtortExit);
  aktionen.EheFeldVerlassen(eaScheidungsortExit);
  aktionen.EheFeldVerlassen(eaHeiratsquelleExit);
  aktionen.EheFeldVerlassen(eaStandesamtsquelleExit);
  aktionen.EheFeldVerlassen(eaScheidungsquelleExit);
  Check(DataModule2.Table5.Active,
    'Fachvertrag fuehrt ueber die Legacy-Handler ohne Dataset-Wechsel');
  Check(Assigned(frame), 'Frame bleibt fuer den gesamten Aufruf aktiv');
end;

procedure TEheHostTests.TestPartnerAuswahlAmBdeDatensatz;
var
  frame: TEheFrame;
  vorher: Integer;
begin
  frame := Form1.EheFrame;
  vorher := DataModule2.Table1Nummer.AsInteger;
  try
    Check(DataModule2.Table1.Locate('Nummer', 1, []), 'Person 1 in M12');
    frame.grdPartner.Row := 0;
    frame.grdPartner.Cells[0, 0] := '   ';
    frame.ComboBox20.Text := 'Unveraendert';
    frame.grdPartner.OnClick(frame.grdPartner);
    CheckEquals('Unveraendert', frame.ComboBox20.Text, 'keine Auswahl');
    frame.grdPartner.Cells[0, 0] := '-1';
    frame.grdPartner.OnClick(frame.grdPartner);
    CheckEquals('Unveraendert', frame.ComboBox20.Text, 'Partner nicht gefunden');
    frame.grdPartner.Cells[0, 0] := '     2';
    frame.grdPartner.OnClick(frame.grdPartner);
    CheckEquals(1, DataModule2.Table5Nummer.AsInteger);
    CheckEquals(2, DataModule2.Table5Epnum.AsInteger);
    CheckEquals(DataModule2.Table5Hort.AsString, frame.ComboBox20.Text);
    CheckEquals(DataModule2.Table5Hqu.AsString, frame.ComboBox23.Text);
    Check(DataModule2.Table1.Locate('Nummer', 2, []), 'Person 2 in M12');
    frame.grdPartner.Cells[0, 0] := '     1';
    Form1.StringGrid3Click(Form1); { Legacy-Einstieg beim Tab-Wechsel }
    CheckEquals(2, DataModule2.Table5Nummer.AsInteger);
    CheckEquals(1, DataModule2.Table5Epnum.AsInteger);
    CheckEquals(DataModule2.Table5Hjahr.AsString, frame.DBEdit37.Text);
  finally
    DataModule2.Table1.Locate('Nummer', vorher, []);
    Form1.anzeigen;
  end;
end;

procedure TEheHostTests.TestBearbeitenSpeichernUndVerwerfen;
var
  frame: TEheFrame;
  feld: TField;
  vorher: Integer;
  original: Variant;
  probe: string;
begin
  frame := Form1.EheFrame;
  vorher := DataModule2.Table1Nummer.AsInteger;
  try
    Check(DataModule2.Table1.Locate('Nummer', 1, []), 'Person 1 in M12');
    Form1.VerbindungAuswaehlen(2);
    CheckEquals(2, DataModule2.Table5Epnum.AsInteger);
    feld := frame.DBEdit38.Field;
    Check(feld = DataModule2.Table5Trauz, 'gebundenes BDE-Feld');
    original := feld.Value;
    probe := 'Ehe-Test';
    try
      frame.dscEhe.Edit;
      feld.AsString := probe;
      CheckEquals(probe, frame.DBEdit38.Text, 'Edit sichtbar im Control');
      frame.dscEhe.DataSet.Cancel;
      CheckEquals(feld.AsString, frame.DBEdit38.Text, 'Cancel synchronisiert');
      Check(frame.DBEdit38.Text <> probe, 'Aenderung verworfen');
      frame.dscEhe.Edit;
      feld.AsString := probe;
      frame.dscEhe.DataSet.Post;
      Form1.VerbindungAuswaehlen(2);
      CheckEquals(probe, frame.DBEdit38.Text, 'Post bleibt nach erneuter Auswahl');
    finally
      DataModule2.Table5.Cancel;
      DataModule2.Table5.Edit;
      feld.Value := original;
      DataModule2.Table5.Post;
    end;
  finally
    DataModule2.Table1.Locate('Nummer', vorher, []);
    Form1.anzeigen;
  end;
end;

initialization
  RegisterTest(TEheHostTests.Suite);
end.
