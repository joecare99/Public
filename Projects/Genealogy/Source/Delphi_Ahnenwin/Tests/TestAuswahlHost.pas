unit TestAuswahlHost;

{ Host-Gate der bewussten Abweichung vom Auswahl-Dialog (2026-12-13) im
  AHNGoldenTests-Rumpf. TForm1 und DataModule2 stammen aus ihren echten
  DFMs auf der frischen M12-Temp-Kopie. Geprueft werden der DFM-Einbau
  des Auswahl-Frames, die lokale DataSource auf Table9, die unveraenderten
  Tab-Bindings, der Interface-Vertrag und die BDE-Schritte
  (nur FindKey/FindNearest, keine Schreibzugriffe). }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, ComCtrls, AHNAuswahl,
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
    procedure TestForm3Suche;
    procedure TestSuchauftragErreichtTabelle9;
    procedure TestOrtScanErhaeltAuswahlUndLiefertSnapshots;
    procedure TestAuswahlTabPausiertUndSetztOrtScanFort;
  end;

implementation

uses
  AHNDatenmodul, AHNHauptfenster, GoldenKontext,
  AHNImportExport, AHNGlobals, DB;

procedure TAuswahlHostTests.TestFrameDfmUndDatenbindung;
var
  frame: TAuswahlFrame;
begin
  Check(Form1.FindComponent('AuswahlFrame') is TAuswahlFrame,
    'Hauptformular hostet TAuswahlFrame');
  frame := Form1.FindComponent('AuswahlFrame') as TAuswahlFrame;
  Check(Form1.AuswahlFrame.dbgPersonen = frame.dbgPersonen, 'DBGrid1-Alias zeigt auf das Frame-Grid');
  frame.AuswahlAktivieren;
  Check(frame.dscAuswahl.DataSet = DataModule2.tblPersonen6,
    'Ein leeres Schnellfilterfeld behaelt den gemeinsamen Table9');
  CheckEquals(DataModule2.tblPersonen6.RecordCount,
    frame.dscAuswahl.DataSet.RecordCount,
    'Ohne Schnellfilter werden keine Daten dupliziert');
  Check(frame.dbgPersonen.DataSource = frame.dscAuswahl,
    'Grid bindet an lokale Quelle statt DataSource9');
  CheckEquals(68, frame.panFilter.Height,
    'Filter-Panel enthaelt Suchzeile und separaten Schnellfilter');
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
  CheckEquals(9, Form3.ComponentCount, 'Form3 hat weiter 9 Komponenten');
  Check(Assigned(Form3.edtNameOderNummer), 'Erstes Edit bleibt in Form3');
  Check(Assigned(Form3.btnSuchen), 'suchen-Button bleibt in Form3');
end;

procedure TAuswahlHostTests.TestForm3Suche;
var
  AltIndex, AltName, AltVorname: string;
  AltNummer, AltSuchnummer: Integer;
begin
  AltIndex := DataModule2.tblPersonen6.IndexName;
  AltNummer := DataModule2.tblPersonen6Nummer.AsInteger;
  AltSuchnummer := gIntWert14;
  AltName := Form3.edtNameOderNummer.Text;
  AltVorname := Form3.edtVornamen.Text;
  try
    Form3.edtNameOderNummer.Text := '1';
    Form3.btnSuchenClick(nil);
    CheckEquals(1, DataModule2.tblPersonen6Nummer.AsInteger);
    CheckEquals('', DataModule2.tblPersonen6.IndexName);
    Form3.edtNameOderNummer.Text := 'care';
    Form3.edtVornamen.Text := 'joe';
    Form3.btnSuchenClick(nil);
    CheckEquals('geba', DataModule2.tblPersonen6.IndexName);
    Check(SameText(DataModule2.tblPersonen6Name.AsString, 'CARE'));
    Form3.edtNameOderNummer.Text := '1';
    Form3.edtNameOderNummerExit(nil);
    CheckEquals(1, gIntWert14);
    CheckEquals(1, DataModule2.tblPersonen6Nummer.AsInteger);
    CheckEquals('', DataModule2.tblPersonen6.IndexName);
  finally
    gIntWert14 := AltSuchnummer;
    Form3.edtNameOderNummer.Text := AltName;
    Form3.edtVornamen.Text := AltVorname;
    DataModule2.tblPersonen6.IndexName := '';
    DataModule2.tblPersonen6.FindKey([AltNummer]);
    DataModule2.tblPersonen6.IndexName := AltIndex;
  end;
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
  CheckEquals(1, DataModule2.tblPersonen6Nummer.AsInteger,
    'Nummernsuche positioniert den Suchcursor');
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
  Form1.AuswahlBuchstabe(nil, Ord('C'));
  CheckEquals('C', UpperCase(Copy(DataModule2.tblPersonen6Name.AsString, 1, 1)),
    'Buchstabensuche positioniert im aktuellen Namensindex');
  auftrag.Nummer := DataModule2.tblPersonen6Nummer.AsInteger;
  Form1.AuswahlBuchstabe(nil, Ord('?'));
  CheckEquals(auftrag.Nummer, DataModule2.tblPersonen6Nummer.AsInteger,
    'Nichtbuchstaben veraendern die Position nicht');
