unit TestEheFrame;

{ Frame-Gates des Ehe-Tabs (W3-Zielarchitektur): echtes Frame-DFM ohne BDE
  und ohne Produktivdaten. Prueft Struktur, Titel, die gefixten
  Partnerzeilen, lokale DB-Bindungen und die View->Host-Aktionen. }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, ExtCtrls,
  Grids, DB, DBClient, DBCtrls, AHNEhe, AHNEheVM, AHNEheSignale, AHNWinModel, AHNEheDaten;

type
  TEheFrameTests = class(TTestCase)
  private
    FHost: TForm;
    FFrame: TEheFrame;
    procedure PruefeDBEdit(AEdit: TDBEdit; const AFeld: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestFrameDfmUndControlAnzahl;
    procedure TestLokaleDfmDatenbindungen;
    procedure TestVerbindungsEintraege;
    procedure TestVerbindungsartSpeicherauftrag;
    procedure TestOriginalCaptions;
    procedure TestSetzeTitel;
    procedure TestSetzeZeilen;
    procedure TestSetzeZeilenLeertAlteZeilen;
    procedure TestAktionMeldungen;
    procedure TestOrtsExitsGehoerenDemFrame;
    procedure TestDatumsExitsAktualisierenWochentagImFrame;
    procedure TestPartnerAuswahl;
    procedure TestVerbindeViewModel;
  end;

implementation

type
  TEheVerbindungProbe = class
    Anzahl: Integer;
    Wert: string;
    Feld: TField;
    NachErstemAuftrag: TDataSet;
    procedure Speichern(AFeld: TField; const AWert: string);
  end;

  TEheortProbe = class
    Anzahl: Integer;
    LetzteCombo: TObject;
    LetzterText: string;
    function Abschliessen(Sender: TObject): Boolean;
    procedure Speichern(AFeld: TField; const AOrt: string;
      AUnveraendert: Boolean);
  end;

  TEheWochentagProbe = class
    Anzahl: Integer;
    LetztesDatum: TAHNEheDatum;
    function Abfragen(ADatum: TAHNEheDatum): string;
  end;

  TEheAktionenProbe = class(TInterfacedObject, IEheAktionen)
  public
    Anzahl, PartnerNummer: Integer;
    FeldAktionen: array[TEheAktion] of Integer;
    procedure VerbindungAuswaehlen(APartnerNummer: Integer);
    procedure EheFeldVerlassen(AAktion: TEheAktion);
  end;

procedure TEheVerbindungProbe.Speichern(AFeld: TField; const AWert: string);
begin
  Inc(Anzahl);
  Wert := AWert;
  Feld := AFeld;
  if (Anzahl = 1) and Assigned(NachErstemAuftrag) then
  begin
    NachErstemAuftrag.Edit;
    NachErstemAuftrag.FieldByName('Verbind').AsString := 'andere Bez';
    NachErstemAuftrag.Post;
  end;
end;

function TEheortProbe.Abschliessen(Sender: TObject): Boolean;
begin
  LetzteCombo := Sender;
  Result := True;
end;

procedure TEheortProbe.Speichern(AFeld: TField; const AOrt: string;
  AUnveraendert: Boolean);
begin
  Inc(Anzahl);
  LetzterText := AOrt;
  if not AUnveraendert then
    raise Exception.Create('Eingabezustand nicht weitergegeben');
end;

function TEheWochentagProbe.Abfragen(ADatum: TAHNEheDatum): string;
begin
  Inc(Anzahl);
  LetztesDatum := ADatum;
  Result := 'Mo';
end;

procedure TEheAktionenProbe.VerbindungAuswaehlen(APartnerNummer: Integer);
begin
  Inc(Anzahl);
  PartnerNummer := APartnerNummer;
end;

procedure TEheAktionenProbe.EheFeldVerlassen(AAktion: TEheAktion);
begin
  Inc(FeldAktionen[AAktion]);
end;

procedure TEheFrameTests.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  { TComboBox.Items braucht ein Parent-Fenster. }
  FHost := TForm.Create(nil);
  FFrame := TEheFrame.Create(FHost);
  FFrame.Parent := FHost;
  FFrame.SetzeVerbindungsEintraege;
end;

procedure TEheFrameTests.TearDown;
begin
  FFrame.Free;
  FHost.Free;
  inherited TearDown;
end;

procedure TEheFrameTests.TestFrameDfmUndControlAnzahl;
begin
  CheckEquals(42, FFrame.ComponentCount,
    'Ehe- und Familiennamenfelder mit DataSources und Warnungsrahmen');
  Check(FFrame.FindComponent('grdPartner') = FFrame.grdPartner);
  CheckNull(FFrame.FindComponent('StringGrid3'));
  CheckNotNull(FFrame.lblWert67, 'Verbindungs-Label');
  CheckNotNull(FFrame.dbeHtag, 'DBEdits');
  CheckNotNull(FFrame.dbcVerbind, 'Verbindungs-Kombo');
  CheckNotNull(FFrame.cmbWert20, 'Ort-Kombo');
  CheckNotNull(FFrame.cmbWert23, 'Quellen-Kombo');
end;

procedure TEheFrameTests.PruefeDBEdit(AEdit: TDBEdit; const AFeld: string);
begin
  Check(AEdit.DataSource = FFrame.dscEhe, AEdit.Name);
  CheckEquals(AFeld, AEdit.DataField, AEdit.Name);
end;

procedure TEheFrameTests.TestLokaleDfmDatenbindungen;
begin
  Check(FFrame.dscEhe.Owner = FFrame);
  CheckNull(FFrame.dscEhe.DataSet, 'DFM ohne externes DataSet');
  Check(FFrame.dbeHtag.DataSource = FFrame.dscEhe);
  CheckEquals('Htag', FFrame.dbeHtag.DataField);
  PruefeDBEdit(FFrame.dbeHmonat, 'Hmonat');
  PruefeDBEdit(FFrame.dbeHjahr, 'Hjahr');
  PruefeDBEdit(FFrame.dbeTrauz, 'Trauz');
  Check(FFrame.dbeSatag.DataSource = FFrame.dscEhe);
  CheckEquals('Satag', FFrame.dbeSatag.DataField);
  PruefeDBEdit(FFrame.dbeSamonat, 'Samonat');
  PruefeDBEdit(FFrame.dbeSajahr, 'Sajahr');
  PruefeDBEdit(FFrame.dbeSatrauz, 'Satrauz');
  Check(FFrame.dbeSchtag.DataSource = FFrame.dscEhe);
  CheckEquals('Schtag', FFrame.dbeSchtag.DataField);
  PruefeDBEdit(FFrame.dbeSchmonat, 'Schmonat');
  PruefeDBEdit(FFrame.dbeSchjahr, 'Schjahr');
  Check(FFrame.dbcVerbind.DataSource = FFrame.dscEhe);
  CheckEquals('Verbind', FFrame.dbcVerbind.DataField);
end;

procedure TEheFrameTests.TestVerbindungsEintraege;
begin
  CheckEquals(4, FFrame.dbcVerbind.Items.Count);
  CheckEquals('Eheschliessung', FFrame.dbcVerbind.Items[0]);
  CheckEquals('andere Beziehung', FFrame.dbcVerbind.Items[3]);
end;

procedure TEheFrameTests.TestVerbindungsartSpeicherauftrag;
var
  Daten: TClientDataSet;
  Quelle: TDataSource;
  Probe: TEheVerbindungProbe;
begin
  Daten := TClientDataSet.Create(nil);
  Quelle := TDataSource.Create(nil);
  Probe := TEheVerbindungProbe.Create;
  try
    Daten.FieldDefs.Add('Verbind', ftString, 40);
    Daten.CreateDataSet;
    Daten.Append;
    Daten.FieldByName('Verbind').AsString := 'Eheschl';
    Daten.Post;
    Quelle.DataSet := Daten;
    FFrame.dbcVerbind.DataSource := Quelle;
    FFrame.SetzeVerbindungsartSpeichern(Probe.Speichern);
    FFrame.VerbindExit(FFrame.dbcVerbind);
    CheckEquals(1, Probe.Anzahl);
    CheckEquals('Eheschliessung', Probe.Wert);
    Check(Probe.Feld = Daten.FieldByName('Verbind'),
      'Speicherauftrag verwendet das Feld der Control-Datenquelle');
    CheckEquals('Eheschl', Daten.FieldByName('Verbind').AsString,
      'Der Frame schreibt nicht selbst in das Dataset');
    Daten.Edit;
    Daten.FieldByName('Verbind').AsString := 'Verlobung';
    FFrame.VerbindExit(FFrame.dbcVerbind);
    CheckEquals(1, Probe.Anzahl, 'Ohne Treffer kein Speicherauftrag');
    Check(Daten.State = dsEdit, 'Ein offener Edit bleibt erhalten');
    Daten.FieldByName('Verbind').AsString := 'Eheschl';
    Daten.Post;
    Probe.Anzahl := 0;
    Probe.NachErstemAuftrag := Daten;
    FFrame.VerbindExit(FFrame.dbcVerbind);
    CheckEquals(2, Probe.Anzahl, 'Nach dem ersten Auftrag wird erneut gelesen');
    CheckEquals('andere Beziehung', Probe.Wert);
  finally
    FFrame.SetzeVerbindungsartSpeichern(nil);
    FFrame.dbcVerbind.DataSource := FFrame.dscEhe;
    Probe.Free;
    Quelle.Free;
    Daten.Free;
  end;
end;

procedure TEheFrameTests.TestOriginalCaptions;
begin
  CheckEquals('Art der Verbindung', FFrame.lblArtderVerbindung.Caption);
  CheckEquals('Kirche:', FFrame.lblKirche.Caption);
  CheckEquals('Standesamt:', FFrame.lblStandesamt.Caption);
  CheckEquals('Scheidung (Trennung)', FFrame.lblScheidungTrennung.Caption);
  CheckEquals('Trauzeugen', FFrame.lblTrauzeugen.Caption);
  CheckEquals('Quelle', FFrame.lblQuelle.Caption);
end;

procedure TEheFrameTests.TestSetzeTitel;
begin
  FFrame.SetzeTitel('Verbindung(en) von : Mustermann Max');
  CheckEquals('Verbindung(en) von : Mustermann Max', FFrame.lblWert67.Caption);
end;

procedure TEheFrameTests.TestSetzeZeilen;
var
  zeilen: TEheZeilen;
begin
  SetLength(zeilen, 1);
  zeilen[0].Spalte[0] := '     12';
  zeilen[0].Spalte[1] := 'Meier Hans';
  zeilen[0].Spalte[2] := 'J';
  zeilen[0].Spalte[3] := '';
  zeilen[0].Spalte[4] := 'oo';
  FFrame.SetzeZeilen(zeilen);
  CheckEquals(1, FFrame.grdPartner.RowCount);
  CheckEquals('     12', FFrame.grdPartner.Cells[0, 0]);
  CheckEquals('Meier Hans', FFrame.grdPartner.Cells[1, 0]);
  CheckEquals('oo', FFrame.grdPartner.Cells[4, 0]);
end;

procedure TEheFrameTests.TestSetzeZeilenLeertAlteZeilen;
var
  zeilen: TEheZeilen;
begin
  SetLength(zeilen, 2);
  zeilen[0].Spalte[0] := '1';
  zeilen[1].Spalte[0] := '2';
  FFrame.SetzeZeilen(zeilen);
  CheckEquals(2, FFrame.grdPartner.RowCount);
  SetLength(zeilen, 1);
  zeilen[0].Spalte[0] := '9';
  FFrame.SetzeZeilen(zeilen);
  CheckEquals(1, FFrame.grdPartner.RowCount);
  CheckEquals('9', FFrame.grdPartner.Cells[0, 0]);
  CheckEquals('', FFrame.grdPartner.Cells[0, 1]);
end;

procedure TEheFrameTests.TestAktionMeldungen;
var
  probe: TEheAktionenProbe;
  aktionen: IEheAktionen;
begin
  probe := TEheAktionenProbe.Create;
  aktionen := probe;
  FFrame.SetzeEheAktionen(aktionen);
  FFrame.HjahrExit(FFrame.dbeHjahr);
  FFrame.SajahrExit(FFrame.dbeSajahr);
  FFrame.SchjahrExit(FFrame.dbeSchjahr);
  FFrame.VerbindExit(FFrame.dbcVerbind);
  FFrame.HeiratsortExit(FFrame.cmbWert20);
  FFrame.StandesamtortExit(FFrame.cmbWert21);
  FFrame.ScheidungsortExit(FFrame.cmbWert22);
  FFrame.HeiratsquelleExit(FFrame.cmbWert23);
  FFrame.StandesamtsquelleExit(FFrame.cmbWert24);
  FFrame.ScheidungsquelleExit(FFrame.cmbWert25);
  CheckEquals(1, probe.FeldAktionen[eaHeiratsquelleExit]);
  CheckEquals(1, probe.FeldAktionen[eaStandesamtsquelleExit]);
  CheckEquals(1, probe.FeldAktionen[eaScheidungsquelleExit]);
end;

procedure TEheFrameTests.TestOrtsExitsGehoerenDemFrame;
var
  Probe: TEheortProbe;
  Kombos: array[0..2] of TDBComboBox;
  I: Integer;
begin
  Probe := TEheortProbe.Create;
  try
    FFrame.SetzeEheortAktionen(Probe.Abschliessen, Probe.Speichern);
    Kombos[0] := FFrame.cmbWert20;
    Kombos[1] := FFrame.cmbWert21;
    Kombos[2] := FFrame.cmbWert22;
    for I := 0 to 2 do
    begin
      Check(Assigned(Kombos[I].OnExit));
      Check(TMethod(Kombos[I].OnExit).Data = FFrame);
      Kombos[I].Text := 'Ort ' + IntToStr(I);
      Kombos[I].OnExit(Kombos[I]);
      CheckEquals(I + 1, Probe.Anzahl);
      Check(Probe.LetzteCombo = Kombos[I]);
      CheckEquals('Ort ' + IntToStr(I), Probe.LetzterText);
    end;
  finally
    FFrame.SetzeEheortAktionen(nil, nil);
    Probe.Free;
  end;
end;

procedure TEheFrameTests.TestDatumsExitsAktualisierenWochentagImFrame;
var
  probe: TEheWochentagProbe;
begin
  probe := TEheWochentagProbe.Create;
  try
    FFrame.SetzeWochentagAbfrage(probe.Abfragen);
    Check(Assigned(FFrame.dbeHjahr.OnExit));
    Check(TMethod(FFrame.dbeHjahr.OnExit).Data = FFrame);
    FFrame.dbeHjahr.OnExit(FFrame.dbeHjahr);
    CheckEquals(1, probe.Anzahl);
    CheckEquals(Ord(aedKirchlich), Ord(probe.LetztesDatum));
    CheckEquals('Mo', FFrame.lblWochentagKirchlich.Caption);
    Check(FFrame.lblWochentagKirchlich.Visible);

    FFrame.dbeSajahr.OnExit(FFrame.dbeSajahr);
    CheckEquals(2, probe.Anzahl);
    CheckEquals(Ord(aedStandesamt), Ord(probe.LetztesDatum));
    CheckEquals('Mo', FFrame.lblWochentagStandesamt.Caption);

    FFrame.dbeSchjahr.OnExit(FFrame.dbeSchjahr);
    CheckEquals(3, probe.Anzahl);
    CheckEquals(Ord(aedTrennung), Ord(probe.LetztesDatum));
    CheckEquals('Mo', FFrame.lblWochentagTrennung.Caption);
  finally
    probe.Free;
  end;
end;

procedure TEheFrameTests.TestPartnerAuswahl;
var
  probe: TEheAktionenProbe;
  aktionen: IEheAktionen;
  zeilen: TEheZeilen;
  vm: TEheViewModel;
begin
  Check(Assigned(FFrame.grdPartner.OnClick), 'DFM-Klick verdrahtet');
  FFrame.grdPartner.Cells[0, 0] := '  17';
  FFrame.grdPartner.OnClick(FFrame.grdPartner); { noch ohne Host }
  probe := TEheAktionenProbe.Create;
  aktionen := probe;
  FFrame.SetzeEheAktionen(aktionen);
  vm := TEheViewModel.Create(0);
  FFrame.VerbindeViewModel(vm);
  SetLength(zeilen, 2);
  vm.ZeilenEingetroffen(nil, zeilen);
  FFrame.grdPartner.Row := 1;
  FFrame.grdPartner.Cells[0, 1] := '17';
  FFrame.grdPartner.OnClick(FFrame.grdPartner);
  CheckEquals(0, probe.Anzahl, 'keine Auswahl ohne gebundene Partnernummer');
  zeilen[1].Nummer := 42;
  vm.ZeilenEingetroffen(nil, zeilen);
  FFrame.grdPartner.Row := 1;
  FFrame.grdPartner.Cells[0, 1] := 'manipuliert';
  FFrame.grdPartner.OnClick(FFrame.grdPartner);
  CheckEquals(1, probe.Anzahl);
  CheckEquals(42, probe.PartnerNummer, 'Schluessel der ausgewaehlten Zeile');
  FFrame.SetzeEheAktionen(nil);
  FFrame.grdPartner.OnClick(FFrame.grdPartner);
  CheckEquals(1, probe.Anzahl, 'nach Trennung kein weiterer Aufruf');
end;

procedure TEheFrameTests.TestVerbindeViewModel;
var
  vm: TEheViewModel;
begin
  vm := TEheViewModel.Create(0);
  FFrame.VerbindeViewModel(vm);
  try
    Check(FFrame.VM = vm, 'Frame besitzt das VM');
    vm.AktionTexte.Melden(Self, 'Verbindung(en) von : Meyer Anna');
    CheckEquals('Verbindung(en) von : Meyer Anna', FFrame.lblWert67.Caption);
    vm.AktionZeilen.Melden(Self, nil);
  finally
    { Der Frame besitzt das VM - nicht zusaetzlich vm.Free aufrufen. }
    FFrame.VerbindeViewModel(nil);
  end;
end;

initialization
  RegisterTest(TEheFrameTests.Suite);
end.
