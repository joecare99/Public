unit AHNDetails;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ Oberflaeche des Tabs "Details". Die normale Personenansicht verwendet eine
  lokale DataSource auf dem vorhandenen Table1. Neue Personen werden in einem
  fluechtigen, getrennten Entwurfs-DataSet erfasst; BDE-Schreibzugriffe bleiben
  ausserhalb des Frames. }

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, ExtCtrls, DB, DBCtrls,
  Dialogs,
  AHNPersonenEntwurfVM, AHNEheEntwurfVM, AHNCodeCombo, AHNTextHint,
  AHNVirtuelleEditoren,
  AHNPersonenReferenzEdit,
  AHNWinModel, AHNEheDaten, AHNPersonenDaten, AHNFamilienVerknuepfungVertrag;

type
  TDetailsFrame = class(TFrame)
  private
    FPersonenEntwurf: TPersonenEntwurfViewModel;
    FEheEntwurf: TEheEntwurfViewModel;
    FEheEntwurfQuelle: TDataSource;
    FBeimEheEntwurfSynchronisieren: Boolean;
    FWochentagAbfrage: TPersonenWochentagAbfrage;
    FBerufRegistrieren: TBerufRegistrieren;
    FVornamenVerlassen: TPersonenVornamenVerlassen;
    FQuellenfeldVerlassen: TNotifyEvent;
    FNameOderOrtVerlassen: TNotifyEvent;
    FOrtsfeldBetreten: TNotifyEvent;
    FEheortVerlassen: TNotifyEvent;
    FOnPersonenEntwurfBeendet: TNotifyEvent;
    FZuletztErzeugtePersonenNummer: Integer;
    procedure SetzeGebundeneFelder(AQuelle: TDataSource);
    procedure InitialisierePersonenentwurfsnamen;
    procedure PersonenDatumJahrVerlassen(Sender: TObject);
    procedure EheDatumJahrVerlassen(Sender: TObject);
    procedure VerbindungsartGeaendert(Sender: TObject);
    procedure VerbindungsartVerlassen(Sender: TObject);
    procedure EheEntwurfsFeldGeaendert(Sender: TObject);
    procedure SpeichereEheEntwurfsFeld(Sender: TObject);
    procedure SynchronisiereEheEntwurfsFelder;
    procedure GeschlechtVerlassen(Sender: TObject);
    procedure BerufVerlassen(Sender: TObject);
    procedure VornamenVerlassen(Sender: TObject);
    procedure QuellenfeldVerlassen(Sender: TObject);
    procedure NameOderOrtVerlassen(Sender: TObject);
    procedure OrtsfeldBetreten(Sender: TObject);
    procedure EheEntwurfsortVerlassen(Sender: TObject);
    procedure PruefeDatum(const ATag, AMonat, AJahr: string);
  published
    dscDetailsPerson: TDataSource;
    dscPersonenEntwurf: TDataSource;
    btnPersonBestaetigen: TButton;
    btnPersonAbbrechen: TButton;
    lblKindvon: TLabel; //494
    lblNr: TLabel; //498
    lblID: TLabel; //4A0
    lblUID: TPersonenUIDLabel;
    lblName: TLabel; //4A4
    lblVornamen: TLabel; //4A8
    lblBeruf: TLabel; //4AC
    lblGeschlecht: TLabel; //4B0
    lblLebtein: TLabel; //4B4
    lblGeb: TLabel; //4B8
    lblGet: TLabel; //4BC
    lblTaufp: TLabel; //4C0
    lblGest: TLabel; //4C4
    lblTU: TLabel; //4C8
    lblBest: TLabel; //4CC
    lblWochentagBeerdigung: TLabel; //520
    lblWochentagTod: TLabel; //524
    lblWochentagTaufe: TLabel; //528
    lblWochentagGeburt: TLabel; //52C
    lblAndereNamensschreibweisen: TLabel; //534
    lblFamilienname: TLabel;
    shpAKAWarnung: TShape;
    shpFamiliennameWarnung: TShape;
    lblHeirat: TLabel; //538
    lblKirchlich: TLabel; //53C
    lblTrauzeugen: TLabel; //540
    lblStandesamt: TLabel; //544
    lblTrauzeugen2: TLabel; //548
    lblScheidTrenn: TLabel; //54C
    shpWert4: TShape; //55C
    shpWert5: TShape; //560
    dbtNummer: TDBText; //594
    lblBekenntnis: TLabel; //60C
    lblQuellen: TLabel; //51C
    lblRufname: TLabel; //9B0
    lblTitel: TLabel;
    dbeTitel: TPersonenTitelEdit;
    edtWert32: TEdit; //518
    dbeIDNR: TTextHintDBEdit; //49C
    dbeBegtag: TDatumTagComboBox; //4D0
    dbeBegmonat: TTextHintDBEdit; //4D4
    dbeBegjahr: TTextHintDBEdit; //4D8
    dbeTodesurs: TTextHintDBEdit; //4DC
    dbeStjahr: TTextHintDBEdit; //4E0
    dbeStmonat: TTextHintDBEdit; //4E4
    dbeSttag: TDatumTagComboBox; //4E8
    dbeTaufpat: TPersonenReferenzEdit; //4EC
    dbeTauftag: TDatumTagComboBox; //4F0
    dbeTaufmonat: TTextHintDBEdit; //4F4
    dbeTaufjahr: TTextHintDBEdit; //4F8
    dbeGebjahr: TTextHintDBEdit; //4FC
    dbeGebmonat: TTextHintDBEdit; //500
    dbeGebtag: TDatumTagComboBox; //504
    dbeLebensort: TTextHintDBComboBox; //508
    dbeGeschlecht: TGeschlechtComboBox; //50C
    dbcReligion: TReligionComboBox; //510
    dbcLebt: TDBCheckBox; //514
    dbeNamex: TPersonenAKAEdit; //530
    dbeFamilienname: TPersonenFamiliennameEdit;
    edtWert4: TEdit; //550
    edtWert5: TEdit; //554
    edtWert6: TEdit; //558
    edtWert30: TEdit; //564
    edtWert10: TEdit; //568
    edtWert9: TEdit; //56C
    edtWert8: TEdit; //570
    edtWert31: TEdit; //574
    edtWert13: TEdit; //578
    edtWert14: TEdit; //57C
    edtWert15: TEdit; //580
    panWert1: TPanel; //584
    lblArtderVerbindung: TLabel; //588
    cmbWert5: TComboBox; //598
    dbeBeruf: TTextHintDBEdit; //58C
    dbeVornamen: TTextHintDBEdit; //590
    cmbWert1: TTextHintDBComboBox; //7B8
    cmbWert2: TTextHintDBComboBox; //7BC
    cmbWert3: TTextHintDBComboBox; //7C0
    cmbWert10: TComboBox; //86C
    cmbWert11: TComboBox; //870
    cmbWert12: TComboBox; //874
    cmbWert13: TComboBox; //878
    cmbWert14: TComboBox; //87C
    cmbWert15: TComboBox; //880
    cmbWert16: TTextHintDBComboBox; //884
    cmbWert17: TTextHintDBComboBox; //888
    cmbWert18: TTextHintDBComboBox; //88C
    cmbWert19: TTextHintDBComboBox; //890
    dbeRufname: TTextHintDBEdit; //9B4
    procedure btnPersonBestaetigenClick(Sender: TObject);
    procedure btnPersonAbbrechenClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure BindePersonenDaten(ADataSet: TDataSet);
    procedure ZeigePersonenquellen(const AQuelle, AQuelleGeburt,
      AQuelleTaufe, AQuelleSterben, AQuelleBeerdigung: string);
    procedure AktualisierePersonenquellen;
    procedure AktualisiereLayout(AHorizontalFaktor, AVertikalerFaktor: Double);
    procedure SetzePersonenWochentagAbfrage(
      AAbfrage: TPersonenWochentagAbfrage);
    procedure SetzeBerufRegistrieren(ARegistrieren: TBerufRegistrieren);
    procedure SetzeVornamenVerlassen(
      AVerlassen: TPersonenVornamenVerlassen);
    procedure SetzeQuellenfeldVerlassen(AVerlassen: TNotifyEvent);
    procedure SetzeNameOderOrtVerlassen(AVerlassen: TNotifyEvent);
    procedure SetzeOrtsfeldBetreten(ABetreten: TNotifyEvent);
    procedure SetzeEheortVerlassen(AVerlassen: TNotifyEvent);
    procedure AktualisiereWochentag(ADatum: TAHNPersonenDatum);
    procedure LeereEheEntwurf;
    procedure LeseEheEntwurfswerte(out AWerte: TEheSpiegelwerte);
    procedure SetzeEheEntwurfswerte(const AWerte: TEheSpiegelwerte);
    function LeseElternrolle: TFamilienVerknuepfung;
    property LetztePersonenEntwurfNummer: Integer
      read FZuletztErzeugtePersonenNummer;
    procedure BeginnePersonenEntwurf(AAktuellePersonNummer: Integer;
      ABeziehung: TNeuePersonBeziehung; const AAktuellesGeschlecht: string;
      AVaterNummer, AMutterNummer: Integer);
    function BeginnePersonenEntwurfAusAktuellemBezug(
      ABeziehung: TNeuePersonBeziehung): Boolean;
    procedure VerwerfePersonenEntwurf;
    function ErzeugeBestaetigungsAuftrag: TNeuePersonAuftrag;
    function BestaetigePersonenEntwurf: Integer;
    procedure SetzePersonenEntwurfAktionen(
      const AAktionen: IPersonenEntwurfAktionen);
    procedure PersonenentwurfBestaetigt;
    function PersonenEntwurfAktiv: Boolean;
    property OnPersonenEntwurfBeendet: TNotifyEvent
      read FOnPersonenEntwurfBeendet write FOnPersonenEntwurfBeendet;
    function PersonenEntwurfBeziehung: TNeuePersonBeziehung;
    property PersonenEntwurf: TPersonenEntwurfViewModel read FPersonenEntwurf;
    property EheEntwurf: TEheEntwurfViewModel read FEheEntwurf;
  end;