end;

procedure TAuswahlHostTests.TestOrtScanErhaeltAuswahlUndLiefertSnapshots;
var
  Vorschlaege, Verwendet: TStringList;
  AuswahlNummer, PersonNummer, I: Integer;
  AuswahlIndex, AuswahlFilter: string;
  AlteSeite: TTabSheet;
begin
  AlteSeite := Form1.pagWert1.ActivePage;
  Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
  AuswahlNummer := DataModule2.tblPersonen6Nummer.AsInteger;
  PersonNummer := DataModule2.tblPersonenNummer.AsInteger;
  AuswahlIndex := DataModule2.tblPersonen6.IndexName;
  AuswahlFilter := DataModule2.tblPersonen6.Filter;
  Vorschlaege := TStringList.Create;
  Verwendet := TStringList.Create;
  try
    Verwendet.Add('Testort ausserhalb der Liste');
    DataModule2.StarteOrtsvorschlaege;
    DataModule2.PausiereOrtsvorschlaege(True);
    DataModule2.VerarbeiteOrtsvorschlaege;
    DataModule2.OrtsvorschlagSnapshot('', Verwendet, Vorschlaege);
    CheckEquals(1, Vorschlaege.Count);
    CheckEquals(Verwendet[0], Vorschlaege[0]);
    Check(not DataModule2.OrtsvorschlaegeFertig);

    DataModule2.PausiereOrtsvorschlaege(False);
    I := 0;
    while not DataModule2.OrtsvorschlaegeFertig do
    begin
      DataModule2.VerarbeiteOrtsvorschlaege;
      DataModule2.OrtsvorschlagSnapshot('', nil, Vorschlaege);
      Inc(I);
      if I > 1000 then Fail('Ortsberechnung wurde nicht beendet');
    end;
    Check(Vorschlaege.Count > 0, 'Fixture liefert Ortsvorschlaege');
    CheckEquals(AuswahlNummer, DataModule2.tblPersonen6Nummer.AsInteger);
    CheckEquals(PersonNummer, DataModule2.tblPersonenNummer.AsInteger);
    CheckEquals(AuswahlIndex, DataModule2.tblPersonen6.IndexName);
    CheckEquals(AuswahlFilter, DataModule2.tblPersonen6.Filter);
  finally
    DataModule2.StoppeOrtsvorschlaege;
    Form1.pagWert1.ActivePage := AlteSeite;
    Verwendet.Free;
    Vorschlaege.Free;
  end;
end;

procedure TAuswahlHostTests.TestAuswahlTabPausiertUndSetztOrtScanFort;
var
  AlteSeite: TTabSheet;
  Vorschlaege: TStringList;
  I: Integer;
begin
  AlteSeite := Form1.pagWert1.ActivePage;
  Vorschlaege := TStringList.Create;
  try
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
    DataModule2.StarteOrtsvorschlaege;
    Form1.pagWert1.ActivePage := Form1.tabAuswahl;
    DataModule2.VerarbeiteOrtsvorschlaege;
    DataModule2.OrtsvorschlagSnapshot('', nil, Vorschlaege);
    CheckEquals(0, Vorschlaege.Count, 'Auswahl pausiert den Scan');
    Check(not DataModule2.OrtsvorschlaegeFertig);
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
    I := 0;
    while not DataModule2.OrtsvorschlaegeFertig do
    begin
      DataModule2.VerarbeiteOrtsvorschlaege;
      Inc(I);
      if I > 1000 then Fail('Ortsberechnung nach Tabwechsel pausiert geblieben');
    end;
    DataModule2.OrtsvorschlagSnapshot('', nil, Vorschlaege);
    Check(Vorschlaege.Count > 0, 'Scan wurde nach dem Tabwechsel fortgesetzt');
  finally
    Form1.pagWert1.ActivePage := AlteSeite;
    DataModule2.StoppeOrtsvorschlaege;
    DataModule2.StarteOrtsvorschlaege;
    Vorschlaege.Free;
  end;
end;

initialization
  RegisterTest(TAuswahlHostTests.Suite);
end.
