unit TestAuswahlHost;

{ Host-Gate der bewussten Abweichung vom Auswahl-Dialog (2026-12-13) im
  AHNGoldenTests-Rumpf. TForm1 und DataModule2 stammen aus ihren echten
  DFMs auf der frischen M12-Temp-Kopie. Geprueft werden der DFM-Einbau
  des Auswahl-Frames, die lokale DataSource auf Table9, die unveraenderten
  Tab-Bindings, der Interface-Vertrag und die BDE-Schritte
  (nur FindKey/FindNearest, keine Schreibzugriffe). }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, AHNAuswahl,
  AHNAuswahlAktionen;

type
  TAuswahlMouseDownEvent = procedure(Sender: TObject; Button: TMouseButton;
    Shift: TShiftState; X, Y: Integer) of object;

  TAuswahlHostTests = class(TTestCase)
  published
    procedure TestFrameDfmUndDatenbindung;
    procedure TestTabBindingsUnveraendert;
    procedure TestFachvertragZumHost;
    procedure TestForm3BleibtFuerAndereAufrufer;
    procedure TestSuchauftragErreichtTabelle9;
  end;

implementation

uses
  AHNDatenmodul, AHNHauptfenster, GoldenKontext,
  AHNImportExport, DB;

procedure TAuswahlHostTests.TestFrameDfmUndDatenbindung;
var
  frame: TAuswahlFrame;
begin
  Check(Form1.FindComponent('AuswahlFrame') is TAuswahlFrame,
    'Hauptformular hostet TAuswahlFrame');
  frame := Form1.FindComponent('AuswahlFrame') as TAuswahlFrame;
  Check(Form1.AuswahlFrame.dbgPersonen = frame.dbgPersonen, 'DBGrid1-Alias zeigt auf das Frame-Grid');
  Check(frame.dscAuswahl.DataSet = DataModule2.tblPersonen6,
    'Lokale Quelle bindet an das einmal uebernommene Table9');
  Check(frame.dbgPersonen.DataSource = frame.dscAuswahl,
    'Grid bindet an lokale Quelle statt DataSource9');
  CheckEquals(40, frame.panFilter.Height, 'Filter-Panel ist 40 px hoch');
  CheckEquals('', frame.panFilter.Caption, 'Panel-Caption bleibt leer');
  Check(Assigned(frame.dscAuswahl.DataSet), 'Lokale Quelle ist verbunden');
end;

procedure TAuswahlHostTests.TestTabBindingsUnveraendert;
var
  erwartet, tatsaechlich: TNotifyEvent;
  mousedown: TAuswahlMouseDownEvent;
begin
  erwartet := Form1.tabAuswahlShow;
  tatsaechlich := Form1.tabAuswahl.OnShow;
  Check(TMethod(tatsaechlich).Code = TMethod(erwartet).Code,
    'TabSheet1Show ist der echte OnShow-Handler');
  Check(TMethod(tatsaechlich).Data = Form1, 'OnShow gehoert zur Form1-Instanz');
  mousedown := Form1.tabAuswahlMouseDown;
  Check(TMethod(Form1.tabAuswahl.OnMouseDown).Code = TMethod(mousedown).Code,
    'TabSheet1MouseDown ist der echte OnMouseDown-Handler');
  Check(Form1.tabAuswahl.Caption = 'Auswahl', 'Erster Tab heisst weiter Auswahl');
end;

procedure TAuswahlHostTests.TestFachvertragZumHost;
var
  aktionen: IAuswahlAktionen;
  auftrag: TAuswahlSuchauftrag;
begin
  Check(Form1.GetInterface(IAuswahlAktionen, aktionen),
    'Form1 implementiert IAuswahlAktionen');
  if not Assigned(aktionen) then
    Exit;
  Check(DataModule2.tblPersonen6.Active, 'Table9 ist geoeffnet');
  auftrag.Art := asaNummer;
  auftrag.Nummer := 1;
  auftrag.Name := '';
  auftrag.Vorname := '';
  auftrag.SetzeNummer := False;
  aktionen.PersonSuchen(auftrag);
  Check(DataModule2.tblPersonen6.Active, 'FindKey hat die Tabelle nicht geschlossen');
  CheckEquals(1, DataModule2.tblPersonen6Nummer.AsInteger,
    'FindKey positioniert auf Person 1');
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
  Check(DataModule2.tblPersonen6.Active, 'Table9 ist geoeffnet');
  auftrag.Art := asaNummer;
  auftrag.Nummer := 1;
  auftrag.Name := '';
  auftrag.Vorname := '';
  auftrag.SetzeNummer := False;
  Form1.AuswahlPersonSuchen(nil, auftrag);
  Check(DataModule2.tblPersonen6.Active, 'FindKey hat die Tabelle nicht geschlossen');
  auftrag.Art := asaName;
  auftrag.Nummer := 0;
  auftrag.Name := 'CARE';
  auftrag.Vorname := 'JOE';
  Form1.AuswahlPersonSuchen(nil, auftrag);
  Check(DataModule2.tblPersonen6.Active, 'FindNearest hat die Tabelle nicht geschlossen');
  CheckEquals(AUSWAHL_INDEX_NAME, DataModule2.tblPersonen6.IndexName,
    'FindNearest behaelt den Auswahlindex');
  Check(SameText(DataModule2.tblPersonen6Name.AsString, 'CARE'),
    'FindNearest positioniert auf dem angeforderten Namen');
end;

initialization
  RegisterTest(TAuswahlHostTests.Suite);
end.
