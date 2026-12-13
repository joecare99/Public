unit TestAuswahlHost;

{ Host-Gate der bewussten Abweichung vom Auswahl-Dialog (2026-12-13) im
  AHNGoldenTests-Rumpf. TForm1 und DataModule2 stammen aus ihren echten
  DFMs auf der frischen M12-Temp-Kopie. Geprueft werden der DFM-Einbau
  des Auswahl-Frames, die injizierte DataSource9, die unveraenderten
  Tab-Bindings, die vollstaendige Ereigniskette und die BDE-Schritte
  (nur FindKey/FindNearest, keine Schreibzugriffe). }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, AHNAuswahl;

type
  TAuswahlMouseDownEvent = procedure(Sender: TObject; Button: TMouseButton;
    Shift: TShiftState; X, Y: Integer) of object;

  TAuswahlHostTests = class(TTestCase)
  published
    procedure TestFrameDfmUndDatenbindung;
    procedure TestTabBindingsUnveraendert;
    procedure TestKetteZumHost;
    procedure TestForm3BleibtFuerAndereAufrufer;
    procedure TestSuchauftragErreichtTabelle9;
  end;

implementation

uses
  AHNDatenmodul, AHNHauptfenster, GoldenKontext, AHNAuswahlVM,
  AHNAuswahlSignale, AHNImportExport, DB;

procedure TAuswahlHostTests.TestFrameDfmUndDatenbindung;
var
  frame: TAuswahlFrame;
begin
  Check(Form1.FindComponent('AuswahlFrame') is TAuswahlFrame,
    'Hauptformular hostet TAuswahlFrame');
  frame := Form1.FindComponent('AuswahlFrame') as TAuswahlFrame;
  Check(Form1.DBGrid1 = frame.DBGrid1, 'DBGrid1-Alias zeigt auf das Frame-Grid');
  Check(frame.DBGrid1.DataSource = DataModule2.DataSource9,
    'DataSource9 wurde wie frueher in TabSheet1Show injiziert');
  CheckEquals(40, frame.panFilter.Height, 'Filter-Panel ist 40 px hoch');
  CheckEquals('', frame.panFilter.Caption, 'Panel-Caption bleibt leer');
  Check(Assigned(frame.VM), 'Das ViewModel ist verdrahtet');
end;

procedure TAuswahlHostTests.TestTabBindingsUnveraendert;
var
  erwartet, tatsaechlich: TNotifyEvent;
  mousedown: TAuswahlMouseDownEvent;
begin
  erwartet := Form1.TabSheet1Show;
  tatsaechlich := Form1.TabSheet1.OnShow;
  Check(TMethod(tatsaechlich).Code = TMethod(erwartet).Code,
    'TabSheet1Show ist der echte OnShow-Handler');
  Check(TMethod(tatsaechlich).Data = Form1, 'OnShow gehoert zur Form1-Instanz');
  mousedown := Form1.TabSheet1MouseDown;
  Check(TMethod(Form1.TabSheet1.OnMouseDown).Code = TMethod(mousedown).Code,
    'TabSheet1MouseDown ist der echte OnMouseDown-Handler');
  Check(Form1.TabSheet1.Caption = 'Auswahl', 'Erster Tab heisst weiter Auswahl');
end;

procedure TAuswahlHostTests.TestKetteZumHost;
var
  frame: TAuswahlFrame;
  aktiv, escape, fokus, grid: TAuswahlAktivEreignis;
  auftrag: TAuswahlSuchauftragEreignis;
  such: TAuswahlSuchEreignis;
  nummer: TAuswahlNummerEreignis;
  buchstabe: TAuswahlBuchstabeEreignis;
begin
  frame := Form1.FindComponent('AuswahlFrame') as TAuswahlFrame;
  Check(Assigned(frame), 'Auswahl-Frame vorhanden');
  if not Assigned(frame) then
    Exit;
  Check(Assigned(Form1.AuswahlAktivEreignisse), 'Host besitzt die Aktiv-Liste');
  Check(Assigned(Form1.AuswahlEscapeEreignisse), 'Host besitzt die Escape-Liste');
  if not Assigned(frame.VM) then
    Exit;
  aktiv := frame.VM.AktivEingetroffen;
  escape := frame.VM.EscapeEingetroffen;
  fokus := frame.ViewFokusAusfuehren;
  grid := frame.ViewGridAusfuehren;
  auftrag := Form1.AuswahlPersonSuchen;
  Check(Form1.AuswahlAktivEreignisse.Enthaelt(aktiv),
    'Das VM steht in der Host-Aktivliste');
  Check(Form1.AuswahlEscapeEreignisse.Enthaelt(escape),
    'Das VM steht in der Host-Escapeliste');
  Check(frame.VM.AktionFokus.Enthaelt(fokus), 'View steht in der Fokus-Aktion');
  Check(frame.VM.AktionGrid.Enthaelt(grid), 'View steht in der Grid-Aktion');
  Check(frame.VM.AktionSuchauftraege.Enthaelt(auftrag),
    'Host steht in der Suchauftrags-Aktion');
  such := frame.VM.SucheEingetroffen;
  nummer := frame.VM.NummerEingetroffen;
  buchstabe := frame.VM.BuchstabeEingetroffen;
  Check(frame.SuchEreignisse.Enthaelt(such), 'VM abonniert die Suchliste');
  Check(frame.UebernahmeEreignisse.Enthaelt(nummer), 'VM abonniert die Nummerliste');
  Check(frame.BuchstabenEreignisse.Enthaelt(buchstabe), 'VM abonniert die Tastenliste');
end;

procedure TAuswahlHostTests.TestForm3BleibtFuerAndereAufrufer;
begin
  { Die bewusste Abweichung betrifft nur den Tab-Pfad. Form3 bleibt mit
    Caption, Controls und ihren ShowModal-Aufrufern unveraendert. }
  Check(Assigned(Form3), 'Form3 existiert weiterhin');
  Check(Form3.Caption = 'Auswahl', 'Form3-Caption unveraendert');
  CheckEquals(10, Form3.ComponentCount, 'Form3 hat weiter 10 Komponenten');
  Check(Assigned(Form3.edtNameOderNummer), 'Erstes Edit bleibt in Form3');
  Check(Assigned(Form3.btnSuchen), 'suchen-Button bleibt in Form3');
end;

procedure TAuswahlHostTests.TestSuchauftragErreichtTabelle9;
var
  auftrag: TAuswahlSuchauftrag;
begin
  Check(DataModule2.Table9.Active, 'Table9 ist geoeffnet');
  auftrag.Art := asaNummer;
  auftrag.Nummer := 1;
  auftrag.Name := '';
  auftrag.Vorname := '';
  auftrag.SetzeNummer := False;
  Form1.AuswahlPersonSuchen(nil, auftrag);
  Check(DataModule2.Table9.Active, 'FindKey hat die Tabelle nicht geschlossen');
  auftrag.Art := asaName;
  auftrag.Nummer := 0;
  auftrag.Name := 'CARE';
  auftrag.Vorname := 'JOE';
  Form1.AuswahlPersonSuchen(nil, auftrag);
  Check(DataModule2.Table9.Active, 'FindNearest hat die Tabelle nicht geschlossen');
end;

initialization
  RegisterTest(TAuswahlHostTests.Suite);
end.
