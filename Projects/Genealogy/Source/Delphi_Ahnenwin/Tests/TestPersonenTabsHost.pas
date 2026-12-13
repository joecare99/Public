unit TestPersonenTabsHost;

{ Golden-Gate auf der M12-Kopie. Die Personen-Frames haben lokale DataSources;
  der Details-Entwurf bleibt fluechtig und aendert Table1 nicht. }

interface

uses
  SysUtils, Classes, Controls, DB, DBTables, DBCtrls, TestFramework, AHNHauptfenster,
  AHNDatenmodul, AHNGlobals, AHNBearbeiten, AHNDetails,
  AHNPersonenEntwurfVM;

type
  TPersonenTabsHostTests = class(TTestCase)
  private
    procedure PruefeLokaleDatenquelle(AControl: TComponent;
      AQuelle: TDataSource);
    procedure FehlerBeimPartnerInsert(Sender: TDataSet);
  published
    procedure TestFramesBesitzenDieControls;
    procedure TestTabEreignisseUndFokusBleibenErhalten;
    procedure TestPersonenFramesVerwendenLokaleDataSources;
    procedure TestFramesBesitzenUnabhaengigePersonenDatenquellen;
    procedure TestDetailsEntwurfSchaltetBindingsFluechtigUndZurueck;
    procedure TestPersonenentwurfBestaetigtErzeugtPersonUndBeziehung;
    procedure TestPersonenentwurfCommitFehlerRaeumtRollbackAuf;
    procedure TestBearbeitenBildwechselMeldetAenderung;
    procedure TestDetailsVerwendetBestehendeFeldHandler;
  end;

implementation

var
  EntwurfBeimPartnerPostAktiv: Boolean;

procedure TPersonenTabsHostTests.TestFramesBesitzenDieControls;
begin
  Check(Form1.BearbeitenFrame.Parent = Form1.TabSheet2);
  Check(Form1.DetailsFrame.Parent = Form1.TabSheet3);
  CheckEquals(1, Form1.TabSheet2.ControlCount);
  CheckEquals(1, Form1.TabSheet3.ControlCount);
  CheckEquals(792, Form1.BearbeitenFrame.Width);
  CheckEquals(500, Form1.BearbeitenFrame.Height);
  CheckEquals(792, Form1.DetailsFrame.Width);
  CheckEquals(500, Form1.DetailsFrame.Height);
  CheckEquals(0, Form1.BearbeitenFrame.TabOrder,
    'Frame erhaelt TabOrder des frueheren ersten Controls');
  CheckEquals(0, Form1.DetailsFrame.TabOrder,
    'Frame erhaelt TabOrder des frueheren ersten Controls');
  Check(Form1.DBEdit2 = Form1.BearbeitenFrame.DBEdit2, 'Legacy-Alias');
  Check(Form1.DBEdit32 = Form1.DetailsFrame.DBEdit32, 'Legacy-Alias');
  Check(Form1.Image1.Owner = Form1.BearbeitenFrame, 'Bild bleibt fuer Galerie erreichbar');
  Check(Form1.DBEdit2.Owner = Form1.BearbeitenFrame);
  Check(Form1.DBEdit32.Owner = Form1.DetailsFrame);
  Check(Form1.DetailsFrame.ComboBox5.Parent = Form1.DetailsFrame.Panel1);
  Check(Form1.StringGrid1.PopupMenu = Form1.PopupMenu1);
  Check(Form1.StringGrid2.PopupMenu = Form1.PopupMenu2);
  Check(Form1.Edit1.PopupMenu = Form1.PopupMenu3);
  Check(Form1.Edit2.PopupMenu = Form1.PopupMenu4);
end;

procedure TPersonenTabsHostTests.TestTabEreignisseUndFokusBleibenErhalten;
var
  enterBearbeiten, exitBearbeiten, showBearbeiten: TNotifyEvent;
  enterDetails, exitDetails: TNotifyEvent;