implementation

uses AHNHelpers, AHNDatenSchema;

{$R ..\Forms\Details.dfm}

function TDetailsFrame.LeseElternrolle: TFamilienVerknuepfung;
begin
  Result := fvKeine;
  if Copy(lblKindvon.Caption, 1, 3) = 'Vat' then
    Result := fvVater
  else if Copy(lblKindvon.Caption, 1, 3) = 'Mut' then
    Result := fvMutter;
end;

procedure TDetailsFrame.LeseEheEntwurfswerte(out AWerte: TEheSpiegelwerte);
begin
  FEheEntwurf.LeseWerte(AWerte);
end;

procedure TDetailsFrame.SetzeEheEntwurfswerte(
  const AWerte: TEheSpiegelwerte);
begin
  FEheEntwurf.SetzeWerte(AWerte);
  SynchronisiereEheEntwurfsFelder;
end;

constructor TDetailsFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FPersonenEntwurf := TPersonenEntwurfViewModel.Create(Self);
  dscPersonenEntwurf.DataSet := FPersonenEntwurf.Dataset;
  FEheEntwurf := TEheEntwurfViewModel.Create;
  FEheEntwurfQuelle := TDataSource.Create(nil);
  FEheEntwurfQuelle.DataSet := FEheEntwurf.Dataset;
  cmbWert1.DataSource := FEheEntwurfQuelle;
  cmbWert2.DataSource := FEheEntwurfQuelle;
  cmbWert3.DataSource := FEheEntwurfQuelle;
  edtWert4.OnChange := EheEntwurfsFeldGeaendert;
  edtWert5.OnChange := EheEntwurfsFeldGeaendert;
  edtWert6.OnChange := EheEntwurfsFeldGeaendert;
  edtWert30.OnChange := EheEntwurfsFeldGeaendert;
  edtWert8.OnChange := EheEntwurfsFeldGeaendert;
  edtWert9.OnChange := EheEntwurfsFeldGeaendert;
  edtWert10.OnChange := EheEntwurfsFeldGeaendert;
  edtWert31.OnChange := EheEntwurfsFeldGeaendert;
  edtWert15.OnChange := EheEntwurfsFeldGeaendert;
  edtWert14.OnChange := EheEntwurfsFeldGeaendert;
  edtWert13.OnChange := EheEntwurfsFeldGeaendert;
  dbeGebjahr.OnExit := PersonenDatumJahrVerlassen;
  dbeTaufjahr.OnExit := PersonenDatumJahrVerlassen;
  dbeStjahr.OnExit := PersonenDatumJahrVerlassen;
  dbeBegjahr.OnExit := PersonenDatumJahrVerlassen;
  edtWert6.OnExit := EheDatumJahrVerlassen;
  edtWert10.OnExit := EheDatumJahrVerlassen;
  edtWert13.OnExit := EheDatumJahrVerlassen;
  cmbWert5.OnChange := VerbindungsartGeaendert;
  cmbWert5.OnExit := VerbindungsartVerlassen;
  dbeGeschlecht.OnExit := GeschlechtVerlassen;
  dbeLebensort.OnEnter := OrtsfeldBetreten;
  dbeLebensort.OnExit := NameOderOrtVerlassen;
  dbeBeruf.OnExit := BerufVerlassen;
  dbeRufname.OnExit := BerufVerlassen;
  dbeVornamen.OnExit := VornamenVerlassen;
  cmbWert11.OnExit := QuellenfeldVerlassen;
  cmbWert12.OnExit := QuellenfeldVerlassen;
  cmbWert13.OnExit := QuellenfeldVerlassen;
  cmbWert14.OnExit := QuellenfeldVerlassen;
  cmbWert15.OnExit := QuellenfeldVerlassen;
  cmbWert10.OnExit := NameOderOrtVerlassen;
  cmbWert16.OnExit := NameOderOrtVerlassen;
  cmbWert17.OnExit := NameOderOrtVerlassen;
  cmbWert18.OnExit := NameOderOrtVerlassen;
  cmbWert19.OnExit := NameOderOrtVerlassen;
  cmbWert16.OnEnter := OrtsfeldBetreten;
  cmbWert17.OnEnter := OrtsfeldBetreten;
  cmbWert18.OnEnter := OrtsfeldBetreten;
  cmbWert19.OnEnter := OrtsfeldBetreten;
  cmbWert1.OnExit := EheEntwurfsortVerlassen;
  cmbWert2.OnExit := EheEntwurfsortVerlassen;
  cmbWert3.OnExit := EheEntwurfsortVerlassen;
