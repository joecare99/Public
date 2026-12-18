unit AHNHauptfenster;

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
  SysUtils, Classes, Messages, Menus, ExtCtrls, ComCtrls, DBCtrls, StdCtrls, Grids, Dialogs, DBGrids, ExtDlgs, DBTables, DBCommon, DB, Buttons, DBClient, Forms, Controls, DateUtils, JPEG, AHNDialogDienst, AHNBilderGalerie, AHNGeschwister, AHNText, AHNSuche, AHNAdresse, AHNAuswahl, AHNEhe, AHNSucheAktionen, AHNAdresseAktionen, AHNTextAktionen, AHNGeschwisterSignale, AHNBilderGalerieSignale, AHNAuswahlAktionen, AHNEheSignale, AHNBearbeiten, AHNDetails, AHNPersonenEntwurfVM;

type
  TFamilienVerknuepfung = (fvKeine, fvVater, fvMutter, fvKind, fvPartner);
  TFamilienMenueArt = (fmVater, fmMutter, fmKindBiologisch, fmPartner);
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
    { B4.2: die laufende Fremdschlüssel-Nummer der Personenanzeige. }
    FAnzeigeNummer: Longint;
    FFamilienVerknuepfung: TFamilienVerknuepfung;
    FFamilienBezug: Integer;
    FZusatzKinder: Boolean;
    FNeutraleEltern: Boolean;
    FInitialBearbeitenRedrawTimer: TTimer;
    FAdoptionAlt: string;
    FAdoptionPerson: Integer;
    FAdoptionArt: string;
    FAdoptionVater: Integer;
    FAdoptionSetztText: Boolean;
    FAdoptionWeiter: Boolean;
    FAdoptionAbgebrochen: Boolean;
    FAdoptionFilterSetzen: Boolean;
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
    procedure AdoptionAbbrechen;
    procedure AdoptivelternAnzeigen(const AArt: string);
    procedure LadeAdoptiveltern(AuswahlBehalten: Boolean);
    procedure AdoptionZeitfilterClick(Sender: TObject);
    procedure AdoptivelternDblClick(Sender: TObject);
    procedure ErgaenzeAdoptivkinder;
    procedure ErgaenzeWeitereKinder(const AEhen: array of Integer);
    procedure DBComboBox3Enter(Sender: TObject);
    procedure MeldeEheTitel(const AName, AVorname: AnsiString);
    procedure MeldeEheZeilen(const AZeilen: TEheZeilen);
    procedure VerdrahtePersonenFrames;
    procedure PersonenNavigatorKlick(Sender: TObject; Button: TNavigateBtn);
    procedure VerdrahteEheFrame;
    procedure VerdrahteAuswahlFrame;
    procedure MeldeGeschwisterTitel(const AName, AVorname, AGebtag,
      AGebmonat, AGebjahr, ATauftag, ATaufmonat, ATaufjahr: AnsiString;
      AKontextBreite: Integer);
    procedure MeldeGeschwisterLeeren;
    procedure MeldeGeschwisterZeile(AZeile, ANummer: Integer;
      const AName, AVorname, AGebjahr, ATaufjahr, AStjahr, ABegjahr: AnsiString;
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
    procedure ZeigePersonenalter;
    procedure FinalisierePersonenanzeige;
    procedure InitialBearbeitenRedrawTimerTick(Sender: TObject);
    procedure AktualisiereFamilienmenues;
    procedure BaueFamilienaktionen;
    procedure FamilienaktionClick(Sender: TObject);
    function RegisterSeite(AZiffer: Word): TTabSheet;
    function RegisterHinweis(ASeite: TTabSheet): string;
  public
    { Last person shown by anzeigen; used when chart setup manipulates table cursors. }
    property AngezeigtePersonNummer: Longint read FAnzeigeNummer;
    procedure VerknuepfeFamilienperson(ANummer: Integer);
    procedure TrenneFamilienbeziehung(ABezug, AZiel: Integer;
      AArt: TFamilienMenueArt);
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
    //44C [Alias Label22 -> BearbeitenFrame.lblWert22]
    //450 [Alias Label23 -> BearbeitenFrame.lblWert23]
    //454 [Alias Label24 -> BearbeitenFrame.lblWert24]
    //458 [Alias Label25 -> BearbeitenFrame.lblWert25]
    //6B8 [Alias Image1 -> BearbeitenFrame.imgPersonenbild]
    //360 [Alias Label3 -> BearbeitenFrame.lblBeruf]
    //390 [Alias Label10 -> BearbeitenFrame.lblHofname]
    //778 [Alias Label79 -> BearbeitenFrame.lblWert79]
    //7B4 [Alias DBText1 -> BearbeitenFrame.dbtNummer]
    //7E8 [Alias Label81 -> BearbeitenFrame.lblWert81]
    //8E8 [Alias Edit7 -> BearbeitenFrame.edtWert7]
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
    //8EC [Alias Edit11 -> BearbeitenFrame.edtWert11]
    //8F0 [Alias Edit12 -> BearbeitenFrame.edtWert12]
    //8F4 [Alias Edit16 -> BearbeitenFrame.edtWert16]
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
    { Commit-Grenze fuer den fluechtigen Details-Personenentwurf. }
    function BestaetigePersonenEntwurf(
      AAuftrag: TNeuePersonAuftrag): Integer;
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
    mniTrennen, mniTrennenVater, mniTrennenMutter, mniTrennenPartner,
      mniTrennenKinder, mniGeheZu, mniGeheVater, mniGeheMutter,
      mniGehePartner, mniGeheKinder: TMenuItem;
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
    //648 [Alias Label69 -> EheFrame.lblWert69]
    //64C [Alias Label71 -> EheFrame.lblWert71]
    //650 [Alias Label70 -> EheFrame.lblWert70]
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
    zuAHNENWIN1: TMenuItem; //68C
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
    procedure DBGrid3Exit(Sender: TObject); //006059B8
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
    procedure DBComboBox3Change(Sender: TObject); //006053EC
    procedure DBComboBox3Exit(Sender: TObject); //00605754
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
    procedure Edit13Exit(Sender: TObject); //00602B58
    procedure pagWert1Exit(Sender: TObject); //00602BE0
    procedure Edit6Exit(Sender: TObject); //00602A48
    procedure Edit10Exit(Sender: TObject); //00602AD0
    procedure FormActivate(Sender: TObject); //00602BF0
    procedure DBCheckBox1Exit(Sender: TObject); //00602C04
    procedure ComboBox5Change(Sender: TObject); //00602BE4
    procedure DBEdit47Exit(Sender: TObject); //006028B0
    procedure DBEdit55Exit(Sender: TObject); //006029C0
    procedure aspitz(ASender: TObject); //005E4C30
    procedure pspitz(ASender: TObject); //005E4D60
    procedure basahnen(ASender: TObject); //005E4AB8
    procedure DBEdit44Exit(Sender: TObject); //00602828
    procedure DBEdit52Exit(Sender: TObject); //00602938
    procedure DBEdit40Exit(Sender: TObject); //006025B8
    procedure DBEdit7Exit(Sender: TObject); //006026F0
    procedure Quellenliste1Click(Sender: TObject); //0060E890
    procedure tabAuswahlShow(Sender: TObject); //0060EAF0
    procedure fcapt; //0060E714
    procedure Fenstertitelndern1Click(Sender: TObject); //0060E888
    procedure HofnamenVerwaltung1Click(Sender: TObject); //0060EF00
    procedure Vettern1Click(Sender: TObject); //0060EF34
    procedure Verwandtschaft1Click(Sender: TObject); //0060EC94
    procedure DBEdit6Exit(Sender: TObject); //0060EDE8
    procedure EhenKiordnen1Click(Sender: TObject); //0060DDA4
    procedure ComboBox20Exit(Sender: TObject); //0060D28C
    procedure ComboBox11Exit(Sender: TObject); //0060D780
    procedure StringGrid5MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer); //0060C3A8
    procedure ComboBox4Exit(Sender: TObject); //0060C678
    procedure DBEdit32Exit(Sender: TObject); //0060DC84
    procedure tabEhenuaShow(Sender: TObject); //0060DDA0
    procedure BerufeVerwaltung1Click(Sender: TObject); //0060DB58
    procedure DBEdit3Exit(Sender: TObject); //0060DB68
    procedure GebDatumTaufdatum1Click(Sender: TObject); //006180D8
    procedure DBComboBox1Exit(Sender: TObject); //00618254
    procedure DBEdit10Change(Sender: TObject); //006180CC
    procedure DBMemo1Exit(Sender: TObject); //006180D0
    procedure GeschwisterPersonOeffnen(Sender: TObject; ANummer: Integer); //005E7654 Kompatibilitaetseinstieg
    function GalerieTauschBestaetigen(Sender: TObject;
      const AFrage: string): Boolean; //Ziel der Galerie-Rueckfrage (Schritt 7), publiziert fuer AHNBilderGalerieVerdrahtung
    procedure GalerieTauschAbgeschlossen(Sender: TObject;
      const AAnzeigeDatei: string); //Image1-Refresh (Schritt 7), publiziert fuer AHNBilderGalerieVerdrahtung
    procedure mnuKindeinf252genPopup(Sender: TObject); //00618938
    procedure ComboBox5Exit(Sender: TObject); //006183B8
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
    procedure DBEdit8Exit(Sender: TObject); //005E5CF0
    procedure DBEdit13Exit(Sender: TObject); //005E5E28
    procedure DBEdit22Exit(Sender: TObject); //005E5AC8
    procedure DBEdit9Exit(Sender: TObject); //005E5B50
    procedure DBEdit16Exit(Sender: TObject); //005E5F70
    procedure DBEdit21Exit(Sender: TObject); //005E60A8
    procedure DBEdit12Exit(Sender: TObject); //005E5E30
    procedure DBEdit17Exit(Sender: TObject); //005E5E38
    procedure DBEdit18Exit(Sender: TObject); //005E593C
    procedure wt35; //005D8024
    procedure wt36; //005D813C
    procedure wt33; //005D7DF4
    procedure wt34; //005D7F0C
    procedure wt39; //005D8484
    procedure DBEdit14Exit(Sender: TObject); //005E57B0
    procedure wt37; //005D8254
    procedure wt38; //005D836C
    procedure Verbindungeinfgen1Click(Sender: TObject); //005E844C
    procedure DBGrid2DblClick(Sender: TObject); //005E89E8
    procedure Kinderentfernen1Click(Sender: TObject); //005E7870
    procedure Kindereinfgen1Click(Sender: TObject); //005E7A14
    procedure StringGrid3Click(Sender: TObject); //005E9118
    procedure tabEhenuaExit(Sender: TObject); //005E9330
    procedure tabWert7MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer); //005E8F94
    procedure tabEhenuaEnter(Sender: TObject); //005E8FC4
    procedure beenden1Click(Sender: TObject); //005E7844
    procedure tabAuswahlMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer); //005E62D4
    procedure ucase(aansistring:ansistring;var aergebnis:ansistring); //005D7AA8
    procedure DBEdit20Exit(Sender: TObject); //005E60B0
    procedure Verbindunglschen1Click(Sender: TObject); //005E60B8
    procedure StringGrid4DblClick(Sender: TObject); //005E7654
    procedure DBGrid1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState); //005E7728
    procedure tabGeschwisterEnter(Sender: TObject); //005E683C
    procedure geschw(ANummer, AAndererElternteil, AElternteil: Integer;
      const AArt: string; var AZeile: Integer); //005E6304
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
    procedure DBEdit10Exit(Sender: TObject); //005E5624
    procedure tabAuswahlExit(Sender: TObject); //005E4FB0
    procedure IDSatznr1Click(Sender: TObject); //005E4FC4
    procedure Datenlschen1Click(Sender: TObject); //005E2064
    procedure Sikoein; //005DF5EC
    procedure tabdisab; //005D8754
    procedure lab18ein; //005D8704
    procedure datsich; //005DCD54
    procedure Datensichern1Click(Sender: TObject); //005E1DC0
    procedure alineu(AAnsiString: AnsiString); //005E1DF8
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
    procedure sdx(const AnInput: AnsiString; var AResult: AnsiString); //005D34D8
    procedure FOKODateieditieren1Click(Sender: TObject); //005FC67C
    procedure GedcomDateieinlesen1Click(Sender: TObject); //005FCDA0
    procedure GedcomDateischreiben1Click(Sender: TObject); //005FD330
    procedure bild_entf; //005FC794
    procedure bmpjpg1Click(Sender: TObject); //005FCC0C
    procedure inyTafelerstellen1Click(Sender: TObject); //005FC5B0
    procedure Familienblatt2Click(Sender: TObject); //005FB580
    procedure Grafik1Click(Sender: TObject); //005FB294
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
    procedure DBEdit2Exit(Sender: TObject); //005EB534
    procedure aus1Click(Sender: TObject); //005E9B54
    procedure Datenschutzein1Click(Sender: TObject); //005E9D04
    procedure roem(anummer:integer;var aergebnis:ansistring); //005E2CA4
    procedure ID1Click(Sender: TObject); //005E98B0
    procedure DBEdit33Exit(Sender: TObject); //005EB1C4
    procedure tabDetailsEnter(Sender: TObject); //005EB350
    procedure Datenschutzaus1Click(Sender: TObject); //005EA0B0
    procedure tabDetailsExit(Sender: TObject); //005EA2B8
    procedure anzeigen1Click(Sender: TObject); //005EF6DC
    procedure GregorianischerKalender1Click(Sender: TObject); //005EF700
    procedure StringGrid5KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState); //005EF604
    procedure StringGrid5DblClick(Sender: TObject); //005EF620
    procedure Hausname1Click(Sender: TObject); //005EF944
    procedure drucken2Click; //005D3ED0
    procedure FrzRevolutionskalender1Click(Sender: TObject); //005EF778
    procedure zuAHNENWIN1Click(Sender: TObject); //005EF7F0
    procedure Partnersuche1Click(Sender: TObject); //005EED2C
    procedure DBEdit45Exit(Sender: TObject); //005EC2E4
    procedure DBEdit63Exit(Sender: TObject); //005EC36C
    procedure tabBearbeitenEnter(Sender: TObject); //005EC208
    procedure DBEdit37Exit(Sender: TObject); //005EC25C
    procedure Bildschirmdrucken1Click(Sender: TObject); //005EC6C4
    procedure ExcelExport1Click(Sender: TObject); //005EC774
    procedure Name1Click(Sender: TObject); //005EC3F4
    procedure Druckereinstellung1Click(Sender: TObject); //005EC69C
  end;

var
  Form1: TForm1;

implementation

uses
  AHNGlobals, AHNHelpers, AHNAnzeigeVM, AHNBildService, AHNKonfiguration, AHNGeschwisterVerdrahtung, AHNBilderGalerieVerdrahtung, AHNEheVerdrahtung, AHNAdoptionKandidaten, Windows, Printers, Graphics, StrUtils, AHNDatenmodul, AHNImportExport, AHNStart,
  AHNKindEinfuegen, AHNSplash, AHNUeber, AHNBrowserOstern, AHNFamiliengrafik, AHNGrafikoptionen, AHNVerwandtschaftsgrafik, AHNOrtsliste, AHNDruckvorschau, AHNFokoErstellen,
  AHNListenvorschauKomposition, AHNGlobaleSucheDruckKomposition,
  AHNQuellenlisteDruckKomposition, AHNOrtslisteDruckKomposition,
  AHNPersonenlisteVertrag, AHNPersonenlisteDruckKomposition,
  AHNFamilienblattDruckKomposition, AHNInterneBerichtOptionen,
  AHNSpitzbasisVertrag, AHNSpitzbasisDruckKomposition,
  AHNGeschachtelteNachfahrenKomposition,
  AHNFokoBearbeiten, AHNTinyTafelParameter, AHNOFBParameter, AHNNamensliste, AHNQuellenliste, AHNBerufsliste, AHNHofnamenliste, AHNGlobaleSuche, AHNRevolutionskalender, AHNGregorianischerKalender, AHNListenParameter, AHNFamilienblattParameter, AHNFokoVergleichParameter, AHNOrtBearbeiten, AHNGedcomSchreiben,
    AHNFokoFeldauswahl, AHNFrameGrafik;
{$R ..\Forms\Hauptfenster.DFM}

{ The local function of the original at the address 005D3148. It writes a
  number into six characters; the digits are filled up with zeros on the
  left. A number with more than six digits is cut off on the left. The
  original has no name for it, IDR lists it as sub_005D3148. }
function zahl6(n: Integer): string;
begin
  Result := AHNHelpers.Zahl6(n);
end;

{ The local function of the original at the address 005D31EC. It brings a
  date into the form that the program uses. The original has no name for
  it, IDR lists it as sub_005D31EC. }
procedure datumNormalisieren(const datum: AnsiString; var ergebnis: AnsiString);
begin
  ergebnis := AHNHelpers.DatumNormalisiertUnit1(datum);
end;

{ The local function of the original at the address 005D96D8. It writes a
  line into the grid with the relationships that are not linked: the name
  of the person goes into the first column, the number of the person into
  the second column.  The counter of the lines is increased.  The original
  has no name for it, IDR lists it as sub_005D96D8. }
procedure gitterZeile(name, nummer: string; var anzahl: Integer);
begin
  Inc(anzahl);
  Form1.BearbeitenFrame.grdListe.RowCount := Form1.BearbeitenFrame.grdListe.RowCount + 1;
  Form1.BearbeitenFrame.grdListe.Cells[0, anzahl] := name;
  Form1.BearbeitenFrame.grdListe.Cells[1, anzahl] := nummer;
end;

{ The local function of the original at the address 005D39D8. It turns a
  floating point value into its decimal string representation, padded on
  the left with spaces so that the result is 25 characters wide; longer
  strings are cut off on the left. The original has no name for it, IDR
  lists it as sub_005D39D8. The pure core now lives in
  AHNHelpers.Zahl25; this wrapper keeps the historic call sites intact. }
function zahl25(wert: Extended): string;
begin
  Result := AHNHelpers.Zahl25(wert);
end;


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

{ The local function of the original at the address 005D3A70. It computes
  the age of a person at the day of the wedding. The result is written
  into the variable "ergebnis", the fourth parameter of the function; the
  original has no result of its own. The forward declaration is needed
  because the methods that call it come first in this file. }
procedure altersberechnung(gebtag, gebmonat, gebjahr: string; var ergebnis: string;
  stjahr, stmonat, sttag, taufjahr, taufmonat, tauftag: string); forward;

{ sub_005D7C50 (the original's local "Wochentag") is now the pure service
  AHNHelpers.WochentagName (address comment there). It maps a German date
  "day.month.year" to 'So'..'Sa' and returns '' when the date is unreadable.
  The seven wrappers wt33..wt39 keep the BDE reads and the label handling;
  no weekday computation remains in the host. }

procedure TForm1.listen_akt;
var
  s: string;
begin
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

  DataModule2.tblPersonen7.Open;
  DataModule2.tblPersonen7.IndexName := '';
  DataModule2.tblPersonen7.First;
  DataModule2.tblPersonen7.Refresh;

  //005F0B9E: alle Ziel-Listen leeren. Die Comboboxen werden - wie im
  //Original - ueber den globalen Form1-Zeiger angesprochen, nicht ueber
  //Self; ComboBox5 und ComboBox26 werden im Original nicht geleert.
  Form14.lstOrte.Clear;
  Form28.lstNamen.Clear;
  Form29.lstQuellen.Clear;
  Form36.lstBerufe.Clear;
  Form39.lstHofnamen.Clear;
  Form1.DetailsFrame.cmbWert1.Clear;
  Form1.DetailsFrame.cmbWert2.Clear;
  Form1.DetailsFrame.cmbWert3.Clear;
  Form1.BearbeitenFrame.cmbWert4.Clear;
  Form1.BearbeitenFrame.cmbWert6.Clear;
  Form1.BearbeitenFrame.cmbWert7.Clear;
  Form1.BearbeitenFrame.cmbWert8.Clear;
  Form1.BearbeitenFrame.cmbWert9.Clear;
  Form1.DetailsFrame.cmbWert10.Clear;
  Form1.DetailsFrame.cmbWert11.Clear;
  Form1.DetailsFrame.cmbWert12.Clear;
  Form1.DetailsFrame.cmbWert13.Clear;
  Form1.DetailsFrame.cmbWert14.Clear;
  Form1.DetailsFrame.cmbWert15.Clear;
  Form1.DetailsFrame.cmbWert16.Clear;
  Form1.DetailsFrame.cmbWert17.Clear;
  Form1.DetailsFrame.cmbWert18.Clear;
  Form1.DetailsFrame.cmbWert19.Clear;
  Form1.EheFrame.cmbWert20.Clear;
  Form1.EheFrame.cmbWert21.Clear;
  Form1.EheFrame.cmbWert22.Clear;
  Form1.EheFrame.cmbWert23.Clear;
  Form1.EheFrame.cmbWert24.Clear;
  Form1.EheFrame.cmbWert25.Clear;

  DataModule2.tblNachnamen.Close;
  DataModule2.tblNachnamen.EmptyTable;
  DataModule2.tblNachnamen.Open;
  DataModule2.tblNachnamen.IndexName := 'nam_';
  DataModule2.tblOrte.Open;
  DataModule2.tblOrte.First;

  //005F0DDF: Ortsdatensaetze, die nur aus Leerfeldern bestehen, loeschen.
  while not DataModule2.tblOrte.Eof do
  begin
    if Trim(DataModule2.tblOrteAbk.AsString + DataModule2.tblOrtePLZ.AsString +
            DataModule2.tblOrteGde.AsString + DataModule2.tblOrteLkr.AsString +
            DataModule2.tblOrteRegBez.AsString + DataModule2.tblOrteBland.AsString +
            DataModule2.tblOrteLand.AsString + DataModule2.tblOrtePfr.AsString +
            DataModule2.tblOrteGov.AsString + DataModule2.tblOrteMaid.AsString +
            DataModule2.tblOrteLg.AsString + DataModule2.tblOrteBg.AsString) = '' then
      DataModule2.tblOrte.Delete;
    DataModule2.tblOrte.Next;
  end;

  DataModule2.tblOrte.Open;
  DataModule2.tblOrte.IndexName := 'ort_';
  DataModule2.tblBerufe.Close;
  DataModule2.tblBerufe.EmptyTable;
  DataModule2.tblBerufe.Open;
  DataModule2.tblBerufe.IndexName := 'ber';
  DataModule2.tblHofnamen.Close;
  DataModule2.tblHofnamen.EmptyTable;
  DataModule2.tblHofnamen.Open;
  DataModule2.tblHofnamen.IndexName := '';
  DataModule2.tblGedcomQuellenTitel.Open;
  DataModule2.tblGedcomQuellenTitel.First;

  //005F0FCE: Quellendatensaetze, die nur aus Leerfeldern bestehen, loeschen.
  while not DataModule2.tblGedcomQuellenTitel.Eof do
  begin
    if Trim(DataModule2.tblGedcomQuellenTitelAbk.AsString + DataModule2.tblGedcomQuellenTitelEreig.AsString +
            DataModule2.tblGedcomQuellenTitelVon.AsString + DataModule2.tblGedcomQuellenTitelBis.AsString +
            DataModule2.tblGedcomQuellenTitelStandort.AsString + DataModule2.tblGedcomQuellenTitelPubl.AsString +
            DataModule2.tblGedcomQuellenTitelRep.AsString + DataModule2.tblGedcomQuellenTitelBem.AsString +
            DataModule2.tblGedcomQuellenTitelBestand.AsString + DataModule2.tblGedcomQuellenTitelMed.AsString) = '' then
      DataModule2.tblGedcomQuellenTitel.Delete;
    DataModule2.tblGedcomQuellenTitel.Next;
  end;

  DataModule2.tblGedcomQuellenTitel.Open;
  DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';

  //005F110E: fehlende Eintraege aus Table17 in die Nachtabellen
  //uebernehmen (Namen zusaetzlich in die Namens-Comboboxen).
  while not DataModule2.tblPersonen7.Eof do
  begin
    if Trim(DataModule2.tblPersonen7Name.AsString) <> '' then
      if not DataModule2.tblNachnamen.FindKey([Trim(DataModule2.tblPersonen7Name.AsString)]) then
      begin
        DataModule2.tblNachnamen.Append;
        DataModule2.tblNachnamenName.AsString := Trim(DataModule2.tblPersonen7Name.AsString);
        BearbeitenFrame.cmbWert4.Items.Add(Trim(DataModule2.tblPersonen7Name.AsString));
        DetailsFrame.cmbWert10.Items.Add(Trim(DataModule2.tblPersonen7Name.AsString));
        DataModule2.tblNachnamen.Post;
      end;

    if Trim(DataModule2.tblPersonen7Beruf.AsString) <> '' then
      if not DataModule2.tblBerufe.FindKey([Trim(DataModule2.tblPersonen7Beruf.AsString)]) then
      begin
        DataModule2.tblBerufe.Append;
        DataModule2.tblBerufeOcc.AsString := Trim(DataModule2.tblPersonen7Beruf.AsString);
        DataModule2.tblBerufe.Post;
      end;

    if Trim(DataModule2.tblPersonen7Hausname.AsString) <> '' then
      if not DataModule2.tblHofnamen.FindKey([Trim(DataModule2.tblPersonen7Hausname.AsString)]) then
      begin
        DataModule2.tblHofnamen.Append;
        DataModule2.tblHofnamenHofname.AsString := Trim(DataModule2.tblPersonen7Hausname.AsString);
        DataModule2.tblHofnamen.Post;
      end;

    if Trim(DataModule2.tblPersonen7Taufort.AsString) <> '' then
      if not DataModule2.tblOrte.FindKey([Trim(DataModule2.tblPersonen7Taufort.AsString)]) then
      begin
        DataModule2.tblOrte.Append;
        DataModule2.tblOrteOrt.AsString := Trim(DataModule2.tblPersonen7Taufort.AsString);
        DataModule2.tblOrte.Post;
      end;

    if Trim(DataModule2.tblPersonen7Gebort.AsString) <> '' then
      if not DataModule2.tblOrte.FindKey([Trim(DataModule2.tblPersonen7Gebort.AsString)]) then
      begin
        DataModule2.tblOrte.Append;
        DataModule2.tblOrteOrt.AsString := Trim(DataModule2.tblPersonen7Gebort.AsString);
        DataModule2.tblOrte.Post;
      end;

    if Trim(DataModule2.tblPersonen7Stort.AsString) <> '' then
      if not DataModule2.tblOrte.FindKey([Trim(DataModule2.tblPersonen7Stort.AsString)]) then
      begin
        DataModule2.tblOrte.Append;
        DataModule2.tblOrteOrt.AsString := Trim(DataModule2.tblPersonen7Stort.AsString);
        DataModule2.tblOrte.Post;
      end;

    if Trim(DataModule2.tblPersonen7Begort.AsString) <> '' then
      if not DataModule2.tblOrte.FindKey([Trim(DataModule2.tblPersonen7Begort.AsString)]) then
      begin
        DataModule2.tblOrte.Append;
        DataModule2.tblOrteOrt.AsString := Trim(DataModule2.tblPersonen7Begort.AsString);
        DataModule2.tblOrte.Post;
      end;

    if Trim(DataModule2.tblPersonen7Quelle.AsString) <> '' then
      if not DataModule2.tblGedcomQuellenTitel.FindKey([Trim(DataModule2.tblPersonen7Quelle.AsString)]) then
      begin
        DataModule2.tblGedcomQuellenTitel.Append;
        DataModule2.tblGedcomQuellenTitelTitel.AsString := Trim(DataModule2.tblPersonen7Quelle.AsString);
        DataModule2.tblGedcomQuellenTitel.Post;
      end;

    if Trim(DataModule2.tblPersonen7Quellet.AsString) <> '' then
      if not DataModule2.tblGedcomQuellenTitel.FindKey([Trim(DataModule2.tblPersonen7Quellet.AsString)]) then
      begin
        DataModule2.tblGedcomQuellenTitel.Append;
        DataModule2.tblGedcomQuellenTitelTitel.AsString := Trim(DataModule2.tblPersonen7Quellet.AsString);
        DataModule2.tblGedcomQuellenTitel.Post;
      end;

    if Trim(DataModule2.tblPersonen7Quelleg.AsString) <> '' then
      if not DataModule2.tblGedcomQuellenTitel.FindKey([Trim(DataModule2.tblPersonen7Quelleg.AsString)]) then
      begin
        DataModule2.tblGedcomQuellenTitel.Append;
        DataModule2.tblGedcomQuellenTitelTitel.AsString := Trim(DataModule2.tblPersonen7Quelleg.AsString);
        DataModule2.tblGedcomQuellenTitel.Post;
      end;

    if Trim(DataModule2.tblPersonen7Quelles.AsString) <> '' then
      if not DataModule2.tblGedcomQuellenTitel.FindKey([Trim(DataModule2.tblPersonen7Quelles.AsString)]) then
      begin
        DataModule2.tblGedcomQuellenTitel.Append;
        DataModule2.tblGedcomQuellenTitelTitel.AsString := Trim(DataModule2.tblPersonen7Quelles.AsString);
        DataModule2.tblGedcomQuellenTitel.Post;
      end;

    if Trim(DataModule2.tblPersonen7Quelleb.AsString) <> '' then
      if not DataModule2.tblGedcomQuellenTitel.FindKey([Trim(DataModule2.tblPersonen7Quelleb.AsString)]) then
      begin
        DataModule2.tblGedcomQuellenTitel.Append;
        DataModule2.tblGedcomQuellenTitelTitel.AsString := Trim(DataModule2.tblPersonen7Quelleb.AsString);
        DataModule2.tblGedcomQuellenTitel.Post;
      end;

    DataModule2.tblPersonen7.Next;
  end;

  DataModule2.tblEhen4.Open;
  DataModule2.tblEhen4.First;

  //005F1B76: dasselbe fuer die Orts- und Quellenfelder von Table18.
  while not DataModule2.tblEhen4.Eof do
  begin
    if Trim(DataModule2.tblEhen4Hort.AsString) <> '' then
      if not DataModule2.tblOrte.FindKey([Trim(DataModule2.tblEhen4Hort.AsString)]) then
      begin
        DataModule2.tblOrte.Append;
        DataModule2.tblOrteOrt.AsString := Trim(DataModule2.tblEhen4Hort.AsString);
        DataModule2.tblOrte.Post;
      end;

    if Trim(DataModule2.tblEhen4Saort.AsString) <> '' then
      if not DataModule2.tblOrte.FindKey([Trim(DataModule2.tblEhen4Saort.AsString)]) then
      begin
        DataModule2.tblOrte.Append;
        DataModule2.tblOrteOrt.AsString := Trim(DataModule2.tblEhen4Saort.AsString);
        DataModule2.tblOrte.Post;
      end;

    if Trim(DataModule2.tblEhen4Schort.AsString) <> '' then
      if not DataModule2.tblOrte.FindKey([Trim(DataModule2.tblEhen4Schort.AsString)]) then
      begin
        DataModule2.tblOrte.Append;
        DataModule2.tblOrteOrt.AsString := Trim(DataModule2.tblEhen4Schort.AsString);
        DataModule2.tblOrte.Post;
      end;

    if Trim(DataModule2.tblEhen4Hqu.AsString) <> '' then
      if not DataModule2.tblGedcomQuellenTitel.FindKey([Trim(DataModule2.tblEhen4Hqu.AsString)]) then
      begin
        DataModule2.tblGedcomQuellenTitel.Append;
        DataModule2.tblGedcomQuellenTitelTitel.AsString := Trim(DataModule2.tblEhen4Hqu.AsString);
        DataModule2.tblGedcomQuellenTitel.Post;
      end;

    if Trim(DataModule2.tblEhen4Saqu.AsString) <> '' then
      if not DataModule2.tblGedcomQuellenTitel.FindKey([Trim(DataModule2.tblEhen4Saqu.AsString)]) then
      begin
        DataModule2.tblGedcomQuellenTitel.Append;
        DataModule2.tblGedcomQuellenTitelTitel.AsString := Trim(DataModule2.tblEhen4Saqu.AsString);
        DataModule2.tblGedcomQuellenTitel.Post;
      end;

    if Trim(DataModule2.tblEhen4Schqu.AsString) <> '' then
      if not DataModule2.tblGedcomQuellenTitel.FindKey([Trim(DataModule2.tblEhen4Schqu.AsString)]) then
      begin
        DataModule2.tblGedcomQuellenTitel.Append;
        DataModule2.tblGedcomQuellenTitelTitel.AsString := Trim(DataModule2.tblEhen4Schqu.AsString);
        DataModule2.tblGedcomQuellenTitel.Post;
      end;

    DataModule2.tblEhen4.Next;
  end;

  DataModule2.tblOrte.First;

  //005F2095: alle Ortsnamen in die Ort-Comboboxen uebernehmen - hier
  //ohne Pruefung auf Leerstring, jedes Feld wird eingetragen.
  while not DataModule2.tblOrte.Eof do
  begin
    DetailsFrame.cmbWert1.Items.Add(Trim(DataModule2.tblOrteOrt.AsString));
    DetailsFrame.cmbWert2.Items.Add(Trim(DataModule2.tblOrteOrt.AsString));
    DetailsFrame.cmbWert3.Items.Add(Trim(DataModule2.tblOrteOrt.AsString));
    BearbeitenFrame.cmbWert6.Items.Add(Trim(DataModule2.tblOrteOrt.AsString));
    BearbeitenFrame.cmbWert7.Items.Add(Trim(DataModule2.tblOrteOrt.AsString));
    BearbeitenFrame.cmbWert8.Items.Add(Trim(DataModule2.tblOrteOrt.AsString));
    BearbeitenFrame.cmbWert9.Items.Add(Trim(DataModule2.tblOrteOrt.AsString));
    DetailsFrame.cmbWert16.Items.Add(Trim(DataModule2.tblOrteOrt.AsString));
    DetailsFrame.cmbWert17.Items.Add(Trim(DataModule2.tblOrteOrt.AsString));
    DetailsFrame.cmbWert18.Items.Add(Trim(DataModule2.tblOrteOrt.AsString));
    DetailsFrame.cmbWert19.Items.Add(Trim(DataModule2.tblOrteOrt.AsString));
    EheFrame.cmbWert20.Items.Add(Trim(DataModule2.tblOrteOrt.AsString));
    EheFrame.cmbWert21.Items.Add(Trim(DataModule2.tblOrteOrt.AsString));
    EheFrame.cmbWert22.Items.Add(Trim(DataModule2.tblOrteOrt.AsString));
    DataModule2.tblOrte.Next;
  end;

  DataModule2.tblGedcomQuellenTitel.First;

  //005F2414: alle Quellentitel in die Quellen-Comboboxen uebernehmen,
  //ebenfalls ohne Pruefung auf Leerstring.
  while not DataModule2.tblGedcomQuellenTitel.Eof do
  begin
    DetailsFrame.cmbWert11.Items.Add(Trim(DataModule2.tblGedcomQuellenTitelTitel.AsString));
    DetailsFrame.cmbWert12.Items.Add(Trim(DataModule2.tblGedcomQuellenTitelTitel.AsString));
    DetailsFrame.cmbWert13.Items.Add(Trim(DataModule2.tblGedcomQuellenTitelTitel.AsString));
    DetailsFrame.cmbWert14.Items.Add(Trim(DataModule2.tblGedcomQuellenTitelTitel.AsString));
    DetailsFrame.cmbWert15.Items.Add(Trim(DataModule2.tblGedcomQuellenTitelTitel.AsString));
    EheFrame.cmbWert23.Items.Add(Trim(DataModule2.tblGedcomQuellenTitelTitel.AsString));
    EheFrame.cmbWert24.Items.Add(Trim(DataModule2.tblGedcomQuellenTitelTitel.AsString));
    EheFrame.cmbWert25.Items.Add(Trim(DataModule2.tblGedcomQuellenTitelTitel.AsString));
    DataModule2.tblGedcomQuellenTitel.Next;
  end;

  //005F261F: Abschluss; der Aufraum-Code hinter dem Normalpfad ist nur
  //die Compiler-Verwaltung der String-Variablen, kein try..finally.
  tabenab;
  BearbeitenFrame.lblWert19.Visible := False;
  Screen.Cursor := crDefault;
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
  begin
    if DataModule2.tblPersonenNummer.AsInteger - 1 < 0 then
    begin
      DataModule2.tblPersonen.Edit;
      DataModule2.tblNummernReserve.First;
      if DataModule2.tblNummernReserve.RecordCount > 0 then
      begin
        if DataModule2.tblNummernReserveNum.AsInteger > 0 then
        begin
          DataModule2.tblPersonenNummer.AsInteger := DataModule2.tblNummernReserveNum.AsInteger;
          DataModule2.tblNummernReserve.Delete;
          if DataModule2.tblPersonenNummer.AsInteger > gIntWert120 then
            gIntWert120 := DataModule2.tblPersonenNummer.AsInteger;
        end;
      end
      else
      begin
        DataModule2.tblPersonenNummer.AsInteger := gIntWert120 + 1;
        Inc(gIntWert120);
      end;
    end;
  end;
end;

procedure TForm1.DBLookupComboBox16Exit;
begin
  //006038A8: Die Nummer eines geloeschten Datensatzes wieder benutzen
  //und neu1 aktivieren, wenn ComboBox10 einen Eintrag hat.
  if Trim(BearbeitenFrame.cmbWert4.Text) <> '' then
  begin
    if DataModule2.tblPersonenNummer.AsInteger - 1 < 0 then
    begin
      DataModule2.tblPersonen.Edit;
      DataModule2.tblNummernReserve.First;
      if DataModule2.tblNummernReserve.RecordCount > 0 then
      begin
        if DataModule2.tblNummernReserveNum.AsInteger > 0 then
        begin
          DataModule2.tblPersonenNummer.AsInteger := DataModule2.tblNummernReserveNum.AsInteger;
          DataModule2.tblNummernReserve.Delete;
          if DataModule2.tblPersonenNummer.AsInteger > gIntWert120 then
            gIntWert120 := DataModule2.tblPersonenNummer.AsInteger;
        end;
      end
      else
      begin
        DataModule2.tblPersonenNummer.AsInteger := gIntWert120 + 1;
        Inc(gIntWert120);
      end;
    end;
  end;
  if Trim(DetailsFrame.cmbWert10.Text) <> '' then
    neu1.Enabled := True;
end;

procedure TForm1.tabBearbeitenExit(Sender: TObject);
begin
  { The number of the person that is worked on is remembered, so that it
    can be looked for again later. }
  if DataModule2.tblPersonenNummer.AsInteger > 0 then
    gIntWert18 := DataModule2.tblPersonenNummer.AsInteger;

  DataModule2.tblPersonen.Edit;

  { A source that is empty is written as an empty string, so that the
    index of the table is updated. }
  if Trim(DataModule2.tblPersonenQuelle.AsString) = '' then
    DataModule2.tblPersonenQuelle.AsString := '';
  if Trim(DataModule2.tblPersonenQuelleg.AsString) = '' then
    DataModule2.tblPersonenQuelleg.AsString := '';
  if Trim(DataModule2.tblPersonenQuellet.AsString) = '' then
    DataModule2.tblPersonenQuellet.AsString := '';
  if Trim(DataModule2.tblPersonenQuelles.AsString) = '' then
    DataModule2.tblPersonenQuelles.AsString := '';
  if Trim(DataModule2.tblPersonenQuelleb.AsString) = '' then
    DataModule2.tblPersonenQuelleb.AsString := '';

  DataModule2.tblPersonen.Post;
  gModus := '';
end;

procedure TForm1.DBLookupComboBox12MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  bezeichnung, quelle: string;
  anzahl: Integer;
begin
  { The right mouse button opens an input window in which a new source
    can be entered.  The source is added to the table of the sources if
    it is not yet known.  The number of the source is written into the
    field of the record that belongs to the combo box.

    The original counts the sources that are newly added only; the
    number is therefore 0 if the source was already known. }
  bezeichnung := '';
  quelle := '';
  anzahl := 0;
  DataModule2.tblGedcomQuellenTitel.Open;
  DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
  DataModule2.tblGedcomQuellenTitel.First;
  DataModule2.tblEhen.Open;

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
        if not DataModule2.tblGedcomQuellenTitel.FindKey([quelle]) then
        begin
          Inc(anzahl);
          DataModule2.tblGedcomQuellenTitel.Append;
          DataModule2.tblGedcomQuellenTitelTitel.AsString := quelle;
          DataModule2.tblGedcomQuellenTitel.Post;
        end;

        if Sender = DetailsFrame.cmbWert12 then
        begin
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenQuelleg.AsString := IntToStr(anzahl);
          DataModule2.tblPersonen.Post;
        end
        else if Sender = DetailsFrame.cmbWert13 then
        begin
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenQuellet.AsString := IntToStr(anzahl);
          DataModule2.tblPersonen.Post;
        end
        else if Sender = DetailsFrame.cmbWert14 then
        begin
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenQuelles.AsString := IntToStr(anzahl);
          DataModule2.tblPersonen.Post;
        end
        else if Sender = DetailsFrame.cmbWert15 then
        begin
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenQuelleb.AsString := IntToStr(anzahl);
          DataModule2.tblPersonen.Post;
        end
        else if Sender = DetailsFrame.cmbWert11 then
        begin
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenQuelle.AsString := IntToStr(anzahl);
          DataModule2.tblPersonen.Post;
        end
        else if Sender = EheFrame.cmbWert23 then
        begin
          DataModule2.tblEhen.Edit;
          DataModule2.tblEhenHqu.AsString := IntToStr(anzahl);
          DataModule2.tblEhen.Post;
        end
        else if Sender = EheFrame.cmbWert24 then
        begin
          DataModule2.tblEhen.Edit;
          DataModule2.tblEhenSaqu.AsString := IntToStr(anzahl);
          DataModule2.tblEhen.Post;
        end
        else if Sender = EheFrame.cmbWert25 then
        begin
          DataModule2.tblEhen.Edit;
          DataModule2.tblEhenSchqu.AsString := IntToStr(anzahl);
          DataModule2.tblEhen.Post;
        end;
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
  DataModule2.tblPersonen6.Refresh;
  DataModule2.tblPersonen6.Open;
  DataModule2.tblPersonen6.IndexName := SUCHE_INDEX_NAME;
  DataModule2.tblPersonen6.Open;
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
  Form17.ShowModal;
end;

procedure TForm1.OrtsDatei1Click(Sender: TObject);
begin
  { 00602E00: Orts-Abfrage in Form14 bzw. Anzeige des "Aktuellen
    Orts-Namens" in Form33 wenn der globale gStrTextWert116 gesetzt ist
    und in Table13 einen Treffer liefert. }
  DataModule2.tblOrte.Open;
  DataModule2.tblOrte.IndexName := 'ort_';
  DataModule2.tblOrte.First;
  if Trim(gStrTextWert116) <> '' then
  begin
    if DataModule2.tblOrte.FindKey([gStrTextWert116]) then
    begin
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
  HatPerson, VaterFrei, MutterFrei, KindMoeglich, GeschwisterMoeglich: Boolean;
  Nummer: Integer;
  Geschlecht: string;
begin
  HatPerson := (DataModule2 <> nil) and DataModule2.tblPersonen.Active;
  if HatPerson then
    HatPerson := (DataModule2.tblPersonenNummer.AsInteger > 0) and
      not DetailsFrame.PersonenEntwurfAktiv;
  VaterFrei := False;
  MutterFrei := False;
  KindMoeglich := False;
  GeschwisterMoeglich := False;
  if HatPerson then
  begin
    VaterFrei := DataModule2.tblPersonenVater.AsInteger <= 0;
    MutterFrei := DataModule2.tblPersonenMutter.AsInteger <= 0;
    GeschwisterMoeglich := not VaterFrei or not MutterFrei;
    Geschlecht := UpperCase(Trim(DataModule2.tblPersonenGeschlecht.AsString));
    KindMoeglich := (Geschlecht = 'M') or (Geschlecht = 'W') or (Geschlecht = 'D');
  end;
  mniNeuAllgemein.Enabled := not DetailsFrame.PersonenEntwurfAktiv;
  mniNeuVater.Enabled := HatPerson and VaterFrei;
  mniNeuMutter.Enabled := HatPerson and MutterFrei;
  mniNeuKind.Enabled := HatPerson and KindMoeglich;
  mniNeuPartner.Enabled := HatPerson;
  mniNeuGeschwister.Enabled := HatPerson and GeschwisterMoeglich;
  mniVerbinden.Enabled := HatPerson;
  mniVerbindenVater.Enabled := mniNeuVater.Enabled;
  mniVerbindenMutter.Enabled := mniNeuMutter.Enabled;
  mniVerbindenKind.Enabled := mniNeuKind.Enabled;
  mniVerbindenPartner.Enabled := HatPerson;
  Vatereinfgen1.Enabled := mniNeuVater.Enabled;
  mniVaterWaehlen.Enabled := mniVerbindenVater.Enabled;
  Vaterentfernen1.Enabled := HatPerson and not VaterFrei;
  Muttereinfgen1.Enabled := mniNeuMutter.Enabled;
  mniMutterWaehlen.Enabled := mniVerbindenMutter.Enabled;
  Mutterentfernen1.Enabled := HatPerson and not MutterFrei;
  if FNeutraleEltern then
  begin
    Vatereinfgen1.Caption := 'Neue Bezugsperson 2';
    mniVaterWaehlen.Caption := 'Bezugsperson 2 w' + #228 + 'hlen';
    Vaterentfernen1.Caption := 'Bezugsperson 2 entfernen';
    Muttereinfgen1.Caption := 'Neue Bezugsperson 1';
    mniMutterWaehlen.Caption := 'Bezugsperson 1 w' + #228 + 'hlen';
    Mutterentfernen1.Caption := 'Bezugsperson 1 entfernen';
  end
  else
  begin
    Vatereinfgen1.Caption := 'Neuer Vater';
    mniVaterWaehlen.Caption := 'Vater w' + #228 + 'hlen';
    Vaterentfernen1.Caption := 'Vater entfernen';
    Muttereinfgen1.Caption := 'Neue Mutter';
    mniMutterWaehlen.Caption := 'Mutter w' + #228 + 'hlen';
    Mutterentfernen1.Caption := 'Mutter entfernen';
  end;
  Kindereinfgen1.Enabled := mniNeuKind.Enabled;
  mniKindWaehlen.Enabled := mniVerbindenKind.Enabled;
  Kinderentfernen1.Enabled := HatPerson and
    BearbeitenFrame.KinderSprungdaten.Nummer(BearbeitenFrame.grdKinder.Row, Nummer) and
    not (kbAdoptiert in BearbeitenFrame.KindBeziehungen.Beziehungen(BearbeitenFrame.grdKinder.Row));
  Verbindungeinfgen1.Enabled := HatPerson;
  mniPartnerWaehlen.Enabled := HatPerson;
  Verbindunglschen1.Enabled := HatPerson and
    BearbeitenFrame.VerbindungsSprungdaten.Nummer(BearbeitenFrame.grdVerbindungen.Row, Nummer);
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

  procedure Leere(AMenue: TMenuItem);
  begin
    while AMenue.Count > 0 do AMenue.Items[0].Free;
    AMenue.Enabled := False;
  end;

  procedure Eintrag(AMenue: TMenuItem; AArt: TFamilienMenueArt;
    AZiel: Integer; const AName: string; ATrennen: Boolean);
  var
    E: TFamilienMenueEintrag;
    J: Integer;
  begin
    if AZiel <= 0 then Exit;
    for J := 0 to AMenue.Count - 1 do
      if (AMenue.Items[J] is TFamilienMenueEintrag) and
         (TFamilienMenueEintrag(AMenue.Items[J]).Ziel = AZiel) and
         (TFamilienMenueEintrag(AMenue.Items[J]).Art = AArt) then Exit;
    E := TFamilienMenueEintrag.Create(AMenue);
    E.Bezug := Bezug;
    E.Ziel := AZiel;
    E.Art := AArt;
    E.Trennen := ATrennen;
    E.Caption := StringReplace(Trim(AName), '&', '&&', [rfReplaceAll]) +
      ' (' + IntToStr(AZiel) + ')';
    E.OnClick := FamilienaktionClick;
    AMenue.Add(E);
    AMenue.Enabled := True;
  end;

  procedure Paar(ATrennen, AGehe: TMenuItem; AArt: TFamilienMenueArt;
    AZiel: Integer; const AName: string);
  begin
    Eintrag(ATrennen, AArt, AZiel, AName, True);
    Eintrag(AGehe, AArt, AZiel, AName, False);
  end;
begin
  Leere(mniTrennenVater); Leere(mniTrennenMutter);
  Leere(mniTrennenPartner); Leere(mniTrennenKinder);
  Leere(mniGeheVater); Leere(mniGeheMutter);
  Leere(mniGehePartner); Leere(mniGeheKinder);
  if FNeutraleEltern then
  begin
    mniTrennenVater.Caption := 'Bezugsperson &2';
    mniGeheVater.Caption := 'Bezugsperson &2';
    mniTrennenMutter.Caption := 'Bezugsperson &1';
    mniGeheMutter.Caption := 'Bezugsperson &1';
  end
  else
  begin
    mniTrennenVater.Caption := '&Vater';
    mniGeheVater.Caption := '&Vater';
    mniTrennenMutter.Caption := '&Mutter';
    mniGeheMutter.Caption := '&Mutter';
  end;
  HatPerson := (DataModule2 <> nil) and DataModule2.tblPersonen.Active;
  Bezug := 0;
  if HatPerson then
  begin
    Bezug := DataModule2.tblPersonenNummer.AsInteger;
    HatPerson := (Bezug > 0) and (Bezug = FAnzeigeNummer) and
      not DetailsFrame.PersonenEntwurfAktiv;
  end;
  if HatPerson then
  begin
    if BearbeitenFrame.ElternSprungdaten.Nummer(0, Nummer) and
       (Nummer = DataModule2.tblPersonenVater.AsInteger) then
      Paar(mniTrennenVater, mniGeheVater, fmVater, Nummer,
        Copy(Trim(BearbeitenFrame.edtName.Text), Length(IntToStr(Nummer)) + 1, MaxInt));
    if BearbeitenFrame.ElternSprungdaten.Nummer(1, Nummer) and
       (Nummer = DataModule2.tblPersonenMutter.AsInteger) then
      Paar(mniTrennenMutter, mniGeheMutter, fmMutter, Nummer,
        Copy(Trim(BearbeitenFrame.edtVorname.Text), Length(IntToStr(Nummer)) + 1, MaxInt));
    for I := 0 to BearbeitenFrame.grdVerbindungen.RowCount - 1 do
      if BearbeitenFrame.VerbindungsSprungdaten.Nummer(I, Nummer) then
        Paar(mniTrennenPartner, mniGehePartner, fmPartner, Nummer,
          BearbeitenFrame.grdVerbindungen.Cells[2, I]);
    for I := 0 to BearbeitenFrame.grdKinder.RowCount - 1 do
      if (kbBiologisch in BearbeitenFrame.KindBeziehungen.Beziehungen(I)) and
         BearbeitenFrame.KinderSprungdaten.Nummer(I, Nummer) then
        Paar(mniTrennenKinder, mniGeheKinder, fmKindBiologisch, Nummer,
          BearbeitenFrame.grdKinder.Cells[2, I]);
  end;
  mniTrennen.Enabled := mniTrennenVater.Enabled or mniTrennenMutter.Enabled or
    mniTrennenPartner.Enabled or mniTrennenKinder.Enabled;
  mniGeheZu.Enabled := mniGeheVater.Enabled or mniGeheMutter.Enabled or
    mniGehePartner.Enabled or mniGeheKinder.Enabled;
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
  if (DataModule2 = nil) or not DataModule2.tblPersonen.Active or
     DetailsFrame.PersonenEntwurfAktiv or
     (DataModule2.tblPersonenNummer.AsInteger <> Bezug) or
     (FAnzeigeNummer <> Bezug) then Exit;
  if Trennen then
  begin
    if not (DataModule2.tblPersonen.State in [dsBrowse, dsEdit]) then
      raise Exception.Create('Bitte zuerst die Personeneingaben speichern oder verwerfen.');
    if Art = fmPartner then
      Hinweis := Hinweis + #13#10 + 'Alle Verbindungen dieses Paars werden entfernt.';
    if DialogDienst.Frage(Hinweis, mtConfirmation, [mbYes, mbNo], 0) <> daJa then Exit;
    if (DataModule2 = nil) or not DataModule2.tblPersonen.Active or
       DetailsFrame.PersonenEntwurfAktiv or (FAnzeigeNummer <> Bezug) or
       (DataModule2.tblPersonenNummer.AsInteger <> Bezug) or
       not (DataModule2.tblPersonen.State in [dsBrowse, dsEdit]) then Exit;
    TrenneFamilienbeziehung(Bezug, Ziel, Art);
    anzeigen;
  end
  else
    GeschwisterAuswaehlen(Ziel);
end;

procedure TForm1.TrenneFamilienbeziehung(ABezug, AZiel: Integer;
  AArt: TFamilienMenueArt);
var
  Personen, Ehen: TTable;
  Datenbank: TDatabase;
  Kind, Elternteil, Entfernt: Integer;
  Feld: string;
begin
  if (ABezug <= 0) or (AZiel <= 0) or (ABezug = AZiel) or
     (DataModule2 = nil) or not DataModule2.tblPersonen.Active or
     not (DataModule2.tblPersonen.State in [dsBrowse, dsEdit]) or
     (DataModule2.tblPersonenNummer.AsInteger <> ABezug) then
    raise Exception.Create('Die Familienbeziehung ist nicht mehr aktuell.');
  if DataModule2.tblPersonen.State = dsEdit then
    DataModule2.tblPersonen.Post;
  if DataModule2.tblPersonenNummer.AsInteger <> ABezug then
    raise Exception.Create('Die Familienbeziehung ist nicht mehr aktuell.');
  Personen := TTable.Create(nil);
  Ehen := TTable.Create(nil);
  Datenbank := nil;
  try
    Personen.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Personen.TableName := DataModule2.tblPersonen.TableName;
    Personen.Open;
    if not Personen.FindKey([AZiel]) or not Personen.FindKey([ABezug]) then
      raise Exception.Create('Die Familienperson wurde nicht gefunden.');
    Datenbank := Personen.OpenDatabase;
    if Datenbank.InTransaction then
      raise Exception.Create('Trennen innerhalb einer laufenden Transaktion ist nicht moeglich.');
    if AArt = fmPartner then
    begin
      Ehen.DatabaseName := Personen.DatabaseName;
      Ehen.TableName := DataModule2.tblEhen.TableName;
      Ehen.Open;
    end;
    Datenbank.TransIsolation := tiDirtyRead;
    Datenbank.StartTransaction;
    try
      if AArt = fmPartner then
      begin
        Entfernt := 0;
        Ehen.First;
        while not Ehen.Eof do
          if ((Ehen.FieldByName('Nummer').AsInteger = ABezug) and
              (Ehen.FieldByName('Epnum').AsInteger = AZiel)) or
             ((Ehen.FieldByName('Nummer').AsInteger = AZiel) and
              (Ehen.FieldByName('Epnum').AsInteger = ABezug)) then
          begin
            Ehen.Delete;
            Inc(Entfernt);
          end
          else Ehen.Next;
        if Entfernt = 0 then
          raise Exception.Create('Die Verbindung besteht nicht mehr.');
      end
      else
      begin
        if AArt = fmKindBiologisch then
        begin
          Kind := AZiel;
          Elternteil := ABezug;
          Feld := '';
        end
        else
        begin
          Kind := ABezug;
          Elternteil := AZiel;
          if AArt = fmVater then Feld := 'Vater' else Feld := 'Mutter';
        end;
        if not Personen.FindKey([Kind]) then
          raise Exception.Create('Das Kind wurde nicht gefunden.');
        if Feld = '' then
        begin
          if Personen.FieldByName('Vater').AsInteger = Elternteil then Feld := 'Vater'
          else if Personen.FieldByName('Mutter').AsInteger = Elternteil then Feld := 'Mutter';
        end;
        if (Feld = '') or (Personen.FieldByName(Feld).AsInteger <> Elternteil) then
          raise Exception.Create('Die Elternbeziehung besteht nicht mehr.');
        Personen.Edit;
        Personen.FieldByName(Feld).AsInteger := 0;
        Personen.Post;
      end;
      Datenbank.Commit;
    except
      if Personen.State in [dsEdit, dsInsert] then Personen.Cancel;
      if Datenbank.InTransaction then Datenbank.Rollback;
      raise;
    end;
  finally
    if Datenbank <> nil then Personen.CloseDatabase(Datenbank);
    Ehen.Free;
    Personen.Free;
  end;
  DataModule2.tblPersonen.Refresh;
  if DataModule2.tblPersonen4.Active then DataModule2.tblPersonen4.Refresh;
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
  if FNeutraleEltern and ((Sender = Vatereinfgen1) or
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
    FFamilienVerknuepfung := fvVater;
    Art := staVater;
  end
  else if (Sender = mniVerbindenMutter) or (Sender = mniMutterWaehlen) then
  begin
    if not mniVerbindenMutter.Enabled then Exit;
    FFamilienVerknuepfung := fvMutter;
    Art := staMutter;
  end
  else if (Sender = mniVerbindenKind) or (Sender = mniKindWaehlen) then
  begin
    if not mniVerbindenKind.Enabled then Exit;
    FFamilienVerknuepfung := fvKind;
    Art := staKind;
  end
  else if (Sender = mniVerbindenPartner) or (Sender = mniPartnerWaehlen) then
  begin
    if not mniVerbindenPartner.Enabled then Exit;
    FFamilienVerknuepfung := fvPartner;
    Art := staVerbindung;
  end
  else Exit;
  if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
    DataModule2.tblPersonen.Post;
  FFamilienBezug := DataModule2.tblPersonenNummer.AsInteger;
  gIntWert110 := 0;
  gIntWert111 := 0;
  SetzeSuchTitel(Art, DataModule2.tblPersonenName.AsString,
    DataModule2.tblPersonenVornamen.AsString, '', '', False);
  pagWert1.ActivePage := tabWert7;
end;

procedure TForm1.tabWert7Exit(Sender: TObject);
begin
  FFamilienVerknuepfung := fvKeine;
  FFamilienBezug := 0;
end;

procedure TForm1.VerknuepfeFamilienperson(ANummer: Integer);
var
  Personen, Ehen: TTable;
  Datenbank: TDatabase;
  Geschlecht, Feld, AnderesFeld: string;
  Bezug: Integer;
  function FuehrtZuKreis(AElternteil, AKind: Integer): Boolean;
  var
    Offen, Besucht: TList;
    Aktuell, Vater, Mutter: Integer;
  begin
    Result := False;
    Offen := TList.Create;
    Besucht := TList.Create;
    try
      Offen.Add(Pointer(AElternteil));
      while Offen.Count > 0 do
      begin
        Aktuell := Integer(Offen[Offen.Count - 1]);
        Offen.Delete(Offen.Count - 1);
        if Aktuell = AKind then
        begin
          Result := True;
          Exit;
        end;
        if (Aktuell <= 0) or (Besucht.IndexOf(Pointer(Aktuell)) >= 0) then Continue;
        Besucht.Add(Pointer(Aktuell));
        if Personen.FindKey([Aktuell]) then
        begin
          Vater := Personen.FieldByName('Vater').AsInteger;
          Mutter := Personen.FieldByName('Mutter').AsInteger;
          if Vater > 0 then Offen.Add(Pointer(Vater));
          if Mutter > 0 then Offen.Add(Pointer(Mutter));
        end;
      end;
    finally
      Besucht.Free;
      Offen.Free;
    end;
  end;
begin
  Bezug := FFamilienBezug;
  if (FFamilienVerknuepfung = fvKeine) or (Bezug <= 0) or
     (ANummer <= 0) or (Bezug = ANummer) then
    raise Exception.Create('Bitte eine andere vorhandene Person auswaehlen.');
  Personen := TTable.Create(nil);
  Ehen := TTable.Create(nil);
  Datenbank := nil;
  try
    Personen.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Personen.TableName := DataModule2.tblPersonen.TableName;
    Personen.Open;
    if not Personen.FindKey([Bezug]) then
      raise Exception.Create('Die Bezugsperson wurde nicht gefunden.');
    Geschlecht := UpperCase(Trim(Personen.FieldByName('Geschlecht').AsString));
    if FFamilienVerknuepfung = fvVater then Feld := 'Vater'
    else if FFamilienVerknuepfung = fvMutter then Feld := 'Mutter'
    else if Geschlecht = 'M' then Feld := 'Vater'
    else if Geschlecht = 'W' then Feld := 'Mutter'
    else Feld := '';
    if (FFamilienVerknuepfung = fvKind) and
       (Geschlecht <> 'M') and (Geschlecht <> 'W') and (Geschlecht <> 'D') then
      raise Exception.Create('Fuer die Beziehung Kind muss das Geschlecht der Bezugsperson bekannt sein.');
    if not Personen.FindKey([ANummer]) then
      raise Exception.Create('Die ausgewaehlte Person wurde nicht gefunden.');
    if FFamilienVerknuepfung in [fvVater, fvMutter, fvKind] then
    begin
      if ((FFamilienVerknuepfung = fvKind) and FuehrtZuKreis(Bezug, ANummer)) or
         ((FFamilienVerknuepfung <> fvKind) and FuehrtZuKreis(ANummer, Bezug)) then
        raise Exception.Create('Diese Verbindung wuerde einen Eltern-Kind-Kreis erzeugen.');
      if not Personen.FindKey([ANummer]) then
        raise Exception.Create('Die ausgewaehlte Person wurde nicht gefunden.');
      if FFamilienVerknuepfung <> fvKind then
      begin
        if (Personen.FieldByName('Vater').AsInteger = Bezug) or
           (Personen.FieldByName('Mutter').AsInteger = Bezug) then
          raise Exception.Create('Diese Verbindung wuerde einen Eltern-Kind-Kreis erzeugen.');
        Personen.FindKey([Bezug]);
      end;
      Personen.Edit;
      try
        if (FFamilienVerknuepfung = fvKind) and (Feld = '') then
        begin
          if (Personen.FieldByName('Mutter').AsInteger = Bezug) or
             (Personen.FieldByName('Vater').AsInteger = Bezug) then
            raise Exception.Create('Diese Person ist bereits als Bezugsperson eingetragen.');
          if Personen.FieldByName('Mutter').AsInteger <= 0 then
            Feld := 'Mutter'
          else
            Feld := 'Vater';
        end;
        if Personen.FieldByName(Feld).AsInteger > 0 then
          raise Exception.Create('Die Elternstelle ist bereits belegt und wird nicht ueberschrieben.');
        if Feld = 'Vater' then AnderesFeld := 'Mutter'
        else AnderesFeld := 'Vater';
        if ((FFamilienVerknuepfung = fvKind) and
            (Personen.FieldByName(AnderesFeld).AsInteger = Bezug)) or
           ((FFamilienVerknuepfung <> fvKind) and
            (Personen.FieldByName(AnderesFeld).AsInteger = ANummer)) then
          raise Exception.Create('Diese Person ist bereits als anderer Elternteil eingetragen.');
        if FFamilienVerknuepfung = fvKind then
          Personen.FieldByName(Feld).AsInteger := Bezug
        else
          Personen.FieldByName(Feld).AsInteger := ANummer;
        Personen.Post;
      except
        if Personen.State in [dsEdit, dsInsert] then Personen.Cancel;
        raise;
      end;
    end
    else if FFamilienVerknuepfung = fvPartner then
    begin
      Ehen.DatabaseName := DataModule2.tblPersonen.DatabaseName;
      Ehen.TableName := DataModule2.tblEhen.TableName;
      Ehen.Open;
      Ehen.First;
      while not Ehen.Eof do
      begin
        if ((Ehen.FieldByName('Nummer').AsInteger = Bezug) and
            (Ehen.FieldByName('Epnum').AsInteger = ANummer)) or
           ((Ehen.FieldByName('Nummer').AsInteger = ANummer) and
            (Ehen.FieldByName('Epnum').AsInteger = Bezug)) then
          raise Exception.Create('Die Verbindung besteht bereits.');
        Ehen.Next;
      end;
      Datenbank := Personen.OpenDatabase;
      if Datenbank.InTransaction then
        raise Exception.Create('Die Verbindung kann nicht in einer laufenden Transaktion angelegt werden.');
      Datenbank.TransIsolation := tiDirtyRead;
      Datenbank.StartTransaction;
      try
        Ehen.Append;
        Ehen.FieldByName('Nummer').AsInteger := Bezug;
        Ehen.FieldByName('Epnum').AsInteger := ANummer;
        Ehen.FieldByName('Verbind').AsString := 'Eheschliessung';
        Ehen.Post;
        Ehen.Append;
        Ehen.FieldByName('Nummer').AsInteger := ANummer;
        Ehen.FieldByName('Epnum').AsInteger := Bezug;
        Ehen.FieldByName('Verbind').AsString := 'Eheschliessung';
        Ehen.Post;
        Datenbank.Commit;
      except
        if Ehen.State in [dsEdit, dsInsert] then Ehen.Cancel;
        if Datenbank.InTransaction then Datenbank.Rollback;
        raise;
      end;
    end;
  finally
    if Datenbank <> nil then Personen.CloseDatabase(Datenbank);
    Ehen.Free;
    Personen.Free;
  end;
  DataModule2.tblPersonen.Refresh;
  DataModule2.tblPersonen.IndexName := '';
  DataModule2.tblPersonen.FindKey([Bezug]);
  if DataModule2.tblPersonen4.Active then DataModule2.tblPersonen4.Refresh;
end;

procedure TForm1.mnuVerbindungeinf252genPopup(Sender: TObject);
begin
  AktualisiereFamilienmenues;
end;

procedure TForm1.gridanp;
begin
  { The widths of the columns of the five grids are a part of the width of
    the grid; they are recalculated when the form is shown. }
  BearbeitenFrame.grdVerbindungen.ColWidths[1] := Round(BearbeitenFrame.grdVerbindungen.Width * 1.3 / 10);
  BearbeitenFrame.grdVerbindungen.ColWidths[2] := Round(BearbeitenFrame.grdVerbindungen.Width * 4.5 / 10);
  BearbeitenFrame.grdVerbindungen.ColWidths[3] := Round(BearbeitenFrame.grdVerbindungen.Width * 1.1 / 10);
  BearbeitenFrame.grdVerbindungen.ColWidths[4] := Round(BearbeitenFrame.grdVerbindungen.Width * 1.1 / 10);
  BearbeitenFrame.grdVerbindungen.ColWidths[5] := Round(BearbeitenFrame.grdVerbindungen.Width * 1.4 / 10);

  BearbeitenFrame.grdKinder.ColWidths[1] := Round(BearbeitenFrame.grdKinder.Width * 1.3 / 10);
  BearbeitenFrame.grdKinder.ColWidths[2] := Round(BearbeitenFrame.grdKinder.Width * 4.5 / 10);
  BearbeitenFrame.grdKinder.ColWidths[3] := Round(BearbeitenFrame.grdKinder.Width * 1.1 / 10);
  BearbeitenFrame.grdKinder.ColWidths[4] := Round(BearbeitenFrame.grdKinder.Width * 1.1 / 10);
  BearbeitenFrame.grdKinder.ColWidths[5] := Round(BearbeitenFrame.grdKinder.Width * 1.4 / 10);

  EheFrame.grdPartner.ColWidths[0] := Round(EheFrame.grdPartner.Width * 1.3 / 10);
  EheFrame.grdPartner.ColWidths[1] := Round(EheFrame.grdPartner.Width * 4.5 / 10);
  EheFrame.grdPartner.ColWidths[2] := Round(EheFrame.grdPartner.Width * 1.2 / 10);
  EheFrame.grdPartner.ColWidths[3] := Round(EheFrame.grdPartner.Width * 1.2 / 10);
  EheFrame.grdPartner.ColWidths[4] := Round(EheFrame.grdPartner.Width * 1.5 / 10);

  { Schritt 6: statt GeschwisterFrame.SetzeSpaltenbreiten meldet der Host;
    die Sicht legt die Breiten selbst neu fest. }
  MeldeGeschwisterSpaltenbreiten;

  BearbeitenFrame.grdListe.ColWidths[0] := Round(BearbeitenFrame.grdListe.Width * 1.3 / 10);
  BearbeitenFrame.grdListe.ColWidths[1] := Round(BearbeitenFrame.grdListe.Width * 5.3 / 10);
  BearbeitenFrame.grdListe.ColWidths[2] := Round(BearbeitenFrame.grdListe.Width * 1.2 / 10);
  BearbeitenFrame.grdListe.ColWidths[3] := Round(BearbeitenFrame.grdListe.Width * 1.6 / 10);
end;

procedure TForm1.NamensListeeditieren1Click(Sender: TObject);
begin
  DataModule2.tblNachnamen.Open;

  DataModule2.tblNachnamen.First;

  Form28.ShowModal;

end;

procedure TForm1.DBLookupComboBox4MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  bezeichnung: string;
begin
  { The right mouse button opens an input window in which a new place
    can be entered.  The place is added to the table of the places if it
    is not yet known and is then written into the field of the record
    that belongs to the combo box the mouse click was made in. }
  gStrTextWert115 := '';
  bezeichnung := '';
  DataModule2.tblOrte.Open;
  DataModule2.tblEhen.Open;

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
    if InputQuery(bezeichnung, 'Ortsname: ', gStrTextWert115) then
      if Trim(gStrTextWert115) <> '' then
      begin
        if not DataModule2.tblOrte.FindKey([gStrTextWert115]) then
        begin
          DataModule2.tblOrte.Append;
          DataModule2.tblOrteOrt.AsString := gStrTextWert115;
          DataModule2.tblOrte.Post;
        end;

        if (Sender = BearbeitenFrame.cmbWert6) or (Sender = DetailsFrame.cmbWert16) then
        begin
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenGebort.AsString := gStrTextWert115;
          DataModule2.tblPersonen.Post;
        end
        else if (Sender = BearbeitenFrame.cmbWert7) or (Sender = DetailsFrame.cmbWert17) then
        begin
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenTaufort.AsString := gStrTextWert115;
          DataModule2.tblPersonen.Post;
        end
        else if (Sender = BearbeitenFrame.cmbWert8) or (Sender = DetailsFrame.cmbWert18) then
        begin
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenStort.AsString := gStrTextWert115;
          DataModule2.tblPersonen.Post;
        end
        else if (Sender = BearbeitenFrame.cmbWert9) or (Sender = DetailsFrame.cmbWert19) then
        begin
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenBegort.AsString := gStrTextWert115;
          DataModule2.tblPersonen.Post;
        end
        else if (Sender = DetailsFrame.cmbWert1) or (Sender = EheFrame.cmbWert20) then
        begin
          DataModule2.tblEhen.Edit;
          DataModule2.tblEhenHort.AsString := gStrTextWert115;
          DataModule2.tblEhen.Post;
        end
        else if (Sender = DetailsFrame.cmbWert2) or (Sender = EheFrame.cmbWert21) then
        begin
          DataModule2.tblEhen.Edit;
          DataModule2.tblEhenSaort.AsString := gStrTextWert115;
          DataModule2.tblEhen.Post;
        end
        else if (Sender = DetailsFrame.cmbWert3) or (Sender = EheFrame.cmbWert22) then
        begin
          DataModule2.tblEhen.Edit;
          DataModule2.tblEhenSchort.AsString := gStrTextWert115;
          DataModule2.tblEhen.Post;
        end
        else if Sender = AdresseFrame.cmbAdressort then
        begin
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenOrt.AsString := gStrTextWert115;
          DataModule2.tblPersonen.Post;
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
  DataModule2.tblNachnamen.Open;
  DataModule2.tblEhen.Open;
  bezeichnung := 'Neuer Name';

  if Button = mbRight then
  begin
    if InputQuery(bezeichnung, 'Name: ', name) then
      if Trim(name) <> '' then
      begin
        if not DataModule2.tblNachnamen.FindKey([name]) then
        begin
          DataModule2.tblNachnamen.Append;
          DataModule2.tblNachnamenName.AsString := name;
          DataModule2.tblNachnamen.Post;
        end;

        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenName.AsString := name;
        DataModule2.tblPersonen.Post;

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

procedure TForm1.DBGrid3Exit(Sender: TObject);
begin
  if FAdoptionWeiter then Exit;
  if FAdoptionArt <> '' then
    AdoptionAbbrechen;
end;

procedure TForm1.DBGrid3KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  //006059E4: 'Esc' nimmt die Auswahl zurueck.
  if Key = VK_ESCAPE then
  begin
    AdoptionAbbrechen;
    BearbeitenFrame.dbcKistat.SetFocus;
    Key := 0;
  end;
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
  if (FAdoptionArt = '') or
     (not DataModule2.tblPersonen.Active) or
     (DataModule2.tblPersonenNummer.AsInteger <> FAdoptionPerson) then
  begin
    AdoptionAbbrechen;
    Exit;
  end;
  if not DataModule2.cdsAdoptiveltern.Active or DataModule2.cdsAdoptiveltern.IsEmpty then Exit;
  nummer := DataModule2.cdsAdoptiveltern.FieldByName('Nummer').AsInteger;
  if nummer <= 0 then Exit;
  if (FAdoptionArt = 'VM') and (FAdoptionVater = 0) then
  begin
    FAdoptionVater := nummer;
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
  DataModule2.tblAdoptionen.Open;
  DataModule2.tblAdoptionen.IndexName := '';
  try
    BearbeitenFrame.dbcKistat.AuswahlAusstehend := False;
    DataModule2.tblPersonen.Edit;
    FAdoptionSetztText := True;
    try
      DataModule2.tblPersonenKistat.AsString := FAdoptionArt;
    finally
      FAdoptionSetztText := False;
    end;
    if DataModule2.tblAdoptionen.FindKey([DataModule2.tblPersonenNummer.AsInteger]) then
      DataModule2.tblAdoptionen.Edit
    else
    begin
      DataModule2.tblAdoptionen.Append;
      DataModule2.tblAdoptionenNummer.AsInteger := DataModule2.tblPersonenNummer.AsInteger;
    end;
    if FAdoptionArt = 'V' then
      DataModule2.tblAdoptionenAv.AsInteger := nummer;
    if FAdoptionArt = 'M' then
      DataModule2.tblAdoptionenAm.AsInteger := nummer;
    if FAdoptionArt = 'VM' then
    begin
      DataModule2.tblAdoptionenAv.AsInteger := FAdoptionVater;
      DataModule2.tblAdoptionenAm.AsInteger := nummer;
    end;
    DataModule2.tblAdoptionen.Post;
  except
    if DataModule2.tblAdoptionen.State in [dsEdit, dsInsert] then
      DataModule2.tblAdoptionen.Cancel;
    if DataModule2.tblPersonen.Active and
       (DataModule2.tblPersonenNummer.AsInteger = FAdoptionPerson) and
       (DataModule2.tblPersonen.State in [dsEdit, dsInsert]) then
    begin
      FAdoptionSetztText := True;
      try
        DataModule2.tblPersonenKistat.AsString := FAdoptionAlt;
      finally
        FAdoptionSetztText := False;
      end;
    end;
    AdoptionAbbrechen;
    raise;
  end;
  FAdoptionAlt := BearbeitenFrame.dbcKistat.Text;
  FAdoptionArt := '';
  FAdoptionVater := 0;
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
  anzahl: Integer;
begin
  { The right mouse button opens an input window in which a new source of
    a marriage or of a divorce can be entered.  The source is added to
    the table of the sources if it is not yet known; the number of the
    source is written into the field of the marriage. }
  bezeichnung := '';
  quelle := '';
  anzahl := 0;
  DataModule2.tblGedcomQuellenTitel.Open;
  DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
  DataModule2.tblGedcomQuellenTitel.First;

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
        if not DataModule2.tblGedcomQuellenTitel.FindKey([quelle]) then
        begin
          Inc(anzahl);
          DataModule2.tblGedcomQuellenTitel.Append;
          DataModule2.tblGedcomQuellenTitelTitel.AsString := quelle;
          DataModule2.tblGedcomQuellenTitel.Post;
        end;

        if Sender = EheFrame.cmbWert23 then
        begin
          DataModule2.tblEhen.Edit;
          DataModule2.tblEhenHqu.AsString := IntToStr(anzahl);
          DataModule2.tblEhen.Post;
        end
        else if Sender = EheFrame.cmbWert24 then
        begin
          DataModule2.tblEhen.Edit;
          DataModule2.tblEhenSaqu.AsString := IntToStr(anzahl);
          DataModule2.tblEhen.Post;
        end
        else if Sender = EheFrame.cmbWert25 then
        begin
          DataModule2.tblEhen.Edit;
          DataModule2.tblEhenSchqu.AsString := IntToStr(anzahl);
          DataModule2.tblEhen.Post;
        end;
      end;
  end;
end;

procedure TForm1.DBLookupComboBox19Click;
begin
  DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';

end;

procedure TForm1.DBComboBox3Enter(Sender: TObject);
begin
  if (FAdoptionArt = '') and DataModule2.tblPersonen.Active then
  begin
    FAdoptionAlt := BearbeitenFrame.dbcKistat.Text;
    FAdoptionPerson := DataModule2.tblPersonenNummer.AsInteger;
  end;
end;

procedure TForm1.AdoptionAbbrechen;
begin
  BearbeitenFrame.dbcKistat.AuswahlAusstehend := False;
  if (FAdoptionArt <> '') and DataModule2.tblPersonen.Active and
     (DataModule2.tblPersonenNummer.AsInteger = FAdoptionPerson) then
  begin
    FAdoptionSetztText := True;
    try
      BearbeitenFrame.dbcKistat.Text := FAdoptionAlt;
      FAdoptionAbgebrochen := True;
    finally
      FAdoptionSetztText := False;
    end;
  end;
  FAdoptionArt := '';
  FAdoptionVater := 0;
  BearbeitenFrame.pnlAdoptiveltern.Visible := False;
end;

procedure TForm1.LadeAdoptiveltern(AuswahlBehalten: Boolean);
var
  Ehen: TQuery;
  Auswahl: Integer;
begin
  Auswahl := 0;
  if AuswahlBehalten and DataModule2.cdsAdoptiveltern.Active and
     not DataModule2.cdsAdoptiveltern.IsEmpty then
    Auswahl := DataModule2.cdsAdoptiveltern.FieldByName('Nummer').AsInteger;
  DataModule2.qryAdoptiveltern.Close;
  DataModule2.qryAdoptiveltern.DatabaseName := DataModule2.tblPersonen.DatabaseName;
  DataModule2.qryAdoptiveltern.SQL.Clear;
  DataModule2.qryAdoptiveltern.SQL.Add(
    'select nummer, vater, mutter, name, vornamen, gebjahr, stjahr from awd');
  DataModule2.qryAdoptiveltern.SQL.Add('order by name,vornamen,gebjahr,nummer');
  Ehen := TQuery.Create(nil);
  try
    Ehen.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Ehen.SQL.Text := 'select nummer, epnum from mrg';
    DataModule2.qryAdoptiveltern.Open;
    Ehen.Open;
    DataModule2.dscAdoptiveltern.DataSet := nil;
    BaueAdoptionKandidaten(DataModule2.qryAdoptiveltern, Ehen,
      DataModule2.cdsAdoptiveltern, FAdoptionPerson,
      DataModule2.tblPersonenVater.AsInteger, DataModule2.tblPersonenMutter.AsInteger,
      DataModule2.tblPersonenTaufpat.AsString,
      BearbeitenFrame.chkAdoptionZeitfilter.Checked);
  finally
    Ehen.Free;
    DataModule2.qryAdoptiveltern.Close;
  end;
  if Auswahl > 0 then
    DataModule2.cdsAdoptiveltern.Locate('Nummer', Auswahl, []);
  DataModule2.dscAdoptiveltern.DataSet := DataModule2.cdsAdoptiveltern;
end;

procedure TForm1.AdoptionZeitfilterClick(Sender: TObject);
var
  AlterCursor: TCursor;
begin
  if FAdoptionFilterSetzen or (FAdoptionArt = '') then Exit;
  if not DataModule2.tblPersonen.Active or
     (DataModule2.tblPersonenNummer.AsInteger <> FAdoptionPerson) then
  begin
    AdoptionAbbrechen;
    Exit;
  end;
  AlterCursor := Screen.Cursor;
  Screen.Cursor := crHourGlass;
  try
    try
      LadeAdoptiveltern(True);
    except
      AdoptionAbbrechen;
      raise;
    end;
  finally
    Screen.Cursor := AlterCursor;
  end;
end;

procedure TForm1.AdoptivelternAnzeigen(const AArt: string);
begin
  LadeAdoptiveltern(False);
  if AArt = 'V' then
    BearbeitenFrame.lblWert81.Caption := 'Adoptiv-Vater';
  if AArt = 'M' then
    BearbeitenFrame.lblWert81.Caption := 'Adoptiv-Mutter';
  BearbeitenFrame.dbgPersonen.DataSource := DataModule2.dscAdoptiveltern;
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

procedure TForm1.DBComboBox3Change(Sender: TObject);
var
  Art: string;
begin
  if FAdoptionSetztText then Exit;
  FAdoptionAbgebrochen := False;
  if (FAdoptionArt <> '') and
     (not DataModule2.tblPersonen.Active or
      (DataModule2.tblPersonenNummer.AsInteger <> FAdoptionPerson)) then
  begin
    FAdoptionArt := '';
    FAdoptionVater := 0;
    BearbeitenFrame.dbcKistat.AuswahlAusstehend := False;
    BearbeitenFrame.pnlAdoptiveltern.Visible := False;
  end;
  Art := UpperCase(BearbeitenFrame.dbcKistat.Text);
  if (Art <> 'V') and (Art <> 'M') and (Art <> 'VM') then
  begin
    FAdoptionArt := '';
    FAdoptionVater := 0;
    BearbeitenFrame.dbcKistat.AuswahlAusstehend := False;
    BearbeitenFrame.pnlAdoptiveltern.Visible := False;
    Exit;
  end;
  if not BearbeitenFrame.dbcKistat.Focused or
     not DataModule2.tblPersonen.Active or
     (DataModule2.tblPersonenNummer.AsInteger <> FAdoptionPerson) or
     (FAdoptionPerson <= 0) then Exit;
  FAdoptionFilterSetzen := True;
  try
    BearbeitenFrame.chkAdoptionZeitfilter.Checked := True;
  finally
    FAdoptionFilterSetzen := False;
  end;
  FAdoptionArt := Art;
  FAdoptionVater := 0;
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

procedure TForm1.DBComboBox3Exit(Sender: TObject);
begin
  if (FAdoptionArt <> '') and DataModule2.tblPersonen.Active and
     (DataModule2.tblPersonenNummer.AsInteger = FAdoptionPerson) and
     (DataModule2.tblPersonen.State in [dsEdit, dsInsert]) then
    Exit;
  { The entry of the list is removed when the field is left empty. }
  if (BearbeitenFrame.dbcKistat.Text = '') and (FAdoptionAlt <> '') and
     not FAdoptionAbgebrochen and DataModule2.tblPersonen.Active and
     (FAdoptionPerson > 0) and
     (DataModule2.tblPersonenNummer.AsInteger = FAdoptionPerson) then
  begin
    DataModule2.tblAdoptionen.Open;
    DataModule2.tblAdoptionen.IndexName := '';
    if DataModule2.tblAdoptionen.FindKey([DataModule2.tblPersonenNummer.AsInteger]) then
    begin
      DataModule2.tblAdoptionen.Delete;
      eltanz;
    end;
  end;
  FAdoptionAbgebrochen := False;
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

procedure TForm1.vorf_erm2(ANummer: Integer; AText: AnsiString; var AFlag: Integer);
var
  i, a, b, c, h, hmax: Integer; {zählvariablen: 0060131F, -18, -0C, -1C, -10, -14}
  d, oo: Double;            {Kekulé-Zahlen: 006012D9, -42, -50}
  lit: AnsiString;              {bearbeitete Nummernliste: 00600FE9}
  ganstr: AnsiString;           {Zwischenergebnis der gültigen Anfragen: 00601217}
  s0, s1, s2, s3, s4: AnsiString; {Titel- und Datumsbausteine}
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
  lit := '';                          {00600FE9}
  gStrWert1 := 'Vorfahren von';   {00600FF1}
  {00601000-00601049: Der Titel ist 'Vorfahren von <Name> <Tabelle>'.
    ucase wird nicht übersprungen, bei der Reihenfolge der LStrCatN-Parts
    wird die Pushreihenfolge der Aufrufe geschützt (AE-Quirk des Original-
    compilers: die Reihenfolge der Registerpunkte muss so bleiben).}
  s1 := BearbeitenFrame.cmbWert4.Text;               {00601000}
  ucase(s1, s2);                      {00601011}
  s3 := BearbeitenFrame.dbeVornamen.Field.AsString;       {00601023}
  gUntertitel := 'Vorfahren von' + s2 + ' ' + s3; {00601039}
  {0060104E-00601097: Optional wird die Religion aus Tabelle1 angehängt.}
  if Form31.chkBekenntnis.Checked and (DataModule2.tblPersonenReligion.AsString <> '') then
    gUntertitel := gUntertitel + '; ' + DataModule2.tblPersonenReligion.AsString; {00601083}
  {006010B6-00601116: Bei vorhandenem Geburtsjahr wird es an den Titel
    angehängt;}
  if DataModule2.tblPersonenGebjahr.AsString <> '' then
    gUntertitel := gUntertitel + ', ' + DataModule2.tblPersonenGebjahr.AsString + ' - '
  else
    gUntertitel := gUntertitel + ' ( - ';
  {0060111B-00601143: das Staatsjahr schließt die Klammer.}
  if DataModule2.tblPersonenStjahr.AsString <> '' then
    gUntertitel := gUntertitel + DataModule2.tblPersonenStjahr.AsString + ')'
  else
    gUntertitel := gUntertitel + ')';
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
    if not InputQuery('Vorfahren', 'Beginn mit Kekulé-Nr.: ', gStrTextWert14) then
    begin
      {006011C9-006011D6: Abbruch: Flag, ruecksetzen, Ende.}
      AFlag := 1;
      gIntWert128 := 0;
      Exit;
    end;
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
  a := 1;                             {00601340-0060134E}
  b := 1;
  c := 1;
  h := 0;                             {00601355}
  hmax := 0;                          {0060135A}
  {0060126E-00601273: Vor der Tabellenarbeit das Formular aktualisieren.}
  Form1.Refresh;
  {00601278-006012CA: Drei Tabellen des Datenmoduls werden geoeffnet.}
  DataModule2.tblPersonen6.Open;            {00601278}
  DataModule2.tblPersonen6.IndexName := '';
  DataModule2.tblPersonen7.Open;           {00601294}
  DataModule2.tblPersonen7.IndexName := '';
  DataModule2.tblEhen4.Open;           {006012B0}
  DataModule2.tblEhen4.IndexName := 'nm';
  {006012CF-00601313: Kekul-Start (d) und der Basisfaktor 1 fuer die
    Ahnentafel-Nummern. Die Originalwerte werden als Double gefuehrt
    (Extended-Zwischenwerte des FPU-Netzes).}
  d := StrToFloat(gStrTextWert14);     {006012CF}
  oo := 1.0;
  {0060135F-00601381: Arbeits-Tabelle Table24 neu anlegen.}
  DataModule2.tblVorfahren.Close;
  DataModule2.tblVorfahren.EmptyTable;
  DataModule2.tblVorfahren.Open;
  DataModule2.tblVorfahren.IndexName := '';
  DataModule2.tblVorfahren.Append;
  DataModule2.tblVorfahrenNummer.AsInteger := ANummer; {006013B7}
  DataModule2.tblVorfahrenLfdn.AsInteger := a;         {006013C4}
  DataModule2.tblVorfahrenPp.AsInteger := b;           {006013D5}
  DataModule2.tblVorfahrenGen.AsInteger := h;          {0060142B}
  DataModule2.tblVorfahrenKek.AsFloat := d;            {006013E8}
  DataModule2.tblVorfahrenKekr.AsFloat := oo;          {006012FD}
  DataModule2.tblVorfahrenGeschlecht.AsString := AText; {0060143E}
  DataModule2.tblVorfahren.Post;                        {00601449}
  {0060147A-006014B0: Existiert die Wurzel nicht, ist nichts zu tun.}
  DataModule2.tblPersonen7.IndexName := '';             {0060147A}
  if not DataModule2.tblPersonen7.FindKey([ANummer]) then
    Exit;                                          {006014B0}
  {006014B6-006014F2: Fortschrittsanzeige setzen.}
  BearbeitenFrame.lblWert19.Caption := 'Vorfahren ermitteln';        {006014B6}
  lab18ein;
  BearbeitenFrame.lblWert18.Caption := IntToStr(b);                  {006014CD}
  BearbeitenFrame.lblWert18.Refresh;
  {006014F7-00601F23: Jede Tabellenzeile erzeugt den naechsten Schritt.
    Der Zyklus endet, wenn der Hochzaehler h die Zielgeneration
    ueberschreitet oder keine laufende Nummer mehr existiert.}
  repeat
    {006014CD-006014F2: Fortschrittszeile fuer diese Zeile setzen.}
    BearbeitenFrame.lblWert18.Caption := IntToStr(b);
    BearbeitenFrame.lblWert18.Refresh;
    {006014F7-0060151E: Datensatz der laufenden Nummer c lesen.}
    if not DataModule2.tblVorfahren.FindKey([c]) then
      Break;                                       {0060151E}
    d := DataModule2.tblVorfahrenKek.AsFloat;           {00601524}
    oo := DataModule2.tblVorfahrenKekr.AsFloat;         {00601535}
    c := c + 1;                                    {00601546}
    {00601549-00601593: Neue Generation ab der naechsten Zweierpotenz.}
    if not (Trunc(oo * 2.0) < Trunc(Exp(Ln(2) * (h + 1)))) then
      h := h + 1;
    if h > i then                                  {00601596}
      Break;                                       {0060159C}
    {006015A2-006015D1: Der Personenstammsatz zur laufenden Nummer.}
    if DataModule2.tblVorfahrenNummer.AsInteger <= 0 then
      Continue;                                    {006015AF}
    if not DataModule2.tblPersonen7.FindKey([DataModule2.tblVorfahrenNummer.AsInteger]) then
      Continue;                                    {006015D1}
    {==== Vaterzweig 006015E8-00601D8E ====
      Beide Elternteile werden fuer denselben Stammesatz geprueft; die
      Auswertung des Richtungskennzeichens (gModus) liegt in den
      Beschreibungsbloecken der Registerphase.}
    {006015E8-006015F5: Fehlt der Vater, wird nur der Mutterzweig gemacht.}
    if DataModule2.tblPersonen7Vater.AsInteger > 0 then
    begin
      {006015FB-00601636: Nummernkennung des Vaters und Duplikatscheck}
      s1 := zahl6(DataModule2.tblPersonen7Vater.AsInteger);
      if Pos(s1, lit) = 0 then
      begin
        a := a + 1;                                {00601638}
        {0060164E-0060165D: Der Vater liegt im Personenstamm (Tabelle9)}
        if DataModule2.tblPersonen6.FindKey([DataModule2.tblPersonen7Vater.AsInteger]) then
        begin
          b := b + 1;                              {00601665}
          DataModule2.tblVorfahren.Append;              {00601670}
          DataModule2.tblVorfahrenNummer.AsInteger := DataModule2.tblPersonen7Vater.AsInteger; {0060167D}
          DataModule2.tblVorfahrenLfdn.AsInteger := a;  {0060168F}
          DataModule2.tblVorfahrenPp.AsInteger := b;    {006016A2}
          DataModule2.tblVorfahrenKekr.AsFloat := oo * 2.0; {006016AD}
          DataModule2.tblVorfahrenKek.AsFloat := d * 2.0;   {006016CD}
          DataModule2.tblVorfahrenGeschlecht.AsString := 'm'; {006016F5}
          lit := lit + s1 + '*';                   {00601712}
          {0060173B-0060195B: Das Ehepaar-Register zum Vater. Ohne
            Treffer wird der Beschreibungsteil uebersprungen (00601D61).}
          if DataModule2.tblEhen4.FindKey([DataModule2.tblPersonen7Vater.AsInteger]) then {00601742}
          begin
            {00601764-00601D5B: Jede Registerzeile des Vaters ergaenzt
              die Beschreibung der Ehe; sie wird in der Arbeits-Tabelle
              Table24 aufgebaut.}
            while (not DataModule2.tblEhen4.Eof) and
                  (DataModule2.tblEhen4Epnum.AsInteger = DataModule2.tblPersonen7Vater.AsInteger) do
            begin
              {00601788-006017D3: Trauungsverhaeltnis: Ehes-Name}
              if Pos('Ehes', DataModule2.tblEhen4Verbind.AsString) > 0 then
                s2 := 'oo'
              else
                s2 := 'o-o';
              {006017E3-0060180F: Der Standesamtblock wird nur gebaut,
                wenn einer der beiden Werte gefuellt ist.}
              if (DataModule2.tblEhen4Sajahr.AsString <> '') or
                 (DataModule2.tblEhen4Saort.AsString <> '') then
              begin
                {0060191C-006019C3: Die Standesamtsdaten (S = Standesamt)
                  werden in die Datenzeile gebracht; Kennzeichnungen
                  aus dem Register kommen aus dem Formular.}
                s0 := '(S) ';
                datumNormalisieren(DataModule2.tblEhen4Satag.AsString, s4);    {0060195B}
                s0 := s0 + s4 + '.';
                datumNormalisieren(DataModule2.tblEhen4Samonat.AsString, s4); {00601971}
                s0 := s0 + s4 + '.';
                datumNormalisieren(DataModule2.tblEhen4Sajahr.AsString, s4);  {0060198E}
                s0 := s0 + s4 + '.';
                datumNormalisieren(DataModule2.tblEhen4Saort.AsString, s4);   {006019AB}
                s0 := s0 + s4;
                {006018A3-00601B76/00601C46: Je nach Richtungsmerkmal des
                  Programms ('vogr'/'Nachf') werden die Kennungen aus
                  den Form31-CheckBoxes an die Datenzeile angehaengt.}
                if Form31.chkQuellen.Checked and (DataModule2.tblEhen4Hqu.AsString <> '') then
                  s0 := s0 + ' [' + DataModule2.tblEhen4Hqu.AsString + ']';
                if Form31.chkTrauzeugen.Checked and (DataModule2.tblEhen4Satrauz.AsString <> '') then
                  s0 := s0 + '; TZ: ' + DataModule2.tblEhen4Satrauz.AsString;
                {006019D1/00601D16: Die fertige Zeile kommt in die
                  Beschreibungsspalte Hd der Tabelle Table24 (Textformel).}

                DataModule2.tblVorfahrenHd.AsString := s0;
              end;
              {00601D43-00601D4A: Row-Ende-Flag des BDE-Zeilenpuffers
                pruefen. Die naechste Registerzeile muss zum selben
                Eintrag des Vaters gehoeren.}
              DataModule2.tblEhen4.Next;
              {00601D61-00601D82: Der Zeilenwert wird bei neuen
                Hoechstwerten in die Spalte Gen geschrieben.}
              if h > hmax then
              begin
                DataModule2.tblVorfahrenGen.AsInteger := h; {00601D69}
                hmax := h;                        {00601D7F}
              end;
              DataModule2.tblVorfahren.Post;            {00601D82}
            end; {while Registerzeilen}
          end
          else                                     {00601D59}
          begin
            if h > hmax then
            begin
              DataModule2.tblVorfahrenGen.AsInteger := h;
              hmax := h;
            end;
            DataModule2.tblVorfahren.Post;              {00601D82}
          end;
        end;
      end;
    end;

    {==== Mutterzweig 00601D92-00601F01 ====
      Er wird fuer denselben Stammesatz durchgefuehrt wie der Vater;
      der bisher ergaenzte Paar-Kontext bestimmt die Beschreibung.}
    {00601D8C-00601DCF: Die Mutter wird geprueft, Duplikate werden
      uebersprungen.}
    if DataModule2.tblPersonen7Mutter.AsInteger > 0 then
    begin
      s3 := zahl6(DataModule2.tblPersonen7Mutter.AsInteger);
      if Pos(s3, lit) = 0 then
      begin
        a := a + 1;                                {00601DE4}
        {00601DF0-00601E0B: Vorkommen im Personenstamm pruefen}
        if DataModule2.tblPersonen6.FindKey([DataModule2.tblPersonen7Mutter.AsInteger]) then
        begin
          b := b + 1;                              {00601E11}
          DataModule2.tblVorfahren.Append;              {00601E14}
          DataModule2.tblVorfahrenNummer.AsInteger := DataModule2.tblPersonen7Mutter.AsInteger; {00601E29}
          DataModule2.tblVorfahrenLfdn.AsInteger := a;  {00601E3B}
          DataModule2.tblVorfahrenPp.AsInteger := b;    {00601E4E}
          DataModule2.tblVorfahrenKekr.AsFloat := oo * 2.0 + 1; {00601E59}
          DataModule2.tblVorfahrenKek.AsFloat := d * 2.0 + 1;   {00601E7F}
          DataModule2.tblVorfahrenGeschlecht.AsString := 'w'; {00601EAD}
          lit := lit + s3 + '*';                   {00601EBA}
          if h > hmax then
          begin
            DataModule2.tblVorfahrenGen.AsInteger := h;
            hmax := h;
          end;
          DataModule2.tblVorfahren.Post;                {00601F0E}
        end;
      end;
    end;
  until False;                                     {00601F1E}

  {00601F23-00601F4C: Die Fortschrittszeilen werden verborgen, die
    Zusammenfassung wird nur bei den Listen-Aufgaben gezeigt.}
  BearbeitenFrame.lblWert18.Visible := False;                         {00601F25}
  BearbeitenFrame.lblWert19.Visible := False;                         {00601F32}
  if gModus <> 'Sppr' then                  {00601F3D}
  begin
    {00601F54-00601FB7: Anzahl der Generationen (h) und geschaetzte
      Personenanzahl (Laeenge der Nummerliste / 7 gerundet + 1).}
    ganstr := IntToStr(h);                         {00601F5C}
    s1 := lit + ' Generation(en) / ' + ganstr +
          IntToStr(Round(Length(lit) / 7) + 1) + ' Person(en) gefunden.';
    ShowMessage(s1);                               {00601FB7}
  end;
  {00601FC4-00601FDB: Hauptformular am Schluss aktualisieren.}
  Form1.Refresh;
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
  if DataModule2.tblPersonen.RecordCount < 2 then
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
  if DataModule2.tblPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  if (DataModule2.tblPersonenVater.AsInteger = 0) and
     (DataModule2.tblPersonenMutter.AsInteger = 0) then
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
  if DataModule2.tblPersonen.RecordCount < 2 then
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
  if DataModule2.tblPersonen.RecordCount < 2 then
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
  DataModule2.tblGedcomQuellenTitel.Open;
  DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
  DataModule2.tblGedcomQuellenTitel.First;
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
  if DataModule2.tblPersonen.RecordCount < 2 then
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
  if DataModule2.tblPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  Form3.adrschreib;
end;

procedure TForm1.tabAdresseEnter(Sender: TObject);
begin
  { Der Frame bereitet die Rohdaten synchron fuer sein Label auf. }
  AdresseFrame.ZeigeTitel(DataModule2.tblPersonenName.AsString,
    DataModule2.tblPersonenVornamen.AsString);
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
var
  count: Integer;
  posk: Integer;
begin
  { 005FD6A0: In den Namen und Vornamen wird das erste Komma durch ein
    Leerzeichen ersetzt. Die Anzahl der Vornahmen wird am Ende
    gemeldet. }
  DataModule2.tblPersonen.Open;
  DataModule2.tblPersonen.First;
  count := 0;
  while not DataModule2.tblPersonen.Eof do
  begin
    if Pos(',', DataModule2.tblPersonenName.AsString) > 0 then
    begin
      DataModule2.tblPersonen.Edit;
      posk := Pos(',', DataModule2.tblPersonenName.AsString);
      DataModule2.tblPersonenName.AsString :=
        Copy(DataModule2.tblPersonenName.AsString, 1, posk - 1) + ' ' +
        Copy(DataModule2.tblPersonenName.AsString, posk + 1,
          Length(DataModule2.tblPersonenName.AsString) - posk);
      DataModule2.tblPersonen.Post;
      Inc(count);
    end;
    if Pos(',', DataModule2.tblPersonenVornamen.AsString) > 0 then
    begin
      DataModule2.tblPersonen.Edit;
      posk := Pos(',', DataModule2.tblPersonenVornamen.AsString);
      DataModule2.tblPersonenVornamen.AsString :=
        Copy(DataModule2.tblPersonenVornamen.AsString, 1, posk - 1) + ' ' +
        Copy(DataModule2.tblPersonenVornamen.AsString, posk + 1,
          Length(DataModule2.tblPersonenVornamen.AsString) - posk);
      DataModule2.tblPersonen.Post;
      Inc(count);
    end;
    DataModule2.tblPersonen.Next;
  end;
  ShowMessage(IntToStr(count) + ' Ersetzungen vorgenommen.');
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
  try
    gIntWert119 := 0;
    if DataModule2.tblPersonenNummer.AsInteger > 0 then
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
  end;
  tabenab;
  ChDir(voldir);
  BearbeitenFrame.lblHofname.Visible := True;
  BearbeitenFrame.lblVater.Visible := True;
  DataModule2.tblPersonen.Open;
  DataModule2.tblPersonen.IndexName := '';
  DataModule2.tblPersonen.Last;
  gIntWert120 := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblPersonen.First;
  DataModule2.tblNummernReserve.Open;
  DataModule2.tblEhen.Open;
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
  try
    gIntWert119 := 0;
    if DataModule2.tblPersonenNummer.AsInteger > 0 then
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
  end;
  ChDir(voldir);
  listen_akt;
  DataModule2.tblPersonen.Open;
  DataModule2.tblPersonen.IndexName := '';
  DataModule2.tblPersonen.Last;
  gIntWert120 := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblPersonen.First;
  BearbeitenFrame.lblHofname.Visible := True;
  BearbeitenFrame.lblVater.Visible := True;
  DataModule2.tblEhen.Close;
  DataModule2.tblEhen.Open;
  anzeigen;
end;

procedure TForm1.Edit13Exit(Sender: TObject);
begin
  { The date of the separation was left: the weekday is shown again and the date is checked. }
  wt39;
  datcheck(DetailsFrame.edtWert15.Text, DetailsFrame.edtWert14.Text, DetailsFrame.edtWert13.Text);
end;


procedure TForm1.pagWert1Exit(Sender: TObject);
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.Edit6Exit(Sender: TObject);
begin
  { The date of the marriage was left: the weekday is shown again and the date is checked. }
  wt37;
  datcheck(DetailsFrame.edtWert4.Text, DetailsFrame.edtWert5.Text, DetailsFrame.edtWert6.Text);
end;


procedure TForm1.Edit10Exit(Sender: TObject);
begin
  { The date of the marriage at the registry office was left: the weekday is shown again and the date is checked. }
  wt38;
  datcheck(DetailsFrame.edtWert8.Text, DetailsFrame.edtWert9.Text, DetailsFrame.edtWert10.Text);
end;


procedure TForm1.FormActivate(Sender: TObject);
begin
  { The field for the name of the father gets the input. }
  BearbeitenFrame.dbeVornamen.SetFocus;
end;

procedure TForm1.DBCheckBox1Exit(Sender: TObject);
begin
  DataModule2.tblPersonen.Refresh;

end;

procedure TForm1.ComboBox5Change(Sender: TObject);
begin
  { The field for the name gets the input. }

  DetailsFrame.edtWert4.SetFocus;

end;

procedure TForm1.DBEdit47Exit(Sender: TObject);
begin
  { The year of the baptism was left: the weekday is shown again and the date is checked. }
  wt34;
  datcheck(DetailsFrame.dbeTauftag.Text, DetailsFrame.dbeTaufmonat.Text, DetailsFrame.dbeTaufjahr.Text);
end;


procedure TForm1.DBEdit55Exit(Sender: TObject);
begin
  { The year of the burial was left: the weekday is shown again and the date is checked. }
  wt36;
  datcheck(DetailsFrame.dbeBegtag.Text, DetailsFrame.dbeBegmonat.Text, DetailsFrame.dbeBegjahr.Text);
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

procedure TForm1.DBEdit44Exit(Sender: TObject);
begin
  { The year of the birth was left: the weekday is shown again and the date is checked. }
  wt33;
  datcheck(DetailsFrame.dbeGebtag.Text, DetailsFrame.dbeGebmonat.Text, DetailsFrame.dbeGebjahr.Text);
end;


procedure TForm1.DBEdit52Exit(Sender: TObject);
begin
  { The year of the death was left: the weekday is shown again and the date is checked. }
  wt35;
  datcheck(DetailsFrame.dbeSttag.Text, DetailsFrame.dbeStmonat.Text, DetailsFrame.dbeStjahr.Text);
end;


procedure TForm1.DBEdit40Exit(Sender: TObject);
begin
  if (DetailsFrame.dbeGeschlecht.Text <> '') and
     ((Length(DetailsFrame.dbeGeschlecht.Text) <> 1) or
      (Pos(UpperCase(DetailsFrame.dbeGeschlecht.Text), 'MWDX') = 0)) then
    ShowMessage('Geschlecht: ' + DetailsFrame.dbeGeschlecht.Text + '  Okay ?');
end;


procedure TForm1.DBEdit7Exit(Sender: TObject);
begin
  if (BearbeitenFrame.dbeGeschlecht.Text <> '') and
     ((Length(BearbeitenFrame.dbeGeschlecht.Text) <> 1) or
      (Pos(UpperCase(BearbeitenFrame.dbeGeschlecht.Text), 'MWDX') = 0)) then
    ShowMessage('Geschlecht: ' + BearbeitenFrame.dbeGeschlecht.Text + '  Okay ?');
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
    DataModule2.tblPersonen6.Filter := jahrFilterText(gJahresFilter);
    DataModule2.tblPersonen6.Filtered := True;
    BearbeitenFrame.dbtNummer.Color := $00FFFF;
  end;
  DataModule2.tblPersonen6.IndexName := AUSWAHL_INDEX_NAME;
  DataModule2.tblPersonen.Refresh;
  DataModule2.tblPersonen2.Refresh;
  DataModule2.tblPersonen6.Refresh;
  DataModule2.tblPersonen5.Refresh;
  DataModule2.tblPersonen7.Open;
  DataModule2.tblPersonen7.Refresh;
  AuswahlFrame.AuswahlAktivieren;
end;

procedure TForm1.VerdrahteAuswahlFrame;
begin
  { Adresskompatibler Alias: das Grid gehoert jetzt dem Frame, der Host
    behaelt den Namen DBGrid1 (//424). Die DataSource-Injektion bleibt wie
    beim Text-Frame ausdruecklich beim Host. }
  AuswahlFrame.SetzeAuswahlAktionen(Self);
  AuswahlFrame.BindeDaten(DataModule2.tblPersonen6);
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
    DataModule2.tblPersonen6.IndexName := '';
    DataModule2.tblPersonen6.FindKey([AAuftrag.Nummer]);
  end
  else if AAuftrag.Art = asaName then
  begin
    DataModule2.tblPersonen6.IndexName := AUSWAHL_INDEX_NAME;
    DataModule2.tblPersonen6.FindNearest([AAuftrag.Name, AAuftrag.Vorname]);
  end;
end;

procedure TForm1.PersonOeffnen(ANummer: Integer);
begin
  AuswahlPersonOeffnen(Self, ANummer);
end;

procedure TForm1.AuswahlPersonOeffnen(Sender: TObject; ANummer: Integer);
begin
  { Original DBGrid1DblClick / Enter-Zweig von DBGrid1KeyDown. }
  if DataModule2.tblPersonenNummer.AsInteger > 0 then
  begin
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.FindKey([ANummer]);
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
    DataModule2.tblPersonen6.FindNearest([Chr(AKey)]);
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
  gStrWert15 := Copy(Caption, 1, 32);
  s := InputBox('Fenstertitel', 'Neuer Fenstertitel: ', gStrWert15);
  gStrWert15 := Copy(s, 1, 32);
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
  DataModule2.tblHofnamen.Open;

  DataModule2.tblHofnamen.First;

  Form39.ShowModal;

end;

procedure TForm1.Vettern1Click(Sender: TObject);
var
  startNummer, vaterNummer, mutterNummer: Integer;   //[ebp-8]/[-14]/[-1C]
  vatersVater, vatersMutter: Integer;         //[ebp-28]/[-2C] Eltern des Vaters
  muttersVater, muttersMutter: Integer;         //[ebp-30]/[-34] Eltern der Mutter
  vaterKette, mutterKette: AnsiString;     //[ebp-3C]/[-40] '*'+zahl6-Ketten
  textPuffer, suchSchluessel: AnsiString;           //[ebp-48]/[-88] Temp-Strings
  zeile, ausgabeZeile: Integer;             //EDI / naechste freie Grid-Zeile
  kettenZaehler, kettenIndex, kettenNummer: Integer;  //[ebp-5C]/[-10]/[-64] 7-Zeichen-Ketten
  buchMarke: TBookmark;                   //[ebp-24] vtbl+150 / +1A0 (Unit3-Konvention)
  vetternKette: AnsiString;              //[ebp-50] Vettern-Kette (zahl6+'*')
  partnerNummer2: Integer;              //[ebp-38] Epnum des Partners
  nichtenKette, cousinenKette: AnsiString;      //[ebp-54]/[-58] Neffen-/Cousinen-Ketten
begin
  { (0060EF34) Vettern-Auswahl: fuellt StringGrid5 mit den Verwandten
    der drei ausgewaehlten Personen. Der Frame hat 100 verwaltete
    Slots, Handler 00611746 (unten als leerer finally dokumentiert). }
  try
  //0060EF60-0060EF79: Registerkarte und 'aus1'-Menu aktivieren.
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  //0060EF7C-0060EFA9: Nummern der Startperson und ihrer beiden
  //Eltern aus Table1 (534/538/53C) merken.
  startNummer := DataModule2.tblPersonenNummer.AsInteger;       //[ebp-8]
  vaterNummer := DataModule2.tblPersonenVater.AsInteger;   //[ebp-14]
  mutterNummer := DataModule2.tblPersonenMutter.AsInteger; //[ebp-1C]
  vaterKette := '';                                  //0060EFAF
  mutterKette := '';                                  //0060EFB7
  textPuffer := '';                                     //0060EFBF
  //0060EFC4-0060F040: alle vorhandenen Zeilen und die ersten
  BearbeitenFrame.VerwerfeListenSprungdaten;
  //fuenf Spalten von StringGrid5 leeren.
  for zeile := 0 to BearbeitenFrame.grdListe.RowCount - 1 do
  begin
    BearbeitenFrame.grdListe.Cells[0, zeile] := '';              //0060EFE7
    BearbeitenFrame.grdListe.Cells[1, zeile] := '';              //0060EFFB
    BearbeitenFrame.grdListe.Cells[2, zeile] := '';              //0060F00F
    BearbeitenFrame.grdListe.Cells[3, zeile] := '';              //0060F023
    BearbeitenFrame.grdListe.Cells[4, zeile] := '';              //0060F037
  end;
  BearbeitenFrame.grdListe.RowCount := 2;                      //0060F04D
  //0060F052-0060F11B: Table9 oeffnen und die Vater-/Mutter-Nummern
  //der beiden Eltern nachschlagen (878/87C).
  DataModule2.tblPersonen6.Open;                        //0060F05A
  vatersVater := 0;
  vatersMutter := 0;
  muttersVater := 0;
  muttersMutter := 0;
  if vaterNummer > 0 then                             //0060F063
  begin
    DataModule2.tblPersonen6.IndexName := '';           //0060F06F
    DataModule2.tblPersonen6.First;                     //0060F07C
    if DataModule2.tblPersonen6.FindKey([vaterNummer]) then //0060F098
    begin
      vatersVater := DataModule2.tblPersonen6Vater.AsInteger;
      vatersMutter := DataModule2.tblPersonen6Mutter.AsInteger;
    end;
  end;
  if mutterNummer > 0 then                            //0060F0C1
  begin
    DataModule2.tblPersonen6.IndexName := '';           //0060F0CD
    DataModule2.tblPersonen6.First;                     //0060F0DA
    if DataModule2.tblPersonen6.FindKey([mutterNummer]) then //0060F0F6
    begin
      muttersVater := DataModule2.tblPersonen6Vater.AsInteger;
      muttersMutter := DataModule2.tblPersonen6Mutter.AsInteger;
    end;
  end;
  //0060F11B-0060F267: Index 'vat' ueber vatersVater - die Eltern des
  //Vaters der Startperson. Die Nummern der Maenner kommen mit '*'
  //an vaterKette, die der Frauen an mutterKette. Die Startperson selbst
  //(vaterNummer) wird ausgelassen. HIER (wie im ersten Durchlauf von
  //Basen1Click) OHNE Pos-Duplikatpruefung.
  DataModule2.tblPersonen6.IndexName := 'vat';         //0060F128
  DataModule2.tblPersonen6.First;                      //0060F135
  if (vatersVater > 0) and DataModule2.tblPersonen6.FindKey([vatersVater]) then //0060F15B
  begin
    while DataModule2.tblPersonen6Vater.AsInteger = vatersVater do //0060F261
    begin
      if DataModule2.tblPersonen6Nummer.AsInteger <> vaterNummer then //0060F17D
      begin
        textPuffer := UpperCase(DataModule2.tblPersonen6Geschlecht.AsString); //0060F199
        if textPuffer = 'M' then
          vaterKette := vaterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*' //0060F1D5 (@LStrCatN 3)
        else if textPuffer = 'W' then
          mutterKette := mutterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0060F22E (@LStrCatN 3)
      end;
      DataModule2.tblPersonen6.Next;                   //0060F23B
      if DataModule2.tblPersonen6.Eof then
        Break;                                   //0060F24F
    end;
  end;
  //0060F267-0060F44C: Index 'mut' ueber vatersMutter - analog ueber
  //die Mutter der Startperson. Hier prueft das Original vor dem
  //Anhaengen, ob 'zahl6(Nummer)+*' schon in der Kette steht
  //(@LStrPos 0060F330/0060F3DC); asymmetrischer Quirk.
  DataModule2.tblPersonen6.IndexName := 'mut';         //0060F274
  DataModule2.tblPersonen6.First;                      //0060F281
  if (vatersMutter > 0) and DataModule2.tblPersonen6.FindKey([vatersMutter]) then //0060F2A7
  begin
    while DataModule2.tblPersonen6Mutter.AsInteger = vatersMutter do //0060F436
    begin
      if DataModule2.tblPersonen6Nummer.AsInteger <> vaterNummer then //0060F2C9
      begin
        textPuffer := UpperCase(DataModule2.tblPersonen6Geschlecht.AsString); //0060F2EB
        if textPuffer = 'M' then
        begin
          suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0060F326 (@LStrCat)
          if Pos(suchSchluessel, vaterKette) = 0 then          //0060F330 (@LStrPos)
            vaterKette := vaterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0060F36B
        end
        else if textPuffer = 'W' then
        begin
          suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0060F3CE
          if Pos(suchSchluessel, mutterKette) = 0 then          //0060F3DC
            mutterKette := mutterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0060F413
        end;
      end;
      DataModule2.tblPersonen6.Next;                   //0060F420
      if DataModule2.tblPersonen6.Eof then
        Break;                                   //0060F434
    end;
  end;
  //0060F44C-0060F637: Index 'vat' ueber muttersVater - die Eltern des
  //Vaters der Mutter der Startperson. Nummer = mutterNummer wird
  //ausgelassen, mit Pos-Duplikatpruefung wie im vorigen Durchlauf.
  DataModule2.tblPersonen6.IndexName := 'vat';         //0060F459
  DataModule2.tblPersonen6.First;                      //0060F466
  if (muttersVater > 0) and DataModule2.tblPersonen6.FindKey([muttersVater]) then //0060F48C
  begin
    while DataModule2.tblPersonen6Vater.AsInteger = muttersVater do //0060F621
    begin
      if DataModule2.tblPersonen6Nummer.AsInteger <> mutterNummer then //0060F4AE
      begin
        textPuffer := UpperCase(DataModule2.tblPersonen6Geschlecht.AsString); //0060F4D3
        if textPuffer = 'M' then
        begin
          suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0060F50D
          if Pos(suchSchluessel, vaterKette) = 0 then          //0060F51B
            vaterKette := vaterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0060F556
        end
        else if textPuffer = 'W' then
        begin
          suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0060F5B9
          if Pos(suchSchluessel, mutterKette) = 0 then          //0060F5C7
            mutterKette := mutterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0060F5FE
        end;
      end;
      DataModule2.tblPersonen6.Next;                   //0060F60B
      if DataModule2.tblPersonen6.Eof then
        Break;                                   //0060F61F
    end;
  end;
  //0060F637-0060F822: Index 'mut' ueber muttersMutter - dasselbe fuer
  //die Eltern der Mutter der Startperson.
  DataModule2.tblPersonen6.IndexName := 'mut';         //0060F644
  DataModule2.tblPersonen6.First;                      //0060F651
  if (muttersMutter > 0) and DataModule2.tblPersonen6.FindKey([muttersMutter]) then //0060F677
  begin
    while DataModule2.tblPersonen6Mutter.AsInteger = muttersMutter do //0060F80C
    begin
      if DataModule2.tblPersonen6Nummer.AsInteger <> mutterNummer then //0060F699
      begin
        textPuffer := UpperCase(DataModule2.tblPersonen6Geschlecht.AsString); //0060F6BE
        if textPuffer = 'M' then
        begin
          suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0060F6F8
          if Pos(suchSchluessel, vaterKette) = 0 then          //0060F706
            vaterKette := vaterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0060F741
        end
        else if textPuffer = 'W' then
        begin
          suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0060F7A4
          if Pos(suchSchluessel, mutterKette) = 0 then          //0060F7B2
            mutterKette := mutterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0060F7E9
        end;
      end;
      DataModule2.tblPersonen6.Next;                   //0060F7F6
      if DataModule2.tblPersonen6.Eof then
        Break;                                   //0060F80A
    end;
  end;
  //0060F822-0060F82C: Index zuruecksetzen und die Startperson
  //([ebp-8]) erneut suchen.
  DataModule2.tblPersonen6.IndexName := '';            //0060F82C
  DataModule2.tblPersonen6.FindKey([startNummer]);              //0060F848
  //0060F84D-0060F8E8: Kopfzeile 0. Nummer in Spalte 0,
  //'Vetter(n) von ' + Name + ' ' + Vorname in Spalte 1
  //(@LStrCatN 4, Pushs chronologisch).
  BearbeitenFrame.grdListe.Visible := True;                   //0060F855 (dl=1)
  BearbeitenFrame.grdListe.Cells[0, 0] :=
    IntToStr(DataModule2.tblPersonen6Nummer.AsInteger); //0060F883
  BearbeitenFrame.SetzeListenSprungnummer(0, DataModule2.tblPersonen6Nummer.AsInteger);
  BearbeitenFrame.grdListe.Cells[1, 0] := 'Vetter(n) von ' +
    DataModule2.tblPersonen6Name.AsString + ' ' +
    DataModule2.tblPersonen6Vornamen.AsString;         //0060F8CF
  //0060F8ED-0060F9CD: Geburtsjahr als '* ', sonst Taufjahr als
  //'~ ' in Spalte 2; 0060F9CD-0060FA37: Sterbejahr als '+ ' in 3.
  if Trim(DataModule2.tblPersonen6Gebjahr.AsString) <> '' then
    BearbeitenFrame.grdListe.Cells[2, 0] := '* ' +
      DataModule2.tblPersonen6Gebjahr.AsString         //0060F957 (@LStrCat3)
  else if Trim(DataModule2.tblPersonen6Taufjahr.AsString) <> '' then
    BearbeitenFrame.grdListe.Cells[2, 0] := '~ ' +
      DataModule2.tblPersonen6Taufjahr.AsString;       //0060F9C8 (@LStrCat3)
  if Trim(DataModule2.tblPersonen6Stjahr.AsString) <> '' then
    BearbeitenFrame.grdListe.Cells[3, 0] := '+ ' +
      DataModule2.tblPersonen6Stjahr.AsString;         //0060FA37 (@LStrCat3)
  //0060FA3C-0060FA80: Leerzeile mit der Beschriftung 'Onkel:'
  //in Spalte 1; ausgabeZeile zeigt auf die naechste freie Zeile.
  BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1;  //0060FA49
  BearbeitenFrame.grdListe.Cells[1, BearbeitenFrame.grdListe.RowCount - 1] := 'Onkel:'; //0060FA65
  ausgabeZeile := BearbeitenFrame.grdListe.RowCount;                    //0060FA70 (EDI)
  DataModule2.tblPersonen6.IndexName := '';                //0060FA80
  //0060FA85-00610065: vaterKette enthaelt 7-Zeichen-Bloecke
  //(6 Ziffern + Kennzeichen). '#' an Position 7 markiert einen
  //bereits anderswo erschienenen Eintrag und wird uebersprungen
  //(0060FADE). Konstante 6117E8 = 7 (Single), @ROUND.
  kettenZaehler := Round(Length(vaterKette) / 7);            //0060FA9F
  for kettenIndex := 1 to kettenZaehler do
  begin
    if Copy(vaterKette, (kettenIndex - 1) * 7 + 7, 1) = '#' then
      Continue;                                      //0060FAE8 -> 00610059
    kettenNummer := StrToInt(Copy(vaterKette, (kettenIndex - 1) * 7 + 1, 6)); //0060FB14
    DataModule2.tblPersonen6.FindKey([kettenNummer]);           //0060FB2D
    //0060FB32-0060FD5B: maennliche Ketteneintraege werden als
    //eigene Zeile ausgegeben (der 'Onkel' selbst).
    if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'M' then //0060FB61
    begin
      BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1; //0060FB79
      BearbeitenFrame.grdListe.Cells[0, ausgabeZeile] :=
        IntToStr(DataModule2.tblPersonen6Nummer.AsInteger); //0060FBA7
      BearbeitenFrame.SetzeListenSprungnummer(ausgabeZeile, DataModule2.tblPersonen6Nummer.AsInteger);
      BearbeitenFrame.grdListe.Cells[1, ausgabeZeile] :=
        DataModule2.tblPersonen6Name.AsString + ' ' +
        DataModule2.tblPersonen6Vornamen.AsString;          //0060FBEE (@LStrCatN 3)
      if Trim(DataModule2.tblPersonen6Gebjahr.AsString) <> '' then
        BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '* ' +
          DataModule2.tblPersonen6Gebjahr.AsString           //0060FC76
      else if Trim(DataModule2.tblPersonen6Taufjahr.AsString) <> '' then
        BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '~ ' +
          DataModule2.tblPersonen6Taufjahr.AsString;         //0060FCE7
      if Trim(DataModule2.tblPersonen6Stjahr.AsString) <> '' then
        BearbeitenFrame.grdListe.Cells[3, ausgabeZeile] := '+ ' +
          DataModule2.tblPersonen6Stjahr.AsString;           //0060FD56
      Inc(ausgabeZeile);                                    //0060FD5B
    end;
    //0060FD5C-00610065: weibliche Ketteneintraege liefern ihre
    //Ehepartner aus Table10 (Index 'num', 0A4) als weitere Zeilen.
    //Vor dem FindKey auf Table9 wird die Position des Ketteneintrags
    //gemerkt (vtbl+150) und nach jedem Table10-Satz per vtbl+1A0
    //wiederhergestellt - sonst verliese die Schleifenbedingung
    // ihren Bezugswert.
    DataModule2.tblEhen2.IndexName := 'num';        //0060FD69
    if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'W' then //0060FD9D
    begin
      if DataModule2.tblEhen2.FindKey([DataModule2.tblPersonen6Nummer.AsInteger]) then //0060FDC9
      begin
        buchMarke := TBookmark(PChar(DataModule2.tblPersonen6.Bookmark)); //0060FDE5
        while DataModule2.tblEhen2Nummer.AsInteger =
              DataModule2.tblPersonen6Nummer.AsInteger do           //00610053
        begin
          DataModule2.tblPersonen6.FindKey([DataModule2.tblEhen2Epnum.AsInteger]); //0060FE0F
          BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1;  //0060FE21
          BearbeitenFrame.grdListe.Cells[0, ausgabeZeile] :=
            IntToStr(DataModule2.tblPersonen6Nummer.AsInteger);    //0060FE4F
          BearbeitenFrame.SetzeListenSprungnummer(ausgabeZeile, DataModule2.tblPersonen6Nummer.AsInteger);
          BearbeitenFrame.grdListe.Cells[1, ausgabeZeile] :=
            DataModule2.tblPersonen6Name.AsString + ' ' +
            DataModule2.tblPersonen6Vornamen.AsString;             //0060FE96
          if Trim(DataModule2.tblPersonen6Gebjahr.AsString) <> '' then
            BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '* ' +
              DataModule2.tblPersonen6Gebjahr.AsString              //0060FF1E
          else if Trim(DataModule2.tblPersonen6Taufjahr.AsString) <> '' then
            BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '~ ' +
              DataModule2.tblPersonen6Taufjahr.AsString;            //0060FF8F
          if Trim(DataModule2.tblPersonen6Stjahr.AsString) <> '' then
            BearbeitenFrame.grdListe.Cells[3, ausgabeZeile] := '+ ' +
              DataModule2.tblPersonen6Stjahr.AsString;              //0060FFFE
          Inc(ausgabeZeile);                                       //00610003
          DataModule2.tblEhen2.Next;                          //0061000C
          if DataModule2.tblEhen2.Eof then
            Break;                                           //00610020
          DataModule2.tblPersonen6.GotoBookmark(buchMarke);              //0061002F
        end;
      end;
    end;
  end;
  //00610065-006103B8: zweiter Kettenlauf ueber mutterKette. Anders als
  //beim vaterKette-Lauf gibt es hier KEINEN '#'-Test: jede 7-Zeichen-
  //Blocknummer wird direkt nachgeschlagen. Zu jedem Ketteneintrag
  //werden die Partner aus Table10 ('num') als Zeilen ausgegeben.
  DataModule2.tblPersonen6.IndexName := '';             //0061006F
  kettenZaehler := Round(Length(mutterKette) / 7);         //0061008E
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(mutterKette, (kettenIndex - 1) * 7 + 1, 6)); //006100C5
    DataModule2.tblPersonen6.FindKey([kettenNummer]);        //006100E4
    DataModule2.tblEhen2.IndexName := 'num';       //006100F6
    if DataModule2.tblEhen2.FindKey([DataModule2.tblPersonen6Nummer.AsInteger]) then //0061011C
    begin
      buchMarke := TBookmark(PChar(DataModule2.tblPersonen6.Bookmark)); //00610138
      while DataModule2.tblEhen2Nummer.AsInteger =
            DataModule2.tblPersonen6Nummer.AsInteger do           //006103A6
      begin
        DataModule2.tblPersonen6.FindKey([DataModule2.tblEhen2Epnum.AsInteger]); //00610162
        BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1; //00610174
        BearbeitenFrame.grdListe.Cells[0, ausgabeZeile] :=
          IntToStr(DataModule2.tblPersonen6Nummer.AsInteger); //006101A2
        BearbeitenFrame.SetzeListenSprungnummer(ausgabeZeile, DataModule2.tblPersonen6Nummer.AsInteger);
        BearbeitenFrame.grdListe.Cells[1, ausgabeZeile] :=
          DataModule2.tblPersonen6Name.AsString + ' ' +
          DataModule2.tblPersonen6Vornamen.AsString;        //006101E9
        if Trim(DataModule2.tblPersonen6Gebjahr.AsString) <> '' then
          BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '* ' +
            DataModule2.tblPersonen6Gebjahr.AsString         //00610271
        else if Trim(DataModule2.tblPersonen6Taufjahr.AsString) <> '' then
          BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '~ ' +
            DataModule2.tblPersonen6Taufjahr.AsString;       //006102E2
        if Trim(DataModule2.tblPersonen6Stjahr.AsString) <> '' then
          BearbeitenFrame.grdListe.Cells[3, ausgabeZeile] := '+ ' +
            DataModule2.tblPersonen6Stjahr.AsString;         //00610351
        Inc(ausgabeZeile);                                 //00610356
        DataModule2.tblEhen2.Next;                    //0061035F
        if DataModule2.tblEhen2.Eof then
          Break;                                     //00610373
        DataModule2.tblPersonen6.GotoBookmark(buchMarke);        //00610382
      end;
    end;
  end;
  //006103B8-0061047C: Vettern-Kette vetternKette aufbauen. Zuerst alle
  //Saetze mit Vater = vaterNummer (Index 'vat'); die Nummer der
  //Startperson selbst wird ausgelassen (ohne Pos-Pruefung).
  DataModule2.tblPersonen6.IndexName := 'vat';        //006103C5
  DataModule2.tblPersonen6.First;                     //006103D2
  vetternKette := '';                                //006103DA
  if vaterNummer > 0 then                           //006103E3
  begin
    DataModule2.tblPersonen6.FindKey([vaterNummer]);      //00610400 (ohne Treffertest)
    while DataModule2.tblPersonen6Vater.AsInteger = vaterNummer do //0061047A
    begin
      if DataModule2.tblPersonen6Nummer.AsInteger <> startNummer then
        vetternKette := vetternKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00610447
      DataModule2.tblPersonen6.Next;                  //00610454
      if DataModule2.tblPersonen6.Eof then
        Break;                                  //00610468
    end;
  end;
  //0061047C-006105DC: die Partner des Vaters aus Table10 ('num')
  //durchlaufen und deren Kinder (Index 'mut' von Table9) mit
  //Vater = Epnum zur Vettern-Kette hinzufuegen. Epnum = mutterNummer
  //wird ausgelassen (die leibliche Mutter). Quirk: Bedingung auf
  //dem Vater-Feld 878, obwohl Index 'mut' aktiv ist (006105A2).
  DataModule2.tblEhen2.Open;                     //00610484
  DataModule2.tblEhen2.IndexName := 'num';       //00610496
  if DataModule2.tblEhen2.FindKey([vaterNummer]) then //006104B2
  begin
    while DataModule2.tblEhen2Nummer.AsInteger = vaterNummer do //006105D6
    begin
      if DataModule2.tblEhen2Epnum.AsInteger <> mutterNummer then //006104D4
      begin
        DataModule2.tblPersonen6.IndexName := 'mut';  //006104E7
        DataModule2.tblPersonen6.First;               //006104F4
        DataModule2.tblPersonen6.FindKey([DataModule2.tblEhen2Epnum.AsInteger]); //0061051A
        while DataModule2.tblPersonen6Vater.AsInteger =
              DataModule2.tblEhen2Epnum.AsInteger do        //006105A2
        begin
          if DataModule2.tblPersonen6Nummer.AsInteger <> startNummer then
            vetternKette := vetternKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00610561
          DataModule2.tblPersonen6.Next;              //0061056E
          if DataModule2.tblPersonen6.Eof then
            Break;                              //00610582
        end;
      end;
      DataModule2.tblEhen2.Next;                 //006105B0
      if DataModule2.tblEhen2.Eof then
        Break;                                  //006105C4
    end;
  end;
  //006105DC-00610939: alle Partner der Startperson aus Table10
  //('num'). Zu jedem Partner werden dessen Vater- und
  //Mutter-Vorfahren in vetternKette gesammelt, mit Pos-Duplikatpruefung.
  DataModule2.tblEhen2.IndexName := 'num';       //006105E9
  DataModule2.tblEhen2.First;                    //006105F6
  if DataModule2.tblEhen2.FindKey([startNummer]) then     //00610612
  begin
    while DataModule2.tblEhen2Nummer.AsInteger = startNummer do //00610923
    begin
      if DataModule2.tblEhen2Epnum.AsInteger > 0 then //00610633
      begin
        partnerNummer2 := DataModule2.tblEhen2Epnum.AsInteger; //00610646
        DataModule2.tblPersonen6.IndexName := '';       //00610653
        DataModule2.tblPersonen6.First;                 //00610660
        DataModule2.tblPersonen6.FindKey([partnerNummer2]); //00610686
        //Vater-Seite des Partners: Index 'vat', Schleife ueber
        //Vater = Table9Vater(Partner), ohne den Partner selbst.
        //Zusaetzlich werden Saetze mit Mutter = Startperson
        //ausgelassen (006106FC - Quirk des Originals).
        if DataModule2.tblPersonen6Vater.AsInteger > 0 then //0061069A
        begin
          zeile := DataModule2.tblPersonen6Vater.AsInteger; //006106AD (EDI)
          DataModule2.tblPersonen6.IndexName := 'vat';  //006106BC
          DataModule2.tblPersonen6.First;               //006106C9
          DataModule2.tblPersonen6.FindKey([zeile]);      //006106E2
          while DataModule2.tblPersonen6Vater.AsInteger = zeile do //006107AA
          begin
            if (DataModule2.tblPersonen6Mutter.AsInteger <> startNummer) and
               (DataModule2.tblPersonen6Nummer.AsInteger <> partnerNummer2) then //006106FC/0061070E
            begin
              suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00610733
              if Pos(suchSchluessel, vetternKette) = 0 then      //00610741
                vetternKette := vetternKette + suchSchluessel;        //00610778
            end;
            DataModule2.tblPersonen6.Next;              //00610785
            if DataModule2.tblPersonen6.Eof then
              Break;                              //00610799
          end;
        end;
        //Mutter-Seite des Partners: erneut Index '' + FindKey,
        //dann Index 'mut' und Schleife ueber das Mutter-Feld
        //(006108FF). Der Partner-Ausschluss testet hier das
        //Vater-Feld 878 (00610863) - weiterer Quirk.
        DataModule2.tblPersonen6.IndexName := '';       //006107BA
        DataModule2.tblPersonen6.First;                 //006107C7
        DataModule2.tblPersonen6.FindKey([partnerNummer2]); //006107ED
        if DataModule2.tblPersonen6Mutter.AsInteger > 0 then //00610801
        begin
          zeile := DataModule2.tblPersonen6Mutter.AsInteger; //00610814
          DataModule2.tblPersonen6.IndexName := 'mut';  //00610823
          DataModule2.tblPersonen6.First;               //00610830
          DataModule2.tblPersonen6.FindKey([zeile]);      //00610849
          while DataModule2.tblPersonen6Mutter.AsInteger = zeile do //006108FF
          begin
            if DataModule2.tblPersonen6Vater.AsInteger <> startNummer then //00610863
            begin
              suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00610888
              if Pos(suchSchluessel, vetternKette) = 0 then      //00610896
                vetternKette := vetternKette + suchSchluessel;        //006108CD
            end;
            DataModule2.tblPersonen6.Next;              //006108DA
            if DataModule2.tblPersonen6.Eof then
              Break;                              //006108EE
          end;
        end;
      end;
      DataModule2.tblEhen2.Next;                  //0061090D
      if DataModule2.tblEhen2.Eof then
        Break;                                    //00610921
    end;
  end;
  //00610939-00610D69: aus der Vettern-Kette vetternKette die Neffen-
  //Kette nichtenKette bauen. Maennliche Ketteneintraege liefern ihre
  //Kinder ueber Index 'vat', weibliche ueber Index 'mut' (wobei
  //die Schleifenbedingung weiterhin das Vater-Feld 878 testet -
  //Quirk des Originals). In beiden Faellen werden nur maennliche
  //Kinder (Geschlecht 'M') aufgenommen, mit Pos-Duplikatpruefung.
  nichtenKette := '';                                     //0061093C
  if Trim(vetternKette) <> '' then                       //0061095C
  begin
    kettenZaehler := Round(Length(vetternKette) / 7);         //0061097C
    DataModule2.tblPersonen6.IndexName := '';             //0061099D
    for kettenIndex := 1 to kettenZaehler do
    begin
      kettenNummer := StrToInt(Copy(vetternKette, (kettenIndex - 1) * 7 + 1, 6)); //006109CA
      DataModule2.tblPersonen6.FindKey([kettenNummer]);        //006109E3
      if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'M' then //00610A17
      begin
        DataModule2.tblPersonen6.IndexName := 'vat';      //00610A2F
        DataModule2.tblPersonen6.First;                   //00610A3C
        DataModule2.tblPersonen6.FindKey([kettenNummer]);      //00610A76
        while DataModule2.tblPersonen6Vater.AsInteger = kettenNummer do //00610B97
        begin
          if DataModule2.tblPersonen6Nummer.AsInteger <> startNummer then //00610A90
          begin
            if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'M' then //00610AC5
            begin
              suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00610AEF
              if Pos(suchSchluessel, nichtenKette) = 0 then         //00610AFD
                nichtenKette := nichtenKette + suchSchluessel;            //00610B34
            end;
          end;
          DataModule2.tblPersonen6.Next;                  //00610B41
          if DataModule2.tblPersonen6.Eof then
            Break;                                  //00610B55
        end;
      end
      else if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'W' then //00610BD1
      begin
        DataModule2.tblPersonen6.IndexName := 'mut';      //00610BE9
        DataModule2.tblPersonen6.First;                   //00610BF6
        DataModule2.tblPersonen6.FindKey([kettenNummer]);      //00610C3A
        while DataModule2.tblPersonen6Vater.AsInteger = kettenNummer do //00610D57 (878!)
        begin
          if DataModule2.tblPersonen6Nummer.AsInteger <> startNummer then //00610C54
          begin
            if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'M' then //00610C89
            begin
              suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00610CB3
              if Pos(suchSchluessel, nichtenKette) = 0 then         //00610CC1
                nichtenKette := nichtenKette + suchSchluessel;            //00610CF8
            end;
          end;
          DataModule2.tblPersonen6.Next;                  //00610D05
          if DataModule2.tblPersonen6.Eof then
            Break;                                  //00610D19
        end;
      end;
    end;
  end;
  //00610D69-006110AA: 'Neffe(n):'-Kopf und die maennlichen
  //Eintraege aus nichtenKette. Vor der Ausgabe werden Saetze mit
  //Mutter = Startperson (00610E58) oder Vater = Startperson
  //(00610E6E) ausgelassen.
  if Trim(nichtenKette) <> '' then                        //00610D84
  begin
    BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1; //00610D97
    BearbeitenFrame.grdListe.Cells[1, BearbeitenFrame.grdListe.RowCount - 1] := 'Neffe(n):'; //00610DB3
  end;
  ausgabeZeile := BearbeitenFrame.grdListe.RowCount;                   //00610DBE (EDI)
  DataModule2.tblPersonen6.IndexName := '';               //00610DCE
  kettenZaehler := Round(Length(nichtenKette) / 7);            //00610DED
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(nichtenKette, (kettenIndex - 1) * 7 + 1, 6)); //00610E2A
    DataModule2.tblPersonen6.FindKey([kettenNummer]);          //00610E43
    if (DataModule2.tblPersonen6Mutter.AsInteger <> startNummer) and
       (DataModule2.tblPersonen6Vater.AsInteger <> startNummer) then //00610E58/00610E6E
    begin
      if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'M' then //00610EA3
      begin
        BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1; //00610EBB
        BearbeitenFrame.grdListe.Cells[0, ausgabeZeile] :=
          IntToStr(DataModule2.tblPersonen6Nummer.AsInteger); //00610EE9
        BearbeitenFrame.SetzeListenSprungnummer(ausgabeZeile, DataModule2.tblPersonen6Nummer.AsInteger);
        BearbeitenFrame.grdListe.Cells[1, ausgabeZeile] :=
          DataModule2.tblPersonen6Name.AsString + ' ' +
          DataModule2.tblPersonen6Vornamen.AsString;       //00610F30
        if Trim(DataModule2.tblPersonen6Gebjahr.AsString) <> '' then
          BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '* ' +
            DataModule2.tblPersonen6Gebjahr.AsString        //00610FB8
        else if Trim(DataModule2.tblPersonen6Taufjahr.AsString) <> '' then
          BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '~ ' +
            DataModule2.tblPersonen6Taufjahr.AsString;      //00611029
        if Trim(DataModule2.tblPersonen6Stjahr.AsString) <> '' then
          BearbeitenFrame.grdListe.Cells[3, ausgabeZeile] := '+ ' +
            DataModule2.tblPersonen6Stjahr.AsString;        //00611098
        Inc(ausgabeZeile);                                 //0061109D
      end;
    end;
  end;
  //006110AA-0061125A: aus der Vater-Kette vaterKette (Index 'vat')
  //alle maennlichen Kinder mit Vater = Kettennummer nach cousinenKette.
  cousinenKette := '';                                    //006110AD
  DataModule2.tblPersonen6.IndexName := 'vat';            //006110BF
  DataModule2.tblPersonen6.First;                         //006110CC
  kettenZaehler := Round(Length(vaterKette) / 7);           //006110EB
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(vaterKette, (kettenIndex - 1) * 7 + 1, 6)); //00611128
    DataModule2.tblPersonen6.FindKey([kettenNummer]);          //00611141
    while DataModule2.tblPersonen6Vater.AsInteger = kettenNummer do //00611248
    begin
      if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'M' then //0061117A
      begin
        suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //006111A4
        if Pos(suchSchluessel, cousinenKette) = 0 then              //006111B2
          cousinenKette := cousinenKette + suchSchluessel;                //006111E9
      end;
      DataModule2.tblPersonen6.Next;                      //006111F6
      if DataModule2.tblPersonen6.Eof then
        Break;                                      //0061120A
    end;
  end;
  //0061125A-00611402: dasselbe aus der Mutter-Kette mutterKette
  //(Index 'mut'), hier mit dem Mutter-Feld (87C) als Bedingung.
  DataModule2.tblPersonen6.IndexName := 'mut';            //00611267
  DataModule2.tblPersonen6.First;                         //00611274
  kettenZaehler := Round(Length(mutterKette) / 7);           //00611293
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(mutterKette, (kettenIndex - 1) * 7 + 1, 6)); //006112D0
    DataModule2.tblPersonen6.FindKey([kettenNummer]);          //006112E9
    while DataModule2.tblPersonen6Mutter.AsInteger = kettenNummer do //006113F0
    begin
      if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'M' then //00611322
      begin
        suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0061134C
        if Pos(suchSchluessel, cousinenKette) = 0 then              //0061135A
          cousinenKette := cousinenKette + suchSchluessel;                //00611391
      end;
      DataModule2.tblPersonen6.Next;                      //0061139E
      if DataModule2.tblPersonen6.Eof then
        Break;                                      //006113B2
    end;
  end;
  //00611402-006116E5: 'Cousin(s):'-Kopf und die Grid-Zeilen aus
  //cousinenKette (ohne Geschlechtstest - die Kette enthaelt nur
  //maennliche Eintraege).
  if Trim(cousinenKette) <> '' then                       //0061141D
  begin
    BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1; //00611432
    BearbeitenFrame.grdListe.Cells[1, BearbeitenFrame.grdListe.RowCount - 1] := 'Cousin(s):'; //00611454
  end;
  ausgabeZeile := BearbeitenFrame.grdListe.RowCount;                   //0061145F (EDI)
  DataModule2.tblPersonen6.IndexName := '';               //0061146F
  kettenZaehler := Round(Length(cousinenKette) / 7);           //0061148E
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(cousinenKette, (kettenIndex - 1) * 7 + 1, 6)); //006114CB
    DataModule2.tblPersonen6.FindKey([kettenNummer]);          //006114E4
    BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1; //006114F6
    BearbeitenFrame.grdListe.Cells[0, ausgabeZeile] :=
      IntToStr(DataModule2.tblPersonen6Nummer.AsInteger); //00611524
    BearbeitenFrame.SetzeListenSprungnummer(ausgabeZeile, DataModule2.tblPersonen6Nummer.AsInteger);
    BearbeitenFrame.grdListe.Cells[1, ausgabeZeile] :=
      DataModule2.tblPersonen6Name.AsString + ' ' +
      DataModule2.tblPersonen6Vornamen.AsString;          //0061156B
    if Trim(DataModule2.tblPersonen6Gebjahr.AsString) <> '' then
      BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '* ' +
        DataModule2.tblPersonen6Gebjahr.AsString           //006115F3
    else if Trim(DataModule2.tblPersonen6Taufjahr.AsString) <> '' then
      BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '~ ' +
        DataModule2.tblPersonen6Taufjahr.AsString;         //00611664
    if Trim(DataModule2.tblPersonen6Stjahr.AsString) <> '' then
      BearbeitenFrame.grdListe.Cells[3, ausgabeZeile] := '+ ' +
        DataModule2.tblPersonen6Stjahr.AsString;           //006116D3
    Inc(ausgabeZeile);                                    //006116D8
  end;
  finally
    //006116E5-00611753: aeusserer Frame-Abbau. Der Finally-Koerper
    //006116F2-00611745 raeumt nur verwaltete Slots
    //(@LStrArrayClr([ebp-324],63)/([ebp-190],1C)/([ebp-11C],2E)/
    //([ebp-58],8), @LStrClr([ebp-194])/([ebp-198])) - ohne
    //sichtbare Wirkung, daher gemaess KONVENTION leerer finally.
    //Handler 00611746 -> @HandleFinally, Resume 0061174B ->
    //006116F2, Epilog 0061174D-00611753.
  end;
end;

procedure TForm1.Verwandtschaft1Click(Sender: TObject);
var
  s: string;
begin
  { The person is looked for in the list of the relations. }
  elem('aus');
  ucase(DataModule2.tblPersonenName.AsString, s);
  SetzeSuchTitel(staVerwandt, s, DataModule2.tblPersonenVornamen.AsString,
    '', '', False);
  tabWert7.Show;
  Form3.edtNameOderNummer.Text := '';
  gModus := 'Verw';
  Form3.ShowModal;
end;

procedure TForm1.DBEdit6Exit(Sender: TObject);
begin
  { The name of the estate is written into the list of the estates. }
  if Trim(DataModule2.tblPersonenHausname.AsString) <> '' then
    if not DataModule2.tblHofnamen.FindKey([DataModule2.tblPersonenHausname.AsString]) then
    begin
      DataModule2.tblHofnamen.Append;
      DataModule2.tblHofnamenHofname.AsString := DataModule2.tblPersonenHausname.AsString;
      DataModule2.tblHofnamen.Post;
    end;
end;


procedure TForm1.EhenKiordnen1Click(Sender: TObject);
var
  anzahl, laufnummer, personennummer, vor: Integer;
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

  Screen.Cursor := crHourGlass;
  personennummer := DataModule2.tblPersonenNummer.AsInteger;
  laufnummer := 1;
  BearbeitenFrame.lblWert18.Caption := '';
  BearbeitenFrame.lblWert18.Refresh;
  BearbeitenFrame.lblWert18.Visible := True;
  BearbeitenFrame.lblWert19.Caption := 'Ehen/Ki.ordnen';
  BearbeitenFrame.lblWert19.Visible := True;
  BearbeitenFrame.lblWert19.Refresh;

  { The table of the marriages is detached from its data source, so
    that the index can be changed and the records can be read freely.
    In Delphi 9 the property MasterSource is the data source of the
    table; the property DataSource itself cannot be written. }
  DataModule2.tblEhen.MasterSource := nil;
  DataModule2.tblEhen.IndexName := 'mh';
  DataModule2.tblEhen.First;
  vor := DataModule2.tblEhenNummer.AsInteger;
  anzahl := 0;

  while not DataModule2.tblEhen.Eof do
  begin
    BearbeitenFrame.lblWert18.Caption := IntToStr(laufnummer);
    BearbeitenFrame.lblWert18.Refresh;
    Inc(laufnummer);
    if DataModule2.tblEhenNummer.AsInteger = vor then
    begin
      Inc(anzahl);
      DataModule2.tblEhen.Edit;
      DataModule2.tblEhenIndm.AsString := RightStr('00' + IntToStr(anzahl), 2);
      DataModule2.tblEhen.Post;
    end
    else
    begin
      anzahl := 1;
      vor := DataModule2.tblEhenNummer.AsInteger;
      DataModule2.tblEhen.Edit;
      DataModule2.tblEhenIndm.AsString := RightStr('00' + IntToStr(anzahl), 2);
      DataModule2.tblEhen.Post;
    end;
    DataModule2.tblEhen.Next;
  end;

  { The children are numbered per father. }
  DataModule2.tblEhen.MasterSource := DataModule2.dscPersonen;
  DataModule2.tblPersonen.DisableControls;
  DataModule2.tblPersonen.IndexName := 'vato';
  DataModule2.tblPersonen.First;
  vor := DataModule2.tblPersonenVater.AsInteger;
  anzahl := 0;

  while not DataModule2.tblPersonen.Eof do
  begin
    BearbeitenFrame.lblWert18.Caption := IntToStr(laufnummer);
    BearbeitenFrame.lblWert18.Refresh;
    Inc(laufnummer);
    if DataModule2.tblPersonenVater.AsInteger = vor then
    begin
      Inc(anzahl);
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenIndj.AsString := DataModule2.tblPersonenGebjahr.AsString;
      if DataModule2.tblPersonenTaufjahr.AsString > DataModule2.tblPersonenGebjahr.AsString then
        DataModule2.tblPersonenIndj.AsString := DataModule2.tblPersonenTaufjahr.AsString;
      DataModule2.tblPersonenIndt.AsString := RightStr('00' + IntToStr(anzahl), 2);
      DataModule2.tblPersonen.Post;
    end
    else
    begin
      anzahl := 1;
      vor := DataModule2.tblPersonenVater.AsInteger;
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenIndj.AsString := DataModule2.tblPersonenGebjahr.AsString;
      if DataModule2.tblPersonenTaufjahr.AsString > DataModule2.tblPersonenGebjahr.AsString then
        DataModule2.tblPersonenIndj.AsString := DataModule2.tblPersonenTaufjahr.AsString;
      DataModule2.tblPersonenIndt.AsString := RightStr('00' + IntToStr(anzahl), 2);
      DataModule2.tblPersonen.Post;
    end;
    DataModule2.tblPersonen.Next;
  end;

  { The children without a father are numbered per mother. }
  DataModule2.tblPersonen.IndexName := 'muto';
  DataModule2.tblPersonen.First;
  vor := DataModule2.tblPersonenMutter.AsInteger;
  anzahl := 0;

  while not DataModule2.tblPersonen.Eof do
  begin
    BearbeitenFrame.lblWert18.Caption := IntToStr(laufnummer);
    BearbeitenFrame.lblWert18.Refresh;
    Inc(laufnummer);
    if DataModule2.tblPersonenVater.AsInteger <> 0 then
    begin
      { the child already has a father and was counted above }
    end
    else if DataModule2.tblPersonenMutter.AsInteger = vor then
    begin
      Inc(anzahl);
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenIndj.AsString := DataModule2.tblPersonenGebjahr.AsString;
      if DataModule2.tblPersonenTaufjahr.AsString > DataModule2.tblPersonenGebjahr.AsString then
        DataModule2.tblPersonenIndj.AsString := DataModule2.tblPersonenTaufjahr.AsString;
      DataModule2.tblPersonenIndt.AsString := RightStr('00' + IntToStr(anzahl), 2);
      DataModule2.tblPersonen.Post;
    end
    else
    begin
      anzahl := 1;
      vor := DataModule2.tblPersonenMutter.AsInteger;
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenIndj.AsString := DataModule2.tblPersonenGebjahr.AsString;
      if DataModule2.tblPersonenTaufjahr.AsString > DataModule2.tblPersonenGebjahr.AsString then
        DataModule2.tblPersonenIndj.AsString := DataModule2.tblPersonenTaufjahr.AsString;
      DataModule2.tblPersonenIndt.AsString := RightStr('00' + IntToStr(anzahl), 2);
      DataModule2.tblPersonen.Post;
    end;
    DataModule2.tblPersonen.Next;
  end;

  DataModule2.tblPersonen.IndexName := '';
  DataModule2.tblPersonen.FindKey([personennummer]);
  DataModule2.tblEhen.EnableControls;
  DataModule2.tblPersonen.EnableControls;
  BearbeitenFrame.lblWert18.Visible := False;
  BearbeitenFrame.lblWert19.Visible := False;
  Screen.Cursor := crDefault;
  anzeigen;
end;

procedure TForm1.ComboBox20Exit(Sender: TObject);
var
  val: AnsiString;
begin
  //0060D28C: Gemeinsamer Exit-Handler der Tauf-/Hochzeits-/Sterbeort-
  //und Quellenfelder: Wert in die passende Table5-Spalte schreiben und
  //einen noch nicht registrierten Ort nachtragen.
  val := '';
  if (Sender = DetailsFrame.cmbWert1) or (Sender = DetailsFrame.cmbWert2) or (Sender = DetailsFrame.cmbWert3) then
  begin
    if Sender = DetailsFrame.cmbWert1 then
      val := DetailsFrame.cmbWert1.Text;
    if Sender = DetailsFrame.cmbWert2 then
      val := DetailsFrame.cmbWert2.Text;
    if Sender = DetailsFrame.cmbWert3 then
      val := DetailsFrame.cmbWert3.Text;
  end;
  if Sender = EheFrame.cmbWert20 then
  begin
    val := EheFrame.cmbWert20.Text;
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenHort.AsString := val;
    DataModule2.tblEhen.Post;
  end;
  if Sender = EheFrame.cmbWert21 then
  begin
    val := EheFrame.cmbWert21.Text;
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenSaort.AsString := val;
    DataModule2.tblEhen.Post;
  end;
  if Sender = EheFrame.cmbWert22 then
  begin
    val := EheFrame.cmbWert22.Text;
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenSchort.AsString := val;
    DataModule2.tblEhen.Post;
  end;
  if Trim(val) <> '' then
  begin
    DataModule2.tblOrte.Open;
    DataModule2.tblOrte.IndexName := 'ort_';
    DataModule2.tblOrte.First;
    if (Trim(val) <> '') and not DataModule2.tblOrte.FindKey([val]) then
    begin
      DetailsFrame.cmbWert1.Items.Add(val);
      DetailsFrame.cmbWert2.Items.Add(val);
      DetailsFrame.cmbWert3.Items.Add(val);
      BearbeitenFrame.cmbWert6.Items.Add(val);
      BearbeitenFrame.cmbWert7.Items.Add(val);
      BearbeitenFrame.cmbWert8.Items.Add(val);
      BearbeitenFrame.cmbWert9.Items.Add(val);
      DetailsFrame.cmbWert16.Items.Add(val);
      DetailsFrame.cmbWert17.Items.Add(val);
      DetailsFrame.cmbWert18.Items.Add(val);
      DetailsFrame.cmbWert19.Items.Add(val);
      EheFrame.cmbWert20.Items.Add(val);
      EheFrame.cmbWert21.Items.Add(val);
      EheFrame.cmbWert22.Items.Add(val);
      AdresseFrame.cmbAdressort.Items.Add(val);
      DataModule2.tblOrte.Append;
      DataModule2.tblOrteOrt.AsString := val;
      DataModule2.tblOrte.Post;
    end;
  end;
  if gIntWert110 = 1 then
  begin
    DataModule2.tblEhen.Edit;
    if Sender = EheFrame.cmbWert20 then
      DataModule2.tblEhenHort.AsString := EheFrame.cmbWert20.Text;
    if Sender = EheFrame.cmbWert21 then
      DataModule2.tblEhenSaort.AsString := EheFrame.cmbWert21.Text;
    if Sender = EheFrame.cmbWert22 then
      DataModule2.tblEhenSchort.AsString := EheFrame.cmbWert22.Text;
    if Sender = EheFrame.cmbWert23 then
      DataModule2.tblEhenHqu.AsString := EheFrame.cmbWert23.Text;
    if Sender = EheFrame.cmbWert24 then
      DataModule2.tblEhenSaqu.AsString := EheFrame.cmbWert24.Text;
    if Sender = EheFrame.cmbWert25 then
      DataModule2.tblEhenSchqu.AsString := EheFrame.cmbWert25.Text;
    DataModule2.tblEhen.Post;
  end;
end;

procedure TForm1.ComboBox11Exit(Sender: TObject);
var
  val: AnsiString;
begin
  //0060D780: Gemeinsamer Exit-Handler der Quellenfelder: Text in die
  //passende Table1-/Table5-Spalte schreiben, unbekannten Titel in der
  //Titeltabelle (Table38) nachtragen.
  val := '';
  DataModule2.tblPersonen.Edit;
  DataModule2.tblEhen.Edit;
  if Sender = DetailsFrame.cmbWert11 then
  begin
    val := DetailsFrame.cmbWert11.Text;
    DataModule2.tblPersonenQuelle.AsString := DetailsFrame.cmbWert11.Text;
  end;
  if Sender = DetailsFrame.cmbWert12 then
  begin
    val := DetailsFrame.cmbWert12.Text;
    DataModule2.tblPersonenQuelleg.AsString := DetailsFrame.cmbWert12.Text;
  end;
  if Sender = DetailsFrame.cmbWert13 then
  begin
    val := DetailsFrame.cmbWert13.Text;
    DataModule2.tblPersonenQuellet.AsString := DetailsFrame.cmbWert13.Text;
  end;
  if Sender = DetailsFrame.cmbWert14 then
  begin
    val := DetailsFrame.cmbWert14.Text;
    DataModule2.tblPersonenQuelles.AsString := DetailsFrame.cmbWert14.Text;
  end;
  if Sender = DetailsFrame.cmbWert15 then
  begin
    val := DetailsFrame.cmbWert15.Text;
    DataModule2.tblPersonenQuelleb.AsString := DetailsFrame.cmbWert15.Text;
  end;
  if Sender = EheFrame.cmbWert23 then
  begin
    val := EheFrame.cmbWert23.Text;
    DataModule2.tblEhenHqu.AsString := EheFrame.cmbWert23.Text;
  end;
  if Sender = EheFrame.cmbWert24 then
  begin
    val := EheFrame.cmbWert24.Text;
    DataModule2.tblEhenSaqu.AsString := EheFrame.cmbWert24.Text;
  end;
  if Sender = EheFrame.cmbWert25 then
  begin
    val := EheFrame.cmbWert25.Text;
    DataModule2.tblEhenSchqu.AsString := EheFrame.cmbWert25.Text;
  end;
  DataModule2.tblPersonen.Post;
  DataModule2.tblGedcomQuellenTitel.Open;
  DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
  val := Trim(val);
  if (val <> '') and not DataModule2.tblGedcomQuellenTitel.FindKey([val]) then
  begin
    DetailsFrame.cmbWert11.Items.Add(val);
    DetailsFrame.cmbWert12.Items.Add(val);
    DetailsFrame.cmbWert13.Items.Add(val);
    DetailsFrame.cmbWert14.Items.Add(val);
    DetailsFrame.cmbWert15.Items.Add(val);
    EheFrame.cmbWert23.Items.Add(val);
    EheFrame.cmbWert24.Items.Add(val);
    EheFrame.cmbWert25.Items.Add(val);
    DataModule2.tblGedcomQuellenTitel.Append;
    DataModule2.tblGedcomQuellenTitelTitel.AsString := val;
    DataModule2.tblGedcomQuellenTitel.Post;
  end;
end;

procedure TForm1.StringGrid5MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  f: TextFile;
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
          AssignFile(f, dlgWert1.FileName);
          Rewrite(f);
          if IOResult = 0 then
          begin
            for i := 0 to BearbeitenFrame.grdListe.RowCount - 1 do
              WriteLn(f, BearbeitenFrame.grdListe.Cells[0, i] + #9 +
                BearbeitenFrame.grdListe.Cells[1, i] + #9 + BearbeitenFrame.grdListe.Cells[2, i] + #9 +
                BearbeitenFrame.grdListe.Cells[3, i] + #9 + BearbeitenFrame.grdListe.Cells[4, i]);
            CloseFile(f);
          end;
        end;
      end;
    end;
  end;
end;

procedure TForm1.ComboBox4Exit(Sender: TObject);
var
  name, vorname, ortval: AnsiString;
begin
  //0060C678: Gemeinsamer Exit-Handler der Personen- und Ortsrelationen.
  //Der Text des verlassenen Feldes wird in die passende Table1-Spalte
  //geschrieben, unbekannte Namen/Orte nachgetragen und alle Folgefelder
  //neu synchronisiert.
  name := '';
  vorname := '';
  if Sender = BearbeitenFrame.cmbWert4 then
  begin
    name := BearbeitenFrame.cmbWert4.Text;
    vorname := name;
  end;
  if Sender = DetailsFrame.cmbWert10 then
  begin
    name := DetailsFrame.cmbWert10.Text;
    vorname := name;
  end;
  if Trim(name) <> '' then
  begin
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenName.AsString := name;
    if not DataModule2.tblNachnamen.FindKey([name]) then
    begin
      BearbeitenFrame.cmbWert4.Items.Add(name);
      DetailsFrame.cmbWert10.Items.Add(name);
      DataModule2.tblNachnamen.Append;
      DataModule2.tblNachnamenName.AsString := name;
      DataModule2.tblNachnamen.Post;
    end;
    schen1.Enabled := True;
  end;
  if DataModule2.tblPersonenName.AsString = '' then
    Exit;
  if DataModule2.tblPersonenVornamen.AsString = '' then
    Exit;
  if (DetailsFrame.cmbWert10.Text = DataModule2.tblPersonenName.AsString) and
     (BearbeitenFrame.cmbWert4.Text = DataModule2.tblPersonenName.AsString) and
     (BearbeitenFrame.cmbWert6.Text = DataModule2.tblPersonenGebort.AsString) and
     (BearbeitenFrame.cmbWert7.Text = DataModule2.tblPersonenTaufort.AsString) and
     (BearbeitenFrame.cmbWert8.Text = DataModule2.tblPersonenStort.AsString) and
     (BearbeitenFrame.cmbWert9.Text = DataModule2.tblPersonenBegort.AsString) and
     (DetailsFrame.cmbWert16.Text = DataModule2.tblPersonenGebort.AsString) and
     (DetailsFrame.cmbWert17.Text = DataModule2.tblPersonenTaufort.AsString) and
     (DetailsFrame.cmbWert18.Text = DataModule2.tblPersonenStort.AsString) and
     (DetailsFrame.cmbWert19.Text = DataModule2.tblPersonenBegort.AsString) and
     (AdresseFrame.cmbAdressort.Text = DataModule2.tblPersonenOrt.AsString) then
    Exit;
  if DataModule2.tblPersonenNummer.AsInteger = 0 then
  begin
    DataModule2.tblPersonen.Edit;
    if DataModule2.tblNummernReserve.RecordCount > 0 then
    begin
      DataModule2.tblNummernReserve.First;
      DataModule2.tblPersonenNummer.AsInteger := DataModule2.tblNummernReserveNum.AsInteger;
      DataModule2.tblNummernReserve.Delete;
      if DataModule2.tblPersonenNummer.AsInteger > gIntWert120 then
        gIntWert120 := DataModule2.tblPersonenNummer.AsInteger;
    end
    else
    begin
      DataModule2.tblPersonenNummer.AsInteger := gIntWert120 + 1;
      Inc(gIntWert120);
    end;
  end
  else
    DataModule2.tblPersonen.Edit;
  ortval := '';
  if Sender = BearbeitenFrame.cmbWert6 then
  begin
    DataModule2.tblPersonenGebort.AsString := BearbeitenFrame.cmbWert6.Text;
    ortval := DataModule2.tblPersonenGebort.AsString;
  end;
  if Sender = BearbeitenFrame.cmbWert7 then
  begin
    DataModule2.tblPersonenTaufort.AsString := BearbeitenFrame.cmbWert7.Text;
    ortval := DataModule2.tblPersonenTaufort.AsString;
  end;
  if Sender = BearbeitenFrame.cmbWert8 then
  begin
    DataModule2.tblPersonenStort.AsString := BearbeitenFrame.cmbWert8.Text;
    ortval := DataModule2.tblPersonenStort.AsString;
  end;
  if Sender = BearbeitenFrame.cmbWert9 then
  begin
    DataModule2.tblPersonenBegort.AsString := BearbeitenFrame.cmbWert9.Text;
    ortval := DataModule2.tblPersonenBegort.AsString;
  end;
  if Sender = BearbeitenFrame.cmbWert4 then
  begin
    DataModule2.tblPersonenName.AsString := BearbeitenFrame.cmbWert4.Text;
    ortval := DataModule2.tblPersonenName.AsString;
  end;
  if Sender = DetailsFrame.cmbWert10 then
  begin
    DataModule2.tblPersonenName.AsString := DetailsFrame.cmbWert10.Text;
    ortval := DataModule2.tblPersonenName.AsString;
  end;
  if Sender = DetailsFrame.cmbWert16 then
  begin
    DataModule2.tblPersonenGebort.AsString := DetailsFrame.cmbWert16.Text;
    ortval := DataModule2.tblPersonenGebort.AsString;
  end;
  if Sender = DetailsFrame.cmbWert17 then
  begin
    DataModule2.tblPersonenTaufort.AsString := DetailsFrame.cmbWert17.Text;
    ortval := DataModule2.tblPersonenTaufort.AsString;
  end;
  if Sender = DetailsFrame.cmbWert18 then
  begin
    DataModule2.tblPersonenStort.AsString := DetailsFrame.cmbWert18.Text;
    ortval := DataModule2.tblPersonenStort.AsString;
  end;
  if Sender = DetailsFrame.cmbWert19 then
  begin
    DataModule2.tblPersonenBegort.AsString := DetailsFrame.cmbWert19.Text;
    ortval := DataModule2.tblPersonenBegort.AsString;
  end;
  if Sender = AdresseFrame.cmbAdressort then
  begin
    DataModule2.tblPersonenOrt.AsString := AdresseFrame.cmbAdressort.Text;
    ortval := DataModule2.tblPersonenOrt.AsString;
  end;
  DataModule2.tblPersonen.Post;
  { Result fields all sync }
  BearbeitenFrame.cmbWert4.Text := DataModule2.tblPersonenName.AsString;
  DetailsFrame.cmbWert10.Text := DataModule2.tblPersonenName.AsString;
  BearbeitenFrame.cmbWert6.Text := DataModule2.tblPersonenGebort.AsString;
  BearbeitenFrame.cmbWert7.Text := DataModule2.tblPersonenTaufort.AsString;
  BearbeitenFrame.cmbWert8.Text := DataModule2.tblPersonenStort.AsString;
  BearbeitenFrame.cmbWert9.Text := DataModule2.tblPersonenBegort.AsString;
  DetailsFrame.cmbWert16.Text := DataModule2.tblPersonenGebort.AsString;
  DetailsFrame.cmbWert17.Text := DataModule2.tblPersonenTaufort.AsString;
  DetailsFrame.cmbWert18.Text := DataModule2.tblPersonenStort.AsString;
  DetailsFrame.cmbWert19.Text := DataModule2.tblPersonenBegort.AsString;
  AdresseFrame.cmbAdressort.Text := DataModule2.tblPersonenOrt.AsString;
  { Maintain the table with all place names. }
  DataModule2.tblOrte.Open;
  DataModule2.tblOrte.IndexName := 'ort_';
  if Trim(ortval) <> '' then
  begin
    if not DataModule2.tblOrte.FindKey([ortval]) then
    begin
      DataModule2.tblOrte.Append;
      DataModule2.tblOrteOrt.AsString := ortval;
      DataModule2.tblOrte.Post;
      BearbeitenFrame.cmbWert6.Items.Add(ortval);
      BearbeitenFrame.cmbWert7.Items.Add(ortval);
      BearbeitenFrame.cmbWert8.Items.Add(ortval);
      BearbeitenFrame.cmbWert9.Items.Add(ortval);
      DetailsFrame.cmbWert16.Items.Add(ortval);
      DetailsFrame.cmbWert17.Items.Add(ortval);
      DetailsFrame.cmbWert18.Items.Add(ortval);
      DetailsFrame.cmbWert19.Items.Add(ortval);
      EheFrame.cmbWert20.Items.Add(ortval);
      EheFrame.cmbWert21.Items.Add(ortval);
      EheFrame.cmbWert22.Items.Add(ortval);
      DetailsFrame.cmbWert1.Items.Add(ortval);
      DetailsFrame.cmbWert2.Items.Add(ortval);
      DetailsFrame.cmbWert3.Items.Add(ortval);
      AdresseFrame.cmbAdressort.Items.Add(ortval);
    end;
  end;
  { Maintain the table with all name combinations. }
  DataModule2.tblNachnamen.Open;
  DataModule2.tblNachnamen.IndexName := '';
  DataModule2.tblNachnamen.First;
  if Trim(name) <> '' then
  begin
    if not DataModule2.tblNachnamen.FindKey([name]) then
    begin
      DataModule2.tblNachnamen.Append;
      DataModule2.tblNachnamenName.AsString := name;
      DataModule2.tblNachnamen.Post;
    end;
  end;
  { If the record receives a new number, the number is removed from the
    idle numbers table. }
  if DataModule2.tblNummernReserve.FindKey([DataModule2.tblPersonenNummer.AsInteger]) then
    DataModule2.tblNummernReserve.Delete;
end;

procedure TForm1.DBEdit32Exit(Sender: TObject);
begin
  { The new entry is written into the list of the occupations. }
  DataModule2.tblBerufe.IndexName := 'ber';
  if Trim(DetailsFrame.dbeBeruf.Text) <> '' then
    if not DataModule2.tblBerufe.FindKey([DetailsFrame.dbeBeruf.Text]) then
    begin
      DataModule2.tblBerufe.Append;
      DataModule2.tblBerufeOcc.AsString := DetailsFrame.dbeBeruf.Text;
      DataModule2.tblBerufe.Post;
    end;
end;


procedure TForm1.tabEhenuaShow(Sender: TObject);
begin
  { The method of the original has an empty body. }
end;

procedure TForm1.BerufeVerwaltung1Click(Sender: TObject);
begin
  Form36.ShowModal;

end;

procedure TForm1.DBEdit3Exit(Sender: TObject);
begin
  { The new entry is written into the list of the occupations. }
  DataModule2.tblBerufe.IndexName := 'ber';
  if Trim(BearbeitenFrame.dbeBeruf.Text) <> '' then
    if not DataModule2.tblBerufe.FindKey([BearbeitenFrame.dbeBeruf.Text]) then
    begin
      DataModule2.tblBerufe.Append;
      DataModule2.tblBerufeOcc.AsString := BearbeitenFrame.dbeBeruf.Text;
      DataModule2.tblBerufe.Post;
    end;
end;


procedure TForm1.GebDatumTaufdatum1Click(Sender: TObject);
begin
  //006180D8: Tauforte "Arzbach" bzw. "Wackersberg" in "Bad Toelz"
  //umschreiben (Tisch der ganzen Datenbank).
  DataModule2.tblPersonen.Open;
  DataModule2.tblPersonen.First;
  Screen.Cursor := crHourGlass;
  DataModule2.tblPersonen.DisableControls;
  while not DataModule2.tblPersonen.EOF do
  begin
    if (Trim(DataModule2.tblPersonenTaufort.AsString) = 'Arzbach') or
       (Trim(DataModule2.tblPersonenTaufort.AsString) = 'Wackersberg') then
    begin
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenTaufort.AsString := 'T' + #$F6 + 'lz';
      DataModule2.tblPersonen.Post;
    end;
    DataModule2.tblPersonen.Next;
  end;
  DataModule2.tblPersonen.EnableControls;
  Screen.Cursor := crDefault;
end;

procedure TForm1.DBComboBox1Exit(Sender: TObject);
begin
  { The kind of the relation is written into the field of the marriage. }
  if Pos('heschl', DataModule2.tblEhenVerbind.AsString) > 0 then
  begin
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenVerbind.AsString := 'Eheschliessung';
    DataModule2.tblEhen.Post;
  end;
  if Pos('dere Bez', DataModule2.tblEhenVerbind.AsString) > 0 then
  begin
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenVerbind.AsString := 'andere Beziehung';
    DataModule2.tblEhen.Post;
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
  TextFrame.BindeDaten(DataModule2.tblPersonen);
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
  const AName, AVorname, AGebjahr, ATaufjahr, AStjahr, ABegjahr: AnsiString;
  const AArt: AnsiString; AMutter, AGeschwVater, AGeschwMutter: Integer;
  const AAktuell: AnsiString);
begin
  { Nur Rohdaten; die Sicht rechnet Zeile und Kennung selbst im ViewModel. }
  if Assigned(FGeschwisterZeilen) then
    FGeschwisterZeilen.Melden(Self, AZeile, ANummer, AName, AVorname,
      AGebjahr, ATaufjahr, AStjahr, ABegjahr, AArt, AMutter, AGeschwVater,
      AGeschwMutter, AAktuell);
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
  SucheFrame.BindeDaten(DataModule2.tblPersonen6);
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
  { Legacy-Wrapper fuer die sechs Feld-Exits; die BDE-Handler bleiben. }
  case AAktion of
    eaHjahrExit:    DBEdit37Exit(Sender);
    eaSajahrExit:   DBEdit45Exit(Sender);
    eaSchjahrExit:  DBEdit63Exit(Sender);
    eaVerbindExit:  DBComboBox1Exit(Sender);
    eaOrtExit, eaHeiratsortExit: ComboBox20Exit(EheFrame.cmbWert20);
    eaStandesamtortExit: ComboBox20Exit(EheFrame.cmbWert21);
    eaScheidungsortExit: ComboBox20Exit(EheFrame.cmbWert22);
    eaQuelleExit, eaHeiratsquelleExit: ComboBox11Exit(EheFrame.cmbWert23);
    eaStandesamtsquelleExit: ComboBox11Exit(EheFrame.cmbWert24);
    eaScheidungsquelleExit: ComboBox11Exit(EheFrame.cmbWert25);
  end;
end;

procedure TForm1.VerdrahtePersonenFrames;
begin
  { Die Frames besitzen die Controls. Alte Handler (auch mit Sender-/Key-
    Auswertung) und Popup-Menues bleiben direkt am Hauptformular. }

  BearbeitenFrame.grdVerbindungen.PopupMenu := mnuVerbindungeinf252gen;
  BearbeitenFrame.grdKinder.PopupMenu := mnuKindeinf252gen;
  BearbeitenFrame.edtName.PopupMenu := mnuVatereinf252gen;
  BearbeitenFrame.edtVorname.PopupMenu := mnuMuttereinf252gen;
  BearbeitenFrame.dbnPersonen.BeforeAction := DBNavigator1BeforeAction;
  BearbeitenFrame.dbnPersonen.OnClick := PersonenNavigatorKlick;
  BearbeitenFrame.dbeVornamen.OnExit := DBEdit2Exit;
  BearbeitenFrame.dbeBeruf.OnExit := DBEdit3Exit;
  BearbeitenFrame.grdVerbindungen.OnDblClick := StringGrid1DblClick;
  BearbeitenFrame.grdVerbindungen.OnRowMoved := StringGrid1RowMoved;
  BearbeitenFrame.grdKinder.OnDblClick := StringGrid2DblClick;
  BearbeitenFrame.grdKinder.OnRowMoved := StringGrid2RowMoved;
  BearbeitenFrame.dbeIDNR.OnMouseDown := DBEdit5MouseDown;
  BearbeitenFrame.dbeHausname.OnExit := DBEdit6Exit;
  BearbeitenFrame.edtName.OnDblClick := Edit1DblClick;
  BearbeitenFrame.edtVorname.OnDblClick := Edit2DblClick;
  BearbeitenFrame.edtAdoptivVater.OnDblClick := AdoptivelternDblClick;
  BearbeitenFrame.edtAdoptivMutter.OnDblClick := AdoptivelternDblClick;
  BearbeitenFrame.dbeGeschlecht.OnExit := DBEdit7Exit;
  BearbeitenFrame.dbeGebtag.OnChange := DBEdit8Change;
  BearbeitenFrame.dbeGebtag.OnExit := DBEdit8Exit;
  BearbeitenFrame.dbeGebmonat.OnChange := DBEdit9Change;
  BearbeitenFrame.dbeGebmonat.OnExit := DBEdit9Exit;
  BearbeitenFrame.dbeGebjahr.OnChange := DBEdit10Change;
  BearbeitenFrame.dbeGebjahr.OnExit := DBEdit10Exit;
  BearbeitenFrame.dbeTauftag.OnExit := DBEdit12Exit;
  BearbeitenFrame.dbeTaufmonat.OnExit := DBEdit13Exit;
  BearbeitenFrame.dbeTaufjahr.OnExit := DBEdit14Exit;
  BearbeitenFrame.dbeSttag.OnExit := DBEdit16Exit;
  BearbeitenFrame.dbeStmonat.OnExit := DBEdit17Exit;
  BearbeitenFrame.dbeStjahr.OnExit := DBEdit18Exit;
  BearbeitenFrame.dbeBegtag.OnExit := DBEdit20Exit;
  BearbeitenFrame.dbeBegmonat.OnExit := DBEdit21Exit;
  BearbeitenFrame.dbeBegjahr.OnExit := DBEdit22Exit;
  BearbeitenFrame.dbcLebt.OnExit := DBCheckBox1Exit;
  BearbeitenFrame.updWert1.OnClick := UpDown1Click;
  BearbeitenFrame.dbeNummer.OnChange := DBEdit69Change;
  BearbeitenFrame.dbgPersonen.OnDblClick := DBGrid3DblClick;
  BearbeitenFrame.pnlAdoptiveltern.OnExit := DBGrid3Exit;
  BearbeitenFrame.dbgPersonen.OnKeyDown := DBGrid3KeyDown;
  BearbeitenFrame.chkAdoptionZeitfilter.OnKeyDown := DBGrid3KeyDown;
  BearbeitenFrame.chkAdoptionZeitfilter.OnClick := AdoptionZeitfilterClick;
  BearbeitenFrame.dbcKistat.OnChange := DBComboBox3Change;
  BearbeitenFrame.dbcKistat.OnEnter := DBComboBox3Enter;
  BearbeitenFrame.dbcKistat.OnExit := DBComboBox3Exit;
  BearbeitenFrame.cmbWert4.OnDblClick := ComboBox4DblClick;
  BearbeitenFrame.cmbWert4.OnExit := ComboBox4Exit;
  BearbeitenFrame.cmbWert6.OnExit := ComboBox4Exit;
  BearbeitenFrame.cmbWert7.OnExit := ComboBox4Exit;
  BearbeitenFrame.cmbWert8.OnExit := ComboBox4Exit;
  BearbeitenFrame.cmbWert9.OnExit := ComboBox4Exit;
  BearbeitenFrame.grdListe.OnDblClick := StringGrid5DblClick;
  BearbeitenFrame.grdListe.OnKeyDown := StringGrid5KeyDown;
  BearbeitenFrame.grdListe.OnMouseDown := StringGrid5MouseDown;
  BearbeitenFrame.btnWert1.OnClick := Button1Click;

  DetailsFrame.SetzePersonenEntwurfAktionen(Self);

  DetailsFrame.dbeBegjahr.OnExit := DBEdit55Exit;
  DetailsFrame.dbeStjahr.OnExit := DBEdit52Exit;
  DetailsFrame.dbeTaufjahr.OnExit := DBEdit47Exit;
  DetailsFrame.dbeGebjahr.OnExit := DBEdit44Exit;
  DetailsFrame.dbeGeschlecht.OnExit := DBEdit40Exit;
  DetailsFrame.edtWert6.OnExit := Edit6Exit;
  DetailsFrame.edtWert10.OnExit := Edit10Exit;
  DetailsFrame.edtWert13.OnExit := Edit13Exit;
  DetailsFrame.cmbWert5.OnChange := ComboBox5Change;
  DetailsFrame.cmbWert5.OnExit := ComboBox5Exit;
  DetailsFrame.dbeBeruf.OnExit := DBEdit32Exit;
  DetailsFrame.dbeVornamen.OnExit := DBEdit33Exit;
  DetailsFrame.cmbWert1.OnExit := ComboBox20Exit;
  DetailsFrame.cmbWert1.OnKeyPress := ComboBox1KeyPress;
  DetailsFrame.cmbWert2.OnExit := ComboBox20Exit;
  DetailsFrame.cmbWert2.OnKeyPress := ComboBox2KeyPress;
  DetailsFrame.cmbWert3.OnExit := ComboBox20Exit;
  DetailsFrame.cmbWert3.OnKeyPress := ComboBox3KeyPress;
  DetailsFrame.cmbWert10.OnExit := ComboBox4Exit;
  DetailsFrame.cmbWert11.OnExit := ComboBox11Exit;
  DetailsFrame.cmbWert12.OnExit := ComboBox11Exit;
  DetailsFrame.cmbWert13.OnExit := ComboBox11Exit;
  DetailsFrame.cmbWert14.OnExit := ComboBox11Exit;
  DetailsFrame.cmbWert15.OnExit := ComboBox11Exit;
  DetailsFrame.cmbWert16.OnExit := ComboBox4Exit;
  DetailsFrame.cmbWert17.OnExit := ComboBox4Exit;
  DetailsFrame.cmbWert18.OnExit := ComboBox4Exit;
  DetailsFrame.cmbWert19.OnExit := ComboBox4Exit;
  DetailsFrame.dbeRufname.OnExit := DBEdit32Exit;

  BearbeitenFrame.BindePersonenDaten(DataModule2.tblPersonen);
  DetailsFrame.BindePersonenDaten(DataModule2.tblPersonen);
end;

procedure TForm1.PersonenNavigatorKlick(Sender: TObject; Button: TNavigateBtn);
begin
  { Der VCL-Navigator liefert die Taste mit; der Legacy-Handler ignoriert sie. }
  DBNavigator1Click(Sender);
end;

procedure TForm1.VerdrahteEheFrame;
begin
  { Adresskompatible Aliase fuer die verbleibenden Legacy-Handler. }

  VerdrahteEheSignale(Self, EheFrame);
  { Der Frame ist jetzt in TabSheet4 eingebettet und hat ein Parent-Fenster. }
  EheFrame.SetzeVerbindungsEintraege;

  EheFrame.BindeDaten(DataModule2.tblEhen);
end;

procedure TForm1.VerdrahteAdresseFrame;
begin
  AdresseFrame.SetzeAdresseAktionen(Self);
  AdresseFrame.BindeDaten(DataModule2.tblPersonen);
end;

procedure TForm1.AdressortVerlassen;
begin
  { Der gemeinsame Legacy-Handler unterscheidet seine Felder per Sender. }
  ComboBox4Exit(AdresseFrame.cmbAdressort);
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

procedure TForm1.ComboBox5Exit(Sender: TObject);
var
  s: AnsiString;
begin
  //006183B8: Relationsart des Textes normalisieren.
  s := DetailsFrame.cmbWert5.Text;
  if Pos('heschl', s) > 0 then
    DetailsFrame.cmbWert5.Text := 'Eheschliessung';
  s := DetailsFrame.cmbWert5.Text;
  if Pos('dere Bez', s) > 0 then
    DetailsFrame.cmbWert5.Text := 'andere Beziehung';
end;

procedure TForm1.Lb_speich(Sender: TObject);
var
  art: string;
  f: TextFile;
  i: Integer;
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
    AssignFile(f, dlgWert1.FileName);
    Rewrite(f);
    if IOResult = 0 then
    begin
      WriteLn(f, art);
      WriteLn(f, ' ');
      if Form28 = Sender then
        for i := 0 to Form28.lstNamen.Count - 1 do
          WriteLn(f, Form28.lstNamen.Items[i]);
      if Form14 = Sender then
        for i := 0 to Form14.lstOrte.Count - 1 do
          WriteLn(f, Form14.lstOrte.Items[i]);
      if Form36 = Sender then
        for i := 0 to Form36.lstBerufe.Count - 1 do
          WriteLn(f, Form36.lstBerufe.Items[i]);
      if Form29 = Sender then
        for i := 0 to Form29.lstQuellen.Count - 1 do
          WriteLn(f, Form29.lstQuellen.Items[i]);
      if Form39 = Sender then
        for i := 0 to Form39.lstHofnamen.Count - 1 do
          WriteLn(f, Form39.lstHofnamen.Items[i]);
      CloseFile(f);
    end;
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
    DataModule2.tblPersonenNummer.AsInteger, DataModule2.tblPersonenName.AsString,
    DataModule2.tblPersonenVornamen.AsString);
end;

procedure TForm1.Basen1Click(Sender: TObject);
var
  startNummer, vaterNummer, mutterNummer: Integer;   //[ebp-8]/[-14]/[-1C]
  vatersVater, vatersMutter: Integer;         //[ebp-28]/[-2C] Eltern des Vaters
  muttersVater, muttersMutter: Integer;         //[ebp-30]/[-34] Eltern der Mutter
  vaterKette, mutterKette: AnsiString;     //[ebp-3C]/[-40] '*'+zahl6-Ketten
  textPuffer, suchSchluessel: AnsiString;           //[ebp-48]/[-88] Temp-Strings
  zeile, ausgabeZeile: Integer;             //EDI / naechste freie Grid-Zeile
  kettenZaehler, kettenIndex, kettenNummer: Integer;  //[ebp-5C]/[-10]/[-64] 7-Zeichen-Ketten
  buchMarke: TBookmark;                   //[ebp-24] vtbl+150 / +1A0 (Unit3-Konvention)
  onkelKette: AnsiString;               //[ebp-50] Onkel-Kette (zahl6+'*')
  partnerNummer2: Integer;              //[ebp-38] Epnum des Partners
  nichtenKette, cousinenKette: AnsiString;      //[ebp-54]/[-58] Nichten-/Cousinen-Ketten
begin
  { (0061182C) Basen-Auswahl: fuellt StringGrid5 mit den Eltern der
    drei ausgewaehlten Personen. Der Frame hat 98 verwaltete Slots,
    Handler 00613F7B (unten als leerer finally dokumentiert). }
  try
  //00611858-00611871: Registerkarte und 'aus1'-Menu aktivieren.
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  //00611874-006118A1: die Nummern der Startperson und ihrer
  //beiden Eltern aus Table1 (534/538/53C) merken.
  startNummer := DataModule2.tblPersonenNummer.AsInteger;      //[ebp-8]
  vaterNummer := DataModule2.tblPersonenVater.AsInteger;  //[ebp-14]
  mutterNummer := DataModule2.tblPersonenMutter.AsInteger;//[ebp-1C]
  vaterKette := '';                                  //006118A4
  mutterKette := '';                                  //006118AC
  textPuffer := '';                                     //006118B4
  BearbeitenFrame.VerwerfeListenSprungdaten;
  //006118BC-0061193A: alle vorhandenen Zeilen und die ersten
  //fuenf Spalten von StringGrid5 leeren.
  for zeile := 0 to BearbeitenFrame.grdListe.RowCount - 1 do
  begin
    BearbeitenFrame.grdListe.Cells[0, zeile] := '';              //006118DF
    BearbeitenFrame.grdListe.Cells[1, zeile] := '';              //006118F3
    BearbeitenFrame.grdListe.Cells[2, zeile] := '';              //00611907
    BearbeitenFrame.grdListe.Cells[3, zeile] := '';              //0061191B
    BearbeitenFrame.grdListe.Cells[4, zeile] := '';              //0061192F
  end;
  BearbeitenFrame.grdListe.RowCount := 2;                      //00611945
  //0061194A-00611952: Table9 oeffnen.
  DataModule2.tblPersonen6.Open;
  vatersVater := 0;
  vatersMutter := 0;
  muttersVater := 0;
  muttersMutter := 0;
  //00611957-006119B2: Vater-Nummer in Table9 nachschlagen und
  //dessen eigene Eltern (878/87C) merken.
  if vaterNummer > 0 then
  begin
    DataModule2.tblPersonen6.IndexName := '';           //00611967
    DataModule2.tblPersonen6.First;                     //00611974
    if DataModule2.tblPersonen6.FindKey([vaterNummer]) then //00611990
    begin
      vatersVater := DataModule2.tblPersonen6Vater.AsInteger;
      vatersMutter := DataModule2.tblPersonen6Mutter.AsInteger;
    end;
  end;
  //006119B5-00611A10: dasselbe fuer die Mutter-Nummer -> [ebp-30]/[-34].
  if mutterNummer > 0 then
  begin
    DataModule2.tblPersonen6.IndexName := '';           //006119C5
    DataModule2.tblPersonen6.First;                     //006119D2
    if DataModule2.tblPersonen6.FindKey([mutterNummer]) then //006119EE
    begin
      muttersVater := DataModule2.tblPersonen6Vater.AsInteger;
      muttersMutter := DataModule2.tblPersonen6Mutter.AsInteger;
    end;
  end;
  //00611A13-00611B5F: Index 'vat' - alle Saetze suchen, deren
  //Vater vatersVater ist. Die Nummern der Maenner kommen mit '*' an
  //vaterKette (vaterKette = ... + zahl6(Nummer) + '*'), die der Frauen
  //an mutterKette. Die Startperson selbst (vaterNummer) wird ausgelassen.
  DataModule2.tblPersonen6.IndexName := 'vat';          //00611A20
  DataModule2.tblPersonen6.First;                       //00611A2D
  if (vatersVater > 0) and DataModule2.tblPersonen6.FindKey([vatersVater]) then //00611A53
  begin
    while DataModule2.tblPersonen6Vater.AsInteger = vatersVater do //00611B49
    begin
      if DataModule2.tblPersonen6Nummer.AsInteger <> vaterNummer then //00611A75
      begin
        textPuffer := UpperCase(DataModule2.tblPersonen6Geschlecht.AsString); //00611A91
        if textPuffer = 'M' then
          vaterKette := vaterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*' //00611ACD (@LStrCatN 3)
        else if textPuffer = 'W' then
          mutterKette := mutterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00611B26 (@LStrCatN 3)
      end;
      DataModule2.tblPersonen6.Next;                    //00611B33
      if DataModule2.tblPersonen6.Eof then
        Break;                                    //00611B47
    end;
  end;
  //00611B5F-00611D44: Index 'mut' - analog ueber die Mutter der
  //Startperson. Hier prueft das Original vor dem Anhaengen, ob
  //'zahl6(Nummer)+*' schon in der jeweiligen Kette steht
  //(@LStrPos 00611C28/00611CD4); der erste Durchlauf oben tut
  //das nicht (asymmetrischer Quirk).
  DataModule2.tblPersonen6.IndexName := 'mut';          //00611B6C
  DataModule2.tblPersonen6.First;                       //00611B79
  if (vatersMutter > 0) and DataModule2.tblPersonen6.FindKey([vatersMutter]) then //00611B9F
  begin
    while DataModule2.tblPersonen6Mutter.AsInteger = vatersMutter do //00611D2E
    begin
      if DataModule2.tblPersonen6Nummer.AsInteger <> vaterNummer then //00611BC1
      begin
        textPuffer := UpperCase(DataModule2.tblPersonen6Geschlecht.AsString); //00611BE3
        if textPuffer = 'M' then
        begin
          suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00611C1A (@LStrCat)
          if Pos(suchSchluessel, vaterKette) = 0 then             //00611C28 (@LStrPos)
            vaterKette := vaterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00611C63
        end
        else if textPuffer = 'W' then
        begin
          suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00611CC6
          if Pos(suchSchluessel, mutterKette) = 0 then             //00611CD4
            mutterKette := mutterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00611D0B
        end;
      end;
      DataModule2.tblPersonen6.Next;                    //00611D18
      if DataModule2.tblPersonen6.Eof then
        Break;                                    //00611D2C
    end;
  end;
  //00611D44-00611F2F: Index 'vat' ueber muttersVater (=[ebp-30]) -
  //die Eltern des Vaters der Startperson. Nummer = mutterNummer
  //wird ausgelassen, alle anderen Eintraege mit Pos-Duplikatpruefung.
  DataModule2.tblPersonen6.IndexName := 'vat';          //00611D51
  DataModule2.tblPersonen6.First;                       //00611D5E
  if (muttersVater > 0) and DataModule2.tblPersonen6.FindKey([muttersVater]) then //00611D84
  begin
    while DataModule2.tblPersonen6Vater.AsInteger = muttersVater do //00611F19
    begin
      if DataModule2.tblPersonen6Nummer.AsInteger <> mutterNummer then //00611DA6
      begin
        textPuffer := UpperCase(DataModule2.tblPersonen6Geschlecht.AsString); //00611DCB
        if textPuffer = 'M' then
        begin
          suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00611E05
          if Pos(suchSchluessel, vaterKette) = 0 then             //00611E13
            vaterKette := vaterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00611E4E
        end
        else if textPuffer = 'W' then
        begin
          suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00611EB1
          if Pos(suchSchluessel, mutterKette) = 0 then             //00611EBF
            mutterKette := mutterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00611EF6
        end;
      end;
      DataModule2.tblPersonen6.Next;                    //00611EF3
      if DataModule2.tblPersonen6.Eof then
        Break;                                    //00611F17
    end;
  end;
  //00611F2F-0061211A: Index 'mut' ueber muttersMutter (=[ebp-34]) -
  //dasselbe fuer die Eltern der Mutter der Startperson.
  DataModule2.tblPersonen6.IndexName := 'mut';          //00611F3C
  DataModule2.tblPersonen6.First;                       //00611F49
  if (muttersMutter > 0) and DataModule2.tblPersonen6.FindKey([muttersMutter]) then //00611F6F
  begin
    while DataModule2.tblPersonen6Mutter.AsInteger = muttersMutter do //00612104
    begin
      if DataModule2.tblPersonen6Nummer.AsInteger <> mutterNummer then //00611F91
      begin
        textPuffer := UpperCase(DataModule2.tblPersonen6Geschlecht.AsString); //00611FB6
        if textPuffer = 'M' then
        begin
          suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00611FF0
          if Pos(suchSchluessel, vaterKette) = 0 then             //00611FFE
            vaterKette := vaterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00612039
        end
        else if textPuffer = 'W' then
        begin
          suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0061209C
          if Pos(suchSchluessel, mutterKette) = 0 then             //006120AA
            mutterKette := mutterKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //006120E1
        end;
      end;
      DataModule2.tblPersonen6.Next;                    //006120EE
      if DataModule2.tblPersonen6.Eof then
        Break;                                    //00612102
    end;
  end;
  //0061211A-00612152: Index zuruecksetzen und die Startperson
  //(ihre Nummer steht noch in [ebp-8]) erneut suchen.
  DataModule2.tblPersonen6.IndexName := '';             //00612124
  DataModule2.tblPersonen6.FindKey([startNummer]);               //00612140
  BearbeitenFrame.grdListe.Visible := True;                    //00612147 (dl=1)
  //00612152-006121E0: Kopfzeile 0: Nummer, 'Base(n) von ' + Name +
  //' ' + Vorname (@LStrCatN 4).
  BearbeitenFrame.grdListe.Cells[0, 0] :=
    IntToStr(DataModule2.tblPersonen6Nummer.AsInteger); //0061217B
  BearbeitenFrame.SetzeListenSprungnummer(0, DataModule2.tblPersonen6Nummer.AsInteger);
  BearbeitenFrame.grdListe.Cells[1, 0] := 'Base(n) von ' +
    DataModule2.tblPersonen6Name.AsString + ' ' +
    DataModule2.tblPersonen6Vornamen.AsString;          //006121E0
  //006121E5-006122C0: Geburtsjahr als '* ', sonst Taufjahr als '~ '
  //in Spalte 2.
  if Trim(DataModule2.tblPersonen6Gebjahr.AsString) <> '' then
    BearbeitenFrame.grdListe.Cells[2, 0] := '* ' +
      DataModule2.tblPersonen6Gebjahr.AsString          //0061224F (@LStrCat3)
  else if Trim(DataModule2.tblPersonen6Taufjahr.AsString) <> '' then
    BearbeitenFrame.grdListe.Cells[2, 0] := '~ ' +
      DataModule2.tblPersonen6Taufjahr.AsString;        //006122C0 (@LStrCat3)
  //006122C5-0061232F: Sterbejahr als '+ ' in Spalte 3.
  if Trim(DataModule2.tblPersonen6Stjahr.AsString) <> '' then
    BearbeitenFrame.grdListe.Cells[3, 0] := '+ ' +
      DataModule2.tblPersonen6Stjahr.AsString;          //0061232F (@LStrCat3)
  //00612334-00612378: eine Leerzeile anlegen, Beschriftung
  //'Tante(n):' in Spalte 1, ausgabeZeile zeigt auf die naechste Zeile.
  BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1;  //00612341
  BearbeitenFrame.grdListe.Cells[1, BearbeitenFrame.grdListe.RowCount - 1] := 'Tante(n):'; //0061235D
  ausgabeZeile := BearbeitenFrame.grdListe.RowCount;                    //00612368 (EDI)
  DataModule2.tblPersonen6.IndexName := '';                //00612378
  //0061237D-00612957: mutterKette enthaelt 7-Zeichen-Bloecke
  //(6 Ziffern + Kennzeichen). Ein '#' an Position 7 markiert
  //einen bereits anderswo erschienenen Eintrag und wird
  //uebersprungen (006123E0).
  kettenZaehler := Round(Length(mutterKette) / 7);           //00612397 (614024=7)
  for kettenIndex := 1 to kettenZaehler do
  begin
    if Copy(mutterKette, (kettenIndex - 1) * 7 + 7, 1) = '#' then
      Continue;                                     //006123E0 -> 00612951
    kettenNummer := StrToInt(Copy(mutterKette, (kettenIndex - 1) * 7 + 1, 6)); //0061240C
    DataModule2.tblPersonen6.FindKey([kettenNummer]);          //00612425
    //0061245E-00612653: weibliche Verwandte als eigene Zeile.
    if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'W' then
    begin
      BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1; //00612471
      BearbeitenFrame.grdListe.Cells[0, ausgabeZeile] :=
        IntToStr(DataModule2.tblPersonen6Nummer.AsInteger); //0061249F
      BearbeitenFrame.SetzeListenSprungnummer(ausgabeZeile, DataModule2.tblPersonen6Nummer.AsInteger);
      BearbeitenFrame.grdListe.Cells[1, ausgabeZeile] :=
        DataModule2.tblPersonen6Name.AsString + ' ' +
        DataModule2.tblPersonen6Vornamen.AsString;         //006124FF
      if Trim(DataModule2.tblPersonen6Gebjahr.AsString) <> '' then
        BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '* ' +
          DataModule2.tblPersonen6Gebjahr.AsString          //0061256E
      else if Trim(DataModule2.tblPersonen6Taufjahr.AsString) <> '' then
        BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '~ ' +
          DataModule2.tblPersonen6Taufjahr.AsString;        //006125DF
      if Trim(DataModule2.tblPersonen6Stjahr.AsString) <> '' then
        BearbeitenFrame.grdListe.Cells[3, ausgabeZeile] := '+ ' +
          DataModule2.tblPersonen6Stjahr.AsString;          //0061264E
      Inc(ausgabeZeile);                                   //00612653
    end;
    //00612654-0061295D: ist der Ketteneintrag maennlich, werden
    //dessen Ehepartner aus Table10 (Index 'num') als weitere Zeilen
    //ausgegeben. Vor dem FindKey auf Table9 wird die Position des
    //Onkels gemerkt (vtbl+150) und nach jeder Partnerzeile wieder
    //hergestellt (vtbl+1A0 GotoBookmark) - sonst verliese die
    //Schleifenbedingung ihren Bezugswert.
    DataModule2.tblEhen2.IndexName := 'num';       //00612661
    if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'M' then
    begin
      if DataModule2.tblEhen2.FindKey([DataModule2.tblPersonen6Nummer.AsInteger]) then //006126C1
      begin
        buchMarke := TBookmark(PChar(DataModule2.tblPersonen6.Bookmark)); //006126DD
        while DataModule2.tblEhen2Nummer.AsInteger =
              DataModule2.tblPersonen6Nummer.AsInteger do           //0061292D
        begin
          DataModule2.tblPersonen6.FindKey([DataModule2.tblEhen2Epnum.AsInteger]); //00612707
          BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1;  //00612719
          BearbeitenFrame.grdListe.Cells[0, ausgabeZeile] :=
            IntToStr(DataModule2.tblPersonen6Nummer.AsInteger);    //00612747
          BearbeitenFrame.SetzeListenSprungnummer(ausgabeZeile, DataModule2.tblPersonen6Nummer.AsInteger);
          BearbeitenFrame.grdListe.Cells[1, ausgabeZeile] :=
            DataModule2.tblPersonen6Name.AsString + ' ' +
            DataModule2.tblPersonen6Vornamen.AsString;             //006127A7
          if Trim(DataModule2.tblPersonen6Gebjahr.AsString) <> '' then
            BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '* ' +
              DataModule2.tblPersonen6Gebjahr.AsString              //00612816
          else if Trim(DataModule2.tblPersonen6Taufjahr.AsString) <> '' then
            BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '~ ' +
              DataModule2.tblPersonen6Taufjahr.AsString;            //00612887
          if Trim(DataModule2.tblPersonen6Stjahr.AsString) <> '' then
            BearbeitenFrame.grdListe.Cells[3, ausgabeZeile] := '+ ' +
              DataModule2.tblPersonen6Stjahr.AsString;              //006128F6
          Inc(ausgabeZeile);                                       //006128FB
          DataModule2.tblEhen2.Next;                          //006128FC
          if DataModule2.tblEhen2.Eof then
            Break;                                           //00612918
          DataModule2.tblPersonen6.GotoBookmark(buchMarke);              //00612927
        end;
      end;
    end;
  end;
  //0061295D-00612D74: Onkel-Kette onkelKette aufbauen. Zuerst alle
  //Saetze mit Vater = vaterNummer (Index 'vat'); die Nummer der
  //Startperson selbst wird ausgelassen.
  DataModule2.tblPersonen6.IndexName := 'vat';         //00612CBD
  DataModule2.tblPersonen6.First;                      //00612CCA
  onkelKette := '';                                  //00612CD2
  if vaterNummer > 0 then
  begin
    DataModule2.tblPersonen6.FindKey([vaterNummer]);       //00612CF8 (ohne Treffertest)
    while DataModule2.tblPersonen6Vater.AsInteger = vaterNummer do //00612D62
    begin
      if DataModule2.tblPersonen6Nummer.AsInteger <> startNummer then
        onkelKette := onkelKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00612D3F
      DataModule2.tblPersonen6.Next;                   //00612D4C
      if DataModule2.tblPersonen6.Eof then
        Break;                                   //00612D60
    end;
  end;
  //00612D74-00612ED4: die Partner des Vaters aus Table10 ('num')
  //durchlaufen und deren Kinder (Index 'mut' von Table9) mit
  //Vater = Epnum zur Onkel-Kette hinzufuegen. Epnum = mutterNummer
  //wird ausgelassen (die leibliche Mutter).
  DataModule2.tblEhen2.Open;                      //00612D37
  DataModule2.tblEhen2.IndexName := 'num';        //00612D8E
  if DataModule2.tblEhen2.FindKey([vaterNummer]) then //00612DAA
  begin
    while DataModule2.tblEhen2Nummer.AsInteger = vaterNummer do //00612EBE
    begin
      if DataModule2.tblEhen2Epnum.AsInteger <> mutterNummer then //00612DCC
      begin
        DataModule2.tblPersonen6.IndexName := 'mut';    //00612DDF
        DataModule2.tblPersonen6.First;                 //00612DEC
        DataModule2.tblPersonen6.FindKey([DataModule2.tblEhen2Epnum.AsInteger]); //00612E12
        while DataModule2.tblPersonen6Vater.AsInteger =
              DataModule2.tblEhen2Epnum.AsInteger do          //00612E7C
        begin
          if DataModule2.tblPersonen6Nummer.AsInteger <> startNummer then
            onkelKette := onkelKette + zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00612E59
          DataModule2.tblPersonen6.Next;                //00612E66
          if DataModule2.tblPersonen6.Eof then
            Break;                                //00612E7A
        end;
      end;
      DataModule2.tblEhen2.Next;                  //00612EA8
      if DataModule2.tblEhen2.Eof then
        Break;                                    //00612EBC
    end;
  end;
  //00612ED4-0061320D: alle Partner der Startperson aus Table10
  //('num'). Zu jedem Partner werden dessen Vater- und
  //Mutter-Vorfahren in onkelKette gesammelt, mit Pos-Duplikatpruefung.
  DataModule2.tblEhen2.IndexName := 'num';        //00612EE1
  DataModule2.tblEhen2.First;                     //00612EEE
  if DataModule2.tblEhen2.FindKey([startNummer]) then      //00612F0A
  begin
    while DataModule2.tblEhen2Nummer.AsInteger = startNummer do //006131F7
    begin
      if DataModule2.tblEhen2Epnum.AsInteger > 0 then //00612F2B
      begin
        partnerNummer2 := DataModule2.tblEhen2Epnum.AsInteger; //00612F3E
        DataModule2.tblPersonen6.IndexName := '';        //00612F4B
        DataModule2.tblPersonen6.First;                  //00612F58
        DataModule2.tblPersonen6.FindKey([partnerNummer2]);  //00612F7E
        //Vater-Seite des Partners: Index 'vat', Schleife ueber
        //Vater = Table9Vater(Partner), ohne den Partner selbst.
        if DataModule2.tblPersonen6Vater.AsInteger > 0 then //00612F92
        begin
          zeile := DataModule2.tblPersonen6Vater.AsInteger; //00612FA5 (EDI)
          DataModule2.tblPersonen6.IndexName := 'vat';   //00612FB4
          DataModule2.tblPersonen6.First;                //00612FC1
          DataModule2.tblPersonen6.FindKey([zeile]);       //00612FDA
          while DataModule2.tblPersonen6Vater.AsInteger = zeile do //00613081
          begin
            if DataModule2.tblPersonen6Nummer.AsInteger <> partnerNummer2 then //00612FF4
            begin
              suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00613019
              if Pos(suchSchluessel, onkelKette) = 0 then         //00613027
                onkelKette := onkelKette + suchSchluessel;            //0061305E
            end;
            DataModule2.tblPersonen6.Next;               //0061306B
            if DataModule2.tblPersonen6.Eof then
              Break;                                //0061307F
          end;
        end;
        //Mutter-Seite des Partners: Index 'mut', aber die
        //Schleifenbedingung vergleicht weiterhin das Vater-Feld
        //(878) mit der gemerkten Mutter (EDI) - Quirk des
        //Originals (006131C4). Auch der Partner-Ausschluss fehlt
        //hier (nur die Pos-Pruefung).
        DataModule2.tblPersonen6.IndexName := '';        //006130A0
        DataModule2.tblPersonen6.First;                  //006130AD
        DataModule2.tblPersonen6.FindKey([partnerNummer2]);  //006130D3
        if DataModule2.tblPersonen6Mutter.AsInteger > 0 then //006130E7
        begin
          zeile := DataModule2.tblPersonen6Mutter.AsInteger; //006130FA
          DataModule2.tblPersonen6.IndexName := 'mut';   //00613109
          DataModule2.tblPersonen6.First;                //00613116
          DataModule2.tblPersonen6.FindKey([zeile]);       //0061312F
          while DataModule2.tblPersonen6Vater.AsInteger = zeile do //006131C4
          begin
            suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //0061315C
            if Pos(suchSchluessel, onkelKette) = 0 then           //0061316A
              onkelKette := onkelKette + suchSchluessel;              //006131A1
            DataModule2.tblPersonen6.Next;               //006131AE
            if DataModule2.tblPersonen6.Eof then
              Break;                                //006131C2
          end;
        end;
      end;
      DataModule2.tblEhen2.Next;                   //006131D9
      if DataModule2.tblEhen2.Eof then
        Break;                                     //006131F5
    end;
  end;
  //0061320D-006135C9: aus der Onkel-Kette onkelKette die Nichten
  //bauen. Je nach Geschlecht des Onkels wird mit Index 'vat'
  //(Vater = Nummer) bzw. 'mut' (Quirk: Bedingung weiterhin auf
  //dem Vater-Feld 878) dessen Kinder gesammelt; die Startperson
  //und Duplikate werden ausgelassen.
  nichtenKette := '';                                     //00613210
  if Trim(onkelKette) <> '' then
  begin
    kettenZaehler := Round(Length(onkelKette) / 7);          //00613250
    DataModule2.tblPersonen6.IndexName := '';             //00613271
    for kettenIndex := 1 to kettenZaehler do
    begin
      kettenNummer := StrToInt(Copy(onkelKette, (kettenIndex - 1) * 7 + 1, 6)); //0061329E
      DataModule2.tblPersonen6.FindKey([kettenNummer]);        //006132B7
      if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'M' then
      begin
        DataModule2.tblPersonen6.IndexName := 'vat';      //00613303
        DataModule2.tblPersonen6.First;                   //00613310
        DataModule2.tblPersonen6.FindKey([kettenNummer]);      //0061334A
        while DataModule2.tblPersonen6Vater.AsInteger = kettenNummer do //006133F5
        begin
          if DataModule2.tblPersonen6Nummer.AsInteger <> startNummer then //00613364
          begin
            suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00613389
            if Pos(suchSchluessel, nichtenKette) = 0 then           //00613397
              nichtenKette := nichtenKette + suchSchluessel;              //006133CE
          end;
          DataModule2.tblPersonen6.Next;                  //006133DB
          if DataModule2.tblPersonen6.Eof then
            Break;                                  //006133EF
        end;
      end
      else if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'W' then
      begin
        DataModule2.tblPersonen6.IndexName := 'mut';      //00613483
        DataModule2.tblPersonen6.First;                   //00613490
        DataModule2.tblPersonen6.FindKey([kettenNummer]);      //006134D4
        while DataModule2.tblPersonen6Vater.AsInteger = kettenNummer do //0061357B (878!)
        begin
          if DataModule2.tblPersonen6Nummer.AsInteger <> startNummer then //006134EE
          begin
            suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00613513
            if Pos(suchSchluessel, nichtenKette) = 0 then           //00613521
              nichtenKette := nichtenKette + suchSchluessel;              //00613558
          end;
          DataModule2.tblPersonen6.Next;                  //00613565
          if DataModule2.tblPersonen6.Eof then
            Break;                                  //00613579
        end;
      end;
    end;
  end;
  //006135C9-006138DA: 'Nichte(n):'-Kopf und weibliche Eintraege
  //aus nichtenKette - dieselbe Grid-Zeilenstruktur wie bei den Tanten.
  if Trim(nichtenKette) <> '' then
  begin
    BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1;  //006135F3
    BearbeitenFrame.grdListe.Cells[1, BearbeitenFrame.grdListe.RowCount - 1] := 'Nichte(n):'; //0061360F
  end;
  ausgabeZeile := BearbeitenFrame.grdListe.RowCount;                    //0061361A
  DataModule2.tblPersonen6.IndexName := '';                //0061362A
  kettenZaehler := Round(Length(nichtenKette) / 7);             //00613649
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(nichtenKette, (kettenIndex - 1) * 7 + 1, 6)); //00613686
    DataModule2.tblPersonen6.FindKey([kettenNummer]);           //0061369F
    if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'W' then
    begin
      BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1; //006136EB
      BearbeitenFrame.grdListe.Cells[0, ausgabeZeile] :=
        IntToStr(DataModule2.tblPersonen6Nummer.AsInteger); //00613719
      BearbeitenFrame.SetzeListenSprungnummer(ausgabeZeile, DataModule2.tblPersonen6Nummer.AsInteger);
      BearbeitenFrame.grdListe.Cells[1, ausgabeZeile] :=
        DataModule2.tblPersonen6Name.AsString + ' ' +
        DataModule2.tblPersonen6Vornamen.AsString;          //00613779
      if Trim(DataModule2.tblPersonen6Gebjahr.AsString) <> '' then
        BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '* ' +
          DataModule2.tblPersonen6Gebjahr.AsString           //006137E8
      else if Trim(DataModule2.tblPersonen6Taufjahr.AsString) <> '' then
        BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '~ ' +
          DataModule2.tblPersonen6Taufjahr.AsString;         //00613859
      if Trim(DataModule2.tblPersonen6Stjahr.AsString) <> '' then
        BearbeitenFrame.grdListe.Cells[3, ausgabeZeile] := '+ ' +
          DataModule2.tblPersonen6Stjahr.AsString;           //006138C8
      Inc(ausgabeZeile);                                    //006138CD
    end;
  end;
  //006138DA-00613A8A: aus der Vater-Kette vaterKette (Index 'vat')
  //alle weiblichen Kinder mit Vater = Kettennummer nach cousinenKette.
  cousinenKette := '';                                    //006138DD
  DataModule2.tblPersonen6.IndexName := 'vat';            //006138EF
  DataModule2.tblPersonen6.First;                         //006138FC
  kettenZaehler := Round(Length(vaterKette) / 7);           //0061391B
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(vaterKette, (kettenIndex - 1) * 7 + 1, 6)); //00613958
    DataModule2.tblPersonen6.FindKey([kettenNummer]);          //00613971
    while DataModule2.tblPersonen6Vater.AsInteger = kettenNummer do //00613A3C
    begin
      if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'W' then //006139AF
      begin
        suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //006139D4
        if Pos(suchSchluessel, cousinenKette) = 0 then              //006139E2
          cousinenKette := cousinenKette + suchSchluessel;                //00613A19
      end;
      DataModule2.tblPersonen6.Next;                      //00613A26
      if DataModule2.tblPersonen6.Eof then
        Break;                                      //00613A3A
    end;
  end;
  //00613A8A-00613C32: dasselbe aus der Mutter-Kette mutterKette
  //(Index 'mut'), hier mit dem Mutter-Feld (87C) als Bedingung.
  DataModule2.tblPersonen6.IndexName := 'mut';            //00613A97
  DataModule2.tblPersonen6.First;                         //00613AA4
  kettenZaehler := Round(Length(mutterKette) / 7);           //00613AC3
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(mutterKette, (kettenIndex - 1) * 7 + 1, 6)); //00613B00
    DataModule2.tblPersonen6.FindKey([kettenNummer]);          //00613B19
    while DataModule2.tblPersonen6Mutter.AsInteger = kettenNummer do //00613BE4
    begin
      if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'W' then //00613B57
      begin
        suchSchluessel := zahl6(DataModule2.tblPersonen6Nummer.AsInteger) + '*'; //00613B7C
        if Pos(suchSchluessel, cousinenKette) = 0 then              //00613B8A
          cousinenKette := cousinenKette + suchSchluessel;                //00613BC1
      end;
      DataModule2.tblPersonen6.Next;                      //00613BCE
      if DataModule2.tblPersonen6.Eof then
        Break;                                      //00613BE2
    end;
  end;
  //00613C32-00613F15: 'Cousine(n):'-Kopf und die Grid-Zeilen
  //aus cousinenKette (ohne Geschlechtstest - die Kette enthaelt nur
  //weibliche Eintraege).
  if Trim(cousinenKette) <> '' then
  begin
    BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1; //00613C5C
    BearbeitenFrame.grdListe.Cells[1, BearbeitenFrame.grdListe.RowCount - 1] := 'Cousine(n):'; //00613C84
  end;
  ausgabeZeile := BearbeitenFrame.grdListe.RowCount;                    //00613C8F
  DataModule2.tblPersonen6.IndexName := '';                //00613C9F
  kettenZaehler := Round(Length(cousinenKette) / 7);            //00613CBE
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(cousinenKette, (kettenIndex - 1) * 7 + 1, 6)); //00613CFB
    DataModule2.tblPersonen6.FindKey([kettenNummer]);           //00613D14
    BearbeitenFrame.grdListe.RowCount := BearbeitenFrame.grdListe.RowCount + 1; //00613D26
    BearbeitenFrame.grdListe.Cells[0, ausgabeZeile] :=
      IntToStr(DataModule2.tblPersonen6Nummer.AsInteger);  //00613D54
    BearbeitenFrame.SetzeListenSprungnummer(ausgabeZeile, DataModule2.tblPersonen6Nummer.AsInteger);
    BearbeitenFrame.grdListe.Cells[1, ausgabeZeile] :=
      DataModule2.tblPersonen6Name.AsString + ' ' +
      DataModule2.tblPersonen6Vornamen.AsString;           //00613DB4
    if Trim(DataModule2.tblPersonen6Gebjahr.AsString) <> '' then
      BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '* ' +
        DataModule2.tblPersonen6Gebjahr.AsString            //00613E23
    else if Trim(DataModule2.tblPersonen6Taufjahr.AsString) <> '' then
      BearbeitenFrame.grdListe.Cells[2, ausgabeZeile] := '~ ' +
        DataModule2.tblPersonen6Taufjahr.AsString;          //00613E94
    if Trim(DataModule2.tblPersonen6Stjahr.AsString) <> '' then
      BearbeitenFrame.grdListe.Cells[3, ausgabeZeile] := '+ ' +
        DataModule2.tblPersonen6Stjahr.AsString;            //00613F03
    Inc(ausgabeZeile);                                     //00613F08
  end;
  finally
    //00613F15-00613F88: aeusserer Frame-Abbau. Der
    //Finally-Koerper 00613F22-00613F7A raeumt nur verwaltete
    //Slots (@LStrArrayClr([ebp-314],63)/([ebp-188],2)/
    //([ebp-17C],17)/([ebp-11C],2E)/([ebp-58],8) und
    //@LStrClr([ebp-180])) - ohne sichtbare Wirkung, daher
    //gemaess KONVENTION leerer finally. Handler 00613F7B
    //-> @HandleFinally, Resume 00613F80 -> 00613F22,
    //Epilog 00613F82-00613F88.
  end;
end;

procedure TForm1.tabBearbeitenShow(Sender: TObject);
begin
  { The field for the name gets focus; a new-record path may have already
    selected another field in anzeigen. }
  BearbeitenFrame.dbeVornamen.SetFocus;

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

procedure TForm1.Vorlist(Sender: TObject);
var
  startNummer, potenzGrenze, generationenAnzahl, potenzBasis: Integer; //[ebp-30]/[-14]/[-10]/ebx
  aktuelleGeneration, laufZaehler, vaterAnzahl, mutterAnzahl: Integer; //edi/esi/[-34]/[-3C]
  kekKoeffizient, potenzWert: Extended;                       //[ebp-48]/[-90]
  listenArt: Integer;                          //[ebp-38] ComboBox1.ItemIndex
  nummerKette, doppelKette, nummerText, meldungText, eingabeText: AnsiString; //[ebp-58]/[-50]/[-94]/[-A4]/[-78]
  datumText, zeilenText, textPuffer, letzteQuelle: AnsiString; //Datums-/Zeilenpuffer
   aktuelleNummer, doppelNummer, doppelZeilenNr: Integer; //[ebp-24]/[-28]/[-2C]
  zeilenVorschau: TStringList;
  sonderFall: Boolean;                            //[ebp-59]
  i: Integer;
begin
  { (00607C78..0060BFF3) Vorfahrenlisten: baut ueber Table24 (1D0)
    eine generierte Ahnenliste mit Kekuelé-Koeffizient (Kek) auf,
    zeigt danach abhaengig von Form19.cmbListenart entweder eine
    chronologische oder eine alphabetische Liste an und gibt sie
    ueber Form15.QuickRep1 aus. Der aeussere Frame hat 175
    verwaltete Slots, Handler 0060BFF3; der innere Frame
    00607D39/0060B6F3 hat einen echten finally-Koerper
    (Form19.Release; Screen.Cursor := crDefault). }
  try
    //00607CB0: Registerkarte 2 aktivieren.
    pagWert1.ActivePage := tabBearbeiten;
    //00607CC7: Nummer der Startperson merken.
    startNummer := DataModule2.tblPersonenNummer.AsInteger;         //[ebp-30]
    nummerKette := '';                                          //[ebp-4C]/[-58] (Frame ist null-initialisiert)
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
      aktuelleGeneration := 1;                                     //edi
      nummerKette := '';                                        //[ebp-50] (zweiter Puffer)
      //00607FAB-00607FCE: Edit2 (368) als Start-Koeffizient.
      eingabeText := Form19.edtKekNr.Text;                          //00607FBB [ebp-70]
      if not TryStrToInt(eingabeText, potenzBasis) or (potenzBasis < 1) then
      begin
        ShowMessage('Bitte eine positive Kekule-Nummer eingeben.');
        Exit;
      end;
      kekKoeffizient := potenzBasis;                                      //[ebp-74] -> [ebp-48] (fild/fstp)
      //00607FD9-00607FF6: Edit1 (34C) als Potenz-Grenze.
      eingabeText := Form19.edtGenerationen.Text;                          //00607FE9 [ebp-78]
      if not TryStrToInt(eingabeText, potenzGrenze) or (potenzGrenze < 1) then
      begin
        ShowMessage('Bitte eine positive Generationenzahl eingeben.');
        Exit;
      end;
      //00607FF9-00608092: temporaere Tabellen leeren und
      //indizes setzen: Table24 (1D0), Table17 (13C),
      //Table18 (140, Index 'num').
      DataModule2.tblVorfahren.Open;                            //00608006
      DataModule2.tblVorfahren.Close;                           //00608018
      DataModule2.tblVorfahren.EmptyTable;                      //0060802A
      DataModule2.tblVorfahren.Open;                            //0060803C
      DataModule2.tblVorfahren.IndexName := '';                 //00608050
      DataModule2.tblPersonen7.Open;                            //00608062
      DataModule2.tblPersonen7.IndexName := '';                 //00608076
      DataModule2.tblEhen4.Open;                            //00608088
      DataModule2.tblEhen4.IndexName := 'num';              //0060809F
      //006080A4-006080C4: Startperson in Table17 suchen.
      if not DataModule2.tblPersonen7.FindKey([startNummer]) then
      begin
        ShowMessage('Die ausgewaehlte Startperson wurde nicht gefunden.');
        Exit;
      end;
      //006080C5-00608165: Startzeile in Table24 anlegen:
      //Pp/Lfdn = aktuelleGeneration(1), Nummer = Table17Nummer (944),
      //Kek = Startkoeffizient.
      DataModule2.tblVorfahren.Append;                          //006080D2
      DataModule2.tblVorfahrenPp.AsInteger := aktuelleGeneration;       //006080E8 ([ecx+0A8])
      DataModule2.tblVorfahrenLfdn.AsInteger := aktuelleGeneration;     //006080FF
      DataModule2.tblVorfahrenNummer.AsInteger := DataModule2.tblPersonen7Nummer.AsInteger; //00608128
      DataModule2.tblVorfahrenKek.AsFloat := kekKoeffizient;               //00608145 ([ecx+0A4])
      DataModule2.tblVorfahren.Post;                            //00608165 ([edx+248])
      //00608162-006081AA: nummerKette um die Startnummer ergaenzern
      //und die Laufzaehler initialisieren.
      nummerText := '';                                          //[ebp-84]
      nummerText := zahl6(DataModule2.tblPersonen7Nummer.AsInteger) + '*';
      nummerKette := nummerText;
      laufZaehler := 1;                                           //esi
      Inc(aktuelleGeneration);                                     //00608167 (edi=2)
      vaterAnzahl := 0;                                       //[ebp-34]
      mutterAnzahl := 0;                                      //[ebp-3C]
      //006081AA-0060862B: Breitensuche ueber die in Table24
      //abgelegten Ahnen. Jeder Datensatz trägt einen Kek-
      //Koeffizienten; beim Uebergang auf die Eltern wird er
      //verdoppelt. Die Potenzgrenze (Edit1) bricht die Suche ab.
      while True do
      begin
        //006081A5-006081CA: finde den naechsten Satz in Table24.
        if not DataModule2.tblVorfahren.FindKey([laufZaehler]) then     //006081C3
          Break;                                           //->00608630
        //0060820B-00608234: Nummer aus Table24, zugehoerigen
        //Satz in Table17 suchen und Kek-Koeffizient verdoppeln.
        DataModule2.tblPersonen7.FindKey([DataModule2.tblVorfahrenNummer.AsInteger]); //00608236
        kekKoeffizient := DataModule2.tblVorfahrenKek.AsFloat * 2;          //0060824D ([60C0B4]=2:Single)
        potenzWert := Exp(potenzGrenze * Ln(2));                          //Power(2, potenzGrenze)                      //00608272
        if not (potenzWert > Round(kekKoeffizient / potenzBasis)) then        //0060829D (ja -> 006082A7)
          Break;                                           //->00608630
        //006082A7-006083D9: Vater (Table17Vater, 948) vorhanden?
        if DataModule2.tblPersonen7Vater.AsInteger > 0 then     //006082BB
        begin
          DataModule2.tblVorfahren.Append;                       //006082CE
          DataModule2.tblVorfahrenPp.AsInteger := aktuelleGeneration;    //006082E4
          DataModule2.tblVorfahrenLfdn.AsInteger := aktuelleGeneration;  //006082FB
          DataModule2.tblVorfahrenNummer.AsInteger := DataModule2.tblPersonen7Vater.AsInteger; //00608324
          DataModule2.tblVorfahrenKek.AsFloat := kekKoeffizient;            //00608343
          DataModule2.tblVorfahren.Post;                         //00608358
          //0060835E-006083D5: Vaternummer nur einmal in
          //nummerKette aufnehmen ('*'-getrennte 7-Zeichen-Bloecke).
          nummerText := zahl6(DataModule2.tblPersonen7Vater.AsInteger) + '*'; //00608376/@LStrCat
          if Pos(nummerText, nummerKette) = 0 then                     //0060839B
            nummerKette := nummerKette + nummerText;                        //006083D0 (@LStrCatN 3)
          Inc(aktuelleGeneration);                                  //006083D5
          Inc(vaterAnzahl);                                    //006083D6
        end;
        //006083D9-00608425: Potenzgrenze erneut pruefen;
        //ansonsten Schleife beenden.
        potenzWert := Exp(potenzGrenze * Ln(2));                          //Power(2, potenzGrenze)                      //006083EF
        if not (potenzWert > Round(kekKoeffizient / potenzBasis)) then        //0060841F (jbe -> 00608630)
          Break;
        //00608425-00608431: Koeffizient um 1 erhoehen.
        kekKoeffizient := kekKoeffizient + 1;                                     //0060842E ([60C0B8]=1:Single)
        //00608432-00608564: Mutter (Table17Mutter, 94C).
        if DataModule2.tblPersonen7Mutter.AsInteger > 0 then     //00608446
        begin
          DataModule2.tblVorfahren.Append;                       //00608459
          DataModule2.tblVorfahrenPp.AsInteger := aktuelleGeneration;    //0060846F
          DataModule2.tblVorfahrenLfdn.AsInteger := aktuelleGeneration;  //00608486
          DataModule2.tblVorfahrenNummer.AsInteger := DataModule2.tblPersonen7Mutter.AsInteger; //006084AF
          DataModule2.tblVorfahrenKek.AsFloat := kekKoeffizient;            //006084CE
          DataModule2.tblVorfahren.Post;                         //006084E3
          nummerText := zahl6(DataModule2.tblPersonen7Mutter.AsInteger) + '*'; //00608501
          if Pos(nummerText, nummerKette) = 0 then                     //00608526
            nummerKette := nummerKette + nummerText;                        //0060855B
          Inc(aktuelleGeneration);                                  //00608542
          Inc(vaterAnzahl);                                    //00608561 (Originalzaehler [ebp-34])
        end;
        //00608564-006085DE: Generationenzahl und Potenz der
        //Mutterzaehlung berechnen.
        potenzWert := Exp(mutterAnzahl * Ln(2));                           //006085AE = Power(2, mutterAnzahl)
        if potenzWert < Round(kekKoeffizient / potenzBasis) then              //006085DE (jb -> 0060862A)
        begin
          Inc(laufZaehler);                                        //0060862A
          Continue;                                         //->006081AA
        end;
        if vaterAnzahl <> 0 then                              //006085E4
        begin
          Inc(mutterAnzahl);                                   //00608622
          vaterAnzahl := 0;                                    //00608627
          Inc(laufZaehler);                                        //0060862A
          Continue;                                         //->006081AA
        end;
        Break;                                             //->00608630
      end;
      generationenAnzahl := 0;
      DataModule2.tblVorfahren.First;
      while not DataModule2.tblVorfahren.Eof do
      begin
        i := 0;
        potenzWert := potenzBasis * 2.0;
        while DataModule2.tblVorfahrenKek.AsFloat >= potenzWert do
        begin
          Inc(i);
          potenzWert := potenzWert * 2;
        end;
        if i > generationenAnzahl then
          generationenAnzahl := i;
        DataModule2.tblVorfahren.Next;
      end;
      //00608630-006086E1: Indizes zuruecksetzen und die
      //Zwischentabellen Table14 (0E0) und Table27 (1F8) leeren.
      DataModule2.tblPersonen7.IndexName := '';                  //0060863F
      DataModule2.tblAusgabeZeilen.Open;                             //00608651
      DataModule2.tblAusgabeZeilen.Close;                            //00608663
      DataModule2.tblAusgabeZeilen.EmptyTable;                       //00608675
      DataModule2.tblAusgabeZeilen.Open;                             //00608687
      DataModule2.tblAlphabetListe.Open;                             //00608699
      DataModule2.tblAlphabetListe.Close;                            //006086AB
      DataModule2.tblAlphabetListe.EmptyTable;                       //006086BD
      DataModule2.tblAlphabetListe.Open;                             //006086CF
      DataModule2.tblVorfahren.First;                            //006086E1
      Screen.Cursor := crDefault;                           //006086EF
      //006086F4-0060874A: Abschlussmeldung mit Generationen-
      //und Personenzahl (nummerKette enthaelt 7 Zeichen pro Person).
      meldungText := IntToStr(generationenAnzahl + 1) + ' Generation(en) / ' +
        IntToStr(Round(Length(nummerKette) / 7)) + ' Person(en) gefunden.'; //0060874A (@LStrCatN 4)
      ShowMessage(meldungText);                                  //00608755
      //0060875A-00608769: gewaehlte Listenart (ComboBox1) und
      //Sanduhr fuer die Ausgabe.
      listenArt := Form19.cmbListenart.ItemIndex;              //00608769 ([edx+0C8])
      Screen.Cursor := crHourGlass;                         //0060877D
      laufZaehler := 1;                                            //esi
      //[ebp-20] := 0, Table38 (530) mit Index 'tit' oeffnen.
      DataModule2.tblGedcomQuellenTitel.Open;                             //00608799
      DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';               //006087B0
      DataModule2.tblGedcomQuellenTitel.First;                            //006087C2
      vaterAnzahl := 1;                                        //[ebp-1C] Zeilenzaehler
      gListenTitel := 'Vorfahren von';                     //006087D8
      //006087E2-0060B64E: Ausgabe-Schleife ueber alle Saetze in
      //Table24. Pro Satz wird - je nach CheckBox7/ComboBox1 -
      //ein Datensatz in Table27 (chronologisch) und/oder eine
      //Textzeile in Table14 (memo) erzeugt. [ebp-1C] zaehlt die
      //Zeilen, [ebp-20]/[ebp-24] sind Zwischenspeicher.
      while not DataModule2.tblVorfahren.Eof do             //0060B68D
      begin
        doppelZeilenNr := 0; { Nur Treffer im aktuellen Satz sind Doppelungen. }
        nummerText := '';                                    //[ebp-2C] Zeilennummer
        //006087E7-006088E6: CheckBox8 - Doppelsuche. Ist die
        //Person im Verarbeitungsstring [ebp-50] bereits enthalten,
        //wird der Kek aus dem 'dsn'-Index gelesen und der Satz
        //ueber die Pp-Nummer wiederhergestellt; sonst wird die
        //Nummer in den Verarbeitungsstring aufgenommen.
        if Form19.chkAhnenschwund.Checked then                //006087FE
        begin
          if Pos(zahl6(DataModule2.tblVorfahrenNummer.AsInteger), doppelKette) > 0 then //00608831
          begin
            aktuelleGeneration := DataModule2.tblVorfahrenPp.AsInteger; //00608849 (edi)
            doppelNummer := DataModule2.tblVorfahrenNummer.AsInteger; //0060885A ([ebp-28])
            DataModule2.tblVorfahren.IndexName := 'dsn';     //00608872
            DataModule2.tblVorfahren.FindKey([doppelNummer]);        //00608893
            doppelZeilenNr := Round(DataModule2.tblVorfahrenKek.AsFloat); //006088AF [ebp-2C]
            DataModule2.tblVorfahren.IndexName := '';         //006088C1
            DataModule2.tblVorfahren.FindKey([aktuelleGeneration]);   //006088DF
          end
          else
            doppelKette := '*' + zahl6(DataModule2.tblVorfahrenNummer.AsInteger) + doppelKette; //00608919
        end;
        //0060891E-00608949: Person in Table17 suchen.
        DataModule2.tblPersonen7.FindKey([DataModule2.tblVorfahrenNummer.AsInteger]); //00608949
        //0060894E-00608F61: Table27-Datensatz (nur wenn
        //CheckBox7 gesetzt oder Listenart=0).
        if Form19.chkAlphabetisch.Checked or (listenArt <> 1) then //00608965/0060896B
        begin
          DataModule2.tblAlphabetListe.Append;                   //0060897E
          DataModule2.tblAlphabetListeDsn.AsInteger := DataModule2.tblVorfahrenNummer.AsInteger; //006089A6
          DataModule2.tblAlphabetListeKn.AsString := FloatToStr(DataModule2.tblVorfahrenKek.AsFloat); //006089E5
          DataModule2.tblAlphabetListeNamvorn.AsString :=
            DataModule2.tblPersonen7Name.AsString + ' ' + DataModule2.tblPersonen7Vornamen.AsString; //00608A37 (@LStrCatN 3)
          //00608A68-00608B95: Geburtsjahr vorhanden ->
          //' * TT.MM.JJJJ.' an Namvorn und Jahr in Geb.
          if Trim(DataModule2.tblPersonen7Gebjahr.AsString) <> '' then //00608A87
          begin
            nummerText := DataModule2.tblPersonen7Gebtag.AsString + '.' +
              DataModule2.tblPersonen7Gebmonat.AsString + '.' +
              DataModule2.tblPersonen7Gebjahr.AsString;       //00608B21 (@LStrCatN 5)
            datumNormalisieren(nummerText, datumText);              //00608B32 (005D31EC)
            DataModule2.tblAlphabetListeNamvorn.AsString := DataModule2.tblAlphabetListeNamvorn.AsString +
              ' * ' + datumText + '.';                        //00608B48 (@LStrCatN 3)
            DataModule2.tblAlphabetListeGeb.AsString := DataModule2.tblPersonen7Gebjahr.AsString; //00608B8F
          end
          //00608B9A-00608CDC: sonst Taufjahr vorhanden ->
          //' ~ TT.MM.JJJJ.' an Namvorn und Jahr in Geb.
          else if Trim(DataModule2.tblPersonen7Taufjahr.AsString) <> '' then //00608BCA
          begin
            nummerText := DataModule2.tblPersonen7Tauftag.AsString + '.' +
              DataModule2.tblPersonen7Taufmonat.AsString + '.' +
              DataModule2.tblPersonen7Taufjahr.AsString;       //00608C62
            datumNormalisieren(nummerText, datumText);              //00608C73
            DataModule2.tblAlphabetListeNamvorn.AsString := DataModule2.tblAlphabetListeNamvorn.AsString +
              ' ~ ' + datumText + '.';                        //00608C89
            DataModule2.tblAlphabetListeGeb.AsString := DataModule2.tblPersonen7Taufjahr.AsString; //00608CD6
          end;
          //00608CDC-00608E1A: Sterbejahr vorhanden ->
          //' + TT.MM.JJJJ.' an Namvorn und Jahr in Sterb.
          if Trim(DataModule2.tblPersonen7Stjahr.AsString) <> '' then //00608D0C
          begin
            nummerText := DataModule2.tblPersonen7Sttag.AsString + '.' +
              DataModule2.tblPersonen7Stmonat.AsString + '.' +
              DataModule2.tblPersonen7Stjahr.AsString;        //00608DA6
            datumNormalisieren(nummerText, datumText);              //00608DB7
            DataModule2.tblAlphabetListeNamvorn.AsString := DataModule2.tblAlphabetListeNamvorn.AsString +
              ' + ' + datumText + '.';                        //00608DCD
            DataModule2.tblAlphabetListeSterb.AsString := DataModule2.tblPersonen7Stjahr.AsString; //00608E14
          end
          //00608E1F-00608F61: sonst Bestattungsjahr ->
          //' + TT.MM.JJJJ.' und Jahr in Sterb.
          else if Trim(DataModule2.tblPersonen7Begjahr.AsString) <> '' then
          begin
            nummerText := DataModule2.tblPersonen7Begtag.AsString + '.' +
              DataModule2.tblPersonen7Begmonat.AsString + '.' +
              DataModule2.tblPersonen7Begjahr.AsString;
            datumNormalisieren(nummerText, datumText);
            DataModule2.tblAlphabetListeNamvorn.AsString := DataModule2.tblAlphabetListeNamvorn.AsString +
              ' + ' + datumText + '.';
            DataModule2.tblAlphabetListeSterb.AsString := DataModule2.tblPersonen7Begjahr.AsString;
          end;
          DataModule2.tblAlphabetListe.Post;                      //00608F70
        end;
        //00608F76-00608FE5: nur im Modus 'chronologisch' und
        //wenn die ComboBox1 nicht 'alphabetisch' ist. Leerzeilen
        //und Generationsueberschriften in Table14 (0E0) erzeugen.
        if listenArt <> 1 then                           //00608F7A
        begin
          //00608F80-00608FA8: bei geradem Kek eine Leerzeile schreiben.
          if Round(DataModule2.tblVorfahrenKek.AsFloat) mod 2 = 0 then
          begin
            DataModule2.tblAusgabeZeilen.Append;                  //00608FB7
            DataModule2.tblAusgabeZeilenZeile.AsString := ' ';    //00608FD0
            DataModule2.tblAusgabeZeilen.Post;                    //00608FE5
          end;
          aktuelleNummer := DataModule2.tblPersonen7Nummer.AsInteger; //00609002 [ebp-24]
          //00609055-0060915A: Generationsueberschrift nur wenn
          //Power(2, laufZaehler) > Round(Kek/ebx); mit der zweiten
          //Potenzgrenze wird die Schleife frueh beendet.
          if not (Exp(laufZaehler * Ln(2)) > Round(DataModule2.tblVorfahrenKek.AsFloat / potenzBasis)) then //006090AD
          begin
            if not (Exp(potenzGrenze * Ln(2)) > Round(DataModule2.tblVorfahrenKek.AsFloat / potenzBasis)) then //00609108
              Break;                                     //->0060B693
            DataModule2.tblAusgabeZeilen.Append;                  //0060911B
            roem(laufZaehler, textPuffer);                            //0060912B
            DataModule2.tblAusgabeZeilenZeile.AsString := textPuffer;   //00609145
            DataModule2.tblAusgabeZeilen.Post;                    //0060915A
            Inc(laufZaehler);                                   //00609160
          end;
          //00609161-00609603: Ehen des Vorfahren aus Table18
          //(140) lesen und als 'ooS ' bzw. 'oo '-Zeilen in
          //Table14Zeile ergaenzen. CheckBox14/15 steuern die
          //Trauzeugen- und Quellenangaben.
          if aktuelleNummer > 0 then                       //00609165/0060916F
          begin
            DataModule2.tblEhen4.FindKey([DataModule2.tblPersonen7Nummer.AsInteger]); //006091A0
            if DataModule2.tblEhen4.FindKey([DataModule2.tblPersonen7Nummer.AsInteger]) then
            begin
              while (DataModule2.tblEhen4Epnum.AsInteger <> aktuelleNummer) and
                    (not DataModule2.tblEhen4.Eof) do      //006091C4/006091EC
                DataModule2.tblEhen4.Next;                 //006091D3
              if DataModule2.tblEhen4Epnum.AsInteger = aktuelleNummer then
              begin
                DataModule2.tblAusgabeZeilen.Edit;                 //00609225
                zeilenText := DataModule2.tblAusgabeZeilenZeile.AsString;
                //00609242-00609603: 'Ehes' in Verbind (4F8)?
                if Pos('Ehes', DataModule2.tblEhen4Verbind.AsString) > 0 then //00609254
                begin
                  if (Trim(DataModule2.tblEhen4Sajahr.AsString) <> '') or
                     (Trim(DataModule2.tblEhen4Saort.AsString) <> '') then //0060928A/006092BC
                  begin
                    nummerText := DataModule2.tblEhen4Satag.AsString + '.' +
                      DataModule2.tblEhen4Samonat.AsString + '.' +
                      DataModule2.tblEhen4Sajahr.AsString; //00609359
                    datumNormalisieren(nummerText, datumText);        //0060936A
                    zeilenText := zeilenText + #13 + #10 + 'ooS ' + datumText + ' ' +
                      DataModule2.tblEhen4Saort.AsString;  //006093A3 (@LStrCatN 6)
                    if Form19.chkHofname.Checked and
                       (Trim(DataModule2.tblEhen4Satrauz.AsString) <> '') then //006093DA/00609410
                      zeilenText := zeilenText + ' (TZ: ' +
                        DataModule2.tblEhen4Satrauz.AsString + ')'; //00609463
                    if Form19.chkQuellen.Checked then      //0060949A
                    begin
                      DataModule2.tblGedcomQuellenTitel.FindKey([Trim(DataModule2.tblEhen4Verbind.AsString)]); //00609514
                      if Trim(DataModule2.tblEhen4Verbind.AsString) <> letzteQuelle then
                        zeilenText := zeilenText + #13 + #10 + '[Qu: ' +
                          DataModule2.tblGedcomQuellenTitelTitel.AsString + ']'; //00609574 (@LStrCatN 6, 0A18)
                    end;
                  end;
                end
                //00609608-00609E5B: alle weiteren Verbindungen
                //('oo ', 'ooK ', 'oo', 'o-o ') nach demselben
                //Muster: #13#10 + Kennung + Datum + Ort, optional
                //'(TZ: ...)' und '[Qu: ...]'.
                else
                begin
                  if (Trim(DataModule2.tblEhen4Hjahr.AsString) <> '') or
                     (Trim(DataModule2.tblEhen4Hort.AsString) <> '') then
                  begin
                    nummerText := DataModule2.tblEhen4Htag.AsString + '.' +
                      DataModule2.tblEhen4Hmonat.AsString + '.' +
                      DataModule2.tblEhen4Hjahr.AsString;
                    datumNormalisieren(nummerText, datumText);
                    if DataModule2.tblEhen4Htag.AsString = 'HK' then
                      zeilenText := zeilenText + #13 + #10 + 'oo ' + datumText + ' ' +
                        DataModule2.tblEhen4Hort.AsString
                    else
                      zeilenText := zeilenText + #13 + #10 + 'ooK ' + datumText + ' ' +
                        DataModule2.tblEhen4Hort.AsString;
                    if Form19.chkHofname.Checked and
                       (Trim(DataModule2.tblEhen4Trauz.AsString) <> '') then
                      zeilenText := zeilenText + ' (TZ: ' +
                        DataModule2.tblEhen4Trauz.AsString + ')';
                    if Form19.chkQuellen.Checked then
                    begin
                      DataModule2.tblGedcomQuellenTitel.FindKey([Trim(DataModule2.tblEhen4Verbind.AsString)]);
                      zeilenText := zeilenText + #13 + #10 + '[Qu: ' +
                        DataModule2.tblGedcomQuellenTitelTitel.AsString + ']';
                    end;
                  end
                  else if Pos('ander', DataModule2.tblEhen4Verbind.AsString) > 0 then
                    zeilenText := zeilenText + #13 + #10 + 'oo';
                  if Pos('geschieden', DataModule2.tblEhen4Verbind.AsString) > 0 then
                  begin
                    nummerText := DataModule2.tblEhen4Schtag.AsString + '.' +
                      DataModule2.tblEhen4Schmonat.AsString + '.' +
                      DataModule2.tblEhen4Schjahr.AsString;
                    datumNormalisieren(nummerText, datumText);
                    zeilenText := zeilenText + #13 + #10 + 'o-o ' + datumText + ' ' +
                      DataModule2.tblEhen4Schort.AsString;
                    if Form19.chkQuellen.Checked then
                      zeilenText := zeilenText + #13 + #10 + '[Qu: ' +
                        DataModule2.tblGedcomQuellenTitelTitel.AsString + ']';
                  end;
                end;
                DataModule2.tblAusgabeZeilenZeile.AsString := zeilenText; //00609E4B (Edit-Feld)
                DataModule2.tblAusgabeZeilen.Post;
                //006095F1/00609E5B: sortierte Liste gSortierteKekZeilen
                //erhaelt die Kek-Zeile (zahl25 vom Koeffizienten).
                gSortierteKekZeilen.Add(nummerText + #15 +
                  zahl25(DataModule2.tblVorfahrenKek.AsFloat)); //006095EC
              end;
            end;
          end;
        end;
          //00609E75-0060B5AD: Namenszeile, optionale Merkmale
          //(Religion/Beruf/Hausname/IDNR/DS/Quelle) und die
          //Geburts-, Tauf-, Sterbe-, Bestattungs- und Wohnort-
          //zeilen des Vorfahren. [ebp-2C]<>0 bedeutet
          //Doppeleintrag -> nur 's.Nr.'-Zeile (0060B5AD).
          if doppelZeilenNr <> 0 then
          begin
            DataModule2.tblAusgabeZeilen.Append;                    //0060B5BA
            DataModule2.tblAusgabeZeilenNm.AsString := 's.Nr. ' + IntToStr(doppelZeilenNr); //0060B62E
            DataModule2.tblAusgabeZeilenZeile.AsString := 's.Nr. ' + IntToStr(doppelZeilenNr); //[ebp-2C]
            DataModule2.tblAusgabeZeilen.Post;                      //0060B6? (Epilog)
          end
          else
          begin
            DataModule2.tblAusgabeZeilen.Append;                    //00609E8C
            //00609EAA-0060A023: rechtsbuendige Kek-Zahl (12
            //Stellen) in Nm (1EC) und Namenszeile in Zeile;
            //CheckBox17 (37C) schaltet auf Grossbuchstaben.
            textPuffer := Trim(RightStr('            ' + Trim(zahl25(DataModule2.tblVorfahrenKek.AsFloat)), 12)); //0060EFE
            DataModule2.tblAusgabeZeilenNm.AsString := textPuffer;        //0060F18
            if Form19.chkGrossbuchstaben.Checked then
            begin
              ucase(DataModule2.tblPersonen7Name.AsString, textPuffer); //0060F62
              zeilenText := textPuffer + ' ' + DataModule2.tblPersonen7Vornamen.AsString; //0060F9B
            end
            else
              zeilenText := DataModule2.tblPersonen7Name.AsString + ' ' +
                DataModule2.tblPersonen7Vornamen.AsString;       //0060A009
            DataModule2.tblAusgabeZeilenZeile.AsString := zeilenText;    //0060A023
            DataModule2.tblAusgabeZeilenNm3.AsString := DataModule2.tblPersonen7Name.AsString; //0060A056
            //0060A0D7: sortierte Namensliste gSortierteNamen.
            gSortierteNamen.Add(DataModule2.tblPersonen7Name.AsString + ' ' +
              DataModule2.tblPersonen7Vornamen.AsString + #15 +
              zahl25(DataModule2.tblVorfahrenKek.AsFloat));      //0060A0EB
            //0060A0EE-0060A1A9: Religion (95C) und Beruf (960).
            if Form19.chkDatensatzNr.Checked and
               (Trim(DataModule2.tblPersonen7Religion.AsString) <> '') then
              zeilenText := zeilenText + ', ' + DataModule2.tblPersonen7Religion.AsString;
            if Form19.chkAndereSchreibweise.Checked and
               (Trim(DataModule2.tblPersonen7Beruf.AsString) <> '') then
              zeilenText := zeilenText + ', ' + DataModule2.tblPersonen7Beruf.AsString;
            //0060A264-0060A317: Hausname (9D8).
            if Form19.chkTrauzeugen.Checked and
               (Trim(DataModule2.tblPersonen7Hausname.AsString) <> '') then
              zeilenText := zeilenText + ', ' + DataModule2.tblPersonen7Hausname.AsString;
            //0060A31F-0060A3DF: [ID: ...] aus IDNR (9D0).
            if Form19.chkBeruf.Checked and
               (Trim(DataModule2.tblPersonen7IDNR.AsString) <> '') then
              zeilenText := zeilenText + ' [ID: ' + DataModule2.tblPersonen7IDNR.AsString + ']';
            //0060A3DF-0060A46A: [DS: Nummer].
            if Form19.chkBuergerorte.Checked then
              zeilenText := zeilenText + ' [DS: ' +
                IntToStr(DataModule2.tblPersonen7Nummer.AsInteger) + ']';
            //0060A46A-0060A4E8: erste Zeile fuer gUntertitel.
            if vaterAnzahl = 1 then
              gUntertitel := zeilenText + ' (' +
                DataModule2.tblPersonen7Gebjahr.AsString + '-' +
                DataModule2.tblPersonen7Stjahr.AsString + ')';
            //0060A4EF-0060A5EF: 'Quelle: ' aus Titel (0A18).
            if Form19.chkLebensorte.Checked and
               (Trim(DataModule2.tblPersonen7Quelleg.AsString) <> letzteQuelle) then
            begin
              DataModule2.tblGedcomQuellenTitel.FindKey([DataModule2.tblPersonen7Quelleg.AsString]);
              zeilenText := zeilenText + #13 + #10 + 'Quelle: ' +
                DataModule2.tblGedcomQuellenTitelTitel.AsString;
              letzteQuelle := DataModule2.tblPersonen7Quelleg.AsString;
            end;
            DataModule2.tblAusgabeZeilenZeile.AsString := zeilenText;
            //0060A5EF-0060A7FE: Geburtszeile '* TT.MM.JJJJ Ort',
            //gefolgt von Taufzeile '~ TT.MM.JJJJ Ort' wenn
            //Taufjahr oder Taufort vorhanden.
            if (Trim(DataModule2.tblPersonen7Gebjahr.AsString) <> '') or
               (Trim(DataModule2.tblPersonen7Gebort.AsString) <> '') then
            begin
              nummerText := DataModule2.tblPersonen7Gebtag.AsString + '.' +
                DataModule2.tblPersonen7Gebmonat.AsString + '.' +
                DataModule2.tblPersonen7Gebjahr.AsString;
              datumNormalisieren(nummerText, datumText);
              zeilenText := zeilenText + #13 + #10 + '* ' + datumText + ' ' +
                DataModule2.tblPersonen7Gebort.AsString;
            end;
            if (Trim(DataModule2.tblPersonen7Taufjahr.AsString) <> '') or
               (Trim(DataModule2.tblPersonen7Taufort.AsString) <> '') then
            begin
              nummerText := DataModule2.tblPersonen7Tauftag.AsString + '.' +
                DataModule2.tblPersonen7Taufmonat.AsString + '.' +
                DataModule2.tblPersonen7Taufjahr.AsString;
              datumNormalisieren(nummerText, datumText);
              zeilenText := zeilenText + #13 + #10 + '~ ' + datumText + ' ' +
                DataModule2.tblPersonen7Taufort.AsString;
            end;
            //0060A934-0060B1D5: Sterbezeile '+ TT.MM.JJJJ Ort',
            //Bestattungszeile '# TT.MM.JJJJ Ort' und
            //'lebt(e) in ' aus Lebensort (988); Quellen in
            //'[Qu.: ...]' (0060B12A).
            if (Trim(DataModule2.tblPersonen7Stjahr.AsString) <> '') or
               (Trim(DataModule2.tblPersonen7Stort.AsString) <> '') then
            begin
              nummerText := DataModule2.tblPersonen7Sttag.AsString + '.' +
                DataModule2.tblPersonen7Stmonat.AsString + '.' +
                DataModule2.tblPersonen7Stjahr.AsString;
              datumNormalisieren(nummerText, datumText);
              zeilenText := zeilenText + #13 + #10 + '+ ' + datumText + ' ' +
                DataModule2.tblPersonen7Stort.AsString;
              if Form19.chkLebensorte.Checked then
                zeilenText := zeilenText + ' [Qu.: ' +
                  DataModule2.tblPersonen7Quellet.AsString + ']';
            end;
            if (Trim(DataModule2.tblPersonen7Begjahr.AsString) <> '') or
               (Trim(DataModule2.tblPersonen7Begort.AsString) <> '') then
            begin
              nummerText := DataModule2.tblPersonen7Begtag.AsString + '.' +
                DataModule2.tblPersonen7Begmonat.AsString + '.' +
                DataModule2.tblPersonen7Begjahr.AsString;
              datumNormalisieren(nummerText, datumText);
              zeilenText := zeilenText + #13 + #10 + '# ' + datumText + ' ' +
                DataModule2.tblPersonen7Begort.AsString;
              if Form19.chkLebensorte.Checked then
                zeilenText := zeilenText + ' [Qu.: ' +
                  DataModule2.tblPersonen7Quelleb.AsString + ']';
            end;
            if Trim(DataModule2.tblPersonen7Lebensort.AsString) <> '' then
              zeilenText := zeilenText + #13 + #10 + 'lebt(e) in ' +
                DataModule2.tblPersonen7Lebensort.AsString +
                ' [Qu.: ' + DataModule2.tblPersonen7Quelleg.AsString + ']';
            //0060B534-0060B5A2: Quellenzeile aus Quelleg (9B0).
            if Trim(DataModule2.tblPersonen7Quelleg.AsString) <> '' then
              zeilenText := zeilenText + #13 + #10 + 'Quelle: ' +
                DataModule2.tblPersonen7Quelleg.AsString;
            DataModule2.tblAusgabeZeilenZeile.AsString := zeilenText;
            DataModule2.tblAusgabeZeilen.Post;                      //0060B5A2
          end;
        //0060B64E-0060B68D: Zeilenzaehler erhoehen und naechster Satz.
        Inc(vaterAnzahl);                                   //[ebp-1C] (Zeilenzaehler)
        DataModule2.tblVorfahren.Next;                        //0060B65E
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
    begin
      DataModule2.tblAusgabeZeilen.Append;                        //0060B711
      DataModule2.tblAusgabeZeilenNm.AsString := ' ';             //0060B72A
      DataModule2.tblAusgabeZeilenZeile.AsString := ' ';          //0060B744
      DataModule2.tblAusgabeZeilen.Post;                          //0060B759
      DataModule2.tblAusgabeZeilen.Append;                        //0060B76C
      DataModule2.tblAusgabeZeilenNm.AsString := ' ';             //0060B785
      DataModule2.tblAusgabeZeilenZeile.AsString := 'Alphabetische Liste:'; //0060B79F
      DataModule2.tblAusgabeZeilen.Post;                          //0060B7B4
      DataModule2.tblAusgabeZeilen.Append;                        //0060B7C7
      DataModule2.tblAusgabeZeilenNm.AsString := ' ';             //0060B7E0
      DataModule2.tblAusgabeZeilenZeile.AsString := ' ';          //0060B7FA
      DataModule2.tblAusgabeZeilen.Post;                          //0060B80F
      DataModule2.tblAlphabetListe.IndexName := 'namvg';          //0060B827
      DataModule2.tblAlphabetListe.First;                         //0060B839
      while not DataModule2.tblAlphabetListe.Eof do               //0060B91D
      begin
        DataModule2.tblAusgabeZeilen.Append;                      //0060B850
        DataModule2.tblAusgabeZeilenNm.AsString := Trim(DataModule2.tblAlphabetListeKn.AsString); //0060B893
        DataModule2.tblAusgabeZeilenZeile.AsString := DataModule2.tblAlphabetListeNamvorn.AsString; //0060B8C6
        DataModule2.tblAusgabeZeilen.Post;                        //0060B8DB
        DataModule2.tblAlphabetListe.Next;                        //0060B8EE
      end;
    end;
    //0060B923-0060BB19: alphabetische Gruppierung ueber den
    //'Valf'-Index: fuer jeden neuen Nachnamen eine Kopfzeile.
    DataModule2.tblAusgabeZeilen.IndexName := '';                 //0060B932
    if listenArt = 1 then                                //0060B93B
    begin
      DataModule2.tblAusgabeZeilen.IndexName := 'Valf';           //0060B953
      DataModule2.tblAusgabeZeilen.First;                         //0060B965
      letzteQuelle := '000000';                         //0060B972 ([ebp-54])
      while not DataModule2.tblAusgabeZeilen.Eof do               //0060BAFC
      begin
        if DataModule2.tblAusgabeZeilenNm3.AsString <> letzteQuelle then //0060B9A2
        begin
          letzteQuelle := DataModule2.tblAusgabeZeilenNm3.AsString;
          DataModule2.tblAusgabeZeilen.Append;                    //0060B9CA
          DataModule2.tblAusgabeZeilenNm3.AsString := letzteQuelle; //0060B9DF
          DataModule2.tblAusgabeZeilen.Post;                      //0060B9F6
          DataModule2.tblAusgabeZeilen.Append;                    //0060BA09
          ucase(letzteQuelle, textPuffer);                    //0060BA1A
          DataModule2.tblAusgabeZeilenZeile.AsString := textPuffer;     //0060BA34
          DataModule2.tblAusgabeZeilenNm3.AsString := letzteQuelle; //0060BA4C
          DataModule2.tblAusgabeZeilen.Post;                      //0060BA61
          DataModule2.tblAusgabeZeilen.Append;                    //0060BA68
          DataModule2.tblAusgabeZeilenZeile.AsString := ' ';      //0060BA8D
          DataModule2.tblAusgabeZeilenNm3.AsString := letzteQuelle; //0060BAA5
          DataModule2.tblAusgabeZeilen.Post;                      //0060BABA
        end;
        DataModule2.tblAusgabeZeilen.Next;                        //0060BAC0
      end;
      DataModule2.tblAusgabeZeilen.IndexName := 'Valf';           //0060BB14
    end;
    //0060BB19-0060BEFE: interne Vorfahrenlisten-Vorschau vorbereiten.
    DataModule2.tblAusgabeZeilen.First;                           //0060BB08
    DataModule2.tblAusgabeZeilen.Open;                            //0060BE39
    DruckvorschauForm.BereiteVorfahrenlistenVorschauVor;            //0060BE4D-0060BE89
    Screen.Cursor := crDefault;                          //0060BECB
    zeilenVorschau := TStringList.Create;
    try
      DataModule2.tblAusgabeZeilen.First;
      while not DataModule2.tblAusgabeZeilen.Eof do
      begin
        zeilenText := DataModule2.tblAusgabeZeilenZeile.AsString;
        textPuffer := Trim(DataModule2.tblAusgabeZeilenNm.AsString);
        if (textPuffer <> '') and (textPuffer <> Trim(zeilenText)) then
          zeilenText := textPuffer + ' ' + zeilenText;
        zeilenVorschau.Add(zeilenText);
        DataModule2.tblAusgabeZeilen.Next;
      end;
      i := 0;
      while (i < zeilenVorschau.Count) and
        (Trim(zeilenVorschau[i]) = '') do
        Inc(i);
      if i = zeilenVorschau.Count then
      begin
        Screen.Cursor := crDefault;
        ShowMessage('Die Vorfahrenliste enthaelt keine ausgebbaren Daten.');
        Exit;
      end;
      DruckvorschauForm.BereiteVorfahrenlistenVorschauVor;
      DruckvorschauForm.BereiteListenVorschauVor(gListenTitel, zeilenVorschau,
        gUntertitel, 1, False, 'Vorfahren', DetailsFrame.cmbWert1.Text);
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
  end;
end;

procedure TForm1.DBLookupComboBox6KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the place of the death. }
  if Key = ' ' then
  begin
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenStort.AsString := '';
    DataModule2.tblPersonen.Post;
  end;
end;


procedure TForm1.DBLookupComboBox7KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the place of the burial. }
  if Key = ' ' then
  begin
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenBegort.AsString := '';
    DataModule2.tblPersonen.Post;
  end;
end;


procedure TForm1.DBLookupComboBox4KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the place of the birth. }
  if Key = ' ' then
  begin
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenGebort.AsString := '';
    DataModule2.tblPersonen.Post;
  end;
end;


procedure TForm1.DBLookupComboBox5KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the place of the baptism. }
  if Key = ' ' then
  begin
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenTaufort.AsString := '';
    DataModule2.tblPersonen.Post;
  end;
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

procedure TForm1.NichtverknpfteBeziehungen1Click(Sender: TObject);
var
  personennummer, anzahl: Integer;
  paare, personen: string;
  verknuepft: Boolean;
begin
  { All persons that have a father and a mother but for whom no marriage
    is entered are searched.  The persons that are involved in such a
    relationship are written into the grid.

    The list of the pairs of parents is never filled in the original, so
    that a pair can appear twice in the grid (once for every child). }
  aus1.Click;
  personennummer := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblAusgabeZeilen.Close;
  DataModule2.tblAusgabeZeilen.EmptyTable;
  DataModule2.tblAusgabeZeilen.Open;
  DataModule2.tblEhen4.Open;
  DataModule2.tblEhen4.IndexName := 'num';
  DataModule2.tblEhen4.First;
  tabdisab;
  DataModule2.tblPersonen.IndexName := '';
  DataModule2.tblPersonen.First;
  paare := '';
  anzahl := 0;
  personen := '';
  BearbeitenFrame.VerwerfeListenSprungdaten;
  BearbeitenFrame.grdListe.RowCount := 1;
  BearbeitenFrame.grdListe.Cells[1, 0] := 'nicht verkn' + #252 + 'pfte Beziehungen';

  while not DataModule2.tblPersonen.Eof do
  begin
    if (DataModule2.tblPersonenVater.AsInteger > 0) and
       (DataModule2.tblPersonenMutter.AsInteger > 0) then
    begin
      { The marriages of the father are looked through; the relationship
        is linked when the mother is entered as the partner. }
      verknuepft := False;
      if DataModule2.tblEhen4.FindKey([DataModule2.tblPersonenVater.AsInteger]) then
        while (not DataModule2.tblEhen4.Eof) and
              (DataModule2.tblEhen4Nummer.AsInteger = DataModule2.tblPersonenVater.AsInteger) do
        begin
          if DataModule2.tblEhen4Epnum.AsInteger = DataModule2.tblPersonenMutter.AsInteger then
          begin
            verknuepft := True;
            break;
          end;
          DataModule2.tblEhen4.Next;
        end;

      if not verknuepft then
      begin
        if Pos(IntToStr(DataModule2.tblPersonenVater.AsInteger) + ' und ' +
               IntToStr(DataModule2.tblPersonenMutter.AsInteger), paare) = 0 then
        begin
          { the child }
          personennummer := DataModule2.tblPersonenNummer.AsInteger;
          DataModule2.tblPersonen.FindKey([DataModule2.tblPersonenVater.AsInteger]);
          if Pos(IntToStr(DataModule2.tblPersonenNummer.AsInteger), personen) = 0 then
          begin
            personen := personen + IntToStr(DataModule2.tblPersonenNummer.AsInteger) + '*';
            gitterZeile(DataModule2.tblPersonenName.AsString + ' ' + DataModule2.tblPersonenVornamen.AsString,
              IntToStr(DataModule2.tblPersonenNummer.AsInteger), anzahl);
            BearbeitenFrame.SetzeListenSprungnummer(anzahl, DataModule2.tblPersonenNummer.AsInteger);
          end;

          { the mother }
          DataModule2.tblPersonen.FindKey([personennummer]);
          DataModule2.tblPersonen.FindKey([DataModule2.tblPersonenMutter.AsInteger]);
          if Pos(IntToStr(DataModule2.tblPersonenNummer.AsInteger), personen) = 0 then
          begin
            personen := personen + IntToStr(DataModule2.tblPersonenNummer.AsInteger) + '*';
            gitterZeile(DataModule2.tblPersonenName.AsString + ' ' + DataModule2.tblPersonenVornamen.AsString,
              IntToStr(DataModule2.tblPersonenNummer.AsInteger), anzahl);
            BearbeitenFrame.SetzeListenSprungnummer(anzahl, DataModule2.tblPersonenNummer.AsInteger);
          end;
        end;
      end;
    end;
    DataModule2.tblPersonen.Next;
  end;

  DataModule2.tblPersonen.FindKey([personennummer]);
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
  begin
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenQuelleb.AsString := '';
    DataModule2.tblPersonen.Post;
  end;
end;


procedure TForm1.DBLookupComboBox19KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the marriage. }
  if Key = ' ' then
  begin
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenHqu.AsString := '';
    DataModule2.tblEhen.Post;
  end;
end;


procedure TForm1.DBLookupComboBox13KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the baptism. }
  if Key = ' ' then
  begin
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenQuellet.AsString := '';
    DataModule2.tblPersonen.Post;
  end;
end;


procedure TForm1.DBLookupComboBox14KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the death. }
  if Key = ' ' then
  begin
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenQuelles.AsString := '';
    DataModule2.tblPersonen.Post;
  end;
end;


procedure TForm1.DBLookupComboBox22KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source. }
  if Key = ' ' then
  begin
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenQuelle.AsString := '';
    DataModule2.tblPersonen.Post;
  end;
end;


procedure TForm1.bernehmen1Click(Sender: TObject);
var
  ZielOrdner, QuellOrdner, QuellDatei, ZielDatei, Basis, Endung: string;
  Dateien: TStringList;
  img: TImage;
  jpg: TJPEGImage;
  i: Integer;
begin
  //0060785C: Bilder eines Verzeichnisses (ueber OpenDialog) uebernehmen
  //und nach Bilder\ kopieren; BMP-Dateien zusaetzlich nach JPEG
  //konvertieren.
  ZielOrdner := TBildService.BildOrdner(gDatenPfad);
  dlgWert12.FilterIndex := 6;
  if not dlgWert12.Execute then
    Exit;
  QuellOrdner := ExtractFilePath(dlgWert12.FileName);
  Dateien := TStringList.Create;
  try
    TBildService.ListeDateien(QuellOrdner, '*.*', Dateien);
    for i := 0 to Dateien.Count - 1 do
    begin
      QuellDatei := QuellOrdner + Dateien[i];
      Basis := ChangeFileExt(Dateien[i], '');
      Endung := ExtractFileExt(Dateien[i]);
      if SameText(Endung, '.bmp') then
      begin
        img := TImage.Create(nil);
        try
          img.Picture.LoadFromFile(QuellDatei);
          jpg := TJPEGImage.Create;
          try
            jpg.CompressionQuality := 50;
            jpg.Assign(img.Picture.Graphic);
            jpg.SaveToFile(ZielOrdner + Basis + 'ba.jpg');
          finally
            jpg.Free;
          end;
        finally
          img.Free;
        end;
      end
      else if SameText(Endung, '.jpg') then
      begin
        ZielDatei := ZielOrdner + Basis + '.jpg';
        if not SameText(QuellDatei, ZielDatei) then
          if not CopyFile(PChar(QuellDatei), PChar(ZielDatei), False) then
            RaiseLastOSError;
      end;
    end;
  finally
    Dateien.Free;
  end;
  anzeigen;
end;

procedure TForm1.DBLookupComboBox20KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the marriage. }
  if Key = ' ' then
  begin
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenSaqu.AsString := '';
    DataModule2.tblEhen.Post;
  end;
end;


procedure TForm1.DBLookupComboBox21KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the separation. }
  if Key = ' ' then
  begin
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenSchqu.AsString := '';
    DataModule2.tblEhen.Post;
  end;
end;


procedure TForm1.DBLookupComboBox12KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the marriage. }
  if Key = ' ' then
  begin
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenQuelleg.AsString := '';
    DataModule2.tblPersonen.Post;
  end;
end;


procedure TForm1.ComboBox3KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the place of the separation. }
  if Key = ' ' then
  begin
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenSchort.AsString := '';
    DataModule2.tblEhen.Post;
  end;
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

  begin

    DataModule2.tblEhen.Edit;

    DataModule2.tblEhenHort.AsString := '';

    DataModule2.tblEhen.Post;

  end;

end;

procedure TForm1.ComboBox2KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the place of the marriage. }
  if Key = ' ' then
  begin
    DataModule2.tblEhen.Edit;
    DataModule2.tblEhenSaort.AsString := '';
    DataModule2.tblEhen.Post;
  end;
end;

procedure TForm1.DBLookupComboBox16KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the name. }
  if Key = ' ' then
  begin
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenName.AsString := '';
    DataModule2.tblPersonen.Post;
  end;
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


procedure TForm1.DBEdit8Exit(Sender: TObject);
var
  s: string;
begin
  { The day of the birth was left: the age is calculated again. }
  wt33;
  DataModule2.tblPersonen.Edit;
  s := '';
  altersberechnung(
    DataModule2.tblPersonenGebtag.AsString,
    DataModule2.tblPersonenGebmonat.AsString,
    DataModule2.tblPersonenGebjahr.AsString,
    s,
    DataModule2.tblPersonenStjahr.AsString,
    DataModule2.tblPersonenStmonat.AsString,
    DataModule2.tblPersonenSttag.AsString,
    DataModule2.tblPersonenTaufjahr.AsString,
    DataModule2.tblPersonenTaufmonat.AsString,
    DataModule2.tblPersonenTauftag.AsString);
  DataModule2.tblPersonenAlter.AsString := s;
  DataModule2.tblPersonen.Post;
end;


procedure TForm1.DBEdit13Exit(Sender: TObject);
begin
  { the weekday of the baptism is shown again. }
  wt34;
end;


procedure TForm1.DBEdit22Exit(Sender: TObject);
begin
  { The year of the burial was left: the weekday is shown again and
    the date is checked. }
  wt36;
  datcheck(BearbeitenFrame.dbeBegtag.Text, BearbeitenFrame.dbeBegmonat.Text, BearbeitenFrame.dbeBegjahr.Text);
end;


procedure TForm1.DBEdit9Exit(Sender: TObject);
var
  s: string;
begin
  { The month of the birth was left: the age is calculated again. }
  if Trim(BearbeitenFrame.dbeGebmonat.Text) <> '' then
  begin
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenIndm.AsString := BearbeitenFrame.dbeIDNR.Text;
  end;
  wt33;
  DataModule2.tblPersonen.Edit;
  s := '';
  altersberechnung(
    DataModule2.tblPersonenGebtag.AsString,
    DataModule2.tblPersonenGebmonat.AsString,
    DataModule2.tblPersonenGebjahr.AsString,
    s,
    DataModule2.tblPersonenStjahr.AsString,
    DataModule2.tblPersonenStmonat.AsString,
    DataModule2.tblPersonenSttag.AsString,
    DataModule2.tblPersonenTaufjahr.AsString,
    DataModule2.tblPersonenTaufmonat.AsString,
    DataModule2.tblPersonenTauftag.AsString);
  DataModule2.tblPersonenAlter.AsString := s;
  DataModule2.tblPersonen.Post;
end;


procedure TForm1.DBEdit16Exit(Sender: TObject);
var
  s: string;
begin
  { The day of the death was left: the age is calculated again. }
  wt35;
  DataModule2.tblPersonen.Edit;
  s := '';
  altersberechnung(
    DataModule2.tblPersonenGebtag.AsString,
    DataModule2.tblPersonenGebmonat.AsString,
    DataModule2.tblPersonenGebjahr.AsString,
    s,
    DataModule2.tblPersonenStjahr.AsString,
    DataModule2.tblPersonenStmonat.AsString,
    DataModule2.tblPersonenSttag.AsString,
    DataModule2.tblPersonenTaufjahr.AsString,
    DataModule2.tblPersonenTaufmonat.AsString,
    DataModule2.tblPersonenTauftag.AsString);
  DataModule2.tblPersonenAlter.AsString := s;
  DataModule2.tblPersonen.Post;
end;


procedure TForm1.DBEdit21Exit(Sender: TObject);
begin
  { the weekday of the burial is shown again. }
  wt36;
end;


procedure TForm1.DBEdit12Exit(Sender: TObject);
begin
  { the weekday of the baptism is shown again. }
  wt34;
end;


procedure TForm1.DBEdit17Exit(Sender: TObject);
var
  s: string;
begin
  { The month of the death was left: the age is calculated again. }
  wt35;
  DataModule2.tblPersonen.Edit;
  s := '';
  altersberechnung(
    DataModule2.tblPersonenGebtag.AsString,
    DataModule2.tblPersonenGebmonat.AsString,
    DataModule2.tblPersonenGebjahr.AsString,
    s,
    DataModule2.tblPersonenStjahr.AsString,
    DataModule2.tblPersonenStmonat.AsString,
    DataModule2.tblPersonenSttag.AsString,
    DataModule2.tblPersonenTaufjahr.AsString,
    DataModule2.tblPersonenTaufmonat.AsString,
    DataModule2.tblPersonenTauftag.AsString);
  DataModule2.tblPersonenAlter.AsString := s;
  DataModule2.tblPersonen.Post;
end;


procedure TForm1.DBEdit18Exit(Sender: TObject);
var
  s: string;
begin
  { The year of the death was left: the age is calculated again and the date is checked. }
  wt35;
  DataModule2.tblPersonen.Edit;
  s := '';
  altersberechnung(
    DataModule2.tblPersonenGebtag.AsString,
    DataModule2.tblPersonenGebmonat.AsString,
    DataModule2.tblPersonenGebjahr.AsString,
    s,
    DataModule2.tblPersonenStjahr.AsString,
    DataModule2.tblPersonenStmonat.AsString,
    DataModule2.tblPersonenSttag.AsString,
    DataModule2.tblPersonenTaufjahr.AsString,
    DataModule2.tblPersonenTaufmonat.AsString,
    DataModule2.tblPersonenTauftag.AsString);
  DataModule2.tblPersonenAlter.AsString := s;
  DataModule2.tblPersonen.Post;
  datcheck(BearbeitenFrame.dbeSttag.Text, BearbeitenFrame.dbeStmonat.Text, BearbeitenFrame.dbeStjahr.Text);
end;


procedure TForm1.wt35;
var
  s: string;
begin
  { The name of the weekday of the death is shown in Label24. }
  s := '';
  BearbeitenFrame.lblWert24.Visible := False;
  if DataModule2.tblPersonenStjahr.AsString <> '' then
  begin
    s := AHNHelpers.WochentagName(DataModule2.tblPersonenSttag.AsString + '.' +
              DataModule2.tblPersonenStmonat.AsString + '.' +
              DataModule2.tblPersonenStjahr.AsString);
    if s <> '' then
    begin
      BearbeitenFrame.lblWert24.Caption := s;
      BearbeitenFrame.lblWert24.Visible := True;
    end;
  end;
end;

procedure TForm1.wt36;
var
  s: string;
begin
  { The name of the weekday of the burial is shown in Label25. }
  s := '';
  BearbeitenFrame.lblWert25.Visible := False;
  if DataModule2.tblPersonenBegjahr.AsString <> '' then
  begin
    s := AHNHelpers.WochentagName(DataModule2.tblPersonenBegtag.AsString + '.' +
              DataModule2.tblPersonenBegmonat.AsString + '.' +
              DataModule2.tblPersonenBegjahr.AsString);
    if s <> '' then
    begin
      BearbeitenFrame.lblWert25.Caption := s;
      BearbeitenFrame.lblWert25.Visible := True;
    end;
  end;
end;

procedure TForm1.wt33;
var
  s: string;
begin
  { The name of the weekday of the birth is shown in Label22. }
  s := '';
  BearbeitenFrame.lblWert22.Visible := False;
  if DataModule2.tblPersonenGebjahr.AsString <> '' then
  begin
    s := AHNHelpers.WochentagName(DataModule2.tblPersonenGebtag.AsString + '.' +
              DataModule2.tblPersonenGebmonat.AsString + '.' +
              DataModule2.tblPersonenGebjahr.AsString);
    if s <> '' then
    begin
      BearbeitenFrame.lblWert22.Caption := s;
      BearbeitenFrame.lblWert22.Visible := True;
    end;
  end;
end;

procedure TForm1.wt34;
var
  s: string;
begin
  { The name of the weekday of the baptism is shown in Label23. }
  s := '';
  BearbeitenFrame.lblWert23.Visible := False;
  if DataModule2.tblPersonenTaufjahr.AsString <> '' then
  begin
    s := AHNHelpers.WochentagName(DataModule2.tblPersonenTauftag.AsString + '.' +
              DataModule2.tblPersonenTaufmonat.AsString + '.' +
              DataModule2.tblPersonenTaufjahr.AsString);
    if s <> '' then
    begin
      BearbeitenFrame.lblWert23.Caption := s;
      BearbeitenFrame.lblWert23.Visible := True;
    end;
  end;
end;

procedure TForm1.wt37;
var
  s: string;
begin
  { The name of the weekday of the church wedding is shown in Label69. }
  s := '';
  EheFrame.lblWert69.Visible := False;
  if DataModule2.tblEhenHjahr.AsString <> '' then
  begin
    s := AHNHelpers.WochentagName(DataModule2.tblEhenHtag.AsString + '.' +
              DataModule2.tblEhenHmonat.AsString + '.' +
              DataModule2.tblEhenHjahr.AsString);
    if s <> '' then
    begin
      EheFrame.lblWert69.Caption := s;
      EheFrame.lblWert69.Visible := True;
    end;
  end;
end;

procedure TForm1.wt38;
var
  s: string;
begin
  { The name of the weekday of the wedding at the registry office is shown
    in Label70. }
  s := '';
  EheFrame.lblWert70.Visible := False;
  if DataModule2.tblEhenSajahr.AsString <> '' then
  begin
    s := AHNHelpers.WochentagName(DataModule2.tblEhenSatag.AsString + '.' +
              DataModule2.tblEhenSamonat.AsString + '.' +
              DataModule2.tblEhenSajahr.AsString);
    if s <> '' then
    begin
      EheFrame.lblWert70.Caption := s;
      EheFrame.lblWert70.Visible := True;
    end;
  end;
end;

procedure TForm1.wt39;
var
  s: string;
begin
  { The name of the weekday of the separation is shown in Label71. }
  s := '';
  EheFrame.lblWert71.Visible := False;
  if DataModule2.tblEhenSchjahr.AsString <> '' then
  begin
    s := AHNHelpers.WochentagName(DataModule2.tblEhenSchtag.AsString + '.' +
              DataModule2.tblEhenSchmonat.AsString + '.' +
              DataModule2.tblEhenSchjahr.AsString);
    if s <> '' then
    begin
      EheFrame.lblWert71.Caption := s;
      EheFrame.lblWert71.Visible := True;
    end;
  end;
end;

procedure TForm1.DBEdit14Exit(Sender: TObject);
var
  s: string;
begin
  { The year of the baptism was left: the age is calculated again and the
    date is checked. }
  wt34;
  DataModule2.tblPersonen.Edit;
  s := '';
  altersberechnung(
    DataModule2.tblPersonenGebtag.AsString,
    DataModule2.tblPersonenGebmonat.AsString,
    DataModule2.tblPersonenGebjahr.AsString,
    s,
    DataModule2.tblPersonenStjahr.AsString,
    DataModule2.tblPersonenStmonat.AsString,
    DataModule2.tblPersonenSttag.AsString,
    DataModule2.tblPersonenTaufjahr.AsString,
    DataModule2.tblPersonenTaufmonat.AsString,
    DataModule2.tblPersonenTauftag.AsString);
  DataModule2.tblPersonenAlter.AsString := s;
  DataModule2.tblPersonen.Post;
  datcheck(BearbeitenFrame.dbeTauftag.Text, BearbeitenFrame.dbeTaufmonat.Text, BearbeitenFrame.dbeTaufjahr.Text);
end;


procedure TForm1.Verbindungeinfgen1Click(Sender: TObject);
var
  geschlecht: string[1];
begin
  { A new connection (a marriage) is created for the person. }
  if DetailsFrame.PersonenEntwurfAktiv then
    DetailsFrame.VerwerfePersonenEntwurf;
  DataModule2.tblNachnamen.Open;
  gIntWert111 := 0;
  gIntWert110 := 1;
  gIntWert18 := DataModule2.tblPersonenNummer.AsInteger;

  if Trim(DataModule2.tblPersonenGeschlecht.AsString) = '' then
  begin
    ShowMessage('Bitte erst Geschlecht eingeben.');
    BearbeitenFrame.dbeGeschlecht.SetFocus;
    gIntWert110 := 0;
    Exit;
  end;

  geschlecht := UpperCase(DataModule2.tblPersonenGeschlecht.AsString);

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
    SetzeSuchTitel(staVerbindung, DataModule2.tblPersonenName.AsString,
      DataModule2.tblPersonenVornamen.AsString, '', '', False);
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
  geschlecht: string[1];
begin
  if FFamilienVerknuepfung <> fvKeine then
  begin
    try
      VerknuepfeFamilienperson(DataModule2.tblPersonen6Nummer.AsInteger);
      FFamilienVerknuepfung := fvKeine;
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
    gIntWert14 := DataModule2.tblPersonen6Nummer.AsInteger;
    Form13.Verwandtschaft1Click(Sender);
  end;

  { The connection is written - in both directions. }
  if gIntWert110 = 1 then
  begin
    personNummer := DataModule2.tblPersonenNummer.AsInteger;
    partnerNummer := DataModule2.tblPersonen6Nummer.AsInteger;

    DataModule2.tblEhen2.Open;
    DataModule2.tblEhen2.IndexName := '';
    DataModule2.tblEhen.First;
    while DataModule2.tblEhenNummer.AsInteger = personNummer do
    begin
      if DataModule2.tblEhenEpnum.AsInteger = partnerNummer then
      begin
        ShowMessage('Verkn' + #252 + 'pfung schon vorhanden.');
        Form4.Close;
        pagWert1.ActivePage := tabBearbeiten;
        anzeigen;
        Exit;
      end;
      DataModule2.tblEhen.Next;
    end;

    DataModule2.tblEhen2.Append;
    DataModule2.tblEhen2Nummer.AsInteger := personNummer;
    DataModule2.tblEhen2Epnum.AsInteger := partnerNummer;
    DataModule2.tblEhen2Verbind.AsString := 'Eheschliessung';
    DataModule2.tblEhen2Hqu.AsString := '';
    DataModule2.tblEhen2Saqu.AsString := '';
    DataModule2.tblEhen2Schqu.AsString := '';
    DataModule2.tblEhen2.Post;

    DataModule2.tblEhen2.Append;
    DataModule2.tblEhen2Nummer.AsInteger := partnerNummer;
    DataModule2.tblEhen2Epnum.AsInteger := personNummer;
    DataModule2.tblEhen2Verbind.AsString := 'Eheschliessung';
    DataModule2.tblEhen2Hqu.AsString := '';
    DataModule2.tblEhen2Saqu.AsString := '';
    DataModule2.tblEhen2Schqu.AsString := '';
    DataModule2.tblEhen2.Post;
  end;

  { The marked person is a child of the person. }
  if gIntWert110 = 2 then
  begin
    personNummer := DataModule2.tblPersonenNummer.AsInteger;
    partnerNummer := 0;
    BearbeitenFrame.VerbindungsSprungdaten.Nummer(
      BearbeitenFrame.grdVerbindungen.Row, partnerNummer);

    markiert := DataModule2.tblPersonen6Nummer.AsInteger;
    DataModule2.tblPersonen6.IndexName := '';
    DataModule2.tblPersonen6.FindKey([gIntWert18]);
    geschlecht := Copy(DataModule2.tblPersonen6Geschlecht.AsString, 1, 1);
    DataModule2.tblPersonen6.FindKey([markiert]);
    DataModule2.tblPersonen6.Edit;
    if UpperCase(geschlecht) = 'M' then
    begin
      DataModule2.tblPersonen6Vater.AsInteger := personNummer;
      DataModule2.tblPersonen6Mutter.AsInteger := partnerNummer;
    end;
    if UpperCase(geschlecht) = 'W' then
    begin
      DataModule2.tblPersonen6Vater.AsInteger := partnerNummer;
      DataModule2.tblPersonen6Mutter.AsInteger := personNummer;
    end;
    DataModule2.tblPersonen6.Post;
  end;

  { The person becomes the father or the mother of the marked person. }
  if gIntWert111 = 1 then
  begin
    DataModule2.tblPersonen.Edit;
    if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'M' then
      DataModule2.tblPersonenVater.AsInteger := DataModule2.tblPersonen6Nummer.AsInteger;
    if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'W' then
      DataModule2.tblPersonenMutter.AsInteger := DataModule2.tblPersonen6Nummer.AsInteger;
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
  Personen: TTable;
begin
  { The child that is marked in the list is not a child of the person
    any more: its father and its mother are set to zero. }
  if not BearbeitenFrame.KinderSprungdaten.Nummer(
    BearbeitenFrame.grdKinder.Row, kindNummer) then Exit;
  if kbAdoptiert in BearbeitenFrame.KindBeziehungen.Beziehungen(
    BearbeitenFrame.grdKinder.Row) then Exit;
  if MessageDlg('als Kind entfernen ?' + #10 + #13 +
                BearbeitenFrame.grdKinder.Cells[2, BearbeitenFrame.grdKinder.Row],
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    Personen := TTable.Create(nil);
    try
      Personen.DatabaseName := DataModule2.tblPersonen.DatabaseName;
      Personen.TableName := DataModule2.tblPersonen.TableName;
      Personen.Open;
      if Personen.FindKey([kindNummer]) then
      begin
        Personen.Edit;
        Personen.FieldByName('Vater').AsInteger := 0;
        Personen.FieldByName('Mutter').AsInteger := 0;
        Personen.Post;
      end;
    finally
      Personen.Free;
    end;
    if DataModule2.tblPersonen4.Active then DataModule2.tblPersonen4.Refresh;
  end;
  anzeigen;
end;

procedure TForm1.Kindereinfgen1Click(Sender: TObject);
var
  geschlecht: string;
  partnerNummer: Integer;
begin
  { A new child is created. The dialog of the program asks whether the
    child is the child of the person alone or of the person and of the
    person that is marked in the list. }
  if DetailsFrame.PersonenEntwurfAktiv then
    DetailsFrame.VerwerfePersonenEntwurf;
  gIntWert110 := 2;
  gIntWert18 := DataModule2.tblPersonenNummer.AsInteger;
  geschlecht := Trim(DataModule2.tblPersonenGeschlecht.AsString);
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
    DataModule2.tblPersonen5.Open;
    DataModule2.tblPersonen5.IndexName := '';
    if BearbeitenFrame.VerbindungsSprungdaten.Nummer(
      BearbeitenFrame.grdVerbindungen.Row, partnerNummer) and
      DataModule2.tblPersonen5.FindKey([partnerNummer]) then
    begin
      SetzeSuchTitel(staKind, DataModule2.tblPersonenName.AsString,
        DataModule2.tblPersonenVornamen.AsString, DataModule2.tblPersonen5Name.AsString,
        DataModule2.tblPersonen5Vornamen.AsString, True);
    end
    else
      SetzeSuchTitel(staKind, DataModule2.tblPersonenName.AsString,
        DataModule2.tblPersonenVornamen.AsString, '', '', False);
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
  personNummer: Integer;
begin
  { The marriage that is marked in the list is shown in the fields of the
    page. }
  personNummer := DataModule2.tblPersonenNummer.AsInteger;

  DataModule2.tblEhen.IndexName := 'num';
  DataModule2.tblEhen.FindKey([personNummer]);
  while DataModule2.tblEhenNummer.AsInteger = personNummer do
  begin
    if DataModule2.tblEhenEpnum.AsInteger = APartnerNummer then
    begin
      EheFrame.cmbWert20.Text := DataModule2.tblEhenHort.AsString;
      EheFrame.cmbWert21.Text := DataModule2.tblEhenSaort.AsString;
      EheFrame.cmbWert22.Text := DataModule2.tblEhenSchort.AsString;
      EheFrame.cmbWert23.Text := DataModule2.tblEhenHqu.AsString;
      EheFrame.cmbWert24.Text := DataModule2.tblEhenSaqu.AsString;
      EheFrame.cmbWert25.Text := DataModule2.tblEhenSchqu.AsString;
      wt37;
      wt38;
      wt39;
      Break;
    end;
    DataModule2.tblEhen.Next;
    if DataModule2.tblEhen.Eof then
      Break;
  end;
end;

procedure TForm1.tabEhenuaExit(Sender: TObject);
var
  n: Integer;
begin
  { The marriage is written into the table of the marriages. }
  if DataModule2.tblEhen.State in [dsEdit, dsInsert] then
  begin
    try
      DataModule2.tblEhen.Post;
    except
    end;
  end;

  { The marriage that is marked in the list is written into the table of
    the connections of the other person as well. }
  if DataModule2.tblPersonen.RecordCount > 1 then
    if Assigned(EheFrame.VM) and
      EheFrame.VM.Sprungnummer(EheFrame.grdPartner.Row, n) then
    begin
      DataModule2.tblEhen2.IndexName := 'nm';
      DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
      if DataModule2.tblEhen2.FindKey([n]) then
        while n = DataModule2.tblEhen2Nummer.AsInteger do
        begin
          if DataModule2.tblEhen2Epnum.AsInteger =
             DataModule2.tblPersonenNummer.AsInteger then
          begin
            DataModule2.tblEhen2.Edit;
            DataModule2.tblEhen2Verbind.AsString := EheFrame.dbcVerbind.Text;
            DataModule2.tblEhen2Htag.AsString := EheFrame.dbeHtag.Text;
            DataModule2.tblEhen2Hmonat.AsString := EheFrame.dbeHmonat.Text;
            DataModule2.tblEhen2Hjahr.AsString := EheFrame.dbeHjahr.Text;
            DataModule2.tblEhen2Trauz.AsString := EheFrame.dbeTrauz.Text;
            DataModule2.tblEhen2Hqu.AsString := EheFrame.cmbWert23.Text;
            DataModule2.tblEhen2Hort.AsString := EheFrame.cmbWert20.Text;
            DataModule2.tblEhen2Satag.AsString := EheFrame.dbeSatag.Text;
            DataModule2.tblEhen2Samonat.AsString := EheFrame.dbeSamonat.Text;
            DataModule2.tblEhen2Sajahr.AsString := EheFrame.dbeSajahr.Text;
            DataModule2.tblEhen2Satrauz.AsString := EheFrame.dbeSatrauz.Text;
            DataModule2.tblEhen2Saqu.AsString := EheFrame.cmbWert24.Text;
            DataModule2.tblEhen2Saort.AsString := EheFrame.cmbWert21.Text;
            DataModule2.tblEhen2Schtag.AsString := EheFrame.dbeSchtag.Text;
            DataModule2.tblEhen2Schmonat.AsString := EheFrame.dbeSchmonat.Text;
            DataModule2.tblEhen2Schjahr.AsString := EheFrame.dbeSchjahr.Text;
            DataModule2.tblEhen2Schort.AsString := EheFrame.cmbWert22.Text;
            DataModule2.tblEhen2Schqu.AsString := EheFrame.cmbWert25.Text;
            DataModule2.tblEhen2.Post;
            Break;
          end;
          DataModule2.tblEhen2.Next;
          if DataModule2.tblEhen2.Eof then
            Break;
        end;
    end;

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
  MeldeEheTitel(DataModule2.tblPersonenName.AsString,
    DataModule2.tblPersonenVornamen.AsString);
  DataModule2.tblEhen.First;
  wt37;
  wt38;
  wt39;
  EheFrame.dbeHtag.SetFocus;
  EheFrame.cmbWert20.Text := '';
  EheFrame.cmbWert23.Text := '';
  EheFrame.cmbWert21.Text := '';
  EheFrame.cmbWert22.Text := '';
  EheFrame.cmbWert24.Text := '';
  EheFrame.cmbWert25.Text := '';
  StringGrid3Click(Sender);
  FrameGrafikBeimAktivieren(EheFrame);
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

procedure TForm1.ucase(aansistring:ansistring;var aergebnis:ansistring);
var
  i: Integer;
  c: string;
begin
  { The text is written in capitals. The umlauts of the German alphabet
    are converted as well - UpperCase of Delphi 9 does not do that. }
  AErgebnis := '';
  if Length(AAnsiString) > 0 then
    for i := 1 to Length(AAnsiString) do
    begin
      c := Copy(AAnsiString, i, 1);
      if c = Chr(228) then
        AErgebnis := AErgebnis + Chr(196)
      else if c = Chr(246) then
        AErgebnis := AErgebnis + Chr(214)
      else if c = Chr(252) then
        AErgebnis := AErgebnis + Chr(220)
      else
        AErgebnis := AErgebnis + UpperCase(c);
    end;
end;

procedure TForm1.DBEdit20Exit(Sender: TObject);
begin
  { the weekday of the burial is shown again. }
  wt36;
end;


procedure TForm1.Verbindunglschen1Click(Sender: TObject);
var
  partnerNummer: Integer;
  eheNummer: Integer;
begin
  { The person that is marked in the list is not a partner of the person
    any more: the marriages with him are removed. }
  if not BearbeitenFrame.VerbindungsSprungdaten.Nummer(
    BearbeitenFrame.grdVerbindungen.Row, partnerNummer) then Exit;
  if MessageDlg('als (Ehe-)Partner entfernen ?' + #10 + #13 +
                BearbeitenFrame.grdVerbindungen.Cells[2, BearbeitenFrame.grdVerbindungen.Row],
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    eheNummer := 0;

    { The marriages with the partner are removed. }
    DataModule2.tblEhen.First;
    while not DataModule2.tblEhen.Eof do
    begin
      if DataModule2.tblEhenEpnum.AsInteger = partnerNummer then
      begin
        eheNummer := DataModule2.tblEhenNummer.AsInteger;
        DataModule2.tblEhen.Delete;
      end;
      DataModule2.tblEhen.Next;
    end;

    DataModule2.tblPersonen.FindKey([partnerNummer]);

    { The marriages of the person are removed as well. }
    DataModule2.tblEhen.First;
    while not DataModule2.tblEhen.Eof do
    begin
      if DataModule2.tblEhenEpnum.AsInteger = eheNummer then
        DataModule2.tblEhen.Delete;
      DataModule2.tblEhen.Next;
    end;

    DataModule2.tblPersonen.FindKey([eheNummer]);
  end;
  anzeigen;
end;

procedure TForm1.GeschwisterPersonOeffnen(Sender: TObject; ANummer: Integer);
begin
  { Kompatibilitaetspfad fuer den bisherigen senderbehafteten Hostaufruf. }
  GeschwisterAuswaehlen(ANummer);
end;

procedure TForm1.GeschwisterAuswaehlen(ANummer: Integer);
begin
  DataModule2.tblPersonen.IndexName := '';
  if DataModule2.tblPersonen.FindKey([ANummer]) then
  begin
    pagWert1.ActivePage := tabBearbeiten;
    anzeigen;
  end;
end;

procedure TForm1.BruderEntwurfBeginnen;
begin
  if (DataModule2.tblPersonenVater.AsInteger <= 0) and
     (DataModule2.tblPersonenMutter.AsInteger <= 0) then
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
  if (DataModule2.tblPersonenVater.AsInteger <= 0) and
     (DataModule2.tblPersonenMutter.AsInteger <= 0) then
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
    AuswahlPersonOeffnen(Self, DataModule2.tblPersonen6Nummer.AsInteger);
  if Key = 27 then
    AuswahlZurueck(Self);
end;

procedure TForm1.tabGeschwisterEnter(Sender: TObject);
var
  i: Integer;
  person, vater, mutter, mutter2: Integer;
  partnerVater, partnerMutter: TStringList;
  zeile: Integer;
begin
  { Die Geschwister der Person werden gesucht. }
  MeldeGeschwisterLeeren;
  if DataModule2.tblPersonen.RecordCount <= 1 then
  begin
    FrameGrafikBeimAktivieren(GeschwisterFrame);
    Exit;
  end;

  { Schritt 6: der Host meldet nur die Rohdaten. Der Doppelklick-Weg
    (OnPersonOeffnen) ist in der FormCreate verdrahtet, die Originalregel
    steht im ViewModel, den Satz setzt der View selbst. }
  MeldeGeschwisterTitel(DataModule2.tblPersonenName.AsString,
    DataModule2.tblPersonenVornamen.AsString,
    DataModule2.tblPersonenGebtag.AsString, DataModule2.tblPersonenGebmonat.AsString,
    DataModule2.tblPersonenGebjahr.AsString, DataModule2.tblPersonenTauftag.AsString,
    DataModule2.tblPersonenTaufmonat.AsString, DataModule2.tblPersonenTaufjahr.AsString,
    tabGeschwister.Width);

  person := DataModule2.tblPersonenNummer.AsInteger;
  vater := DataModule2.tblPersonenVater.AsInteger;
  mutter := DataModule2.tblPersonenMutter.AsInteger;

  partnerVater := TStringList.Create;
  partnerMutter := TStringList.Create;
  try
  DataModule2.tblNachnamen.Open;
  DataModule2.tblEhen2.Open;
  DataModule2.tblEhen2.IndexName := 'num';

  { The children of the father: the ones of the mother and the others. }
  if vater > 0 then
    if DataModule2.tblEhen2.FindKey([vater]) then
      repeat
        if DataModule2.tblEhen2Nummer.AsInteger <> vater then
          Break;
        if (DataModule2.tblEhen2Epnum.AsInteger > 0) and
           (DataModule2.tblEhen2Epnum.AsInteger <> mutter) and
           (partnerVater.IndexOf(IntToStr(DataModule2.tblEhen2Epnum.AsInteger)) < 0) then
          partnerVater.Add(IntToStr(DataModule2.tblEhen2Epnum.AsInteger));
        DataModule2.tblEhen2.Next;
      until DataModule2.tblEhen2.Eof;

  { The children of the mother. }
  if mutter > 0 then
    if DataModule2.tblEhen2.FindKey([mutter]) then
      repeat
        if DataModule2.tblEhen2Nummer.AsInteger <> mutter then
          Break;
        if (DataModule2.tblEhen2Epnum.AsInteger > 0) and
           (DataModule2.tblEhen2Epnum.AsInteger <> vater) and
           (partnerMutter.IndexOf(IntToStr(DataModule2.tblEhen2Epnum.AsInteger)) < 0) then
          partnerMutter.Add(IntToStr(DataModule2.tblEhen2Epnum.AsInteger));
        DataModule2.tblEhen2.Next;
      until DataModule2.tblEhen2.Eof;

  zeile := 1;

  { The siblings of the father. }
  if vater > 0 then
  begin
    DataModule2.tblPersonen5.Open;
    DataModule2.tblPersonen5.IndexName := 'vat';
    if DataModule2.tblPersonen5.FindKey([vater]) then
      geschw(person, mutter, vater, 'vater', zeile);
  end;

  { The siblings of the mother. }
  if mutter > 0 then
  begin
    DataModule2.tblPersonen5.Open;
    DataModule2.tblPersonen5.IndexName := 'mut';
    if DataModule2.tblPersonen5.FindKey([mutter]) then
      geschw(person, vater, mutter, 'mutter', zeile);
  end;

  { The children of the father that do not have the same mother are
    half siblings. }
  if partnerVater.Count > 0 then
  begin
    for i := 0 to partnerVater.Count - 1 do
    begin
      DataModule2.tblPersonen5.Open;
      DataModule2.tblPersonen5.IndexName := 'mut';
      mutter2 := StrToInt(partnerVater[i]);
      if mutter2 > 0 then
        if DataModule2.tblPersonen5.FindKey([mutter2]) then
          repeat
            if DataModule2.tblPersonen5Nummer.AsInteger <> person then
            begin
              { Schritt 6: Rohdaten an die Kette; S-Zeilen bekommen ihr
                Kennungsmerkmal wie das Original als Konstante mit. }
              MeldeGeschwisterZeile(zeile, DataModule2.tblPersonen5Nummer.AsInteger,
                DataModule2.tblPersonen5Name.AsString,
                DataModule2.tblPersonen5Vornamen.AsString,
                DataModule2.tblPersonen5Gebjahr.AsString,
                DataModule2.tblPersonen5Taufjahr.AsString,
                DataModule2.tblPersonen5Stjahr.AsString,
                DataModule2.tblPersonen5Begjahr.AsString, 'S', 0, 0, 0, 'S');
              Inc(zeile);
            end;
            DataModule2.tblPersonen5.Next;
          until DataModule2.tblPersonen5.Eof or
            (DataModule2.tblPersonen5Mutter.AsInteger <> mutter2);
    end;
  end;

  { The children of the mother that do not have the same father. }
  if partnerMutter.Count > 0 then
  begin
    for i := 0 to partnerMutter.Count - 1 do
    begin
      DataModule2.tblPersonen5.Open;
      DataModule2.tblPersonen5.IndexName := 'vat';
      mutter2 := StrToInt(partnerMutter[i]);
      if mutter2 > 0 then
        if DataModule2.tblPersonen5.FindKey([mutter2]) then
          repeat
            if DataModule2.tblPersonen5Nummer.AsInteger <> person then
            begin
              { Schritt 6: Rohdaten an die Kette; S-Zeilen bekommen ihr
                Kennungsmerkmal wie das Original als Konstante mit. }
              MeldeGeschwisterZeile(zeile, DataModule2.tblPersonen5Nummer.AsInteger,
                DataModule2.tblPersonen5Name.AsString,
                DataModule2.tblPersonen5Vornamen.AsString,
                DataModule2.tblPersonen5Gebjahr.AsString,
                DataModule2.tblPersonen5Taufjahr.AsString,
                DataModule2.tblPersonen5Stjahr.AsString,
                DataModule2.tblPersonen5Begjahr.AsString, 'S', 0, 0, 0, 'S');
              Inc(zeile);
            end;
            DataModule2.tblPersonen5.Next;
          until DataModule2.tblPersonen5.Eof or
            (DataModule2.tblPersonen5Vater.AsInteger <> mutter2);
    end;
  end;

  tabenab;
  BearbeitenFrame.lblWert19.Visible := False;

  { The person that was worked on is looked for again. }
  DataModule2.tblPersonen.Open;
  DataModule2.tblPersonen.First;
  DataModule2.tblPersonen.IndexName := '';
  DataModule2.tblPersonen.FindKey([person]);
  anzeigen;
  FrameGrafikBeimAktivieren(GeschwisterFrame);
  finally
    partnerMutter.Free;
    partnerVater.Free;
  end;
end;


procedure TForm1.geschw(ANummer, AAndererElternteil, AElternteil: Integer;
  const AArt: string; var AZeile: Integer);
begin
  repeat
    if DataModule2.tblPersonen5.FieldByName(AArt).AsInteger <> AElternteil then
      Break;

    if DataModule2.tblPersonen5Nummer.AsInteger <> ANummer then
    begin
      MeldeGeschwisterZeile(AZeile, DataModule2.tblPersonen5Nummer.AsInteger,
        DataModule2.tblPersonen5Name.AsString,
        DataModule2.tblPersonen5Vornamen.AsString,
        DataModule2.tblPersonen5Gebjahr.AsString,
        DataModule2.tblPersonen5Taufjahr.AsString,
        DataModule2.tblPersonen5Stjahr.AsString,
        DataModule2.tblPersonen5Begjahr.AsString, AArt, AAndererElternteil,
        DataModule2.tblPersonen5Vater.AsInteger, DataModule2.tblPersonen5Mutter.AsInteger,
        '');
      Inc(AZeile);
    end;

    DataModule2.tblPersonen5.Next;
  until DataModule2.tblPersonen5.Eof;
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

procedure TForm1.ErgaenzeWeitereKinder(const AEhen: array of Integer);
var
  Personen: TTable;
  Person, Nummer, I, Zeile, Andere: Integer;
  Vorhanden: Boolean;
  S, Elternfeld: string;
begin
  FZusatzKinder := False;
  Person := DataModule2.tblPersonenNummer.AsInteger;
  if Person <= 0 then Exit;
  Personen := TTable.Create(nil);
  try
    Personen.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Personen.TableName := DataModule2.tblPersonen.TableName;
    if DataModule2.tblPersonen4.Filtered then
    begin
      Personen.Filter := DataModule2.tblPersonen4.Filter;
      Personen.Filtered := True;
    end;
    Personen.Open;
    if UpperCase(Trim(DataModule2.tblPersonenGeschlecht.AsString)) = 'M' then
    begin
      Personen.IndexName := 'mut';
      Elternfeld := 'Mutter';
    end
    else
    begin
      Personen.IndexName := 'vat';
      Elternfeld := 'Vater';
    end;
    if not Personen.FindKey([Person]) then Exit;
    while not Personen.Eof and (Personen.FieldByName(Elternfeld).AsInteger = Person) do
    begin
      Nummer := Personen.FieldByName('Nummer').AsInteger;
      if (Nummer > 0) and (Nummer <> Person) and
         ((Personen.FieldByName('Mutter').AsInteger = Person) or
          (Personen.FieldByName('Vater').AsInteger = Person)) then
      begin
        Vorhanden := False;
        for I := 0 to BearbeitenFrame.grdKinder.RowCount - 1 do
          if BearbeitenFrame.KinderSprungdaten.Nummer(I, Zeile) and
             (Zeile = Nummer) then
          begin
            Vorhanden := True;
            Break;
          end;
        if not Vorhanden then
        begin
          if BearbeitenFrame.KinderSprungdaten.Nummer(0, Zeile) then
          begin
            Zeile := BearbeitenFrame.grdKinder.RowCount;
            BearbeitenFrame.grdKinder.RowCount := Zeile + 1;
          end
          else Zeile := 0;
          BearbeitenFrame.KinderSprungdaten.Setze(Zeile, Nummer);
          BearbeitenFrame.KindBeziehungen.Setze(Zeile, [kbBiologisch]);
          BearbeitenFrame.grdKinder.Cells[1, Zeile] := Format('%6s', [IntToStr(Nummer)]);
          BearbeitenFrame.grdKinder.Cells[2, Zeile] :=
            Personen.FieldByName('Name').AsString + ' ' + Personen.FieldByName('Vornamen').AsString;
          if Trim(Personen.FieldByName('Gebjahr').AsString) <> '' then
            BearbeitenFrame.grdKinder.Cells[3, Zeile] := '* ' + Personen.FieldByName('Gebjahr').AsString
          else if Trim(Personen.FieldByName('Taufjahr').AsString) <> '' then
            BearbeitenFrame.grdKinder.Cells[3, Zeile] := '~ ' + Personen.FieldByName('Taufjahr').AsString;
          if Trim(Personen.FieldByName('Stjahr').AsString) <> '' then
            BearbeitenFrame.grdKinder.Cells[4, Zeile] := '+ ' + Personen.FieldByName('Stjahr').AsString
          else if Trim(Personen.FieldByName('Begjahr').AsString) <> '' then
            BearbeitenFrame.grdKinder.Cells[4, Zeile] := '# ' + Personen.FieldByName('Begjahr').AsString;
          if Personen.FieldByName('Mutter').AsInteger = Person then
            Andere := Personen.FieldByName('Vater').AsInteger
          else
            Andere := Personen.FieldByName('Mutter').AsInteger;
          for I := 0 to High(AEhen) do
            if (Andere > 0) and (AEhen[I] = Andere) then
            begin
              roem(I + 1, S);
              BearbeitenFrame.grdKinder.Cells[5, Zeile] := '   ' + S;
              Break;
            end;
          FZusatzKinder := True;
        end;
      end;
      Personen.Next;
    end;
  finally
    Personen.Free;
  end;
end;

procedure TForm1.ErgaenzeAdoptivkinder;
var
  Adoptiv, Personen: TTable;
  Nummer, Person, Zeile, I, Vorhanden: Integer;
  HatAdoptiv: Boolean;
begin
  HatAdoptiv := False;
  Adoptiv := TTable.Create(nil);
  Personen := TTable.Create(nil);
  try
    Adoptiv.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Adoptiv.TableName := DataModule2.tblAdoptionen.TableName;
    Personen.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Personen.TableName := DataModule2.tblPersonen.TableName;
    if DataModule2.tblPersonen4.Filtered then
    begin
      Personen.Filter := DataModule2.tblPersonen4.Filter;
      Personen.Filtered := True;
    end;
    Adoptiv.Open;
    Personen.Open;
    Person := DataModule2.tblPersonenNummer.AsInteger;
    Adoptiv.First;
    while not Adoptiv.Eof do
    begin
      if (Person > 0) and
         ((Adoptiv.FieldByName('Av').AsInteger = Person) or
          (Adoptiv.FieldByName('Am').AsInteger = Person)) then
      begin
        Nummer := Adoptiv.FieldByName('Nummer').AsInteger;
        if (Nummer > 0) and (Nummer <> Person) and Personen.FindKey([Nummer]) then
        begin
          Vorhanden := -1;
          for I := 0 to BearbeitenFrame.grdKinder.RowCount - 1 do
            if BearbeitenFrame.KinderSprungdaten.Nummer(I, Zeile) and
               (Zeile = Nummer) then
            begin
              Vorhanden := I;
              Break;
            end;
          if Vorhanden < 0 then
          begin
            if BearbeitenFrame.KinderSprungdaten.Nummer(0, Zeile) then
            begin
              Vorhanden := BearbeitenFrame.grdKinder.RowCount;
              BearbeitenFrame.grdKinder.RowCount := Vorhanden + 1;
            end
            else Vorhanden := 0;
            BearbeitenFrame.KinderSprungdaten.Setze(Vorhanden, Nummer);
            BearbeitenFrame.grdKinder.Cells[1, Vorhanden] := Format('%6s', [IntToStr(Nummer)]);
            BearbeitenFrame.grdKinder.Cells[2, Vorhanden] :=
              Personen.FieldByName('Name').AsString + ' ' + Personen.FieldByName('Vornamen').AsString;
            if Trim(Personen.FieldByName('Gebjahr').AsString) <> '' then
              BearbeitenFrame.grdKinder.Cells[3, Vorhanden] := '* ' + Personen.FieldByName('Gebjahr').AsString
            else if Trim(Personen.FieldByName('Taufjahr').AsString) <> '' then
              BearbeitenFrame.grdKinder.Cells[3, Vorhanden] := '~ ' + Personen.FieldByName('Taufjahr').AsString;
            if Trim(Personen.FieldByName('Stjahr').AsString) <> '' then
              BearbeitenFrame.grdKinder.Cells[4, Vorhanden] := '+ ' + Personen.FieldByName('Stjahr').AsString
            else if Trim(Personen.FieldByName('Begjahr').AsString) <> '' then
              BearbeitenFrame.grdKinder.Cells[4, Vorhanden] := '# ' + Personen.FieldByName('Begjahr').AsString;
          end;
          BearbeitenFrame.KindBeziehungen.Setze(Vorhanden,
            BearbeitenFrame.KindBeziehungen.Beziehungen(Vorhanden) + [kbAdoptiert]);
          BearbeitenFrame.grdKinder.Cells[0, Vorhanden] := 'A';
          HatAdoptiv := True;
        end;
      end;
      Adoptiv.Next;
    end;
    if BearbeitenFrame.KinderSprungdaten.Nummer(0, Nummer) then
    begin
      if BearbeitenFrame.grdKinder.RowCount = 1 then
        BearbeitenFrame.lblWert7.Caption := '1 Kind'
      else
        BearbeitenFrame.lblWert7.Caption := IntToStr(BearbeitenFrame.grdKinder.RowCount) + ' Kinder';
    end;
    if HatAdoptiv then
    begin
      BearbeitenFrame.grdKinder.ColWidths[0] := 16;
    end
    else
      BearbeitenFrame.grdKinder.ColWidths[0] := 9;
    if HatAdoptiv or FZusatzKinder then
      BearbeitenFrame.grdKinder.Options := BearbeitenFrame.grdKinder.Options - [goRowMoving]
    else
      BearbeitenFrame.grdKinder.Options := BearbeitenFrame.grdKinder.Options + [goRowMoving];
  finally
    Personen.Free;
    Adoptiv.Free;
  end;
end;

procedure TForm1.kinderanz;
var
  anzahl, anzahlEhen, i, j, spalte, zeile: Integer;
  ehen: array of Integer;
  geschlecht: string;
  s: string;
begin
  { The children of the person are shown in StringGrid2, their number in
    Label7. The number of the marriage of the parents is shown as a Roman
    numeral in the last column. }
  BearbeitenFrame.KinderSprungdaten.Leeren;
  BearbeitenFrame.KindBeziehungen.Leeren;
  FZusatzKinder := False;
  anzahl := DataModule2.tblPersonen.RecordCount;
  if anzahl < 2 then
  begin
    for spalte := 0 to BearbeitenFrame.grdKinder.ColCount - 1 do
      for zeile := 0 to BearbeitenFrame.grdKinder.RowCount - 1 do
        BearbeitenFrame.grdKinder.Cells[spalte, zeile] := '';
    BearbeitenFrame.grdKinder.RowCount := 1;
    BearbeitenFrame.lblWert7.Caption := 'Keine Kinder';
  end
  else
  begin
    { Children that were born after the given year are not shown. }
    if gJahresFilter > 1 then
    begin
      DataModule2.tblPersonen4.Filter := jahrFilterText(gJahresFilter);
      DataModule2.tblPersonen4.Filtered := True;
      BearbeitenFrame.dbtNummer.Color := clYellow;
    end;

    { The numbers of the spouses of the marriages are collected; they are
      needed to find the marriage of the parents of a child. }
    DataModule2.tblEhen.First;
    anzahlEhen := 0;
    while not DataModule2.tblEhen.Eof do
    begin
      SetLength(ehen, anzahlEhen + 1);
      ehen[anzahlEhen] := DataModule2.tblEhenEpnum.AsInteger;
      Inc(anzahlEhen);
      DataModule2.tblEhen.Next;
    end;

    { The children are looked for under the father or under the mother. }
    geschlecht := UpperCase(DataModule2.tblPersonenGeschlecht.AsString);
    if geschlecht = 'M' then
      DataModule2.tblPersonen4.IndexFieldNames := 'Vater;indj'
    else
      DataModule2.tblPersonen4.IndexFieldNames := 'Mutter;indj';

    anzahl := DataModule2.tblPersonen4.RecordCount;
    if anzahl = 0 then
      BearbeitenFrame.lblWert7.Caption := 'Keine Kinder'
    else if anzahl = 1 then
      BearbeitenFrame.lblWert7.Caption := '1 Kind'
    else
      BearbeitenFrame.lblWert7.Caption := IntToStr(anzahl) + ' Kinder';

    for spalte := 0 to BearbeitenFrame.grdKinder.ColCount - 1 do
      for zeile := 0 to BearbeitenFrame.grdKinder.RowCount - 1 do
        BearbeitenFrame.grdKinder.Cells[spalte, zeile] := '';

    DataModule2.tblPersonen4.First;
    if anzahl > 0 then
      BearbeitenFrame.grdKinder.RowCount := anzahl
    else
      BearbeitenFrame.grdKinder.RowCount := 1;
    i := 0;
    while (i < anzahl) and not DataModule2.tblPersonen4.Eof do
    begin
      BearbeitenFrame.KinderSprungdaten.Setze(i, DataModule2.tblPersonen4Nummer.AsInteger);
      BearbeitenFrame.KindBeziehungen.Setze(i, [kbBiologisch]);
      BearbeitenFrame.grdKinder.Cells[1, i] := Format('%6s', [IntToStr(DataModule2.tblPersonen4Nummer.AsInteger)]);
      BearbeitenFrame.grdKinder.Cells[2, i] := DataModule2.tblPersonen4Name.AsString + ' ' +
                               DataModule2.tblPersonen4Vornamen.AsString;
      if Trim(DataModule2.tblPersonen4Gebjahr.AsString) <> '' then
        BearbeitenFrame.grdKinder.Cells[3, i] := '* ' + DataModule2.tblPersonen4Gebjahr.AsString
      else if Trim(DataModule2.tblPersonen4Taufjahr.AsString) <> '' then
        BearbeitenFrame.grdKinder.Cells[3, i] := '~ ' + DataModule2.tblPersonen4Taufjahr.AsString;
      if Trim(DataModule2.tblPersonen4Stjahr.AsString) <> '' then
        BearbeitenFrame.grdKinder.Cells[4, i] := '+ ' + DataModule2.tblPersonen4Stjahr.AsString
      else if Trim(DataModule2.tblPersonen4Begjahr.AsString) <> '' then
        BearbeitenFrame.grdKinder.Cells[4, i] := '# ' + DataModule2.tblPersonen4Begjahr.AsString;

      { The marriage of the parents is searched. }
      for j := 1 to anzahlEhen do
      begin
        if geschlecht = 'M' then
        begin
          if (DataModule2.tblPersonen4Mutter.AsInteger > 0) and
             (DataModule2.tblPersonen4Mutter.AsInteger = ehen[j - 1]) then
          begin
            roem(j, s);
            BearbeitenFrame.grdKinder.Cells[5, i] := '   ' + s;
            Break;
          end;
        end
        else if geschlecht = 'W' then
        begin
          if (DataModule2.tblPersonen4Vater.AsInteger > 0) and
             (DataModule2.tblPersonen4Vater.AsInteger = ehen[j - 1]) then
          begin
            roem(j, s);
            BearbeitenFrame.grdKinder.Cells[5, i] := '   ' + s;
            Break;
          end;
        end;
      end;

      Inc(i);
      DataModule2.tblPersonen4.Next;
    end;
  end;
  ErgaenzeWeitereKinder(ehen);
  ErgaenzeAdoptivkinder;
end;

procedure TForm1.eltanz;
var
  Adoptiv: TTable;
  Vater, Mutter, Oben, Unten: Integer;
  ElterGeschlecht: string;
begin
  { The parents of the person are shown: the father in Edit1, the mother
    in Edit2. The number of the person is written in front of the name,
    right aligned in six characters. }
  BearbeitenFrame.edtName.Text := '';
  BearbeitenFrame.edtVorname.Text := '';
  BearbeitenFrame.edtAdoptivVater.Text := '';
  BearbeitenFrame.edtAdoptivMutter.Text := '';
  BearbeitenFrame.edtAdoptivVater.Visible := False;
  BearbeitenFrame.edtAdoptivMutter.Visible := False;
  BearbeitenFrame.edtName.Width := BearbeitenFrame.edtAdoptivVater.Left +
    BearbeitenFrame.edtAdoptivVater.Width - BearbeitenFrame.edtName.Left;
  BearbeitenFrame.edtVorname.Width := BearbeitenFrame.edtAdoptivMutter.Left +
    BearbeitenFrame.edtAdoptivMutter.Width - BearbeitenFrame.edtVorname.Left;
  BearbeitenFrame.ElternSprungdaten.Leeren;
  FNeutraleEltern := False;
  DataModule2.tblPersonen5.IndexName := '';

  { Model liest die Eltern, ViewModel baut die Zeile auf (Nr. rechtsbuendig). }
  if DataModule2.tblPersonen5.FindKey([DataModule2.tblPersonenVater.AsInteger]) then
  begin
    ElterGeschlecht := UpperCase(Trim(DataModule2.tblPersonen5Geschlecht.AsString));
    if ElterGeschlecht = 'D' then FNeutraleEltern := True;
    BearbeitenFrame.ElternSprungdaten.Setze(0, DataModule2.tblPersonen5Nummer.AsInteger);
    BearbeitenFrame.edtName.Text := TAnzeigeViewModel.ElternZeile(
      DataModule2.tblPersonen5Nummer.AsInteger, DataModule2.tblPersonen5Name.AsString,
      DataModule2.tblPersonen5Vornamen.AsString);
  end;

  if DataModule2.tblPersonen5.FindKey([DataModule2.tblPersonenMutter.AsInteger]) then
  begin
    ElterGeschlecht := UpperCase(Trim(DataModule2.tblPersonen5Geschlecht.AsString));
    if ElterGeschlecht = 'D' then FNeutraleEltern := True;
    BearbeitenFrame.ElternSprungdaten.Setze(1, DataModule2.tblPersonen5Nummer.AsInteger);
    BearbeitenFrame.edtVorname.Text := TAnzeigeViewModel.ElternZeile(
      DataModule2.tblPersonen5Nummer.AsInteger, DataModule2.tblPersonen5Name.AsString,
      DataModule2.tblPersonen5Vornamen.AsString);
  end;
  Oben := BearbeitenFrame.edtName.Top;
  Unten := BearbeitenFrame.edtVorname.Top;
  if Oben > Unten then
  begin
    Oben := BearbeitenFrame.edtVorname.Top;
    Unten := BearbeitenFrame.edtName.Top;
  end;
  if FNeutraleEltern then
  begin
    BearbeitenFrame.lblMutter.Caption := 'Bezugsperson 1';
    BearbeitenFrame.lblVater.Caption := 'Bezugsperson 2';
    BearbeitenFrame.edtVorname.Top := Oben;
    BearbeitenFrame.edtName.Top := Unten;
  end
  else
  begin
    BearbeitenFrame.lblMutter.Caption := 'Mutter';
    BearbeitenFrame.lblVater.Caption := 'Vater';
    BearbeitenFrame.edtName.Top := Oben;
    BearbeitenFrame.edtVorname.Top := Unten;
  end;
  BearbeitenFrame.edtAdoptivVater.Top := BearbeitenFrame.edtName.Top;
  BearbeitenFrame.edtAdoptivMutter.Top := BearbeitenFrame.edtVorname.Top;
  BearbeitenFrame.lblVater.Top := BearbeitenFrame.edtName.Top + 3;
  BearbeitenFrame.lblMutter.Top := BearbeitenFrame.edtVorname.Top + 3;
  BearbeitenFrame.lblVater.Left := BearbeitenFrame.edtName.Left - BearbeitenFrame.lblVater.Width - 8;
  BearbeitenFrame.lblMutter.Left := BearbeitenFrame.edtVorname.Left - BearbeitenFrame.lblMutter.Width - 8;
  Adoptiv := TTable.Create(nil);
  try
    Adoptiv.DatabaseName := DataModule2.tblPersonen.DatabaseName;
    Adoptiv.TableName := DataModule2.tblAdoptionen.TableName;
    Adoptiv.Open;
    Vater := 0;
    Mutter := 0;
    if Adoptiv.FindKey([DataModule2.tblPersonenNummer.AsInteger]) then
    begin
      Vater := Adoptiv.FieldByName('Av').AsInteger;
      Mutter := Adoptiv.FieldByName('Am').AsInteger;
    end;
    if Vater > 0 then
    begin
      BearbeitenFrame.edtName.Width := BearbeitenFrame.edtAdoptivVater.Left -
        BearbeitenFrame.edtName.Left - 4;
      BearbeitenFrame.edtAdoptivVater.Visible := True;
      if DataModule2.tblPersonen5.FindKey([Vater]) then
      begin
        BearbeitenFrame.ElternSprungdaten.Setze(2, Vater);
        BearbeitenFrame.edtAdoptivVater.Text := 'A: ' + TAnzeigeViewModel.ElternZeile(
          Vater, DataModule2.tblPersonen5Name.AsString, DataModule2.tblPersonen5Vornamen.AsString);
      end
      else
        BearbeitenFrame.edtAdoptivVater.Text := 'A: ' + IntToStr(Vater) + ' ?';
      BearbeitenFrame.edtAdoptivVater.Hint := 'Adoptivvater: ' +
        BearbeitenFrame.edtAdoptivVater.Text;
    end;
    if Mutter > 0 then
    begin
      BearbeitenFrame.edtVorname.Width := BearbeitenFrame.edtAdoptivMutter.Left -
        BearbeitenFrame.edtVorname.Left - 4;
      BearbeitenFrame.edtAdoptivMutter.Visible := True;
      if DataModule2.tblPersonen5.FindKey([Mutter]) then
      begin
        BearbeitenFrame.ElternSprungdaten.Setze(3, Mutter);
        BearbeitenFrame.edtAdoptivMutter.Text := 'A: ' + TAnzeigeViewModel.ElternZeile(
          Mutter, DataModule2.tblPersonen5Name.AsString, DataModule2.tblPersonen5Vornamen.AsString);
      end
      else
        BearbeitenFrame.edtAdoptivMutter.Text := 'A: ' + IntToStr(Mutter) + ' ?';
      BearbeitenFrame.edtAdoptivMutter.Hint := 'Adoptivmutter: ' +
        BearbeitenFrame.edtAdoptivMutter.Text;
    end;
  finally
    Adoptiv.Free;
  end;
end;

procedure TForm1.AdoptivelternDblClick(Sender: TObject);
var
  Nummer, Index: Integer;
begin
  if Sender = BearbeitenFrame.edtAdoptivVater then Index := 2
  else if Sender = BearbeitenFrame.edtAdoptivMutter then Index := 3
  else Exit;
  if BearbeitenFrame.ElternSprungdaten.Nummer(Index, Nummer) then
  begin
    DataModule2.tblPersonen.IndexName := '';
    if DataModule2.tblPersonen.FindKey([Nummer]) then anzeigen;
  end;
end;

procedure TForm1.StringGrid1DblClick(Sender: TObject);
var
  nummer: Integer;
begin
  if BearbeitenFrame.VerbindungsSprungdaten.Nummer(BearbeitenFrame.grdVerbindungen.Row, nummer) then
  begin
    DataModule2.tblPersonen.IndexName := '';
    if DataModule2.tblPersonen.FindKey([nummer]) then
    begin
      gIntWert18 := DataModule2.tblPersonenNummer.AsInteger;
      anzeigen;
    end;
  end;
end;

procedure TForm1.StringGrid2DblClick(Sender: TObject);
var
  nummer: Integer;
begin
  if BearbeitenFrame.KinderSprungdaten.Nummer(BearbeitenFrame.grdKinder.Row, nummer) then
  begin
    DataModule2.tblPersonen.IndexName := '';
    if DataModule2.tblPersonen.FindKey([nummer]) then
    begin
      gIntWert18 := DataModule2.tblPersonenNummer.AsInteger;
      anzeigen;
    end;
  end;
end;

procedure TForm1.Edit1DblClick(Sender: TObject);
var
  nummer: Integer;
begin
  if BearbeitenFrame.ElternSprungdaten.Nummer(0, nummer) then
  begin
    DataModule2.tblPersonen.IndexName := '';
    if DataModule2.tblPersonen.FindKey([nummer]) then anzeigen;
  end;
end;

procedure TForm1.Edit2DblClick(Sender: TObject);
var
  nummer: Integer;
begin
  if BearbeitenFrame.ElternSprungdaten.Nummer(1, nummer) then
  begin
    DataModule2.tblPersonen.IndexName := '';
    if DataModule2.tblPersonen.FindKey([nummer]) then anzeigen;
  end;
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
      DataModule2.tblPersonen.IndexName := '';
      DataModule2.tblPersonen.FindKey([StrToInt(s)]);
      anzeigen;
    except
      ShowMessage('Bitte Zahlenwert eingeben.');
      DatensatzNr1.Click;
    end;
  end;
end;

procedure TForm1.Prfen1Click(Sender: TObject);
var
  nr, total, doneCnt, errCnt, curNr, nr2: Integer; //[ebp-8]/[-0C]/[-10]/[-14]/[-18]/[-1C]
  epNr, childYear, deathYear: Integer;      //[ebp-94] / lokale Jahreswerte
  fatherMonths, motherMonths, childMonths: Integer; //Monate fuer die Monatspruefungen
  sSex, sPartnerSex: AnsiString;            //[ebp-20]/[-CC] ucase(Geschlecht) Startperson/Partner

  procedure Plausibilitaetszeile(ANummer: Integer; const AText: string;
    var AAnzahl: Integer);
  begin
    gitterZeile(IntToStr(ANummer), AText, AAnzahl);
    BearbeitenFrame.SetzeListenSprungnummer(AAnzahl, ANummer);
  end;
begin
  { (005D9778) Datenpruefung: durchlaeuft alle Personen in Table1 und
    schreibt plausibilisierte Auffaelligkeiten in StringGrid5. Der
    aeussere Frame hat 128 verwaltete Slots, Handler 005DC411; der
    innere Fortschritts-Frame 005D99AD/005DC313; der Schleifen-Frame
    005D9A3C ist eine except-Klausel (005DC239). }
  try
    //005D979B-005D97A5: Modus 'DatP' merken, Table12 (0C8) oeffnen.
    gModus := 'DatP';                        //005D97A5 (@LStrAsg)
    DataModule2.tblNachnamen.Open;                       //005D97B7
    //005D97BC-005D97DC: Registerkarte 2 und 'aus1'-Menu aktivieren.
    pagWert1.ActivePage := tabBearbeiten;           //005D97CE
    aus1.Click;                                     //005D97DE
    //005D97E1-005D97F3: Nummer der Startperson merken und speichern.
    nr := DataModule2.tblPersonenNummer.AsInteger;       //005D97F3 ([ebp-8])
    speich1;                                        //005D97F9
    //005D97FE-005D9833: Abbrechen wenn keine Daten vorhanden sind.
    if (nr <= 0) or (DataModule2.tblPersonen.RecordCount <= 0) then //005D9812/005D9827
    begin
      ShowMessage('Keine Daten verf' + #252 + 'gbar.'); //005D982E
      Exit;                                         //->005DC392
    end;
    //005D9838-005D9855: Refresh wenn das Eof-Flag (Byte 0A1) gesetzt ist.
    if DataModule2.tblPersonen.Eof then
      Form1.Refresh;                                //005D9850
    //005D9857-005D98ED: Tabs deaktivieren und alle gebrauchten
    //Tabellen mit ihren Indizes oeffnen.
    errCnt := 0;                                    //005D985D ([ebp-14])
    tabdisab;                                       //005D985D
    DataModule2.tblEhen2.Open;                       //005D986F
    DataModule2.tblEhen2.IndexName := 'num';         //005D9886
    DataModule2.tblPersonen.Open;                        //005D9895
    DataModule2.tblPersonen.IndexName := '';             //005D98A6
    DataModule2.tblPersonen.First;                       //005D98B5
    DataModule2.tblPersonen7.Open;                       //005D98C7
    DataModule2.tblPersonen7.IndexName := '';            //005D98DB
    DataModule2.tblPersonen7.First;                      //005D98ED
    lab18ein;                                       //005D98F7
    //005D98FC-005D9941: Fortschrittsanzeige zuruecksetzen.
    BearbeitenFrame.lblWert18.Caption := '0 %';                       //005D990C ([Form1+400])
    BearbeitenFrame.lblWert18.Refresh;                                //005D991C
    BearbeitenFrame.lblWert19.Caption := 'Datenpr' + #252 + 'fung            '; //005D9931 ([+404])
    BearbeitenFrame.lblWert19.Refresh;                                //005D9941
    total := DataModule2.tblPersonen.RecordCount;        //005D9958 ([ebp-0C], vtbl+14C)
    doneCnt := 0;                                   //005D995D ([ebp-10])
    BearbeitenFrame.lblWert18.Caption := IntToStr(Round(doneCnt / total * 100)) + ' %'; //005D9998
    BearbeitenFrame.lblWert18.Refresh;                                //005D99A8
    try
      //005D99AD-005D9A30: Sanduhr und Kopfzeile 'Plausibilitaet'.
      Screen.Cursor := crHourGlass;                 //005D99C6 (dx=0FFF5)
      BearbeitenFrame.VerwerfeListenSprungdaten;
      BearbeitenFrame.grdListe.RowCount := 1;                    //005D99D9
      BearbeitenFrame.grdListe.Cells[0, 0] := 'Plausibilit' + #228 + 't'; //005D99F5
      BearbeitenFrame.grdListe.Cells[1, 0] := ' ';                //005D9A11
      BearbeitenFrame.grdListe.Cells[1, 1] := ' ';                //005D9A30
      //005D9A3A-005D9A45: Schleifen-Frame mit except-Klausel
      //Handler 005DC239 -> @HandleAnyException, Resume 005DC26E.
      while True do
      begin
        // Den Satz sichern, bevor Fortschritt oder Datumspruefung fehlschlagen koennen.
        curNr := DataModule2.tblPersonenNummer.AsInteger;
        try
          //005D9A48-005D9A93: Fortschritt in Prozent auf Label18.
          Inc(doneCnt);
          BearbeitenFrame.lblWert18.Caption := IntToStr(Round(doneCnt / total * 100)) + ' %'; //005D9A83
          BearbeitenFrame.lblWert18.Refresh;                              //005D9A93
          //005D9AAD-005D9D28: Trennzeichen in den Namensfeldern.
          //@LStrPos(needle, haystack): Posicher > 0 -> Fehlerzeile.
          if Pos('/', DataModule2.tblPersonenName.AsString) > 0 then
            Plausibilitaetszeile(curNr, '/ in Name', errCnt);          //005D9AF8
          if Pos(',', DataModule2.tblPersonenName.AsString) > 0 then
            Plausibilitaetszeile(curNr, ', in Name', errCnt);          //005D9B48
          if Pos('/', DataModule2.tblPersonenVornamen.AsString) > 0 then
            Plausibilitaetszeile(curNr, '/ in Vorname', errCnt);       //005D9B98
          if Pos(',', DataModule2.tblPersonenVornamen.AsString) > 0 then
            Plausibilitaetszeile(curNr, ', in Vorname', errCnt);       //005D9BE8
          if Pos(',', DataModule2.tblPersonenGebort.AsString) > 0 then
            Plausibilitaetszeile(curNr, ', in Geburtsort', errCnt);    //005D9C38
          if Pos(',', DataModule2.tblPersonenTaufort.AsString) > 0 then
            Plausibilitaetszeile(curNr, ', in Taufort', errCnt);       //005D9C88
          if Pos(',', DataModule2.tblPersonenStort.AsString) > 0 then
            Plausibilitaetszeile(curNr, ', in Sterbeort', errCnt);     //005D9CD8
          if Pos(',', DataModule2.tblPersonenBegort.AsString) > 0 then
            Plausibilitaetszeile(curNr, ', in Bestattungsort', errCnt);//005D9D28
          //005D9D2D-005D9D83: Geschlecht muss M, W oder X sein.
          if Pos(UpperCase(DataModule2.tblPersonenGeschlecht.AsString), 'MWX') = 0 then
            Plausibilitaetszeile(curNr, 'Geschlecht fehlend oder falsch', errCnt); //005D9D83
          //005D9D88-005D9E2F: Rufname (600) muss im Vornamen (544)
          //enthalten sein - aber nur wenn er nicht leer ist.
          if (Trim(DataModule2.tblPersonenRufname.AsString) <> '') and
             (Pos(Trim(DataModule2.tblPersonenRufname.AsString),
                  DataModule2.tblPersonenVornamen.AsString) = 0) then
            Plausibilitaetszeile(curNr, 'Rufname nicht in Vornamen enthalten', errCnt); //005D9E2F
          //005D9E34-005D9F65: Vater-Nummer (538): FindKey in Table17
          //(13C), Selbstverweis und Geschlecht des Vaters ('M').
          if DataModule2.tblPersonenVater.AsInteger > 0 then
          begin
            DataModule2.tblPersonen7.FindKey([DataModule2.tblPersonenVater.AsInteger]); //005D9E82
            if DataModule2.tblPersonenVater.AsInteger = curNr then               //005D9E9C
              Plausibilitaetszeile(DataModule2.tblPersonen7Nummer.AsInteger,
                'Vater identisch mit Kind', errCnt);                       //005D9EC9
            if UpperCase(DataModule2.tblPersonen7Geschlecht.AsString) <> 'M' then //005D9F07
              Plausibilitaetszeile(curNr,
                'Geschlecht des Vaters [ = ' +
                IntToStr(DataModule2.tblPersonen7Nummer.AsInteger) +
                '] fehlend oder falsch', errCnt);                          //005D9F65 (@LStrCatN 3)
          end;
          //005D9F6A-005DA09B: Mutter-Nummer (53C) analog mit 'W'.
          if DataModule2.tblPersonenMutter.AsInteger > 0 then
          begin
            DataModule2.tblPersonen7.FindKey([DataModule2.tblPersonenMutter.AsInteger]); //005D9FB8
            if DataModule2.tblPersonenMutter.AsInteger = curNr then               //005D9FD2
              Plausibilitaetszeile(DataModule2.tblPersonen7Nummer.AsInteger,
                'Mutter identisch mit Kind', errCnt);                      //005D9FFF
            if UpperCase(DataModule2.tblPersonen7Geschlecht.AsString) <> 'W' then //005DA03D
              Plausibilitaetszeile(curNr,
                'Geschlecht der Mutter [ = ' +
                IntToStr(DataModule2.tblPersonen7Nummer.AsInteger) +
                '] fehlend oder falsch', errCnt);                          //005DA09B
          end;
          //005DA0A0-005DA21C: Ehepartner-Pruefung ueber Table5 (80).
          //Wenn Partner vorhanden sind, wird ucase(Geschlecht) der
          //Startperson mit dem des Partners verglichen - gleich =
          //Warnung. Table5 wird ueber Index 'num' und FindKey(curNr)
          //durchlaufen, danach Table1 auf curNr zurueckgesetzt.
          if DataModule2.tblEhen.RecordCount > 0 then //005DA0B7
          begin
            ucase(DataModule2.tblPersonenGeschlecht.AsString, sSex); //005DA0E1
            DataModule2.tblEhen.IndexName := 'num';  //005DA0F8
            DataModule2.tblEhen.First;               //005DA10A
            if DataModule2.tblEhen.FindKey([curNr]) then //005DA13B
            begin
              while True do
              begin
                epNr := DataModule2.tblEhenEpnum.AsInteger; //005DA175
                DataModule2.tblPersonen.FindKey([epNr]); //005DA177
                ucase(DataModule2.tblPersonenGeschlecht.AsString, sPartnerSex); //005DA1A3
                if sPartnerSex = sSex then          //005DA1B6
                  Plausibilitaetszeile(curNr, 'Warnung: EP gleichgeschlechtlich', errCnt); //005DA1D4
                DataModule2.tblEhen.Next;            //005DA1E6
                if DataModule2.tblEhen.Eof then
                  Break;                            //005DA1FF
                if DataModule2.tblEhenNummer.AsInteger <> curNr then //005DA216
                  Break;
              end;
            end;
          end;
          //005DA21C-005DA23E: Table1 wieder auf die Startperson setzen.
          DataModule2.tblPersonen.FindKey([curNr]);      //005DA23E
          //005DA282-005DA331: 'lebt ?' mit Sterbe-/Begr.-Daten.
          if UpperCase(DataModule2.tblPersonenLebt.AsString) = 'J' then //005DA27C
          begin
            if (Trim(DataModule2.tblPersonenStjahr.AsString) <> '') or
               (Trim(DataModule2.tblPersonenStort.AsString) <> '') or
               (Trim(DataModule2.tblPersonenBegjahr.AsString) <> '') or
               (Trim(DataModule2.tblPersonenBegort.AsString) <> '') then //005DA304
              Plausibilitaetszeile(curNr,
                'lebt ? ; Sterbe-/Begr.-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DA331
          end;
          //005DA336-005DA880: direkte Jahresvergleiche. Die Jahre
          //sind 4-stellige Strings; @LStrCmp ist daher numerisch
          //quivalent. Quirk: @LStrCmp(frueher, spaeter) mit jbe zum
          //Ueberspringen, d.h. Meldung bei frueher > spaeter.
          if (Trim(DataModule2.tblPersonenGebjahr.AsString) <> '') and
             (Trim(DataModule2.tblPersonenStjahr.AsString) <> '') and
             (DataModule2.tblPersonenGebjahr.AsString >
              DataModule2.tblPersonenStjahr.AsString) then
            Plausibilitaetszeile(curNr,
              'Geburts-/Sterbedaten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DA3EC
          if (Trim(DataModule2.tblPersonenGebjahr.AsString) <> '') and
             (Trim(DataModule2.tblPersonenBegjahr.AsString) <> '') and
             (DataModule2.tblPersonenGebjahr.AsString >
              DataModule2.tblPersonenBegjahr.AsString) then
            Plausibilitaetszeile(curNr,
              'Geburts-/Bestatt.-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DA4A7
          if (Trim(DataModule2.tblPersonenTaufjahr.AsString) <> '') and
             (Trim(DataModule2.tblPersonenStjahr.AsString) <> '') and
             (DataModule2.tblPersonenTaufjahr.AsString >
              DataModule2.tblPersonenStjahr.AsString) then
            Plausibilitaetszeile(curNr,
              'Tauf-/Sterbedaten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DA562
          if (Trim(DataModule2.tblPersonenTaufjahr.AsString) <> '') and
             (Trim(DataModule2.tblPersonenBegjahr.AsString) <> '') and
             (DataModule2.tblPersonenTaufjahr.AsString >
              DataModule2.tblPersonenBegjahr.AsString) then
            Plausibilitaetszeile(curNr,
              'Tauf-/Bestatt.-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DA61D
          //005DA622-005DA6E2: Alterspruefung: Sterbejahr - Geburtsjahr > 110 ($6E).
          if (Trim(DataModule2.tblPersonenGebjahr.AsString) <> '') and
             (Trim(DataModule2.tblPersonenStjahr.AsString) <> '') and
             (StrToInt(Trim(DataModule2.tblPersonenStjahr.AsString)) -
              StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString)) > 110) then //005DA6B5
            Plausibilitaetszeile(curNr,
              'Geburts-/Sterbedaten ' + #252 + 'berpr' + #252 + 'fen (Alter)', errCnt); //005DA6E2
          //005DA6E7-005DA880: exakte Datumspruefung Sterbe-/Bestattung
          //via StrToDate('TT.MM.JJJJ'); ein Parsefehler wird im
          //lokalen try/except (005DA733/005DA88F) still verschluckt.
          if (Trim(DataModule2.tblPersonenStjahr.AsString) <> '') and
             (Trim(DataModule2.tblPersonenBegjahr.AsString) <> '') then
          begin
            try
              if StrToDate(DataModule2.tblPersonenBegtag.AsString + '.' +
                           DataModule2.tblPersonenBegmonat.AsString + '.' +
                           DataModule2.tblPersonenBegjahr.AsString) -
                 StrToDate(DataModule2.tblPersonenSttag.AsString + '.' +
                           DataModule2.tblPersonenStmonat.AsString + '.' +
                           DataModule2.tblPersonenStjahr.AsString) < 0 then //005DA853
                Plausibilitaetszeile(curNr,
                  'Sterbe-/Bestattungsdaten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DA880
            except
              //005DA88F -> @DoneExcept: Parsefehler ignorieren.
            end;
          end;
          //005DA899-005DA8AB: Nummer der Startperson erneut merken;
          //[ebp-1C] ist die Bezugsnummer aller folgenden Pruefungen.
          nr2 := DataModule2.tblPersonenNummer.AsInteger;   //005DA8AB
          //005DA8AB-005DAF4B: Vater-Seite der Kind-vor-Eltern-
          //Pruefungen. Bezugsnummer ist nr2 ([ebp-1C]), die nach
          //der Wiederherstellung erneut gelesen wurde. Die
          //Vater-Saetze werden per FindKey(Table1Vater) in Table1
          //aufgesucht; die drei Monats-/Jahrespruefungen haben
          //jeweils einen eigenen stillen except (005DAB8E,
          //005DAD69, 005DAF41).
          if DataModule2.tblPersonenVater.AsInteger > 0 then //005DA8C2
          begin
            if Trim(DataModule2.tblPersonenGebjahr.AsString) <> '' then //005DA8F8
            begin
              childYear := StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString)); //005DA921 (ebx)
              if Trim(DataModule2.tblPersonenGebmonat.AsString) <> '' then //005DA953
              begin
                //005DA959-005DAA09: Geburtsjahr des Vaters.
                DataModule2.tblPersonen.FindKey([DataModule2.tblPersonenVater.AsInteger]); //005DA98A
                if (Trim(DataModule2.tblPersonenGebjahr.AsString) <> '') and
                   (childYear <= StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString))) then //005DA9E6
                  Plausibilitaetszeile(nr2, 'Kind vor Vater geboren', errCnt); //005DAA04
                //005DAA09-005DAB98: 'Vater > 9 Monate tot' auf
                //Basis von Jahr*12+Monat (shl 2; lea [ebx+ebx*2]).
                if Trim(DataModule2.tblPersonenStjahr.AsString) <> '' then //005DAA39
                begin
                  if Trim(DataModule2.tblPersonenStmonat.AsString) <> '' then //005DAA6F
                  begin
                    try
                      fatherMonths := StrToInt(Trim(DataModule2.tblPersonenStjahr.AsString)) * 12 +
                                      StrToInt(Trim(DataModule2.tblPersonenStmonat.AsString)); //005DAADE
                      DataModule2.tblPersonen.FindKey([nr2]);                  //005DAAF5
                      childMonths := StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString)) * 12 +
                                     StrToInt(Trim(DataModule2.tblPersonenGebmonat.AsString)); //005DAB48
                      if childMonths - fatherMonths > 9 then              //005DAB4F
                        Plausibilitaetszeile(nr2,
                          'Vater bei Geb.d.Kindes > 9 Mon.tot', errCnt);  //005DAB7C
                    except
                      //005DAB8E -> @DoneExcept.
                    end;
                  end
                  else
                  begin
                    //005DAB9D-005DAF4B: fathers Sterbemonat leer -
                    //Geburtsjahr erneut pruefen, dann '>= 1 Jahr tot'.
                    DataModule2.tblPersonen.FindKey([nr2]);                    //005DABBF
                    DataModule2.tblPersonen.FindKey([DataModule2.tblPersonenVater.AsInteger]); //005DABF5
                    if (Trim(DataModule2.tblPersonenGebjahr.AsString) <> '') and
                       (childYear <= StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString))) then //005DAC51
                      Plausibilitaetszeile(nr2, 'Kind vor Vater geboren', errCnt); //005DAC6F
                    if Trim(DataModule2.tblPersonenStjahr.AsString) <> '' then //005DACA4
                    begin
                      try
                        deathYear := StrToInt(Trim(DataModule2.tblPersonenStjahr.AsString)); //005DACD6
                        DataModule2.tblPersonen.FindKey([nr2]);                 //005DACFF
                        if StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString)) -
                           deathYear - 1 >= 0 then                        //005DAD2A
                          Plausibilitaetszeile(nr2,
                            'Vater bei Geb.d.Kindes >= 1 J. tot ?', errCnt); //005DAD57
                      except
                        //005DAD69 -> @DoneExcept.
                      end;
                    end;
                  end;
                end;
              end
              else
              begin
                //005DAD78-005DAF4B: Geburtsmonat des Kindes leer -
                //gleiche Pruefungen ohne Monatsvergleich.
                DataModule2.tblPersonen.FindKey([nr2]);                        //005DAD9A
                DataModule2.tblPersonen.FindKey([DataModule2.tblPersonenVater.AsInteger]); //005DADD0
                if (Trim(DataModule2.tblPersonenGebjahr.AsString) <> '') and
                   (childYear <= StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString))) then //005DAE2C
                  Plausibilitaetszeile(nr2, 'Kind vor Vater geboren', errCnt); //005DAE4A
                if Trim(DataModule2.tblPersonenStjahr.AsString) <> '' then     //005DAE7F
                begin
                  try
                    deathYear := StrToInt(Trim(DataModule2.tblPersonenStjahr.AsString)); //005DAEB1
                    DataModule2.tblPersonen.FindKey([nr2]);                    //005DAEDA
                    if StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString)) -
                       deathYear - 1 >= 0 then                            //005DAF05
                      Plausibilitaetszeile(nr2,
                        'Vater bei Geb.d.Kindes >= 1 J. tot ?', errCnt);  //005DAF32
                  except
                    //005DAF41 -> @DoneExcept.
                  end;
                end;
              end;
            end;
          end;
          //005DAF4B: Table1 wieder auf die Startperson setzen, dann
          //Mutter-Seite (naechster Teil).
          DataModule2.tblPersonen.FindKey([curNr]);                            //005DAF6D
          nr2 := DataModule2.tblPersonenNummer.AsInteger;                      //005DAF84
          //005DAF87-005DB5A9: Mutter-Seite, analog zur Vater-Seite.
          //Abweichung: beim Monatsvergleich genuegt bereits ein
          //positiver Wert ('Mutter bei Geb.d.Kindes tot'), waehrend
          //der Vater erst nach > 9 Monaten meldet.
          if DataModule2.tblPersonenMutter.AsInteger > 0 then //005DAF9B
          begin
            if Trim(DataModule2.tblPersonenGebjahr.AsString) <> '' then //005DAFD1
            begin
              childYear := StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString)); //005DAFFA
              if Trim(DataModule2.tblPersonenGebmonat.AsString) <> '' then //005DB02C
              begin
                DataModule2.tblPersonen.FindKey([DataModule2.tblPersonenMutter.AsInteger]); //005DB063
                if (Trim(DataModule2.tblPersonenGebjahr.AsString) <> '') and
                   (childYear <= StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString))) then //005DB0BF
                  Plausibilitaetszeile(nr2, 'Kind vor Mutter geboren', errCnt); //005DB0DD
                if Trim(DataModule2.tblPersonenStjahr.AsString) <> '' then //005DB112
                begin
                  if Trim(DataModule2.tblPersonenStmonat.AsString) <> '' then //005DB148
                  begin
                    try
                      motherMonths := StrToInt(Trim(DataModule2.tblPersonenStjahr.AsString)) * 12 +
                                      StrToInt(Trim(DataModule2.tblPersonenStmonat.AsString)); //005DB1AA
                      DataModule2.tblPersonen.FindKey([nr2]);                  //005DB1CE
                      childMonths := StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString)) * 12 +
                                     StrToInt(Trim(DataModule2.tblPersonenGebmonat.AsString)); //005DB221
                      if childMonths - motherMonths > 0 then              //005DB227
                        Plausibilitaetszeile(nr2,
                          'Mutter bei Geb.d.Kindes tot', errCnt);         //005DB254
                    except
                      //005DB266 -> @DoneExcept.
                    end;
                  end
                  else
                  begin
                    DataModule2.tblPersonen.FindKey([nr2]);                    //005DB297
                    DataModule2.tblPersonen.FindKey([DataModule2.tblPersonenMutter.AsInteger]); //005DB2CD
                    if (Trim(DataModule2.tblPersonenGebjahr.AsString) <> '') and
                       (childYear <= StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString))) then //005DB48A
                      Plausibilitaetszeile(nr2, 'Kind vor Mutter geboren', errCnt); //005DB4A8
                    if Trim(DataModule2.tblPersonenStjahr.AsString) <> '' then //005DB4DD
                    begin
                      try
                        deathYear := StrToInt(Trim(DataModule2.tblPersonenStjahr.AsString)); //005DB50F
                        DataModule2.tblPersonen.FindKey([nr2]);                 //005DB538
                        if StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString)) -
                           deathYear - 1 >= 0 then                        //005DB563
                          Plausibilitaetszeile(nr2,
                            'Mutter bei Geb.d.Kindes tot ?', errCnt);     //005DB590
                      except
                        //005DB3C7 -> @DoneExcept.
                      end;
                    end;
                  end;
                end;
              end
              else
              begin
                DataModule2.tblPersonen.FindKey([nr2]);                        //005DB3F8
                DataModule2.tblPersonen.FindKey([DataModule2.tblPersonenMutter.AsInteger]); //005DB42E
                if (Trim(DataModule2.tblPersonenGebjahr.AsString) <> '') and
                   (childYear <= StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString))) then //005DB48A
                  Plausibilitaetszeile(nr2, 'Kind vor Mutter geboren', errCnt); //005DB4A8
                if Trim(DataModule2.tblPersonenStjahr.AsString) <> '' then     //005DB4DD
                begin
                  try
                    deathYear := StrToInt(Trim(DataModule2.tblPersonenStjahr.AsString)); //005DB50F
                    DataModule2.tblPersonen.FindKey([nr2]);                    //005DB538
                    if StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString)) -
                       deathYear - 1 >= 0 then                            //005DB563
                      Plausibilitaetszeile(nr2,
                        'Mutter bei Geb.d.Kindes tot ?', errCnt);         //005DB590
                  except
                    //005DB59F -> @DoneExcept.
                  end;
                end;
              end;
            end;
          end;
          //005DB5A9-005DB611: Table1 auf nr2 zurueck, dann FindKey
          //in Table10 (0A4) mit der Nummer der Startperson.
          DataModule2.tblPersonen.FindKey([nr2]);                              //005DB5CB
          if DataModule2.tblEhen2.FindKey([DataModule2.tblPersonenNummer.AsInteger]) then //005DB604
          begin
            //005DB616-005DC212: alle Ehen der Startperson durchlaufen.
            while (not DataModule2.tblEhen2.Eof) and
                  (DataModule2.tblEhen2Nummer.AsInteger = curNr) do
            begin
              //005DB62E-005DB725: Kommas in den Heiratsorten.
              if Pos(',', DataModule2.tblEhen2Hort.AsString) > 0 then
                Plausibilitaetszeile(nr2, ', in k.Heiratsort', errCnt); //005DB66D
              if Pos(',', DataModule2.tblEhen2Saort.AsString) > 0 then
                Plausibilitaetszeile(nr2, ', in s.Heiratsort', errCnt); //005DB6C9
              if Pos(',', DataModule2.tblEhen2Schort.AsString) > 0 then
                Plausibilitaetszeile(nr2, ', in Scheidungsort', errCnt); //005DB725
              //005DB72A-005DBAC6: Geburtsjahr (55C) gegen die drei
              //Heiratsjahre (3C4/3D8/3F0). Meldung, wenn
              //Heiratsjahr - Geburtsjahr <= 11 ($0B), also sehr jung
              //geheiratet wurde.
              if (Trim(DataModule2.tblPersonenGebjahr.AsString) <> '') and
                 (Trim(DataModule2.tblEhen2Hjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.tblEhen2Hjahr.AsString)) -
                  StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString)) <= 11) then //005DB7DF
                Plausibilitaetszeile(nr2,
                  'Geburts-/k.Heirats-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DB80C
              if (Trim(DataModule2.tblPersonenGebjahr.AsString) <> '') and
                 (Trim(DataModule2.tblEhen2Sajahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.tblEhen2Sajahr.AsString)) -
                  StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString)) <= 11) then //005DB8C6
                Plausibilitaetszeile(nr2,
                  'Geburts-/st.Heirats-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DB8F3
              if (Trim(DataModule2.tblPersonenGebjahr.AsString) <> '') and
                 (Trim(DataModule2.tblEhen2Schjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.tblEhen2Schjahr.AsString)) -
                  StrToInt(Trim(DataModule2.tblPersonenGebjahr.AsString)) <= 11) then //005DB9AD
                Plausibilitaetszeile(nr2,
                  'Geburts-/Scheidungs-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DB9DA
              //005DB9DF-005DBC8F: Taufjahr (56C) gegen dieselben
              //drei Heiratsjahre, identische 11-Jahres-Schwelle.
              if (Trim(DataModule2.tblPersonenTaufjahr.AsString) <> '') and
                 (Trim(DataModule2.tblEhen2Hjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.tblEhen2Hjahr.AsString)) -
                  StrToInt(Trim(DataModule2.tblPersonenTaufjahr.AsString)) <= 11) then //005DBA91
                Plausibilitaetszeile(nr2,
                  'Tauf-/k.Heirats-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DBAC1
              if (Trim(DataModule2.tblPersonenTaufjahr.AsString) <> '') and
                 (Trim(DataModule2.tblEhen2Sajahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.tblEhen2Sajahr.AsString)) -
                  StrToInt(Trim(DataModule2.tblPersonenTaufjahr.AsString)) <= 11) then //005DBB78
                Plausibilitaetszeile(nr2,
                  'Tauf-/st.Heirats-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DBBA8
              if (Trim(DataModule2.tblPersonenTaufjahr.AsString) <> '') and
                 (Trim(DataModule2.tblEhen2Schjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.tblEhen2Schjahr.AsString)) -
                  StrToInt(Trim(DataModule2.tblPersonenTaufjahr.AsString)) <= 11) then //005DBC5F
                Plausibilitaetszeile(nr2,
                  'Tauf-/Scheidungs-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DBC8F
              //005DBCA1-005DBF3B: Heiratsjahre gegen Sterbejahr
              //(584). jns (005DBD46 u.a.) ueberspringt, d.h. Meldung
              //bei Sterbejahr < Heiratsjahr (Heirat nach dem Tod).
              if (Trim(DataModule2.tblPersonenStjahr.AsString) <> '') and
                 (Trim(DataModule2.tblEhen2Hjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.tblPersonenStjahr.AsString)) -
                  StrToInt(Trim(DataModule2.tblEhen2Hjahr.AsString)) < 0) then //005DBD46
                Plausibilitaetszeile(nr2,
                  'k.Heirats-/Sterbe-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DBD73
              if (Trim(DataModule2.tblPersonenStjahr.AsString) <> '') and
                 (Trim(DataModule2.tblEhen2Sajahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.tblPersonenStjahr.AsString)) -
                  StrToInt(Trim(DataModule2.tblEhen2Sajahr.AsString)) < 0) then //005DBE28
                Plausibilitaetszeile(nr2,
                  'st.Heirats-/Sterbe-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DBE57
              if (Trim(DataModule2.tblPersonenStjahr.AsString) <> '') and
                 (Trim(DataModule2.tblEhen2Schjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.tblPersonenStjahr.AsString)) -
                  StrToInt(Trim(DataModule2.tblEhen2Schjahr.AsString)) < 0) then //005DBF0C
                Plausibilitaetszeile(nr2,
                  'Scheidungs-/Sterbe-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DBF3B
              //005DBF4D-005DC1E7: Heiratsjahre gegen Bestattungsjahr
              //(598), derselbe Vergleich wie bei Sterbejahr.
              if (Trim(DataModule2.tblPersonenBegjahr.AsString) <> '') and
                 (Trim(DataModule2.tblEhen2Hjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.tblPersonenBegjahr.AsString)) -
                  StrToInt(Trim(DataModule2.tblEhen2Hjahr.AsString)) < 0) then //005DBFF0
                Plausibilitaetszeile(nr2,
                  'k.Heirats-/Bestatt.-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DC01F
              if (Trim(DataModule2.tblPersonenBegjahr.AsString) <> '') and
                 (Trim(DataModule2.tblEhen2Sajahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.tblPersonenBegjahr.AsString)) -
                  StrToInt(Trim(DataModule2.tblEhen2Sajahr.AsString)) < 0) then //005DC0D4
                Plausibilitaetszeile(nr2,
                  'st.Heirats-/Bestatt.-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DC103
              if (Trim(DataModule2.tblPersonenBegjahr.AsString) <> '') and
                 (Trim(DataModule2.tblEhen2Schjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.tblPersonenBegjahr.AsString)) -
                  StrToInt(Trim(DataModule2.tblEhen2Schjahr.AsString)) < 0) then //005DC1B8
                Plausibilitaetszeile(nr2,
                  'Scheidungs-/Bestatt.-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DC1E7
              DataModule2.tblEhen2.Next;                                   //005DC1F9
            end;
          end;
        except
          //005DC23E-005DC26E: jeder StrToInt-Fehler in den
          //Datumspruefungen wird hier abgefangen und als Zeile
          //'Schreibfehler in Datum o.ä.' protokolliert.
          Plausibilitaetszeile(DataModule2.tblPersonenNummer.AsInteger,
            'Schreibfehler in Datum o.' + #228 + '.', errCnt);             //005DC269
        end;
        //005DC273-005DC2CD: Satz wiederherstellen, weiterzaehlen und
        //die Schleife nur verlassen, wenn Table1 am Ende ist.
        DataModule2.tblPersonen.FindKey([curNr]);                            //005DC295
        DataModule2.tblPersonen.Next;                                        //005DC2A4
        if DataModule2.tblPersonen.Eof then
          Break;                                                        //005DC2BA
      end;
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
    DataModule2.tblPersonen.FindKey([nr]);                                   //005DC385
    anzeigen;                                                           //005DC38D
  finally
    //005DC39F-005DC410: aeusserer Frame raeumt nur verwaltete Slots
    //(@LStrArrayClr([ebp-400],63)/([ebp-270],60)/([ebp-0E8],3)/
    //([ebp-0DC],12)/([ebp-8C],1C), @LStrClr([ebp-270])/([ebp-274])/
    //([ebp-0EC])) - gemaess KONVENTION als leerer finally dokumentiert.
    //Handler 005DC411 -> @HandleFinally, Resume 005DC416 -> 005DC39F,
    //Epilog 005DC418-005DC41E.
  end;
end;

procedure TForm1.DBNavigator1Click(Sender: TObject);
begin
  { A new person can only be entered when a person is selected. }
  if DataModule2.tblPersonenNummer.AsInteger > 0 then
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
  DataModule2.tblPersonen.IndexName := '';
  DataModule2.tblEhen.IndexName := 'num';
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  speich1;

  BearbeitenFrame.cmbWert4.Text := '';
  BearbeitenFrame.cmbWert6.Text := '';
  BearbeitenFrame.cmbWert7.Text := '';
  BearbeitenFrame.cmbWert8.Text := '';
  BearbeitenFrame.cmbWert9.Text := '';
  DetailsFrame.cmbWert11.Text := '';
  DetailsFrame.cmbWert12.Text := '';
  DetailsFrame.cmbWert13.Text := '';
  DetailsFrame.cmbWert14.Text := '';
  DetailsFrame.cmbWert15.Text := '';

  DataModule2.tblPersonen.Append;
  DataModule2.tblPersonenLebt.AsString := 'n';
  DataModule2.tblPersonenQuelleg.AsString := '';
  DataModule2.tblPersonenQuellet.AsString := '';
  DataModule2.tblPersonenQuelles.AsString := '';
  DataModule2.tblPersonenQuelleb.AsString := '';
  DataModule2.tblPersonenQuelle.AsString := '';
  BearbeitenFrame.dbcLebt.Checked := False;
  BearbeitenFrame.edtName.Text := '';
  BearbeitenFrame.edtVorname.Text := '';
  BearbeitenFrame.lblWert22.Caption := '';
  BearbeitenFrame.lblWert23.Caption := '';
  BearbeitenFrame.lblWert24.Caption := '';
  BearbeitenFrame.lblWert25.Caption := '';
  BearbeitenFrame.lblWert6.Caption := '';
  BearbeitenFrame.lblWert7.Caption := '';
  BearbeitenFrame.imgPersonenbild.Picture := nil;

  BearbeitenFrame.VerbindungsSprungdaten.Leeren;
  BearbeitenFrame.KinderSprungdaten.Leeren;
  BearbeitenFrame.KindBeziehungen.Leeren;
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
begin
  { A record that was newly created and that has no name at all is
    removed again. The original only looks at the records that are in the
    state dsEdit or dsInsert (the state of the table is at offset 0x9D). }
  if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
    if Trim(DataModule2.tblPersonenName.AsString) = '' then
      if Trim(DataModule2.tblPersonenVornamen.AsString) = '' then
      begin
        DataModule2.tblPersonen.Post;
        DataModule2.tblPersonen.Delete;
        Exit;
      end;

  { The number of the person has to be unique; the number is looked for
    in the table of the persons. Only a record that has just been created
    (state dsInsert) is checked. }
  if DataModule2.tblPersonen.State = dsInsert then
    if DataModule2.tblPersonen2.FindKey([DataModule2.tblPersonenNummer.AsInteger]) then
    begin
      ShowMessage('Datensatz kann nicht gespeichert werden (Indexfehler: ' +
                  IntToStr(DataModule2.tblPersonen.Recno) + ').');
      { The original compares the number of the record with the text
        '41260' here; both branches of the comparison do nothing. }
    end
    else
      DataModule2.tblPersonen.Post;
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
  Session.NetFileDir := gDatenPfad;
end;

procedure TForm1.InitialisiereTitelUndHilfe;
var
  OsVersion: TOsVersionInfo;
begin
  { The title and the help file depend on the Windows version: from Windows
    2000 on the program uses the compiled help file, before that the old
    help file. On a system that does not know GetVersionEx at all the
    except branch sets a blank help file. }
  try
    OsVersion.dwOSVersionInfoSize := SizeOf(OsVersion);
    GetVersionEx(OsVersion);
    if OsVersion.dwMajorVersion >= 6 then
    begin
      Application.Title := 'AHNENWIN 5.1';
      Application.HelpFile := gDatenPfad + 'AHNWIN50.chm';
    end
    else
    begin
      Application.Title := 'AHNENWIN 5.1';
      Application.HelpFile := gDatenPfad + 'AHNWIN51.HLP';
    end;
  except
    Application.Title := 'AHNENWIN 5.1';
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
  if not DirectoryExists(gDatenPfad + 'Bilder') then
    if not CreateDir(gDatenPfad + 'Bilder') then
      raise Exception.Create('Verzeichnis Bilder kann nicht erstellt werden');

  BearbeitenFrame.updWert1.Visible := False;
end;

procedure TForm1.InitialisiereBdeAliasUndDatenmodul;
var
  BdeAliasPfad: string;
begin
  { The BDE is configured for the directory of the data: the tables are
    found through the standard alias "PARADOX". The configuration mode
    cfmSession (the value 4 of the listing) keeps the alias for the
    session only.

    B3.3: the original takes the directory of the program file, the
    reconstruction the explicitly resolved data directory. Registering
    that directory instead of '.' makes the tables independent of the
    process working directory. The original shared alias name is a single
    space.

    Paradox rejects very long alias paths: a 210-character data path was
    reported as "Pfad nicht gefunden" at table open time, while a
    51-character path worked and stayed readable after a CWD change.
    B3.4: for long directories the original relative '.' is the only
    BDE-compatible alias left; a probe confirmed that '.' is resolved
    against the process CWD, not against NetFileDir. Therefore this single
    place still sets the CWD to the data directory for paths over 120
    characters. For normal paths the program is fully CWD-independent. }
  gModus := 'crea';
  BdeAliasPfad := ' ';
  Session.ConfigMode := [cfmSession];
  if Length(gDatenPfad) <= 120 then
    Session.AddStandardAlias(BdeAliasPfad, gDatenPfad, 'PARADOX')
  else
  begin
    Session.AddStandardAlias(BdeAliasPfad, '.', 'PARADOX');
    SetCurrentDir(gDatenPfad);  // B3.4: BDE-Langpfad-Fallback, einziger CWD-Wechsel im Start
  end;
  { DataModule2 is created by the DPR before this form is constructed so
    the form resource's DataSource references can be streamed. Retain this
    guard for tests that construct TForm1 directly. }
  if DataModule2 = nil then
    Application.CreateForm(TDataModule2, DataModule2);

  alineu(' ');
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
  i: Integer;
begin
  { The form is scaled to the screen, and the row height and the column
    widths of the five month grids are taken from the height of the edit
    field. The listing multiplies the column widths with the factor 1.0;
    the value is kept as it is. }
  Scaled := True;
  Faktor := 1.0;

  BearbeitenFrame.grdVerbindungen.DefaultRowHeight := BearbeitenFrame.dbeVornamen.Height - 2;
  for i := 0 to 5 do
    BearbeitenFrame.grdVerbindungen.ColWidths[i] := Round(BearbeitenFrame.grdVerbindungen.ColWidths[i] * Faktor);

  BearbeitenFrame.grdKinder.DefaultRowHeight := BearbeitenFrame.dbeVornamen.Height - 2;
  for i := 0 to 5 do
    BearbeitenFrame.grdKinder.ColWidths[i] := Round(BearbeitenFrame.grdKinder.ColWidths[i] * Faktor);

  EheFrame.grdPartner.DefaultRowHeight := BearbeitenFrame.dbeVornamen.Height - 2;
  for i := 0 to 4 do
    EheFrame.grdPartner.ColWidths[i] := Round(EheFrame.grdPartner.ColWidths[i] * Faktor);

  { Schritt 6: Geometrie des Geschwister-Frames wird ueber die Kette
    gemeldet; die Sicht skaliert und setzt die Zeilenhoehe selbst. }
  MeldeGeschwisterZeilenhoehe(BearbeitenFrame.dbeVornamen.Height - 2);
  MeldeGeschwisterSkalieren(Faktor);

  BearbeitenFrame.grdListe.DefaultRowHeight := BearbeitenFrame.dbeVornamen.Height - 2;
  for i := 0 to 3 do
    BearbeitenFrame.grdListe.ColWidths[i] := Round(BearbeitenFrame.grdListe.ColWidths[i] * Faktor);

  { The password of the Paradox tables. It stays at the original position
    between the grids and the edit fields. }
  Session.AddPassword('hheerrii');

  { The five edit fields for the unused import are put behind. }
  BearbeitenFrame.edtWert3.SendToBack;
  BearbeitenFrame.edtWert7.SendToBack;
  BearbeitenFrame.edtWert11.SendToBack;
  BearbeitenFrame.edtWert12.SendToBack;
  BearbeitenFrame.edtWert16.SendToBack;
end;

procedure TForm1.LadeVersionsdaten;
var
  h: Integer;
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
  h := FileOpen(ExtractFilePath(ParamStr(0)) + 'AHNWIN51.exe', 64);
  if h >= 0 then
  begin
    gObjWert12 := FileDateToDateTime(FileGetDate(h));
    FileClose(h);
  end
  else
    gObjWert12 := 0;

  h := FileOpen(gDatenPfad + 'AWD.DB', 64);
  if h >= 0 then
  begin
    gObjWert1 := FileDateToDateTime(FileGetDate(h));
    FileClose(h);
  end
  else
    gObjWert1 := 0;
end;

procedure TForm1.OeffneTabellen;
begin
  Application.ShowHint := True;

  { The tables of the database are opened. Table1 and Table5 are opened
    exclusively for a moment, so that the maximum number of the persons
    can be read. }
  DataModule2.tblPersonen.Exclusive := True;
  DataModule2.tblPersonen.Exclusive := False;
  try
    DataModule2.tblPersonen.Open;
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
              #13#10 + '  AHNWIN51.exe <Verzeichnis>' + #13#10 + #13#10 +
              E.Message),
        'AHNENWIN 5.1', MB_OK or MB_ICONERROR);
      Halt(1);
    end;
  end;
  DataModule2.tblPersonen.IndexName := '';
  DataModule2.tblPersonen.Last;
  gIntWert16 := DataModule2.tblPersonenNummer.AsInteger + 1;
  DataModule2.tblPersonen.First;

  DataModule2.tblOrtAbkuerzungen.Open;
  DataModule2.tblPersonen2.Open;
  DataModule2.tblPersonen2.IndexName := '';
  DataModule2.tblNummernReserve.Open;
  DataModule2.tblNummernReserve.IndexName := '';

  DataModule2.tblEhen.Exclusive := True;
  DataModule2.tblEhen.Exclusive := False;
  DataModule2.tblEhen.Open;
  DataModule2.tblEhen.IndexName := 'num';
  DataModule2.tblPersonen3.Open;
  DataModule2.tblPersonen3.IndexName := '';
  DataModule2.tblPersonen4.Open;
  DataModule2.tblPersonen4.IndexName := 'vat';
  DataModule2.tblPersonen5.Open;
  DataModule2.tblPersonen5.IndexName := '';
  DataModule2.tblPersonen6.Open;
  DataModule2.tblPersonen6.IndexName := '';
  DataModule2.tblEhen2.Open;
  DataModule2.tblEhen2.IndexName := '';
  DataModule2.tblNamenstage.Open;
  DataModule2.tblNamenstage.IndexName := '';
end;

procedure TForm1.FuelleAuswahllisten;
begin
  { The name list fills two of the combo boxes. }
  DataModule2.tblNachnamen.Exclusive := True;
  DataModule2.tblNachnamen.Exclusive := False;
  DataModule2.tblNachnamen.Open;
  BearbeitenFrame.cmbWert4.Clear;
  DetailsFrame.cmbWert10.Clear;
  DataModule2.tblNachnamen.First;
  while not DataModule2.tblNachnamen.Eof do
  begin
    BearbeitenFrame.cmbWert4.Items.Add(DataModule2.tblNachnamenName.AsString);
    DetailsFrame.cmbWert10.Items.Add(DataModule2.tblNachnamenName.AsString);
    DataModule2.tblNachnamen.Next;
  end;

  { The places fill the remaining combo boxes - but only when they are not
    filled already. }
  DataModule2.tblOrte.Open;
  DataModule2.tblOrte.First;
  if BearbeitenFrame.cmbWert6.Items.Count < 2 then
  begin
    BearbeitenFrame.cmbWert6.Clear;
    DetailsFrame.cmbWert1.Clear;
    DetailsFrame.cmbWert2.Clear;
    DetailsFrame.cmbWert3.Clear;
    BearbeitenFrame.cmbWert7.Clear;
    BearbeitenFrame.cmbWert8.Clear;
    BearbeitenFrame.cmbWert9.Clear;
    DetailsFrame.cmbWert16.Clear;
    DetailsFrame.cmbWert17.Clear;
    DetailsFrame.cmbWert18.Clear;
    DetailsFrame.cmbWert19.Clear;
    EheFrame.cmbWert20.Clear;
    EheFrame.cmbWert21.Clear;
    EheFrame.cmbWert22.Clear;
    EheFrame.cmbWert23.Clear;
    EheFrame.cmbWert24.Clear;
    EheFrame.cmbWert25.Clear;
    DataModule2.tblOrte.First;
    while not DataModule2.tblOrte.Eof do
    begin
      BearbeitenFrame.cmbWert6.Items.Add(DataModule2.tblOrteOrt.AsString);
      DetailsFrame.cmbWert1.Items.Add(DataModule2.tblOrteOrt.AsString);
      DetailsFrame.cmbWert2.Items.Add(DataModule2.tblOrteOrt.AsString);
      DetailsFrame.cmbWert3.Items.Add(DataModule2.tblOrteOrt.AsString);
      BearbeitenFrame.cmbWert7.Items.Add(DataModule2.tblOrteOrt.AsString);
      BearbeitenFrame.cmbWert8.Items.Add(DataModule2.tblOrteOrt.AsString);
      BearbeitenFrame.cmbWert9.Items.Add(DataModule2.tblOrteOrt.AsString);
      DetailsFrame.cmbWert16.Items.Add(DataModule2.tblOrteOrt.AsString);
      DetailsFrame.cmbWert17.Items.Add(DataModule2.tblOrteOrt.AsString);
      DetailsFrame.cmbWert18.Items.Add(DataModule2.tblOrteOrt.AsString);
      DetailsFrame.cmbWert19.Items.Add(DataModule2.tblOrteOrt.AsString);
      EheFrame.cmbWert20.Items.Add(DataModule2.tblOrteOrt.AsString);
      EheFrame.cmbWert21.Items.Add(DataModule2.tblOrteOrt.AsString);
      EheFrame.cmbWert22.Items.Add(DataModule2.tblOrteOrt.AsString);
      DetailsFrame.cmbWert11.Items.Add(DataModule2.tblOrteOrt.AsString);
      DetailsFrame.cmbWert12.Items.Add(DataModule2.tblOrteOrt.AsString);
      DetailsFrame.cmbWert13.Items.Add(DataModule2.tblOrteOrt.AsString);
      DetailsFrame.cmbWert14.Items.Add(DataModule2.tblOrteOrt.AsString);
      DetailsFrame.cmbWert15.Items.Add(DataModule2.tblOrteOrt.AsString);
      EheFrame.cmbWert23.Items.Add(DataModule2.tblOrteOrt.AsString);
      EheFrame.cmbWert24.Items.Add(DataModule2.tblOrteOrt.AsString);
      EheFrame.cmbWert25.Items.Add(DataModule2.tblOrteOrt.AsString);
      DataModule2.tblOrte.Next;
    end;
  end;

  { The sources of the current person are shown in the combo boxes. }
  DataModule2.tblHofnamen.Open;
  DataModule2.tblHofnamen.First;
  DetailsFrame.cmbWert12.Text := DataModule2.tblPersonenQuellet.AsString;
  DetailsFrame.cmbWert13.Text := DataModule2.tblPersonenQuelles.AsString;
  DetailsFrame.cmbWert14.Text := DataModule2.tblPersonenQuelleb.AsString;
  DetailsFrame.cmbWert15.Text := DataModule2.tblPersonenQuelle.AsString;
end;

procedure TForm1.FinalisiereOberflaeche;
begin
  { The fifth grid is only used while the calendar is shown. }
  BearbeitenFrame.grdListe.Visible := False;

  { One entry of the menu is removed. }
  mnuDatei.Items[3].Items[5].Visible := False;

  { The splash screen is closed. The original closes it without a check -
    the program file always creates the splash screen before the main form.
    The check keeps the program from running into an access violation when
    the main form is created on its own (TCustomForm.Close reads the field
    FFormState of the splash screen). }
  if Form8 <> nil then
    Form8.Close;
end;

procedure TForm1.LadeEinstellungen;
begin
  { par.cfg uses the original 33-byte string[32] record, not the larger
    reconstruction global string[50]. Empty/truncated files keep the DFM
    caption as a safe fallback. }
  gStrWert15 := LadeFenstertitel(gDatenPfad + 'par.cfg', Caption);
  Caption := gStrWert15;
  Application.Title := gStrWert15;
end;

procedure TForm1.SetzeBearbeitungsmodus;
begin
  DataModule2.tblPersonen.Edit;
  DataModule2.tblEhen.Edit;
end;

destructor TForm1.Destroy;
begin
  { Die eigenen Komponenten zuerst freigeben: alle Frames bestellen ihre
    ViewModels von den Aktionslisten ab, und die ViewModels bestellen sich
    hier von den Host-Listen ab. Erst danach duerfen die Listen verschwinden. }
  inherited Destroy;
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

procedure TForm1.FormCreate(Sender: TObject);
begin
  { B4.1: the original OnCreate is kept as a list of named steps. The call
    order is identical to the accepted E3 version - no initialization,
    printer check, exception or table-open was moved relative to another.
    Comments: BDE/Datenanbindung, UI and Einstellungen mark the role. }
  InitialisiereDatenpfadUndBdeSitzung;   { BDE/Datenanbindung }
  InitialisiereTitelUndHilfe;            { UI }
  InitialisiereBildschirmUndBilderordner;{ UI }
  InitialisiereBdeAliasUndDatenmodul;    { BDE/Datenanbindung }
  VerdrahtePersonenFrames;              { UI, lokale Personen-DataSources }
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
  VerdrahteEheFrame;                     { UI, Partner-Gitter des Ehe-Tabs }
  VerdrahteTextFrame;                    { UI, BDE-Datenbindung des Text-Frames }
  VerdrahteSucheFrame;                   { UI, BDE-Datenbindung des Such-Frames }
  VerdrahteAuswahlFrame;                 { UI, Inline-Filter des Auswahl-Tabs }
  VerdrahteAdresseFrame;                 { UI, BDE-Datenbindung des Adress-Frames }
  VerdrahteGeschwisterFrame;             { UI, BDE-Datenbindung des Geschwister-Frames }
  VerdrahteGalerieFrame;                 { UI, Ereigniskette der Bildergalerie }
  PruefeDrucker;                         { UI }
  InitialisiereGridsUndEditfelder;       { UI, BDE-Passwort an Originalstelle }
  LadeVersionsdaten;                     { Einstellungen/UI }
  OeffneTabellen;                        { BDE/Datenanbindung }
  FuelleAuswahllisten;                   { Daten -> UI }
  FinalisiereOberflaeche;                { UI }
  LadeEinstellungen;                     { Einstellungen }
  SetzeBearbeitungsmodus;                { Daten }
end;


procedure TForm1.FormClose(sender:tobject;var action:tcloseaction);
var
  i: Integer;
  Dateien: TStringList;
begin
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

  if MessageDlg('AHNENWIN 5.1 beenden ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    VerwirfAktivenPersonenEntwurf;
    if Trim(BearbeitenFrame.dbtNummer.Field.AsString) <> '' then
    begin
      if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      begin
        try
          DataModule2.tblPersonen.Post;
        except
        end;
      end;

      if DataModule2.tblEhen.State in [dsEdit, dsInsert] then
        if (DataModule2.tblEhenNummer.AsInteger > 0) or
           (DataModule2.tblEhenEpnum.AsInteger > 0) then
        begin
          try
            DataModule2.tblEhen.Post;
          except
          end;
        end;

      if DataModule2.tblPersonenNummer.AsInteger > 0 then
        datsich;
    end;

    DataModule2.tblPersonen.Close;
    DataModule2.tblNummernReserve.Close;
    DataModule2.tblEhen.Close;
    DataModule2.tblFokoMitglieder.Close;
    DataModule2.tblBerufe.Close;

    if FileExists(gDatenPfad + 'vorfa.txt') then
      SysUtils.DeleteFile(gDatenPfad + 'vorfa.txt');
    if FileExists(gDatenPfad + 'kn.txt') then
      SysUtils.DeleteFile(gDatenPfad + 'kn.txt');

    { The title of the window is written in the fixed legacy format. }
    gStrWert15 := Copy(Caption, 1, 32);
    SpeichereFenstertitel(gDatenPfad + 'par.cfg', gStrWert15);

    Session.RemoveAllPasswords;
    Application.Terminate;
  end
  else
    action := caNone;
end;

procedure TForm1.ehenanz;
var
  anzahl: Integer;
  i, spalte, zeile: Integer;
  kennung: string;
  zeilen: TEheZeilen;
begin
  { The connections of the person are shown in StringGrid1, their number
    in Label6. A marriage is marked with "o-o" in the last column, a
    marriage year with "K", a separation year with "S". }
  SetLength(zeilen, 0);
  MeldeEheZeilen(zeilen);
  anzahl := DataModule2.tblEhen.RecordCount;
  SetLength(zeilen, anzahl);
  BearbeitenFrame.VerbindungsSprungdaten.Leeren;
  BearbeitenFrame.lblWert6.Caption := TAnzeigeViewModel.VerbindungenText(anzahl);

  if anzahl > 0 then
    BearbeitenFrame.grdVerbindungen.RowCount := anzahl
  else
    BearbeitenFrame.grdVerbindungen.RowCount := 1;

  { The grid is cleared. }
  for spalte := 0 to BearbeitenFrame.grdVerbindungen.ColCount - 1 do
    for zeile := 0 to BearbeitenFrame.grdVerbindungen.RowCount - 1 do
      BearbeitenFrame.grdVerbindungen.Cells[spalte, zeile] := '';

  DataModule2.tblEhen.First;
  for i := 0 to anzahl - 1 do
  begin
    zeilen[i].Nummer := DataModule2.tblEhenEpnum.AsInteger;
    BearbeitenFrame.VerbindungsSprungdaten.Setze(i, zeilen[i].Nummer);
    if DataModule2.tblEhenEpnum.AsInteger > 0 then
    begin
      zeilen[i].Spalte[1] := Format('%6s', [IntToStr(zeilen[i].Nummer)]);
      zeilen[i].Spalte[2] := DataModule2.tblPersonen3Name.AsString + ' ' +
                               DataModule2.tblPersonen3Vornamen.AsString;
      zeilen[i].Spalte[3] := TAnzeigeViewModel.GeburtsMarker(
        DataModule2.tblPersonen3Gebjahr.AsString, DataModule2.tblPersonen3Taufjahr.AsString);
      zeilen[i].Spalte[4] := TAnzeigeViewModel.TodesMarker(
        DataModule2.tblPersonen3Sttag.AsString, DataModule2.tblPersonen3Stmonat.AsString,
        DataModule2.tblPersonen3Stjahr.AsString,
        DataModule2.tblPersonen3Begtag.AsString, DataModule2.tblPersonen3Begmonat.AsString,
        DataModule2.tblPersonen3Begjahr.AsString);
    end;

    { Das Original initialisiert die Kennung mit 'o-o' (6F2D6F03) und
      setzt sie nur bei 'Ehes' auf 'oo' - hier war sie invertiert. }
    kennung := TAnzeigeViewModel.VerbindungsKennung(
      DataModule2.tblEhenVerbind.AsString);
    zeilen[i].Spalte[5] := kennung;

    if Trim(DataModule2.tblEhenSajahr.AsString) <> '' then
      zeilen[i].Spalte[5] := zeilen[i].Spalte[5] + 'S' +
                                DataModule2.tblEhenSajahr.AsString;

    if Trim(DataModule2.tblEhenHjahr.AsString) <> '' then
      if kennung = 'oo' then
        zeilen[i].Spalte[5] := zeilen[i].Spalte[5] + 'K' +
                                  DataModule2.tblEhenHjahr.AsString
      else
        zeilen[i].Spalte[5] := zeilen[i].Spalte[5] + ' ' +
                                  DataModule2.tblEhenHjahr.AsString;

    for spalte := 0 to 5 do
      BearbeitenFrame.grdVerbindungen.Cells[spalte, i] := zeilen[i].Spalte[spalte];
    DataModule2.tblEhen.Next;
  end;

  MeldeEheZeilen(zeilen);
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  { The listing calls Table1Nummer.GetAsInteger and discards the result.
    The value was assigned to a local variable that the compiler removed
    because it was never used. }
  DataModule2.tblPersonenNummer.AsInteger;

  { The factor for the scaling of the display and the number of lines
    that are calculated from it. }
  gGrafikSkala := 1.9;
  gIntWert1 := Round(gGrafikSkala * 6);

  pagWert1.ActivePage := tabBearbeiten;

  { Without persons in the table the entry for a new person is not
    possible. }
  if DataModule2.tblPersonen.RecordCount < 1 then
    neu1.Enabled := False;

  { The tables of the places, of the titles and of the notes are opened
    and positioned on their first record. }
  DataModule2.tblNachnamen.Open;
  DataModule2.tblNachnamen.First;
  DataModule2.tblGedcomQuellenTitel.Open;
  DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
  DataModule2.tblGedcomQuellenTitel.First;
  DataModule2.tblOrte.Open;
  DataModule2.tblOrte.First;

  BearbeitenFrame.pnlAdoptiveltern.Visible := False;

  anzeigen;

  { Beim ersten Anzeigen kann ein synchrones Repaint noch vor dem ersten
    Fenster-Paint liegen. Ein einmaliger UI-Timer zeichnet nach dem Show-Zyklus. }
  if not Assigned(FInitialBearbeitenRedrawTimer) then
  begin
    FInitialBearbeitenRedrawTimer := TTimer.Create(Self);
    FInitialBearbeitenRedrawTimer.Enabled := False;
    FInitialBearbeitenRedrawTimer.Interval := 1;
    FInitialBearbeitenRedrawTimer.OnTimer := InitialBearbeitenRedrawTimerTick;
  end;
  FInitialBearbeitenRedrawTimer.Enabled := True;
end;

procedure TForm1.InitialBearbeitenRedrawTimerTick(Sender: TObject);
begin
  FInitialBearbeitenRedrawTimer.Enabled := False;
  if pagWert1.ActivePage = tabBearbeiten then
    FrameGrafikBeimAktivieren(BearbeitenFrame);
end;

procedure TForm1.schen1Click(Sender: TObject);
var
  nummer: Integer;
  geschlecht: string[1];
begin
  { The person is given away: the record is deleted, the reference in the
    children is removed and the number of the person is written into the
    table of the deleted persons. }
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  speich1;

  nummer := DataModule2.tblPersonenNummer.AsInteger;
  geschlecht := UpperCase(DataModule2.tblPersonenGeschlecht.AsString);

  if MessageDlg('Datensatz l' + #246 + 'schen ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    { All the marriages of the person are removed. The link to the master
      is removed for the time, so that the deletions do not change the
      table of the persons. In Delphi 9 the property DataSource of a table
      cannot be written; MasterSource is the link to the master. }
    DataModule2.tblEhen.First;
    while not DataModule2.tblEhen.Eof do
      DataModule2.tblEhen.Delete;

    DataModule2.tblEhen.MasterSource := nil;
    DataModule2.tblEhen.IndexName := 'ep';
    DataModule2.tblEhen.First;
    if DataModule2.tblEhen.FindKey([nummer]) then
      while DataModule2.tblEhenEpnum.AsInteger = DataModule2.tblPersonenNummer.AsInteger do
      begin
        DataModule2.tblEhen.Delete;
      end;

    DataModule2.tblEhen.IndexName := 'num';
    DataModule2.tblEhen.MasterSource := DataModule2.dscPersonen;

    { The reference of the person in the children is removed: as the father
      or as the mother. }
    if geschlecht = 'M' then
    begin
      DataModule2.tblPersonen.IndexName := 'vat';
      DataModule2.tblPersonen.First;
      if DataModule2.tblPersonen.FindKey([nummer]) then
        while DataModule2.tblPersonenVater.AsInteger = nummer do
        begin
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenVater.AsInteger := 0;
          if not DataModule2.tblPersonen.FindKey([nummer]) then
            Break;
          if DataModule2.tblPersonen.Eof then
            Break;
        end;
    end
    else if geschlecht = 'W' then
    begin
      DataModule2.tblPersonen.IndexName := 'mut';
      DataModule2.tblPersonen.First;
      if DataModule2.tblPersonen.FindKey([nummer]) then
        while DataModule2.tblPersonenMutter.AsInteger = nummer do
        begin
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenMutter.AsInteger := 0;
          if not DataModule2.tblPersonen.FindKey([nummer]) then
            Break;
          if DataModule2.tblPersonen.Eof then
            Break;
        end;
    end;

    DataModule2.tblPersonen.IndexName := '';

    { The number of the person is kept in the table of the deleted persons. }
    if not DataModule2.tblNummernReserve.FindKey([nummer]) then
    begin
      DataModule2.tblNummernReserve.Append;
      DataModule2.tblNummernReserveNum.AsInteger := nummer;
      DataModule2.tblNummernReserve.Post;
    end;

    DataModule2.tblPersonen.FindKey([nummer]);
    DataModule2.tblPersonen.Delete;
    anzeigen;
  end;

  DataModule2.tblPersonen6.Open;
  DataModule2.tblPersonen6.Refresh;
  DataModule2.tblPersonen5.Open;
  DataModule2.tblPersonen5.Refresh;
  DataModule2.tblPersonen7.Open;
  DataModule2.tblPersonen7.Refresh;
end;

procedure TForm1.DBNavigator1BeforeAction(Sender: TObject; Button: TNavigateBtn);
begin
  { the data is saved before the navigator acts. }
  speich1;
end;


procedure TForm1.DBGrid1DblClick(Sender: TObject);
begin
  { Adresskompatibler Legacy-Wrapper (005E2C2C). }
  AuswahlPersonOeffnen(Self, DataModule2.tblPersonen6Nummer.AsInteger);
end;

{ Calculates the age of a person at the date of the wedding from the
  dates of birth, of baptism and of the wedding.

  The original program has a local function for this at the address
  005D3A70. It takes the nine parts of the three dates, writes its
  result into the first parameter and returns it as well.

  If the year of birth is not known, the date of baptism is used
  instead. If the dates cannot be read, the difference of the years is
  used and marked with "ca.". }
procedure altersberechnung(gebtag, gebmonat, gebjahr: string; var ergebnis: string;
  stjahr, stmonat, sttag, taufjahr, taufmonat, tauftag: string);
begin
  { B4.2: der StringBuffer bleibt an der Originalstelle, die fachliche
    Berechnung liegt im ViewModel (und dort im Service AHNHelpers). }
  ergebnis := TAnzeigeViewModel.PersonenAlter(gebtag, gebmonat, gebjahr,
    stjahr, stmonat, sttag, taufjahr, taufmonat, tauftag);
end;

procedure TForm1.SetzeAuswahlAktionen;
begin
  { 005D42EC/005D42FC: neue Person und Familienblatt nur bei Auswahl. }
  neu1.Enabled := False;
  schen1.Enabled := False;
  if TAnzeigeViewModel.IstPersonAusgewaehlt(DataModule2.tblPersonenNummer.AsInteger) then
  begin
    neu1.Enabled := True;
    schen1.Enabled := True;
  end;
end;

procedure TForm1.MerkePersonennummer;
begin
  { The number of the person is kept, the table is put on the last
    record to get the highest number and afterwards back to the person. }
  FAnzeigeNummer := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblPersonen.IndexName := '';
  DataModule2.tblPersonen.Last;
  gIntWert120 := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblPersonen.First;
  DataModule2.tblPersonen.FindKey([FAnzeigeNummer]);
end;

procedure TForm1.ZeigePersonenkopf;
begin
  { The data of the person is shown in the fields of the form. }
  BearbeitenFrame.cmbWert6.Text := DataModule2.tblPersonenGebort.AsString;
  BearbeitenFrame.cmbWert7.Text := DataModule2.tblPersonenTaufort.AsString;
  BearbeitenFrame.cmbWert8.Text := DataModule2.tblPersonenStort.AsString;
  BearbeitenFrame.cmbWert9.Text := DataModule2.tblPersonenBegort.AsString;
  BearbeitenFrame.cmbWert4.Text := DataModule2.tblPersonenName.AsString;
  DetailsFrame.cmbWert11.Text := DataModule2.tblPersonenQuelle.AsString;
  DetailsFrame.cmbWert12.Text := DataModule2.tblPersonenQuelleg.AsString;
  DetailsFrame.cmbWert13.Text := DataModule2.tblPersonenQuellet.AsString;
  DetailsFrame.cmbWert14.Text := DataModule2.tblPersonenQuelles.AsString;
  DetailsFrame.cmbWert15.Text := DataModule2.tblPersonenQuelleb.AsString;
  AdresseFrame.cmbAdressort.Text := DataModule2.tblPersonenOrt.AsString;
end;

procedure TForm1.ZeigeFamilienbezuege;
begin
  { Model liest die Beziehungen, ViewModel bereitet die Texte auf. }
  ehenanz;
  kinderanz;
  eltanz;

  { The pictures of the person are taken from the tables of the places
    and of the titles. }
  DataModule2.tblPersonen4.Open;
  AktualisiereFamilienmenues;

  { A comment of the person is marked with a "T". }
  BearbeitenFrame.lblWert20.Caption := TAnzeigeViewModel.KommentarMarker(
    DataModule2.tblPersonenKommentar.AsString);
end;

procedure TForm1.ZeigePersonenbild;
var
  faktor: Extended;
  art: TBildArt;
  idx: Integer;
begin
  BearbeitenFrame.imgPersonenbild.Picture.Graphic := nil;
  BearbeitenFrame.updWert1.Visible := False;

  { The picture of the person has the name of the number of the person
    and a letter, for example "bilder\b1a.jpg".
    BEWUSSTE ABWEICHUNG (Restplan.md): das Original setzt gDatenPfad
    hier auf ExtractFilePath(ParamStr(0)) (005D4E57-005D4E78) und
    verliert damit das Datenverzeichnis aus der Ini. Wir behalten
    gDatenPfad bei, damit die Bilder aus dem Datenverzeichnis kommen.
    B4.3: Suche und Namensbildung liegen im Service, die Aufbereitung im
    ViewModel; die View setzt nur noch die Controls. }
  idx := gIntWert129;
  art := TAnzeigeViewModel.PersonenbildArt(gDatenPfad, FAnzeigeNummer,
    idx, gStrWert12, gStrWert14);
  gIntWert129 := idx;

  if art = baJpg then begin
    BearbeitenFrame.updWert1.Visible := True;
    BearbeitenFrame.imgPersonenbild.Picture.LoadFromFile(gStrWert12);
    { The picture keeps its proportions, the height of the field is
      given. }
    if BearbeitenFrame.imgPersonenbild.Picture.Graphic is TJPEGImage then begin
      { fdivrp des Originals rechnet Image1.Height / Graphic.Height. }
      faktor := BearbeitenFrame.imgPersonenbild.Height / BearbeitenFrame.imgPersonenbild.Picture.Graphic.Height;
      BearbeitenFrame.imgPersonenbild.Width := Round(BearbeitenFrame.imgPersonenbild.Picture.Graphic.Width * faktor);
    end;
  end else if art = baBmp then begin
    BearbeitenFrame.imgPersonenbild.Picture.LoadFromFile(gStrWert14);
    BearbeitenFrame.updWert1.Visible := True;
  end;
end;

procedure TForm1.ZeigeWochentage;
begin
  wt33;
  wt34;
  wt35;
  wt36;
end;

procedure TForm1.ZeigePersonenalter;
var
  s: string;
begin
  { The age of the person at the wedding is calculated and written into
    the field of the table. Die Berechnung liegt im ViewModel/Service. }
  DataModule2.tblPersonen.Edit;
  s := '';
  altersberechnung(
    DataModule2.tblPersonenGebtag.AsString,
    DataModule2.tblPersonenGebmonat.AsString,
    DataModule2.tblPersonenGebjahr.AsString,
    s,
    DataModule2.tblPersonenStjahr.AsString,
    DataModule2.tblPersonenStmonat.AsString,
    DataModule2.tblPersonenSttag.AsString,
    DataModule2.tblPersonenTaufjahr.AsString,
    DataModule2.tblPersonenTaufmonat.AsString,
    DataModule2.tblPersonenTauftag.AsString);
  DataModule2.tblPersonenAlter.AsString := s;
  DataModule2.tblPersonen.Post;
end;

procedure TForm1.FinalisierePersonenanzeige;
begin
  try
    if pagWert1.ActivePage = tabBearbeiten then
      BearbeitenFrame.dbeVornamen.SetFocus;
  except
  end;
  try
    if pagWert1.ActivePage = tabWert7 then
       SucheFrame.FokussiereSuchtreffer;
  except
  end;

  if gJahresFilter > 1 then
    BearbeitenFrame.dbtNummer.Color := $00FFFF;

  DataModule2.tblBerufe.Open;

  BearbeitenFrame.edtWert3.Text := BearbeitenFrame.cmbWert4.Text;
  BearbeitenFrame.edtWert7.Text := BearbeitenFrame.cmbWert6.Text;
  BearbeitenFrame.edtWert11.Text := BearbeitenFrame.cmbWert7.Text;
  BearbeitenFrame.edtWert12.Text := BearbeitenFrame.cmbWert8.Text;
  BearbeitenFrame.edtWert16.Text := BearbeitenFrame.cmbWert9.Text;

  DataModule2.tblPersonen.Edit;
  DataModule2.tblEhen.Edit;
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
  ZeigePersonenalter;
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
  I, Treffer: Integer;
  Hinweis: string;
  Mausnachricht: TMessage;
begin
  Hinweis := '';
  Treffer := pagWert1.IndexOfTabAt(X, Y);
  if Treffer >= 0 then
    for I := 0 to pagWert1.PageCount - 1 do
      if pagWert1.Pages[I].TabVisible and
        (pagWert1.Pages[I].TabIndex = Treffer) then
      begin
        Hinweis := RegisterHinweis(pagWert1.Pages[I]);
        Break;
      end;
  if Hinweis = pagWert1.Hint then
    Exit;
  Application.CancelHint;
  pagWert1.Hint := Hinweis;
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
  { The return key is passed on to the form. }
  if Key = #13 then
  begin
    Key := #0;
    PostMessage(Handle, WM_KEYDOWN, VK_RETURN, 0);
  end;
end;

procedure TForm1.tabTextEnter(Sender: TObject);
begin
  { Der Frame bereitet die Rohdaten synchron fuer sein Label auf. }
  TextFrame.ZeigeTitel(DataModule2.tblPersonenName.AsString,
    DataModule2.tblPersonenVornamen.AsString, DataModule2.tblPersonenGebjahr.AsString,
    DataModule2.tblPersonenTaufjahr.AsString, DataModule2.tblPersonenStjahr.AsString,
    DataModule2.tblPersonenBegjahr.AsString);
  FrameGrafikBeimAktivieren(TextFrame);
end;

procedure TForm1.IDslschen1Click(Sender: TObject);
var
  i: Integer;
  nummer: Integer;
begin
  { All the IDs of the persons are removed. }
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  speich1;
  if DataModule2.tblPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;

  if MessageDlg('Alle IDs l' + #246 + 'schen ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    i := 1;
    BearbeitenFrame.lblWert19.Caption := 'IDs l' + #246 + 'schen      ';
    lab18ein;

    nummer := DataModule2.tblPersonenNummer.AsInteger;
    DataModule2.tblPersonen.IndexName := '';
    tabdisab;
    DataModule2.tblPersonen.First;
    while not DataModule2.tblPersonen.Eof do
    begin
      BearbeitenFrame.lblWert18.Caption := IntToStr(i);
      BearbeitenFrame.lblWert18.Refresh;
      Inc(i);
      DataModule2.tblPersonen.Edit;
      DataModule2.tblPersonenIDNR.AsString := '';
      try
        DataModule2.tblPersonen.Post;
      except
      end;
      DataModule2.tblPersonen.Next;
    end;

    BearbeitenFrame.lblWert18.Visible := False;
    BearbeitenFrame.lblWert19.Visible := False;
    DataModule2.tblPersonen.FindKey([nummer]);
    tabenab;
    anzeigen;
  end;
end;

procedure TForm1.DBEdit10Exit(Sender: TObject);
var
  s: string;
begin
  { The year of the birth was left: the age is calculated again and the
    date is checked. }
  wt33;
  DataModule2.tblPersonen.Edit;
  s := '';
  altersberechnung(
    DataModule2.tblPersonenGebtag.AsString,
    DataModule2.tblPersonenGebmonat.AsString,
    DataModule2.tblPersonenGebjahr.AsString,
    s,
    DataModule2.tblPersonenStjahr.AsString,
    DataModule2.tblPersonenStmonat.AsString,
    DataModule2.tblPersonenSttag.AsString,
    DataModule2.tblPersonenTaufjahr.AsString,
    DataModule2.tblPersonenTaufmonat.AsString,
    DataModule2.tblPersonenTauftag.AsString);
  DataModule2.tblPersonenAlter.AsString := s;
  DataModule2.tblPersonen.Post;
  datcheck(BearbeitenFrame.dbeGebtag.Text, BearbeitenFrame.dbeGebmonat.Text, BearbeitenFrame.dbeGebjahr.Text);
end;


procedure TForm1.tabAuswahlExit(Sender: TObject);
begin
  { The index of the table of the persons is removed. }
  DataModule2.tblPersonen.IndexName := '';
end;

procedure TForm1.IDSatznr1Click(Sender: TObject);
var
  ueberschreiben: Boolean;
  i: Integer;
  nummer: Integer;
begin
  { The number of the record is written into the field "ID" of every
    person - either instead of the old numbers or in addition to them. }
  speich1;
  if DataModule2.tblPersonen.RecordCount = 0 then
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

    i := 1;
    if ueberschreiben then
      BearbeitenFrame.lblWert19.Caption := 'IDs ersetzen    '
    else
      BearbeitenFrame.lblWert19.Caption := 'IDs erg' + #228 + 'nzen    ';
    lab18ein;

    nummer := DataModule2.tblPersonenNummer.AsInteger;
    DataModule2.tblPersonen.IndexName := '';
    tabdisab;
    DataModule2.tblPersonen.First;
    while not DataModule2.tblPersonen.Eof do
    begin
      BearbeitenFrame.lblWert18.Caption := IntToStr(i);
      BearbeitenFrame.lblWert18.Refresh;
      Inc(i);
      DataModule2.tblPersonen.Edit;
      if ueberschreiben then
        DataModule2.tblPersonenIDNR.AsString := IntToStr(DataModule2.tblPersonenNummer.AsInteger)
      else
        if Trim(DataModule2.tblPersonenIDNR.AsString) <> '' then
          DataModule2.tblPersonenIDNR.AsString := DataModule2.tblPersonenIDNR.AsString +
            ' ' + IntToStr(DataModule2.tblPersonenNummer.AsInteger)
        else
          DataModule2.tblPersonenIDNR.AsString := IntToStr(DataModule2.tblPersonenNummer.AsInteger);
      try
        DataModule2.tblPersonen.Post;
      except
      end;
      DataModule2.tblPersonen.Next;
    end;

    BearbeitenFrame.lblWert18.Visible := False;
    BearbeitenFrame.lblWert19.Visible := False;
    DataModule2.tblPersonen.FindKey([nummer]);
    tabenab;
    anzeigen;
  end;
end;

procedure TForm1.Datenlschen1Click(Sender: TObject);
begin
  { All the data is removed: the tables are emptied, the lists are
    cleared and the pictures are removed. }
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  if gModus <> 'sikoein' then
    if DataModule2.tblPersonen.RecordCount - 1 < 0 then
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
      DataModule2.tblPersonen.Edit;
      DataModule2.tblEhen.Edit;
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

    DataModule2.tblOrtAbkuerzungen.Open;
    DataModule2.tblOrtAbkuerzungen.Close;
    DataModule2.tblPersonen2.Open;
    DataModule2.tblPersonen2.Close;
    DataModule2.tblNummernReserve.Open;
    DataModule2.tblNummernReserve.Close;
    DataModule2.tblNummernReserve.EmptyTable;
    DataModule2.tblNummernReserve.Open;
    DataModule2.tblPersonen3.Open;
    DataModule2.tblPersonen3.Close;
    DataModule2.tblPersonen4.Open;
    DataModule2.tblPersonen4.Close;
    DataModule2.tblPersonen5.Open;
    DataModule2.tblPersonen5.Close;
    DataModule2.tblPersonen6.Open;
    DataModule2.tblPersonen6.Close;
    DataModule2.tblEhen2.Open;
    DataModule2.tblEhen2.Close;
    DataModule2.tblOrte.Open;
    DataModule2.tblOrte.Close;
    DataModule2.tblOrte.EmptyTable;
    DataModule2.tblOrte.Open;
    DataModule2.tblFokoMitglieder.Open;
    DataModule2.tblFokoMitglieder.Close;
    DataModule2.tblFokoMitglieder.EmptyTable;
    DataModule2.tblFokoMitglieder.Open;
    DataModule2.tblGedcomQuellen.Open;
    DataModule2.tblGedcomQuellen.Close;
    DataModule2.tblGedcomQuellen.EmptyTable;
    DataModule2.tblGedcomQuellen.Open;
    DataModule2.tblAdoptionen.Open;
    DataModule2.tblAdoptionen.Close;
    DataModule2.tblAdoptionen.EmptyTable;
    DataModule2.tblAdoptionen.Open;
    DataModule2.tblPaare.Open;
    DataModule2.tblGedcomQuellenTitel.Open;
    DataModule2.tblGedcomQuellenTitel.Close;
    DataModule2.tblGedcomQuellenTitel.EmptyTable;
    DataModule2.tblGedcomQuellenTitel.Open;
    DataModule2.tblEhen.Open;
    DataModule2.tblEhen.Close;
    DataModule2.tblEhen.EmptyTable;
    DataModule2.tblEhen.Open;
    DataModule2.tblPersonen.Open;
    DataModule2.tblPersonen.Close;
    DataModule2.tblPersonen.EmptyTable;
    DataModule2.tblPersonen.Open;

    DataModule2.tblOrtAbkuerzungen.Open;
    DataModule2.tblPersonen2.Open;
    DataModule2.tblNummernReserve.Open;
    DataModule2.tblPersonen3.Open;
    DataModule2.tblPersonen4.Open;
    DataModule2.tblPersonen5.Open;
    DataModule2.tblPersonen6.Open;
    DataModule2.tblEhen2.Open;
    DataModule2.tblNachnamen.Open;
    DataModule2.tblNachnamen.Close;
    DataModule2.tblNachnamen.EmptyTable;
    DataModule2.tblNachnamen.Open;
    DataModule2.tblOrte.Open;
    DataModule2.tblOrte.Close;
    DataModule2.tblOrte.EmptyTable;
    DataModule2.tblOrte.Open;
    DataModule2.tblAusgabeZeilen.Open;
    DataModule2.tblAusgabeZeilen.Close;
    DataModule2.tblAusgabeZeilen.EmptyTable;
    DataModule2.tblAusgabeZeilen.Open;
    DataModule2.tblEhen3.Open;
    DataModule2.tblEhen3.Close;
    DataModule2.tblEhen3.EmptyTable;
    DataModule2.tblEhen3.Open;
    DataModule2.tblGedcomHeader.Open;
    DataModule2.tblGedcomHeader.Close;
    DataModule2.tblGedcomHeader.EmptyTable;
    DataModule2.tblGedcomHeader.Open;
    DataModule2.tblGedcomRepos.Open;
    DataModule2.tblGedcomRepos.Close;
    DataModule2.tblGedcomRepos.EmptyTable;
    DataModule2.tblGedcomRepos.Open;
    DataModule2.tblBerufe.Open;
    DataModule2.tblBerufe.Close;
    DataModule2.tblBerufe.EmptyTable;
    DataModule2.tblBerufe.Open;

    listen_akt;
    neu1.Enabled := False;
    schen1.Enabled := False;
    gIntWert16 := 1;
    gIntWert120 := 0;
  finally
    Screen.Cursor := crDefault;
    BearbeitenFrame.lblWert19.Visible := False;
    DataModule2.tblPersonen.Edit;
    DataModule2.tblEhen.Edit;
  end;
end;

procedure TForm1.Sikoein;
var
  laufNummer, i, positionsIndex, alterWert: Integer;
  zeile, trennzeichen, pufferText, text1, text2: string;
  f: TextFile;
begin
  //005DF5EC: Einlesen einer .hej-Sicherungsdatei. Zuerst wird die
  //Personentabelle aus Textzeilen uebernommen (Feldtrenner #$0F,
  //#$10 markiert im Kommentar den Zeilenumbruch), danach folgen die
  //Nachtabellen mrg/adop/ortv/quellv; zum Schluss werden Datei,
  //Anzeige, Cursor und Menuepunkte zurueckgesetzt.
  gIntWert131 := 1;
  if DataModule2.tblPersonen.RecordCount > 1 then
    Datenlschen1.Click;

  if gIntWert131 > 0 then
  begin
    zeile := '';
    DataModule2.tblPersonen.Open;
    DataModule2.tblEhen.Open;
    laufNummer := 0;
    dlgWert12.DefaultExt := 'hej';
    dlgWert12.Filter := 'Sicherungs-Dateien (*.hej)|*.hej';

    if dlgWert12.Execute then
    begin
      Screen.Cursor := crHourGlass;
      BearbeitenFrame.lblWert18.Caption := '';
      BearbeitenFrame.lblWert18.Refresh;
      BearbeitenFrame.lblWert18.Visible := True;
      BearbeitenFrame.lblWert19.Caption := 'Sich.einlesen';
      BearbeitenFrame.lblWert19.Visible := True;
      AssignFile(f, dlgWert12.FileName);
      Reset(f);
      Form1.Refresh;
      DataModule2.tblPersonen.DisableControls;
      DataModule2.tblEhen.DisableControls;
      alterWert := 0;

      // Personensaetze
      while zeile <> 'mrg' do
      begin
        Inc(laufNummer);
        BearbeitenFrame.lblWert18.Caption := IntToStr(laufNummer);
        BearbeitenFrame.lblWert18.Refresh;
        ReadLn(f, zeile);
        if Trim(zeile) = 'mrg' then Break;
        if laufNummer = 1 then DataModule2.tblPersonen.Edit
        else DataModule2.tblPersonen.Append;

        DataModule2.tblPersonenNummer.AsInteger := StrToInt(Copy(zeile, 1, Pos(#$0F, zeile) - 1));
        if DataModule2.tblPersonenNummer.AsInteger > alterWert + 1 then
          for i := alterWert + 1 to DataModule2.tblPersonenNummer.AsInteger - 1 do
          begin
            DataModule2.tblNummernReserve.Append;
            DataModule2.tblNummernReserveNum.AsInteger := i;
            DataModule2.tblNummernReserve.Post;
          end;
        alterWert := DataModule2.tblPersonenNummer.AsInteger;
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));

        if Trim(Copy(zeile, 1, Pos(#$0F, zeile) - 1)) <> '' then
          DataModule2.tblPersonenVater.AsInteger := StrToInt(Copy(zeile, 1, Pos(#$0F, zeile) - 1));
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        if Trim(Copy(zeile, 1, Pos(#$0F, zeile) - 1)) <> '' then
          DataModule2.tblPersonenMutter.AsInteger := StrToInt(Copy(zeile, 1, Pos(#$0F, zeile) - 1));
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));

        DataModule2.tblPersonenName.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenVornamen.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenGeschlecht.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenReligion.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenBeruf.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenGebtag.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenGebmonat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenGebjahr.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenGebort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenTauftag.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenTaufmonat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenTaufjahr.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenTaufort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenTaufpat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenLebensort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenSttag.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenStmonat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenStjahr.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenStort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenTodesurs.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenBegtag.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenBegmonat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenBegjahr.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenBegort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenQuelleg.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenQuellet.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenQuelles.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenQuelleb.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);

        if Pos(#$10, zeile) > 0 then
        begin
          zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
          text1 := '';
          text2 := Trim(Copy(zeile, 1, Pos(#$0F, zeile) - 1));
          while Pos(#$10, text2) > 0 do
          begin
            if Copy(text2, 1, 1) = #$10 then
              text1 := text1 + #13#10
            else
              text1 := text1 + Copy(text2, 1, Pos(#$10, text2) - 1) + #13#10;
            text2 := Copy(text2, Pos(#$10, text2) + 1, Length(text2));
          end;
          DataModule2.tblPersonenKommentar.AsString := text1 + text2;
        end;
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));

        DataModule2.tblPersonenLebt.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenNamex.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenIDNR.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenKistat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenHausname.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenAdr1.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenAdr2.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenPLZ.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenOrt.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenAdrzus.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenIndj.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenIndm.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenIndt.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenAlter.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenTel.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenEma.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblPersonenUr.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));

        if Pos(#$0F, zeile) > 0 then
        begin
          DataModule2.tblPersonenQuelle.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
          zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
          DataModule2.tblPersonenRufname.AsString := zeile;
        end
        else
          DataModule2.tblPersonenQuelle.AsString := zeile;
        DataModule2.tblPersonen.Post;
      end;

      // Eheschliessungen (mrg)
      while not Eof(f) do
      begin
        Inc(laufNummer);
        BearbeitenFrame.lblWert18.Caption := IntToStr(laufNummer);
        BearbeitenFrame.lblWert18.Refresh;
        ReadLn(f, zeile);
        if Eof(f) then Break;
        if Pos('adop', zeile) > 0 then Break;
        if Pos('ortv', zeile) > 0 then Break;
        if Pos('quellv', zeile) > 0 then Break;
        DataModule2.tblEhen.Append;
        DataModule2.tblEhenNummer.AsInteger := StrToInt(Copy(zeile, 1, Pos(#$0F, zeile) - 1));
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenEpnum.AsInteger := StrToInt(Copy(zeile, 1, Pos(#$0F, zeile) - 1));
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenHtag.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenHmonat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenHjahr.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenHort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenTrauz.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenSatag.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenSamonat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenSajahr.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenSaort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenSatrauz.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenVerbind.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenSchtag.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenSchmonat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenSchjahr.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenSchort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenHqu.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenSaqu.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.tblEhenSchqu.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        // Quirk des Originals: Indj (460) wird uebersprungen, Indm
        // uebernimmt dessen Token; das letzte Token entfaellt.
        DataModule2.tblEhenIndm.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        DataModule2.tblEhen.Post;
      end;

      trennzeichen := #$0F;

      // Adoptionen (adop)
      if Trim(zeile) = 'adop' then
      begin
        DataModule2.tblAdoptionen.Open;
        ReadLn(f, zeile);
        while (Trim(zeile) <> 'ortv') and (Trim(zeile) <> 'quellv') do
        begin
          Inc(laufNummer);
          BearbeitenFrame.lblWert18.Caption := IntToStr(laufNummer);
          BearbeitenFrame.lblWert18.Refresh;
          DataModule2.tblAdoptionen.Append;
          DataModule2.tblAdoptionenNummer.AsInteger := StrToInt(Copy(zeile, 1, Pos(trennzeichen, zeile) - 1));
          zeile := Trim(Copy(zeile, Pos(trennzeichen, zeile) + 1, Length(zeile)));
          DataModule2.tblAdoptionenAv.AsInteger := StrToInt(Copy(zeile, 1, Pos(trennzeichen, zeile) - 1));
          zeile := Trim(Copy(zeile, Pos(trennzeichen, zeile) + 1, Length(zeile)));
          DataModule2.tblAdoptionenAm.AsInteger := StrToInt(zeile);
          DataModule2.tblAdoptionen.Post;
          if Eof(f) then Break;
          ReadLn(f, zeile);
        end;
      end;

      // Orte (ortv)
      if Trim(zeile) = 'ortv' then
      begin
        DataModule2.tblOrte.Open;
        DataModule2.tblOrte.IndexName := 'ort_';
        ReadLn(f, zeile);
        ReadLn(f, zeile);
        while Trim(zeile) <> 'quellv' do
        begin
          Inc(laufNummer);
          BearbeitenFrame.lblWert18.Caption := IntToStr(laufNummer);
          BearbeitenFrame.lblWert18.Refresh;
          DataModule2.tblOrte.Append;
          pufferText := '';
          positionsIndex := 0;
          for i := 1 to Length(zeile) do
            if Copy(zeile, i, 1) = trennzeichen then
            begin
              DataModule2.tblOrte.Fields[positionsIndex].AsString := pufferText;
              Inc(positionsIndex);
              pufferText := '';
            end
            else
              pufferText := pufferText + Copy(zeile, i, 1);
          DataModule2.tblOrte.Fields[positionsIndex].AsString := pufferText;
          DataModule2.tblOrte.Post;
          if Eof(f) then Break;
          ReadLn(f, zeile);
        end;
      end;

      // Quellen (quellv)
      if Trim(zeile) = 'quellv' then
      begin
        DataModule2.tblGedcomQuellenTitel.Open;
        DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';
        ReadLn(f, zeile);
        while True do
        begin
          Inc(laufNummer);
          BearbeitenFrame.lblWert18.Caption := IntToStr(laufNummer);
          BearbeitenFrame.lblWert18.Refresh;
          DataModule2.tblGedcomQuellenTitel.Append;
          pufferText := '';
          positionsIndex := 1;
          for i := 1 to Length(zeile) do
            if Copy(zeile, i, 1) = trennzeichen then
            begin
              DataModule2.tblGedcomQuellenTitel.Fields[positionsIndex].AsString := pufferText;
              Inc(positionsIndex);
              pufferText := '';
            end
            else
              pufferText := pufferText + Copy(zeile, i, 1);
          DataModule2.tblGedcomQuellenTitel.Fields[positionsIndex].AsString := pufferText;
          DataModule2.tblGedcomQuellenTitel.Post;
          if Eof(f) then Break;
          ReadLn(f, zeile);
        end;
      end;

      CloseFile(f);
      BearbeitenFrame.lblWert18.Visible := False;
      DataModule2.tblPersonen.EnableControls;
      DataModule2.tblEhen.EnableControls;
      DataModule2.tblPersonen.IndexName := '';
      DataModule2.tblPersonen.First;
      Screen.Cursor := crDefault;
      listen_akt;
      BearbeitenFrame.lblWert19.Visible := False;
    end;
  end;

  if DataModule2.tblPersonenNummer.AsInteger > 0 then
  begin
    neu1.Enabled := True;
    schen1.Enabled := True;
  end;
end;

procedure TForm1.tabdisab;
begin
  { While the tables are changed, the controls are not updated. }
  DataModule2.tblPersonen.DisableControls;
  DataModule2.tblEhen.DisableControls;
end;

procedure TForm1.lab18ein;
begin
  { The two labels that show the progress are shown. }
  BearbeitenFrame.ZeigeFortschritt;
end;

procedure TForm1.datsich;
var
  nummer, laufnummer, i: Integer;
  f: TextFile;
  ergebnis: TSicherungsDialogErgebnis;
begin
  //005DCD54: Datensicherung: Die Personentabelle und die Nachtabellen
  //mrg/adop/ortv/quellv werden als Textzeilen in eine .hej-Datei
  //geschrieben (Feldtrenner #$0F), danach wird die Anzeige auf den
  //Ausgangsdatensatz zurueckgesetzt.
  nummer := DataModule2.tblPersonenNummer.AsInteger;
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
    AssignFile(f, ergebnis.ZielDatei);
    Rewrite(f);
    if IOResult <> 0 then Exit;

    Form1.Refresh;
    tabdisab;
    BearbeitenFrame.dbtNummer.Color := $C0C0C0;
    DataModule2.tblPersonen.Filtered := False;
    DataModule2.tblPersonen4.Filtered := False;
    DataModule2.tblPersonen5.Filtered := False;
    DataModule2.tblPersonen6.Filtered := False;
    DataModule2.tblPersonen7.Filtered := False;
    gJahresFilter := 0;
    if Pos('Datenschutz', Form1.Caption) > 0 then
      Form1.Caption := Copy(Form1.Caption, 1, Length(Form1.Caption) - 22);
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.First;
    Screen.Cursor := crHourGlass;
    try
      BearbeitenFrame.lblWert19.Caption := 'Sich. schreiben';
      lab18ein;
      laufnummer := 0;

      // Schleife ueber alle Personensaetze
      while not DataModule2.tblPersonen.Eof do
      begin
        if DataModule2.tblPersonenNummer.AsInteger > 0 then
        begin
          BearbeitenFrame.lblWert18.Caption := IntToStr(laufnummer);
          BearbeitenFrame.lblWert18.Refresh;
          Write(f, IntToStr(DataModule2.tblPersonenNummer.AsInteger));
          Write(f, #$0F + IntToStr(DataModule2.tblPersonenVater.AsInteger));
          Write(f, #$0F + IntToStr(DataModule2.tblPersonenMutter.AsInteger));
          Write(f, #$0F + DataModule2.tblPersonenName.AsString);
          Write(f, #$0F + DataModule2.tblPersonenVornamen.AsString);
          Write(f, #$0F + DataModule2.tblPersonenGeschlecht.AsString);
          Write(f, #$0F + DataModule2.tblPersonenReligion.AsString);
          Write(f, #$0F + DataModule2.tblPersonenBeruf.AsString);
          Write(f, #$0F + DataModule2.tblPersonenGebtag.AsString);
          Write(f, #$0F + DataModule2.tblPersonenGebmonat.AsString);
          Write(f, #$0F + DataModule2.tblPersonenGebjahr.AsString);
          Write(f, #$0F + DataModule2.tblPersonenGebort.AsString);
          Write(f, #$0F + DataModule2.tblPersonenTauftag.AsString);
          Write(f, #$0F + DataModule2.tblPersonenTaufmonat.AsString);
          Write(f, #$0F + DataModule2.tblPersonenTaufjahr.AsString);
          Write(f, #$0F + DataModule2.tblPersonenTaufort.AsString);
          Write(f, #$0F + DataModule2.tblPersonenTaufpat.AsString);
          Write(f, #$0F + DataModule2.tblPersonenLebensort.AsString);
          Write(f, #$0F + DataModule2.tblPersonenSttag.AsString);
          Write(f, #$0F + DataModule2.tblPersonenStmonat.AsString);
          Write(f, #$0F + DataModule2.tblPersonenStjahr.AsString);
          Write(f, #$0F + DataModule2.tblPersonenStort.AsString);
          Write(f, #$0F + DataModule2.tblPersonenTodesurs.AsString);
          Write(f, #$0F + DataModule2.tblPersonenBegtag.AsString);
          Write(f, #$0F + DataModule2.tblPersonenBegmonat.AsString);
          Write(f, #$0F + DataModule2.tblPersonenBegjahr.AsString);
          Write(f, #$0F + DataModule2.tblPersonenBegort.AsString);
          if Trim(DataModule2.tblPersonenQuelleg.AsString) = '' then
            Write(f, #$0F)
          else
            Write(f, #$0F + DataModule2.tblPersonenQuelleg.AsString);
          if Trim(DataModule2.tblPersonenQuellet.AsString) = '' then
            Write(f, #$0F)
          else
            Write(f, #$0F + DataModule2.tblPersonenQuellet.AsString);
          if Trim(DataModule2.tblPersonenQuelles.AsString) = '' then
            Write(f, #$0F)
          else
            Write(f, #$0F + DataModule2.tblPersonenQuelles.AsString);
          if Trim(DataModule2.tblPersonenQuelleb.AsString) = '' then
            Write(f, #$0F)
          else
            Write(f, #$0F + DataModule2.tblPersonenQuelleb.AsString);
          BearbeitenFrame.memKommentar.Width := TextFrame.dbmKommentar.Width;
          if Trim(DataModule2.tblPersonenKommentar.AsString) <> '' then
          begin
            Write(f, #$0F#$10);
            BearbeitenFrame.memKommentar.Clear;
            BearbeitenFrame.memKommentar.Lines.Assign(DataModule2.tblPersonenKommentar);
            for i := 0 to BearbeitenFrame.memKommentar.Lines.Count - 1 do
              Write(f, BearbeitenFrame.memKommentar.Lines[i] + #$10);
          end;
          Write(f, #$0F + DataModule2.tblPersonenLebt.AsString);
          Write(f, #$0F + DataModule2.tblPersonenNamex.AsString);
          Write(f, #$0F + DataModule2.tblPersonenIDNR.AsString);
          Write(f, #$0F + DataModule2.tblPersonenKistat.AsString);
          Write(f, #$0F + DataModule2.tblPersonenHausname.AsString);
          Write(f, #$0F + DataModule2.tblPersonenAdr1.AsString);
          Write(f, #$0F + DataModule2.tblPersonenAdr2.AsString);
          Write(f, #$0F + DataModule2.tblPersonenPLZ.AsString);
          Write(f, #$0F + DataModule2.tblPersonenOrt.AsString);
          Write(f, #$0F + DataModule2.tblPersonenAdrzus.AsString);
          Write(f, #$0F + DataModule2.tblPersonenIndj.AsString);
          Write(f, #$0F + DataModule2.tblPersonenIndm.AsString);
          Write(f, #$0F + DataModule2.tblPersonenIndt.AsString);
          Write(f, #$0F + DataModule2.tblPersonenAlter.AsString);
          Write(f, #$0F + DataModule2.tblPersonenTel.AsString);
          Write(f, #$0F + DataModule2.tblPersonenEma.AsString);
          Write(f, #$0F + DataModule2.tblPersonenUr.AsString);
          Write(f, #$0F + DataModule2.tblPersonenQuelle.AsString);
          if Trim(DataModule2.tblPersonenRufname.AsString) = '' then
            WriteLn(f, #$0F)
          else
            WriteLn(f, #$0F + DataModule2.tblPersonenRufname.AsString);
        end;
        DataModule2.tblPersonen.Next;
        Inc(laufnummer);
      end;

      // Eheschliessungen (mrg)
      DataModule2.tblEhen4.Open;
      DataModule2.tblEhen4.IndexName := 'num';
      DataModule2.tblEhen4.First;
      WriteLn(f, 'mrg');
      while not DataModule2.tblEhen4.Eof do
      begin
        BearbeitenFrame.lblWert18.Caption := IntToStr(laufnummer);
        BearbeitenFrame.lblWert18.Refresh;
        Write(f, IntToStr(DataModule2.tblEhen4Nummer.AsInteger));
        Write(f, #$0F + IntToStr(DataModule2.tblEhen4Epnum.AsInteger));
        Write(f, #$0F + DataModule2.tblEhen4Htag.AsString);
        Write(f, #$0F + DataModule2.tblEhen4Hmonat.AsString);
        Write(f, #$0F + DataModule2.tblEhen4Hjahr.AsString);
        Write(f, #$0F + DataModule2.tblEhen4Hort.AsString);
        Write(f, #$0F + DataModule2.tblEhen4Trauz.AsString);
        Write(f, #$0F + DataModule2.tblEhen4Satag.AsString);
        Write(f, #$0F + DataModule2.tblEhen4Samonat.AsString);
        Write(f, #$0F + DataModule2.tblEhen4Sajahr.AsString);
        Write(f, #$0F + DataModule2.tblEhen4Saort.AsString);
        Write(f, #$0F + DataModule2.tblEhen4Satrauz.AsString);
        if DataModule2.tblEhen4Verbind.AsString = 'Eheschlie' + #223 + 'ung' then
          Write(f, #$0F + 'Eheschliessung')
        else
          Write(f, #$0F + DataModule2.tblEhen4Verbind.AsString);
        Write(f, #$0F + DataModule2.tblEhen4Schtag.AsString);
        Write(f, #$0F + DataModule2.tblEhen4Schmonat.AsString);
        Write(f, #$0F + DataModule2.tblEhen4Schjahr.AsString);
        Write(f, #$0F + DataModule2.tblEhen4Schort.AsString);
        if Trim(DataModule2.tblEhen4Hqu.AsString) = '' then
          Write(f, #$0F)
        else
          Write(f, #$0F + DataModule2.tblEhen4Hqu.AsString);
        if Trim(DataModule2.tblEhen4Saqu.AsString) = '' then
          Write(f, #$0F)
        else
          Write(f, #$0F + DataModule2.tblEhen4Saqu.AsString);
        if Trim(DataModule2.tblEhen4Schqu.AsString) = '' then
          Write(f, #$0F)
        else
          Write(f, #$0F + DataModule2.tblEhen4Schqu.AsString);
        Write(f, #$0F + DataModule2.tblEhen4Indj.AsString);
        WriteLn(f, #$0F + DataModule2.tblEhen4Indm.AsString);
        DataModule2.tblEhen4.Next;
        if DataModule2.tblEhen4.Eof then Break;
        Inc(laufnummer);
      end;

      // Adoptionen (adop)
      DataModule2.tblAdoptionen.Open;
      WriteLn(f, 'adop');
      if DataModule2.tblAdoptionen.RecordCount > 0 then
      begin
        DataModule2.tblAdoptionen.IndexName := '';
        DataModule2.tblAdoptionen.First;
        while not DataModule2.tblAdoptionen.Eof do
        begin
          BearbeitenFrame.lblWert18.Caption := IntToStr(laufnummer);
          BearbeitenFrame.lblWert18.Refresh;
          Write(f, IntToStr(DataModule2.tblAdoptionenNummer.AsInteger));
          Write(f, #$0F + IntToStr(DataModule2.tblAdoptionenAv.AsInteger));
          WriteLn(f, #$0F + IntToStr(DataModule2.tblAdoptionenAm.AsInteger));
          DataModule2.tblAdoptionen.Next;
          Inc(laufnummer);
        end;
      end;

      // Orte (ortv)
      DataModule2.tblOrte.Open;
      WriteLn(f, 'ortv');
      if DataModule2.tblOrte.RecordCount > 0 then
      begin
        DataModule2.tblOrte.IndexName := '';
        DataModule2.tblOrte.First;
        while not DataModule2.tblOrte.Eof do
        begin
          BearbeitenFrame.lblWert18.Caption := IntToStr(laufnummer);
          BearbeitenFrame.lblWert18.Refresh;
          Write(f, DataModule2.tblOrteOrt.AsString);
          Write(f, #$0F + DataModule2.tblOrtePLZ.AsString);
          Write(f, #$0F + DataModule2.tblOrteLand.AsString);
          Write(f, #$0F + DataModule2.tblOrteRegBez.AsString);
          Write(f, #$0F + DataModule2.tblOrteGov.AsString);
          Write(f, #$0F + DataModule2.tblOrteBland.AsString);
          Write(f, #$0F + DataModule2.tblOrteGde.AsString);
          Write(f, #$0F + DataModule2.tblOrtePfr.AsString);
          Write(f, #$0F + DataModule2.tblOrteLkr.AsString);
          Write(f, #$0F + DataModule2.tblOrteAbk.AsString);
          Write(f, #$0F + DataModule2.tblOrteLg.AsString);
          Write(f, #$0F + DataModule2.tblOrteBg.AsString);
          WriteLn(f, #$0F + DataModule2.tblOrteMaid.AsString);
          DataModule2.tblOrte.Next;
          Inc(laufnummer);
        end;
      end;

      // Quellen (quellv)
      DataModule2.tblGedcomQuellenTitel.Open;
      WriteLn(f, 'quellv');
      if DataModule2.tblGedcomQuellenTitel.RecordCount > 0 then
      begin
        DataModule2.tblGedcomQuellenTitel.IndexName := '';
        DataModule2.tblGedcomQuellenTitel.First;
        while not DataModule2.tblGedcomQuellenTitel.Eof do
        begin
          BearbeitenFrame.lblWert18.Caption := IntToStr(laufnummer);
          BearbeitenFrame.lblWert18.Refresh;
          Write(f, DataModule2.tblGedcomQuellenTitelTitel.AsString);
          Write(f, #$0F + DataModule2.tblGedcomQuellenTitelAbk.AsString);
          Write(f, #$0F + DataModule2.tblGedcomQuellenTitelEreig.AsString);
          Write(f, #$0F + DataModule2.tblGedcomQuellenTitelVon.AsString);
          Write(f, #$0F + DataModule2.tblGedcomQuellenTitelBis.AsString);
          Write(f, #$0F + DataModule2.tblGedcomQuellenTitelStandort.AsString);
          Write(f, #$0F + DataModule2.tblGedcomQuellenTitelPubl.AsString);
          Write(f, #$0F + DataModule2.tblGedcomQuellenTitelRep.AsString);
          Write(f, #$0F + DataModule2.tblGedcomQuellenTitelBem.AsString);
          Write(f, #$0F + DataModule2.tblGedcomQuellenTitelBestand.AsString);
          WriteLn(f, #$0F + DataModule2.tblGedcomQuellenTitelMed.AsString);
          DataModule2.tblGedcomQuellenTitel.Next;
          Inc(laufnummer);
        end;
      end;
    finally
      Screen.Cursor := crDefault;
    end;
  end;

  CloseFile(f);
  BearbeitenFrame.lblWert18.Visible := False;
  BearbeitenFrame.lblWert19.Visible := False;
  tabenab;
  DataModule2.tblPersonen.Open;
  DataModule2.tblPersonen.First;
  DataModule2.tblPersonen.IndexName := '';
  DataModule2.tblPersonen.FindKey([nummer]);
  DataModule2.tblEhen4.IndexName := 'num';
  anzeigen;
end;

procedure TForm1.Datensichern1Click(Sender: TObject);
begin
  pagWert1.ActivePage := tabBearbeiten;

  aus1.Click;

  datsich;

  BearbeitenFrame.dbeVornamen.SetFocus;

end;

procedure TForm1.alineu(AAnsiString: AnsiString);
begin
  { The original sets the shared database alias on all tables. B3.3: the
    alias maps to the explicitly resolved data directory, set up before
    DataModule2 is created. Table34 (LOC2.db) and Table36 (lfbh.db) have
    DFM filenames but were missing from the original assignment list;
    they are bound here as well. Table23 keeps its dynamic database name
    because it is opened on user-selected import source directories. }
  DataModule2.tblPersonen.DatabaseName := AAnsiString;
  DataModule2.tblOrtAbkuerzungen.DatabaseName := AAnsiString;
  DataModule2.tblPersonen2.DatabaseName := AAnsiString;
  DataModule2.tblNummernReserve.DatabaseName := AAnsiString;
  DataModule2.tblEhen.DatabaseName := AAnsiString;
  DataModule2.tblPersonen3.DatabaseName := AAnsiString;
  DataModule2.tblPersonen4.DatabaseName := AAnsiString;
  DataModule2.tblPersonen5.DatabaseName := AAnsiString;
  DataModule2.tblPersonen6.DatabaseName := AAnsiString;
  DataModule2.tblEhen2.DatabaseName := AAnsiString;
  DataModule2.tblNamenstage.DatabaseName := AAnsiString;
  DataModule2.tblNachnamen.DatabaseName := AAnsiString;
  DataModule2.tblOrte.DatabaseName := AAnsiString;
  DataModule2.tblAusgabeZeilen.DatabaseName := AAnsiString;
  DataModule2.tblEhen3.DatabaseName := AAnsiString;
  DataModule2.tblWeiterePersonen.DatabaseName := AAnsiString;
  DataModule2.tblPersonen7.DatabaseName := AAnsiString;
  DataModule2.tblEhen4.DatabaseName := AAnsiString;
  DataModule2.tblFokoAbkuerzungen.DatabaseName := AAnsiString;
  DataModule2.tblFokoMitglieder.DatabaseName := AAnsiString;
  DataModule2.tblFokoHofdaten.DatabaseName := AAnsiString;
  DataModule2.tblNummernZusaetze.DatabaseName := AAnsiString;
  DataModule2.tblVorfahren.DatabaseName := AAnsiString;
  DataModule2.tblGedcomHeader.DatabaseName := AAnsiString;
  DataModule2.tblGedcomRepos.DatabaseName := AAnsiString;
  DataModule2.tblAlphabetListe.DatabaseName := AAnsiString;
  DataModule2.tblGedcomNg2h1.DatabaseName := AAnsiString;
  DataModule2.tblGedcomQuellen.DatabaseName := AAnsiString;
  DataModule2.tblGedcomNg2h2.DatabaseName := AAnsiString;
  DataModule2.tblAdoptionen.DatabaseName := AAnsiString;
  DataModule2.tblPaare.DatabaseName := AAnsiString;
  DataModule2.tblGedcomEreignisse.DatabaseName := AAnsiString;
  DataModule2.tblOrteFoko.DatabaseName := AAnsiString;  // B3.3: LOC2.db
  DataModule2.tblBerufe.DatabaseName := AAnsiString;
  DataModule2.tblLfbh.DatabaseName := AAnsiString;  // B3.3: lfbh.db
  DataModule2.tblHofnamen.DatabaseName := AAnsiString;
  DataModule2.tblGedcomQuellenTitel.DatabaseName := AAnsiString;
end;

function TForm1.BestaetigePersonenEntwurf(
  AAuftrag: TNeuePersonAuftrag): Integer;
var
  datenbank: TDatabase;
  ruecksprungNummer: Integer;
  plan: TPersonenAenderungen;
  i: Integer;
  aufrufEigeneTransaktion: Boolean;
  reservierteNummer: Integer;
  alterNaechsteZaehler, alterHoechstZaehler: Integer;
  alterTable5Index: string;
  alterTable5MasterSource: TDataSource;
  table1SchonOffen, table3SchonOffen, table4SchonOffen,
    table5SchonOffen: Boolean;
begin
  Result := 0;
  if AAuftrag = nil then
    raise Exception.Create('Kein Personenentwurf zur Bestaetigung vorhanden.');
  if AAuftrag.AktuellePersonNummer <= 0 then
    raise Exception.Create('Die Bezugsperson des Entwurfs ist nicht mehr gueltig.');
  if (Trim(AAuftrag.Feldwert('Name')) = '') and
     (Trim(AAuftrag.Feldwert('Vornamen')) = '') then
    raise Exception.Create('Bitte mindestens Name oder Vornamen eingeben.');

  { Erforderliche BDE-Tabellen eigenstaendig oeffnen. DataModule2 verwaltet
    weiterhin genau die vorhandenen Tabellen; keine Dataset-Kopie entsteht. }
  table1SchonOffen := DataModule2.tblPersonen.Active;
  table3SchonOffen := DataModule2.tblPersonen2.Active;
  table4SchonOffen := DataModule2.tblNummernReserve.Active;
  table5SchonOffen := DataModule2.tblEhen.Active;
  if not table1SchonOffen then DataModule2.tblPersonen.Open;
  if not table3SchonOffen then DataModule2.tblPersonen2.Open;
  if not table4SchonOffen then DataModule2.tblNummernReserve.Open;
  if not table5SchonOffen then DataModule2.tblEhen.Open;
  alterTable5Index := DataModule2.tblEhen.IndexName;
  alterTable5MasterSource := DataModule2.tblEhen.MasterSource;

  { Beziehung vor dem ersten BDE-Schreibschritt vollstaendig validieren. }
  alterNaechsteZaehler := gIntWert16;
  alterHoechstZaehler := gIntWert120;
  DataModule2.tblNummernReserve.Open;
  DataModule2.tblNummernReserve.IndexName := '';
  DataModule2.tblNummernReserve.First;
  { Wiederverwendung einer Nummer aus der geloeschten-Personen-Reserve hat
    Vorrang vor der monotonen naechsten Nummer. }
  while not DataModule2.tblNummernReserve.Eof do
  begin
    if DataModule2.tblNummernReserveNum.AsInteger > 0 then
      Break;
    DataModule2.tblNummernReserve.Next;
  end;
  if not DataModule2.tblNummernReserve.Eof then
    reservierteNummer := DataModule2.tblNummernReserveNum.AsInteger
  else if alterNaechsteZaehler > alterHoechstZaehler then
    reservierteNummer := alterNaechsteZaehler
  else
    reservierteNummer := alterHoechstZaehler + 1;
  DataModule2.tblPersonen.IndexName := '';
  while DataModule2.tblPersonen.FindKey([reservierteNummer]) do
    Inc(reservierteNummer);
  plan := AAuftrag.ErzeugeBeziehungsPlan(reservierteNummer);
  for i := 0 to High(plan) do
    if (plan[i].PersonNummer <= 0) or (plan[i].Wert < 0) or
       (plan[i].PartnerNummer < 0) then
      raise Exception.Create('Der Personen-Beziehungsplan ist ungueltig.');

  { Bestehende Eingaben der aktuellen Person werden vor dem isolierten
    Personen/Beziehungs-Commit nach dem bisherigen Hostverhalten gesichert. }
  if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
    DataModule2.tblPersonen.Post;
  ruecksprungNummer := DataModule2.tblPersonenNummer.AsInteger;

  datenbank := DataModule2.tblPersonen.OpenDatabase;
  try
    if (datenbank = nil) or (DataModule2.tblPersonen.Database <> datenbank) or
       (DataModule2.tblPersonen2.Database <> datenbank) or
       (DataModule2.tblNummernReserve.Database <> datenbank) or
       (DataModule2.tblEhen.Database <> datenbank) then
      raise Exception.Create('Personen- und Beziehungsdaten liegen nicht auf derselben BDE-Datenbank.');

    if datenbank.InTransaction then
      raise Exception.Create('Personenentwurf kann nicht innerhalb einer bereits laufenden BDE-Transaktion bestaetigt werden.');
    aufrufEigeneTransaktion := True;
    datenbank.TransIsolation := tiDirtyRead;
    datenbank.StartTransaction;
    try
    DataModule2.tblPersonen.IndexName := '';
    if DataModule2.tblPersonen.FindKey([reservierteNummer]) then
      raise Exception.Create('Die reservierte Personen-Nummer ist bereits vergeben.');
    DataModule2.tblNummernReserve.IndexName := '';
    DataModule2.tblNummernReserve.First;
    while not DataModule2.tblNummernReserve.Eof do
    begin
      if DataModule2.tblNummernReserveNum.AsInteger = reservierteNummer then
      begin
        DataModule2.tblNummernReserve.Delete;
        Break;
      end;
      DataModule2.tblNummernReserve.Next;
    end;
    if reservierteNummer > gIntWert120 then
      gIntWert120 := reservierteNummer;

    DataModule2.tblPersonen.IndexName := '';
    if not DataModule2.tblPersonen.FindKey([AAuftrag.AktuellePersonNummer]) then
      raise Exception.Create('Die Bezugsperson konnte beim Bestaetigen nicht gefunden werden.');

    if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen.Post;
    DataModule2.tblPersonen.Append;
    DataModule2.tblPersonenNummer.AsInteger := reservierteNummer;
    DataModule2.tblPersonenVater.AsInteger := StrToIntDef(AAuftrag.Feldwert('Vater'), 0);
    DataModule2.tblPersonenMutter.AsInteger := StrToIntDef(AAuftrag.Feldwert('Mutter'), 0);
    DataModule2.tblPersonenName.AsString := AAuftrag.Feldwert('Name');
    DataModule2.tblPersonenVornamen.AsString := AAuftrag.Feldwert('Vornamen');
    DataModule2.tblPersonenGeschlecht.AsString := AAuftrag.Feldwert('Geschlecht');
    DataModule2.tblPersonenReligion.AsString := AAuftrag.Feldwert('Religion');
    DataModule2.tblPersonenBeruf.AsString := AAuftrag.Feldwert('Beruf');
    DataModule2.tblPersonenGebtag.AsString := AAuftrag.Feldwert('Gebtag');
    DataModule2.tblPersonenGebmonat.AsString := AAuftrag.Feldwert('Gebmonat');
    DataModule2.tblPersonenGebjahr.AsString := AAuftrag.Feldwert('Gebjahr');
    DataModule2.tblPersonenGebort.AsString := AAuftrag.Feldwert('Gebort');
    DataModule2.tblPersonenTauftag.AsString := AAuftrag.Feldwert('Tauftag');
    DataModule2.tblPersonenTaufmonat.AsString := AAuftrag.Feldwert('Taufmonat');
    DataModule2.tblPersonenTaufjahr.AsString := AAuftrag.Feldwert('Taufjahr');
    DataModule2.tblPersonenTaufort.AsString := AAuftrag.Feldwert('Taufort');
    DataModule2.tblPersonenTaufpat.AsString := AAuftrag.Feldwert('Taufpat');
    DataModule2.tblPersonenLebensort.AsString := AAuftrag.Feldwert('Lebensort');
    DataModule2.tblPersonenSttag.AsString := AAuftrag.Feldwert('Sttag');
    DataModule2.tblPersonenStmonat.AsString := AAuftrag.Feldwert('Stmonat');
    DataModule2.tblPersonenStjahr.AsString := AAuftrag.Feldwert('Stjahr');
    DataModule2.tblPersonenStort.AsString := AAuftrag.Feldwert('Stort');
    DataModule2.tblPersonenTodesurs.AsString := AAuftrag.Feldwert('Todesurs');
    DataModule2.tblPersonenBegtag.AsString := AAuftrag.Feldwert('Begtag');
    DataModule2.tblPersonenBegmonat.AsString := AAuftrag.Feldwert('Begmonat');
    DataModule2.tblPersonenBegjahr.AsString := AAuftrag.Feldwert('Begjahr');
    DataModule2.tblPersonenBegort.AsString := AAuftrag.Feldwert('Begort');
    DataModule2.tblPersonenQuelleg.AsString := AAuftrag.Feldwert('Quelleg');
    DataModule2.tblPersonenQuellet.AsString := AAuftrag.Feldwert('Quellet');
    DataModule2.tblPersonenQuelles.AsString := AAuftrag.Feldwert('Quelles');
    DataModule2.tblPersonenQuelleb.AsString := AAuftrag.Feldwert('Quelleb');
    DataModule2.tblPersonenQuelle.AsString := AAuftrag.Feldwert('Quelle');
    DataModule2.tblPersonenLebt.AsString := AAuftrag.Feldwert('Lebt');
    DataModule2.tblPersonenNamex.AsString := AAuftrag.Feldwert('Namex');
    DataModule2.tblPersonenIDNR.AsString := AAuftrag.Feldwert('IDNR');
    DataModule2.tblPersonenKistat.AsString := AAuftrag.Feldwert('Kistat');
    DataModule2.tblPersonenHausname.AsString := AAuftrag.Feldwert('Hausname');
    DataModule2.tblPersonenRufname.AsString := AAuftrag.Feldwert('Rufname');
    DataModule2.tblPersonen.Post;

    for i := 0 to High(plan) do
      case plan[i].Art of
        paaElternverweis:
          begin
            if plan[i].PersonNummer = reservierteNummer then
            begin
              DataModule2.tblPersonen.Edit;
              if plan[i].Elternfeld = pefVater then
                DataModule2.tblPersonenVater.AsInteger := plan[i].Wert
              else
                DataModule2.tblPersonenMutter.AsInteger := plan[i].Wert;
              DataModule2.tblPersonen.Post;
            end
            else
            begin
              if not DataModule2.tblPersonen.FindKey([plan[i].PersonNummer]) then
                raise Exception.Create('Person fuer Elternverweis nicht gefunden.');
              DataModule2.tblPersonen.Edit;
              if ((plan[i].Elternfeld = pefVater) and
                  (DataModule2.tblPersonenVater.AsInteger > 0)) or
                 ((plan[i].Elternfeld = pefMutter) and
                  (DataModule2.tblPersonenMutter.AsInteger > 0)) then
                raise Exception.Create('Die Elternstelle ist bereits belegt und wird nicht ueberschrieben.');
              if plan[i].Elternfeld = pefVater then
                DataModule2.tblPersonenVater.AsInteger := plan[i].Wert
              else
                DataModule2.tblPersonenMutter.AsInteger := plan[i].Wert;
              DataModule2.tblPersonen.Post;
            end;
          end;
        paaPartnerverbindung:
          begin
            DataModule2.tblEhen.MasterSource := nil;
            DataModule2.tblEhen.IndexName := '';
            DataModule2.tblEhen.Append;
            DataModule2.tblEhenNummer.AsInteger := plan[i].PersonNummer;
            DataModule2.tblEhenEpnum.AsInteger := plan[i].PartnerNummer;
            DataModule2.tblEhenVerbind.AsString := plan[i].Verbindungsart;
            DataModule2.tblEhen.Post;
          end;
      end;

    if aufrufEigeneTransaktion then
      datenbank.Commit;
    Result := reservierteNummer;
    gIntWert18 := ruecksprungNummer;
    gIntWert16 := reservierteNummer + 1;
    DataModule2.tblEhen.IndexName := 'num';
    DataModule2.tblEhen.MasterSource := DataModule2.dscPersonen;
    DataModule2.tblPersonen.IndexName := '';
    if DataModule2.tblPersonen.FindKey([ruecksprungNummer]) then
      anzeigen;
  except
    if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen.Cancel;
    if DataModule2.tblEhen.State in [dsEdit, dsInsert] then
      DataModule2.tblEhen.Cancel;
    if aufrufEigeneTransaktion and datenbank.InTransaction then
      datenbank.Rollback;
    gIntWert16 := alterNaechsteZaehler;
    gIntWert120 := alterHoechstZaehler;
    DataModule2.tblEhen.MasterSource := nil;
    DataModule2.tblEhen.IndexName := alterTable5Index;
    DataModule2.tblEhen.MasterSource := alterTable5MasterSource;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.FindKey([ruecksprungNummer]);
      raise;
    end;
  finally
    if datenbank <> nil then
      DataModule2.tblPersonen.CloseDatabase(datenbank);
    if not table5SchonOffen then DataModule2.tblEhen.Close;
    if not table4SchonOffen then DataModule2.tblNummernReserve.Close;
    if not table3SchonOffen then DataModule2.tblPersonen2.Close;
    if not table1SchonOffen then DataModule2.tblPersonen.Close;
  end;
end;

function TForm1.PersonenBezugErmitteln: TPersonenBezug;
begin
  Result.Nummer := DataModule2.tblPersonenNummer.AsInteger;
  Result.Geschlecht := DataModule2.tblPersonenGeschlecht.AsString;
  Result.VaterNummer := DataModule2.tblPersonenVater.AsInteger;
  Result.MutterNummer := DataModule2.tblPersonenMutter.AsInteger;
end;

function TForm1.PersonenEntwurfBestaetigen(
  AAuftrag: TNeuePersonAuftrag): Integer;
begin
  Result := BestaetigePersonenEntwurf(AAuftrag);
end;

procedure TForm1.tabenab;
begin
  { The controls are updated again. }
  DataModule2.tblPersonen.EnableControls;
  DataModule2.tblEhen.EnableControls;
end;

procedure TForm1.SicherungsDateieinlesen1Click(Sender: TObject);
begin
  { 005E1D2C: Sicherungs-Datei einlesen. Die eigentliche Einlesearbeit
    ueberlaesst die Methode an Sikoein; danach werden die Nummern-
    Globalen gesetzt, neu1 aktiviert und die Ansicht aktualisiert. }
  pagWert1.ActivePage := tabBearbeiten;
  Sikoein;
  DataModule2.tblPersonen.Last;
  gIntWert16 := DataModule2.tblPersonenNummer.AsInteger + 1;
  gIntWert120 := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblPersonen.First;
  if DataModule2.tblPersonenNummer.AsInteger > 0 then
    neu1.Enabled := True;
  anzeigen;
end;

procedure TForm1.ChristlicheNamenstage1Click(Sender: TObject);
var
  HTMLDatei: TextFile;
  txt: AnsiString;
  anzahl: Integer;
  drittelA: Integer;
  drittelB: Integer;
  i: Integer;
begin
  //005FA138: die Namenstage aus Table11 nach "chnt.xml" schreiben;
  //die Namen werden in drei Spalten je ein Drittel erzeugt.
  gModus := 'CHNT';
  pagWert1.ActivePage := tabBearbeiten;
  speich1;
  { B3.4b/M7: das Original schrieb 'chnt.xml' relativ in das
    Arbeitsverzeichnis, Browser() liest aber gDatenPfad + 'chnt.xml'.
    Bei getrenntem Datenordner landete die erzeugte Datei sonst im fremden
    CWD und die Anzeige zeigte die alte Datei. Der Dateiname selbst bleibt
    unveraendert; nur die Pfadbasis folgt gDatenPfad. }
  System.Assign(HTMLDatei, gDatenPfad + 'chnt.xml');
  Rewrite(HTMLDatei);
  try
    WriteLn(HTMLDatei, '<?xml version="1.0" encoding=' + #$22 + 'ISO-8859-1' + #$22 + '?>');
    WriteLn(HTMLDatei, '<?xml-StyleSheet type=' + #$22 + 'text/css' + #$22 +
      ' href=' + #$22 + gDatenPfad + 'style.css' + #$22 + ' ?>');
    WriteLn(HTMLDatei, '<!--Converted from AHNENWIN 5.1 (2013) by Heribert Reitmeier-->');
    WriteLn(HTMLDatei, '<tbcnt>');
    WriteLn(HTMLDatei, '<ues>Christliche Namenstage</ues>');
    WriteLn(HTMLDatei, '<strich></strich>');
    DataModule2.tblNamenstage.Open;
    DataModule2.tblNamenstage.First;
    anzahl := DataModule2.tblNamenstage.RecordCount;
    drittelA := Round(anzahl / 3) + 1;
    drittelB := Round(anzahl / 3) * 2 + 1;
    i := 1;
    //005FA4C3: die Schleife laeuft ueber Round(anzahl/3) Zeilen;
    //nicht ueber Eof - FindKey([i]) setzt den Cursor immer wieder
    //zurueck, daher endete die Eof-Schleife nie (App haengt).
    while i <= Round(anzahl / 3) do
    begin
      // erste Spalte (005FA2B2): FindKey mit dem aktuellen Index,
      // das Original setzt hier kein IndexName - 'num' existiert bei
      // chnt.db nicht und lieferte "Index num".
      DataModule2.tblNamenstage.FindKey([i]);
      txt := '<tblcnt><tab>' + DataModule2.tblNamenstageFELD001.AsString + '</tab>';
      WriteLn(HTMLDatei, txt);
      WriteLn(HTMLDatei, '<tabcnt>' + DataModule2.tblNamenstageFELD002.AsString +
        '.' + DataModule2.tblNamenstageFELD003.AsString + '.</tabcnt>');
      // zweite Spalte
      DataModule2.tblNamenstage.FindKey([drittelA]);
      WriteLn(HTMLDatei, '<tab>' + DataModule2.tblNamenstageFELD001.AsString + '</tab>');
      WriteLn(HTMLDatei, '<tabcnt>' + DataModule2.tblNamenstageFELD002.AsString +
        '.' + DataModule2.tblNamenstageFELD003.AsString + '.</tabcnt>');
      // dritte Spalte
      DataModule2.tblNamenstage.FindKey([drittelB]);
      WriteLn(HTMLDatei, '<tab>' + DataModule2.tblNamenstageFELD001.AsString + '</tab>');
      WriteLn(HTMLDatei, '<tabcnt>' + DataModule2.tblNamenstageFELD002.AsString +
        '.' + DataModule2.tblNamenstageFELD003.AsString + '.</tabcnt></tblcnt>');
      //005FA34B / 005FA3FC / 005FA4AF: alle drei Spaltenzaehler
      //ruecken, das Original ruft kein Table11.Next.
      Inc(i);
      Inc(drittelA);
      Inc(drittelB);
    end;
    WriteLn(HTMLDatei, '<HR></HR>');
    WriteLn(HTMLDatei, 'AHNENWIN 5.1 / ' + DateToStr(Now));
    WriteLn(HTMLDatei, '</tbcnt>');
  finally
    CloseFile(HTMLDatei);
  end;
  Form10.BereiteNamenstageVor;
  Browser(gDatenPfad + 'chnt.xml');
end;

procedure TForm1.FamGrafik1Click(Sender: TObject);
begin
  pagWert1.ActivePage := tabBearbeiten;

  aus1.Click;

  Form11.Show;

end;

procedure TForm1.famblattx_daten(const APraefix: AnsiString);
var
  einrueckung: AnsiString;                //[ebp-10] = 14 Leerzeichen (5F50FC)
  infoText: AnsiString;                 //[ebp-0C] = ', Religion (ID: n)'
  quellenText: AnsiString;               //[ebp-14] = ' [Quelle]'
  ursachenText: AnsiString;              //[ebp-8]  = ' (Todesursache)'
  alterText: AnsiString;                //[ebp-18] = ' (Alter)'
  textPuffer, datumText: AnsiString;           //Temp-Strings / datumNormalisieren
  kommentarIndex: Integer;                      //[ebp-24] Kommentar-Zeilenloop
  personenNummer: Integer;                 //EDI = Table17Nummer (944)
  zeilenText: AnsiString;                 //[ebp-1C] aufgebaute Ehe-Zeile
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
    einrueckung := '              ';                          //005F2FA8 (14 Spaces)
    infoText := '';                                        //005F2FAD
    //005F2FB5-005F2FCC: CheckBox7 (318) + Religion (88C) ->
    //', <Religion>' an die Namenszeile.
    if Form17.chkBekenntnis.Checked and
       (Trim(DataModule2.tblPersonen6Religion.AsString) <> '') then
      infoText := ', ' + DataModule2.tblPersonen6Religion.AsString; //005F300A
    //005F300F-005F306B: CheckBox1 (300) + IDNR (900) ->
    //' (ID: <IDNR>)'.
    if Form17.chkIDs.Checked and
       (DataModule2.tblPersonen6IDNR.AsString <> '') then
      infoText := infoText + ' (ID: ' + DataModule2.tblPersonen6IDNR.AsString + ')'; //005F3066
    Writeln(TextFile(gHtmlDatei), '<DL><DT>');       //005F307A
    //005F3084-005F319D: Namenszeile, je nach CheckBox9 (340) mit
    //oder ohne '(DS <Nummer>)'.
    ucase(DataModule2.tblPersonen6Name.AsString, textPuffer);       //005F30C1/005F3151
    if Form17.chkDatensatzNr.Checked then
      Writeln(TextFile(gHtmlDatei), APraefix + '<b>' + textPuffer + ' ' +
        DataModule2.tblPersonen6Vornamen.AsString + ' (DS ' +
        IntToStr(DataModule2.tblPersonen6Nummer.AsInteger) + ')' +
        infoText + '</B><BR>')                            //005F3120 (@LStrCatN 10)
    else
      Writeln(TextFile(gHtmlDatei), APraefix + '<b>' + textPuffer + ' ' +
        DataModule2.tblPersonen6Vornamen.AsString + infoText +
        '</B><BR>');                                   //005F318E (@LStrCatN 7)
    Writeln(TextFile(gHtmlDatei), '</DT><DD>');               //005F31AC
    //005F31B6-005F322C: CheckBox2 (304) + Quelle (93C) ->
    //'Qu.: <Quelle><BR>'.
    if Form17.chkQuellen.Checked and
       (Trim(DataModule2.tblPersonen6Quelle.AsString) <> '') then
      Writeln(TextFile(gHtmlDatei), 'Qu.: ' +
        DataModule2.tblPersonen6Quelle.AsString + '<BR>');   //005F3222
    //005F32BD-005F32B8: CheckBox14 (32C) + Namex (8FC) ->
    //'Schreibweisen: <Namex><BR>'.
    if Form17.chkAndereSchreibweisen.Checked and
       (Trim(DataModule2.tblPersonen6Namex.AsString) <> '') then
      Writeln(TextFile(gHtmlDatei), 'Schreibweisen: ' +
        Trim(DataModule2.tblPersonen6Namex.AsString) + '<BR>'); //005F32A1
    //005F32C4-005F3349: CheckBox11 (320) + Beruf (890).
    if Form17.chkBeruf.Checked and
       (Trim(DataModule2.tblPersonen6Beruf.AsString) <> '') then
      Writeln(TextFile(gHtmlDatei), einrueckung +
        DataModule2.tblPersonen6Beruf.AsString + '<BR>');    //005F332F
    //005F334E-005F33D5: CheckBox13 (328) + Hausname (908).
    if Form17.chkHofname.Checked and
       (Trim(DataModule2.tblPersonen6Hausname.AsString) <> '') then
      Writeln(TextFile(gHtmlDatei), einrueckung +
        DataModule2.tblPersonen6Hausname.AsString + '<BR>'); //005F33C0
    //005F33DF-005F35B8: Geburt - nur wenn Gebjahr (89C) oder
    //Gebort (8A0) vorhanden; Quelleg (8E0) als ' [...]' wenn
    //CheckBox2 gesetzt; Table13.IndexName := '' vor dem FindKey.
    if (DataModule2.tblPersonen6Gebjahr.AsString <> '') or
       (DataModule2.tblPersonen6Gebort.AsString <> '') then
    begin
      quellenText := '';
      if Form17.chkQuellen.Checked and
         (Trim(DataModule2.tblPersonen6Quelleg.AsString) <> '') then
        quellenText := ' [' + DataModule2.tblPersonen6Quelleg.AsString + ']'; //005F3494
      DataModule2.tblOrte.IndexName := '';              //005F34A3
      datumNormalisieren(DataModule2.tblPersonen6Gebtag.AsString + '.' +
        DataModule2.tblPersonen6Gebmonat.AsString + '.' +
        DataModule2.tblPersonen6Gebjahr.AsString, datumText);     //005F354C/005F355D
      Writeln(TextFile(gHtmlDatei), einrueckung + '* ' + datumText + ' ' +
        DataModule2.tblPersonen6Gebort.AsString + quellenText + '<BR>'); //005F3594
    end;
    //005F35B8-005F37BD: Taufe - analog mit Taufjahr (8AC) /
    //Taufort (8B0), FindKey in Table13 und Quellet (8E4).
    if (DataModule2.tblPersonen6Taufjahr.AsString <> '') or
       (DataModule2.tblPersonen6Taufort.AsString <> '') then
    begin
      quellenText := '';
      if Form17.chkQuellen.Checked and
         (Trim(DataModule2.tblPersonen6Quellet.AsString) <> '') then
        quellenText := ' [' + DataModule2.tblPersonen6Quellet.AsString + ']'; //005F366D
      DataModule2.tblOrte.FindKey([DataModule2.tblPersonen6Taufort.AsString]); //005F36E4
      datumNormalisieren(DataModule2.tblPersonen6Tauftag.AsString + '.' +
        DataModule2.tblPersonen6Taufmonat.AsString + '.' +
        DataModule2.tblPersonen6Taufjahr.AsString, datumText);     //005F3751/005F3762
      Writeln(TextFile(gHtmlDatei), einrueckung + '~ ' + datumText + ' ' +
        DataModule2.tblPersonen6Taufort.AsString + quellenText + '<BR>'); //005F3793
    end;
    //005F37BD-005F3853: CheckBox4 (30C) + Taufpat (8B4).
    if Form17.chkTaufpaten.Checked and
       (Trim(DataModule2.tblPersonen6Taufpat.AsString) <> '') then
      Writeln(TextFile(gHtmlDatei), einrueckung + '   Taufpate(n): ' +
        DataModule2.tblPersonen6Taufpat.AsString + '<BR>');   //005F3834
    //005F3853-005F390D: Todesursache (8CC) als ' (...)' wenn
    //CheckBox8 (31C) gesetzt ist.
    ursachenText := '';
    if Form17.chkTodesursachen.Checked and
       (Trim(DataModule2.tblPersonen6Todesurs.AsString) <> '') then
      ursachenText := ' (' + DataModule2.tblPersonen6Todesurs.AsString + ')'; //005F38CC
    //005F390D-005F3B0D: Sterben - Jahr (8C4) oder Ort (8C8).
    if (DataModule2.tblPersonen6Stjahr.AsString <> '') or
       (DataModule2.tblPersonen6Stort.AsString <> '') then
    begin
      //Alter (92C) und Quelles (8E8) als eigene Klammern.
      alterText := '';
      if Form17.chkSterbeAlter.Checked and
         (DataModule2.tblPersonen6Alter.AsString <> '') then
        alterText := ' (' + DataModule2.tblPersonen6Alter.AsString + ')';   //005F3975
      quellenText := '';
      if Form17.chkQuellen.Checked and
         (Trim(DataModule2.tblPersonen6Quelles.AsString) <> '') then
        quellenText := ' [' + DataModule2.tblPersonen6Quelles.AsString + ']'; //005F39F3
      DataModule2.tblOrte.FindKey([DataModule2.tblPersonen6Stort.AsString]); //005F3A2E
      datumNormalisieren(DataModule2.tblPersonen6Sttag.AsString + '.' +
        DataModule2.tblPersonen6Stmonat.AsString + '.' +
        DataModule2.tblPersonen6Stjahr.AsString, datumText);      //005F3A96/005F3AA6
      Writeln(TextFile(gHtmlDatei), einrueckung + '+ ' + datumText + ' ' +
        DataModule2.tblPersonen6Stort.AsString + ursachenText + alterText +
        quellenText + '<BR>');                             //005F3AEE (@LStrCatN 9)
    end;
    //005F3B0D-005F3D12: Beginn - Jahr (8D8) oder Ort (8DC),
    //Quelleb (8EC) als ' [...]', FindKey in Table13.
    if (DataModule2.tblPersonen6Begjahr.AsString <> '') or
       (DataModule2.tblPersonen6Begort.AsString <> '') then
    begin
      quellenText := '';
      if Form17.chkQuellen.Checked and
         (Trim(DataModule2.tblPersonen6Quelleb.AsString) <> '') then
        quellenText := ' [' + DataModule2.tblPersonen6Quelleb.AsString + ']'; //005F3BC2
      DataModule2.tblOrte.FindKey([DataModule2.tblPersonen6Begort.AsString]); //005F3C39
      datumNormalisieren(DataModule2.tblPersonen6Begtag.AsString + '.' +
        DataModule2.tblPersonen6Begmonat.AsString + '.' +
        DataModule2.tblPersonen6Begjahr.AsString, datumText);     //005F3CA1/005F3CB1
      Writeln(TextFile(gHtmlDatei), einrueckung + '# ' + datumText + ' ' +
        DataModule2.tblPersonen6Begort.AsString + quellenText + '<BR>'); //005F3CF3
    end;
    //005F3D12-005F3D8A: Lebensort (8B8).
    if Trim(DataModule2.tblPersonen6Lebensort.AsString) <> '' then
      Writeln(TextFile(gHtmlDatei), einrueckung + 'Lebt(e) in ' +
        DataModule2.tblPersonen6Lebensort.AsString + '<BR>'); //005F3D70
    //005F3D8F-005F3E9C: CheckBox3 (308) + Kommentar (8F0) - der
    //Memo-Text wird ueber FieldByName('kommentar') in Memo1
    //kopiert und zeilenweise mit '<BR>' geschrieben.
    if Form17.chkTexte.Checked and
       (DataModule2.tblPersonen6Kommentar.AsString <> '') then
    begin
      BearbeitenFrame.memKommentar.Width := TextFrame.dbmKommentar.Width;                    //005F3D36
      BearbeitenFrame.memKommentar.Font.Size := TextFrame.dbmKommentar.Font.Size;            //005F3DF9
      BearbeitenFrame.memKommentar.Clear;                                     //005F3E06
      BearbeitenFrame.memKommentar.Lines.Assign(
        DataModule2.tblPersonen6.FieldByName('kommentar'));  //005F3E2E
      for kommentarIndex := 0 to BearbeitenFrame.memKommentar.Lines.Count - 1 do         //005F3E45/005F3E9C
        Writeln(TextFile(gHtmlDatei),
          BearbeitenFrame.memKommentar.Lines[kommentarIndex] + '<BR>');                  //005F3E77
    end;
    //005F3E9E-005F4B1A: Ehe-Zeilen - nur wenn der Praefix einen
    //Punkt enthaelt ('1. ...' = Generationsebene) und CheckBox12
    //(324) gesetzt ist. Table18 [140] enthaelt die Ehen.
    if (Pos('. ', APraefix) > 0) and Form17.chkEhenKinder.Checked then
    begin
      DataModule2.tblEhen4.Open;
      DataModule2.tblEhen4.IndexName := 'num';           //005F3EAB
      DataModule2.tblPersonen7.IndexName := '';              //005F3EBA
      if DataModule2.tblEhen4.FindKey(
           [DataModule2.tblPersonen6Nummer.AsInteger]) then   //005F3F1B
      begin
        while (not DataModule2.tblEhen4.EOF) and
              (DataModule2.tblEhen4Nummer.AsInteger =
               DataModule2.tblPersonen6Nummer.AsInteger) do
        begin
          //005F3F2D-005F43A1: Text der Ehe-Zeile aus den
          //Ehefeldern und dem Partner in Table17.
          zeilenText := '';
          if (Trim(DataModule2.tblEhen4Sajahr.AsString) <> '') or
             (Trim(DataModule2.tblEhen4Saort.AsString) <> '') then
          begin
            datumNormalisieren(DataModule2.tblEhen4Satag.AsString + '.' +
              DataModule2.tblEhen4Samonat.AsString + '.' +
              DataModule2.tblEhen4Sajahr.AsString, datumText);  //005F4009
            zeilenText := 'oo (S) ' + datumText + ' ' +
                     DataModule2.tblEhen4Saort.AsString + ': '; //005F403F
          end
          else if (Trim(DataModule2.tblEhen4Hjahr.AsString) <> '') or
                  (Trim(DataModule2.tblEhen4Hort.AsString) <> '') then
          begin
            datumNormalisieren(DataModule2.tblEhen4Htag.AsString + '.' +
              DataModule2.tblEhen4Hmonat.AsString + '.' +
              DataModule2.tblEhen4Hjahr.AsString, datumText);  //005F4171/005F4227
            if Pos('Ehes', DataModule2.tblEhen4Verbind.AsString) > 0 then
            begin
              if DataModule2.tblEhen4Verbind.AsString = 'HK' then
                zeilenText := 'oo (K) ' + datumText + ' ' +
                         DataModule2.tblEhen4Hort.AsString + ' '
              else
                zeilenText := 'oo ' + datumText + ' ' +
                         DataModule2.tblEhen4Hort.AsString + ' ';
            end
            else
              zeilenText := 'o-o ' + datumText + ' ' +
                       DataModule2.tblEhen4Hort.AsString + ': ';
          end
          else
          begin
            if Pos('Ehes', DataModule2.tblEhen4Verbind.AsString) > 0 then
              zeilenText := 'oo : '                         //005F434C
            else
              zeilenText := 'o-o ' + DataModule2.tblEhen4Hjahr.AsString +
                       ' ' + DataModule2.tblEhen4Hort.AsString + ': ';
          end;
          //005F43A1-005F448A: Partner aus Table17 [13C] anhand
          //Epnum (4CC) - Name gross, Vorname, Beruf.
          if DataModule2.tblPersonen7.FindKey(
               [DataModule2.tblEhen4Epnum.AsInteger]) then //005F43CB
          begin
            ucase(DataModule2.tblPersonen7Name.AsString, textPuffer); //005F43F9
            zeilenText := zeilenText + textPuffer + ' ' +
                     DataModule2.tblPersonen7Vornamen.AsString;
            if Trim(DataModule2.tblPersonen7Beruf.AsString) <> '' then
              zeilenText := zeilenText + ', ' +
                       DataModule2.tblPersonen7Beruf.AsString; //005F4485
          end;
          personenNummer := DataModule2.tblPersonen7Nummer.AsInteger; //005F4497 (EDI)
          //005F44BF-005F4766: Eltern des Partners als '&lt'/'&gt'
          //(Vater 948, Mutter 94C), dazwischen jeweils FindKey zurueck.
          if (DataModule2.tblPersonen7Vater.AsInteger > 0) or
             (DataModule2.tblPersonen7Mutter.AsInteger > 0) then
          begin
            if DataModule2.tblPersonen7Vater.AsInteger > 0 then
            begin
              DataModule2.tblPersonen7.FindKey(
                [DataModule2.tblPersonen7Vater.AsInteger]);    //005F44FE
              ucase(DataModule2.tblPersonen7Name.AsString, textPuffer);
              zeilenText := zeilenText + ' &lt' + textPuffer + ' ' +
                       DataModule2.tblPersonen7Vornamen.AsString;
              if Trim(DataModule2.tblPersonen7Beruf.AsString) <> '' then
                zeilenText := zeilenText + ', ' +
                         DataModule2.tblPersonen7Beruf.AsString;
              DataModule2.tblPersonen7.FindKey([personenNummer]);    //005F4610
              zeilenText := zeilenText + '/';                       //005F45EE
            end
            else
              zeilenText := zeilenText + '/';
            if DataModule2.tblPersonen7Mutter.AsInteger > 0 then
            begin
              DataModule2.tblPersonen7.FindKey(
                [DataModule2.tblPersonen7Mutter.AsInteger]);   //005F4654
              ucase(DataModule2.tblPersonen7Name.AsString, textPuffer);
              zeilenText := zeilenText + textPuffer + ' ' +
                       Trim(DataModule2.tblPersonen7Vornamen.AsString);
              if Trim(DataModule2.tblPersonen7Beruf.AsString) <> '' then
                zeilenText := zeilenText + ', ' +
                         DataModule2.tblPersonen7Beruf.AsString;
              zeilenText := zeilenText + '&gt';                     //005F473F
            end
            else
              zeilenText := zeilenText + '&gt;';
            DataModule2.tblPersonen7.FindKey([personenNummer]);      //005F4761
          end;
          //005F4766-005F4AAB: Geburts-/Tauf-/Sterbedaten des
          //Partners aus Table17 (964..970 / 974..980 / 98C..998).
          if (Trim(DataModule2.tblPersonen7Gebjahr.AsString) <> '') or
             (Trim(DataModule2.tblPersonen7Gebort.AsString) <> '') then
          begin
            datumNormalisieren(DataModule2.tblPersonen7Gebtag.AsString + '.' +
              DataModule2.tblPersonen7Gebmonat.AsString + '.' +
              DataModule2.tblPersonen7Gebjahr.AsString, datumText); //005F483D
            zeilenText := zeilenText + ' * ' + datumText + ' ' +
                     DataModule2.tblPersonen7Gebort.AsString;
          end;
          if (Trim(DataModule2.tblPersonen7Taufjahr.AsString) <> '') or
             (Trim(DataModule2.tblPersonen7Taufort.AsString) <> '') then
          begin
            datumNormalisieren(DataModule2.tblPersonen7Tauftag.AsString + '.' +
              DataModule2.tblPersonen7Taufmonat.AsString + '.' +
              DataModule2.tblPersonen7Taufjahr.AsString, datumText); //005F494F
            zeilenText := zeilenText + ' ~ ' + datumText + ' ' +
                     DataModule2.tblPersonen7Taufort.AsString;
          end;
          if (Trim(DataModule2.tblPersonen7Stjahr.AsString) <> '') or
             (Trim(DataModule2.tblPersonen7Stort.AsString) <> '') then
          begin
            DataModule2.tblOrte.FindKey(
              [DataModule2.tblPersonen7Stort.AsString]);       //005F49F7
            datumNormalisieren(DataModule2.tblPersonen7Sttag.AsString + '.' +
              DataModule2.tblPersonen7Stmonat.AsString + '.' +
              DataModule2.tblPersonen7Stjahr.AsString, datumText); //005F4A75
            zeilenText := zeilenText + ' + ' + datumText + ' ' +
                     DataModule2.tblPersonen7Stort.AsString;
          end;
          Writeln(TextFile(gHtmlDatei), zeilenText + '<BR>'); //005F4ACE
          DataModule2.tblEhen4.Next;                        //005F4AE0
          if DataModule2.tblEhen4.EOF then Break;
        end;
      end;
    end;
    //005F4B1A-005F5079: Adoptierte Eltern/Kinder aus Table31 [2A4]
    //und der abschliessende </DD></DL>-Tag.
    DataModule2.tblOrte.IndexName := '';                //005F4B24
    textPuffer := '';                                        //005F4B2C (ebp-20)
    if DataModule2.tblPersonen7.FindKey(
         [DataModule2.tblPersonen6Nummer.AsInteger]) then    //005F4B77
    begin
      //005F4B7C-005F4DDD: Kistat (9D4) gesetzt -> die adoptierten
      //Eltern aus Table31 (Av 2B0 / Am 2B4) aufloesen.
      if DataModule2.tblPersonen7Kistat.AsString <> '' then
      begin
        DataModule2.tblAdoptionen.Open;                      //005F4B41
        DataModule2.tblAdoptionen.IndexName := '';           //005F4BB3
        if DataModule2.tblAdoptionen.FindKey(
             [DataModule2.tblPersonen6Nummer.AsInteger]) then //005F4BE2
        begin
          { Original 005F4C19: nur Table17.FindKey([Table31Av]).
            Ein zusaetzliches Table31.FindKey([Av]) schlug fehl
            (Table31 enthaelt nur Nummer=2) und unterdrueckte die
            Adoptionszeile. }
          if DataModule2.tblPersonen7.FindKey(
               [DataModule2.tblAdoptionenAv.AsInteger]) then   //005F4C19
          begin
            textPuffer := DataModule2.tblPersonen7Name.AsString + ' ' +
                    DataModule2.tblPersonen7Vornamen.AsString;
            if Trim(DataModule2.tblPersonen7Beruf.AsString) <> '' then
              textPuffer := textPuffer + ', ' + DataModule2.tblPersonen7Beruf.AsString;
            DataModule2.tblPersonen7.FindKey(
              [DataModule2.tblAdoptionenAm.AsInteger]);      //005F4CDE
            if DataModule2.tblPersonen7.FindKey(
                 [DataModule2.tblAdoptionenAm.AsInteger]) then //005F4CE5
            begin
              if Trim(textPuffer) <> '' then textPuffer := textPuffer + ' und '; //005F4CF9
              textPuffer := textPuffer + DataModule2.tblPersonen7Name.AsString +
                      ' ' + DataModule2.tblPersonen7Vornamen.AsString;
              if Trim(DataModule2.tblPersonen7Beruf.AsString) <> '' then
                textPuffer := textPuffer + ', ' +
                        DataModule2.tblPersonen7Beruf.AsString;
            end;
          end;
          if Trim(textPuffer) <> '' then
          begin
            Writeln(TextFile(gHtmlDatei),
              'adoptiert von ' + textPuffer + '<BR>');       //005F4DBE
            Inc(gSachZeilenZaehler);                        //005F4DE2
          end;
        end;
      end;
      //005F4DE4-005F5060: adoptierte Kinder - Index 'adopv'
      //(maennlich) bzw. 'adopm' (weiblich), Namensliste mit '; '.
      textPuffer := '';                                      //005F4DE7
      DataModule2.tblAdoptionen.Open;                        //005F4DF4
      if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'M' then
        DataModule2.tblAdoptionen.IndexName := 'adopv';      //005F4E3C
      if UpperCase(DataModule2.tblPersonen6Geschlecht.AsString) = 'W' then
        DataModule2.tblAdoptionen.IndexName := 'adopm';      //005F4E84
      kommentarIndex := 1;                                        //005F4E89 (ESI)
      if DataModule2.tblAdoptionen.FindKey(
           [DataModule2.tblPersonen6Nummer.AsInteger]) then  //005F4EB8
      begin
        repeat
          if DataModule2.tblPersonen7.FindKey(
               [DataModule2.tblAdoptionenNummer.AsInteger]) then //005F4EF4
          begin
            if kommentarIndex > 1 then textPuffer := textPuffer + '; ';       //005F4F0E
            textPuffer := textPuffer + DataModule2.tblPersonen7Name.AsString +
                    ' ' + DataModule2.tblPersonen7Vornamen.AsString;
            if Trim(DataModule2.tblPersonen7Beruf.AsString) <> '' then
              textPuffer := textPuffer + ', ' +
                      DataModule2.tblPersonen7Beruf.AsString;
            Inc(kommentarIndex);                                  //005F4FA4
          end;
          DataModule2.tblAdoptionen.Next;                    //005F4FAD
          if DataModule2.tblAdoptionen.EOF then Break;
        until (DataModule2.tblAdoptionenAv.AsInteger <>
               DataModule2.tblPersonen6Nummer.AsInteger) and
              (DataModule2.tblAdoptionenAm.AsInteger <>
               DataModule2.tblPersonen6Nummer.AsInteger);    //005F5005
        if Trim(textPuffer) <> '' then
        begin
          Writeln(TextFile(gHtmlDatei),
            'adoptierte: ' + textPuffer + '<BR>');           //005F503A
          Inc(gSachZeilenZaehler);                          //005F505E
        end;
      end;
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
  nummer := DataModule2.tblPersonenNummer.AsInteger;
  aus1.Click;
  try
    Screen.Cursor := crHourGlass;
    BearbeitenFrame.lblWert19.Show;
    listen_akt;
    BearbeitenFrame.lblWert19.Visible := False;
  finally
    Screen.Cursor := crDefault;
  end;
  DataModule2.tblPersonen.Last;
  DataModule2.tblPersonen.First;
  DataModule2.tblPersonen.FindKey([nummer]);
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
  nummer := DataModule2.tblPersonenNummer.AsInteger;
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
  z: AnsiChar;
  faktor: Extended;
  jpgneu, bmpneu, jpgalt, bmpalt: AnsiString;
begin
  //005FAC9C: Bild der Person mit UpDown durchblaettern. AButton
  //entscheidet die Richtung (0 = vor, 1 = zurueck).
  z := Chr(gIntWert129);
  { B4.3: Pfad/Namensbildung und Dateipruefung liegen im Service. }
  if Ord(AButton) = 0 then
    if TBildService.DateiVorhanden(TBildService.BildDatei(gDatenPfad,
       DataModule2.tblPersonenNummer.AsInteger, Chr(Ord(z) + 1), '.jpg')) then
      gIntWert129 := gIntWert129 + 1;
  if Ord(AButton) = 1 then
    if gIntWert129 > Ord('a') then
      gIntWert129 := gIntWert129 - 1;

  jpgneu := TBildService.BildDatei(gDatenPfad,
    DataModule2.tblPersonenNummer.AsInteger, Chr(gIntWert129), '.jpg');
  bmpneu := TBildService.BildDatei(gDatenPfad,
    DataModule2.tblPersonenNummer.AsInteger, Chr(gIntWert129), '.bmp');
  jpgalt := TBildService.BildDatei(gDatenPfad,
    DataModule2.tblPersonenNummer.AsInteger, z, '.jpg');
  bmpalt := TBildService.BildDatei(gDatenPfad,
    DataModule2.tblPersonenNummer.AsInteger, z, '.bmp');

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

{ Ehezeilen aus Table10 (MRG.DB) fuer Vater/Schwiegervater der
  Startperson - 005F6D06..005F74A3 und 005F87D7..005F8F48.
  Original-Strings: 'oo (S) ' (ohne Doppelpunkt), 'oo (K) ', 'oo ',
  'o-o ', 'o|o ', 'TZ: ' (CheckBox6, Offset 314). }
procedure famblEheZeilen10(ANummer: Integer);
var
  datum: AnsiString;
  nameText: AnsiString;
  quell: AnsiString;
  gespeichert: Integer;
begin
  if ANummer <= 0 then
    Exit;
  gespeichert := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblEhen2.Open;
  DataModule2.tblEhen2.IndexName := 'num';
  if not DataModule2.tblEhen2.FindKey([ANummer]) then
    Exit;
  quell := '';
  if Form17.chkQuellen.Checked and
     (Trim(DataModule2.tblEhen2Hqu.AsString) <> '') then
    quell := ' [' + DataModule2.tblEhen2Hqu.AsString + ']';
  if (Trim(DataModule2.tblEhen2Sajahr.AsString) <> '') or
     (Trim(DataModule2.tblEhen2Saort.AsString) <> '') then
  begin
    datum := DataModule2.tblEhen2Satag.AsString + '.' +
      DataModule2.tblEhen2Samonat.AsString + '.' +
      DataModule2.tblEhen2Sajahr.AsString;
    datumNormalisieren(datum, nameText);
    WriteLn(TextFile(gHtmlDatei), 'oo (S): ' + nameText + ' ' +
      DataModule2.tblEhen2Saort.AsString + quell + '<BR>');
    if Form17.chkTrauzeugen.Checked and
       (Trim(DataModule2.tblEhen2Trauz.AsString) <> '') then
      WriteLn(TextFile(gHtmlDatei), 'TZ: ' + DataModule2.tblEhen2Trauz.AsString + '<BR>');
  end;
  if (Trim(DataModule2.tblEhen2Schjahr.AsString) <> '') or
     (Trim(DataModule2.tblEhen2Schort.AsString) <> '') then
  begin
    datum := DataModule2.tblEhen2Schtag.AsString + '.' +
      DataModule2.tblEhen2Schmonat.AsString + '.' +
      DataModule2.tblEhen2Schjahr.AsString;
    datumNormalisieren(datum, nameText);
    WriteLn(TextFile(gHtmlDatei), 'o|o ' + nameText + ' ' +
      DataModule2.tblEhen2Schort.AsString + quell + '<BR>');
  end;
  DataModule2.tblPersonen.FindKey([gespeichert]);
end;

{ Ehezeilen der Startperson aus Table5 (MRG.DB, MasterFields 'Nummer'),
  005F7570..005F8313. Im Original stehen 'oo (S): ', 'TZ: ',
  'oo (K) '/'oo ', 'o-o : ', 'TZ: ', 'o|o ' - die Quellen aus
  Saqu/Hqu/Schqu (CheckBox2/304), Trauzeugen aus Satrauz/Trauz
  (CheckBox6/314). Der aktuelle Table5-Satz muss positioniert sein. }
procedure famblEheZeilen5;
var
  datum, quell, nameText: AnsiString;
  verbind: AnsiString;
begin
  verbind := DataModule2.tblEhenVerbind.AsString;
  //005F7B2C..005F7D2F: Trauung (S)
  quell := '';
  if Form17.chkQuellen.Checked and
     (Trim(DataModule2.tblEhenSaqu.AsString) <> '') then
    quell := ' [' + DataModule2.tblEhenSaqu.AsString + ']';
  if (Trim(DataModule2.tblEhenSajahr.AsString) <> '') or
     (Trim(DataModule2.tblEhenSaort.AsString) <> '') then
  begin
    datum := DataModule2.tblEhenSatag.AsString + '.' +
      DataModule2.tblEhenSamonat.AsString + '.' +
      DataModule2.tblEhenSajahr.AsString;
    datumNormalisieren(datum, nameText);
    WriteLn(TextFile(gHtmlDatei), 'oo (S): ' + nameText + ' ' +
      DataModule2.tblEhenSaort.AsString + quell + '<BR>');       //005F7BD5
    if Form17.chkTrauzeugen.Checked and
       (Trim(DataModule2.tblEhenSatrauz.AsString) <> '') then
      WriteLn(TextFile(gHtmlDatei), 'TZ: ' +
        DataModule2.tblEhenSatrauz.AsString + '<BR>');           //005F7CEC
  end;
  //005F7D39..005F8178: Eheschliessung (H) und Trauzeugen
  quell := '';
  if Form17.chkQuellen.Checked and
     (Trim(DataModule2.tblEhenHqu.AsString) <> '') then
    quell := ' [' + DataModule2.tblEhenHqu.AsString + ']';
  if (Trim(DataModule2.tblEhenHjahr.AsString) <> '') or
     (Trim(DataModule2.tblEhenHort.AsString) <> '') then
  begin
    datum := DataModule2.tblEhenHtag.AsString + '.' +
      DataModule2.tblEhenHmonat.AsString + '.' +
      DataModule2.tblEhenHjahr.AsString;
    datumNormalisieren(datum, nameText);
    if Pos('Ehes', verbind) > 0 then
    begin
      if DataModule2.tblEhenHtag.AsString = 'HK' then
        WriteLn(TextFile(gHtmlDatei), 'oo (K) ' + nameText + ' ' +
          DataModule2.tblEhenHort.AsString + quell + '<BR>')     //005F7EA3
      else
        WriteLn(TextFile(gHtmlDatei), 'oo ' + nameText + ' ' +
          DataModule2.tblEhenHort.AsString + quell + '<BR>');   //005F7F79
    end
    else if Pos('and', verbind) > 0 then
      WriteLn(TextFile(gHtmlDatei), 'o-o ' + nameText + ' ' +
        DataModule2.tblEhenHort.AsString + quell + '<BR>');     //005F8076
    if Form17.chkTrauzeugen.Checked and
       (Trim(DataModule2.tblEhenTrauz.AsString) <> '') then
      WriteLn(TextFile(gHtmlDatei), 'TZ: ' +
        DataModule2.tblEhenTrauz.AsString + '<BR>');            //005F812A
  end;
  //005F8177..005F8313: Scheidung/Trennung (Sch)
  quell := '';
  if Form17.chkQuellen.Checked and
     (Trim(DataModule2.tblEhenSchqu.AsString) <> '') then
    quell := ' [' + DataModule2.tblEhenSchqu.AsString + ']';
  if (Trim(DataModule2.tblEhenSchjahr.AsString) <> '') or
     (Trim(DataModule2.tblEhenSchort.AsString) <> '') then
  begin
    datum := DataModule2.tblEhenSchtag.AsString + '.' +
      DataModule2.tblEhenSchmonat.AsString + '.' +
      DataModule2.tblEhenSchjahr.AsString;
    datumNormalisieren(datum, nameText);
    WriteLn(TextFile(gHtmlDatei), 'o|o ' + nameText + ' ' +
      DataModule2.tblEhenSchort.AsString + quell + '<BR>');     //005F8242
  end;
end;

procedure TForm1.FamblHTML;
var
  startNr: Integer;                            //edi
  nameText, zusatzText, dateiName, textPuffer, filterText: AnsiString; //[ebp-0C]/[-60]/[-5C]
  tuText, alterText: AnsiString;             //Todesursache/Alter-Klammern
  vaterNr, mutterNr, kindNr, kindNr2, gridZeile, gridNummer: Integer;
  hatKindUeberschrift: Boolean;
begin
  { (005F53E4..005F9A19) Familienblatt als HTML-Datei erzeugen:
    die Startperson und ihre Verwandten werden in eine Textdatei
    'fambl.htm' geschrieben und danach im Webbrowser angezeigt.
    Der Frame hat 212 verwaltete Slots, Handler 005F9A09; der
    finally-Koerper raeumt nur Strings -> leerer finally. }
  try
    //005F540F-005F5425: Startnummer und Table1-Index zuruecksetzen.
    startNr := DataModule2.tblPersonenNummer.AsInteger;   //005F5419 (edi)
    kindNr := 1;                                      //005F55EB ([ebp-24])
    DataModule2.tblPersonen.IndexName := '';              //005F5425
    //005F542A-005F54EE: Jahresfilter, wenn gJahresFilter > 1.
    if gJahresFilter > 1 then                       //005F5431
    begin
      filterText := jahrFilterText(gJahresFilter);    //005F5469 (@LStrCatN 4)
      DataModule2.tblPersonen.Filter := filterText;          //005F5478 ([ecx+198])
      DataModule2.tblPersonen.Filtered := True;           //005F5487 ([ecx+190])
      DataModule2.tblPersonen6.Filter := filterText;          //005F54D1
      DataModule2.tblPersonen6.Filtered := True;           //005F54E3
      BearbeitenFrame.dbtNummer.Color := $FFFF;                       //005F54F4 (0FFFF)
    end;
    //005F54F9-005F550A: Startperson in Table1 suchen.
    DataModule2.tblPersonen.FindKey([startNr]);           //005F550A
    //005F550F-005F553B: Titel-Tabelle (530) mit Index 'tit'.
    DataModule2.tblGedcomQuellenTitel.Open;                        //005F5517
    DataModule2.tblGedcomQuellenTitel.IndexName := 'tit';          //005F5529
    DataModule2.tblGedcomQuellenTitel.First;                       //005F5536
    //005F553B-005F55B1: Form10-Schaltflaechen umschalten.
    Form10.BereiteFamilienblattHTMLVor;            //005F554A-005F55AE
    //005F55B3-005F55D5: Nummernpfad um die Startnummer ergaenzern.
    textPuffer := zahl6(DataModule2.tblPersonenNummer.AsInteger); //005F55C3 ([ebp-58])
    gStrTextWert114 := textPuffer + '*';                     //005F55D5 (@LStrCat3)
    //005F55DA-005F55E6: Registerkarte 2 und Ausgabe-Datei.
    pagWert1.ActivePage := tabBearbeiten;            //005F55E6
    dateiName := gDatenPfad + 'fambl.htm';           //005F5600 ([ebp-5C])
    //005F5605-005F561C: Datei anlegen (Original: globaler
    //TTextRec 02536960).
    AssignFile(TextFile(gHtmlDatei), dateiName);                           //005F560D (@Assign)
    Rewrite(TextFile(gHtmlDatei));                                      //005F5617 (@RewritText)
    //005F5621-005F56DA: HTML-Kopf schreiben.
    WriteLn(TextFile(gHtmlDatei), '<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.0//EN//">'); //005F562B
    WriteLn(TextFile(gHtmlDatei), '<link rel="stylesheet" href="' + gDatenPfad +
      'style.css" type="text/css">');                //005F5652 (@LStrCatN 3)
    WriteLn(TextFile(gHtmlDatei), '<!--Converted from AHNENWIN 5.1 (2013) by Heribert Reitmeier-->'); //005F5678
    WriteLn(TextFile(gHtmlDatei), '<HTML>');                             //005F5691
    WriteLn(TextFile(gHtmlDatei), '<BODY>');                             //005F56B7
    WriteLn(TextFile(gHtmlDatei), '<B>Familienblatt</B><HR>');           //005F56D0
    //005F56DF-005F579D: Namenszeile der Startperson mit
    //optionalem Zusatz (Religion/Beruf) und ID.
    nameText := '';                                     //[ebp-0C]
    zusatzText := '';
    if Form17.chkIDs.Checked and
       (DataModule2.tblPersonenIDNR.AsString <> '') then   //005F576E
      zusatzText := ' (ID: ' +
        DataModule2.tblPersonenIDNR.AsString + ')';        //005F579D
    if Form17.chkBekenntnis.Checked and
       (Trim(DataModule2.tblPersonenReligion.AsString) <> '') then //005F56FE
      zusatzText := ', ' + DataModule2.tblPersonenReligion.AsString + zusatzText; //005F573C
    //005F57A0-005F579D: Beruf (550) und Hausname (5C8) optional
    //an zusatzText haengen.
    if Form17.chkBeruf.Checked and
       (Trim(DataModule2.tblPersonenBeruf.AsString) <> '') then      //005F57B4
      zusatzText := zusatzText + ', ' + DataModule2.tblPersonenBeruf.AsString; //005F57FA
    if Form17.chkHofname.Checked and
       (Trim(DataModule2.tblPersonenHausname.AsString) <> '') then   //005F5816
      zusatzText := zusatzText + ', ' + DataModule2.tblPersonenHausname.AsString; //005F586E
    //005F5873-005F59A3: Lebensdaten in Klammern hinter den Namen.
    if Trim(DataModule2.tblPersonenGebjahr.AsString) <> '' then      //005F589E
    begin
      zusatzText := zusatzText + ' (' + DataModule2.tblPersonenGebjahr.AsString + ' - ';
      if Trim(DataModule2.tblPersonenStjahr.AsString) <> '' then
        zusatzText := zusatzText + DataModule2.tblPersonenStjahr.AsString + ')'
      else
        zusatzText := zusatzText + ')';
    end
    else if Trim(DataModule2.tblPersonenStjahr.AsString) <> '' then
      zusatzText := zusatzText + ' ( - ' + DataModule2.tblPersonenStjahr.AsString + ')';
    //005F59A3-005F5AEF: Namenszeile; CheckBox9 (340) schaltet
    //auf Grossbuchstaben und haengt ' (DS Nummer)' an.
    if Form17.chkDatensatzNr.Checked then                            //005F59BA
    begin
      ucase(DataModule2.tblPersonenName.AsString, nameText);            //005F59E6
      textPuffer := '<small><B>' + nameText + ' ' +
        DataModule2.tblPersonenVornamen.AsString + ' (DS ' +
        IntToStr(startNr) + ')' + zusatzText + '</B><HR>';         //005F5A4A (@LStrCatN 9)
    end
    else
    begin
      { 005F5A94: the original calls ucase in BOTH branches; without
        CheckBox9 only the '(DS Nummer)' part is omitted. The old
        reconstruction used the raw name and an extra blank. }
      ucase(DataModule2.tblPersonenName.AsString, nameText);            //005F5A94
      textPuffer := '<small><B>' + nameText + ' ' +
        DataModule2.tblPersonenVornamen.AsString + zusatzText + '</B><HR>'; //005F5AD0 (@LStrCatN 6)
    end;
    WriteLn(TextFile(gHtmlDatei), textPuffer);
    //005F5AEF-005F5C19: Quelle (5FC) und Schreibweisen (5BC).
    if Form17.chkQuellen.Checked and
       (DataModule2.tblPersonenQuelle.AsString <> '') then
      WriteLn(TextFile(gHtmlDatei), 'Qu.: ' + DataModule2.tblPersonenQuelle.AsString + '<BR>'); //005F5B52
    if Form17.chkAndereSchreibweisen.Checked and
       (Trim(DataModule2.tblPersonenNamex.AsString) <> '') then
      WriteLn(TextFile(gHtmlDatei), 'Schreibweisen: ' +
        Trim(DataModule2.tblPersonenNamex.AsString) + '<BR>');       //005F5BFA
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
       (DataModule2.tblPersonenNummer.AsInteger = StrToInt(gStrTextWert1)) then
      gStrTextWert16 := gBildPfad;                              //005F5CDB
    //005F5C98-005F5D80: Bild existiert? dann <IMG SRC=...>.
    if FileExists(gStrTextWert16) then
      WriteLn(TextFile(gHtmlDatei), '<IMG SRC="' + gStrTextWert16 +
        '" Border=1 Align=right Height=150>');                  //005F5D26/@LStrCatN
    //005F5D95-005F5F02: Geburtszeile '* TT.MM.JJJJ Ort [Quelle]'
    //mit normalisiertem Datum (datumNormalisieren = 005D31EC).
    zusatzText := '';                                       //[ebp-14]
    if Form17.chkQuellen.Checked and
       (DataModule2.tblPersonenQuelleg.AsString <> '') then
      zusatzText := ' [' + DataModule2.tblPersonenQuelleg.AsString + ']';
    if (Trim(DataModule2.tblPersonenGebjahr.AsString) <> '') or
       (Trim(DataModule2.tblPersonenGebort.AsString) <> '') then //005F5DFE
    begin
      textPuffer := DataModule2.tblPersonenGebtag.AsString + '.' +
        DataModule2.tblPersonenGebmonat.AsString + '.' +
        DataModule2.tblPersonenGebjahr.AsString;              //005F5E96 (@LStrCatN 5)
      datumNormalisieren(textPuffer, nameText);                   //005F5EA7
      WriteLn(TextFile(gHtmlDatei), '* ' + nameText + ' ' + DataModule2.tblPersonenGebort.AsString +
        zusatzText + '<BR>');                               //005F5EE3
    end;
    //005F5F02-005F5F80: Quellet (5A4) als '[Quelle]' merken.
    zusatzText := '';
    if Form17.chkQuellen.Checked and
       (DataModule2.tblPersonenQuellet.AsString <> '') then
      zusatzText := ' [' + DataModule2.tblPersonenQuellet.AsString + ']';
    //005F5F80-005F6086: Taufzeile '~ TT.MM.JJJJ Ort [Quelle]'.
    if (Trim(DataModule2.tblPersonenTaufjahr.AsString) <> '') or
       (Trim(DataModule2.tblPersonenTaufort.AsString) <> '') then
    begin
      textPuffer := DataModule2.tblPersonenTauftag.AsString + '.' +
        DataModule2.tblPersonenTaufmonat.AsString + '.' +
        DataModule2.tblPersonenTaufjahr.AsString;
      datumNormalisieren(textPuffer, nameText);
      WriteLn(TextFile(gHtmlDatei), '~ ' + nameText + ' ' + DataModule2.tblPersonenTaufort.AsString +
        zusatzText + '<BR>');                               //005F6080
    end;
    //005F60AF/005F60C6: '   Taufpate(n): ' aus Taufpat (984) nur bei
    //CheckBox4 (Taufpaten, Offset 30C).
    if Form17.chkTaufpaten.Checked and
       (Trim(DataModule2.tblPersonenTaufpat.AsString) <> '') then
      WriteLn(TextFile(gHtmlDatei), '   Taufpate(n): ' + DataModule2.tblPersonenTaufpat.AsString +
        '<BR>');                                         //005F6113
    //005F6120-005F63B1: Sterbezeile '+ TT.MM.JJJJ Ort [Quelle]'
    //mit Quelles (5A8).
    zusatzText := '';
    if Form17.chkQuellen.Checked and
       (DataModule2.tblPersonenQuelles.AsString <> '') then
      zusatzText := ' [' + DataModule2.tblPersonenQuelles.AsString + ']';
    if (Trim(DataModule2.tblPersonenStjahr.AsString) <> '') or
       (Trim(DataModule2.tblPersonenStort.AsString) <> '') then
    begin
      textPuffer := DataModule2.tblPersonenSttag.AsString + '.' +
        DataModule2.tblPersonenStmonat.AsString + '.' +
        DataModule2.tblPersonenStjahr.AsString;
      datumNormalisieren(textPuffer, nameText);
      { 005F6142/005F61C0: Todesursache (CheckBox8) und Alter
        (CheckBox15) kommen als eigene Klammern VOR der Quelle. }
      tuText := '';
      alterText := '';
      if Form17.chkTodesursachen.Checked and
         (Trim(DataModule2.tblPersonenTodesurs.AsString) <> '') then
        tuText := ' (' + DataModule2.tblPersonenTodesurs.AsString + ')';
      if Form17.chkSterbeAlter.Checked and
         (Trim(DataModule2.tblPersonenAlter.AsString) <> '') then
        alterText := ' (' + DataModule2.tblPersonenAlter.AsString + ')';
      WriteLn(TextFile(gHtmlDatei), '+ ' + nameText + ' ' + DataModule2.tblPersonenStort.AsString +
        tuText + alterText + zusatzText + '<BR>');          //005F63B1
    end;
    //005F63B8-005F655E: Bestattungszeile '# TT.MM.JJJJ Ort
    //[Quelle]' mit Quelleb (5AC).
    zusatzText := '';
    if Form17.chkQuellen.Checked and
       (DataModule2.tblPersonenQuelleb.AsString <> '') then
      zusatzText := ' [' + DataModule2.tblPersonenQuelleb.AsString + ']';
    if (Trim(DataModule2.tblPersonenBegjahr.AsString) <> '') or
       (Trim(DataModule2.tblPersonenBegort.AsString) <> '') then
    begin
      textPuffer := DataModule2.tblPersonenBegtag.AsString + '.' +
        DataModule2.tblPersonenBegmonat.AsString + '.' +
        DataModule2.tblPersonenBegjahr.AsString;
      datumNormalisieren(textPuffer, nameText);
      WriteLn(TextFile(gHtmlDatei), '# ' + nameText + ' ' + DataModule2.tblPersonenBegort.AsString +
        zusatzText + '<BR>');                               //005F655E
    end;
    //005F6565-005F65D8: 'Lebt(e) in ' mit Adr1/PLZ/Ort
    //und Quelleg (5A0).
    if Trim(DataModule2.tblPersonenLebensort.AsString) <> '' then
      WriteLn(TextFile(gHtmlDatei), 'Lebt(e) in ' + DataModule2.tblPersonenLebensort.AsString +
        '<BR>');                                            //005F65E8
    //005F6607/005F661E: Kommentar (5B0) zeilenweise ausgeben, nur
    //bei CheckBox3 (Text(e), Offset 308).
    if Form17.chkTexte.Checked and
       (Trim(DataModule2.tblPersonenKommentar.AsString) <> '') then
    begin
      textPuffer := DataModule2.tblPersonenKommentar.AsString;
      while Pos(#10, textPuffer) > 0 do
      begin
        nameText := Copy(textPuffer, 1, Pos(#10, textPuffer) - 1);
        { Das CR eines CRLF wuerde im Browser keine neue Zeile erzeugen. }
        if (nameText <> '') and (nameText[Length(nameText)] = #13) then
          Delete(nameText, Length(nameText), 1);
        WriteLn(TextFile(gHtmlDatei), nameText + '<BR>');
        Delete(textPuffer, 1, Pos(#10, textPuffer));
      end;
      WriteLn(TextFile(gHtmlDatei), textPuffer + '<BR>');                        //005F66E7
    end;
    //005F6710-005F69FF: Adoption aus Table31 (2A4). Adoptivvater
    //(Av 2B0) und -mutter (Am 2B4) werden in Table17 (13C)
    //aufgesucht und als 'adoptiert von <Name> <Vorname>[, Beruf]'
    //geschrieben.
    textPuffer := '';                                          //[ebp-20]
    { 005F6713-005F6794: die beiden Tabellen erst oeffnen und ihre
      Indizes zuruecksetzen - sonst "Operation bei geschlossener
      Datenmenge nicht ausfuehrbar". }
    DataModule2.tblPersonen7.Open;                                  //005F6723
    DataModule2.tblPersonen7.IndexName := '';                       //005F6732
    DataModule2.tblPersonen7.FindKey([startNr]);                    //005F6758
    DataModule2.tblAdoptionen.Open;                                  //005F6785
    DataModule2.tblAdoptionen.IndexName := '';                       //005F6794
    if DataModule2.tblAdoptionen.FindKey([startNr]) then       //005F67BA
    begin
      if DataModule2.tblAdoptionenAv.AsInteger > 0 then
      begin
        DataModule2.tblPersonen7.FindKey([DataModule2.tblAdoptionenAv.AsInteger]); //005F67E8
        textPuffer := DataModule2.tblPersonen7Name.AsString + ' ' +
          DataModule2.tblPersonen7Vornamen.AsString;          //005F6834
        if Trim(DataModule2.tblPersonen7Beruf.AsString) <> '' then
          textPuffer := textPuffer + ', ' + DataModule2.tblPersonen7Beruf.AsString; //005F687E
      end;
      if DataModule2.tblAdoptionenAm.AsInteger > 0 then
      begin
        DataModule2.tblPersonen7.FindKey([DataModule2.tblAdoptionenAm.AsInteger]); //005F68A4
        if textPuffer <> '' then
          textPuffer := textPuffer + ' und ';                        //005F68BF
        textPuffer := textPuffer + DataModule2.tblPersonen7Name.AsString + ' ' +
          DataModule2.tblPersonen7Vornamen.AsString;          //005F6906
        if Trim(DataModule2.tblPersonen7Beruf.AsString) <> '' then
          textPuffer := textPuffer + ', ' + DataModule2.tblPersonen7Beruf.AsString;
      end;
      if Trim(textPuffer) <> '' then
        WriteLn(TextFile(gHtmlDatei), 'adoptiert von ' + textPuffer + '<BR>');    //005F6984
    end;
    WriteLn(TextFile(gHtmlDatei), '<BR>');                  //005F6C14 (unbedingt)
    //005F6A07-005F6C98: Vater der Startperson aus Table9 (nicht
    //Table17!) - Referenz: Table1Vater=0, daher wird nichts ausgegeben.
    DataModule2.tblPersonen6.IndexName := '';                  //005F6A75/005F6A4A
    DataModule2.tblPersonen6.First;                            //005F6C35
    if (DataModule2.tblPersonenVater.AsInteger > 0) and
       DataModule2.tblPersonen6.FindKey([DataModule2.tblPersonenVater.AsInteger]) then //005F6C88
      famblattx_daten('    Vater : ');                   //005F6C98
    //005F6C9D-005F74E5: Eheschliessungen des Vaters aus
    //Table10 (0A4, Index 'num'); 'oo (S) ', 'oo (K) ', 'oo ',
    //'o-o ' und 'o|o ' mit Datum/Ort und Quellen in '[...]'.
    DataModule2.tblEhen2.Open;                            //005F6C35
    DataModule2.tblEhen2.IndexName := 'num';              //005F6CAA
    if DataModule2.tblEhen2.FindKey([DataModule2.tblPersonenVater.AsInteger]) then //005F6CD0
    begin
      { Das Original vergleicht hier die Epnummer (3B8) mit der Mutter,
        nicht die Nummer - sonst wird die Ehe uebersprungen. }
      if DataModule2.tblEhen2Epnum.AsInteger = DataModule2.tblPersonenMutter.AsInteger then //005F6D00
      begin
        if Pos('Ehes', DataModule2.tblEhen2Verbind.AsString) > 0 then //005F6D24
        begin
          zusatzText := '';
          if Form17.chkQuellen.Checked and
             (Trim(DataModule2.tblEhen2Hqu.AsString) <> '') then
            zusatzText := ' [' + DataModule2.tblEhen2Hqu.AsString + ']';
          if Trim(DataModule2.tblEhen2Hjahr.AsString) <> '' then
          begin
            textPuffer := DataModule2.tblEhen2Htag.AsString + '.' +
              DataModule2.tblEhen2Hmonat.AsString + '.' +
              DataModule2.tblEhen2Hjahr.AsString;
            datumNormalisieren(textPuffer, nameText);
            WriteLn(TextFile(gHtmlDatei), 'oo (S) ' + nameText + ' ' +
              DataModule2.tblEhen2Hort.AsString + zusatzText + '<BR>'); //005F6EAD
          end;
          //HK-Kennung -> 'oo (K) ', sonst 'oo '
          if DataModule2.tblEhen2Htag.AsString = 'HK' then
            WriteLn(TextFile(gHtmlDatei), 'oo (K) ' + DataModule2.tblEhen2Hjahr.AsString +
              ' ' + DataModule2.tblEhen2Hort.AsString + '<BR>')   //005F7086
          else
            WriteLn(TextFile(gHtmlDatei), 'oo ' + DataModule2.tblEhen2Hjahr.AsString +
              ' ' + DataModule2.tblEhen2Hort.AsString + '<BR>');  //005F715C
        end
        else
          WriteLn(TextFile(gHtmlDatei), 'oo <BR>');                         //005F71A? (5F9E60)
        if Pos('geschieden', DataModule2.tblEhen2Verbind.AsString) > 0 then
        begin
          textPuffer := DataModule2.tblEhen2Schtag.AsString + '.' +
            DataModule2.tblEhen2Schmonat.AsString + '.' +
            DataModule2.tblEhen2Schjahr.AsString;
          datumNormalisieren(textPuffer, nameText);
          WriteLn(TextFile(gHtmlDatei), 'o-o ' + nameText + ' ' +
            DataModule2.tblEhen2Schort.AsString + '<BR>'); //005F72C9
        end;
        if Pos('getrennt', DataModule2.tblEhen2Verbind.AsString) > 0 then
        begin
          textPuffer := DataModule2.tblEhen2Schtag.AsString + '.' +
            DataModule2.tblEhen2Schmonat.AsString + '.' +
            DataModule2.tblEhen2Schjahr.AsString;
          datumNormalisieren(textPuffer, nameText);
          WriteLn(TextFile(gHtmlDatei), 'o|o ' + nameText + ' ' +
            DataModule2.tblEhen2Schort.AsString + '<BR>'); //005F7453
        end;
      end;
    end;
    //005F74C1-005F7534: Mutter der Startperson (Referenz: Table1Mutter=0)
    DataModule2.tblPersonen6.First;
    if (DataModule2.tblPersonenMutter.AsInteger > 0) and
       DataModule2.tblPersonen6.FindKey([DataModule2.tblPersonenMutter.AsInteger]) then
      famblattx_daten('    Mutter: ');                   //005F7534
    //005F7539-005F94B0: Ehen der Startperson aus Table5 (MRG.DB,
    //MasterFields 'Nummer' an Table1). Pro Ehe: <hr>, Ehezeilen,
    //Ehepartner (Referenz DS 2 UTE Comp), dessen Vater (DS 3) und
    //Mutter (DS 4), danach die ehelichen Kinder aus Table7.
    DataModule2.tblPersonen6.First;                            //005F7539
    DataModule2.tblEhen.Open;                             //entspr. 005F836E
    DataModule2.tblEhen.IndexName := 'num';
    DataModule2.tblEhen.First;
    if DataModule2.tblEhen.RecordCount > 0 then
    while not DataModule2.tblEhen.Eof do
    begin
      gStrTextWert114 := gStrTextWert114 + IntToStr(DataModule2.tblEhenEpnum.AsInteger) + '*'; //005F7570
      WriteLn(TextFile(gHtmlDatei), '<hr>');             //005F75B7
      famblEheZeilen5;                                   //005F7BD5 ff.
      //005F8313/005F8361: Ehepartner mit leerem Praefix
      DataModule2.tblPersonen6.First;
      if DataModule2.tblPersonen6.FindKey([DataModule2.tblEhenEpnum.AsInteger]) then
      begin
        vaterNr := DataModule2.tblPersonen6Vater.AsInteger;     //[ebp-2C]
        mutterNr := DataModule2.tblPersonen6Mutter.AsInteger;   //[ebp-30]
        famblattx_daten('');                              //005F8361
        //005F871E/005F8797: Vater des Ehepartners (DS 3)
        if vaterNr > 0 then
        begin
          DataModule2.tblPersonen6.First;
          if DataModule2.tblPersonen6.FindKey([vaterNr]) then
            famblattx_daten('    Vater : ');              //005F8797
        end;
        //005F8F7C/005F8FF5: Mutter des Ehepartners (DS 4)
        if mutterNr > 0 then
        begin
          DataModule2.tblPersonen6.First;
          if DataModule2.tblPersonen6.FindKey([mutterNr]) then
            famblattx_daten('    Mutter: ');              //005F8FF5
        end;
      end;
      //005F8FFA-005F94B0: eheliche Kinder aus Table7. Die
      //Ueberschriften erscheinen nur beim ersten Treffer (edi=1),
      //in der Referenz gibt es keine Kinder -> keine Ueberschrift.
      DataModule2.tblPersonen4.Open;                            //vor First (VCL-Bereich 004F....)
      DataModule2.tblPersonen4.First;
      hatKindUeberschrift := False;                      //edi=1 (005F9007)
      if UpperCase(DataModule2.tblPersonenGeschlecht.AsString) = 'M' then
      begin
        while not DataModule2.tblPersonen4.Eof do
        begin
          if (DataModule2.tblPersonen4Mutter.AsInteger = DataModule2.tblEhenEpnum.AsInteger) and
             DataModule2.tblPersonen6.FindKey([DataModule2.tblPersonen4Nummer.AsInteger]) then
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
          DataModule2.tblPersonen4.Next;
        end;
      end
      else if UpperCase(DataModule2.tblPersonenGeschlecht.AsString) = 'W' then
      begin
        while not DataModule2.tblPersonen4.Eof do
        begin
          if (DataModule2.tblPersonen4Vater.AsInteger = DataModule2.tblEhenEpnum.AsInteger) and
             DataModule2.tblPersonen6.FindKey([DataModule2.tblPersonen4Nummer.AsInteger]) then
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
          DataModule2.tblPersonen4.Next;
        end;
      end;
      WriteLn(TextFile(gHtmlDatei), ' ');                //005F9467
      DataModule2.tblEhen.Next;
    end;
    //005F94B0-005F9865: uneheliche Kinder aus StringGrid2. Die
    //Ueberschrift kommt nur vor, wenn eine Zeile mit leerer Spalte 5
    //existiert (Referenz: nicht der Fall).
    if BearbeitenFrame.KinderSprungdaten.Nummer(0, gridNummer) then
    begin
      for gridZeile := 0 to BearbeitenFrame.grdKinder.RowCount - 1 do
        if BearbeitenFrame.KinderSprungdaten.Nummer(gridZeile, gridNummer) and
           (Trim(BearbeitenFrame.grdKinder.Cells[5, gridZeile]) = '') then
        begin
          WriteLn(TextFile(gHtmlDatei), '<BR>');
          WriteLn(TextFile(gHtmlDatei), '---------------------------<BR>');  //005F954E
          WriteLn(TextFile(gHtmlDatei), 'Nichteheliche(s) Kind(er): ');      //005F9567
          WriteLn(TextFile(gHtmlDatei), '<BR>');
          Break;
        end;
      DataModule2.tblPersonen6.IndexName := '';
      for gridZeile := 0 to BearbeitenFrame.grdKinder.RowCount - 1 do
        if BearbeitenFrame.KinderSprungdaten.Nummer(gridZeile, gridNummer) and
           (Trim(BearbeitenFrame.grdKinder.Cells[5, gridZeile]) = '') then
          if DataModule2.tblPersonen6.FindKey([gridNummer]) then
          begin
            if Form17.chkBilderKinder.Checked and FileExists(gStrTextWert16) then
              WriteLn(TextFile(gHtmlDatei), '<IMG SRC="' + gStrTextWert16 +
                '" Border=1 Align=right Height=100>');    //005F96FF
            famblattx_daten('          ' + IntToStr(kindNr) + '. ');         //005F9764
            if UpperCase(DataModule2.tblPersonenGeschlecht.AsString) = 'M' then
            begin
              if DataModule2.tblPersonen6Mutter.AsInteger > 0 then
              begin
                kindNr2 := DataModule2.tblPersonen6Mutter.AsInteger;
                DataModule2.tblPersonen6.FindKey([kindNr2]);
                famblattx_daten('          Mutter: ');      //005F97DD
              end;
            end
            else if UpperCase(DataModule2.tblPersonenGeschlecht.AsString) = 'W' then
            begin
              if DataModule2.tblPersonen6Vater.AsInteger > 0 then
              begin
                kindNr2 := DataModule2.tblPersonen6Vater.AsInteger;
                DataModule2.tblPersonen6.FindKey([kindNr2]);
                famblattx_daten('          Vater: ');       //005F9856
              end;
            end;
            Inc(kindNr);
          end;
    end;
    //005F9868-005F991D: HTML-Fuss und Datei schliessen.
    WriteLn(TextFile(gHtmlDatei), '<BR><BR><BR>');                          //005F9872
    WriteLn(TextFile(gHtmlDatei), '<HR>');                                  //005F988B
    WriteLn(TextFile(gHtmlDatei), 'AHNENWIN 5.1 / ' + DateToStr(Now));       //005F98C2 (@LStrCat3)
    WriteLn(TextFile(gHtmlDatei), '</BODY>');                               //005F98EB
    WriteLn(TextFile(gHtmlDatei), '</HTML>');                               //005F9904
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
  anzahl, i: Integer;
  n: Integer;
begin
  { The order of the children was changed: the new order is written into
    the index fields of the table. }
  if FZusatzKinder then
  begin
    kinderanz;
    Exit;
  end;
  for i := 0 to BearbeitenFrame.grdKinder.RowCount - 1 do
    if kbAdoptiert in BearbeitenFrame.KindBeziehungen.Beziehungen(i) then
    begin
      kinderanz;
      Exit;
    end;
  if not BearbeitenFrame.KinderSprungdaten.Verschiebe(FromIndex, ToIndex) then
    Exit;
  BearbeitenFrame.KindBeziehungen.Verschiebe(FromIndex, ToIndex);
  DataModule2.tblPersonen7.Open;
  DataModule2.tblPersonen7.First;
  DataModule2.tblPersonen7.IndexName := '';
  anzahl := BearbeitenFrame.grdKinder.RowCount - 1;
  if anzahl >= 0 then
  begin
    Inc(anzahl);
    i := 0;
    repeat
      if BearbeitenFrame.KinderSprungdaten.Nummer(i, n) and
        DataModule2.tblPersonen7.FindKey([n]) then
      begin
        DataModule2.tblPersonen7.Edit;
        DataModule2.tblPersonen7Indj.AsString :=
          RightStr('0000' + IntToStr(i), 4);
        DataModule2.tblPersonen7Indm.AsString := '';
        DataModule2.tblPersonen7.Post;
      end;
      Inc(i);
      Dec(anzahl);
    until anzahl = 0;
  end;
  DataModule2.tblPersonen7.Refresh;
  DataModule2.tblPersonen.Refresh;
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

procedure TForm1.FormResize(Sender:TObject);
begin
  { The form is scaled with the height it had before. }

  ScaleControls(Height, gIntWert151);

  gIntWert151 := Height;

  gridanp;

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
  if gStrTextWert113 = 'butt8' then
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

procedure TForm1.sdx(const AnInput: AnsiString; var AResult: AnsiString);
  //005D34D8: Soundex. Der erste Buchstabe bleibt stehen, dann kommen
  //die Ziffern der Buchstabenklassen zu einem vierstelligen Code.

  function sdx_klasse(c: AnsiString): AnsiString;
  begin
    // c ist 1 Zeichen (mit ae/oe/ue schon ersetzt)
    if Pos(c, 'BPFV') > 0 then Result := '1'
    else if Pos(c, 'CGJKQSXZ') > 0 then Result := '2'
    else if Pos(c, 'DT') > 0 then Result := '3'
    else if c = 'L' then Result := '4'
    else if Pos(c, 'MN') > 0 then Result := '5'
    else if c = 'R' then Result := '6'
    else Result := '7';
  end;

var
  c: AnsiString;
  kl: AnsiString;
  o1: AnsiString;
  o2: AnsiString;
  i: Integer;
begin
  if AnInput = '' then
  begin
    AResult := '';
    Exit;
  end;
  c := UpperCase(Copy(AnInput, 1, 1));
  kl := ' ';
  if c = #228 then c := 'A';
  if c = #246 then c := 'O';
  if c = #252 then c := 'U';
  kl := sdx_klasse(c);
  AResult := c;
  o1 := '7';
  o2 := c;
  for i := 2 to Length(AnInput) do
  begin
    c := UpperCase(Copy(AnInput, i, 1));
    if c = o2 then Continue;
    kl := sdx_klasse(c);
    if kl <> o1 then
      AResult := AResult + kl;
    o1 := kl;
    o2 := c;
  end;
  while Length(AResult) < 4 do
    AResult := AResult + '0';
  AResult := Copy(AResult, 1, 4);
end;

procedure TForm1.FOKODateieditieren1Click(Sender: TObject);
begin
  { The FOKO file is edited. }
  DataModule2.tblFokoMitglieder.Open;
  pagWert1.ActivePage := tabBearbeiten;
  if DataModule2.tblFokoMitglieder.RecordCount > 1 then
    Form21.ShowModal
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
  nummer := DataModule2.tblPersonenNummer.AsInteger;
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  gIntWert15 := 2;
  Form3.gedein_5;
  DataModule2.tblPersonen.FindKey([nummer]);
  if gIntWert15 <> 2 then
    listen_akt;
  DataModule2.tblPersonen.First;
  anzeigen;
  DataModule2.tblPersonen.Edit;
  DataModule2.tblEhen.Edit;
end;

procedure TForm1.GedcomDateischreiben1Click(Sender: TObject);
var
  fehler: Integer;
  nummer: Integer;
begin
  { 005FD330: GEDCOM-Datei schreiben. Vorher wird geprueft, ob in einem
    Namen oder in einem Vornamen ein "/" oder ein "," enthalten ist;
    dann wird die Ausgabe abgebrochen. }
  pagWert1.ActivePage := tabBearbeiten;
  BearbeitenFrame.lblWert19.Visible := True;
  BearbeitenFrame.lblWert19.Caption := 'Testen';
  nummer := DataModule2.tblPersonenNummer.AsInteger;
  DataModule2.tblPersonen.DisableControls;
  DataModule2.tblPersonen.First;
  fehler := 0;
  while not DataModule2.tblPersonen.Eof do
  begin
    if Pos('/', DataModule2.tblPersonenName.AsString) > 0 then
      Inc(fehler);
    if Pos('/', DataModule2.tblPersonenVornamen.AsString) > 0 then
      Inc(fehler);
    if Pos(',', DataModule2.tblPersonenName.AsString) > 0 then
      Inc(fehler);
    if Pos(',', DataModule2.tblPersonenVornamen.AsString) > 0 then
      Inc(fehler);
    if fehler > 0 then
      Break;
    DataModule2.tblPersonen.Next;
  end;
  DataModule2.tblPersonen.FindKey([nummer]);
  DataModule2.tblPersonen.EnableControls;
  BearbeitenFrame.lblWert19.Visible := False;
  if fehler > 0 then
  begin
    ShowMessage('Datei enth' + #228 + 'lt in Name oder Vorname ' +
      'die Zeichen "," oder "/".');
    Exit;
  end;
  Form26.ModalResult := 0;
  aus1.Click;
  DataModule2.tblPersonen.FindKey([nummer]);
  anzeigen;
  speich1;
  if DataModule2.tblPersonen.RecordCount < 2 then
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

{ Original-Hilfsfunktion an der Adresse 005FCB74: Eine Dateiadresse und ein
  bestehender Praefix werden in den zugehoerigen JPEG-Namen umgewandelt. }
function sub_005FCB74(a, b: AnsiString): AnsiString;
var
  name_: AnsiString;
  i: Integer;
begin
  name_ := ExtractFileName(a);
  for i := 1 to 3 do
    Delete(name_, 1, 1);
  Result := b + name_ + 'jpg';
end;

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
    pFrom := PChar(textPuffer);
    pTo := PChar(t);
  end;
  SHFileOperation(fname);
  { B3.4: the source and target names are absolute; no CWD change needed. }
  anzeigen;
end;

procedure TForm1.bmpjpg1Click(Sender: TObject);
var
  bildPfad, fdatei, fName: AnsiString;
  img: TImage;
  jpg: TJPEGImage;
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
  begin
    img := TImage.Create(Self);
    img.Picture.LoadFromFile(fdatei);
    jpg := TJPEGImage.Create;
    jpg.CompressionQuality := 50;
    jpg.Assign(img.Picture.Graphic);
    fName := sub_005FCB74(fdatei, bildPfad);
    jpg.SaveToFile(fName);
    jpg.Free;
    img.Free;
  end;
end;

procedure TForm1.inyTafelerstellen1Click(Sender: TObject);
begin
  { The "Tiny-Tafel" (the small family chart) is created. }
  pagWert1.ActivePage := tabBearbeiten;
  if DataModule2.tblPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  speich1;
  gStrWert1 := 'Tiny-Tafel';
  gUntertitel := '';
  gModus := 'Tiny';
  Form22.Show;
  DataModule2.tblPersonen6.IndexName := '';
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
  if DataModule2.tblPersonen.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  if (DataModule2.tblPersonenVater.AsInteger = 0) and
     (DataModule2.tblPersonenMutter.AsInteger = 0) then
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

procedure TForm1.Grafikneu1Click(Sender: TObject);
var
  personNummer: Integer;
begin
  { The chart of the descendants (the second one) is shown. }
  personNummer := DataModule2.tblPersonenNummer.AsInteger;
  speich1;
  pagWert1.ActivePage := tabBearbeiten;
  Form13.btnSymmetrie.Visible := False;
  aus1.Click;
  if DataModule2.tblPersonen.RecordCount < 2 then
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
  DataModule2.tblPersonen.FindKey([personNummer]);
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
  DataModule2.tblFokoMitglieder.Open;
  if MessageDlg('Bestehende FOKO-Datei wird ' + #252 + 'berschrieben. Dennoch weiter ?',
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    DataModule2.tblFokoAbkuerzungen.Open;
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
  if DataModule2.tblPersonen.RecordCount <= 1 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  gModus := 'Over';
    f := TForm18.Create(Self);
    Form18 := f;
    Form18.ShowModal;
  Form18.Release;
  DruckvorschauForm.sbtWert6.Visible := False;
  gModus := '';
end;

procedure TForm1.StringGrid1RowMoved(Sender: TObject; FromIndex, ToIndex: Longint);
var
  anzahl, i: Integer;
  n: Integer;
begin
  { The order of the marriages was changed: the new order is written into
    the index fields of the table. }
  if not BearbeitenFrame.VerbindungsSprungdaten.Verschiebe(FromIndex, ToIndex) then
    Exit;
  anzahl := BearbeitenFrame.grdVerbindungen.RowCount - 1;
  if anzahl >= 0 then
  begin
    Inc(anzahl);
    i := 0;
    while True do
    begin
      DataModule2.tblEhen.First;
      while not DataModule2.tblEhen.Eof do
      begin
        if BearbeitenFrame.VerbindungsSprungdaten.Nummer(i, n) and
          (n = DataModule2.tblEhenEpnum.AsInteger) then
        begin
          DataModule2.tblEhen.Edit;
          DataModule2.tblEhenIndj.AsString :=
            RightStr('0000' + IntToStr(i), 4);
          DataModule2.tblEhenIndm.AsString := '';
          DataModule2.tblEhen.Post;
        end;
        DataModule2.tblEhen.Next;
      end;
      Inc(i);
      Dec(anzahl);
      if anzahl = 0 then
        Break;
    end;
  end;
  DataModule2.tblEhen.Refresh;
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
  { All the fields of the marriage are cleared. }
  DetailsFrame.edtWert4.Text := '';
  DetailsFrame.edtWert5.Text := '';
  DetailsFrame.edtWert6.Text := '';
  DetailsFrame.edtWert30.Text := '';
  DetailsFrame.edtWert8.Text := '';
  DetailsFrame.edtWert9.Text := '';
  DetailsFrame.edtWert10.Text := '';
  DetailsFrame.edtWert31.Text := '';
  DetailsFrame.edtWert15.Text := '';
  DetailsFrame.edtWert14.Text := '';
  DetailsFrame.edtWert13.Text := '';
  DetailsFrame.cmbWert5.Text := '';
  DetailsFrame.cmbWert1.Text := '';
  DetailsFrame.cmbWert2.Text := '';
  DetailsFrame.cmbWert3.Text := '';
end;

procedure TForm1.Vatereinfgen1Click(Sender: TObject);
begin
  { A new father is created for the person. }
  if DetailsFrame.PersonenEntwurfAktiv then
    DetailsFrame.VerwerfePersonenEntwurf;
  if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
  begin
    if DataModule2.tblPersonenNummer.AsInteger > 0 then
      DataModule2.tblPersonen.Post
    else
      DataModule2.tblPersonen.Delete;
  end;

  DataModule2.tblNachnamen.Open;
  gIntWert110 := 0;
  gIntWert111 := 1;
  gIntWert18 := DataModule2.tblPersonenNummer.AsInteger;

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
    DataModule2.tblPersonen6.Open;
    DataModule2.tblPersonen6.IndexName := '';
    if DataModule2.tblPersonen6.FindKey([gIntWert18]) then
       SetzeSuchTitel(staVater, DataModule2.tblPersonenName.AsString,
        DataModule2.tblPersonenVornamen.AsString, '', '', False);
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
  if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
  begin
    if DataModule2.tblPersonenNummer.AsInteger > 0 then
      DataModule2.tblPersonen.Post
    else
      DataModule2.tblPersonen.Delete;
  end;

  DataModule2.tblNachnamen.Open;
  gIntWert110 := 0;
  gIntWert111 := 1;
  gIntWert18 := DataModule2.tblPersonenNummer.AsInteger;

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
    DataModule2.tblPersonen6.Open;
    DataModule2.tblPersonen6.IndexName := '';
    if DataModule2.tblPersonen6.FindKey([gIntWert18]) then
       SetzeSuchTitel(staMutter, DataModule2.tblPersonenName.AsString,
        DataModule2.tblPersonenVornamen.AsString, '', '', False);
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
  if FNeutraleEltern then Bezeichnung := 'Bezugsperson 2'
  else Bezeichnung := 'Vater';
  if MessageDlg(Copy(BearbeitenFrame.edtName.Text, 7, 32) + ' als ' + Bezeichnung + ' entfernen ?',
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenVater.AsInteger := 0;
    DataModule2.tblPersonen.Post;
  end;
  anzeigen;
end;

procedure TForm1.Mutterentfernen1Click(Sender: TObject);
var
  Bezeichnung: string;
begin
  { The mother of the person is not known any more. }
  if FNeutraleEltern then Bezeichnung := 'Bezugsperson 1'
  else Bezeichnung := 'Mutter';
  if MessageDlg(Copy(BearbeitenFrame.edtVorname.Text, 7, 32) + ' als ' + Bezeichnung + ' entfernen ?',
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    DataModule2.tblPersonen.Edit;
    DataModule2.tblPersonenMutter.AsInteger := 0;
    DataModule2.tblPersonen.Post;
  end;
  anzeigen;
end;

procedure TForm1.DBEdit2Exit(Sender: TObject);
begin
  { The number of a new person is taken from the table of the deleted
    persons, or the next free number is used. }
  if (BearbeitenFrame.edtWert3.Text > ' ') or (BearbeitenFrame.dbeVornamen.Text > ' ') then
    schen1.Enabled := True;

  if DataModule2.tblPersonenNummer.AsInteger - 1 < 0 then
    if Trim(BearbeitenFrame.dbeVornamen.Text) <> '' then
    begin
      DataModule2.tblNummernReserve.First;
      if DataModule2.tblNummernReserve.RecordCount > 0 then
      begin
        if DataModule2.tblNummernReserveNum.AsInteger > 0 then
        begin
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenNummer.AsInteger := DataModule2.tblNummernReserveNum.AsInteger;
          DataModule2.tblNummernReserve.Delete;
          if DataModule2.tblPersonenNummer.AsInteger > gIntWert120 then
            gIntWert120 := DataModule2.tblPersonenNummer.AsInteger;
        end;
      end
      else
      begin
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenNummer.AsInteger := gIntWert120 + 1;
        Inc(gIntWert120);
      end;
    end;

  if Trim(BearbeitenFrame.dbeVornamen.Text) <> '' then
    neu1.Enabled := True;

  if DataModule2.tblNummernReserve.FindKey([DataModule2.tblPersonenNummer.AsInteger]) then
    DataModule2.tblNummernReserve.Delete;
end;


procedure TForm1.aus1Click(Sender: TObject);
var
  i: Integer;
  personNummer: Integer;
begin
  { The list of the persons is cleared: the filter is removed, the menu

    entries of the printing are freed and the person is looked up again. }

  personNummer := DataModule2.tblPersonenNummer.AsInteger;

  pagWert1.ActivePage := tabBearbeiten;

  ID1.Checked := False;

  Name1.Checked := False;

  Hausname1.Checked := False;

  BearbeitenFrame.grdListe.Visible := False;

  DataModule2.tblPersonen.Filter := '';

  DataModule2.tblPersonen4.Filter := '';

  DataModule2.tblPersonen6.Filter := '';

  DataModule2.tblPersonen7.Filter := '';

  DataModule2.tblPersonen.Filtered := False;

  DataModule2.tblPersonen4.Filtered := False;

  DataModule2.tblPersonen6.Filtered := False;

  DataModule2.tblPersonen7.Filtered := False;

  BearbeitenFrame.dbtNummer.Color := $C0C0C0;

  for i := 0 to mnuDatei.Items[10].Count - 3 do

    if Pos('drucken', mnuDatei.Items[10].Items[i].Caption) > 0 then

      mnuDatei.Items[10].Items[i].Free;

  DataModule2.tblPersonen.FindKey([personNummer]);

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

  DataModule2.tblPersonen.Filter := 'gebjahr<=' + jahr +

                               ' and taufjahr<=' + jahr;

  DataModule2.tblPersonen.Filtered := True;

  DataModule2.tblPersonen4.Filter := 'gebjahr<=' + jahr +

                               ' and taufjahr<=' + jahr;

  DataModule2.tblPersonen4.Filtered := True;

end;

procedure TForm1.roem(anummer:integer;var aergebnis:ansistring);
begin
  { The number of the marriage as a Roman numeral. The original has a
    table with the numerals from 0 to 60; the number 49 is written "IL"
    there - a mistake of the original that is kept here. }
  case ANummer of
    0: AErgebnis := ' ';
    1: AErgebnis := 'I';
    2: AErgebnis := 'II';
    3: AErgebnis := 'III';
    4: AErgebnis := 'IV';
    5: AErgebnis := 'V';
    6: AErgebnis := 'VI';
    7: AErgebnis := 'VII';
    8: AErgebnis := 'VIII';
    9: AErgebnis := 'IX';
    10: AErgebnis := 'X';
    11: AErgebnis := 'XI';
    12: AErgebnis := 'XII';
    13: AErgebnis := 'XIII';
    14: AErgebnis := 'XIV';
    15: AErgebnis := 'XV';
    16: AErgebnis := 'XVI';
    17: AErgebnis := 'XVII';
    18: AErgebnis := 'XVIII';
    19: AErgebnis := 'XIX';
    20: AErgebnis := 'XX';
    21: AErgebnis := 'XXI';
    22: AErgebnis := 'XXII';
    23: AErgebnis := 'XXIII';
    24: AErgebnis := 'XXIV';
    25: AErgebnis := 'XXV';
    26: AErgebnis := 'XXVI';
    27: AErgebnis := 'XXVII';
    28: AErgebnis := 'XXVIII';
    29: AErgebnis := 'XXIX';
    30: AErgebnis := 'XXX';
    31: AErgebnis := 'XXXI';
    32: AErgebnis := 'XXXII';
    33: AErgebnis := 'XXXIII';
    34: AErgebnis := 'XXXIV';
    35: AErgebnis := 'XXXV';
    36: AErgebnis := 'XXXVI';
    37: AErgebnis := 'XXXVII';
    38: AErgebnis := 'XXXVIII';
    39: AErgebnis := 'XXXIX';
    40: AErgebnis := 'XL';
    41: AErgebnis := 'XLI';
    42: AErgebnis := 'XLII';
    43: AErgebnis := 'XLIII';
    44: AErgebnis := 'XLIV';
    45: AErgebnis := 'XLV';
    46: AErgebnis := 'XLVI';
    47: AErgebnis := 'XLVII';
    48: AErgebnis := 'XLVIII';
    49: AErgebnis := 'IL';
    50: AErgebnis := 'L';
    51: AErgebnis := 'LI';
    52: AErgebnis := 'LII';
    53: AErgebnis := 'LIII';
    54: AErgebnis := 'LIV';
    55: AErgebnis := 'LV';
    56: AErgebnis := 'LVI';
    57: AErgebnis := 'LVII';
    58: AErgebnis := 'LVIII';
    59: AErgebnis := 'LIX';
    60: AErgebnis := 'LX';
  end;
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
    nummer := DataModule2.tblPersonenNummer.AsInteger;
    tabdisab;
    DataModule2.tblPersonen.First;
    repeat
      if Trim(DataModule2.tblPersonenIDNR.AsString) = Trim(s) then
      begin
        gefunden := True;
        Break;
      end;
      DataModule2.tblPersonen.Next;
    until DataModule2.tblPersonen.Eof;
    tabenab;
    DataModule2.tblPersonen.FindKey([nummer]);
    if gefunden then
    begin
      aus1.Click;
      ID1.Checked := True;
      DataModule2.tblPersonen.Filter := 'idnr=' + QuotedStr(s);
      DataModule2.tblPersonen.Filtered := True;
      DataModule2.tblPersonen6.Filter := 'idnr=' + QuotedStr(s);
      DataModule2.tblPersonen6.Filtered := True;
      BearbeitenFrame.dbtNummer.Color := clRed;
      anzeigen;
    end
    else
    begin
      ShowMessage('Filterkriterium ID="' + s + '" nicht gefunden.');
      DataModule2.tblPersonen.FindKey([nummer]);
    end;
  end;
end;

procedure TForm1.DBEdit33Exit(Sender: TObject);
begin
  { A person that has no number yet gets the number that is written in
    the field. If that number is already taken, the next free number is
    used. }
  if DetailsFrame.PersonenEntwurfAktiv then
    Exit;
  if DataModule2.tblPersonenNummer.AsInteger - 1 < 0 then
    if Trim(DetailsFrame.dbeVornamen.Text) <> '' then
    begin
      DataModule2.tblNummernReserve.First;
      if DataModule2.tblNummernReserve.RecordCount > 0 then
        if DataModule2.tblNummernReserveNum.AsInteger > 0 then
        begin
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenNummer.AsInteger := DataModule2.tblNummernReserveNum.AsInteger;
          DataModule2.tblNummernReserve.Delete;
          if DataModule2.tblPersonenNummer.AsInteger > gIntWert120 then
            gIntWert120 := DataModule2.tblPersonenNummer.AsInteger;
        end
        else
        begin
          DataModule2.tblPersonen.Edit;
          DataModule2.tblPersonenNummer.AsInteger := gIntWert120 + 1;
          Inc(gIntWert120);
        end;
    end;
  DataModule2.tblPersonen.FindKey([DataModule2.tblPersonenNummer.AsInteger]);
end;

procedure TForm1.tabDetailsEnter(Sender: TObject);

begin
  { The fields of the marriage are filled with the data of the person. }
  if Sender = tabDetails then
    DetailsFrame.cmbWert10.Text := BearbeitenFrame.cmbWert4.Text;

  DetailsFrame.cmbWert11.Text := DataModule2.tblPersonenQuelle.AsString;
  DetailsFrame.cmbWert12.Text := DataModule2.tblPersonenQuelleg.AsString;
  DetailsFrame.cmbWert13.Text := DataModule2.tblPersonenQuellet.AsString;
  DetailsFrame.cmbWert14.Text := DataModule2.tblPersonenQuelles.AsString;
  DetailsFrame.cmbWert15.Text := DataModule2.tblPersonenQuelleb.AsString;
  DetailsFrame.cmbWert10.Text := DataModule2.tblPersonenName.AsString;
  DetailsFrame.cmbWert16.Text := DataModule2.tblPersonenGebort.AsString;
  DetailsFrame.cmbWert17.Text := DataModule2.tblPersonenTaufort.AsString;
  DetailsFrame.cmbWert18.Text := DataModule2.tblPersonenStort.AsString;
  DetailsFrame.cmbWert19.Text := DataModule2.tblPersonenBegort.AsString;

  { The fields of the marriage are only shown when there is more than one
    person in the database. }
  if (DataModule2.tblPersonen.RecordCount > 1) and
     (DataModule2.tblPersonenNummer.AsInteger > 0) then
    elem('aus');

  FrameGrafikBeimAktivieren(DetailsFrame);
end;

procedure TForm1.Datenschutzaus1Click(Sender: TObject);
begin
  { The data protection is removed: the filter is removed and the note in

    the title of the form is deleted. }

  pagWert1.ActivePage := tabBearbeiten;

  BearbeitenFrame.dbtNummer.Color := $C0C0C0;

  DataModule2.tblPersonen.Filter := '';

  DataModule2.tblEhen.Filter := '';

  DataModule2.tblPersonen4.Filter := '';

  DataModule2.tblPersonen5.Filter := '';

  DataModule2.tblPersonen6.Filter := '';

  DataModule2.tblPersonen7.Filter := '';

  DataModule2.tblPersonen.Filtered := False;

  DataModule2.tblEhen.Filtered := False;

  DataModule2.tblPersonen4.Filtered := False;

  DataModule2.tblPersonen5.Filtered := False;

  DataModule2.tblPersonen6.Filtered := False;

  DataModule2.tblPersonen7.Filtered := False;

  gJahresFilter := 0;

  if Pos('Datenschutz', Form1.Caption) > 0 then

    Form1.Caption := Copy(Form1.Caption, 1,

                         Pos('(Datenschutz', Form1.Caption) - 1);

  DataModule2.tblPersonen.FindKey([DataModule2.tblPersonenNummer.AsInteger]);

  anzeigen;

end;

procedure TForm1.tabDetailsExit(Sender: TObject);
var
  personNr: Integer;
begin
  { Der explizite Entwurf gehoert dem Frame; Tabwechsel darf ihn weder
    implizit committen noch als unbenannten Live-Datensatz speichern. }
  if DetailsFrame.PersonenEntwurfAktiv then
    Exit;

  { A person without a name is not saved at all. }
  if Trim(DataModule2.tblPersonenName.AsString) = '' then
    if Trim(DataModule2.tblPersonenVornamen.AsString) = '' then
    begin
      DataModule2.tblPersonen.Delete;
      gIntWert110 := 0;
      gIntWert111 := 0;
      speich1;
      Exit;
    end;

  if gIntWert110 = 1 then
  begin
    { The places that are used are put into the list of the places, if they
      are not in it yet. }
    if Trim(DetailsFrame.cmbWert1.Text) <> '' then
      if not DataModule2.tblOrte.FindKey([Copy(DetailsFrame.cmbWert1.Text, 1, 10)]) then
      begin
        DataModule2.tblOrte.Append;
        DataModule2.tblOrteOrt.AsString := DetailsFrame.cmbWert1.Text;
        DataModule2.tblOrte.Post;
      end;

    if Trim(DetailsFrame.cmbWert2.Text) <> '' then
      if not DataModule2.tblOrte.FindKey([Copy(DetailsFrame.cmbWert2.Text, 1, 10)]) then
      begin
        DataModule2.tblOrte.Append;
        DataModule2.tblOrteOrt.AsString := DetailsFrame.cmbWert2.Text;
        DataModule2.tblOrte.Post;
      end;

    if Trim(DetailsFrame.cmbWert3.Text) <> '' then
      if not DataModule2.tblOrte.FindKey([Copy(DetailsFrame.cmbWert3.Text, 1, 10)]) then
      begin
        DataModule2.tblOrte.Append;
        DataModule2.tblOrteOrt.AsString := DetailsFrame.cmbWert3.Text;
        DataModule2.tblOrte.Post;
      end;

    { A marriage without a number is not valid and is removed. }
    if DataModule2.tblEhen.RecordCount > 0 then
      if (DataModule2.tblEhenNummer.AsInteger = 0) or
         (DataModule2.tblEhenEpnum.AsInteger = 0) then
        DataModule2.tblEhen.Delete;

    { The marriage is written twice: once for the person and once for the
      partner of the person. }
    if (gIntWert18 > 0) and (DataModule2.tblPersonenNummer.AsInteger > 0) then
    begin
      DataModule2.tblEhen.Append;
      DataModule2.tblEhenNummer.AsInteger := gIntWert18;
      DataModule2.tblEhenEpnum.AsInteger := DataModule2.tblPersonenNummer.AsInteger;
      DataModule2.tblEhenVerbind.AsString := DetailsFrame.cmbWert5.Text;
      DataModule2.tblEhenHtag.AsString := DetailsFrame.edtWert4.Text;
      DataModule2.tblEhenHmonat.AsString := DetailsFrame.edtWert5.Text;
      DataModule2.tblEhenHjahr.AsString := DetailsFrame.edtWert6.Text;
      DataModule2.tblEhenHort.AsString := DetailsFrame.cmbWert1.Text;
      DataModule2.tblEhenTrauz.AsString := DetailsFrame.edtWert30.Text;
      DataModule2.tblEhenSatag.AsString := DetailsFrame.edtWert8.Text;
      DataModule2.tblEhenSamonat.AsString := DetailsFrame.edtWert9.Text;
      DataModule2.tblEhenSajahr.AsString := DetailsFrame.edtWert10.Text;
      DataModule2.tblEhenSaort.AsString := DetailsFrame.cmbWert2.Text;
      DataModule2.tblEhenSatrauz.AsString := DetailsFrame.edtWert31.Text;
      DataModule2.tblEhenSchtag.AsString := DetailsFrame.edtWert15.Text;
      DataModule2.tblEhenSchmonat.AsString := DetailsFrame.edtWert14.Text;
      DataModule2.tblEhenSchjahr.AsString := DetailsFrame.edtWert13.Text;
      DataModule2.tblEhenSchort.AsString := DetailsFrame.cmbWert3.Text;
      DataModule2.tblEhenHqu.AsString := EheFrame.cmbWert23.Text;
      DataModule2.tblEhenSaqu.AsString := EheFrame.cmbWert24.Text;
      DataModule2.tblEhenSchqu.AsString := EheFrame.cmbWert25.Text;
      DataModule2.tblEhen.Post;

      DataModule2.tblEhen.Append;
      DataModule2.tblEhenNummer.AsInteger := DataModule2.tblPersonenNummer.AsInteger;
      DataModule2.tblEhenEpnum.AsInteger := gIntWert18;
      DataModule2.tblEhenVerbind.AsString := DetailsFrame.cmbWert5.Text;
      DataModule2.tblEhenHtag.AsString := DetailsFrame.edtWert4.Text;
      DataModule2.tblEhenHmonat.AsString := DetailsFrame.edtWert5.Text;
      DataModule2.tblEhenHjahr.AsString := DetailsFrame.edtWert6.Text;
      DataModule2.tblEhenHort.AsString := DetailsFrame.cmbWert1.Text;
      DataModule2.tblEhenTrauz.AsString := DetailsFrame.edtWert30.Text;
      DataModule2.tblEhenSatag.AsString := DetailsFrame.edtWert8.Text;
      DataModule2.tblEhenSamonat.AsString := DetailsFrame.edtWert9.Text;
      DataModule2.tblEhenSajahr.AsString := DetailsFrame.edtWert10.Text;
      DataModule2.tblEhenSaort.AsString := DetailsFrame.cmbWert2.Text;
      DataModule2.tblEhenSatrauz.AsString := DetailsFrame.edtWert31.Text;
      DataModule2.tblEhenSchtag.AsString := DetailsFrame.edtWert15.Text;
      DataModule2.tblEhenSchmonat.AsString := DetailsFrame.edtWert14.Text;
      DataModule2.tblEhenSchjahr.AsString := DetailsFrame.edtWert13.Text;
      DataModule2.tblEhenSchort.AsString := DetailsFrame.cmbWert3.Text;
      DataModule2.tblEhenHqu.AsString := EheFrame.cmbWert23.Text;
      DataModule2.tblEhenSaqu.AsString := EheFrame.cmbWert24.Text;
      DataModule2.tblEhenSchqu.AsString := EheFrame.cmbWert25.Text;
      DataModule2.tblEhen.Post;
    end;

    { The date for the index is taken from the year of the birth, if there
      is one, otherwise from the year of the baptism. }
    if Trim(DataModule2.tblPersonenGebjahr.AsString) <> '' then
    begin
      try
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenIndj.AsString := DataModule2.tblPersonenGebjahr.AsString;
        DataModule2.tblPersonenIndm.AsString := DataModule2.tblPersonenGebmonat.AsString;
        DataModule2.tblPersonenIndt.AsString := DataModule2.tblPersonenGebtag.AsString;
        DataModule2.tblPersonen.Post;
      except
      end;
    end
    else
    begin
      try
        DataModule2.tblPersonen.Edit;
        DataModule2.tblPersonenIndj.AsString := DataModule2.tblPersonenTaufjahr.AsString;
        DataModule2.tblPersonenIndm.AsString := DataModule2.tblPersonenTaufmonat.AsString;
        DataModule2.tblPersonenIndt.AsString := DataModule2.tblPersonenTauftag.AsString;
        DataModule2.tblPersonen.Post;
      except
      end;
    end;
  end;

  gIntWert110 := 0;

  { The father or the mother of the person is taken over. }
  if gIntWert111 = 1 then
  begin
    personNr := DetailsFrame.dbtNummer.Field.AsInteger;
    if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen.Post;
    DataModule2.tblPersonen.IndexName := '';
    DataModule2.tblPersonen.FindKey([gIntWert18]);
    DataModule2.tblPersonen.Edit;
    if Copy(DetailsFrame.lblKindvon.Caption, 1, 3) = 'Vat' then
      DataModule2.tblPersonenVater.AsInteger := personNr;
    if Copy(DetailsFrame.lblKindvon.Caption, 1, 3) = 'Mut' then
      DataModule2.tblPersonenMutter.AsInteger := personNr;
    DataModule2.tblPersonen.Post;
    if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
      DataModule2.tblPersonen.Post;
    DataModule2.tblPersonen.Refresh;
    DataModule2.tblPersonen2.Refresh;
    DataModule2.tblPersonen6.Refresh;
    gIntWert111 := 0;
  end;

  { The person that was worked on is looked for again. }
  if DataModule2.tblPersonen.State in [dsEdit, dsInsert] then
    DataModule2.tblPersonen.Post;
  DataModule2.tblPersonen.IndexName := '';
  DataModule2.tblPersonen.FindKey([gIntWert18]);
  gIntWert18 := 0;
  anzeigen;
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

procedure TForm1.StringGrid5KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  BearbeitenFrame.grdListe.Visible := False;

end;

procedure TForm1.StringGrid5DblClick(Sender: TObject);
var
  n: Integer;
begin
  { The person that is marked in the list is shown. }
  if BearbeitenFrame.ListenSprungnummer(BearbeitenFrame.grdListe.Row, n) then
    if DataModule2.tblPersonen.FindKey([n]) then
      anzeigen;
end;


procedure TForm1.Hausname1Click(Sender: TObject);
var
  s: string;
  nummer: Integer;
  gefunden: Boolean;
begin
  { The persons with the name of the estate are filtered. }
  pagWert1.ActivePage := tabBearbeiten;
  s := InputBox('Filter', 'Hofname ', '');
  if Trim(s) <> '' then
  begin
    gefunden := False;
    nummer := DataModule2.tblPersonenNummer.AsInteger;
    tabdisab;
    DataModule2.tblPersonen.First;
    repeat
      if Trim(DataModule2.tblPersonenHausname.AsString) = Trim(s) then
      begin
        gefunden := True;
        Break;
      end;
      DataModule2.tblPersonen.Next;
    until DataModule2.tblPersonen.Eof;
    tabenab;
    DataModule2.tblPersonen.FindKey([nummer]);
    if gefunden then
    begin
      aus1.Click;
      Hausname1.Checked := True;
      DataModule2.tblPersonen.Filter := 'hausname=' + QuotedStr(s);
      DataModule2.tblPersonen.Filtered := True;
      DataModule2.tblPersonen6.Filter := 'hausname=' + QuotedStr(s);
      DataModule2.tblPersonen6.Filtered := True;
      BearbeitenFrame.dbtNummer.Color := clRed;
      anzeigen;
    end
    else
    begin
      ShowMessage('Filterkriterium Hofname = "' + s + '" nicht gefunden.');
      DataModule2.tblPersonen.FindKey([nummer]);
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

procedure TForm1.zuAHNENWIN1Click(Sender: TObject);
begin
  { The output of the program (the form with the text) is shown. }
  pagWert1.ActivePage := tabBearbeiten;
  speich1;
  if pagWert1.PageCount <> 2 then
    pagWert1.ActivePage := tabBearbeiten;
  Form9.lblAusgabev03112000.Caption := '(Ausgabe vom ' + DateToStr(gObjWert12) + ')';
  Form9.lblWert10.Visible := True;
  Form9.lblWert10.Caption := IntToStr(DataModule2.tblPersonen.RecordCount) + ' Datens' + #228 + 'tze';
  Form9.Show;
end;

procedure TForm1.Partnersuche1Click(Sender: TObject);
var
  szelle1: AnsiString;
  szelle2: AnsiString;
  cat1: AnsiString;
  cur: Integer;
  row: Integer;
  txt: AnsiString;
begin
  //005EED2C: Partner-Suche. Es wird die Heirats-Tabelle Table15
  // queried; jede getroffene Person landet in StringGrid5.
  pagWert1.ActivePage := tabBearbeiten;
  aus1.Click;
  cur := DataModule2.tblPersonenNummer.AsInteger;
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
  DataModule2.tblPersonen6.Open;
  DataModule2.tblPersonen6.IndexName := '';
  DataModule2.tblPersonen6.First;
  DataModule2.tblEhen3.Open;
  DataModule2.tblEhen3.MasterSource := DataModule2.dscPersonen6;  // 0A0
  DataModule2.tblEhen3.MasterFields := 'nummer';
  DataModule2.tblEhen3.IndexName := 'num';
  DataModule2.tblEhen3.First;
  DataModule2.tblPersonen7.Open;
  DataModule2.tblPersonen7.IndexName := '';
  DataModule2.tblPersonen7.First;
  Refresh;
  cat1 := '"' + szelle2 + ' ' + szelle1 + '"';
  BearbeitenFrame.grdListe.Cells[1, 0] := cat1;
  BearbeitenFrame.grdListe.RowCount := 2;
  DataModule2.tblPersonen6.First;
  row := 2;
  while not DataModule2.tblPersonen6.EOF do
  begin
    if Pos(UpperCase(szelle1), UpperCase(DataModule2.tblPersonen6Name.AsString)) <= 0 then
    begin
      DataModule2.tblPersonen6.Next;
      Continue;
    end;
    if DataModule2.tblPersonen6Geschlecht.AsString <> 'M' then
    begin
      DataModule2.tblPersonen6.Next;
      Continue;
    end;
    if DataModule2.tblEhen3.RecordCount > 0 then
    begin
      DataModule2.tblEhen3.First;
      while not DataModule2.tblEhen3.EOF do
      begin
        DataModule2.tblPersonen7.FindKey([DataModule2.tblEhen3Epnum.AsInteger]);
        if Pos(UpperCase(szelle2), UpperCase(DataModule2.tblPersonen7Vornamen.AsString)) > 0 then
        begin
          BearbeitenFrame.grdListe.RowCount := row + 1;
          BearbeitenFrame.grdListe.Cells[0, row] := IntToStr(DataModule2.tblPersonen7Nummer.AsInteger);
          BearbeitenFrame.SetzeListenSprungnummer(row, DataModule2.tblPersonen7Nummer.AsInteger);
          BearbeitenFrame.grdListe.Cells[1, row] := DataModule2.tblPersonen7Name.AsString + ' ' +
              DataModule2.tblPersonen7Vornamen.AsString;
          if Trim(DataModule2.tblPersonen7Gebjahr.AsString) <> '' then
            BearbeitenFrame.grdListe.Cells[2, row] := '* ' + DataModule2.tblPersonen7Gebjahr.AsString
          else if Trim(DataModule2.tblPersonen7Taufjahr.AsString) <> '' then
            BearbeitenFrame.grdListe.Cells[2, row] := '~ ' + DataModule2.tblPersonen7Taufjahr.AsString;
          if Trim(DataModule2.tblEhen3Sajahr.AsString) <> '' then
            BearbeitenFrame.grdListe.Cells[3, row] := 'ooS ' + DataModule2.tblEhen3Sajahr.AsString
          else if Pos('Ehes', DataModule2.tblEhen3Verbind.AsString) > 0 then
            BearbeitenFrame.grdListe.Cells[3, row] := 'ooK ' + DataModule2.tblEhen3Hjahr.AsString
          else
            BearbeitenFrame.grdListe.Cells[3, row] := 'o-o ' + DataModule2.tblEhen3Hjahr.AsString;
          txt := BearbeitenFrame.grdListe.Cells[2, row];
          Inc(row);
        end;
        DataModule2.tblEhen3.Next;
      end;
    end;
    DataModule2.tblPersonen6.Next;
  end;
  if (Trim(szelle1) <> '') and (Trim(szelle2) <> '') then
  begin
    BearbeitenFrame.grdListe.Show;
    { 5. Menuitem 'Partner-Suche' zeigen - im Kompatibilitaetsschicht
      kein zugreifbarer Eintrag. }
  end;
  if Trim(BearbeitenFrame.grdListe.Cells[2, 1]) = '' then
    BearbeitenFrame.grdListe.Cells[2, 1] := 'nichts gefunden';
  DataModule2.tblEhen3.MasterSource := nil;  DataModule2.tblPersonen.IndexName := '';
  DataModule2.tblPersonen.First;
  DataModule2.tblPersonen.FindKey([cur]);
  anzeigen;
end;

procedure TForm1.DBEdit45Exit(Sender: TObject);
begin
  { The year of the marriage at the registry office was left: the weekday is shown again and the date is checked. }
  wt38;
  datcheck(EheFrame.dbeSatag.Text, EheFrame.dbeSamonat.Text, EheFrame.dbeSajahr.Text);
end;


procedure TForm1.DBEdit63Exit(Sender: TObject);
begin
  { The year of the separation was left: the weekday is shown again and the date is checked. }
  wt39;
  datcheck(EheFrame.dbeSchtag.Text, EheFrame.dbeSchmonat.Text, EheFrame.dbeSchjahr.Text);
end;


procedure TForm1.tabBearbeitenEnter(Sender: TObject);
begin
  { The person is shown again when the page is entered - but not while a
    new person is being entered. }
  if gModus <> 'dsneu' then
    anzeigen;

  FrameGrafikBeimAktivieren(BearbeitenFrame);
end;

procedure TForm1.DBEdit37Exit(Sender: TObject);
begin
  { The year of the marriage was left: the weekday is shown again and the date is checked. }
  wt37;
  datcheck(EheFrame.dbeHtag.Text, EheFrame.dbeHmonat.Text, EheFrame.dbeHjahr.Text);
end;


procedure TForm1.Bildschirmdrucken1Click(Sender: TObject);
begin
  //005EC6C4: Druckereinrichtung und dann den Bildschirminhalt
  //ausdrucken; dafuer werden die Druckerfelder nach vorn geholt.
  pagWert1.ActivePage := tabBearbeiten;
  speich1;
  if not PrinterSetupDialog1.Execute then
    Exit;
  BearbeitenFrame.edtWert3.BringToFront;
  BearbeitenFrame.edtWert7.BringToFront;
  BearbeitenFrame.edtWert11.BringToFront;
  BearbeitenFrame.edtWert12.BringToFront;
  BearbeitenFrame.edtWert16.BringToFront;
  Print;
  BearbeitenFrame.edtWert3.SendToBack;
  BearbeitenFrame.edtWert7.SendToBack;
  BearbeitenFrame.edtWert11.SendToBack;
  BearbeitenFrame.edtWert12.SendToBack;
  BearbeitenFrame.edtWert16.SendToBack;
  tabBearbeiten.Invalidate;
end;

procedure TForm1.ExcelExport1Click(Sender: TObject);
var
  F: TextFile;                       //[ebp-1D4] Ausgabedatei
  savedNr: Integer;                  //[ebp-8]   gemerkte Personennummer
  i: Integer;                        //EBX       Fortschritt/Zaehler
begin
  { (005EC774) Excel-Export: nach Rueckfrage wird eine Tab-Textdatei
    mit allen Personen und ihren Ehe-Eintraegen geschrieben. }
  //005EC777-005EC794: mov ecx,0A5 = 165 -> 331 Slots [ebp-4]..[ebp-52C],
  //push ecx/ebx/esi, Self nach [ebp-4]; SEH-Frame (push 5EEADD),
  //Handler 5EEADD -> @HandleFinally.
  try
    //005EC797-005EC7A9: PageControl1.ActivePage := TabSheet2.
    pagWert1.ActivePage := tabBearbeiten;
    //005EC7AE-005EC7C0: Nummer der aktuellen Person merken (vtbl+58).
    savedNr := DataModule2.tblPersonenNummer.AsInteger;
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
          DataModule2.tblPersonen.Open;                       //005EC8B8 ([5C])
          DataModule2.tblPersonen.IndexName := '';            //005EC8C9
          DataModule2.tblPersonen.First;                      //005EC8D5
          DataModule2.tblEhen2.Open;                      //005EC916 ([0A4])
          DataModule2.tblEhen2.IndexName := 'num';        //005EC901 (5EEB48)
          DataModule2.tblPersonen6.Open;                       //005EC925 ([9C])
          DataModule2.tblPersonen6.IndexName := '';            //005EC927
          DataModule2.tblOrte.Open;                      //005EC939 ([0CC])
          Screen.Cursor := crHourGlass;                  //005EC949 (dx=0FFF5)
          //005EC94E-005EC959: INNERER Exception-Frame (push 5EE999),
          //Handler 5EE999 -> @HandleFinally; der Quelltext-try
          //beginnt erst danach.
          try
            BearbeitenFrame.lblWert19.Caption := 'Export schreiben';        //005EC96A (5EEB54)
            lab18ein;                                    //005EC96F
            //005EC977-005EC9A5: Kopfzeile mit 60 Spalten (5EEB70)
            //und eine Zeile aus 32 Leerzeichen (dl=20 hex = 32).
            //Die 60 Spaltennamen sind hier mit #9 statt echter Tabs
            //geschrieben (Projektkonvention: keine Tabs in Units).
            Writeln(F, 'Nr' + #9 + 'Vater' + #9 + 'Mutter' + #9 + 'Name' +
                       #9 + 'Vornamen' + #9 + 'Rufname' + #9 + 'Geschlecht' +
                       #9 + 'Religion' + #9 + 'Beruf' + #9 + 'GTag' +
                       #9 + 'GMonat' + #9 + 'GJahr' + #9 + 'GOrt' +
                       #9 + 'TTag' + #9 + 'TMonat' + #9 + 'TJahr' +
                       #9 + 'TOrt' + #9 + 'TPat' + #9 + 'LebOrt' +
                       #9 + 'STag' + #9 + 'SMonat' + #9 + 'SJahr' +
                       #9 + 'SOrt' + #9 + 'TU' + #9 + 'BTag' +
                       #9 + 'BMonat' + #9 + 'BJahr' + #9 + 'BOrt' +
                       #9 + 'Qu' + #9 + 'GQu' + #9 + 'TQu' +
                       #9 + 'SQu' + #9 + 'BQu' + #9 + 'lebt' +
                       #9 + 'Schreibw' + #9 + 'ID' + #9 + 'Adopt' +
                       #9 + 'Hausn' + #9 + 'Adr1' + #9 + 'Adr2' +
                       #9 + 'PLZ' + #9 + 'AdrOrt' + #9 + 'AdrZus' +
                       #9 + 'StAlter' + #9 + 'Verbind.' + #9 + 'Partner' +
                       #9 + 'HTag k' + #9 + 'HMonat k' + #9 + 'HJahr k' +
                       #9 + 'HOrt k' + #9 + 'Trauz. k' +
                       #9 + 'HTag s' + #9 + 'HMonat s' + #9 + 'HJahr s' +
                       #9 + 'HOrt s' + #9 + 'Trauz. s' +
                       #9 + 'SchTag' + #9 + 'SchMonat' + #9 + 'SchJahr' +
                       #9 + 'SchOrt');
            Writeln(F, '                                '); //005EC99B
            i := 0;                                      //005EC977 (EBX)
            while not DataModule2.tblPersonen.EOF do         //005EE966/005EE977
            begin
              //005EC9AF-005EC9C3: der Zaehler darf die Satzzahl nicht
              //ueberschreiten (sonst -> 005EE93C = Zeilenende).
              if DataModule2.tblPersonenNummer.AsInteger > 0 then
              begin
                BearbeitenFrame.lblWert18.Caption := IntToStr(i);          //005EC9E5
                BearbeitenFrame.lblWert18.Refresh;                         //005EC9F3
                //005ECA15-005EDC10: 44 Felder von Table1, jedes mit
                //@Write0Bool + @Flush + @_IOTest; Tab als Trenner
                //ausser beim ersten Feld (@LStrCat3 mit 5EECF8=#9).
                Write(F, IntToStr(DataModule2.tblPersonenNummer.AsInteger)); Flush(F);
                Write(F, #9 + IntToStr(DataModule2.tblPersonenVater.AsInteger)); Flush(F);
                Write(F, #9 + IntToStr(DataModule2.tblPersonenMutter.AsInteger)); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenName.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenVornamen.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenRufname.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenGeschlecht.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenReligion.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenBeruf.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenGebtag.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenGebmonat.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenGebjahr.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenGebort.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenTauftag.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenTaufmonat.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenTaufjahr.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenTaufort.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenTaufpat.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenLebensort.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenSttag.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenStmonat.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenStjahr.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenStort.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenTodesurs.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenBegtag.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenBegmonat.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenBegjahr.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenBegort.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenQuelle.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenQuelleg.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenQuellet.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenQuelles.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenQuelleb.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenLebt.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenNamex.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenIDNR.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenKistat.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenHausname.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenAdr1.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenAdr2.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenPLZ.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenOrt.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenAdrzus.AsString); Flush(F);
                Write(F, #9 + DataModule2.tblPersonenAlter.AsString); Flush(F);
                //005ED634-005ED6B8: FindKey in Table10 [0A4] mit der
                //Personennummer; ohne Treffer direkt zum Zeilenende.
                if DataModule2.tblEhen2.FindKey([DataModule2.tblPersonenNummer.AsInteger]) then
                begin
                  if DataModule2.tblEhen2Nummer.AsInteger =
                     DataModule2.tblPersonenNummer.AsInteger then
                  begin
                    //005ED6C3-005EEA24: eine Zeile je Ehe-Eintrag.
                    while True do
                    begin
                      //005ED6C3-005ED6B1: Name des Partners aus
                      //Table9 [9C] (FindKey ueber Epnum [3B8]).
                      if DataModule2.tblEhen2Nummer.AsInteger > 0 then
                      begin
                        Write(F, #9 + DataModule2.tblEhen2Verbind.AsString); Flush(F);
                        if DataModule2.tblEhen2Epnum.AsInteger > 0 then
                        begin
                          DataModule2.tblPersonen6.FindKey(
                            [DataModule2.tblEhen2Epnum.AsInteger]);  //005ED774
                          Write(F, #9 + DataModule2.tblPersonen6Name.AsString + ' ' +
                                    DataModule2.tblPersonen6Vornamen.AsString + ' (' +
                                    IntToStr(DataModule2.tblPersonen6Nummer.AsInteger) +
                                    ')');                          //005ED808 (@LStrCatN 7)
                          Flush(F);
                        end;
                        //005ED817-005EDC10: 14 Felder von Table10.
                        Write(F, #9 + DataModule2.tblEhen2Htag.AsString); Flush(F);
                        Write(F, #9 + DataModule2.tblEhen2Hmonat.AsString); Flush(F);
                        Write(F, #9 + DataModule2.tblEhen2Hjahr.AsString); Flush(F);
                        Write(F, #9 + DataModule2.tblEhen2Hort.AsString); Flush(F);
                        Write(F, #9 + DataModule2.tblEhen2Trauz.AsString); Flush(F);
                        Write(F, #9 + DataModule2.tblEhen2Satag.AsString); Flush(F);
                        Write(F, #9 + DataModule2.tblEhen2Samonat.AsString); Flush(F);
                        Write(F, #9 + DataModule2.tblEhen2Sajahr.AsString); Flush(F);
                        Write(F, #9 + DataModule2.tblEhen2Saort.AsString); Flush(F);
                        Write(F, #9 + DataModule2.tblEhen2Satrauz.AsString); Flush(F);
                        Write(F, #9 + DataModule2.tblEhen2Schtag.AsString); Flush(F);
                        Write(F, #9 + DataModule2.tblEhen2Schmonat.AsString); Flush(F);
                        Write(F, #9 + DataModule2.tblEhen2Schjahr.AsString); Flush(F);
                        Write(F, #9 + DataModule2.tblEhen2Schort.AsString); Flush(F);
                      end;
                      //005EDC15-005EDC69: naechster Ehe-Eintrag; bei
                      //EOF oder wechselnder Nummer Zeilenende.
                      DataModule2.tblEhen2.Next;                    //005EDC22
                      if DataModule2.tblEhen2.EOF then Break;
                      if DataModule2.tblEhen2Nummer.AsInteger <>
                         DataModule2.tblPersonenNummer.AsInteger then Break;
                      //005EDC6F-005EEA24: die 44 Table1-Felder werden
                      //Fuer jeden weiteren Ehe-Eintrag ERNEUT geschrieben
                      //(Original-Quirk - jede Zeile enthaelt den
                      //Personenblock noch einmal).
                      Write(F, #9 + ' '); Writeln(F);              //005EDC7F
                      Write(F, IntToStr(DataModule2.tblPersonenNummer.AsInteger)); Flush(F);
                      Write(F, #9 + IntToStr(DataModule2.tblPersonenVater.AsInteger)); Flush(F);
                      Write(F, #9 + IntToStr(DataModule2.tblPersonenMutter.AsInteger)); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenName.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenVornamen.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenRufname.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenGeschlecht.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenReligion.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenBeruf.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenGebtag.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenGebmonat.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenGebjahr.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenGebort.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenTauftag.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenTaufmonat.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenTaufjahr.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenTaufort.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenTaufpat.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenLebensort.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenSttag.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenStmonat.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenStjahr.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenStort.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenTodesurs.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenBegtag.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenBegmonat.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenBegjahr.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenBegort.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenQuelle.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenQuelleg.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenQuellet.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenQuelles.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenQuelleb.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenLebt.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenNamex.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenIDNR.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenKistat.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenHausname.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenAdr1.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenAdr2.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenPLZ.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenOrt.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenAdrzus.AsString); Flush(F);
                      Write(F, #9 + DataModule2.tblPersonenAlter.AsString); Flush(F);
                    end;
                  end;
                end;
                //005EE93C-005EE951: Zeilenabschluss (#9 + ' ').
                Writeln(F, #9 + ' ');                            //005EE947
                //005EE956-005EE977: naechste Person, Zaehler hoch.
                DataModule2.tblPersonen.Next;                         //005EE960
                Inc(i);                                          //005EE965
              end;
            end;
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
          DataModule2.tblPersonen.Open;                             //005EE9E2
          DataModule2.tblPersonen.First;                            //005EE9F1
          DataModule2.tblPersonen.IndexName := '';                  //005EEA02
          DataModule2.tblPersonen.FindKey([savedNr]);               //005EEA29
          DataModule2.tblEhen.Open;                             //005EEA3B ([80])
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
    nummer := DataModule2.tblPersonenNummer.AsInteger;
    tabdisab;
    DataModule2.tblPersonen.First;
    repeat
      if Trim(DataModule2.tblPersonenName.AsString) = Trim(s) then
      begin
        gefunden := True;
        Break;
      end;
      DataModule2.tblPersonen.Next;
    until DataModule2.tblPersonen.Eof;
    tabenab;
    DataModule2.tblPersonen.FindKey([nummer]);
    if gefunden then
    begin
      aus1.Click;
      Name1.Checked := True;
      DataModule2.tblPersonen.Filter := 'name=' + QuotedStr(s);
      DataModule2.tblPersonen.Filtered := True;
      DataModule2.tblPersonen6.Filter := 'name=' + QuotedStr(s);
      DataModule2.tblPersonen6.Filtered := True;
      BearbeitenFrame.dbtNummer.Color := clRed;
      anzeigen;
    end
    else
    begin
      ShowMessage('Filterkriterium Name = "' + s + '" nicht gefunden.');
      DataModule2.tblPersonen.FindKey([nummer]);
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