begin
  CheckEquals('Bearbeiten', Form1.TabSheet2.Caption);
  CheckEquals('Details', Form1.TabSheet3.Caption);
  enterBearbeiten := Form1.TabSheet2Enter;
  exitBearbeiten := Form1.TabSheet2Exit;
  showBearbeiten := Form1.TabSheet2Show;
  enterDetails := Form1.TabSheet3Enter;
  exitDetails := Form1.TabSheet3Exit;
  Check(TMethod(Form1.TabSheet2.OnEnter).Code = TMethod(enterBearbeiten).Code);
  Check(TMethod(Form1.TabSheet2.OnExit).Code = TMethod(exitBearbeiten).Code);
  Check(TMethod(Form1.TabSheet2.OnShow).Code = TMethod(showBearbeiten).Code);
  Check(TMethod(Form1.TabSheet3.OnEnter).Code = TMethod(enterDetails).Code);
  Check(TMethod(Form1.TabSheet3.OnExit).Code = TMethod(exitDetails).Code);
  Check(Form1.DBNavigator1.TabOrder = 1);
  Check(Form1.DBEdit2.TabOrder = 2);
  Check(Form1.DetailsFrame.ComboBox5.TabOrder = 0);
  Check(Form1.DBEdit32.TabOrder = 4);
end;

procedure TPersonenTabsHostTests.TestPersonenFramesVerwendenLokaleDataSources;
begin
  Check(Form1.DBEdit2.DataSource = Form1.BearbeitenFrame.dscBearbeitenPerson);
  Check(Form1.DBNavigator1.DataSource = Form1.BearbeitenFrame.dscBearbeitenPerson);
  Check(Assigned(Form1.DBNavigator1.BeforeAction));
  Check(Assigned(Form1.DBNavigator1.OnClick));
  Check(Form1.DBText1.Field = DataModule2.Table1Nummer);
  Check(Form1.DBEdit32.DataSource = Form1.DetailsFrame.dscDetailsPerson);
  Check(Form1.DBText2.Field = DataModule2.Table1Nummer);
  CheckEquals('Beruf', Form1.DBEdit32.DataField);
end;

procedure TPersonenTabsHostTests.TestFramesBesitzenUnabhaengigePersonenDatenquellen;
begin
  Check(Assigned(Form1.BearbeitenFrame.dscBearbeitenPerson));
  Check(Assigned(Form1.DetailsFrame.dscDetailsPerson));
  Check(Form1.BearbeitenFrame.dscBearbeitenPerson <>
    Form1.DetailsFrame.dscDetailsPerson,
    'Die Frames teilen nicht mehr dasselbe TDataSource-Objekt');
  Check(Form1.BearbeitenFrame.dscBearbeitenPerson.DataSet = DataModule2.Table1);
  Check(Form1.DetailsFrame.dscDetailsPerson.DataSet = DataModule2.Table1);
  Check(Form1.DBEdit2.DataSource <> Form1.DBEdit32.DataSource);

  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBText1,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBNavigator1,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit2,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit3,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit5,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit6,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit7,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit8,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit9,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit10,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit12,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit13,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit14,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit16,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit17,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit18,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit20,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit21,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit22,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit4,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBCheckBox1,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBEdit69,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBComboBox2,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.DBComboBox3,
    Form1.BearbeitenFrame.dscBearbeitenPerson);

  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBText2,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit25,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit57,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit56,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit55,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit60,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit52,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit51,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit50,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit59,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit49,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit48,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit47,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit44,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit43,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit42,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit26,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit40,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBComboBox7,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBCheckBox2,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit31,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit32,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit33,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.DBEdit19,
    Form1.DetailsFrame.dscDetailsPerson);
end;

procedure TPersonenTabsHostTests.TestDetailsEntwurfSchaltetBindingsFluechtigUndZurueck;
var
  alteNummer: Integer;
  alterStatus: TDataSetState;
  alterBeruf: string;
begin
  alteNummer := DataModule2.Table1Nummer.AsInteger;
  alterStatus := DataModule2.Table1.State;
  alterBeruf := DataModule2.Table1Beruf.AsString;
  Check(alteNummer > 0, 'Golden-Fixture hat eine aktuelle Person');
  try
    Form1.DetailsFrame.BeginnePersonenEntwurf(alteNummer, npbVater,
      DataModule2.Table1Geschlecht.AsString,
      DataModule2.Table1Vater.AsInteger, DataModule2.Table1Mutter.AsInteger);
    Check(Form1.DetailsFrame.PersonenEntwurfAktiv);
    Check(Form1.DetailsFrame.DBEdit32.DataSource =
      Form1.DetailsFrame.dscPersonenEntwurf);
    Check(Form1.DetailsFrame.DBEdit32.DataSource.DataSet =
      Form1.DetailsFrame.PersonenEntwurf.Dataset);
    CheckEquals(alteNummer, DataModule2.Table1Nummer.AsInteger);
    Check(DataModule2.Table1.State = alterStatus);

    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Beruf').AsString :=
      'Nur im Entwurf';
    Form1.DetailsFrame.VerwerfePersonenEntwurf;

    Check(not Form1.DetailsFrame.PersonenEntwurfAktiv);
    CheckEquals(0, Form1.DetailsFrame.PersonenEntwurf.Dataset.RecordCount);
    Check(Form1.DetailsFrame.DBEdit32.DataSource =
      Form1.DetailsFrame.dscDetailsPerson);
    CheckEquals(alteNummer, DataModule2.Table1Nummer.AsInteger);
    CheckEquals(alterBeruf, DataModule2.Table1Beruf.AsString);
    Check(DataModule2.Table1.State = alterStatus);
  finally
    if Form1.DetailsFrame.PersonenEntwurfAktiv then
      Form1.DetailsFrame.VerwerfePersonenEntwurf;
  end;