end;

procedure TDetailsFrame.LeereEheEntwurf;
begin
  FEheEntwurf.Leeren;
  SynchronisiereEheEntwurfsFelder;
end;

destructor TDetailsFrame.Destroy;
var
  EheQuelle: TDataSource;
  EheEntwurf: TEheEntwurfViewModel;
begin
  dscPersonenEntwurf.DataSet := nil;
  FPersonenEntwurf := nil;
  EheQuelle := FEheEntwurfQuelle;
  FEheEntwurfQuelle := nil;
  EheEntwurf := FEheEntwurf;
  FEheEntwurf := nil;
  try
    inherited Destroy;
  finally
    EheQuelle.DataSet := nil;
    EheQuelle.Free;
    EheEntwurf.Free;
  end;
end;

procedure TDetailsFrame.BeginnePersonenEntwurf(AAktuellePersonNummer: Integer;
  ABeziehung: TNeuePersonBeziehung; const AAktuellesGeschlecht: string;
  AVaterNummer, AMutterNummer: Integer);
begin
  LeereEheEntwurf;
  FZuletztErzeugtePersonenNummer := 0;
  FPersonenEntwurf.BeginneEntwurf(AAktuellePersonNummer, ABeziehung,
    AAktuellesGeschlecht, AVaterNummer, AMutterNummer);
  if ABeziehung = npbAllgemein then
  begin
    FPersonenEntwurf.SetzePersonenname('');
    cmbWert10.Text := '';
  end
  else
    InitialisierePersonenentwurfsnamen;
  SetzeGebundeneFelder(dscPersonenEntwurf);
  btnPersonBestaetigen.Visible := True;
  btnPersonAbbrechen.Visible := True;
