unit AHNHauptfenster;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNHauptfenster (formerly Unit1) - TForm1, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit1.pas and the original resource
  Source\Projects_AhnenWin\Form1.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
{$IFnDEF FPC}
  JPEG,
{$ELSE}
{$ENDIF}
  SysUtils, Classes, Messages, Menus, ExtCtrls, ComCtrls, DBCtrls, StdCtrls, Grids, Dialogs, DBGrids, ExtDlgs, DB, Buttons, DBClient, Forms, Controls, DateUtils, AHNDialogDienst, AHNBilderGalerie, AHNGeschwister, AHNText, AHNSuche, AHNAdresse, AHNAuswahl, AHNEhe, AHNSucheAktionen, AHNAdresseAktionen, AHNTextAktionen, AHNGeschwisterSignale, AHNBilderGalerieSignale, AHNAuswahlAktionen, AHNEheSignale, AHNBearbeiten, AHNDetails, AHNPersonenEntwurfVM, AHNOrtEingabe, AHNWinModel, AHNPersonenlisteVertrag, AHNEheDaten, AHNPersonenDaten,
  AHNFamilienVerknuepfungVertrag, AHNListenFortschrittVertrag,
  AHNDatumsAnzeigeVM, AHNPersonenNummernVM, AHNTabellenLeerlauf,
  AHNPersonenReferenzEdit, AHNPersonenBezeichnung, AHNFamilienname,
  AHNCodeCombo, Windows;

type
  TFamilienMenueEintrag = class(TMenuItem)
  public
    Bezug, Ziel: Integer;
    Art: TFamilienMenueArt;
    Trennen: Boolean;
  end;
  TForm1 = class(TForm, IEheAktionen, ITextAktionen, IAdresseAktionen,
    ISucheAktionen, IAuswahlAktionen, IGeschwisterAktionen,
    IPersonenEntwurfAktionen)
  private
    FStartFenstertitel: string;
    FBeendenSicherungDialog: TBeendenSicherungDialog;
    { B4.2: die laufende Fremdschlüssel-Nummer der Personenanzeige. }
    FAnzeigeNummer: Longint;
    FVerbindungen: TPersonenVerbindungen;
    FElternModel: TElternModel;
    FKinderZustand: TKinderBeziehungszustand;
    FFamilienAuswahl: TFamilienAuswahlModel;
    FFrameRedrawTimer: TTimer;
    FAdoptionszustand: TAdoptionsAuswahlZustand;
    FAdoptionSetztText: Boolean;
    FAdoptionWeiter: Boolean;
    FAdoptionFilterSetzen: Boolean;
    FRegisterFensterProc: TWndMethod;
    FRegisterHinweis: string;
    FOrtEingabe: TOrtEingabe;
    FDatumsAnzeige: TDatumsAnzeigeViewModel;
    FPersonenNummern: TPersonenNummernViewModel;
    FGeschwisterTitel: TGeschwisterTitelListe;
    FGeschwisterLeeren: TGeschwisterLeerenListe;
    FGeschwisterZeilen: TGeschwisterZeilenListe;
    FGeschwisterSkalieren: TGeschwisterSkalierenListe;
    FGeschwisterZeilenhoehe: TGeschwisterZeilenhoeheListe;
    FGeschwisterSpaltenbreiten: TGeschwisterSpaltenbreitenListe;
    FGalerieKontext: TBilderGalerieKontextListe;   { W3-Zielarchitektur Schritt 7 }
    FGalerieVerlassen: TBilderGalerieVerlassenListe;{ W3-Zielarchitektur Schritt 7 }
    FEheTitel: TEheTitelListe;                     { W3 Ehe-Tab }
    FEheZeilen: TEheZeilenListe;                   { W3 Ehe-Tab: Partner-Gitter }
    FSammelListe: TStringList;
    FPendingNamen: TStringList;
    FPendingQuellen: TStringList;
    FComboFuelleTimer: TTimer;
    FComboJobs: array[0..9] of TComboBox;
    FComboJobListen: array[0..9] of TStringList;
    FComboJobIndex: array[0..9] of Integer;
    FComboJobOffen: array[0..9] of Boolean;
    FComboJobCount: Integer;
    FComboJobNext: Integer;
    FTabellenLeerlauf: TTabellenLeerlauf;
    FLeerlaufTimer: TTimer;
    FAlterAnwendungsNachricht: TMessageEvent;
    FLeerlaufGesperrt: Boolean;
    FLetzterFortschrittTick: Cardinal;
    FLetzterPumpTick: Cardinal;
    FFortschrittAufrufe: Integer;
    FAusgabeZeilen: TDataSet;
    FAdoptionen: TDataSet;
    FBerufe: TDataSet;
    FEhen: TDataSet;
    FEhen2: TDataSet;
    FEhen3: TDataSet;
    FEhen4: TDataSet;
    FFokoAbkuerzungen: TDataSet;
    FFokoMitglieder: TDataSet;
    FGedcomHeader: TDataSet;
    FGedcomQuellen: TDataSet;
    FGedcomQuellenTitel: TDataSet;
    FGedcomRepos: TDataSet;
    FHofnamen: TDataSet;
    FNachnamen: TDataSet;
    FNummernReserve: TDataSet;
    FOrtAbkuerzungen: TDataSet;
    FOrte: TDataSet;
    FPaare: TDataSet;
    FPersonen: TDataSet;
    FPersonen2: TDataSet;
    FPersonen3: TDataSet;
    FPersonen4: TDataSet;
    FPersonen5: TDataSet;
    FPersonen6: TDataSet;
    FPersonen7: TDataSet;
    FPersonenReferenzEdit: TPersonenReferenzEdit;
    FPersonenReferenzBasis: Integer;
    FPersonenReferenzRueckkehrSeite: TTabSheet;
    FPersonenReferenzNeuanlage: Boolean;
    FVertikaleMetriken: TList;
    FDetailsBasisBreite: Integer;
    procedure SicherstellenDaten;
    procedure MerkeVertikaleMetrik(AControl: TControl;
      AElternHoehe, AElternBreite: Integer);
    procedure ErfasseVertikaleMetriken(AParent: TWinControl);
    procedure SkaliereVertikaleMetriken;
    function VertikaleSkalierung: Double;
    function ZusatzSpaltenSkalierung: Double;
    procedure LeerlaufTimerTick(Sender: TObject);
    procedure AnwendungsNachricht(var Msg: TMsg; var Handled: Boolean);
    procedure TabellenLeerlaufStarten(AAuchOhneAutomatik: Boolean = False);
    procedure TabellenLeerlaufBeenden;
    procedure TabellenLeerlaufAktivitaet;
    function TabellenLeerlaufDarfSchliessen: Boolean;
    procedure TabellenLeerlaufOeffnen;
    procedure RuhemodusAusfuehren;
    procedure SammleWert(const AWert: string);
    procedure AddComboJob(ACombo: TComboBox; AListe: TStringList);
    procedure SchliesseComboJob(AJob: Integer);
    procedure SchliesseAlleComboJobs;
    procedure PlaneComboFuelle;
    procedure ComboFuelleTimerTick(Sender: TObject);
    procedure ComboVorschlagDropDown(Sender: TObject);
    procedure PumpeSplash;
    function IstGespeicherteVerbindung(ANummer: Integer): Boolean;
    procedure AdoptionAbbrechen;
    procedure AdoptionsauswahlAbbrechen(Sender: TObject);
    procedure ListenNameHinzufuegen(const AWert: string);
    procedure ListenQuelleHinzufuegen(const AWert: string);
    procedure ZeigeListenfortschritt(AWert: Integer);
    procedure ErzeugeBeendenSicherung(const ADatei: string);
    procedure KopiereBeendenSicherung(const AQuelle: string);
    procedure FortschrittZuruecksetzen;
    procedure ZeigeFortschrittText(const AText: string);
    procedure SicherungsStatusAnzeigen(const AText: string);
    function ZeigeBeziehungsPerson(ANummer: Integer;
      const AName, AVornamen: string): Integer;
    procedure ZeigeVerwandte(const APerson: TVerwandtenPerson);
    procedure ZeigePartnerSuchtreffer(const ADaten: TPartnersucheDaten);
    procedure ZeigeVerwandtschaftsliste(AMaennlich: Boolean);
    procedure BeginneSpitzVorfahrenFortschritt(Sender: TObject);
    procedure BeginneTaufortkorrektur(Sender: TObject);
    procedure SetzeVorfahrenUntertitel(const AText: string);
    procedure ZeigeSpitzVorfahrenFortschritt(AWert: Integer);
    function ZeigePlausibilitaetszeile(ANummer: Integer;
      const AText: string): Integer;
    procedure ZeigePlausibilitaetsfortschritt(ABearbeitet, AGesamt: Integer);
    procedure BereiteSicherungsKommentarVor;
    function SicherungsKommentarZeilen: TStrings;
    procedure PruefeAdoptionVorPanelVerlassen(Sender: TObject);
    procedure AdoptivelternAnzeigen(const AArt: string);
    procedure AdoptionZeitfilterClick(Sender: TObject);
    procedure AdoptionsartFeldBetreten(Sender: TObject);
    function AuswahlPausiertOrtscan: Boolean;
    procedure MeldeEheTitel(const AName, AVorname: AnsiString);
    procedure MeldeEheZeilen(const AZeilen: TEheZeilen);
    procedure LeseDetailsEhewerte(out AWerte: TEheSpiegelwerte);
    procedure VerdrahtePersonenFrames;
    procedure PersonenNavigatorKlick(Sender: TObject; Button: TNavigateBtn);
    procedure EinzelpersonenSprungOeffnen(ANummer: Integer);
    procedure ElternSprungOeffnen(ANummer: Integer);
    procedure FamilienSprungOeffnen(ANummer: Integer);
    procedure AktualisierePersonenEintragMenue(AHatName,
      AHatVornamen: Boolean);
    procedure VerdrahteEheFrame;
    procedure PersonenReferenzAktion(Sender: TObject;
      AAktion: TPersonenReferenzAktion; ANummer: Integer);
    procedure PersonenReferenzFeldVerlassen(Sender: TObject);
    procedure PersonenReferenzEntwurfBeendet(Sender: TObject);
    function WaehlePersonenReferenz(out AAnzeige: string): Integer;
    function PersonenReferenzAnzeige(ANummer: Integer): string;
    procedure PersonenReferenzUebernehmen(ANummer: Integer;
      const AAnzeige: string);
    procedure PersonenReferenzAbbrechen;
    procedure VerdrahteAuswahlFrame;
    procedure MeldeGeschwisterTitel(const AName, AVorname, AGebtag,
      AGebmonat, AGebjahr, ATauftag, ATaufmonat, ATaufjahr: AnsiString;
      AKontextBreite: Integer);
    procedure MeldeGeschwisterLeeren;
    procedure MeldeGeschwisterZeile(AZeile, ANummer: Integer;
      const AName, AVorname, ANamex, ABeruf, ALebensort, AGebort, AStort,
      AGebjahr, ATaufjahr, AStjahr, ABegjahr: AnsiString;
      const AArt: AnsiString; AMutter, AGeschwVater, AGeschwMutter: Integer;
      const AAktuell: AnsiString);
    procedure MeldeGeschwisterSkalieren(AFaktor: Double);
    procedure MeldeGeschwisterZeilenhoehe(AHoehe: Integer);
    procedure MeldeGeschwisterSpaltenbreiten;
    { W3 continuation: the Text frame stays BDE-free; the host injects the
      data source and keeps the save path of the original memo exit. }
    procedure VerdrahteTextFrame;
    { W3 continuation: the search and address frames stay BDE-free. The host
      injects the existing datasets once and keeps the original BDE handlers. }
    procedure VerdrahteSucheFrame;
    procedure VerdrahteAdresseFrame;
    { W3: Titel, Zeilen, Leerung und Geometrie laufen ueber Host-Listen;
      Doppelklick-Auswahl geht direkt ueber IGeschwisterAktionen. }
    procedure VerdrahteGeschwisterFrame;
    { W3-Zielarchitektur Schritt 7: auch die Bildergalerie meldet Kontext
      und Verlassen nur ueber eigene Listen. }
    procedure VerdrahteGalerieFrame;
    { B4.1: the steps of FormCreate. Their call order is the original one. }
    procedure InitialisiereDatenpfadUndBdeSitzung;
    procedure InitialisiereTitelUndHilfe;
    procedure InitialisiereBildschirmUndBilderordner;
    procedure InitialisiereBdeAliasUndDatenmodul;
    procedure PruefeDrucker;
    procedure InitialisiereGridsUndEditfelder;
    procedure LadeVersionsdaten;
    procedure OeffneTabellen;
    procedure FuelleAuswahllisten;
    procedure FinalisiereOberflaeche;
    procedure LadeEinstellungen;
    procedure SetzeBearbeitungsmodus;
    { B4.2: the steps of the person display (TForm1.anzeigen, 005D42BC). }
    procedure SetzeAuswahlAktionen;
    procedure MerkePersonennummer;
    procedure ZeigePersonenkopf;
    procedure ZeigeFamilienbezuege;
    procedure ZeigePersonenbild;
    procedure ZeigeWochentage;
    procedure FinalisierePersonenanzeige;
    procedure PlaneFrameRedraw;
    procedure FrameRedrawTimerTick(Sender: TObject);
    procedure AktualisiereFamilienmenues;
    procedure BaueFamilienaktionen;
    procedure FamilienaktionClick(Sender: TObject);
    function RegisterSeite(AZiffer: Word): TTabSheet;
    function RegisterHinweis(ASeite: TTabSheet): string;
    function RegisterHinweisAn(X, Y: Integer): string;
    procedure RegisterFensterNachricht(var Nachricht: TMessage);
  public
    procedure BindeDaten(AAusgabeZeilen, AAdoptionen, ABerufe, AEhen, AEhen2,
      AEhen3, AEhen4, AFokoAbkuerzungen, AFokoMitglieder, AGedcomHeader,
      AGedcomQuellen, AGedcomQuellenTitel, AGedcomRepos, AHofnamen,
      ANachnamen, ANummernReserve, AOrtAbkuerzungen, AOrte, APaare,
      APersonen, APersonen2, APersonen3, APersonen4, APersonen5,
      APersonen6, APersonen7: TDataSet);
    property KinderZustand: TKinderBeziehungszustand read FKinderZustand;
    property OrtEingabe: TOrtEingabe read FOrtEingabe;
    property DatumsAnzeige: TDatumsAnzeigeViewModel read FDatumsAnzeige;
    { Last person shown by anzeigen; used when chart setup manipulates table cursors. }
    property AngezeigtePersonNummer: Longint read FAnzeigeNummer;
    procedure StarteGedcomExportFortschritt;
    procedure ZeigeGedcomExportFortschritt(const AText: string);
    procedure VerknuepfeFamilienperson(ANummer: Integer);
    { Legacy-Zugriffe auf Controls der Personen-Frames (Original-Offsets). }
    //36C [Alias Label5 -> BearbeitenFrame.lblNr]
    //378 [Alias Label6 -> BearbeitenFrame.lblWert6]
    //37C [Alias Label7 -> BearbeitenFrame.lblWert7]
    //384 [Alias Label8 -> BearbeitenFrame.lblID]
    //3A0 [Alias Label11 -> BearbeitenFrame.lblVater]
    //3A4 [Alias Label12 -> BearbeitenFrame.lblMutter]
    //400 [Alias Label18 -> BearbeitenFrame.lblWert18]
    //404 [Alias Label19 -> BearbeitenFrame.lblWert19]
    //41C [Alias Label20 -> BearbeitenFrame.lblWert20]
    //44C [Alias Label22 -> BearbeitenFrame.lblWochentagGeburt]
    //450 [Alias Label23 -> BearbeitenFrame.lblWochentagTaufe]
    //454 [Alias Label24 -> BearbeitenFrame.lblWochentagTod]
    //458 [Alias Label25 -> BearbeitenFrame.lblWochentagBeerdigung]
    //6B8 [Alias Image1 -> BearbeitenFrame.imgPersonenbild]
    //360 [Alias Label3 -> BearbeitenFrame.lblBeruf]
    //390 [Alias Label10 -> BearbeitenFrame.lblProperty]
    //778 [Alias Label79 -> BearbeitenFrame.lblWert79]
    //7B4 [Alias DBText1 -> BearbeitenFrame.dbtNummer]
    //7E8 [Alias Label81 -> BearbeitenFrame.lblWert81]
    //40C [Alias Memo1 -> BearbeitenFrame.memKommentar]
    //354 [Alias DBNavigator1 -> BearbeitenFrame.dbnPersonen]
    //364 [Alias DBEdit2 -> BearbeitenFrame.dbeVornamen]
    //368 [Alias DBEdit3 -> BearbeitenFrame.dbeBeruf]
    //370 [Alias StringGrid1 -> BearbeitenFrame.grdVerbindungen]
    //374 [Alias StringGrid2 -> BearbeitenFrame.grdKinder]
    //388 [Alias DBEdit5 -> BearbeitenFrame.dbeIDNR]
    //3A8 [Alias Edit1 -> BearbeitenFrame.edtName]
    //3AC [Alias Edit2 -> BearbeitenFrame.edtVorname]
    //3B0 [Alias DBEdit7 -> BearbeitenFrame.dbeGeschlecht]
    //3BC [Alias DBEdit8 -> BearbeitenFrame.dbeGebtag]
    //3C0 [Alias DBEdit9 -> BearbeitenFrame.dbeGebmonat]
    //3C4 [Alias DBEdit10 -> BearbeitenFrame.dbeGebjahr]
    //3D0 [Alias DBEdit12 -> BearbeitenFrame.dbeTauftag]
    //3D4 [Alias DBEdit13 -> BearbeitenFrame.dbeTaufmonat]
    //3D8 [Alias DBEdit14 -> BearbeitenFrame.dbeTaufjahr]
    //3E0 [Alias DBEdit16 -> BearbeitenFrame.dbeSttag]
    //3E4 [Alias DBEdit17 -> BearbeitenFrame.dbeStmonat]
    //3E8 [Alias DBEdit18 -> BearbeitenFrame.dbeStjahr]
    //3F0 [Alias DBEdit20 -> BearbeitenFrame.dbeBegtag]
    //3F4 [Alias DBEdit21 -> BearbeitenFrame.dbeBegmonat]
    //3F8 [Alias DBEdit22 -> BearbeitenFrame.dbeBegjahr]
    //62C [Alias DBCheckBox1 -> BearbeitenFrame.dbcLebt]
    //6C0 [Alias UpDown1 -> BearbeitenFrame.updWert1]
    //790 [Alias DBEdit69 -> BearbeitenFrame.dbeNummer]
    //7E0 [Alias DBGrid3 -> BearbeitenFrame.dbgPersonen]
    //7D4 [Alias DBComboBox3 -> BearbeitenFrame.dbcKistat]
    //858 [Alias ComboBox4 -> BearbeitenFrame.cmbWert4]
    //85C [Alias ComboBox6 -> BearbeitenFrame.cmbWert6]
    //860 [Alias ComboBox7 -> BearbeitenFrame.cmbWert7]
    //864 [Alias ComboBox8 -> BearbeitenFrame.cmbWert8]
    //868 [Alias ComboBox9 -> BearbeitenFrame.cmbWert9]
    //674 [Alias StringGrid5 -> BearbeitenFrame.grdListe]
    //8E4 [Alias Edit3 -> BearbeitenFrame.edtWert3]
    //9C8 [Alias Button1 -> BearbeitenFrame.btnWert1]
    //494 [Alias Label35 -> DetailsFrame.lblKindvon]
    //538 [Alias Label44 -> DetailsFrame.lblHeirat]
    //53C [Alias Label45 -> DetailsFrame.lblKirchlich]
    //540 [Alias Label46 -> DetailsFrame.lblTrauzeugen]
    //544 [Alias Label47 -> DetailsFrame.lblStandesamt]
    //548 [Alias Label49 -> DetailsFrame.lblTrauzeugen2]
    //54C [Alias Label48 -> DetailsFrame.lblScheidTrenn]
    //594 [Alias DBText2 -> DetailsFrame.dbtNummer]
    //4D0 [Alias DBEdit57 -> DetailsFrame.dbeBegtag]
    //4D4 [Alias DBEdit56 -> DetailsFrame.dbeBegmonat]
    //4D8 [Alias DBEdit55 -> DetailsFrame.dbeBegjahr]
    //4E0 [Alias DBEdit52 -> DetailsFrame.dbeStjahr]
    //4E4 [Alias DBEdit51 -> DetailsFrame.dbeStmonat]
    //4E8 [Alias DBEdit50 -> DetailsFrame.dbeSttag]
    //4F0 [Alias DBEdit49 -> DetailsFrame.dbeTauftag]
    //4F4 [Alias DBEdit48 -> DetailsFrame.dbeTaufmonat]
    //4F8 [Alias DBEdit47 -> DetailsFrame.dbeTaufjahr]
    //4FC [Alias DBEdit44 -> DetailsFrame.dbeGebjahr]
    //500 [Alias DBEdit43 -> DetailsFrame.dbeGebmonat]
    //504 [Alias DBEdit42 -> DetailsFrame.dbeGebtag]
    //50C [Alias DBEdit40 -> DetailsFrame.dbeGeschlecht]
    //510 [Alias DBComboBox7 -> DetailsFrame.dbcReligion]
    //550 [Alias Edit4 -> DetailsFrame.edtWert4]
    //554 [Alias Edit5 -> DetailsFrame.edtWert5]
    //558 [Alias Edit6 -> DetailsFrame.edtWert6]
    //564 [Alias Edit30 -> DetailsFrame.edtWert30]
    //568 [Alias Edit10 -> DetailsFrame.edtWert10]
    //56C [Alias Edit9 -> DetailsFrame.edtWert9]
    //570 [Alias Edit8 -> DetailsFrame.edtWert8]
    //574 [Alias Edit31 -> DetailsFrame.edtWert31]
    //578 [Alias Edit13 -> DetailsFrame.edtWert13]
    //57C [Alias Edit14 -> DetailsFrame.edtWert14]
    //580 [Alias Edit15 -> DetailsFrame.edtWert15]
    //584 [Alias Panel1 -> DetailsFrame.panWert1]
    //588 [Alias Label64 -> DetailsFrame.lblArtderVerbindung]
    //598 [Alias ComboBox5 -> DetailsFrame.cmbWert5]
    //58C [Alias DBEdit32 -> DetailsFrame.dbeBeruf]
    //590 [Alias DBEdit33 -> DetailsFrame.dbeVornamen]
    //7B8 [Alias ComboBox1 -> DetailsFrame.cmbWert1]
    //7BC [Alias ComboBox2 -> DetailsFrame.cmbWert2]
    //7C0 [Alias ComboBox3 -> DetailsFrame.cmbWert3]
    //86C [Alias ComboBox10 -> DetailsFrame.cmbWert10]
    //870 [Alias ComboBox11 -> DetailsFrame.cmbWert11]
    //874 [Alias ComboBox12 -> DetailsFrame.cmbWert12]
    //878 [Alias ComboBox13 -> DetailsFrame.cmbWert13]
    //87C [Alias ComboBox14 -> DetailsFrame.cmbWert14]
    //880 [Alias ComboBox15 -> DetailsFrame.cmbWert15]
    //884 [Alias ComboBox16 -> DetailsFrame.cmbWert16]
    //888 [Alias ComboBox17 -> DetailsFrame.cmbWert17]
    //88C [Alias ComboBox18 -> DetailsFrame.cmbWert18]
    //890 [Alias ComboBox19 -> DetailsFrame.cmbWert19]
    //9B4 [Alias DBEdit19 -> DetailsFrame.dbeRufname]

    destructor Destroy; override;
    procedure SetzeSuchTitel(AArt: TSucheTitelArt;
      const AName, AVorname, APartnerName, APartnerVorname: AnsiString;
      AHatPartner: Boolean);
    procedure AdressortVerlassen;
    procedure KommentarVerlassen;
    procedure SuchtrefferAuswaehlen;
    procedure SucheAbbrechen;
    procedure SuchfilterOeffnen;
    property GeschwisterTitelEreignisse: TGeschwisterTitelListe read FGeschwisterTitel;
    property GeschwisterLeerenEreignisse: TGeschwisterLeerenListe read FGeschwisterLeeren;
    property GeschwisterZeilenEreignisse: TGeschwisterZeilenListe read FGeschwisterZeilen;
    property GeschwisterSkalierenEreignisse: TGeschwisterSkalierenListe read FGeschwisterSkalieren;
    property GeschwisterZeilenhoeheEreignisse: TGeschwisterZeilenhoeheListe read FGeschwisterZeilenhoehe;
    property GeschwisterSpaltenbreitenEreignisse: TGeschwisterSpaltenbreitenListe read FGeschwisterSpaltenbreiten;
    property GalerieKontextEreignisse: TBilderGalerieKontextListe read FGalerieKontext;
    property GalerieVerlassenEreignisse: TBilderGalerieVerlassenListe read FGalerieVerlassen;
    property EheTitelEreignisse: TEheTitelListe read FEheTitel;
    property EheZeilenEreignisse: TEheZeilenListe read FEheZeilen;
    { IEheAktionen: senderlose Exit-Weiterleitung zu den Legacy-BDE-Handlern. }
    procedure EheFeldVerlassen(AAktion: TEheAktion);
    procedure EheAktionAusfuehren(Sender: TObject; AAktion: TEheAktion);
    procedure VerbindungAuswaehlen(APartnerNummer: Integer);
    procedure GeschwisterAuswaehlen(ANummer: Integer);
    procedure BruderEntwurfBeginnen;
    procedure SchwesterEntwurfBeginnen;
    procedure VerwirfAktivenPersonenEntwurf;
    { Schritt 7: nur Rohdaten und Verlassen; die Regeln liegen im VM. }
    procedure MeldeGalerieKontext(const ADatenPfad: string; ANummer: Integer;
      const ANachname, AVorname: AnsiString);
    procedure MeldeGalerieVerlassen;
    { Bewusste Abweichung 2026-12-13: BDE-Schritte des Auswahl-Tabs. Der
      Host kennt das ViewModel nicht - er empfaengt nur neutrale Auftraege. }
    { IAuswahlAktionen: senderlose BDE-Aktionen des Inline-Auswahlfilters. }
    procedure PersonSuchen(const AAuftrag: TAuswahlSuchauftrag);
    procedure PersonOeffnen(ANummer: Integer);
    procedure BuchstabeSuchen(AKey: Word);
    procedure Schliessen;
    { Legacy-Kompatibilitaets-Handler mit urspruenglicher Signatur. }
    procedure AuswahlPersonSuchen(Sender: TObject;
      const AAuftrag: TAuswahlSuchauftrag);
    procedure AuswahlPersonOeffnen(Sender: TObject; ANummer: Integer);
    procedure AuswahlBuchstabe(Sender: TObject; AKey: Word);
    procedure AuswahlZurueck(Sender: TObject);
    procedure ErgaenzeQuellenlisten(const ATitel: string);
    { Commit-Grenze fuer den fluechtigen Details-Personenentwurf. }
    { IPersonenEntwurfAktionen: explizite BDE-Grenze des Person-Entwurfs. }
    function PersonenBezugErmitteln: TPersonenBezug;
    function PersonenEntwurfBestaetigen(
      AAuftrag: TNeuePersonAuftrag): Integer;
  published
    mnuDatei: TMainMenu; //2F0
    Datei1: TMenuItem; //2F4
    Datensatz1: TMenuItem; //2F8
    neu1: TMenuItem; //2FC
    mniNeuAllgemein, mniNeuVater, mniNeuMutter, mniNeuKind,
      mniNeuPartner, mniNeuGeschwister: TMenuItem;
    mniVerbinden, mniVerbindenVater, mniVerbindenMutter,
      mniVerbindenKind, mniVerbindenPartner: TMenuItem;
    mniTrennen, mniGeheZu: TMenuItem;
    mniVaterWaehlen, mniMutterWaehlen, mniKindWaehlen,
      mniPartnerWaehlen: TMenuItem;
    N1: TMenuItem; //300
    schen1: TMenuItem; //304
    Suchen1: TMenuItem; //30C
    DatensatzNr1: TMenuItem; //310
    Datenaustausch1: TMenuItem; //314
    Listen1: TMenuItem; //318
    Vorfahren1: TMenuItem; //31C
    Nachfahren1: TMenuItem; //320
    Kalender1: TMenuItem; //324
    Bilder1: TMenuItem; //328
    Datenprfung1: TMenuItem; //32C
    Info1: TMenuItem; //330
    Datensicherung1: TMenuItem; //334
    pagWert1: TPageControl; //338
    tabAuswahl: TTabSheet; //33C
    tabBearbeiten: TTabSheet; //340
    BearbeitenFrame: TBearbeitenFrame;
    tabDetails: TTabSheet; //344
    DetailsFrame: TDetailsFrame;
    tabEhenua: TTabSheet; //348
    tabGeschwister: TTabSheet; //34C
    GeschwisterFrame: TGeschwisterFrame;
    tabText: TTabSheet; //350
    TextFrame: TTextFrame;
    Prfen1: TMenuItem; //398
    dlgWert1: TSaveDialog; //3FC
    //408 (adresskompatibler Alias des TextFrame-Memos) [Alias DBMemo1 -> TextFrame.dbmKommentar]
    Datensichern1: TMenuItem; //410
    dlgWert12: TOpenDialog; //414
    Datenlschen1: TMenuItem; //418
    //424 (adresskompatibler Alias des Frame-Grids) [Alias DBGrid1 -> AuswahlFrame.dbgPersonen]
    AuswahlFrame: TAuswahlFrame;
    GregorianischerKalender1: TMenuItem; //428
    FrzRevolutionskalender1: TMenuItem; //42C
    Osterberechnung1: TMenuItem; //430
    ChristlicheNamenstage1: TMenuItem; //434
    N3: TMenuItem; //438
    IDSatznr1: TMenuItem; //43C
    IDslschen1: TMenuItem; //440
    N4: TMenuItem; //444
    mnuVerbindungeinf252gen: TPopupMenu; //45C
    mnuKindeinf252gen: TPopupMenu; //460
    Verbindungeinfgen1: TMenuItem; //464
    Verbindunglschen1: TMenuItem; //468
    Kindereinfgen1: TMenuItem; //46C
    Kinderentfernen1: TMenuItem; //470
    Ruhemodus1: TMenuItem;
    beenden1: TMenuItem; //47C
    tabWert7: TTabSheet; //480
    SucheFrame: TSucheFrame;
    EheFrame: TEheFrame;   { W3: Frame des 4. Tabs }
    tabAdresse: TTabSheet; //484
    AdresseFrame: TAdresseFrame;
    //488 (adresskompatibler Alias des Such-Frames) [Alias DBGrid2 -> SucheFrame.grdSuchtreffer]
    //5A4 [Alias StringGrid3 -> EheFrame.grdPartner]
    //5D8 [Alias Label67 -> EheFrame.lblWert67]
    //5DC [Alias DBEdit35 -> EheFrame.dbeHtag]
    //5E0 [Alias DBEdit36 -> EheFrame.dbeHmonat]
    //5E4 [Alias DBEdit37 -> EheFrame.dbeHjahr]
    //5E8 [Alias DBEdit38 -> EheFrame.dbeTrauz]
    //5EC [Alias DBEdit39 -> EheFrame.dbeSatag]
    //5F0 [Alias DBEdit41 -> EheFrame.dbeSamonat]
    //5F4 [Alias DBEdit45 -> EheFrame.dbeSajahr]
    //5F8 [Alias DBEdit46 -> EheFrame.dbeSatrauz]
    //5FC [Alias DBComboBox1 -> EheFrame.dbcVerbind]
    //600 [Alias DBEdit61 -> EheFrame.dbeSchtag]
    //604 [Alias DBEdit62 -> EheFrame.dbeSchmonat]
    //608 [Alias DBEdit63 -> EheFrame.dbeSchjahr]
    Filter1: TMenuItem; //610
    ID1: TMenuItem; //614
    N2: TMenuItem; //618
    aus1: TMenuItem; //61C
    Datenschutzein1: TMenuItem; //620
    Datenschutzaus1: TMenuItem; //624
    N5: TMenuItem; //628
    mnuVatereinf252gen: TPopupMenu; //630
    mnuMuttereinf252gen: TPopupMenu; //634
    Vatereinfgen1: TMenuItem; //638
    Vaterentfernen1: TMenuItem; //63C
    Muttereinfgen1: TMenuItem; //640
    Mutterentfernen1: TMenuItem; //644
    //648 [Alias Label69 -> EheFrame.lblWochentagKirchlich]
    //64C [Alias Label71 -> EheFrame.lblWochentagTrennung]
    //650 [Alias Label70 -> EheFrame.lblWochentagStandesamt]
    Name1: TMenuItem; //654
    Druckereinstellung1: TMenuItem; //658
    Bildschirmdrucken1: TMenuItem; //65C
    N6: TMenuItem; //660
    dlgWert13: TPrintDialog; //664
    ExcelExport1: TMenuItem; //668
    N8: TMenuItem; //66C
    Partnersuche1: TMenuItem; //670
    GlobaleSuche1: TMenuItem; //678
    LetzteSuche1: TMenuItem; //67C
    anzeigen1: TMenuItem; //680
    Hilfe1: TMenuItem; //684
    N10: TMenuItem; //688
    mnuProgrammInfo: TMenuItem; //68C
    Hausname1: TMenuItem; //690
    N11: TMenuItem; //694
    Namensliste1: TMenuItem; //698
    allePersonen1: TMenuItem; //69C
    frbestimmtenOrt1: TMenuItem; //6A0
    Ortsliste1: TMenuItem; //6A4
    allePersonen2: TMenuItem; //6A8
    Probandenname1: TMenuItem; //6AC
    FamGrafik1: TMenuItem; //6B0
    einfgen1: TMenuItem; //6B4
    OpenPictureDialog1: TOpenPictureDialog; //6BC
    entfernen1: TMenuItem; //6C4
    Grafik1: TMenuItem; //6C8
    GrafikFaecher: TMenuItem;
    Grafikneu1: TMenuItem; //6CC
    Familienblatt2: TMenuItem; //6D0
    Liste1: TMenuItem; //6D4
    N13: TMenuItem; //6D8
    FOKODateierstellen1: TMenuItem; //6DC
    N14: TMenuItem; //6E0
    inyTafelerstellen1: TMenuItem; //6E4
    FOKODateieditieren1: TMenuItem; //6E8
    N15: TMenuItem; //6EC
    OFBDruck1: TMenuItem; //6F0
    N16: TMenuItem; //6F4
    alleBilderentfernen1: TMenuItem; //6F8
    N17: TMenuItem; //700
    bmpjpg1: TMenuItem; //704
    N18: TMenuItem; //708
    GedcomDateischreiben1: TMenuItem; //70C
    GedcomDateieinlesen1: TMenuItem; //710
    GedcomXMLschreiben1: TMenuItem; //714
    N19: TMenuItem; //718
    GedcomXMLeinlesen1: TMenuItem; //71C
    Grafikalt1: TMenuItem; //720
    Listen2: TMenuItem; //724
    N21: TMenuItem; //728
    N7: TMenuItem; //72C
    N22: TMenuItem; //730
    AHNENDOSeinlesen1: TMenuItem; //734
    OSBeinlesen1: TMenuItem; //738
    Adressendateischreiben1: TMenuItem; //73C
    geschachtelt1: TMenuItem; //76C
    N24: TMenuItem; //770
    GrafikI1: TMenuItem; //774
    Spitzenahnen1: TMenuItem; //77C
    Proband1: TMenuItem; //780
    allePersonen3: TMenuItem; //784
    Basisahnen1: TMenuItem; //788
    N25: TMenuItem; //78C
    N20: TMenuItem; //794
    Verwandtschaft1: TMenuItem; //798
    FamilienblattHTML1: TMenuItem; //79C
    N12: TMenuItem; //7A0
    OrtsDatei1: TMenuItem; //7A4
    NamensListeeditieren1: TMenuItem; //7A8
    N26: TMenuItem; //7AC
    Listenaktualisieren1: TMenuItem; //7B0
    QuellenListeeditieren1: TMenuItem; //7C4
    N27: TMenuItem; //7C8
    drucken1: TMenuItem; //7CC
    //7FC (adresskompatibler Alias des Adress-Frames) [Alias DBEdit1 -> AdresseFrame.dbeTelefon]
    N29: TMenuItem; //834
    DoppelteEintrge1: TMenuItem; //838
    N30: TMenuItem; //83C
    nichtverknpfteBeziehungen1: TMenuItem; //840
    Einzelpersonen1: TMenuItem; //844
    bernehmen1: TMenuItem; //84C
    Neu2: TMenuItem; //850
    //894 [Alias ComboBox20 -> EheFrame.cmbWert20]
    //898 [Alias ComboBox21 -> EheFrame.cmbWert21]
    //89C [Alias ComboBox22 -> EheFrame.cmbWert22]
    //8A0 [Alias ComboBox23 -> EheFrame.cmbWert23]
    //8A4 [Alias ComboBox24 -> EheFrame.cmbWert24]
    //8A8 [Alias ComboBox25 -> EheFrame.cmbWert25]
    //8AC (adresskompatibler Alias des Adress-Frames) [Alias ComboBox26 -> AdresseFrame.cmbAdressort]
    BerufeVerwaltung1: TMenuItem; //8B0
    N28: TMenuItem; //8D8
    EhenKiordnen1: TMenuItem; //8DC
    PrinterSetupDialog1: TPrinterSetupDialog; //8E0
    N31: TMenuItem; //8F8
    Fenstertitelndern1: TMenuItem; //8FC
    Quellenliste1: TMenuItem; //900
    HofnamenVerwaltung1: TMenuItem; //904
    Vettern1: TMenuItem; //928
    Basen1: TMenuItem; //92C
    tabBilder: TTabSheet; //930
    BilderGalerie: TBilderGalerieFrame;
    ColorDialog1: TColorDialog; //9AC
    GebDatumTaufdatum1: TMenuItem; //9BC
    N32: TMenuItem; //9C0
    SicherungsDateieinlesen2: TMenuItem; //9C4
    procedure listen_akt; //005F0AF0
    procedure ComboBox1Exit; //00603A50
    procedure DBLookupComboBox17Exit; //00603740
    procedure DBLookupComboBox16Exit; //006038A8
    procedure tabBearbeitenExit(Sender: TObject); //00603D50
    procedure DBLookupComboBox12MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer); //00603EE0
    procedure ComboBox2Exit; //00603B50
    procedure ComboBox3Exit; //00603C50
    procedure tabWert7Enter(Sender: TObject); //006036AC
    procedure FamilienblattHTML1Click(Sender: TObject); //00602D2C
    procedure OrtsDatei1Click(Sender: TObject); //00602E00
    procedure DBEdit69Change(Sender: TObject); //00602C14
    procedure Datensatz1Click(Sender: TObject);
    procedure NeueFamilienpersonClick(Sender: TObject);
    procedure FamilienpersonWaehlenClick(Sender: TObject);
    procedure tabWert7Exit(Sender: TObject);
    procedure mnuVerbindungeinf252genPopup(Sender: TObject); //00602C34
    procedure gridanp; //005D3EF8
    procedure NamensListeeditieren1Click(Sender: TObject); //00603678
    procedure DBLookupComboBox4MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer); //00602F3C
    procedure DBLookupComboBox17MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer); //006034D8
    procedure Einzelpersonenmarkieren1Click(Sender: TObject); //00605A2C
    procedure DBLookupComboBox4Enter; //00606D80
    procedure DBGrid3KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState); //006059E4
    procedure DBLookupComboBox7Enter; //00606D8C
    procedure DBLookupComboBox8Enter; //00606D90
    procedure DBLookupComboBox5Enter; //00606D84
    procedure DBLookupComboBox6Enter; //00606D88
    procedure DBGrid3DblClick(Sender: TObject); //00605814
    procedure QuellenListeeditieren1Click(Sender: TObject); //00604810
    procedure Quellesuchen1Click; //00604820
    procedure DBLookupComboBox19MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer); //006044C4
    procedure DBLookupComboBox19Click; //006047EC
    procedure AdoptionsartAuswahlGeaendert(Sender: TObject); //006053EC
    procedure AdoptionsartFeldVerlassen(Sender: TObject); //00605754
    procedure drucken1Click(Sender: TObject); //0060482C
    procedure SetzeListenVorschaustandard; //005F0170
    procedure druck(ATitel, AUntertitel: string); //005EFF30
    procedure vorf_erm2(ANummer: Integer; AText: AnsiString; var AFlag: Integer); //00600F50
    procedure Hilfe1Click(Sender: TObject); //006023F4
    procedure GrafikI1Click(Sender: TObject); //00600D58
    procedure Grafikalt1Click(Sender: TObject); //006022BC
    procedure allePersonen3Click(Sender: TObject); //006024D0
    procedure Basisahnen1Click(Sender: TObject); //00602544
    procedure Listen; //005FBF0C
    procedure Proband1Click(Sender: TObject); //0060243C
    procedure Adressendateischreiben1Click(Sender: TObject); //005FD964
    procedure tabAdresseEnter(Sender: TObject); //005FD9DC
    procedure Listen2Click(Sender: TObject); //005FD640
    procedure Button1Click(Sender: TObject); //005FD6A0
    procedure geschachtelt1Click(Sender: TObject); //005FE844
    procedure AHNENDOSeinlesen1Click(Sender: TObject); //005FDAA4
    procedure OSBeinlesen1Click(Sender: TObject); //005FDD0C
    procedure pagWert1Exit(Sender: TObject); //00602BE0
    procedure FormActivate(Sender: TObject); //00602BF0
    procedure aspitz(ASender: TObject); //005E4C30
    procedure pspitz(ASender: TObject); //005E4D60
    procedure basahnen(ASender: TObject); //005E4AB8
    procedure Quellenliste1Click(Sender: TObject); //0060E890
    procedure tabAuswahlShow(Sender: TObject); //0060EAF0
    procedure fcapt; //0060E714
    procedure Fenstertitelndern1Click(Sender: TObject); //0060E888
    procedure HofnamenVerwaltung1Click(Sender: TObject); //0060EF00
    procedure Vettern1Click(Sender: TObject); //0060EF34
    procedure Verwandtschaft1Click(Sender: TObject); //0060EC94
    procedure EhenKiordnen1Click(Sender: TObject); //0060DDA4
    procedure EheortVerlassen(Sender: TObject); //0060D28C
    procedure SchreibeQuellenfeld(Sender: TObject); //0060D780
    procedure StringGrid5MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer); //0060C3A8
    procedure AktualisierePersonennameOderOrt(Sender: TObject); //0060C678
    procedure tabEhenuaShow(Sender: TObject); //0060DDA0
    procedure BerufeVerwaltung1Click(Sender: TObject); //0060DB58
    procedure GebDatumTaufdatum1Click(Sender: TObject); //006180D8
    procedure DBEdit10Change(Sender: TObject); //006180CC
    procedure DBMemo1Exit(Sender: TObject); //006180D0
    procedure GeschwisterPersonOeffnen(Sender: TObject; ANummer: Integer); //005E7654 Kompatibilitaetseinstieg
    function GalerieTauschBestaetigen(Sender: TObject;
      const AFrage: string): Boolean; //Ziel der Galerie-Rueckfrage (Schritt 7), publiziert fuer AHNBilderGalerieVerdrahtung
    procedure GalerieTauschAbgeschlossen(Sender: TObject;
      const AAnzeigeDatei: string); //Image1-Refresh (Schritt 7), publiziert fuer AHNBilderGalerieVerdrahtung
    procedure mnuKindeinf252genPopup(Sender: TObject); //00618938
    procedure Lb_speich(Sender: TObject); //006184B0
    procedure DBEdit9Change(Sender: TObject); //006180C8
    procedure Image2Click(Sender: TObject); //00614074
    procedure tabBilderShow(Sender: TObject); //00615FD8
    procedure Basen1Click(Sender: TObject); //0061182C
    procedure tabBearbeitenShow(Sender: TObject); //00614068
    procedure DBEdit5MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer); //006180BC
    procedure DBEdit8Change(Sender: TObject); //006180C4
    procedure tabBilderExit(Sender: TObject); //00617F78
    procedure ComboBox4DblClick(Sender: TObject); //006180B8
    procedure Vorlist(Sender: TObject); //00607C78
    procedure DBLookupComboBox6KeyPress(Sender: TObject; var Key: Char); //0060746C
    procedure DBLookupComboBox7KeyPress(Sender: TObject; var Key: Char); //006074AC
    procedure DBLookupComboBox4KeyPress(Sender: TObject; var Key: Char); //006073EC
    procedure DBLookupComboBox5KeyPress(Sender: TObject; var Key: Char); //0060742C
    procedure DBLookupComboBox10KeyPress(Sender: TObject; var Key: Char); //006074FC
    procedure DBLookupComboBox11KeyPress(Sender: TObject; var Key: Char); //00607504
    procedure DBLookupComboBox8KeyPress(Sender: TObject; var Key: Char); //006074EC
    procedure DBLookupComboBox9KeyPress(Sender: TObject; var Key: Char); //006074F4
    procedure Einzelpersonen1Click(Sender: TObject); //006073B8
    procedure DBLookupComboBox11Enter; //00606D9C
    procedure DBLookupComboBox1Enter; //00606DA0
    procedure DBLookupComboBox9Enter; //00606D94
    procedure DBLookupComboBox10Enter; //00606D98
    procedure NichtverknpfteBeziehungen1Click(Sender: TObject); //00606DAC
    procedure DoppelteEintrge1Click(Sender: TObject); //00607310
    procedure DBLookupComboBox2Enter; //00606DA4
    procedure DBLookupComboBox3Enter; //00606DA8
    procedure DBLookupComboBox18KeyPress(Sender: TObject; var Key: Char); //00607704
    procedure DBLookupComboBox19KeyPress(Sender: TObject; var Key: Char); //00607744
    procedure DBLookupComboBox13KeyPress(Sender: TObject; var Key: Char); //00607684
    procedure DBLookupComboBox14KeyPress(Sender: TObject; var Key: Char); //006076C4
    procedure DBLookupComboBox22KeyPress(Sender: TObject; var Key: Char); //0060781C
    procedure bernehmen1Click(Sender: TObject); //0060785C
    procedure DBLookupComboBox20KeyPress(Sender: TObject; var Key: Char); //0060778C
    procedure DBLookupComboBox21KeyPress(Sender: TObject; var Key: Char); //006077D4
    procedure DBLookupComboBox12KeyPress(Sender: TObject; var Key: Char); //00607644
    procedure ComboBox3KeyPress(Sender: TObject; var Key: Char); //0060759C
    procedure DBLookupComboBox1KeyPress(Sender: TObject; var Key: Char); //006075E4
    procedure ComboBox1KeyPress(Sender: TObject; var Key: Char); //0060750C
    procedure ComboBox2KeyPress(Sender: TObject; var Key: Char); //00607554
    procedure DBLookupComboBox16KeyPress(Sender: TObject; var Key: Char); //006075FC
    procedure DBLookupComboBox17KeyPress(Sender: TObject; var Key: Char); //0060763C
    procedure DBLookupComboBox2KeyPress(Sender: TObject; var Key: Char); //006075EC
    procedure DBLookupComboBox3KeyPress(Sender: TObject; var Key: Char); //006075F4
    procedure Verbindungeinfgen1Click(Sender: TObject); //005E844C
    procedure DBGrid2DblClick(Sender: TObject); //005E89E8
    procedure Kinderentfernen1Click(Sender: TObject); //005E7870
    procedure Kindereinfgen1Click(Sender: TObject); //005E7A14
    procedure StringGrid3Click(Sender: TObject); //005E9118
    procedure tabEhenuaExit(Sender: TObject); //005E9330
    procedure tabWert7MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer); //005E8F94
    procedure tabEhenuaEnter(Sender: TObject); //005E8FC4
    procedure Ruhemodus1Click(Sender: TObject);
    procedure beenden1Click(Sender: TObject); //005E7844
    procedure tabAuswahlMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer); //005E62D4
    procedure Verbindunglschen1Click(Sender: TObject); //005E60B8
    procedure StringGrid4DblClick(Sender: TObject); //005E7654
    procedure DBGrid1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState); //005E7728
    procedure tabGeschwisterEnter(Sender: TObject); //005E683C
 //005E6304
    procedure datcheck(p1, p2, p3: string); //005D859C
    procedure kinderanz; //005D6E2C
    procedure eltanz; //005D76D0
    procedure StringGrid1DblClick(Sender: TObject); //005D93E8
    procedure StringGrid2DblClick(Sender: TObject); //005D94C0
    procedure Edit1DblClick(Sender: TObject); //005DCBD4
    procedure Edit2DblClick(Sender: TObject); //005DCC94
    procedure DatensatzNr1Click(Sender: TObject); //005D9598
    procedure Prfen1Click(Sender: TObject); //005D9778
    procedure DBNavigator1Click(Sender: TObject); //005D93B8
    procedure neu1Click(Sender: TObject); //005D8B60
    procedure speich1; //005D78BC
    procedure FormCreate(Sender: TObject); //005D4E28
    procedure FormClose(sender:tobject;var action:tcloseaction); //005D879C
    procedure ehenanz; //005D6604
    procedure FormShow(Sender: TObject); //005D92AC
    procedure schen1Click(Sender: TObject); //005D8E30
    procedure DBNavigator1BeforeAction(Sender: TObject; Button: TNavigateBtn); //005D92A4
    procedure DBGrid1DblClick(Sender: TObject); //005E2C2C
    procedure anzeigen; //005D42BC
    procedure FormShortCut(var Msg: TWMKey; var Handled: Boolean);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormKeyPress(Sender: TObject; var Key: Char); //005E28AC
    procedure pagWert1MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure tabTextEnter(Sender: TObject); //005E28CC
    procedure IDslschen1Click(Sender: TObject); //005E53B4
    procedure tabAuswahlExit(Sender: TObject); //005E4FB0
    procedure IDSatznr1Click(Sender: TObject); //005E4FC4
    procedure Datenlschen1Click(Sender: TObject); //005E2064
    procedure Sikoein; //005DF5EC
    procedure tabdisab; //005D8754
    procedure lab18ein; //005D8704
    procedure datsich; //005DCD54
    procedure Datensichern1Click(Sender: TObject); //005E1DC0
    procedure tabenab; //005D8778
    procedure SicherungsDateieinlesen1Click(Sender: TObject); //005E1D2C
    procedure ChristlicheNamenstage1Click(Sender: TObject); //005FA138
    procedure FamGrafik1Click(Sender: TObject); //005FA868
    procedure famblattx_daten(const APraefix: AnsiString); //005F2F6C
    procedure Osterberechnung1Click(Sender: TObject); //005FA0EC
    procedure entfernen1Click(Sender: TObject); //005FAFD4
    procedure Listenaktualisieren1Click(Sender: TObject); //005FB1A0
    procedure einfgen1Click(Sender: TObject); //005FA898
    procedure UpDown1Click(Sender: TObject; AButton: TUDBtnType); //005FAC9C
    procedure FamblHTML; //005F53E4
    procedure allePersonen1Click(Sender: TObject); //005F0AA4
    procedure Probandenname1Click(Sender: TObject); //005F26E0
    procedure StringGrid2RowMoved(Sender: TObject; FromIndex, ToIndex: Longint); //005EFD84
    procedure frbestimmtenOrt1Click(Sender: TObject); //005F02D8
    procedure Browser1Click; //005F2F00
    procedure FormResize(Sender:TObject); //005F2F3C
    procedure allePersonen2Click(Sender: TObject); //005F2E20
    procedure Browser(AUrl: AnsiString); //005F2E6C
    procedure OFBDruck1Click(Sender: TObject); //005FC700
    procedure alleBilderentfernen1Click(Sender: TObject); //005FCB20
    procedure FOKODateieditieren1Click(Sender: TObject); //005FC67C
    procedure GedcomDateieinlesen1Click(Sender: TObject); //005FCDA0
    procedure GedcomDateischreiben1Click(Sender: TObject); //005FD330
    procedure bild_entf; //005FC794
    procedure bmpjpg1Click(Sender: TObject); //005FCC0C
    procedure inyTafelerstellen1Click(Sender: TObject); //005FC5B0
    procedure Familienblatt2Click(Sender: TObject); //005FB580
    procedure Grafik1Click(Sender: TObject); //005FB294
    procedure GrafikFaecherClick(Sender: TObject);
    procedure Grafikneu1Click(Sender: TObject); //005FB3CC
    procedure Liste1Click(Sender: TObject); //005FBEAC
    procedure FOKODateierstellen1Click(Sender: TObject); //005FC4F0
    procedure showpreview(Page: Integer); //005FBD5C
    procedure GlobaleSuche1Click(Sender: TObject); //005FBD98
    procedure StringGrid1RowMoved(Sender: TObject; FromIndex, ToIndex: Longint); //005EFBF4
    procedure mnuVatereinf252genPopup(Sender: TObject); //005EB760
    procedure mnuMuttereinf252genPopup(Sender: TObject); //005EB870
    procedure elem(art: AnsiString); //005E8284
    procedure elem_leer; //005E81BC
    procedure Vatereinfgen1Click(Sender: TObject); //005EBB58
    procedure Muttereinfgen1Click(Sender: TObject); //005EBEB0
    procedure Vaterentfernen1Click(Sender: TObject); //005EB980
    procedure Mutterentfernen1Click(Sender: TObject); //005EBA6C
    procedure aus1Click(Sender: TObject); //005E9B54
    procedure Datenschutzein1Click(Sender: TObject); //005E9D04
    procedure ID1Click(Sender: TObject); //005E98B0
    procedure tabDetailsEnter(Sender: TObject); //005EB350
    procedure Datenschutzaus1Click(Sender: TObject); //005EA0B0
    procedure tabDetailsExit(Sender: TObject); //005EA2B8
    procedure anzeigen1Click(Sender: TObject); //005EF6DC
    procedure GregorianischerKalender1Click(Sender: TObject); //005EF700
    procedure StringGrid5DblClick(Sender: TObject); //005EF620
    procedure Hausname1Click(Sender: TObject); //005EF944
    procedure drucken2Click; //005D3ED0
    procedure FrzRevolutionskalender1Click(Sender: TObject); //005EF778
    procedure mnuProgrammInfoClick(Sender: TObject); //005EF7F0
    procedure Partnersuche1Click(Sender: TObject); //005EED2C
    procedure tabBearbeitenEnter(Sender: TObject); //005EC208
    procedure Bildschirmdrucken1Click(Sender: TObject); //005EC6C4
    procedure ExcelExport1Click(Sender: TObject); //005EC774
    procedure Name1Click(Sender: TObject); //005EC3F4
    procedure Druckereinstellung1Click(Sender: TObject); //005EC69C
  end;

var
  Form1: TForm1;

implementation

uses
  AHNGlobals, AHNPersonenNummern, AHNHelpers, AHNAnzeigeVM, AHNVorfahrenAusgabeVM, AHNBildService, AHNKonfiguration, AHNGeschwisterVerdrahtung, AHNBilderGalerieVerdrahtung, AHNEheVerdrahtung, AHNVirtuelleFelder, AHNNamenstageHTML, AHNOrtskorrektur, Printers, Graphics, Math, StrUtils, TypInfo, AHNDatenmodul, AHNImportExport, AHNStart, AHNSicherungStream, AHNBeendenSicherung,
  AHNFamilienMenueVM, AHNDatenSchema, AHNDatenmodulUIStrings, AHNProgrammUIStrings, AHNZeichenHelfer, AHNProfil,
  AHNKindEinfuegen, AHNSplash, AHNUeber, AHNBrowserOstern, AHNFamiliengrafik, AHNGrafikoptionen, AHNVerwandtschaftsgrafik, AHNOrtsliste, AHNDruckvorschau, AHNFokoErstellen,
  AHNListenvorschauKomposition, AHNGlobaleSucheDruckKomposition,
  AHNQuellenlisteDruckKomposition, AHNOrtslisteDruckKomposition,
  AHNPersonenlisteDruckKomposition,
  AHNFamilienblattDruckKomposition, AHNInterneBerichtOptionen,
  AHNSpitzbasisVertrag, AHNSpitzbasisDruckKomposition, AHNListenText, AHNExcelExport, AHNFamilienblattHTML, AHNFamilienblattVertrag,
  AHNGeschachtelteNachfahrenKomposition,
  AHNFokoBearbeiten, AHNTinyTafelParameter, AHNOFBParameter, AHNNamensliste, AHNQuellenliste, AHNBerufsliste, AHNHofnamenliste, AHNGlobaleSuche, AHNRevolutionskalender, AHNGregorianischerKalender, AHNListenParameter, AHNFamilienblattParameter, AHNFokoVergleichParameter, AHNOrtBearbeiten, AHNGedcomSchreiben,
    AHNFokoFeldauswahl, AHNFrameGrafik, AHNAdoptionKandidaten,
    AHNAdoptionAnzeige, AHNGedcomExportModell;
{$R ..\Forms\Hauptfenster.DFM}

type
    TGridSpaltenbreiten = array of Integer;

    TVertikaleSteuerungsMetrik = class
    public
      Steuerelement: TControl;
      ElternHoehe, ElternBreite, Links, Oben, Hoehe, Breite: Integer;
      FontHoehe, RasterZeilenhoehe, ComboItemHoehe, TitelFontHoehe: Integer;
      GridSpaltenbreiten: TGridSpaltenbreiten;
    end;

function LeseFontHoehe(AControl: TControl): Integer;
var
  PropInfo: PPropInfo;
  FontObjekt: TObject;
begin
  Result := 0;
  PropInfo := GetPropInfo(AControl.ClassInfo, 'Font');
  if PropInfo = nil then Exit;
  FontObjekt := GetObjectProp(AControl, PropInfo);
  if FontObjekt is TFont then
    Result := TFont(FontObjekt).Height;
end;

procedure SetzeFontHoehe(AControl: TControl; AHoehe: Integer);
var
  PropInfo: PPropInfo;
  FontObjekt: TObject;
begin
  PropInfo := GetPropInfo(AControl.ClassInfo, 'Font');
  if PropInfo = nil then Exit;
  FontObjekt := GetObjectProp(AControl, PropInfo);
  if FontObjekt is TFont then
    TFont(FontObjekt).Height := AHoehe;
end;

function LeseRasterZeilenhoehe(AControl: TControl): Integer;
var
  PropInfo: PPropInfo;
begin
  Result := 0;
  if not (AControl is TCustomGrid) then Exit;
  PropInfo := GetPropInfo(AControl.ClassInfo, 'DefaultRowHeight');
  if PropInfo <> nil then
    Result := GetOrdProp(AControl, PropInfo);
end;

procedure SetzeRasterZeilenhoehe(AControl: TControl; AHoehe: Integer);
var
  PropInfo: PPropInfo;
begin
  if not (AControl is TCustomGrid) then Exit;
  PropInfo := GetPropInfo(AControl.ClassInfo, 'DefaultRowHeight');
  if PropInfo <> nil then
    SetOrdProp(AControl, PropInfo, AHoehe);
end;

function LeseComboItemHoehe(AControl: TControl): Integer;
var
  PropInfo: PPropInfo;
begin
  Result := 0;
  if not (AControl is TCustomComboBox) then Exit;
  PropInfo := GetPropInfo(AControl.ClassInfo, 'ItemHeight');
  if PropInfo <> nil then
    Result := GetOrdProp(AControl, PropInfo);
  if (Result <= 0) and (AControl is TCodeComboBox) then
  begin
    Result := Round(Abs(LeseFontHoehe(AControl)) * 1.25);
    if Result < 1 then Result := 1;
  end;
end;

procedure SetzeComboItemHoehe(AControl: TControl; AHoehe: Integer);
var
  PropInfo: PPropInfo;
begin
  if not (AControl is TCustomComboBox) then Exit;
  if AControl is TCodeComboBox then
  begin
    TCodeComboBox(AControl).SetzeItemHoehe(AHoehe);
    Exit;
  end;
  PropInfo := GetPropInfo(AControl.ClassInfo, 'ItemHeight');
  if PropInfo <> nil then
    SetOrdProp(AControl, PropInfo, AHoehe);
end;

{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

{ The birthday-age and weekday calculations live in AHNWinModel. The
  data module reads the relevant table fields; these legacy wrappers update
  the corresponding labels only. }

procedure TForm1.SammleWert(const AWert: string);
begin
  if FSammelListe <> nil then
    FSammelListe.Add(AWert);
end;

procedure TForm1.AddComboJob(ACombo: TComboBox; AListe: TStringList);
begin
  if (ACombo = nil) or (AListe = nil) or (FComboJobCount > High(FComboJobs)) then
    Exit;
  FComboJobs[FComboJobCount] := ACombo;
  FComboJobListen[FComboJobCount] := AListe;
  FComboJobIndex[FComboJobCount] := 0;
  { Die Listen sind bereits sortiert. Ein sortiertes Combo wuerde jedes
    Add einsortieren; unsortiert anhaengen ist deutlich schneller und die
    sichtbare Reihenfolge bleibt sortiert. }
  ACombo.Sorted := False;
  ACombo.Items.Clear;
  ACombo.Items.BeginUpdate;
  FComboJobOffen[FComboJobCount] := True;
  Inc(FComboJobCount);
end;

procedure TForm1.SchliesseComboJob(AJob: Integer);
begin
  if (AJob >= 0) and (AJob < FComboJobCount) and FComboJobOffen[AJob] then
  begin
    FComboJobOffen[AJob] := False;
    FComboJobs[AJob].Items.EndUpdate;
  end;
end;

procedure TForm1.SchliesseAlleComboJobs;
var
  K: Integer;
begin
  for K := 0 to FComboJobCount - 1 do
    SchliesseComboJob(K);
  FComboJobCount := 0;
end;

procedure TForm1.PlaneComboFuelle;
begin
  SchliesseAlleComboJobs;
  FComboJobCount := 0;
  FComboJobNext := 0;
  { Zuerst die im Start-Tab sichtbare Namensliste, danach die Listen der
    anderen Tabs. }
  AddComboJob(BearbeitenFrame.cmbWert4, FPendingNamen);
  AddComboJob(DetailsFrame.cmbWert10, FPendingNamen);
  AddComboJob(DetailsFrame.cmbWert11, FPendingQuellen);
  AddComboJob(DetailsFrame.cmbWert12, FPendingQuellen);
  AddComboJob(DetailsFrame.cmbWert13, FPendingQuellen);
  AddComboJob(DetailsFrame.cmbWert14, FPendingQuellen);
  AddComboJob(DetailsFrame.cmbWert15, FPendingQuellen);
  AddComboJob(EheFrame.cmbWert23, FPendingQuellen);
  AddComboJob(EheFrame.cmbWert24, FPendingQuellen);
  AddComboJob(EheFrame.cmbWert25, FPendingQuellen);
  if FComboJobCount = 0 then
    Exit;
  if FComboFuelleTimer = nil then
  begin
    FComboFuelleTimer := TTimer.Create(Self);
    FComboFuelleTimer.Interval := 10;
    FComboFuelleTimer.OnTimer := ComboFuelleTimerTick;
  end;
  FComboFuelleTimer.Enabled := True;
  AHNProfilLog(Format('PlaneComboFuelle gestartet (%d Jobs)', [FComboJobCount]));
end;

procedure TForm1.ComboFuelleTimerTick(Sender: TObject);
var
  StartTick: DWORD;
  Job, K, N: Integer;
  Combo: TComboBox;
  Liste: TStringList;
  Gefunden, AlleFertig: Boolean;
begin
  if (FComboFuelleTimer = nil) or (FComboJobCount = 0) then
    Exit;
  StartTick := GetTickCount;
  try
    { Job 0 (sichtbare Namensliste im Start-Tab) zuerst fuellen. }
    if (FComboJobCount > 0) and
       (FComboJobIndex[0] < FComboJobListen[0].Count) then
    begin
      Combo := FComboJobs[0];
      Liste := FComboJobListen[0];
      while (FComboJobIndex[0] < Liste.Count) and
            (GetTickCount - StartTick < 10) do
      begin
        Combo.Items.Add(Liste[FComboJobIndex[0]]);
        Inc(FComboJobIndex[0]);
      end;
      if FComboJobIndex[0] < Liste.Count then
        Exit;
      SchliesseComboJob(0);
      AHNProfilLog('ComboFuelle: sichtbare Namensliste fertig');
      FComboJobNext := 1;
    end;

    { Die uebrigen Combos reihum in kleinen Zeitscheiben fuellen. }
    if FComboJobCount > 1 then
      while GetTickCount - StartTick < 10 do
      begin
        Gefunden := False;
        Job := 1;
        for K := 0 to FComboJobCount - 2 do
        begin
          Job := 1 + ((FComboJobNext - 1 + K) mod (FComboJobCount - 1));
          if FComboJobIndex[Job] < FComboJobListen[Job].Count then
          begin
            Gefunden := True;
            Break;
          end;
        end;
        if not Gefunden then
          Break;
        FComboJobNext := Job + 1;
        if FComboJobNext >= FComboJobCount then
          FComboJobNext := 1;
        Combo := FComboJobs[Job];
        Liste := FComboJobListen[Job];
        N := 0;
        while (FComboJobIndex[Job] < Liste.Count) and (N < 16) and
              (GetTickCount - StartTick < 10) do
        begin
          Combo.Items.Add(Liste[FComboJobIndex[Job]]);
          Inc(FComboJobIndex[Job]);
          Inc(N);
        end;
        if FComboJobIndex[Job] >= Liste.Count then
          SchliesseComboJob(Job);
      end;

    AlleFertig := True;
    for K := 0 to FComboJobCount - 1 do
      if FComboJobIndex[K] < FComboJobListen[K].Count then
      begin
        AlleFertig := False;
        Break;
      end;
    if AlleFertig then
    begin
      FComboFuelleTimer.Enabled := False;
      FComboJobCount := 0;
      FreeAndNil(FPendingNamen);
      FreeAndNil(FPendingQuellen);
      AHNProfilLog('ComboFuelle fertig');
    end;
  except
    { Ein Fehler beim Fuellen darf die Anwendung nicht anhalten. }
    FComboFuelleTimer.Enabled := False;
    SchliesseAlleComboJobs;
  end;
end;

procedure TForm1.PumpeSplash;
begin
  if Form8 <> nil then
  begin
    Form8.Update;
    Application.ProcessMessages;
  end;
end;

const
  WM_XBUTTONDOWN_LEERLAUF = $020B;
  WM_XBUTTONDBLCLK_LEERLAUF = $020D;
  WM_MOUSEHWHEEL_LEERLAUF = $020E;

function IstLeerlaufEingabe(const AMsg: TMsg): Boolean;
begin
  case AMsg.message of
    WM_KEYDOWN, WM_SYSKEYDOWN, WM_LBUTTONDOWN, WM_LBUTTONDBLCLK,
    WM_RBUTTONDOWN, WM_RBUTTONDBLCLK, WM_MBUTTONDOWN, WM_MBUTTONDBLCLK,
    WM_MOUSEMOVE, WM_NCMOUSEMOVE, WM_MOUSEWHEEL, WM_MOUSEHWHEEL_LEERLAUF,
    WM_XBUTTONDOWN_LEERLAUF, WM_XBUTTONDBLCLK_LEERLAUF, WM_CONTEXTMENU:
      Result := True;
    WM_ACTIVATE:
      Result := AMsg.wParam <> WA_INACTIVE;
    WM_ACTIVATEAPP:
      Result := AMsg.wParam <> 0;
    WM_SETFOCUS:
      Result := True;
  else
    Result := False;
  end;
end;

procedure TForm1.TabellenLeerlaufStarten(AAuchOhneAutomatik: Boolean = False);
begin
  if FTabellenLeerlauf <> nil then Exit;
  if not TabellenLeerlaufAktiv and not AAuchOhneAutomatik then Exit;
  FTabellenLeerlauf := TTabellenLeerlauf.Create(
    TabellenLeerlaufZeitMs, TabellenLeerlaufMinimiertMs);
  FTabellenLeerlauf.Starte(GetTickCount);
  FAlterAnwendungsNachricht := Application.OnMessage;
  Application.OnMessage := AnwendungsNachricht;
  { Bei abgeschaltetem automatischem Leerlauf wird der Nachrichten-Hook
    erst fuer den manuellen Ruhemodus aus dem Datei-Menue eingerichtet. }
  if not TabellenLeerlaufAktiv then Exit;
  FLeerlaufTimer := TTimer.Create(Self);
  FLeerlaufTimer.Interval := 1000;
  FLeerlaufTimer.OnTimer := LeerlaufTimerTick;
  FLeerlaufTimer.Enabled := True;
end;

procedure TForm1.TabellenLeerlaufBeenden;
begin
  if FLeerlaufTimer <> nil then
  begin
    FLeerlaufTimer.Enabled := False;
    FLeerlaufTimer.OnTimer := nil;
    FreeAndNil(FLeerlaufTimer);
  end;
  if FLeerlaufGesperrt then
  begin
    LockWindowUpdate(0);
    FLeerlaufGesperrt := False;
  end;
  if FTabellenLeerlauf <> nil then
  begin
    if Application <> nil then
      Application.OnMessage := FAlterAnwendungsNachricht;
    FAlterAnwendungsNachricht := nil;
    FreeAndNil(FTabellenLeerlauf);
  end;
end;

procedure TForm1.TabellenLeerlaufAktivitaet;
begin
  if FTabellenLeerlauf = nil then Exit;
  FTabellenLeerlauf.BenutzerAktivitaet(GetTickCount);
  if FTabellenLeerlauf.Geschlossen then
    TabellenLeerlaufOeffnen;
end;

function TForm1.TabellenLeerlaufDarfSchliessen: Boolean;
var
  I: Integer;
begin
  Result := False;
  if (Application = nil) or (DataModule2 = nil) or (Screen = nil) then Exit;
  if not Visible or not IsWindowVisible(Handle) then Exit;
  if Application.ModalLevel > 0 then Exit;
  if Screen.Cursor <> crDefault then Exit;
  for I := 0 to Screen.FormCount - 1 do
    if (Screen.Forms[I] <> Self) and Screen.Forms[I].Visible then Exit;
  Result := True;
end;

procedure TForm1.TabellenLeerlaufOeffnen;
begin
  if (FTabellenLeerlauf = nil) or not FTabellenLeerlauf.Geschlossen then Exit;
  try
    if (DataModule2 = nil) or DataModule2.OeffneTabellenLeerlauf then
      FTabellenLeerlauf.AlsOffenMarkieren;
  finally
    if FLeerlaufGesperrt then
    begin
      LockWindowUpdate(0);
      FLeerlaufGesperrt := False;
    end;
  end;
end;

procedure TForm1.LeerlaufTimerTick(Sender: TObject);
var
  Jetzt: Cardinal;
  Beschaeftigt: Boolean;
begin
  if (FTabellenLeerlauf = nil) or FTabellenLeerlauf.Geschlossen then Exit;
  if not Visible then Exit;
  Jetzt := GetTickCount;
  Beschaeftigt := ProgrammarbeitAktiv or (Screen.Cursor <> crDefault);
  if not FTabellenLeerlauf.SollSchliessen(Jetzt, IsIconic(Handle),
    Beschaeftigt, LetzteProgrammarbeit) then Exit;
  if not TabellenLeerlaufDarfSchliessen then Exit;
  if Handle = 0 then Exit;
  if not LockWindowUpdate(Handle) then Exit;
  FLeerlaufGesperrt := True;
  if DataModule2.SchliesseTabellenLeerlauf then
    FTabellenLeerlauf.AlsGeschlossenMarkieren
  else
  begin
    LockWindowUpdate(0);
    FLeerlaufGesperrt := False;
  end;
end;

procedure TForm1.AnwendungsNachricht(var Msg: TMsg; var Handled: Boolean);
begin
  if IstLeerlaufEingabe(Msg) then
    TabellenLeerlaufAktivitaet;
  if Assigned(FAlterAnwendungsNachricht) then
    FAlterAnwendungsNachricht(Msg, Handled);
end;

procedure TForm1.ListenNameHinzufuegen(const AWert: string);
begin
  { Die Comboboxen werden erst beim Aufklappen aus den Tabellen gefuellt. }
end;

procedure TForm1.ListenQuelleHinzufuegen(const AWert: string);
begin
  { Die Comboboxen werden erst beim Aufklappen aus den Tabellen gefuellt. }
end;

procedure TForm1.ComboVorschlagDropDown(Sender: TObject);
var
  Combo: TComboBox;
  Vorschlag: TStringList;
  Text: string;
  Start, Laenge: Integer;
begin
  if not (Sender is TComboBox) then Exit;
  Combo := TComboBox(Sender);
  Vorschlag := TStringList.Create;
  try
    if (Combo = BearbeitenFrame.cmbWert4) or
       (Combo = DetailsFrame.cmbWert10) then
      DataModule2.Namensvorschlaege(Combo.Text, Vorschlag, 20)
    else
      DataModule2.QuellenVorschlaege(Combo.Text, Vorschlag, 20);
    Text := Combo.Text;
    Start := Combo.SelStart;
    Laenge := Combo.SelLength;
    Combo.Items.BeginUpdate;
    try
      Combo.Items.Assign(Vorschlag);
    finally
      Combo.Items.EndUpdate;
    end;
    if Combo.Text <> Text then Combo.Text := Text;
    Combo.SelStart := Start;
    Combo.SelLength := Laenge;
  finally
    Vorschlag.Free;
  end;
end;

procedure TForm1.FortschrittZuruecksetzen;
begin
  FFortschrittAufrufe := 0;
  FLetzterFortschrittTick := GetTickCount;
  FLetzterPumpTick := FLetzterFortschrittTick;
end;

procedure TForm1.ZeigeFortschrittText(const AText: string);
var
  Jetzt: Cardinal;
begin
  { 100-Datensatz-/Zeit-Algorithmus der Sicherung: nur alle 100 Aufrufe
    wird die Uhr geprueft. Die Nachrichtenschleife wird hoechstens alle
    20 ms gepumpt, das Label hoechstens alle 200 ms aktualisiert. }
  Inc(FFortschrittAufrufe);
  if (FFortschrittAufrufe mod 100) <> 0 then
    Exit;

  Jetzt := GetTickCount;
  if Jetzt - FLetzterFortschrittTick >= 200 then
  begin
    FLetzterFortschrittTick := Jetzt;
    FLetzterPumpTick := Jetzt;
    BearbeitenFrame.lblWert18.Caption := AText;
    BearbeitenFrame.lblWert18.Refresh;
    Application.ProcessMessages;
  end
  else if Jetzt - FLetzterPumpTick >= 20 then
  begin
    FLetzterPumpTick := Jetzt;
    Application.ProcessMessages;
  end;
end;

procedure TForm1.ZeigeListenfortschritt(AWert: Integer);
begin
  if FBeendenSicherungDialog <> nil then
  begin
    FBeendenSicherungDialog.ZeigeFortschritt(AWert);
    Exit;
  end;
  if AWert = 0 then
  begin
    FortschrittZuruecksetzen;
    BearbeitenFrame.lblWert18.Caption := IntToStr(AWert);
    BearbeitenFrame.lblWert18.Refresh;
    Application.ProcessMessages;
    Exit;
  end;
  ZeigeFortschrittText(IntToStr(AWert));
end;

procedure TForm1.StarteGedcomExportFortschritt;
begin
  FortschrittZuruecksetzen;
end;

procedure TForm1.ZeigeGedcomExportFortschritt(const AText: string);
begin
  ZeigeFortschrittText(AText);
end;

procedure TForm1.SicherungsStatusAnzeigen(const AText: string);
begin
  if AText <> '' then
  begin
    AHNRestoreTrace('Status: ' + AText);
    BearbeitenFrame.lblWert19.Caption := AText;
    BearbeitenFrame.lblWert19.Refresh;
    AHNRestoreTrace('Status vor ProcessMessages');
  end;
  Application.ProcessMessages;
  if AText <> '' then
    AHNRestoreTrace('Status nach ProcessMessages');
end;

procedure TForm1.listen_akt;
var
  s: string;
begin
  BeginneProgrammarbeit;
  try
  //005F0AF0: Listen aktualisieren: Cursor und Meldelabel setzen, alle
  //Ziel-Listen leeren, aus Table17/Table18 die fehlenden Orts-, Berufs-,
  //Hof- und Quellenbegriffe in die Nachtabellen uebernehmen und zum
  //Schluss die Combobox-Listen fuellen.
  Screen.Cursor := crHourGlass;
  Datenschutzaus1.Click;
  s := '';                                 //005F0B38: Quirk - s wird nie wieder gelesen.
  BearbeitenFrame.lblWert19.Visible := True;
  BearbeitenFrame.lblWert19.Caption := 'Listen aktual.     ';
  BearbeitenFrame.lblWert19.Refresh;

  DataModule2.BereiteListenaktualisierungVor;

  //005F0B9E: alle Ziel-Listen leeren. Die Comboboxen werden - wie im
  //Original - ueber den globalen Form1-Zeiger angesprochen, nicht ueber
  //Self; ComboBox5 und ComboBox26 werden im Original nicht geleert.
  Form14.lstOrte.Clear;
  Form28.lstNamen.Clear;
  Form29.lstQuellen.Clear;
  Form36.lstBerufe.Clear;
  Form39.lstHofnamen.Clear;
  Form1.DetailsFrame.cmbWert1.Items.Clear;
  Form1.DetailsFrame.cmbWert2.Items.Clear;
  Form1.DetailsFrame.cmbWert3.Items.Clear;
  Form1.BearbeitenFrame.cmbWert4.Clear;
  Form1.BearbeitenFrame.cmbWert6.Items.Clear;
  Form1.BearbeitenFrame.cmbWert7.Items.Clear;
  Form1.BearbeitenFrame.cmbWert8.Items.Clear;
  Form1.BearbeitenFrame.cmbWert9.Items.Clear;
  Form1.DetailsFrame.cmbWert10.Clear;
  Form1.DetailsFrame.cmbWert11.Clear;
  Form1.DetailsFrame.cmbWert12.Clear;
  Form1.DetailsFrame.cmbWert13.Clear;
  Form1.DetailsFrame.cmbWert14.Clear;
  Form1.DetailsFrame.cmbWert15.Clear;
  Form1.DetailsFrame.cmbWert16.Items.Clear;
  Form1.DetailsFrame.cmbWert17.Items.Clear;
  Form1.DetailsFrame.cmbWert18.Items.Clear;
  Form1.DetailsFrame.cmbWert19.Items.Clear;
  Form1.EheFrame.cmbWert20.Items.Clear;
  Form1.EheFrame.cmbWert21.Items.Clear;
  Form1.EheFrame.cmbWert22.Items.Clear;
  Form1.EheFrame.cmbWert23.Clear;
  Form1.EheFrame.cmbWert24.Clear;
  Form1.EheFrame.cmbWert25.Clear;

  { Comboboxen bleiben leer und werden erst beim Aufklappen gefuellt. }
  BearbeitenFrame.cmbWert4.Items.Clear;
  DetailsFrame.cmbWert10.Items.Clear;
  DetailsFrame.cmbWert11.Items.Clear;
  DetailsFrame.cmbWert12.Items.Clear;
  DetailsFrame.cmbWert13.Items.Clear;
  DetailsFrame.cmbWert14.Items.Clear;
  DetailsFrame.cmbWert15.Items.Clear;
  EheFrame.cmbWert23.Items.Clear;
  EheFrame.cmbWert24.Items.Clear;
  EheFrame.cmbWert25.Items.Clear;

  DataModule2.AktualisiereListenTabellen(ListenNameHinzufuegen,
    ListenQuelleHinzufuegen, ZeigeListenfortschritt);

  //005F261F: Abschluss; der Aufraum-Code hinter dem Normalpfad ist nur
  //die Compiler-Verwaltung der String-Variablen, kein try..finally.
  tabenab;
  BearbeitenFrame.lblWert19.Visible := False;
  Screen.Cursor := crDefault;
  finally
    BeendeProgrammarbeit;
  end;
end;

procedure TForm1.ComboBox1Exit;
begin
  //00603A50: Der Text des Feldes beginnt mit einem Grossbuchstaben.
  if Trim(DetailsFrame.cmbWert1.Text) <> '' then
    DetailsFrame.cmbWert1.Text := UpperCase(Copy(DetailsFrame.cmbWert1.Text, 1, 1)) +
                      Copy(DetailsFrame.cmbWert1.Text, 2, Length(DetailsFrame.cmbWert1.Text));
end;

procedure TForm1.DBLookupComboBox17Exit;
begin
  //00603740: Die Nummer eines geloeschten Datensatzes wieder benutzen.
  if Trim(DetailsFrame.cmbWert10.Text) <> '' then
    DataModule2.VergibFehlendePersonennummer(gIntWert120);
end;

procedure TForm1.DBLookupComboBox16Exit;
begin
  //006038A8: Die Nummer eines geloeschten Datensatzes wieder benutzen
  //und neu1 aktivieren, wenn ComboBox10 einen Eintrag hat.
  if Trim(BearbeitenFrame.cmbWert4.Text) <> '' then
    DataModule2.VergibFehlendePersonennummer(gIntWert120);
  if Trim(DetailsFrame.cmbWert10.Text) <> '' then
    neu1.Enabled := True;
end;

procedure TForm1.tabBearbeitenExit(Sender: TObject);
begin
  DataModule2.SchliesseBearbeitungMitQuellenAb(
    BearbeitenFrame.dscBearbeitenPerson.DataSet, gIntWert18);
  gModus := '';
end;

procedure TForm1.DBLookupComboBox12MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  bezeichnung, quelle: string;
  feld: TQuellenEingabefeld;
begin
  { The right mouse button opens an input window in which a new source
    can be entered.  The source is added to the table of the sources if
    it is not yet known.  The number of the source is written into the
    field of the record that belongs to the combo box.

    The original counts the sources that are newly added only; the
    number is therefore 0 if the source was already known. }
  bezeichnung := '';
  quelle := '';
  DataModule2.BereiteDirekteQuelleneingabeVor(True);

  if Sender = DetailsFrame.cmbWert11 then
    bezeichnung := 'Neue Quelle (allgemein)'
  else if Sender = DetailsFrame.cmbWert12 then
    bezeichnung := 'Neue Quelle (Geburt)'
  else if Sender = DetailsFrame.cmbWert13 then
    bezeichnung := 'Neue Quelle (Taufe)'
  else if Sender = DetailsFrame.cmbWert14 then
    bezeichnung := 'Neue Quelle (Tod)'
  else if Sender = DetailsFrame.cmbWert15 then
    bezeichnung := 'Neue Quelle (Bestattung)'
  else if Sender = EheFrame.cmbWert23 then
    bezeichnung := 'Neue Quelle (Heirat (Kirche))'
  else if Sender = EheFrame.cmbWert24 then
    bezeichnung := 'Neue Quelle (Heirat (Standesamt))'
  else if Sender = EheFrame.cmbWert25 then
    bezeichnung := 'Neue Quelle (Scheidung)';

  if Button = mbRight then
  begin
    if InputQuery(bezeichnung, 'Quelle: ', quelle) then
      if Trim(quelle) <> '' then
      begin
        feld := qefKeines;
        if Sender = DetailsFrame.cmbWert12 then feld := qefGeburt
        else if Sender = DetailsFrame.cmbWert13 then feld := qefTaufe
        else if Sender = DetailsFrame.cmbWert14 then feld := qefTod
        else if Sender = DetailsFrame.cmbWert15 then feld := qefBestattung
        else if Sender = DetailsFrame.cmbWert11 then feld := qefPerson
        else if Sender = EheFrame.cmbWert23 then feld := qefHeirat
        else if Sender = EheFrame.cmbWert24 then feld := qefStandesamt
        else if Sender = EheFrame.cmbWert25 then feld := qefScheidung;
        DataModule2.SpeichereDirekteQuelle(feld, quelle);
      end;
  end;
end;

procedure TForm1.ComboBox2Exit;
begin
  { The text of the field is written with a capital first letter. }
  if Trim(DetailsFrame.cmbWert2.Text) <> '' then
    DetailsFrame.cmbWert2.Text := UpperCase(Copy(DetailsFrame.cmbWert2.Text, 1, 1)) +
                      Copy(DetailsFrame.cmbWert2.Text, 2, Length(DetailsFrame.cmbWert2.Text));
end;

procedure TForm1.ComboBox3Exit;
begin
  { The text of the field is written with a capital first letter. }
  if Trim(DetailsFrame.cmbWert3.Text) <> '' then
    DetailsFrame.cmbWert3.Text := UpperCase(Copy(DetailsFrame.cmbWert3.Text, 1, 1)) +
                      Copy(DetailsFrame.cmbWert3.Text, 2, Length(DetailsFrame.cmbWert3.Text));
end;

procedure TForm1.tabWert7Enter(Sender: TObject);
begin
  { The list of the names is read again. }
  DataModule2.BereiteSuchtrefferVor(SUCHE_INDEX_NAME);
  SucheFrame.FokussiereSuchtreffer;
end;

procedure TForm1.FamilienblattHTML1Click(Sender: TObject);
begin
  { 00602D2C: Familienblatt erzeugen, aber als HTML-Datei (fambl.htm)
    statt als QuickRep-Formulare. Zuerst werden die Hilfs-Globalen
    geleert, die Auswahl in Form17 erscheint und dann wird die
    HTML-Ausgabe angestossen. }
  gModus := 'Fbml';
  gStrTextWert114 := '';
  gStrTextWert15 := '';
  gStrTextWert16 := '';
  gStrTextWert17 := '';
  gStrTextWert110 := '';
  gStrTextWert111 := '';
  gStrTextWert112 := '';
  aus1.Click;
  { B3.4: the HTML is written to and displayed from gDatenPfad, so the old
    copy is removed there and not in the process working directory. }
  if FileExists(gDatenPfad + 'fambl.htm') then
    SysUtils.DeleteFile(gDatenPfad + 'fambl.htm');
  Form17.chkBilder.Show;
  Form17.chkBilderKinder.Show;
  Form17.BindeDaten(DataModule2.AusgabeZeilenDataSet,
    DataModule2.Personen2DataSet, DataModule2.Personen7DataSet,
    DataModule2.PersonenDataSet, DataModule2.Ehen2DataSet,
    DataModule2.Ehen3DataSet, DataModule2.Ehen4DataSet,
    DataModule2.GedcomQuellenTitelDataSet, DataModule2.AdoptionenDataSet,
    DataModule2.OrteDataSet);
  Form17.ShowModal;
end;

procedure TForm1.OrtsDatei1Click(Sender: TObject);
var
  OrtGefunden: Boolean;
begin
  { 00602E00: Orts-Abfrage in Form14 bzw. Anzeige des "Aktuellen
    Orts-Namens" in Form33 wenn der globale gStrTextWert116 gesetzt ist
    und in Table13 einen Treffer liefert. }
  OrtGefunden := DataModule2.PositioniereOrtsdatei(gStrTextWert116);
  if Trim(gStrTextWert116) <> '' then
  begin
    if OrtGefunden then
    begin
      Form33.BindeDaten(DataModule2.OrteDataSet, DataModule2.PersonenDataSet,
        DataModule2.EhenDataSet);
      Form33.lblWert12.Caption := 'Aktueller Orts-Name: ' + gStrTextWert116;
      Form33.Show;
    end;
  end
  else
    Form14.ShowModal;
  gStrTextWert116 := '';
end;

procedure TForm1.DBEdit69Change(Sender: TObject);
begin
  gBildPfad := '';

  gStrTextWert1 := '';

  gStrTextWert114 := '';

end;

procedure TForm1.AktualisiereFamilienmenues;
var
  Eingabe: TFamilienMenueEingabe;
  Anzeige: TFamilienMenueAnzeige;
  Zustand: TFamilienMenueZustand;
  Nummer: Integer;
begin
  Eingabe.DatensatzAktiv := (DataModule2 <> nil) and
    FPersonen.Active;
  Eingabe.PersonenEntwurfAktiv := DetailsFrame.PersonenEntwurfAktiv;
  Eingabe.NeutraleEltern := FElternModel.NeutraleEltern;
  Eingabe.PersonNummer := 0;
  Eingabe.VaterNummer := 0;
  Eingabe.MutterNummer := 0;
  Eingabe.Geschlecht := '';
  if Eingabe.DatensatzAktiv then
  begin
    Eingabe.PersonNummer := FPersonen.FieldByName('Nummer').AsInteger;
    Eingabe.VaterNummer := FPersonen.FieldByName('Vater').AsInteger;
    Eingabe.MutterNummer := FPersonen.FieldByName('Mutter').AsInteger;
    Eingabe.Geschlecht := FPersonen.FieldByName('Geschlecht').AsString;
  end;
  Eingabe.KindSprungziel := KinderZustand.Sprungdaten.Nummer(
    BearbeitenFrame.grdKinder.Row, Nummer);
  Eingabe.KindAdoptiert := kbAdoptiert in
    KinderZustand.Beziehungen.Beziehungen(BearbeitenFrame.grdKinder.Row);
  Eingabe.VerbindungsSprungziel := BearbeitenFrame.VerbindungsSprungdaten.Nummer(
    BearbeitenFrame.grdVerbindungen.Row, Nummer) and
    IstGespeicherteVerbindung(Nummer);
  Anzeige := TFamilienMenueViewModel.BereiteVor(Eingabe);
  Zustand := Anzeige.Zustand;

  mniNeuAllgemein.Enabled := Zustand.NeuAllgemein;
  mniNeuVater.Enabled := Zustand.NeuVater;
  mniNeuMutter.Enabled := Zustand.NeuMutter;
  mniNeuKind.Enabled := Zustand.NeuKind;
  mniNeuPartner.Enabled := Zustand.NeuPartner;
  mniNeuGeschwister.Enabled := Zustand.NeuGeschwister;
  mniVerbinden.Enabled := Zustand.Verbinden;
  mniVerbindenVater.Enabled := Zustand.VerbindenVater;
  mniVerbindenMutter.Enabled := Zustand.VerbindenMutter;
  mniVerbindenKind.Enabled := Zustand.VerbindenKind;
  mniVerbindenPartner.Enabled := Zustand.VerbindenPartner;
  Vatereinfgen1.Enabled := Zustand.NeuVater;
  mniVaterWaehlen.Enabled := Zustand.VerbindenVater;
  Vaterentfernen1.Enabled := Zustand.VaterEntfernen;
  Muttereinfgen1.Enabled := Zustand.NeuMutter;
  mniMutterWaehlen.Enabled := Zustand.VerbindenMutter;
  Mutterentfernen1.Enabled := Zustand.MutterEntfernen;
  Vatereinfgen1.Caption := Anzeige.VaterNeu;
  mniVaterWaehlen.Caption := Anzeige.VaterWaehlen;
  Vaterentfernen1.Caption := Anzeige.VaterEntfernen;
  Muttereinfgen1.Caption := Anzeige.MutterNeu;
  mniMutterWaehlen.Caption := Anzeige.MutterWaehlen;
  Mutterentfernen1.Caption := Anzeige.MutterEntfernen;
  Kindereinfgen1.Enabled := Zustand.NeuKind;
  mniKindWaehlen.Enabled := Zustand.VerbindenKind;
  Kinderentfernen1.Enabled := Zustand.KindEntfernen;
  Verbindungeinfgen1.Enabled := Zustand.NeuPartner;
  mniPartnerWaehlen.Enabled := Zustand.VerbindenPartner;
  Verbindunglschen1.Enabled := Zustand.PartnerEntfernen;
end;

procedure TForm1.Datensatz1Click(Sender: TObject);
begin
  AktualisiereFamilienmenues;
  BaueFamilienaktionen;
end;

procedure TForm1.BaueFamilienaktionen;
var
  I, Nummer, Bezug: Integer;
  HatPerson: Boolean;
  Aktionen: TFamilienAktionenModel;
  Aktion: TFamilienMenueAktion;
  Anzeige: TFamilienMenueAktionAnzeige;

  procedure Leere(AMenue: TMenuItem);
  begin
    while AMenue.Count > 0 do AMenue.Items[0].Free;
    AMenue.Enabled := False;
  end;

  procedure ZeigeAktion(AMenue: TMenuItem;
    const AAnzeige: TFamilienMenueAktionAnzeige);
  var
    E: TFamilienMenueEintrag;
  begin
    E := TFamilienMenueEintrag.Create(AMenue);
    E.Bezug := AAnzeige.Bezug;
    E.Ziel := AAnzeige.Ziel;
    E.Art := AAnzeige.Art;
    E.Trennen := AAnzeige.Trennen;
    E.Caption := AAnzeige.Caption;
    E.OnClick := FamilienaktionClick;
    AMenue.Add(E);
    AMenue.Enabled := True;
  end;

  procedure Paar(AArt: TFamilienMenueArt; AZiel: Integer;
    const APraefix, AName: string);
  begin
    Aktionen.Paar(Bezug, AZiel, AArt, APraefix, AName,
      (AArt <> fmPartner) or IstGespeicherteVerbindung(AZiel));
  end;

  procedure Elternteil(AIndex: Integer; AArt: TFamilienMenueArt;
    AElternNummer: Integer; const APraefix, AText: string);
  begin
    if BearbeitenFrame.ElternSprungdaten.Nummer(AIndex, Nummer) and
       (Nummer = AElternNummer) then
      Paar(AArt, Nummer, APraefix,
        Copy(Trim(AText), Length(IntToStr(Nummer)) + 1, MaxInt));
  end;
begin
  Leere(mniTrennen);
  Leere(mniGeheZu);
  Aktionen := TFamilienAktionenModel.Create;
  try
    Bezug := 0;
    HatPerson := (DataModule2 <> nil) and FPersonen.Active;
    if HatPerson then
    begin
      Bezug := FPersonen.FieldByName('Nummer').AsInteger;
      HatPerson := (Bezug > 0) and (Bezug = FAnzeigeNummer) and
        not DetailsFrame.PersonenEntwurfAktiv;
    end;
    if HatPerson then
    begin
      if FElternModel.NeutraleEltern then
      begin
        Elternteil(1, fmMutter, FPersonen.FieldByName('Mutter').AsInteger,
          'Bezugsperson 1', BearbeitenFrame.edtVorname.Text);
        Elternteil(0, fmVater, FPersonen.FieldByName('Vater').AsInteger,
          'Bezugsperson 2', BearbeitenFrame.edtName.Text);
      end
      else
      begin
        Elternteil(0, fmVater, FPersonen.FieldByName('Vater').AsInteger,
          'V', BearbeitenFrame.edtName.Text);
        Elternteil(1, fmMutter, FPersonen.FieldByName('Mutter').AsInteger,
          'M', BearbeitenFrame.edtVorname.Text);
      end;
      for I := 0 to BearbeitenFrame.grdVerbindungen.RowCount - 1 do
        if BearbeitenFrame.VerbindungsSprungdaten.Nummer(I, Nummer) then
          Paar(fmPartner, Nummer, 'P',
            BearbeitenFrame.grdVerbindungen.Cells[2, I]);
      for I := 0 to BearbeitenFrame.grdKinder.RowCount - 1 do
        if (kbBiologisch in KinderZustand.Beziehungen.Beziehungen(I)) and
           KinderZustand.Sprungdaten.Nummer(I, Nummer) then
          Paar(fmKindBiologisch, Nummer, 'K',
            BearbeitenFrame.grdKinder.Cells[2, I]);
    end;
    for I := 0 to Aktionen.Anzahl - 1 do
    begin
      Aktion := Aktionen.Aktion(I);
      Anzeige := TFamilienMenueViewModel.BereiteAktionVor(Aktion);
      if Aktion.Trennen then
        ZeigeAktion(mniTrennen, Anzeige)
      else
        ZeigeAktion(mniGeheZu, Anzeige);
    end;
    mniTrennen.Enabled := mniTrennen.Count > 0;
    mniGeheZu.Enabled := mniGeheZu.Count > 0;
  finally
    Aktionen.Free;
  end;
end;

procedure TForm1.FamilienaktionClick(Sender: TObject);
var
  E: TFamilienMenueEintrag;
  Hinweis: string;
  Bezug, Ziel: Integer;
  Art: TFamilienMenueArt;
  Trennen: Boolean;
begin
  if not (Sender is TFamilienMenueEintrag) then Exit;
  E := TFamilienMenueEintrag(Sender);
  Bezug := E.Bezug;
  Ziel := E.Ziel;
  Art := E.Art;
  Trennen := E.Trennen;
  Hinweis := 'Beziehung zu ' + E.Caption + ' trennen?';
  if (DataModule2 = nil) or not FPersonen.Active or
     DetailsFrame.PersonenEntwurfAktiv or
     (FPersonen.FieldByName('Nummer').AsInteger <> Bezug) or
     (FAnzeigeNummer <> Bezug) then Exit;
  if Trennen then
  begin
    if not (FPersonen.State in [dsBrowse, dsEdit]) then
      raise Exception.Create('Bitte zuerst die Personeneingaben speichern oder verwerfen.');
    if Art = fmPartner then
      Hinweis := Hinweis + #13#10 + 'Alle Verbindungen dieses Paars werden entfernt.';
    if DialogDienst.Frage(Hinweis, mtConfirmation, [mbYes, mbNo], 0) <> daJa then Exit;
    if (DataModule2 = nil) or not FPersonen.Active or
       DetailsFrame.PersonenEntwurfAktiv or (FAnzeigeNummer <> Bezug) or
       (FPersonen.FieldByName('Nummer').AsInteger <> Bezug) or
       not (FPersonen.State in [dsBrowse, dsEdit]) then Exit;
    DataModule2.TrenneFamilienbeziehung(Bezug, Ziel, Art);
    anzeigen;
  end
  else
    GeschwisterAuswaehlen(Ziel);
end;

procedure TForm1.NeueFamilienpersonClick(Sender: TObject);
var
  Beziehung: TNeuePersonBeziehung;
begin
  AktualisiereFamilienmenues;
  if (Sender = mniNeuVater) or (Sender = Vatereinfgen1) then
  begin
    if not mniNeuVater.Enabled then Exit;
    Beziehung := npbVater;
  end
  else if (Sender = mniNeuMutter) or (Sender = Muttereinfgen1) then
  begin
    if not mniNeuMutter.Enabled then Exit;
    Beziehung := npbMutter;
  end
  else if (Sender = mniNeuKind) or (Sender = Kindereinfgen1) then
  begin
    if not mniNeuKind.Enabled then Exit;
    Beziehung := npbKind;
  end
  else if Sender = mniNeuGeschwister then
  begin
    if not mniNeuGeschwister.Enabled then Exit;
    Beziehung := npbGeschwister;
  end
  else if (Sender = mniNeuPartner) or (Sender = Verbindungeinfgen1) then
  begin
    if not mniNeuPartner.Enabled then Exit;
    Beziehung := npbPartner;
  end
  else Exit;
  gIntWert110 := 0;
  gIntWert111 := 0;
  pagWert1.ActivePage := tabDetails;
  DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(Beziehung);
  if FElternModel.NeutraleEltern and ((Sender = Vatereinfgen1) or
     (Sender = Muttereinfgen1)) then
    DetailsFrame.PersonenEntwurf.Dataset.FieldByName('Geschlecht').Clear;
end;

procedure TForm1.FamilienpersonWaehlenClick(Sender: TObject);
var
  Art: TSucheTitelArt;
begin
  AktualisiereFamilienmenues;
  if (Sender = mniVerbindenVater) or (Sender = mniVaterWaehlen) then
  begin
    if not mniVerbindenVater.Enabled then Exit;
    FFamilienAuswahl.Art := fvVater;
    Art := staVater;
  end
  else if (Sender = mniVerbindenMutter) or (Sender = mniMutterWaehlen) then
  begin
    if not mniVerbindenMutter.Enabled then Exit;
    FFamilienAuswahl.Art := fvMutter;
    Art := staMutter;
  end
  else if (Sender = mniVerbindenKind) or (Sender = mniKindWaehlen) then
  begin
    if not mniVerbindenKind.Enabled then Exit;
    FFamilienAuswahl.Art := fvKind;
    Art := staKind;
  end
  else if (Sender = mniVerbindenPartner) or (Sender = mniPartnerWaehlen) then
  begin
    if not mniVerbindenPartner.Enabled then Exit;
    FFamilienAuswahl.Art := fvPartner;
    Art := staVerbindung;
  end
  else Exit;
  if FPersonen.State in [dsEdit, dsInsert] then
    FPersonen.Post;
  FFamilienAuswahl.Bezug := FPersonen.FieldByName('Nummer').AsInteger;
  gIntWert110 := 0;
  gIntWert111 := 0;
  SetzeSuchTitel(Art, FPersonen.FieldByName('Name').AsString,
    FPersonen.FieldByName('Vornamen').AsString, '', '', False);
  pagWert1.ActivePage := tabWert7;
end;

procedure TForm1.tabWert7Exit(Sender: TObject);
begin
  FFamilienAuswahl.Leeren;
end;

procedure TForm1.VerknuepfeFamilienperson(ANummer: Integer);
begin
  DataModule2.VerknuepfeFamilienperson(FFamilienAuswahl.Art,
    FFamilienAuswahl.Bezug, ANummer, StandardFamilienVerknuepfungRegeln);
end;

procedure TForm1.mnuVerbindungeinf252genPopup(Sender: TObject);
begin
  AktualisiereFamilienmenues;
end;

procedure TForm1.gridanp;
var
  VertikalerFaktor, SpaltenFaktor: Double;
begin
  VertikalerFaktor := VertikaleSkalierung;
  SpaltenFaktor := ZusatzSpaltenSkalierung;
  BearbeitenFrame.AktualisiereSpaltenbreiten(VertikalerFaktor,
    SpaltenFaktor);
  EheFrame.AktualisierePartnerSpaltenbreiten(SpaltenFaktor);
  MeldeGeschwisterSpaltenbreiten;
  MeldeGeschwisterSkalieren(SpaltenFaktor);
end;

procedure TForm1.NamensListeeditieren1Click(Sender: TObject);
begin
  FNachnamen.Open;

  FNachnamen.First;

  Form28.ShowModal;

end;

procedure TForm1.DBLookupComboBox4MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  bezeichnung, eingabe: string;
  feld: TOrtsEingabefeld;
begin
  { The right mouse button opens an input window in which a new place
    can be entered.  The place is added to the table of the places if it
    is not yet known and is then written into the field of the record
    that belongs to the combo box the mouse click was made in. }
  gStrTextWert115 := '';
  bezeichnung := '';
  DataModule2.BereiteDirekteOrtseingabeVor;

  if (Sender = BearbeitenFrame.cmbWert6) or (Sender = DetailsFrame.cmbWert16) then
    bezeichnung := 'Neuer Ort (Geburt)'
  else if (Sender = BearbeitenFrame.cmbWert7) or (Sender = DetailsFrame.cmbWert17) then
    bezeichnung := 'Neuer Ort (Taufe)'
  else if (Sender = BearbeitenFrame.cmbWert8) or (Sender = DetailsFrame.cmbWert18) then
    bezeichnung := 'Neuer Ort (Tod)'
  else if (Sender = BearbeitenFrame.cmbWert9) or (Sender = DetailsFrame.cmbWert19) then
    bezeichnung := 'Neuer Ort (Bestattung)'
  else if Sender = EheFrame.cmbWert20 then
    bezeichnung := 'Neuer Ort (Heirat Kirche)'
  else if Sender = EheFrame.cmbWert21 then
    bezeichnung := 'Neuer Ort (Heirat Standesamt)'
  else if Sender = EheFrame.cmbWert22 then
    bezeichnung := 'Neuer Ort (Scheidung)'
  else if Sender = AdresseFrame.cmbAdressort then
    bezeichnung := 'Neuer Ort (Adresse)';

  if Button = mbRight then
  begin
    eingabe := gStrTextWert115;
    if InputQuery(bezeichnung, 'Ortsname: ', eingabe) then
    begin
      gStrTextWert115 := eingabe;
      if Trim(gStrTextWert115) <> '' then
      begin
        feld := oefKeines;
        if (Sender = BearbeitenFrame.cmbWert6) or (Sender = DetailsFrame.cmbWert16) then feld := oefGeburt
        else if (Sender = BearbeitenFrame.cmbWert7) or (Sender = DetailsFrame.cmbWert17) then feld := oefTaufe
        else if (Sender = BearbeitenFrame.cmbWert8) or (Sender = DetailsFrame.cmbWert18) then feld := oefTod
        else if (Sender = BearbeitenFrame.cmbWert9) or (Sender = DetailsFrame.cmbWert19) then feld := oefBestattung
        else if (Sender = DetailsFrame.cmbWert1) or (Sender = EheFrame.cmbWert20) then feld := oefHeirat
        else if (Sender = DetailsFrame.cmbWert2) or (Sender = EheFrame.cmbWert21) then feld := oefStandesamt
        else if (Sender = DetailsFrame.cmbWert3) or (Sender = EheFrame.cmbWert22) then feld := oefScheidung
        else if Sender = AdresseFrame.cmbAdressort then feld := oefAdresse;
        if (Sender = DetailsFrame.cmbWert1) or
          (Sender = DetailsFrame.cmbWert2) or
          (Sender = DetailsFrame.cmbWert3) then
        begin
          TDBComboBox(Sender).Text := gStrTextWert115;
          Exit;
        end;
        DataModule2.SpeichereDirektenOrt(feld, gStrTextWert115);
      end;
    end;
  end;
end;

procedure TForm1.DBLookupComboBox17MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  bezeichnung, name: string;
  naechste: TWinControl;
begin
  { The right mouse button opens an input window in which a new name can
    be entered.  The name is added to the table of the names if it is not
    yet known, is written into the record and the focus is moved to the
    next control. }
  bezeichnung := '';
  name := '';
  DataModule2.BereiteNamenseingabeVor;
  bezeichnung := 'Neuer Name';

  if Button = mbRight then
  begin
    if InputQuery(bezeichnung, 'Name: ', name) then
      if Trim(name) <> '' then
      begin
        DataModule2.SpeichereEingegebenenNachnamen(name);

        { The original uses SetActiveControl, which is private in
          Delphi 9; the focus is set to the same control. }
        naechste := FindNextControl(ActiveControl, True, True, False);
        if naechste <> nil then
          naechste.SetFocus;
      end;
  end;
end;

procedure TForm1.Einzelpersonenmarkieren1Click(Sender: TObject);
begin
  PersonenlisteDruckbefehlAusfuehren(plaEinzelpersonen);
end;

procedure TForm1.DBLookupComboBox4Enter;
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.PruefeAdoptionVorPanelVerlassen(Sender: TObject);
begin
  if FAdoptionWeiter then Exit;
  if FAdoptionszustand.Art <> '' then
    AdoptionAbbrechen;
end;

procedure TForm1.DBGrid3KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  BearbeitenFrame.AdoptionsTastendruck(Sender, Key, Shift);
end;

procedure TForm1.DBLookupComboBox7Enter;
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.DBLookupComboBox8Enter;
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.DBLookupComboBox5Enter;
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.DBLookupComboBox6Enter;
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.DBGrid3DblClick(Sender: TObject);
var
  nummer: Integer;
begin
  if (FAdoptionszustand.Art = '') or
     (not FPersonen.Active) or
     (FPersonen.FieldByName('Nummer').AsInteger <> FAdoptionszustand.Person) then
  begin
    AdoptionAbbrechen;
    Exit;
  end;
  if not DataModule2.cdsAdoptiveltern.Active or DataModule2.cdsAdoptiveltern.IsEmpty then Exit;
  nummer := DataModule2.cdsAdoptiveltern.FieldByName('Nummer').AsInteger;
  if nummer <= 0 then Exit;
  if TAdoptionsAuswahlModel.WartetAufVater(FAdoptionszustand) then
  begin
    FAdoptionszustand.Vater := nummer;
    FAdoptionWeiter := True;
    try
      try
        BearbeitenFrame.dbcKistat.SetFocus;
        AdoptivelternAnzeigen('M');
      except
        AdoptionAbbrechen;
        raise;
      end;
    finally
      FAdoptionWeiter := False;
    end;
    Exit;
  end;
  DataModule2.BereiteAdoptionenVor;
  try
    BearbeitenFrame.dbcKistat.AuswahlAusstehend := False;
    FPersonen.Edit;
    FAdoptionSetztText := True;
    try
      FPersonen.FieldByName('Kistat').AsString := FAdoptionszustand.Art;
    finally
      FAdoptionSetztText := False;
    end;
    DataModule2.SpeichereAdoptiveltern(FAdoptionszustand.Art,
      FAdoptionszustand.Vater, nummer, SetzeAdoptionswerte);
  except
    DataModule2.VerwirfAdoptionsaenderung;
    if FPersonen.Active and
       (FPersonen.FieldByName('Nummer').AsInteger = FAdoptionszustand.Person) and
       (FPersonen.State in [dsEdit, dsInsert]) then
    begin
      FAdoptionSetztText := True;
      try
        FPersonen.FieldByName('Kistat').AsString := FAdoptionszustand.AlterStatus;
      finally
        FAdoptionSetztText := False;
      end;
    end;
    AdoptionAbbrechen;
    raise;
  end;
  FAdoptionszustand.AlterStatus := BearbeitenFrame.dbcKistat.Text;
  TAdoptionsAuswahlModel.BeendeAuswahl(FAdoptionszustand);
  BearbeitenFrame.pnlAdoptiveltern.Visible := False;
  eltanz;
  BearbeitenFrame.dbcKistat.SetFocus;
end;

procedure TForm1.QuellenListeeditieren1Click(Sender: TObject);
begin
  Form29.ShowModal;

end;

procedure TForm1.Quellesuchen1Click;
begin
  //00604820: Anfrage stellt nur QuellenListeeditieren1Click dar.
  QuellenListeeditieren1.Click;
end;

procedure TForm1.DBLookupComboBox19MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  bezeichnung, quelle: string;
  feld: TQuellenEingabefeld;
begin
  { The right mouse button opens an input window in which a new source of
    a marriage or of a divorce can be entered.  The source is added to
    the table of the sources if it is not yet known; the number of the
    source is written into the field of the marriage. }
  bezeichnung := '';
  quelle := '';
  DataModule2.BereiteDirekteQuelleneingabeVor(False);

  if Sender = EheFrame.cmbWert23 then
    bezeichnung := 'Neue Quelle (Heirat (Kirche))'
  else if Sender = EheFrame.cmbWert24 then
    bezeichnung := 'Neue Quelle (Heirat (Standesamt))'
  else if Sender = EheFrame.cmbWert25 then
    bezeichnung := 'Neue Quelle (Scheidung)';

  if Button = mbRight then
  begin
    if InputQuery(bezeichnung, 'Quelle: ', quelle) then
      if Trim(quelle) <> '' then
      begin
        feld := qefKeines;
        if Sender = EheFrame.cmbWert23 then feld := qefHeirat
        else if Sender = EheFrame.cmbWert24 then feld := qefStandesamt
        else if Sender = EheFrame.cmbWert25 then feld := qefScheidung;
        DataModule2.SpeichereDirekteQuelle(feld, quelle);
      end;
  end;
end;

procedure TForm1.DBLookupComboBox19Click;
begin
  DataModule2.Sortiere(FGedcomQuellenTitel, soTitel);

end;

procedure TForm1.AdoptionsartFeldBetreten(Sender: TObject);
begin
  if (FAdoptionszustand.Art = '') and FPersonen.Active then
  begin
    FAdoptionszustand.AlterStatus := BearbeitenFrame.dbcKistat.Text;
    FAdoptionszustand.Person := FPersonen.FieldByName('Nummer').AsInteger;
  end;
end;

procedure TForm1.AdoptionAbbrechen;
begin
  BearbeitenFrame.dbcKistat.AuswahlAusstehend := False;
  if (FAdoptionszustand.Art <> '') and FPersonen.Active and
     (FPersonen.FieldByName('Nummer').AsInteger = FAdoptionszustand.Person) then
  begin
    FAdoptionSetztText := True;
    try
      BearbeitenFrame.dbcKistat.Text := FAdoptionszustand.AlterStatus;
      FAdoptionszustand.Abgebrochen := True;
    finally
      FAdoptionSetztText := False;
    end;
  end;
  TAdoptionsAuswahlModel.BeendeAuswahl(FAdoptionszustand);
  BearbeitenFrame.pnlAdoptiveltern.Visible := False;
end;

procedure TForm1.AdoptionsauswahlAbbrechen(Sender: TObject);
begin
  AdoptionAbbrechen;
end;

procedure TForm1.AdoptionZeitfilterClick(Sender: TObject);
var
  AlterCursor: TCursor;
begin
  if FAdoptionFilterSetzen or (FAdoptionszustand.Art = '') then Exit;
  if not FPersonen.Active or
     (FPersonen.FieldByName('Nummer').AsInteger <> FAdoptionszustand.Person) then
  begin
    AdoptionAbbrechen;
    Exit;
  end;
  AlterCursor := Screen.Cursor;
  Screen.Cursor := crHourGlass;
  BeginneProgrammarbeit;
  try
    try
      DataModule2.LadeAdoptiveltern(FAdoptionszustand.Person,
        BearbeitenFrame.chkAdoptionZeitfilter.Checked, True,
        BerechneAdoptionKandidaten, FormatiereAdoptionKandidat);
    except
      AdoptionAbbrechen;
      raise;
    end;
  finally
    Screen.Cursor := AlterCursor;
    BeendeProgrammarbeit;
  end;
end;

procedure TForm1.AdoptivelternAnzeigen(const AArt: string);
begin
  DataModule2.LadeAdoptiveltern(FAdoptionszustand.Person,
    BearbeitenFrame.chkAdoptionZeitfilter.Checked, False,
    BerechneAdoptionKandidaten, FormatiereAdoptionKandidat);
  if AArt = 'V' then
    BearbeitenFrame.lblWert81.Caption := 'Adoptiv-Vater';
  if AArt = 'M' then
    BearbeitenFrame.lblWert81.Caption := 'Adoptiv-Mutter';
  BearbeitenFrame.BindeAdoptivelternDaten(DataModule2.AdoptivelternDataSet);
  BearbeitenFrame.dbgPersonen.Columns.Clear;
  with BearbeitenFrame.dbgPersonen.Columns.Add do
  begin
    FieldName := 'Nummer';
    Width := 48;
  end;
  with BearbeitenFrame.dbgPersonen.Columns.Add do
  begin
    FieldName := 'Person';
    Width := 153;
  end;
  with BearbeitenFrame.dbgPersonen.Columns.Add do
  begin
    FieldName := 'Beziehung';
    Width := 95;
  end;
  BearbeitenFrame.pnlAdoptiveltern.Show;
  BearbeitenFrame.pnlAdoptiveltern.BringToFront;
  BearbeitenFrame.dbcKistat.SetFocus;
end;

procedure TForm1.AdoptionsartAuswahlGeaendert(Sender: TObject);
var
  Art: string;
begin
  if FAdoptionSetztText then Exit;
  FAdoptionszustand.Abgebrochen := False;
  if (FAdoptionszustand.Art <> '') and
     (not FPersonen.Active or
      (FPersonen.FieldByName('Nummer').AsInteger <> FAdoptionszustand.Person)) then
  begin
    TAdoptionsAuswahlModel.BeendeAuswahl(FAdoptionszustand);
    BearbeitenFrame.dbcKistat.AuswahlAusstehend := False;
    BearbeitenFrame.pnlAdoptiveltern.Visible := False;
  end;
  Art := UpperCase(BearbeitenFrame.dbcKistat.Text);
  if not TAdoptionsAuswahlModel.IstArtZulaessig(Art) then
  begin
    TAdoptionsAuswahlModel.BeendeAuswahl(FAdoptionszustand);
    BearbeitenFrame.dbcKistat.AuswahlAusstehend := False;
    BearbeitenFrame.pnlAdoptiveltern.Visible := False;
    Exit;
  end;
  if not BearbeitenFrame.dbcKistat.Focused or
     not FPersonen.Active or
     (FPersonen.FieldByName('Nummer').AsInteger <> FAdoptionszustand.Person) or
     (FAdoptionszustand.Person <= 0) then Exit;
  FAdoptionFilterSetzen := True;
  try
    BearbeitenFrame.chkAdoptionZeitfilter.Checked := True;
  finally
    FAdoptionFilterSetzen := False;
  end;
  FAdoptionszustand.Art := Art;
  FAdoptionszustand.Vater := 0;
  BearbeitenFrame.dbcKistat.AuswahlAusstehend := True;
  try
    if Art = 'M' then
      AdoptivelternAnzeigen('M')
    else
      AdoptivelternAnzeigen('V');
  except
    AdoptionAbbrechen;
    raise;
  end;
end;

procedure TForm1.AdoptionsartFeldVerlassen(Sender: TObject);
begin
  if (FAdoptionszustand.Art <> '') and FPersonen.Active and
     (FPersonen.FieldByName('Nummer').AsInteger = FAdoptionszustand.Person) and
     (FPersonen.State in [dsEdit, dsInsert]) then
    Exit;
  { The entry of the list is removed when the field is left empty. }
  if (BearbeitenFrame.dbcKistat.Text = '') and (FAdoptionszustand.AlterStatus <> '') and
     not FAdoptionszustand.Abgebrochen and FPersonen.Active and
     (FAdoptionszustand.Person > 0) and
     (FPersonen.FieldByName('Nummer').AsInteger = FAdoptionszustand.Person) then
  begin
    if DataModule2.LoescheAdoption(FPersonen.FieldByName('Nummer').AsInteger) then
      eltanz;
  end;
  FAdoptionszustand.Abgebrochen := False;
end;


procedure TForm1.drucken1Click(Sender: TObject);
begin
  GlobaleSucheDruckbefehlAusfuehren;
end;

procedure TForm1.SetzeListenVorschaustandard;
begin
  ListenberichtStandardWiederherstellen;
end;

procedure TForm1.druck(ATitel, AUntertitel: string);
begin
  ListenberichtVorbereiten(ATitel, AUntertitel);
end;

procedure TForm1.BeginneSpitzVorfahrenFortschritt(Sender: TObject);
begin
  BearbeitenFrame.lblWert19.Caption := 'Vorfahren ermitteln';
  lab18ein;
end;

procedure TForm1.ZeigeSpitzVorfahrenFortschritt(AWert: Integer);
begin
  BearbeitenFrame.lblWert18.Caption := IntToStr(AWert);
  BearbeitenFrame.lblWert18.Refresh;
end;

procedure TForm1.vorf_erm2(ANummer: Integer; AText: AnsiString; var AFlag: Integer);
var
  i: Integer;
  ganstr, eingabe: string;
  s1: AnsiString;
  Lauf: TSpitzVorfahrenlaufModel;
begin
  //00600F50: Vorfahren ermitteln: Der Urvater wird in die Arbeits-Tabelle
  //Table24 gesetzt und je Generation beide Eltern in neue Tabellenzeilen
  //übertragen, bis die Zielzahl an Generationen erreicht ist. AFlag bekommt
  //den Wert 1, wenn der Dialog oder eine Eingabe abgebrochen wurde.
  {00600F8D-00600F92: Das Hauptformular wird stets aktualisiert. }
  Form1.Refresh;
  {00600F97-00600FBD: Sind beide Nummerneingaben leer, wird mit einer
    Meldung der Dialog verlassen. Die Originaltexte an 60204C/602064 sind
    in der Rekonstruktion durch plausible deutschen Text ersetzt.}
  if (BearbeitenFrame.edtName.Text = '') and (BearbeitenFrame.edtVorname.Text = '') then
  begin
    Application.MessageBox(PChar('Bitte geben Sie eine Personennummer ein.'), PChar('Vorfahren'), 0);
    AFlag := 1;                       {00600FD7}
    gIntWert128 := 0;               {00600FDF}
    Exit;
  end;
  {00600FE9-00600FF6: Die Nummernliste und der Listentitel werden gesetzt.}
  gStrWert1 := 'Vorfahren von';   {00600FF1}
  gUntertitel := TAnzeigeViewModel.VorfahrenUntertitel(
    BearbeitenFrame.cmbWert4.Text, BearbeitenFrame.dbeVornamen.Field.AsString,
    DataModule2.LeseVorfahrentitelDaten, Form31.chkBekenntnis.Checked);
  {0060117B: Die Arbeits-Variable fuer die Nummernerfassung ist die
    Vorgabe '1' fuer die Dialogbearbeitung.}
  gStrTextWert14 := '1';               {0060117B-00601185}
  {0060118A-006011A1: Ist die startseitige Option gesetzt, wird die
    Eingabe uebersprungen.}
  if not Form26.radVorfahren.Checked then
  begin
    {006011A3-006011AF: Eingabe der Kekule-Nummer. Diese ist zugleich das
      Startjahr des Stammbaums - siehe 006012CF. Der Originalcode hat den
      Wert-String in ECX an die Funktion uebergeben}
    eingabe := gStrTextWert14;
    if not InputQuery('Vorfahren', 'Beginn mit Kekulé-Nr.: ', eingabe) then
    begin
      {006011C9-006011D6: Abbruch: Flag, ruecksetzen, Ende.}
      AFlag := 1;
      gIntWert128 := 0;
      Exit;
    end;
    gStrTextWert14 := eingabe;
    {006011DB-006011EA: Der Vergleich ist lexikographisch gegen '0', jede
      Zeichenkette, die nicht groesser als '0' ist, bricht ab.}
    if gStrTextWert14 <= '0' then
    begin
      AFlag := 1;
      gIntWert128 := 0;
      Exit;
    end;
  end;
  {006011F0-00601207: Die Zielzahl der Generationen wird einmal gefragt.
    Abbruch und ungueltige Werte loesen dasselbe Abbruchverhalten aus.}
  ganstr := '1';                      {006011F3-006011F8}
  {006011FE-00601237: Eingabe der Generationen - der Dialogtext lautet
    "Wieviele Generationen?"}
  if (not InputQuery('Vorfahren', 'Wieviele Generationen: ', ganstr)) or (ganstr <= '0') then
  begin
    AFlag := 1;
    Exit;
  end;
  {0060123D-0060126E: Der Originalcode vergleicht den String lexikographisch
    und dekrementiert ihn erst in der Stringdomain: bei '10' fuehrt das
    etwa zum Ergebnis '0'. Diese Falle ist Teil des Originals und wird
    exakt so neu gebaut.}
  if ganstr > '1' then
    ganstr := IntToStr(StrToInt(ganstr) - 1);
  i := StrToInt(ganstr);              {00601317-0060131F}
  {00601322-00601340: Bei den direkten Ahnen werden maximal neun
    Generationen berechnet.}
  if (gModus = 'Vorgr1') and (i > 9) then
    i := 9;
  Lauf := TSpitzVorfahrenlaufModel.Create(i);
  try
  {0060126E-00601273: Vor der Tabellenarbeit das Formular aktualisieren.}
  Form1.Refresh;
  if not DataModule2.ErzeugeSpitzVorfahren(ANummer, AText, gStrTextWert14,
    ErzeugeSpitzVorfahrenlaufRegeln(Lauf), Form31.chkQuellen.Checked,
    Form31.chkTrauzeugen.Checked, SpitzVorfahrenStandesamtFormatieren,
    BeginneSpitzVorfahrenFortschritt, ZeigeSpitzVorfahrenFortschritt) then
    Exit;

  {00601F23-00601F4C: Die Fortschrittszeilen werden verborgen, die
    Zusammenfassung wird nur bei den Listen-Aufgaben gezeigt.}
  BearbeitenFrame.lblWert18.Visible := False;                         {00601F25}
  BearbeitenFrame.lblWert19.Visible := False;                         {00601F32}
  if gModus <> 'Sppr' then                  {00601F3D}
  begin
    {00601F54-00601FB7: Anzahl der Generationen (h) und geschaetzte
      Personenanzahl (Laeenge der Nummerliste / 7 gerundet + 1).}
    ganstr := IntToStr(Lauf.Generation);
    s1 := Lauf.Nummern + ' Generation(en) / ' + ganstr +
          IntToStr(Round(Length(Lauf.Nummern) / 7) + 1) + ' Person(en) gefunden.';
    ShowMessage(s1);                               {00601FB7}
  end;
  {00601FC4-00601FDB: Hauptformular am Schluss aktualisieren.}
  Form1.Refresh;
  finally
    Lauf.Free;
  end;
end;

procedure TForm1.Hilfe1Click(Sender: TObject);
begin
  ShowMessage('Bitte die beiliegende Datei "Handbuch.pdf" ben' + #252 + 'tzen');

end;

procedure TForm1.GrafikI1Click(Sender: TObject);
begin
  { The chart of the descendants is shown. }
  speich1;
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  if FPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  if BearbeitenFrame.grdKinder.Cells[1, 0] = '' then
  begin
    ShowMessage('Keine Nachfahren gefunden.');
    Exit;
  end;
  gIntWert121 := 0;
  gModus := 'Nachgr1';
  gAktivesFormular := Form14;
  Form12.Caption := 'Nachfahren-Grafik horiz.';
  Form12.ShowModal;
  gStrTextWert12 := '1';
  if (Form12.SpinEdit1.Value - 1 < 0) or (gIntWert121 = 1) then
  begin
    Form12.ModalResult := 2;
    gIntWert121 := 1;
  end
  else
  begin
    anzeigen;
  end;
end;

procedure TForm1.Grafikalt1Click(Sender: TObject);
begin
  { The chart of the ancestors is shown. }
  speich1;
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  if FPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  if (FPersonen.FieldByName('Vater').AsInteger = 0) and
     (FPersonen.FieldByName('Mutter').AsInteger = 0) then
  begin
    ShowMessage('Keine Vorfahren gefunden.');
    Exit;
  end;
  gModus := 'Vorgr1';
  gAktivesFormular := Form13;
  gIntWert121 := 0;
  Form12.Caption := 'Vorfahren-Grafik horiz.';
  Form12.ShowModal;
  anzeigen;
end;

procedure TForm1.allePersonen3Click(Sender: TObject);
begin
  { The family tree with all the persons is shown. }
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  if FPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  aspitz(Sender);
end;

procedure TForm1.Basisahnen1Click(Sender: TObject);
begin
  { The family tree of the direct ancestors is shown. }
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  if FPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  basahnen(Sender);
end;

procedure TForm1.Listen;
var
  nach: AnsiString;
  trim1: AnsiString;
  trim2: AnsiString;
  f: TForm19;
begin
  //005FBF0C: Parameterdialog fuer Nachfahren- undVorfahrenlisten
  //anzeigen und danach die Liste waehlen bzw. den Dialog verlassen.
  pagWert1.ActivePage := tabBearbeiten;
  FGedcomQuellenTitel.Open;
  DataModule2.Sortiere(FGedcomQuellenTitel, soTitel);
  FGedcomQuellenTitel.First;
  if gModus = 'Nach' then
  begin
    nach := Trim(BearbeitenFrame.grdKinder.Cells[1, 0]);
    if nach = '' then
    begin
      ShowMessage('Keine Nachfahren gefunden.');
      Exit;
    end;
  end;
  if gModus = 'Vorf' then
  begin
    trim1 := Trim(BearbeitenFrame.edtName.Text);
    trim2 := Trim(BearbeitenFrame.edtVorname.Text);
    if (trim1 = '') and (trim2 = '') then
    begin
      ShowMessage('Keine Vorfahren gefunden.');
      Exit;
    end;
  end;
  f := TForm19.Create(Self);
  Form19 := f;
  try
    Form19.BindeDaten(DataModule2.AusgabeZeilenDataSet,
      DataModule2.PersonenDataSet, DataModule2.Personen5DataSet,
      DataModule2.Personen6DataSet, DataModule2.Personen7DataSet,
      DataModule2.Ehen2DataSet, DataModule2.Ehen3DataSet,
      DataModule2.Ehen4DataSet, DataModule2.GedcomQuellenDataSet,
      DataModule2.OrteDataSet);
    Form19.panListenoptionen.Hide;
    if gModus = 'Nach' then
      Form19.RichteNachfahrenlistenFuerListenEin
    else if gModus = 'Vorf' then
      Form19.RichteVorfahrenlistenFuerListenEin
    else
      Form19.panListenoptionen.Hide;
    Form19.ShowModal;
  finally
    Form19.Release;
  end;
end;

procedure TForm1.Proband1Click(Sender: TObject);
begin
  { The family tree of the "Proband" is shown. }
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  if FPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  gModus := 'Sppr';
  pspitz(Sender);
end;

procedure TForm1.Adressendateischreiben1Click(Sender: TObject);
begin
  //005FD964: Adressen-Liste schreiben (ueber den Dialog in Form3).
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  speich1;
  if FPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  Form3.adrschreib;
end;

procedure TForm1.tabAdresseEnter(Sender: TObject);
begin
  { Der Frame bereitet die Rohdaten synchron fuer sein Label auf. }
  AdresseFrame.ZeigeTitel(FPersonen.FieldByName('Name').AsString,
    FPersonen.FieldByName('Vornamen').AsString);
  FrameGrafikBeimAktivieren(AdresseFrame);
end;

procedure TForm1.Listen2Click(Sender: TObject);
begin
  { The list of the ancestors ("Vorfahren") is shown. }
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  gListenZaehlerA := 0;
  gListenZaehlerB := 0;
  gModus := 'Vorf';
  Vorlist(Sender);
end;

procedure TForm1.Button1Click(Sender: TObject);
begin
  { 005FD6A0: In den Namen und Vornamen wird das erste Komma durch ein
    Leerzeichen ersetzt. Die Anzahl der Vornahmen wird am Ende
    gemeldet. }
  ShowMessage(IntToStr(DataModule2.ErsetzeNamenskommas(ErsetzeErstesNamenskomma)) +
    ' Ersetzungen vorgenommen.');
end;

procedure TForm1.geschachtelt1Click(Sender: TObject);
begin
  GeschachtelteNachfahrenBefehlAusfuehren;
end;

procedure TForm1.AHNENDOSeinlesen1Click(Sender: TObject);
var
  voldir: AnsiString;
  fname: AnsiString;
  fn: AnsiString;
begin
  //005FDAA4: AHNENWIN-DOS-Daten einlesen. Der Dateiname kommt ueber
  //den Opendialog; bei vorhandenen Daten wird nachgefragt, ob die
  //Bestandsdaten geloescht werden; das Einlesen macht Form3.ahndosein.
  voldir := GetCurrentDir;
  dlgWert12.FileName := '';
  dlgWert12.FilterIndex := 1;
  if not dlgWert12.Execute then
    Exit;
  fname := dlgWert12.FileName;
  fn := dlgWert12.FileName;
  if (fname = '') or (fn = '') then
    Exit;
  Screen.Cursor := crHourGlass;
  BeginneProgrammarbeit;
  try
    gIntWert119 := 0;
    if FPersonen.FieldByName('Nummer').AsInteger > 0 then
    begin
      if Application.MessageBox(
         'Die Bestandsdaten werden gel' + #246 + 'scht ?',
         'AHNENWIN-DOS einlesen', mb_YESNO) = IDYES then
      begin
        Datenlschen1Click(nil);
        Refresh;
      end
      else
        gIntWert119 := gIntWert120;
    end;
    Refresh;
    Form3.ahndosein;
  finally
    Screen.Cursor := crDefault;
    BeendeProgrammarbeit;
  end;
  tabenab;
  ChDir(voldir);
  BearbeitenFrame.lblProperty.Visible := True;
  BearbeitenFrame.lblVater.Visible := True;
  DataModule2.PositionierePersonenNachImport(gIntWert120);
  DataModule2.OeffneNachDOSImport;
  anzeigen;
end;

procedure TForm1.OSBeinlesen1Click(Sender: TObject);
var
  voldir: AnsiString;
  fname: AnsiString;
  fn: AnsiString;
begin
  //005FDD0C: OS/2-Daten einlesen. Der Dateiname wird ueber den
  //Opendialog geholt; bei vorhandenen Daten wird nachgefragt, ob
  //die Bestandsdaten geloescht werden sollen, dann Ruft die Routine
  //in Form3.schreibtab_005F to. Danach wird die Ansicht aufgebaut.
  voldir := GetCurrentDir;
  dlgWert12.FileName := '';
  dlgWert12.FilterIndex := 2;
  if not dlgWert12.Execute then
    Exit;
  fname := dlgWert12.FileName;
  fn := dlgWert12.FileName;
  if (fname = '') or (fn = '') then
    Exit;
  Screen.Cursor := crHourGlass;
  BeginneProgrammarbeit;
  try
    gIntWert119 := 0;
    if FPersonen.FieldByName('Nummer').AsInteger > 0 then
    begin
      if Application.MessageBox(
         'Die Bestandsdaten werden gel' + #246 + 'scht ?',
         'OS-Daten einlesen', mb_YESNO) = IDYES then
      begin
        Datenlschen1Click(nil);
        Refresh;
      end
      else
        gIntWert119 := gIntWert120;
    end;
    Form3.osbein;
  finally
    Screen.Cursor := crDefault;
    BeendeProgrammarbeit;
  end;
  ChDir(voldir);
  listen_akt;
  DataModule2.PositionierePersonenNachImport(gIntWert120);
  BearbeitenFrame.lblProperty.Visible := True;
  BearbeitenFrame.lblVater.Visible := True;
  DataModule2.OeffneEhenNachOSImport;
  anzeigen;
end;

procedure TForm1.pagWert1Exit(Sender: TObject);
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.FormActivate(Sender: TObject);
begin
  TabellenLeerlaufAktivitaet;
  { The field for the name of the father gets the input. }
  BearbeitenFrame.FokussiereVornamen;
end;

procedure TForm1.aspitz(ASender: TObject);
begin
  SpitzbasisDruckbefehlAusfuehren(sbaAlleSpitzenAhnen);
end;

procedure TForm1.pspitz(ASender: TObject);
begin
  SpitzbasisDruckbefehlAusfuehren(sbaProbandenSpitzenAhnen);
end;

procedure TForm1.basahnen(ASender: TObject);
begin
  SpitzbasisDruckbefehlAusfuehren(sbaBasisAhnen);
end;

procedure TForm1.Quellenliste1Click(Sender: TObject);
begin
  QuellenlisteDruckbefehlAusfuehren;
end;

procedure TForm1.tabAuswahlShow(Sender: TObject);
begin
  { Bewusste Abweichung vom Original (2026-12-13): der modale Dialog Form3
    entfaellt im Tab-Pfad. Die BDE-Vorbereitung bleibt an der Originalstelle;
    Felder leeren, Fokus und Grid-Refresh laufen direkt im Auswahl-Frame. }
  if gJahresFilter > 1 then
  begin
    DataModule2.SetzeAuswahlJahresfilter(gJahresFilter);
    BearbeitenFrame.dbtNummer.Color := $00FFFF;
  end;
  DataModule2.BereiteAuswahllisteVor(AUSWAHL_INDEX_NAME);
  AuswahlFrame.AuswahlAktivieren;
end;

procedure TForm1.VerdrahteAuswahlFrame;
begin
  { Adresskompatibler Alias: das Grid gehoert jetzt dem Frame, der Host
    behaelt den Namen DBGrid1 (//424). Der Host liefert weiterhin den
    Quelldatensatz; das Frame zeigt daraus einen eigenen Snapshot. }
  AuswahlFrame.SetzeAuswahlAktionen(Self);
  AuswahlFrame.BindeDaten(DataModule2.Personen6DataSet);
end;

procedure TForm1.PersonSuchen(
  const AAuftrag: TAuswahlSuchauftrag);
begin
  AuswahlPersonSuchen(Self, AAuftrag);
end;

procedure TForm1.AuswahlPersonSuchen(Sender: TObject;
  const AAuftrag: TAuswahlSuchauftrag);
begin
  { Original btnSuchenClick / edtNameOderNummerExit (00583D74/005840EC). }
  if AAuftrag.Art = asaNummer then
  begin
    if AAuftrag.SetzeNummer then
      gIntWert14 := AAuftrag.Nummer;
    DataModule2.SucheAuswahlNummer(AAuftrag.Nummer);
    AuswahlFrame.PositioniereNummer(AAuftrag.Nummer);
  end
  else if AAuftrag.Art = asaName then
  begin
    DataModule2.SucheAuswahlNamen(AUSWAHL_INDEX_NAME, AAuftrag.Name, AAuftrag.Vorname);
  end;
end;

procedure TForm1.PersonOeffnen(ANummer: Integer);
begin
  AuswahlPersonOeffnen(Self, ANummer);
end;

procedure TForm1.AuswahlPersonOeffnen(Sender: TObject; ANummer: Integer);
begin
  { Original DBGrid1DblClick / Enter-Zweig von DBGrid1KeyDown. }
  if DataModule2.PositioniereAuswahlperson(ANummer) then
  begin
    pagWert1.ActivePage := tabBearbeiten;
    anzeigen;
  end;
end;

procedure TForm1.BuchstabeSuchen(AKey: Word);
begin
  AuswahlBuchstabe(Self, AKey);
end;

procedure TForm1.AuswahlBuchstabe(Sender: TObject; AKey: Word);
begin
  if Pos(Chr(AKey), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ') > 0 then
    DataModule2.SucheAuswahlBuchstaben(Chr(AKey));
end;

procedure TForm1.Schliessen;
begin
  AuswahlZurueck(Self);
end;

procedure TForm1.AuswahlZurueck(Sender: TObject);
begin
  pagWert1.ActivePage := tabBearbeiten;
  anzeigen;
end;

procedure TForm1.fcapt;
var
  s: string;
begin
  { The title of the window is asked for and written into the configuration
    file as well. }
  gStrWert15 := Copy(Caption, 1, MaxFenstertitelLaenge);
  s := InputBox('Fenstertitel', 'Neuer Fenstertitel: ', gStrWert15);
  gStrWert15 := Copy(s, 1, MaxFenstertitelLaenge);
  Caption := gStrWert15;
  Application.Title := gStrWert15;
end;

procedure TForm1.Fenstertitelndern1Click(Sender: TObject);
begin
  { the title of the window is changed. }
  fcapt;
end;


procedure TForm1.HofnamenVerwaltung1Click(Sender: TObject);
begin
  FHofnamen.Open;

  FHofnamen.First;

  Form39.ShowModal;

end;

procedure TForm1.ZeigeVerwandte(const APerson: TVerwandtenPerson);
var
  Zeile: TVerwandtenRasterzeile;
  Index, Spalte: Integer;
begin
  Zeile := TAnzeigeViewModel.Verwandtenzeile(APerson);
  Index := BearbeitenFrame.grdListe.RowCount;
  BearbeitenFrame.grdListe.RowCount := Index + 1;
  for Spalte := 0 to 3 do
    BearbeitenFrame.grdListe.Cells[Spalte, Index] := Zeile.Spalte[Spalte];
  BearbeitenFrame.SetzeListenSprungnummer(Index, Zeile.Nummer);
end;

procedure TForm1.ZeigeVerwandtschaftsliste(AMaennlich: Boolean);
var
  Bezug: TPersonenBezug;
  Kopf: TVerwandtenRasterzeile;
  Elterngeschwister: TElterngeschwisterModel;
  Kette: TVerwandtschaftsKette;
  Maenner, Frauen, Verwandte, Nichten, Cousinen: string;
  Titel, Abschnitt, NichtenTitel, CousinenTitel, Geschlecht: string;
  Filter: TVerwandtenFilter;
  Zeile, Spalte: Integer;
begin
  if AMaennlich then
  begin
    Titel := 'Vetter(n) von ';
    Abschnitt := 'Onkel:';
    NichtenTitel := 'Neffe(n):';
    CousinenTitel := 'Cousin(s):';
    Geschlecht := 'M';
    Filter := vfNeffen;
  end
  else
  begin
    Titel := 'Base(n) von ';
    Abschnitt := 'Tante(n):';
    NichtenTitel := 'Nichte(n):';
    CousinenTitel := 'Cousine(n):';
    Geschlecht := 'W';
    Filter := vfNichten;
  end;
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  Bezug := DataModule2.LesePersonenbezug;
  BearbeitenFrame.VerwerfeListenSprungdaten;
  for Zeile := 0 to BearbeitenFrame.grdListe.RowCount - 1 do
    for Spalte := 0 to 4 do
      BearbeitenFrame.grdListe.Cells[Spalte, Zeile] := '';
  BearbeitenFrame.grdListe.RowCount := 2;
  Elterngeschwister := TElterngeschwisterModel.Create;
  try
    DataModule2.LeseElterngeschwister(Bezug.VaterNummer, Bezug.MutterNummer,
      Elterngeschwister.FuegeHinzu);
    Maenner := Elterngeschwister.Maenner;
    Frauen := Elterngeschwister.Frauen;
  finally
    Elterngeschwister.Free;
  end;
  DataModule2.PositioniereVerwandtenPerson(Bezug.Nummer);
  BearbeitenFrame.grdListe.Visible := True;
  Kopf := TAnzeigeViewModel.Verwandtenzeile(DataModule2.LeseVerwandtenPerson);
  BearbeitenFrame.grdListe.Cells[0, 0] := Kopf.Spalte[0];
  BearbeitenFrame.SetzeListenSprungnummer(0, Kopf.Nummer);
  BearbeitenFrame.grdListe.Cells[1, 0] := Titel + Kopf.Spalte[1];
  BearbeitenFrame.grdListe.Cells[2, 0] := Kopf.Spalte[2];
  BearbeitenFrame.grdListe.Cells[3, 0] := Kopf.Spalte[3];
  BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1;
  BearbeitenFrame.grdListe.Cells[1, BearbeitenFrame.grdListe.RowCount - 1] := Abschnitt;
  DataModule2.LeseTantenUndOnkel(Maenner, Frauen, AMaennlich, ZeigeVerwandte);
  Kette := TVerwandtschaftsKette.Create;
  try
    DataModule2.LeseVerwandteFuerNichtenNeffen(Bezug.Nummer, Bezug.VaterNummer,
      Bezug.MutterNummer, AMaennlich, Kette.FuegeHinzu);
    Verwandte := Kette.Wert;
  finally
    Kette.Free;
  end;
  Kette := TVerwandtschaftsKette.Create;
  try
    DataModule2.LeseNichtenNeffen(Verwandte, Bezug.Nummer, AMaennlich,
      Kette.FuegeHinzu);
    Nichten := Kette.Wert;
  finally
    Kette.Free;
  end;
  if Trim(Nichten) <> '' then
  begin
    BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1;
    BearbeitenFrame.grdListe.Cells[1, BearbeitenFrame.grdListe.RowCount - 1] := NichtenTitel;
  end;
  DataModule2.LeseVerwandteAusKette(Nichten, Bezug.Nummer, Filter, ZeigeVerwandte);
  Kette := TVerwandtschaftsKette.Create;
  try
    DataModule2.LeseCousinen(Maenner, Frauen, Geschlecht, Kette.FuegeHinzu);
    Cousinen := Kette.Wert;
  finally
    Kette.Free;
  end;
  if Trim(Cousinen) <> '' then
  begin
    BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1;
    BearbeitenFrame.grdListe.Cells[1, BearbeitenFrame.grdListe.RowCount - 1] := CousinenTitel;
  end;
  DataModule2.LeseVerwandteAusKette(Cousinen, Bezug.Nummer, vfAlle, ZeigeVerwandte);
end;

procedure TForm1.Vettern1Click(Sender: TObject);
begin
  ZeigeVerwandtschaftsliste(True);
end;

procedure TForm1.Verwandtschaft1Click(Sender: TObject);
var
  s: AnsiString;
begin
  { The person is looked for in the list of the relations. }
  elem('aus');
  s := UmlautObercase(FPersonen.FieldByName('Name').AsString);
  SetzeSuchTitel(staVerwandt, s, FPersonen.FieldByName('Vornamen').AsString,
    '', '', False);
  tabWert7.Show;
  Form3.edtNameOderNummer.Text := '';
  gModus := 'Verw';
  Form3.ShowModal;
end;

procedure TForm1.EhenKiordnen1Click(Sender: TObject);
var
  Nummerierung: TFamilienNummerierung;
begin
  { The marriages and the children are sorted by the date of the
    marriage resp. of the birth and are numbered within the family.

    The marriages of a person get the numbers 01, 02, ... (the field
    "Indm" of the table of the marriages), the children of a father
    resp. of a mother the numbers 01, 02, ... (the field "Indt" of the
    table of the persons).  The year of the birth resp. of the baptism
    is written into the field "Indj". }
  if MessageDlg('Wenn Sie fortfahren, werden alle Ehen und Kinder nach ' +
    'Heirats- bzw.Geburtsdatum sortiert!', mtWarning, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  BeginneProgrammarbeit;
  try
  Screen.Cursor := crHourGlass;
  BearbeitenFrame.lblWert18.Caption := '';
  BearbeitenFrame.lblWert18.Refresh;
  BearbeitenFrame.lblWert18.Visible := True;
  BearbeitenFrame.lblWert19.Caption := 'Ehen/Ki.ordnen';
  BearbeitenFrame.lblWert19.Visible := True;
  BearbeitenFrame.lblWert19.Refresh;

  Nummerierung := TFamilienNummerierung.Create;
  try
    DataModule2.OrdneEhenUndKinder(ZeigeListenfortschritt,
      ErzeugeFamiliennummerierungsRegeln(Nummerierung));
  finally
    Nummerierung.Free;
  end;
  BearbeitenFrame.lblWert18.Visible := False;
  BearbeitenFrame.lblWert19.Visible := False;
  Screen.Cursor := crDefault;
  anzeigen;
  finally
    BeendeProgrammarbeit;
  end;
end;

procedure TForm1.EheortVerlassen(Sender: TObject);
var
  val: AnsiString;
  Feld: TField;
  Unveraendert: Boolean;
  Quelle: TQuellenEingabefeld;
begin
  //0060D28C: Gemeinsamer Exit-Handler der Tauf-/Hochzeits-/Sterbeort-
  //und Quellenfelder: Wert in die passende Table5-Spalte schreiben und
  //einen noch nicht registrierten Ort nachtragen.
  if (Sender = DetailsFrame.cmbWert1) or
    (Sender = DetailsFrame.cmbWert2) or
    (Sender = DetailsFrame.cmbWert3) then
  begin
    FOrtEingabe.EheortAbschliessen(Sender);
    Exit;
  end;
  if Sender is TDBComboBox then
  begin
    Unveraendert := FOrtEingabe.EheortAbschliessen(Sender);
    Feld := TDBComboBox(Sender).Field;
    val := TDBComboBox(Sender).Text;
    DataModule2.SpeichereEheort(Feld, val, Unveraendert);
    Exit;
  end;
  if (gIntWert110 = 1) and EheFrame.dscEhe.Enabled then
  begin
    DataModule2.BeginneEhequelle(EheFrame.dscEhe.DataSet);
    Quelle := qefKeines;
    val := '';
    if Sender = EheFrame.cmbWert23 then
    begin
      Quelle := qefHeirat;
      val := EheFrame.cmbWert23.Text;
    end;
    if Sender = EheFrame.cmbWert24 then
    begin
      Quelle := qefStandesamt;
      val := EheFrame.cmbWert24.Text;
    end;
    if Sender = EheFrame.cmbWert25 then
    begin
      Quelle := qefScheidung;
      val := EheFrame.cmbWert25.Text;
    end;
    DataModule2.SpeichereEhequelle(EheFrame.dscEhe.DataSet, Quelle, val);
  end;
end;

procedure TForm1.SchreibeQuellenfeld(Sender: TObject);
var
  val: AnsiString;
  Quelle: TQuellenEingabefeld;
begin
  //0060D780: Gemeinsamer Exit-Handler der Quellenfelder: Text in die
  //passende Table1-/Table5-Spalte schreiben, unbekannten Titel in der
  //Titeltabelle (Table38) nachtragen.
  val := '';
  Quelle := qefKeines;
  if Sender = DetailsFrame.cmbWert11 then
  begin
    val := DetailsFrame.cmbWert11.Text;
    Quelle := qefPerson;
  end;
  if Sender = DetailsFrame.cmbWert12 then
  begin
    val := DetailsFrame.cmbWert12.Text;
    Quelle := qefGeburt;
  end;
  if Sender = DetailsFrame.cmbWert13 then
  begin
    val := DetailsFrame.cmbWert13.Text;
    Quelle := qefTaufe;
  end;
  if Sender = DetailsFrame.cmbWert14 then
  begin
    val := DetailsFrame.cmbWert14.Text;
    Quelle := qefTod;
  end;
  if Sender = DetailsFrame.cmbWert15 then
  begin
    val := DetailsFrame.cmbWert15.Text;
    Quelle := qefBestattung;
  end;
  if Sender = EheFrame.cmbWert23 then
  begin
    val := EheFrame.cmbWert23.Text;
    Quelle := qefHeirat;
  end;
  if Sender = EheFrame.cmbWert24 then
  begin
    val := EheFrame.cmbWert24.Text;
    Quelle := qefStandesamt;
  end;
  if Sender = EheFrame.cmbWert25 then
  begin
    val := EheFrame.cmbWert25.Text;
    Quelle := qefScheidung;
  end;
  if Quelle in [qefHeirat, qefStandesamt, qefScheidung] then
  begin
    if not EheFrame.dscEhe.Enabled then Exit;
    if not DataModule2.BereiteEheQuellenEingabeVor(
      EheFrame.dscEhe.DataSet, Quelle, val) then Exit;
  end
  else
  begin
    if not Assigned(DetailsFrame.dbeVornamen.DataSource) then Exit;
    if not DataModule2.BereitePersonenQuellenEingabeVor(
      DetailsFrame.dbeVornamen.DataSource.DataSet, Quelle, val,
      not DetailsFrame.PersonenEntwurfAktiv) then Exit;
  end;
  val := Trim(val);
  ErgaenzeQuellenlisten(val);
  DataModule2.RegistriereQuellenEingabe(val);
end;

procedure TForm1.ErgaenzeQuellenlisten(const ATitel: string);
begin
  { Die Quellen-Comboboxen werden erst beim Aufklappen aus der Tabelle
    gefuellt; eine vorherige Eager-Liste ist nicht mehr noetig. }
end;

procedure TForm1.StringGrid5MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Zeilen: TStringList;
  i: Integer;
begin
  //0060C3A8: Rechtsklick - Suchergebnisse der StringGrid5 in Textdatei
  //schreiben (Tabulator zwischen den Spalten).
  if Button = mbRight then
  begin
    if MessageDlg('Ergebnisse in Datei schreiben ?', mtConfirmation,
      [mbYes, mbNo], 0) = mrYes then
    begin
      dlgWert1.DefaultExt := 'txt';
      dlgWert1.Filter := 'Text-Dateien (*.txt)|*.txt';
      if dlgWert1.Execute then
      begin
        if Trim(dlgWert1.FileName) <> '' then
        begin
          Zeilen := TStringList.Create;
          try
            for i := 0 to BearbeitenFrame.grdListe.RowCount - 1 do
              Zeilen.Add(BearbeitenFrame.grdListe.Cells[0, i] + #9 +
                BearbeitenFrame.grdListe.Cells[1, i] + #9 + BearbeitenFrame.grdListe.Cells[2, i] + #9 +
                BearbeitenFrame.grdListe.Cells[3, i] + #9 + BearbeitenFrame.grdListe.Cells[4, i]);
            SchreibeSuchergebnisText(dlgWert1.FileName, Zeilen);
          finally
            Zeilen.Free;
          end;
        end;
      end;
    end;
  end;
end;

procedure TForm1.AktualisierePersonennameOderOrt(Sender: TObject);
var
  name, ortval, gespeicherterName: AnsiString;
  feld: TField;
  unveraendert, nameGewaehlt: Boolean;
begin
  //0060C678: Gemeinsamer Exit-Handler der Personen- und Ortsrelationen.
  //Der Text des verlassenen Feldes wird in die passende Table1-Spalte
  //geschrieben, unbekannte Namen/Orte nachgetragen und alle Folgefelder
  //neu synchronisiert.
  if Sender is TDBComboBox then
  begin
    unveraendert := FOrtEingabe.PersonenortAbschliessen(Sender);
    feld := TDBComboBox(Sender).Field;
    ortval := TDBComboBox(Sender).Text;
    DataModule2.SpeicherePersonenort(feld, ortval, unveraendert, gIntWert120);
    Exit;
  end;
  name := '';
  if Sender = BearbeitenFrame.cmbWert4 then
    name := BearbeitenFrame.cmbWert4.Text;
  if Sender = DetailsFrame.cmbWert10 then
    name := DetailsFrame.cmbWert10.Text;
  if (Sender = DetailsFrame.cmbWert10) and DetailsFrame.PersonenEntwurfAktiv then
  begin
    DetailsFrame.PersonenEntwurf.SetzePersonenname(name);
    Exit;
  end;
  if Trim(name) <> '' then
  begin
    if DataModule2.BereitePersonennameVor(name) then
      DataModule2.RegistrierePersonenname(name);
    schen1.Enabled := True;
  end;
  if not DataModule2.PersonennameVollstaendig then Exit;
  if (DetailsFrame.cmbWert10.Text = DataModule2.AktuellerPersonenname) and
     (BearbeitenFrame.cmbWert4.Text = DataModule2.AktuellerPersonenname) then
    Exit;
  DataModule2.BeginnePersonennameSpeichern(gIntWert120);
  nameGewaehlt := False;
  gespeicherterName := '';
  if Sender = BearbeitenFrame.cmbWert4 then
  begin
    nameGewaehlt := True;
    gespeicherterName := BearbeitenFrame.cmbWert4.Text;
  end;
  if Sender = DetailsFrame.cmbWert10 then
  begin
    nameGewaehlt := True;
    gespeicherterName := DetailsFrame.cmbWert10.Text;
  end;
  DataModule2.SpeicherePersonenname(nameGewaehlt, gespeicherterName);
  { Result fields all sync }
  BearbeitenFrame.cmbWert4.Text := DataModule2.AktuellerPersonenname;
  DetailsFrame.cmbWert10.Text := DataModule2.AktuellerPersonenname;
  DataModule2.SchliessePersonennameAb(name);
end;

function TForm1.AuswahlPausiertOrtscan: Boolean;
begin
  Result := (pagWert1 <> nil) and (pagWert1.ActivePage = tabAuswahl);
end;

procedure TForm1.tabEhenuaShow(Sender: TObject);
begin
  { The method of the original has an empty body. }
end;

procedure TForm1.BerufeVerwaltung1Click(Sender: TObject);
begin
  Form36.ShowModal;

end;

procedure TForm1.BeginneTaufortkorrektur(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
end;

procedure TForm1.GebDatumTaufdatum1Click(Sender: TObject);
begin
  BeginneProgrammarbeit;
  try
    DataModule2.KorrigiereTauforte(BeginneTaufortkorrektur, TaufortKorrigieren);
  finally
    Screen.Cursor := crDefault;
    BeendeProgrammarbeit;
  end;
end;

procedure TForm1.DBEdit10Change(Sender: TObject);
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.DBMemo1Exit(Sender: TObject);
begin
  { Address/DFM-compatible wrapper (006180D0). The live binding lives in
    Forms\Text.dfm with the frame's own handler. }
  KommentarVerlassen;
end;

procedure TForm1.KommentarVerlassen;
begin
  { Original DBMemo1Exit: the data is saved when the memo is left. }
  speich1;
end;

procedure TForm1.VerdrahteTextFrame;
begin
  TextFrame.SetzeTextAktionen(Self);
  TextFrame.BindeDaten(DataModule2.PersonenDataSet);
end;

procedure TForm1.SetzeSuchTitel(AArt: TSucheTitelArt;
  const AName, AVorname, APartnerName, APartnerVorname: AnsiString;
  AHatPartner: Boolean);
begin
  SucheFrame.SetzeTitel(AArt, AName, AVorname, APartnerName,
    APartnerVorname, AHatPartner);
end;

procedure TForm1.MeldeGeschwisterTitel(const AName, AVorname, AGebtag,
  AGebmonat, AGebjahr, ATauftag, ATaufmonat, ATaufjahr: AnsiString;
  AKontextBreite: Integer);
begin
  { Nur Rohdaten; die Regel und der View-Zugriff liegen auf der Ereigniskette.
    Die Tab-Breite ist der Zentrier-Kontext der Originalregel. }
  if Assigned(FGeschwisterTitel) then
    FGeschwisterTitel.Melden(Self, AName, AVorname, AGebtag, AGebmonat,
      AGebjahr, ATauftag, ATaufmonat, ATaufjahr, AKontextBreite);
end;

procedure TForm1.MeldeGeschwisterLeeren;
begin
  { Nur die Meldung; die Sicht fuehrt die Leerung selbst durch. }
  if Assigned(FGeschwisterLeeren) then
    FGeschwisterLeeren.Melden(Self);
end;

procedure TForm1.MeldeGeschwisterZeile(AZeile, ANummer: Integer;
  const AName, AVorname, ANamex, ABeruf, ALebensort, AGebort, AStort,
  AGebjahr, ATaufjahr, AStjahr, ABegjahr: AnsiString;
  const AArt: AnsiString; AMutter, AGeschwVater, AGeschwMutter: Integer;
  const AAktuell: AnsiString);
begin
  { Nur Rohdaten; die Sicht rechnet Zeile und Kennung selbst im ViewModel. }
  if Assigned(FGeschwisterZeilen) then
    FGeschwisterZeilen.Melden(Self, AZeile, ANummer, AName, AVorname, ANamex,
      ABeruf, ALebensort, AGebort, AStort, AGebjahr, ATaufjahr, AStjahr,
      ABegjahr, AArt, AMutter,
      AGeschwVater, AGeschwMutter, AAktuell);
end;

procedure TForm1.MeldeGeschwisterSkalieren(AFaktor: Double);
begin
  if Assigned(FGeschwisterSkalieren) then
    FGeschwisterSkalieren.Melden(Self, AFaktor);
end;

procedure TForm1.MeldeGeschwisterZeilenhoehe(AHoehe: Integer);
begin
  if Assigned(FGeschwisterZeilenhoehe) then
    FGeschwisterZeilenhoehe.Melden(Self, AHoehe);
end;

procedure TForm1.MeldeGeschwisterSpaltenbreiten;
begin
  if Assigned(FGeschwisterSpaltenbreiten) then
    FGeschwisterSpaltenbreiten.Melden(Self);
end;

procedure TForm1.VerdrahteSucheFrame;
begin
  { Das bestehende Table9 wird genau einmal an die lokale Frame-Quelle
    gebunden. Die fachliche Klickaktion wird senderlos an den Host gemeldet. }
  SucheFrame.BindeDaten(DataModule2.Personen6DataSet);
  SucheFrame.SetzeSuchAktionen(Self);
end;

procedure TForm1.SuchtrefferAuswaehlen;
begin
  { Der BDE-Handler ignoriert Sender; den Offset-Alias weitergeben, damit
    der historische Eintrittspunkt erhalten bleibt. }
  DBGrid2DblClick(SucheFrame.grdSuchtreffer);
end;

procedure TForm1.SucheAbbrechen;
begin
  gIntWert110 := 0;
  gIntWert111 := 0;
  if gModus = 'Verw' then gModus := '';
  pagWert1.ActivePage := tabBearbeiten;
  anzeigen;
end;

procedure TForm1.SuchfilterOeffnen;
begin
  Form3.ShowModal;
end;

procedure TForm1.MeldeEheTitel(const AName, AVorname: AnsiString);
begin
  { Der Host meldet nur die Rohdaten; Titelregel und Label liegen im VM/View. }
  if Assigned(FEheTitel) then
    FEheTitel.Melden(Self, AName, AVorname);
end;

procedure TForm1.MeldeEheZeilen(const AZeilen: TEheZeilen);
begin
  if Assigned(FEheZeilen) then
    FEheZeilen.Melden(Self, AZeilen);
end;

procedure TForm1.EheFeldVerlassen(AAktion: TEheAktion);
begin
  EheAktionAusfuehren(nil, AAktion);
end;

procedure TForm1.EheAktionAusfuehren(Sender: TObject; AAktion: TEheAktion);
begin
  { Legacy-Wrapper fuer verbleibende BDE-Feld-Exits. }
  case AAktion of
    eaQuelleExit, eaHeiratsquelleExit: SchreibeQuellenfeld(EheFrame.cmbWert23);
    eaStandesamtsquelleExit: SchreibeQuellenfeld(EheFrame.cmbWert24);
    eaScheidungsquelleExit: SchreibeQuellenfeld(EheFrame.cmbWert25);
  end;
end;

procedure TForm1.VerdrahtePersonenFrames;
begin
  BearbeitenFrame.BindeKinderZustand(FKinderZustand);
  { Die Frames besitzen die Controls. Alte Handler (auch mit Sender-/Key-
    Auswertung) und Popup-Menues bleiben direkt am Hauptformular. }

  BearbeitenFrame.grdVerbindungen.PopupMenu := mnuVerbindungeinf252gen;
  BearbeitenFrame.grdKinder.PopupMenu := mnuKindeinf252gen;
  BearbeitenFrame.edtName.PopupMenu := mnuVatereinf252gen;
  BearbeitenFrame.edtVorname.PopupMenu := mnuMuttereinf252gen;
  BearbeitenFrame.dbnPersonen.BeforeAction := DBNavigator1BeforeAction;
  BearbeitenFrame.dbnPersonen.OnClick := PersonenNavigatorKlick;
  BearbeitenFrame.SetzeBerufRegistrieren(DataModule2.RegistriereBeruf);
  BearbeitenFrame.SetzeVornamenVerlassen(
    FPersonenNummern.EintragVornamenVerlassen,
    AktualisierePersonenEintragMenue);
  BearbeitenFrame.grdVerbindungen.OnRowMoved := StringGrid1RowMoved;
  BearbeitenFrame.grdKinder.OnRowMoved := StringGrid2RowMoved;
  BearbeitenFrame.dbeIDNR.OnMouseDown := DBEdit5MouseDown;
  BearbeitenFrame.SetzeHofnameRegistrieren(DataModule2.RegistriereHofname);
  BearbeitenFrame.dbeGebtag.OnChange := DBEdit8Change;
  BearbeitenFrame.dbeGebmonat.OnChange := DBEdit9Change;
  BearbeitenFrame.dbeGebjahr.OnChange := DBEdit10Change;
  BearbeitenFrame.SetzeDatumAktionen(FDatumsAnzeige.PersonenWochentag,
    FDatumsAnzeige.PersonenalterFeldVerlassen, DataModule2.UebernehmePersonenID);
  BearbeitenFrame.SetzeLebensstatusAktualisieren(
    DataModule2.AktualisierePersonenLebensstatus);
  BearbeitenFrame.updWert1.OnClick := UpDown1Click;
  BearbeitenFrame.SetzeNummerAenderung(DBEdit69Change);
  BearbeitenFrame.SetzeAdoptionsauswahlAbbrechen(AdoptionsauswahlAbbrechen);
  BearbeitenFrame.dbgPersonen.OnDblClick := DBGrid3DblClick;
  BearbeitenFrame.SetzeAdoptionPanelVerlassen(
    PruefeAdoptionVorPanelVerlassen);
  BearbeitenFrame.SetzeAdoptionsartVerlassen(AdoptionsartFeldVerlassen);
  BearbeitenFrame.SetzeAdoptionsartGeaendert(AdoptionsartAuswahlGeaendert);
  BearbeitenFrame.SetzeAdoptionsartBetreten(AdoptionsartFeldBetreten);
  BearbeitenFrame.SetzeOrtsfeldBetreten(FOrtEingabe.MerkeOrtseingabe);
  BearbeitenFrame.SetzeListenMausaktion(StringGrid5MouseDown);
  BearbeitenFrame.SetzeListenPersonOeffnen(EinzelpersonenSprungOeffnen);
  BearbeitenFrame.SetzeElternPersonOeffnen(ElternSprungOeffnen);
  BearbeitenFrame.SetzeFamilienSprungOeffnen(FamilienSprungOeffnen);
  BearbeitenFrame.SetzeNameOderOrtVerlassen(
    AktualisierePersonennameOderOrt);
  BearbeitenFrame.chkAdoptionZeitfilter.OnClick := AdoptionZeitfilterClick;
  BearbeitenFrame.cmbWert4.OnDblClick := ComboBox4DblClick;
  BearbeitenFrame.btnWert1.OnClick := Button1Click;

  DetailsFrame.SetzePersonenEntwurfAktionen(Self);

  DetailsFrame.SetzePersonenWochentagAbfrage(FDatumsAnzeige.PersonenWochentag);
  DetailsFrame.SetzeBerufRegistrieren(DataModule2.RegistriereBeruf);
  DetailsFrame.SetzeVornamenVerlassen(FPersonenNummern.DetailsVornamenVerlassen);
  DetailsFrame.SetzeQuellenfeldVerlassen(SchreibeQuellenfeld);
  DetailsFrame.SetzeNameOderOrtVerlassen(
    AktualisierePersonennameOderOrt);
  DetailsFrame.SetzeOrtsfeldBetreten(FOrtEingabe.MerkeOrtseingabe);
  DetailsFrame.SetzeEheortVerlassen(EheortVerlassen);
  DetailsFrame.dbeTaufpat.OnPersonenReferenzAktion := PersonenReferenzAktion;
  DetailsFrame.dbeTaufpat.PersonenReferenzAufloesen := PersonenReferenzAnzeige;
  DetailsFrame.dbeTaufpat.OnExit := PersonenReferenzFeldVerlassen;
  DetailsFrame.OnPersonenEntwurfBeendet := PersonenReferenzEntwurfBeendet;
  BearbeitenFrame.BindePersonenDaten(DataModule2.PersonenDataSet);
  DetailsFrame.BindePersonenDaten(DataModule2.PersonenDataSet);
end;

procedure TForm1.PersonenNavigatorKlick(Sender: TObject; Button: TNavigateBtn);
begin
  { Der VCL-Navigator liefert die Taste mit; der Legacy-Handler ignoriert sie. }
  DBNavigator1Click(Sender);
end;

procedure TForm1.EinzelpersonenSprungOeffnen(ANummer: Integer);
begin
  if DataModule2.FindePerson(ANummer, False) then
    anzeigen;
end;

procedure TForm1.ElternSprungOeffnen(ANummer: Integer);
begin
  if DataModule2.FindePerson(ANummer, True) then
    anzeigen;
end;

procedure TForm1.FamilienSprungOeffnen(ANummer: Integer);
var
  Bezug: TPersonenBezug;
begin
  if DataModule2.FindePerson(ANummer, True) then
  begin
    Bezug := DataModule2.LesePersonenbezug;
    gIntWert18 := Bezug.Nummer;
    anzeigen;
  end;
end;

procedure TForm1.VerdrahteEheFrame;
begin
  { Adresskompatible Aliase fuer die verbleibenden Legacy-Handler. }

  VerdrahteEheSignale(Self, EheFrame);
  EheFrame.SetzeOrtsfeldBetreten(FOrtEingabe.MerkeOrtseingabe);
  EheFrame.SetzeEheortAktionen(FOrtEingabe.EheortAbschliessen,
    DataModule2.SpeichereEheort);
  EheFrame.SetzeWochentagAbfrage(FDatumsAnzeige.EheWochentag);
  EheFrame.SetzeVerbindungsartSpeichern(
    DataModule2.SpeichereEheVerbindungsart);
  { Der Frame ist jetzt in TabSheet4 eingebettet und hat ein Parent-Fenster. }
  EheFrame.SetzeVerbindungsEintraege;

  EheFrame.BindeDaten(DataModule2.EhenDataSet);
  EheFrame.BindeFamiliennameDaten(DataModule2.PersonenDataSet);
  EheFrame.dbeTrauz.OnPersonenReferenzAktion := PersonenReferenzAktion;
  EheFrame.dbeSatrauz.OnPersonenReferenzAktion := PersonenReferenzAktion;
  EheFrame.dbeTrauz.PersonenReferenzAufloesen := PersonenReferenzAnzeige;
  EheFrame.dbeSatrauz.PersonenReferenzAufloesen := PersonenReferenzAnzeige;
  EheFrame.dbeTrauz.OnExit := PersonenReferenzFeldVerlassen;
  EheFrame.dbeSatrauz.OnExit := PersonenReferenzFeldVerlassen;
end;

function TForm1.WaehlePersonenReferenz(out AAnzeige: string): Integer;
var
  Dialog: TForm;
  Grid: TDBGrid;
  Quelle: TDataSource;
  Fuss: TPanel;
  Bestaetigen, Abbrechen: TButton;
  Feld: TField;
begin
  Result := 0;
  AAnzeige := '';
  if (FPersonen = nil) or not FPersonen.Active then
    raise Exception.Create('Die Personenliste ist nicht verfügbar.');
  Dialog := TForm.CreateNew(Self);
  try
    Dialog.Caption := 'Person als Zeuge oder Pate auswählen';
    Dialog.Position := poScreenCenter;
    Dialog.BorderStyle := bsSizeable;
    Dialog.Width := 700;
    Dialog.Height := 480;

    Quelle := TDataSource.Create(Dialog);
    Quelle.AutoEdit := False;
    Quelle.DataSet := FPersonen;
    Grid := TDBGrid.Create(Dialog);
    Grid.Parent := Dialog;
    Grid.Align := alClient;
    Grid.DataSource := Quelle;
    Grid.ReadOnly := True;
    Grid.Options := [dgTitles, dgIndicator, dgColumnResize, dgColLines,
      dgRowLines, dgRowSelect];

    Fuss := TPanel.Create(Dialog);
    Fuss.Parent := Dialog;
    Fuss.Align := alBottom;
    Fuss.BevelOuter := bvNone;
    Fuss.Height := 44;
    Bestaetigen := TButton.Create(Dialog);
    Bestaetigen.Parent := Fuss;
    Bestaetigen.Caption := 'Auswählen';
    Bestaetigen.ModalResult := mrOk;
    Bestaetigen.Default := True;
    Bestaetigen.SetBounds(Fuss.ClientWidth - 194, 8, 90, 28);
    Bestaetigen.Anchors := [akRight, akTop];
    Abbrechen := TButton.Create(Dialog);
    Abbrechen.Parent := Fuss;
    Abbrechen.Caption := 'Abbrechen';
    Abbrechen.ModalResult := mrCancel;
    Abbrechen.Cancel := True;
    Abbrechen.SetBounds(Fuss.ClientWidth - 98, 8, 90, 28);
    Abbrechen.Anchors := [akRight, akTop];
    Dialog.ActiveControl := Grid;

    if Dialog.ShowModal <> mrOk then Exit;
    if FPersonen.IsEmpty then Exit;
    Feld := FPersonen.FindField('Nummer');
    if (Feld = nil) or Feld.IsNull then Exit;
    Result := Feld.AsInteger;
    AAnzeige := PersonenReferenzAnzeige(Result);
  finally
    Dialog.Free;
  end;
end;

function TForm1.PersonenReferenzAnzeige(ANummer: Integer): string;
var
  DataSet: TDataSet;
  function TextFeld(AField: TField): string;
  begin
    if AField = nil then Result := ''
    else Result := AField.AsString;
  end;
  function Lies(ADataSet: TDataSet; ASuchen: Boolean): string;
  var
    Bookmark: TBookmark;
    Nummer, Vorname, Name, Namex, Familienname, Geburtsjahr, Taufjahr,
      Sterbejahr, Begjahr, Beruf, Lebensort, Todesort, Geburtsort: TField;
    HatBookmark: Boolean;
    NameText, FamiliennameText, JahrGeburt, JahrSterben, BerufText,
      OrtText: string;
    NamexTeile: TNamexTeile;
  begin
    Result := '';
    if (ADataSet = nil) or not ADataSet.Active or ADataSet.IsEmpty then Exit;
    Bookmark := nil;
    HatBookmark := False;
    try
      if ASuchen then
      begin
        Bookmark := ADataSet.GetBookmark;
        HatBookmark := Bookmark <> nil;
        if not ADataSet.Locate('Nummer', ANummer, []) then Exit;
      end;
      Nummer := ADataSet.FindField('Nummer');
      if (Nummer = nil) or (Nummer.AsInteger <> ANummer) then Exit;
      Vorname := ADataSet.FindField('Vornamen');
      Name := ADataSet.FindField('Name');
      Namex := ADataSet.FindField('Namex');
      Familienname := ADataSet.FindField('Familienname');
      Geburtsjahr := ADataSet.FindField('Gebjahr');
      Taufjahr := ADataSet.FindField('Taufjahr');
      Sterbejahr := ADataSet.FindField('Stjahr');
      Begjahr := ADataSet.FindField('Begjahr');
      Beruf := ADataSet.FindField('Beruf');
      Lebensort := ADataSet.FindField('Lebensort');
      Todesort := ADataSet.FindField('Stort');
      Geburtsort := ADataSet.FindField('Gebort');
      if (TextFeld(Familienname) = '') and (Namex <> nil) then
      begin
        ZerlegeNamex(Namex.AsString, NamexTeile);
        FamiliennameText := NamexTeile.Familienname;
      end
      else
        FamiliennameText := TextFeld(Familienname);
      ErzeugePersonenKursbezeichnung(TextFeld(Name), TextFeld(Vorname),
        FamiliennameText, TextFeld(Geburtsjahr), TextFeld(Taufjahr),
        TextFeld(Sterbejahr), TextFeld(Begjahr), TextFeld(Beruf),
        TextFeld(Lebensort), TextFeld(Todesort), TextFeld(Geburtsort),
        NameText, JahrGeburt, JahrSterben, BerufText, OrtText);
      Result := NameText +
        PersonenKursZusatz(JahrGeburt, JahrSterben, BerufText, OrtText);
    finally
      if HatBookmark then
      begin
        try
          if ADataSet.BookmarkValid(Bookmark) then
            ADataSet.GotoBookmark(Bookmark);
        finally
          ADataSet.FreeBookmark(Bookmark);
        end;
      end;
    end;
  end;
begin
  Result := '';
  if ANummer <= 0 then Exit;
  Result := Lies(FPersonen, False);
  if Result <> '' then Exit;
  DataSet := FPersonen2;
  if DataSet = nil then Exit;
  if not (DataSet.State in [dsBrowse]) then Exit;
  Result := Lies(DataSet, True);
end;

procedure TForm1.PersonenReferenzFeldVerlassen(Sender: TObject);
var
  DataSet: TDataSet;
  Nummer, Partner: TField;
begin
  if not (Sender is TPersonenReferenzEdit) then Exit;
  if TPersonenReferenzEdit(Sender).DataSource = nil then Exit;
  DataSet := TPersonenReferenzEdit(Sender).DataSource.DataSet;
  if (DataSet = nil) or not DataSet.Active or DataSet.IsEmpty or
    not (DataSet.State in [dsEdit, dsInsert]) or not DataSet.Modified then Exit;
  if (Sender = EheFrame.dbeTrauz) or (Sender = EheFrame.dbeSatrauz) then
  begin
    Nummer := DataSet.FindField('Nummer');
    Partner := DataSet.FindField('Epnum');
    if (Nummer <> nil) and (Partner <> nil) and
      (Nummer.AsInteger > 0) and (Partner.AsInteger > 0) and
      (Nummer.AsInteger <> Partner.AsInteger) then
      DataModule2.SpeichereEheFallsNoetig(DataSet)
    else if DataSet.State = dsEdit then
      DataSet.Post
    else
      DataSet.Cancel;
  end
  else
    DataSet.Post;
end;

procedure TForm1.PersonenReferenzUebernehmen(ANummer: Integer;
  const AAnzeige: string);
var
  Editor: TPersonenReferenzEdit;
  Basis: Integer;
  Rueckkehr: TTabSheet;
begin
  Editor := FPersonenReferenzEdit;
  Basis := FPersonenReferenzBasis;
  Rueckkehr := FPersonenReferenzRueckkehrSeite;
  FPersonenReferenzEdit := nil;
  FPersonenReferenzBasis := 0;
  FPersonenReferenzRueckkehrSeite := nil;
  FPersonenReferenzNeuanlage := False;
  try
    if (Basis > 0) and not DataModule2.FindePerson(Basis, True) then
      raise Exception.Create('Die Bezugsperson ist nicht mehr verfügbar.');
    if Basis > 0 then anzeigen;
    if Rueckkehr <> nil then pagWert1.ActivePage := Rueckkehr;
    if (Editor <> nil) and (ANummer > 0) then
    begin
      Editor.PersonHinzufuegen(ANummer, AAnzeige);
      PersonenReferenzFeldVerlassen(Editor);
    end;
  finally
    if Rueckkehr <> nil then pagWert1.ActivePage := Rueckkehr;
  end;
end;

procedure TForm1.PersonenReferenzAbbrechen;
var
  Basis: Integer;
  Rueckkehr: TTabSheet;
begin
  Basis := FPersonenReferenzBasis;
  Rueckkehr := FPersonenReferenzRueckkehrSeite;
  FPersonenReferenzEdit := nil;
  FPersonenReferenzBasis := 0;
  FPersonenReferenzRueckkehrSeite := nil;
  FPersonenReferenzNeuanlage := False;
  try
    if (Basis > 0) and DataModule2.FindePerson(Basis, True) then anzeigen;
  finally
    if Rueckkehr <> nil then pagWert1.ActivePage := Rueckkehr;
  end;
end;

procedure TForm1.PersonenReferenzEntwurfBeendet(Sender: TObject);
var
  Nummer: Integer;
  Anzeige: string;
begin
  if not FPersonenReferenzNeuanlage or (FPersonenReferenzEdit = nil) then Exit;
  Nummer := DetailsFrame.LetztePersonenEntwurfNummer;
  if (Nummer <= 0) or (Nummer = FPersonenReferenzBasis) then
  begin
    PersonenReferenzAbbrechen;
    Exit;
  end;
  if not DataModule2.FindePerson(Nummer, True) then
  begin
    PersonenReferenzAbbrechen;
    ShowMessage('Die neu angelegte Person ist nicht mehr verfügbar.');
    Exit;
  end;
  Anzeige := PersonenReferenzAnzeige(Nummer);
  PersonenReferenzUebernehmen(Nummer, Anzeige);
end;

procedure TForm1.PersonenReferenzAktion(Sender: TObject;
  AAktion: TPersonenReferenzAktion; ANummer: Integer);
var
  Anzeige: string;
  Basis, Nummer: Integer;
  Editor: TPersonenReferenzEdit;
begin
  if not (Sender is TPersonenReferenzEdit) then Exit;
  Editor := TPersonenReferenzEdit(Sender);
  if AAktion = praSpringen then
  begin
    PersonenReferenzFeldVerlassen(Editor);
    if not DataModule2.FindePerson(ANummer, True) then
    begin
      ShowMessage('Die referenzierte Person ist nicht mehr vorhanden.');
      Exit;
    end;
    pagWert1.ActivePage := tabBearbeiten;
    anzeigen;
    Exit;
  end;
  if FPersonenReferenzEdit <> nil then
  begin
    ShowMessage('Eine Personenreferenzauswahl ist bereits aktiv.');
    Exit;
  end;
  if DetailsFrame.PersonenEntwurfAktiv then
  begin
    ShowMessage('Ein Personenentwurf ist bereits aktiv.');
    Exit;
  end;
  if (FPersonen = nil) or not FPersonen.Active or FPersonen.IsEmpty then
  begin
    ShowMessage('Es ist keine Bezugsperson ausgewählt.');
    Exit;
  end;
  Basis := FPersonen.FieldByName('Nummer').AsInteger;
  PersonenReferenzFeldVerlassen(Editor);
  FPersonenReferenzEdit := Editor;
  FPersonenReferenzBasis := Basis;
  FPersonenReferenzRueckkehrSeite := pagWert1.ActivePage;
  FPersonenReferenzNeuanlage := AAktion = praNeuanlegen;
  if AAktion = praAuswaehlen then
  begin
    try
      Nummer := WaehlePersonenReferenz(Anzeige);
      if Nummer > 0 then PersonenReferenzUebernehmen(Nummer, Anzeige)
      else PersonenReferenzAbbrechen;
    except
      on E: Exception do
      begin
        PersonenReferenzAbbrechen;
        ShowMessage(E.Message);
      end;
    end;
    Exit;
  end;
  try
    DetailsFrame.BeginnePersonenEntwurf(0, npbAllgemein, '', 0, 0);
    pagWert1.ActivePage := tabDetails;
    DetailsFrame.dbeVornamen.SetFocus;
  except
    on E: Exception do
    begin
      PersonenReferenzAbbrechen;
      ShowMessage(E.Message);
    end;
  end;
end;

procedure TForm1.VerdrahteAdresseFrame;
begin
  AdresseFrame.SetzeAdresseAktionen(Self);
  AdresseFrame.SetzeOrtsfeldBetreten(FOrtEingabe.MerkeOrtseingabe);
  AdresseFrame.BindeDaten(DataModule2.PersonenDataSet);
end;

procedure TForm1.AdressortVerlassen;
begin
  { Der gemeinsame Legacy-Handler unterscheidet seine Felder per Sender. }
  AktualisierePersonennameOderOrt(AdresseFrame.cmbAdressort);
end;

procedure TForm1.VerdrahteGeschwisterFrame;
begin
  { W3-Zielarchitektur Schritt 6: der Host setzt keinen Callback mehr direkt
    auf den Geschwister-View (OnPersonOeffnen) und ruft Titel, Zeilen,
    Leerung und Gitter-Geometrie nicht mehr direkt auf. Nur die
    Verdrahtungsunit kennt Host, ViewModel, View und die Kette. }
  VerdrahteGeschwisterSignale(Self, GeschwisterFrame);
end;

procedure TForm1.MeldeGalerieKontext(const ADatenPfad: string; ANummer: Integer;
  const ANachname, AVorname: AnsiString);
begin
  { Schritt 7: nur Rohdaten; Scan, Beschriftung und Auswahl liegen im VM. }
  if Assigned(FGalerieKontext) then
    FGalerieKontext.Melden(Self, ADatenPfad, ANummer, ANachname, AVorname);
end;

procedure TForm1.MeldeGalerieVerlassen;
begin
  if Assigned(FGalerieVerlassen) then
    FGalerieVerlassen.Melden(Self);
end;

procedure TForm1.VerdrahteGalerieFrame;
begin
  { Schritt 7: der Host setzt keinen Callback mehr direkt auf den
    Galerie-View und ruft ZeigeBilder/BeimVerlassen nicht mehr auf. Nur die
    Verdrahtungsunit kennt Host, ViewModel und View. }
  VerdrahteBilderGalerieSignale(Self, BilderGalerie);
end;

procedure TForm1.mnuKindeinf252genPopup(Sender: TObject);
begin
  AktualisiereFamilienmenues;
end;

procedure TForm1.Lb_speich(Sender: TObject);
var
  art: string;
  Eintraege: TStrings;
begin
  { The list of the form that sent the message is written into a text
    file. }
  art := '';
  if Form28 = Sender then
    art := 'Namen';
  if Form14 = Sender then
    art := 'Orte';
  if Form36 = Sender then
    art := 'Berufe';
  if Form29 = Sender then
    art := 'Quellen';
  if Form39 = Sender then
    art := 'Hofnamen';

  dlgWert1.DefaultExt := 'txt';
  dlgWert1.Filter := 'Text-Dateien (*.txt)|*.txt';
  { The original writes the value 2 into the options; in the VCL of the
    original that was ofCreateNone, in Delphi 9 it is ofHideReadOnly. }
  dlgWert1.Options := [ofHideReadOnly];
  dlgWert1.FileName := art + '.txt';
  if dlgWert1.Execute then
  begin
    Eintraege := nil;
    if Form28 = Sender then Eintraege := Form28.lstNamen.Items;
    if Form14 = Sender then Eintraege := Form14.lstOrte.Items;
    if Form36 = Sender then Eintraege := Form36.lstBerufe.Items;
    if Form29 = Sender then Eintraege := Form29.lstQuellen.Items;
    if Form39 = Sender then Eintraege := Form39.lstHofnamen.Items;
    SchreibeListenText(dlgWert1.FileName, art, Eintraege);
  end;
end;

procedure TForm1.DBEdit9Change(Sender: TObject);
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.Image2Click(Sender: TObject);
begin
  { 00614074: compatibility wrapper; gallery state remains owned by the frame. }
  BilderGalerie.BildAngeklickt(Sender);
end;

function TForm1.GalerieTauschBestaetigen(Sender: TObject;
  const AFrage: string): Boolean;
begin
  Result := DialogDienst.Frage(AFrage, mtConfirmation,
    [mbYes, mbNo], 0) = daJa;
end;

procedure TForm1.GalerieTauschAbgeschlossen(Sender: TObject;
  const AAnzeigeDatei: string);
begin
  { The original reloads the ordinary person picture, then loads the second
    selected gallery file into Image1 and refreshes it. }
  if FileExists(AAnzeigeDatei) then
  begin
    BearbeitenFrame.imgPersonenbild.Picture.LoadFromFile(AAnzeigeDatei);
    BearbeitenFrame.imgPersonenbild.Refresh;
  end;
end;

procedure TForm1.tabBilderShow(Sender: TObject);
begin
  { 00615FD8: der Host meldet die Rohdaten; VM und View rendern die Galerie.
    Schritt 7: keine direkte Callback-Zuweisung und kein direkter Aufruf
    mehr auf den Frame - die Verdrahtung steht in FormCreate. }
  MeldeGalerieKontext(DatenVerzeichnis,
    FPersonen.FieldByName('Nummer').AsInteger, FPersonen.FieldByName('Name').AsString,
    FPersonen.FieldByName('Vornamen').AsString);
end;

procedure TForm1.Basen1Click(Sender: TObject);
begin
  ZeigeVerwandtschaftsliste(False);
end;

procedure TForm1.tabBearbeitenShow(Sender: TObject);
begin
  { The field for the name gets focus; a new-record path may have already
    selected another field in anzeigen. }
  BearbeitenFrame.FokussiereVornamen;

end;

procedure TForm1.DBEdit5MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  //006180BC: leerer Koerper (MouseDown-Funktion wird nicht genutzt).
end;

procedure TForm1.DBEdit8Change(Sender: TObject);
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.tabBilderExit(Sender: TObject);
begin
  { 00617F78: die Kette meldet Verlassen; das VM veranlasst das Leeren der
    Bildinhalte 2..25 im View (Image26 bleibt wie im Original stehen). }
  MeldeGalerieVerlassen;
end;

procedure TForm1.ComboBox4DblClick(Sender: TObject);
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.SetzeVorfahrenUntertitel(const AText: string);
begin
  gUntertitel := AText;
end;

procedure TForm1.Vorlist(Sender: TObject);
var
  startNummer, potenzGrenze, generationenAnzahl, potenzBasis: Integer; //[ebp-30]/[-14]/[-10]/ebx
  personenAnzahl: Integer;
  Vorfahrenlauf: TVorfahrenlaufModel;
  listenArt: Integer;                          //[ebp-38] ComboBox1.ItemIndex
  meldungText, eingabeText: AnsiString;
  AusgabeOptionen: TVorfahrenAusgabeOptionen;
  Ausgabe: TVorfahrenAusgabeViewModel;
  Bezug: TPersonenBezug;
  zeilenVorschau: TStringList;
  sonderFall: Boolean;                            //[ebp-59]
begin
  { (00607C78..0060BFF3) Vorfahrenlisten: baut ueber Table24 (1D0)
    eine generierte Ahnenliste mit Kekuelé-Koeffizient (Kek) auf,
    zeigt danach abhaengig von Form19.cmbListenart entweder eine
    chronologische oder eine alphabetische Liste an und gibt sie
    ueber Form15.QuickRep1 aus. Der aeussere Frame hat 175
    verwaltete Slots, Handler 0060BFF3; der innere Frame
    00607D39/0060B6F3 hat einen echten finally-Koerper
    (Form19.Release; Screen.Cursor := crDefault). }
  BeginneProgrammarbeit;
  try
    //00607CB0: Registerkarte 2 aktivieren.
    pagWert1.ActivePage := tabBearbeiten;
    //00607CC7: Nummer der Startperson merken.
    Bezug := DataModule2.LesePersonenbezug;
    startNummer := Bezug.Nummer;
    //00607CD2-00607D31: Leerlauf-Pruefung nur im Modus 'Vorf'.
    if gModus = 'Vorf' then
    begin
      if (Trim(BearbeitenFrame.edtName.Text) = '') and (Trim(BearbeitenFrame.edtVorname.Text) = '') then //00607D03/[-25]
      begin
        ShowMessage('Keine Vorfahren gefunden.');          //00607D2C
        Exit;                                              //->0060BEFE
      end;
    end;
    try
      //00607D44-00607D59: Parameterdialog erzeugen.
      Form19 := TForm19.Create(Self);                      //00607D4E
      Form19.BindeDaten(DataModule2.AusgabeZeilenDataSet,
        DataModule2.PersonenDataSet, DataModule2.Personen5DataSet,
        DataModule2.Personen6DataSet, DataModule2.Personen7DataSet,
        DataModule2.Ehen2DataSet, DataModule2.Ehen3DataSet,
        DataModule2.Ehen4DataSet, DataModule2.GedcomQuellenDataSet,
        DataModule2.OrteDataSet);
      //00607D5B-00607D68: zugehoeriges StringGrid (35C) vorbereiten.
      //00607D70-00607DD0: 'Vorf'-spezifische Beschriftung und
      //ComboBox1-Optionen.
      if gModus = 'Vorf' then
        Form19.BereiteVorfahrenlistenAuswahlVor;           //00607D8C-00607DDF
      Form19.BereiteVorfahrenlistenLayoutVor;             //00607DE4-00607EDF
      //00607EE4-00607F08: ShowModal; Abbruch (ModalResult=2)
      //verlaesst die Prozedur durch den finally-Koerper.
      Form19.ShowModal;                                    //00607F05 ([edx+0E8])
      if Form19.ModalResult = 2 then
        Exit;                                              //->0060BEFE via @TryFinallyExit 00607F03
      //00607F12-00607F41: zwei sortierte Stringlists anlegen
      //(gSortierteNamen und gSortierteKekZeilen).
      gListenZaehlerA := 0;                                  //00607F14
      gListenZaehlerB := 0;                                  //00607F1D
      gSortierteNamen := TStringList.Create;                 //00607F26
      gSortierteNamen.Sorted := True;                        //00607F3C
      gSortierteNamen.CaseSensitive := False;                //00607F48 (byte [+1D]=0)
      gSortierteKekZeilen := TStringList.Create;                 //00607F58
      gSortierteKekZeilen.Sorted := True;                        //00607F69
      gSortierteKekZeilen.CaseSensitive := False;                //00607F75
      //00607F42-00607F84: Cursor auf Sanduhr.
      Screen.Cursor := crHourGlass;                        //00607F84 (dx=0FFF5)
      //00607F89-00607FA8: Laufzaehler und Startnummer.
      //00607FAB-00607FCE: Edit2 (368) als Start-Koeffizient.
      eingabeText := Form19.edtKekNr.Text;                          //00607FBB [ebp-70]
      if not TryStrToInt(eingabeText, potenzBasis) or (potenzBasis < 1) then
      begin
        ShowMessage('Bitte eine positive Kekule-Nummer eingeben.');
        Exit;
      end;
      //00607FD9-00607FF6: Edit1 (34C) als Potenz-Grenze.
      eingabeText := Form19.edtGenerationen.Text;                          //00607FE9 [ebp-78]
      if not TryStrToInt(eingabeText, potenzGrenze) or (potenzGrenze < 1) then
      begin
        ShowMessage('Bitte eine positive Generationenzahl eingeben.');
        Exit;
      end;
      Vorfahrenlauf := TVorfahrenlaufModel.Create(potenzBasis, potenzGrenze,
        startNummer);
      try
        if not DataModule2.ErzeugeVorfahrenlauf(startNummer, potenzBasis,
          generationenAnzahl, personenAnzahl,
          ErzeugeVorfahrenlaufRegeln(Vorfahrenlauf)) then
        begin
          ShowMessage('Die ausgewaehlte Startperson wurde nicht gefunden.');
          Exit;
        end;
      finally
        Vorfahrenlauf.Free;
      end;
      DataModule2.BereiteVorfahrenausgabeVor;
      Screen.Cursor := crDefault;                           //006086EF
      //006086F4-0060874A: Abschlussmeldung mit Generationen-
      //und Personenzahl.
      meldungText := IntToStr(generationenAnzahl + 1) + ' Generation(en) / ' +
        IntToStr(personenAnzahl) + ' Person(en) gefunden.'; //0060874A (@LStrCatN 4)
      ShowMessage(meldungText);                                  //00608755
      //0060875A-00608769: gewaehlte Listenart (ComboBox1) und
      //Sanduhr fuer die Ausgabe.
      listenArt := Form19.cmbListenart.ItemIndex;              //00608769 ([edx+0C8])
      Screen.Cursor := crHourGlass;                         //0060877D
      gListenTitel := 'Vorfahren von';
      AusgabeOptionen.Basis := potenzBasis;
      AusgabeOptionen.Grenze := potenzGrenze;
      AusgabeOptionen.Listenart := listenArt;
      AusgabeOptionen.Alphabetisch := Form19.chkAlphabetisch.Checked;
      AusgabeOptionen.Ahnenschwund := Form19.chkAhnenschwund.Checked;
      AusgabeOptionen.Ehequellen := Form19.chkQuellen.Checked;
      AusgabeOptionen.Trauzeugen := Form19.chkHofname.Checked;
      AusgabeOptionen.Lebensquellen := Form19.chkLebensorte.Checked;
      AusgabeOptionen.Personenoptionen.Grossbuchstaben := Form19.chkGrossbuchstaben.Checked;
      AusgabeOptionen.Personenoptionen.Religion := Form19.chkDatensatzNr.Checked;
      AusgabeOptionen.Personenoptionen.Beruf := Form19.chkAndereSchreibweise.Checked;
      AusgabeOptionen.Personenoptionen.Hausname := Form19.chkTrauzeugen.Checked;
      AusgabeOptionen.Personenoptionen.ID := Form19.chkBeruf.Checked;
      AusgabeOptionen.Personenoptionen.Datensatznummer := Form19.chkBuergerorte.Checked;
      Ausgabe := TVorfahrenAusgabeViewModel.Create(DataModule2, AusgabeOptionen,
        gSortierteNamen, gSortierteKekZeilen, SetzeVorfahrenUntertitel);
      try
        Ausgabe.Erzeuge;
      finally
        Ausgabe.Free;
      end;
      //0060B693-0060B6B4: Sonderfall 'CheckBox7 und nicht
      //alphabetisch' merken und den Dialog mit mrCancel schliessen.
      sonderFall := False;                                  //0060B69A
      if Form19.chkAlphabetisch.Checked and (listenArt <> 1) then
        sonderFall := True;                                 //0060B6B6
      Form19.ModalResult := 2;                           //0060B6C7
    finally
      //0060B6D8-0060B6F2: echter finally-Koerper des inneren
      //Frames: Form19.Release; Screen.Cursor := crDefault.
      Form19.Release;                                      //0060B6DF
      Screen.Cursor := crDefault;                          //0060B6ED
    end;
    //0060B6FA-0060B923: Sonderfall - Trennzeilen 'Alphabetische
    //Liste:' in Table14 und alle Table27-Namen einsortieren.
    if sonderFall then                                      //0060B6FE
      DataModule2.HaengeAlphabetischeVorfahrenlisteAn('Alphabetische Liste:');
    //0060B923-0060BB19: alphabetische Gruppierung ueber den
    //'Valf'-Index: fuer jeden neuen Nachnamen eine Kopfzeile.
    DataModule2.OrdneVorfahrenausgabe(listenArt = 1, AHNHelpers.UmlautObercase,
      VorfahrenNeueNamensgruppe);
    //0060BB19-0060BEFE: interne Vorfahrenlisten-Vorschau vorbereiten.
    DataModule2.BereiteVorfahrenvorschauVor;
    DruckvorschauForm.BereiteVorfahrenlistenVorschauVor;            //0060BE4D-0060BE89
    Screen.Cursor := crDefault;                          //0060BECB
    zeilenVorschau := TStringList.Create;
    try
      if not DataModule2.LeseVorfahrenVorschau(zeilenVorschau,
        AHNAnzeigeVM.VorfahrenVorschauzeile) then
      begin
        Screen.Cursor := crDefault;
        ShowMessage('Die Vorfahrenliste enthaelt keine ausgebbaren Daten.');
        Exit;
      end;
      DruckvorschauForm.BereiteVorfahrenlistenVorschauVor;
      DruckvorschauForm.BereiteListenVorschauVor(gListenTitel, zeilenVorschau,
        gUntertitel, 1, False, 'Vorfahren',
        DetailsFrame.EheEntwurf.Dataset.FieldByName('Hort').AsString);
      ZeigeInterneBerichtOptionen(DruckvorschauForm, nil);
      DruckvorschauForm.Show;
    finally
      zeilenVorschau.Free;
    end;
    //0060BEFE-0060BFFF: aeusserer Frame raeumt nur verwaltete
    //Slots (@LStrClr/@LStrArrayClr) - gemaess KONVENTION als
    //leerer finally dokumentiert (Handler 0060BFF3 ->
    //@HandleFinally, Resume 0060BFF8 -> 0060BF0B).
  finally
    //0060BF0B-0060BFEF: aeusserer Frame raeumt nur verwaltete
    //Slots (@LStrClr x11) - gemaess KONVENTION als leerer
    //finally dokumentiert. Handler 0060BFF3 -> @HandleFinally,
    //Resume 0060BFF8 -> 0060BF0B.
    BeendeProgrammarbeit;
  end;
end;

procedure TForm1.DBLookupComboBox6KeyPress(Sender: TObject; var Key: Char);
begin
  if Key = ' ' then
    DataModule2.LeereListenEingabefeld(lefSterbeort);
end;


procedure TForm1.DBLookupComboBox7KeyPress(Sender: TObject; var Key: Char);
begin
  if Key = ' ' then
    DataModule2.LeereListenEingabefeld(lefBestattungsort);
end;


procedure TForm1.DBLookupComboBox4KeyPress(Sender: TObject; var Key: Char);
begin
  if Key = ' ' then
    DataModule2.LeereListenEingabefeld(lefGeburtsort);
end;


procedure TForm1.DBLookupComboBox5KeyPress(Sender: TObject; var Key: Char);
begin
  if Key = ' ' then
    DataModule2.LeereListenEingabefeld(lefTaufort);
end;


procedure TForm1.DBLookupComboBox10KeyPress(Sender: TObject; var Key: Char);
begin
  { The same handling as for the other field. }
  DBLookupComboBox6KeyPress(Sender, Key);
end;


procedure TForm1.DBLookupComboBox11KeyPress(Sender: TObject; var Key: Char);
begin
  { The same handling as for the other field. }
  DBLookupComboBox7KeyPress(Sender, Key);
end;


procedure TForm1.DBLookupComboBox8KeyPress(Sender: TObject; var Key: Char);
begin
  { The same handling as for the other field. }
  DBLookupComboBox4KeyPress(Sender, Key);
end;


procedure TForm1.DBLookupComboBox9KeyPress(Sender: TObject; var Key: Char);
begin
  { The same handling as for the other field. }
  DBLookupComboBox5KeyPress(Sender, Key);
end;


procedure TForm1.Einzelpersonen1Click(Sender: TObject);
begin
  PersonenlisteDruckbefehlAusfuehren(plaEinzelpersonen);
end;

procedure TForm1.DBLookupComboBox11Enter;
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.DBLookupComboBox1Enter;
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.DBLookupComboBox9Enter;
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.DBLookupComboBox10Enter;
begin
  { The method of the original has an empty body. }

end;

function TForm1.ZeigeBeziehungsPerson(ANummer: Integer;
  const AName, AVornamen: string): Integer;
begin
  Result := BearbeitenFrame.FuegeBeziehungszeileHinzu(ANummer, AName, AVornamen);
end;

procedure TForm1.NichtverknpfteBeziehungen1Click(Sender: TObject);
var
  personennummer, anzahl: Integer;
  Liste: TBeziehungsListeViewModel;
begin
  aus1.Click;
  personennummer := DataModule2.BereiteNichtverknuepfteBeziehungenVor;
  tabdisab;
  DataModule2.PositionierePersonenFuerBeziehungssuche;
  BearbeitenFrame.VerwerfeListenSprungdaten;
  BearbeitenFrame.grdListe.RowCount := 1;
  BearbeitenFrame.grdListe.Cells[1, 0] := 'nicht verkn' + #252 + 'pfte Beziehungen';

  Liste := TBeziehungsListeViewModel.Create(ZeigeBeziehungsPerson);
  try
    DataModule2.SucheNichtverknuepfteBeziehungen(personennummer, Liste.EmpfangePerson);
    anzahl := Liste.Anzahl;
  finally
    Liste.Free;
  end;

  DataModule2.StellePersonNachBeziehungssucheWieder(personennummer);
  tabenab;
  if anzahl = 0 then
    ShowMessage('Alle Beziehungen sind verkn' + #252 + 'pft.')
  else
    BearbeitenFrame.grdListe.Visible := True;
  pagWert1.ActivePage := tabBearbeiten;
  if FileExists(gDatenPfad + 'nvbez.HTM') then
    SysUtils.DeleteFile(gDatenPfad + 'nvbez.HTM');
  anzeigen;
end;

procedure TForm1.DoppelteEintrge1Click(Sender: TObject);
begin
  PersonenlisteDruckbefehlAusfuehren(plaMehrfachEintraege);
end;

procedure TForm1.DBLookupComboBox2Enter;
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.DBLookupComboBox3Enter;
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.DBLookupComboBox18KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the burial. }
  if Key = ' ' then
    DataModule2.LeereListenEingabefeld(lefBestattungsquelle);
end;


procedure TForm1.DBLookupComboBox19KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the marriage. }
  if Key = ' ' then
    DataModule2.LeereListenEingabefeld(lefHeiratsquelle);
end;


procedure TForm1.DBLookupComboBox13KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the baptism. }
  if Key = ' ' then
    DataModule2.LeereListenEingabefeld(lefTaufquelle);
end;


procedure TForm1.DBLookupComboBox14KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the death. }
  if Key = ' ' then
    DataModule2.LeereListenEingabefeld(lefSterbequelle);
end;


procedure TForm1.DBLookupComboBox22KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source. }
  if Key = ' ' then
    DataModule2.LeereListenEingabefeld(lefQuelle);
end;


procedure TForm1.bernehmen1Click(Sender: TObject);
begin
  //0060785C: Bilder eines Verzeichnisses (ueber OpenDialog) uebernehmen
  //und nach Bilder\ kopieren; BMP-Dateien zusaetzlich nach JPEG
  //konvertieren.
  dlgWert12.FilterIndex := 6;
  if not dlgWert12.Execute then
    Exit;
  TBildService.UebernehmeBilder(ExtractFilePath(dlgWert12.FileName),
    TBildService.BildOrdner(gDatenPfad));
  anzeigen;
end;

procedure TForm1.DBLookupComboBox20KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the marriage. }
  if Key = ' ' then
    DataModule2.LeereListenEingabefeld(lefStandesamtsquelle);
end;


procedure TForm1.DBLookupComboBox21KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the separation. }
  if Key = ' ' then
    DataModule2.LeereListenEingabefeld(lefScheidungsquelle);
end;


procedure TForm1.DBLookupComboBox12KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the marriage. }
  if Key = ' ' then
    DataModule2.LeereListenEingabefeld(lefGeburtsquelle);
end;


procedure TForm1.ComboBox3KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the place of the separation. }
  if Key = ' ' then
    DataModule2.LeereListenEingabefeld(lefScheidungsort);
end;

procedure TForm1.DBLookupComboBox1KeyPress(Sender: TObject; var Key: Char);
begin
  { The same handling as for the other field. }
  ComboBox1KeyPress(Sender, Key);
end;


procedure TForm1.ComboBox1KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the place of the marriage. }

  if Key = ' ' then

    DataModule2.LeereListenEingabefeld(lefHeiratsort);

end;

procedure TForm1.ComboBox2KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the place of the marriage. }
  if Key = ' ' then
    DataModule2.LeereListenEingabefeld(lefStandesamtsort);
end;

procedure TForm1.DBLookupComboBox16KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the name. }
  if Key = ' ' then
    DataModule2.LeereListenEingabefeld(lefNachname);
end;


procedure TForm1.DBLookupComboBox17KeyPress(Sender: TObject; var Key: Char);
begin
  { The same handling as for the other field. }
  DBLookupComboBox16KeyPress(Sender, Key);
end;


procedure TForm1.DBLookupComboBox2KeyPress(Sender: TObject; var Key: Char);
begin
  { The same handling as for the other field. }
  ComboBox2KeyPress(Sender, Key);
end;


procedure TForm1.DBLookupComboBox3KeyPress(Sender: TObject; var Key: Char);
begin
  { The same handling as for the other field. }
  ComboBox3KeyPress(Sender, Key);
end;


procedure TForm1.Verbindungeinfgen1Click(Sender: TObject);
var
  geschlecht: string[1];
begin
  { A new connection (a marriage) is created for the person. }
  if DetailsFrame.PersonenEntwurfAktiv then
    DetailsFrame.VerwerfePersonenEntwurf;
  FNachnamen.Open;
  gIntWert111 := 0;
  gIntWert110 := 1;
  gIntWert18 := FPersonen.FieldByName('Nummer').AsInteger;

  if Trim(FPersonen.FieldByName('Geschlecht').AsString) = '' then
  begin
    ShowMessage('Bitte erst Geschlecht eingeben.');
    BearbeitenFrame.dbeGeschlecht.SetFocus;
    gIntWert110 := 0;
    Exit;
  end;

  geschlecht := UpperCase(FPersonen.FieldByName('Geschlecht').AsString);

  Form4.Caption := 'Verbindung einf' + #252 + 'gen';
  Form4.ShowModal;

  { The partner is a new person. }
  if Form4.radNeu.Checked then
  begin
    pagWert1.ActivePage := tabDetails;
    if geschlecht = 'M' then
      DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbPartnerFrau)
    else
      DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbPartnerMann);
  end;

  { The partner is a person that is already known. }
  if Form4.radAuswahl.Checked then
  begin
    SetzeSuchTitel(staVerbindung, FPersonen.FieldByName('Name').AsString,
      FPersonen.FieldByName('Vornamen').AsString, '', '', False);
    tabWert7.Show;
    SucheFrame.FokussiereSuchtreffer;
    Form3.ShowModal;
  end;

  anzeigen;
end;

procedure TForm1.DBGrid2DblClick(Sender: TObject);
var
  personNummer: Integer;
  partnerNummer: Integer;
  markiert: Integer;
begin
  if FFamilienAuswahl.Art <> fvKeine then
  begin
    try
      VerknuepfeFamilienperson(FPersonen6.FieldByName('Nummer').AsInteger);
      FFamilienAuswahl.Art := fvKeine;
      pagWert1.ActivePage := tabBearbeiten;
      anzeigen;
    except
      on E: Exception do
        MessageDlg(E.Message, mtError, [mbOK], 0);
    end;
    Exit;
  end;
  { A person that is marked in the list is taken over into a connection
    or into the parents of the person. }
  if gModus = 'Verw' then
  begin
    gIntWert14 := FPersonen6.FieldByName('Nummer').AsInteger;
    Form13.Verwandtschaft1Click(Sender);
  end;

  { The connection is written - in both directions. }
  if gIntWert110 = 1 then
  begin
    personNummer := FPersonen.FieldByName('Nummer').AsInteger;
    partnerNummer := FPersonen6.FieldByName('Nummer').AsInteger;

    if not DataModule2.FuegeSuchtrefferAlsPartnerEin(personNummer, partnerNummer) then
    begin
      ShowMessage('Verkn' + #252 + 'pfung schon vorhanden.');
      Form4.Close;
      pagWert1.ActivePage := tabBearbeiten;
      anzeigen;
      Exit;
    end;
  end;

  { The marked person is a child of the person. }
  if gIntWert110 = 2 then
  begin
    personNummer := FPersonen.FieldByName('Nummer').AsInteger;
    partnerNummer := 0;
    BearbeitenFrame.VerbindungsSprungdaten.Nummer(
      BearbeitenFrame.grdVerbindungen.Row, partnerNummer);

    markiert := FPersonen6.FieldByName('Nummer').AsInteger;
    DataModule2.SetzeSuchtrefferAlsKind(personNummer, partnerNummer,
      gIntWert18, markiert, SuchtrefferKindEltern);
  end;

  { The person becomes the father or the mother of the marked person. }
  if gIntWert111 = 1 then
  begin
    DataModule2.BeginneSuchtrefferAlsEltern(SuchtrefferElternfeld);
  end;

  Form4.Close;
  pagWert1.ActivePage := tabBearbeiten;
  gIntWert111 := 0;
  gIntWert110 := 0;
  anzeigen;
end;

procedure TForm1.Kinderentfernen1Click(Sender: TObject);
var
  kindNummer: Integer;
begin
  { The child that is marked in the list is not a child of the person
    any more: its father and its mother are set to zero. }
  if not KinderZustand.Sprungdaten.Nummer(
    BearbeitenFrame.grdKinder.Row, kindNummer) then Exit;
  if kbAdoptiert in KinderZustand.Beziehungen.Beziehungen(
    BearbeitenFrame.grdKinder.Row) then Exit;
  if MessageDlg('als Kind entfernen ?' + #10 + #13 +
                BearbeitenFrame.grdKinder.Cells[2, BearbeitenFrame.grdKinder.Row],
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    DataModule2.EntferneBiologischeEltern(kindNummer);
  end;
  anzeigen;
end;

procedure TForm1.Kindereinfgen1Click(Sender: TObject);
var
  geschlecht: string;
  name, vorname, partnerName, partnerVorname: string;
  partnerNummer: Integer;
begin
  { A new child is created. The dialog of the program asks whether the
    child is the child of the person alone or of the person and of the
    person that is marked in the list. }
  if DetailsFrame.PersonenEntwurfAktiv then
    DetailsFrame.VerwerfePersonenEntwurf;
  gIntWert110 := 2;
  gIntWert18 := FPersonen.FieldByName('Nummer').AsInteger;
  geschlecht := Trim(FPersonen.FieldByName('Geschlecht').AsString);
  if geschlecht = '' then
  begin
    gIntWert110 := 0;
    ShowMessage('Bitte zuerst Geschlecht eingeben.');
    BearbeitenFrame.dbeGeschlecht.SetFocus;
    Exit;
  end;

  Form4.Caption := 'Kind einf' + #252 + 'gen';
  Form4.ShowModal;

  { The child is the child of the person and of the marked person. }
  if Form4.radNeu.Checked then
  begin
    pagWert1.ActivePage := tabDetails;
    DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbKind);
  end;

  { The marked person is the child of the person; the page of the
    connections is shown. }
  if Form4.radAuswahl.Checked then
  begin
    elem('aus');
    DataModule2.BereiteKindPartnerSucheVor;
    if BearbeitenFrame.VerbindungsSprungdaten.Nummer(
      BearbeitenFrame.grdVerbindungen.Row, partnerNummer) and
      DataModule2.LeseKindPartnerNamen(partnerNummer, partnerName, partnerVorname) then
    begin
      DataModule2.LeseAktuellenPersonennamen(name, vorname);
      SetzeSuchTitel(staKind, name, vorname, partnerName, partnerVorname, True);
    end
    else
    begin
      DataModule2.LeseAktuellenPersonennamen(name, vorname);
      SetzeSuchTitel(staKind, name, vorname, '', '', False);
    end;
    tabWert7.Show;
    Form3.edtNameOderNummer.Text := '';
    Form3.ShowModal;
  end;

  anzeigen;
end;

procedure TForm1.StringGrid3Click(Sender: TObject);
begin
  { 005E9118: historischer Einstieg beim Tab-Eintritt. }
  EheFrame.grdPartnerClick(Sender);
end;

procedure TForm1.VerbindungAuswaehlen(APartnerNummer: Integer);
var
  Quellen: TEheQuellen;
begin
  { The marriage that is marked in the list is shown in the fields of the
    page. }
  if APartnerNummer <= 0 then Exit;
  if EheFrame.dscEhe.Enabled then
    DataModule2.SpeichereEheFallsNoetig(EheFrame.dscEhe.DataSet);
  if DataModule2.PositioniereEheFuerPartner(
    EheFrame.dscEhe.DataSet, APartnerNummer, Quellen) then
  begin
    EheFrame.SetzeVerbindungBearbeitbar(True);
    EheFrame.cmbWert23.Text := Quellen.Kirche;
    EheFrame.cmbWert24.Text := Quellen.Standesamt;
    EheFrame.cmbWert25.Text := Quellen.Scheidung;
    EheFrame.AktualisiereWochentage;
  end
  else
  begin
    EheFrame.SetzeVerbindungBearbeitbar(False);
    EheFrame.AktualisiereWochentage;
  end;
end;

procedure TForm1.tabEhenuaExit(Sender: TObject);
begin
  if EheFrame.dscEhe.Enabled then
    DataModule2.SpeichereEheFallsNoetig(EheFrame.dscEhe.DataSet);
  gIntWert110 := 0;
end;

procedure TForm1.tabWert7MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  { The dialog for the selection of a person is opened. }

  Form3.edtNameOderNummer.Text := '';

  Form3.ShowModal;

end;

procedure TForm1.tabEhenuaEnter(Sender: TObject);
begin
  { The page shows the marriages of the person. }
  { W3: der Host meldet nur Rohdaten; die Originalregel steht im VM und
    das View setzt sein Label selbst. }
  MeldeEheTitel(FPersonen.FieldByName('Name').AsString,
    FPersonen.FieldByName('Vornamen').AsString);
  if (EheFrame.dscEhe.DataSet = FEhen) and
    FEhen.Active then
    EheFrame.dscEhe.DataSet.First;
  EheFrame.AktualisiereWochentage;
  EheFrame.cmbWert23.Text := '';
  EheFrame.cmbWert24.Text := '';
  EheFrame.cmbWert25.Text := '';
  StringGrid3Click(Sender);
  if EheFrame.dbeHtag.CanFocus then EheFrame.dbeHtag.SetFocus;
  FrameGrafikBeimAktivieren(EheFrame);
end;

procedure TForm1.RuhemodusAusfuehren;
begin
  if DataModule2 = nil then Exit;
  if FTabellenLeerlauf = nil then
    TabellenLeerlaufStarten(True);
  if DataModule2.TabellenLeerlaufGeschlossen then
  begin
    if FTabellenLeerlauf <> nil then
      FTabellenLeerlauf.AlsGeschlossenMarkieren;
    Application.Minimize;
    Exit;
  end;
  if not TabellenLeerlaufDarfSchliessen then
  begin
    ShowMessage('Ruhemodus ist zurzeit nicht m' + #246 + 'glich.');
    Exit;
  end;
  if Handle = 0 then Exit;
  if not LockWindowUpdate(Handle) then
  begin
    ShowMessage('Ruhemodus konnte nicht gestartet werden.');
    Exit;
  end;
  FLeerlaufGesperrt := True;
  if not DataModule2.SchliesseTabellenLeerlauf then
  begin
    LockWindowUpdate(0);
    FLeerlaufGesperrt := False;
    ShowMessage('Ruhemodus nicht m' + #246 + 'glich: Bitte zuerst Eingaben ' +
      'speichern und ge' + #246 + 'ffnete Dialoge schlie' + #223 + 'en.');
    Exit;
  end;
  if FTabellenLeerlauf <> nil then
    FTabellenLeerlauf.AlsGeschlossenMarkieren;
  Application.Minimize;
end;

procedure TForm1.Ruhemodus1Click(Sender: TObject);
begin
  RuhemodusAusfuehren;
end;

procedure TForm1.beenden1Click(Sender: TObject);
begin
  { The data protection is removed before the program is closed. }

  Datenschutzaus1.Click;

  pagWert1.ActivePage := tabBearbeiten;

  Form1.Close;

end;

procedure TForm1.tabAuswahlMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  { Bewusste Abweichung: statt Form3.ShowModal nur Felder leeren und Fokus
    setzen - dieselbe lokale Frame-Aktion wie TabSheet1Show. }
  AuswahlFrame.AuswahlAktivieren;
end;

procedure TForm1.Verbindunglschen1Click(Sender: TObject);
var
  partnerNummer: Integer;
begin
  { The person that is marked in the list is not a partner of the person
    any more: the marriages with him are removed. }
  if not BearbeitenFrame.VerbindungsSprungdaten.Nummer(
    BearbeitenFrame.grdVerbindungen.Row, partnerNummer) then Exit;
  if not IstGespeicherteVerbindung(partnerNummer) then Exit;
  if MessageDlg('als (Ehe-)Partner entfernen ?' + #10 + #13 +
                BearbeitenFrame.grdVerbindungen.Cells[2, BearbeitenFrame.grdVerbindungen.Row],
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    DataModule2.EntfernePartnerverbindung(partnerNummer);
  anzeigen;
end;

procedure TForm1.GeschwisterPersonOeffnen(Sender: TObject; ANummer: Integer);
begin
  { Kompatibilitaetspfad fuer den bisherigen senderbehafteten Hostaufruf. }
  GeschwisterAuswaehlen(ANummer);
end;

procedure TForm1.GeschwisterAuswaehlen(ANummer: Integer);
begin
  if DataModule2.FindePerson(ANummer, True) then
  begin
    pagWert1.ActivePage := tabBearbeiten;
    anzeigen;
  end;
end;

procedure TForm1.BruderEntwurfBeginnen;
begin
  if (FPersonen.FieldByName('Vater').AsInteger <= 0) and
     (FPersonen.FieldByName('Mutter').AsInteger <= 0) then
  begin
    MessageDlg('Fuer einen Geschwisterentwurf muss mindestens ein Elternteil bekannt sein.',
      mtInformation, [mbOK], 0);
    Exit;
  end;
  pagWert1.ActivePage := tabDetails;
  DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbBruder);
end;

procedure TForm1.SchwesterEntwurfBeginnen;
begin
  if (FPersonen.FieldByName('Vater').AsInteger <= 0) and
     (FPersonen.FieldByName('Mutter').AsInteger <= 0) then
  begin
    MessageDlg('Fuer einen Geschwisterentwurf muss mindestens ein Elternteil bekannt sein.',
      mtInformation, [mbOK], 0);
    Exit;
  end;
  pagWert1.ActivePage := tabDetails;
  DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbSchwester);
end;

procedure TForm1.VerwirfAktivenPersonenEntwurf;
begin
  if DetailsFrame.PersonenEntwurfAktiv then
    DetailsFrame.VerwerfePersonenEntwurf;
end;

procedure TForm1.StringGrid4DblClick(Sender: TObject);
begin
  { Address/DFM-compatible wrapper (005E7654). The live binding lives in
    Forms\Geschwister.dfm with the frame's own handler. }
  GeschwisterFrame.GeschwisterDoppelklick(Sender);
end;

procedure TForm1.DBGrid1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  { Adresskompatibler Legacy-Wrapper (005E7728). }
  AuswahlBuchstabe(Self, Key);
  if Key = 13 then
    AuswahlPersonOeffnen(Self, FPersonen6.FieldByName('Nummer').AsInteger);
  if Key = 27 then
    AuswahlZurueck(Self);
end;

procedure TForm1.tabGeschwisterEnter(Sender: TObject);
var
  person, vater, mutter: Integer;
begin
  { Die Geschwister der Person werden gesucht. }
  MeldeGeschwisterLeeren;
  if FPersonen.RecordCount <= 1 then
  begin
    FrameGrafikBeimAktivieren(GeschwisterFrame);
    Exit;
  end;

  { Schritt 6: der Host meldet nur die Rohdaten. Der Doppelklick-Weg
    (OnPersonOeffnen) ist in der FormCreate verdrahtet, die Originalregel
    steht im ViewModel, den Satz setzt der View selbst. }
  MeldeGeschwisterTitel(FPersonen.FieldByName('Name').AsString,
    FPersonen.FieldByName('Vornamen').AsString,
    FPersonen.FieldByName('Gebtag').AsString, FPersonen.FieldByName('Gebmonat').AsString,
    FPersonen.FieldByName('Gebjahr').AsString, FPersonen.FieldByName('Tauftag').AsString,
    FPersonen.FieldByName('Taufmonat').AsString, FPersonen.FieldByName('Taufjahr').AsString,
    tabGeschwister.Width);

  person := FPersonen.FieldByName('Nummer').AsInteger;
  vater := FPersonen.FieldByName('Vater').AsInteger;
  mutter := FPersonen.FieldByName('Mutter').AsInteger;

  DataModule2.LeseGeschwister(person, vater, mutter, MeldeGeschwisterZeile);

  tabenab;
  BearbeitenFrame.lblWert19.Visible := False;

  DataModule2.StellePersonNachGeschwistersucheWieder(person);
  anzeigen;
  FrameGrafikBeimAktivieren(GeschwisterFrame);
end;

procedure TForm1.datcheck(p1, p2, p3: string);
var
  m: string;
begin
  { The three parts of the date are checked. If the date is not a valid
    one, the user is asked whether the date is correct. The pure check
    (005D859C) lives in AHNHelpers; this wrapper only owns the dialog. }
  m := AHNHelpers.DatumPruefMeldung(p1, p2, p3);
  if m <> '' then
    ShowMessage(m);
end;

procedure TForm1.kinderanz;
var
  anzahl, i, Person: Integer;
  ehen: TPersonenPartnerNummern;
  Kinder, WeitereKinder, Adoptivkinder: TPersonenKinder;
  geschlecht: string;
  FilterAngewendet, HatAdoptiv, HatZusatz: Boolean;
  Zeilen: TKindAnzeigezeilen;
begin
  { The children of the person are shown in StringGrid2, their number in
    Label7. The number of the marriage of the parents is shown as a Roman
    numeral in the last column. }
  KinderZustand.Leeren;
  BearbeitenFrame.LeereKinderanzeige;
  DataModule2.LeseBiologischeKinder(gJahresFilter, Kinder, ehen, geschlecht,
    anzahl, FilterAngewendet);
  if FilterAngewendet then
    BearbeitenFrame.SetzeKinderJahresfilterFarbe;
  if anzahl = 0 then
    BearbeitenFrame.SetzeKinderanzahlText('Keine Kinder')
  else if anzahl = 1 then
    BearbeitenFrame.SetzeKinderanzahlText('1 Kind')
  else
    BearbeitenFrame.SetzeKinderanzahlText(IntToStr(anzahl) + ' Kinder');
  DataModule2.LeseWeitereKinder(WeitereKinder, Person);
  DataModule2.LeseAdoptivkinder(Adoptivkinder);
  Zeilen := TAnzeigeViewModel.GesammelteKinderzeilen(Kinder, WeitereKinder,
    Adoptivkinder, ehen, Person, geschlecht, HatAdoptiv, HatZusatz);
  for i := 0 to High(Zeilen) do
  begin
    KinderZustand.Setze(i, Zeilen[i].Rasterzeile.Nummer, Zeilen[i].Beziehungen);
    BearbeitenFrame.ZeigeKinderzeile(i, Zeilen[i].Rasterzeile);
  end;
  KinderZustand.Beziehungen.ZusatzKinder := HatZusatz;
  BearbeitenFrame.FinalisiereKinderanzeige(HatAdoptiv, HatZusatz);
end;

procedure TForm1.eltanz;
var
  Eltern: TPersonenElternDaten;
begin
  DataModule2.LesePersonenEltern(Eltern);
  FElternModel.SetzeDaten(Eltern);
  BearbeitenFrame.ZeigeEltern(TAnzeigeViewModel.PersonenElternAnzeige(Eltern));
end;

procedure TForm1.StringGrid1DblClick(Sender: TObject);
begin
  BearbeitenFrame.OeffneVerbindungsSprung(
    BearbeitenFrame.grdVerbindungen.Row);
end;

procedure TForm1.StringGrid2DblClick(Sender: TObject);
begin
  BearbeitenFrame.OeffneKinderSprung(BearbeitenFrame.grdKinder.Row);
end;

procedure TForm1.Edit1DblClick(Sender: TObject);
begin
  BearbeitenFrame.OeffneElternSprung(0);
end;

procedure TForm1.Edit2DblClick(Sender: TObject);
begin
  BearbeitenFrame.OeffneElternSprung(1);
end;

procedure TForm1.DatensatzNr1Click(Sender: TObject);
var
  s: string;
begin
  { The record with the given number is looked for. }
  pagWert1.ActivePage := tabBearbeiten;
  if InputQuery('Datensatz suchen', 'Datensatz-Nr.: ', s) then
  begin
    try
      DataModule2.Sortiere(FPersonen, soStandard);
      DataModule2.Suche(FPersonen, [StrToInt(s)]);
      anzeigen;
    except
      ShowMessage('Bitte Zahlenwert eingeben.');
      DatensatzNr1.Click;
    end;
  end;
end;

function TForm1.ZeigePlausibilitaetszeile(ANummer: Integer;
  const AText: string): Integer;
begin
  Result := BearbeitenFrame.FuegePlausibilitaetszeileHinzu(ANummer, AText);
end;

procedure TForm1.ZeigePlausibilitaetsfortschritt(ABearbeitet, AGesamt: Integer);
begin
  BearbeitenFrame.lblWert18.Caption :=
    IntToStr(Round(ABearbeitet / AGesamt * 100)) + ' %';
  BearbeitenFrame.lblWert18.Refresh;
end;

procedure TForm1.Prfen1Click(Sender: TObject);
var
  nr, total, errCnt: Integer;
begin
  { (005D9778) Datenpruefung: durchlaeuft alle Personen in Table1 und
    schreibt plausibilisierte Auffaelligkeiten in StringGrid5. Der
    aeussere Frame hat 128 verwaltete Slots, Handler 005DC411; der
    innere Fortschritts-Frame 005D99AD/005DC313; der Schleifen-Frame
    005D9A3C ist eine except-Klausel (005DC239). }
  BeginneProgrammarbeit;
  try
    //005D979B-005D97A5: Modus 'DatP' merken, Table12 (0C8) oeffnen.
    gModus := 'DatP';                        //005D97A5 (@LStrAsg)
    FNachnamen.Open;                       //005D97B7
    //005D97BC-005D97DC: Registerkarte 2 und 'aus1'-Menu aktivieren.
    pagWert1.ActivePage := tabBearbeiten;           //005D97CE
    aus1.Click;                                     //005D97DE
    //005D97E1-005D97F3: Nummer der Startperson merken und speichern.
    nr := FPersonen.FieldByName('Nummer').AsInteger;       //005D97F3 ([ebp-8])
    speich1;                                        //005D97F9
    //005D97FE-005D9833: Abbrechen wenn keine Daten vorhanden sind.
    if (nr <= 0) or (FPersonen.RecordCount <= 0) then //005D9812/005D9827
    begin
      ShowMessage('Keine Daten verf' + #252 + 'gbar.'); //005D982E
      Exit;                                         //->005DC392
    end;
    //005D9838-005D9855: Refresh wenn das Eof-Flag (Byte 0A1) gesetzt ist.
    if FPersonen.Eof then
      Form1.Refresh;                                //005D9850
    //005D9857-005D98ED: Tabs deaktivieren und alle gebrauchten
    //Tabellen mit ihren Indizes oeffnen.
    errCnt := 0;                                    //005D985D ([ebp-14])
    tabdisab;                                       //005D985D
    DataModule2.BereitePlausibilitaetslaufVor;
    lab18ein;                                       //005D98F7
    //005D98FC-005D9941: Fortschrittsanzeige zuruecksetzen.
    BearbeitenFrame.lblWert18.Caption := '0 %';                       //005D990C ([Form1+400])
    BearbeitenFrame.lblWert18.Refresh;                                //005D991C
    BearbeitenFrame.lblWert19.Caption := 'Datenpr' + #252 + 'fung            '; //005D9931 ([+404])
    BearbeitenFrame.lblWert19.Refresh;                                //005D9941
    total := FPersonen.RecordCount;        //005D9958 ([ebp-0C], vtbl+14C)
    ZeigePlausibilitaetsfortschritt(0, total);
    try
      //005D99AD-005D9A30: Sanduhr und Kopfzeile 'Plausibilitaet'.
      Screen.Cursor := crHourGlass;                 //005D99C6 (dx=0FFF5)
      BearbeitenFrame.VerwerfeListenSprungdaten;
      BearbeitenFrame.grdListe.RowCount := 1;                    //005D99D9
      BearbeitenFrame.grdListe.Cells[0, 0] := 'Plausibilit' + #228 + 't'; //005D99F5
      BearbeitenFrame.grdListe.Cells[1, 0] := ' ';                //005D9A11
      BearbeitenFrame.grdListe.Cells[1, 1] := ' ';                //005D9A30
      DataModule2.PruefeAllePersonen(total, errCnt,
        ZeigePlausibilitaetsfortschritt, ZeigePlausibilitaetszeile,
        StandardPlausibilitaetsRegeln);
      //005DC2D3-005DC2F2: Fortschritts-Labels ausblenden.
      BearbeitenFrame.lblWert18.Visible := False;                                         //005DC2E0
      BearbeitenFrame.lblWert19.Visible := False;                                         //005DC2F2
    finally
      //005DC304-005DC312: Cursor zuruecksetzen (echter finally-Koerper).
      Screen.Cursor := crDefault;                   //005DC30D
    end;
    //005DC31A-005DC390: Abschlussmeldung, Grid sichtbar wenn Fehler
    //vorhanden, Tabs freigeben, Startperson wieder herstellen und
    //anzeigen. Die Meldung erscheint auch bei 0 Fehlern.
    ShowMessage(IntToStr(errCnt) + ' Fehler gefunden.');                //005DC33E (@LStrCat)
    if errCnt > 0 then
      BearbeitenFrame.grdListe.Visible := True;                                      //005DC356
    tabenab;                                                            //005DC35E
    DataModule2.Suche(FPersonen, [nr]);                                   //005DC385
    anzeigen;                                                           //005DC38D
  finally
    //005DC39F-005DC410: aeusserer Frame raeumt nur verwaltete Slots
    //(@LStrArrayClr([ebp-400],63)/([ebp-270],60)/([ebp-0E8],3)/
    //([ebp-0DC],12)/([ebp-8C],1C), @LStrClr([ebp-270])/([ebp-274])/
    //([ebp-0EC])) - gemaess KONVENTION als leerer finally dokumentiert.
    //Handler 005DC411 -> @HandleFinally, Resume 005DC416 -> 005DC39F,
    //Epilog 005DC418-005DC41E.
    BeendeProgrammarbeit;
  end;
end;

procedure TForm1.DBNavigator1Click(Sender: TObject);
begin
  { A new person can only be entered when a person is selected. }
  if FPersonen.FieldByName('Nummer').AsInteger > 0 then
    neu1.Enabled := True;
  anzeigen;
end;

procedure TForm1.neu1Click(Sender: TObject);
var
  spalte, zeile: Integer;
  leereEheZeilen: TEheZeilen;
begin
  { A new person is created: the tables are put in the right order, the
    old data is saved, the fields are cleared and a new record is
    appended. }
  gModus := 'dsneu';
  DataModule2.Sortiere(FPersonen, soStandard);
  DataModule2.Sortiere(FEhen, soNummer);
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  speich1;

  BearbeitenFrame.cmbWert4.Text := '';
  DetailsFrame.cmbWert11.Text := '';
  DetailsFrame.cmbWert12.Text := '';
  DetailsFrame.cmbWert13.Text := '';
  DetailsFrame.cmbWert14.Text := '';
  DetailsFrame.cmbWert15.Text := '';

  FPersonen.Append;
  FPersonen.FieldByName('Lebt').AsString := 'n';
  FPersonen.FieldByName('Quelleg').AsString := '';
  FPersonen.FieldByName('Quellet').AsString := '';
  FPersonen.FieldByName('Quelles').AsString := '';
  FPersonen.FieldByName('Quelleb').AsString := '';
  FPersonen.FieldByName('Quelle').AsString := '';
  BearbeitenFrame.dbcLebt.Checked := False;
  BearbeitenFrame.edtName.Text := '';
  BearbeitenFrame.edtVorname.Text := '';
  BearbeitenFrame.LeereWochentage;
  BearbeitenFrame.lblWert6.Caption := '';
  BearbeitenFrame.lblWert7.Caption := '';
  BearbeitenFrame.imgPersonenbild.Picture := nil;

  BearbeitenFrame.VerbindungsSprungdaten.Leeren;
  KinderZustand.Leeren;
  BearbeitenFrame.ElternSprungdaten.Leeren;
  SetLength(leereEheZeilen, 0);
  MeldeEheZeilen(leereEheZeilen);
  MeldeGeschwisterLeeren;
  for spalte := 0 to BearbeitenFrame.grdVerbindungen.ColCount - 1 do
    for zeile := 0 to BearbeitenFrame.grdVerbindungen.RowCount - 1 do
      BearbeitenFrame.grdVerbindungen.Cells[spalte, zeile] := '';
  BearbeitenFrame.grdVerbindungen.RowCount := 1;

  for spalte := 0 to BearbeitenFrame.grdKinder.ColCount - 1 do
    for zeile := 0 to BearbeitenFrame.grdKinder.RowCount - 1 do
      BearbeitenFrame.grdKinder.Cells[spalte, zeile] := '';
  BearbeitenFrame.grdKinder.RowCount := 1;

  BearbeitenFrame.lblWert20.Caption := '';
  BearbeitenFrame.cmbWert4.SetFocus;
end;

procedure TForm1.speich1;
var
  Indexfehler: Integer;
begin
  if not DataModule2.SpeicherePersonensatz(Indexfehler) then
    ShowMessage('Datensatz kann nicht gespeichert werden (Indexfehler: ' +
      IntToStr(Indexfehler) + ').');
end;

procedure TForm1.InitialisiereDatenpfadUndBdeSitzung;
begin
  { B3.3: the directory of the data is remembered in the global string
    gDatenPfad; it is the base for the help file, for the alias of the
    BDE and for the configuration file. It comes from the once resolved
    path of AHNStart and no longer from the process working directory.

    The original takes the directory of the program file. }
  gDatenPfad := DatenVerzeichnis;

  { Ensure the main form can be created in tests and in production even if
    an earlier BDE session startup raised an exception. The BDE net file
    is placed in the resolved data directory, independently of the CWD. }
  TDataModule2.SetzeBdeSitzungsverzeichnis(gDatenPfad);
end;

procedure TForm1.InitialisiereTitelUndHilfe;
var
  OsVersion: TOsVersionInfo;
begin
  mnuProgrammInfo.Caption := Format(ProgrammUeberMenue,
    [MaskiereTastenkurzzeichen(ProgrammName)]);
  { The title and the help file depend on the Windows version: from Windows
    2000 on the program uses the compiled help file, before that the old
    help file. On a system that does not know GetVersionEx at all the
    except branch sets a blank help file. }
  try
    OsVersion.dwOSVersionInfoSize := SizeOf(OsVersion);
    GetVersionEx(OsVersion);
    if OsVersion.dwMajorVersion >= 6 then
    begin
      Application.Title := ProgrammName;
      Application.HelpFile := gDatenPfad + 'AHNWIN50.chm';
    end
    else
    begin
      Application.Title := ProgrammName;
      Application.HelpFile := gDatenPfad + 'AHNWIN51.HLP';
    end;
  except
    Application.Title := ProgrammName;
    Application.HelpFile := gDatenPfad + ' ';
  end;
end;

procedure TForm1.InitialisiereBildschirmUndBilderordner;
begin
  { The screen dimensions at the moment of the start are remembered, they
    are the reference for the scaling of the other forms. }
  gIntWert152 := Screen.Height;
  gIntWert153 := Screen.Width;
  gIntWert151 := Height;

  { The directory for the pictures of the family chart.

    The listing calls a function of the VCL that reports whether the
    directory exists - FileExists would return false for a directory, so
    DirectoryExists is the equivalent that matches the behaviour of the
    original. BEWUSSTE ABWEICHUNG (Restplan.md): relativ zu gDatenPfad
    statt zum EXE-/aktuellen Verzeichnis. }
  BilderverzeichnisVorbereiten(gDatenPfad);

  BearbeitenFrame.updWert1.Visible := False;
end;

procedure TForm1.InitialisiereBdeAliasUndDatenmodul;
begin
  gModus := 'crea';
  TDataModule2.InitialisiereBdeAlias(gDatenPfad);
  { DataModule2 is created by the DPR before this form is constructed so
    the form resource's DataSource references can be streamed. Retain this
    guard for tests that construct TForm1 directly. }
  if DataModule2 = nil then
    Application.CreateForm(TDataModule2, DataModule2);

  DataModule2.SetzeTabellenDatenbank(' ');
end;

procedure TForm1.PruefeDrucker;
begin
  { The program needs a printer; the list of the installed printers is
    shown in the memo while it is checked. }
  BearbeitenFrame.memKommentar.Clear;
  BearbeitenFrame.memKommentar.Lines := Printer.Printers;
  if Trim(BearbeitenFrame.memKommentar.Lines[0]) = '' then
  begin
    ShowMessage('Bitte zuerst einen Drucker installieren.');
    Halt(0);
  end;
  BearbeitenFrame.memKommentar.Clear;
end;

procedure TForm1.InitialisiereGridsUndEditfelder;
var
  Faktor: Double;
  Zeilenhoehe: Integer;
begin
  { The form is scaled to the screen; the frame-owned grids keep their
    original row height and column scaling. }
  Scaled := True;
  Faktor := 1.0;
  Zeilenhoehe := BearbeitenFrame.dbeVornamen.Height - 2;
  BearbeitenFrame.InitialisiereRasterdarstellung(Zeilenhoehe, Faktor);
  EheFrame.InitialisierePartnerRaster(Zeilenhoehe, Faktor);

  { Schritt 6: Geometrie des Geschwister-Frames wird ueber die Kette
    gemeldet; die Sicht skaliert und setzt die Zeilenhoehe selbst. }
  MeldeGeschwisterZeilenhoehe(BearbeitenFrame.dbeVornamen.Height - 2);
  MeldeGeschwisterSkalieren(Faktor);

  { The password of the Paradox tables. It stays at the original position
    between the grids and the edit fields. }
  TDataModule2.InitialisiereTabellenpasswort;
end;

procedure TForm1.LadeVersionsdaten;
begin
  { The dates of the program file and of the database are shown in the
    about box.

    B3.3: the EXE is looked up beside the program file, the database in
    the explicitly resolved data directory. Both use an absolute base
    instead of the CWD.

    The original opens both files without checking the result. When a file
    is missing, FileOpen returns -1 and FileGetDate(-1) returns -1, so
    FileDateToDateTime raises EConvertError ("Ungueltiges Argument zum
    Codieren des Datums"). The reconstruction checks the handle, uses the
    date when the file is there and falls back to 0 (the epoch) when it is
    not, so that the program starts without a database as well. The file
    handles are closed in every case - the original closes them too. }
  gObjWert12 := DateidatumOderNull(ParamStr(0));
  gObjWert1 := DateidatumOderNull(gDatenPfad + 'AWD.DB');
end;

procedure TForm1.OeffneTabellen;
begin
  Application.ShowHint := True;

  { The tables of the database are opened. Table1 and Table5 are opened
    exclusively for a moment, so that the maximum number of the persons
    can be read. }
  DataModule2.BereitePersonentabelleVor;
  try
    DataModule2.OeffnePersonentabelle;
  except
    on E: Exception do
    begin
      { The database was not found. The original program lets the error of
        the BDE come; the reconstruction names the directory that was
        searched, because the program can be started from anywhere.

        The program is stopped here on purpose. The OnCreate handler of a
        form runs in AfterConstruction, that is *after* the constructor,
        so an exception would not reach the caller of Create: the VCL
        would show its own error window and the program would continue
        with a half created form - which ends in an access violation
        later on. }
      MessageBox(0,
        PChar('Die Tabelle AWD.DB wurde nicht gefunden.' + #13#10 +
              'Gesucht im Verzeichnis: ' + gDatenPfad + #13#10 + #13#10 +
              'Die Programmdatei muss im Verzeichnis der Daten liegen.' +
              #13#10 + 'Alternativ kann das Verzeichnis angegeben werden:' +
              #13#10 + '  ' + ExtractFileName(ParamStr(0)) +
              ' <Verzeichnis>' + #13#10 + #13#10 +
              E.Message),
        PChar(ProgrammName), MB_OK or MB_ICONERROR);
      Halt(1);
    end;
  end;
  PumpeSplash;
  DataModule2.InitialisierePersonentabelle(gIntWert16);
  DataModule2.OeffneWeitereStarttabellen;
  PumpeSplash;
end;

procedure TForm1.FuelleAuswahllisten;
var
  T: DWORD;

  procedure Verdrahte(ACombo: TComboBox);
  begin
    ACombo.OnDropDown := ComboVorschlagDropDown;
    ACombo.OnEnter := ComboVorschlagDropDown;
    ACombo.OnClick := ComboVorschlagDropDown;
    ACombo.Items.Clear;
  end;

begin
  T := GetTickCount;
  if FComboFuelleTimer <> nil then
    FComboFuelleTimer.Enabled := False;
  SchliesseAlleComboJobs;
  FreeAndNil(FPendingNamen);
  FreeAndNil(FPendingQuellen);

  DataModule2.OeffneStartNamensliste;
  DataModule2.OeffneStartOrteUndQuellen;
  DataModule2.OeffneStartHofnamen;

  { Die Comboboxen bleiben leer und werden erst beim Aufklappen mit
    hoechstens 20 Vorschlaegen zum eingegebenen Suchtext gefuellt. }
  Verdrahte(BearbeitenFrame.cmbWert4);
  Verdrahte(DetailsFrame.cmbWert10);
  Verdrahte(DetailsFrame.cmbWert11);
  Verdrahte(DetailsFrame.cmbWert12);
  Verdrahte(DetailsFrame.cmbWert13);
  Verdrahte(DetailsFrame.cmbWert14);
  Verdrahte(DetailsFrame.cmbWert15);
  Verdrahte(EheFrame.cmbWert23);
  Verdrahte(EheFrame.cmbWert24);
  Verdrahte(EheFrame.cmbWert25);

  { The sources of the current person are shown in the combo boxes. }
  DetailsFrame.cmbWert12.Text := FPersonen.FieldByName('Quellet').AsString;
  DetailsFrame.cmbWert13.Text := FPersonen.FieldByName('Quelles').AsString;
  DetailsFrame.cmbWert14.Text := FPersonen.FieldByName('Quelleb').AsString;
  DetailsFrame.cmbWert15.Text := FPersonen.FieldByName('Quelle').AsString;
  AHNProfilMark('  ComboVorschlaege verdrahtet', T);
end;

procedure TForm1.FinalisiereOberflaeche;
begin
  { The fifth grid is only used while the calendar is shown. }
  BearbeitenFrame.grdListe.Visible := False;

  { One entry of the menu is removed. }
  mnuDatei.Items[3].Items[5].Visible := False;

  { The splash screen is not closed here any more. The main form only
    grants the release to close; the splash closes itself after its
    animation has finished (or immediately when the release arrives after
    the animation has already ended). The check keeps the program from
    running into an access violation when the main form is created on its
    own. }
  if Form8 <> nil then
    Form8.FreigabeZumSchliessen;
end;

procedure TForm1.LadeEinstellungen;
begin
  gStrWert15 := LadeFenstertitel(gDatenPfad, Caption);
  Caption := gStrWert15;
  Application.Title := gStrWert15;
  FStartFenstertitel := Caption;
end;

procedure TForm1.SetzeBearbeitungsmodus;
begin
  DataModule2.BeginneBearbeitungsmodus;
end;

destructor TForm1.Destroy;
var
  I: Integer;
begin
  TabellenLeerlaufBeenden;
  if FComboFuelleTimer <> nil then
  begin
    FComboFuelleTimer.Enabled := False;
    FComboFuelleTimer.OnTimer := nil;
    FreeAndNil(FComboFuelleTimer);
  end;
  SchliesseAlleComboJobs;
  FreeAndNil(FPendingNamen);
  FreeAndNil(FPendingQuellen);
  if Assigned(FRegisterFensterProc) and (pagWert1 <> nil) then
    pagWert1.WindowProc := FRegisterFensterProc;
  if FVertikaleMetriken <> nil then
  begin
    for I := 0 to FVertikaleMetriken.Count - 1 do
      TVertikaleSteuerungsMetrik(FVertikaleMetriken[I]).Free;
    FreeAndNil(FVertikaleMetriken);
  end;
  { Die eigenen Komponenten zuerst freigeben: alle Frames bestellen ihre
    ViewModels von den Aktionslisten ab, und die ViewModels bestellen sich
    hier von den Host-Listen ab. Erst danach duerfen die Listen verschwinden. }
  inherited Destroy;
  FFamilienAuswahl.Free;
  FKinderZustand.Free;
  FElternModel.Free;
  FDatumsAnzeige.Free;
  FPersonenNummern.Free;
  FOrtEingabe.Free;
  FOrtEingabe := nil;
  FGeschwisterTitel.Free;
  FGeschwisterTitel := nil;
  FGeschwisterLeeren.Free;
  FGeschwisterLeeren := nil;
  FGeschwisterZeilen.Free;
  FGeschwisterZeilen := nil;
  FGeschwisterSkalieren.Free;
  FGeschwisterSkalieren := nil;
  FGeschwisterZeilenhoehe.Free;
  FGeschwisterZeilenhoehe := nil;
  FGeschwisterSpaltenbreiten.Free;
  FGeschwisterSpaltenbreiten := nil;
  FGalerieKontext.Free;
  FGalerieKontext := nil;
  FGalerieVerlassen.Free;
  FGalerieVerlassen := nil;
  FEheTitel.Free;
  FEheTitel := nil;
  FEheZeilen.Free;
  FEheZeilen := nil;
end;

procedure TForm1.BindeDaten(AAusgabeZeilen, AAdoptionen, ABerufe, AEhen,
  AEhen2, AEhen3, AEhen4, AFokoAbkuerzungen, AFokoMitglieder,
  AGedcomHeader, AGedcomQuellen, AGedcomQuellenTitel, AGedcomRepos,
  AHofnamen, ANachnamen, ANummernReserve, AOrtAbkuerzungen, AOrte, APaare,
  APersonen, APersonen2, APersonen3, APersonen4, APersonen5, APersonen6,
  APersonen7: TDataSet);
begin
  FAusgabeZeilen := AAusgabeZeilen;
  FAdoptionen := AAdoptionen;
  FBerufe := ABerufe;
  FEhen := AEhen;
  FEhen2 := AEhen2;
  FEhen3 := AEhen3;
  FEhen4 := AEhen4;
  FFokoAbkuerzungen := AFokoAbkuerzungen;
  FFokoMitglieder := AFokoMitglieder;
  FGedcomHeader := AGedcomHeader;
  FGedcomQuellen := AGedcomQuellen;
  FGedcomQuellenTitel := AGedcomQuellenTitel;
  FGedcomRepos := AGedcomRepos;
  FHofnamen := AHofnamen;
  FNachnamen := ANachnamen;
  FNummernReserve := ANummernReserve;
  FOrtAbkuerzungen := AOrtAbkuerzungen;
  FOrte := AOrte;
  FPaare := APaare;
  FPersonen := APersonen;
  FPersonen2 := APersonen2;
  FPersonen3 := APersonen3;
  FPersonen4 := APersonen4;
  FPersonen5 := APersonen5;
  FPersonen6 := APersonen6;
  FPersonen7 := APersonen7;
end;

procedure TForm1.SicherstellenDaten;
begin
  if FPersonen = nil then
    BindeDaten(DataModule2.AusgabeZeilenDataSet, DataModule2.AdoptionenDataSet,
      DataModule2.BerufeDataSet, DataModule2.EhenDataSet,
      DataModule2.Ehen2DataSet, DataModule2.Ehen3DataSet,
      DataModule2.Ehen4DataSet, DataModule2.FokoAbkuerzungenDataSet,
      DataModule2.FokoMitgliederDataSet, DataModule2.GedcomHeaderDataSet,
      DataModule2.GedcomQuellenDataSet, DataModule2.GedcomQuellenTitelDataSet,
      DataModule2.GedcomReposDataSet, DataModule2.HofnamenDataSet,
      DataModule2.NachnamenDataSet, DataModule2.NummernReserveDataSet,
      DataModule2.OrtAbkuerzungenDataSet, DataModule2.OrteDataSet,
      DataModule2.PaareDataSet, DataModule2.PersonenDataSet,
      DataModule2.Personen2DataSet, DataModule2.Personen3DataSet,
      DataModule2.Personen4DataSet, DataModule2.Personen5DataSet,
      DataModule2.Personen6DataSet, DataModule2.Personen7DataSet);
end;

procedure TForm1.FormCreate(Sender: TObject);
var
  ProfT: DWORD;
begin
  { Save the unscaled form template before initialization changes controls. }
  FDetailsBasisBreite := 792;
  FVertikaleMetriken := TList.Create;
  MerkeVertikaleMetrik(Self, ClientHeight, ClientWidth);
  ErfasseVertikaleMetriken(Self);
  ProfT := GetTickCount;
  AHNProfilLog('FormCreate start');
  FElternModel := TElternModel.Create;
  FKinderZustand := TKinderBeziehungszustand.Create;
  FFamilienAuswahl := TFamilienAuswahlModel.Create;
  { B4.1: the original OnCreate is kept as a list of named steps. The call
    order is identical to the accepted E3 version - no initialization,
    printer check, exception or table-open was moved relative to another.
    Comments: BDE/Datenanbindung, UI and Einstellungen mark the role. }
  FRegisterFensterProc := pagWert1.WindowProc;
  pagWert1.WindowProc := RegisterFensterNachricht;
  InitialisiereDatenpfadUndBdeSitzung;   { BDE/Datenanbindung }
  AHNProfilMark('InitialisiereDatenpfadUndBdeSitzung', ProfT);
  Caption := ProgrammName;
  InitialisiereTitelUndHilfe;            { UI }
  AHNProfilMark('InitialisiereTitelUndHilfe', ProfT);
  InitialisiereBildschirmUndBilderordner;{ UI }
  AHNProfilMark('InitialisiereBildschirmUndBilderordner', ProfT);
  InitialisiereBdeAliasUndDatenmodul;    { BDE/Datenanbindung }
  SicherstellenDaten;
  AHNProfilMark('InitialisiereBdeAliasUndDatenmodul', ProfT);
  PumpeSplash;
  FDatumsAnzeige := TDatumsAnzeigeViewModel.Create(
    DataModule2.LesePersonenDatum, EheFrame.LeseEheDatum,
    DataModule2.SpeicherePersonenalter);
  FPersonenNummern := TPersonenNummernViewModel.Create(
    DataModule2.AktualisiereDetailsPersonennummer,
    DataModule2.AktualisiereEintragPersonennummer);
  FOrtEingabe := TOrtEingabe.Create(FPersonen,
    FPersonen.FieldByName('Nummer'), FEhen.FieldByName('Epnum'),
    DataModule2.OrtsvorschlagSnapshot);
  AHNProfilMark('ViewModel+OrtEingabe', ProfT);
  VerdrahtePersonenFrames;              { UI, lokale Personen-DataSources }
  AHNProfilMark('VerdrahtePersonenFrames', ProfT);
  FGeschwisterTitel := TGeschwisterTitelListe.Create; { W3-Zielarchitektur Schritt 6 }
  FGeschwisterLeeren := TGeschwisterLeerenListe.Create;{ W3-Zielarchitektur Schritt 6 }
  FGeschwisterZeilen := TGeschwisterZeilenListe.Create;{ W3-Zielarchitektur Schritt 6 }
  FGeschwisterSkalieren := TGeschwisterSkalierenListe.Create;{ W3-Zielarchitektur Schritt 6 }
  FGeschwisterZeilenhoehe := TGeschwisterZeilenhoeheListe.Create;{ W3-Zielarchitektur Schritt 6 }
  FGeschwisterSpaltenbreiten := TGeschwisterSpaltenbreitenListe.Create;{ W3-Zielarchitektur Schritt 6 }
  FGalerieKontext := TBilderGalerieKontextListe.Create;{ W3-Zielarchitektur Schritt 7 }
  FGalerieVerlassen := TBilderGalerieVerlassenListe.Create;{ W3-Zielarchitektur Schritt 7 }
  FEheTitel := TEheTitelListe.Create;        { W3 Ehe-Tab }
  FEheZeilen := TEheZeilenListe.Create;      { W3 Ehe-Tab: Partner-Gitter }
  AHNProfilMark('Listener-Listen', ProfT);
  VerdrahteEheFrame;                     { UI, Partner-Gitter des Ehe-Tabs }
  AHNProfilMark('VerdrahteEheFrame', ProfT);
  VerdrahteTextFrame;                    { UI, BDE-Datenbindung des Text-Frames }
  AHNProfilMark('VerdrahteTextFrame', ProfT);
  VerdrahteSucheFrame;                   { UI, BDE-Datenbindung des Such-Frames }
  AHNProfilMark('VerdrahteSucheFrame', ProfT);
  VerdrahteAuswahlFrame;                 { UI, Inline-Filter des Auswahl-Tabs }
  AHNProfilMark('VerdrahteAuswahlFrame', ProfT);
  VerdrahteAdresseFrame;                 { UI, BDE-Datenbindung des Adress-Frames }
  AHNProfilMark('VerdrahteAdresseFrame', ProfT);
  VerdrahteGeschwisterFrame;             { UI, BDE-Datenbindung des Geschwister-Frames }
  AHNProfilMark('VerdrahteGeschwisterFrame', ProfT);
  VerdrahteGalerieFrame;                 { UI, Ereigniskette der Bildergalerie }
  AHNProfilMark('VerdrahteGalerieFrame', ProfT);
  PruefeDrucker;                         { UI }
  AHNProfilMark('PruefeDrucker', ProfT);
  InitialisiereGridsUndEditfelder;       { UI, BDE-Passwort an Originalstelle }
  AHNProfilMark('InitialisiereGridsUndEditfelder', ProfT);
  gridanp;
  LadeVersionsdaten;                     { Einstellungen/UI }
  AHNProfilMark('LadeVersionsdaten', ProfT);
  PumpeSplash;
  OeffneTabellen;                        { BDE/Datenanbindung }
  AHNProfilMark('OeffneTabellen', ProfT);
  PumpeSplash;
  FuelleAuswahllisten;                   { Daten -> UI }
  AHNProfilMark('FuelleAuswahllisten', ProfT);
  PumpeSplash;
  FOrtEingabe.RegistriereOrtsfeld(BearbeitenFrame.cmbWert6);
  FOrtEingabe.RegistriereOrtsfeld(BearbeitenFrame.cmbWert7);
  FOrtEingabe.RegistriereOrtsfeld(BearbeitenFrame.cmbWert8);
  FOrtEingabe.RegistriereOrtsfeld(BearbeitenFrame.cmbWert9);
  FOrtEingabe.RegistriereOrtsfeld(DetailsFrame.cmbWert16);
  FOrtEingabe.RegistriereOrtsfeld(DetailsFrame.cmbWert17);
  FOrtEingabe.RegistriereOrtsfeld(DetailsFrame.cmbWert18);
  FOrtEingabe.RegistriereOrtsfeld(DetailsFrame.cmbWert19);
  FOrtEingabe.RegistriereOrtsfeld(DetailsFrame.dbeLebensort);
  FOrtEingabe.RegistriereOrtsfeld(AdresseFrame.cmbAdressort);
  FOrtEingabe.RegistriereOrtsfeld(EheFrame.cmbWert20);
  FOrtEingabe.RegistriereOrtsfeld(EheFrame.cmbWert21);
  FOrtEingabe.RegistriereOrtsfeld(EheFrame.cmbWert22);
  FOrtEingabe.RegistriereOrtsfeld(DetailsFrame.cmbWert1);
  FOrtEingabe.RegistriereOrtsfeld(DetailsFrame.cmbWert2);
  FOrtEingabe.RegistriereOrtsfeld(DetailsFrame.cmbWert3);
  AHNProfilMark('RegistriereOrtsfeld', ProfT);
  DataModule2.SetzeOrtPauseAbfrage(Self, AuswahlPausiertOrtscan);
  DataModule2.StarteOrtsvorschlaege;
  AHNProfilMark('StarteOrtsvorschlaege', ProfT);
  PumpeSplash;
  FinalisiereOberflaeche;                { UI }
  AHNProfilMark('FinalisiereOberflaeche', ProfT);
  LadeEinstellungen;                     { Einstellungen }
  AHNProfilMark('LadeEinstellungen', ProfT);
  SetzeBearbeitungsmodus;                { Daten }
  AHNProfilMark('SetzeBearbeitungsmodus', ProfT);
  SkaliereVertikaleMetriken;
  gridanp;
  AHNProfilLog('FormCreate end');
end;


procedure TForm1.FormClose(sender:tobject;var action:tcloseaction);
var
  i: Integer;
  Dateien: TStringList;
  Dialog: TBeendenSicherungDialog;
begin
  action := caNone;
  if FTabellenLeerlauf <> nil then
    TabellenLeerlaufOeffnen;
  { The page with the data of the person is shown again, so that the data
    are not lost when the program is closed. }
  if pagWert1.ActivePage <> tabBearbeiten then
    pagWert1.ActivePage := tabBearbeiten;

  speich1;

  { Nur temporaere Dateien im Datenordner entfernen. }
  Dateien := TStringList.Create;
  try
    TBildService.ListeDateien(gDatenPfad, '_q*.*', Dateien);
    for i := 0 to Dateien.Count - 1 do
      SysUtils.DeleteFile(gDatenPfad + Dateien[i]);
  finally
    Dateien.Free;
  end;

  Dialog := TBeendenSicherungDialog.Create(Self, ProgrammName, gDatenPfad,
    DataModule2 <> nil);
  FBeendenSicherungDialog := Dialog;
  try
    Dialog.OnSicherung := ErzeugeBeendenSicherung;
    if Dialog.ShowModal <> mrYes then
      Exit;

    if Dialog.BackupErstellt then
      KopiereBeendenSicherung(Dialog.BackupDatei);

    DataModule2.StoppeOrtsvorschlaege;
    VerwirfAktivenPersonenEntwurf;
    if Trim(BearbeitenFrame.dbtNummer.Field.AsString) <> '' then
      DataModule2.SpeichereVorProgrammende;
    DataModule2.SchliesseTabellenBeiProgrammende;

    if FileExists(gDatenPfad + 'vorfa.txt') then
      SysUtils.DeleteFile(gDatenPfad + 'vorfa.txt');
    if FileExists(gDatenPfad + 'kn.txt') then
      SysUtils.DeleteFile(gDatenPfad + 'kn.txt');

    SpeichereFenstertitelBeiAenderung(gDatenPfad, FStartFenstertitel, Caption);
    gStrWert15 := Copy(Caption, 1, MaxFenstertitelLaenge);

    TabellenLeerlaufBeenden;
    DataModule2.EntferneAllePasswoerter;
    action := caFree;
    Application.Terminate;
  finally
    FBeendenSicherungDialog := nil;
    Dialog.Free;
  end;
end;

procedure TForm1.ErzeugeBeendenSicherung(const ADatei: string);
var
  Vorher, Mock: IAHNDialogDienst;
begin
  if Trim(BearbeitenFrame.dbtNummer.Field.AsString) <> '' then
    DataModule2.SpeichereVorProgrammende;
  Vorher := DialogDienst;
  Mock := TStriktDialogDienstMock.Create([daJa, daJa], [ADatei]);
  SetDialogDienst(Mock);
  try
    datsich;
  finally
    SetDialogDienst(Vorher);
  end;
  if not FileExists(ADatei) then
    raise Exception.CreateFmt('Die Sicherungsdatei "%s" wurde nicht erstellt.',
      [ADatei]);
end;

procedure TForm1.KopiereBeendenSicherung(const AQuelle: string);
begin
  dlgWert1.FileName := ExtractFileName(AQuelle);
  dlgWert1.InitialDir := ExtractFilePath(AQuelle);
  dlgWert1.DefaultExt := 'hej';
  dlgWert1.Filter := 'Sicherungs-Dateien (*.hej)|*.hej';
  dlgWert1.Options := [ofHideReadOnly, ofOverwritePrompt, ofPathMustExist];
  if not dlgWert1.Execute then
    Exit;
  try
    KopiereSicherungsDatei(AQuelle, dlgWert1.FileName);
  except
    on E: Exception do
      MessageDlg('Die Sicherung konnte nicht kopiert werden: ' + E.Message,
        mtError, [mbOK], 0);
  end;
end;

function TForm1.IstGespeicherteVerbindung(ANummer: Integer): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to High(FVerbindungen) do
    if (FVerbindungen[I].Nummer = ANummer) and FVerbindungen[I].Gespeichert then
    begin
      Result := True;
      Exit;
    end;
end;

procedure TForm1.ehenanz;
var
  daten: TPersonenVerbindungen;
  zeilen: TEheZeilen;
begin
  { The connections of the person are shown in StringGrid1, their number
    in Label6. A marriage is marked with "o-o" in the last column, a
    marriage year with "K", a separation year with "S". }
  SetLength(zeilen, 0);
  MeldeEheZeilen(zeilen);
  DataModule2.LesePersonenVerbindungen(daten);
  FVerbindungen := daten;
  zeilen := TAnzeigeViewModel.Verbindungszeilen(daten);
  BearbeitenFrame.ZeigeVerbindungen(zeilen,
    TAnzeigeViewModel.VerbindungenText(Length(daten)));
  MeldeEheZeilen(zeilen);
end;

procedure TForm1.FormShow(Sender: TObject);
var
  ProfT: DWORD;
begin
  ProfT := GetTickCount;
  AHNProfilLog('FormShow start');
  { The listing calls Table1Nummer.GetAsInteger and discards the result.
    The value was assigned to a local variable that the compiler removed
    because it was never used. }
  FPersonen.FieldByName('Nummer').AsInteger;
  if DruckvorschauForm <> nil then
    DruckvorschauForm.BindeDaten(DataModule2.AusgabeZeilenDataSet,
      DataModule2.NummernZusaetzeDataSet, DataModule2.AlphabetListeDataSet,
      DataModule2.WeiterePersonenDataSet);

  { The factor for the scaling of the display and the number of lines
    that are calculated from it. }
  gGrafikSkala := 1.9;
  gIntWert1 := Round(gGrafikSkala * 6);

  pagWert1.ActivePage := tabBearbeiten;

  { Without persons in the table the entry for a new person is not
    possible. }
  if FPersonen.RecordCount < 1 then
    neu1.Enabled := False;

  { The tables of the places, of the titles and of the notes are opened
    and positioned on their first record. }
  FNachnamen.Open;
  FNachnamen.First;
  FGedcomQuellenTitel.Open;
  DataModule2.Sortiere(FGedcomQuellenTitel, soTitel);
  FGedcomQuellenTitel.First;
  FOrte.Open;
  FOrte.First;

  BearbeitenFrame.pnlAdoptiveltern.Visible := False;
  AHNProfilMark('FormShow: Tabellen', ProfT);

  anzeigen;
  AHNProfilMark('FormShow: anzeigen', ProfT);

  PlaneFrameRedraw;
  TabellenLeerlaufStarten;
  AHNProfilLog('FormShow end');
end;

procedure TForm1.PlaneFrameRedraw;
begin
  if not Assigned(FFrameRedrawTimer) then
  begin
    FFrameRedrawTimer := TTimer.Create(Self);
    FFrameRedrawTimer.Enabled := False;
    FFrameRedrawTimer.Interval := 1;
    FFrameRedrawTimer.OnTimer := FrameRedrawTimerTick;
  end;
  FFrameRedrawTimer.Enabled := False;
  FFrameRedrawTimer.Enabled := True;
end;

procedure TForm1.FrameRedrawTimerTick(Sender: TObject);
begin
  FFrameRedrawTimer.Enabled := False;
  if (pagWert1.ActivePage = tabBearbeiten) and
    (BearbeitenFrame.Parent <> nil) and
    BearbeitenFrame.Parent.HandleAllocated and BearbeitenFrame.HandleAllocated then
  begin
    BearbeitenFrame.SetzeVertikaleSkalierung(VertikaleSkalierung);
    FrameGrafikBeimAktivieren(BearbeitenFrame);
  end;
  if (pagWert1.ActivePage = tabDetails) and
    (DetailsFrame.Parent <> nil) and DetailsFrame.Parent.HandleAllocated and
    DetailsFrame.HandleAllocated then
    FrameGrafikBeimAktivieren(DetailsFrame);
end;

procedure TForm1.schen1Click(Sender: TObject);
var
  nummer: Integer;
  geschlecht: string[1];
  Bezug: TPersonenBezug;
begin
  { The person is given away: the record is deleted, the reference in the
    children is removed and the number of the person is written into the
    table of the deleted persons. }
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  speich1;

  Bezug := DataModule2.LesePersonenbezug;
  nummer := Bezug.Nummer;
  geschlecht := UpperCase(Bezug.Geschlecht);

  if MessageDlg('Datensatz l' + #246 + 'schen ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    DataModule2.LoeschePersonMitBeziehungen(nummer, geschlecht);
    anzeigen;
  end;
  DataModule2.AktualisierePersonenNachLoeschung;
end;

procedure TForm1.DBNavigator1BeforeAction(Sender: TObject; Button: TNavigateBtn);
begin
  { the data is saved before the navigator acts. }
  speich1;
end;


procedure TForm1.DBGrid1DblClick(Sender: TObject);
begin
  { Adresskompatibler Legacy-Wrapper (005E2C2C). }
  AuswahlPersonOeffnen(Self, FPersonen6.FieldByName('Nummer').AsInteger);
end;

{ Calculates the age of a person at the date of the wedding from the
  dates of birth, of baptism and of the wedding.

  The original program has a local function for this at the address
  005D3A70. It takes the nine parts of the three dates, writes its
  result into the first parameter and returns it as well.

  If the year of birth is not known, the date of baptism is used
  instead. If the dates cannot be read, the difference of the years is
  used and marked with "ca.". }
procedure TForm1.SetzeAuswahlAktionen;
begin
  { 005D42EC/005D42FC: neue Person und Familienblatt nur bei Auswahl. }
  neu1.Enabled := False;
  schen1.Enabled := False;
  if TAnzeigeViewModel.IstPersonAusgewaehlt(FPersonen.FieldByName('Nummer').AsInteger) then
  begin
    neu1.Enabled := True;
    schen1.Enabled := True;
  end;
end;

procedure TForm1.MerkePersonennummer;
begin
  { The number of the person is kept, the table is put on the last
    record to get the highest number and afterwards back to the person. }
  FAnzeigeNummer := DataModule2.MerkePersonenAnzeige(gIntWert120);
end;

procedure TForm1.ZeigePersonenkopf;
var
  Kopf: TPersonenAnzeigeKopf;
begin
  { The data of the person is shown in the fields of the form. }
  DataModule2.LesePersonenAnzeigeKopf(Kopf);
  BearbeitenFrame.ZeigePersonenname(Kopf.Name);
  if not DetailsFrame.PersonenEntwurfAktiv then
    DetailsFrame.AktualisierePersonenquellen;
end;

procedure TForm1.ZeigeFamilienbezuege;
begin
  { Model liest die Beziehungen, ViewModel bereitet die Texte auf. }
  ehenanz;
  kinderanz;
  eltanz;

  { The pictures of the person are taken from the tables of the places
    and of the titles. }
  FPersonen4.Open;
  AktualisiereFamilienmenues;

  { A comment of the person is marked with a "T". }
  BearbeitenFrame.lblWert20.Caption := TAnzeigeViewModel.KommentarMarker(
    SichtbarerKommentar(FPersonen.FieldByName('Kommentar').AsString));
end;

procedure TForm1.ZeigePersonenbild;
var
  art: TBildArt;
  idx: Integer;
  bildJpg, bildBmp: string;
begin
  BearbeitenFrame.LeerePersonenbild;

  { The picture of the person has the name of the number of the person
    and a letter, for example "bilder\b1a.jpg".
    BEWUSSTE ABWEICHUNG (Restplan.md): das Original setzt gDatenPfad
    hier auf ExtractFilePath(ParamStr(0)) (005D4E57-005D4E78) und
    verliert damit das Datenverzeichnis aus der Ini. Wir behalten
    gDatenPfad bei, damit die Bilder aus dem Datenverzeichnis kommen.
    B4.3: Suche und Namensbildung liegen im Service, die Aufbereitung im
    ViewModel; die View setzt nur noch die Controls. }
  idx := gIntWert129;
  bildJpg := gStrWert12;
  bildBmp := gStrWert14;
  art := TAnzeigeViewModel.PersonenbildArt(gDatenPfad, FAnzeigeNummer,
    idx, bildJpg, bildBmp);
  gStrWert12 := bildJpg;
  gStrWert14 := bildBmp;
  gIntWert129 := idx;

  if art = baJpg then
    BearbeitenFrame.ZeigeJpegPersonenbild(gStrWert12)
  else if art = baBmp then
    BearbeitenFrame.ZeigeBitmapPersonenbild(gStrWert14);
end;

procedure TForm1.ZeigeWochentage;
begin
  BearbeitenFrame.AktualisiereWochentage;
end;

procedure TForm1.FinalisierePersonenanzeige;
begin
  try
    if pagWert1.ActivePage = tabBearbeiten then
      BearbeitenFrame.FokussiereVornamen;
  except
  end;
  try
    if pagWert1.ActivePage = tabWert7 then
       SucheFrame.FokussiereSuchtreffer;
  except
  end;

  if gJahresFilter > 1 then
    BearbeitenFrame.dbtNummer.Color := $00FFFF;

  FBerufe.Open;

  BearbeitenFrame.edtWert3.Text := BearbeitenFrame.cmbWert4.Text;

  FPersonen.Edit;
  if FEhen.IsEmpty then
    EheFrame.SetzeVerbindungBearbeitbar(False)
  else
    FEhen.Edit;
end;

procedure TForm1.anzeigen;
begin
  { B4.2: 005D42BC - the original OnShow/after-selection routine. The call
    order is identical to the accepted E3/B4.1 version; only the pure
    data preparation moved into AHNAnzeigeVM. The UI stays in the view. }
  SetzeAuswahlAktionen;
  gridanp;
  MerkePersonennummer;
  ZeigePersonenkopf;
  ZeigeFamilienbezuege;
  ZeigePersonenbild;
  ZeigeWochentage;
  FDatumsAnzeige.AktualisierePersonenalter;
  FinalisierePersonenanzeige;
end;

function TForm1.RegisterSeite(AZiffer: Word): TTabSheet;
begin
  Result := nil;
  case AZiffer of
    Ord('1'): Result := tabAuswahl;
    Ord('2'): Result := tabBearbeiten;
    Ord('3'): Result := tabDetails;
    Ord('4'): Result := tabEhenua;
    Ord('5'): Result := tabGeschwister;
    Ord('6'): Result := tabText;
    Ord('7'): Result := tabAdresse;
    Ord('8'): Result := tabBilder;
  end;
end;

function TForm1.RegisterHinweis(ASeite: TTabSheet): string;
begin
  Result := '';
  if ASeite = tabAuswahl then
    Result := 'Alt+1: Personen suchen und ausw'#228'hlen.'
  else if ASeite = tabBearbeiten then
    Result := 'Alt+2: Person und Familienbeziehungen bearbeiten.'
  else if ASeite = tabDetails then
    Result := 'Alt+3: Weitere Angaben zur Person bearbeiten.'
  else if ASeite = tabEhenua then
    Result := 'Alt+4: Ehen, Partnerschaften und andere Verbindungen.'
  else if ASeite = tabGeschwister then
    Result := 'Alt+5: Geschwister der ausgew'#228'hlten Person.'
  else if ASeite = tabText then
    Result := 'Alt+6: Text zur ausgew'#228'hlten Person.'
  else if ASeite = tabAdresse then
    Result := 'Alt+7: Adresse und Kontaktdaten der Person.'
  else if ASeite = tabBilder then
    Result := 'Alt+8: Bilder der ausgew'#228'hlten Person.';
end;

function TForm1.RegisterHinweisAn(X, Y: Integer): string;
var
  I, Treffer: Integer;
begin
  Result := '';
  Treffer := pagWert1.IndexOfTabAt(X, Y);
  if Treffer >= 0 then
    for I := 0 to pagWert1.PageCount - 1 do
      if pagWert1.Pages[I].TabVisible and
        (pagWert1.Pages[I].TabIndex = Treffer) then
      begin
        Result := RegisterHinweis(pagWert1.Pages[I]);
        Exit;
      end;
end;

procedure TForm1.RegisterFensterNachricht(var Nachricht: TMessage);
var
  Info: PHintInfo;
begin
  FRegisterFensterProc(Nachricht);
  if (Nachricht.Msg <> CM_HINTSHOW) or (Nachricht.Result <> 0) then Exit;
  Info := TCMHintShow(Nachricht).HintInfo;
  if Info = nil then Exit;
  Info^.HintStr := RegisterHinweisAn(Info^.CursorPos.X, Info^.CursorPos.Y);
  if Info^.HintStr = '' then
    Nachricht.Result := 1
  else
    Info^.CursorRect := pagWert1.TabRect(
      pagWert1.IndexOfTabAt(Info^.CursorPos.X, Info^.CursorPos.Y));
end;

procedure TForm1.FormShortCut(var Msg: TWMKey; var Handled: Boolean);
var
  Taste: Word;
begin
  if Handled or (Msg.CharCode = 0) then
    Exit;
  Taste := Msg.CharCode;
  FormKeyDown(Self, Taste, KeyDataToShiftState(Msg.KeyData));
  Handled := Taste = 0;
end;

procedure TForm1.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  Seite, AlteSeite: TTabSheet;
  AlterFokus: TWinControl;
  DarfWechseln: Boolean;
begin
  if Shift <> [ssAlt] then
    Exit;
  Seite := RegisterSeite(Key);
  if Seite = nil then
    Exit;
  Key := 0;
  if not pagWert1.CanFocus or not Seite.Enabled or not Seite.TabVisible or
    (Seite.PageControl <> pagWert1) or (pagWert1.ActivePage = Seite) then
    Exit;
  DarfWechseln := True;
  if Assigned(pagWert1.OnChanging) then
    pagWert1.OnChanging(pagWert1, DarfWechseln);
  if not DarfWechseln then
    Exit;
  AlteSeite := pagWert1.ActivePage;
  AlterFokus := ActiveControl;
  pagWert1.ActivePage := Seite;
  { Die Suchfeld-Exitroutine setzt den Fokus auf das Ergebnisraster. }
  if (pagWert1.ActivePage = AlteSeite) and (AlteSeite = tabAuswahl) and
    ((AlterFokus = AuswahlFrame.edtNameOderNummer) or
     (AlterFokus = AuswahlFrame.edtVornamen)) and
    (ActiveControl = AuswahlFrame.dbgPersonen) and pagWert1.CanFocus and
    Seite.Enabled and Seite.TabVisible then
    pagWert1.ActivePage := Seite;
  if (pagWert1.ActivePage = Seite) and Assigned(pagWert1.OnChange) then
    pagWert1.OnChange(pagWert1);
end;

procedure TForm1.pagWert1MouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
var
  Hinweis: string;
  Mausnachricht: TMessage;
begin
  Hinweis := RegisterHinweisAn(X, Y);
  if Hinweis = FRegisterHinweis then
    Exit;
  Application.CancelHint;
  FRegisterHinweis := Hinweis;
  if Hinweis <> '' then
  begin
    FillChar(Mausnachricht, SizeOf(Mausnachricht), 0);
    Mausnachricht.Msg := WM_MOUSEMOVE;
    Mausnachricht.LParam := MakeLParam(X, Y);
    Application.HintMouseMessage(pagWert1, Mausnachricht);
  end;
end;

procedure TForm1.FormKeyPress(Sender: TObject; var Key: Char);
begin
  { Kein Weiterleiten von Enter per PostMessage: KeyPreview wuerde das
    erzeugte WM_CHAR erneut an FormKeyPress geben (Endlosschleife). Enter
    bleibt beim fokussierten Control - im Text-Memo als Zeilenumbruch. }
end;

procedure TForm1.tabTextEnter(Sender: TObject);
begin
  { Der Frame bereitet die Rohdaten synchron fuer sein Label auf. }
  TextFrame.ZeigeTitel(FPersonen.FieldByName('Name').AsString,
    FPersonen.FieldByName('Vornamen').AsString, FPersonen.FieldByName('Gebjahr').AsString,
    FPersonen.FieldByName('Taufjahr').AsString, FPersonen.FieldByName('Stjahr').AsString,
    FPersonen.FieldByName('Begjahr').AsString);
  FrameGrafikBeimAktivieren(TextFrame);
  TextFrame.FokussiereKommentar;
end;

procedure TForm1.IDslschen1Click(Sender: TObject);
var
  nummer: Integer;
begin
  { All the IDs of the persons are removed. }
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  speich1;
  if FPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;

  if MessageDlg('Alle IDs l' + #246 + 'schen ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    BearbeitenFrame.lblWert19.Caption := 'IDs l' + #246 + 'schen      ';
    lab18ein;

    nummer := DataModule2.BereiteIDAktualisierungVor;
    tabdisab;
    DataModule2.AktualisiereIDs(inaLoeschen, ZeigeListenfortschritt,
      BerechneAktualisierteID);

    BearbeitenFrame.lblWert18.Visible := False;
    BearbeitenFrame.lblWert19.Visible := False;
    DataModule2.StellePersonNachIDAktualisierungWieder(nummer);
    tabenab;
    anzeigen;
  end;
end;

procedure TForm1.tabAuswahlExit(Sender: TObject);
begin
  { The index of the table of the persons is removed. }
  DataModule2.Sortiere(FPersonen, soStandard);
end;

procedure TForm1.IDSatznr1Click(Sender: TObject);
var
  ueberschreiben: Boolean;
  nummer: Integer;
  aktion: TIDNummernAktion;
begin
  { The number of the record is written into the field "ID" of every
    person - either instead of the old numbers or in addition to them. }
  speich1;
  if FPersonen.RecordCount = 0 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;

  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;

  ueberschreiben := False;
  if MessageDlg('Datensatz-Nr. nach ID schreiben ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    if MessageDlg('Bisherige IDs ' + #252 + 'berschreiben ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      ueberschreiben := True;

    if ueberschreiben then
    begin
      aktion := inaErsetzen;
      BearbeitenFrame.lblWert19.Caption := 'IDs ersetzen    '
    end
    else
    begin
      aktion := inaErgaenzen;
      BearbeitenFrame.lblWert19.Caption := 'IDs erg' + #228 + 'nzen    ';
    end;
    lab18ein;

    nummer := DataModule2.BereiteIDAktualisierungVor;
    tabdisab;
    DataModule2.AktualisiereIDs(aktion, ZeigeListenfortschritt,
      BerechneAktualisierteID);

    BearbeitenFrame.lblWert18.Visible := False;
    BearbeitenFrame.lblWert19.Visible := False;
    DataModule2.StellePersonNachIDAktualisierungWieder(nummer);
    tabenab;
    anzeigen;
  end;
end;

procedure TForm1.Datenlschen1Click(Sender: TObject);
begin
  BeginneProgrammarbeit;
  try
  { All the data is removed: the tables are emptied, the lists are
    cleared and the pictures are removed. }
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  if gModus <> 'sikoein' then
    if FPersonen.RecordCount - 1 < 0 then
    begin
      ShowMessage('Keine Daten verf' + #252 + 'gbar.');
      Exit;
    end;
  if gModus <> 'sikoein' then
    if MessageDlg('Wirklich alle Datens' + #228 + 'tze l' + #246 + 'schen ?',
                  mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    begin
      gIntWert131 := 0;
      Screen.Cursor := crDefault;
      BearbeitenFrame.lblWert18.Visible := False;
      BearbeitenFrame.lblWert19.Visible := False;
      FPersonen.Edit;
      FEhen.Edit;
      Exit;
    end;

  try
    Screen.Cursor := crHourGlass;
    bild_entf;
    BearbeitenFrame.lblWert19.Caption := 'Daten l' + #246 + 'schen ...';
    BearbeitenFrame.lblWert19.Show;
    BearbeitenFrame.lblWert19.Refresh;
    Form14.lstOrte.Clear;
    Form28.lstNamen.Clear;
    Form29.lstQuellen.Clear;
    Form36.lstBerufe.Clear;
    Form39.lstHofnamen.Clear;

    FOrtAbkuerzungen.Open;
    FOrtAbkuerzungen.Close;
    FPersonen2.Open;
    FPersonen2.Close;
    FNummernReserve.Open;
    FNummernReserve.Close;
    DataModule2.LeereTabelle(FNummernReserve);
    FNummernReserve.Open;
    FPersonen3.Open;
    FPersonen3.Close;
    FPersonen4.Open;
    FPersonen4.Close;
    FPersonen5.Open;
    FPersonen5.Close;
    FPersonen6.Open;
    FPersonen6.Close;
    FEhen2.Open;
    FEhen2.Close;
    FOrte.Open;
    FOrte.Close;
    DataModule2.LeereTabelle(FOrte);
    FOrte.Open;
    FFokoMitglieder.Open;
    FFokoMitglieder.Close;
    DataModule2.LeereTabelle(FFokoMitglieder);
    FFokoMitglieder.Open;
    FGedcomQuellen.Open;
    FGedcomQuellen.Close;
    DataModule2.LeereTabelle(FGedcomQuellen);
    FGedcomQuellen.Open;
    FAdoptionen.Open;
    FAdoptionen.Close;
    DataModule2.LeereTabelle(FAdoptionen);
    FAdoptionen.Open;
    FPaare.Open;
    FGedcomQuellenTitel.Open;
    FGedcomQuellenTitel.Close;
    DataModule2.LeereTabelle(FGedcomQuellenTitel);
    FGedcomQuellenTitel.Open;
    FEhen.Open;
    FEhen.Close;
    DataModule2.LeereTabelle(FEhen);
    FEhen.Open;
    FPersonen.Open;
    FPersonen.Close;
    DataModule2.LeereTabelle(FPersonen);
    FPersonen.Open;

    FOrtAbkuerzungen.Open;
    FPersonen2.Open;
    FNummernReserve.Open;
    FPersonen3.Open;
    FPersonen4.Open;
    FPersonen5.Open;
    FPersonen6.Open;
    FEhen2.Open;
    FNachnamen.Open;
    FNachnamen.Close;
    DataModule2.LeereTabelle(FNachnamen);
    FNachnamen.Open;
    FOrte.Open;
    FOrte.Close;
    DataModule2.LeereTabelle(FOrte);
    FOrte.Open;
    FAusgabeZeilen.Open;
    FAusgabeZeilen.Close;
    DataModule2.LeereTabelle(FAusgabeZeilen);
    FAusgabeZeilen.Open;
    FEhen3.Open;
    FEhen3.Close;
    DataModule2.LeereTabelle(FEhen3);
    FEhen3.Open;
    FGedcomHeader.Open;
    FGedcomHeader.Close;
    DataModule2.LeereTabelle(FGedcomHeader);
    FGedcomHeader.Open;
    FGedcomRepos.Open;
    FGedcomRepos.Close;
    DataModule2.LeereTabelle(FGedcomRepos);
    FGedcomRepos.Open;
    FBerufe.Open;
    FBerufe.Close;
    DataModule2.LeereTabelle(FBerufe);
    FBerufe.Open;

    listen_akt;
    neu1.Enabled := False;
    schen1.Enabled := False;
    gIntWert16 := 1;
    gIntWert120 := 0;
  finally
    Screen.Cursor := crDefault;
    BearbeitenFrame.lblWert19.Visible := False;
    FPersonen.Edit;
    FEhen.Edit;
  end;
  finally
    BeendeProgrammarbeit;
  end;
end;

procedure TForm1.Sikoein;
begin
  BeginneProgrammarbeit;
  try
  //005DF5EC: Einlesen einer .hej-Sicherungsdatei. Zuerst wird die
  //Personentabelle aus Textzeilen uebernommen (Feldtrenner #$0F,
  //#$10 markiert im Kommentar den Zeilenumbruch), danach folgen die
  //Nachtabellen mrg/adop/ortv/quellv; zum Schluss werden Datei,
  //Anzeige, Cursor und Menuepunkte zurueckgesetzt.
  FPersonen.Open;
  FEhen.Open;
  dlgWert12.DefaultExt := 'hej';
  dlgWert12.Filter := 'Sicherungs-Dateien (*.hej)|*.hej';

  if dlgWert12.Execute then
  begin
    DataModule2.BeginneSicherungsWiederherstellung;
    try
    Screen.Cursor := crHourGlass;
    BearbeitenFrame.lblWert18.Caption := '';
    BearbeitenFrame.lblWert18.Refresh;
    BearbeitenFrame.lblWert18.Visible := True;
    BearbeitenFrame.lblWert19.Caption := 'Sich.einlesen';
    BearbeitenFrame.lblWert19.Visible := True;
    Form1.Refresh;
    FPersonen.DisableControls;
    FEhen.DisableControls;
    try
      DataModule2.WiederherstellenAusSicherung(dlgWert12.FileName,
        ZeigeListenfortschritt, SicherungsStatusAnzeigen);
    finally
      FPersonen.EnableControls;
      FEhen.EnableControls;
    end;

    BearbeitenFrame.lblWert18.Visible := False;
    DataModule2.Sortiere(FPersonen, soStandard);
    FPersonen.First;
    Screen.Cursor := crDefault;
    listen_akt;
    BearbeitenFrame.lblWert19.Visible := False;
    finally
      DataModule2.BeendeSicherungsWiederherstellung;
    end;
  end;

  if FPersonen.FieldByName('Nummer').AsInteger > 0 then
  begin
    neu1.Enabled := True;
    schen1.Enabled := True;
  end;
  finally
    BeendeProgrammarbeit;
  end;
end;

procedure TForm1.tabdisab;
begin
  { While the tables are changed, the controls are not updated. }
  FPersonen.DisableControls;
  FEhen.DisableControls;
end;

procedure TForm1.lab18ein;
begin
  { The two labels that show the progress are shown. }
  BearbeitenFrame.ZeigeFortschritt;
end;

procedure TForm1.BereiteSicherungsKommentarVor;
begin
  BearbeitenFrame.memKommentar.Width := TextFrame.dbmKommentar.Width;
end;

function TForm1.SicherungsKommentarZeilen: TStrings;
begin
  BearbeitenFrame.memKommentar.Clear;
  BearbeitenFrame.memKommentar.Lines.Assign(FPersonen.FieldByName('Kommentar'));
  Result := BearbeitenFrame.memKommentar.Lines;
end;

procedure TForm1.datsich;
var
  nummer, laufnummer: Integer;
  Schreiber: TSicherungsSchreiber;
  ergebnis: TSicherungsDialogErgebnis;
begin
  BeginneProgrammarbeit;
  try
  //005DCD54: Datensicherung: Die Personentabelle und die Nachtabellen
  //mrg/adop/ortv/quellv werden als Textzeilen in eine .hej-Datei
  //geschrieben (Feldtrenner #$0F), danach wird die Anzeige auf den
  //Ausgangsdatensatz zurueckgesetzt.
  nummer := FPersonen.FieldByName('Nummer').AsInteger;
  dlgWert1.FileName := '';
  { W1: die beiden Pilot-Dialoge laufen ueber die schmale Dienstgrenze.
    Der Adapter reicht Text, Typ, Buttons, Default und die SaveDialog-
    Eigenschaften unveraendert an die VCL weiter; 005DCD54 bleibt erhalten. }
  ergebnis := SicherungsDialogAblauf(DialogDienst, dlgWert1,
    'hej', 'Sicherungs-Dateien (*.hej)|*.hej', [ofHideReadOnly]);
  if ergebnis.AntwortFrage <> daJa then
  begin
    anzeigen;
    Exit;
  end;
  if ergebnis.AntwortZiel <> daJa then Exit;

  if ergebnis.Schreiben then
  begin
    Schreiber := nil;
    try
      try
        Schreiber := TSicherungsSchreiber.CreateDatei(ergebnis.ZielDatei);
      except
        Schreiber := nil;
        Exit;
      end;

      Form1.Refresh;
      tabdisab;
      BearbeitenFrame.dbtNummer.Color := $C0C0C0;
      FPersonen.Filtered := False;
      FPersonen4.Filtered := False;
      FPersonen5.Filtered := False;
      FPersonen6.Filtered := False;
      FPersonen7.Filtered := False;
      gJahresFilter := 0;
      if Pos('Datenschutz', Form1.Caption) > 0 then
        Form1.Caption := Copy(Form1.Caption, 1, Length(Form1.Caption) - 22);
      DataModule2.Sortiere(FPersonen, soStandard);
      FPersonen.First;
      Screen.Cursor := crHourGlass;
      try
        BearbeitenFrame.lblWert19.Caption := 'Sich. schreiben';
        lab18ein;
        laufnummer := 0;

        DataModule2.SchreibeSicherungsPersonen(Schreiber, laufnummer,
          ZeigeListenfortschritt, BereiteSicherungsKommentarVor,
          SicherungsKommentarZeilen);

        DataModule2.SchreibeSicherungsNachtabellen(Schreiber, laufnummer,
          ZeigeListenfortschritt);
        Schreiber.Schliesse;
      finally
        Screen.Cursor := crDefault;
      end;
    finally
      Schreiber.Free;
    end;
  end;

  BearbeitenFrame.lblWert18.Visible := False;
  BearbeitenFrame.lblWert19.Visible := False;
  tabenab;
  FPersonen.Open;
  FPersonen.First;
  DataModule2.Sortiere(FPersonen, soStandard);
  DataModule2.Suche(FPersonen, [nummer]);
  DataModule2.Sortiere(FEhen4, soNummer);
  anzeigen;
  finally
    BeendeProgrammarbeit;
  end;
end;

procedure TForm1.Datensichern1Click(Sender: TObject);
begin
  pagWert1.ActivePage := tabBearbeiten;

  aus1.Click;

  datsich;

  BearbeitenFrame.FokussiereVornamen;

end;

function TForm1.PersonenEntwurfBestaetigen(
  AAuftrag: TNeuePersonAuftrag): Integer;
var
  Werte: TPersonenEntwurfDaten;
begin
  TNeuePersonAuftrag.PruefeBestaetigung(AAuftrag);
  Werte := AAuftrag.PersonenDaten;
  Result := DataModule2.BestaetigePersonenEntwurf(
    AAuftrag.AktuellePersonNummer, Werte,
    AAuftrag.ErzeugeBeziehungsPlan, anzeigen);
  if Trim(Werte.Name) <> '' then
    schen1.Enabled := True;
  ErgaenzeQuellenlisten(Werte.Quelle);
  ErgaenzeQuellenlisten(Werte.Quelleg);
  ErgaenzeQuellenlisten(Werte.Quellet);
  ErgaenzeQuellenlisten(Werte.Quelles);
  ErgaenzeQuellenlisten(Werte.Quelleb);
end;

function TForm1.PersonenBezugErmitteln: TPersonenBezug;
begin
  Result := DataModule2.LesePersonenbezug;
end;

procedure TForm1.tabenab;
begin
  { The controls are updated again. }
  FPersonen.EnableControls;
  FEhen.EnableControls;
end;

procedure TForm1.SicherungsDateieinlesen1Click(Sender: TObject);
begin
  { 005E1D2C: Sicherungs-Datei einlesen. Die eigentliche Einlesearbeit
    ueberlaesst die Methode an Sikoein; danach werden die Nummern-
    Globalen gesetzt, neu1 aktiviert und die Ansicht aktualisiert. }
  pagWert1.ActivePage := tabBearbeiten;
  Sikoein;
  FPersonen.Last;
  gIntWert16 := FPersonen.FieldByName('Nummer').AsInteger + 1;
  gIntWert120 := FPersonen.FieldByName('Nummer').AsInteger;
  FPersonen.First;
  if FPersonen.FieldByName('Nummer').AsInteger > 0 then
    neu1.Enabled := True;
  anzeigen;
end;

procedure TForm1.ChristlicheNamenstage1Click(Sender: TObject);
begin
  gModus := 'CHNT';
  pagWert1.ActivePage := tabBearbeiten;
  speich1;
  SchreibeNamenstageHTML(gDatenPfad + 'chnt.xml', gDatenPfad,
    DataModule2.BereiteNamenstageVor, DataModule2.LeseNamenstag);
  Form10.BereiteNamenstageVor;
  Browser(gDatenPfad + 'chnt.xml');
end;

procedure TForm1.FamGrafik1Click(Sender: TObject);
begin
  pagWert1.ActivePage := tabBearbeiten;

  aus1.Click;

  Form11.BindeDaten(DataModule2.PersonenDataSet, DataModule2.Personen6DataSet,
    DataModule2.EhenDataSet, DataModule2.Ehen2DataSet);
  Form11.Show;

end;

procedure TForm1.famblattx_daten(const APraefix: AnsiString);
var
  kommentar: string;
  kopfOptionen: TFamilienblattVerwandtenOptionen;
  lebensOptionen: TFamilienblattLebensOptionen;
  adoptivEltern: TFamilienblattAdoptivEltern;
begin
  { (005F2F6C) HTML-Datenblock einer Person fuer die Familientafel: der
    uebergebene Text ist die Rollen-Bezeichnung (z.B. '    Vater : '),
    die vor dem Namen steht; alle Detailzeilen werden in das globale
    TextFile gHtmlDatei geschrieben. Die Checkboxen von Form17
    entscheiden, welche Felder erscheinen. }
  //005F2F6F-005F2F9D: mov ecx,70 = 112 -> 225 Slots [ebp-4]..[ebp-384],
  //push ecx/ebx/esi/edi; APraefix (EDX) nach [ebp-4] mit @LStrAddRef,
  //Self nach ESI, DataModule2 nach EBX. SEH-Frame (push 5F50E6),
  //Handler 5F50E6 -> @HandleFinally.
  try
    kopfOptionen.Religion := Form17.chkBekenntnis.Checked;
    kopfOptionen.ID := Form17.chkIDs.Checked;
    kopfOptionen.Datensatznummer := Form17.chkDatensatzNr.Checked;
    kopfOptionen.Quellen := Form17.chkQuellen.Checked;
    kopfOptionen.Schreibweisen := Form17.chkAndereSchreibweisen.Checked;
    kopfOptionen.Beruf := Form17.chkBeruf.Checked;
    kopfOptionen.Hausname := Form17.chkHofname.Checked;
    SchreibeFamilienblattVerwandtenKopf(TextFile(gHtmlDatei), APraefix,
      DataModule2.LeseFamilienblattVerwandtenKopf, kopfOptionen);
    lebensOptionen.Quellen := Form17.chkQuellen.Checked;
    lebensOptionen.Taufpaten := Form17.chkTaufpaten.Checked;
    lebensOptionen.Todesursachen := Form17.chkTodesursachen.Checked;
    lebensOptionen.SterbeAlter := Form17.chkSterbeAlter.Checked;
    SchreibeFamilienblattVerwandtenLebensdaten(TextFile(gHtmlDatei),
      DataModule2.LeseFamilienblattVerwandtenLeben, lebensOptionen,
      DataModule2.BereiteFamilienblattOrtVor);
    //005F3D8F-005F3E9C: CheckBox3 (308) + Kommentar (8F0) - der
    //Memo-Text wird ueber FieldByName('kommentar') in Memo1
    //kopiert und zeilenweise mit '<BR>' geschrieben.
    kommentar := DataModule2.LeseFamilienblattVerwandtenKommentar;
    SchreibeFamilienblattVerwandtenPersonenfelder(TextFile(gHtmlDatei),
      kommentar, Form17.chkUID.Checked, Form17.chkLetzteAenderung.Checked);
    if Form17.chkTexte.Checked and
       (SichtbarerKommentar(kommentar) <> '') then
    begin
      BearbeitenFrame.memKommentar.Width := TextFrame.dbmKommentar.Width;                    //005F3D36
      BearbeitenFrame.memKommentar.Font.Size := TextFrame.dbmKommentar.Font.Size;            //005F3DF9
      BearbeitenFrame.memKommentar.Clear;                                     //005F3E06
      BearbeitenFrame.memKommentar.Lines.Text :=
        SichtbarerKommentar(kommentar);
      SchreibeFamilienblattKommentarzeilen(TextFile(gHtmlDatei),
        BearbeitenFrame.memKommentar.Lines);
    end;
    //005F3E9E-005F4B1A: Ehe-Zeilen - nur wenn der Praefix einen
    //Punkt enthaelt ('1. ...' = Generationsebene) und CheckBox12
    //(324) gesetzt ist. Table18 [140] enthaelt die Ehen.
    if (Pos('. ', APraefix) > 0) and Form17.chkEhenKinder.Checked then
      SchreibeFamilienblattVerwandtenEhen(TextFile(gHtmlDatei),
        DataModule2.BeginneFamilienblattVerwandtenEhen,
        DataModule2.LeseFamilienblattVerwandtenEhezeile,
        DataModule2.NaechsteFamilienblattVerwandtenEhe,
        DataModule2.BereiteFamilienblattOrtVor);
    //005F4B1A-005F5079: Adoptierte Eltern/Kinder aus Table31 [2A4]
    //und der abschliessende </DD></DL>-Tag.
    if DataModule2.LeseFamilienblattVerwandtenAdoptiveltern(adoptivEltern) then
    begin
      if SchreibeFamilienblattVerwandtenAdoptiveltern(TextFile(gHtmlDatei),
        adoptivEltern) then Inc(gSachZeilenZaehler);
      if SchreibeFamilienblattAdoptivkinder(TextFile(gHtmlDatei),
        DataModule2.LeseFamilienblattAdoptivkinder) then Inc(gSachZeilenZaehler);
    end;
    Writeln(TextFile(gHtmlDatei), '</DD></DL>');    //005F506A
  finally
    //005F5079-005F50F3: Frame abbauen (xor eax / 3x pop /
    //mov fs:[eax],edx), Resume-Push 5F50ED. Der Finally-Koerper
    //005F5086-005F50E5 raeumt ausschliesslich verwaltete Slots:
    //@LStrArrayClr([ebp-384],64), ([ebp-1F4],3D), ([ebp-0F8],26),
    //@LStrClr([ebp-54]), @LStrArrayClr([ebp-60],3),
    //@LStrArrayClr([ebp-50],0A), @LStrArrayClr([ebp-20],8) -
    //reines SEH-Aufraeumen, kommentarbewehrter leerer finally
    //(KONVENTION). Handler 5F50E6 -> @HandleFinally,
    //Rueckweg 5F50EB -> 005F5086, Epilog 005F50ED-005F50F3.
  end;
end;

procedure TForm1.Osterberechnung1Click(Sender: TObject);
begin
  { The calculation of the Easter date is shown in its own form. }
  gModus := 'Oster';
  pagWert1.ActivePage := tabBearbeiten;
  speich1;
  Form10.ShowModal;
end;

procedure TForm1.entfernen1Click(Sender: TObject);
var
  jpgName, bmpName, pfad: string;
begin
  { The picture of the person is removed; the file is kept with a new
    name, so that it is not lost. }
  pagWert1.ActivePage := tabBearbeiten;
  jpgName := UpperCase(SysUtils.ExtractFileName(gStrWert12));
  bmpName := UpperCase(SysUtils.ExtractFileName(gStrWert14));
  aus1.Click;
  pfad := gDatenPfad + 'bilder\';  // B3.3: Datenpfad statt EXE-Ordner

  { B4.3: Dateipruefung, Archivname und Loeschen liegen im Service. }
  if TBildService.DateiVorhanden(pfad + jpgName) then
  begin
    BearbeitenFrame.imgPersonenbild.Picture.SaveToFile(pfad + TBildService.ArchivName(jpgName));
    TBildService.LoescheBild(pfad + jpgName);
  end;

  if TBildService.DateiVorhanden(pfad + bmpName) then
  begin
    BearbeitenFrame.imgPersonenbild.Picture.SaveToFile(pfad + TBildService.ArchivName(bmpName));
    TBildService.LoescheBild(pfad + bmpName);
  end;

  anzeigen;
end;

procedure TForm1.Listenaktualisieren1Click(Sender: TObject);
var
  nummer: Longint;
begin
  { The lists are rebuilt; the person that was shown is shown again
    afterwards. }
  pagWert1.ActivePage := tabBearbeiten;
  nummer := FPersonen.FieldByName('Nummer').AsInteger;
  aus1.Click;
  try
    Screen.Cursor := crHourGlass;
    BearbeitenFrame.lblWert19.Show;
    listen_akt;
    BearbeitenFrame.lblWert19.Visible := False;
  finally
    Screen.Cursor := crDefault;
  end;
  FPersonen.Last;
  FPersonen.First;
  DataModule2.Suche(FPersonen, [nummer]);
  anzeigen;
end;

procedure TForm1.einfgen1Click(Sender: TObject);
var
  nummer: Integer;
  datei, name, pfad: string;
  i: Integer;
  verhaeltnis: Double;
begin
  { A picture is inserted for the person.  It is stored under the name of
    the number of the person and a letter.

    The original counts the letters from the character 61 on; the pictures
    that are already in the database use the letters 'a' to 'z' (see
    anzeigen). }
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  nummer := FPersonen.FieldByName('Nummer').AsInteger;
  OpenPictureDialog1.FilterIndex := 2;
  pfad := TBildService.BildOrdner(gDatenPfad);  // B3.3: Datenpfad statt EXE-Ordner
  { B3.4: the dialog opens in the picture directory without changing the
    process working directory. All subsequent file names are absolute. }
  OpenPictureDialog1.InitialDir := pfad;
  if OpenPictureDialog1.Execute then
  begin
    datei := OpenPictureDialog1.FileName;
    name := UpperCase(SysUtils.ExtractFileName(datei));

    { B4.3: der Service sucht den freien Buchstaben; der historische
      Zaehler ab Chr(61) bleibt unveraendert (siehe Kommentar oben). }
    if UpperCase(SysUtils.ExtractFileExt(datei)) = '.JPG' then
    begin
      BearbeitenFrame.imgPersonenbild.Picture.LoadFromFile(datei);
      i := TBildService.FreierBuchstabe(gDatenPfad, nummer, '.jpg');
      if i >= 0 then
        BearbeitenFrame.imgPersonenbild.Picture.SaveToFile(pfad + 'b' + IntToStr(nummer) +
          Chr(i + 61) + '.jpg');
    end
    else if UpperCase(SysUtils.ExtractFileExt(datei)) = '.BMP' then
    begin
      BearbeitenFrame.imgPersonenbild.Picture.LoadFromFile(datei);
      i := TBildService.FreierBuchstabe(gDatenPfad, nummer, '.bmp');
      if i >= 0 then
        BearbeitenFrame.imgPersonenbild.Picture.SaveToFile(pfad + 'b' + IntToStr(nummer) +
          Chr(i + 61) + '.bmp');
    end;
    TBildService.LoescheBild(pfad + name);
  end;
  BearbeitenFrame.updWert1.Visible := True;

  { The picture is scaled to the height of the image control. }
  if BearbeitenFrame.imgPersonenbild.Picture.Graphic is TJPEGImage then
  begin
    verhaeltnis := BearbeitenFrame.imgPersonenbild.Height * 1.0 / BearbeitenFrame.imgPersonenbild.Picture.Graphic.Height;
    BearbeitenFrame.imgPersonenbild.Width := Round(BearbeitenFrame.imgPersonenbild.Picture.Graphic.Width * verhaeltnis);
  end;
  if BearbeitenFrame.imgPersonenbild.Picture.Graphic is TBitmap then
  begin
    verhaeltnis := BearbeitenFrame.imgPersonenbild.Height * 1.0 / BearbeitenFrame.imgPersonenbild.Picture.Graphic.Height;
    BearbeitenFrame.imgPersonenbild.Width := Round(BearbeitenFrame.imgPersonenbild.Picture.Graphic.Width * verhaeltnis);
  end;
end;

procedure TForm1.UpDown1Click(Sender: TObject; AButton: TUDBtnType);
var
  z: Char;
  faktor: Extended;
  jpgneu, bmpneu, jpgalt, bmpalt: AnsiString;
begin
  //005FAC9C: Bild der Person mit UpDown durchblaettern. AButton
  //entscheidet die Richtung (0 = vor, 1 = zurueck).
  z := Chr(gIntWert129);
  { B4.3: Pfad/Namensbildung und Dateipruefung liegen im Service. }
  if Ord(AButton) = 0 then
    if TBildService.DateiVorhanden(TBildService.BildDatei(gDatenPfad,
       FPersonen.FieldByName('Nummer').AsInteger, Chr(Ord(z) + 1), '.jpg')) then
      gIntWert129 := gIntWert129 + 1;
  if Ord(AButton) = 1 then
    if gIntWert129 > Ord('a') then
      gIntWert129 := gIntWert129 - 1;

  jpgneu := TBildService.BildDatei(gDatenPfad,
    FPersonen.FieldByName('Nummer').AsInteger, Chr(gIntWert129), '.jpg');
  bmpneu := TBildService.BildDatei(gDatenPfad,
    FPersonen.FieldByName('Nummer').AsInteger, Chr(gIntWert129), '.bmp');
  jpgalt := TBildService.BildDatei(gDatenPfad,
    FPersonen.FieldByName('Nummer').AsInteger, z, '.jpg');
  bmpalt := TBildService.BildDatei(gDatenPfad,
    FPersonen.FieldByName('Nummer').AsInteger, z, '.bmp');

  if TBildService.DateiVorhanden(jpgneu) then
  begin
    BearbeitenFrame.imgPersonenbild.Picture.LoadFromFile(jpgneu);
    gStrWert12 := jpgneu;
    if BearbeitenFrame.imgPersonenbild.Picture.Graphic is TJPEGImage then
    begin
      { fdivrp des Originals rechnet Image1.Height / Graphic.Height. }
      faktor := BearbeitenFrame.imgPersonenbild.Height / BearbeitenFrame.imgPersonenbild.Picture.Graphic.Height;
      BearbeitenFrame.imgPersonenbild.Width := Round(BearbeitenFrame.imgPersonenbild.Picture.Graphic.Width * faktor);
    end;
  end
  else
  begin
    if TBildService.DateiVorhanden(jpgalt) then
    begin
      BearbeitenFrame.imgPersonenbild.Picture.LoadFromFile(jpgalt);
      gStrWert12 := jpgalt;
    end
    else
    begin
      gStrWert14 := bmpalt;
    end;
  end;
  ActiveControl := BearbeitenFrame.cmbWert4;
end;

procedure TForm1.FamblHTML;
var
  startNr: Integer;                            //edi
  dateiName, textPuffer, filterText: AnsiString; //[ebp-0C]/[-60]/[-5C]
  vaterNr, mutterNr, kindNr, kindNr2, gridZeile, gridNummer: Integer;
  hatKindUeberschrift: Boolean;
  elternEhe: TFamilienblattEheDaten;
  adoptivEltern: TFamilienblattAdoptivEltern;
  kopfOptionen: TFamilienblattKopfOptionen;
  lebensOptionen: TFamilienblattLebensOptionen;
begin
  BeginneProgrammarbeit;
  { (005F53E4..005F9A19) Familienblatt als HTML-Datei erzeugen:
    die Startperson und ihre Verwandten werden in eine Textdatei
    'fambl.htm' geschrieben und danach im Webbrowser angezeigt.
    Der Frame hat 212 verwaltete Slots, Handler 005F9A09; der
    finally-Koerper raeumt nur Strings -> leerer finally. }
  try
    //005F540F-005F5425: Startnummer und Table1-Index zuruecksetzen.
    startNr := FPersonen.FieldByName('Nummer').AsInteger;   //005F5419 (edi)
    kindNr := 1;                                      //005F55EB ([ebp-24])
    DataModule2.Sortiere(FPersonen, soStandard);              //005F5425
    //005F542A-005F54EE: Jahresfilter, wenn gJahresFilter > 1.
    if gJahresFilter > 1 then                       //005F5431
    begin
      filterText := jahrFilterText(gJahresFilter);    //005F5469 (@LStrCatN 4)
      FPersonen.Filter := filterText;          //005F5478 ([ecx+198])
      FPersonen.Filtered := True;           //005F5487 ([ecx+190])
      FPersonen6.Filter := filterText;          //005F54D1
      FPersonen6.Filtered := True;           //005F54E3
      BearbeitenFrame.dbtNummer.Color := $FFFF;                       //005F54F4 (0FFFF)
    end;
    //005F54F9-005F550A: Startperson in Table1 suchen.
    DataModule2.Suche(FPersonen, [startNr]);           //005F550A
    //005F550F-005F553B: Titel-Tabelle (530) mit Index 'tit'.
    FGedcomQuellenTitel.Open;                        //005F5517
    DataModule2.Sortiere(FGedcomQuellenTitel, soTitel);          //005F5529
    FGedcomQuellenTitel.First;                       //005F5536
    //005F553B-005F55B1: Form10-Schaltflaechen umschalten.
    Form10.BereiteFamilienblattHTMLVor;            //005F554A-005F55AE
    //005F55B3-005F55D5: Nummernpfad um die Startnummer ergaenzern.
    textPuffer := AHNHelpers.Zahl6(FPersonen.FieldByName('Nummer').AsInteger); //005F55C3 ([ebp-58])
    gStrTextWert114 := textPuffer + '*';                     //005F55D5 (@LStrCat3)
    //005F55DA-005F55E6: Registerkarte 2 und Ausgabe-Datei.
    pagWert1.ActivePage := tabBearbeiten;            //005F55E6
    dateiName := gDatenPfad + 'fambl.htm';           //005F5600 ([ebp-5C])
    //005F5605-005F561C: Datei anlegen (Original: globaler
    //TTextRec 02536960).
    AssignFile(TextFile(gHtmlDatei), dateiName);                           //005F560D (@Assign)
    Rewrite(TextFile(gHtmlDatei));                                      //005F5617 (@RewritText)
    //005F5621-005F56DA: HTML-Kopf schreiben.
    SchreibeFamilienblattDokumentKopf(TextFile(gHtmlDatei), gDatenPfad);
    kopfOptionen.ID := Form17.chkIDs.Checked;
    kopfOptionen.Religion := Form17.chkBekenntnis.Checked;
    kopfOptionen.Beruf := Form17.chkBeruf.Checked;
    kopfOptionen.Hausname := Form17.chkHofname.Checked;
    kopfOptionen.Datensatznummer := Form17.chkDatensatzNr.Checked;
    SchreibeFamilienblattPersonKopf(TextFile(gHtmlDatei), startNr,
      DataModule2.LeseFamilienblattPersonKopf, kopfOptionen);
    //005F5AEF-005F5C19: Quelle (5FC) und Schreibweisen (5BC).
    SchreibeFamilienblattPersonZusatz(TextFile(gHtmlDatei),
      DataModule2.LeseFamilienblattPersonZusatz, Form17.chkQuellen.Checked,
      Form17.chkAndereSchreibweisen.Checked);
    //005F5C19-005F5C8F: Bildpfad aufbauen
    //(gBildPfad leer -> gStrWert12 als Basis).
    //BEWUSSTE ABWEICHUNG VOM ORIGINAL (dokumentiert in Restplan.md):
    //statt ExtractFilePath(ParamStr(0)) wird gDatenPfad verwendet,
    //damit die Bilder auch beim Start aus build\ gefunden werden.
    if Trim(gBildPfad) = '' then
      gStrTextWert16 := gStrWert12;                           //005F5C3F
    gStrTextWert16 := gDatenPfad + 'Bilder\b' +
      IntToStr(startNr) + 'a.jpg';                              //005F5C8F (@LStrCatN 4)
    if (Trim(gBildPfad) <> '') and                             //005F5CA6
       (FPersonen.FieldByName('Nummer').AsInteger = StrToInt(gStrTextWert1)) then
      gStrTextWert16 := gBildPfad;                              //005F5CDB
    //005F5C98-005F5D80: Bild existiert? dann <IMG SRC=...>.
    if FileExists(gStrTextWert16) then
      WriteLn(TextFile(gHtmlDatei), '<IMG SRC="' + gStrTextWert16 +
        '" Border=1 Align=right Height=150>');                  //005F5D26/@LStrCatN
    lebensOptionen.Quellen := Form17.chkQuellen.Checked;
    lebensOptionen.Taufpaten := Form17.chkTaufpaten.Checked;
    lebensOptionen.Todesursachen := Form17.chkTodesursachen.Checked;
    lebensOptionen.SterbeAlter := Form17.chkSterbeAlter.Checked;
    SchreibeFamilienblattLebensdaten(TextFile(gHtmlDatei),
      DataModule2.LeseFamilienblattLebensdaten, lebensOptionen);
    //005F6607/005F661E: Kommentar (5B0) zeilenweise ausgeben, nur
    //bei CheckBox3 (Text(e), Offset 308).
    SchreibeFamilienblattKommentar(TextFile(gHtmlDatei),
      DataModule2.LeseFamilienblattKommentar, Form17.chkUID.Checked,
      Form17.chkLetzteAenderung.Checked, Form17.chkTexte.Checked);
    //005F6710-005F69FF: Adoption aus Table31 (2A4). Adoptivvater
    //(Av 2B0) und -mutter (Am 2B4) werden in Table17 (13C)
    //aufgesucht und als 'adoptiert von <Name> <Vorname>[, Beruf]'
    //geschrieben.
    if DataModule2.LeseFamilienblattAdoption(startNr, adoptivEltern) then
      SchreibeFamilienblattAdoption(TextFile(gHtmlDatei), adoptivEltern);
    WriteLn(TextFile(gHtmlDatei), '<BR>');                  //005F6C14 (unbedingt)
    //005F6A07-005F6C98: Vater der Startperson aus Table9 (nicht
    //Table17!) - Referenz: Table1Vater=0, daher wird nichts ausgegeben.
    if DataModule2.PositioniereFamilienblattStartElternteil(True) then
      famblattx_daten('    Vater : ');                   //005F6C98
    //005F6C9D-005F74E5: Eheschliessungen des Vaters aus
    //Table10 (0A4, Index 'num'); 'oo (S) ', 'oo (K) ', 'oo ',
    //'o-o ' und 'o|o ' mit Datum/Ort und Quellen in '[...]'.
    if DataModule2.LeseFamilienblattElternEhe(elternEhe) then
      SchreibeFamilienblattElternEhe(TextFile(gHtmlDatei), elternEhe,
        Form17.chkQuellen.Checked);
    //005F74C1-005F7534: Mutter der Startperson (Referenz: Table1Mutter=0)
    if DataModule2.PositioniereFamilienblattStartElternteil(False) then
      famblattx_daten('    Mutter: ');                   //005F7534
    //005F7539-005F94B0: Ehen der Startperson aus Table5 (MRG.DB,
    //MasterFields 'Nummer' an Table1). Pro Ehe: <hr>, Ehezeilen,
    //Ehepartner (Referenz DS 2 UTE Comp), dessen Vater (DS 3) und
    //Mutter (DS 4), danach die ehelichen Kinder aus Table7.
    FPersonen6.First;                            //005F7539
    FEhen.Open;                             //entspr. 005F836E
    DataModule2.Sortiere(FEhen, soNummer);
    FEhen.First;
    if FEhen.RecordCount > 0 then
    while not FEhen.Eof do
    begin
      gStrTextWert114 := gStrTextWert114 + IntToStr(FEhen.FieldByName('Epnum').AsInteger) + '*'; //005F7570
      WriteLn(TextFile(gHtmlDatei), '<hr>');             //005F75B7
      SchreibeFamilienblattEhe(TextFile(gHtmlDatei),
        DataModule2.LeseFamilienblattEhe, Form17.chkQuellen.Checked,
        Form17.chkTrauzeugen.Checked);
      //005F8313/005F8361: Ehepartner mit leerem Praefix
      FPersonen6.First;
      if DataModule2.Suche(FPersonen6, [FEhen.FieldByName('Epnum').AsInteger]) then
      begin
        vaterNr := FPersonen6.FieldByName('Vater').AsInteger;     //[ebp-2C]
        mutterNr := FPersonen6.FieldByName('Mutter').AsInteger;   //[ebp-30]
        famblattx_daten('');                              //005F8361
        //005F871E/005F8797: Vater des Ehepartners (DS 3)
        if vaterNr > 0 then
        begin
          FPersonen6.First;
          if DataModule2.Suche(FPersonen6, [vaterNr]) then
            famblattx_daten('    Vater : ');              //005F8797
        end;
        //005F8F7C/005F8FF5: Mutter des Ehepartners (DS 4)
        if mutterNr > 0 then
        begin
          FPersonen6.First;
          if DataModule2.Suche(FPersonen6, [mutterNr]) then
            famblattx_daten('    Mutter: ');              //005F8FF5
        end;
      end;
      //005F8FFA-005F94B0: eheliche Kinder aus Table7. Die
      //Ueberschriften erscheinen nur beim ersten Treffer (edi=1),
      //in der Referenz gibt es keine Kinder -> keine Ueberschrift.
      FPersonen4.Open;                            //vor First (VCL-Bereich 004F....)
      FPersonen4.First;
      hatKindUeberschrift := False;                      //edi=1 (005F9007)
      if UpperCase(FPersonen.FieldByName('Geschlecht').AsString) = 'M' then
      begin
        while not FPersonen4.Eof do
        begin
          if (FPersonen4.FieldByName('Mutter').AsInteger = FEhen.FieldByName('Epnum').AsInteger) and
             DataModule2.Suche(FPersonen6, [FPersonen4.FieldByName('Nummer').AsInteger]) then
          begin
            if not hatKindUeberschrift then
            begin
              WriteLn(TextFile(gHtmlDatei), '<BR>');
              WriteLn(TextFile(gHtmlDatei), '<emp>Kind(er): </emp>');        //005F90BB
              WriteLn(TextFile(gHtmlDatei), '<BR>');
              hatKindUeberschrift := True;                 //inc edi (005F90ED)
            end;
            if Form17.chkBilderKinder.Checked and FileExists(gStrTextWert16) then
              WriteLn(TextFile(gHtmlDatei), '<IMG SRC="' + gStrTextWert16 +
                '" Border=1 Align=right Height=100>');    //005F9195
            famblattx_daten('          ' + IntToStr(kindNr) + '. ');         //005F91FA
            Inc(kindNr);
          end;
          FPersonen4.Next;
        end;
      end
      else if UpperCase(FPersonen.FieldByName('Geschlecht').AsString) = 'W' then
      begin
        while not FPersonen4.Eof do
        begin
          if (FPersonen4.FieldByName('Vater').AsInteger = FEhen.FieldByName('Epnum').AsInteger) and
             DataModule2.Suche(FPersonen6, [FPersonen4.FieldByName('Nummer').AsInteger]) then
          begin
            if not hatKindUeberschrift then
            begin
              WriteLn(TextFile(gHtmlDatei), '<BR>');
              WriteLn(TextFile(gHtmlDatei), 'Kinder: ');   //005F92ED
              WriteLn(TextFile(gHtmlDatei), '<BR>');
              hatKindUeberschrift := True;                 //inc edi (005F931F)
            end;
            if Form17.chkBilderKinder.Checked and FileExists(gStrTextWert16) then
              WriteLn(TextFile(gHtmlDatei), '<IMG SRC="' + gStrTextWert16 +
                '" Border=1 Align=right Height=100>');    //005F93C7
            famblattx_daten('          ' + IntToStr(kindNr) + '. ');         //005F942C
            Inc(kindNr);
          end;
          FPersonen4.Next;
        end;
      end;
      WriteLn(TextFile(gHtmlDatei), ' ');                //005F9467
      FEhen.Next;
    end;
    //005F94B0-005F9865: uneheliche Kinder aus StringGrid2. Die
    //Ueberschrift kommt nur vor, wenn eine Zeile mit leerer Spalte 5
    //existiert (Referenz: nicht der Fall).
    if KinderZustand.Sprungdaten.Nummer(0, gridNummer) then
    begin
      for gridZeile := 0 to BearbeitenFrame.grdKinder.RowCount - 1 do
        if KinderZustand.Sprungdaten.Nummer(gridZeile, gridNummer) and
           (Trim(BearbeitenFrame.grdKinder.Cells[5, gridZeile]) = '') then
        begin
          WriteLn(TextFile(gHtmlDatei), '<BR>');
          WriteLn(TextFile(gHtmlDatei), '---------------------------<BR>');  //005F954E
          WriteLn(TextFile(gHtmlDatei), 'Nichteheliche(s) Kind(er): ');      //005F9567
          WriteLn(TextFile(gHtmlDatei), '<BR>');
          Break;
        end;
      DataModule2.Sortiere(FPersonen6, soStandard);
      for gridZeile := 0 to BearbeitenFrame.grdKinder.RowCount - 1 do
        if KinderZustand.Sprungdaten.Nummer(gridZeile, gridNummer) and
           (Trim(BearbeitenFrame.grdKinder.Cells[5, gridZeile]) = '') then
          if DataModule2.Suche(FPersonen6, [gridNummer]) then
          begin
            if Form17.chkBilderKinder.Checked and FileExists(gStrTextWert16) then
              WriteLn(TextFile(gHtmlDatei), '<IMG SRC="' + gStrTextWert16 +
                '" Border=1 Align=right Height=100>');    //005F96FF
            famblattx_daten('          ' + IntToStr(kindNr) + '. ');         //005F9764
            if UpperCase(FPersonen.FieldByName('Geschlecht').AsString) = 'M' then
            begin
              if FPersonen6.FieldByName('Mutter').AsInteger > 0 then
              begin
                kindNr2 := FPersonen6.FieldByName('Mutter').AsInteger;
                DataModule2.Suche(FPersonen6, [kindNr2]);
                famblattx_daten('          Mutter: ');      //005F97DD
              end;
            end
            else if UpperCase(FPersonen.FieldByName('Geschlecht').AsString) = 'W' then
            begin
              if FPersonen6.FieldByName('Vater').AsInteger > 0 then
              begin
                kindNr2 := FPersonen6.FieldByName('Vater').AsInteger;
                DataModule2.Suche(FPersonen6, [kindNr2]);
                famblattx_daten('          Vater: ');       //005F9856
              end;
            end;
            Inc(kindNr);
          end;
    end;
    //005F9868-005F991D: HTML-Fuss und Datei schliessen.
    SchreibeFamilienblattDokumentFuss(TextFile(gHtmlDatei), DateToStr(Now));
    CloseFile(TextFile(gHtmlDatei));                                        //005F9918 (@Close)
    //005F9922-005F9954: Titel und Browser anzeigen.
    Form10.Caption := 'Familienblatt';                   //005F992E
    Browser(gDatenPfad + 'fambl.htm');                //005F9954
    //005F9959-005F9A08: aeusserer Frame raeumt nur verwaltete
    //Slots - gemaess KONVENTION als leerer finally
    //dokumentiert (Handler 005F9A09 -> @HandleFinally,
    //Resume 005F9A0E -> 005F9966).
  finally
    //005F9966-005F9A08: nur verwaltete Slots (@LStrArrayClr/
    //@LStrClr) - gemaess KONVENTION als leerer finally
    //dokumentiert. Handler 005F9A09 -> @HandleFinally,
    //Resume 005F9A0E -> 005F9966.
    BeendeProgrammarbeit;
  end;
end;

procedure TForm1.allePersonen1Click(Sender: TObject);
begin
  AllePersonenNamenslisteDruckbefehlAusfuehren;
end;

procedure TForm1.Probandenname1Click(Sender: TObject);
begin
  ProbandennameDruckbefehlAusfuehren(BearbeitenFrame.cmbWert4.Text);
end;

procedure TForm1.StringGrid2RowMoved(Sender: TObject; FromIndex, ToIndex: Longint);
var
  i: Integer;
begin
  { The order of the children was changed: the new order is written into
    the index fields of the table. }
  if KinderZustand.Beziehungen.ZusatzKinder then
  begin
    kinderanz;
    Exit;
  end;
  for i := 0 to BearbeitenFrame.grdKinder.RowCount - 1 do
    if kbAdoptiert in KinderZustand.Beziehungen.Beziehungen(i) then
    begin
      kinderanz;
      Exit;
    end;
  if not KinderZustand.Sprungdaten.Verschiebe(FromIndex, ToIndex) then
    Exit;
  KinderZustand.Beziehungen.Verschiebe(FromIndex, ToIndex);
  DataModule2.SpeichereKinderreihenfolge(
    KinderZustand.Sprungdaten, BearbeitenFrame.grdKinder.RowCount);
  kinderanz;
end;

procedure TForm1.frbestimmtenOrt1Click(Sender: TObject);
begin
  NamenslisteOrtDruckbefehlAusfuehren;
end;

procedure TForm1.Browser1Click;
begin
  Browser('c:\programme\xml\heri1\karteik.xml');

end;

procedure TForm1.MerkeVertikaleMetrik(AControl: TControl;
  AElternHoehe, AElternBreite: Integer);
var
  Metrik: TVertikaleSteuerungsMetrik;
  I, SpaltenAnzahl: Integer;
begin
  if (AControl = nil) or (FVertikaleMetriken = nil) then Exit;
  Metrik := TVertikaleSteuerungsMetrik.Create;
  Metrik.Steuerelement := AControl;
  Metrik.ElternHoehe := AElternHoehe;
  Metrik.ElternBreite := AElternBreite;
  Metrik.Links := AControl.Left;
  Metrik.Oben := AControl.Top;
  Metrik.Hoehe := AControl.Height;
  Metrik.Breite := AControl.Width;
  Metrik.FontHoehe := LeseFontHoehe(AControl);
  Metrik.RasterZeilenhoehe := LeseRasterZeilenhoehe(AControl);
  Metrik.ComboItemHoehe := LeseComboItemHoehe(AControl);
  Metrik.TitelFontHoehe := 0;
  if AControl is TDBGrid then
  begin
    Metrik.TitelFontHoehe := TDBGrid(AControl).TitleFont.Height;
    SpaltenAnzahl := TDBGrid(AControl).Columns.Count;
    SetLength(Metrik.GridSpaltenbreiten, SpaltenAnzahl);
    for I := 0 to SpaltenAnzahl - 1 do
      Metrik.GridSpaltenbreiten[I] :=
        TDBGrid(AControl).Columns.Items[I].Width;
  end;
  if AControl is TStringGrid then
  begin
    SpaltenAnzahl := TStringGrid(AControl).ColCount;
    SetLength(Metrik.GridSpaltenbreiten, SpaltenAnzahl);
    for I := 0 to SpaltenAnzahl - 1 do
      Metrik.GridSpaltenbreiten[I] := TStringGrid(AControl).ColWidths[I];
  end;
  FVertikaleMetriken.Add(Metrik);
end;

procedure TForm1.ErfasseVertikaleMetriken(AParent: TWinControl);
var
  I: Integer;
  Control: TControl;
begin
  if AParent = nil then Exit;
  for I := 0 to AParent.ControlCount - 1 do
  begin
    Control := AParent.Controls[I];
    MerkeVertikaleMetrik(Control, AParent.ClientHeight, AParent.ClientWidth);
    if Control is TWinControl then
      ErfasseVertikaleMetriken(TWinControl(Control));
  end;
end;

procedure TForm1.SkaliereVertikaleMetriken;
var
  I, J, SkalierteHoehe, SkalierterOben, UntererRand, SkalierteLinks,
    RechterRand, SkalierteBreite, SkalierteSpaltenbreite,
    SkalierteComboItemHoehe: Integer;
  Faktor, HorizontalFaktor, SpaltenFaktor, BreitenFaktor: Double;
  Metrik: TVertikaleSteuerungsMetrik;
  Control: TControl;
  HoeheSkalieren, BreiteSkalieren: Boolean;
  SkalierteRasterZeilenhoehe: Integer;

  function IstDetailsSteuerelement(AControl: TControl): Boolean;
  var
    Parent: TWinControl;
  begin
    Result := False;
    Parent := AControl.Parent;
    while Parent <> nil do
    begin
      if Parent = DetailsFrame then
      begin
        Result := True;
        Exit;
      end;
      Parent := Parent.Parent;
    end;
  end;

begin
  if FVertikaleMetriken = nil then Exit;
  { Apply absolute template metrics: four times the frame height doubles scale. }
  Faktor := VertikaleSkalierung;

  for I := 0 to FVertikaleMetriken.Count - 1 do
  begin
    Metrik := TVertikaleSteuerungsMetrik(FVertikaleMetriken[I]);
    Control := Metrik.Steuerelement;
    if Control = nil then Continue;
    if IstDetailsSteuerelement(Control) then
    begin
      if DetailsFrame.Parent = nil then Continue;
      if not DetailsFrame.Parent.HandleAllocated then Continue;
    end;
    SkalierteHoehe := Round(Metrik.FontHoehe * Faktor);
    if (Metrik.FontHoehe <> 0) and
      (LeseFontHoehe(Control) <> SkalierteHoehe) then
      SetzeFontHoehe(Control, SkalierteHoehe);
    if Metrik.ComboItemHoehe > 0 then
    begin
      if Control is TCodeComboBox then
        SkalierteComboItemHoehe := Round(Metrik.Hoehe * Faktor) -
          (Metrik.Hoehe - Metrik.ComboItemHoehe)
      else
        SkalierteComboItemHoehe := Round(Metrik.ComboItemHoehe * Faktor);
      if SkalierteComboItemHoehe < 1 then SkalierteComboItemHoehe := 1;
      if LeseComboItemHoehe(Control) <> SkalierteComboItemHoehe then
        SetzeComboItemHoehe(Control, SkalierteComboItemHoehe);
    end;
    if Metrik.RasterZeilenhoehe > 0 then
    begin
      SkalierteRasterZeilenhoehe := Round(Metrik.RasterZeilenhoehe * Faktor);
      if LeseRasterZeilenhoehe(Control) <> SkalierteRasterZeilenhoehe then
        SetzeRasterZeilenhoehe(Control, SkalierteRasterZeilenhoehe);
    end;
    HorizontalFaktor := Faktor;
    if (Control.Parent <> nil) and IstDetailsSteuerelement(Control) and
      (FDetailsBasisBreite > 0) then
      { Details keeps its DFM two-column layout across the available width. }
      HorizontalFaktor := DetailsFrame.ClientWidth / FDetailsBasisBreite;
    SpaltenFaktor := HorizontalFaktor;
    if Metrik.Breite > 0 then
    begin
      BreitenFaktor := Control.Width / Metrik.Breite;
      if BreitenFaktor > SpaltenFaktor then
        SpaltenFaktor := BreitenFaktor;
    end;
    if Control is TDBGrid then
    begin
      if Metrik.TitelFontHoehe <> 0 then
      begin
        SkalierteHoehe := Round(Metrik.TitelFontHoehe * Faktor);
        if TDBGrid(Control).TitleFont.Height <> SkalierteHoehe then
          TDBGrid(Control).TitleFont.Height := SkalierteHoehe;
      end;
      for J := 0 to High(Metrik.GridSpaltenbreiten) do
        if J < TDBGrid(Control).Columns.Count then
        begin
          SkalierteSpaltenbreite :=
            Round(Metrik.GridSpaltenbreiten[J] * SpaltenFaktor);
          if TDBGrid(Control).Columns.Items[J].Width <>
            SkalierteSpaltenbreite then
            TDBGrid(Control).Columns.Items[J].Width :=
              SkalierteSpaltenbreite;
        end;
    end;
    if Control is TStringGrid then
      for J := 0 to High(Metrik.GridSpaltenbreiten) do
        if J < TStringGrid(Control).ColCount then
        begin
          SkalierteSpaltenbreite :=
            Round(Metrik.GridSpaltenbreiten[J] * SpaltenFaktor);
          if TStringGrid(Control).ColWidths[J] <> SkalierteSpaltenbreite then
            TStringGrid(Control).ColWidths[J] := SkalierteSpaltenbreite;
        end;

    if Control.Parent = nil then Continue;
    case Control.Align of
      alClient:
        Continue;
      alLeft, alRight:
        begin
          BreiteSkalieren := not
            ((Control is TLabel) and TLabel(Control).AutoSize);
          if BreiteSkalieren then
          begin
            SkalierteBreite := Round(Metrik.Breite * HorizontalFaktor);
            if SkalierteBreite < 1 then SkalierteBreite := 1;
            if Control.Width <> SkalierteBreite then
              Control.Width := SkalierteBreite;
          end;
          Continue;
        end;
      alTop, alBottom:
        begin
          HoeheSkalieren := not
            ((Control is TLabel) and TLabel(Control).AutoSize);
          if HoeheSkalieren then
          begin
            SkalierteHoehe := Round(Metrik.Hoehe * Faktor);
            if SkalierteHoehe < 1 then SkalierteHoehe := 1;
            if Control.Height <> SkalierteHoehe then
              Control.Height := SkalierteHoehe;
          end;
          Continue;
        end;
    end;

    SkalierteLinks := Round(Metrik.Links * HorizontalFaktor);
    SkalierterOben := Round(Metrik.Oben * Faktor);
    SkalierteBreite := Round(Metrik.Breite * HorizontalFaktor);
    SkalierteHoehe := Round(Metrik.Hoehe * Faktor);
    if SkalierteBreite < 1 then SkalierteBreite := 1;
    if SkalierteHoehe < 1 then SkalierteHoehe := 1;
    BreiteSkalieren := not
      ((Control is TLabel) and TLabel(Control).AutoSize);
    HoeheSkalieren := not ((Control is TLabel) and TLabel(Control).AutoSize);
    if not BreiteSkalieren then
      SkalierteBreite := Control.Width;
    if not HoeheSkalieren then
      SkalierteHoehe := Control.Height;

    if akRight in Control.Anchors then
    begin
      RechterRand := Metrik.ElternBreite - Metrik.Links - Metrik.Breite;
      if RechterRand < 0 then RechterRand := 0;
      RechterRand := Round(RechterRand * HorizontalFaktor);
      if akLeft in Control.Anchors then
      begin
        if BreiteSkalieren then
        begin
          SkalierteBreite := Control.Parent.ClientWidth -
            SkalierteLinks - RechterRand;
          if SkalierteBreite < 1 then SkalierteBreite := 1;
        end;
      end
      else
        SkalierteLinks := Control.Parent.ClientWidth -
          RechterRand - SkalierteBreite;
    end;

    if akBottom in Control.Anchors then
    begin
      UntererRand := Metrik.ElternHoehe - Metrik.Oben - Metrik.Hoehe;
      if UntererRand < 0 then UntererRand := 0;
      UntererRand := Round(UntererRand * Faktor);
      if akTop in Control.Anchors then
        SkalierteHoehe := Control.Parent.ClientHeight -
          SkalierterOben - UntererRand
      else
        SkalierterOben := Control.Parent.ClientHeight -
          UntererRand - SkalierteHoehe;
      if HoeheSkalieren and (SkalierteHoehe < 1) then
        SkalierteHoehe := 1;
    end;

    if not BreiteSkalieren then
      SkalierteBreite := Control.Width;
    if not HoeheSkalieren then
      SkalierteHoehe := Control.Height;
    if (Control.Left <> SkalierteLinks) or
      (Control.Top <> SkalierterOben) or
      (BreiteSkalieren and (Control.Width <> SkalierteBreite)) or
      (HoeheSkalieren and (Control.Height <> SkalierteHoehe)) then
      Control.SetBounds(SkalierteLinks, SkalierterOben, SkalierteBreite,
        SkalierteHoehe);
  end;
  if BearbeitenFrame <> nil then
    BearbeitenFrame.SetzeVertikaleSkalierung(Faktor);
  if (DetailsFrame <> nil) and (DetailsFrame.Parent <> nil) and
    DetailsFrame.Parent.HandleAllocated and
    (FDetailsBasisBreite > 0) then
    DetailsFrame.AktualisiereLayout(
      DetailsFrame.ClientWidth / FDetailsBasisBreite, Faktor);
end;

function TForm1.VertikaleSkalierung: Double;
const
  Ausgangshoehe = 520;
var
  ElternHoehe: Integer;
begin
  Result := 1.0;
  if BearbeitenFrame = nil then Exit;
  ElternHoehe := BearbeitenFrame.ClientHeight;
  if ElternHoehe > Ausgangshoehe then
    Result := Sqrt(ElternHoehe / Ausgangshoehe);
end;

function TForm1.ZusatzSpaltenSkalierung: Double;
const
  Ausgangsbreite = 792;
var
  BreitenFaktor: Double;
begin
  Result := VertikaleSkalierung;
  if BearbeitenFrame = nil then Exit;
  BreitenFaktor := BearbeitenFrame.ClientWidth / Ausgangsbreite;
  if BreitenFaktor < 1.0 then BreitenFaktor := 1.0;
  Result := Result / BreitenFaktor;
  if Result < 1.0 then Result := 1.0;
end;

procedure TForm1.FormResize(Sender:TObject);
begin
  { Child frames align to the page control; this updates their dynamic grids
    after the client area has been resized. }
  SkaliereVertikaleMetriken;
  gridanp;
  if (((pagWert1.ActivePage = tabBearbeiten) and
       (BearbeitenFrame.Parent <> nil) and
       BearbeitenFrame.Parent.HandleAllocated and BearbeitenFrame.HandleAllocated) or
      ((pagWert1.ActivePage = tabDetails) and
       (DetailsFrame.Parent <> nil) and DetailsFrame.Parent.HandleAllocated and
       DetailsFrame.HandleAllocated)) and
    (FVertikaleMetriken <> nil) then
    PlaneFrameRedraw;
end;

procedure TForm1.allePersonen2Click(Sender: TObject);
begin
  AllePersonenOrtslisteDruckbefehlAusfuehren;
end;

procedure TForm1.Browser(AUrl: AnsiString);
var
  s: WideString;
begin
  { The address is shown in the browser. }
  s := AUrl;
  Form10.wbBrowser.Navigate(s);
  Form10.Show;
end;

procedure TForm1.OFBDruck1Click(Sender: TObject);
begin
  { The print of the "OFB" (the family chart) is prepared. }
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  speich1;
  gModus := 'OFB';
  gListenZaehlerA := 0;
  gListenZaehlerB := 0;
  Form24.ShowModal;
  if gStrTextWert113 = 'butt1' then
    Form3.ofb2;
end;

procedure TForm1.alleBilderentfernen1Click(Sender: TObject);
begin
  { All pictures of the person are removed. }
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  gModus := 'BiLoe';
  bild_entf;
  gModus := '';
end;

procedure TForm1.FOKODateieditieren1Click(Sender: TObject);
begin
  { The FOKO file is edited. }
  FFokoMitglieder.Open;
  pagWert1.ActivePage := tabBearbeiten;
  if FFokoMitglieder.RecordCount > 1 then
  begin
    Form21.BindeDaten(FFokoMitglieder);
    Form21.ShowModal;
  end
  else
    ShowMessage('Nichts zum Editieren gefunden.');
end;

procedure TForm1.GedcomDateieinlesen1Click(Sender: TObject);
var
  nummer: Integer;
begin
  { 005FCDA0: Eine GEDCOM-Datei einlesen. Zuerst wird die aktuelle
    Person gemerkt und das "Aus"-Menu geklickt, dann laedt Form3
    (gedein_5) die Daten. Nach dem Einlesen wird ggf. die Liste
    aktualisiert, die erste Person angezeigt und die beiden
    Tabellen zur Bearbeitung geoffnet. }
  nummer := FPersonen.FieldByName('Nummer').AsInteger;
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  gIntWert15 := 2;
  Form3.gedein_5;
  DataModule2.Suche(FPersonen, [nummer]);
  if gIntWert15 <> 2 then
    listen_akt;
  FPersonen.First;
  anzeigen;
  FPersonen.Edit;
  FEhen.Edit;
end;

procedure TForm1.GedcomDateischreiben1Click(Sender: TObject);
var
  nummer, position: Integer;
  feld: string;
  zeichen: Char;
  hinweis: string;
begin
  { 005FD330: GEDCOM-Datei schreiben. Ein Komma im Vornamen wird beim
    Export in ein Leerzeichen umgewandelt und blockiert die Ausgabe nicht
    mehr. Ein "/" ist dagegen GEDCOM-Namensbegrenzer; es wird ebenfalls
    tolerant ersetzt, aber mit dem ersten Vorkommen gemeldet. }
  pagWert1.ActivePage := tabBearbeiten;
  BearbeitenFrame.lblWert19.Visible := True;
  BearbeitenFrame.lblWert19.Caption := 'Testen';
  nummer := FPersonen.FieldByName('Nummer').AsInteger;
  hinweis := '';
  FPersonen.DisableControls;
  FPersonen.First;
  while not FPersonen.Eof do
  begin
    if GedcomNamensSonderzeichen(
      FPersonen.FieldByName('Name').AsString,
      FPersonen.FieldByName('Vornamen').AsString, '/',
      feld, zeichen, position) then
    begin
      hinweis := 'Hinweis: In Person ' +
        IntToStr(FPersonen.FieldByName('Nummer').AsInteger) + ' (' +
        Trim(FPersonen.FieldByName('Name').AsString) + ', ' +
        Trim(FPersonen.FieldByName('Vornamen').AsString) + ') enth' + #228 +
        'lt ' + feld + ' ein "' + zeichen + '" an Position ' +
        IntToStr(position) + '.' + #13#10 +
        'Das Zeichen wird beim GEDCOM-Export durch ein Leerzeichen ersetzt.';
      Break;
    end;
    FPersonen.Next;
  end;
  DataModule2.Suche(FPersonen, [nummer]);
  FPersonen.EnableControls;
  BearbeitenFrame.lblWert19.Visible := False;
  if hinweis <> '' then
    ShowMessage(hinweis);
  Form26.ModalResult := 0;
  aus1.Click;
  DataModule2.Suche(FPersonen, [nummer]);
  anzeigen;
  speich1;
  if FPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  Form26.ShowModal;
  anzeigen;
  Form26.ModalResult := 2;
end;

type
  TSHFOStruct = record
    hwnd: HWND;
    wFunc: UINT;
    pFrom: PAnsiChar;
    pTo: PAnsiChar;
    fFlags: Word;
    fProgress: BOOL;
    hNameMappings: Pointer;
    lpszProgressTitle: PAnsiChar;
  end;

function SHFileOperation(var lp: TSHFOStruct): Integer; stdcall;
  external 'shell32.dll' name 'SHFileOperationA';

procedure TForm1.bild_entf;
var
  bildPfad, quellOrdner, t, dateiName, textPuffer: AnsiString;
  i: Integer;
  Dateien: TStringList;
  fname: TSHFOStruct;
begin
  //005FC794: Alle Bilddateien des Ordners Bilder in einen neu anzulegenden
  //Unterordner verschieben.
  { B3.3: the picture archive lives in the data directory. The original
    used the directory of the program file; a read-only installation must
    not receive the moved pictures. }
  bildPfad := gDatenPfad;
  quellOrdner := TBildService.BildOrdner(bildPfad);
  Dateien := TStringList.Create;
  try
    TBildService.ListeDateien(quellOrdner, '*.*', Dateien);
    if Dateien.Count < 3 then
    begin
      if gModus = 'BiLoe' then
        ShowMessage('Keine Bilder vorhanden.');
      Exit;
    end;
    textPuffer := '';
    for i := 0 to Dateien.Count - 1 do
      textPuffer := textPuffer + quellOrdner + Dateien[i] + #0;
    textPuffer := textPuffer + #0;
  finally
    Dateien.Free;
  end;
  dateiName := InputBox('', 'Ordner-Name', 'Neuer Ordner f' + #252 + 'r bisherige Bilder');
  while DirectoryExists(bildPfad + dateiName + '\') do
  begin
    ShowMessage('Ordner ' + dateiName + ' existiert bereits.' + #10 +
      'Bitte neuen Namen angeben.');
    dateiName := InputBox('', 'Ordner-Name', 'Neuer Ordner f' + #252 + 'r bisherige Bilder');
  end;
  if Trim(dateiName) = '' then
    Exit;
  t := bildPfad + dateiName + '\';
  MkDir(PChar(t));
  t := t + #0;
  FillChar(fname, SizeOf(fname), 0);
  with fname do
  begin
    hwnd := Handle;
    wFunc := 1;
    pFrom := PAnsiChar(textPuffer);
    pTo := PAnsiChar(t);
  end;
  SHFileOperation(fname);
  { B3.4: the source and target names are absolute; no CWD change needed. }
  anzeigen;
end;

procedure TForm1.bmpjpg1Click(Sender: TObject);
var
  bildPfad, fdatei: AnsiString;
begin
  //005FCC0C: Eine gewaehlte BMP-Datei nach JPEG konvertieren und im
  //Bilder-Ordner des Datenverzeichnisses ablegen.
  pagWert1.ActivePage := tabBearbeiten;
  { B3.4: no process CWD switch. The dialog starts in the picture folder
    and the JPEG is saved there under an absolute name. }
  bildPfad := gDatenPfad + 'Bilder\';
  OpenPictureDialog1.InitialDir := bildPfad;
  OpenPictureDialog1.FilterIndex := 1;
  fdatei := '';
  if OpenPictureDialog1.Execute then
    fdatei := UpperCase(OpenPictureDialog1.FileName);
  if ExtractFileExt(fdatei) = '.BMP' then
    TBildService.UebernehmeEinzelBmp(fdatei, bildPfad);
end;

procedure TForm1.inyTafelerstellen1Click(Sender: TObject);
begin
  { The "Tiny-Tafel" (the small family chart) is created. }
  pagWert1.ActivePage := tabBearbeiten;
  if FPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  speich1;
  gStrWert1 := 'Tiny-Tafel';
  gUntertitel := '';
  gModus := 'Tiny';
  Form22.BindeDaten(DataModule2.AusgabeZeilenDataSet, DataModule2.Ehen3DataSet,
    DataModule2.Personen6DataSet);
  Form22.Show;
  DataModule2.Sortiere(FPersonen6, soStandard);
end;

procedure TForm1.Familienblatt2Click(Sender: TObject);
begin
  FamilienblattDruckbefehlAusfuehren;
end;

procedure TForm1.Grafik1Click(Sender: TObject);
begin
  { The chart of the ancestors (the second one) is shown. }
  speich1;
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  if FPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  if (FPersonen.FieldByName('Vater').AsInteger = 0) and
     (FPersonen.FieldByName('Mutter').AsInteger = 0) then
  begin
    ShowMessage('Keine Vorfahren gefunden.');
    Exit;
  end;
  gModus := 'Vorgr2';
  gAktivesFormular := Form13;
  gIntWert121 := 0;
  Form12.Caption := 'Vorfahren-Grafik vert.';
  Form12.ShowModal;
  anzeigen;
end;

procedure TForm1.GrafikFaecherClick(Sender: TObject);
var
  AlteGenerationen, AltesAbbruchFlag: Integer;
  AlterModus: AnsiString;
  AltesFormular: TForm;
  Gestartet: Boolean;
begin
  speich1;
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  if FPersonen.IsEmpty then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  AlterModus := gModus;
  AltesFormular := gAktivesFormular;
  AltesAbbruchFlag := gIntWert121;
  gModus := 'VorgrFaecher';
  gAktivesFormular := Form13;
  gIntWert121 := 0;
  Form12.Caption := 'Vorfahren-F' + #228 + 'cherdiagramm';
  AlteGenerationen := Form12.SpinEdit1.Value;
  Gestartet := False;
  try
    Form12.SpinEdit1.Value := 6;
    Gestartet := Form12.ShowModal = mrOk;
  finally
    Form12.SpinEdit1.Value := AlteGenerationen;
    if not Gestartet then
    begin
      gModus := AlterModus;
      gAktivesFormular := AltesFormular;
      gIntWert121 := AltesAbbruchFlag;
      if Form13.Visible then Form13.pntGrafik.Invalidate;
    end;
  end;
  anzeigen;
end;

procedure TForm1.Grafikneu1Click(Sender: TObject);
var
  personNummer: Integer;
begin
  { The chart of the descendants (the second one) is shown. }
  personNummer := FPersonen.FieldByName('Nummer').AsInteger;
  speich1;
  pagWert1.ActivePage := tabBearbeiten;
  Form13.btnSymmetrie.Visible := False;
  aus1.Click;
  if FPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  if Trim(BearbeitenFrame.grdKinder.Cells[1, 0]) = '' then
  begin
    ShowMessage('Keine Nachfahren gefunden.');
    Exit;
  end;
  gModus := 'Nachgr2';
  Form12.Caption := 'Nachfahren-Grafik vert.';
  Form12.ShowModal;
  DataModule2.Suche(FPersonen, [personNummer]);
  anzeigen;
end;

procedure TForm1.Liste1Click(Sender: TObject);
begin
  { The list of the descendants ("Nachkommen") is shown. }
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  gModus := 'Nach';
  gListenZaehlerA := 0;
  gListenZaehlerB := 0;
  Listen;
end;

procedure TForm1.FOKODateierstellen1Click(Sender: TObject);
begin
  { The file of the FOKO is written again. }
  speich1;
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  FFokoMitglieder.Open;
  if MessageDlg('Bestehende FOKO-Datei wird ' + #252 + 'berschrieben. Dennoch weiter ?',
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    FFokoAbkuerzungen.Open;
    Form20.bbtFertigClick(Sender);
  end;
end;

procedure TForm1.showpreview(Page: Integer);
begin
  //005FBD5C: Vorschau: aktive Seite in Form16 melden und Form16 anzeigen.
  gSeitenZahl := Page;
  DruckvorschauForm.SetzeSeitenanzahl(Page);
  DruckvorschauForm.VorschauSeite := Page;
  DruckvorschauForm.Show;
end;

procedure TForm1.GlobaleSuche1Click(Sender: TObject);
var
  f: TForm18;
begin
  //005FBD98: Start der globalen Suche: Register "Suche" aktivieren,
  //Auswahl aufheben, Daten speichern und das Suchformular modal zeigen.
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  speich1;
  DruckvorschauForm.sbtWert6.Visible := False;
  if FPersonen.RecordCount <= 1 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  gModus := 'Over';
    f := TForm18.Create(Self);
    Form18 := f;
    Form18.BindeDaten(DataModule2.WeiterePersonenDataSet,
      DataModule2.Personen6DataSet, DataModule2.Ehen2DataSet,
      DataModule2.Ehen3DataSet, DataModule2.VorfahrenDataSet);
    Form18.ShowModal;
  Form18.Release;
  DruckvorschauForm.sbtWert6.Visible := False;
  gModus := '';
end;

procedure TForm1.StringGrid1RowMoved(Sender: TObject; FromIndex, ToIndex: Longint);
begin
  { The order of the marriages was changed: the new order is written into
    the index fields of the table. }
  if not BearbeitenFrame.VerbindungsSprungdaten.Verschiebe(FromIndex, ToIndex) then
    Exit;
  DataModule2.SpeichereVerbindungsreihenfolge(
    BearbeitenFrame.VerbindungsSprungdaten,
    BearbeitenFrame.grdVerbindungen.RowCount);
  ehenanz;
  kinderanz;
end;

procedure TForm1.mnuVatereinf252genPopup(Sender: TObject);
begin
  AktualisiereFamilienmenues;
end;

procedure TForm1.mnuMuttereinf252genPopup(Sender: TObject);
begin
  AktualisiereFamilienmenues;
end;

procedure TForm1.elem(art: AnsiString);
var
  sichtbar: Boolean;
begin
  { The fields of the marriage are shown ('ein') or hidden ('aus'). }
  sichtbar := False;
  if art = 'ein' then
    sichtbar := True;
  if art = 'aus' then
  begin
    sichtbar := False;
    if gIntWert110 = 1 then
      gIntWert110 := 0;
  end;

  DetailsFrame.edtWert4.Visible := sichtbar;
  DetailsFrame.edtWert5.Visible := sichtbar;
  DetailsFrame.edtWert6.Visible := sichtbar;
  DetailsFrame.cmbWert1.Visible := sichtbar;
  DetailsFrame.edtWert8.Visible := sichtbar;
  DetailsFrame.edtWert9.Visible := sichtbar;
  DetailsFrame.edtWert10.Visible := sichtbar;
  DetailsFrame.cmbWert2.Visible := sichtbar;
  DetailsFrame.edtWert30.Visible := sichtbar;
  DetailsFrame.edtWert31.Visible := sichtbar;
  DetailsFrame.edtWert15.Visible := sichtbar;
  DetailsFrame.edtWert14.Visible := sichtbar;
  DetailsFrame.edtWert13.Visible := sichtbar;
  DetailsFrame.cmbWert3.Visible := sichtbar;
  DetailsFrame.lblKindvon.Visible := sichtbar;
  DetailsFrame.lblHeirat.Visible := sichtbar;
  DetailsFrame.lblKirchlich.Visible := sichtbar;
  DetailsFrame.lblTrauzeugen.Visible := sichtbar;
  DetailsFrame.lblStandesamt.Visible := sichtbar;
  DetailsFrame.lblScheidTrenn.Visible := sichtbar;
  DetailsFrame.lblTrauzeugen2.Visible := sichtbar;
  DetailsFrame.panWert1.Visible := sichtbar;
  DetailsFrame.cmbWert5.Visible := sichtbar;
  DetailsFrame.lblArtderVerbindung.Visible := sichtbar;
end;

procedure TForm1.elem_leer;
begin
  DetailsFrame.LeereEheEntwurf;
end;

procedure TForm1.Vatereinfgen1Click(Sender: TObject);
begin
  { A new father is created for the person. }
  if DetailsFrame.PersonenEntwurfAktiv then
    DetailsFrame.VerwerfePersonenEntwurf;
  DataModule2.BereiteElternEinfuegenVor;
  gIntWert110 := 0;
  gIntWert111 := 1;
  gIntWert18 := FPersonen.FieldByName('Nummer').AsInteger;

  Form4.Caption := 'Vater einf' + #252 + 'gen';
  Form4.ShowModal;

  { The father is a new person. }
  if Form4.radNeu.Checked then
  begin
    pagWert1.ActivePage := tabDetails;
    DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbVater);
  end;

  { The father is a person that is already known. }
  if Form4.radAuswahl.Checked then
  begin
    elem('aus');
    FPersonen6.Open;
    DataModule2.Sortiere(FPersonen6, soStandard);
    if DataModule2.Suche(FPersonen6, [gIntWert18]) then
       SetzeSuchTitel(staVater, FPersonen.FieldByName('Name').AsString,
        FPersonen.FieldByName('Vornamen').AsString, '', '', False);
    tabWert7.Show;
    Form3.edtNameOderNummer.Text := '';
    Form3.ShowModal;
  end;

  anzeigen;
end;

procedure TForm1.Muttereinfgen1Click(Sender: TObject);
begin
  { A new mother is created for the person. }
  if DetailsFrame.PersonenEntwurfAktiv then
    DetailsFrame.VerwerfePersonenEntwurf;
  DataModule2.BereiteElternEinfuegenVor;
  gIntWert110 := 0;
  gIntWert111 := 1;
  gIntWert18 := FPersonen.FieldByName('Nummer').AsInteger;

  Form4.Caption := 'Mutter einf' + #252 + 'gen';
  Form4.ShowModal;

  { The mother is a new person. }
  if Form4.radNeu.Checked then
  begin
    pagWert1.ActivePage := tabDetails;
    DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbMutter);
  end;

  { The mother is a person that is already known. }
  if Form4.radAuswahl.Checked then
  begin
    elem('aus');
    FPersonen6.Open;
    DataModule2.Sortiere(FPersonen6, soStandard);
    if DataModule2.Suche(FPersonen6, [gIntWert18]) then
       SetzeSuchTitel(staMutter, FPersonen.FieldByName('Name').AsString,
        FPersonen.FieldByName('Vornamen').AsString, '', '', False);
    tabWert7.Show;
    Form3.edtNameOderNummer.Text := '';
    Form3.ShowModal;
  end;

  anzeigen;
end;

procedure TForm1.Vaterentfernen1Click(Sender: TObject);
var
  Bezeichnung: string;
begin
  { The father of the person is not known any more. }
  if FElternModel.NeutraleEltern then Bezeichnung := 'Bezugsperson 2'
  else Bezeichnung := 'Vater';
  if MessageDlg(Copy(BearbeitenFrame.edtName.Text, 7, 32) + ' als ' + Bezeichnung + ' entfernen ?',
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    FPersonen.Edit;
    FPersonen.FieldByName('Vater').AsInteger := 0;
    FPersonen.Post;
  end;
  anzeigen;
end;

procedure TForm1.Mutterentfernen1Click(Sender: TObject);
var
  Bezeichnung: string;
begin
  { The mother of the person is not known any more. }
  if FElternModel.NeutraleEltern then Bezeichnung := 'Bezugsperson 1'
  else Bezeichnung := 'Mutter';
  if MessageDlg(Copy(BearbeitenFrame.edtVorname.Text, 7, 32) + ' als ' + Bezeichnung + ' entfernen ?',
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    FPersonen.Edit;
    FPersonen.FieldByName('Mutter').AsInteger := 0;
    FPersonen.Post;
  end;
  anzeigen;
end;

procedure TForm1.AktualisierePersonenEintragMenue(AHatName,
  AHatVornamen: Boolean);
begin
  if AHatName then
    schen1.Enabled := True;
  if AHatVornamen then
    neu1.Enabled := True;
end;


procedure TForm1.aus1Click(Sender: TObject);
var
  i: Integer;
  personNummer: Integer;
begin
  { The list of the persons is cleared: the filter is removed, the menu

    entries of the printing are freed and the person is looked up again. }

  personNummer := FPersonen.FieldByName('Nummer').AsInteger;

  pagWert1.ActivePage := tabBearbeiten;

  ID1.Checked := False;

  Name1.Checked := False;

  Hausname1.Checked := False;

  BearbeitenFrame.grdListe.Visible := False;

  FPersonen.Filter := '';

  FPersonen4.Filter := '';

  FPersonen6.Filter := '';

  FPersonen7.Filter := '';

  FPersonen.Filtered := False;

  FPersonen4.Filtered := False;

  FPersonen6.Filtered := False;

  FPersonen7.Filtered := False;

  BearbeitenFrame.dbtNummer.Color := $C0C0C0;

  for i := 0 to mnuDatei.Items[10].Count - 3 do

    if Pos('drucken', mnuDatei.Items[10].Items[i].Caption) > 0 then

      mnuDatei.Items[10].Items[i].Free;

  DataModule2.Suche(FPersonen, [personNummer]);

end;

procedure TForm1.Datenschutzein1Click(Sender: TObject);
var
  jahr: string;
begin
  { Only the persons that were born up to the given year are shown. }

  aus1.Click;

  pagWert1.ActivePage := tabBearbeiten;

  jahr := InputBox('Datenschutz', 'Geburtsjahr maximal', '');
  if jahr = '' then

    Exit;

  BearbeitenFrame.dbtNummer.Color := $00FFFF;

  FPersonen.Filter := 'gebjahr<=' + jahr +

                               ' and taufjahr<=' + jahr;

  FPersonen.Filtered := True;

  FPersonen4.Filter := 'gebjahr<=' + jahr +

                               ' and taufjahr<=' + jahr;

  FPersonen4.Filtered := True;

end;

procedure TForm1.ID1Click(Sender: TObject);
var
  s: string;
  nummer: Integer;
  gefunden: Boolean;
begin
  { The persons with the given ID are filtered. }
  pagWert1.ActivePage := tabBearbeiten;
  s := InputBox('Filter', 'ID-Nr.', '');
  if Trim(s) <> '' then
  begin
    gefunden := False;
    nummer := FPersonen.FieldByName('Nummer').AsInteger;
    tabdisab;
    FPersonen.First;
    repeat
      if Trim(FPersonen.FieldByName('IDNR').AsString) = Trim(s) then
      begin
        gefunden := True;
        Break;
      end;
      FPersonen.Next;
    until FPersonen.Eof;
    tabenab;
    DataModule2.Suche(FPersonen, [nummer]);
    if gefunden then
    begin
      aus1.Click;
      ID1.Checked := True;
      FPersonen.Filter := 'idnr=' + QuotedStr(s);
      FPersonen.Filtered := True;
      FPersonen6.Filter := 'idnr=' + QuotedStr(s);
      FPersonen6.Filtered := True;
      BearbeitenFrame.dbtNummer.Color := clRed;
      anzeigen;
    end
    else
    begin
      ShowMessage('Filterkriterium ID="' + s + '" nicht gefunden.');
      DataModule2.Suche(FPersonen, [nummer]);
    end;
  end;
end;

procedure TForm1.tabDetailsEnter(Sender: TObject);
var
  Personen: TDataSet;
begin
  DetailsFrame.AktualisierePersonenquellen;
  Personen := DetailsFrame.dscDetailsPerson.DataSet;
  if DetailsFrame.PersonenEntwurfAktiv then
    Personen := DetailsFrame.PersonenEntwurf.Dataset;
  DetailsFrame.cmbWert10.Text := '';
  if Assigned(Personen) and Personen.Active and
    ((Personen.State = dsInsert) or not Personen.IsEmpty) then
  begin
    DetailsFrame.cmbWert10.Text := Personen.FieldByName(DSFeldName).AsString;
    if (Personen.RecordCount > 1) and
       (Personen.FieldByName(DSFeldNummer).AsInteger > 0) then
      elem('aus');
  end;

  if (DetailsFrame.Parent <> nil) and DetailsFrame.Parent.HandleAllocated then
  begin
    if FDetailsBasisBreite > 0 then
      DetailsFrame.AktualisiereLayout(
        DetailsFrame.ClientWidth / FDetailsBasisBreite,
        VertikaleSkalierung);
    if DetailsFrame.HandleAllocated then
      FrameGrafikBeimAktivieren(DetailsFrame);
  end;
end;

procedure TForm1.Datenschutzaus1Click(Sender: TObject);
begin
  { The data protection is removed: the filter is removed and the note in

    the title of the form is deleted. }

  pagWert1.ActivePage := tabBearbeiten;

  BearbeitenFrame.dbtNummer.Color := $C0C0C0;

  FPersonen.Filter := '';

  FEhen.Filter := '';

  FPersonen4.Filter := '';

  FPersonen5.Filter := '';

  FPersonen6.Filter := '';

  FPersonen7.Filter := '';

  FPersonen.Filtered := False;

  FEhen.Filtered := False;

  FPersonen4.Filtered := False;

  FPersonen5.Filtered := False;

  FPersonen6.Filtered := False;

  FPersonen7.Filtered := False;

  gJahresFilter := 0;

  if Pos('Datenschutz', Form1.Caption) > 0 then

    Form1.Caption := Copy(Form1.Caption, 1,

                         Pos('(Datenschutz', Form1.Caption) - 1);

  DataModule2.Suche(FPersonen, [FPersonen.FieldByName('Nummer').AsInteger]);

  anzeigen;

end;

procedure TForm1.LeseDetailsEhewerte(out AWerte: TEheSpiegelwerte);
begin
  DetailsFrame.LeseEheEntwurfswerte(AWerte);
  AWerte.HQuelle := EheFrame.cmbWert23.Text;
  AWerte.SaQuelle := EheFrame.cmbWert24.Text;
  AWerte.SchQuelle := EheFrame.cmbWert25.Text;
end;

procedure TForm1.tabDetailsExit(Sender: TObject);
var
  personNr: Integer;
  Personen: TDataSet;
begin
  { Der explizite Entwurf gehoert dem Frame; Tabwechsel darf ihn weder
    implizit committen noch als unbenannten Live-Datensatz speichern. }
  if DetailsFrame.PersonenEntwurfAktiv then
    Exit;

  Personen := DetailsFrame.dscDetailsPerson.DataSet;
  if (Personen = nil) or not Personen.Active then
  begin
    if (gIntWert110 = 1) or (gIntWert111 = 1) then
      raise Exception.Create(DMAusgewaehltePersonFehlt);
    Exit;
  end;
  if DataModule2.EntferneNamenlosenDetailsDatensatz(Personen) then
  begin
    gIntWert110 := 0;
    gIntWert111 := 0;
    if Personen = FPersonen then speich1;
    Exit;
  end;

  if gIntWert110 = 1 then
  begin
    DataModule2.PruefeDetailsEhePersonenquelle(Personen);
    DataModule2.AktualisiereDetailsIndexdatum(Personen);
    DataModule2.RegistriereDetailsEheorte(
      DetailsFrame.EheEntwurf.Dataset.FieldByName('Hort').AsString,
      DetailsFrame.EheEntwurf.Dataset.FieldByName('Saort').AsString,
      DetailsFrame.EheEntwurf.Dataset.FieldByName('Schort').AsString);

    DataModule2.SpeichereDetailsEhe(Personen, gIntWert18, LeseDetailsEhewerte);
  end;

  gIntWert110 := 0;

  { The father or the mother of the person is taken over. }
  if gIntWert111 = 1 then
  begin
    personNr := DetailsFrame.dbtNummer.Field.AsInteger;
    DataModule2.UebernehmeDetailsElternteil(Personen, gIntWert18, personNr,
      DetailsFrame.LeseElternrolle);
    gIntWert111 := 0;
  end;

  { The person that was worked on is looked for again. }
  DataModule2.PositioniereNachDetails(Personen, gIntWert18);
  gIntWert18 := 0;
  if Personen = FPersonen then anzeigen;
end;

procedure TForm1.anzeigen1Click(Sender: TObject);
begin
  pagWert1.ActivePage := tabBearbeiten;

  BearbeitenFrame.grdListe.Show;

end;

procedure TForm1.GregorianischerKalender1Click(Sender: TObject);
var
  f: TForm6;
begin
  //005EF700: Dialog "Gregorianischer Kalender" zeigen.
  pagWert1.ActivePage := tabBearbeiten;
  speich1;
  f := TForm6.Create(Self);
  Form6 := f;
  try
    Form6.ShowModal;
  finally
    Form6.Release;
  end;
end;

procedure TForm1.StringGrid5DblClick(Sender: TObject);
begin
  { Legacy-kompatibler Einstieg; die Zeile gehoert dem Bearbeiten-Frame. }
  BearbeitenFrame.OeffneMarkierteEinzelperson;
end;


procedure TForm1.Hausname1Click(Sender: TObject);
var
  s: string;
  nummer: Integer;
  gefunden: Boolean;
  Bezug: TPersonenBezug;
begin
  { The persons with the name of the estate are filtered. }
  pagWert1.ActivePage := tabBearbeiten;
  s := InputBox('Filter', 'Hofname ', '');
  if Trim(s) <> '' then
  begin
    Bezug := DataModule2.LesePersonenbezug;
    nummer := Bezug.Nummer;
    tabdisab;
    gefunden := DataModule2.SucheHausnamen(s);
    tabenab;
    DataModule2.PositionierePerson(nummer);
    if gefunden then
    begin
      aus1.Click;
      Hausname1.Checked := True;
      DataModule2.SetzeHausnamenfilter(s);
      BearbeitenFrame.dbtNummer.Color := clRed;
      anzeigen;
    end
    else
    begin
      ShowMessage('Filterkriterium Hofname = "' + s + '" nicht gefunden.');
      DataModule2.PositionierePerson(nummer);
    end;
  end;
end;

procedure TForm1.drucken2Click;
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.FrzRevolutionskalender1Click(Sender: TObject);
var
  f: TForm7;
begin
  //005EF778: Dialog "Franzoesischer Revolutionskalender" zeigen.
  pagWert1.ActivePage := tabBearbeiten;
  speich1;
  f := TForm7.Create(Self);
  Form7 := f;
  try
    Form7.ShowModal;
  finally
    Form7.Release;
  end;
end;

procedure TForm1.mnuProgrammInfoClick(Sender: TObject);
begin
  { The output of the program (the form with the text) is shown. }
  pagWert1.ActivePage := tabBearbeiten;
  speich1;
  if pagWert1.PageCount <> 2 then
    pagWert1.ActivePage := tabBearbeiten;
  Form9.lblAusgabev03112000.Caption := '(Ausgabe vom ' + DateToStr(gObjWert12) + ')';
  Form9.lblWert10.Visible := True;
  Form9.lblWert10.Caption := IntToStr(FPersonen.RecordCount) + ' Datens' + #228 + 'tze';
  Form9.Show;
end;

procedure TForm1.Partnersuche1Click(Sender: TObject);
var
  szelle1: string;
  szelle2: string;
  cat1: AnsiString;
  cur: Integer;
  row: Integer;
  Bezug: TPersonenBezug;
begin
  //005EED2C: Partner-Suche. Es wird die Heirats-Tabelle Table15
  // queried; jede getroffene Person landet in StringGrid5.
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  Bezug := DataModule2.LesePersonenbezug;
  cur := Bezug.Nummer;
  BearbeitenFrame.VerwerfeListenSprungdaten;
  for row := 0 to BearbeitenFrame.grdListe.RowCount - 2 do
  begin
    BearbeitenFrame.grdListe.Cells[0, row] := '';
    BearbeitenFrame.grdListe.Cells[1, row] := '';
    BearbeitenFrame.grdListe.Cells[2, row] := '';
    BearbeitenFrame.grdListe.Cells[3, row] := '';
    BearbeitenFrame.grdListe.Cells[4, row] := '';
  end;
  if not InputQuery('Partner suchen', 'Heiratsname der Frau', szelle1) then
    Exit;
  if not InputQuery('Partner suchen', 'Vorname der Frau', szelle2) then
    Exit;
  DataModule2.BereitePartnersucheVor;
  Refresh;
  cat1 := '"' + szelle2 + ' ' + szelle1 + '"';
  BearbeitenFrame.grdListe.Cells[1, 0] := cat1;
  BearbeitenFrame.grdListe.RowCount := 2;
  DataModule2.DurchlaufePartnersuche(szelle1, szelle2, ZeigePartnerSuchtreffer,
    PartnersucheMann, PartnersucheVorname);
  if (Trim(szelle1) <> '') and (Trim(szelle2) <> '') then
  begin
    BearbeitenFrame.grdListe.Show;
    { 5. Menuitem 'Partner-Suche' zeigen - im Kompatibilitaetsschicht
      kein zugreifbarer Eintrag. }
  end;
  if Trim(BearbeitenFrame.grdListe.Cells[2, 1]) = '' then
    BearbeitenFrame.grdListe.Cells[2, 1] := 'nichts gefunden';
  DataModule2.SchliessePartnersucheAb(cur);
  anzeigen;
end;

procedure TForm1.ZeigePartnerSuchtreffer(const ADaten: TPartnersucheDaten);
var
  Zeile: TVerwandtenRasterzeile;
  Reihe: Integer;
begin
  Zeile := TAnzeigeViewModel.PartnersucheZeile(ADaten);
  Reihe := BearbeitenFrame.grdListe.RowCount;
  BearbeitenFrame.grdListe.RowCount := Reihe + 1;
  BearbeitenFrame.grdListe.Cells[0, Reihe] := Zeile.Spalte[0];
  BearbeitenFrame.SetzeListenSprungnummer(Reihe, Zeile.Nummer);
  BearbeitenFrame.grdListe.Cells[1, Reihe] := Zeile.Spalte[1];
  if Zeile.Spalte[2] <> '' then
    BearbeitenFrame.grdListe.Cells[2, Reihe] := Zeile.Spalte[2];
  BearbeitenFrame.grdListe.Cells[3, Reihe] := Zeile.Spalte[3];
end;

procedure TForm1.tabBearbeitenEnter(Sender: TObject);
begin
  { The person is shown again when the page is entered - but not while a
    new person is being entered. }
  if gModus <> 'dsneu' then
    anzeigen;

  BearbeitenFrame.SetzeVertikaleSkalierung(VertikaleSkalierung);
  FrameGrafikBeimAktivieren(BearbeitenFrame);
end;

procedure TForm1.Bildschirmdrucken1Click(Sender: TObject);
var
  NameFeldSichtbar: Boolean;
begin
  //005EC6C4: Druckereinrichtung und dann den Bildschirminhalt
  //ausdrucken; dafuer werden die Druckerfelder nach vorn geholt.
  pagWert1.ActivePage := tabBearbeiten;
  speich1;
  if not PrinterSetupDialog1.Execute then
    Exit;
  NameFeldSichtbar := BearbeitenFrame.edtWert3.Visible;
  BearbeitenFrame.edtWert3.Visible := True;
  BearbeitenFrame.edtWert3.BringToFront;
  try
    Print;
  finally
    BearbeitenFrame.edtWert3.SendToBack;
    BearbeitenFrame.edtWert3.Visible := NameFeldSichtbar;
    tabBearbeiten.Invalidate;
  end;
end;

procedure TForm1.ExcelExport1Click(Sender: TObject);
var
  F: TextFile;                       //[ebp-1D4] Ausgabedatei
  savedNr: Integer;                  //[ebp-8]   gemerkte Personennummer
  Bezug: TPersonenBezug;
begin
  BeginneProgrammarbeit;
  { (005EC774) Excel-Export: nach Rueckfrage wird eine Tab-Textdatei
    mit allen Personen und ihren Ehe-Eintraegen geschrieben. }
  //005EC777-005EC794: mov ecx,0A5 = 165 -> 331 Slots [ebp-4]..[ebp-52C],
  //push ecx/ebx/esi, Self nach [ebp-4]; SEH-Frame (push 5EEADD),
  //Handler 5EEADD -> @HandleFinally.
  try
    //005EC797-005EC7A9: PageControl1.ActivePage := TabSheet2.
    pagWert1.ActivePage := tabBearbeiten;
    //005EC7AE-005EC7C0: Nummer der aktuellen Person merken (vtbl+58).
    Bezug := DataModule2.LesePersonenbezug;
    savedNr := Bezug.Nummer;
    //005EC7C3-005EC7DB: Rueckfrage; nur mrYes (6) macht weiter.
    if MessageDlg('Excel-Export ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      //005EC7E1-005EC825: SaveDialog1 (3FC) mit 'txt' und
      //'Text-Dateien (*.txt)|*.txt'; Options = 2 ([ofHideReadOnly],
      //wie die anderen Unit1-Stellen).
      dlgWert1.DefaultExt := 'txt';                   //005EC7F2
      dlgWert1.Filter := 'Text-Dateien (*.txt)|*.txt'; //005EC808
      dlgWert1.Options := [ofHideReadOnly];           //005EC81B (5EEB3C=2)
      if dlgWert1.Execute then                        //005EC822
      begin
        //005EC82D-005EC859: leeren Dateinamen abfangen (Trim, jbe
        //-> Frame-Abbau 005EEA48).
        if Trim(dlgWert1.FileName) <> '' then
        begin
          AssignFile(F, dlgWert1.FileName);           //005EC87F (@Assign)
          Rewrite(F);                                    //005EC88A (@RewritText)
          if IOResult <> 0 then Exit;                    //005EC896 -> 005EEA48
          Refresh;                                       //005EC8A1
          tabdisab;                                      //005EC8A9
          //005EC8AE-005EC939: Tabellen oeffnen und Indizes setzen.
          DataModule2.BereiteExcelTabellenVor;
          Screen.Cursor := crHourGlass;                  //005EC949 (dx=0FFF5)
          //005EC94E-005EC959: INNERER Exception-Frame (push 5EE999),
          //Handler 5EE999 -> @HandleFinally; der Quelltext-try
          //beginnt erst danach.
          try
            BearbeitenFrame.lblWert19.Caption := 'Export schreiben';        //005EC96A (5EEB54)
            lab18ein;                                    //005EC96F
            SchreibeExcelKopf(F);
            SchreibeExcelPersonen(F, DataModule2.ExcelDatenzugriff,
              ZeigeListenfortschritt);
          finally
            //005EE97D-005EE99E: innerer Finally-Koerper setzt nur den
            //Cursor zurueck (TScreen [0061DCC8], xor edx,edx).
            Screen.Cursor := crDefault;                   //005EE993
          end;
          //Resume 005EE9A0 hinter dem inneren Frame.
          CloseFile(F);                                         //005EE9A6 (@Close)
          BearbeitenFrame.lblWert18.Visible := False;                            //005EE9BB
          BearbeitenFrame.lblWert19.Visible := False;                            //005EE9CB
          tabenab;                                             //005EE9D9
          //005EE9D8-005EEA02: Ausgangszustand der Tabellen
          //(Table1 Open/First/IndexName='') und Rueckkehr zur
          //gemerkten Person (FindKey mit Variant-Temp Typbyte 0 =
          //varEmpty statt varInteger - Quirk ohne sichtbare Wirkung).
          DataModule2.StellePersonNachExcelWieder(savedNr);
          anzeigen;                                            //005EEA43
        end;
      end;
    end;
  finally
    //005EEA48-005EEAEC: aeusserer Frame-Abbau (xor eax / 3x pop /
    //mov fs:[eax],edx), Resume-Push 5EEAE7. Der Finally-Koerper
    //005EEA55-005EEADC raeumt ausschliesslich verwaltete Slots:
    //@LStrArrayClr([ebp-52C],63), @LStrClr([ebp-39C]),
    //@LStrClr([ebp-3A0]), @LStrArrayClr([ebp-398],14),
    //@LStrArrayClr([ebp-340],4E), @LStrClr([ebp-204]),
    //@LStrClr([ebp-208]), @LStrArrayClr([ebp-200],8),
    //@LStrArrayClr([ebp-1E0],2), @LStrClr([ebp-1D8]) - reines
    //SEH-Aufraeumen, kommentarbewehrter leerer finally (KONVENTION).
    //Handler 5EEADD -> @HandleFinally, Rueckweg 5EEAE2 ->
    //005EEA55, Epilog 005EEAE7-005EEAEC.
    BeendeProgrammarbeit;
  end;
end;

procedure TForm1.Name1Click(Sender: TObject);
var
  s: string;
  nummer: Integer;
  gefunden: Boolean;
begin
  { The persons with the given name are filtered. }
  pagWert1.ActivePage := tabBearbeiten;
  s := InputBox('Filter', 'Name ', '');
  if Trim(s) <> '' then
  begin
    gefunden := False;
    nummer := FPersonen.FieldByName('Nummer').AsInteger;
    tabdisab;
    FPersonen.First;
    repeat
      if Trim(FPersonen.FieldByName('Name').AsString) = Trim(s) then
      begin
        gefunden := True;
        Break;
      end;
      FPersonen.Next;
    until FPersonen.Eof;
    tabenab;
    DataModule2.Suche(FPersonen, [nummer]);
    if gefunden then
    begin
      aus1.Click;
      Name1.Checked := True;
      FPersonen.Filter := 'name=' + QuotedStr(s);
      FPersonen.Filtered := True;
      FPersonen6.Filter := 'name=' + QuotedStr(s);
      FPersonen6.Filtered := True;
      BearbeitenFrame.dbtNummer.Color := clRed;
      anzeigen;
    end
    else
    begin
      ShowMessage('Filterkriterium Name = "' + s + '" nicht gefunden.');
      DataModule2.Suche(FPersonen, [nummer]);
    end;
  end;
end;

procedure TForm1.Druckereinstellung1Click(Sender: TObject);
begin
  pagWert1.ActivePage := tabBearbeiten;

  speich1;

  dlgWert13.Execute;

end;


end.