end;

procedure TPersonenTabsHostTests.TestPersonenentwurfBestaetigtErzeugtPersonUndBeziehung;
var
  bezugNummer, neueNummer, alteMaxNummer: Integer;
  alterVater: Integer;
  personenSchonOffen, nummernSchonOffen: Boolean;
begin
  neueNummer := 0;
  personenSchonOffen := DataModule2.Table1.Active;
  nummernSchonOffen := DataModule2.Table4.Active;
  if not personenSchonOffen then
    DataModule2.Table1.Open;
  if not nummernSchonOffen and not DataModule2.Table4.Active then
    DataModule2.Table4.Open;
  bezugNummer := DataModule2.Table1Nummer.AsInteger;
  Check(bezugNummer > 0, 'Golden fixture current person has a positive number');
  alteMaxNummer := DataModule2.Table1Nummer.AsInteger;
  DataModule2.Table1.Last;
  if DataModule2.Table1Nummer.AsInteger > alteMaxNummer then
    alteMaxNummer := DataModule2.Table1Nummer.AsInteger;
  DataModule2.Table1.FindKey([bezugNummer]);
  alterVater := DataModule2.Table1Vater.AsInteger;

  try
    Form1.DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbVater);
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Name').AsString :=
      'Golden-Entwurf';
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Vornamen').AsString :=
      'Test';
    neueNummer := Form1.DetailsFrame.BestaetigePersonenEntwurf;

    Check(neueNummer > alteMaxNummer,
      'Neue Person erhaelt eine bisher unbenutzte Nummer');
    CheckEquals(0, Form1.DetailsFrame.PersonenEntwurf.Dataset.RecordCount,
      'Entwurfsdataset nach erfolgreichem Commit geleert');
    Check(not Form1.DetailsFrame.PersonenEntwurfAktiv,
      'Entwurf nach erfolgreichem Commit geschlossen');
    Check(DataModule2.Table1.FindKey([neueNummer]),
      'neuer BDE-Datensatz mit vergebener Nummer auffindbar');
    CheckEquals('Golden-Entwurf', DataModule2.Table1Name.AsString,
      'Nachname persistent');
    CheckEquals('Test', DataModule2.Table1Vornamen.AsString,
      'Vorname persistent');
    CheckEquals('m', DataModule2.Table1Geschlecht.AsString,
      'Vater bekommt Maenner-Kennung');
    CheckEquals(0, DataModule2.Table1Vater.AsInteger,
      'Ein neuer Vater erhaelt selbst keinen zusaetzlichen Vaterverweis');
    Check(DataModule2.Table1.FindKey([bezugNummer]),
      'Bezugsperson nach Commit wieder auffindbar');
    CheckEquals(neueNummer, DataModule2.Table1Vater.AsInteger,
      'Die Bezugsperson zeigt nach Bestaetigung auf den neuen Vater');
  finally
    { Der Fixture-Test schreibt ausschliesslich in seine Temp-Kopie und stellt
      den fachlichen Zustand fuer die folgenden Golden-Tests wieder her. }
    if DataModule2.Table1.FindKey([bezugNummer]) then
    begin
      DataModule2.Table1.Edit;
      DataModule2.Table1Vater.AsInteger := alterVater;
      DataModule2.Table1.Post;
    end;
    if (neueNummer > 0) and DataModule2.Table1.FindKey([neueNummer]) then
      DataModule2.Table1.Delete;
    DataModule2.Table4.Open;
    DataModule2.Table4.IndexName := '';
    if (neueNummer > 0) and not DataModule2.Table4.FindKey([neueNummer]) then
    begin
      DataModule2.Table4.Append;
      DataModule2.Table4Num.AsInteger := neueNummer;
      DataModule2.Table4.Post;
    end;
    DataModule2.Table1.IndexName := '';
    if DataModule2.Table1.Active then
      DataModule2.Table1.FindKey([bezugNummer]);
    if not nummernSchonOffen then
      DataModule2.Table4.Close;
    if not personenSchonOffen then
      DataModule2.Table1.Close;
    gIntWert120 := alteMaxNummer;
  end;