end;

procedure TDetailsFrame.VerwerfePersonenEntwurf;
begin
  if (dscDetailsPerson.DataSet <> nil) and dscDetailsPerson.DataSet.Active then
    SetzeGebundeneFelder(dscDetailsPerson)
  else
    SetzeGebundeneFelder(nil);
  FPersonenEntwurf.VerwerfeEntwurf;
  FZuletztErzeugtePersonenNummer := 0;
  LeereEheEntwurf;
  btnPersonBestaetigen.Visible := False;
  btnPersonAbbrechen.Visible := False;
  if Assigned(FOnPersonenEntwurfBeendet) and
    not (csDestroying in ComponentState) then
    FOnPersonenEntwurfBeendet(Self);
end;

function TDetailsFrame.ErzeugeBestaetigungsAuftrag: TNeuePersonAuftrag;
begin
  Result := FPersonenEntwurf.ErzeugeBestaetigungsAuftrag;
end;

function TDetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(
  ABeziehung: TNeuePersonBeziehung): Boolean;
begin
  LeereEheEntwurf;
  Result := FPersonenEntwurf.BeginneEntwurfAusAktuellemBezug(ABeziehung);
  if Result then
    InitialisierePersonenentwurfsnamen;
  SetzeGebundeneFelder(dscPersonenEntwurf);
  btnPersonBestaetigen.Visible := True;
  btnPersonAbbrechen.Visible := True;
end;

procedure TDetailsFrame.InitialisierePersonenentwurfsnamen;
var
  daten: TDataSet;
  feld: TField;
  name: string;
begin
  name := '';
  daten := dscDetailsPerson.DataSet;
  if (daten <> nil) and daten.Active and not daten.IsEmpty then
  begin
    feld := daten.FindField('Name');
    if feld <> nil then
      name := feld.AsString;
  end;
  FPersonenEntwurf.SetzePersonenname(name);
  cmbWert10.Text := name;
