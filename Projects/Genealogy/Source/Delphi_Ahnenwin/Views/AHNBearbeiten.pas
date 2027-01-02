unit AHNBearbeiten;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

  { Oberflaeche des Tabs "Bearbeiten". Die gemeinsame DataSource und die
  Datenaktionen werden vom Hauptformular injiziert. }

interface

uses
  Windows, SysUtils, Classes, Controls, Forms, StdCtrls, Buttons, ExtCtrls, Grids,
  Graphics,
  DB, DBCtrls, DBGrids, ComCtrls, AHNPersonenlisteVertrag, AHNCodeCombo, AHNTextHint,
  AHNVirtuelleEditoren, AHNWinModel, AHNErgebnislisteVM, AHNEheSignale,
  AHNPersonenDaten;

type
  TPersonenIDUebernahme = procedure(const AID: string) of object;
  TPersonenEintragMenueAktualisieren =
    procedure(AHatName, AHatVornamen: Boolean) of object;
  TPersonenlistenMausaktion = TMouseEvent;
  TPersonenSprungOeffnen = procedure(ANummer: Integer) of object;
  TLebensstatusAktualisieren = procedure of object;

  TBearbeitenFrame = class(TFrame)
  private
    FAdoptivQuelle: TDataSource;
  published
    dscBearbeitenPerson: TDataSource;
    lblName: TLabel; //358
    lblFamilienname: TLabel;
    shpFamiliennameWarnung: TShape;
    lblVornamen: TLabel; //35C
    lblNr: TLabel; //36C
    lblWert6: TLabel; //378
    lblWert7: TLabel; //37C
    shpWert2: TShape; //380
    lblID: TLabel; //384
    lblUID: TPersonenUIDLabel;
    shpWert3: TShape; //39C
    lblVater: TLabel; //3A0
    lblMutter: TLabel; //3A4
    lblGeb: TLabel; //3B8
    lblGet: TLabel; //3CC
    lblGest: TLabel; //3DC
    lblBest: TLabel; //3EC
    lblWert18: TLabel; //400
    lblWert19: TLabel; //404
    lblWert20: TLabel; //41C
    lblWochentagGeburt: TLabel; //44C
    lblWochentagTaufe: TLabel; //450
    lblWochentagTod: TLabel; //454
    lblWochentagBeerdigung: TLabel; //458
    lblBekenntnis: TLabel; //490
    imgPersonenbild: TImage; //6B8
    lblBeruf: TLabel; //360
    lblProperty: TLabel; //390
    lblGeschlecht: TLabel; //3B4
    lblWert79: TLabel; //778
    dbtNummer: TDBText; //7B4
    lblAdoptv: TLabel; //7DC
    pnlAdoptiveltern: TPanel;
    lblWert81: TLabel; //7E8
    chkAdoptionZeitfilter: TCheckBox;
    memKommentar: TMemo; //40C
    dbnPersonen: TDBNavigator; //354
    dbeVornamen: TTextHintDBEdit; //364
    dbeFamilienname: TPersonenFamiliennameEdit;
    dbeBeruf: TTextHintDBEdit; //368
    grdVerbindungen: TStringGrid; //370
    grdKinder: TStringGrid; //374
    dbeIDNR: TTextHintDBEdit; //388
    dbeHausname: TTextHintDBEdit; //394
    edtName: TEdit; //3A8
    edtVorname: TEdit; //3AC
    edtAdoptivVater: TEdit;
    edtAdoptivMutter: TEdit;
    dbeGeschlecht: TGeschlechtComboBox; //3B0
    dbeGebtag: TDatumTagComboBox; //3BC
    dbeGebmonat: TTextHintDBEdit; //3C0
    dbeGebjahr: TTextHintDBEdit; //3C4
    dbeTauftag: TDatumTagComboBox; //3D0
    dbeTaufmonat: TTextHintDBEdit; //3D4
    dbeTaufjahr: TTextHintDBEdit; //3D8
    dbeSttag: TDatumTagComboBox; //3E0
    dbeStmonat: TTextHintDBEdit; //3E4
    dbeStjahr: TTextHintDBEdit; //3E8
    dbeBegtag: TDatumTagComboBox; //3F0
    dbeBegmonat: TTextHintDBEdit; //3F4
    dbeBegjahr: TTextHintDBEdit; //3F8
    dbeAlter: TTextHintDBEdit; //448
    dbcLebt: TDBCheckBox; //62C
    updWert1: TUpDown; //6C0
    dbeNummer: TDBEdit; //790
    dbcReligion: TReligionComboBox; //7D0
    dbgPersonen: TDBGrid; //7E0
    dbcKistat: TAdoptionComboBox; //7D4
    cmbWert4: TComboBox; //858
    cmbWert6: TTextHintDBComboBox; //85C
    cmbWert7: TTextHintDBComboBox; //860
    cmbWert8: TTextHintDBComboBox; //864
    cmbWert9: TTextHintDBComboBox; //868
    grdListe: TStringGrid; //674
    edtWert3: TEdit; //8E4, mirrored surname for legacy checks and screen printing
    btnWert1: TButton; //9C8
  private
    FSuchlisteTitel: string;
    FSuchlisteZeile: Integer;
    FVerbindungenIndikatorBreite: Integer;
    FKinderIndikatorBreite: Integer;
    FSpaltenSkalierung: Double;
    FVertikaleSkalierung: Double;
    FListenSchliessen: TSpeedButton;
    FListenSprungdaten: TPersonenSprungdaten;
    FErgebnisliste: TErgebnislisteViewModel;
    FVerbindungsSprungdaten: TPersonenSprungdaten;
    FKinderZustand: TKinderBeziehungszustand;
    FElternSprungdaten: TPersonenSprungdaten;
    FWochentagAbfrage: TPersonenWochentagAbfrage;
    FAlterAktualisieren: TNotifyEvent;
    FIDUebernehmen: TPersonenIDUebernahme;
    FBerufRegistrieren: TBerufRegistrieren;
    FHofnameRegistrieren: THofnameRegistrieren;
    FEintragVornamenVerlassen: TPersonenEintragVornamenVerlassen;
    FEintragMenueAktualisieren: TPersonenEintragMenueAktualisieren;
    FLebensstatusAktualisieren: TLebensstatusAktualisieren;
    FAdoptionPanelVerlassen: TNotifyEvent;
    FNameOderOrtVerlassen: TNotifyEvent;
    FAdoptionsartVerlassen: TNotifyEvent;
    FAdoptionsartGeaendert: TNotifyEvent;
    FAdoptionsartBetreten: TNotifyEvent;
    FOrtsfeldBetreten: TNotifyEvent;
    FNummerAenderung: TNotifyEvent;
    FAdoptionsauswahlAbbrechen: TNotifyEvent;
    FListenMausaktion: TPersonenlistenMausaktion;
    FListenPersonOeffnen: TPersonenSprungOeffnen;
    FElternPersonOeffnen: TPersonenSprungOeffnen;
    FFamilienSprungOeffnen: TPersonenSprungOeffnen;
    procedure ListenSchliessenClick(Sender: TObject);
    procedure ListenTastendruck(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure ListenMausTasteDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ListenDoppelklick(Sender: TObject);
    procedure ElternDoppelklick(Sender: TObject);
    procedure VerbindungenDoppelklick(Sender: TObject);
    procedure KinderDoppelklick(Sender: TObject);
    procedure NummerAenderung(Sender: TObject);
    procedure DatumVerlassen(Sender: TObject);
    procedure BerufVerlassen(Sender: TObject);
    procedure HofnameVerlassen(Sender: TObject);
    procedure GeschlechtVerlassen(Sender: TObject);
    procedure LebensstatusVerlassen(Sender: TObject);
    procedure AdoptivelternPanelVerlassen(Sender: TObject);
    procedure VornamenVerlassen(Sender: TObject);
    procedure NameOderOrtVerlassen(Sender: TObject);
    procedure AdoptionsartVerlassen(Sender: TObject);
    procedure AdoptionsartGeaendert(Sender: TObject);
    procedure AdoptionsartBetreten(Sender: TObject);
    procedure OrtsfeldBetreten(Sender: TObject);
    procedure AktualisiereElternLayout;
    procedure AktualisiereNamensLayout;
    procedure PruefeDatum(const ATag, AMonat, AJahr: string);
    procedure ZeigeErgebniszeile(const AZeile: TErgebnisRasterzeile);
    procedure ZeigeBeschriftetenFortschritt(const AAnfangswert,
      ABeschreibung: string);
    function GetKinderSprungdaten: TPersonenSprungdaten;
    property KinderSprungdaten: TPersonenSprungdaten read GetKinderSprungdaten;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure BindeKinderZustand(AZustand: TKinderBeziehungszustand);
    procedure VerwerfeListenSprungdaten;
    procedure ZeigeEltern(const AAnzeige: TPersonenElternAnzeige);
    procedure ZeigeVerbindungen(const AZeilen: TEheZeilen;
      const AAnzahlText: string);
    procedure LeereKinderanzeige;
    procedure ZeigeKinderzeile(AIndex: Integer;
      const AZeile: TPersonenKindRasterzeile);
    procedure SetzeKinderanzahlText(const AText: string);
    procedure SetzeKinderJahresfilterFarbe;
    procedure FinalisiereKinderanzeige(AHatAdoptiv, AZusatzKinder: Boolean);
    procedure ZeigePersonenname(const AName: string);
    procedure LeerePersonenbild;
    procedure ZeigeJpegPersonenbild(const ADatei: string);
    procedure ZeigeBitmapPersonenbild(const ADatei: string);
    function FuegeBeziehungszeileHinzu(ANummer: Integer;
      const AName, AVornamen: string): Integer;
    function FuegePlausibilitaetszeileHinzu(ANummer: Integer;
      const AMeldung: string): Integer;
    procedure FokussiereVornamen;
    procedure OeffneMarkierteEinzelperson;
    procedure OeffneElternSprung(AZeile: Integer);
    procedure OeffneVerbindungsSprung(AZeile: Integer);
    procedure OeffneKinderSprung(AZeile: Integer);
    procedure SetzeListenSprungnummer(AZeile, ANummer: Integer);
    function ListenSprungnummer(AZeile: Integer; out ANummer: Integer): Boolean;
    property VerbindungsSprungdaten: TPersonenSprungdaten read FVerbindungsSprungdaten;
    property ElternSprungdaten: TPersonenSprungdaten read FElternSprungdaten;
    procedure BindePersonenDaten(ADataSet: TDataSet);
    procedure BindeAdoptivelternDaten(ADataSet: TDataSet);
    procedure SetzeDatumAktionen(AWochentag: TPersonenWochentagAbfrage;
      AAlter: TNotifyEvent; AID: TPersonenIDUebernahme);
    procedure SetzeBerufRegistrieren(ARegistrieren: TBerufRegistrieren);
    procedure SetzeHofnameRegistrieren(ARegistrieren: THofnameRegistrieren);
    procedure SetzeLebensstatusAktualisieren(AAktualisieren: TLebensstatusAktualisieren);
    procedure SetzeAdoptionPanelVerlassen(AVerlassen: TNotifyEvent);
    procedure SetzeAdoptionsartVerlassen(AVerlassen: TNotifyEvent);
    procedure SetzeAdoptionsartGeaendert(AGeaendert: TNotifyEvent);
    procedure SetzeAdoptionsartBetreten(ABetreten: TNotifyEvent);
    procedure SetzeOrtsfeldBetreten(ABetreten: TNotifyEvent);
    procedure SetzeListenMausaktion(AAktion: TPersonenlistenMausaktion);
    procedure SetzeListenPersonOeffnen(AOeffnen: TPersonenSprungOeffnen);
    procedure SetzeElternPersonOeffnen(AOeffnen: TPersonenSprungOeffnen);
    procedure SetzeFamilienSprungOeffnen(AOeffnen: TPersonenSprungOeffnen);
    procedure SetzeNummerAenderung(AAenderung: TNotifyEvent);
    procedure SetzeAdoptionsauswahlAbbrechen(AAbbrechen: TNotifyEvent);
    procedure AdoptionsTastendruck(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure SetzeNameOderOrtVerlassen(AVerlassen: TNotifyEvent);
    procedure SetzeVornamenVerlassen(
      AVerlassen: TPersonenEintragVornamenVerlassen;
      AMenueAktualisieren: TPersonenEintragMenueAktualisieren);
    procedure AktualisiereWochentag(ADatum: TAHNPersonenDatum);
    procedure AktualisiereWochentage;
    procedure AktualisiereSpaltenbreiten(
      AVertikaleSkalierung: Double = 1.0;
      ASpaltenSkalierung: Double = 1.0);
    procedure SetzeVertikaleSkalierung(AFaktor: Double);
    procedure InitialisiereRasterdarstellung(AZeilenhoehe: Integer;
      AFaktor: Double);
    procedure BereitePersonenlistenRasterVor;
    procedure BereiteSuchlisteVor(const ATitel: string);
    procedure ZeigeSuchlistentreffer(const ATreffer: TPersonenSuchtreffer);
    procedure ZeigeEinzelpersonen(const ARasterZeilen: TPersonenlistenRaster);
    procedure ZeigeFortschritt;
    procedure SetzeFortschrittswert(const AWert: string);
    procedure ZeigeFortschrittsbeschreibung(const ABeschreibung: string);
    procedure ZeigeOFBErstellung;
    procedure SetzeFOKOStartanzeige;
    procedure SetzeAhnenDOSStartanzeige;
    procedure ZeigeTinyTafelFortschritt;
    procedure ZeigeGedcomSchreibfortschritt(const AAnfangswert: string);
    procedure ZeigeGedcomLesefortschritt;
    procedure ZeigeOSBLeseFortschritt;
    procedure SetzeGeburtswochentag(const AWochentag: string);
    procedure SetzeTaufwochentag(const AWochentag: string);
    procedure SetzeTodeswochentag(const AWochentag: string);
    procedure SetzeBeerdigungswochentag(const AWochentag: string);
    procedure LeereWochentage;
    procedure VerbergeFortschritt;
  end;

implementation

uses
{$IFnDEF FPC}
  JPEG,
{$ELSE}
{$ENDIF}
  Dialogs, AHNHelpers;

{$R ..\Forms\Bearbeiten.dfm}

constructor TBearbeitenFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FVerbindungenIndikatorBreite := grdVerbindungen.ColWidths[0];
  FKinderIndikatorBreite := 9;
  FSpaltenSkalierung := 1.0;
  FVertikaleSkalierung := 1.0;
  FListenSprungdaten := TPersonenSprungdaten.Create;
  FErgebnisliste := TErgebnislisteViewModel.Create;
  FVerbindungsSprungdaten := TPersonenSprungdaten.Create;
  FElternSprungdaten := TPersonenSprungdaten.Create;
  FListenSchliessen := TSpeedButton.Create(Self);
  FListenSchliessen.Parent := grdListe;
  FListenSchliessen.SetBounds(grdListe.ClientWidth - 24, 0, 24, 22);
  FListenSchliessen.Anchors := [akTop, akRight];
  FListenSchliessen.Caption := 'X';
  FListenSchliessen.Hint := 'Liste schliessen';
  FListenSchliessen.ShowHint := True;
  FListenSchliessen.OnClick := ListenSchliessenClick;
  grdListe.OnKeyDown := ListenTastendruck;
  grdListe.OnMouseDown := ListenMausTasteDown;
  grdListe.OnDblClick := ListenDoppelklick;
  edtName.OnDblClick := ElternDoppelklick;
  edtVorname.OnDblClick := ElternDoppelklick;
  edtAdoptivVater.OnDblClick := ElternDoppelklick;
  edtAdoptivMutter.OnDblClick := ElternDoppelklick;
  grdVerbindungen.OnDblClick := VerbindungenDoppelklick;
  grdKinder.OnDblClick := KinderDoppelklick;
  dbeNummer.OnChange := NummerAenderung;
  dbgPersonen.OnKeyDown := AdoptionsTastendruck;
  chkAdoptionZeitfilter.OnKeyDown := AdoptionsTastendruck;
  dbeGebtag.OnExit := DatumVerlassen;
  dbeGebmonat.OnExit := DatumVerlassen;
  dbeGebjahr.OnExit := DatumVerlassen;
  dbeTauftag.OnExit := DatumVerlassen;
  dbeTaufmonat.OnExit := DatumVerlassen;
  dbeTaufjahr.OnExit := DatumVerlassen;
  dbeSttag.OnExit := DatumVerlassen;
  dbeStmonat.OnExit := DatumVerlassen;
  dbeStjahr.OnExit := DatumVerlassen;
  dbeBegtag.OnExit := DatumVerlassen;
  dbeBegmonat.OnExit := DatumVerlassen;
  dbeBegjahr.OnExit := DatumVerlassen;
  dbeBeruf.OnExit := BerufVerlassen;
  dbeHausname.OnExit := HofnameVerlassen;
  dbeGeschlecht.OnExit := GeschlechtVerlassen;
  dbcLebt.OnExit := LebensstatusVerlassen;
  pnlAdoptiveltern.OnExit := AdoptivelternPanelVerlassen;
  dbeVornamen.OnExit := VornamenVerlassen;
  dbcKistat.OnExit := AdoptionsartVerlassen;
  dbcKistat.OnChange := AdoptionsartGeaendert;
  dbcKistat.OnEnter := AdoptionsartBetreten;
  cmbWert6.OnEnter := OrtsfeldBetreten;
  cmbWert7.OnEnter := OrtsfeldBetreten;
  cmbWert8.OnEnter := OrtsfeldBetreten;
  cmbWert9.OnEnter := OrtsfeldBetreten;
  cmbWert4.OnExit := NameOderOrtVerlassen;
  cmbWert6.OnExit := NameOderOrtVerlassen;
  cmbWert7.OnExit := NameOderOrtVerlassen;
  cmbWert8.OnExit := NameOderOrtVerlassen;
  cmbWert9.OnExit := NameOderOrtVerlassen;
end;

destructor TBearbeitenFrame.Destroy;
begin
  FElternSprungdaten.Free;
  FVerbindungsSprungdaten.Free;
  FErgebnisliste.Free;
  FListenSprungdaten.Free;
  inherited Destroy;
end;

procedure TBearbeitenFrame.BindeKinderZustand(
  AZustand: TKinderBeziehungszustand);
begin
  FKinderZustand := AZustand;
end;

function TBearbeitenFrame.GetKinderSprungdaten: TPersonenSprungdaten;
begin
  Result := FKinderZustand.Sprungdaten;
end;

procedure TBearbeitenFrame.ListenSchliessenClick(Sender: TObject);
begin
  grdListe.Visible := False;
end;

procedure TBearbeitenFrame.ListenTastendruck(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  grdListe.Visible := False;
end;

procedure TBearbeitenFrame.ListenMausTasteDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Assigned(FListenMausaktion) then
    FListenMausaktion(Sender, Button, Shift, X, Y);
end;

procedure TBearbeitenFrame.ListenDoppelklick(Sender: TObject);
begin
  OeffneMarkierteEinzelperson;
end;

procedure TBearbeitenFrame.ElternDoppelklick(Sender: TObject);
begin
  if Sender = edtName then
    OeffneElternSprung(0)
  else if Sender = edtVorname then
    OeffneElternSprung(1)
  else if Sender = edtAdoptivVater then
    OeffneElternSprung(2)
  else if Sender = edtAdoptivMutter then
    OeffneElternSprung(3);
end;

procedure TBearbeitenFrame.VerbindungenDoppelklick(Sender: TObject);
begin
  OeffneVerbindungsSprung(grdVerbindungen.Row);
end;

procedure TBearbeitenFrame.KinderDoppelklick(Sender: TObject);
begin
  OeffneKinderSprung(grdKinder.Row);
end;

procedure TBearbeitenFrame.NummerAenderung(Sender: TObject);
begin
  if Assigned(FNummerAenderung) then
    FNummerAenderung(Sender);
end;

procedure TBearbeitenFrame.AdoptionsTastendruck(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    if Assigned(FAdoptionsauswahlAbbrechen) then
      FAdoptionsauswahlAbbrechen(Sender);
    dbcKistat.SetFocus;
    Key := 0;
  end;
end;

procedure TBearbeitenFrame.VerwerfeListenSprungdaten;
begin
  FListenSprungdaten.Leeren;
  FErgebnisliste.Leeren;
end;

procedure TBearbeitenFrame.ZeigeEltern(
  const AAnzeige: TPersonenElternAnzeige);
var
  Oben, Unten: Integer;
begin
  edtName.Text := AAnzeige.VaterText;
  edtVorname.Text := AAnzeige.MutterText;
  edtAdoptivVater.Text := AAnzeige.AdoptivvaterText;
  edtAdoptivMutter.Text := AAnzeige.AdoptivmutterText;
  edtAdoptivVater.Visible := AAnzeige.AdoptivvaterSichtbar;
  edtAdoptivMutter.Visible := AAnzeige.AdoptivmutterSichtbar;

  ElternSprungdaten.Leeren;
  ElternSprungdaten.Setze(0, AAnzeige.VaterNummer);
  ElternSprungdaten.Setze(1, AAnzeige.MutterNummer);
  ElternSprungdaten.Setze(2, AAnzeige.AdoptivvaterSprungnummer);
  ElternSprungdaten.Setze(3, AAnzeige.AdoptivmutterSprungnummer);

  Oben := edtName.Top;
  Unten := edtVorname.Top;
  if Oben > Unten then
  begin
    Oben := edtVorname.Top;
    Unten := edtName.Top;
  end;
  if AAnzeige.NeutraleEltern then
  begin
    lblMutter.Caption := 'Bezugsperson 1';
    lblVater.Caption := 'Bezugsperson 2';
    edtVorname.Top := Oben;
    edtName.Top := Unten;
  end
  else
  begin
    lblMutter.Caption := 'Mutter';
    lblVater.Caption := 'Vater';
    edtName.Top := Oben;
    edtVorname.Top := Unten;
  end;
  if AAnzeige.AdoptivvaterSichtbar then
    edtAdoptivVater.Hint := AAnzeige.AdoptivvaterHinweis;
  if AAnzeige.AdoptivmutterSichtbar then
    edtAdoptivMutter.Hint := AAnzeige.AdoptivmutterHinweis;
  AktualisiereElternLayout;
end;

procedure TBearbeitenFrame.AktualisiereElternLayout;
var
  Abstand, RechterRand: Integer;
begin
  Abstand := Round(4 * FVertikaleSkalierung);
  RechterRand := shpWert3.Left + shpWert3.Width -
    Round(7 * FVertikaleSkalierung);
  if edtAdoptivVater.Visible then
  begin
    edtName.Width := edtAdoptivVater.Left - edtName.Left - Abstand;
    edtAdoptivVater.Width := RechterRand - edtAdoptivVater.Left;
    if edtAdoptivVater.Width < 1 then edtAdoptivVater.Width := 1;
  end
  else
    edtName.Width := RechterRand - edtName.Left;
  if edtName.Width < 1 then edtName.Width := 1;
  if edtAdoptivMutter.Visible then
  begin
    edtVorname.Width := edtAdoptivMutter.Left - edtVorname.Left - Abstand;
    edtAdoptivMutter.Width := RechterRand - edtAdoptivMutter.Left;
    if edtAdoptivMutter.Width < 1 then edtAdoptivMutter.Width := 1;
  end
  else
    edtVorname.Width := RechterRand - edtVorname.Left;
  if edtVorname.Width < 1 then edtVorname.Width := 1;

  edtAdoptivVater.Top := edtName.Top;
  edtAdoptivMutter.Top := edtVorname.Top;
  lblVater.Top := edtName.Top + Round(3 * FVertikaleSkalierung);
  lblMutter.Top := edtVorname.Top + Round(3 * FVertikaleSkalierung);
  lblVater.Left := edtName.Left - lblVater.Width -
    Round(8 * FVertikaleSkalierung);
  lblMutter.Left := edtVorname.Left - lblMutter.Width -
    Round(8 * FVertikaleSkalierung);
end;

procedure TBearbeitenFrame.SetzeVertikaleSkalierung(AFaktor: Double);
begin
  if AFaktor < 1.0 then AFaktor := 1.0;
  FVertikaleSkalierung := AFaktor;
  AktualisiereElternLayout;
  AktualisiereNamensLayout;
end;

procedure TBearbeitenFrame.AktualisiereNamensLayout;
const
  BildAbstand = 88;
var
  Abstand, RechterRand, BereichsBreite, FeldBreite: Integer;
begin
  Abstand := Round(4 * FVertikaleSkalierung);
  RechterRand := imgPersonenbild.Left -
    Round(BildAbstand * FVertikaleSkalierung);
  BereichsBreite := RechterRand - cmbWert4.Left -
    (2 * Abstand) - lblFamilienname.Width;
  FeldBreite := BereichsBreite div 2;
  if FeldBreite < 1 then FeldBreite := 1;

  cmbWert4.Width := FeldBreite;
  lblFamilienname.Left := cmbWert4.Left + FeldBreite + Abstand;
  dbeFamilienname.SetBounds(
    lblFamilienname.Left + lblFamilienname.Width + Abstand,
    dbeFamilienname.Top, FeldBreite, dbeFamilienname.Height);
  shpFamiliennameWarnung.SetBounds(
    dbeFamilienname.Left - Round(2 * FVertikaleSkalierung),
    dbeFamilienname.Top - Round(2 * FVertikaleSkalierung),
    dbeFamilienname.Width + Round(4 * FVertikaleSkalierung),
    dbeFamilienname.Height + Round(4 * FVertikaleSkalierung));
end;

procedure TBearbeitenFrame.ZeigeVerbindungen(const AZeilen: TEheZeilen;
  const AAnzahlText: string);
var
  I, J: Integer;
begin
  VerbindungsSprungdaten.Leeren;
  lblWert6.Caption := AAnzahlText;
  if Length(AZeilen) > 0 then
    grdVerbindungen.RowCount := Length(AZeilen)
  else
    grdVerbindungen.RowCount := 1;
  for J := 0 to grdVerbindungen.ColCount - 1 do
    for I := 0 to grdVerbindungen.RowCount - 1 do
      grdVerbindungen.Cells[J, I] := '';
  for I := 0 to High(AZeilen) do
  begin
    VerbindungsSprungdaten.Setze(I, AZeilen[I].Nummer);
    for J := 0 to 5 do
      grdVerbindungen.Cells[J, I] := AZeilen[I].Spalte[J];
  end;
end;

procedure TBearbeitenFrame.LeereKinderanzeige;
var
  I, J: Integer;
begin
  for J := 0 to grdKinder.ColCount - 1 do
    for I := 0 to grdKinder.RowCount - 1 do
      grdKinder.Cells[J, I] := '';
  grdKinder.RowCount := 1;
  lblWert7.Caption := 'Keine Kinder';
end;

procedure TBearbeitenFrame.ZeigeKinderzeile(AIndex: Integer;
  const AZeile: TPersonenKindRasterzeile);
var
  I: Integer;
begin
  if AIndex >= grdKinder.RowCount then
    grdKinder.RowCount := AIndex + 1;
  for I := 0 to 5 do
    grdKinder.Cells[I, AIndex] := AZeile.Spalte[I];
end;

procedure TBearbeitenFrame.SetzeKinderanzahlText(const AText: string);
begin
  lblWert7.Caption := AText;
end;

procedure TBearbeitenFrame.SetzeKinderJahresfilterFarbe;
begin
  dbtNummer.Color := clYellow;
end;

procedure TBearbeitenFrame.FinalisiereKinderanzeige(
  AHatAdoptiv, AZusatzKinder: Boolean);
var
  Nummer: Integer;
begin
  if KinderSprungdaten.Nummer(0, Nummer) then
    if grdKinder.RowCount = 1 then
      lblWert7.Caption := '1 Kind'
    else
      lblWert7.Caption := IntToStr(grdKinder.RowCount) + ' Kinder';
  if AHatAdoptiv then
    FKinderIndikatorBreite := 16
  else
    FKinderIndikatorBreite := 9;
  grdKinder.ColWidths[0] :=
    Round(FKinderIndikatorBreite * FSpaltenSkalierung);
  if AHatAdoptiv or AZusatzKinder then
    grdKinder.Options := grdKinder.Options - [goRowMoving]
  else
    grdKinder.Options := grdKinder.Options + [goRowMoving];
end;

procedure TBearbeitenFrame.ZeigePersonenname(const AName: string);
begin
  cmbWert4.Text := AName;
end;

procedure TBearbeitenFrame.LeerePersonenbild;
begin
  imgPersonenbild.Picture.Graphic := nil;
  updWert1.Visible := False;
end;

procedure TBearbeitenFrame.ZeigeJpegPersonenbild(const ADatei: string);
var
  Faktor: Extended;
begin
  imgPersonenbild.Picture.LoadFromFile(ADatei);
  updWert1.Visible := True;
  if imgPersonenbild.Picture.Graphic is TJPEGImage then
  begin
    Faktor := imgPersonenbild.Height /
      imgPersonenbild.Picture.Graphic.Height;
    imgPersonenbild.Width := Round(
      imgPersonenbild.Picture.Graphic.Width * Faktor);
  end;
end;

procedure TBearbeitenFrame.ZeigeBitmapPersonenbild(const ADatei: string);
begin
  imgPersonenbild.Picture.LoadFromFile(ADatei);
  updWert1.Visible := True;
end;

procedure TBearbeitenFrame.ZeigeErgebniszeile(
  const AZeile: TErgebnisRasterzeile);
begin
  grdListe.RowCount := grdListe.RowCount + 1;
  grdListe.Cells[0, AZeile.Index] := AZeile.Spalte0;
  grdListe.Cells[1, AZeile.Index] := AZeile.Spalte1;
  SetzeListenSprungnummer(AZeile.Index, AZeile.Nummer);
end;

function TBearbeitenFrame.FuegeBeziehungszeileHinzu(ANummer: Integer;
  const AName, AVornamen: string): Integer;
var
  Zeile: TErgebnisRasterzeile;
begin
  Zeile := FErgebnisliste.FuegeBeziehungHinzu(ANummer, AName, AVornamen);
  ZeigeErgebniszeile(Zeile);
  Result := Zeile.Index;
end;

function TBearbeitenFrame.FuegePlausibilitaetszeileHinzu(ANummer: Integer;
  const AMeldung: string): Integer;
var
  Zeile: TErgebnisRasterzeile;
begin
  Zeile := FErgebnisliste.FuegePlausibilitaetHinzu(ANummer, AMeldung);
  ZeigeErgebniszeile(Zeile);
  Result := Zeile.Index;
end;

procedure TBearbeitenFrame.FokussiereVornamen;
begin
  dbeVornamen.SetFocus;
end;

procedure TBearbeitenFrame.OeffneMarkierteEinzelperson;
var
  Nummer: Integer;
begin
  if ListenSprungnummer(grdListe.Row, Nummer) and
     Assigned(FListenPersonOeffnen) then
    FListenPersonOeffnen(Nummer);
end;

procedure TBearbeitenFrame.OeffneElternSprung(AZeile: Integer);
var
  Nummer: Integer;
begin
  if ElternSprungdaten.Nummer(AZeile, Nummer) and
     Assigned(FElternPersonOeffnen) then
    FElternPersonOeffnen(Nummer);
end;

procedure TBearbeitenFrame.OeffneVerbindungsSprung(AZeile: Integer);
var
  Nummer: Integer;
begin
  if VerbindungsSprungdaten.Nummer(AZeile, Nummer) and
     Assigned(FFamilienSprungOeffnen) then
    FFamilienSprungOeffnen(Nummer);
end;

procedure TBearbeitenFrame.OeffneKinderSprung(AZeile: Integer);
var
  Nummer: Integer;
begin
  if KinderSprungdaten.Nummer(AZeile, Nummer) and
     Assigned(FFamilienSprungOeffnen) then
    FFamilienSprungOeffnen(Nummer);
end;

procedure TBearbeitenFrame.SetzeListenSprungnummer(AZeile, ANummer: Integer);
begin
  FListenSprungdaten.Setze(AZeile, ANummer);
end;

function TBearbeitenFrame.ListenSprungnummer(AZeile: Integer;
  out ANummer: Integer): Boolean;
begin
  Result := FListenSprungdaten.Nummer(AZeile, ANummer);
end;

procedure TBearbeitenFrame.BindeAdoptivelternDaten(ADataSet: TDataSet);
begin
  if FAdoptivQuelle = nil then
    FAdoptivQuelle := TDataSource.Create(Self);
  FAdoptivQuelle.DataSet := ADataSet;
  dbgPersonen.DataSource := FAdoptivQuelle;
end;

procedure TBearbeitenFrame.BindePersonenDaten(ADataSet: TDataSet);
begin
  dscBearbeitenPerson.DataSet := ADataSet;
  lblUID.DataSource := dscBearbeitenPerson;
  cmbWert6.DataSource := dscBearbeitenPerson;
  cmbWert7.DataSource := dscBearbeitenPerson;
  cmbWert8.DataSource := dscBearbeitenPerson;
  cmbWert9.DataSource := dscBearbeitenPerson;
  dbtNummer.DataSource := dscBearbeitenPerson;
  dbnPersonen.DataSource := dscBearbeitenPerson;
  dbeVornamen.DataSource := dscBearbeitenPerson;
  dbeBeruf.DataSource := dscBearbeitenPerson;
  dbeIDNR.DataSource := dscBearbeitenPerson;
  dbeHausname.DataSource := dscBearbeitenPerson;
  dbeGeschlecht.DataSource := dscBearbeitenPerson;
  dbeGebtag.DataSource := dscBearbeitenPerson;
  dbeGebmonat.DataSource := dscBearbeitenPerson;
  dbeGebjahr.DataSource := dscBearbeitenPerson;
  dbeTauftag.DataSource := dscBearbeitenPerson;
  dbeTaufmonat.DataSource := dscBearbeitenPerson;
  dbeTaufjahr.DataSource := dscBearbeitenPerson;
  dbeSttag.DataSource := dscBearbeitenPerson;
  dbeStmonat.DataSource := dscBearbeitenPerson;
  dbeStjahr.DataSource := dscBearbeitenPerson;
  dbeBegtag.DataSource := dscBearbeitenPerson;
  dbeBegmonat.DataSource := dscBearbeitenPerson;
  dbeBegjahr.DataSource := dscBearbeitenPerson;
  dbeAlter.DataSource := dscBearbeitenPerson;
  dbcLebt.DataSource := dscBearbeitenPerson;
  dbeNummer.DataSource := dscBearbeitenPerson;
  dbcReligion.DataSource := dscBearbeitenPerson;
  dbcKistat.DataSource := dscBearbeitenPerson;
end;

procedure TBearbeitenFrame.SetzeDatumAktionen(
  AWochentag: TPersonenWochentagAbfrage; AAlter: TNotifyEvent;
  AID: TPersonenIDUebernahme);
begin
  FWochentagAbfrage := AWochentag;
  FAlterAktualisieren := AAlter;
  FIDUebernehmen := AID;
end;

procedure TBearbeitenFrame.SetzeBerufRegistrieren(
  ARegistrieren: TBerufRegistrieren);
begin
  FBerufRegistrieren := ARegistrieren;
end;

procedure TBearbeitenFrame.SetzeHofnameRegistrieren(
  ARegistrieren: THofnameRegistrieren);
begin
  FHofnameRegistrieren := ARegistrieren;
end;

procedure TBearbeitenFrame.HofnameVerlassen(Sender: TObject);
begin
  if not Assigned(FHofnameRegistrieren) then
    raise EInvalidOperation.Create('Hofnamenregistrierung nicht initialisiert');
  FHofnameRegistrieren(dbeHausname.Text);
end;

procedure TBearbeitenFrame.GeschlechtVerlassen(Sender: TObject);
begin
  if (dbeGeschlecht.Text <> '') and
     ((Length(dbeGeschlecht.Text) <> 1) or
      (Pos(UpperCase(dbeGeschlecht.Text), 'MWDX') = 0)) then
    ShowMessage('Geschlecht: ' + dbeGeschlecht.Text + '  Okay ?');
end;

procedure TBearbeitenFrame.SetzeLebensstatusAktualisieren(
  AAktualisieren: TLebensstatusAktualisieren);
begin
  FLebensstatusAktualisieren := AAktualisieren;
end;

procedure TBearbeitenFrame.LebensstatusVerlassen(Sender: TObject);
begin
  if not Assigned(FLebensstatusAktualisieren) then
    raise EInvalidOperation.Create('Lebensstatusaktion nicht initialisiert');
  FLebensstatusAktualisieren;
end;

procedure TBearbeitenFrame.SetzeAdoptionPanelVerlassen(
  AVerlassen: TNotifyEvent);
begin
  FAdoptionPanelVerlassen := AVerlassen;
end;

procedure TBearbeitenFrame.AdoptivelternPanelVerlassen(Sender: TObject);
begin
  if not Assigned(FAdoptionPanelVerlassen) then
    raise EInvalidOperation.Create('Adoptionsaktion nicht initialisiert');
  FAdoptionPanelVerlassen(Sender);
end;

procedure TBearbeitenFrame.SetzeNameOderOrtVerlassen(
  AVerlassen: TNotifyEvent);
begin
  FNameOderOrtVerlassen := AVerlassen;
end;

procedure TBearbeitenFrame.NameOderOrtVerlassen(Sender: TObject);
begin
  if not Assigned(FNameOderOrtVerlassen) then
    raise EInvalidOperation.Create('Namens-/Ortsaktion nicht initialisiert');
  FNameOderOrtVerlassen(Sender);
end;

procedure TBearbeitenFrame.SetzeAdoptionsartVerlassen(
  AVerlassen: TNotifyEvent);
begin
  FAdoptionsartVerlassen := AVerlassen;
end;

procedure TBearbeitenFrame.AdoptionsartVerlassen(Sender: TObject);
begin
  if not Assigned(FAdoptionsartVerlassen) then
    raise EInvalidOperation.Create('Adoptionsartaktion nicht initialisiert');
  FAdoptionsartVerlassen(Sender);
end;

procedure TBearbeitenFrame.SetzeAdoptionsartGeaendert(
  AGeaendert: TNotifyEvent);
begin
  FAdoptionsartGeaendert := AGeaendert;
end;

procedure TBearbeitenFrame.AdoptionsartGeaendert(Sender: TObject);
begin
  if not Assigned(FAdoptionsartGeaendert) then
    raise EInvalidOperation.Create('Adoptionsart-Aenderung nicht initialisiert');
  FAdoptionsartGeaendert(Sender);
end;

procedure TBearbeitenFrame.SetzeAdoptionsartBetreten(ABetreten: TNotifyEvent);
begin
  FAdoptionsartBetreten := ABetreten;
end;

procedure TBearbeitenFrame.AdoptionsartBetreten(Sender: TObject);
begin
  if not Assigned(FAdoptionsartBetreten) then
    raise EInvalidOperation.Create('Adoptionsart-Einstieg nicht initialisiert');
  FAdoptionsartBetreten(Sender);
end;

procedure TBearbeitenFrame.SetzeOrtsfeldBetreten(ABetreten: TNotifyEvent);
begin
  FOrtsfeldBetreten := ABetreten;
end;

procedure TBearbeitenFrame.SetzeListenMausaktion(
  AAktion: TPersonenlistenMausaktion);
begin
  FListenMausaktion := AAktion;
end;

procedure TBearbeitenFrame.SetzeListenPersonOeffnen(
  AOeffnen: TPersonenSprungOeffnen);
begin
  FListenPersonOeffnen := AOeffnen;
end;

procedure TBearbeitenFrame.SetzeElternPersonOeffnen(
  AOeffnen: TPersonenSprungOeffnen);
begin
  FElternPersonOeffnen := AOeffnen;
end;

procedure TBearbeitenFrame.SetzeFamilienSprungOeffnen(
  AOeffnen: TPersonenSprungOeffnen);
begin
  FFamilienSprungOeffnen := AOeffnen;
end;

procedure TBearbeitenFrame.SetzeNummerAenderung(AAenderung: TNotifyEvent);
begin
  FNummerAenderung := AAenderung;
end;

procedure TBearbeitenFrame.SetzeAdoptionsauswahlAbbrechen(
  AAbbrechen: TNotifyEvent);
begin
  FAdoptionsauswahlAbbrechen := AAbbrechen;
end;

procedure TBearbeitenFrame.OrtsfeldBetreten(Sender: TObject);
begin
  if Assigned(FOrtsfeldBetreten) then
    FOrtsfeldBetreten(Sender);
end;

procedure TBearbeitenFrame.SetzeVornamenVerlassen(
  AVerlassen: TPersonenEintragVornamenVerlassen;
  AMenueAktualisieren: TPersonenEintragMenueAktualisieren);
begin
  FEintragVornamenVerlassen := AVerlassen;
  FEintragMenueAktualisieren := AMenueAktualisieren;
end;

procedure TBearbeitenFrame.VornamenVerlassen(Sender: TObject);
var
  HatName, HatVornamen: Boolean;
begin
  if not Assigned(FEintragVornamenVerlassen) then
    raise EInvalidOperation.Create('Vornamenaktion nicht initialisiert');
  if not Assigned(FEintragMenueAktualisieren) then
    raise EInvalidOperation.Create('Menueaktion nicht initialisiert');
  HatName := (edtWert3.Text > ' ') or (dbeVornamen.Text > ' ');
  HatVornamen := Trim(dbeVornamen.Text) <> '';
  FEintragVornamenVerlassen(dbeVornamen.Text);
  FEintragMenueAktualisieren(HatName, HatVornamen);
end;

procedure TBearbeitenFrame.BerufVerlassen(Sender: TObject);
begin
  if not Assigned(FBerufRegistrieren) then
    raise EInvalidOperation.Create('Berufsregistrierung nicht initialisiert');
  FBerufRegistrieren(dbeBeruf.Text);
end;

procedure TBearbeitenFrame.AktualisiereWochentag(ADatum: TAHNPersonenDatum);
var
  Text: string;
begin
  Text := '';
  if Assigned(FWochentagAbfrage) then
    Text := FWochentagAbfrage(ADatum);
  case ADatum of
    apdGeburt: SetzeGeburtswochentag(Text);
    apdTaufe: SetzeTaufwochentag(Text);
    apdTod: SetzeTodeswochentag(Text);
    apdBeerdigung: SetzeBeerdigungswochentag(Text);
  end;
end;

procedure TBearbeitenFrame.AktualisiereWochentage;
begin
  AktualisiereWochentag(apdGeburt);
  AktualisiereWochentag(apdTaufe);
  AktualisiereWochentag(apdTod);
  AktualisiereWochentag(apdBeerdigung);
end;

procedure TBearbeitenFrame.AktualisiereSpaltenbreiten(
  AVertikaleSkalierung, ASpaltenSkalierung: Double);
const
  SeitenRand = 4;
  SpaltenAbstand = 6;
var
  GridTop, GridHeight, VerfuegbareBreite, VerbindungsBreite,
    KinderBreite, VertikalerRand, UntererRand: Integer;
begin
  FSpaltenSkalierung := ASpaltenSkalierung;
  VertikalerRand := Round(4 * AVertikaleSkalierung);
  UntererRand := Round(6 * AVertikaleSkalierung);
  GridTop := lblWert6.Top + lblWert6.Height + VertikalerRand;
  GridHeight := ClientHeight - GridTop - UntererRand;
  VerfuegbareBreite := ClientWidth - (SeitenRand * 2) - SpaltenAbstand;
  if (GridHeight < 1) or (VerfuegbareBreite < 2) then Exit;
  VerbindungsBreite := VerfuegbareBreite div 2;
  KinderBreite := VerfuegbareBreite - VerbindungsBreite;
  grdVerbindungen.SetBounds(SeitenRand, GridTop, VerbindungsBreite, GridHeight);
  grdKinder.SetBounds(SeitenRand + VerbindungsBreite + SpaltenAbstand,
    GridTop, KinderBreite, GridHeight);
  grdVerbindungen.ColWidths[0] :=
    Round(FVerbindungenIndikatorBreite * ASpaltenSkalierung);
  lblWert6.Left := SeitenRand +
    (VerbindungsBreite - lblWert6.Width) div 2;
  lblWert7.Left := SeitenRand + VerbindungsBreite + SpaltenAbstand +
    (KinderBreite - lblWert7.Width) div 2;

  grdVerbindungen.ColWidths[1] :=
    Round(grdVerbindungen.Width * 1.3 / 10 * ASpaltenSkalierung);
  grdVerbindungen.ColWidths[2] :=
    Round(grdVerbindungen.Width * 4.5 / 10 * ASpaltenSkalierung);
  grdVerbindungen.ColWidths[3] :=
    Round(grdVerbindungen.Width * 1.1 / 10 * ASpaltenSkalierung);
  grdVerbindungen.ColWidths[4] :=
    Round(grdVerbindungen.Width * 1.1 / 10 * ASpaltenSkalierung);
  grdVerbindungen.ColWidths[5] :=
    Round(grdVerbindungen.Width * 1.4 / 10 * ASpaltenSkalierung);

  grdKinder.ColWidths[1] :=
    Round(grdKinder.Width * 1.3 / 10 * ASpaltenSkalierung);
  grdKinder.ColWidths[2] :=
    Round(grdKinder.Width * 4.5 / 10 * ASpaltenSkalierung);
  grdKinder.ColWidths[3] :=
    Round(grdKinder.Width * 1.1 / 10 * ASpaltenSkalierung);
  grdKinder.ColWidths[4] :=
    Round(grdKinder.Width * 1.1 / 10 * ASpaltenSkalierung);
  grdKinder.ColWidths[5] :=
    Round(grdKinder.Width * 1.4 / 10 * ASpaltenSkalierung);
  grdKinder.ColWidths[0] :=
    Round(FKinderIndikatorBreite * ASpaltenSkalierung);

  grdListe.ColWidths[0] :=
    Round(grdListe.Width * 1.3 / 10 * ASpaltenSkalierung);
  grdListe.ColWidths[1] :=
    Round(grdListe.Width * 5.3 / 10 * ASpaltenSkalierung);
  grdListe.ColWidths[2] :=
    Round(grdListe.Width * 1.2 / 10 * ASpaltenSkalierung);
  grdListe.ColWidths[3] :=
    Round(grdListe.Width * 1.6 / 10 * ASpaltenSkalierung);
end;

procedure TBearbeitenFrame.InitialisiereRasterdarstellung(
  AZeilenhoehe: Integer; AFaktor: Double);
var
  I: Integer;
begin
  grdVerbindungen.DefaultRowHeight := AZeilenhoehe;
  for I := 0 to grdVerbindungen.ColCount - 1 do
    grdVerbindungen.ColWidths[I] :=
      Round(grdVerbindungen.ColWidths[I] * AFaktor);

  grdKinder.DefaultRowHeight := AZeilenhoehe;
  for I := 0 to grdKinder.ColCount - 1 do
    grdKinder.ColWidths[I] := Round(grdKinder.ColWidths[I] * AFaktor);

  grdListe.DefaultRowHeight := AZeilenhoehe;
  for I := 0 to grdListe.ColCount - 1 do
    grdListe.ColWidths[I] := Round(grdListe.ColWidths[I] * AFaktor);

  edtWert3.SendToBack;
end;

procedure TBearbeitenFrame.PruefeDatum(const ATag, AMonat, AJahr: string);
var
  Meldung: string;
begin
  Meldung := DatumPruefMeldung(ATag, AMonat, AJahr);
  if Meldung <> '' then
    ShowMessage(Meldung);
end;

procedure TBearbeitenFrame.DatumVerlassen(Sender: TObject);
var
  Datum: TAHNPersonenDatum;
begin
  if (Sender = dbeGebtag) or (Sender = dbeGebmonat) or (Sender = dbeGebjahr) then
    Datum := apdGeburt
  else if (Sender = dbeTauftag) or (Sender = dbeTaufmonat) or (Sender = dbeTaufjahr) then
    Datum := apdTaufe
  else if (Sender = dbeSttag) or (Sender = dbeStmonat) or (Sender = dbeStjahr) then
    Datum := apdTod
  else if (Sender = dbeBegtag) or (Sender = dbeBegmonat) or (Sender = dbeBegjahr) then
    Datum := apdBeerdigung
  else
    Exit;

  if (Sender = dbeGebmonat) and (Trim(dbeGebmonat.Text) <> '') and
    Assigned(FIDUebernehmen) then
    FIDUebernehmen(dbeIDNR.Text);
  AktualisiereWochentag(Datum);
  if ((Datum = apdGeburt) or (Datum = apdTod) or (Sender = dbeTaufjahr))
    and Assigned(FAlterAktualisieren) then
    FAlterAktualisieren(Self);
  if Sender = dbeGebjahr then
    PruefeDatum(dbeGebtag.Text, dbeGebmonat.Text, dbeGebjahr.Text)
  else if Sender = dbeTaufjahr then
    PruefeDatum(dbeTauftag.Text, dbeTaufmonat.Text, dbeTaufjahr.Text)
  else if Sender = dbeStjahr then
    PruefeDatum(dbeSttag.Text, dbeStmonat.Text, dbeStjahr.Text)
  else if Sender = dbeBegjahr then
    PruefeDatum(dbeBegtag.Text, dbeBegmonat.Text, dbeBegjahr.Text);
end;

procedure TBearbeitenFrame.SetzeGeburtswochentag(const AWochentag: string);
begin
  lblWochentagGeburt.Caption := AWochentag;
  lblWochentagGeburt.Visible := AWochentag <> '';
end;

procedure TBearbeitenFrame.SetzeTaufwochentag(const AWochentag: string);
begin
  lblWochentagTaufe.Caption := AWochentag;
  lblWochentagTaufe.Visible := AWochentag <> '';
end;

procedure TBearbeitenFrame.SetzeTodeswochentag(const AWochentag: string);
begin
  lblWochentagTod.Caption := AWochentag;
  lblWochentagTod.Visible := AWochentag <> '';
end;

procedure TBearbeitenFrame.SetzeBeerdigungswochentag(const AWochentag: string);
begin
  lblWochentagBeerdigung.Caption := AWochentag;
  lblWochentagBeerdigung.Visible := AWochentag <> '';
end;

procedure TBearbeitenFrame.LeereWochentage;
begin
  SetzeGeburtswochentag('');
  SetzeTaufwochentag('');
  SetzeTodeswochentag('');
  SetzeBeerdigungswochentag('');
end;

procedure TBearbeitenFrame.BereitePersonenlistenRasterVor;
begin
  VerwerfeListenSprungdaten;
  grdListe.RowCount := 1;
  grdListe.Cells[1, 0] := 'Einzelpersonen';
end;

procedure TBearbeitenFrame.BereiteSuchlisteVor(const ATitel: string);
var
  I, Anzahl: Integer;
begin
  FSuchlisteTitel := ATitel;
  FSuchlisteZeile := 0;
  VerwerfeListenSprungdaten;
  Anzahl := grdListe.RowCount;
  for I := 0 to Anzahl - 1 do
  begin
    grdListe.Cells[0, I] := '';
    grdListe.Cells[1, I] := '';
    grdListe.Cells[2, I] := '';
    grdListe.Cells[3, I] := '';
  end;
  grdListe.RowCount := 1;
end;

procedure TBearbeitenFrame.ZeigeSuchlistentreffer(
  const ATreffer: TPersonenSuchtreffer);
begin
  grdListe.Cells[1, FSuchlisteZeile] := FSuchlisteTitel;
  Inc(FSuchlisteZeile);
  grdListe.Visible := True;
  grdListe.RowCount := grdListe.RowCount + 1;
  grdListe.Cells[0, FSuchlisteZeile] := IntToStr(ATreffer.Nummer);
  SetzeListenSprungnummer(FSuchlisteZeile, ATreffer.Nummer);
  grdListe.Cells[1, FSuchlisteZeile] := ATreffer.Name + ' ' + ATreffer.Vornamen;
  if Trim(ATreffer.Gebjahr) <> '' then
    grdListe.Cells[2, FSuchlisteZeile] := '* ' + ATreffer.Gebjahr
  else if Trim(ATreffer.Taufjahr) <> '' then
    grdListe.Cells[2, FSuchlisteZeile] := '~ ' + ATreffer.Taufjahr;
  if Trim(ATreffer.Stjahr) <> '' then
    grdListe.Cells[3, FSuchlisteZeile] := '+ ' + ATreffer.Stjahr;
end;

procedure TBearbeitenFrame.ZeigeEinzelpersonen(
  const ARasterZeilen: TPersonenlistenRaster);
var
  i: Integer;
begin
  VerwerfeListenSprungdaten;
  grdListe.RowCount := Length(ARasterZeilen) + 1;
  for i := 0 to High(ARasterZeilen) do
  begin
    grdListe.Cells[0, i + 1] := ARasterZeilen[i].Name;
    grdListe.Cells[1, i + 1] := IntToStr(ARasterZeilen[i].Nummer);
    SetzeListenSprungnummer(i + 1, ARasterZeilen[i].Nummer);
  end;
  grdListe.Visible := True;
end;

procedure TBearbeitenFrame.ZeigeFortschritt;
begin
  lblWert18.Show;
  lblWert18.Caption := '0';
  lblWert18.Refresh;
  lblWert19.Show;
  lblWert19.Refresh;
end;

procedure TBearbeitenFrame.SetzeFortschrittswert(const AWert: string);
begin
  lblWert18.Caption := AWert;
  lblWert18.Refresh;
end;

procedure TBearbeitenFrame.ZeigeFortschrittsbeschreibung(
  const ABeschreibung: string);
begin
  lblWert19.Visible := True;
  lblWert19.Caption := ABeschreibung;
  lblWert19.Refresh;
end;

procedure TBearbeitenFrame.ZeigeOFBErstellung;
begin
  lblWert19.Caption := 'OFB erstellen';
  lblWert19.Visible := True;
  lblWert19.Refresh;
end;

procedure TBearbeitenFrame.SetzeFOKOStartanzeige;
begin
  SetzeFortschrittswert('0 %');
  lblWert19.Caption := 'FOKO erstellen       ';
  lblWert19.Refresh;
end;

procedure TBearbeitenFrame.SetzeAhnenDOSStartanzeige;
begin
  lblWert18.Caption := '0 %';
  lblWert19.Refresh;
  lblWert19.Caption := 'AHNEN DOS lesen         ';
  lblWert19.Refresh;
end;

procedure TBearbeitenFrame.ZeigeTinyTafelFortschritt;
begin
  lblWert19.Caption := 'Tiny-Tafel erstellen';
  ZeigeFortschritt;
end;

procedure TBearbeitenFrame.ZeigeBeschriftetenFortschritt(
  const AAnfangswert, ABeschreibung: string);
begin
  lblWert18.Visible := True;
  SetzeFortschrittswert(AAnfangswert);
  ZeigeFortschrittsbeschreibung(ABeschreibung);
end;

procedure TBearbeitenFrame.ZeigeGedcomSchreibfortschritt(
  const AAnfangswert: string);
begin
  ZeigeBeschriftetenFortschritt(AAnfangswert, 'Gedcom schreiben');
end;

procedure TBearbeitenFrame.ZeigeGedcomLesefortschritt;
begin
  ZeigeBeschriftetenFortschritt('0 %', 'Gedcom einlesen  ');
end;

procedure TBearbeitenFrame.ZeigeOSBLeseFortschritt;
begin
  ZeigeBeschriftetenFortschritt('0 %', 'OSB lesen          ');
end;

procedure TBearbeitenFrame.VerbergeFortschritt;
begin
  lblWert18.Visible := False;
  lblWert19.Visible := False;
end;

end.