end;

procedure TPersonenTabsHostTests.FehlerBeimPartnerInsert(Sender: TDataSet);
begin
  EntwurfBeimPartnerPostAktiv := Form1.DetailsFrame.PersonenEntwurfAktiv;
  raise Exception.Create('Golden-Partner-Insert-Fehler');
end;

procedure TPersonenTabsHostTests.TestPersonenentwurfCommitFehlerRaeumtRollbackAuf;
var
  bezugNummer, maxNummer, reservierteNummer: Integer;
  transaktion: TDatabase;
  nummernSchonOffen: Boolean;
  vorherigerNummernZaehler, vorherigerHoechstZaehler: Integer;
  altesBeforePost: TDataSetNotifyEvent;
  alterTable5Index: string;
  alterTable5MasterSource: TDataSource;
  commitTable5Index: string;
  commitTable5MasterSource: TDataSource;
begin
  EntwurfBeimPartnerPostAktiv := False;
  vorherigerNummernZaehler := gIntWert16;
  vorherigerHoechstZaehler := gIntWert120;
  nummernSchonOffen := DataModule2.Table4.Active;
  if not DataModule2.Table4.Active then
    DataModule2.Table4.Open;
  bezugNummer := DataModule2.Table1Nummer.AsInteger;
  maxNummer := bezugNummer;
  DataModule2.Table1.Last;
  if DataModule2.Table1Nummer.AsInteger > maxNummer then
    maxNummer := DataModule2.Table1Nummer.AsInteger;
  DataModule2.Table1.IndexName := '';
  Check(DataModule2.Table1.FindKey([bezugNummer]),
    'Bezugsperson fuer Rollback-Probe vorhanden');

  reservierteNummer := maxNummer + 1;
  DataModule2.Table4.IndexName := '';
  while DataModule2.Table4.FindKey([reservierteNummer]) do
    Inc(reservierteNummer);
  transaktion := DataModule2.Table1.OpenDatabase;
  try
    transaktion.TransIsolation := tiDirtyRead;
    transaktion.StartTransaction;
    DataModule2.Table1.Append;
    DataModule2.Table1Nummer.AsInteger := reservierteNummer;
    DataModule2.Table1Name.AsString := 'Vorhandener-Insert';
    DataModule2.Table1.Post;
    Check(DataModule2.Table1.FindKey([reservierteNummer]),
      'Probe-Person wurde innerhalb der Transaktion angelegt');
    DataModule2.Table1.Close;
    transaktion.Rollback;
    DataModule2.Table1.Open;
    DataModule2.Table1.IndexName := '';
    Check(not DataModule2.Table1.FindKey([reservierteNummer]),
      'Rollback entfernt den vor Commit eingefuegten Datensatz');
  finally
    if transaktion.InTransaction then
      transaktion.Rollback;
    DataModule2.Table1.CloseDatabase(transaktion);
    DataModule2.Table1.IndexName := '';
    Check(DataModule2.Table1.FindKey([bezugNummer]),
      'Bezugsperson nach Rollback-Probe vorhanden');
    if not nummernSchonOffen then
      DataModule2.Table4.Close;
  end;

  { Deterministischer Fehler genau beim Partner-Post, nachdem die Person
    innerhalb derselben Transaktion bereits gepostet wurde. }
  altesBeforePost := DataModule2.Table5.BeforePost;
  alterTable5Index := DataModule2.Table5.IndexName;
  alterTable5MasterSource := DataModule2.Table5.MasterSource;
  DataModule2.Table5.MasterSource := nil;
  DataModule2.Table5.IndexName := '';
  commitTable5Index := DataModule2.Table5.IndexName;
  commitTable5MasterSource := DataModule2.Table5.MasterSource;
  DataModule2.Table5.BeforePost := FehlerBeimPartnerInsert;
  try
    Form1.DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbPartnerFrau);
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Name').AsString :=
      'Rollback-Partner';
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Vornamen').AsString :=
      'Test';
    try
      Form1.DetailsFrame.BestaetigePersonenEntwurf;
      Fail('Der injizierte Fehler beim Partner-Insert wurde verschluckt');
    except
      on E: Exception do
        Check(Pos('Golden-Partner-Insert-Fehler', E.Message) > 0,
          'Der Fehler stammt aus dem Beziehungs-Insert');
    end;
    Check(not DataModule2.Table1.FindKey([reservierteNummer]),
      'Rollback entfernt Person bei spaeterem Beziehungsfehler');
    Check(not DataModule2.Table4.FindKey([reservierteNummer]),
      'Rollback erzeugt keinen neuen Tombstone fuer eine nie bestaetigte Person');
    Check(EntwurfBeimPartnerPostAktiv,
      'Entwurf war beim Partner-Insert aktiv und bleibt bei Fehler erhalten');
    CheckEquals(commitTable5Index, DataModule2.Table5.IndexName,
      'Rollback stellt den Table5-Index vom Beginn des Commitversuchs wieder her');
    Check(DataModule2.Table5.MasterSource = commitTable5MasterSource,
      'Rollback stellt die Table5-MasterSource vom Beginn des Commitversuchs wieder her');
    Check(not (DataModule2.Table1.State in [dsEdit, dsInsert]),
      'Table1 bleibt nach Rollback im Browse-Zustand');
    Check(not (DataModule2.Table5.State in [dsEdit, dsInsert]),
      'Table5 bleibt nach Rollback im Browse-Zustand');
  finally
    Form1.DetailsFrame.VerwerfePersonenEntwurf;
    DataModule2.Table5.BeforePost := altesBeforePost;
    DataModule2.Table5.MasterSource := nil;
    DataModule2.Table5.IndexName := alterTable5Index;
    DataModule2.Table5.MasterSource := alterTable5MasterSource;
    gIntWert16 := vorherigerNummernZaehler;
    gIntWert120 := vorherigerHoechstZaehler;
  end;