end;

function TDetailsFrame.BestaetigePersonenEntwurf: Integer;
begin
  Result := FPersonenEntwurf.Bestaetigen;
  FZuletztErzeugtePersonenNummer := Result;
  if (dscDetailsPerson.DataSet <> nil) and dscDetailsPerson.DataSet.Active then
    SetzeGebundeneFelder(dscDetailsPerson)
  else
    SetzeGebundeneFelder(nil);
  btnPersonBestaetigen.Visible := False;
  btnPersonAbbrechen.Visible := False;
  if Assigned(FOnPersonenEntwurfBeendet) and
    not (csDestroying in ComponentState) then
    FOnPersonenEntwurfBeendet(Self);
end;

procedure TDetailsFrame.SetzePersonenEntwurfAktionen(
  const AAktionen: IPersonenEntwurfAktionen);
begin
  FPersonenEntwurf.SetzeAktionen(AAktionen);
end;

procedure TDetailsFrame.btnPersonBestaetigenClick(Sender: TObject);
begin
  try
    if PersonenEntwurfAktiv then
      BestaetigePersonenEntwurf;
  except
    on E: Exception do
      MessageDlg(E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TDetailsFrame.btnPersonAbbrechenClick(Sender: TObject);
begin
  if not PersonenEntwurfAktiv then
    Exit;
  VerwerfePersonenEntwurf;
end;

procedure TDetailsFrame.PersonenentwurfBestaetigt;
begin
  if (dscDetailsPerson.DataSet <> nil) and dscDetailsPerson.DataSet.Active then
    SetzeGebundeneFelder(dscDetailsPerson)
  else
    SetzeGebundeneFelder(nil);
  FPersonenEntwurf.BestaetigungAbgeschlossen;
end;

function TDetailsFrame.PersonenEntwurfAktiv: Boolean;
begin
  Result := FPersonenEntwurf.Status = pesErfassung;
end;

function TDetailsFrame.PersonenEntwurfBeziehung: TNeuePersonBeziehung;
begin
  Result := FPersonenEntwurf.Beziehung;
end;

procedure TDetailsFrame.BindePersonenDaten(ADataSet: TDataSet);
begin
  dscDetailsPerson.DataSet := ADataSet;
  SetzeGebundeneFelder(dscDetailsPerson);
end;

procedure TDetailsFrame.ZeigePersonenquellen(const AQuelle, AQuelleGeburt,
  AQuelleTaufe, AQuelleSterben, AQuelleBeerdigung: string);
begin
  cmbWert11.Text := AQuelle;
  cmbWert12.Text := AQuelleGeburt;
  cmbWert13.Text := AQuelleTaufe;
  cmbWert14.Text := AQuelleSterben;
  cmbWert15.Text := AQuelleBeerdigung;
end;

procedure TDetailsFrame.SetzePersonenWochentagAbfrage(
  AAbfrage: TPersonenWochentagAbfrage);
begin
  FWochentagAbfrage := AAbfrage;
end;

procedure TDetailsFrame.AktualisiereWochentag(ADatum: TAHNPersonenDatum);
var
  Text: string;
begin
  Text := '';
  if Assigned(FWochentagAbfrage) then
    Text := FWochentagAbfrage(ADatum);
  if Text = '' then
    Text := '---';
  case ADatum of
    apdGeburt: lblWochentagGeburt.Caption := Text;
    apdTaufe: lblWochentagTaufe.Caption := Text;
    apdTod: lblWochentagTod.Caption := Text;
    apdBeerdigung: lblWochentagBeerdigung.Caption := Text;
  end;
end;

procedure TDetailsFrame.PruefeDatum(const ATag, AMonat, AJahr: string);
var
  Meldung: string;
begin
  Meldung := DatumPruefMeldung(ATag, AMonat, AJahr);
  if Meldung <> '' then
    ShowMessage(Meldung);
end;

procedure TDetailsFrame.PersonenDatumJahrVerlassen(Sender: TObject);
var
  Datum: TAHNPersonenDatum;
begin
  if Sender = dbeGebjahr then
  begin
    Datum := apdGeburt;
  end
  else if Sender = dbeTaufjahr then
  begin
    Datum := apdTaufe;
  end
  else if Sender = dbeStjahr then
  begin
    Datum := apdTod;
  end
  else if Sender = dbeBegjahr then
  begin
    Datum := apdBeerdigung;
  end
  else
    Exit;
  AktualisiereWochentag(Datum);
  if Datum = apdGeburt then
    PruefeDatum(dbeGebtag.Text, dbeGebmonat.Text, dbeGebjahr.Text)
  else if Datum = apdTaufe then
    PruefeDatum(dbeTauftag.Text, dbeTaufmonat.Text, dbeTaufjahr.Text)
  else if Datum = apdTod then
    PruefeDatum(dbeSttag.Text, dbeStmonat.Text, dbeStjahr.Text)
  else
    PruefeDatum(dbeBegtag.Text, dbeBegmonat.Text, dbeBegjahr.Text);
end;

procedure TDetailsFrame.EheDatumJahrVerlassen(Sender: TObject);
begin
  if Sender = edtWert6 then
    PruefeDatum(edtWert4.Text, edtWert5.Text, edtWert6.Text)
  else if Sender = edtWert10 then
    PruefeDatum(edtWert8.Text, edtWert9.Text, edtWert10.Text)
  else if Sender = edtWert13 then
    PruefeDatum(edtWert15.Text, edtWert14.Text, edtWert13.Text);
end;

procedure TDetailsFrame.VerbindungsartGeaendert(Sender: TObject);
begin
  if FBeimEheEntwurfSynchronisieren then Exit;
  SpeichereEheEntwurfsFeld(Sender);
  if edtWert4.Visible and (Parent <> nil) and Parent.HandleAllocated and
    edtWert4.CanFocus then
    edtWert4.SetFocus;
end;

procedure TDetailsFrame.EheEntwurfsFeldGeaendert(Sender: TObject);
begin
  SpeichereEheEntwurfsFeld(Sender);
end;

procedure TDetailsFrame.SpeichereEheEntwurfsFeld(Sender: TObject);
var
  Feldname, Wert: string;
begin
  if FBeimEheEntwurfSynchronisieren then Exit;
  if Sender = edtWert4 then begin Feldname := 'Htag'; Wert := edtWert4.Text end
  else if Sender = edtWert5 then begin Feldname := 'Hmonat'; Wert := edtWert5.Text end
  else if Sender = edtWert6 then begin Feldname := 'Hjahr'; Wert := edtWert6.Text end
  else if Sender = edtWert30 then begin Feldname := 'Trauz'; Wert := edtWert30.Text end
  else if Sender = edtWert8 then begin Feldname := 'Satag'; Wert := edtWert8.Text end
  else if Sender = edtWert9 then begin Feldname := 'Samonat'; Wert := edtWert9.Text end
  else if Sender = edtWert10 then begin Feldname := 'Sajahr'; Wert := edtWert10.Text end
  else if Sender = edtWert31 then begin Feldname := 'Satrauz'; Wert := edtWert31.Text end
  else if Sender = edtWert15 then begin Feldname := 'Schtag'; Wert := edtWert15.Text end
  else if Sender = edtWert14 then begin Feldname := 'Schmonat'; Wert := edtWert14.Text end
  else if Sender = edtWert13 then begin Feldname := 'Schjahr'; Wert := edtWert13.Text end
  else if Sender = cmbWert5 then begin Feldname := 'Verbind'; Wert := cmbWert5.Text end
  else
    raise EInvalidOperation.Create(
      'Unbekanntes Ehe-Entwurfsfeld kann nicht gespeichert werden.');

  FBeimEheEntwurfSynchronisieren := True;
  try
    FEheEntwurf.SchreibeFeld(Feldname, Wert);
  finally
    FBeimEheEntwurfSynchronisieren := False;
  end;
end;

procedure TDetailsFrame.SynchronisiereEheEntwurfsFelder;
begin
  if not FEheEntwurf.Dataset.Active or FEheEntwurf.Dataset.IsEmpty then
    raise EDatabaseError.Create('Die Ehe-Entwurfsdaten sind nicht verfuegbar.');
  FBeimEheEntwurfSynchronisieren := True;
  try
    cmbWert5.Text := FEheEntwurf.Dataset.FieldByName('Verbind').AsString;
    edtWert4.Text := FEheEntwurf.Dataset.FieldByName('Htag').AsString;
    edtWert5.Text := FEheEntwurf.Dataset.FieldByName('Hmonat').AsString;
    edtWert6.Text := FEheEntwurf.Dataset.FieldByName('Hjahr').AsString;
    edtWert30.Text := FEheEntwurf.Dataset.FieldByName('Trauz').AsString;
    edtWert8.Text := FEheEntwurf.Dataset.FieldByName('Satag').AsString;
    edtWert9.Text := FEheEntwurf.Dataset.FieldByName('Samonat').AsString;
    edtWert10.Text := FEheEntwurf.Dataset.FieldByName('Sajahr').AsString;
    edtWert31.Text := FEheEntwurf.Dataset.FieldByName('Satrauz').AsString;
    edtWert15.Text := FEheEntwurf.Dataset.FieldByName('Schtag').AsString;
    edtWert14.Text := FEheEntwurf.Dataset.FieldByName('Schmonat').AsString;
    edtWert13.Text := FEheEntwurf.Dataset.FieldByName('Schjahr').AsString;
  finally
    FBeimEheEntwurfSynchronisieren := False;
  end;
end;

procedure TDetailsFrame.VerbindungsartVerlassen(Sender: TObject);
var
  s: AnsiString;
begin
  s := cmbWert5.Text;
  if Pos('heschl', s) > 0 then
    cmbWert5.Text := 'Eheschliessung';
  s := cmbWert5.Text;
  if Pos('dere Bez', s) > 0 then
    cmbWert5.Text := 'andere Beziehung';
end;

procedure TDetailsFrame.GeschlechtVerlassen(Sender: TObject);
begin
  if (dbeGeschlecht.Text <> '') and
     ((Length(dbeGeschlecht.Text) <> 1) or
      (Pos(UpperCase(dbeGeschlecht.Text), 'MWDX') = 0)) then
    ShowMessage('Geschlecht: ' + dbeGeschlecht.Text + '  Okay ?');
end;

procedure TDetailsFrame.SetzeBerufRegistrieren(
  ARegistrieren: TBerufRegistrieren);
begin
  FBerufRegistrieren := ARegistrieren;
end;

procedure TDetailsFrame.BerufVerlassen(Sender: TObject);
begin
  if not Assigned(FBerufRegistrieren) then
    raise EInvalidOperation.Create('Berufsregistrierung nicht initialisiert');
  FBerufRegistrieren(dbeBeruf.Text);
end;

procedure TDetailsFrame.SetzeVornamenVerlassen(
  AVerlassen: TPersonenVornamenVerlassen);
begin
  FVornamenVerlassen := AVerlassen;
end;

procedure TDetailsFrame.VornamenVerlassen(Sender: TObject);
begin
  if not Assigned(FVornamenVerlassen) then
    raise EInvalidOperation.Create('Vornamenaktion nicht initialisiert');
  FVornamenVerlassen(dbeVornamen.Text, PersonenEntwurfAktiv);
end;

procedure TDetailsFrame.SetzeQuellenfeldVerlassen(AVerlassen: TNotifyEvent);
begin
  FQuellenfeldVerlassen := AVerlassen;
end;

procedure TDetailsFrame.QuellenfeldVerlassen(Sender: TObject);
begin
  if not Assigned(FQuellenfeldVerlassen) then
    raise EInvalidOperation.Create('Quellenfeldaktion nicht initialisiert');
  FQuellenfeldVerlassen(Sender);
end;

procedure TDetailsFrame.SetzeNameOderOrtVerlassen(AVerlassen: TNotifyEvent);
begin
  FNameOderOrtVerlassen := AVerlassen;
end;

procedure TDetailsFrame.NameOderOrtVerlassen(Sender: TObject);
begin
  if not Assigned(FNameOderOrtVerlassen) then
    raise EInvalidOperation.Create('Namens-/Ortsaktion nicht initialisiert');
  FNameOderOrtVerlassen(Sender);
end;

procedure TDetailsFrame.SetzeOrtsfeldBetreten(ABetreten: TNotifyEvent);
begin
  FOrtsfeldBetreten := ABetreten;
end;

procedure TDetailsFrame.OrtsfeldBetreten(Sender: TObject);
begin
  if Assigned(FOrtsfeldBetreten) then
    FOrtsfeldBetreten(Sender);
end;

procedure TDetailsFrame.SetzeEheortVerlassen(AVerlassen: TNotifyEvent);
begin
  FEheortVerlassen := AVerlassen;
end;

procedure TDetailsFrame.EheEntwurfsortVerlassen(Sender: TObject);
begin
  if not Assigned(FEheortVerlassen) then
    raise EInvalidOperation.Create('Eheortaktion nicht initialisiert');
  FEheortVerlassen(Sender);
end;

procedure TDetailsFrame.AktualisiereLayout(AHorizontalFaktor,
  AVertikalerFaktor: Double);
var
  AbstandFamilienname, AbstandLabel, BereichsBreite, FeldBreite,
    RechterRand: Integer;
begin
  AbstandFamilienname := Round(28 * AHorizontalFaktor);
  AbstandLabel := Round(12 * AHorizontalFaktor);
  RechterRand := ClientWidth - Round(8 * AHorizontalFaktor);
  BereichsBreite := RechterRand - cmbWert10.Left -
    lblFamilienname.Width - AbstandFamilienname - AbstandLabel;
  FeldBreite := BereichsBreite div 2;
  if FeldBreite < 1 then FeldBreite := 1;

  cmbWert10.Width := FeldBreite;
  lblFamilienname.Left := cmbWert10.Left + FeldBreite +
    AbstandFamilienname;
  dbeFamilienname.SetBounds(lblFamilienname.Left + lblFamilienname.Width +
    AbstandLabel, dbeFamilienname.Top, FeldBreite, dbeFamilienname.Height);
  shpFamiliennameWarnung.SetBounds(
    dbeFamilienname.Left - Round(2 * AHorizontalFaktor),
    dbeFamilienname.Top - Round(2 * AVertikalerFaktor),
    dbeFamilienname.Width + Round(4 * AHorizontalFaktor),
    dbeFamilienname.Height + Round(4 * AVertikalerFaktor));

  lblAndereNamensschreibweisen.Top := Round(117 * AVertikalerFaktor);
  dbeNamex.Top := Round(136 * AVertikalerFaktor);
  shpAKAWarnung.SetBounds(
    dbeNamex.Left - Round(2 * AHorizontalFaktor),
    dbeNamex.Top - Round(2 * AVertikalerFaktor),
    dbeNamex.Width + Round(4 * AHorizontalFaktor),
    dbeNamex.Height + Round(4 * AVertikalerFaktor));
  dbeLebensort.Width := dbeBeruf.Width;
  dbeTaufpat.Width := ClientWidth - dbeTaufpat.Left -
    Round(8 * AHorizontalFaktor);
  dbeTodesurs.Width := ClientWidth - dbeTodesurs.Left -
    Round(8 * AHorizontalFaktor);
  lblQuellen.Left := cmbWert11.Left - lblQuellen.Width -
    Round(6 * AHorizontalFaktor);
end;

procedure TDetailsFrame.AktualisierePersonenquellen;
  function Quellenwert(const AFeldname: string): string;
  var
    Feld: TField;
    Quelle: TDataSource;
  begin
    Result := '';
    Quelle := dbeVornamen.DataSource;
    if not Assigned(Quelle) or not Assigned(Quelle.DataSet) or
      not Quelle.DataSet.Active or
      ((Quelle.DataSet.State <> dsInsert) and Quelle.DataSet.IsEmpty) then Exit;
    Feld := Quelle.DataSet.FindField(AFeldname);
    if Assigned(Feld) then Result := Feld.AsString;
  end;
begin
  ZeigePersonenquellen(Quellenwert(DSFeldPersonenquelle),
    Quellenwert(DSFeldGeburtsquelle), Quellenwert(DSFeldTaufquelle),
    Quellenwert(DSFeldSterbequelle), Quellenwert(DSFeldBestattungsquelle));
end;

procedure TDetailsFrame.SetzeGebundeneFelder(AQuelle: TDataSource);
begin
  lblUID.DataSource := AQuelle;
  cmbWert16.DataSource := AQuelle;
  cmbWert17.DataSource := AQuelle;
  cmbWert18.DataSource := AQuelle;
  cmbWert19.DataSource := AQuelle;
  dbtNummer.DataSource := AQuelle;
  dbeIDNR.DataSource := AQuelle;
  dbeBegtag.DataSource := AQuelle;
  dbeBegmonat.DataSource := AQuelle;
  dbeBegjahr.DataSource := AQuelle;
  dbeTodesurs.DataSource := AQuelle;
  dbeStjahr.DataSource := AQuelle;
  dbeStmonat.DataSource := AQuelle;
  dbeSttag.DataSource := AQuelle;
  dbeTaufpat.DataSource := AQuelle;
  dbeTauftag.DataSource := AQuelle;
  dbeTaufmonat.DataSource := AQuelle;
  dbeTaufjahr.DataSource := AQuelle;
  dbeGebjahr.DataSource := AQuelle;
  dbeGebmonat.DataSource := AQuelle;
  dbeGebtag.DataSource := AQuelle;
  dbeLebensort.DataSource := AQuelle;
  dbeGeschlecht.DataSource := AQuelle;
  dbcReligion.DataSource := AQuelle;
  dbcLebt.DataSource := AQuelle;
  dbeNamex.DataSource := AQuelle;
  dbeFamilienname.DataSource := AQuelle;
  dbeBeruf.DataSource := AQuelle;
  dbeVornamen.DataSource := AQuelle;
  dbeRufname.DataSource := AQuelle;
  dbeTitel.DataSource := AQuelle;
  AktualisierePersonenquellen;
end;

end.
