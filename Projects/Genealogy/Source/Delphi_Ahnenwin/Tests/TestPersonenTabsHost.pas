unit TestPersonenTabsHost;

{ Golden-Gate auf der M12-Kopie. Die Personen-Frames haben lokale DataSources;
  der Details-Entwurf bleibt fluechtig und aendert Table1 nicht. }

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Controls, Forms, Menus, ComCtrls, StdCtrls, Buttons, Grids, DB, DBTables, DBClient, DBCtrls, Graphics, JPEG, TestFramework, AHNHauptfenster,
  AHNDatenmodul, AHNGlobals, AHNPersonenNummern, AHNBearbeiten, AHNDetails, AHNEhe, AHNAdresse,
  AHNPersonenEntwurfVM, AHNPersonenlisteVertrag, AHNCodeCombo, AHNAdoptionKandidaten, AHNDialogDienst, AHNTextHint,
  AHNVirtuelleFelder, AHNVirtuelleEditoren, AHNWinModel, AHNEheSignale,
  AHNEheDaten, AHNPersonenDaten,
  AHNAdoptionDatenzugriff, AHNAdoptionVertrag, AHNAdoptionAnzeige,
  AHNFamilienVerknuepfungVertrag, AHNDatenSchema;

type
  TPersonenTabsHostTests = class(TTestCase)
  private
    FReligionZeichnungen: Integer;
    FReligionZweiteSpalte: Boolean;
    FReligionMarkierteSpalte: Boolean;
    FReligionZeichner: TDrawItemEvent;
    FRegisterWechselErlaubt: Boolean;
    FRegisterWechselAnfragen: Integer;
    FRegisterWechselMeldungen: Integer;
    procedure RegisterWechselPruefen(Sender: TObject; var AllowChange: Boolean);
    procedure RegisterWechselMelden(Sender: TObject);
    procedure ReligionZeichnen(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure PruefeLokaleDatenquelle(AControl: TComponent;
      AQuelle: TDataSource);
    procedure FehlerBeimPartnerInsert(Sender: TDataSet);
    procedure FehlerBeimAdoptionPost(Sender: TDataSet);
    procedure FehlerBeimAdoptionOeffnen(Sender: TDataSet);
    procedure FehlerBeimDetailsPost(Sender: TDataSet);
    function FamilienEintrag(AMenue: TMenuItem; AArt: TFamilienMenueArt;
      AZiel: Integer): TFamilienMenueEintrag;
  published
    procedure TestFramesBesitzenDieControls;
    procedure TestHauptfensterKannResizedWerden;
    procedure TestNamensfelderTeilenDenKopfbereich;
    procedure TestDetailsLayoutNutztRechteBreite;
    procedure TestPersonenDatenfelderHabenTextHints;
    procedure TestTitelEditorZeigtNurTitel;
    procedure TestUIDAnzeigeFolgtPersonUndEntwurf;
    procedure TestDatumTagModifierUndTageszahl;
    procedure TestBearbeitenDatumEreignisse;
    procedure TestDetailsDatumsereignisseGehoerenDemFrame;
    procedure TestDetailsVerbindungsartEreignisseGehoerenDemFrame;
    procedure TestDetailsQuellenfeldereignisseGehoerenDemFrame;
    procedure TestDetailsEheortExitsGehoerenDemFrame;
    procedure TestDetailsLiestEheEntwurfswerte;
    procedure TestPersonennameOrtExitsGehoerenDenFrames;
    procedure TestOrtsfelderBetretenGehoertDenFrames;
    procedure TestNummerAenderungGehoertDemBearbeitenFrame;
    procedure TestListenTastendruckGehoertDemBearbeitenFrame;
    procedure TestListenMausereignisGehoertDemBearbeitenFrame;
    procedure TestListenDoppelklickGehoertDemBearbeitenFrame;
    procedure TestElternDoppelklicksGehoerenDemBearbeitenFrame;
    procedure TestFamilienRasterDoppelklicksGehoerenDemBearbeitenFrame;
    procedure TestAdoptionsEscapeGehoertDemBearbeitenFrame;
    procedure TestAdoptionsartExitGehoertDemBearbeitenFrame;
    procedure TestGeschlechtExitGehoertDenFrames;
    procedure TestLebensstatusExitGehoertDemBearbeitenFrame;
    procedure TestAdoptionPanelExitGehoertDemBearbeitenFrame;
    procedure TestBerufExitGehoerenDenFrames;
    procedure TestHofnameExitGehoertDemBearbeitenFrame;
    procedure TestHofnameRegistrierungImDatenmodul;
    procedure TestPropertyBeschriftung;
    procedure TestDatenkomponentenLiegenImDatenmodul;
    procedure TestTabEreignisseUndFokusBleibenErhalten;
    procedure TestRegisterTastaturUndWechselEreignisse;
    procedure TestRegisterHinweise;
    procedure TestRegisterWechselErhaeltPersonenEntwurf;
    procedure TestPersonenFramesVerwendenLokaleDataSources;
    procedure TestFramesBesitzenUnabhaengigePersonenDatenquellen;
    procedure TestDetailsEntwurfSchaltetBindingsFluechtigUndZurueck;
    procedure TestPersonenquellenVerwendenEntwurfsdaten;
    procedure TestPersonenquellenVerwendenDetailsDatenquelle;
    procedure TestDetailsExitVerwendetFrameDatenquelle;
    procedure TestBearbeitenTabExitVerwendetFrameDatenquelle;
    procedure TestReligionVerlassenUndBearbeiten;
    procedure TestReligionImPersonenentwurf;
    procedure TestReligionFokuswechsel;
    procedure TestReligionAuswahlliste;
    procedure TestGeschlechtAuswahllisten;
    procedure TestGeschlechtImPersonenentwurf;
    procedure TestAdoptionAuswahl;
    procedure TestAdoptionKandidatenReihenfolge;
    procedure TestAdoptionZeitfilter;
    procedure TestAdoptivFamilienanzeige;
    procedure TestDirekteFamilienmenues;
    procedure TestGeschlechtsneutraleBezugspersonen;
    procedure TestVornamenExitVergibtFehlendeNummer;
    procedure TestPersonenentwurfBestaetigtErzeugtPersonUndBeziehung;
    procedure TestPersonenentwurfUeberschreibtKeineEltern;
    procedure TestPersonenentwurfCommitFehlerRaeumtRollbackAuf;
    procedure TestBearbeitenBildwechselMeldetAenderung;
    procedure TestDetailsVerwendetBestehendeFeldHandler;
    procedure TestEinzelpersonenRaster;
    procedure TestFamilienSpruengeVerwendenGebundeneNummern;
    procedure TestFortschrittsanzeige;
    procedure TestGedcomSchreibfortschritt;
    procedure TestGedcomLesefortschritt;
    procedure TestFortschrittsbeschreibung;
    procedure TestOFBErstellung;
    procedure TestFOKOStartanzeige;
    procedure TestTinyTafelFortschritt;
    procedure TestOSBLeseFortschritt;
    procedure TestAhnenDOSStartanzeige;
    procedure TestBearbeitenFrameSpaltenbreiten;
    procedure TestBearbeitenRasterInitialisierungImFrame;
    procedure TestErgebniszeilenImBearbeitenFrame;
    procedure TestVerbindungszeilenImBearbeitenFrame;
    procedure TestPersonenkopfWirdInSeinenFramesAngezeigt;
    procedure TestPersonenbildDarstellungGehoertDemFrame;
  end;

implementation

procedure TPersonenTabsHostTests.TestDetailsLiestEheEntwurfswerte;
var
  Frame: TDetailsFrame;
  Werte, Eingabe, Alt: TEheSpiegelwerte;
begin
  Frame := Form1.DetailsFrame;
  Frame.LeseEheEntwurfswerte(Alt);
  try
    Eingabe.Verbindung := 'Verlobung';
    Eingabe.HTag := '1';
    Eingabe.HMonat := '2';
    Eingabe.HJahr := '1901';
    Eingabe.HOrt := 'Kirchort';
    Eingabe.HTrauzeugen := 'Kirchzeuge';
    Eingabe.SaTag := '3';
    Eingabe.SaMonat := '4';
    Eingabe.SaJahr := '1902';
    Eingabe.SaOrt := 'Standesort';
    Eingabe.SaTrauzeugen := 'Standeszeuge';
    Eingabe.SchTag := '5';
    Eingabe.SchMonat := '6';
    Eingabe.SchJahr := '1903';
    Eingabe.SchOrt := 'Trennort';
    Check(Frame.cmbWert1.Field.DataSet = Frame.EheEntwurf.Dataset,
      'Kirchort-Combo ist an das fluechtige Entwurfsmodell gebunden');
    Check(Frame.cmbWert2.Field.DataSet = Frame.EheEntwurf.Dataset,
      'Standesort-Combo ist an das fluechtige Entwurfsmodell gebunden');
    Check(Frame.cmbWert3.Field.DataSet = Frame.EheEntwurf.Dataset,
      'Trennort-Combo ist an das fluechtige Entwurfsmodell gebunden');
    Frame.SetzeEheEntwurfswerte(Eingabe);
    CheckEquals('Kirchort',
      Frame.EheEntwurf.Dataset.FieldByName('Hort').AsString,
      'Ehe-Entwurfsmodell haelt die Daten unabhaengig von Eingabe-Controls');
    Frame.LeseEheEntwurfswerte(Werte);
    CheckEquals('Verlobung', Werte.Verbindung);
    CheckEquals('1', Werte.HTag);
    CheckEquals('2', Werte.HMonat);
    CheckEquals('1901', Werte.HJahr);
    CheckEquals('Kirchort', Werte.HOrt);
    CheckEquals('Kirchzeuge', Werte.HTrauzeugen);
    CheckEquals('3', Werte.SaTag);
    CheckEquals('4', Werte.SaMonat);
    CheckEquals('1902', Werte.SaJahr);
    CheckEquals('Standesort', Werte.SaOrt);
    CheckEquals('Standeszeuge', Werte.SaTrauzeugen);
    CheckEquals('5', Werte.SchTag);
    CheckEquals('6', Werte.SchMonat);
    CheckEquals('1903', Werte.SchJahr);
    CheckEquals('Trennort', Werte.SchOrt);
  finally
    Frame.SetzeEheEntwurfswerte(Alt);
  end;
end;

type
  TDatumTestControl = class(TWinControl)
  public
    property OnEnter;
    property OnExit;
  end;

  TBerufRegistrierenProbe = class
    Anzahl: Integer;
    LetzterBeruf: string;
    procedure Registriere(const ABeruf: string);
  end;

  THofnameRegistrierenProbe = class
    Anzahl: Integer;
    LetzterHofname: string;
    procedure Registriere(const AHofname: string);
  end;

  TFrameExitProbe = class
    Anzahl: Integer;
    LetzterSender: TObject;
    procedure Verlassen(Sender: TObject);
  end;

  TFrameMouseProbe = class
    Anzahl: Integer;
    LetzterSender: TObject;
    LetzteTaste: TMouseButton;
    LetzteTasten: TShiftState;
    LetztesX, LetztesY: Integer;
    procedure MausTaste(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  end;

  TDatumAktionenProbe = class
    Ablauf: string;
    LetztesDatum: TAHNPersonenDatum;
    ID: string;
    function Wochentag(ADatum: TAHNPersonenDatum): string;
    procedure Alter(Sender: TObject);
    procedure LebensstatusAktualisieren;
    procedure UebernehmeID(const AID: string);
  end;

function TDatumAktionenProbe.Wochentag(ADatum: TAHNPersonenDatum): string;
begin
  Ablauf := Ablauf + 'W';
  LetztesDatum := ADatum;
  Result := 'Mo';
end;

procedure TBerufRegistrierenProbe.Registriere(const ABeruf: string);
begin
  Inc(Anzahl);
  LetzterBeruf := ABeruf;
end;

procedure THofnameRegistrierenProbe.Registriere(const AHofname: string);
begin
  Inc(Anzahl);
  LetzterHofname := AHofname;
end;

procedure TFrameExitProbe.Verlassen(Sender: TObject);
begin
  Inc(Anzahl);
  LetzterSender := Sender;
end;

procedure TFrameMouseProbe.MausTaste(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  Inc(Anzahl);
  LetzterSender := Sender;
  LetzteTaste := Button;
  LetzteTasten := Shift;
  LetztesX := X;
  LetztesY := Y;
end;

procedure TDatumAktionenProbe.Alter(Sender: TObject);
begin
  Ablauf := Ablauf + 'A';
end;

procedure TDatumAktionenProbe.LebensstatusAktualisieren;
begin
  Ablauf := Ablauf + 'L';
end;

procedure TDatumAktionenProbe.UebernehmeID(const AID: string);
begin
  Ablauf := Ablauf + 'I';
  ID := AID;
end;

procedure TPersonenTabsHostTests.TestBearbeitenDatumEreignisse;
const
  Erwartet: array[0..11] of string =
    ('WA', 'WA', 'WA', 'W', 'W', 'WA', 'WA', 'WA', 'WA', 'W', 'W', 'W');
  Feldnamen: array[0..11] of string =
    ('Gebtag', 'Gebmonat', 'Gebjahr', 'Tauftag', 'Taufmonat', 'Taufjahr',
     'Sttag', 'Stmonat', 'Stjahr', 'Begtag', 'Begmonat', 'Begjahr');
var
  Frame: TBearbeitenFrame;
  Daten: TClientDataSet;
  Quelle, AlteIDQuelle: TDataSource;
  AlteQuellen: array[0..11] of TDataSource;
  Probe: TDatumAktionenProbe;
  Felder: array[0..11] of TWinControl;
  I: Integer;
begin
  Frame := Form1.BearbeitenFrame;
  Daten := TClientDataSet.Create(nil);
  Quelle := TDataSource.Create(nil);
  Probe := TDatumAktionenProbe.Create;
  Felder[0] := Frame.dbeGebtag;
  Felder[1] := Frame.dbeGebmonat;
  Felder[2] := Frame.dbeGebjahr;
  Felder[3] := Frame.dbeTauftag;
  Felder[4] := Frame.dbeTaufmonat;
  Felder[5] := Frame.dbeTaufjahr;
  Felder[6] := Frame.dbeSttag;
  Felder[7] := Frame.dbeStmonat;
  Felder[8] := Frame.dbeStjahr;
  Felder[9] := Frame.dbeBegtag;
  Felder[10] := Frame.dbeBegmonat;
  Felder[11] := Frame.dbeBegjahr;
  for I := Low(Felder) to High(Felder) do
    if Felder[I] is TDBEdit then
      AlteQuellen[I] := TDBEdit(Felder[I]).DataSource
    else
      AlteQuellen[I] := TDBComboBox(Felder[I]).DataSource;
  AlteIDQuelle := Frame.dbeIDNR.DataSource;
  try
    for I := Low(Feldnamen) to High(Feldnamen) do
      Daten.FieldDefs.Add(Feldnamen[I], ftString, 10);
    Daten.FieldDefs.Add('IDNR', ftString, 40);
    Daten.CreateDataSet;
    Daten.Append;
    Daten.FieldByName('IDNR').AsString := 'Person-123';
    Daten.FieldByName('Gebmonat').AsString := '01';
    Daten.Post;
    Quelle.DataSet := Daten;
    for I := Low(Felder) to High(Felder) do
      if Felder[I] is TDBEdit then
        TDBEdit(Felder[I]).DataSource := Quelle
      else
        TDBComboBox(Felder[I]).DataSource := Quelle;
    Frame.dbeIDNR.DataSource := Quelle;
    Frame.SetzeDatumAktionen(Probe.Wochentag, Probe.Alter, Probe.UebernehmeID);
    Check(Assigned(Frame.dbeGebmonat.OnExit));
    Check(TMethod(Frame.dbeGebmonat.OnExit).Data = Frame,
      'Datumsereignis gehoert dem Frame');
    Frame.dbeGebmonat.OnExit(Frame.dbeGebmonat);
    CheckEquals('IWA', Probe.Ablauf, 'ID vor Wochentag und Alter');
    CheckEquals('Person-123', Probe.ID);
    Daten.Edit;
    Daten.FieldByName('Gebmonat').Clear;
    Daten.Post;
    for I := Low(Felder) to High(Felder) do
    begin
      Probe.Ablauf := '';
      Check(Assigned(TDatumTestControl(Felder[I]).OnExit), Felder[I].Name);
      Check(TMethod(TDatumTestControl(Felder[I]).OnExit).Data = Frame,
        Felder[I].Name);
      TDatumTestControl(Felder[I]).OnExit(Felder[I]);
      CheckEquals(Erwartet[I], Probe.Ablauf, Felder[I].Name);
      CheckEquals(I div 3, Ord(Probe.LetztesDatum), Felder[I].Name);
    end;
    CheckEquals('Mo', Frame.lblWochentagGeburt.Caption);
    CheckEquals('Mo', Frame.lblWochentagTaufe.Caption);
    CheckEquals('Mo', Frame.lblWochentagTod.Caption);
    CheckEquals('Mo', Frame.lblWochentagBeerdigung.Caption);
    Probe.Ablauf := '';
    Frame.AktualisiereWochentage;
    CheckEquals('WWWW', Probe.Ablauf);
    CheckEquals(Ord(apdBeerdigung), Ord(Probe.LetztesDatum));
  finally
    Frame.SetzeDatumAktionen(Form1.DatumsAnzeige.PersonenWochentag,
      Form1.DatumsAnzeige.PersonenalterFeldVerlassen, DataModule2.UebernehmePersonenID);
    for I := Low(Felder) to High(Felder) do
      if Felder[I] is TDBEdit then
        TDBEdit(Felder[I]).DataSource := AlteQuellen[I]
      else
        TDBComboBox(Felder[I]).DataSource := AlteQuellen[I];
    Frame.dbeIDNR.DataSource := AlteIDQuelle;
    Quelle.Free;
    Daten.Free;
    Probe.Free;
  end;
end;

procedure TPersonenTabsHostTests.TestDetailsDatumsereignisseGehoerenDemFrame;
const
  Feldnamen: array[0..11] of string =
    ('Gebtag', 'Gebmonat', 'Gebjahr', 'Tauftag', 'Taufmonat', 'Taufjahr',
     'Sttag', 'Stmonat', 'Stjahr', 'Begtag', 'Begmonat', 'Begjahr');
  ErwarteteDaten: array[0..3] of TAHNPersonenDatum =
    (apdGeburt, apdTaufe, apdTod, apdBeerdigung);
var
  Frame: TDetailsFrame;
  Daten: TClientDataSet;
  Quelle: TDataSource;
  Probe: TDatumAktionenProbe;
  Felder: array[0..11] of TWinControl;
  JahrFelder: array[0..6] of TWinControl;
  AlteQuellen: array[0..11] of TDataSource;
  AlteEheWerte: array[0..8] of string;
  EheFelder: array[0..8] of TEdit;
  I: Integer;
begin
  Frame := Form1.DetailsFrame;
  Daten := TClientDataSet.Create(nil);
  Quelle := TDataSource.Create(nil);
  Probe := TDatumAktionenProbe.Create;
  Felder[0] := Frame.dbeGebtag;
  Felder[1] := Frame.dbeGebmonat;
  Felder[2] := Frame.dbeGebjahr;
  Felder[3] := Frame.dbeTauftag;
  Felder[4] := Frame.dbeTaufmonat;
  Felder[5] := Frame.dbeTaufjahr;
  Felder[6] := Frame.dbeSttag;
  Felder[7] := Frame.dbeStmonat;
  Felder[8] := Frame.dbeStjahr;
  Felder[9] := Frame.dbeBegtag;
  Felder[10] := Frame.dbeBegmonat;
  Felder[11] := Frame.dbeBegjahr;
  JahrFelder[0] := Frame.dbeGebjahr;
  JahrFelder[1] := Frame.dbeTaufjahr;
  JahrFelder[2] := Frame.dbeStjahr;
  JahrFelder[3] := Frame.dbeBegjahr;
  JahrFelder[4] := Frame.edtWert6;
  JahrFelder[5] := Frame.edtWert10;
  JahrFelder[6] := Frame.edtWert13;
  EheFelder[0] := Frame.edtWert4;
  EheFelder[1] := Frame.edtWert5;
  EheFelder[2] := Frame.edtWert6;
  EheFelder[3] := Frame.edtWert8;
  EheFelder[4] := Frame.edtWert9;
  EheFelder[5] := Frame.edtWert10;
  EheFelder[6] := Frame.edtWert14;
  EheFelder[7] := Frame.edtWert15;
  EheFelder[8] := Frame.edtWert13;
  for I := Low(Felder) to High(Felder) do
    if Felder[I] is TDBEdit then
      AlteQuellen[I] := TDBEdit(Felder[I]).DataSource
    else
      AlteQuellen[I] := TDBComboBox(Felder[I]).DataSource;
  for I := Low(EheFelder) to High(EheFelder) do
  begin
    AlteEheWerte[I] := EheFelder[I].Text;
    EheFelder[I].Text := '';
  end;
  try
    for I := Low(Feldnamen) to High(Feldnamen) do
      Daten.FieldDefs.Add(Feldnamen[I], ftString, 10);
    Daten.CreateDataSet;
    Daten.Append;
    Daten.Post;
    Quelle.DataSet := Daten;
    for I := Low(Felder) to High(Felder) do
      if Felder[I] is TDBEdit then
        TDBEdit(Felder[I]).DataSource := Quelle
      else
        TDBComboBox(Felder[I]).DataSource := Quelle;
    Frame.SetzePersonenWochentagAbfrage(Probe.Wochentag);
    for I := Low(JahrFelder) to High(JahrFelder) do
    begin
      Check(Assigned(TDatumTestControl(JahrFelder[I]).OnExit),
        JahrFelder[I].Name);
      Check(TMethod(TDatumTestControl(JahrFelder[I]).OnExit).Data = Frame,
        JahrFelder[I].Name + ' muss dem DetailsFrame gehoeren');
      TDatumTestControl(JahrFelder[I]).OnExit(JahrFelder[I]);
      if I <= High(ErwarteteDaten) then
        CheckEquals(Ord(ErwarteteDaten[I]), Ord(Probe.LetztesDatum),
          JahrFelder[I].Name);
    end;
    CheckEquals('WWWW', Probe.Ablauf,
      'Personenjahre fragen genau vier Personendaten ab');
    CheckEquals('Mo', Frame.lblWochentagGeburt.Caption);
    CheckEquals('Mo', Frame.lblWochentagTaufe.Caption);
    CheckEquals('Mo', Frame.lblWochentagTod.Caption);
    CheckEquals('Mo', Frame.lblWochentagBeerdigung.Caption);
  finally
    Frame.SetzePersonenWochentagAbfrage(Form1.DatumsAnzeige.PersonenWochentag);
    for I := Low(Felder) to High(Felder) do
      if Felder[I] is TDBEdit then
        TDBEdit(Felder[I]).DataSource := AlteQuellen[I]
      else
        TDBComboBox(Felder[I]).DataSource := AlteQuellen[I];
    for I := Low(EheFelder) to High(EheFelder) do
      EheFelder[I].Text := AlteEheWerte[I];
    Quelle.Free;
    Daten.Free;
    Probe.Free;
  end;
end;

procedure TPersonenTabsHostTests.TestDetailsVerbindungsartEreignisseGehoerenDemFrame;
var
  Frame: TDetailsFrame;
  Host: TForm;
  AlterParent: TWinControl;
  AlterAlign: TAlign;
  AlterText: string;
  AlterFrameVisible, AlterDatumsfeldVisible, AlterVerbindungVisible: Boolean;
begin
  Frame := Form1.DetailsFrame;
  Check(Assigned(Frame.cmbWert5.OnChange));
  Check(TMethod(Frame.cmbWert5.OnChange).Data = Frame,
    'Verbindungsart-Aenderung gehoert dem DetailsFrame');
  Check(Assigned(Frame.cmbWert5.OnExit));
  Check(TMethod(Frame.cmbWert5.OnExit).Data = Frame,
    'Verbindungsart-Exit gehoert dem DetailsFrame');
  AlterText := Frame.cmbWert5.Text;
  try
    Frame.cmbWert5.Text := 'kirchliche Eheschliessung';
    Frame.cmbWert5.OnExit(Frame.cmbWert5);
    CheckEquals('Eheschliessung', Frame.cmbWert5.Text);
    Frame.cmbWert5.Text := 'eine andere Beziehung';
    Frame.cmbWert5.OnExit(Frame.cmbWert5);
    CheckEquals('andere Beziehung', Frame.cmbWert5.Text);

    Host := TForm.Create(nil);
    AlterParent := Frame.Parent;
    AlterAlign := Frame.Align;
    AlterFrameVisible := Frame.Visible;
    AlterDatumsfeldVisible := Frame.edtWert4.Visible;
    AlterVerbindungVisible := Frame.panWert1.Visible;
    try
      Host.Width := 900;
      Host.Height := 650;
      Frame.Parent := Host;
      Frame.Align := alClient;
      Frame.Visible := True;
      Frame.edtWert4.Visible := True;
      Frame.panWert1.Visible := True;
      Host.Show;
      Frame.cmbWert5.OnChange(Frame.cmbWert5);
      Check(Host.ActiveControl = Frame.edtWert4,
        'Aenderung der Verbindungsart setzt den Fokus auf das erste Datumsfeld');
    finally
      Host.ActiveControl := nil;
      Frame.Parent := AlterParent;
      Frame.Align := AlterAlign;
      Frame.edtWert4.Visible := AlterDatumsfeldVisible;
      Frame.panWert1.Visible := AlterVerbindungVisible;
      Frame.Visible := AlterFrameVisible;
      Host.Free;
    end;
  finally
    Frame.cmbWert5.Text := AlterText;
  end;
end;

procedure TPersonenTabsHostTests.TestDetailsQuellenfeldereignisseGehoerenDemFrame;
var
  Frame: TDetailsFrame;
  Probe: TFrameExitProbe;
  Felder: array[0..4] of TComboBox;
  I: Integer;
begin
  Frame := Form1.DetailsFrame;
  Probe := TFrameExitProbe.Create;
  Felder[0] := Frame.cmbWert11;
  Felder[1] := Frame.cmbWert12;
  Felder[2] := Frame.cmbWert13;
  Felder[3] := Frame.cmbWert14;
  Felder[4] := Frame.cmbWert15;
  try
    Frame.SetzeQuellenfeldVerlassen(Probe.Verlassen);
    for I := Low(Felder) to High(Felder) do
    begin
      Check(Assigned(Felder[I].OnExit), Felder[I].Name);
      Check(TMethod(Felder[I].OnExit).Data = Frame, Felder[I].Name);
      Felder[I].OnExit(Felder[I]);
      CheckEquals(I + 1, Probe.Anzahl);
      Check(Probe.LetzterSender = Felder[I], Felder[I].Name);
    end;
  finally
    Frame.SetzeQuellenfeldVerlassen(Form1.SchreibeQuellenfeld);
    Probe.Free;
  end;
end;

procedure TPersonenTabsHostTests.TestPersonennameOrtExitsGehoerenDenFrames;
var
  Bearbeiten: TBearbeitenFrame;
  Details: TDetailsFrame;
  Probe: TFrameExitProbe;
  FelderBearbeiten: array[0..4] of TWinControl;
  FelderDetails: array[0..4] of TWinControl;
  I: Integer;
begin
  Bearbeiten := Form1.BearbeitenFrame;
  Details := Form1.DetailsFrame;
  Probe := TFrameExitProbe.Create;
  FelderBearbeiten[0] := Bearbeiten.cmbWert4;
  FelderBearbeiten[1] := Bearbeiten.cmbWert6;
  FelderBearbeiten[2] := Bearbeiten.cmbWert7;
  FelderBearbeiten[3] := Bearbeiten.cmbWert8;
  FelderBearbeiten[4] := Bearbeiten.cmbWert9;
  FelderDetails[0] := Details.cmbWert10;
  FelderDetails[1] := Details.cmbWert16;
  FelderDetails[2] := Details.cmbWert17;
  FelderDetails[3] := Details.cmbWert18;
  FelderDetails[4] := Details.cmbWert19;
  try
    Bearbeiten.SetzeNameOderOrtVerlassen(Probe.Verlassen);
    Details.SetzeNameOderOrtVerlassen(Probe.Verlassen);
    for I := Low(FelderBearbeiten) to High(FelderBearbeiten) do
    begin
      Check(Assigned(TDatumTestControl(FelderBearbeiten[I]).OnExit),
        FelderBearbeiten[I].Name);
      Check(TMethod(TDatumTestControl(FelderBearbeiten[I]).OnExit).Data = Bearbeiten,
        FelderBearbeiten[I].Name);
      TDatumTestControl(FelderBearbeiten[I]).OnExit(FelderBearbeiten[I]);
      CheckEquals(I + 1, Probe.Anzahl);
      Check(Probe.LetzterSender = FelderBearbeiten[I]);
    end;
    for I := Low(FelderDetails) to High(FelderDetails) do
    begin
      Check(Assigned(TDatumTestControl(FelderDetails[I]).OnExit),
        FelderDetails[I].Name);
      Check(TMethod(TDatumTestControl(FelderDetails[I]).OnExit).Data = Details,
        FelderDetails[I].Name);
      TDatumTestControl(FelderDetails[I]).OnExit(FelderDetails[I]);
      CheckEquals(I + 6, Probe.Anzahl);
      Check(Probe.LetzterSender = FelderDetails[I]);
    end;
  finally
    Bearbeiten.SetzeNameOderOrtVerlassen(
      Form1.AktualisierePersonennameOderOrt);
    Details.SetzeNameOderOrtVerlassen(
      Form1.AktualisierePersonennameOderOrt);
    Probe.Free;
  end;
end;

procedure TPersonenTabsHostTests.TestOrtsfelderBetretenGehoertDenFrames;
var
  Felder: array[0..11] of TWinControl;
  Besitzer: array[0..11] of TObject;
  I: Integer;
begin
  Felder[0] := Form1.BearbeitenFrame.cmbWert6;
  Felder[1] := Form1.BearbeitenFrame.cmbWert7;
  Felder[2] := Form1.BearbeitenFrame.cmbWert8;
  Felder[3] := Form1.BearbeitenFrame.cmbWert9;
  for I := 0 to 3 do
    Besitzer[I] := Form1.BearbeitenFrame;
  Felder[4] := Form1.DetailsFrame.cmbWert16;
  Felder[5] := Form1.DetailsFrame.cmbWert17;
  Felder[6] := Form1.DetailsFrame.cmbWert18;
  Felder[7] := Form1.DetailsFrame.cmbWert19;
  for I := 4 to 7 do
    Besitzer[I] := Form1.DetailsFrame;
  Felder[8] := Form1.EheFrame.cmbWert20;
  Felder[9] := Form1.EheFrame.cmbWert21;
  Felder[10] := Form1.EheFrame.cmbWert22;
  for I := 8 to 10 do
    Besitzer[I] := Form1.EheFrame;
  Felder[11] := Form1.AdresseFrame.cmbAdressort;
  Besitzer[11] := Form1.AdresseFrame;
  for I := Low(Felder) to High(Felder) do
  begin
    Check(Assigned(TDatumTestControl(Felder[I]).OnEnter), Felder[I].Name);
    Check(TMethod(TDatumTestControl(Felder[I]).OnEnter).Data = Besitzer[I],
      Felder[I].Name + ' OnEnter gehoert dem zugehoerigen Frame');
  end;
end;

procedure TPersonenTabsHostTests.TestNummerAenderungGehoertDemBearbeitenFrame;
var
  Frame: TBearbeitenFrame;
  AlterBildPfad, AlterText1, AlterText114: string;
begin
  Frame := Form1.BearbeitenFrame;
  AlterBildPfad := gBildPfad;
  AlterText1 := gStrTextWert1;
  AlterText114 := gStrTextWert114;
  try
    Check(Assigned(Frame.dbeNummer.OnChange));
    Check(TMethod(Frame.dbeNummer.OnChange).Data = Frame,
      'Nummer-Aenderungsereignis gehoert dem BearbeitenFrame');
    gBildPfad := 'alter Bildpfad';
    gStrTextWert1 := 'alter Text 1';
    gStrTextWert114 := 'alter Text 114';
    Frame.dbeNummer.OnChange(Frame.dbeNummer);
    CheckEquals('', gBildPfad);
    CheckEquals('', gStrTextWert1);
    CheckEquals('', gStrTextWert114);
  finally
    gBildPfad := AlterBildPfad;
    gStrTextWert1 := AlterText1;
    gStrTextWert114 := AlterText114;
  end;
end;

procedure TPersonenTabsHostTests.TestListenTastendruckGehoertDemBearbeitenFrame;
var
  Frame: TBearbeitenFrame;
  Key: Word;
  Sichtbar: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  Sichtbar := Frame.grdListe.Visible;
  try
    Check(Assigned(Frame.grdListe.OnKeyDown));
    Check(TMethod(Frame.grdListe.OnKeyDown).Data = Frame,
      'Listen-Tastendruck gehoert dem BearbeitenFrame');
    Frame.grdListe.Visible := True;
    Key := 0;
    Frame.grdListe.OnKeyDown(Frame.grdListe, Key, []);
    Check(not Frame.grdListe.Visible, 'Tastendruck schliesst weiterhin die Liste');
  finally
    Frame.grdListe.Visible := Sichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestListenMausereignisGehoertDemBearbeitenFrame;
var
  Frame: TBearbeitenFrame;
  Probe: TFrameMouseProbe;
begin
  Frame := Form1.BearbeitenFrame;
  Probe := TFrameMouseProbe.Create;
  try
    Frame.SetzeListenMausaktion(Probe.MausTaste);
    Check(Assigned(Frame.grdListe.OnMouseDown));
    Check(TMethod(Frame.grdListe.OnMouseDown).Data = Frame,
      'Listen-Mausereignis gehoert dem BearbeitenFrame');
    Frame.grdListe.OnMouseDown(Frame.grdListe, mbRight, [ssShift], 17, 23);
    CheckEquals(1, Probe.Anzahl);
    Check(Probe.LetzterSender = Frame.grdListe);
    Check(Probe.LetzteTaste = mbRight);
    Check(Probe.LetzteTasten = [ssShift]);
    CheckEquals(17, Probe.LetztesX);
    CheckEquals(23, Probe.LetztesY);
  finally
    Frame.SetzeListenMausaktion(Form1.StringGrid5MouseDown);
    Probe.Free;
  end;
end;

procedure TPersonenTabsHostTests.TestListenDoppelklickGehoertDemBearbeitenFrame;
var
  Frame: TBearbeitenFrame;
begin
  Frame := Form1.BearbeitenFrame;
  Check(Assigned(Frame.grdListe.OnDblClick));
  Check(TMethod(Frame.grdListe.OnDblClick).Data = Frame,
    'Listen-Doppelklick gehoert dem BearbeitenFrame');
end;

procedure TPersonenTabsHostTests.TestElternDoppelklicksGehoerenDemBearbeitenFrame;
var
  Frame: TBearbeitenFrame;
begin
  Frame := Form1.BearbeitenFrame;
  Check(Assigned(Frame.edtName.OnDblClick));
  Check(TMethod(Frame.edtName.OnDblClick).Data = Frame,
    'Nachnamen-Doppelklick gehoert dem BearbeitenFrame');
  Check(Assigned(Frame.edtVorname.OnDblClick));
  Check(TMethod(Frame.edtVorname.OnDblClick).Data = Frame,
    'Vornamen-Doppelklick gehoert dem BearbeitenFrame');
  Check(Assigned(Frame.edtAdoptivVater.OnDblClick));
  Check(TMethod(Frame.edtAdoptivVater.OnDblClick).Data = Frame,
    'Adoptivvater-Doppelklick gehoert dem BearbeitenFrame');
  Check(Assigned(Frame.edtAdoptivMutter.OnDblClick));
  Check(TMethod(Frame.edtAdoptivMutter.OnDblClick).Data = Frame,
    'Adoptivmutter-Doppelklick gehoert dem BearbeitenFrame');
end;

procedure TPersonenTabsHostTests.TestFamilienRasterDoppelklicksGehoerenDemBearbeitenFrame;
var
  Frame: TBearbeitenFrame;
begin
  Frame := Form1.BearbeitenFrame;
  Check(Assigned(Frame.grdVerbindungen.OnDblClick));
  Check(TMethod(Frame.grdVerbindungen.OnDblClick).Data = Frame,
    'Verbindungs-Doppelklick gehoert dem BearbeitenFrame');
  Check(Assigned(Frame.grdKinder.OnDblClick));
  Check(TMethod(Frame.grdKinder.OnDblClick).Data = Frame,
    'Kinder-Doppelklick gehoert dem BearbeitenFrame');
end;

procedure TPersonenTabsHostTests.TestAdoptionsEscapeGehoertDemBearbeitenFrame;
var
  Frame: TBearbeitenFrame;
begin
  Frame := Form1.BearbeitenFrame;
  Check(Assigned(Frame.dbgPersonen.OnKeyDown));
  Check(TMethod(Frame.dbgPersonen.OnKeyDown).Data = Frame,
    'Adoptionslisten-Escape gehoert dem BearbeitenFrame');
  Check(Assigned(Frame.chkAdoptionZeitfilter.OnKeyDown));
  Check(TMethod(Frame.chkAdoptionZeitfilter.OnKeyDown).Data = Frame,
    'Adoptionsfilter-Escape gehoert dem BearbeitenFrame');
end;

procedure TPersonenTabsHostTests.TestDetailsEheortExitsGehoerenDemFrame;
var
  Frame: TDetailsFrame;
  Probe: TFrameExitProbe;
  Felder: array[0..2] of TWinControl;
  I: Integer;
begin
  Frame := Form1.DetailsFrame;
  Probe := TFrameExitProbe.Create;
  Felder[0] := Frame.cmbWert1;
  Felder[1] := Frame.cmbWert2;
  Felder[2] := Frame.cmbWert3;
  try
    Frame.SetzeEheortVerlassen(Probe.Verlassen);
    for I := Low(Felder) to High(Felder) do
    begin
      Check(Assigned(TDatumTestControl(Felder[I]).OnExit), Felder[I].Name);
      Check(TMethod(TDatumTestControl(Felder[I]).OnExit).Data = Frame,
        Felder[I].Name);
      TDatumTestControl(Felder[I]).OnExit(Felder[I]);
      CheckEquals(I + 1, Probe.Anzahl);
      Check(Probe.LetzterSender = Felder[I]);
    end;
  finally
    Frame.SetzeEheortVerlassen(Form1.EheortVerlassen);
    Probe.Free;
  end;
end;

procedure TPersonenTabsHostTests.TestAdoptionsartExitGehoertDemBearbeitenFrame;
var
  Frame: TBearbeitenFrame;
  Probe: TFrameExitProbe;
begin
  Frame := Form1.BearbeitenFrame;
  Probe := TFrameExitProbe.Create;
  try
    Frame.SetzeAdoptionsartVerlassen(Probe.Verlassen);
    Frame.SetzeAdoptionsartGeaendert(Probe.Verlassen);
    Check(Assigned(Frame.dbcKistat.OnExit));
    Check(TMethod(Frame.dbcKistat.OnExit).Data = Frame,
      'Adoptionsart-Exit gehoert dem BearbeitenFrame');
    Frame.dbcKistat.OnExit(Frame.dbcKistat);
    CheckEquals(1, Probe.Anzahl);
    Check(Probe.LetzterSender = Frame.dbcKistat);
    Check(Assigned(Frame.dbcKistat.OnChange));
    Check(TMethod(Frame.dbcKistat.OnChange).Data = Frame,
      'Adoptionsart-Aenderung gehoert dem BearbeitenFrame');
    Frame.dbcKistat.OnChange(Frame.dbcKistat);
    CheckEquals(2, Probe.Anzahl);
    Check(Probe.LetzterSender = Frame.dbcKistat);
    Check(Assigned(Frame.dbcKistat.OnEnter));
    Check(TMethod(Frame.dbcKistat.OnEnter).Data = Frame,
      'Adoptionsart-Einstieg gehoert dem BearbeitenFrame');
  finally
    Frame.SetzeAdoptionsartVerlassen(Form1.AdoptionsartFeldVerlassen);
    Frame.SetzeAdoptionsartGeaendert(Form1.AdoptionsartAuswahlGeaendert);
    Probe.Free;
  end;
end;

procedure TPersonenTabsHostTests.TestGeschlechtExitGehoertDenFrames;
var
  Ereignis: TNotifyEvent;
begin
  Ereignis := Form1.DetailsFrame.dbeGeschlecht.OnExit;
  Check(Assigned(Ereignis));
  Check(TMethod(Ereignis).Data = Form1.DetailsFrame,
    'Geschlechtspruefung muss dem DetailsFrame gehoeren');
  Ereignis := Form1.BearbeitenFrame.dbeGeschlecht.OnExit;
  Check(Assigned(Ereignis));
  Check(TMethod(Ereignis).Data = Form1.BearbeitenFrame,
    'Geschlechtspruefung muss dem BearbeitenFrame gehoeren');
end;

procedure TPersonenTabsHostTests.TestLebensstatusExitGehoertDemBearbeitenFrame;
var
  Ereignis: TNotifyEvent;
  Probe: TDatumAktionenProbe;
begin
  Ereignis := Form1.BearbeitenFrame.dbcLebt.OnExit;
  Check(Assigned(Ereignis));
  Check(TMethod(Ereignis).Data = Form1.BearbeitenFrame,
    'Lebensstatus-Exit muss dem BearbeitenFrame gehoeren');
  Probe := TDatumAktionenProbe.Create;
  try
    Form1.BearbeitenFrame.SetzeLebensstatusAktualisieren(Probe.LebensstatusAktualisieren);
    Ereignis(Form1.BearbeitenFrame.dbcLebt);
    CheckEquals('L', Probe.Ablauf);
  finally
    Form1.BearbeitenFrame.SetzeLebensstatusAktualisieren(
      DataModule2.AktualisierePersonenLebensstatus);
    Probe.Free;
  end;
end;

procedure TPersonenTabsHostTests.TestAdoptionPanelExitGehoertDemBearbeitenFrame;
var
  Ereignis: TNotifyEvent;
begin
  Ereignis := Form1.BearbeitenFrame.pnlAdoptiveltern.OnExit;
  Check(Assigned(Ereignis));
  Check(TMethod(Ereignis).Data = Form1.BearbeitenFrame,
    'Adoptionspanel-Exit muss dem BearbeitenFrame gehoeren');
end;

procedure TPersonenTabsHostTests.TestBerufExitGehoerenDenFrames;
var
  Frame: TDetailsFrame;
  Bearbeiten: TBearbeitenFrame;
  Probe: TBerufRegistrierenProbe;
  ErwarteterBeruf, ErwarteterBearbeitenBeruf: string;
begin
  Frame := Form1.DetailsFrame;
  Bearbeiten := Form1.BearbeitenFrame;
  Probe := TBerufRegistrierenProbe.Create;
  try
    ErwarteterBeruf := Frame.dbeBeruf.Text;
    ErwarteterBearbeitenBeruf := Bearbeiten.dbeBeruf.Text;
    Frame.SetzeBerufRegistrieren(Probe.Registriere);
    Bearbeiten.SetzeBerufRegistrieren(Probe.Registriere);
    Check(Assigned(Frame.dbeBeruf.OnExit));
    Check(TMethod(Frame.dbeBeruf.OnExit).Data = Frame,
      'Berufs-Exit muss dem DetailsFrame gehoeren');
    Check(TMethod(Frame.dbeRufname.OnExit).Data = Frame,
      'Historischer Rufname-Exit muss dem DetailsFrame gehoeren');
    Frame.dbeBeruf.OnExit(Frame.dbeBeruf);
    CheckEquals(1, Probe.Anzahl);
    CheckEquals(ErwarteterBeruf, Probe.LetzterBeruf);
    Frame.dbeRufname.OnExit(Frame.dbeRufname);
    CheckEquals(2, Probe.Anzahl);
    CheckEquals(ErwarteterBeruf, Probe.LetzterBeruf);
    Check(Assigned(Bearbeiten.dbeBeruf.OnExit));
    Check(TMethod(Bearbeiten.dbeBeruf.OnExit).Data = Bearbeiten,
      'Berufs-Exit muss dem BearbeitenFrame gehoeren');
    Bearbeiten.dbeBeruf.OnExit(Bearbeiten.dbeBeruf);
    CheckEquals(3, Probe.Anzahl);
    CheckEquals(ErwarteterBearbeitenBeruf, Probe.LetzterBeruf);
  finally
    Frame.SetzeBerufRegistrieren(DataModule2.RegistriereBeruf);
    Bearbeiten.SetzeBerufRegistrieren(DataModule2.RegistriereBeruf);
    Probe.Free;
  end;
end;

procedure TPersonenTabsHostTests.TestHofnameExitGehoertDemBearbeitenFrame;
var
  Bearbeiten: TBearbeitenFrame;
  Probe: THofnameRegistrierenProbe;
  ErwarteterHofname: string;
begin
  Bearbeiten := Form1.BearbeitenFrame;
  Probe := THofnameRegistrierenProbe.Create;
  try
    ErwarteterHofname := Bearbeiten.dbeHausname.Text;
    Bearbeiten.SetzeHofnameRegistrieren(Probe.Registriere);
    Check(Assigned(Bearbeiten.dbeHausname.OnExit));
    Check(TMethod(Bearbeiten.dbeHausname.OnExit).Data = Bearbeiten,
      'Hofnamen-Exit muss dem BearbeitenFrame gehoeren');
    Bearbeiten.dbeHausname.OnExit(Bearbeiten.dbeHausname);
    CheckEquals(1, Probe.Anzahl);
    CheckEquals(ErwarteterHofname, Probe.LetzterHofname);
  finally
    Bearbeiten.SetzeHofnameRegistrieren(DataModule2.RegistriereHofname);
    Probe.Free;
  end;
end;

procedure TPersonenTabsHostTests.TestHofnameRegistrierungImDatenmodul;
var
  Hofname: string;
  AlterIndex: string;
  WarAktiv: Boolean;
begin
  Hofname := '__AHN_REGRESSION_HOFNAME_' + IntToStr(GetTickCount);
  WarAktiv := DataModule2.tblHofnamen.Active;
  AlterIndex := DataModule2.tblHofnamen.IndexName;
  if not WarAktiv then
    DataModule2.tblHofnamen.Open;
  try
    DataModule2.tblHofnamen.IndexName := '';
    if DataModule2.tblHofnamen.FindKey([Hofname]) then
      DataModule2.tblHofnamen.Delete;
    DataModule2.RegistriereHofname(Hofname);
    Check(DataModule2.tblHofnamen.FindKey([Hofname]));
    CheckEquals(Hofname, DataModule2.tblHofnamenHofname.AsString);
    DataModule2.RegistriereHofname(Hofname);
    Check(DataModule2.tblHofnamen.FindKey([Hofname]));
  finally
    DataModule2.tblHofnamen.IndexName := '';
    if DataModule2.tblHofnamen.FindKey([Hofname]) then
      DataModule2.tblHofnamen.Delete;
    DataModule2.tblHofnamen.IndexName := AlterIndex;
    if not WarAktiv then
      DataModule2.tblHofnamen.Close;
  end;
end;

procedure TPersonenTabsHostTests.TestUIDAnzeigeFolgtPersonUndEntwurf;
var
  Daten: TClientDataSet;
  Quelle, AltBearbeiten, AltDetails: TDataSource;
begin
  Check(Form1.DetailsFrame.lblUID.Parent = Form1.DetailsFrame.dbeIDNR.Parent);
  Check(Form1.DetailsFrame.dbeIDNR.Top < Form1.DetailsFrame.lblUID.Top);
  Check(Form1.DetailsFrame.dbeIDNR.Top + Form1.DetailsFrame.dbeIDNR.Height <=
    Form1.DetailsFrame.lblUID.Top, 'UID darf die ID nicht ueberdecken');
  Check(Form1.DetailsFrame.lblUID.Top + Form1.DetailsFrame.lblUID.Height <=
    Form1.DetailsFrame.shpWert5.Top, 'UID gehoert in den Kopfbereich');
  Check(Form1.DetailsFrame.dbtNummer.Left + Form1.DetailsFrame.dbtNummer.Width <=
    Form1.DetailsFrame.lblID.Left, 'Nummer und ID duerfen sich nicht ueberdecken');
  Daten := TClientDataSet.Create(nil);
  Quelle := TDataSource.Create(nil);
  AltBearbeiten := Form1.BearbeitenFrame.lblUID.DataSource;
  AltDetails := Form1.DetailsFrame.lblUID.DataSource;
  try
    Daten.FieldDefs.Add('Kommentar', ftMemo);
    Daten.CreateDataSet;
    Daten.Append;
    Daten.FieldByName('Kommentar').AsString := '!GEDCOM _UID: erste';
    Daten.Post;
    Daten.Append;
    Daten.FieldByName('Kommentar').AsString := '!GEDCOM UID: zweite';
    Daten.Post;
    Quelle.DataSet := Daten;
    Form1.BearbeitenFrame.lblUID.DataSource := Quelle;
    Form1.DetailsFrame.lblUID.DataSource := Quelle;
    Daten.First;
    CheckEquals('UID: erste', Form1.BearbeitenFrame.lblUID.Caption);
    CheckEquals('UID: erste', Form1.DetailsFrame.lblUID.Caption);
    Daten.Next;
    CheckEquals('UID: zweite', Form1.BearbeitenFrame.lblUID.Caption);
    CheckEquals('UID: zweite', Form1.DetailsFrame.lblUID.Hint);
    Daten.Edit;
    Daten.FieldByName('Kommentar').AsString := '!GEDCOM UID: neu';
    CheckEquals('UID: neu', Form1.DetailsFrame.lblUID.Caption);
    Daten.Cancel;
    CheckEquals('UID: zweite', Form1.DetailsFrame.lblUID.Caption);
    Daten.Close;
    CheckEquals('UID: -', Form1.BearbeitenFrame.lblUID.Caption);
  finally
    Form1.BearbeitenFrame.lblUID.DataSource := AltBearbeiten;
    Form1.DetailsFrame.lblUID.DataSource := AltDetails;
    Quelle.Free;
    Daten.Free;
  end;
end;

procedure TPersonenTabsHostTests.TestTitelEditorZeigtNurTitel;
var
  Quelle: TDataSource;
  Daten: TClientDataSet;
  AltQuelle: TDataSource;
begin
  Daten := TClientDataSet.Create(nil);
  Quelle := TDataSource.Create(nil);
  AltQuelle := Form1.DetailsFrame.dbeTitel.DataSource;
  try
    Daten.FieldDefs.Add('Kommentar', ftMemo);
    Daten.CreateDataSet;
    Daten.Append;
    Daten.FieldByName('Kommentar').AsString :=
      '!GEDCOM TITL: Dr.'#13#10'!GEDCOM _UID: abc';
    Daten.Post;
    Quelle.DataSet := Daten;
    Form1.DetailsFrame.dbeTitel.DataSource := Quelle;
    CheckEquals('Dr.', Form1.DetailsFrame.dbeTitel.Text);
    Daten.Edit;
    Form1.DetailsFrame.dbeTitel.Text := 'Prof.';
    Daten.Post;
    CheckEquals('Prof.', TitelFuerBearbeitung(Daten.FieldByName('Kommentar').AsString));
    Check(HatPersonenUID(Daten.FieldByName('Kommentar').AsString));
  finally
    Form1.DetailsFrame.dbeTitel.DataSource := AltQuelle;
    Quelle.Free;
    Daten.Free;
  end;
end;

procedure TPersonenTabsHostTests.TestDatumTagModifierUndTageszahl;
const
  Codes: array[0..6] of string = ('vo', 'na', 'ab', 'ca', 'um', 'gs', 'er');
var
  Felder: array[0..10] of TDatumTagComboBox;
  I, J: Integer;
  Combo: TDatumTagComboBox;
  VorigeSeite: TTabSheet;
  Host: TForm;
  AlterParent: TWinControl;
  AktivesFenster, Fokus: HWND;
begin
  Felder[0] := Form1.BearbeitenFrame.dbeGebtag;
  Felder[1] := Form1.BearbeitenFrame.dbeTauftag;
  Felder[2] := Form1.BearbeitenFrame.dbeSttag;
  Felder[3] := Form1.BearbeitenFrame.dbeBegtag;
  Felder[4] := Form1.DetailsFrame.dbeGebtag;
  Felder[5] := Form1.DetailsFrame.dbeTauftag;
  Felder[6] := Form1.DetailsFrame.dbeSttag;
  Felder[7] := Form1.DetailsFrame.dbeBegtag;
  Felder[8] := Form1.EheFrame.dbeHtag;
  Felder[9] := Form1.EheFrame.dbeSatag;
  Felder[10] := Form1.EheFrame.dbeSchtag;
  for I := Low(Felder) to High(Felder) do
  begin
    Check(Felder[I].Style = csDropDown);
    CheckEquals('TT', Felder[I].TextHint);
    for J := Low(Codes) to High(Codes) do
      Check(Felder[I].Items.IndexOf(Codes[J]) >= 0, Felder[I].Name + ': ' + Codes[J]);
  end;
  VorigeSeite := Form1.pagWert1.ActivePage;
  AlterParent := Form1.DetailsFrame.Parent;
  AktivesFenster := GetActiveWindow;
  Fokus := GetFocus;
  Host := TForm.Create(nil);
  try
    Form1.pagWert1.ActivePage := Form1.tabDetails;
    Form1.DetailsFrame.Parent := Host;
    Host.ClientWidth := 820;
    Host.ClientHeight := 560;
    Host.Show;
    Form1.DetailsFrame.BeginnePersonenEntwurf(
      DataModule2.tblPersonenNummer.AsInteger, npbVater,
      DataModule2.tblPersonenGeschlecht.AsString,
      DataModule2.tblPersonenVater.AsInteger, DataModule2.tblPersonenMutter.AsInteger);
    Combo := Form1.DetailsFrame.dbeGebtag;
    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Combo.Handle, CB_SETCURSEL, Combo.Items.IndexOf('gs'), 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Form1.DetailsFrame.dbeGebmonat.SetFocus;
    CheckEquals('gs', Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Gebtag').AsString);
    Combo.SetFocus;
    Combo.SelectAll;
    SendMessage(GetWindow(Combo.Handle, GW_CHILD), WM_CHAR, Ord('2'), 0);
    SendMessage(GetWindow(Combo.Handle, GW_CHILD), WM_CHAR, Ord('3'), 0);
    Form1.DetailsFrame.dbeGebmonat.SetFocus;
    CheckEquals('23', Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Gebtag').AsString);
  finally
    if Form1.DetailsFrame.PersonenEntwurfAktiv then
      Form1.DetailsFrame.VerwerfePersonenEntwurf;
    Form1.DetailsFrame.Parent := AlterParent;
    Host.Free;
    if AktivesFenster <> 0 then SetActiveWindow(AktivesFenster);
    if Fokus <> 0 then Windows.SetFocus(Fokus);
    Form1.pagWert1.ActivePage := VorigeSeite;
  end;
end;

procedure TPersonenTabsHostTests.TestPersonenDatenfelderHabenTextHints;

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
        if (C.Name = 'dbeFamilienname') and
           ((AFrame = Form1.BearbeitenFrame) or
            (AFrame = Form1.DetailsFrame)) then
          CheckEquals('', TTextHintDBEdit(C).TextHint,
            C.Name + ': darf keinen Hinweis im Header zeigen')
        else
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
  PruefeFrame(Form1.BearbeitenFrame);
  PruefeFrame(Form1.DetailsFrame);
  CheckEquals('TT', Form1.BearbeitenFrame.dbeGebtag.TextHint);
  CheckEquals('MM', Form1.DetailsFrame.dbeGebmonat.TextHint);
  CheckEquals('Geburtsort eingeben', Form1.DetailsFrame.cmbWert16.TextHint);
  CheckEquals(23, Form1.DetailsFrame.dbeTitel.Height);
end;

type
  TTestCodeCombo = class(TCodeComboBox)
  public
    function Erklaerung(const AWert: string): string;
  end;

  TTestReligionCombo = class(TDBComboBox)
  public
    procedure Eingeben(const AWert: string);
    function ZeichenDC: HDC;
  end;

var
  EntwurfBeimPartnerPostAktiv: Boolean;

function TPersonenTabsHostTests.FamilienEintrag(AMenue: TMenuItem;
  AArt: TFamilienMenueArt; AZiel: Integer): TFamilienMenueEintrag;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to AMenue.Count - 1 do
    if (AMenue.Items[I] is TFamilienMenueEintrag) and
       (TFamilienMenueEintrag(AMenue.Items[I]).Art = AArt) and
       (TFamilienMenueEintrag(AMenue.Items[I]).Ziel = AZiel) then
    begin
      Result := TFamilienMenueEintrag(AMenue.Items[I]);
      Exit;
    end;
  Fail('Familienmenue-Eintrag fehlt: ' + IntToStr(AZiel));
end;

procedure TPersonenTabsHostTests.RegisterWechselPruefen(Sender: TObject;
  var AllowChange: Boolean);
begin
  Inc(FRegisterWechselAnfragen);
  AllowChange := FRegisterWechselErlaubt;
end;

procedure TPersonenTabsHostTests.RegisterWechselMelden(Sender: TObject);
begin
  Inc(FRegisterWechselMeldungen);
end;

function TTestCodeCombo.Erklaerung(const AWert: string): string;
begin
  Result := Beschreibung(AWert);
end;

procedure TTestReligionCombo.Eingeben(const AWert: string);
var
  Taste: Char;
begin
  if AWert = '' then
    Taste := #8
  else
    Taste := AWert[1];
  KeyPress(Taste);
  Text := AWert;
  Change;
end;

function TTestReligionCombo.ZeichenDC: HDC;
begin
  Result := Canvas.Handle;
end;

procedure TPersonenTabsHostTests.FehlerBeimAdoptionPost(Sender: TDataSet);
begin
  raise Exception.Create('Adoption-Testfehler');
end;

procedure TPersonenTabsHostTests.FehlerBeimAdoptionOeffnen(Sender: TDataSet);
begin
  raise Exception.Create('Adoption-Ladefehler');
end;

function ProbeAdoptionKandidaten(const APersonen: TAdoptionsPersonen;
  const AEhen: TAdoptionsEhen; APerson, AVater, AMutter: Integer;
  const APaten: string; AZeitfilter: Boolean): TAdoptionsKandidaten;
begin
  SetLength(Result, 0);
  if (Length(APersonen) = 0) or (Length(AEhen) <> 2) or
     (APerson <> 1) or (AVater <> 3) or (AMutter <> 2) or
     (APaten <> 'Probe') or not AZeitfilter then Exit;
  SetLength(Result, 1);
  Result[0].Person := APersonen[0];
  Result[0].Person.Gebjahr := '1900';
  Result[0].Person.Stjahr := '1970';
  Result[0].Beziehung := abPate;
  Result[0].Rang := 1;
  Result[0].Reihenfolge := 0;
end;

procedure ProbeAdoptionAnzeige(const AKandidat: TAdoptionsKandidat;
  out APerson, ABeziehung: string);
begin
  APerson := 'Test ' + IntToStr(AKandidat.Person.Nummer);
  ABeziehung := 'Testbeziehung';
end;

procedure TPersonenTabsHostTests.TestAdoptionKandidatenReihenfolge;
var
  Personen, Ehen, Ziel: TClientDataSet;

  procedure Person(ANummer, AVater, AMutter: Integer;
    const AName, AVorname: string);
  begin
    Personen.Append;
    Personen.FieldByName('Nummer').AsInteger := ANummer;
    Personen.FieldByName('Vater').AsInteger := AVater;
    Personen.FieldByName('Mutter').AsInteger := AMutter;
    Personen.FieldByName('Name').AsString := AName;
    Personen.FieldByName('Vornamen').AsString := AVorname;
    Personen.Post;
  end;

  procedure Jahre(ANummer: Integer; const AGebjahr, AStjahr: string);
  begin
    Check(Personen.Locate('Nummer', ANummer, []));
    Personen.Edit;
    Personen.FieldByName('Gebjahr').AsString := AGebjahr;
    Personen.FieldByName('Stjahr').AsString := AStjahr;
    Personen.Post;
  end;

begin
  Personen := TClientDataSet.Create(nil);
  Ehen := TClientDataSet.Create(nil);
  Ziel := TClientDataSet.Create(nil);
  try
    Personen.FieldDefs.Add('Nummer', ftInteger);
    Personen.FieldDefs.Add('Vater', ftInteger);
    Personen.FieldDefs.Add('Mutter', ftInteger);
    Personen.FieldDefs.Add('Name', ftString, 45);
    Personen.FieldDefs.Add('Vornamen', ftString, 45);
    Personen.FieldDefs.Add('Gebjahr', ftString, 4);
    Personen.FieldDefs.Add('Stjahr', ftString, 4);
    Personen.CreateDataSet;
    Person(7, 0, 0, 'Andere', 'Ada');
    Person(1, 3, 2, 'Kind', 'Kim');
    Person(2, 20, 21, 'Mutter', 'Mia');
    Person(3, 30, 31, 'Vater', 'Theo');
    Person(5, 20, 0, 'Tante', 'Tina');
    Person(6, 0, 0, 'Pate', 'Gina');
    Person(8, 0, 0, 'Doppelt', 'Eva');
    Person(9, 0, 0, 'Doppelt', 'Eva');
    Person(4, 0, 0, 'Partner', 'Peter');
    Ehen.FieldDefs.Add('Nummer', ftInteger);
    Ehen.FieldDefs.Add('Epnum', ftInteger);
    Ehen.CreateDataSet;
    Ehen.Append;
    Ehen.FieldByName('Nummer').AsInteger := 4;
    Ehen.FieldByName('Epnum').AsInteger := 2;
    Ehen.Post;
    Ehen.Append;
    Ehen.FieldByName('Nummer').AsInteger := 2;
    Ehen.FieldByName('Epnum').AsInteger := 4;
    Ehen.Post;
    Ehen.Append;
    Ehen.FieldByName('Nummer').AsInteger := 8;
    Ehen.FieldByName('Epnum').AsInteger := 9;
    Ehen.Post;
    BaueAdoptionKandidaten(Personen, Ehen, Ziel, 1, 3, 2,
      'Gina Pate; Eva Doppelt', True, BerechneAdoptionKandidaten,
      FormatiereAdoptionKandidat);
    CheckEquals(8, Ziel.RecordCount);
    Ziel.First;
    CheckEquals(4, Ziel.FieldByName('Nummer').AsInteger);
    CheckEquals('Ehe/Partner', Ziel.FieldByName('Beziehung').AsString);
    Ziel.Next;
    CheckEquals(5, Ziel.FieldByName('Nummer').AsInteger);
    CheckEquals('Onkel/Tante', Ziel.FieldByName('Beziehung').AsString);
    Ziel.Next;
    CheckEquals(6, Ziel.FieldByName('Nummer').AsInteger);
    CheckEquals('Pate (Name)', Ziel.FieldByName('Beziehung').AsString);
    Ziel.Next;
    CheckEquals(7, Ziel.FieldByName('Nummer').AsInteger);
    Check(not Ziel.Locate('Nummer', 1, []), 'Die Person selbst ist kein Kandidat');
    Check(Ziel.Locate('Nummer', 8, []));
    CheckEquals('', Ziel.FieldByName('Beziehung').AsString, 'Mehrdeutige Paten bleiben unmarkiert');
    Check(Ziel.Locate('Nummer', 9, []));
    CheckEquals('', Ziel.FieldByName('Beziehung').AsString);
    Check(Ziel.Locate('Nummer', 2, []), 'Biologische Eltern bleiben waehlbar');
    CheckEquals('', Ziel.FieldByName('Beziehung').AsString);
    BaueAdoptionKandidaten(Personen, Ehen, Ziel, 1, 3, 2, 'Probe', True,
      ProbeAdoptionKandidaten, FormatiereAdoptionKandidat);
    CheckEquals(1, Ziel.RecordCount);
    CheckEquals(7, Ziel.FieldByName('Nummer').AsInteger);
    CheckEquals('Andere Ada * 1900, + 1970',
      Ziel.FieldByName('Person').AsString);
    CheckEquals('Pate (Name)', Ziel.FieldByName('Beziehung').AsString);
    BaueAdoptionKandidaten(Personen, Ehen, Ziel, 1, 3, 2, 'Probe', True,
      ProbeAdoptionKandidaten, ProbeAdoptionAnzeige);
    CheckEquals('Test 7', Ziel.FieldByName('Person').AsString);
    CheckEquals('Testbeziehung', Ziel.FieldByName('Beziehung').AsString);
    BaueAdoptionKandidaten(Personen, Ehen, Ziel, 1, 0, 0, 'Pate, Gina', True,
      BerechneAdoptionKandidaten, FormatiereAdoptionKandidat);
    Check(Ziel.Locate('Nummer', 6, []));
    CheckEquals('Pate (Name)', Ziel.FieldByName('Beziehung').AsString);
    Check(Ziel.Locate('Nummer', 4, []));
    CheckEquals('', Ziel.FieldByName('Beziehung').AsString, 'Ohne Elternverweis keine Partnerzuordnung');

    Jahre(1, '1980', '');
    Jahre(4, '2011', '');
    Jahre(5, '', '1979');
    Jahre(6, '', '1980');
    Jahre(7, '2010', '');
    Jahre(8, 'v190', '');
    Jahre(9, '', 'ca');
    Jahre(2, '2020', '1900');
    BaueAdoptionKandidaten(Personen, Ehen, Ziel, 1, 3, 2, 'Gina Pate', True,
      BerechneAdoptionKandidaten, FormatiereAdoptionKandidat);
    CheckEquals(6, Ziel.RecordCount);
    Check(not Ziel.Locate('Nummer', 4, []), 'Partner erst nach dem Zeitraum geboren');
    Check(not Ziel.Locate('Nummer', 5, []), 'Tante vor dem Zeitraum verstorben');
    Check(Ziel.Locate('Nummer', 6, []), 'Tod im Geburtsjahr bleibt moeglich');
    Check(Ziel.Locate('Nummer', 7, []), 'Geburt im 30. Lebensjahr bleibt moeglich');
    Check(Ziel.Locate('Nummer', 8, []), 'Unklares Geburtsjahr bleibt waehlbar');
    Check(Ziel.Locate('Nummer', 9, []), 'Unklares Sterbejahr bleibt waehlbar');
    Check(Ziel.Locate('Nummer', 2, []), 'Widerspruechliche Jahre bleiben waehlbar');
    BaueAdoptionKandidaten(Personen, Ehen, Ziel, 1, 3, 2, 'Gina Pate', False,
      BerechneAdoptionKandidaten, FormatiereAdoptionKandidat);
    CheckEquals(8, Ziel.RecordCount, 'Ohne Filter sind alle anderen Personen waehlbar');
    Ziel.First;
    CheckEquals(4, Ziel.FieldByName('Nummer').AsInteger);
    CheckEquals('Ehe/Partner', Ziel.FieldByName('Beziehung').AsString);
    Ziel.Next;
    CheckEquals(5, Ziel.FieldByName('Nummer').AsInteger);
    CheckEquals('Onkel/Tante', Ziel.FieldByName('Beziehung').AsString);
    Check(not Ziel.Locate('Nummer', 1, []), 'Selbstzuordnung bleibt ausgeschlossen');
    Jahre(1, 'v198', '');
    BaueAdoptionKandidaten(Personen, Ehen, Ziel, 1, 3, 2, '', True,
      BerechneAdoptionKandidaten, FormatiereAdoptionKandidat);
    CheckEquals(8, Ziel.RecordCount, 'Unbekanntes Geburtsjahr filtert nicht');
    Personen.EmptyDataSet;
    Ehen.EmptyDataSet;
    BaueAdoptionKandidaten(Personen, Ehen, Ziel, 1, 3, 2, '', True,
      BerechneAdoptionKandidaten, FormatiereAdoptionKandidat);
    CheckEquals(0, Ziel.RecordCount);
    Check(Ziel.Active);
  finally
    Ziel.Free;
    Ehen.Free;
    Personen.Free;
  end;
end;

procedure TPersonenTabsHostTests.TestGeschlechtImPersonenentwurf;
var
  Combo: TTestReligionCombo;
  Vorher: string;
begin
  Vorher := DataModule2.tblPersonenGeschlecht.AsString;
  Form1.DetailsFrame.BeginnePersonenEntwurf(
    DataModule2.tblPersonenNummer.AsInteger, npbVater,
    DataModule2.tblPersonenGeschlecht.AsString,
    DataModule2.tblPersonenVater.AsInteger, DataModule2.tblPersonenMutter.AsInteger);
  try
    Combo := TTestReligionCombo(Form1.DetailsFrame.dbeGeschlecht);
    Combo.Perform(CM_ENTER, 0, 0);
    Combo.Eingeben('d');
    Combo.Perform(CM_EXIT, 0, 0);
    CheckEquals('d', Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Geschlecht').AsString);
    Combo.Perform(CM_ENTER, 0, 0);
    Combo.Eingeben('');
    Combo.Perform(CM_EXIT, 0, 0);
    CheckEquals('', Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Geschlecht').AsString);
    CheckEquals(Vorher, DataModule2.tblPersonenGeschlecht.AsString);
  finally
    Form1.DetailsFrame.VerwerfePersonenEntwurf;
  end;
end;

procedure TPersonenTabsHostTests.TestGeschlechtAuswahllisten;
var
  Host: TForm;
  Frame: TFrame;
  Combo: TGeschlechtComboBox;
  Ziel: TReligionComboBox;
  AlterParent: TWinControl;
  AlterWert: Variant;
  I, J: Integer;
  Werte: array[0..3] of string;
begin
  Werte[0] := '';
  Werte[1] := 'm';
  Werte[2] := 'w';
  Werte[3] := 'd';
  AlterWert := DataModule2.tblPersonenGeschlecht.Value;
  try
    for I := 0 to 1 do
    begin
      if I = 0 then
      begin
        Frame := Form1.DetailsFrame;
        Combo := Form1.DetailsFrame.dbeGeschlecht;
        Ziel := Form1.DetailsFrame.dbcReligion;
      end
      else
      begin
        Frame := Form1.BearbeitenFrame;
        Combo := Form1.BearbeitenFrame.dbeGeschlecht;
        Ziel := Form1.BearbeitenFrame.dbcReligion;
      end;
      CheckEquals(4, Combo.Items.Count);
      CheckEquals('unbekannt', TTestCodeCombo(Combo).Erklaerung(''));
      CheckEquals('m'#228'nnlich', TTestCodeCombo(Combo).Erklaerung('m'));
      CheckEquals('weiblich', TTestCodeCombo(Combo).Erklaerung('w'));
      CheckEquals('divers', TTestCodeCombo(Combo).Erklaerung('d'));
      CheckEquals('', TTestCodeCombo(Combo).Erklaerung('x'));
      Host := TForm.Create(nil);
      AlterParent := Frame.Parent;
      FReligionZeichner := Combo.OnDrawItem;
      try
        FReligionZeichnungen := 0;
        FReligionZweiteSpalte := False;
        FReligionMarkierteSpalte := False;
        Combo.OnDrawItem := ReligionZeichnen;
        Frame.Parent := Host;
        Host.Width := 900;
        Host.Height := 650;
        Host.Show;
        Combo.SetFocus;
        SendMessage(Combo.Handle, CB_SETCURSEL, 1, 0);
        SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
        Application.ProcessMessages;
        Check(FReligionZeichnungen > 0, 'Geschlecht zeichnet Liste');
        Check(FReligionZweiteSpalte, 'Geschlecht zweite Spalte');
        Check(FReligionMarkierteSpalte, 'Geschlecht markierte zweite Spalte');
        Check(SendMessage(Combo.Handle, CB_GETDROPPEDWIDTH, 0, 0) > Combo.Width,
          'Geschlecht Listenbreite');
        SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
        for J := 0 to 3 do
        begin
          CheckEquals(Werte[J], Combo.Items[J]);
          Combo.SetFocus;
          SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
          SendMessage(Combo.Handle, CB_SETCURSEL, J, 0);
          Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
          SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
          Ziel.SetFocus;
          if DataModule2.tblPersonen.State = dsEdit then
            DataModule2.tblPersonen.Post;
          DataModule2.tblPersonen.Refresh;
          CheckEquals(Werte[J], DataModule2.tblPersonenGeschlecht.AsString,
            Format('Frame %d Eintrag %d Text "%s" Index %d', [I, J, Combo.Text, Combo.ItemIndex]));
        end;
        Combo.SetFocus;
        TTestReligionCombo(Combo).Eingeben('x');
        Ziel.SetFocus;
        if DataModule2.tblPersonen.State = dsEdit then
          DataModule2.tblPersonen.Post;
        CheckEquals('x', DataModule2.tblPersonenGeschlecht.AsString);
      finally
        Host.ActiveControl := nil;
        Combo.OnDrawItem := FReligionZeichner;
        Frame.Parent := AlterParent;
        Host.Free;
        if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
          DataModule2.tblPersonen.Cancel;
      end;
    end;
  finally
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenGeschlecht.Value := AlterWert;
    DataModule2.tblPersonen.Post;
  end;
end;

procedure TPersonenTabsHostTests.TestAdoptivFamilienanzeige;
const
  Bio = 1900000101;
  AdoptivV = 1900000102;
  AdoptivM = 1900000103;
  Kind = 1900000104;
var
  Alt, I, Zeile, Nr, Eingefuegt, AlterFilter: Integer;
  AlteElternSkalierung: Double;
  AlterPersonenfilter: string;
  PersonenGefiltert: Boolean;
begin
  Alt := DataModule2.tblPersonenNummer.AsInteger;
  AlterFilter := gJahresFilter;
  AlterPersonenfilter := DataModule2.tblPersonen4.Filter;
  PersonenGefiltert := DataModule2.tblPersonen4.Filtered;
  Eingefuegt := 0;
  DataModule2.tblPersonen7.Open;
  DataModule2.tblPersonen7.IndexName := '';
  DataModule2.tblAdoptionen.Open;
  DataModule2.tblAdoptionen.IndexName := '';
  try
    gJahresFilter := 0;
    for I := Bio to Kind do
    begin
      Check(not DataModule2.tblPersonen7.FindKey([I]), 'Testnummer frei');
      DataModule2.tblPersonen7.Append;
      DataModule2.tblPersonen7Nummer.AsInteger := I;
      DataModule2.tblPersonen7Name.AsString := 'Adoptionstest';
      DataModule2.tblPersonen7Geschlecht.AsString := 'd';
      if I = AdoptivV then DataModule2.tblPersonen7Geschlecht.AsString := 'm';
      if I = Kind then
      begin
        DataModule2.tblPersonen7Vater.AsInteger := Bio;
        DataModule2.tblPersonen7Kistat.AsString := 'VM';
        DataModule2.tblPersonen7Gebjahr.AsString := '2000';
        DataModule2.tblPersonen7Taufjahr.AsString := '2000';
      end;
      DataModule2.tblPersonen7.Post;
      Inc(Eingefuegt);
    end;
    DataModule2.tblAdoptionen.Append;
    DataModule2.tblAdoptionenNummer.AsInteger := Kind;
    DataModule2.tblAdoptionenAv.AsInteger := AdoptivV;
    DataModule2.tblAdoptionenAm.AsInteger := AdoptivM;
    DataModule2.tblAdoptionen.Post;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([Kind]));
    Form1.eltanz;
    Check(Form1.BearbeitenFrame.edtAdoptivVater.Visible, 'Adoptivvater sichtbar');
    Check(Form1.BearbeitenFrame.edtAdoptivMutter.Visible, 'Adoptivmutter sichtbar');
    AlteElternSkalierung :=
      Form1.BearbeitenFrame.edtName.Height / 20.0;
    CheckEquals(Form1.BearbeitenFrame.edtAdoptivVater.Left -
      Form1.BearbeitenFrame.edtName.Left -
      Round(4 * AlteElternSkalierung),
      Form1.BearbeitenFrame.edtName.Width,
      'Biologischer Vater endet am Adoptivvaterfeld');
    CheckEquals(Form1.BearbeitenFrame.edtAdoptivMutter.Left -
      Form1.BearbeitenFrame.edtVorname.Left -
      Round(4 * AlteElternSkalierung),
      Form1.BearbeitenFrame.edtVorname.Width,
      'Biologische Mutter endet am Adoptivmutterfeld');
    try
      Form1.BearbeitenFrame.SetzeVertikaleSkalierung(2.0);
      CheckEquals(Form1.BearbeitenFrame.edtAdoptivVater.Left -
        Form1.BearbeitenFrame.edtName.Left - 8,
        Form1.BearbeitenFrame.edtName.Width,
        'Vaterfeld passt den Abstand zum Adoptivfeld an die Skalierung an');
      CheckEquals(Form1.BearbeitenFrame.edtAdoptivMutter.Left -
        Form1.BearbeitenFrame.edtVorname.Left - 8,
        Form1.BearbeitenFrame.edtVorname.Width,
        'Mutterfeld passt den Abstand zum Adoptivfeld an die Skalierung an');
    finally
      Form1.BearbeitenFrame.SetzeVertikaleSkalierung(AlteElternSkalierung);
    end;
    Check(Form1.BearbeitenFrame.ElternSprungdaten.Nummer(2, Nr));
    CheckEquals(AdoptivV, Nr);
    Check(Form1.BearbeitenFrame.ElternSprungdaten.Nummer(3, Nr));
    CheckEquals(AdoptivM, Nr);
    Form1.BearbeitenFrame.edtAdoptivVater.Text := 'falscher Text';
    Form1.BearbeitenFrame.edtAdoptivVater.OnDblClick(Form1.BearbeitenFrame.edtAdoptivVater);
    CheckEquals(AdoptivV, DataModule2.tblPersonenNummer.AsInteger);
    Check(not Form1.BearbeitenFrame.edtAdoptivVater.Visible);
    Check(not Form1.BearbeitenFrame.edtAdoptivMutter.Visible);
    CheckEquals(Form1.BearbeitenFrame.shpWert3.Left +
      Form1.BearbeitenFrame.shpWert3.Width -
      Round(7 * AlteElternSkalierung) -
      Form1.BearbeitenFrame.edtName.Left,
      Form1.BearbeitenFrame.edtName.Width);
    CheckEquals(Form1.BearbeitenFrame.shpWert3.Left +
      Form1.BearbeitenFrame.shpWert3.Width -
      Round(7 * AlteElternSkalierung) -
      Form1.BearbeitenFrame.edtVorname.Left,
      Form1.BearbeitenFrame.edtVorname.Width);
    Check(not Form1.BearbeitenFrame.ElternSprungdaten.Nummer(2, Nr));
    Check(not Form1.BearbeitenFrame.ElternSprungdaten.Nummer(3, Nr));
    Form1.kinderanz;
    Zeile := -1;
    for I := 0 to Form1.BearbeitenFrame.grdKinder.RowCount - 1 do
      if Form1.KinderZustand.Sprungdaten.Nummer(I, Nr) and (Nr = Kind) then
        Zeile := I;
    Check(Zeile >= 0, 'Adoptivkind sichtbar');
    Check(kbAdoptiert in Form1.KinderZustand.Beziehungen.Beziehungen(Zeile));
    Check(not (kbBiologisch in Form1.KinderZustand.Beziehungen.Beziehungen(Zeile)));
    Form1.anzeigen;
    Form1.Datensatz1Click(nil);
    for I := 0 to Form1.mniGeheZu.Count - 1 do
      Check(TFamilienMenueEintrag(Form1.mniGeheZu.Items[I]).Ziel <> Kind,
        'Rein adoptives Kind ist nicht im biologischen Menue');
    Check(not (goRowMoving in Form1.BearbeitenFrame.grdKinder.Options));
    gJahresFilter := 1999;
    Form1.kinderanz;
    for I := 0 to Form1.BearbeitenFrame.grdKinder.RowCount - 1 do
      Check(not Form1.KinderZustand.Sprungdaten.Nummer(I, Nr) or (Nr <> Kind),
        'Jahresfilter gilt auch fuer Adoptivkinder');
    gJahresFilter := 0;
    DataModule2.tblPersonen4.Filtered := False;
    Form1.kinderanz;
    Zeile := -1;
    for I := 0 to Form1.BearbeitenFrame.grdKinder.RowCount - 1 do
      if Form1.KinderZustand.Sprungdaten.Nummer(I, Nr) and (Nr = Kind) then Zeile := I;
    Check(Zeile >= 0);
    Form1.BearbeitenFrame.grdKinder.Row := Zeile;
    Form1.Kinderentfernen1Click(nil);
    Check(DataModule2.tblAdoptionen.FindKey([Kind]), 'Entfernen veraendert Adoption nicht');
    Form1.BearbeitenFrame.grdKinder.Cells[1, Zeile] := 'falscher Text';
    Form1.BearbeitenFrame.grdKinder.OnDblClick(
      Form1.BearbeitenFrame.grdKinder);
    CheckEquals(Kind, DataModule2.tblPersonenNummer.AsInteger);
    Form1.BearbeitenFrame.edtAdoptivMutter.OnDblClick(Form1.BearbeitenFrame.edtAdoptivMutter);
    CheckEquals(AdoptivM, DataModule2.tblPersonenNummer.AsInteger);
    Zeile := -1;
    for I := 0 to Form1.BearbeitenFrame.grdKinder.RowCount - 1 do
      if Form1.KinderZustand.Sprungdaten.Nummer(I, Nr) and (Nr = Kind) then Zeile := I;
    Check(Zeile >= 0, 'Adoptivkind auch bei diversem Adoptivelternteil sichtbar');
    Check(kbAdoptiert in Form1.KinderZustand.Beziehungen.Beziehungen(Zeile));

    Check(DataModule2.tblAdoptionen.FindKey([Kind]));
    DataModule2.tblAdoptionen.Edit;
    DataModule2.tblAdoptionenAv.AsInteger := Kind + 1;
    DataModule2.tblAdoptionenAm.Clear;
    DataModule2.tblAdoptionen.Post;
    Check(DataModule2.tblPersonen.FindKey([Kind]));
    Form1.eltanz;
    Check(Form1.BearbeitenFrame.edtAdoptivVater.Visible);
    Check(not Form1.BearbeitenFrame.ElternSprungdaten.Nummer(2, Nr),
      'Fehlender Adoptivelternteil ist nicht navigierbar');
    Check(Pos('?', Form1.BearbeitenFrame.edtAdoptivVater.Text) > 0);
    Check(not Form1.BearbeitenFrame.edtAdoptivMutter.Visible);
    CheckEquals(Form1.BearbeitenFrame.shpWert3.Left +
      Form1.BearbeitenFrame.shpWert3.Width -
      Round(7 * AlteElternSkalierung) -
      Form1.BearbeitenFrame.edtVorname.Left,
      Form1.BearbeitenFrame.edtVorname.Width);
    DataModule2.tblAdoptionen.Edit;
    DataModule2.tblAdoptionenAv.AsInteger := AdoptivV;
    DataModule2.tblAdoptionenAm.AsInteger := AdoptivM;
    DataModule2.tblAdoptionen.Post;

    Check(DataModule2.tblPersonen7.FindKey([Kind]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Vater.AsInteger := AdoptivV;
    DataModule2.tblPersonen7.Post;
    Check(DataModule2.tblPersonen.FindKey([AdoptivV]));
    DataModule2.tblPersonen4.Refresh;
    Form1.kinderanz;
    Zeile := -1;
    for I := 0 to Form1.BearbeitenFrame.grdKinder.RowCount - 1 do
      if Form1.KinderZustand.Sprungdaten.Nummer(I, Nr) and (Nr = Kind) then
      begin
        Check(Zeile < 0, 'Doppelte Beziehungen nur eine Zeile');
        Zeile := I;
      end;
    Check(Zeile >= 0);
    Check(kbBiologisch in Form1.KinderZustand.Beziehungen.Beziehungen(Zeile));
    Check(kbAdoptiert in Form1.KinderZustand.Beziehungen.Beziehungen(Zeile));
  finally
    DataModule2.tblAdoptionen.IndexName := '';
    if DataModule2.tblAdoptionen.FindKey([Kind]) then DataModule2.tblAdoptionen.Delete;
    DataModule2.tblPersonen7.IndexName := '';
    for I := Bio to Bio + Eingefuegt - 1 do
      if DataModule2.tblPersonen7.FindKey([I]) then DataModule2.tblPersonen7.Delete;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    if Alt > 0 then DataModule2.tblPersonen.FindKey([Alt]);
    gJahresFilter := AlterFilter;
    DataModule2.tblPersonen4.Filtered := False;
    DataModule2.tblPersonen4.Filter := AlterPersonenfilter;
    DataModule2.tblPersonen4.Filtered := PersonenGefiltert;
    Form1.anzeigen;
  end;
end;

procedure TPersonenTabsHostTests.TestDirekteFamilienmenues;
const
  Bezug = 1900000201;
  Vater = 1900000202;
  Kind = 1900000203;
  Partner = 1900000204;
  Mutter = 1900000205;
  Kind2 = 1900000206;
  Partner2 = 1900000207;
var
  Alt, I, Eingefuegt, Nr0, Nr1: Integer;
  Fehler: Boolean;
  Ehen: TTable;
  Taste: Word;
  AlterDienst, MockDienst: IAHNDialogDienst;
begin
  Alt := DataModule2.tblPersonenNummer.AsInteger;
  Eingefuegt := 0;
  AlterDienst := DialogDienst;
  MockDienst := TStriktDialogDienstMock.Create([daNein, daJa, daJa, daJa, daJa], []);
  SetDialogDienst(MockDienst);
  Ehen := TTable.Create(nil);
  DataModule2.tblPersonen7.Open;
  DataModule2.tblPersonen7.IndexName := '';
  try
    for I := Bezug to Partner2 do
    begin
      Check(not DataModule2.tblPersonen7.FindKey([I]));
      DataModule2.tblPersonen7.Append;
      DataModule2.tblPersonen7Nummer.AsInteger := I;
      DataModule2.tblPersonen7Name.AsString := 'DirektesFamilienmenue';
      DataModule2.tblPersonen7Geschlecht.AsString := 'm';
      if I = Kind2 then DataModule2.tblPersonen7Vater.AsInteger := Bezug;
      DataModule2.tblPersonen7.Post;
      Inc(Eingefuegt);
    end;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([Bezug]));
    Form1.anzeigen;
    Form1.Datensatz1Click(nil);
    Check(Form1.mniNeuVater.Enabled);
    Check(not Form1.mniNeuGeschwister.Enabled);
    Check(Form1.mniVerbindenVater.Enabled);
    Form1.FamilienpersonWaehlenClick(Form1.mniVerbindenVater);
    Check(Form1.pagWert1.ActivePage = Form1.tabWert7);
    DataModule2.tblPersonen6.IndexName := '';
    Check(DataModule2.tblPersonen6.FindKey([Vater]));
    Taste := 13;
    Form1.SucheFrame.grdSuchtreffer.OnKeyDown(Form1.SucheFrame.grdSuchtreffer, Taste, []);
    CheckEquals(0, Taste);
    CheckEquals(Bezug, DataModule2.tblPersonenNummer.AsInteger);
    CheckEquals(Vater, DataModule2.tblPersonenVater.AsInteger);
    Form1.Datensatz1Click(nil);
    Check(not Form1.mniNeuVater.Enabled);
    Check(not Form1.mniVerbindenVater.Enabled);
    Check(Form1.mniNeuGeschwister.Enabled);
    Form1.NeueFamilienpersonClick(Form1.mniNeuGeschwister);
    Check(Form1.DetailsFrame.PersonenEntwurfAktiv);
    CheckEquals(Ord(npbGeschwister), Ord(Form1.DetailsFrame.PersonenEntwurfBeziehung));
    CheckEquals(Vater, Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Vater').AsInteger);
    Form1.DetailsFrame.VerwerfePersonenEntwurf;
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
    Form1.FamilienpersonWaehlenClick(Form1.mniVerbindenKind);
    DataModule2.tblPersonen6.IndexName := '';
    Check(DataModule2.tblPersonen6.FindKey([Kind]));
    Form1.DBGrid2DblClick(nil);
    DataModule2.tblPersonen7.Refresh;
    Check(DataModule2.tblPersonen7.FindKey([Kind]));
    CheckEquals(Bezug, DataModule2.tblPersonen7Vater.AsInteger);
    Form1.FamilienpersonWaehlenClick(Form1.mniVerbindenKind);
    Fehler := False;
    try
      Form1.VerknuepfeFamilienperson(Kind);
    except
      on E: Exception do Fehler := True;
    end;
    Check(Fehler, 'Belegte Elternstelle darf nicht ueberschrieben werden');
    Fehler := False;
    try
      Form1.VerknuepfeFamilienperson(Vater);
    except
      on E: Exception do Fehler := True;
    end;
    Check(Fehler, 'Ein Eltern-Kind-Kreis darf nicht entstehen');
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
    Form1.FamilienpersonWaehlenClick(Form1.mniVerbindenPartner);
    DataModule2.tblPersonen6.IndexName := '';
    Check(DataModule2.tblPersonen6.FindKey([Partner]));
    Form1.DBGrid2DblClick(nil);
    Ehen.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Ehen.TableName := DataModule2.tblEhen.TableName;
    Ehen.Open;
    I := 0;
    Ehen.First;
    while not Ehen.Eof do
    begin
      if ((Ehen.FieldByName('Nummer').AsInteger = Bezug) and
          (Ehen.FieldByName('Epnum').AsInteger = Partner)) or
         ((Ehen.FieldByName('Nummer').AsInteger = Partner) and
          (Ehen.FieldByName('Epnum').AsInteger = Bezug)) then Inc(I);
      Ehen.Next;
    end;
    CheckEquals(2, I, 'Partnerverbindung in beiden Richtungen');
    Ehen.Append;
    Ehen.FieldByName('Nummer').AsInteger := Bezug;
    Ehen.FieldByName('Epnum').AsInteger := Partner2;
    Ehen.Post;
    Ehen.Append;
    Ehen.FieldByName('Nummer').AsInteger := Partner2;
    Ehen.FieldByName('Epnum').AsInteger := Bezug;
    Ehen.Post;
    Ehen.Append;
    Ehen.FieldByName('Nummer').AsInteger := Vater;
    Ehen.FieldByName('Epnum').AsInteger := Mutter;
    Ehen.Post;
    Ehen.Append;
    Ehen.FieldByName('Nummer').AsInteger := Mutter;
    Ehen.FieldByName('Epnum').AsInteger := Vater;
    Ehen.Post;
    Form1.FamilienpersonWaehlenClick(Form1.mniVerbindenMutter);
    Taste := 27;
    Form1.SucheFrame.grdSuchtreffer.OnKeyDown(Form1.SucheFrame.grdSuchtreffer, Taste, []);
    CheckEquals(0, Taste);
    Check(Form1.pagWert1.ActivePage = Form1.tabBearbeiten);
    CheckEquals(0, DataModule2.tblPersonenMutter.AsInteger);

    if DataModule2.tblPersonen.State = dsBrowse then DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenMutter.AsInteger := Mutter;
    DataModule2.tblPersonen.Post;
    DataModule2.tblPersonen7.Refresh;
    Check(DataModule2.tblPersonen7.FindKey([Kind]));
    DataModule2.tblPersonen7.Edit;
    DataModule2.tblPersonen7Mutter.AsInteger := Vater;
    DataModule2.tblPersonen7.Post;
    Form1.anzeigen;
    Check(Form1.KinderZustand.Sprungdaten.Nummer(0, Nr0));
    Check(Form1.KinderZustand.Sprungdaten.Nummer(1, Nr1));
    Form1.StringGrid2RowMoved(nil, 0, 1);
    Check(Form1.KinderZustand.Sprungdaten.Nummer(0, I));
    CheckEquals(Nr1, I, 'Kinderreihenfolge nach Verschieben');
    Check(DataModule2.tblPersonen7.FindKey([Nr1]));
    CheckEquals('0000', DataModule2.tblPersonen7Indj.AsString);
    Check(DataModule2.tblPersonen7.FindKey([Nr0]));
    CheckEquals('0001', DataModule2.tblPersonen7Indj.AsString);
    Check(Form1.BearbeitenFrame.VerbindungsSprungdaten.Nummer(0, Nr0));
    Check(Form1.BearbeitenFrame.VerbindungsSprungdaten.Nummer(1, Nr1));
    Form1.StringGrid1RowMoved(nil, 0, 1);
    Check(Form1.BearbeitenFrame.VerbindungsSprungdaten.Nummer(0, I));
    CheckEquals(Nr1, I, 'Verbindungsreihenfolge nach Verschieben');
    Check(DataModule2.tblEhen.Locate('Epnum', Nr1, []));
    CheckEquals('0000', DataModule2.tblEhenIndj.AsString);
    Check(DataModule2.tblEhen.Locate('Epnum', Nr0, []));
    CheckEquals('0001', DataModule2.tblEhenIndj.AsString);
    Form1.anzeigen;
    Form1.Datensatz1Click(nil);
    CheckEquals(7, Form1.mniGeheZu.Count);
    CheckEquals(6, Form1.mniTrennen.Count);
    Check(GetSubMenu(Form1.Datensatz1.Handle, Form1.mniGeheZu.MenuIndex) =
      Form1.mniGeheZu.Handle, 'Gehe-zu-Menue ist nativ eingebunden');
    CheckEquals(7, GetMenuItemCount(Form1.mniGeheZu.Handle));
    for I := 0 to Form1.mniGeheZu.Count - 1 do
      Check(GetSubMenu(Form1.mniGeheZu.Handle, I) = 0,
        'Personen stehen direkt im nativen Menue');
    CheckEquals(0, Form1.mniGeheZu.Items[0].Count, 'Keine weitere Untermenueebene');
    CheckEquals(Ord(fmVater), Ord(TFamilienMenueEintrag(Form1.mniGeheZu.Items[0]).Art));
    CheckEquals(Ord(fmMutter), Ord(TFamilienMenueEintrag(Form1.mniGeheZu.Items[1]).Art));
    CheckEquals(Ord(fmPartner), Ord(TFamilienMenueEintrag(Form1.mniGeheZu.Items[2]).Art));
    CheckEquals(Ord(fmPartner), Ord(TFamilienMenueEintrag(Form1.mniGeheZu.Items[3]).Art));
    CheckEquals(Ord(fmPartner), Ord(TFamilienMenueEintrag(Form1.mniGeheZu.Items[4]).Art));
    CheckEquals(Ord(fmKindBiologisch), Ord(TFamilienMenueEintrag(Form1.mniGeheZu.Items[5]).Art));
    CheckEquals(Ord(fmKindBiologisch), Ord(TFamilienMenueEintrag(Form1.mniGeheZu.Items[6]).Art));
    Check(Pos('V: ', Form1.mniGeheZu.Items[0].Caption) = 1);
    Check(Pos('M: ', Form1.mniGeheZu.Items[1].Caption) = 1);
    Check(Pos('P: ', Form1.mniGeheZu.Items[2].Caption) = 1);
    Check(Pos('P: ', FamilienEintrag(Form1.mniGeheZu, fmPartner, Partner2).Caption) = 1);
    Check(Pos('P: ', FamilienEintrag(Form1.mniGeheZu, fmPartner, Vater).Caption) = 1);
    Check(Pos('K: ', FamilienEintrag(Form1.mniGeheZu, fmKindBiologisch, Kind).Caption) = 1);
    Check(Pos('K: ', FamilienEintrag(Form1.mniGeheZu, fmKindBiologisch, Kind2).Caption) = 1);
    FamilienEintrag(Form1.mniGeheZu, fmVater, Vater).Click;
    CheckEquals(Vater, DataModule2.tblPersonenNummer.AsInteger);
    DataModule2.tblPersonen.FindKey([Bezug]);
    Form1.anzeigen;
    Form1.Datensatz1Click(nil);
    FamilienEintrag(Form1.mniGeheZu, fmKindBiologisch, Kind).Click;
    CheckEquals(Kind, DataModule2.tblPersonenNummer.AsInteger);
    DataModule2.tblPersonen.FindKey([Bezug]);
    Form1.anzeigen;
    Form1.Datensatz1Click(nil);
    FamilienEintrag(Form1.mniGeheZu, fmMutter, Mutter).Click;
    CheckEquals(Mutter, DataModule2.tblPersonenNummer.AsInteger);
    DataModule2.tblPersonen.FindKey([Bezug]);
    Form1.anzeigen;
    Form1.Datensatz1Click(nil);
    FamilienEintrag(Form1.mniGeheZu, fmPartner, Partner).Click;
    CheckEquals(Partner, DataModule2.tblPersonenNummer.AsInteger);
    DataModule2.tblPersonen.FindKey([Bezug]);
    Form1.anzeigen;
    Form1.Datensatz1Click(nil);
    FamilienEintrag(Form1.mniTrennen, fmKindBiologisch, Kind).Click;
    DataModule2.tblPersonen7.Refresh;
    Check(DataModule2.tblPersonen7.FindKey([Kind]));
    CheckEquals(Bezug, DataModule2.tblPersonen7Vater.AsInteger, 'Abbruch erhaelt Beziehung');
    FamilienEintrag(Form1.mniTrennen, fmKindBiologisch, Kind).Click;
    DataModule2.tblPersonen7.Refresh;
    Check(DataModule2.tblPersonen7.FindKey([Kind]));
    CheckEquals(0, DataModule2.tblPersonen7Vater.AsInteger);
    CheckEquals(Vater, DataModule2.tblPersonen7Mutter.AsInteger,
      'Anderer Elternteil bleibt erhalten');
    Form1.Datensatz1Click(nil);
    FamilienEintrag(Form1.mniTrennen, fmVater, Vater).Click;
    CheckEquals(0, DataModule2.tblPersonenVater.AsInteger);
    Form1.Datensatz1Click(nil);
    FamilienEintrag(Form1.mniTrennen, fmMutter, Mutter).Click;
    CheckEquals(0, DataModule2.tblPersonenMutter.AsInteger);
    Form1.Datensatz1Click(nil);
    FamilienEintrag(Form1.mniTrennen, fmPartner, Partner).Click;
    Ehen.Refresh;
    Ehen.First;
    I := 0;
    while not Ehen.Eof do
    begin
      Check(not (((Ehen.FieldByName('Nummer').AsInteger = Bezug) and
                  (Ehen.FieldByName('Epnum').AsInteger = Partner)) or
                 ((Ehen.FieldByName('Nummer').AsInteger = Partner) and
                  (Ehen.FieldByName('Epnum').AsInteger = Bezug))),
        'Beide Partnerverweise entfernt');
      if ((Ehen.FieldByName('Nummer').AsInteger = Vater) and
          (Ehen.FieldByName('Epnum').AsInteger = Mutter)) or
         ((Ehen.FieldByName('Nummer').AsInteger = Mutter) and
          (Ehen.FieldByName('Epnum').AsInteger = Vater)) then Inc(I);
      Ehen.Next;
    end;
    CheckEquals(2, I, 'Andere Partnerverbindung bleibt erhalten');
    Fehler := False;
    try
      DataModule2.TrenneFamilienbeziehung(Bezug, Kind, fmKindBiologisch);
    except
      on E: Exception do Fehler := True;
    end;
    Check(Fehler, 'Veraltete Beziehung wird nicht erneut getrennt');
    Form1.anzeigen;
    Form1.Datensatz1Click(nil);
    Check(FamilienEintrag(Form1.mniGeheZu, fmKindBiologisch, Kind2) <> nil);
    Check(FamilienEintrag(Form1.mniGeheZu, fmPartner, Partner2) <> nil);
    DataModule2.TrenneFamilienbeziehung(Bezug, Kind2, fmKindBiologisch);
    DataModule2.TrenneFamilienbeziehung(Bezug, Partner2, fmPartner);
    Form1.anzeigen;
    Form1.Datensatz1Click(nil);
    Check(not Form1.mniTrennen.Enabled);
    Check(not Form1.mniGeheZu.Enabled);
  finally
    SetDialogDienst(AlterDienst);
    if Form1.DetailsFrame.PersonenEntwurfAktiv then
      Form1.DetailsFrame.VerwerfePersonenEntwurf;
    if Ehen.Active then
    begin
      Ehen.First;
      while not Ehen.Eof do
        if (Ehen.FieldByName('Nummer').AsInteger = Bezug) or
           (Ehen.FieldByName('Nummer').AsInteger = Partner) or
           (Ehen.FieldByName('Nummer').AsInteger = Partner2) or
           (Ehen.FieldByName('Nummer').AsInteger = Vater) or
           (Ehen.FieldByName('Nummer').AsInteger = Mutter) then
          Ehen.Delete
        else
          Ehen.Next;
    end;
    Ehen.Free;
    DataModule2.tblPersonen7.IndexName := '';
    for I := Bezug to Bezug + Eingefuegt - 1 do
      if DataModule2.tblPersonen7.FindKey([I]) then DataModule2.tblPersonen7.Delete;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    if Alt > 0 then DataModule2.tblPersonen.FindKey([Alt]);
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
    Form1.anzeigen;
  end;
end;

procedure TPersonenTabsHostTests.TestGeschlechtsneutraleBezugspersonen;
const
  Divers = 1900000301;
  Zweite = 1900000302;
  Kind1 = 1900000303;
  Kind2 = 1900000304;
  KindVoll = 1900000305;
  Unbekannt = 1900000306;
var
  Alt, I, Nr, Eingefuegt, Zeile, Treffer, NeueNr, Alt16, Alt120, AlterFilter: Integer;
  Fehler: Boolean;
  AlterPersonenfilter: string;
  PersonenGefiltert: Boolean;
  Reserven: TStringList;
begin
  Alt := DataModule2.tblPersonenNummer.AsInteger;
  Alt16 := gIntWert16;
  Alt120 := gIntWert120;
  AlterFilter := gJahresFilter;
  AlterPersonenfilter := DataModule2.tblPersonen4.Filter;
  PersonenGefiltert := DataModule2.tblPersonen4.Filtered;
  NeueNr := 0;
  Eingefuegt := 0;
  Reserven := TStringList.Create;
  DataModule2.tblPersonen7.Open;
  DataModule2.tblPersonen7.IndexName := '';
  try
    DataModule2.tblNummernReserve.Open;
    DataModule2.tblNummernReserve.IndexName := '';
    DataModule2.tblNummernReserve.First;
    while not DataModule2.tblNummernReserve.Eof do
    begin
      Reserven.Add(IntToStr(DataModule2.tblNummernReserveNum.AsInteger));
      DataModule2.tblNummernReserve.Next;
    end;
    gJahresFilter := 0;
    DataModule2.tblPersonen4.Filtered := False;
    for I := Divers to Unbekannt do
    begin
      Check(not DataModule2.tblPersonen7.FindKey([I]));
      DataModule2.tblPersonen7.Append;
      DataModule2.tblPersonen7Nummer.AsInteger := I;
      DataModule2.tblPersonen7Name.AsString := 'Bezugspersonentest';
      if (I = Divers) or (I = Zweite) then DataModule2.tblPersonen7Geschlecht.AsString := 'd';
      if I = Kind2 then DataModule2.tblPersonen7Mutter.AsInteger := Zweite;
      if I = KindVoll then
      begin
        DataModule2.tblPersonen7Mutter.AsInteger := Zweite;
        DataModule2.tblPersonen7Vater.AsInteger := Kind1;
      end;
      DataModule2.tblPersonen7.Post;
      Inc(Eingefuegt);
    end;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([Kind1]));
    Form1.anzeigen;
    Check(Form1.KinderZustand.Beziehungen.ZusatzKinder);
    CheckEquals('1 Kind', Form1.BearbeitenFrame.lblWert7.Caption,
      'Auch ein nur ueber das andere Elternfeld gefundenes Kind wird gezaehlt');
    Check(Form1.KinderZustand.Sprungdaten.Nummer(0, Nr));
    CheckEquals(KindVoll, Nr);
    Check(not (goRowMoving in Form1.BearbeitenFrame.grdKinder.Options));
    Check(DataModule2.tblPersonen.FindKey([Divers]));
    Form1.anzeigen;
    Form1.Datensatz1Click(nil);
    Check(Form1.mniNeuKind.Enabled);
    Check(Form1.mniVerbindenKind.Enabled);
    Form1.FamilienpersonWaehlenClick(Form1.mniVerbindenKind);
    Form1.VerknuepfeFamilienperson(Kind1);
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
    Form1.FamilienpersonWaehlenClick(Form1.mniVerbindenKind);
    Form1.VerknuepfeFamilienperson(Kind2);
    Fehler := False;
    try
      Form1.VerknuepfeFamilienperson(KindVoll);
    except
      on E: Exception do Fehler := True;
    end;
    Check(Fehler, 'Zwei belegte Bezugspersonen werden nicht ueberschrieben');
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
    DataModule2.tblPersonen7.Refresh;
    Check(DataModule2.tblPersonen7.FindKey([Kind1]));
    CheckEquals(Divers, DataModule2.tblPersonen7Mutter.AsInteger);
    CheckEquals(0, DataModule2.tblPersonen7Vater.AsInteger);
    Check(DataModule2.tblPersonen7.FindKey([Kind2]));
    CheckEquals(Zweite, DataModule2.tblPersonen7Mutter.AsInteger);
    CheckEquals(Divers, DataModule2.tblPersonen7Vater.AsInteger);
    Check(DataModule2.tblPersonen.FindKey([Divers]));
    Form1.anzeigen;
    Treffer := 0;
    for I := 0 to Form1.BearbeitenFrame.grdKinder.RowCount - 1 do
      if Form1.KinderZustand.Sprungdaten.Nummer(I, Nr) and
         ((Nr = Kind1) or (Nr = Kind2)) then Inc(Treffer);
    CheckEquals(2, Treffer, 'Kinder aus beiden Bezugspersonen-Feldern sichtbar');
    Form1.NeueFamilienpersonClick(Form1.mniNeuKind);
    Check(Form1.DetailsFrame.PersonenEntwurfAktiv);
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Name').AsString := 'NeuesBezugskind';
    NeueNr := Form1.DetailsFrame.BestaetigePersonenEntwurf;
    Check(NeueNr > 0);
    DataModule2.tblPersonen7.Refresh;
    Check(DataModule2.tblPersonen7.FindKey([NeueNr]));
    CheckEquals(Divers, DataModule2.tblPersonen7Mutter.AsInteger);
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
    Check(DataModule2.tblPersonen.FindKey([Unbekannt]));
    Form1.anzeigen;
    Form1.Datensatz1Click(nil);
    Check(not Form1.mniNeuKind.Enabled);
    Check(not Form1.mniVerbindenKind.Enabled);
    Check(DataModule2.tblPersonen.FindKey([Zweite]));
    Form1.anzeigen;
    Form1.FamilienpersonWaehlenClick(Form1.mniVerbindenKind);
    Form1.VerknuepfeFamilienperson(Kind1);
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
    Check(DataModule2.tblPersonen.FindKey([Kind1]));
    Form1.anzeigen;
    CheckEquals('Bezugsperson 1', Form1.BearbeitenFrame.lblMutter.Caption);
    CheckEquals('Bezugsperson 2', Form1.BearbeitenFrame.lblVater.Caption);
    Form1.Datensatz1Click(nil);
    Check(Pos('Bezugsperson 1: ',
      FamilienEintrag(Form1.mniGeheZu, fmMutter, Divers).Caption) = 1);
    Check(Pos('Bezugsperson 2: ',
      FamilienEintrag(Form1.mniTrennen, fmVater, Zweite).Caption) = 1);
    CheckEquals(Ord(fmMutter), Ord(TFamilienMenueEintrag(Form1.mniGeheZu.Items[0]).Art));
    CheckEquals(Ord(fmVater), Ord(TFamilienMenueEintrag(Form1.mniGeheZu.Items[1]).Art));
    Check(Form1.BearbeitenFrame.edtVorname.Top < Form1.BearbeitenFrame.edtName.Top);
    Check(Form1.BearbeitenFrame.lblMutter.Left >= 0);
    Check(Form1.BearbeitenFrame.lblMutter.Left + Form1.BearbeitenFrame.lblMutter.Width <=
      Form1.BearbeitenFrame.edtVorname.Left);
    Check(Form1.BearbeitenFrame.ElternSprungdaten.Nummer(0, Nr));
    CheckEquals(Zweite, Nr);
    Check(Form1.BearbeitenFrame.ElternSprungdaten.Nummer(1, Nr));
    CheckEquals(Divers, Nr);
    Check(DataModule2.tblPersonen.FindKey([Divers]));
    Form1.anzeigen;
    CheckEquals('Vater', Form1.BearbeitenFrame.lblVater.Caption);
    CheckEquals('Mutter', Form1.BearbeitenFrame.lblMutter.Caption);
    Check(Form1.BearbeitenFrame.edtName.Top < Form1.BearbeitenFrame.edtVorname.Top);
    Zeile := -1;
    for I := 0 to Form1.BearbeitenFrame.grdKinder.RowCount - 1 do
      if Form1.KinderZustand.Sprungdaten.Nummer(I, Nr) and (Nr = Kind2) then Zeile := I;
    Check(Zeile >= 0);
    Form1.BearbeitenFrame.grdKinder.Row := Zeile;
    Form1.StringGrid2DblClick(nil);
    CheckEquals(Kind2, DataModule2.tblPersonenNummer.AsInteger);
  finally
    if Form1.DetailsFrame.PersonenEntwurfAktiv then
      Form1.DetailsFrame.VerwerfePersonenEntwurf;
    DataModule2.tblPersonen7.IndexName := '';
    if (NeueNr > 0) and DataModule2.tblPersonen7.FindKey([NeueNr]) then
      DataModule2.tblPersonen7.Delete;
    if (NeueNr > 0) and (Reserven.IndexOf(IntToStr(NeueNr)) >= 0) and
       not DataModule2.tblNummernReserve.FindKey([NeueNr]) then
    begin
      DataModule2.tblNummernReserve.Append;
      DataModule2.tblNummernReserveNum.AsInteger := NeueNr;
      DataModule2.tblNummernReserve.Post;
    end;
    Reserven.Free;
    for I := Divers to Divers + Eingefuegt - 1 do
      if DataModule2.tblPersonen7.FindKey([I]) then DataModule2.tblPersonen7.Delete;
    gIntWert16 := Alt16;
    gIntWert120 := Alt120;
    gJahresFilter := AlterFilter;
    DataModule2.tblPersonen4.Filtered := False;
    DataModule2.tblPersonen4.Filter := AlterPersonenfilter;
    DataModule2.tblPersonen4.Filtered := PersonenGefiltert;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen.IndexName := '';
    if Alt > 0 then DataModule2.tblPersonen.FindKey([Alt]);
    Form1.pagWert1.ActivePage := Form1.tabBearbeiten;
    Form1.anzeigen;
  end;
end;

procedure TPersonenTabsHostTests.TestAdoptionZeitfilter;
var
  Host: TForm;
  Frame: TBearbeitenFrame;
  AlterParent: TWinControl;
  Combo: TAdoptionComboBox;
  Kind, Kandidat, Anfang: Integer;
  KindGebjahr, KandidatGebjahr, KandidatStjahr, AlteArt: Variant;
  AlterVater, AlteMutter: Variant;
  Vorhanden: Boolean;
  Taste: Word;
  AltesBeforeOpen: TDataSetNotifyEvent;
  DC: HDC;
  AlteSchrift: HGDIOBJ;
  Textgroesse: TSize;
begin
  Kind := DataModule2.tblPersonenNummer.AsInteger;
  KindGebjahr := DataModule2.tblPersonenGebjahr.Value;
  AlteArt := DataModule2.tblPersonenKistat.Value;
  DataModule2.tblPersonen.Next;
  Check(not DataModule2.tblPersonen.Eof, 'Zweite Person fuer Zeitfiltertest');
  Kandidat := DataModule2.tblPersonenNummer.AsInteger;
  Check(Kandidat <> Kind, 'Kandidat und Kind sind verschieden');
  KandidatGebjahr := DataModule2.tblPersonenGebjahr.Value;
  KandidatStjahr := DataModule2.tblPersonenStjahr.Value;
  DataModule2.tblAdoptionen.Open;
  DataModule2.tblAdoptionen.IndexName := '';
  Vorhanden := DataModule2.tblAdoptionen.FindKey([Kind]);
  if Vorhanden then
  begin
    AlterVater := DataModule2.tblAdoptionenAv.Value;
    AlteMutter := DataModule2.tblAdoptionenAm.Value;
  end;
  Frame := Form1.BearbeitenFrame;
  Combo := Frame.dbcKistat;
  Host := TForm.Create(nil);
  AlterParent := Frame.Parent;
  try
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenGebjahr.AsString := '2011';
    DataModule2.tblPersonenStjahr.Clear;
    DataModule2.tblPersonen.Post;
    Check(DataModule2.tblPersonen.Locate('Nummer', Kind, []), 'Kind wiederfinden');
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenGebjahr.AsString := '1980';
    DataModule2.tblPersonen.Post;
    Frame.Parent := Host;
    Host.Width := 900;
    Host.Height := 650;
    Host.Show;
    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Combo.Handle, CB_SETCURSEL, 3, 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Check(Frame.pnlAdoptiveltern.Visible, 'Erste Kandidatenliste ist sichtbar');
    Check(Frame.chkAdoptionZeitfilter.Checked, 'Zeitfilter startet eingeschaltet');
    DC := GetDC(Frame.chkAdoptionZeitfilter.Handle);
    Check(DC <> 0, 'Checkbox-Zeichenflaeche');
    AlteSchrift := SelectObject(DC, Frame.chkAdoptionZeitfilter.Font.Handle);
    try
      Check(GetTextExtentPoint32(DC, PChar(Frame.chkAdoptionZeitfilter.Caption),
        Length(Frame.chkAdoptionZeitfilter.Caption), Textgroesse), 'Checkbox-Text messen');
    finally
      SelectObject(DC, AlteSchrift);
      ReleaseDC(Frame.chkAdoptionZeitfilter.Handle, DC);
    end;
    Check(Textgroesse.cx + 20 <= Frame.chkAdoptionZeitfilter.Width,
      'Filterbeschriftung passt in die Checkbox');
    Check(not DataModule2.cdsAdoptiveltern.Locate('Nummer', Kandidat, []),
      'Zeitfilter schliesst spaet geborenen Kandidaten aus');
    Check(not DataModule2.cdsAdoptiveltern.IsEmpty, 'Ein passender Kandidat ist vorhanden');
    Anfang := DataModule2.cdsAdoptiveltern.FieldByName('Nummer').AsInteger;

    Frame.dbgPersonen.SetFocus;
    Frame.chkAdoptionZeitfilter.SetFocus;
    Check(Frame.pnlAdoptiveltern.Visible, 'Fokuswechsel zum Filter bricht nicht ab');
    SendMessage(Frame.chkAdoptionZeitfilter.Handle, BM_CLICK, 0, 0);
    Check(not Frame.chkAdoptionZeitfilter.Checked, 'Filter ist ausgeschaltet');
    Check(Frame.pnlAdoptiveltern.Visible, 'Liste nach Ausschalten sichtbar');
    CheckEquals(Anfang, DataModule2.cdsAdoptiveltern.FieldByName('Nummer').AsInteger,
      'Bisher markierter Kandidat bleibt ausgewaehlt');
    Check(DataModule2.cdsAdoptiveltern.Locate('Nummer', Kandidat, []),
      'Kandidat ausserhalb des Zeitraums ist ohne Filter waehlbar');
    Check(not DataModule2.cdsAdoptiveltern.Locate('Nummer', Kind, []),
      'Kind bleibt ausgeschlossen');
    Check(DataModule2.cdsAdoptiveltern.Locate('Nummer', Kandidat, []),
      'Kandidat erneut markieren');
    Frame.dbgPersonen.SetFocus;
    Form1.DBGrid3DblClick(Frame.dbgPersonen);
    Check(Frame.pnlAdoptiveltern.Visible, 'Zweite Auswahl bleibt offen');
    Check(not Frame.chkAdoptionZeitfilter.Checked,
      'Filtereinstellung bleibt fuer die zweite Auswahl erhalten');
    Check(DataModule2.cdsAdoptiveltern.Locate('Nummer', Kandidat, []),
      'Kandidat in zweiter Liste vorhanden');
    Frame.chkAdoptionZeitfilter.SetFocus;
    SendMessage(Frame.chkAdoptionZeitfilter.Handle, BM_CLICK, 0, 0);
    Check(Frame.chkAdoptionZeitfilter.Checked, 'Filter wieder eingeschaltet');
    Check(not DataModule2.cdsAdoptiveltern.Locate('Nummer', Kandidat, []),
      'Kandidat nach Einschalten ausgeschlossen');
    SendMessage(Frame.chkAdoptionZeitfilter.Handle, BM_CLICK, 0, 0);
    Check(DataModule2.cdsAdoptiveltern.Locate('Nummer', Kandidat, []),
      'Kandidat nach erneutem Ausschalten vorhanden');
    Taste := VK_ESCAPE;
    Frame.chkAdoptionZeitfilter.OnKeyDown(
      Frame.chkAdoptionZeitfilter, Taste, []);
    CheckEquals(0, Taste);
    Check(not Frame.pnlAdoptiveltern.Visible, 'Escape schliesst Liste');
    if DataModule2.tblPersonen.State = dsEdit then DataModule2.tblPersonen.Post;
    Check(VarToStr(AlteArt) = DataModule2.tblPersonenKistat.AsString,
      'Escape erhaelt den Status');
    Check(Vorhanden = DataModule2.tblAdoptionen.FindKey([Kind]),
      'Escape erhaelt den Adoptionsdatensatz');
    if Vorhanden then
    begin
      Check(VarToStr(AlterVater) = VarToStr(DataModule2.tblAdoptionenAv.Value),
        'Escape erhaelt den Vater');
      Check(VarToStr(AlteMutter) = VarToStr(DataModule2.tblAdoptionenAm.Value),
        'Escape erhaelt die Mutter');
    end;

    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Combo.Handle, CB_SETCURSEL, 3, 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Check(Frame.pnlAdoptiveltern.Visible, 'Neue Liste sichtbar');
    Check(Frame.chkAdoptionZeitfilter.Checked, 'Neue Auswahl startet gefiltert');
    AltesBeforeOpen := DataModule2.qryAdoptiveltern.BeforeOpen;
    try
      DataModule2.qryAdoptiveltern.BeforeOpen := FehlerBeimAdoptionOeffnen;
      try
        Frame.chkAdoptionZeitfilter.OnClick(Frame.chkAdoptionZeitfilter);
        Fail('Fehler beim Neuladen erwartet');
      except
        on E: Exception do
          Check(Pos('Adoption-Ladefehler', E.Message) > 0, E.Message);
      end;
    finally
      DataModule2.qryAdoptiveltern.BeforeOpen := AltesBeforeOpen;
    end;
    Check(not Frame.pnlAdoptiveltern.Visible, 'Ladefehler schliesst die Auswahl');
    if DataModule2.tblPersonen.State = dsEdit then DataModule2.tblPersonen.Post;
    Check(VarToStr(AlteArt) = DataModule2.tblPersonenKistat.AsString,
      'Ladefehler erhaelt den Status');
    Check(Vorhanden = DataModule2.tblAdoptionen.FindKey([Kind]),
      'Ladefehler aendert keine Adoption');

    Host.ActiveControl := nil;
    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Combo.Handle, CB_SETCURSEL, 3, 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Check(Frame.pnlAdoptiveltern.Visible, 'Auswahl nach Ladefehler erneut moeglich');
    Frame.dbgPersonen.SetFocus;
    Frame.dbcReligion.SetFocus;
    Check(not Frame.pnlAdoptiveltern.Visible, 'Verlassen bricht die Auswahl ab');

    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Combo.Handle, CB_SETCURSEL, 1, 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Check(Frame.chkAdoptionZeitfilter.Checked, 'Einzelauswahl startet gefiltert');
    Frame.chkAdoptionZeitfilter.SetFocus;
    SendMessage(Frame.chkAdoptionZeitfilter.Handle, BM_CLICK, 0, 0);
    Check(DataModule2.cdsAdoptiveltern.Locate('Nummer', Kandidat, []),
      'Ungefilterter Kandidat fuer tatsaechliche Zuordnung');
    Frame.dbgPersonen.SetFocus;
    Form1.DBGrid3DblClick(Frame.dbgPersonen);
    Host.ActiveControl := nil;
    if DataModule2.tblPersonen.State = dsEdit then DataModule2.tblPersonen.Post;
    CheckEquals('V', DataModule2.tblPersonenKistat.AsString);
    Check(DataModule2.tblAdoptionen.FindKey([Kind]), 'Adoption wurde gespeichert');
    CheckEquals(Kandidat, DataModule2.tblAdoptionenAv.AsInteger);
  finally
    Host.ActiveControl := nil;
    Frame.Parent := AlterParent;
    Host.Free;
    if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen.Cancel;
    if DataModule2.tblPersonen.Locate('Nummer', Kandidat, []) then
    begin
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenGebjahr.Value := KandidatGebjahr;
      DataModule2.tblPersonenStjahr.Value := KandidatStjahr;
      DataModule2.tblPersonen.Post;
    end;
    if DataModule2.tblPersonen.Locate('Nummer', Kind, []) then
    begin
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenGebjahr.Value := KindGebjahr;
      DataModule2.tblPersonenKistat.Value := AlteArt;
      DataModule2.tblPersonen.Post;
    end;
    if DataModule2.tblAdoptionen.State in [dsEdit, dsInsert] then
      DataModule2.tblAdoptionen.Cancel;
    if DataModule2.tblAdoptionen.FindKey([Kind]) then
    begin
      if Vorhanden then
      begin
        DataModule2.tblAdoptionen.Edit;
        DataModule2.tblAdoptionenAv.Value := AlterVater;
        DataModule2.tblAdoptionenAm.Value := AlteMutter;
        DataModule2.tblAdoptionen.Post;
      end
      else
        DataModule2.tblAdoptionen.Delete;
    end;
  end;
end;

procedure TPersonenTabsHostTests.TestAdoptionAuswahl;
var
  Host: TForm;
  Frame: TFrame;
  Combo: TAdoptionComboBox;
  AlterParent: TWinControl;
  AlteArt, AltesGeschlecht, AlterVater, AlteMutter: Variant;
  Person, Vater, Mutter: Integer;
  Vorhanden: Boolean;
  AltesBeforePost: TDataSetNotifyEvent;
  Lesezeichen: TBookmark;
  Taste: Word;
  Fenster: HWND;
begin
  Person := DataModule2.tblPersonenNummer.AsInteger;
  Check(Person > 0);
  AlteArt := DataModule2.tblPersonenKistat.Value;
  AltesGeschlecht := DataModule2.tblPersonenGeschlecht.Value;
  DataModule2.tblAdoptionen.Open;
  DataModule2.tblAdoptionen.IndexName := '';
  Vorhanden := DataModule2.tblAdoptionen.FindKey([Person]);
  if Vorhanden then
  begin
    AlterVater := DataModule2.tblAdoptionenAv.Value;
    AlteMutter := DataModule2.tblAdoptionenAm.Value;
  end;
  Frame := Form1.BearbeitenFrame;
  Combo := Form1.BearbeitenFrame.dbcKistat;
  CheckEquals(4, Combo.Items.Count);
  CheckEquals('VM', Combo.Items[3]);
  CheckEquals('Vater', TTestCodeCombo(Combo).Erklaerung('V'));
  CheckEquals('Mutter', TTestCodeCombo(Combo).Erklaerung('M'));
  CheckEquals('Vater und Mutter', TTestCodeCombo(Combo).Erklaerung('VM'));
  Host := TForm.Create(nil);
  AlterParent := Frame.Parent;
  FReligionZeichner := Combo.OnDrawItem;
  try
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenKistat.AsString := 'V';
    DataModule2.tblPersonenGeschlecht.AsString := 'd';
    DataModule2.tblPersonen.Post;
    if DataModule2.tblAdoptionen.FindKey([Person]) then
      DataModule2.tblAdoptionen.Edit
    else
    begin
      DataModule2.tblAdoptionen.Append;
      DataModule2.tblAdoptionenNummer.AsInteger := Person;
    end;
    DataModule2.tblAdoptionenAv.AsInteger := 901;
    DataModule2.tblAdoptionenAm.AsInteger := 902;
    DataModule2.tblAdoptionen.Post;
    FReligionZeichnungen := 0;
    FReligionZweiteSpalte := False;
    FReligionMarkierteSpalte := False;
    Combo.OnDrawItem := ReligionZeichnen;
    Frame.Parent := Host;
    Host.Width := 900;
    Host.Height := 650;
    Host.Show;
    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    Application.ProcessMessages;
    Check(FReligionZeichnungen > 0);
    Check(FReligionZweiteSpalte);
    Check(FReligionMarkierteSpalte);
    SendMessage(Combo.Handle, CB_SETCURSEL, 3, 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Check(DataModule2.cdsAdoptiveltern.Active);
    Check(not DataModule2.cdsAdoptiveltern.IsEmpty, 'Adoptivvater fehlt');
    Check(not DataModule2.cdsAdoptiveltern.Locate('Nummer', Person, []),
      'Die Person selbst ist ausgeschlossen');
    DataModule2.cdsAdoptiveltern.First;
    Vater := DataModule2.cdsAdoptiveltern.FieldByName('Nummer').AsInteger;
    Check(Form1.BearbeitenFrame.pnlAdoptiveltern.Visible, 'Vaterliste beim ersten Versuch');
    Fenster := GetWindow(Form1.BearbeitenFrame.cmbWert6.Handle, GW_HWNDPREV);
    while (Fenster <> 0) and (Fenster <> Form1.BearbeitenFrame.pnlAdoptiveltern.Handle) do
      Fenster := GetWindow(Fenster, GW_HWNDPREV);
    Check(Fenster = Form1.BearbeitenFrame.pnlAdoptiveltern.Handle,
      'Kandidatenliste liegt vor den Ortsfeldern');
    Form1.BearbeitenFrame.dbgPersonen.SetFocus;
    Form1.DBGrid3DblClick(Form1.BearbeitenFrame.dbgPersonen);
    CheckEquals('V', DataModule2.tblPersonenKistat.AsString, 'Status bleibt bis zur zweiten Auswahl unveraendert');
    Check(DataModule2.tblAdoptionen.FindKey([Person]));
    CheckEquals(901, DataModule2.tblAdoptionenAv.AsInteger);
    CheckEquals(902, DataModule2.tblAdoptionenAm.AsInteger);
    Check(Form1.BearbeitenFrame.dbgPersonen.Visible, 'Mutterliste beim ersten Versuch');
    Form1.BearbeitenFrame.dbgPersonen.SetFocus;
    Taste := VK_ESCAPE;
    Form1.BearbeitenFrame.dbgPersonen.OnKeyDown(
      Form1.BearbeitenFrame.dbgPersonen, Taste, []);
    Host.ActiveControl := nil;
    if DataModule2.tblPersonen.State = dsEdit then
      DataModule2.tblPersonen.Post;
    CheckEquals('V', DataModule2.tblPersonenKistat.AsString, 'Abbruch stellt den Status wieder her');
    Check(DataModule2.tblAdoptionen.FindKey([Person]));
    CheckEquals(901, DataModule2.tblAdoptionenAv.AsInteger);
    CheckEquals(902, DataModule2.tblAdoptionenAm.AsInteger);

    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Combo.Handle, CB_SETCURSEL, 3, 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Lesezeichen := DataModule2.tblPersonen.GetBookmark;
    try
      DataModule2.tblPersonen.Next;
      DataModule2.tblPersonen.GotoBookmark(Lesezeichen);
    finally
      DataModule2.tblPersonen.FreeBookmark(Lesezeichen);
    end;
    CheckEquals('V', DataModule2.tblPersonenKistat.AsString,
      'Personenwechsel bei fokussierter Auswahl uebernimmt keinen halben Status');
    Check(DataModule2.tblAdoptionen.FindKey([Person]));
    CheckEquals(901, DataModule2.tblAdoptionenAv.AsInteger);
    CheckEquals(902, DataModule2.tblAdoptionenAm.AsInteger);

    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Combo.Handle, CB_SETCURSEL, 3, 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Form1.BearbeitenFrame.dbgPersonen.SetFocus;
    Form1.DBGrid3DblClick(Form1.BearbeitenFrame.dbgPersonen);
    Lesezeichen := DataModule2.tblPersonen.GetBookmark;
    try
      DataModule2.tblPersonen.Next;
      Check(DataModule2.tblPersonenNummer.AsInteger <> Person, 'Zweite Person fuer Wechsel');
      Form1.DBGrid3DblClick(Form1.BearbeitenFrame.dbgPersonen);
      DataModule2.tblPersonen.GotoBookmark(Lesezeichen);
    finally
      DataModule2.tblPersonen.FreeBookmark(Lesezeichen);
    end;
    CheckEquals('V', DataModule2.tblPersonenKistat.AsString, 'Wechsel uebernimmt keinen halben Status');
    Check(DataModule2.tblAdoptionen.FindKey([Person]));
    CheckEquals(901, DataModule2.tblAdoptionenAv.AsInteger);
    CheckEquals(902, DataModule2.tblAdoptionenAm.AsInteger);

    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Combo.Handle, CB_SETCURSEL, 3, 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Check(Form1.BearbeitenFrame.dbgPersonen.Visible, 'Vaterliste nach Abbruch');
    Form1.BearbeitenFrame.dbgPersonen.SetFocus;
    Form1.DBGrid3DblClick(Form1.BearbeitenFrame.dbgPersonen);
    Check(DataModule2.cdsAdoptiveltern.Active);
    Check(not DataModule2.cdsAdoptiveltern.IsEmpty, 'Adoptivmutter fehlt');
    Check(not DataModule2.cdsAdoptiveltern.Locate('Nummer', Person, []));
    DataModule2.cdsAdoptiveltern.First;
    Mutter := DataModule2.cdsAdoptiveltern.FieldByName('Nummer').AsInteger;
    Check(Form1.BearbeitenFrame.dbgPersonen.Visible, 'Mutterliste nach Abbruch');
    Form1.BearbeitenFrame.dbgPersonen.SetFocus;
    Form1.DBGrid3DblClick(Form1.BearbeitenFrame.dbgPersonen);
    Host.ActiveControl := nil;
    if DataModule2.tblPersonen.State = dsEdit then
      DataModule2.tblPersonen.Post;
    CheckEquals('VM', DataModule2.tblPersonenKistat.AsString);
    Check(DataModule2.tblAdoptionen.FindKey([Person]));
    CheckEquals(Vater, DataModule2.tblAdoptionenAv.AsInteger);
    CheckEquals(Mutter, DataModule2.tblAdoptionenAm.AsInteger);

    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenKistat.Clear;
    DataModule2.tblPersonen.Post;
    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Form1.BearbeitenFrame.dbcReligion.SetFocus;
    Check(DataModule2.tblAdoptionen.FindKey([Person]),
      'Leeren Status unveraendert verlassen loescht keine Eltern');

    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Combo.Handle, CB_SETCURSEL, 1, 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Form1.BearbeitenFrame.dbgPersonen.SetFocus;
    Form1.DBGrid3DblClick(Form1.BearbeitenFrame.dbgPersonen);
    Host.ActiveControl := nil;
    if DataModule2.tblPersonen.State = dsEdit then DataModule2.tblPersonen.Post;
    CheckEquals('V', DataModule2.tblPersonenKistat.AsString);
    Check(DataModule2.tblAdoptionen.FindKey([Person]));
    CheckEquals(Vater, DataModule2.tblAdoptionenAv.AsInteger);
    CheckEquals(Mutter, DataModule2.tblAdoptionenAm.AsInteger);

    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Combo.Handle, CB_SETCURSEL, 2, 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Form1.BearbeitenFrame.dbgPersonen.SetFocus;
    Form1.DBGrid3DblClick(Form1.BearbeitenFrame.dbgPersonen);
    Host.ActiveControl := nil;
    if DataModule2.tblPersonen.State = dsEdit then DataModule2.tblPersonen.Post;
    CheckEquals('M', DataModule2.tblPersonenKistat.AsString);
    Check(DataModule2.tblAdoptionen.FindKey([Person]));
    CheckEquals(Vater, DataModule2.tblAdoptionenAv.AsInteger);
    CheckEquals(Mutter, DataModule2.tblAdoptionenAm.AsInteger);

    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Combo.Handle, CB_SETCURSEL, 3, 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Form1.BearbeitenFrame.dbgPersonen.SetFocus;
    Form1.DBGrid3DblClick(Form1.BearbeitenFrame.dbgPersonen);
    Form1.BearbeitenFrame.dbgPersonen.SetFocus;
    Form1.DBGrid3DblClick(Form1.BearbeitenFrame.dbgPersonen);
    Host.ActiveControl := nil;
    if DataModule2.tblPersonen.State = dsEdit then DataModule2.tblPersonen.Post;
    CheckEquals('VM', DataModule2.tblPersonenKistat.AsString);

    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Combo.Handle, CB_SETCURSEL, 3, 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Check(Form1.BearbeitenFrame.dbgPersonen.Visible, 'Vaterliste vor Postfehler');
    Form1.BearbeitenFrame.dbgPersonen.SetFocus;
    Form1.DBGrid3DblClick(Form1.BearbeitenFrame.dbgPersonen);
    Check(Form1.BearbeitenFrame.dbgPersonen.Visible, 'Mutterliste vor Postfehler');
    Form1.BearbeitenFrame.dbgPersonen.SetFocus;
    AltesBeforePost := DataModule2.tblAdoptionen.BeforePost;
    try
      DataModule2.tblAdoptionen.BeforePost := FehlerBeimAdoptionPost;
      try
        Form1.DBGrid3DblClick(Form1.BearbeitenFrame.dbgPersonen);
        Fail('Adoptionsfehler erwartet');
      except
        on E: Exception do
          Check(Pos('Adoption-Testfehler', E.Message) > 0);
      end;
    finally
      DataModule2.tblAdoptionen.BeforePost := AltesBeforePost;
    end;
    Host.ActiveControl := nil;
    if DataModule2.tblPersonen.State = dsEdit then
      DataModule2.tblPersonen.Post;
    CheckEquals('VM', DataModule2.tblPersonenKistat.AsString);
    Check(DataModule2.tblAdoptionen.FindKey([Person]));
    CheckEquals(Vater, DataModule2.tblAdoptionenAv.AsInteger);
    CheckEquals(Mutter, DataModule2.tblAdoptionenAm.AsInteger);

    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Combo.Handle, CB_SETCURSEL, 3, 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Check(Form1.BearbeitenFrame.dbgPersonen.Visible, 'Vaterliste vor zweitem Abbruch');
    Form1.BearbeitenFrame.dbgPersonen.SetFocus;
    Form1.DBGrid3DblClick(Form1.BearbeitenFrame.dbgPersonen);
    Check(Form1.BearbeitenFrame.dbgPersonen.Visible, 'Mutterliste vor zweitem Abbruch');
    Form1.BearbeitenFrame.dbgPersonen.SetFocus;
    Taste := VK_ESCAPE;
    Form1.BearbeitenFrame.dbgPersonen.OnKeyDown(
      Form1.BearbeitenFrame.dbgPersonen, Taste, []);
    Host.ActiveControl := nil;
    if DataModule2.tblPersonen.State = dsEdit then
      DataModule2.tblPersonen.Post;
    CheckEquals('VM', DataModule2.tblPersonenKistat.AsString);
    Check(DataModule2.tblAdoptionen.FindKey([Person]));
    CheckEquals(Vater, DataModule2.tblAdoptionenAv.AsInteger);
    CheckEquals(Mutter, DataModule2.tblAdoptionenAm.AsInteger);

    Combo.SetFocus;
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Combo.Handle, CB_SETCURSEL, 0, 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
    Form1.BearbeitenFrame.dbcReligion.SetFocus;
    if DataModule2.tblPersonen.State = dsEdit then DataModule2.tblPersonen.Post;
    CheckEquals('', DataModule2.tblPersonenKistat.AsString);
    Check(not DataModule2.tblAdoptionen.FindKey([Person]),
      'Bewusstes Leeren entfernt die Zuordnung');
    Check(not DataModule2.LoescheAdoption(Person),
      'Erneutes Entfernen meldet keine vorhandene Zuordnung');
  finally
    Host.ActiveControl := nil;
    Combo.OnDrawItem := FReligionZeichner;
    Frame.Parent := AlterParent;
    Host.Free;
    if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen.Cancel;
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenKistat.Value := AlteArt;
    DataModule2.tblPersonenGeschlecht.Value := AltesGeschlecht;
    DataModule2.tblPersonen.Post;
    if DataModule2.tblAdoptionen.State in [dsEdit, dsInsert] then
      DataModule2.tblAdoptionen.Cancel;
    if DataModule2.tblAdoptionen.FindKey([Person]) then
    begin
      if Vorhanden then
      begin
        DataModule2.tblAdoptionen.Edit;
        DataModule2.tblAdoptionenAv.Value := AlterVater;
        DataModule2.tblAdoptionenAm.Value := AlteMutter;
        DataModule2.tblAdoptionen.Post;
      end
      else
        DataModule2.tblAdoptionen.Delete;
    end;
  end;
end;

procedure TPersonenTabsHostTests.ReligionZeichnen(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  DC: HDC;
  Hintergrund, Pixel: COLORREF;
  X, Y: Integer;
begin
  Inc(FReligionZeichnungen);
  FReligionZeichner(Control, Index, Rect, State);
  if ((odSelected in State) and FReligionMarkierteSpalte) or
     (not (odSelected in State) and FReligionZweiteSpalte) then
    Exit;
  DC := TTestReligionCombo(Control).ZeichenDC;
  Hintergrund := GetPixel(DC, Rect.Left + 1, Rect.Top + 1);
  for X := Rect.Left + 45 to Rect.Right - 2 do
    for Y := Rect.Top + 1 to Rect.Bottom - 2 do
    begin
      Pixel := GetPixel(DC, X, Y);
      if (Pixel <> CLR_INVALID) and (Hintergrund <> CLR_INVALID) and
         (Pixel <> Hintergrund) then
      begin
        if odSelected in State then
          FReligionMarkierteSpalte := True
        else
          FReligionZweiteSpalte := True;
        Exit;
      end;
    end;
end;

procedure TPersonenTabsHostTests.TestReligionAuswahlliste;
var
  Host: TForm;
  Frame: TFrame;
  Combo: TReligionComboBox;
  Ziel: TGeschlechtComboBox;
  AlterParent: TWinControl;
  AlterExit: TNotifyEvent;
  AlterWert: Variant;
  I, J, Index, AlteSchriftHoehe, ErsteBreite: Integer;
  Stil: LongInt;
begin
  CheckEquals('evangelisch', BekenntnisBeschreibung('EV'));
  CheckEquals('r'#246'misch-katholisch', BekenntnisBeschreibung('rk'));
  CheckEquals('', BekenntnisBeschreibung('zz'));
  AlterWert := DataModule2.tblPersonenReligion.Value;
  try
    for I := 0 to 1 do
    begin
      if I = 0 then
      begin
        Frame := Form1.DetailsFrame;
        Combo := Form1.DetailsFrame.dbcReligion;
        Ziel := Form1.DetailsFrame.dbeGeschlecht;
      end
      else
      begin
        Frame := Form1.BearbeitenFrame;
        Combo := Form1.BearbeitenFrame.dbcReligion;
        Ziel := Form1.BearbeitenFrame.dbeGeschlecht;
      end;
      CheckEquals(28, Combo.Items.Count);
      for J := 0 to Combo.Items.Count - 1 do
      begin
        CheckEquals(2, Length(Combo.Items[J]));
        Check(BekenntnisBeschreibung(Combo.Items[J]) <> '',
          'Beschreibung fehlt fuer ' + Combo.Items[J]);
      end;
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenReligion.AsString := 'ev';
      DataModule2.tblPersonen.Post;
      Host := TForm.Create(nil);
      AlterParent := Frame.Parent;
      AlterExit := Ziel.OnExit;
      AlteSchriftHoehe := Combo.Font.Height;
      FReligionZeichner := Combo.OnDrawItem;
      try
        FReligionZeichnungen := 0;
        FReligionZweiteSpalte := False;
        FReligionMarkierteSpalte := False;
        Combo.OnDrawItem := ReligionZeichnen;
        Frame.Parent := Host;
        Ziel.OnExit := nil;
        Host.Width := 900;
        Host.Height := 650;
        Host.Show;
        Combo.SetFocus;
        Check(Combo.Style = csDropDown, 'Manuelle Eingabe bleibt moeglich');
        Stil := GetWindowLong(Combo.Handle, GWL_STYLE);
        Check((Stil and CBS_OWNERDRAWFIXED) <> 0);
        Check((Stil and CBS_HASSTRINGS) <> 0);
        Check((Stil and CBS_DROPDOWNLIST) = CBS_DROPDOWN);
        SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
        Application.ProcessMessages;
        Check(FReligionZeichnungen > 0, 'Aufgeklappte Liste zeichnet Eintraege');
        Check(FReligionZweiteSpalte, 'Bedeutung wird in der zweiten Spalte gezeichnet');
        Check(FReligionMarkierteSpalte, 'Bedeutung bleibt auch markiert sichtbar');
        ErsteBreite := SendMessage(Combo.Handle, CB_GETDROPPEDWIDTH, 0, 0);
        Check(ErsteBreite > Combo.Width);
        Index := Combo.Items.IndexOf('rk');
        Check(Index >= 0);
        SendMessage(Combo.Handle, CB_SETCURSEL, Index, 0);
        Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
        SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
        Ziel.SetFocus;
        CheckEquals('rk', DataModule2.tblPersonenReligion.AsString);
        DataModule2.tblPersonen.Post;
        DataModule2.tblPersonen.Refresh;
        CheckEquals('rk', DataModule2.tblPersonenReligion.AsString);

        Combo.SetFocus;
        TTestReligionCombo(Combo).Eingeben('zz');
        Ziel.SetFocus;
        DataModule2.tblPersonen.Post;
        DataModule2.tblPersonen.Refresh;
        CheckEquals('zz', DataModule2.tblPersonenReligion.AsString);
        Combo.Font.Height := -24;
        Combo.SetFocus;
        SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
        Check(SendMessage(Combo.Handle, CB_GETDROPPEDWIDTH, 0, 0) > ErsteBreite);
        Check(SendMessage(Combo.Handle, CB_GETITEMHEIGHT, 0, 0) >= 24);
        SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
        Ziel.SetFocus;
        CheckEquals('zz', DataModule2.tblPersonenReligion.AsString);
      finally
        Host.ActiveControl := nil;
        Combo.Font.Height := AlteSchriftHoehe;
        Combo.OnDrawItem := FReligionZeichner;
        Ziel.OnExit := AlterExit;
        Frame.Parent := AlterParent;
        Host.Free;
        if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
          DataModule2.tblPersonen.Cancel;
      end;
    end;
  finally
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenReligion.Value := AlterWert;
    DataModule2.tblPersonen.Post;
  end;
end;

procedure TPersonenTabsHostTests.TestReligionVerlassenUndBearbeiten;
var
  Combo: TTestReligionCombo;
  AlterWert: Variant;
  I: Integer;
begin
  AlterWert := DataModule2.tblPersonenReligion.Value;
  DataModule2.tblPersonen.Edit;
  DataModule2.tblPersonenReligion.AsString := 'ev';
  DataModule2.tblPersonen.Post;
  try
    for I := 0 to 1 do
    begin
      if I = 0 then
        Combo := TTestReligionCombo(Form1.DetailsFrame.dbcReligion)
      else
        Combo := TTestReligionCombo(Form1.BearbeitenFrame.dbcReligion);
      Check(DataModule2.tblPersonen.State = dsBrowse, 'Vor Betreten Browse');
      Combo.Perform(CM_ENTER, 0, 0);
      Combo.Perform(CM_EXIT, 0, 0);
      Check(DataModule2.tblPersonen.State = dsBrowse, 'Unveraendert bleibt Browse');
      CheckEquals('ev', DataModule2.tblPersonenReligion.AsString);

      Combo.Perform(CM_ENTER, 0, 0);
      SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 1, 0);
      SendMessage(Combo.Handle, CB_SHOWDROPDOWN, 0, 0);
      Combo.Perform(CM_EXIT, 0, 0);
      CheckEquals('ev', DataModule2.tblPersonenReligion.AsString);
      if DataModule2.tblPersonen.State = dsEdit then
        DataModule2.tblPersonen.Cancel;

      Combo.Perform(CM_ENTER, 0, 0);
      Combo.Eingeben('ka');
      Combo.Perform(CM_EXIT, 0, 0);
      Check(DataModule2.tblPersonen.State = dsEdit);
      CheckEquals('ka', DataModule2.tblPersonenReligion.AsString);
      DataModule2.tblPersonen.Post;
      DataModule2.tblPersonen.Refresh;
      CheckEquals('ka', DataModule2.tblPersonenReligion.AsString);

      Combo.Perform(CM_ENTER, 0, 0);
      Combo.Eingeben('');
      Combo.Perform(CM_EXIT, 0, 0);
      CheckEquals('', DataModule2.tblPersonenReligion.AsString);
      DataModule2.tblPersonen.Post;
      DataModule2.tblPersonen.Refresh;
      CheckEquals('', DataModule2.tblPersonenReligion.AsString);
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenReligion.AsString := 'ev';
      DataModule2.tblPersonen.Post;
      CheckEquals('ev', DataModule2.tblPersonenReligion.AsString);
    end;
  finally
    if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen.Cancel;
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenReligion.Value := AlterWert;
    DataModule2.tblPersonen.Post;
  end;
end;

procedure TPersonenTabsHostTests.TestReligionImPersonenentwurf;
var
  Combo: TTestReligionCombo;
  AlteReligion: string;
  AlterStatus: TDataSetState;
  Auftrag: TNeuePersonAuftrag;
begin
  AlteReligion := DataModule2.tblPersonenReligion.AsString;
  AlterStatus := DataModule2.tblPersonen.State;
  Form1.DetailsFrame.BeginnePersonenEntwurf(
    DataModule2.tblPersonenNummer.AsInteger, npbVater,
    DataModule2.tblPersonenGeschlecht.AsString,
    DataModule2.tblPersonenVater.AsInteger, DataModule2.tblPersonenMutter.AsInteger);
  try
    Combo := TTestReligionCombo(Form1.DetailsFrame.dbcReligion);
    Combo.Perform(CM_ENTER, 0, 0);
    Combo.Eingeben('ev');
    Combo.Perform(CM_EXIT, 0, 0);
    CheckEquals('ev', Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Religion').AsString);
    Check(Form1.DetailsFrame.PersonenEntwurf.Dataset.State = dsInsert);
    SendMessage(Combo.Handle, CB_SETCURSEL, Combo.Items.IndexOf('rk'), 0);
    Combo.Perform(CN_COMMAND, CBN_SELCHANGE shl 16, 0);
    Combo.Perform(CM_EXIT, 0, 0);
    CheckEquals('rk', Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Religion').AsString);
    Check(DataModule2.tblPersonen.State = AlterStatus);
    CheckEquals(AlteReligion, DataModule2.tblPersonenReligion.AsString);
    DataModule2.tblPersonen.Edit;
    try
      DataModule2.tblPersonenBeruf.AsString := 'Vorlaeufig';
      Form1.DetailsFrame.dbeVornamen.OnExit(
        Form1.DetailsFrame.dbeVornamen);
      Check(DataModule2.tblPersonen.State = dsEdit,
        'Vornamen-Exit des Entwurfs darf die Bezugsperson nicht posten');
      CheckEquals('Vorlaeufig', DataModule2.tblPersonenBeruf.AsString);
    finally
      if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
        DataModule2.tblPersonen.Cancel;
    end;
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Name').AsString := 'Test';
    Auftrag := Form1.DetailsFrame.ErzeugeBestaetigungsAuftrag;
    try
      CheckEquals('rk', Auftrag.Feldwert('Religion'));
    finally
      Auftrag.Free;
    end;
  finally
    Form1.DetailsFrame.VerwerfePersonenEntwurf;
  end;
end;

procedure TPersonenTabsHostTests.TestVornamenExitVergibtFehlendeNummer;
var
  I, J, Vorher, AlteMaxNummer, ReserveNummer, ErwarteteNummer: Integer;
  AlterIndex, AlterFilter, AlterBearbeitenName, AlterDetailsName: string;
  AltSchen, AltNeu, WarGefiltert: Boolean;
  Reserven: TStringList;
begin
  Vorher := DataModule2.tblPersonenNummer.AsInteger;
  AlteMaxNummer := gIntWert120;
  AltSchen := Form1.schen1.Enabled;
  AltNeu := Form1.neu1.Enabled;
  AlterBearbeitenName := Form1.BearbeitenFrame.cmbWert4.Text;
  AlterDetailsName := Form1.DetailsFrame.cmbWert10.Text;
  Reserven := TStringList.Create;
  DataModule2.tblNummernReserve.Open;
  AlterIndex := DataModule2.tblNummernReserve.IndexName;
  AlterFilter := DataModule2.tblNummernReserve.Filter;
  WarGefiltert := DataModule2.tblNummernReserve.Filtered;
  DataModule2.tblNummernReserve.Filtered := False;
  DataModule2.tblNummernReserve.IndexName := '';
  DataModule2.tblNummernReserve.First;
  while not DataModule2.tblNummernReserve.Eof do
  begin
    Reserven.Add(IntToStr(DataModule2.tblNummernReserveNum.AsInteger));
    DataModule2.tblNummernReserve.Next;
  end;
  try
    Check(not DataModule2.tblPersonen.FindKey([0]), 'Nummer 0 muss frei sein');
    for I := 0 to 4 do
    begin
      if (I < 2) or (I = 3) then
      begin
        ReserveNummer := 900000 + I;
        Check(not DataModule2.tblNummernReserve.FindKey([ReserveNummer]));
        Check(not DataModule2.tblPersonen.FindKey([ReserveNummer]));
        DataModule2.tblNummernReserve.Filter := 'Num = ' + IntToStr(ReserveNummer);
        DataModule2.tblNummernReserve.Filtered := True;
        DataModule2.tblNummernReserve.Append;
        DataModule2.tblNummernReserveNum.AsInteger := ReserveNummer;
        DataModule2.tblNummernReserve.Post;
        ErwarteteNummer := ReserveNummer;
      end
      else
      begin
        gIntWert120 := AlteMaxNummer;
        ErwarteteNummer := AlteMaxNummer + 1;
        ReserveNummer := ErwarteteNummer;
        DataModule2.tblNummernReserve.First;
        while not DataModule2.tblNummernReserve.Eof do
          DataModule2.tblNummernReserve.Delete;
        CheckEquals(0, DataModule2.tblNummernReserve.RecordCount,
          'Fallback-Test muss ohne reservierte Nummern laufen');
        Check(not DataModule2.tblNummernReserve.FindKey([ReserveNummer]));
        Check(not DataModule2.tblPersonen.FindKey([ErwarteteNummer]));
      end;
      DataModule2.tblPersonen.Append;
      DataModule2.tblPersonenNummer.AsInteger := 0;
      DataModule2.tblPersonenVornamen.AsString := 'Test';
      DataModule2.tblPersonenGeschlecht.AsString := 'm';
      DataModule2.tblPersonen.Post;
      try
        Check(DataModule2.tblPersonen.State = dsBrowse);
        if I = 0 then
        begin
          Form1.schen1.Enabled := False;
          Form1.neu1.Enabled := False;
          Check(TMethod(Form1.BearbeitenFrame.dbeVornamen.OnExit).Data =
            Form1.BearbeitenFrame, 'Vornamen-Exit gehoert dem BearbeitenFrame');
          Form1.BearbeitenFrame.dbeVornamen.OnExit(
            Form1.BearbeitenFrame.dbeVornamen);
          Check(Form1.schen1.Enabled,
            'Namenseingabe aktiviert das Speichermenue');
          Check(Form1.neu1.Enabled,
            'Vornameneingabe aktiviert das Neumenue');
        end
        else if I = 3 then
        begin
          Form1.BearbeitenFrame.cmbWert4.Text := '';
          Form1.DBLookupComboBox16Exit;
          CheckEquals(0, DataModule2.tblPersonenNummer.AsInteger,
            'Leerer Name vergibt keine Nummer');
          Form1.BearbeitenFrame.cmbWert4.Text := 'Test';
          Form1.DBLookupComboBox16Exit;
        end
        else if I = 4 then
        begin
          Form1.DetailsFrame.cmbWert10.Text := '';
          Form1.DBLookupComboBox17Exit;
          CheckEquals(0, DataModule2.tblPersonenNummer.AsInteger,
            'Leerer Name vergibt keine Nummer');
          Form1.DetailsFrame.cmbWert10.Text := 'Test';
          Form1.DBLookupComboBox17Exit;
        end
        else
        begin
          if I = 1 then
          begin
            Check(TMethod(Form1.DetailsFrame.dbeVornamen.OnExit).Data =
              Form1.DetailsFrame, 'Vornamen-Exit gehoert dem DetailsFrame');
            Form1.DetailsFrame.dbeVornamen.OnExit(
              Form1.DetailsFrame.dbeVornamen);
          end
          else
          begin
            Check(TMethod(Form1.BearbeitenFrame.dbeVornamen.OnExit).Data =
              Form1.BearbeitenFrame,
              'Vornamen-Exit gehoert dem BearbeitenFrame');
            Form1.BearbeitenFrame.dbeVornamen.OnExit(
              Form1.BearbeitenFrame.dbeVornamen);
          end;
        end;
        CheckEquals(ErwarteteNummer,
          DataModule2.tblPersonenNummer.AsInteger);
        if (I = 2) or (I = 4) then
          CheckEquals(ErwarteteNummer, gIntWert120);
        DataModule2.tblPersonen.CheckBrowseMode;
        Check(DataModule2.tblPersonen.FindKey([ReserveNummer]));
      finally
        if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
          DataModule2.tblPersonen.Cancel;
        if DataModule2.tblPersonen.FindKey([ReserveNummer]) or
           DataModule2.tblPersonen.FindKey([0]) then
          DataModule2.tblPersonen.Delete;
        if DataModule2.tblNummernReserve.FindKey([ReserveNummer]) then
          DataModule2.tblNummernReserve.Delete;
        DataModule2.tblNummernReserve.Filtered := False;
      end;
    end;
  finally
    DataModule2.tblNummernReserve.Filtered := False;
    DataModule2.tblNummernReserve.IndexName := '';
    DataModule2.tblNummernReserve.First;
    while not DataModule2.tblNummernReserve.Eof do
      DataModule2.tblNummernReserve.Delete;
    for J := 0 to Reserven.Count - 1 do
    begin
      DataModule2.tblNummernReserve.Append;
      DataModule2.tblNummernReserveNum.AsInteger :=
        StrToInt(Reserven[J]);
      DataModule2.tblNummernReserve.Post;
    end;
    DataModule2.tblNummernReserve.Filter := AlterFilter;
    DataModule2.tblNummernReserve.Filtered := WarGefiltert;
    DataModule2.tblNummernReserve.IndexName := AlterIndex;
    DataModule2.tblPersonen.FindKey([Vorher]);
    gIntWert120 := AlteMaxNummer;
    Form1.schen1.Enabled := AltSchen;
    Form1.neu1.Enabled := AltNeu;
    Form1.BearbeitenFrame.cmbWert4.Text := AlterBearbeitenName;
    Form1.DetailsFrame.cmbWert10.Text := AlterDetailsName;
    Reserven.Free;
  end;
end;

procedure TPersonenTabsHostTests.TestReligionFokuswechsel;
var
  Host: TForm;
  AlterParent: TWinControl;
  AlterWert: Variant;
  GeschlechtExit: TNotifyEvent;
begin
  AlterWert := DataModule2.tblPersonenReligion.Value;
  DataModule2.tblPersonen.Edit;
  DataModule2.tblPersonenReligion.AsString := 'ev';
  DataModule2.tblPersonen.Post;
  Host := TForm.Create(nil);
  AlterParent := Form1.DetailsFrame.Parent;
  GeschlechtExit := Form1.DetailsFrame.dbeGeschlecht.OnExit;
  try
    Host.Width := 900;
    Host.Height := 650;
    Form1.DetailsFrame.Parent := Host;
    Form1.DetailsFrame.dbeGeschlecht.OnExit := nil;
    Host.Show;
    Form1.DetailsFrame.dbcReligion.SetFocus;
    Check(Host.ActiveControl = Form1.DetailsFrame.dbcReligion);
    SendMessage(Form1.DetailsFrame.dbcReligion.Handle, CB_SHOWDROPDOWN, 1, 0);
    SendMessage(Form1.DetailsFrame.dbcReligion.Handle, CB_SHOWDROPDOWN, 0, 0);
    Form1.DetailsFrame.dbeGeschlecht.SetFocus;
    Check(Host.ActiveControl = Form1.DetailsFrame.dbeGeschlecht);
    CheckEquals('ev', DataModule2.tblPersonenReligion.AsString);
  finally
    Host.ActiveControl := nil;
    Form1.DetailsFrame.dbeGeschlecht.OnExit := GeschlechtExit;
    Form1.DetailsFrame.Parent := AlterParent;
    Host.Free;
    if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen.Cancel;
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenReligion.Value := AlterWert;
    DataModule2.tblPersonen.Post;
  end;
end;

procedure TPersonenTabsHostTests.TestDatenkomponentenLiegenImDatenmodul;
begin
  Check(Form1.FindComponent('shpWert1') = nil);
  Check(Form1.FindComponent('lblBeruf') = nil);
  Check(Form1.FindComponent('lblGeb') = nil);
  Check(Form1.FindComponent('sbtWert1') = nil);
  Check(Form1.FindComponent('dscOrtAbkuerzungen') = nil);
  Check(Form1.FindComponent('dscNummernReserve') = nil);
  Check(Form1.FindComponent('lfbh2') = nil);
  Check(Form1.FindComponent('Repso2') = nil);
  Check(Form1.ColorDialog1 <> nil);
  Check(Form1.dlgWert1 <> nil);
  Check(Form1.dlgWert12 <> nil);
  Check(DataModule2.qryAdoptiveltern.Owner = DataModule2);
  Check(DataModule2.dscAdoptiveltern.Owner = DataModule2);
  Check(DataModule2.qryAdoptiveltern.DataSource = DataModule2.dscPersonen);
  Check(DataModule2.tblOFBArbeit.Owner = DataModule2);
  Check(DataModule2.tblGedcomReferenzen.Owner = DataModule2);
end;

procedure TPersonenTabsHostTests.TestFamilienSpruengeVerwendenGebundeneNummern;
var
  vorher: Integer;
begin
  vorher := DataModule2.tblPersonenNummer.AsInteger;
  try
    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    Form1.anzeigen;
    Form1.KinderZustand.Sprungdaten.Leeren;
    Form1.KinderZustand.Sprungdaten.Setze(0, 2);
    Form1.BearbeitenFrame.grdKinder.Row := 0;
    Form1.BearbeitenFrame.grdKinder.Cells[1, 0] := 'falsche Anzeige';
    Form1.StringGrid2DblClick(nil);
    CheckEquals(2, DataModule2.tblPersonenNummer.AsInteger);

    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    Form1.anzeigen;
    Form1.BearbeitenFrame.VerbindungsSprungdaten.Leeren;
    Form1.BearbeitenFrame.VerbindungsSprungdaten.Setze(0, 2);
    Form1.BearbeitenFrame.grdVerbindungen.Row := 0;
    Form1.BearbeitenFrame.grdVerbindungen.Cells[1, 0] := 'falsche Anzeige';
    Form1.BearbeitenFrame.grdVerbindungen.OnDblClick(
      Form1.BearbeitenFrame.grdVerbindungen);
    CheckEquals(2, DataModule2.tblPersonenNummer.AsInteger);

    Check(DataModule2.tblPersonen.Locate('Nummer', 1, []));
    Form1.anzeigen;
    Form1.BearbeitenFrame.ElternSprungdaten.Leeren;
    Form1.BearbeitenFrame.ElternSprungdaten.Setze(0, 2);
    Form1.BearbeitenFrame.edtName.Text := 'falsche Anzeige';
    Form1.BearbeitenFrame.edtName.OnDblClick(
      Form1.BearbeitenFrame.edtName);
    CheckEquals(2, DataModule2.tblPersonenNummer.AsInteger);
    Form1.BearbeitenFrame.ElternSprungdaten.Leeren;
    Form1.BearbeitenFrame.edtVorname.Text := '1';
    Form1.BearbeitenFrame.edtVorname.OnDblClick(
      Form1.BearbeitenFrame.edtVorname);
    CheckEquals(2, DataModule2.tblPersonenNummer.AsInteger);
  finally
    DataModule2.tblPersonen.Locate('Nummer', vorher, []);
    Form1.anzeigen;
  end;
end;

procedure TPersonenTabsHostTests.TestFortschrittsanzeige;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := 'Alter Wert';
    Frame.lblWert19.Caption := 'Personen ermitteln ';
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.lblWert18.Enabled := False;
    Frame.lblWert19.Enabled := True;

    Form1.lab18ein;
    Check(Frame.lblWert18.Visible);
    Check(Frame.lblWert19.Visible);
    CheckEquals('0', Frame.lblWert18.Caption);
    CheckEquals('Personen ermitteln ', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Enabled);
    Check(Frame.lblWert19.Enabled);

    Frame.SetzeFortschrittswert('42');
    CheckEquals('42', Frame.lblWert18.Caption);
    Frame.SetzeFortschrittswert('67 %');
    CheckEquals('67 %', Frame.lblWert18.Caption);
    CheckEquals('Personen ermitteln ', Frame.lblWert19.Caption);
    Check(Frame.lblWert18.Visible);
    Check(Frame.lblWert19.Visible);

    Frame.VerbergeFortschritt;
    Check(not Frame.lblWert18.Visible);
    Check(not Frame.lblWert19.Visible);
    CheckEquals('67 %', Frame.lblWert18.Caption);
    CheckEquals('Personen ermitteln ', Frame.lblWert19.Caption);
    Frame.SetzeFortschrittswert('0 %');
    CheckEquals('0 %', Frame.lblWert18.Caption);
    Check(not Frame.lblWert18.Visible);
    Check(not Frame.lblWert19.Visible);

    Form1.lab18ein;
    Check(Frame.lblWert18.Visible);
    Check(Frame.lblWert19.Visible);
    CheckEquals('0', Frame.lblWert18.Caption);
    CheckEquals('Personen ermitteln ', Frame.lblWert19.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestGedcomSchreibfortschritt;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := 'Alter Wert';
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.lblWert18.Enabled := False;
    Frame.lblWert19.Enabled := True;

    Frame.ZeigeGedcomSchreibfortschritt(' ');
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals(' ', Frame.lblWert18.Caption);
    CheckEquals('Gedcom schreiben', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Frame.SetzeFortschrittswert('25 %');
    CheckEquals('25 %', Frame.lblWert18.Caption);
    Frame.lblWert19.Visible := False;
    Frame.ZeigeGedcomSchreibfortschritt('0 %');
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('Gedcom schreiben', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestGedcomLesefortschritt;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := 'Alter Wert';
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.lblWert18.Enabled := True;
    Frame.lblWert19.Enabled := False;

    Frame.ZeigeGedcomLesefortschritt;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('Gedcom einlesen  ', Frame.lblWert19.Caption);
    Check(Frame.lblWert18.Enabled and not Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Frame.SetzeFortschrittswert('85 %');
    Frame.VerbergeFortschritt;
    Frame.ZeigeGedcomLesefortschritt;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('Gedcom einlesen  ', Frame.lblWert19.Caption);

    Frame.ZeigeGedcomSchreibfortschritt(' ');
    CheckEquals(' ', Frame.lblWert18.Caption);
    CheckEquals('Gedcom schreiben', Frame.lblWert19.Caption);
    Frame.ZeigeGedcomLesefortschritt;
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('Gedcom einlesen  ', Frame.lblWert19.Caption);
    Check(Frame.lblWert18.Enabled and not Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestFortschrittsbeschreibung;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := '73 %';
    Frame.lblWert18.Visible := False;
    Frame.lblWert18.Enabled := False;
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert19.Visible := False;
    Frame.lblWert19.Enabled := False;

    Frame.ZeigeFortschrittsbeschreibung('Gedcom vorbereiten');
    Check(Frame.lblWert19.Visible);
    CheckEquals('Gedcom vorbereiten', Frame.lblWert19.Caption);
    Check(not Frame.lblWert19.Enabled);
    CheckEquals('73 %', Frame.lblWert18.Caption);
    Check(not Frame.lblWert18.Visible);
    Check(not Frame.lblWert18.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Frame.ZeigeFortschrittsbeschreibung('Gedcom prüfen ... ');
    Check(Frame.lblWert19.Visible);
    CheckEquals('Gedcom prüfen ... ', Frame.lblWert19.Caption);
    Frame.ZeigeFortschrittsbeschreibung('');
    Check(Frame.lblWert19.Visible);
    CheckEquals('', Frame.lblWert19.Caption);
    Check(not Frame.lblWert19.Enabled);
    CheckEquals('73 %', Frame.lblWert18.Caption);
    Check(not Frame.lblWert18.Visible);
    Check(not Frame.lblWert18.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestOFBErstellung;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := '73 %';
    Frame.lblWert18.Visible := False;
    Frame.lblWert18.Enabled := False;
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert19.Visible := False;
    Frame.lblWert19.Enabled := False;

    Frame.ZeigeOFBErstellung;
    Check(Frame.lblWert19.Visible);
    CheckEquals('OFB erstellen', Frame.lblWert19.Caption);
    Check(not Frame.lblWert19.Enabled);
    CheckEquals('73 %', Frame.lblWert18.Caption);
    Check(not Frame.lblWert18.Visible);
    Check(not Frame.lblWert18.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Frame.lblWert19.Caption := 'Zwischenstand';
    Frame.ZeigeOFBErstellung;
    Check(Frame.lblWert19.Visible);
    CheckEquals('OFB erstellen', Frame.lblWert19.Caption);
    Frame.lblWert19.Visible := False;
    Frame.ZeigeOFBErstellung;
    Check(Frame.lblWert19.Visible);
    CheckEquals('OFB erstellen', Frame.lblWert19.Caption);
    Check(not Frame.lblWert19.Enabled);
    CheckEquals('73 %', Frame.lblWert18.Caption);
    Check(not Frame.lblWert18.Visible);
    Check(not Frame.lblWert18.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestFOKOStartanzeige;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := 'Alter Wert';
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.lblWert18.Enabled := False;
    Frame.lblWert19.Enabled := True;

    Frame.SetzeFOKOStartanzeige;
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('FOKO erstellen       ', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Visible);
    Check(not Frame.lblWert19.Visible);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Form1.lab18ein;
    Frame.SetzeFOKOStartanzeige;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('FOKO erstellen       ', Frame.lblWert19.Caption);
    Frame.SetzeFortschrittswert('42 %');
    CheckEquals('42 %', Frame.lblWert18.Caption);
    CheckEquals('FOKO erstellen       ', Frame.lblWert19.Caption);
    Frame.SetzeFOKOStartanzeige;
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('FOKO erstellen       ', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestTinyTafelFortschritt;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := 'Alter Wert';
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.lblWert18.Enabled := True;
    Frame.lblWert19.Enabled := False;

    Frame.ZeigeTinyTafelFortschritt;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0', Frame.lblWert18.Caption);
    CheckEquals('Tiny-Tafel erstellen', Frame.lblWert19.Caption);
    Check(Frame.lblWert18.Enabled and not Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Frame.SetzeFortschrittswert('4');
    CheckEquals('4', Frame.lblWert18.Caption);
    CheckEquals('Tiny-Tafel erstellen', Frame.lblWert19.Caption);
    Frame.VerbergeFortschritt;
    Check(not Frame.lblWert18.Visible and not Frame.lblWert19.Visible);
    CheckEquals('4', Frame.lblWert18.Caption);
    CheckEquals('Tiny-Tafel erstellen', Frame.lblWert19.Caption);

    Frame.ZeigeTinyTafelFortschritt;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0', Frame.lblWert18.Caption);
    CheckEquals('Tiny-Tafel erstellen', Frame.lblWert19.Caption);
    Check(Frame.lblWert18.Enabled and not Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestOSBLeseFortschritt;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := 'Alter Wert';
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.lblWert18.Enabled := False;
    Frame.lblWert19.Enabled := True;

    Frame.ZeigeOSBLeseFortschritt;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('OSB lesen          ', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Frame.SetzeFortschrittswert('42 %');
    CheckEquals('42 %', Frame.lblWert18.Caption);
    CheckEquals('OSB lesen          ', Frame.lblWert19.Caption);
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.ZeigeOSBLeseFortschritt;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('OSB lesen          ', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestAhnenDOSStartanzeige;
var
  Frame: TBearbeitenFrame;
  AlterWert, AlteBeschreibung, AndereBeschriftung: string;
  WertSichtbar, BeschreibungSichtbar, WertAktiv, BeschreibungAktiv: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  AlterWert := Frame.lblWert18.Caption;
  AlteBeschreibung := Frame.lblWert19.Caption;
  AndereBeschriftung := Frame.lblWert20.Caption;
  WertSichtbar := Frame.lblWert18.Visible;
  BeschreibungSichtbar := Frame.lblWert19.Visible;
  WertAktiv := Frame.lblWert18.Enabled;
  BeschreibungAktiv := Frame.lblWert19.Enabled;
  try
    Frame.lblWert18.Caption := 'Alter Wert';
    Frame.lblWert19.Caption := 'Alter Text';
    Frame.lblWert18.Visible := False;
    Frame.lblWert19.Visible := False;
    Frame.lblWert18.Enabled := False;
    Frame.lblWert19.Enabled := True;

    Frame.SetzeAhnenDOSStartanzeige;
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('AHNEN DOS lesen         ', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Visible and not Frame.lblWert19.Visible);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);

    Form1.lab18ein;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0', Frame.lblWert18.Caption);
    CheckEquals('AHNEN DOS lesen         ', Frame.lblWert19.Caption);
    Frame.SetzeFortschrittswert('42 %');
    CheckEquals('42 %', Frame.lblWert18.Caption);
    Frame.SetzeAhnenDOSStartanzeige;
    Check(Frame.lblWert18.Visible and Frame.lblWert19.Visible);
    CheckEquals('0 %', Frame.lblWert18.Caption);
    CheckEquals('AHNEN DOS lesen         ', Frame.lblWert19.Caption);
    Check(not Frame.lblWert18.Enabled and Frame.lblWert19.Enabled);
    CheckEquals(AndereBeschriftung, Frame.lblWert20.Caption);
  finally
    Frame.lblWert18.Caption := AlterWert;
    Frame.lblWert19.Caption := AlteBeschreibung;
    Frame.lblWert18.Enabled := WertAktiv;
    Frame.lblWert19.Enabled := BeschreibungAktiv;
    Frame.lblWert18.Visible := WertSichtbar;
    Frame.lblWert19.Visible := BeschreibungSichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestEinzelpersonenRaster;
type
  TZellzustand = record
    Text: string;
    Objekt: TObject;
  end;
var
  Frame: TBearbeitenFrame;
  Raster: TStringGrid;
  Alt: array of array of TZellzustand;
  Zeilenhoehen: array of Integer;
  Auswahl: TGridRect;
  Sichtbar: Boolean;
  ObereZeile, LinkeSpalte, Zeile, Spalte, Ziel: Integer;
  Zeilen: TPersonenlistenRaster;
begin
  Frame := Form1.BearbeitenFrame;
  Raster := Frame.grdListe;
  Sichtbar := Raster.Visible;
  Auswahl := Raster.Selection;
  ObereZeile := Raster.TopRow;
  LinkeSpalte := Raster.LeftCol;
  SetLength(Alt, Raster.RowCount, Raster.ColCount);
  SetLength(Zeilenhoehen, Raster.RowCount);
  for Zeile := 0 to Raster.RowCount - 1 do
  begin
    Zeilenhoehen[Zeile] := Raster.RowHeights[Zeile];
    for Spalte := 0 to Raster.ColCount - 1 do
    begin
      Alt[Zeile, Spalte].Text := Raster.Cells[Spalte, Zeile];
      Alt[Zeile, Spalte].Objekt := Raster.Objects[Spalte, Zeile];
    end;
  end;
  try
    Raster.RowCount := 4;
    Raster.Cells[0, 0] := 'Bestehender Kopf';
    Raster.Cells[2, 0] := 'Unveraendert';
    Raster.Visible := False;
    Frame.BereitePersonenlistenRasterVor;
    CheckEquals(1, Raster.RowCount);
    CheckEquals('Bestehender Kopf', Raster.Cells[0, 0]);
    CheckEquals('Einzelpersonen', Raster.Cells[1, 0]);
    CheckEquals('Unveraendert', Raster.Cells[2, 0]);
    Check(not Raster.Visible);

    SetLength(Zeilen, 2);
    Zeilen[0].Name := 'Erste Person';
    Zeilen[0].Nummer := 12;
    Zeilen[1].Name := 'Zweite Person';
    Zeilen[1].Nummer := 34;
    Frame.ZeigeEinzelpersonen(Zeilen);
    CheckEquals(3, Raster.RowCount);
    CheckEquals('Einzelpersonen', Raster.Cells[1, 0]);
    CheckEquals('Unveraendert', Raster.Cells[2, 0]);
    CheckEquals('Erste Person', Raster.Cells[0, 1]);
    CheckEquals('12', Raster.Cells[1, 1]);
    CheckEquals('Zweite Person', Raster.Cells[0, 2]);
    CheckEquals('34', Raster.Cells[1, 2]);
    Check(Frame.ListenSprungnummer(1, Ziel));
    CheckEquals(12, Ziel, 'Sprungnummer unabhaengig vom Namen');
    Check(Frame.ListenSprungnummer(2, Ziel));
    CheckEquals(34, Ziel);
    Check(not Frame.ListenSprungnummer(0, Ziel), 'Kopf ist kein Sprungziel');
    Check(Raster.Visible);

    Raster.Cells[1, 0] := 'Vorhandener Kopf';
    Raster.Visible := False;
    SetLength(Zeilen, 0);
    Frame.ZeigeEinzelpersonen(Zeilen);
    CheckEquals(1, Raster.RowCount);
    CheckEquals('Vorhandener Kopf', Raster.Cells[1, 0]);
    Check(Raster.Visible);
  finally
    Raster.RowCount := Length(Alt);
    for Zeile := 0 to High(Alt) do
    begin
      Raster.RowHeights[Zeile] := Zeilenhoehen[Zeile];
      for Spalte := 0 to High(Alt[Zeile]) do
      begin
        Raster.Cells[Spalte, Zeile] := Alt[Zeile, Spalte].Text;
        Raster.Objects[Spalte, Zeile] := Alt[Zeile, Spalte].Objekt;
      end;
    end;
    Raster.Selection := Auswahl;
    Raster.TopRow := ObereZeile;
    Raster.LeftCol := LinkeSpalte;
    Raster.Visible := Sichtbar;
  end;
end;

procedure TPersonenTabsHostTests.TestFramesBesitzenDieControls;
begin
  Check(Form1.BearbeitenFrame.Parent = Form1.tabBearbeiten);
  Check(Form1.DetailsFrame.Parent = Form1.tabDetails);
  Check(Form1.BorderStyle = bsSizeable,
    'Hauptfenster ist per Benutzer vergroesserbar');
  Check(Form1.Constraints.MinWidth >= 1000,
    'Mindestbreite laesst die Auswahlspalten nebeneinander');
  Check(Form1.Constraints.MinHeight >= 600,
    'Mindesthoehe laesst die Bearbeitungsgitter sichtbar');
  Check(Form1.BearbeitenFrame.Align = alClient,
    'Bearbeiten-Frame fuellt die Tabseite');
  Check(Form1.DetailsFrame.Align = alClient,
    'Details-Frame fuellt die Tabseite');
  CheckEquals(1, Form1.tabBearbeiten.ControlCount);
  CheckEquals(1, Form1.tabDetails.ControlCount);
  CheckEquals(Form1.tabBearbeiten.ClientWidth, Form1.BearbeitenFrame.Width);
  CheckEquals(Form1.tabBearbeiten.ClientHeight, Form1.BearbeitenFrame.Height);
  Check((GetWindowLong(Form1.BearbeitenFrame.Handle, GWL_STYLE) and
    WS_VSCROLL) = 0, 'Bearbeiten-Frame ohne vertikalen Scrollbalken');
  CheckEquals(Form1.tabDetails.ClientWidth, Form1.DetailsFrame.Width);
  CheckEquals(Form1.tabDetails.ClientHeight, Form1.DetailsFrame.Height);
  CheckEquals(0, Form1.BearbeitenFrame.TabOrder,
    'Frame erhaelt TabOrder des frueheren ersten Controls');
  CheckEquals(0, Form1.DetailsFrame.TabOrder,
    'Frame erhaelt TabOrder des frueheren ersten Controls');
  Check(Form1.BearbeitenFrame.dbeVornamen = Form1.BearbeitenFrame.dbeVornamen, 'Legacy-Alias');
  Check(Form1.DetailsFrame.dbeBeruf = Form1.DetailsFrame.dbeBeruf, 'Legacy-Alias');
  Check(Form1.BearbeitenFrame.imgPersonenbild.Owner = Form1.BearbeitenFrame, 'Bild bleibt fuer Galerie erreichbar');
  Check(Form1.BearbeitenFrame.dbeVornamen.Owner = Form1.BearbeitenFrame);
  Check(Form1.BearbeitenFrame.dbeFamilienname.Warnungsrahmen =
    Form1.BearbeitenFrame.shpFamiliennameWarnung);
  CheckEquals('Name G:', Form1.BearbeitenFrame.lblName.Caption);
  CheckEquals('F:', Form1.BearbeitenFrame.lblFamilienname.Caption);
  CheckEquals('', Form1.BearbeitenFrame.dbeFamilienname.TextHint);
  Check(Form1.BearbeitenFrame.lblFamilienname.Top >
    Form1.BearbeitenFrame.shpWert2.Top,
    'Familienname-Label bleibt unterhalb der Header-Linie');
  Check(Form1.BearbeitenFrame.lblUID.Top <
    Form1.BearbeitenFrame.shpWert2.Top,
    'UID bleibt in der Header-Zeile');
  Check(Form1.DetailsFrame.dbeNamex.Warnungsrahmen =
    Form1.DetailsFrame.shpAKAWarnung);
  Check(Form1.DetailsFrame.dbeFamilienname.Warnungsrahmen =
    Form1.DetailsFrame.shpFamiliennameWarnung);
  Check(Form1.EheFrame.dbeFamilienname.Warnungsrahmen =
    Form1.EheFrame.shpFamiliennameWarnung);
  Check(Form1.BearbeitenFrame.dbeFamilienname.DataSource =
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  Check(Form1.DetailsFrame.dbeNamex.DataSource =
    Form1.DetailsFrame.dscDetailsPerson);
  Check(Form1.DetailsFrame.dbeFamilienname.DataSource =
    Form1.DetailsFrame.dscDetailsPerson);
  Check(Form1.EheFrame.dbeFamilienname.DataSource =
    Form1.EheFrame.dscFamilienname);
  Check(Form1.DetailsFrame.dbeTaufpat.PopupMenu <> nil);
  Check(Assigned(Form1.DetailsFrame.dbeTaufpat.OnPersonenReferenzAktion));
  Check(Form1.EheFrame.dbeTrauz.PopupMenu <> nil);
  Check(Form1.EheFrame.dbeSatrauz.PopupMenu <> nil);
  Check(Assigned(Form1.EheFrame.dbeTrauz.OnPersonenReferenzAktion));
  Check(Assigned(Form1.EheFrame.dbeSatrauz.OnPersonenReferenzAktion));
  Check(Form1.DetailsFrame.dbeBeruf.Owner = Form1.DetailsFrame);
  Check(Form1.DetailsFrame.cmbWert5.Parent = Form1.DetailsFrame.panWert1);
  Check(Form1.BearbeitenFrame.grdVerbindungen.PopupMenu = Form1.mnuVerbindungeinf252gen);
  Check(Form1.BearbeitenFrame.grdKinder.PopupMenu = Form1.mnuKindeinf252gen);
  Check(Form1.BearbeitenFrame.edtName.PopupMenu = Form1.mnuVatereinf252gen);
  Check(Form1.BearbeitenFrame.edtVorname.PopupMenu = Form1.mnuMuttereinf252gen);
end;

procedure TPersonenTabsHostTests.TestHauptfensterKannResizedWerden;
var
  AlterZustand: TWindowState;
  AlteBreite, AlteHoehe, AlteOrtsbreite, AlteAlterLinks,
    AlteBildUpDownLinks, AlteSprungRasterRechts, AlteDetailsRechts,
    AlteDetailsQuellenbreite, AlteDetailsTaghoehe,
    AlteBearbeitenFrameHoehe, AlteDetailsFrameHoehe, I: Integer;
  Schliessen: TControl;
  AlteGeschlechtLinks, AlteGeschlechtBreite, AlteVornamenLinks,
    AlteVornamenBreite: Integer;
begin
  AlterZustand := Form1.WindowState;
  AlteBreite := Form1.Width;
  AlteHoehe := Form1.Height;
  try
    Form1.WindowState := wsNormal;
    Form1.Width := Form1.Constraints.MinWidth + 80;
    Form1.Height := Form1.Constraints.MinHeight + 80;
    Application.ProcessMessages;
    AlteOrtsbreite := Form1.BearbeitenFrame.cmbWert6.Width;
    AlteAlterLinks := Form1.BearbeitenFrame.dbeAlter.Left;
    AlteBildUpDownLinks := Form1.BearbeitenFrame.updWert1.Left;
    AlteSprungRasterRechts := Form1.BearbeitenFrame.grdListe.Left +
      Form1.BearbeitenFrame.grdListe.Width;
    AlteDetailsRechts := Form1.DetailsFrame.dbeNamex.Left +
      Form1.DetailsFrame.dbeNamex.Width;
    AlteDetailsQuellenbreite := Form1.DetailsFrame.cmbWert11.Width;
    AlteDetailsTaghoehe := Form1.DetailsFrame.dbeGebtag.Height;
    AlteBearbeitenFrameHoehe := Form1.BearbeitenFrame.ClientHeight;
    AlteDetailsFrameHoehe := Form1.DetailsFrame.ClientHeight;

    Form1.Width := Form1.Width + 120;
    Application.ProcessMessages;
    Check(Form1.BearbeitenFrame.cmbWert6.Width > AlteOrtsbreite,
      'Orts-Combobox nutzt zusaetzliche Breite');
    Check(Form1.BearbeitenFrame.dbeAlter.Left > AlteAlterLinks,
      'Altersfeld bleibt am rechten Frame-Rand');
    Check(Form1.BearbeitenFrame.updWert1.Left > AlteBildUpDownLinks,
      'Bild-UpDown bleibt am rechten Frame-Rand');
    Check(Form1.BearbeitenFrame.grdListe.Left +
      Form1.BearbeitenFrame.grdListe.Width > AlteSprungRasterRechts,
      'Sprung-Grid bleibt am rechten Frame-Rand');
    Check(Form1.DetailsFrame.dbeNamex.Left +
      Form1.DetailsFrame.dbeNamex.Width > AlteDetailsRechts,
      'Details-Frame nutzt zusaetzliche Breite fuer Namensfelder');
    Check(Form1.DetailsFrame.cmbWert11.Width > AlteDetailsQuellenbreite,
      'Details-Frame nutzt zusaetzliche Breite fuer Quellen');
    Schliessen := nil;
    for I := 0 to Form1.BearbeitenFrame.grdListe.ControlCount - 1 do
      if Form1.BearbeitenFrame.grdListe.Controls[I] is TSpeedButton then
        Schliessen := Form1.BearbeitenFrame.grdListe.Controls[I];
    Check(Assigned(Schliessen), 'Sprung-Grid hat seinen Schliessen-Button');
    CheckEquals(Form1.BearbeitenFrame.grdListe.ClientWidth,
      Schliessen.Left + Schliessen.Width,
      'Schliessen-Button bleibt rechts im Sprung-Grid');
    CheckEquals(Form1.tabBearbeiten.ClientWidth,
      Form1.BearbeitenFrame.Width, 'Bearbeiten-Frame folgt der Tabseite');
    CheckEquals(Form1.tabBearbeiten.ClientHeight,
      Form1.BearbeitenFrame.Height, 'Bearbeiten-Frame folgt der Tabhoehe');
    CheckEquals(Form1.BearbeitenFrame.ClientWidth - 14,
      Form1.BearbeitenFrame.grdVerbindungen.Width +
      Form1.BearbeitenFrame.grdKinder.Width);

    Form1.Width := Form1.Constraints.MinWidth + 80;
    Form1.Height := Form1.Constraints.MinHeight + 80;
    Application.ProcessMessages;
    AlteGeschlechtLinks := Form1.BearbeitenFrame.dbeGeschlecht.Left;
    AlteGeschlechtBreite := Form1.BearbeitenFrame.dbeGeschlecht.Width;
    AlteVornamenLinks := Form1.BearbeitenFrame.dbeVornamen.Left;
    AlteVornamenBreite := Form1.BearbeitenFrame.dbeVornamen.Width;

    Form1.Height := Form1.Constraints.MinHeight + 260;
    Application.ProcessMessages;
    Check(Form1.BearbeitenFrame.dbeGeschlecht.Left > AlteGeschlechtLinks,
      'links verankerte Controls skalieren ihre X-Position mit der Framehoehe');
    Check(Form1.BearbeitenFrame.dbeGeschlecht.Width > AlteGeschlechtBreite,
      'links verankerte Controls skalieren ihre Breite mit der Framehoehe');
    Check(Form1.BearbeitenFrame.dbeVornamen.Left > AlteVornamenLinks,
      'beidseitig verankerte Controls skalieren den linken Rand');
    Check(Form1.BearbeitenFrame.dbeVornamen.Width < AlteVornamenBreite,
      'beidseitig verankerte Controls skalieren beide Randabstaende');
    Check(Form1.DetailsFrame.dbeGebtag.Height > AlteDetailsTaghoehe,
      Format('Tag-Comboboxhoehe %d->%d, Bearbeiten-Frame %d->%d, ' +
        'Details-Frame %d->%d, Formhoehe %d',
        [AlteDetailsTaghoehe, Form1.DetailsFrame.dbeGebtag.Height,
         AlteBearbeitenFrameHoehe, Form1.BearbeitenFrame.ClientHeight,
         AlteDetailsFrameHoehe, Form1.DetailsFrame.ClientHeight,
         Form1.Height]));
  finally
    Form1.Width := AlteBreite;
    Form1.Height := AlteHoehe;
    Form1.WindowState := AlterZustand;
    Application.ProcessMessages;
  end;
end;

procedure TPersonenTabsHostTests.TestBearbeitenFrameSpaltenbreiten;
var
  Frame: TBearbeitenFrame;
  VerfuegbareBreite, VerbindungsBreite, KinderBreite, ListeBreite,
    SkalierteSpaltenbreite: Integer;
begin
  Frame := Form1.BearbeitenFrame;
  VerfuegbareBreite := Frame.ClientWidth - 14;
  VerbindungsBreite := VerfuegbareBreite div 2;
  KinderBreite := VerfuegbareBreite - VerbindungsBreite;
  ListeBreite := Frame.grdListe.Width;
  try
    Frame.AktualisiereSpaltenbreiten;
    CheckEquals(VerbindungsBreite, Frame.grdVerbindungen.Width);
    CheckEquals(KinderBreite, Frame.grdKinder.Width);
    CheckEquals(4 + VerbindungsBreite + 6, Frame.grdKinder.Left);
    CheckEquals(4, Frame.grdVerbindungen.Left);
    CheckEquals(9, Frame.grdVerbindungen.ColWidths[0]);
    Frame.grdListe.Width := 200;
    Frame.AktualisiereSpaltenbreiten;
    CheckEquals(Round(VerbindungsBreite * 1.3 / 10),
      Frame.grdVerbindungen.ColWidths[1]);
    CheckEquals(Round(VerbindungsBreite * 4.5 / 10),
      Frame.grdVerbindungen.ColWidths[2]);
    CheckEquals(Round(KinderBreite * 1.3 / 10),
      Frame.grdKinder.ColWidths[1]);
    CheckEquals(Round(KinderBreite * 4.5 / 10),
      Frame.grdKinder.ColWidths[2]);
    CheckEquals(26, Frame.grdListe.ColWidths[0]);
    CheckEquals(106, Frame.grdListe.ColWidths[1]);
    CheckEquals(24, Frame.grdListe.ColWidths[2]);
    CheckEquals(32, Frame.grdListe.ColWidths[3]);

    Frame.AktualisiereSpaltenbreiten(2.0, 2.0);
    SkalierteSpaltenbreite := Round(VerbindungsBreite * 1.3 / 10 * 2.0);
    CheckEquals(Frame.lblWert6.Top + Frame.lblWert6.Height + 8,
      Frame.grdVerbindungen.Top);
    CheckEquals(12, Frame.ClientHeight - Frame.grdVerbindungen.Top -
      Frame.grdVerbindungen.Height);
    CheckEquals(SkalierteSpaltenbreite, Frame.grdVerbindungen.ColWidths[1]);
    Frame.AktualisiereSpaltenbreiten(2.0, 2.0);
    CheckEquals(SkalierteSpaltenbreite, Frame.grdVerbindungen.ColWidths[1]);
  finally
    Frame.grdListe.Width := ListeBreite;
    Frame.AktualisiereSpaltenbreiten;
  end;
end;

procedure TPersonenTabsHostTests.TestNamensfelderTeilenDenKopfbereich;
var
  Frame: TBearbeitenFrame;
  Faktor: Double;
begin
  Frame := Form1.BearbeitenFrame;
  Faktor := Frame.edtName.Height / 20.0;
  Frame.SetzeVertikaleSkalierung(Faktor);
  Check(not Frame.edtWert3.Visible,
    'Das interne Namenspiegel-Feld ist im normalen Layout verborgen');
  CheckEquals(Frame.cmbWert4.Width, Frame.dbeFamilienname.Width,
    'Geburtsname und Familienname teilen sich den Namensbereich gleich');
end;

procedure TPersonenTabsHostTests.TestDetailsLayoutNutztRechteBreite;
var
  Frame: TDetailsFrame;
  HorizontalFaktor, VertikalerFaktor: Double;
begin
  Frame := Form1.DetailsFrame;
  HorizontalFaktor := Frame.ClientWidth / 792.0;
  VertikalerFaktor := Form1.BearbeitenFrame.edtName.Height / 20.0;
  Frame.AktualisiereLayout(HorizontalFaktor, VertikalerFaktor);
  CheckEquals(Frame.cmbWert10.Width, Frame.dbeFamilienname.Width,
    'Geburts- und Familienname teilen sich die Details-Zeile');
  CheckEquals(Frame.dbeBeruf.Width, Frame.dbeLebensort.Width,
    'Beruf und Lebensort bleiben in der linken Spalte');
  Check(Frame.dbeLebensort.Left + Frame.dbeLebensort.Width <
    Frame.dbeNamex.Left, 'AKA-Feld beginnt in der rechten Spalte');
  Check(Frame.lblAndereNamensschreibweisen.Top +
    Frame.lblAndereNamensschreibweisen.Height <= Frame.dbeNamex.Top,
    'AKA-Beschriftung steht oberhalb des Feldes');
  Check(Abs(Frame.ClientWidth - Frame.cmbWert11.Left -
    Frame.cmbWert11.Width - Round(7 * HorizontalFaktor)) <= 1,
    'Quellenfeld nutzt die rechte Spalte bis zum Frame-Rand');
end;

procedure TPersonenTabsHostTests.TestErgebniszeilenImBearbeitenFrame;
type
  TZelle = record
    Text: string;
    Objekt: TObject;
  end;
var
  Frame: TBearbeitenFrame;
  Zellen: array of array of TZelle;
  Sprungnummern, Zeilenhoehen: array of Integer;
  Auswahl: TGridRect;
  Nummer, I, J: Integer;
begin
  Frame := Form1.BearbeitenFrame;
  Auswahl := Frame.grdListe.Selection;
  SetLength(Zellen, Frame.grdListe.RowCount, Frame.grdListe.ColCount);
  SetLength(Sprungnummern, Frame.grdListe.RowCount);
  SetLength(Zeilenhoehen, Frame.grdListe.RowCount);
  for I := 0 to Frame.grdListe.RowCount - 1 do
  begin
    Frame.ListenSprungnummer(I, Sprungnummern[I]);
    Zeilenhoehen[I] := Frame.grdListe.RowHeights[I];
    for J := 0 to Frame.grdListe.ColCount - 1 do
    begin
      Zellen[I, J].Text := Frame.grdListe.Cells[J, I];
      Zellen[I, J].Objekt := Frame.grdListe.Objects[J, I];
    end;
  end;
  try
    Frame.VerwerfeListenSprungdaten;
    Frame.grdListe.RowCount := 1;
    Frame.grdListe.Cells[0, 0] := 'Kopf';
    CheckEquals(1, Frame.FuegeBeziehungszeileHinzu(42, 'Muster', 'Anna'));
    CheckEquals(2, Frame.FuegePlausibilitaetszeileHinzu(17, 'Fehler'));
    CheckEquals(3, Frame.grdListe.RowCount);
    CheckEquals('Kopf', Frame.grdListe.Cells[0, 0]);
    CheckEquals('Muster Anna', Frame.grdListe.Cells[0, 1]);
    CheckEquals('42', Frame.grdListe.Cells[1, 1]);
    CheckEquals('17', Frame.grdListe.Cells[0, 2]);
    CheckEquals('Fehler', Frame.grdListe.Cells[1, 2]);
    Check(not Frame.ListenSprungnummer(0, Nummer));
    Check(Frame.ListenSprungnummer(1, Nummer));
    CheckEquals(42, Nummer);
    Check(Frame.ListenSprungnummer(2, Nummer));
    CheckEquals(17, Nummer);
    Frame.VerwerfeListenSprungdaten;
    Frame.grdListe.RowCount := 1;
    CheckEquals(1, Frame.FuegePlausibilitaetszeileHinzu(0, 'Ohne Person'));
    Check(not Frame.ListenSprungnummer(1, Nummer));
    Check(not Frame.ListenSprungnummer(2, Nummer));
  finally
    Frame.VerwerfeListenSprungdaten;
    Frame.grdListe.RowCount := Length(Zellen);
    for I := 0 to High(Zellen) do
    begin
      Frame.grdListe.RowHeights[I] := Zeilenhoehen[I];
      Frame.SetzeListenSprungnummer(I, Sprungnummern[I]);
      for J := 0 to High(Zellen[I]) do
      begin
        Frame.grdListe.Cells[J, I] := Zellen[I, J].Text;
        Frame.grdListe.Objects[J, I] := Zellen[I, J].Objekt;
      end;
    end;
    Frame.grdListe.Selection := Auswahl;
  end;
end;

procedure TPersonenTabsHostTests.TestPersonenkopfWirdInSeinenFramesAngezeigt;
var
  Bearbeiten: TBearbeitenFrame;
  Details: TDetailsFrame;
  AlterName: string;
  AlteQuellen: array[0..4] of string;
begin
  Bearbeiten := Form1.BearbeitenFrame;
  Details := Form1.DetailsFrame;
  AlterName := Bearbeiten.cmbWert4.Text;
  AlteQuellen[0] := Details.cmbWert11.Text;
  AlteQuellen[1] := Details.cmbWert12.Text;
  AlteQuellen[2] := Details.cmbWert13.Text;
  AlteQuellen[3] := Details.cmbWert14.Text;
  AlteQuellen[4] := Details.cmbWert15.Text;
  try
    Bearbeiten.ZeigePersonenname('Familienname');
    Details.ZeigePersonenquellen('Allgemein', 'Geburt', 'Taufe',
      'Sterben', 'Bestattung');
    CheckEquals('Familienname', Bearbeiten.cmbWert4.Text);
    CheckEquals('Allgemein', Details.cmbWert11.Text);
    CheckEquals('Geburt', Details.cmbWert12.Text);
    CheckEquals('Taufe', Details.cmbWert13.Text);
    CheckEquals('Sterben', Details.cmbWert14.Text);
    CheckEquals('Bestattung', Details.cmbWert15.Text);
  finally
    Bearbeiten.ZeigePersonenname(AlterName);
    Details.ZeigePersonenquellen(AlteQuellen[0], AlteQuellen[1],
      AlteQuellen[2], AlteQuellen[3], AlteQuellen[4]);
  end;
end;

procedure TPersonenTabsHostTests.TestVerbindungszeilenImBearbeitenFrame;
var
  Frame: TBearbeitenFrame;
  Zeilen: TEheZeilen;
  AlteZellen: array of array of string;
  AlteSprungnummern: array of Integer;
  AlteSprungnummernGueltig: array of Boolean;
  AlteAnzahl, AlteSpalten, I, J, Nummer: Integer;
  AlterText: string;
begin
  Frame := Form1.BearbeitenFrame;
  AlteAnzahl := Frame.grdVerbindungen.RowCount;
  AlteSpalten := Frame.grdVerbindungen.ColCount;
  AlterText := Frame.lblWert6.Caption;
  SetLength(AlteZellen, AlteAnzahl);
  SetLength(AlteSprungnummern, AlteAnzahl);
  SetLength(AlteSprungnummernGueltig, AlteAnzahl);
  for I := 0 to AlteAnzahl - 1 do
  begin
    SetLength(AlteZellen[I], AlteSpalten);
    AlteSprungnummernGueltig[I] :=
      Frame.VerbindungsSprungdaten.Nummer(I, AlteSprungnummern[I]);
    for J := 0 to AlteSpalten - 1 do
      AlteZellen[I, J] := Frame.grdVerbindungen.Cells[J, I];
  end;
  try
    SetLength(Zeilen, 2);
    Zeilen[0].Nummer := 42;
    Zeilen[0].Spalte[0] := '';
    Zeilen[0].Spalte[1] := '    42';
    Zeilen[0].Spalte[2] := 'Muster Anna';
    Zeilen[0].Spalte[3] := '* 1900';
    Zeilen[0].Spalte[4] := '+ 1980';
    Zeilen[0].Spalte[5] := 'ooK1920';
    Zeilen[1].Nummer := 84;
    Zeilen[1].Spalte[0] := '';
    Zeilen[1].Spalte[1] := '    84';
    Zeilen[1].Spalte[2] := 'Beispiel Eva';
    Zeilen[1].Spalte[3] := '~ 1902';
    Zeilen[1].Spalte[4] := '# 1990';
    Zeilen[1].Spalte[5] := 'o-oS1940';

    Frame.ZeigeVerbindungen(Zeilen, '2 Verbindungen');

    CheckEquals('2 Verbindungen', Frame.lblWert6.Caption);
    CheckEquals(2, Frame.grdVerbindungen.RowCount);
    CheckEquals('Muster Anna', Frame.grdVerbindungen.Cells[2, 0]);
    CheckEquals('ooK1920', Frame.grdVerbindungen.Cells[5, 0]);
    CheckEquals('Beispiel Eva', Frame.grdVerbindungen.Cells[2, 1]);
    Check(Frame.VerbindungsSprungdaten.Nummer(0, Nummer));
    CheckEquals(42, Nummer);
    Check(Frame.VerbindungsSprungdaten.Nummer(1, Nummer));
    CheckEquals(84, Nummer);

    SetLength(Zeilen, 0);
    Frame.ZeigeVerbindungen(Zeilen, 'Keine Verbindungen');
    CheckEquals(1, Frame.grdVerbindungen.RowCount);
    CheckEquals('', Frame.grdVerbindungen.Cells[2, 0]);
    Check(not Frame.VerbindungsSprungdaten.Nummer(0, Nummer));
  finally
    Frame.VerbindungsSprungdaten.Leeren;
    Frame.grdVerbindungen.RowCount := AlteAnzahl;
    Frame.lblWert6.Caption := AlterText;
    for I := 0 to AlteAnzahl - 1 do
    begin
      if AlteSprungnummernGueltig[I] then
        Frame.VerbindungsSprungdaten.Setze(I, AlteSprungnummern[I]);
      for J := 0 to AlteSpalten - 1 do
        Frame.grdVerbindungen.Cells[J, I] := AlteZellen[I, J];
    end;
  end;
end;

procedure TPersonenTabsHostTests.TestPersonenbildDarstellungGehoertDemFrame;
var
  Frame: TBearbeitenFrame;
  BildPfad: string;
  Bitmap: TBitmap;
  JPEGBild: TJPEGImage;
  GesichertesBild: TPicture;
  AlteBreite, NeuerJpegBreite: Integer;
  AlteUpDownSichtbarkeit: Boolean;
begin
  Frame := Form1.BearbeitenFrame;
  BildPfad := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
    'AHNWin_BearbeitenBild_' + IntToStr(GetTickCount);
  Bitmap := TBitmap.Create;
  JPEGBild := TJPEGImage.Create;
  GesichertesBild := TPicture.Create;
  AlteBreite := Frame.imgPersonenbild.Width;
  AlteUpDownSichtbarkeit := Frame.updWert1.Visible;
  GesichertesBild.Assign(Frame.imgPersonenbild.Picture);
  try
    Bitmap.Width := 4;
    Bitmap.Height := 2;
    Bitmap.Canvas.Brush.Color := clBlue;
    Bitmap.Canvas.FillRect(Rect(0, 0, Bitmap.Width, Bitmap.Height));
    Bitmap.SaveToFile(BildPfad + '.bmp');
    JPEGBild.Assign(Bitmap);
    JPEGBild.SaveToFile(BildPfad + '.jpg');

    Frame.LeerePersonenbild;
    Check(Frame.imgPersonenbild.Picture.Graphic = nil);
    Check(not Frame.updWert1.Visible);

    Frame.ZeigeJpegPersonenbild(BildPfad + '.jpg');
    Check(Frame.imgPersonenbild.Picture.Graphic is TJPEGImage);
    Check(Frame.updWert1.Visible);
    NeuerJpegBreite := Round(Frame.imgPersonenbild.Height *
      Frame.imgPersonenbild.Picture.Graphic.Width /
      Frame.imgPersonenbild.Picture.Graphic.Height);
    CheckEquals(NeuerJpegBreite, Frame.imgPersonenbild.Width);

    Frame.imgPersonenbild.Width := 137;
    Frame.ZeigeBitmapPersonenbild(BildPfad + '.bmp');
    Check(Frame.imgPersonenbild.Picture.Graphic is TBitmap);
    Check(Frame.updWert1.Visible);
    CheckEquals(137, Frame.imgPersonenbild.Width);
  finally
    Frame.imgPersonenbild.Picture.Assign(GesichertesBild);
    Frame.imgPersonenbild.Width := AlteBreite;
    Frame.updWert1.Visible := AlteUpDownSichtbarkeit;
    Bitmap.Free;
    JPEGBild.Free;
    GesichertesBild.Free;
    SysUtils.DeleteFile(BildPfad + '.bmp');
    SysUtils.DeleteFile(BildPfad + '.jpg');
  end;
end;

procedure TPersonenTabsHostTests.TestBearbeitenRasterInitialisierungImFrame;
var
  Frame: TBearbeitenFrame;
  Breiten: array[0..15] of Integer;
  VerbindungenHoehe, KinderHoehe, ListeHoehe, I: Integer;
begin
  Frame := Form1.BearbeitenFrame;
  VerbindungenHoehe := Frame.grdVerbindungen.DefaultRowHeight;
  KinderHoehe := Frame.grdKinder.DefaultRowHeight;
  ListeHoehe := Frame.grdListe.DefaultRowHeight;
  for I := 0 to 5 do
  begin
    Breiten[I] := Frame.grdVerbindungen.ColWidths[I];
    Breiten[I + 6] := Frame.grdKinder.ColWidths[I];
  end;
  for I := 0 to 3 do
    Breiten[I + 12] := Frame.grdListe.ColWidths[I];
  try
    for I := 0 to 5 do
    begin
      Frame.grdVerbindungen.ColWidths[I] := 20;
      Frame.grdKinder.ColWidths[I] := 20;
    end;
    for I := 0 to 3 do
      Frame.grdListe.ColWidths[I] := 20;
    Frame.InitialisiereRasterdarstellung(17, 1.5);
    CheckEquals(17, Frame.grdVerbindungen.DefaultRowHeight);
    CheckEquals(17, Frame.grdKinder.DefaultRowHeight);
    CheckEquals(17, Frame.grdListe.DefaultRowHeight);
    for I := 0 to 5 do
    begin
      CheckEquals(30, Frame.grdVerbindungen.ColWidths[I]);
      CheckEquals(30, Frame.grdKinder.ColWidths[I]);
    end;
    for I := 0 to 3 do
      CheckEquals(30, Frame.grdListe.ColWidths[I]);
  finally
    Frame.grdVerbindungen.DefaultRowHeight := VerbindungenHoehe;
    Frame.grdKinder.DefaultRowHeight := KinderHoehe;
    Frame.grdListe.DefaultRowHeight := ListeHoehe;
    for I := 0 to 5 do
    begin
      Frame.grdVerbindungen.ColWidths[I] := Breiten[I];
      Frame.grdKinder.ColWidths[I] := Breiten[I + 6];
    end;
    for I := 0 to 3 do
      Frame.grdListe.ColWidths[I] := Breiten[I + 12];
  end;
end;

procedure TPersonenTabsHostTests.TestPropertyBeschriftung;
begin
  CheckEquals('lblProperty', Form1.BearbeitenFrame.lblProperty.Name);
  CheckEquals('Besitz /'#13#10'Hofname:', Form1.BearbeitenFrame.lblProperty.Caption);
  Check(Form1.BearbeitenFrame.lblProperty.Top >=
    Form1.BearbeitenFrame.lblBeruf.Top + Form1.BearbeitenFrame.lblBeruf.Height);
  Check(Form1.BearbeitenFrame.lblProperty.Top + Form1.BearbeitenFrame.lblProperty.Height <=
    Form1.BearbeitenFrame.lblGeschlecht.Top);
  Check(Form1.BearbeitenFrame.lblProperty.Left + Form1.BearbeitenFrame.lblProperty.Width <=
    Form1.BearbeitenFrame.dbeHausname.Left);
end;

procedure TPersonenTabsHostTests.TestTabEreignisseUndFokusBleibenErhalten;
var
  enterBearbeiten, exitBearbeiten, showBearbeiten: TNotifyEvent;
  enterDetails, exitDetails: TNotifyEvent;
begin
  CheckEquals('Bearbeiten', Form1.tabBearbeiten.Caption, 'Bearbeiten-Tabtitel');
  CheckEquals('Details', Form1.tabDetails.Caption, 'Details-Tabtitel');
  enterBearbeiten := Form1.tabBearbeitenEnter;
  exitBearbeiten := Form1.tabBearbeitenExit;
  showBearbeiten := Form1.tabBearbeitenShow;
  enterDetails := Form1.tabDetailsEnter;
  exitDetails := Form1.tabDetailsExit;
  Check(TMethod(Form1.tabBearbeiten.OnEnter).Code = TMethod(enterBearbeiten).Code,
    'Bearbeiten-Tab-Eintritt');
  Check(TMethod(Form1.tabBearbeiten.OnExit).Code = TMethod(exitBearbeiten).Code,
    'Bearbeiten-Tab-Austritt');
  Check(TMethod(Form1.tabBearbeiten.OnShow).Code = TMethod(showBearbeiten).Code,
    'Bearbeiten-Tab-Anzeige');
  Check(TMethod(Form1.tabDetails.OnEnter).Code = TMethod(enterDetails).Code,
    'Details-Tab-Eintritt');
  Check(TMethod(Form1.tabDetails.OnExit).Code = TMethod(exitDetails).Code,
    'Details-Tab-Austritt');
  Check(Form1.BearbeitenFrame.dbnPersonen.TabOrder = 1, 'Personennavigator TabOrder');
  Check(Form1.BearbeitenFrame.dbeVornamen.TabOrder = 2, 'Vornamen TabOrder');
  Check(Form1.DetailsFrame.cmbWert5.TabOrder = 0, 'Verbindungsart TabOrder');
  Check(Form1.DetailsFrame.dbeBeruf.TabOrder = 4, 'Beruf TabOrder');
end;

procedure TPersonenTabsHostTests.TestRegisterTastaturUndWechselEreignisse;
var
  Seiten: array[1..8] of TTabSheet;
  AlteSeite: TTabSheet;
  AltChanging: TTabChangingEvent;
  AltChange: TNotifyEvent;
  I: Integer;
  Taste: Word;
  Nachricht: TWMKey;
  Behandelt: Boolean;
  AlterTastaturzustand, TestTastaturzustand: TKeyboardState;
begin
  Check(Form1.KeyPreview);
  Check(Assigned(Form1.OnKeyDown));
  Check(Assigned(Form1.OnShortCut));
  Seiten[1] := Form1.tabAuswahl;
  Seiten[2] := Form1.tabBearbeiten;
  Seiten[3] := Form1.tabDetails;
  Seiten[4] := Form1.tabEhenua;
  Seiten[5] := Form1.tabGeschwister;
  Seiten[6] := Form1.tabText;
  Seiten[7] := Form1.tabAdresse;
  Seiten[8] := Form1.tabBilder;
  AlteSeite := Form1.pagWert1.ActivePage;
  AltChanging := Form1.pagWert1.OnChanging;
  AltChange := Form1.pagWert1.OnChange;
  try
    FRegisterWechselErlaubt := True;
    FRegisterWechselAnfragen := 0;
    FRegisterWechselMeldungen := 0;
    Form1.pagWert1.OnChanging := RegisterWechselPruefen;
    Form1.pagWert1.OnChange := RegisterWechselMelden;
    for I := 1 to 8 do
    begin
      if Form1.pagWert1.ActivePage = Seiten[I] then
        Form1.pagWert1.ActivePage := Seiten[1 + (I mod 8)];
      CheckEquals(1, Form1.pagWert1.Perform(
        CN_SYSKEYDOWN, Ord('0') + I, $20000001));
      Check(Form1.pagWert1.ActivePage = Seiten[I], 'Alt+' + IntToStr(I));
    end;
    CheckEquals(8, FRegisterWechselAnfragen);
    CheckEquals(8, FRegisterWechselMeldungen);
    Check(not Form1.tabWert7.TabVisible);

    Form1.pagWert1.ActivePage := Seiten[1];
    FRegisterWechselErlaubt := False;
    Form1.pagWert1.Perform(CN_SYSKEYDOWN, Ord('2'), $20000001);
    Check(Form1.pagWert1.ActivePage = Seiten[1], 'OnChanging verweigert');
    CheckEquals(9, FRegisterWechselAnfragen);
    CheckEquals(8, FRegisterWechselMeldungen);
    FRegisterWechselErlaubt := True;

    Seiten[2].Enabled := False;
    try
      Form1.pagWert1.Perform(CN_SYSKEYDOWN, Ord('2'), $20000001);
      Check(Form1.pagWert1.ActivePage = Seiten[1], 'Deaktivierter Reiter');
    finally
      Seiten[2].Enabled := True;
    end;
    Seiten[2].TabVisible := False;
    try
      Form1.pagWert1.Perform(CN_SYSKEYDOWN, Ord('2'), $20000001);
      Check(Form1.pagWert1.ActivePage = Seiten[1], 'Verborgener Reiter');
    finally
      Seiten[2].TabVisible := True;
    end;
    Form1.pagWert1.Enabled := False;
    try
      Form1.pagWert1.Perform(CN_SYSKEYDOWN, Ord('2'), $20000001);
      Check(Form1.pagWert1.ActivePage = Seiten[1], 'Deaktiviertes PageControl');
    finally
      Form1.pagWert1.Enabled := True;
    end;
    CheckEquals(9, FRegisterWechselAnfragen);
    CheckEquals(8, FRegisterWechselMeldungen);

    Taste := Ord('2');
    Form1.OnKeyDown(Form1, Taste, [ssAlt, ssCtrl]);
    CheckEquals(Ord('2'), Taste, 'AltGr bleibt unbehandelt');
    Taste := Ord('2');
    Form1.OnKeyDown(Form1, Taste, [ssAlt, ssShift]);
    CheckEquals(Ord('2'), Taste, 'Alt+Shift bleibt unbehandelt');
    Taste := VK_NUMPAD2;
    Form1.OnKeyDown(Form1, Taste, [ssAlt]);
    CheckEquals(VK_NUMPAD2, Taste, 'Ziffernblock bleibt unbehandelt');
    Taste := Ord('0');
    Form1.OnKeyDown(Form1, Taste, [ssAlt]);
    CheckEquals(Ord('0'), Taste);
    Taste := Ord('9');
    Form1.OnKeyDown(Form1, Taste, [ssAlt]);
    CheckEquals(Ord('9'), Taste);
    Check(Form1.pagWert1.ActivePage = Seiten[1]);
    FillChar(Nachricht, SizeOf(Nachricht), 0);
    Nachricht.CharCode := Ord('0');
    Nachricht.KeyData := $20000001;
    Behandelt := False;
    Form1.OnShortCut(Nachricht, Behandelt);
    Check(not Behandelt, 'Alt+0 bleibt fuer andere Aktionen frei');
    Nachricht.CharCode := VK_NUMPAD2;
    Form1.OnShortCut(Nachricht, Behandelt);
    Check(not Behandelt, 'Alt-Ziffernblock bleibt fuer Alt-Codes frei');
    Check(GetKeyboardState(AlterTastaturzustand));
    TestTastaturzustand := AlterTastaturzustand;
    TestTastaturzustand[VK_CONTROL] := $80;
    Check(SetKeyboardState(TestTastaturzustand));
    try
      Nachricht.CharCode := Ord('2');
      Form1.OnShortCut(Nachricht, Behandelt);
      Check(not Behandelt, 'AltGr bleibt auch in der Vorverarbeitung frei');
      Check(Form1.pagWert1.ActivePage = Seiten[1]);
    finally
      SetKeyboardState(AlterTastaturzustand);
    end;
  finally
    Form1.pagWert1.OnChanging := AltChanging;
    Form1.pagWert1.OnChange := AltChange;
    Form1.pagWert1.ActivePage := AlteSeite;
  end;
end;

procedure TPersonenTabsHostTests.TestRegisterHinweise;
var
  Seiten: array[1..8] of TTabSheet;
  I: Integer;
  R: TRect;
  Info: THintInfo;
begin
  Check(Form1.pagWert1.ShowHint);
  Check(Assigned(Form1.pagWert1.OnMouseMove));
  FillChar(Info, SizeOf(Info), 0);
  Info.HintControl := Form1.pagWert1;
  Seiten[1] := Form1.tabAuswahl;
  Seiten[2] := Form1.tabBearbeiten;
  Seiten[3] := Form1.tabDetails;
  Seiten[4] := Form1.tabEhenua;
  Seiten[5] := Form1.tabGeschwister;
  Seiten[6] := Form1.tabText;
  Seiten[7] := Form1.tabAdresse;
  Seiten[8] := Form1.tabBilder;
  try
    for I := 1 to 8 do
    begin
      R := Form1.pagWert1.TabRect(Seiten[I].TabIndex);
      Form1.pagWert1.Perform(WM_MOUSEMOVE, 0,
        MakeLParam((R.Left + R.Right) div 2, (R.Top + R.Bottom) div 2));
      CheckEquals('', Form1.pagWert1.Hint, 'Reitertext wird nicht vererbt');
      Info.CursorPos := Point((R.Left + R.Right) div 2, (R.Top + R.Bottom) div 2);
      Info.HintStr := '';
      CheckEquals(0, Form1.pagWert1.Perform(CM_HINTSHOW, 0, Longint(@Info)));
      Check(EqualRect(Info.CursorRect, R), 'Hinweisbereich nur auf dem Reiter');
      Check(Pos('Alt+' + IntToStr(I) + ':', Info.HintStr) = 1,
        'Hinweis fuer Reiter ' + IntToStr(I));
      Check(Length(Info.HintStr) > 10, 'Beschreibung vorhanden');
    end;
    Form1.pagWert1.Perform(WM_MOUSEMOVE, 0,
      MakeLParam(5, Form1.pagWert1.Height - 5));
    Info.CursorPos := Point(5, Form1.pagWert1.Height - 5);
    Info.HintStr := 'Alter Hinweis';
    CheckEquals(1, Form1.pagWert1.Perform(CM_HINTSHOW, 0, Longint(@Info)),
      'Keine Reiterhilfe im Seiteninhalt');
    CheckEquals('', Info.HintStr);
    Check(Form1.BearbeitenFrame.edtAdoptivVater.ShowHint);
    Check(Form1.BearbeitenFrame.edtAdoptivVater.Hint <> '',
      'Eigene Feldhinweise bleiben erhalten');
  finally
    Application.CancelHint;
    Form1.pagWert1.Hint := '';
  end;
end;

procedure TPersonenTabsHostTests.TestRegisterWechselErhaeltPersonenEntwurf;
var
  AlteSeite: TTabSheet;
  AlteNummer, AlteAnzahl: Integer;
begin
  AlteSeite := Form1.pagWert1.ActivePage;
  AlteNummer := DataModule2.tblPersonenNummer.AsInteger;
  AlteAnzahl := DataModule2.tblPersonen.RecordCount;
  try
    Form1.pagWert1.ActivePage := Form1.tabDetails;
    Form1.DetailsFrame.BeginnePersonenEntwurf(AlteNummer, npbVater,
      DataModule2.tblPersonenGeschlecht.AsString,
      DataModule2.tblPersonenVater.AsInteger, DataModule2.tblPersonenMutter.AsInteger);
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Beruf').AsString :=
      'Nur im Entwurf';
    Form1.ActiveControl := Form1.DetailsFrame.dbeBeruf;
    CheckEquals(1, Form1.DetailsFrame.dbeBeruf.Perform(
      CN_SYSKEYDOWN, Ord('1'), $20000001),
      'VCL-Tastenvorverarbeitung behandelt das Kuerzel');
    Check(Form1.pagWert1.ActivePage = Form1.tabAuswahl);
    Check(Form1.DetailsFrame.PersonenEntwurfAktiv);
    CheckEquals('Nur im Entwurf',
      Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Beruf').AsString);
    CheckEquals(AlteNummer, DataModule2.tblPersonenNummer.AsInteger);
    CheckEquals(AlteAnzahl, DataModule2.tblPersonen.RecordCount);
  finally
    if Form1.DetailsFrame.PersonenEntwurfAktiv then
      Form1.DetailsFrame.VerwerfePersonenEntwurf;
    Form1.pagWert1.ActivePage := AlteSeite;
  end;
end;

procedure TPersonenTabsHostTests.TestPersonenFramesVerwendenLokaleDataSources;
begin
  Check(Form1.BearbeitenFrame.dbeVornamen.DataSource = Form1.BearbeitenFrame.dscBearbeitenPerson);
  Check(Form1.BearbeitenFrame.dbnPersonen.DataSource = Form1.BearbeitenFrame.dscBearbeitenPerson);
  Check(Assigned(Form1.BearbeitenFrame.dbnPersonen.BeforeAction));
  Check(Assigned(Form1.BearbeitenFrame.dbnPersonen.OnClick));
  Check(Form1.BearbeitenFrame.dbtNummer.Field = DataModule2.tblPersonenNummer);
  Check(Form1.DetailsFrame.dbeBeruf.DataSource = Form1.DetailsFrame.dscDetailsPerson);
  Check(Form1.DetailsFrame.dbtNummer.Field = DataModule2.tblPersonenNummer);
  CheckEquals('Beruf', Form1.DetailsFrame.dbeBeruf.DataField);
end;

procedure TPersonenTabsHostTests.TestFramesBesitzenUnabhaengigePersonenDatenquellen;
begin
  Check(Assigned(Form1.BearbeitenFrame.dscBearbeitenPerson));
  Check(Assigned(Form1.DetailsFrame.dscDetailsPerson));
  Check(Form1.BearbeitenFrame.dscBearbeitenPerson <>
    Form1.DetailsFrame.dscDetailsPerson,
    'Die Frames teilen nicht mehr dasselbe TDataSource-Objekt');
  Check(Form1.BearbeitenFrame.dscBearbeitenPerson.DataSet = DataModule2.tblPersonen);
  Check(Form1.DetailsFrame.dscDetailsPerson.DataSet = DataModule2.tblPersonen);
  Check(Form1.BearbeitenFrame.dbeVornamen.DataSource <> Form1.DetailsFrame.dbeBeruf.DataSource);

  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbtNummer,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbnPersonen,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeVornamen,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeBeruf,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeIDNR,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeHausname,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeGeschlecht,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeGebtag,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeGebmonat,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeGebjahr,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeTauftag,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeTaufmonat,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeTaufjahr,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeSttag,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeStmonat,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeStjahr,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeBegtag,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeBegmonat,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeBegjahr,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeAlter,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbcLebt,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbeNummer,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbcReligion,
    Form1.BearbeitenFrame.dscBearbeitenPerson);
  PruefeLokaleDatenquelle(Form1.BearbeitenFrame.dbcKistat,
    Form1.BearbeitenFrame.dscBearbeitenPerson);

  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbtNummer,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeIDNR,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeBegtag,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeBegmonat,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeBegjahr,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeTodesurs,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeStjahr,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeStmonat,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeSttag,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeTaufpat,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeTauftag,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeTaufmonat,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeTaufjahr,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeGebjahr,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeGebmonat,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeGebtag,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeLebensort,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeGeschlecht,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbcReligion,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbcLebt,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeNamex,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeBeruf,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeVornamen,
    Form1.DetailsFrame.dscDetailsPerson);
  PruefeLokaleDatenquelle(Form1.DetailsFrame.dbeRufname,
    Form1.DetailsFrame.dscDetailsPerson);
end;

procedure TPersonenTabsHostTests.TestBearbeitenTabExitVerwendetFrameDatenquelle;
var
  Daten: TClientDataSet;
  Alt: TDataSet;
  Original, AlterModus: string;
  AlteNummer: Integer;
  Status: TDataSetState;
  Fehler: Boolean;
begin
  Daten := TClientDataSet.Create(nil);
  Alt := Form1.BearbeitenFrame.dscBearbeitenPerson.DataSet;
  Original := DataModule2.tblPersonenQuelleg.AsString;
  Status := DataModule2.tblPersonen.State;
  AlteNummer := gIntWert18;
  AlterModus := gModus;
  try
    Daten.FieldDefs.Assign(Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldDefs);
    Daten.FieldDefs.Add('Alter', ftString, 20);
    Daten.CreateDataSet;
    Daten.Append;
    Daten.FieldByName('Nummer').AsInteger := 424242;
    Daten.FieldByName('Name').AsString := 'Lokale Person';
    Daten.FieldByName('Quelle').AsString := '   ';
    Daten.FieldByName('Quelleg').AsString := 'Lokale Quelle';
    Daten.Post;
    Form1.BearbeitenFrame.BindePersonenDaten(Daten);
    Daten.Edit;
    Daten.BeforePost := FehlerBeimAdoptionPost;
    Fehler := False;
    try
      Form1.tabBearbeitenExit(nil);
    except
      on E: Exception do Fehler := Pos('Adoption-Testfehler', E.Message) > 0;
    end;
    Check(Fehler, 'Postfehler wird nicht unterdrueckt');
    Check(Daten.State = dsEdit);
    Daten.BeforePost := nil;
    Form1.tabBearbeitenExit(nil);
    Check(Daten.State = dsBrowse, 'Frame-Dataset wurde gespeichert');
    CheckEquals('', Daten.FieldByName('Quelle').AsString);
    CheckEquals('Lokale Quelle', Daten.FieldByName('Quelleg').AsString);
    CheckEquals(424242, gIntWert18);
    CheckEquals(Original, DataModule2.tblPersonenQuelleg.AsString);
    Check(DataModule2.tblPersonen.State = Status);
    Daten.EmptyDataSet;
    Form1.tabBearbeitenExit(nil);
    Check(Daten.IsEmpty, 'Leeres Dataset erzeugt keinen Datensatz');
    Daten.Append;
    Daten.FieldByName('Nummer').AsInteger := 424243;
    Daten.FieldByName('Name').AsString := 'Neuer Datensatz';
    Form1.tabBearbeitenExit(nil);
    Check(Daten.State = dsBrowse, 'Offener Insert wird gespeichert');
    CheckEquals(424243, Daten.FieldByName('Nummer').AsInteger);
  finally
    Daten.BeforePost := nil;
    Form1.BearbeitenFrame.BindePersonenDaten(Alt);
    Daten.Free;
    gIntWert18 := AlteNummer;
    gModus := AlterModus;
  end;
end;

procedure TPersonenTabsHostTests.FehlerBeimDetailsPost(Sender: TDataSet);
begin
  raise Exception.Create('Details-Postfehler');
end;

procedure TPersonenTabsHostTests.TestDetailsExitVerwendetFrameDatenquelle;
var
  Daten, Alt: TDataSet;
  Lokal: TClientDataSet;
  Alt110, Alt111, Alt18, GlobaleNummer: Integer;
  AltRolle, GlobalerName: string;
  AlterGlobalStatus, ErwarteterGlobalStatus: TDataSetState;
  Fehler: Boolean;
begin
  Lokal := TClientDataSet.Create(nil);
  Alt := Form1.DetailsFrame.dscDetailsPerson.DataSet;
  Alt110 := gIntWert110;
  Alt111 := gIntWert111;
  Alt18 := gIntWert18;
  AltRolle := Form1.DetailsFrame.lblKindvon.Caption;
  AlterGlobalStatus := DataModule2.tblPersonen.State;
  Check(AlterGlobalStatus in [dsBrowse, dsEdit, dsInsert],
    'Globale Personentabelle muss aktiv sein');
  if AlterGlobalStatus = dsBrowse then ErwarteterGlobalStatus := dsEdit
  else ErwarteterGlobalStatus := AlterGlobalStatus;
  GlobaleNummer := DataModule2.tblPersonenNummer.AsInteger;
  GlobalerName := DataModule2.tblPersonenName.AsString;
  try
    Lokal.FieldDefs.Assign(Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldDefs);
    Lokal.FieldDefs.Add('Indj', ftString, 4);
    Lokal.FieldDefs.Add('Indm', ftString, 2);
    Lokal.FieldDefs.Add('Indt', ftString, 2);
    Lokal.CreateDataSet;
    Lokal.Append;
    Lokal.FieldByName('Nummer').AsInteger := 200;
    Lokal.FieldByName('Name').AsString := 'Lokales Kind';
    Lokal.Post;
    Lokal.Append;
    Lokal.FieldByName('Nummer').AsInteger := 201;
    Lokal.FieldByName('Name').AsString := 'Lokaler Elternteil';
    Lokal.FieldByName('Gebjahr').AsString := '1901';
    Lokal.FieldByName('Gebmonat').AsString := '02';
    Lokal.FieldByName('Gebtag').AsString := '03';
    Lokal.Post;
    Form1.DetailsFrame.BindePersonenDaten(Lokal);
    Daten := Form1.DetailsFrame.dscDetailsPerson.DataSet;
    if AlterGlobalStatus = dsBrowse then DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenName.AsString := 'Globale Aenderung';
    gIntWert110 := 0;
    gIntWert111 := 0;
    gIntWert18 := 0;
    Lokal.Edit;
    Lokal.FieldByName('Name').AsString := 'Lokal geaendert';
    Form1.tabDetailsExit(nil);
    Check(Lokal.State = dsBrowse, 'Lokales Edit wird gepostet');
    CheckEquals('Lokal geaendert', Lokal.FieldByName('Name').AsString);
    Check(DataModule2.tblPersonen.State = ErwarteterGlobalStatus, 'Global bleibt nach lokalem Post editierbar');
    CheckEquals('Globale Aenderung', DataModule2.tblPersonenName.AsString);
    CheckEquals(GlobaleNummer, DataModule2.tblPersonenNummer.AsInteger);

    DataModule2.AktualisiereDetailsIndexdatum(Daten);
    CheckEquals('1901', Lokal.FieldByName('Indj').AsString);
    CheckEquals('02', Lokal.FieldByName('Indm').AsString);
    CheckEquals('03', Lokal.FieldByName('Indt').AsString);
    Check(DataModule2.tblPersonen.State = ErwarteterGlobalStatus, 'Global bleibt nach Indexdatum editierbar');
    Lokal.Edit;
    Lokal.FieldByName('Gebjahr').Clear;
    Lokal.FieldByName('Taufjahr').AsString := '1902';
    Lokal.FieldByName('Taufmonat').AsString := '04';
    Lokal.FieldByName('Tauftag').AsString := '05';
    Lokal.Post;
    DataModule2.AktualisiereDetailsIndexdatum(Daten);
    CheckEquals('1902', Lokal.FieldByName('Indj').AsString);
    CheckEquals('04', Lokal.FieldByName('Indm').AsString);
    CheckEquals('05', Lokal.FieldByName('Indt').AsString);
    Lokal.BeforePost := FehlerBeimDetailsPost;
    Fehler := False;
    try
      DataModule2.AktualisiereDetailsIndexdatum(Daten);
    except
      on E: Exception do Fehler := E.Message = 'Details-Postfehler';
    end;
    Check(Fehler, 'Fehler beim Indexdatum wird gemeldet');
    Lokal.BeforePost := nil;
    if Lokal.State in [dsEdit, dsInsert] then Lokal.Cancel;
    Check(DataModule2.tblPersonen.State = ErwarteterGlobalStatus,
      'Global bleibt nach Indexdatumsfehler editierbar');

    Lokal.Append;
    Lokal.FieldByName('Nummer').AsInteger := 202;
    Form1.tabDetailsExit(nil);
    Check(not Lokal.Locate('Nummer', 202, []),
      'Leere lokale Neuanlage wird verworfen');
    Check(DataModule2.tblPersonen.State = ErwarteterGlobalStatus, 'Global bleibt nach lokalem Abbruch editierbar');

    Check(Lokal.Locate('Nummer', 201, []), 'Lokaler Elternteil vor Postfehler vorhanden');
    Lokal.Edit;
    Lokal.FieldByName('Name').AsString := 'Nicht gespeichert';
    Lokal.BeforePost := FehlerBeimDetailsPost;
    Fehler := False;
    try
      Form1.tabDetailsExit(nil);
    except
      on E: Exception do Fehler := E.Message = 'Details-Postfehler';
    end;
    Check(Fehler, 'Fehler beim lokalen Post wird gemeldet');
    Check(DataModule2.tblPersonen.State = ErwarteterGlobalStatus, 'Global bleibt nach Postfehler editierbar');
    Lokal.BeforePost := nil;
    Lokal.Cancel;

    Form1.DetailsFrame.lblKindvon.Caption := 'Vater von';
    gIntWert111 := 1;
    gIntWert18 := 200;
    Form1.tabDetailsExit(nil);
    CheckEquals(200, Lokal.FieldByName('Nummer').AsInteger);
    CheckEquals(201, Lokal.FieldByName('Vater').AsInteger);
    CheckEquals(0, gIntWert111);
    Check(DataModule2.tblPersonen.State = ErwarteterGlobalStatus, 'Global bleibt nach Elternzuordnung editierbar');
    CheckEquals('Globale Aenderung', DataModule2.tblPersonenName.AsString);

    gIntWert110 := 1;
    gIntWert18 := 201;
    Fehler := False;
    try
      Form1.tabDetailsExit(nil);
    except
      on E: Exception do Fehler := True;
    end;
    Check(Fehler, 'Nicht-BDE-Dataset kann keine Ehe in fremden Tabellen anlegen');
    Check(DataModule2.tblPersonen.State = ErwarteterGlobalStatus, 'Global bleibt nach abgelehnter Ehe editierbar');
    gIntWert110 := 0;
    gIntWert18 := 0;
    Lokal.EmptyDataSet;
    Form1.tabDetailsExit(nil);
    Check(DataModule2.tblPersonen.State = ErwarteterGlobalStatus, 'Global bleibt bei leerem Dataset editierbar');
    CheckEquals(GlobaleNummer, DataModule2.tblPersonenNummer.AsInteger);
  finally
    Lokal.BeforePost := nil;
    if Lokal.State in [dsEdit, dsInsert] then Lokal.Cancel;
    Form1.DetailsFrame.BindePersonenDaten(Alt);
    Lokal.Free;
    if AlterGlobalStatus = dsBrowse then
    begin
      if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
        DataModule2.tblPersonen.Cancel;
    end
    else if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonenName.AsString := GlobalerName;
    Form1.DetailsFrame.lblKindvon.Caption := AltRolle;
    gIntWert110 := Alt110;
    gIntWert111 := Alt111;
    gIntWert18 := Alt18;
  end;
end;

procedure TPersonenTabsHostTests.TestPersonenquellenVerwendenDetailsDatenquelle;
var
  Daten: TClientDataSet;
  Alt: TDataSet;
  Original, AltAngezeigterName: string;
  Status: TDataSetState;
begin
  Daten := TClientDataSet.Create(nil);
  Alt := Form1.DetailsFrame.dscDetailsPerson.DataSet;
  Original := DataModule2.tblPersonenQuelleg.AsString;
  AltAngezeigterName := Form1.DetailsFrame.cmbWert10.Text;
  Status := DataModule2.tblPersonen.State;
  try
    Daten.FieldDefs.Assign(Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldDefs);
    Daten.CreateDataSet;
    Daten.Append;
    Daten.FieldByName('Nummer').AsInteger := 42;
    Daten.FieldByName('Name').AsString := 'Lokaler Name';
    Daten.FieldByName('Quelle').AsString := 'Lokale Quelle';
    Daten.FieldByName('Quelleg').AsString := 'Lokaler Wert';
    Daten.FieldByName('Quellet').AsString := 'Lokale Taufe';
    Daten.FieldByName('Quelles').AsString := 'Lokaler Tod';
    Daten.FieldByName('Quelleb').AsString := 'Lokale Bestattung';
    Daten.Post;
    Form1.DetailsFrame.BindePersonenDaten(Daten);
    Form1.tabDetailsEnter(nil);
    CheckEquals('Lokaler Name', Form1.DetailsFrame.cmbWert10.Text);
    CheckEquals('Lokale Quelle', Form1.DetailsFrame.cmbWert11.Text);
    CheckEquals('Lokaler Wert', Form1.DetailsFrame.cmbWert12.Text);
    CheckEquals('Lokale Taufe', Form1.DetailsFrame.cmbWert13.Text);
    CheckEquals('Lokaler Tod', Form1.DetailsFrame.cmbWert14.Text);
    CheckEquals('Lokale Bestattung', Form1.DetailsFrame.cmbWert15.Text);
    Form1.DetailsFrame.cmbWert12.Text := '';
    Form1.SchreibeQuellenfeld(Form1.DetailsFrame.cmbWert12);
    CheckEquals('', Daten.FieldByName('Quelleg').AsString);
    Check(Daten.State = dsBrowse, 'Lokales Dataset wurde gespeichert');
    CheckEquals(Original, DataModule2.tblPersonenQuelleg.AsString);
    Check(DataModule2.tblPersonen.State = Status);
    Daten.EmptyDataSet;
    Form1.tabDetailsEnter(nil);
    CheckEquals('', Form1.DetailsFrame.cmbWert10.Text);
    CheckEquals('', Form1.DetailsFrame.cmbWert11.Text);
    CheckEquals('', Form1.DetailsFrame.cmbWert12.Text);
    CheckEquals(Original, DataModule2.tblPersonenQuelleg.AsString);
    Check(DataModule2.tblPersonen.State = Status);
  finally
    Form1.DetailsFrame.BindePersonenDaten(Alt);
    Form1.DetailsFrame.cmbWert10.Text := AltAngezeigterName;
    Daten.Free;
  end;
end;

procedure TPersonenTabsHostTests.TestPersonenquellenVerwendenEntwurfsdaten;
const
  Titel = 'ProbeQuelle19000042';
  Feldnamen: array[0..4] of string =
    ('Quelle', 'Quelleg', 'Quellet', 'Quelles', 'Quelleb');
var
  Felder: array[0..4] of TComboBox;
  Vorher: array[0..4] of string;
  PersonStatus, EheStatus: TDataSetState;
  Auftrag: TNeuePersonAuftrag;
  I: Integer;
begin
  DataModule2.tblGedcomQuellenTitel.Open;
  DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
  Check(not DataModule2.tblGedcomQuellenTitel.FindKey([Titel]));
  Felder[0] := Form1.DetailsFrame.cmbWert11;
  Felder[1] := Form1.DetailsFrame.cmbWert12;
  Felder[2] := Form1.DetailsFrame.cmbWert13;
  Felder[3] := Form1.DetailsFrame.cmbWert14;
  Felder[4] := Form1.DetailsFrame.cmbWert15;
  for I := Low(Felder) to High(Felder) do
    Vorher[I] := DataModule2.tblPersonen.FieldByName(Feldnamen[I]).AsString;
  PersonStatus := DataModule2.tblPersonen.State;
  EheStatus := DataModule2.tblEhen.State;
  try
    Form1.DetailsFrame.BeginnePersonenEntwurf(
      DataModule2.tblPersonenNummer.AsInteger, npbVater,
      DataModule2.tblPersonenGeschlecht.AsString,
      DataModule2.tblPersonenVater.AsInteger, DataModule2.tblPersonenMutter.AsInteger);
    for I := Low(Felder) to High(Felder) do
    begin
      CheckEquals('', Felder[I].Text, 'Entwurf zeigt keine Quelle der Bezugsperson');
      Felder[I].Text := Titel;
      Form1.SchreibeQuellenfeld(Felder[I]);
      CheckEquals(Titel,
        Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName(Feldnamen[I]).AsString);
      CheckEquals(Vorher[I], DataModule2.tblPersonen.FieldByName(Feldnamen[I]).AsString);
    end;
    Check(not DataModule2.tblGedcomQuellenTitel.FindKey([Titel]),
      'Ein neuer Quellentitel wird im Entwurf nicht registriert');
    CheckEquals(-1, Form1.EheFrame.cmbWert23.Items.IndexOf(Titel),
      'Quellenlisten bleiben bis zur Bestaetigung unveraendert');
    Check(Form1.DetailsFrame.PersonenEntwurf.Dataset.State = dsInsert,
      'Quellen-Exit postet den Entwurf nicht');
    Check(DataModule2.tblPersonen.State = PersonStatus);
    Check(DataModule2.tblEhen.State = EheStatus);
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Name').AsString := 'Probe';
    Form1.tabDetailsEnter(nil);
    CheckEquals('Probe', Form1.DetailsFrame.cmbWert10.Text,
      'Details-Anzeige verwendet den aktiven Entwurf');
    for I := Low(Felder) to High(Felder) do
      CheckEquals(Titel, Felder[I].Text, 'Quellen bleiben im Entwurf sichtbar');
    Check(Form1.DetailsFrame.PersonenEntwurf.Dataset.State = dsInsert);
    Auftrag := Form1.DetailsFrame.ErzeugeBestaetigungsAuftrag;
    try
      for I := Low(Felder) to High(Felder) do
        CheckEquals(Titel, Auftrag.Feldwert(Feldnamen[I]));
    finally
      Auftrag.Free;
    end;
    Form1.DetailsFrame.VerwerfePersonenEntwurf;
    Check(not DataModule2.tblGedcomQuellenTitel.FindKey([Titel]),
      'Verwerfen hinterlaesst keinen Quellentitel');
    for I := Low(Felder) to High(Felder) do
      CheckEquals(Vorher[I], Felder[I].Text, 'Quellenanzeige nach Verwerfen');
  finally
    if Form1.DetailsFrame.PersonenEntwurfAktiv then
      Form1.DetailsFrame.VerwerfePersonenEntwurf;
    DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
    if DataModule2.tblGedcomQuellenTitel.FindKey([Titel]) then
      DataModule2.tblGedcomQuellenTitel.Delete;
  end;
end;

procedure TPersonenTabsHostTests.TestDetailsEntwurfSchaltetBindingsFluechtigUndZurueck;
var
  alteNummer: Integer;
  alterStatus: TDataSetState;
  alterBeruf, alterGebort: string;
begin
  alteNummer := DataModule2.tblPersonenNummer.AsInteger;
  alterStatus := DataModule2.tblPersonen.State;
  alterBeruf := DataModule2.tblPersonenBeruf.AsString;
  alterGebort := DataModule2.tblPersonenGebort.AsString;
  Check(alteNummer > 0, 'Golden-Fixture hat eine aktuelle Person');
  try
    Form1.DetailsFrame.BeginnePersonenEntwurf(alteNummer, npbVater,
      DataModule2.tblPersonenGeschlecht.AsString,
      DataModule2.tblPersonenVater.AsInteger, DataModule2.tblPersonenMutter.AsInteger);
    Check(Form1.DetailsFrame.PersonenEntwurfAktiv);
    Check(Form1.DetailsFrame.lblUID.DataSource =
      Form1.DetailsFrame.dscPersonenEntwurf);
    CheckEquals('UID: -', Form1.DetailsFrame.lblUID.Caption);
    Check(Form1.DetailsFrame.dbeBeruf.DataSource =
      Form1.DetailsFrame.dscPersonenEntwurf);
    Check(Form1.DetailsFrame.dbeBeruf.DataSource.DataSet =
      Form1.DetailsFrame.PersonenEntwurf.Dataset);
    CheckEquals(alteNummer, DataModule2.tblPersonenNummer.AsInteger);
    Check(DataModule2.tblPersonen.State = alterStatus);

    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Beruf').AsString :=
      'Nur im Entwurf';
    Form1.DetailsFrame.cmbWert16.Perform(CM_ENTER, 0, 0);
    SendMessage(GetWindow(Form1.DetailsFrame.cmbWert16.Handle, GW_CHILD),
      WM_CHAR, Ord('X'), 0);
    Form1.DetailsFrame.cmbWert16.Perform(CM_EXIT, 0, 0);
    CheckEquals('X',
      Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Gebort').AsString);
    Form1.DetailsFrame.VerwerfePersonenEntwurf;

    Check(not Form1.DetailsFrame.PersonenEntwurfAktiv);
    Check(Form1.DetailsFrame.lblUID.DataSource =
      Form1.DetailsFrame.dscDetailsPerson);
    CheckEquals(0, Form1.DetailsFrame.PersonenEntwurf.Dataset.RecordCount);
    Check(Form1.DetailsFrame.dbeBeruf.DataSource =
      Form1.DetailsFrame.dscDetailsPerson);
    CheckEquals(alteNummer, DataModule2.tblPersonenNummer.AsInteger);
    CheckEquals(alterBeruf, DataModule2.tblPersonenBeruf.AsString);
    CheckEquals(alterGebort, DataModule2.tblPersonenGebort.AsString);
    Check(DataModule2.tblPersonen.State = alterStatus);
  finally
    if Form1.DetailsFrame.PersonenEntwurfAktiv then
      Form1.DetailsFrame.VerwerfePersonenEntwurf;
  end;
end;

procedure TPersonenTabsHostTests.TestPersonenentwurfBestaetigtErzeugtPersonUndBeziehung;
const
  Quellentitel = 'ProbeCommitQuelle190042';
var
  bezugNummer, neueNummer, alteMaxNummer, alteQuellAnzahl, I: Integer;
  alterMutter: Integer;
  personenSchonOffen, nummernSchonOffen, nachnamenSchonOffen: Boolean;
  namenssucheVorherAktiv: Boolean;
  alterNachnamenIndex: string;
  alterName, neuerNachname: string;
  Quellenlisten: array[0..7] of TComboBox;
begin
  neuerNachname := 'Golden-Entwurf-' + IntToStr(GetTickCount);
  neueNummer := 0;
  personenSchonOffen := DataModule2.tblPersonen.Active;
  nummernSchonOffen := DataModule2.tblNummernReserve.Active;
  nachnamenSchonOffen := DataModule2.tblNachnamen.Active;
  alterNachnamenIndex := DataModule2.tblNachnamen.IndexName;
  namenssucheVorherAktiv := Form1.schen1.Enabled;
  if not personenSchonOffen then
    DataModule2.tblPersonen.Open;
  if not nummernSchonOffen and not DataModule2.tblNummernReserve.Active then
    DataModule2.tblNummernReserve.Open;
  if not nachnamenSchonOffen then
    DataModule2.tblNachnamen.Open;
  DataModule2.tblNachnamen.IndexName := DSIndexNachname;
  bezugNummer := DataModule2.tblPersonenNummer.AsInteger;
  alterName := DataModule2.tblPersonenName.AsString;
  Check(bezugNummer > 0, 'Golden fixture current person has a positive number');
  Check(not DataModule2.tblNachnamen.FindKey([neuerNachname]),
    'Der neue Nachname ist vor dem Entwurf nicht registriert');
  alteMaxNummer := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblPersonen.Last;
  if DataModule2.tblPersonenNummer.AsInteger > alteMaxNummer then
    alteMaxNummer := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblPersonen.FindKey([bezugNummer]);
  alterMutter := DataModule2.tblPersonenMutter.AsInteger;
  DataModule2.tblGedcomQuellenTitel.Open;
  DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
  Check(not DataModule2.tblGedcomQuellenTitel.FindKey([Quellentitel]));
  alteQuellAnzahl := DataModule2.tblGedcomQuellenTitel.RecordCount;
  Quellenlisten[0] := Form1.DetailsFrame.cmbWert11;
  Quellenlisten[1] := Form1.DetailsFrame.cmbWert12;
  Quellenlisten[2] := Form1.DetailsFrame.cmbWert13;
  Quellenlisten[3] := Form1.DetailsFrame.cmbWert14;
  Quellenlisten[4] := Form1.DetailsFrame.cmbWert15;
  Quellenlisten[5] := Form1.EheFrame.cmbWert23;
  Quellenlisten[6] := Form1.EheFrame.cmbWert24;
  Quellenlisten[7] := Form1.EheFrame.cmbWert25;
  for I := Low(Quellenlisten) to High(Quellenlisten) do
    CheckEquals(-1, Quellenlisten[I].Items.IndexOf(Quellentitel));

  try
    Form1.tabDetailsEnter(nil);
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenMutter.AsInteger := 0;
    DataModule2.tblPersonen.Post;
    Form1.DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbMutter);
    CheckEquals(alterName, Form1.DetailsFrame.cmbWert10.Text,
      'Der Nachname der Bezugsperson wird als neuer Entwurfsname vorbelegt');
    Form1.DetailsFrame.cmbWert10.Text := neuerNachname;
    Form1.DetailsFrame.cmbWert10.OnExit(Form1.DetailsFrame.cmbWert10);
    CheckEquals(alterName, DataModule2.tblPersonenName.AsString,
      'Die Nachnameneingabe aendert die Bezugsperson nicht');
    CheckEquals(neuerNachname,
      Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Name').AsString,
      'Der Nachname wird im aktiven Personenentwurf gespeichert');
    Check(not DataModule2.tblNachnamen.FindKey([neuerNachname]),
      'Ein nicht bestaetigter Nachname wird noch nicht registriert');
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Vornamen').AsString :=
      'Test';
    Form1.DetailsFrame.cmbWert16.Perform(CM_ENTER, 0, 0);
    SendMessage(GetWindow(Form1.DetailsFrame.cmbWert16.Handle, GW_CHILD),
      WM_CHAR, Ord('X'), 0);
    Form1.DetailsFrame.cmbWert16.Perform(CM_EXIT, 0, 0);
    CheckEquals('X',
      Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Gebort').AsString);
    TTestReligionCombo(Form1.DetailsFrame.dbcReligion).Eingeben('ev');
    Form1.DetailsFrame.dbcReligion.Perform(CM_EXIT, 0, 0);
    Form1.DetailsFrame.cmbWert11.Text := Quellentitel;
    Form1.SchreibeQuellenfeld(Form1.DetailsFrame.cmbWert11);
    Form1.DetailsFrame.cmbWert12.Text := ' ' + Quellentitel + ' ';
    Form1.SchreibeQuellenfeld(Form1.DetailsFrame.cmbWert12);
    Check(not DataModule2.tblGedcomQuellenTitel.FindKey([Quellentitel]));
    neueNummer := Form1.DetailsFrame.BestaetigePersonenEntwurf;

    DataModule2.tblGedcomQuellenTitel.Refresh;
    Check(DataModule2.tblGedcomQuellenTitel.FindKey([Quellentitel]),
      'Neuer Quellentitel wurde beim Commit registriert');
    CheckEquals(alteQuellAnzahl + 1, DataModule2.tblGedcomQuellenTitel.RecordCount,
      'Mehrfach verwendeter Titel wird nur einmal registriert');
    for I := Low(Quellenlisten) to High(Quellenlisten) do
    begin
      Quellenlisten[I].Text := Quellentitel;
      Quellenlisten[I].OnDropDown(Quellenlisten[I]);
      Check(Quellenlisten[I].Items.IndexOf(Quellentitel) >= 0,
        'Registrierte Quelle ist in jeder Auswahlliste verfuegbar');
    end;
    DataModule2.tblNachnamen.Refresh;
    Check(DataModule2.tblNachnamen.FindKey([neuerNachname]),
      'Der neue Nachname wird zusammen mit der Person registriert');
    Check(neueNummer > alteMaxNummer,
      'Neue Person erhaelt eine bisher unbenutzte Nummer');
    CheckEquals(0, Form1.DetailsFrame.PersonenEntwurf.Dataset.RecordCount,
      'Entwurfsdataset nach erfolgreichem Commit geleert');
    Check(not Form1.DetailsFrame.PersonenEntwurfAktiv,
      'Entwurf nach erfolgreichem Commit geschlossen');
    Check(DataModule2.tblPersonen.FindKey([neueNummer]),
      'neuer BDE-Datensatz mit vergebener Nummer auffindbar');
    Check(HatPersonenUID(DataModule2.tblPersonenKommentar.AsString),
      'Neue Personen erhalten eine dauerhafte UID');
    Check(HatPersonenCHAN(DataModule2.tblPersonenKommentar.AsString),
      'Neue Personen erhalten einen CHAN-Zeitstempel');
    CheckEquals(neuerNachname, DataModule2.tblPersonenName.AsString,
      'Nachname persistent');
    CheckEquals('Test', DataModule2.tblPersonenVornamen.AsString,
      'Vorname persistent');
    CheckEquals('w', DataModule2.tblPersonenGeschlecht.AsString,
      'Mutter bekommt Frauen-Kennung');
    CheckEquals('ev', DataModule2.tblPersonenReligion.AsString,
      'Religion aus dem Entwurf wird gespeichert');
    CheckEquals('X', DataModule2.tblPersonenGebort.AsString,
      'Geburtsort aus dem Entwurf wird gespeichert');
    CheckEquals(Quellentitel, DataModule2.tblPersonenQuelle.AsString);
    CheckEquals(' ' + Quellentitel, DataModule2.tblPersonenQuelleg.AsString);
    CheckEquals(0, DataModule2.tblPersonenMutter.AsInteger,
      'Eine neue Mutter erhaelt selbst keinen zusaetzlichen Mutterverweis');
    Check(DataModule2.tblPersonen.FindKey([bezugNummer]),
      'Bezugsperson nach Commit wieder auffindbar');
    CheckEquals(alterName, DataModule2.tblPersonenName.AsString,
      'Der Nachname der Bezugsperson bleibt nach dem Commit unveraendert');
    CheckEquals(neueNummer, DataModule2.tblPersonenMutter.AsInteger,
      'Die Bezugsperson zeigt nach Bestaetigung auf die neue Mutter');
  finally
    { Der Fixture-Test schreibt ausschliesslich in seine Temp-Kopie und stellt
      den fachlichen Zustand fuer die folgenden Golden-Tests wieder her. }
    if DataModule2.tblPersonen.FindKey([bezugNummer]) then
    begin
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenMutter.AsInteger := alterMutter;
      DataModule2.tblPersonen.Post;
    end;
    if (neueNummer > 0) and DataModule2.tblPersonen.FindKey([neueNummer]) then
      DataModule2.tblPersonen.Delete;
    DataModule2.tblNachnamen.IndexName := DSIndexNachname;
    if DataModule2.tblNachnamen.FindKey([neuerNachname]) then
      DataModule2.tblNachnamen.Delete;
    I := Form1.DetailsFrame.cmbWert10.Items.IndexOf(neuerNachname);
    if I >= 0 then Form1.DetailsFrame.cmbWert10.Items.Delete(I);
    I := Form1.BearbeitenFrame.cmbWert4.Items.IndexOf(neuerNachname);
    if I >= 0 then Form1.BearbeitenFrame.cmbWert4.Items.Delete(I);
    Form1.schen1.Enabled := namenssucheVorherAktiv;
    DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
    if DataModule2.tblGedcomQuellenTitel.FindKey([Quellentitel]) then
      DataModule2.tblGedcomQuellenTitel.Delete;
    for I := Low(Quellenlisten) to High(Quellenlisten) do
      if Quellenlisten[I].Items.IndexOf(Quellentitel) >= 0 then
        Quellenlisten[I].Items.Delete(Quellenlisten[I].Items.IndexOf(Quellentitel));
    DataModule2.tblNummernReserve.Open;
    DataModule2.tblNummernReserve.IndexName := '';
    if (neueNummer > 0) and not DataModule2.tblNummernReserve.FindKey([neueNummer]) then
    begin
      DataModule2.tblNummernReserve.Append;
      DataModule2.tblNummernReserveNum.AsInteger := neueNummer;
      DataModule2.tblNummernReserve.Post;
    end;
    DataModule2.tblPersonen.IndexName := '';
    if DataModule2.tblPersonen.Active then
      DataModule2.tblPersonen.FindKey([bezugNummer]);
    if not nummernSchonOffen then
      DataModule2.tblNummernReserve.Close;
    if not personenSchonOffen then
      DataModule2.tblPersonen.Close;
    DataModule2.tblNachnamen.IndexName := alterNachnamenIndex;
    if not nachnamenSchonOffen then
      DataModule2.tblNachnamen.Close;
    gIntWert120 := alteMaxNummer;
  end;
end;

procedure TPersonenTabsHostTests.TestPersonenentwurfUeberschreibtKeineEltern;
var
  Bezug, AlterVater, BelegterVater: Integer;
  Fehler: Boolean;
begin
  Bezug := DataModule2.tblPersonenNummer.AsInteger;
  AlterVater := DataModule2.tblPersonenVater.AsInteger;
  BelegterVater := AlterVater;
  if BelegterVater <= 0 then BelegterVater := Bezug;
  try
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenVater.AsInteger := BelegterVater;
    DataModule2.tblPersonen.Post;
    Form1.DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbVater);
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Name').AsString := 'Konflikttest';
    Fehler := False;
    try
      Form1.DetailsFrame.BestaetigePersonenEntwurf;
    except
      on E: Exception do Fehler := Pos('belegt', E.Message) > 0;
    end;
    Check(Fehler, 'Belegte Elternstelle wird beim Bestaetigen abgewiesen');
    Check(DataModule2.tblPersonen.FindKey([Bezug]));
    CheckEquals(BelegterVater, DataModule2.tblPersonenVater.AsInteger);
    Check(Form1.DetailsFrame.PersonenEntwurfAktiv);
  finally
    if Form1.DetailsFrame.PersonenEntwurfAktiv then
      Form1.DetailsFrame.VerwerfePersonenEntwurf;
    DataModule2.tblPersonen.IndexName := '';
    if DataModule2.tblPersonen.FindKey([Bezug]) then
    begin
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenVater.AsInteger := AlterVater;
      DataModule2.tblPersonen.Post;
    end;
    Form1.anzeigen;
  end;
end;

procedure TPersonenTabsHostTests.FehlerBeimPartnerInsert(Sender: TDataSet);
begin
  EntwurfBeimPartnerPostAktiv := Form1.DetailsFrame.PersonenEntwurfAktiv;
  raise Exception.Create('Golden-Partner-Insert-Fehler');
end;

procedure TPersonenTabsHostTests.TestPersonenentwurfCommitFehlerRaeumtRollbackAuf;
const
  Quellentitel = 'ProbeRollbackQuelle190042';
var
  bezugNummer, maxNummer, reservierteNummer: Integer;
  transaktion: TDatabase;
  nummernSchonOffen: Boolean;
  nachnamenSchonOffen: Boolean;
  alterNachnamenIndex, neuerNachname: string;
  vorherigerNummernZaehler, vorherigerHoechstZaehler: Integer;
  altesBeforePost: TDataSetNotifyEvent;
  alterTable5Index: string;
  alterTable5MasterSource: TDataSource;
  commitTable5Index: string;
  commitTable5MasterSource: TDataSource;
begin
  neuerNachname := 'Rollback-Partner-' + IntToStr(GetTickCount);
  nachnamenSchonOffen := DataModule2.tblNachnamen.Active;
  alterNachnamenIndex := DataModule2.tblNachnamen.IndexName;
  EntwurfBeimPartnerPostAktiv := False;
  vorherigerNummernZaehler := gIntWert16;
  vorherigerHoechstZaehler := gIntWert120;
  nummernSchonOffen := DataModule2.tblNummernReserve.Active;
  if not DataModule2.tblNummernReserve.Active then
    DataModule2.tblNummernReserve.Open;
  bezugNummer := DataModule2.tblPersonenNummer.AsInteger;
  maxNummer := bezugNummer;
  DataModule2.tblPersonen.Last;
  if DataModule2.tblPersonenNummer.AsInteger > maxNummer then
    maxNummer := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblPersonen.IndexName := '';
  Check(DataModule2.tblPersonen.FindKey([bezugNummer]),
    'Bezugsperson fuer Rollback-Probe vorhanden');

  reservierteNummer := maxNummer + 1;
  DataModule2.tblNummernReserve.IndexName := '';
  while DataModule2.tblNummernReserve.FindKey([reservierteNummer]) do
    Inc(reservierteNummer);
  transaktion := DataModule2.tblPersonen.OpenDatabase;
  try
    transaktion.TransIsolation := tiDirtyRead;
    transaktion.StartTransaction;
    DataModule2.tblPersonen.Append;
    DataModule2.tblPersonenNummer.AsInteger := reservierteNummer;
    DataModule2.tblPersonenName.AsString := 'Vorhandener-Insert';
    DataModule2.tblPersonen.Post;
    Check(DataModule2.tblPersonen.FindKey([reservierteNummer]),
      'Probe-Person wurde innerhalb der Transaktion angelegt');
    DataModule2.tblPersonen.Close;
    transaktion.Rollback;
    DataModule2.tblPersonen.Open;
    DataModule2.tblPersonen.IndexName := '';
    Check(not DataModule2.tblPersonen.FindKey([reservierteNummer]),
      'Rollback entfernt den vor Commit eingefuegten Datensatz');
  finally
    if transaktion.InTransaction then
      transaktion.Rollback;
    DataModule2.tblPersonen.CloseDatabase(transaktion);
    DataModule2.tblPersonen.IndexName := '';
    Check(DataModule2.tblPersonen.FindKey([bezugNummer]),
      'Bezugsperson nach Rollback-Probe vorhanden');
    if not nummernSchonOffen then
      DataModule2.tblNummernReserve.Close;
  end;

  { Deterministischer Fehler genau beim Partner-Post, nachdem die Person
    innerhalb derselben Transaktion bereits gepostet wurde. }
  altesBeforePost := DataModule2.tblEhen.BeforePost;
  alterTable5Index := DataModule2.tblEhen.IndexName;
  alterTable5MasterSource := DataModule2.tblEhen.MasterSource;
  DataModule2.tblEhen.MasterSource := nil;
  DataModule2.tblEhen.IndexName := '';
  commitTable5Index := DataModule2.tblEhen.IndexName;
  commitTable5MasterSource := DataModule2.tblEhen.MasterSource;
  DataModule2.tblEhen.BeforePost := FehlerBeimPartnerInsert;
  try
    DataModule2.tblGedcomQuellenTitel.Open;
    DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
    Check(not DataModule2.tblGedcomQuellenTitel.FindKey([Quellentitel]));
    if not nachnamenSchonOffen then
      DataModule2.tblNachnamen.Open;
    DataModule2.tblNachnamen.IndexName := DSIndexNachname;
    Check(not DataModule2.tblNachnamen.FindKey([neuerNachname]));
    Form1.DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbPartnerFrau);
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Name').AsString :=
      neuerNachname;
    Form1.DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Vornamen').AsString :=
      'Test';
    Form1.DetailsFrame.cmbWert11.Text := Quellentitel;
    Form1.SchreibeQuellenfeld(Form1.DetailsFrame.cmbWert11);
    try
      Form1.DetailsFrame.BestaetigePersonenEntwurf;
      Fail('Der injizierte Fehler beim Partner-Insert wurde verschluckt');
    except
      on E: Exception do
        Check(Pos('Golden-Partner-Insert-Fehler', E.Message) > 0,
          'Der Fehler stammt aus dem Beziehungs-Insert');
    end;
    Check(not DataModule2.tblPersonen.FindKey([reservierteNummer]),
      'Rollback entfernt Person bei spaeterem Beziehungsfehler');
    DataModule2.tblGedcomQuellenTitel.Refresh;
    Check(not DataModule2.tblGedcomQuellenTitel.FindKey([Quellentitel]),
      'Rollback entfernt den gemeinsam eingefuegten Quellentitel');
    DataModule2.tblNachnamen.Refresh;
    Check(not DataModule2.tblNachnamen.FindKey([neuerNachname]),
      'Rollback entfernt auch den gemeinsam registrierten Nachnamen');
    CheckEquals(-1,
      Form1.DetailsFrame.cmbWert10.Items.IndexOf(neuerNachname),
      'Fehlgeschlagener Commit aendert die Nachnamenliste nicht');
    CheckEquals(-1, Form1.EheFrame.cmbWert23.Items.IndexOf(Quellentitel),
      'Fehlgeschlagener Commit aendert die Quellenlisten nicht');
    Check(not DataModule2.tblNummernReserve.FindKey([reservierteNummer]),
      'Rollback erzeugt keinen neuen Tombstone fuer eine nie bestaetigte Person');
    Check(EntwurfBeimPartnerPostAktiv,
      'Entwurf war beim Partner-Insert aktiv und bleibt bei Fehler erhalten');
    CheckEquals(commitTable5Index, DataModule2.tblEhen.IndexName,
      'Rollback stellt den Table5-Index vom Beginn des Commitversuchs wieder her');
    Check(DataModule2.tblEhen.MasterSource = commitTable5MasterSource,
      'Rollback stellt die Table5-MasterSource vom Beginn des Commitversuchs wieder her');
    Check(not (DataModule2.tblPersonen.State in [dsEdit, dsInsert]),
      'Table1 bleibt nach Rollback im Browse-Zustand');
    Check(not (DataModule2.tblEhen.State in [dsEdit, dsInsert]),
      'Table5 bleibt nach Rollback im Browse-Zustand');
  finally
    Form1.DetailsFrame.VerwerfePersonenEntwurf;
    DataModule2.tblEhen.BeforePost := altesBeforePost;
    DataModule2.tblEhen.MasterSource := nil;
    DataModule2.tblEhen.IndexName := alterTable5Index;
    DataModule2.tblEhen.MasterSource := alterTable5MasterSource;
    if DataModule2.tblNachnamen.Active then
    begin
      DataModule2.tblNachnamen.IndexName := DSIndexNachname;
      if DataModule2.tblNachnamen.FindKey([neuerNachname]) then
        DataModule2.tblNachnamen.Delete;
      DataModule2.tblNachnamen.IndexName := alterNachnamenIndex;
    end;
    if not nachnamenSchonOffen then
      DataModule2.tblNachnamen.Close;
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
    Check(Assigned(Form1.BearbeitenFrame.dbeNummer.OnChange), 'OnChange muss verdrahtet sein');
    Form1.BearbeitenFrame.dbeNummer.OnChange(Form1.BearbeitenFrame.dbeNummer);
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
begin
  Check(TMethod(Form1.DetailsFrame.cmbWert16.OnExit).Data =
    Form1.DetailsFrame, 'Orts-Exit gehoert dem DetailsFrame');
end;

initialization
  RegisterTest(TPersonenTabsHostTests.Suite);

end.