end;

procedure TPersonenTabsHostTests.PruefeLokaleDatenquelle(AControl: TComponent;
  AQuelle: TDataSource);
begin
  if AControl is TDBText then
    Check(TDBText(AControl).DataSource = AQuelle, AControl.Name)
  else if AControl is TDBNavigator then
    Check(TDBNavigator(AControl).DataSource = AQuelle, AControl.Name)
  else if AControl is TDBEdit then
    Check(TDBEdit(AControl).DataSource = AQuelle, AControl.Name)
  else if AControl is TDBCheckBox then
    Check(TDBCheckBox(AControl).DataSource = AQuelle, AControl.Name)
  else if AControl is TDBComboBox then
    Check(TDBComboBox(AControl).DataSource = AQuelle, AControl.Name)
  else
    Fail('Unerwarteter databound Control-Typ: ' + AControl.ClassName);
end;

procedure TPersonenTabsHostTests.TestBearbeitenBildwechselMeldetAenderung;
var
  bildPfad, bildName, bildMerker: AnsiString;
begin
  bildPfad := gBildPfad;
  bildName := gStrTextWert1;
  bildMerker := gStrTextWert114;
  try
    gBildPfad := 'Probe';
    gStrTextWert1 := 'Probe';
    gStrTextWert114 := 'Probe';
    Check(Assigned(Form1.DBEdit69.OnChange), 'OnChange muss verdrahtet sein');
    Form1.DBEdit69.OnChange(Form1.DBEdit69);
    CheckEquals('', gBildPfad);
    CheckEquals('', gStrTextWert1);
    CheckEquals('', gStrTextWert114);
  finally
    gBildPfad := bildPfad;
    gStrTextWert1 := bildName;
    gStrTextWert114 := bildMerker;
  end;
end;

procedure TPersonenTabsHostTests.TestDetailsVerwendetBestehendeFeldHandler;
var
  ortExit, berufExit: TNotifyEvent;
begin
  ortExit := Form1.ComboBox4Exit;
  berufExit := Form1.DBEdit32Exit;
  Check((TMethod(Form1.ComboBox16.OnExit).Code = TMethod(ortExit).Code) and
    (TMethod(Form1.ComboBox16.OnExit).Data = Form1),
    'Gemeinsamer Orts-Handler unterscheidet die Felder am Sender');
  Check((TMethod(Form1.DBEdit19.OnExit).Code = TMethod(berufExit).Code) and
    (TMethod(Form1.DBEdit19.OnExit).Data = Form1),
    'Auch der historische gemeinsame Berufs-Handler bleibt erhalten');
end;

initialization
  RegisterTest(TPersonenTabsHostTests.Suite);

end.
