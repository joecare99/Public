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
  SysUtils, Classes, Menus, ExtCtrls, ComCtrls, DBCtrls, StdCtrls, Grids, Dialogs, DBGrids, ExtDlgs, FileCtrl, DBTables, DBCommon, DB, Buttons, DBClient, Forms, Controls, DateUtils, JPEG, AHNDialogDienst, AHNBilderGalerie, AHNGeschwister, AHNText, AHNSuche, AHNAdresse, AHNAuswahl, AHNEhe, AHNSucheAktionen, AHNAdresseAktionen, AHNTextAktionen, AHNGeschwisterSignale, AHNBilderGalerieSignale, AHNAuswahlAktionen, AHNEheSignale, AHNBearbeiten, AHNDetails, AHNPersonenEntwurfVM;

type
  TForm1 = class(TForm, IEheAktionen, ITextAktionen, IAdresseAktionen,
    ISucheAktionen, IAuswahlAktionen, IGeschwisterAktionen,
    IPersonenEntwurfAktionen)
  private
    { B4.2: die laufende Fremdschlüssel-Nummer der Personenanzeige. }
    FAnzeigeNummer: Longint;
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
    procedure MeldeEheTitel(const AName, AVorname: AnsiString);
    procedure MeldeEheZeilen(const AZeilen: TEheZeilen);
    function SammleEheZeilen: TEheZeilen;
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
  public
    { Legacy-Zugriffe auf Controls der Personen-Frames (Original-Offsets). }
    Label5: TLabel; //36C
    Label6: TLabel; //378
    Label7: TLabel; //37C
    Label8: TLabel; //384
    Label11: TLabel; //3A0
    Label12: TLabel; //3A4
    Label18: TLabel; //400
    Label19: TLabel; //404
    Label20: TLabel; //41C
    Label22: TLabel; //44C
    Label23: TLabel; //450
    Label24: TLabel; //454
    Label25: TLabel; //458
    Image1: TImage; //6B8
    Label3: TLabel; //360
    Label10: TLabel; //390
    Label79: TLabel; //778
    DBText1: TDBText; //7B4
    Label81: TLabel; //7E8
    Edit7: TEdit; //8E8
    FileListBox2: TFileListBox; //848
    FileListBox1: TFileListBox; //6FC
    Memo1: TMemo; //40C
    DBNavigator1: TDBNavigator; //354
    DBEdit2: TDBEdit; //364
    DBEdit3: TDBEdit; //368
    StringGrid1: TStringGrid; //370
    StringGrid2: TStringGrid; //374
    DBEdit5: TDBEdit; //388
    Edit1: TEdit; //3A8
    Edit2: TEdit; //3AC
    DBEdit7: TDBEdit; //3B0
    DBEdit8: TDBEdit; //3BC
    DBEdit9: TDBEdit; //3C0
    DBEdit10: TDBEdit; //3C4
    DBEdit12: TDBEdit; //3D0
    DBEdit13: TDBEdit; //3D4
    DBEdit14: TDBEdit; //3D8
    DBEdit16: TDBEdit; //3E0
    DBEdit17: TDBEdit; //3E4
    DBEdit18: TDBEdit; //3E8
    DBEdit20: TDBEdit; //3F0
    DBEdit21: TDBEdit; //3F4
    DBEdit22: TDBEdit; //3F8
    DBCheckBox1: TDBCheckBox; //62C
    UpDown1: TUpDown; //6C0
    DBEdit69: TDBEdit; //790
    DBGrid3: TDBGrid; //7E0
    DBComboBox3: TDBComboBox; //7D4
    ComboBox4: TComboBox; //858
    ComboBox6: TComboBox; //85C
    ComboBox7: TComboBox; //860
    ComboBox8: TComboBox; //864
    ComboBox9: TComboBox; //868
    StringGrid5: TStringGrid; //674
    Edit3: TEdit; //8E4
    Edit11: TEdit; //8EC
    Edit12: TEdit; //8F0
    Edit16: TEdit; //8F4
    Button1: TButton; //9C8
    Label35: TLabel; //494
    Label44: TLabel; //538
    Label45: TLabel; //53C
    Label46: TLabel; //540
    Label47: TLabel; //544
    Label49: TLabel; //548
    Label48: TLabel; //54C
    DBText2: TDBText; //594
    DBEdit57: TDBEdit; //4D0
    DBEdit56: TDBEdit; //4D4
    DBEdit55: TDBEdit; //4D8
    DBEdit52: TDBEdit; //4E0
    DBEdit51: TDBEdit; //4E4
    DBEdit50: TDBEdit; //4E8
    DBEdit49: TDBEdit; //4F0
    DBEdit48: TDBEdit; //4F4
    DBEdit47: TDBEdit; //4F8
    DBEdit44: TDBEdit; //4FC
    DBEdit43: TDBEdit; //500
    DBEdit42: TDBEdit; //504
    DBEdit40: TDBEdit; //50C
    DBComboBox7: TDBComboBox; //510
    Edit4: TEdit; //550
    Edit5: TEdit; //554
    Edit6: TEdit; //558
    Edit30: TEdit; //564
    Edit10: TEdit; //568
    Edit9: TEdit; //56C
    Edit8: TEdit; //570
    Edit31: TEdit; //574
    Edit13: TEdit; //578
    Edit14: TEdit; //57C
    Edit15: TEdit; //580
    Panel1: TPanel; //584
    Label64: TLabel; //588
    ComboBox5: TComboBox; //598
    DBEdit32: TDBEdit; //58C
    DBEdit33: TDBEdit; //590
    ComboBox1: TComboBox; //7B8
    ComboBox2: TComboBox; //7BC
    ComboBox3: TComboBox; //7C0
    ComboBox10: TComboBox; //86C
    ComboBox11: TComboBox; //870
    ComboBox12: TComboBox; //874
    ComboBox13: TComboBox; //878
    ComboBox14: TComboBox; //87C
    ComboBox15: TComboBox; //880
    ComboBox16: TComboBox; //884
    ComboBox17: TComboBox; //888
    ComboBox18: TComboBox; //88C
    ComboBox19: TComboBox; //890
    DBEdit19: TDBEdit; //9B4

    destructor Destroy; override;
    procedure SetzeSuchTitel(AArt: TSucheTitelArt;
      const AName, AVorname, APartnerName, APartnerVorname: AnsiString;
      AHatPartner: Boolean);
    procedure AdressortVerlassen;
    procedure KommentarVerlassen;
    procedure SuchtrefferAuswaehlen;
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
    MainMenu1: TMainMenu; //2F0
    Datei1: TMenuItem; //2F4
    Datensatz1: TMenuItem; //2F8
    neu1: TMenuItem; //2FC
    N1: TMenuItem; //300
    schen1: TMenuItem; //304
    Shape1: TShape; //308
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
    PageControl1: TPageControl; //338
    TabSheet1: TTabSheet; //33C
    TabSheet2: TTabSheet; //340
    BearbeitenFrame: TBearbeitenFrame;
    TabSheet3: TTabSheet; //344
    DetailsFrame: TDetailsFrame;
    TabSheet4: TTabSheet; //348
    TabSheet5: TTabSheet; //34C
    GeschwisterFrame: TGeschwisterFrame;
    TabSheet6: TTabSheet; //350
    TextFrame: TTextFrame;
    Label9: TLabel; //38C
    Prfen1: TMenuItem; //398
    Label14: TLabel; //3C8
    SaveDialog1: TSaveDialog; //3FC
    DBMemo1: TDBMemo; //408 (adresskompatibler Alias des TextFrame-Memos)
    Datensichern1: TMenuItem; //410
    OpenDialog1: TOpenDialog; //414
    Datenlschen1: TMenuItem; //418
    DBGrid1: TDBGrid; //424 (adresskompatibler Alias des Frame-Grids)
    AuswahlFrame: TAuswahlFrame;
    GregorianischerKalender1: TMenuItem; //428
    FrzRevolutionskalender1: TMenuItem; //42C
    Osterberechnung1: TMenuItem; //430
    ChristlicheNamenstage1: TMenuItem; //434
    N3: TMenuItem; //438
    IDSatznr1: TMenuItem; //43C
    IDslschen1: TMenuItem; //440
    N4: TMenuItem; //444
    PopupMenu1: TPopupMenu; //45C
    PopupMenu2: TPopupMenu; //460
    Verbindungeinfgen1: TMenuItem; //464
    Verbindunglschen1: TMenuItem; //468
    Kindereinfgen1: TMenuItem; //46C
    Kinderentfernen1: TMenuItem; //470
    beenden1: TMenuItem; //47C
    TabSheet7: TTabSheet; //480
    SucheFrame: TSucheFrame;
    EheFrame: TEheFrame;   { W3: Frame des 4. Tabs }
    TabSheet8: TTabSheet; //484
    AdresseFrame: TAdresseFrame;
    DBGrid2: TDBGrid; //488 (adresskompatibler Alias des Such-Frames)
    Shape6: TShape; //59C
    Shape7: TShape; //5A0
    StringGrid3: TStringGrid; //5A4
    Label62: TLabel; //5A8
    Label36: TLabel; //5AC
    Label37: TLabel; //5B0
    Label38: TLabel; //5B4
    Label54: TLabel; //5B8
    Label51: TLabel; //5BC
    Label55: TLabel; //5C0
    Label56: TLabel; //5C4
    Label61: TLabel; //5C8
    Label65: TLabel; //5CC
    Shape8: TShape; //5D0
    Label66: TLabel; //5D4
    Label67: TLabel; //5D8
    DBEdit35: TDBEdit; //5DC
    DBEdit36: TDBEdit; //5E0
    DBEdit37: TDBEdit; //5E4
    DBEdit38: TDBEdit; //5E8
    DBEdit39: TDBEdit; //5EC
    DBEdit41: TDBEdit; //5F0
    DBEdit45: TDBEdit; //5F4
    DBEdit46: TDBEdit; //5F8
    DBComboBox1: TDBComboBox; //5FC
    DBEdit61: TDBEdit; //600
    DBEdit62: TDBEdit; //604
    DBEdit63: TDBEdit; //608
    Filter1: TMenuItem; //610
    ID1: TMenuItem; //614
    N2: TMenuItem; //618
    aus1: TMenuItem; //61C
    Datenschutzein1: TMenuItem; //620
    Datenschutzaus1: TMenuItem; //624
    N5: TMenuItem; //628
    PopupMenu3: TPopupMenu; //630
    PopupMenu4: TPopupMenu; //634
    Vatereinfgen1: TMenuItem; //638
    Vaterentfernen1: TMenuItem; //63C
    Muttereinfgen1: TMenuItem; //640
    Mutterentfernen1: TMenuItem; //644
    Label69: TLabel; //648
    Label71: TLabel; //64C
    Label70: TLabel; //650
    Name1: TMenuItem; //654
    Druckereinstellung1: TMenuItem; //658
    Bildschirmdrucken1: TMenuItem; //65C
    N6: TMenuItem; //660
    PrintDialog1: TPrintDialog; //664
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
    Query1: TQuery; //7D8
    DataSource1: TDataSource; //7E4
    DBEdit1: TDBEdit; //7FC (adresskompatibler Alias des Adress-Frames)
    N29: TMenuItem; //834
    DoppelteEintrge1: TMenuItem; //838
    N30: TMenuItem; //83C
    nichtverknpfteBeziehungen1: TMenuItem; //840
    Einzelpersonen1: TMenuItem; //844
    bernehmen1: TMenuItem; //84C
    Neu2: TMenuItem; //850
    SpeedButton1: TSpeedButton; //854
    ComboBox20: TComboBox; //894
    ComboBox21: TComboBox; //898
    ComboBox22: TComboBox; //89C
    ComboBox23: TComboBox; //8A0
    ComboBox24: TComboBox; //8A4
    ComboBox25: TComboBox; //8A8
    ComboBox26: TComboBox; //8AC (adresskompatibler Alias des Adress-Frames)
    BerufeVerwaltung1: TMenuItem; //8B0
    DataSource2: TDataSource; //8B4
    lfbh2: TClientDataSet; //8B8
    DataSource4: TDataSource; //8BC
    Repso2: TClientDataSet; //8C0
    Repso2z: TAutoIncField; //8C4
    Repso2nr: TIntegerField; //8C8
    Repso2inh: TStringField; //8CC
    Repso2inh2: TMemoField; //8D0
    Repso2alt: TStringField; //8D4
    N28: TMenuItem; //8D8
    EhenKiordnen1: TMenuItem; //8DC
    PrinterSetupDialog1: TPrinterSetupDialog; //8E0
    N31: TMenuItem; //8F8
    Fenstertitelndern1: TMenuItem; //8FC
    Quellenliste1: TMenuItem; //900
    HofnamenVerwaltung1: TMenuItem; //904
    lfbh2Nr: TAutoIncField; //908
    lfbh2Nm: TIntegerField; //90C
    lfbh2Prob: TStringField; //910
    lfbh2Eh: TStringField; //914
    lfbh2Ix: TStringField; //918
    lfbh2Nam: TStringField; //91C
    lfbh2Aus: TIntegerField; //920
    lfbh2Hei: TStringField; //924
    Vettern1: TMenuItem; //928
    Basen1: TMenuItem; //92C
    TabSheet9: TTabSheet; //930
    BilderGalerie: TBilderGalerieFrame;
    ColorDialog1: TColorDialog; //9AC
    GebDatumTaufdatum1: TMenuItem; //9BC
    N32: TMenuItem; //9C0
    SicherungsDateieinlesen2: TMenuItem; //9C4
    procedure listen_akt; //005F0AF0
    procedure ComboBox1Exit; //00603A50
    procedure DBLookupComboBox17Exit; //00603740
    procedure DBLookupComboBox16Exit; //006038A8
    procedure TabSheet2Exit(Sender: TObject); //00603D50
    procedure DBLookupComboBox12MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer); //00603EE0
    procedure ComboBox2Exit; //00603B50
    procedure ComboBox3Exit; //00603C50
    procedure TabSheet7Enter(Sender: TObject); //006036AC
    procedure FamilienblattHTML1Click(Sender: TObject); //00602D2C
    procedure OrtsDatei1Click(Sender: TObject); //00602E00
    procedure DBEdit69Change(Sender: TObject); //00602C14
    procedure PopupMenu1Popup(Sender: TObject); //00602C34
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
    procedure QRDefault; //005F0170
    procedure druck(ATitel, AUntertitel: string); //005EFF30
    procedure vorf_erm2(ANummer: Integer; AText: AnsiString; var AFlag: Integer); //00600F50
    procedure Hilfe1Click(Sender: TObject); //006023F4
    procedure GrafikI1Click(Sender: TObject); //00600D58
    procedure Grafikalt1Click(Sender: TObject); //006022BC
    procedure allePersonen3Click(Sender: TObject); //006024D0
    procedure Basisahnen1Click(Sender: TObject); //00602544
    procedure Listen; //005FBF0C
    procedure Proband1Click(Sender: TObject); //0060243C
    procedure ehtest(var s: string; epnum: Integer); //005FE42C
    procedure Adressendateischreiben1Click(Sender: TObject); //005FD964
    procedure TabSheet8Enter(Sender: TObject); //005FD9DC
    procedure Listen2Click(Sender: TObject); //005FD640
    procedure Button1Click(Sender: TObject); //005FD6A0
    procedure geschachtelt1Click(Sender: TObject); //005FE844
    procedure geb_sterb(var ergebnis: string); //005FDF68
    procedure AHNENDOSeinlesen1Click(Sender: TObject); //005FDAA4
    procedure OSBeinlesen1Click(Sender: TObject); //005FDD0C
    procedure Edit13Exit(Sender: TObject); //00602B58
    procedure PageControl1Exit(Sender: TObject); //00602BE0
    procedure Edit6Exit(Sender: TObject); //00602A48
    procedure Edit10Exit(Sender: TObject); //00602AD0
    procedure FormActivate(Sender: TObject); //00602BF0
    procedure DBCheckBox1Exit(Sender: TObject); //00602C04
    procedure ComboBox5Change(Sender: TObject); //00602BE4
    procedure DBEdit47Exit(Sender: TObject); //006028B0
    procedure DBEdit55Exit(Sender: TObject); //006029C0
    procedure aspitz(ASender: TObject); //005E4C30
    procedure pspitz(ASender: TObject); //005E4D60
    procedure spitzbas; //005E3454
    procedure basahnen(ASender: TObject); //005E4AB8
    procedure DBEdit44Exit(Sender: TObject); //00602828
    procedure DBEdit52Exit(Sender: TObject); //00602938
    procedure DBEdit40Exit(Sender: TObject); //006025B8
    procedure DBEdit7Exit(Sender: TObject); //006026F0
    procedure Quellenliste1Click(Sender: TObject); //0060E890
    procedure TabSheet1Show(Sender: TObject); //0060EAF0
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
    procedure TabSheet4Show(Sender: TObject); //0060DDA0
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
    procedure PopupMenu2Popup(Sender: TObject); //00618938
    procedure DBComboBox7Exit(Sender: TObject); //00618A30
    procedure ComboBox5Exit(Sender: TObject); //006183B8
    procedure Lb_speich(Sender: TObject); //006184B0
    procedure DBEdit9Change(Sender: TObject); //006180C8
    procedure Image2Click(Sender: TObject); //00614074
    procedure TabSheet9Show(Sender: TObject); //00615FD8
    procedure Basen1Click(Sender: TObject); //0061182C
    procedure TabSheet2Show(Sender: TObject); //00614068
    procedure DBEdit5MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer); //006180BC
    procedure DBEdit8Change(Sender: TObject); //006180C4
    procedure TabSheet9Exit(Sender: TObject); //00617F78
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
    procedure TabSheet4Exit(Sender: TObject); //005E9330
    procedure TabSheet7MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer); //005E8F94
    procedure TabSheet4Enter(Sender: TObject); //005E8FC4
    procedure beenden1Click(Sender: TObject); //005E7844
    procedure TabSheet1MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer); //005E62D4
    procedure ucase(aansistring:ansistring;var aergebnis:ansistring); //005D7AA8
    procedure DBEdit20Exit(Sender: TObject); //005E60B0
    procedure Verbindunglschen1Click(Sender: TObject); //005E60B8
    procedure StringGrid4DblClick(Sender: TObject); //005E7654
    procedure DBGrid1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState); //005E7728
    procedure TabSheet5Enter(Sender: TObject); //005E683C
    procedure geschw(ANummer, AVater: Integer; AMutter, AVater2: Integer;
      AArt, AText: string; var A1, A2: string; var A3: Integer); //005E6304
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
    procedure FormKeyPress(Sender: TObject; var Key: Char); //005E28AC
    procedure TabSheet6Enter(Sender: TObject); //005E28CC
    procedure IDslschen1Click(Sender: TObject); //005E53B4
    procedure DBEdit10Exit(Sender: TObject); //005E5624
    procedure TabSheet1Exit(Sender: TObject); //005E4FB0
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
    procedure Famblatt; //005FB604
    procedure Grafik1Click(Sender: TObject); //005FB294
    procedure Grafikneu1Click(Sender: TObject); //005FB3CC
    procedure Liste1Click(Sender: TObject); //005FBEAC
    procedure FOKODateierstellen1Click(Sender: TObject); //005FC4F0
    procedure showpreview(Page: Integer); //005FBD5C
    procedure GlobaleSuche1Click(Sender: TObject); //005FBD98
    procedure StringGrid1RowMoved(Sender: TObject; FromIndex, ToIndex: Longint); //005EFBF4
    procedure PopupMenu3Popup(Sender: TObject); //005EB760
    procedure PopupMenu4Popup(Sender: TObject); //005EB870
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
    procedure TabSheet3Enter(Sender: TObject); //005EB350
    procedure Datenschutzaus1Click(Sender: TObject); //005EA0B0
    procedure TabSheet3Exit(Sender: TObject); //005EA2B8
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
    procedure TabSheet2Enter(Sender: TObject); //005EC208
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
  AHNGlobals, AHNHelpers, AHNAnzeigeVM, AHNBildService, AHNKonfiguration, AHNGeschwisterVerdrahtung, AHNBilderGalerieVerdrahtung, AHNEheVerdrahtung, Windows, Messages, Printers, Graphics, StrUtils, QuickRpt, QRCtrls, AHNDatenmodul, AHNImportExport, AHNStart,
  AHNKindEinfuegen, AHNBericht5, AHNSplash, AHNUeber, AHNBrowserOstern, AHNFamiliengrafik, AHNGrafikoptionen, AHNVerwandtschaftsgrafik, AHNOrtsliste, AHNZentralerBericht, AHNDruckvorschau, AHNFokoErstellen,
  AHNListenvorschauVM,
  AHNFokoBearbeiten, AHNTinyTafelParameter, AHNOFBParameter, AHNNamensliste, AHNQuellenliste, AHNBerufsliste, AHNHofnamenliste, AHNGlobaleSuche, AHNRevolutionskalender, AHNGregorianischerKalender, AHNListenParameter, AHNFamilienblattParameter, AHNFokoVergleichParameter, AHNOrtBearbeiten, AHNGedcomSchreiben,
  AHNFokoFeldauswahl;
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
  Form1.StringGrid5.RowCount := Form1.StringGrid5.RowCount + 1;
  Form1.StringGrid5.Cells[0, anzahl] := name;
  Form1.StringGrid5.Cells[1, anzahl] := nummer;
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
  Label19.Visible := True;
  Label19.Caption := 'Listen aktual.     ';
  Label19.Refresh;

  DataModule2.Table17.Open;
  DataModule2.Table17.IndexName := '';
  DataModule2.Table17.First;
  DataModule2.Table17.Refresh;

  //005F0B9E: alle Ziel-Listen leeren. Die Comboboxen werden - wie im
  //Original - ueber den globalen Form1-Zeiger angesprochen, nicht ueber
  //Self; ComboBox5 und ComboBox26 werden im Original nicht geleert.
  Form14.lstOrte.Clear;
  Form28.lstNamen.Clear;
  Form29.lstQuellen.Clear;
  Form36.lstBerufe.Clear;
  Form39.lstHofnamen.Clear;
  Form1.ComboBox1.Clear;
  Form1.ComboBox2.Clear;
  Form1.ComboBox3.Clear;
  Form1.ComboBox4.Clear;
  Form1.ComboBox6.Clear;
  Form1.ComboBox7.Clear;
  Form1.ComboBox8.Clear;
  Form1.ComboBox9.Clear;
  Form1.ComboBox10.Clear;
  Form1.ComboBox11.Clear;
  Form1.ComboBox12.Clear;
  Form1.ComboBox13.Clear;
  Form1.ComboBox14.Clear;
  Form1.ComboBox15.Clear;
  Form1.ComboBox16.Clear;
  Form1.ComboBox17.Clear;
  Form1.ComboBox18.Clear;
  Form1.ComboBox19.Clear;
  Form1.ComboBox20.Clear;
  Form1.ComboBox21.Clear;
  Form1.ComboBox22.Clear;
  Form1.ComboBox23.Clear;
  Form1.ComboBox24.Clear;
  Form1.ComboBox25.Clear;

  DataModule2.Table12.Close;
  DataModule2.Table12.EmptyTable;
  DataModule2.Table12.Open;
  DataModule2.Table12.IndexName := 'nam_';
  DataModule2.Table13.Open;
  DataModule2.Table13.First;

  //005F0DDF: Ortsdatensaetze, die nur aus Leerfeldern bestehen, loeschen.
  while not DataModule2.Table13.Eof do
  begin
    if Trim(DataModule2.Table13Abk.AsString + DataModule2.Table13PLZ.AsString +
            DataModule2.Table13Gde.AsString + DataModule2.Table13Lkr.AsString +
            DataModule2.Table13RegBez.AsString + DataModule2.Table13Bland.AsString +
            DataModule2.Table13Land.AsString + DataModule2.Table13Pfr.AsString +
            DataModule2.Table13Gov.AsString + DataModule2.Table13Maid.AsString +
            DataModule2.Table13Lg.AsString + DataModule2.Table13Bg.AsString) = '' then
      DataModule2.Table13.Delete;
    DataModule2.Table13.Next;
  end;

  DataModule2.Table13.Open;
  DataModule2.Table13.IndexName := 'ort_';
  DataModule2.Table35.Close;
  DataModule2.Table35.EmptyTable;
  DataModule2.Table35.Open;
  DataModule2.Table35.IndexName := 'ber';
  DataModule2.Table37.Close;
  DataModule2.Table37.EmptyTable;
  DataModule2.Table37.Open;
  DataModule2.Table37.IndexName := '';
  DataModule2.Table38.Open;
  DataModule2.Table38.First;

  //005F0FCE: Quellendatensaetze, die nur aus Leerfeldern bestehen, loeschen.
  while not DataModule2.Table38.Eof do
  begin
    if Trim(DataModule2.Table38Abk.AsString + DataModule2.Table38Ereig.AsString +
            DataModule2.Table38Von.AsString + DataModule2.Table38Bis.AsString +
            DataModule2.Table38Standort.AsString + DataModule2.Table38Publ.AsString +
            DataModule2.Table38Rep.AsString + DataModule2.Table38Bem.AsString +
            DataModule2.Table38Bestand.AsString + DataModule2.Table38Med.AsString) = '' then
      DataModule2.Table38.Delete;
    DataModule2.Table38.Next;
  end;

  DataModule2.Table38.Open;
  DataModule2.Table38.IndexName := 'tit';

  //005F110E: fehlende Eintraege aus Table17 in die Nachtabellen
  //uebernehmen (Namen zusaetzlich in die Namens-Comboboxen).
  while not DataModule2.Table17.Eof do
  begin
    if Trim(DataModule2.Table17Name.AsString) <> '' then
      if not DataModule2.Table12.FindKey([Trim(DataModule2.Table17Name.AsString)]) then
      begin
        DataModule2.Table12.Append;
        DataModule2.Table12Name.AsString := Trim(DataModule2.Table17Name.AsString);
        ComboBox4.Items.Add(Trim(DataModule2.Table17Name.AsString));
        ComboBox10.Items.Add(Trim(DataModule2.Table17Name.AsString));
        DataModule2.Table12.Post;
      end;

    if Trim(DataModule2.Table17Beruf.AsString) <> '' then
      if not DataModule2.Table35.FindKey([Trim(DataModule2.Table17Beruf.AsString)]) then
      begin
        DataModule2.Table35.Append;
        DataModule2.Table35Occ.AsString := Trim(DataModule2.Table17Beruf.AsString);
        DataModule2.Table35.Post;
      end;

    if Trim(DataModule2.Table17Hausname.AsString) <> '' then
      if not DataModule2.Table37.FindKey([Trim(DataModule2.Table17Hausname.AsString)]) then
      begin
        DataModule2.Table37.Append;
        DataModule2.Table37Hofname.AsString := Trim(DataModule2.Table17Hausname.AsString);
        DataModule2.Table37.Post;
      end;

    if Trim(DataModule2.Table17Taufort.AsString) <> '' then
      if not DataModule2.Table13.FindKey([Trim(DataModule2.Table17Taufort.AsString)]) then
      begin
        DataModule2.Table13.Append;
        DataModule2.Table13Ort.AsString := Trim(DataModule2.Table17Taufort.AsString);
        DataModule2.Table13.Post;
      end;

    if Trim(DataModule2.Table17Gebort.AsString) <> '' then
      if not DataModule2.Table13.FindKey([Trim(DataModule2.Table17Gebort.AsString)]) then
      begin
        DataModule2.Table13.Append;
        DataModule2.Table13Ort.AsString := Trim(DataModule2.Table17Gebort.AsString);
        DataModule2.Table13.Post;
      end;

    if Trim(DataModule2.Table17Stort.AsString) <> '' then
      if not DataModule2.Table13.FindKey([Trim(DataModule2.Table17Stort.AsString)]) then
      begin
        DataModule2.Table13.Append;
        DataModule2.Table13Ort.AsString := Trim(DataModule2.Table17Stort.AsString);
        DataModule2.Table13.Post;
      end;

    if Trim(DataModule2.Table17Begort.AsString) <> '' then
      if not DataModule2.Table13.FindKey([Trim(DataModule2.Table17Begort.AsString)]) then
      begin
        DataModule2.Table13.Append;
        DataModule2.Table13Ort.AsString := Trim(DataModule2.Table17Begort.AsString);
        DataModule2.Table13.Post;
      end;

    if Trim(DataModule2.Table17Quelle.AsString) <> '' then
      if not DataModule2.Table38.FindKey([Trim(DataModule2.Table17Quelle.AsString)]) then
      begin
        DataModule2.Table38.Append;
        DataModule2.Table38Titel.AsString := Trim(DataModule2.Table17Quelle.AsString);
        DataModule2.Table38.Post;
      end;

    if Trim(DataModule2.Table17Quellet.AsString) <> '' then
      if not DataModule2.Table38.FindKey([Trim(DataModule2.Table17Quellet.AsString)]) then
      begin
        DataModule2.Table38.Append;
        DataModule2.Table38Titel.AsString := Trim(DataModule2.Table17Quellet.AsString);
        DataModule2.Table38.Post;
      end;

    if Trim(DataModule2.Table17Quelleg.AsString) <> '' then
      if not DataModule2.Table38.FindKey([Trim(DataModule2.Table17Quelleg.AsString)]) then
      begin
        DataModule2.Table38.Append;
        DataModule2.Table38Titel.AsString := Trim(DataModule2.Table17Quelleg.AsString);
        DataModule2.Table38.Post;
      end;

    if Trim(DataModule2.Table17Quelles.AsString) <> '' then
      if not DataModule2.Table38.FindKey([Trim(DataModule2.Table17Quelles.AsString)]) then
      begin
        DataModule2.Table38.Append;
        DataModule2.Table38Titel.AsString := Trim(DataModule2.Table17Quelles.AsString);
        DataModule2.Table38.Post;
      end;

    if Trim(DataModule2.Table17Quelleb.AsString) <> '' then
      if not DataModule2.Table38.FindKey([Trim(DataModule2.Table17Quelleb.AsString)]) then
      begin
        DataModule2.Table38.Append;
        DataModule2.Table38Titel.AsString := Trim(DataModule2.Table17Quelleb.AsString);
        DataModule2.Table38.Post;
      end;

    DataModule2.Table17.Next;
  end;

  DataModule2.Table18.Open;
  DataModule2.Table18.First;

  //005F1B76: dasselbe fuer die Orts- und Quellenfelder von Table18.
  while not DataModule2.Table18.Eof do
  begin
    if Trim(DataModule2.Table18Hort.AsString) <> '' then
      if not DataModule2.Table13.FindKey([Trim(DataModule2.Table18Hort.AsString)]) then
      begin
        DataModule2.Table13.Append;
        DataModule2.Table13Ort.AsString := Trim(DataModule2.Table18Hort.AsString);
        DataModule2.Table13.Post;
      end;

    if Trim(DataModule2.Table18Saort.AsString) <> '' then
      if not DataModule2.Table13.FindKey([Trim(DataModule2.Table18Saort.AsString)]) then
      begin
        DataModule2.Table13.Append;
        DataModule2.Table13Ort.AsString := Trim(DataModule2.Table18Saort.AsString);
        DataModule2.Table13.Post;
      end;

    if Trim(DataModule2.Table18Schort.AsString) <> '' then
      if not DataModule2.Table13.FindKey([Trim(DataModule2.Table18Schort.AsString)]) then
      begin
        DataModule2.Table13.Append;
        DataModule2.Table13Ort.AsString := Trim(DataModule2.Table18Schort.AsString);
        DataModule2.Table13.Post;
      end;

    if Trim(DataModule2.Table18Hqu.AsString) <> '' then
      if not DataModule2.Table38.FindKey([Trim(DataModule2.Table18Hqu.AsString)]) then
      begin
        DataModule2.Table38.Append;
        DataModule2.Table38Titel.AsString := Trim(DataModule2.Table18Hqu.AsString);
        DataModule2.Table38.Post;
      end;

    if Trim(DataModule2.Table18Saqu.AsString) <> '' then
      if not DataModule2.Table38.FindKey([Trim(DataModule2.Table18Saqu.AsString)]) then
      begin
        DataModule2.Table38.Append;
        DataModule2.Table38Titel.AsString := Trim(DataModule2.Table18Saqu.AsString);
        DataModule2.Table38.Post;
      end;

    if Trim(DataModule2.Table18Schqu.AsString) <> '' then
      if not DataModule2.Table38.FindKey([Trim(DataModule2.Table18Schqu.AsString)]) then
      begin
        DataModule2.Table38.Append;
        DataModule2.Table38Titel.AsString := Trim(DataModule2.Table18Schqu.AsString);
        DataModule2.Table38.Post;
      end;

    DataModule2.Table18.Next;
  end;

  DataModule2.Table13.First;

  //005F2095: alle Ortsnamen in die Ort-Comboboxen uebernehmen - hier
  //ohne Pruefung auf Leerstring, jedes Feld wird eingetragen.
  while not DataModule2.Table13.Eof do
  begin
    ComboBox1.Items.Add(Trim(DataModule2.Table13Ort.AsString));
    ComboBox2.Items.Add(Trim(DataModule2.Table13Ort.AsString));
    ComboBox3.Items.Add(Trim(DataModule2.Table13Ort.AsString));
    ComboBox6.Items.Add(Trim(DataModule2.Table13Ort.AsString));
    ComboBox7.Items.Add(Trim(DataModule2.Table13Ort.AsString));
    ComboBox8.Items.Add(Trim(DataModule2.Table13Ort.AsString));
    ComboBox9.Items.Add(Trim(DataModule2.Table13Ort.AsString));
    ComboBox16.Items.Add(Trim(DataModule2.Table13Ort.AsString));
    ComboBox17.Items.Add(Trim(DataModule2.Table13Ort.AsString));
    ComboBox18.Items.Add(Trim(DataModule2.Table13Ort.AsString));
    ComboBox19.Items.Add(Trim(DataModule2.Table13Ort.AsString));
    ComboBox20.Items.Add(Trim(DataModule2.Table13Ort.AsString));
    ComboBox21.Items.Add(Trim(DataModule2.Table13Ort.AsString));
    ComboBox22.Items.Add(Trim(DataModule2.Table13Ort.AsString));
    DataModule2.Table13.Next;
  end;

  DataModule2.Table38.First;

  //005F2414: alle Quellentitel in die Quellen-Comboboxen uebernehmen,
  //ebenfalls ohne Pruefung auf Leerstring.
  while not DataModule2.Table38.Eof do
  begin
    ComboBox11.Items.Add(Trim(DataModule2.Table38Titel.AsString));
    ComboBox12.Items.Add(Trim(DataModule2.Table38Titel.AsString));
    ComboBox13.Items.Add(Trim(DataModule2.Table38Titel.AsString));
    ComboBox14.Items.Add(Trim(DataModule2.Table38Titel.AsString));
    ComboBox15.Items.Add(Trim(DataModule2.Table38Titel.AsString));
    ComboBox23.Items.Add(Trim(DataModule2.Table38Titel.AsString));
    ComboBox24.Items.Add(Trim(DataModule2.Table38Titel.AsString));
    ComboBox25.Items.Add(Trim(DataModule2.Table38Titel.AsString));
    DataModule2.Table38.Next;
  end;

  //005F261F: Abschluss; der Aufraum-Code hinter dem Normalpfad ist nur
  //die Compiler-Verwaltung der String-Variablen, kein try..finally.
  tabenab;
  Label19.Visible := False;
  Screen.Cursor := crDefault;
end;

procedure TForm1.ComboBox1Exit;
begin
  //00603A50: Der Text des Feldes beginnt mit einem Grossbuchstaben.
  if Trim(ComboBox1.Text) <> '' then
    ComboBox1.Text := UpperCase(Copy(ComboBox1.Text, 1, 1)) +
                      Copy(ComboBox1.Text, 2, Length(ComboBox1.Text));
end;

procedure TForm1.DBLookupComboBox17Exit;
begin
  //00603740: Die Nummer eines geloeschten Datensatzes wieder benutzen.
  if Trim(ComboBox10.Text) <> '' then
  begin
    if DataModule2.Table1Nummer.AsInteger - 1 < 0 then
    begin
      DataModule2.Table1.Edit;
      DataModule2.Table4.First;
      if DataModule2.Table4.RecordCount > 0 then
      begin
        if DataModule2.Table4Num.AsInteger > 0 then
        begin
          DataModule2.Table1Nummer.AsInteger := DataModule2.Table4Num.AsInteger;
          DataModule2.Table4.Delete;
          if DataModule2.Table1Nummer.AsInteger > gIntWert120 then
            gIntWert120 := DataModule2.Table1Nummer.AsInteger;
        end;
      end
      else
      begin
        DataModule2.Table1Nummer.AsInteger := gIntWert120 + 1;
        Inc(gIntWert120);
      end;
    end;
  end;
end;

procedure TForm1.DBLookupComboBox16Exit;
begin
  //006038A8: Die Nummer eines geloeschten Datensatzes wieder benutzen
  //und neu1 aktivieren, wenn ComboBox10 einen Eintrag hat.
  if Trim(ComboBox4.Text) <> '' then
  begin
    if DataModule2.Table1Nummer.AsInteger - 1 < 0 then
    begin
      DataModule2.Table1.Edit;
      DataModule2.Table4.First;
      if DataModule2.Table4.RecordCount > 0 then
      begin
        if DataModule2.Table4Num.AsInteger > 0 then
        begin
          DataModule2.Table1Nummer.AsInteger := DataModule2.Table4Num.AsInteger;
          DataModule2.Table4.Delete;
          if DataModule2.Table1Nummer.AsInteger > gIntWert120 then
            gIntWert120 := DataModule2.Table1Nummer.AsInteger;
        end;
      end
      else
      begin
        DataModule2.Table1Nummer.AsInteger := gIntWert120 + 1;
        Inc(gIntWert120);
      end;
    end;
  end;
  if Trim(ComboBox10.Text) <> '' then
    neu1.Enabled := True;
end;

procedure TForm1.TabSheet2Exit(Sender: TObject);
begin
  { The number of the person that is worked on is remembered, so that it
    can be looked for again later. }
  if DataModule2.Table1Nummer.AsInteger > 0 then
    gIntWert18 := DataModule2.Table1Nummer.AsInteger;

  DataModule2.Table1.Edit;

  { A source that is empty is written as an empty string, so that the
    index of the table is updated. }
  if Trim(DataModule2.Table1Quelle.AsString) = '' then
    DataModule2.Table1Quelle.AsString := '';
  if Trim(DataModule2.Table1Quelleg.AsString) = '' then
    DataModule2.Table1Quelleg.AsString := '';
  if Trim(DataModule2.Table1Quellet.AsString) = '' then
    DataModule2.Table1Quellet.AsString := '';
  if Trim(DataModule2.Table1Quelles.AsString) = '' then
    DataModule2.Table1Quelles.AsString := '';
  if Trim(DataModule2.Table1Quelleb.AsString) = '' then
    DataModule2.Table1Quelleb.AsString := '';

  DataModule2.Table1.Post;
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
  DataModule2.Table38.Open;
  DataModule2.Table38.IndexName := 'tit';
  DataModule2.Table38.First;
  DataModule2.Table5.Open;

  if Sender = ComboBox11 then
    bezeichnung := 'Neue Quelle (allgemein)'
  else if Sender = ComboBox12 then
    bezeichnung := 'Neue Quelle (Geburt)'
  else if Sender = ComboBox13 then
    bezeichnung := 'Neue Quelle (Taufe)'
  else if Sender = ComboBox14 then
    bezeichnung := 'Neue Quelle (Tod)'
  else if Sender = ComboBox15 then
    bezeichnung := 'Neue Quelle (Bestattung)'
  else if Sender = ComboBox23 then
    bezeichnung := 'Neue Quelle (Heirat (Kirche))'
  else if Sender = ComboBox24 then
    bezeichnung := 'Neue Quelle (Heirat (Standesamt))'
  else if Sender = ComboBox25 then
    bezeichnung := 'Neue Quelle (Scheidung)';

  if Button = mbRight then
  begin
    if InputQuery(bezeichnung, 'Quelle: ', quelle) then
      if Trim(quelle) <> '' then
      begin
        if not DataModule2.Table38.FindKey([quelle]) then
        begin
          Inc(anzahl);
          DataModule2.Table38.Append;
          DataModule2.Table38Titel.AsString := quelle;
          DataModule2.Table38.Post;
        end;

        if Sender = ComboBox12 then
        begin
          DataModule2.Table1.Edit;
          DataModule2.Table1Quelleg.AsString := IntToStr(anzahl);
          DataModule2.Table1.Post;
        end
        else if Sender = ComboBox13 then
        begin
          DataModule2.Table1.Edit;
          DataModule2.Table1Quellet.AsString := IntToStr(anzahl);
          DataModule2.Table1.Post;
        end
        else if Sender = ComboBox14 then
        begin
          DataModule2.Table1.Edit;
          DataModule2.Table1Quelles.AsString := IntToStr(anzahl);
          DataModule2.Table1.Post;
        end
        else if Sender = ComboBox15 then
        begin
          DataModule2.Table1.Edit;
          DataModule2.Table1Quelleb.AsString := IntToStr(anzahl);
          DataModule2.Table1.Post;
        end
        else if Sender = ComboBox11 then
        begin
          DataModule2.Table1.Edit;
          DataModule2.Table1Quelle.AsString := IntToStr(anzahl);
          DataModule2.Table1.Post;
        end
        else if Sender = ComboBox23 then
        begin
          DataModule2.Table5.Edit;
          DataModule2.Table5Hqu.AsString := IntToStr(anzahl);
          DataModule2.Table5.Post;
        end
        else if Sender = ComboBox24 then
        begin
          DataModule2.Table5.Edit;
          DataModule2.Table5Saqu.AsString := IntToStr(anzahl);
          DataModule2.Table5.Post;
        end
        else if Sender = ComboBox25 then
        begin
          DataModule2.Table5.Edit;
          DataModule2.Table5Schqu.AsString := IntToStr(anzahl);
          DataModule2.Table5.Post;
        end;
      end;
  end;
end;

procedure TForm1.ComboBox2Exit;
begin
  { The text of the field is written with a capital first letter. }
  if Trim(ComboBox2.Text) <> '' then
    ComboBox2.Text := UpperCase(Copy(ComboBox2.Text, 1, 1)) +
                      Copy(ComboBox2.Text, 2, Length(ComboBox2.Text));
end;

procedure TForm1.ComboBox3Exit;
begin
  { The text of the field is written with a capital first letter. }
  if Trim(ComboBox3.Text) <> '' then
    ComboBox3.Text := UpperCase(Copy(ComboBox3.Text, 1, 1)) +
                      Copy(ComboBox3.Text, 2, Length(ComboBox3.Text));
end;

procedure TForm1.TabSheet7Enter(Sender: TObject);
begin
  { The list of the names is read again. }
  DataModule2.Table9.Refresh;
  DataModule2.Table9.Open;
  DataModule2.Table9.IndexName := SUCHE_INDEX_NAME;
  DataModule2.Table9.Open;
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
  Form17.CheckBox16.Show;
  Form17.CheckBox5.Show;
  Form17.ShowModal;
end;

procedure TForm1.OrtsDatei1Click(Sender: TObject);
begin
  { 00602E00: Orts-Abfrage in Form14 bzw. Anzeige des "Aktuellen
    Orts-Namens" in Form33 wenn der globale gStrTextWert116 gesetzt ist
    und in Table13 einen Treffer liefert. }
  DataModule2.Table13.Open;
  DataModule2.Table13.IndexName := 'ort_';
  DataModule2.Table13.First;
  if Trim(gStrTextWert116) <> '' then
  begin
    if DataModule2.Table13.FindKey([gStrTextWert116]) then
    begin
      Form33.Label12.Caption := 'Aktueller Orts-Name: ' + gStrTextWert116;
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

procedure TForm1.PopupMenu1Popup(Sender: TObject);
begin
  { The entries of the menu are only enabled when a person is worked on
    and a person is marked in the list. }
  PopupMenu1.Items[0].Enabled := False;
  PopupMenu1.Items[1].Enabled := False;
  if DataModule2.Table1Nummer.AsInteger > 0 then
  begin
    PopupMenu1.Items[0].Enabled := True;
    PopupMenu1.Items[1].Enabled := False;
    if Trim(StringGrid1.Cells[1, 0]) <> '' then
      PopupMenu1.Items[1].Enabled := True;
  end;
end;

procedure TForm1.gridanp;
begin
  { The widths of the columns of the five grids are a part of the width of
    the grid; they are recalculated when the form is shown. }
  StringGrid1.ColWidths[1] := Round(StringGrid1.Width * 1.3 / 10);
  StringGrid1.ColWidths[2] := Round(StringGrid1.Width * 4.5 / 10);
  StringGrid1.ColWidths[3] := Round(StringGrid1.Width * 1.1 / 10);
  StringGrid1.ColWidths[4] := Round(StringGrid1.Width * 1.1 / 10);
  StringGrid1.ColWidths[5] := Round(StringGrid1.Width * 1.4 / 10);

  StringGrid2.ColWidths[1] := Round(StringGrid2.Width * 1.3 / 10);
  StringGrid2.ColWidths[2] := Round(StringGrid2.Width * 4.5 / 10);
  StringGrid2.ColWidths[3] := Round(StringGrid2.Width * 1.1 / 10);
  StringGrid2.ColWidths[4] := Round(StringGrid2.Width * 1.1 / 10);
  StringGrid2.ColWidths[5] := Round(StringGrid2.Width * 1.4 / 10);

  StringGrid3.ColWidths[0] := Round(StringGrid3.Width * 1.3 / 10);
  StringGrid3.ColWidths[1] := Round(StringGrid3.Width * 4.5 / 10);
  StringGrid3.ColWidths[2] := Round(StringGrid3.Width * 1.2 / 10);
  StringGrid3.ColWidths[3] := Round(StringGrid3.Width * 1.2 / 10);
  StringGrid3.ColWidths[4] := Round(StringGrid3.Width * 1.5 / 10);

  { Schritt 6: statt GeschwisterFrame.SetzeSpaltenbreiten meldet der Host;
    die Sicht legt die Breiten selbst neu fest. }
  MeldeGeschwisterSpaltenbreiten;

  StringGrid5.ColWidths[0] := Round(StringGrid5.Width * 1.3 / 10);
  StringGrid5.ColWidths[1] := Round(StringGrid5.Width * 5.3 / 10);
  StringGrid5.ColWidths[2] := Round(StringGrid5.Width * 1.2 / 10);
  StringGrid5.ColWidths[3] := Round(StringGrid5.Width * 1.6 / 10);
end;

procedure TForm1.NamensListeeditieren1Click(Sender: TObject);
begin
  DataModule2.Table12.Open;

  DataModule2.Table12.First;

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
  DataModule2.Table13.Open;
  DataModule2.Table5.Open;

  if (Sender = ComboBox6) or (Sender = ComboBox16) then
    bezeichnung := 'Neuer Ort (Geburt)'
  else if (Sender = ComboBox7) or (Sender = ComboBox17) then
    bezeichnung := 'Neuer Ort (Taufe)'
  else if (Sender = ComboBox8) or (Sender = ComboBox18) then
    bezeichnung := 'Neuer Ort (Tod)'
  else if (Sender = ComboBox9) or (Sender = ComboBox19) then
    bezeichnung := 'Neuer Ort (Bestattung)'
  else if Sender = ComboBox20 then
    bezeichnung := 'Neuer Ort (Heirat Kirche)'
  else if Sender = ComboBox21 then
    bezeichnung := 'Neuer Ort (Heirat Standesamt)'
  else if Sender = ComboBox22 then
    bezeichnung := 'Neuer Ort (Scheidung)'
  else if Sender = ComboBox26 then
    bezeichnung := 'Neuer Ort (Adresse)';

  if Button = mbRight then
  begin
    if InputQuery(bezeichnung, 'Ortsname: ', gStrTextWert115) then
      if Trim(gStrTextWert115) <> '' then
      begin
        if not DataModule2.Table13.FindKey([gStrTextWert115]) then
        begin
          DataModule2.Table13.Append;
          DataModule2.Table13Ort.AsString := gStrTextWert115;
          DataModule2.Table13.Post;
        end;

        if (Sender = ComboBox6) or (Sender = ComboBox16) then
        begin
          DataModule2.Table1.Edit;
          DataModule2.Table1Gebort.AsString := gStrTextWert115;
          DataModule2.Table1.Post;
        end
        else if (Sender = ComboBox7) or (Sender = ComboBox17) then
        begin
          DataModule2.Table1.Edit;
          DataModule2.Table1Taufort.AsString := gStrTextWert115;
          DataModule2.Table1.Post;
        end
        else if (Sender = ComboBox8) or (Sender = ComboBox18) then
        begin
          DataModule2.Table1.Edit;
          DataModule2.Table1Stort.AsString := gStrTextWert115;
          DataModule2.Table1.Post;
        end
        else if (Sender = ComboBox9) or (Sender = ComboBox19) then
        begin
          DataModule2.Table1.Edit;
          DataModule2.Table1Begort.AsString := gStrTextWert115;
          DataModule2.Table1.Post;
        end
        else if (Sender = ComboBox1) or (Sender = ComboBox20) then
        begin
          DataModule2.Table5.Edit;
          DataModule2.Table5Hort.AsString := gStrTextWert115;
          DataModule2.Table5.Post;
        end
        else if (Sender = ComboBox2) or (Sender = ComboBox21) then
        begin
          DataModule2.Table5.Edit;
          DataModule2.Table5Saort.AsString := gStrTextWert115;
          DataModule2.Table5.Post;
        end
        else if (Sender = ComboBox3) or (Sender = ComboBox22) then
        begin
          DataModule2.Table5.Edit;
          DataModule2.Table5Schort.AsString := gStrTextWert115;
          DataModule2.Table5.Post;
        end
        else if Sender = ComboBox26 then
        begin
          DataModule2.Table1.Edit;
          DataModule2.Table1Ort.AsString := gStrTextWert115;
          DataModule2.Table1.Post;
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
  DataModule2.Table12.Open;
  DataModule2.Table5.Open;
  bezeichnung := 'Neuer Name';

  if Button = mbRight then
  begin
    if InputQuery(bezeichnung, 'Name: ', name) then
      if Trim(name) <> '' then
      begin
        if not DataModule2.Table12.FindKey([name]) then
        begin
          DataModule2.Table12.Append;
          DataModule2.Table12Name.AsString := name;
          DataModule2.Table12.Post;
        end;

        DataModule2.Table1.Edit;
        DataModule2.Table1Name.AsString := name;
        DataModule2.Table1.Post;

        { The original uses SetActiveControl, which is private in
          Delphi 9; the focus is set to the same control. }
        naechste := FindNextControl(ActiveControl, True, True, False);
        if naechste <> nil then
          naechste.SetFocus;
      end;
  end;
end;

procedure TForm1.Einzelpersonenmarkieren1Click(Sender: TObject);
var
  text1, text2, text3, text4, text5, text6: string;
  personenAnzahl, laufNummer, personenNummer, zeilenAnzahl: Integer;
begin
  { The persons that have no parents, no children and no marriage are
    collected; they are shown in the grid.  In the mode "Dopp" the
    persons whose name is written more than once are collected and
    written into the table of the report.

    The list of the pairs of parents is not filled in the original, so
    that a pair can appear twice in the grid. }
  if gModus <> 'Dopp' then
    gModus := 'Einz';
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  speich1;
  if DataModule2.Table1.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  text1 := 'J';
  DataModule2.Table14.Open;
  DataModule2.Table14.Close;
  DataModule2.Table14.EmptyTable;
  DataModule2.Table14.Open;
  personenNummer := DataModule2.Table1Nummer.AsInteger;
  DataModule2.Table1.IndexName := 'namgeb';
  tabdisab;
  DataModule2.Table1.First;
  DataModule2.Table17.Open;
  DataModule2.Table17.Refresh;
  laufNummer := 1;
  text2 := '';
  text3 := '';
  personenAnzahl := 0;
  zeilenAnzahl := 0;
  Label19.Caption := 'Einzelpers.ermitt. ';
  if gModus = 'Dopp' then
    Label19.Caption := 'Mehrfach-Eintr.ermitt. ';
  lab18ein;
  StringGrid5.RowCount := 1;
  StringGrid5.Cells[1, 0] := 'Einzelpersonen';

  if gModus = 'Einz' then
  begin
    DataModule2.Table1.First;
    while not DataModule2.Table1.Eof do
    begin
      Label18.Caption := IntToStr(laufNummer);
      Label18.Refresh;
      Inc(laufNummer);
      DataModule2.Table17.IndexName := '';
      if UpperCase(DataModule2.Table1Geschlecht.AsString) = 'M' then
        DataModule2.Table17.IndexName := 'vat'
      else if UpperCase(DataModule2.Table1Geschlecht.AsString) = 'W' then
        DataModule2.Table17.IndexName := 'mut';
      tabenab;

      { The person must have no father, no mother, no entry in the table
        of the children and no marriage. }
      if (DataModule2.Table1Vater.AsInteger - 1 < 0) and
         (DataModule2.Table1Mutter.AsInteger - 1 < 0) and
         (not DataModule2.Table17.FindKey([DataModule2.Table1Nummer.AsInteger])) and
         (DataModule2.Table5.RecordCount = 0) then
      begin
        DataModule2.Table17.IndexName := '';
        DataModule2.Table17.FindKey([DataModule2.Table1Nummer.AsInteger]);
        if Trim(DataModule2.Table17Kistat.AsString) = '' then
          try
            ucase(DataModule2.Table17Name.AsString, text5);
            geb_sterb(text6);
            gitterZeile(text5 + ' ' + DataModule2.Table17Vornamen.AsString + ', ' +
              DataModule2.Table17Beruf.AsString + ' ' + text6,
              IntToStr(DataModule2.Table17Nummer.AsInteger), zeilenAnzahl);
          except
          end;
      end;
      tabdisab;
      DataModule2.Table1.Next;
    end;
  end
  else if gModus = 'Dopp' then
  begin
    DataModule2.Table1.First;
    while not DataModule2.Table1.Eof do
    begin
      text4 := '';
      try
        Label18.Caption := IntToStr(laufNummer);
        Label18.Refresh;
        Inc(laufNummer);

        { The fields that are wanted are added to the text. }
        if gIntWert140 = 1 then
          text4 := text4 + ' * ' + DataModule2.Table1Gebjahr.AsString;
        if gIntWert141 = 1 then
          text4 := text4 + ' ' + Trim(DataModule2.Table1Gebort.AsString);
        if gIntWert142 = 1 then
          text4 := text4 + ' ~ ' + DataModule2.Table1Taufjahr.AsString;
        if gIntWert143 = 1 then
          text4 := text4 + ' ' + DataModule2.Table1Taufort.AsString;
        if gIntWert144 = 1 then
          text4 := text4 + ' + ' + DataModule2.Table1Stjahr.AsString;
        if gIntWert145 = 1 then
          text4 := text4 + ' ' + DataModule2.Table1Stort.AsString;
        if gIntWert146 = 1 then
          text4 := text4 + ' # ' + DataModule2.Table1Begjahr.AsString;
        if gIntWert147 = 1 then
          text4 := text4 + ' ' + DataModule2.Table1Begort.AsString;
        if gIntWert148 = 1 then
          text4 := text4 + ' ' + DataModule2.Table1Beruf.AsString;
        if gIntWert149 = 1 then
          text4 := text4 + ' ' + DataModule2.Table1IDNR.AsString;

        if (Trim(DataModule2.Table1Name.AsString) <> '') and
           (Trim(DataModule2.Table1Name.AsString) <> 'NN') and
           (Trim(DataModule2.Table1Name.AsString) <> '?') then
        begin
          ucase(DataModule2.Table1Name.AsString, text5);
          if text5 + ' ' + DataModule2.Table1Vornamen.AsString + text4 = text2 then
          begin
            { The person was written before: the first entry gets the
              number of the person that was found first. }
            if personenAnzahl = 0 then
            begin
              DataModule2.Table14.Append;
              DataModule2.Table14Zeile.AsString := '(' + text3 + ') ' + text2;
              DataModule2.Table14.Post;
            end;
            DataModule2.Table14.Append;
            ucase(DataModule2.Table1Name.AsString, text6);
            DataModule2.Table14Zeile.AsString := '(' +
              IntToStr(DataModule2.Table1Nummer.AsInteger) + ') ' + text6 + ' ' +
              DataModule2.Table1Vornamen.AsString + text4;
            DataModule2.Table14.Post;
            personenAnzahl := 1;
          end
          else
            personenAnzahl := 0;
        end;

        { The text of the person is kept for the comparison with the next
          person. }
        ucase(DataModule2.Table1Name.AsString, text5);
        text2 := text5 + ' ' + DataModule2.Table1Vornamen.AsString;
        if gIntWert140 = 1 then
          text2 := text2 + ' * ' + DataModule2.Table1Gebjahr.AsString;
        if gIntWert141 = 1 then
          text2 := text2 + ' ' + Trim(DataModule2.Table1Gebort.AsString);
        if gIntWert142 = 1 then
          text2 := text2 + ' ~ ' + DataModule2.Table1Taufjahr.AsString;
        if gIntWert143 = 1 then
          text2 := text2 + ' ' + DataModule2.Table1Taufort.AsString;
        if gIntWert144 = 1 then
          text2 := text2 + ' + ' + DataModule2.Table1Stjahr.AsString;
        if gIntWert145 = 1 then
          text2 := text2 + ' ' + DataModule2.Table1Stort.AsString;
        if gIntWert146 = 1 then
          text2 := text2 + ' # ' + DataModule2.Table1Begjahr.AsString;
        if gIntWert147 = 1 then
          text2 := text2 + ' ' + DataModule2.Table1Begort.AsString;
        if gIntWert148 = 1 then
          text2 := text2 + ' ' + DataModule2.Table1Beruf.AsString;
        if gIntWert149 = 1 then
          text2 := text2 + ' ' + DataModule2.Table1IDNR.AsString;
        text3 := IntToStr(DataModule2.Table1Nummer.AsInteger);
      except
      end;
      DataModule2.Table1.Next;
    end;
  end;

  Label18.Visible := False;
  Label19.Visible := False;
  tabenab;
  DataModule2.Table1.IndexName := '';
  DataModule2.Table1.FindKey([personenNummer]);
  if gModus = 'Einz' then
  begin
    StringGrid5.Visible := True;
    Exit;
  end;
  if DataModule2.Table14.RecordCount <= 0 then
  begin
    ShowMessage('Keine Treffer gefunden.');
    Exit;
  end;

  { The report is prepared. }
  Form16.SpeedButton3.Visible := True;
  Form16.SpeedButton6.Visible := False;
  QRDefault;
  Form15.QRMemo1.Lines.Clear;
  Form15.QRDBText1.DataField := '';
  Form15.QRDBText2.DataField := '';
  Form15.QuickRep1.DataSet := DataModule2.Table14;
  Form15.QRDBText1.DataSet := DataModule2.Table14;
  Form15.QRDBText1.DataField := 'zeile';
  Form15.QRDBText1.Enabled := True;
  Form15.QRDBText2.Enabled := True;
  Form15.QRDBText1.Font.Name := 'Arial';
  Form15.QRDBText2.Font.Name := 'Arial';
  Form15.QRDBText1.Font.Size := 10;
  Form15.QRDBText2.DataSet := nil;
  Form15.QRDBText1.Alignment := taLeftJustify;
  Form15.QRDBText2.Alignment := taRightJustify;
  Form15.QRDBText1.Left := 10;
  Form15.QRDBText1.Width := 258;
  Form15.QRDBText2.Left := 0;
  Form15.QRDBText2.Width := 0;
  Form15.QRLabel1.Caption := 'Einzelpersonen';
  Form15.QRLabel3.Caption := 'Einzelpersonen';
  if gModus = 'Dopp' then
  begin
    Form15.QRLabel1.Caption := 'Doppel-/Mehrfach-Eintr' + #228 + 'ge';
    Form15.QRLabel3.Caption := 'Doppel-/Mehrfach-Eintr' + #228 + 'ge';
  end;
  DataModule2.Table14.Open;
  Form15.QuickRep1.Page.Columns := 1;
  Form15.QRLabel2.Caption := '(= ohne Eltern, Kinder, Ehe o' + #228 + '., nicht adoptiert)';
  if gModus = 'Dopp' then
    Form15.QRLabel2.Caption := '(Name, Vorname' + gStrTextWert117 + ' gleich.)';
  { The original sets the event for the preview of the report and shows
    the preview; the compatibility layer of QuickReport has neither. }
end;

procedure TForm1.DBLookupComboBox4Enter;
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.DBGrid3Exit(Sender: TObject);
begin
  DBGrid3.Visible := False;

  Label81.Visible := False;

  DBComboBox3.SetFocus;

end;

procedure TForm1.DBGrid3KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  //006059E4: 'Esc' nimmt die Auswahl zurueck.
  if Key = VK_ESCAPE then
  begin
    DBComboBox3.Text := '';
    DBGrid3.Visible := False;
    Label81.Visible := False;
    DBComboBox3.SetFocus;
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
begin
  //00585814: DBComboBox3-Wahl (V/M) in der Tabelle31 verlinken.
  DataModule2.Table31.Open;
  DataModule2.Table31.IndexName := '';
  if DataModule2.Table31.FindKey([DataModule2.Table1Nummer.AsInteger]) then
    DataModule2.Table31.Edit
  else
  begin
    DataModule2.Table31.Append;
    DataModule2.Table31Nummer.AsInteger := DataModule2.Table1Nummer.AsInteger;
  end;
  if DBComboBox3.Text = 'V' then
    DataModule2.Table31Av.AsInteger := DBGrid3.Fields[0].AsInteger;
  if DBComboBox3.Text = 'M' then
    DataModule2.Table31Am.AsInteger := DBGrid3.Fields[0].AsInteger;
  DataModule2.Table31.Post;
  DBGrid3.Visible := False;
  Label81.Visible := False;
  DBComboBox3.SetFocus;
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
  DataModule2.Table38.Open;
  DataModule2.Table38.IndexName := 'tit';
  DataModule2.Table38.First;

  if Sender = ComboBox23 then
    bezeichnung := 'Neue Quelle (Heirat (Kirche))'
  else if Sender = ComboBox24 then
    bezeichnung := 'Neue Quelle (Heirat (Standesamt))'
  else if Sender = ComboBox25 then
    bezeichnung := 'Neue Quelle (Scheidung)';

  if Button = mbRight then
  begin
    if InputQuery(bezeichnung, 'Quelle: ', quelle) then
      if Trim(quelle) <> '' then
      begin
        if not DataModule2.Table38.FindKey([quelle]) then
        begin
          Inc(anzahl);
          DataModule2.Table38.Append;
          DataModule2.Table38Titel.AsString := quelle;
          DataModule2.Table38.Post;
        end;

        if Sender = ComboBox23 then
        begin
          DataModule2.Table5.Edit;
          DataModule2.Table5Hqu.AsString := IntToStr(anzahl);
          DataModule2.Table5.Post;
        end
        else if Sender = ComboBox24 then
        begin
          DataModule2.Table5.Edit;
          DataModule2.Table5Saqu.AsString := IntToStr(anzahl);
          DataModule2.Table5.Post;
        end
        else if Sender = ComboBox25 then
        begin
          DataModule2.Table5.Edit;
          DataModule2.Table5Schqu.AsString := IntToStr(anzahl);
          DataModule2.Table5.Post;
        end;
      end;
  end;
end;

procedure TForm1.DBLookupComboBox19Click;
begin
  DataModule2.Table38.IndexName := 'tit';

end;

procedure TForm1.DBComboBox3Change(Sender: TObject);
begin
  //006053EC: V/M-Wahl fuehrt eine SQL-Abfrage aus und zeigt die Treffer
  //in DBGrid3 an. Der Text der ersten SQL-Zeile ist im Listing
  //abgeschnitten; die Rekonstruktion setztgroebere Vollansicht um.
  if Pos(DBComboBox3.Text, 'VM') > 0 then
  begin
    Query1.SQL.Clear;
    { Da der Original-SQL-Text im IDR-Listing abgeschnitten ist:
      die Spaltenbeschreibung entsprechend der Spaltenbreiten }
    Query1.SQL.Add('select nummer, name || " " || vornamen || " * " ||');
    Query1.SQL.Add('gebjahr || ", + " || stjahr, name, vornamen, gebjahr');
    Query1.SQL.Add('from awd');
    if DBComboBox3.Text = 'V' then
    begin
      Query1.SQL.Add('where geschlecht="m"');
      Label81.Caption := 'Adoptiv-Vater';
    end;
    if DBComboBox3.Text = 'M' then
    begin
      Query1.SQL.Add('where geschlecht="w"');
      Label81.Caption := 'Adoptiv-Mutter';
    end;
    Query1.SQL.Add('order by name,vornamen,gebjahr');
    DataSource1.DataSet := Query1;
    Query1.Open;
    DBGrid3.DataSource := DataSource1;
    Label81.Visible := True;
    DBGrid3.Columns[0].Width := 60;
    DBGrid3.Columns[1].Width := 272;
    DBGrid3.Columns[2].Width := 0;
    DBGrid3.Columns[3].Width := 0;
    DBGrid3.Columns[4].Width := 0;
    DBGrid3.Show;
    DBComboBox3.SetFocus;
    DataModule2.Table1.Edit;
  end;
end;

procedure TForm1.DBComboBox3Exit(Sender: TObject);
begin
  { The entry of the list is removed when the field is left empty. }
  if DBComboBox3.Text = '' then
  begin
    DataModule2.Table31.Open;
    DataModule2.Table31.IndexName := '';
    if DataModule2.Table31.FindKey([DataModule2.Table1Nummer.AsInteger]) then
      DataModule2.Table31.Delete;
  end;
end;


procedure TForm1.drucken1Click(Sender: TObject);
var
  s: AnsiString;
begin
  //0060482C: Druck der Ergebnisse der "Globale Suche" (Form15/QuickRep).
  gModus := 'Over';
  s := '';
  if DataModule2.Table16.RecordCount <= 0 then
  begin
    ShowMessage('Keine Suchergebnisse vorhanden.');
    Exit;
  end;
  if not InputQuery('Globale Suche', 'Überschrift: ', s) then
    Exit;
  gStrWert1 := s;
  gUntertitel := 'Nr.       Name' + ' ' + 'geb.am' + ' ' + 'in' + ' ' + '...';
  { list form layout to be per recon approximation of coping/caps (the
    positions row over deviations are in the 0060482C listing). }
  Form15.QuickRep1.DataSet := DataModule2.Table16;
  Form15.QuickRep1.Page.Orientation := poLandscape;
  Form15.QuickRep1.Page.Columns := 1;
  Form15.QRMemo1.Lines.Clear;
  Form15.QRLabel2.Font.Style := [];
  Form15.QRDBText3.Enabled := True;
  Form15.QRDBText4.Enabled := True;
  Form15.QRDBText5.Enabled := True;
  Form15.QRDBText6.Enabled := True;
  Form15.QRDBText7.Enabled := True;
  Form15.QRDBText8.Enabled := True;
  Form15.QRDBText9.Enabled := True;
  Form15.QRDBText10.Enabled := True;
  Form15.QRDBText11.Enabled := True;
  Form15.QRDBText12.Enabled := True;
  Form15.QRDBText13.Enabled := True;
  Form15.QRDBText14.Enabled := True;
  Form15.QRDBText15.Enabled := True;
  Form15.QRShape1.Width := 980;
  Form15.QRShape2.Width := 980;
  Form15.QRShape3.Enabled := True;
  Form15.QRShape3.Width := 980;
  Form15.QRLabel3.Caption := 'Globale Suche';
  Form15.QRDBText1.DataSet := DataModule2.Table16;
  Form15.QRDBText2.DataSet := DataModule2.Table16;
  Form15.QRDBText3.DataSet := DataModule2.Table16;
  Form15.QRDBText4.DataSet := DataModule2.Table16;
  Form15.QRDBText5.DataSet := DataModule2.Table16;
  Form15.QRDBText6.DataSet := DataModule2.Table16;
  Form15.QRDBText7.DataSet := DataModule2.Table16;
  Form15.QRDBText8.DataSet := DataModule2.Table16;
  Form15.QRDBText9.DataSet := DataModule2.Table16;
  Form15.QRDBText10.DataSet := DataModule2.Table16;
  Form15.QRDBText11.DataSet := DataModule2.Table16;
  Form15.QRDBText12.DataSet := DataModule2.Table16;
  Form15.QRDBText13.DataSet := DataModule2.Table16;
  Form15.QRDBText14.DataSet := DataModule2.Table16;
  Form15.QRDBText15.DataSet := DataModule2.Table16;
  Form15.QRDBText1.DataField := 'name';
  Form15.QRDBText2.DataField := 'nummer';
  Form15.QRDBText3.DataField := 'gebtag';
  Form15.QRDBText4.DataField := 'gebmonat';
  Form15.QRDBText5.DataField := 'gebjahr';
  Form15.QRDBText6.DataField := 'gebort';
  Form15.QRDBText7.DataField := 'sttag';
  Form15.QRDBText8.DataField := 'stmonat';
  Form15.QRDBText9.DataField := 'stjahr';
  Form15.QRDBText10.DataField := 'stort';
  Form15.QRDBText11.DataField := 'htag';
  Form15.QRDBText12.DataField := 'hmonat';
  Form15.QRDBText13.DataField := 'hjahr';
  Form15.QRDBText14.DataField := 'hort';
  Form15.QRDBText15.DataField := 'hname';
  Form15.QRDBText1.Font.Size := 8;
  Form15.QRDBText2.Font.Size := 8;
  Form15.QRDBText3.Font.Size := 8;
  Form15.QRDBText4.Font.Size := 8;
  Form15.QRDBText5.Font.Size := 8;
  Form15.QRDBText6.Font.Size := 8;
  Form15.QRDBText7.Font.Size := 8;
  Form15.QRDBText8.Font.Size := 8;
  Form15.QRDBText9.Font.Size := 8;
  Form15.QRDBText10.Font.Size := 8;
  Form15.QRDBText11.Font.Size := 8;
  Form15.QRDBText12.Font.Size := 8;
  Form15.QRDBText13.Font.Size := 8;
  Form15.QRDBText14.Font.Size := 8;
  Form15.QRDBText15.Font.Size := 8;
  { Kopf-/Spaltenanordnung (entnimmt der 0060482C-Listing) }
  Form15.QRDBText1.Top := 0;
  Form15.QRDBText2.Top := 0;
  Form15.QRDBText2.Left := 10;
  Form15.QRDBText2.Width := 35;
  Form15.QRDBText1.Left := 51;
  Form15.QRDBText1.Width := 150;
  Form15.QRDBText3.Left := 210;
  Form15.QRDBText3.Width := 21;
  Form15.QRDBText4.Left := 231;
  Form15.QRDBText4.Width := 16;
  Form15.QRDBText5.Left := 247;
  Form15.QRDBText5.Width := 32;
  Form15.QRDBText6.Left := 279;
  Form15.QRDBText6.Width := 120;
  Form15.QRDBText7.Left := 400;
  Form15.QRDBText7.Width := 21;
  Form15.QRDBText8.Left := 421;
  Form15.QRDBText8.Width := 16;
  Form15.QRDBText9.Left := 437;
  Form15.QRDBText9.Width := 32;
  Form15.QRDBText10.Left := 469;
  Form15.QRDBText10.Width := 120;
  Form15.QRDBText11.Left := 590;
  Form15.QRDBText11.Width := 39;
  Form15.QRDBText12.Left := 628;
  Form15.QRDBText12.Width := 19;
  Form15.QRDBText13.Left := 647;
  Form15.QRDBText13.Width := 23;
  Form15.QRDBText14.Left := 668;
  Form15.QRDBText14.Width := 123;
  Form15.QRDBText15.Left := 796;
  Form15.QRDBText15.Width := 175;
  DataModule2.Table16.Open;
  Form15.QRLabel1.Caption := gStrWert1;
  if Length(gUntertitel) > 0 then
  begin
    Form15.QRLabel2.Caption := gUntertitel;
    Form15.QRBand1.Height := 55;
  end;
  Form15.QRBand3.Height := 19;
  Form15.QRShape1.Left := Form15.QRShape1.Width - 75;
  Form16.Label5.Visible := False;
  Form16.Button9.Visible := False;
  Form16.Button5.Visible := False;
  Form16.SpeedButton6.Enabled := False;
  Form16.SpeedButton1.Enabled := True;
  { Form15.QuickRep1.Preview - die Vorschau ist im
    Kompatibilitaetsschicht nicht implementiert. }
end;

procedure TForm1.QRDefault;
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
  d, kk, oo: Double;            {Kekulé-Zahlen: 006012D9, -42, -50}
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
  if (Edit1.Text = '') and (Edit2.Text = '') then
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
  s1 := ComboBox4.Text;               {00601000}
  ucase(s1, s2);                      {00601011}
  s3 := DBEdit2.Field.AsString;       {00601023}
  gUntertitel := 'Vorfahren von' + s2 + ' ' + s3; {00601039}
  {0060104E-00601097: Optional wird die Religion aus Tabelle1 angehängt.}
  if Form31.CheckBox5.Checked and (DataModule2.Table1Religion.AsString <> '') then
    gUntertitel := gUntertitel + '; ' + DataModule2.Table1Religion.AsString; {00601083}
  {006010B6-00601116: Bei vorhandenem Geburtsjahr wird es an den Titel
    angehängt;}
  if DataModule2.Table1Gebjahr.AsString <> '' then
    gUntertitel := gUntertitel + ', ' + DataModule2.Table1Gebjahr.AsString + ' - '
  else
    gUntertitel := gUntertitel + ' ( - ';
  {0060111B-00601143: das Staatsjahr schließt die Klammer.}
  if DataModule2.Table1Stjahr.AsString <> '' then
    gUntertitel := gUntertitel + DataModule2.Table1Stjahr.AsString + ')'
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
  DataModule2.Table9.Open;            {00601278}
  DataModule2.Table9.IndexName := '';
  DataModule2.Table17.Open;           {00601294}
  DataModule2.Table17.IndexName := '';
  DataModule2.Table18.Open;           {006012B0}
  DataModule2.Table18.IndexName := 'nm';
  {006012CF-00601313: Kekul-Start (d) und der Basisfaktor 1 fuer die
    Ahnentafel-Nummern. Die Originalwerte werden als Double gefuehrt
    (Extended-Zwischenwerte des FPU-Netzes).}
  d := StrToFloat(gStrTextWert14);     {006012CF}
  oo := 1.0;
  {0060135F-00601381: Arbeits-Tabelle Table24 neu anlegen.}
  DataModule2.Table24.Close;
  DataModule2.Table24.EmptyTable;
  DataModule2.Table24.Open;
  DataModule2.Table24.IndexName := '';
  DataModule2.Table24.Append;
  DataModule2.Table24Nummer.AsInteger := ANummer; {006013B7}
  DataModule2.Table24Lfdn.AsInteger := a;         {006013C4}
  DataModule2.Table24Pp.AsInteger := b;           {006013D5}
  DataModule2.Table24Gen.AsInteger := h;          {0060142B}
  DataModule2.Table24Kek.AsFloat := d;            {006013E8}
  DataModule2.Table24Kekr.AsFloat := oo;          {006012FD}
  DataModule2.Table24Geschlecht.AsString := AText; {0060143E}
  DataModule2.Table24.Post;                        {00601449}
  {0060147A-006014B0: Existiert die Wurzel nicht, ist nichts zu tun.}
  DataModule2.Table17.IndexName := '';             {0060147A}
  if not DataModule2.Table17.FindKey([ANummer]) then
    Exit;                                          {006014B0}
  {006014B6-006014F2: Fortschrittsanzeige setzen.}
  Label19.Caption := 'Vorfahren ermitteln';        {006014B6}
  lab18ein;
  Label18.Caption := IntToStr(b);                  {006014CD}
  Label18.Refresh;
  {006014F7-00601F23: Jede Tabellenzeile erzeugt den naechsten Schritt.
    Der Zyklus endet, wenn der Hochzaehler h die Zielgeneration
    ueberschreitet oder keine laufende Nummer mehr existiert.}
  repeat
    {006014CD-006014F2: Fortschrittszeile fuer diese Zeile setzen.}
    Label18.Caption := IntToStr(b);
    Label18.Refresh;
    {006014F7-0060151E: Datensatz der laufenden Nummer c lesen.}
    if not DataModule2.Table24.FindKey([c]) then
      Break;                                       {0060151E}
    d := DataModule2.Table24Kek.AsFloat;           {00601524}
    oo := DataModule2.Table24Kekr.AsFloat;         {00601535}
    c := c + 1;                                    {00601546}
    {00601549-00601593: Der Zaehler h steigt um Eins, wenn 2^(h+1)
      nicht kleiner als die verdoppelte Ahnentafelnummer ist (FPU-Emu).}
    if not (Trunc(Exp(Ln(2) * (h + 1))) < Trunc(oo * 2.0)) then
      h := h + 1;
    if h > i then                                  {00601596}
      Break;                                       {0060159C}
    {006015A2-006015D1: Der Personenstammsatz zur laufenden Nummer.}
    if DataModule2.Table24Nummer.AsInteger <= 0 then
      Continue;                                    {006015AF}
    if not DataModule2.Table17.FindKey([DataModule2.Table24Nummer.AsInteger]) then
      Continue;                                    {006015D1}
    {==== Vaterzweig 006015E8-00601D8E ====
      Beide Elternteile werden fuer denselben Stammesatz geprueft; die
      Auswertung des Richtungskennzeichens (gModus) liegt in den
      Beschreibungsbloecken der Registerphase.}
    {006015E8-006015F5: Fehlt der Vater, wird nur der Mutterzweig gemacht.}
    if DataModule2.Table17Vater.AsInteger > 0 then
    begin
      {006015FB-00601636: Nummernkennung des Vaters und Duplikatscheck}
      s1 := zahl6(DataModule2.Table17Vater.AsInteger);
      if Pos(s1, lit) = 0 then
      begin
        a := a + 1;                                {00601638}
        {0060164E-0060165D: Der Vater liegt im Personenstamm (Tabelle9)}
        if DataModule2.Table9.FindKey([DataModule2.Table17Vater.AsInteger]) then
        begin
          b := b + 1;                              {00601665}
          DataModule2.Table24.Append;              {00601670}
          DataModule2.Table24Nummer.AsInteger := DataModule2.Table17Vater.AsInteger; {0060167D}
          DataModule2.Table24Lfdn.AsInteger := a;  {0060168F}
          DataModule2.Table24Pp.AsInteger := b;    {006016A2}
          DataModule2.Table24Kekr.AsFloat := oo * 2.0; {006016AD}
          DataModule2.Table24Kek.AsFloat := d * 2.0;   {006016CD}
          DataModule2.Table24Geschlecht.AsString := 'm'; {006016F5}
          lit := lit + s1 + '*';                   {00601712}
          {0060173B-0060195B: Das Ehepaar-Register zum Vater. Ohne
            Treffer wird der Beschreibungsteil uebersprungen (00601D61).}
          if DataModule2.Table18.FindKey([DataModule2.Table17Vater.AsInteger]) then {00601742}
          begin
            {00601764-00601D5B: Jede Registerzeile des Vaters ergaenzt
              die Beschreibung der Ehe; sie wird in der Arbeits-Tabelle
              Table24 aufgebaut.}
            while (not DataModule2.Table18.Eof) and
                  (DataModule2.Table18Epnum.AsInteger = DataModule2.Table17Vater.AsInteger) do
            begin
              {00601788-006017D3: Trauungsverhaeltnis: Ehes-Name}
              if Pos('Ehes', DataModule2.Table18Verbind.AsString) > 0 then
                s2 := 'oo'
              else
                s2 := 'o-o';
              {006017E3-0060180F: Der Standesamtblock wird nur gebaut,
                wenn einer der beiden Werte gefuellt ist.}
              if (DataModule2.Table18Sajahr.AsString <> '') or
                 (DataModule2.Table18Saort.AsString <> '') then
              begin
                {0060191C-006019C3: Die Standesamtsdaten (S = Standesamt)
                  werden in die Datenzeile gebracht; Kennzeichnungen
                  aus dem Register kommen aus dem Formular.}
                s0 := '(S) ';
                datumNormalisieren(DataModule2.Table18Satag.AsString, s4);    {0060195B}
                s0 := s0 + s4 + '.';
                datumNormalisieren(DataModule2.Table18Samonat.AsString, s4); {00601971}
                s0 := s0 + s4 + '.';
                datumNormalisieren(DataModule2.Table18Sajahr.AsString, s4);  {0060198E}
                s0 := s0 + s4 + '.';
                datumNormalisieren(DataModule2.Table18Saort.AsString, s4);   {006019AB}
                s0 := s0 + s4;
                {006018A3-00601B76/00601C46: Je nach Richtungsmerkmal des
                  Programms ('vogr'/'Nachf') werden die Kennungen aus
                  den Form31-CheckBoxes an die Datenzeile angehaengt.}
                if Form31.CheckBox2.Checked and (DataModule2.Table18Hqu.AsString <> '') then
                  s0 := s0 + ' [' + DataModule2.Table18Hqu.AsString + ']';
                if Form31.CheckBox14.Checked and (DataModule2.Table18Satrauz.AsString <> '') then
                  s0 := s0 + '; TZ: ' + DataModule2.Table18Satrauz.AsString;
                {006019D1/00601D16: Die fertige Zeile kommt in die
                  Beschreibungsspalte Hd der Tabelle Table24 (Textformel).}

                DataModule2.Table24Hd.AsString := s0;
              end;
              {00601D43-00601D4A: Row-Ende-Flag des BDE-Zeilenpuffers
                pruefen. Die naechste Registerzeile muss zum selben
                Eintrag des Vaters gehoeren.}
              DataModule2.Table18.Next;
              {00601D61-00601D82: Der Zeilenwert wird bei neuen
                Hoechstwerten in die Spalte Gen geschrieben.}
              if h > hmax then
              begin
                DataModule2.Table24Gen.AsInteger := h; {00601D69}
                hmax := h;                        {00601D7F}
              end;
              DataModule2.Table24.Post;            {00601D82}
            end; {while Registerzeilen}
          end
          else                                     {00601D59}
          begin
            if h > hmax then
            begin
              DataModule2.Table24Gen.AsInteger := h;
              hmax := h;
            end;
            DataModule2.Table24.Post;              {00601D82}
          end;
        end;
      end;
    end;

    {==== Mutterzweig 00601D92-00601F01 ====
      Er wird fuer denselben Stammesatz durchgefuehrt wie der Vater;
      der bisher ergaenzte Paar-Kontext bestimmt die Beschreibung.}
    {00601D8C-00601DCF: Die Mutter wird geprueft, Duplikate werden
      uebersprungen.}
    if DataModule2.Table17Mutter.AsInteger > 0 then
    begin
      s3 := zahl6(DataModule2.Table17Mutter.AsInteger);
      if Pos(s3, lit) = 0 then
      begin
        a := a + 1;                                {00601DE4}
        {00601DF0-00601E0B: Vorkommen im Personenstamm pruefen}
        if DataModule2.Table9.FindKey([DataModule2.Table17Mutter.AsInteger]) then
        begin
          b := b + 1;                              {00601E11}
          DataModule2.Table24.Append;              {00601E14}
          DataModule2.Table24Nummer.AsInteger := DataModule2.Table17Mutter.AsInteger; {00601E29}
          DataModule2.Table24Lfdn.AsInteger := a;  {00601E3B}
          DataModule2.Table24Pp.AsInteger := b;    {00601E4E}
          DataModule2.Table24Kekr.AsFloat := oo * 2.0 + 1; {00601E59}
          DataModule2.Table24Kek.AsFloat := d * 2.0 + 1;   {00601E7F}
          DataModule2.Table24Geschlecht.AsString := 'w'; {00601EAD}
          lit := lit + s3 + '*';                   {00601EBA}
          if h > hmax then
          begin
            DataModule2.Table24Gen.AsInteger := h;
            hmax := h;
          end;
          DataModule2.Table24.Post;                {00601F0E}
        end;
      end;
    end;
  until False;                                     {00601F1E}

  {00601F23-00601F4C: Die Fortschrittszeilen werden verborgen, die
    Zusammenfassung wird nur bei den Listen-Aufgaben gezeigt.}
  Label18.Visible := False;                         {00601F25}
  Label19.Visible := False;                         {00601F32}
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
var
  personNummer: Integer;
begin
  { The chart of the descendants is shown. }
  personNummer := DataModule2.Table1Nummer.AsInteger;
  speich1;
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  if DataModule2.Table1.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  if StringGrid2.Cells[1, 0] = '' then
  begin
    ShowMessage('Keine Nachfahren gefunden.');
    Exit;
  end;
  gIntWert121 := 0;
  gModus := 'Nachgr1';
  gAktivesFormular := Form14;
  Form12.Caption := 'Nachfahren-Grafik I';
  Form12.ShowModal;
  gStrTextWert12 := '1';
  if (Form12.SpinEdit1.Value - 1 < 0) or (gIntWert121 = 1) then
  begin
    Form12.ModalResult := 2;
    gIntWert121 := 1;
  end
  else
  begin
    DataModule2.Table1.FindKey([personNummer]);
    anzeigen;
  end;
end;

procedure TForm1.Grafikalt1Click(Sender: TObject);
begin
  { The chart of the ancestors is shown. }
  speich1;
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  if DataModule2.Table1.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  if (DataModule2.Table1Vater.AsInteger = 0) and
     (DataModule2.Table1Mutter.AsInteger = 0) then
  begin
    ShowMessage('Keine Vorfahren gefunden.');
    Exit;
  end;
  gModus := 'Vorgr1';
  gAktivesFormular := Form13;
  gIntWert121 := 0;
  Form12.Caption := 'Vorfahren-Grafik I';
  Form12.ShowModal;
  anzeigen;
end;

procedure TForm1.allePersonen3Click(Sender: TObject);
begin
  { The family tree with all the persons is shown. }
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  if DataModule2.Table1.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  aspitz(Sender);
end;

procedure TForm1.Basisahnen1Click(Sender: TObject);
begin
  { The family tree of the direct ancestors is shown. }
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  if DataModule2.Table1.RecordCount < 2 then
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
  vn: AnsiString;
  trim2: AnsiString;
  f: TForm19;
begin
  //005FBF0C: Parameterdialog fuer Nachfahren- undVorfahrenlisten
  //anzeigen und danach die Liste waehlen bzw. den Dialog verlassen.
  PageControl1.ActivePage := TabSheet2;
  DataModule2.Table38.Open;
  DataModule2.Table38.IndexName := 'tit';
  DataModule2.Table38.First;
  if gModus = 'Nach' then
  begin
    nach := Trim(StringGrid2.Cells[1, 0]);
    if nach = '' then
    begin
      ShowMessage('Keine Nachfahren gefunden.');
      Exit;
    end;
  end;
  if gModus = 'Vorf' then
  begin
    trim1 := Trim(Edit1.Text);
    trim2 := Trim(Edit2.Text);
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
    begin
      Form19.Caption := 'Parameter f' + #252 + 'r Nachfahrenlisten';
      Form19.cmbListenart.Items.Clear;
      Form19.cmbListenart.Items.Add('Nachfahrenliste');
      Form19.cmbListenart.Items.Add('Stammliste');
      Form19.chkNichtehelich.Show;
      Form19.chkAndereSchreibweise.Show;
      Form19.panListenoptionen.Height := 127;
      Form19.panListenart.Top := 127;
      Form19.panGenerationen.Top := 176;
      Form19.panGenerationen.Height := 73;
      Form19.edtKekNr.Visible := False;
      Form19.btnKekWeniger.Visible := False;
      Form19.btnKekMehr.Visible := False;
      Form19.lblKekNr.Visible := False;
    end
    else if gModus = 'Vorf' then
    begin
      Form19.Caption := 'Parameter f' + #252 + 'r Vorfahrenlisten';
      Form19.cmbListenart.Items.Clear;
      Form19.cmbListenart.Items.Add('chronologisch');
      Form19.cmbListenart.Items.Add('alphabetisch');
      Form19.chkNichtehelich.Visible := False;
      Form19.chkAndereSchreibweise.Visible := False;
      Form19.panListenoptionen.Hide;
      Form19.panListenoptionen.Height := 85;
      Form19.panListenart.Top := 85;
      Form19.panGenerationen.Top := 134;
      Form19.panGenerationen.Height := 115;
      Form19.edtKekNr.Show;
      Form19.edtKekNr.Top := 88;
      Form19.btnKekWeniger.Show;
      Form19.btnKekWeniger.Top := 90;
      Form19.btnKekMehr.Show;
      Form19.btnKekMehr.Top := 90;
      Form19.lblKekNr.Show;
      Form19.lblKekNr.Top := 63;
    end
    else
      Form19.panListenoptionen.Hide;
    Form19.ShowModal;
    if Form19.ModalResult <> 2 then
    begin
      { Form15.QuickRep1.OnPreview := showpreview und
        Form15.QuickRep1.Preview - die Vorschau ist im
        Kompatibilitaetsschicht nicht implementiert. }
    end;
  finally
    Form19.Release;
  end;
end;

procedure TForm1.Proband1Click(Sender: TObject);
begin
  { The family tree of the "Proband" is shown. }
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  if DataModule2.Table1.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  gModus := 'Sppr';
  pspitz(Sender);
end;

procedure TForm1.ehtest(var s: string; epnum: Integer);
  //005FE42C: das Partner-Datum in s anhaengen. Alle Eintraege der
  //Table18 mit der gesuchten Ehepartner-Nummer werden durchlaufen:
  //zuerst werden die Partner-Hochzeitsdaten, dann die eigenen
  //Herzstuecke (Ehe-Schluessel) gehaengt und am Ende das Ehe-'E'.
var
  tag: string;
  mon: string;
  jahr: string;
begin
  s := '';
  DataModule2.Table18.IndexName := 'num';
  DataModule2.Table18.FindKey([epnum]);
  while not DataModule2.Table18.EOF do
  begin
    if DataModule2.Table18Nummer.AsInteger <> epnum then
      Break;
    if DataModule2.Table18Epnum.AsInteger > 0 then
    begin
      if (DataModule2.Table18Sajahr.AsString <> '') or
         (DataModule2.Table18Saort.AsString <> '') then
      begin
        s := s + zahl6(DataModule2.Table18Epnum.AsInteger) +
          Format('%2s', [DataModule2.Table18Satag.AsString]) + '.' +
          Format('%2s', [DataModule2.Table18Samonat.AsString]) + '.' +
          Format('%4s', [DataModule2.Table18Sajahr.AsString]);
      end
      else
      begin
        s := s + zahl6(DataModule2.Table18Epnum.AsInteger) +
          Format('%2s', [DataModule2.Table18Htag.AsString]) + '.' +
          Format('%2s', [DataModule2.Table18Hmonat.AsString]) + '.' +
          Format('%4s', [DataModule2.Table18Hjahr.AsString]);
      end;
      if Pos('Ehes', DataModule2.Table18Verbind.AsString) > 0 then
        s := s + 'E'
      else
        s := s + ' ';
    end;
    DataModule2.Table18.Next;
  end;
end;

procedure TForm1.Adressendateischreiben1Click(Sender: TObject);
begin
  //005FD964: Adressen-Liste schreiben (ueber den Dialog in Form3).
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  speich1;
  if DataModule2.Table1.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  Form3.adrschreib;
end;

procedure TForm1.TabSheet8Enter(Sender: TObject);
begin
  { Der Frame bereitet die Rohdaten synchron fuer sein Label auf. }
  AdresseFrame.ZeigeTitel(DataModule2.Table1Name.AsString,
    DataModule2.Table1Vornamen.AsString);
end;

procedure TForm1.Listen2Click(Sender: TObject);
begin
  { The list of the ancestors ("Vorfahren") is shown. }
  PageControl1.ActivePage := TabSheet2;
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
  DataModule2.Table1.Open;
  DataModule2.Table1.First;
  count := 0;
  while not DataModule2.Table1.Eof do
  begin
    if Pos(',', DataModule2.Table1Name.AsString) > 0 then
    begin
      DataModule2.Table1.Edit;
      posk := Pos(',', DataModule2.Table1Name.AsString);
      DataModule2.Table1Name.AsString :=
        Copy(DataModule2.Table1Name.AsString, 1, posk - 1) + ' ' +
        Copy(DataModule2.Table1Name.AsString, posk + 1,
          Length(DataModule2.Table1Name.AsString) - posk);
      DataModule2.Table1.Post;
      Inc(count);
    end;
    if Pos(',', DataModule2.Table1Vornamen.AsString) > 0 then
    begin
      DataModule2.Table1.Edit;
      posk := Pos(',', DataModule2.Table1Vornamen.AsString);
      DataModule2.Table1Vornamen.AsString :=
        Copy(DataModule2.Table1Vornamen.AsString, 1, posk - 1) + ' ' +
        Copy(DataModule2.Table1Vornamen.AsString, posk + 1,
          Length(DataModule2.Table1Vornamen.AsString) - posk);
      DataModule2.Table1.Post;
      Inc(count);
    end;
    DataModule2.Table1.Next;
  end;
  ShowMessage(IntToStr(count) + ' Ersetzungen vorgenommen.');
end;

procedure TForm1.geschachtelt1Click(Sender: TObject);
var
  geschlecht: ShortString;            //[ebp-8A] UpperCase(Geschlecht)
  startNummer: Integer;                       //[ebp-20] Nummer der Startperson
  datumKette: AnsiString;                 //[ebp-68] Datums-Kette
  partnerKette: AnsiString;                  //[ebp-6C] Partner-Kette von ehtest
  kinderKette, enkelKette, urenkelKette: AnsiString; //[ebp-34/-38/-3C] 6-stellige Nummern
  einrueckung1, einrueckung2, einrueckung3: AnsiString; //[ebp-44/-48/-4C]
  abstand1, abstand2, abstand3: AnsiString;    //[ebp-54/-58/-5C]
  feldVater, feldMutter: AnsiString; //[ebp-60/-64] 'Vater'/'Mutter'
  eheMarke: ShortString;                //[ebp-8E] 'oo' oder 'o-o'
  zaehler, i, partnerNummer: Integer;        //[ebp-94/-8/-2C]
  zaehler2, j, aktuelleNummer, referenzNummer: Integer;   //[ebp-98/-0C/-2C/-24]
  zaehler3, k: Integer;                 //[ebp-9C/-10]
  zaehler4, m, referenzNummer2: Integer;         //[ebp-0A0/-14/-28]
  zaehler5, n: Integer;                 //[ebp-0A4/-18]
  zaehler6, p: Integer;                 //[ebp-0A8/-1C]
  partnerKetteKind: AnsiString;                 //[ebp-70] Partnerliste des Kindes
  partnerKetteEnkel: AnsiString;                 //[ebp-74] Partnerliste des Enkels
  zeilenText, textPuffer, textPuffer2, datumText, datumText2, datumsteil: AnsiString; //Temp-Strings
begin
  { (005FE844) Geschachtelte Nachfahrenliste: ausgehend von der
    markierten Person wird ein Filter fuer未geborene/unscharfe Jahre
    gesetzt, Table14 als Arbeitsliste geleert und danach der Baum
    rekursiv aufgebaut. }
  //005FE847-005FE86D: mov ecx,80 = 128 -> 257 Slots [ebp-4]..[ebp-204],
  //push ecx/ebx/esi/edi, Self nach ESI, DataModule2 nach EBX;
  //SEH-Frame (push 600AD6), Handler 600AD6 -> @HandleFinally.
  try
    //005FE870-005FE889: TabSheet2 aktivieren und 'aus1' klicken.
    PageControl1.ActivePage := TabSheet2;
    aus1.Click;                                        //005FE889
    gModus := 'Schacht';                        //005FE896
    speich1;                                           //005FE89D
    //005FE8A2-005FE8BE: mindestens 2 Saetze, sonst Abbruch.
    if DataModule2.Table1.RecordCount < 2 then
    begin
      ShowMessage('Keine Daten verf' + #252 + 'gbar.'); //005FE8B9 (600B00)
      Exit;
    end;
    if PageControl1.PageCount <> 2 then
      PageControl1.ActivePage := TabSheet2;             //005FE8DF
    //005FE8E4-005FE91E: Grid2 muss eine Zelle [1,0] enthalten.
    if StringGrid2.Cells[1, 0] = '' then
    begin
      Application.MessageBox('', '', 0);                //005FE919 (600B18/600B24)
      Exit;
    end;
    //005FE92B-005FE973: Geschlecht als ShortString merken.
    geschlecht := UpperCase(DataModule2.Table1Geschlecht.AsString);
    startNummer := DataModule2.Table1Nummer.AsInteger;          //005FE985 ([ebp-20])
    //005FE988-005FEAE3: wenn gJahresFilter > 1 wird derselbe
    //Filter ('gebjahr<=n and taufjahr<=n') auf Table1, Table9 und
    //Table17 gesetzt (vtbl+198 SetFilter, +190 Filtered := True).
    if gJahresFilter > 1 then
    begin
      textPuffer := jahrFilterText(gJahresFilter);          //005FE9D6
      DataModule2.Table1.Filter := textPuffer;               //005FE9E8
      DataModule2.Table1.Filtered := True;             //005FE9F7
      DataModule2.Table9.Filter := textPuffer;               //005FEA53
      DataModule2.Table9.Filtered := True;             //005FEA65
      DataModule2.Table17.Filter := textPuffer;              //005FEAC1
      DataModule2.Table17.Filtered := True;            //005FEAD3
      DBText1.Color := $FFFF;                         //005FAE4
    end;
    //005FEAE9-005FEB06: zur gemerkten Person zurueckkehren
    //(FindKey mit Variant-Temp Typbyte 0 = varEmpty).
    DataModule2.Table1.FindKey([startNummer]);                  //005FEB06
    //005FEB0B-005FEB54: Table14 [0E0] leeren, danach Table17/18
    //und Table14 wieder oeffnen.
    DataModule2.Table14.Open;                          //005FEB13
    DataModule2.Table14.Close;                         //005FEB20
    DataModule2.Table14.EmptyTable;                    //005FEB2D
    DataModule2.Table14.Open;                          //005FEB3A
    DataModule2.Table17.Open;                         //005FEB47
    DataModule2.Table18.Open;                         //005FEB54
    //005FEB59-005FEBF8: Ueberschriften global setzen -
    //gStrWert1 := 'Nachfahren von' und
    //gUntertitel := ucase(Name) + ' ' + Vornamen + ', ' +
    //Beruf + '  ' + Religion (@LStrCatN 7).
    gStrWert1 := 'Nachfahren von';                 //005FEB63
    ucase(DataModule2.Table1Name.AsString, textPuffer);      //005FEB89
    gUntertitel := textPuffer + ' ' +
      DataModule2.Table1Vornamen.AsString + ', ' +
      DataModule2.Table1Beruf.AsString + '  ' +
      DataModule2.Table1Religion.AsString;            //005FEBF8
    //005FEBFD-005FED76: Datums-Kette - Geburt '* ' (55C, sonst
    //Taufe '~ ' mit 56C) via datumNormalisieren.
    datumKette := '';
    if DataModule2.Table1Gebjahr.AsString <> '' then
    begin
      datumNormalisieren(DataModule2.Table1Gebtag.AsString + '.' +
        DataModule2.Table1Gebmonat.AsString + '.' +
        DataModule2.Table1Gebjahr.AsString, datumText);    //005FEC7D
      datumKette := ' * ' + Trim(datumText);                    //005FECB2
    end
    else if DataModule2.Table1Taufjahr.AsString <> '' then
    begin
      datumNormalisieren(DataModule2.Table1Tauftag.AsString + '.' +
        DataModule2.Table1Taufmonat.AsString + '.' +
        DataModule2.Table1Taufjahr.AsString, datumText);   //005FED3C
      datumKette := ' ~ ' + Trim(datumText);                    //005FED71
    end;
    //005FED76-005FEE38: Sterbedatum ' + ' anhaengen (57C/580/584).
    if DataModule2.Table1Stjahr.AsString <> '' then
    begin
      datumNormalisieren(DataModule2.Table1Sttag.AsString + '.' +
        DataModule2.Table1Stmonat.AsString + '.' +
        DataModule2.Table1Stjahr.AsString, datumText);
      datumKette := datumKette + ' + ' + Trim(datumText);
    end;
    //005FEE38-005FEE77: die Startperson als erste Zeile in Table14.
    //@LStrCat3(edx=gUntertitel, ecx=datumKette) -> Kopf + Datums-Kette.
    DataModule2.Table14.Append;                         //005FEE40
    zeilenText := gUntertitel + datumKette;                      //005FEE54
    DataModule2.Table14Zeile.AsString := zeilenText;          //005FEE69
    DataModule2.Table14.Post;                           //005FEE79
    //005FEE7F-005FEEDF: Geburtsjahr in Klammern an den Kopf haengen.
    //Der Originalcode liest die Feldlaenge (+55C = Gebjahr); wenn ein
    //Jahr vorhanden ist, wird es zwischen ' (' und ' - ' eingefuegt.
    if DataModule2.Table1Gebjahr.AsString <> '' then
      gUntertitel := gUntertitel + ' (' +
        DataModule2.Table1Gebjahr.AsString + ' - '      //005FEEC4 (@LStrCatN 4)
    else
      gUntertitel := gUntertitel + ' ( - ';         //005FEEDF
    //005FEEE4-005FEF44: Sterbejahr vor die schliessende Klammer.
    //@LStrCatN(3) = Kopf + Stjahr + ')'; ohne Jahr nur ')'.
    if DataModule2.Table1Stjahr.AsString <> '' then
      gUntertitel := gUntertitel +
        DataModule2.Table1Stjahr.AsString + ')'         //005FEF2E
    else
      gUntertitel := gUntertitel + ')';             //005FEF3F
    //005FEF44-005FEF6F: Indizes zuruecksetzen.
    DataModule2.Table18.IndexName := 'num';             //005FEF51 ([ebx+140])
    DataModule2.Table17.IndexName := '';                //005FEF60 ([ebx+13C])
    DataModule2.Table9.IndexName := '';                 //005FEF6F ([ebx+9C])
    //005FEF74-005FF00D: Nummern-Listen und Einrueckvorlagen initialisieren.
    //[-30]..[-40] sind weitere (hier unbenutzte) Puffer des Originals.
    kinderKette := '';                                      //[ebp-34] Kinder-Nummern
    enkelKette := '';                                       //[ebp-38]
    urenkelKette := '';                                     //[ebp-3C]
    einrueckung1 := '- -     ';                             //[ebp-44] 600C20
    einrueckung2 := '- - -       ';                         //[ebp-48] 600C34
    einrueckung3 := '- - - -         ';                     //[ebp-4C] 600C4C
    abstand1 := '        ';                              //[ebp-54] 600C68
    abstand2 := '             ';                         //[ebp-58] 600C7C
    abstand3 := '                   ';                   //[ebp-5C] 600C94
    //005FF012-005FF095: das gemerkte Geschlecht (ShortString [-8A])
    //bestimmt Index und die beiden Feldnamen Vater/Mutter.
    feldVater := 'Vater';                              //[ebp-60]
    feldMutter := 'Mutter';                            //[ebp-64]
    if (Length(geschlecht) > 0) and (geschlecht[1] = 'M') then
    begin
      DataModule2.Table17.IndexName := 'vat';           //005FF036
      feldVater := 'Vater';
      feldMutter := 'Mutter';
    end
    else if (Length(geschlecht) > 0) and (geschlecht[1] = 'W') then
    begin
      DataModule2.Table17.IndexName := 'mut';           //005FF07B
      feldVater := 'Mutter';
      feldMutter := 'Vater';
    end;
    //005FF09A-005FF1F3: die Kinder der Startperson suchen. FindKey mit
    //dem 'vat'-/'mut'-Index springt zum ersten Satz; die Schleife
    //läuft, solange das Feld feldVater (Vater/Mutter) noch startNummer enthaelt.
    //Nur Saetze, bei denen das Gegen-Feld feldMutter = 0 ist, werden
    //in die 6-stellige Liste kinderKette (zahl6/005D3148) aufgenommen und
    //mit der ersten Einrueckung ausgegeben (005FF0E3 jne -> Next).
    if DataModule2.Table17.FindKey([startNummer]) then           //005FF0BA
    begin
      while DataModule2.Table17.FieldByName(feldVater).AsInteger = startNummer do
      begin
        if DataModule2.Table17.FieldByName(feldMutter).AsInteger = 0 then
        begin
          kinderKette := kinderKette + zahl6(DataModule2.Table17Nummer.AsInteger); //005FF10A
          DataModule2.Table14.Append;                   //005FF117
          ucase(DataModule2.Table17Name.AsString, textPuffer);//005FF140
          geb_sterb(datumText);                             //005FF176
          zeilenText := einrueckung1 + textPuffer + ' ' +
            DataModule2.Table17Vornamen.AsString + ' ' + datumText; //005FF18C (@LStrCatN 6)
          DataModule2.Table14Zeile.AsString := zeilenText;    //005FF1A1
          DataModule2.Table14.Post;                     //005FF1B1
        end;
        DataModule2.Table17.Next;                       //005FF1B9
        if DataModule2.Table17.Eof then
          Break;                                        //005FF1D3
      end;
    end;
    DataModule2.Table17.IndexName := '';                //005FF1FD
    ehtest(partnerKette, startNummer);                                   //005FF20A
    //005FF20F-005FF243: ehtest liefert 17-Zeichen-Bloecke
    //(6 Ziffern Partner + 10 Zeichen Datum + 1 Flag). Anzahl = Round.
    zaehler := Round(Length(partnerKette) / 17);                   //005FF236
    for i := 1 to zaehler do                               //[ebp-8]
    begin
      kinderKette := '';                                    //005FF243
      enkelKette := '';                                     //005FF24B
      urenkelKette := '';                                   //005FF253
      textPuffer := Copy(partnerKette, (i - 1) * 17 + 1, 6);          //005FF276
      partnerNummer := StrToInt(textPuffer);                      //005FF281 ([ebp-2C])
      //Das Flag an Position 17 entscheidet ueber 'oo' (Ehe) oder
      //'o-o' (andere Verbindung) als ShortString [ebp-8E].
      if Copy(partnerKette, (i - 1) * 17 + 17, 1) = 'E' then
        eheMarke := 'oo'                                   //005FF2C9 (600CF8)
      else
        eheMarke := 'o-o';                                 //005FF2CF (6F2D6F03)
      DataModule2.Table17.FindKey([partnerNummer]);         //005FF2F9
      //005FF306-005FF404: Zeile 'oo <Datum> : Name Vorname Daten'
      //(@LStrCatN mit 8 Operanden, ohne Einrueckung).
      DataModule2.Table14.Append;                       //005FF306
      ucase(DataModule2.Table17Name.AsString, textPuffer2);    //005FF393
      datumsteil := Copy(partnerKette, (i - 1) * 17 + 7, 10);     //005FF3C8
      geb_sterb(datumText2);                                 //005FF3C9
      zeilenText := eheMarke + datumsteil + ' : ' + textPuffer2 + ' ' +
        DataModule2.Table17Vornamen.AsString + ' ' + datumText2; //005FF3DF (@LStrCatN 8)
      DataModule2.Table14Zeile.AsString := zeilenText;         //005FF3F4
      DataModule2.Table14.Post;                          //005FF404
      //005FF40A-005FF4CE: das Geschlecht des Partners bestimmt den
      //Index von Table9 und die (vertauschten) Feldnamen.
      textPuffer := UpperCase(DataModule2.Table17Geschlecht.AsString); //005FF41A
      if textPuffer = 'M' then
      begin
        DataModule2.Table9.IndexName := 'mut';          //005FF44D
        feldVater := 'Mutter';
        feldMutter := 'Vater';
      end
      else if textPuffer = 'W' then
      begin
        DataModule2.Table9.IndexName := 'vat';          //005FF4AF
        feldVater := 'Vater';
        feldMutter := 'Mutter';
      end;
      //005FF4CE-005FF5AB: gemeinsame Kinder von startNummer und partnerNummer
      //in Table9 suchen und ihre Nummern an kinderKette haengen ([ebp-34]).
      if DataModule2.Table9.FindKey([startNummer]) then          //005FF4EE
      begin
        while DataModule2.Table9.FieldByName(feldVater).AsInteger = startNummer do
        begin
          if DataModule2.Table9.FieldByName(feldMutter).AsInteger = partnerNummer then
            kinderKette := kinderKette + zahl6(DataModule2.Table9Nummer.AsInteger); //005FF567
          DataModule2.Table9.Next;                       //005FF577
          if DataModule2.Table9.Eof then
            Break;                                      //005FF58B
        end;
      end;
      //005FF5AB-005FF5DA: sind gemeinsame Kinder vorhanden, wird
      //die Liste kinderKette in 6-Zeichen-Schritten durchlaufen.
      if kinderKette <> '' then
      begin
        zaehler2 := Length(kinderKette) div 6;                  //005FF5CD
        for j := 1 to zaehler2 do                           //[ebp-0C]
        begin
          aktuelleNummer := StrToInt(Copy(kinderKette, (j - 1) * 6 + 1, 6)); //005FF5F5
          DataModule2.Table17.FindKey([aktuelleNummer]);         //005FF622
          referenzNummer := DataModule2.Table17Nummer.AsInteger; //005FF634 ([ebp-24])
          //005FF637-005FF6D9: Zeile des Kindes mit Einrueckung 1.
          DataModule2.Table14.Append;                   //005FF63F
          ucase(DataModule2.Table17Name.AsString, textPuffer);//005FF668
          geb_sterb(datumText);                             //005FF69E
          zeilenText := einrueckung1 + textPuffer + ' ' +
            DataModule2.Table17Vornamen.AsString + ' ' + datumText; //005FF6B4 (@LStrCatN 6)
          DataModule2.Table14Zeile.AsString := zeilenText;    //005FF6C9
          DataModule2.Table14.Post;                     //005FF6D9
          //005FF6DF-005FF7A5: Geschlecht des Kindes -> Index und
          //Feldnamen fuer die Suche nach dessen Kindern.
          textPuffer := UpperCase(DataModule2.Table17Geschlecht.AsString); //005FF6EF
          if textPuffer = 'M' then
          begin
            DataModule2.Table17.IndexName := 'vat';     //005FF722
            feldVater := 'Vater';
            feldMutter := 'Mutter';
          end;
          if textPuffer = 'W' then
          begin
            DataModule2.Table17.IndexName := 'mut';     //005FF786
            feldVater := 'Mutter';
            feldMutter := 'Vater';
          end;
          //005FF7A5-005FF952: Kinder des Kindes (mit fehlendem
          //zweiten Elternteil) suchen, mit Einrueckung 2 ausgeben
          //und ihre Nummern an enkelKette [ebp-38] haengen.
          if DataModule2.Table17.FindKey([aktuelleNummer]) then //005FF7ED
          begin
            while DataModule2.Table17.FieldByName(feldVater).AsInteger = aktuelleNummer do
            begin
              if DataModule2.Table17.FieldByName(feldMutter).AsInteger = 0 then
              begin
                enkelKette := enkelKette + zahl6(DataModule2.Table17Nummer.AsInteger); //005FF83D
                DataModule2.Table14.Append;             //005FF84A
                ucase(DataModule2.Table17Name.AsString, textPuffer); //005FF873
                geb_sterb(datumText);                       //005FF8A9
                zeilenText := einrueckung2 + textPuffer + ' ' +
                  DataModule2.Table17Vornamen.AsString + ' ' + datumText; //005FF8BF (@LStrCatN 6)
                DataModule2.Table14Zeile.AsString := zeilenText; //005FF8D4
                DataModule2.Table14.Post;               //005FF8E4
              end;
              DataModule2.Table17.Next;                 //005FF8F2
              if DataModule2.Table17.Eof then
                Break;                                  //005FF906
            end;
          end;
          //005FF952-005FFA74: Index zuruecksetzen, Geschlecht des
          //letzten Satzes -> Index/Feldnamen von Table9, dann die
          //Partnerliste des Kindes (kinderKette, 6 Ziffern) erzeugen.
          DataModule2.Table17.IndexName := '';           //005FF95C
          textPuffer := UpperCase(DataModule2.Table17Geschlecht.AsString); //005FF9CF
          if textPuffer = 'M' then
          begin
            DataModule2.Table9.IndexName := 'mut';      //005FF9F3
            feldVater := 'Mutter';
            feldMutter := 'Vater';
          end;
          if textPuffer = 'W' then
          begin
            DataModule2.Table9.IndexName := 'vat';      //005FFA55
            feldVater := 'Vater';
            feldMutter := 'Mutter';
          end;
          partnerKetteKind := '';                                   //005FFA77
          ehtest(partnerKetteKind, StrToInt(Copy(kinderKette, (j - 1) * 6 + 1, 6))); //005FFAA4
          if partnerKetteKind <> '' then
          begin
            zaehler3 := Round(Length(partnerKetteKind) / 17);           //005FFACD
            for k := 1 to zaehler3 do                        //[ebp-10]
            begin
              enkelKette := '';                              //005FFADA
              urenkelKette := '';                            //005FFAE5
              partnerNummer := StrToInt(Copy(partnerKetteKind, (k - 1) * 17 + 1, 6)); //005FFB12
              DataModule2.Table17.FindKey([partnerNummer]);  //005FFB3A
              if Copy(partnerKetteKind, (k - 1) * 17 + 17, 1) = 'E' then
                eheMarke := 'oo'                            //005FFB77
              else
                eheMarke := 'o-o';                          //005FFB7E
              //005FFB88-005FFC45: Partnerzeile mit Leervorlage
              //abstand1 und @LStrCatN(10).
              DataModule2.Table14.Append;                //005FFB90
              ucase(DataModule2.Table17Name.AsString, textPuffer2); //005FFBF9
              datumsteil := Copy(partnerKetteKind, (k - 1) * 17 + 7, 10); //005FFBC8
              geb_sterb(datumText);                          //005FFC2F
              zeilenText := abstand1 + eheMarke + ' ' + datumsteil + ' : ' +
                textPuffer2 + ' ' + DataModule2.Table17Vornamen.AsString +
                ' ' + datumText;                             //005FFC45 (@LStrCatN 10)
              DataModule2.Table14Zeile.AsString := zeilenText; //005FFC5A
              DataModule2.Table14.Post;                  //005FFC6A
              //005FFC70-005FFD34: Geschlecht des Partners ->
              //Table9-Index und (vertauschte) Feldnamen.
              textPuffer := UpperCase(DataModule2.Table17Geschlecht.AsString); //005FFC8F
              if textPuffer = 'M' then
              begin
                DataModule2.Table9.IndexName := 'mut';   //005FFCB3
                feldVater := 'Mutter';
                feldMutter := 'Vater';
              end;
              if textPuffer = 'W' then
              begin
                DataModule2.Table9.IndexName := 'vat';   //005FFD15
                feldVater := 'Vater';
                feldMutter := 'Mutter';
              end;
              //005FFD34-005FFE11: gemeinsame Kinder von referenzNummer und
              //partnerNummer -> enkelKette [ebp-38] (von L4 durchlaufen).
              if DataModule2.Table9.FindKey([referenzNummer]) then //005FFD54
              begin
                while DataModule2.Table9.FieldByName(feldVater).AsInteger = referenzNummer do
                begin
                  if DataModule2.Table9.FieldByName(feldMutter).AsInteger = partnerNummer then
                    enkelKette := enkelKette + zahl6(DataModule2.Table9Nummer.AsInteger); //005FFDD0
                  DataModule2.Table9.Next;              //005FFDDD
                  if DataModule2.Table9.Eof then
                    Break;                              //005FFDF1
                end;
              end;
              //005FFE11-0060034F: enkelKette in 6-Zeichen-Schritten
              //durchlaufen; jede Nummer wird mit Einrueckung 2
              //ausgegeben, ihre Kinder mit Einrueckung 3.
              if enkelKette <> '' then
              begin
                zaehler4 := Length(enkelKette) div 6;             //005FFE33
                for m := 1 to zaehler4 do                     //[ebp-14]
                begin
                  aktuelleNummer := StrToInt(Copy(enkelKette, (m - 1) * 6 + 1, 6)); //005FFE66
                  DataModule2.Table17.FindKey([aktuelleNummer]);  //005FFE88
                  referenzNummer2 := DataModule2.Table17Nummer.AsInteger; //005FFE9A ([ebp-28])
                  DataModule2.Table14.Append;             //005FFEA5
                  ucase(DataModule2.Table17Name.AsString, textPuffer); //005FFECE
                  geb_sterb(datumText);                       //005FFF04
                  zeilenText := einrueckung2 + textPuffer + ' ' +
                    DataModule2.Table17Vornamen.AsString + ' ' + datumText; //005FFF1A (@LStrCatN 6)
                  DataModule2.Table14Zeile.AsString := zeilenText; //005FFF2F
                  DataModule2.Table14.Post;               //005FFF3F
                  //005FFF45-0060000B: Geschlecht -> Table17-Index
                  //und Feldnamen fuer die Kinder-Suche.
                  textPuffer := UpperCase(DataModule2.Table17Geschlecht.AsString); //005FFF64
                  if textPuffer = 'M' then
                  begin
                    DataModule2.Table17.IndexName := 'vat'; //005FFF83
                    feldVater := 'Vater';
                    feldMutter := 'Mutter';
                  end;
                  if textPuffer = 'W' then
                  begin
                    DataModule2.Table17.IndexName := 'mut'; //005FFFEC
                    feldVater := 'Mutter';
                    feldMutter := 'Vater';
                  end;
                  //0060000B-006001B8: Kinder mit fehlendem zweiten
                  //Elternteil suchen, mit Einrueckung 3 ausgeben und
                  //ihre Nummern an urenkelKette [ebp-3C] haengen.
                  if DataModule2.Table17.FindKey([aktuelleNummer]) then //00600053
                  begin
                    while DataModule2.Table17.FieldByName(feldMutter).AsInteger = 0 do
                    begin
                      urenkelKette := urenkelKette + zahl6(DataModule2.Table17Nummer.AsInteger); //006000A3
                      DataModule2.Table14.Append;         //006000B0
                      ucase(DataModule2.Table17Name.AsString, textPuffer); //006000D9
                      geb_sterb(datumText);                   //0060010F
                      zeilenText := einrueckung3 + textPuffer + ' ' +
                        DataModule2.Table17Vornamen.AsString + ' ' + datumText; //00600125 (@LStrCatN 6)
                      DataModule2.Table14Zeile.AsString := zeilenText; //0060013A
                      DataModule2.Table14.Post;           //0060014A
                      DataModule2.Table17.Next;           //00600158
                      if DataModule2.Table17.Eof then
                        Break;                            //0060016C
                      if DataModule2.Table17.FieldByName(feldVater).AsInteger <> aktuelleNummer then
                        Break;                            //006001B2
                    end;
                  end;
                  //006001B8-0060034F: Index zuruecksetzen, Geschlecht
                  //-> Table9, Partnerliste von enkelKette erzeugen.
                  DataModule2.Table17.IndexName := '';     //006001C2
                  textPuffer := UpperCase(DataModule2.Table17Geschlecht.AsString); //00600235
                  if textPuffer = 'M' then
                  begin
                    DataModule2.Table9.IndexName := 'mut'; //00600259
                    feldVater := 'Mutter';
                    feldMutter := 'Vater';
                  end;
                  if textPuffer = 'W' then
                  begin
                    DataModule2.Table9.IndexName := 'vat'; //006002BB
                    feldVater := 'Vater';
                    feldMutter := 'Mutter';
                  end;
                  partnerKetteEnkel := '';                             //006002DD
                  ehtest(partnerKetteEnkel, StrToInt(Copy(enkelKette, (m - 1) * 6 + 1, 6))); //0060030A
                  if Trim(partnerKetteEnkel) <> '' then
                  begin
                    zaehler5 := Length(partnerKetteEnkel) div 17;          //00600338
                    for n := 1 to zaehler5 do                  //[ebp-18]
                    begin
                      urenkelKette := '';                       //0060034F
                      partnerNummer := StrToInt(Copy(partnerKetteEnkel, (n - 1) * 17 + 1, 6)); //00600374
                      DataModule2.Table17.FindKey([partnerNummer]); //006003A7
                      if Copy(partnerKetteEnkel, (n - 1) * 17 + 17, 1) = 'E' then
                        eheMarke := 'oo'                       //006003E4
                      else
                        eheMarke := 'o-o';                     //006003EB
                      //006003FD-006004D7: Partnerzeile mit abstand2
                      //und @LStrCatN(10).
                      DataModule2.Table14.Append;           //006003FD
                      ucase(DataModule2.Table17Name.AsString, textPuffer2); //00600466
                      datumsteil := Copy(partnerKetteEnkel, (n - 1) * 17 + 7, 10); //00600435
                      geb_sterb(datumText);                     //0060049C
                      zeilenText := abstand2 + eheMarke + ' ' + datumsteil + ' : ' +
                        textPuffer2 + ' ' + DataModule2.Table17Vornamen.AsString +
                        ' ' + datumText;                         //006004B2 (@LStrCatN 10)
                      DataModule2.Table14Zeile.AsString := zeilenText; //006004C7
                      DataModule2.Table14.Post;              //006004D7
                      //006004DD-006005A1: Geschlecht -> Table9-Index
                      //und vertauschte Feldnamen.
                      textPuffer := UpperCase(DataModule2.Table17Geschlecht.AsString); //006004FC
                      if textPuffer = 'M' then
                      begin
                        DataModule2.Table9.IndexName := 'mut'; //00600520
                        feldVater := 'Mutter';
                        feldMutter := 'Vater';
                      end;
                      if textPuffer = 'W' then
                      begin
                        DataModule2.Table9.IndexName := 'vat'; //00600582
                        feldVater := 'Vater';
                        feldMutter := 'Mutter';
                      end;
                      //006005A1-00600682: gemeinsame Kinder von
                      //referenzNummer2 und partnerNummer; die gefundenen Nummern
                      //werden in Table17 nachgeschlagen und an
                      //urenkelKette [ebp-3C] gehaengt.
                      if DataModule2.Table9.FindKey([referenzNummer2]) then //006005C1
                      begin
                        while DataModule2.Table9.FieldByName(feldVater).AsInteger = referenzNummer2 do
                        begin
                          if DataModule2.Table9.FieldByName(feldMutter).AsInteger = partnerNummer then
                          begin
                            if DataModule2.Table17.FindKey([DataModule2.Table9Nummer.AsInteger]) then
                              urenkelKette := urenkelKette + zahl6(DataModule2.Table17Nummer.AsInteger); //00600641
                          end;
                          DataModule2.Table9.Next;            //0060064E
                          if DataModule2.Table9.Eof then
                            Break;                            //00600662
                        end;
                      end;
                      //00600682-006007AF: die tiefste Ebene mit
                      //Einrueckung 3 ausgeben.
                      if urenkelKette <> '' then
                      begin
                        zaehler6 := Length(urenkelKette) div 6;        //0060069A
                        for p := 1 to zaehler6 do                  //[ebp-1C]
                        begin
                          DataModule2.Table17.FindKey([StrToInt(Copy(urenkelKette, (p - 1) * 6 + 1, 6))]); //006006F9
                          DataModule2.Table14.Append;          //00600706
                          ucase(DataModule2.Table17Name.AsString, textPuffer); //0060072F
                          geb_sterb(datumText);                    //00600765
                          zeilenText := einrueckung3 + textPuffer + ' ' +
                            DataModule2.Table17Vornamen.AsString + ' ' + datumText; //0060077B (@LStrCatN 6)
                          DataModule2.Table14Zeile.AsString := zeilenText; //00600790
                          DataModule2.Table14.Post;            //006007A0
                        end;
                      end;
                    end;
                  end;
                end;
              end;
            end;
          end;
        end;
        //006007F1: naechster Ehe-Satz; bei EOF wird die Schleife
        //verlassen und die Vorschau vorbereitet.
        DataModule2.Table18.Next;                           //006007F7
        if DataModule2.Table18.Eof then
          Break;                                            //0060080D
      end;
    end;
  //0060081E-00600A3C: QuickReport-Vorschau vorbereiten.
  Form16.SpeedButton3.Visible := True;                      //0060082D (+34C, dl=1)
  Form16.SpeedButton6.Visible := False;                     //00600841 (+350, xor edx)
  QRDefault;                                                //00600848
  Form15.QRMemo1.Lines.Clear;                               //00600862 ([310]+258, vtbl+44)
  Form15.QRDBText2.DataField := '';                          //00600874 (+354)
  Form15.QuickRep1.DataSet := DataModule2.Table14;           //00600895 (+2F0)
  Form15.QRDBText1.DataSet := DataModule2.Table14;           //006008BC (+350)
  Form15.QRDBText1.DataField := 'zeile';                     //006008D3 (600D2C)
  Form15.QRDBText1.Enabled := True;                          //006008E7 (vtbl+64, dl=1)
  Form15.QRDBText2.Enabled := False;                         //006008FD (vtbl+64, xor edx)
  Form15.QRDBText1.Font.Name := 'Arial';                     //00600915
  Form15.QRDBText2.Font.Name := 'Arial';                     //0060092F
  Form15.QRDBText1.Font.Size := 10;                          //00600949
  PByte(Integer(Form15.QRDBText1) + $0E0)^ := 0;             //0060095F (vtbl+0E0, edx=0)
  Form15.QRDBText1.Left := 10;                               //00600977
  Form15.QRDBText1.Width := 600;                             //0060098E (mov edx,258 = $258)
  Form15.QRLabel1.Caption := gStrWert1;                  //006009A6 (+2F8)
  Form15.QRLabel3.Caption := 'Nachfahren';                   //006009BD (600D4C)
  DataModule2.Table14.Open;                                  //006009C9
  Form15.QuickRep1.Page.Columns := 1;                        //006009E7
  if gUntertitel <> '' then                                //006009F3
    Form15.QRLabel2.Caption := gUntertitel;                //00600A08 (+2FC)
  { Form15.QuickRep1.OnPreview := showpreview }              //00600A20 (2AC/2A8)
  { Form15.QuickRep1.Preview; - in der Kompatibilitaetsschicht nicht implementiert } //00600A37
  finally
    //00600A3C-00600AD6: aeusserer Frame-Abbau; der Finally-Koerper
    //raeumt nur verwaltete Slots - wird im letzten Teil dokumentiert
    //(KONVENTION: leerer finally).
  end;
end;

procedure TForm1.geb_sterb(var ergebnis: string);
var
  s, datum: string;
begin
  { The text with the dates of the person is built: the birth (or the
    baptism) and the death (or the burial).  The places are only added
    when the list is made for a single person or for the duplicates. }
  DataModule2.Table38.Open;
  DataModule2.Table38.IndexName := 'tit';
  DataModule2.Table38.First;
  s := '';

  if (DataModule2.Table17Gebjahr.AsString <> '') or
     (DataModule2.Table17Gebort.AsString <> '') then
  begin
    datumNormalisieren(DataModule2.Table17Gebtag.AsString + '.' +
      DataModule2.Table17Gebmonat.AsString + '.' +
      DataModule2.Table17Gebjahr.AsString, datum);
    s := s + ' * ' + datum;
    if (gModus = 'Einz') or (gModus = 'Dopp') then
      s := s + ' ' + DataModule2.Table17Gebort.AsString;
  end
  else if (DataModule2.Table17Taufjahr.AsString <> '') or
          (DataModule2.Table17Taufort.AsString <> '') then
  begin
    datumNormalisieren(DataModule2.Table17Tauftag.AsString + '.' +
      DataModule2.Table17Taufmonat.AsString + '.' +
      DataModule2.Table17Taufjahr.AsString, datum);
    s := s + ' ~ ' + datum;
    if (gModus = 'Einz') or (gModus = 'Dopp') then
      s := s + ' ' + DataModule2.Table17Taufort.AsString;
  end;

  if (DataModule2.Table17Stjahr.AsString <> '') or
     (DataModule2.Table17Stort.AsString <> '') then
  begin
    datumNormalisieren(DataModule2.Table17Sttag.AsString + '.' +
      DataModule2.Table17Stmonat.AsString + '.' +
      DataModule2.Table17Stjahr.AsString, datum);
    s := s + datum;
    if (gModus = 'Einz') or (gModus = 'Dopp') then
      s := s + ' ' + DataModule2.Table17Stort.AsString;
  end
  else if (DataModule2.Table17Begjahr.AsString <> '') or
          (DataModule2.Table17Begort.AsString <> '') then
  begin
    datumNormalisieren(DataModule2.Table17Begtag.AsString + '.' +
      DataModule2.Table17Begmonat.AsString + '.' +
      DataModule2.Table17Begjahr.AsString, datum);
    s := s + datum;
    if (gModus = 'Einz') or (gModus = 'Dopp') then
      s := s + ' ' + DataModule2.Table17Begort.AsString;
  end;

  ergebnis := s;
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
  OpenDialog1.FileName := '';
  OpenDialog1.FilterIndex := 1;
  if not OpenDialog1.Execute then
    Exit;
  fname := OpenDialog1.FileName;
  fn := OpenDialog1.FileName;
  if (fname = '') or (fn = '') then
    Exit;
  Screen.Cursor := crHourGlass;
  try
    gIntWert119 := 0;
    if DataModule2.Table1Nummer.AsInteger > 0 then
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
  Label10.Visible := True;
  Label11.Visible := True;
  DataModule2.Table1.Open;
  DataModule2.Table1.IndexName := '';
  DataModule2.Table1.Last;
  gIntWert120 := DataModule2.Table1Nummer.AsInteger;
  DataModule2.Table1.First;
  DataModule2.Table4.Open;
  DataModule2.Table5.Open;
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
  OpenDialog1.FileName := '';
  OpenDialog1.FilterIndex := 2;
  if not OpenDialog1.Execute then
    Exit;
  fname := OpenDialog1.FileName;
  fn := OpenDialog1.FileName;
  if (fname = '') or (fn = '') then
    Exit;
  Screen.Cursor := crHourGlass;
  try
    gIntWert119 := 0;
    if DataModule2.Table1Nummer.AsInteger > 0 then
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
  DataModule2.Table1.Open;
  DataModule2.Table1.IndexName := '';
  DataModule2.Table1.Last;
  gIntWert120 := DataModule2.Table1Nummer.AsInteger;
  DataModule2.Table1.First;
  Label10.Visible := True;
  Label11.Visible := True;
  DataModule2.Table5.Close;
  DataModule2.Table5.Open;
  anzeigen;
end;

procedure TForm1.Edit13Exit(Sender: TObject);
begin
  { The date of the separation was left: the weekday is shown again and the date is checked. }
  wt39;
  datcheck(Edit15.Text, Edit14.Text, Edit13.Text);
end;


procedure TForm1.PageControl1Exit(Sender: TObject);
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.Edit6Exit(Sender: TObject);
begin
  { The date of the marriage was left: the weekday is shown again and the date is checked. }
  wt37;
  datcheck(Edit4.Text, Edit5.Text, Edit6.Text);
end;


procedure TForm1.Edit10Exit(Sender: TObject);
begin
  { The date of the marriage at the registry office was left: the weekday is shown again and the date is checked. }
  wt38;
  datcheck(Edit8.Text, Edit9.Text, Edit10.Text);
end;


procedure TForm1.FormActivate(Sender: TObject);
begin
  { The field for the name of the father gets the input. }
  DBEdit2.SetFocus;
end;

procedure TForm1.DBCheckBox1Exit(Sender: TObject);
begin
  DataModule2.Table1.Refresh;

end;

procedure TForm1.ComboBox5Change(Sender: TObject);
begin
  { The field for the name gets the input. }

  Edit4.SetFocus;

end;

procedure TForm1.DBEdit47Exit(Sender: TObject);
begin
  { The year of the baptism was left: the weekday is shown again and the date is checked. }
  wt34;
  datcheck(DBEdit49.Text, DBEdit48.Text, DBEdit47.Text);
end;


procedure TForm1.DBEdit55Exit(Sender: TObject);
begin
  { The year of the burial was left: the weekday is shown again and the date is checked. }
  wt36;
  datcheck(DBEdit57.Text, DBEdit56.Text, DBEdit55.Text);
end;


procedure TForm1.aspitz(ASender: TObject);
begin
  { The ancestors without parents are searched. }
  speich1;
  if DataModule2.Table1.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + 'fc' + 'gbar.');
    Exit;
  end;
  if PageControl1.PageCount <> 2 then
    PageControl1.ActivePage := TabSheet2;
  gIntWert130 := 1;
  gStrWert1 := 'Spitzen-Ahnen (d.h.keine Eltern gefunden)';
  gUntertitel := '';
  Label19.Caption := 'Spitzenahnen erm.';
  lab18ein;
  Label18.Caption := '0 %';
  Label18.Refresh;
  gModus := 'basa';
  spitzbas;
end;

procedure TForm1.pspitz(ASender: TObject);
var
  s: string;
begin
  { The ancestors without parents are searched. }
  DataModule2.Table12.Open;
  if DataModule2.Table1Vater.AsInteger = 0 then
    if DataModule2.Table1Mutter.AsInteger = 0 then
    begin
      ShowMessage('Keine Vorfahren gefunden.');
      Exit;
    end;
  gModus := 'Sppr';
  vorf_erm2(StrToInt(DBText1.Field.AsString), DBText1.Field.AsString, gIntWert121);
  if gIntWert121 = 1 then
  begin
    gIntWert121 := 0;
    Exit;
  end;
  if DataModule2.Table1.RecordCount < 2 then
    Exit;
  speich1;
  if PageControl1.PageCount <> 2 then
    PageControl1.ActivePage := TabSheet2;
  gIntWert130 := 1;
  ucase(DataModule2.Table1Name.AsString, s);
  gStrWert1 := 'Spitzen-Ahnen von ' + s + ' ' +
                  DataModule2.Table1Vornamen.AsString;
  Label19.Caption := 'Spitzenahnen erm.';
  lab18ein;
  Label18.Caption := '0 %';
  Label18.Refresh;
  spitzbas;
end;

procedure TForm1.spitzbas;
var
  jahr, monat, tag: Word;
  ds: TDataSet;
  total, counter: Integer;
  trenner, datum: string;
begin
  //005E3454: die Spitzen- bzw. Basis-Ahnen ermitteln: die Personen aus
  //Table24 (Sppr) bzw. Table9 werden geprueft, in Table27 gesammelt
  //und danach ueber Form15 in der Vorschau gezeigt.
  DecodeDate(Date, jahr, monat, tag);
  if (gModus <> 'Sppr') and (gModus <> 'basa') then
    gModus := 'Sppo';
  DataModule2.Table27.Close;
  DataModule2.Table27.EmptyTable;
  DataModule2.Table27.Open;

  if gModus = 'Sppr' then
  begin
    ds := DataModule2.Table24;
    DataModule2.Table9.Open;
    DataModule2.Table9.IndexName := '';
    ds.Open;
  end
  else
  begin
    ds := DataModule2.Table9;
    ds.Open;
    DataModule2.Table9.Open;
    DataModule2.Table9.IndexName := '';
    DataModule2.Table9.First;
  end;
  ds.First;
  total := ds.RecordCount;
  ds.First;
  DataModule2.Table18.Open;
  DataModule2.Table8.Open;
  DataModule2.Table8.IndexName := '';
  counter := 0;
  if gJahresFilter > 1 then
  begin
    DataModule2.Table8.Filter := jahrFilterText(gJahresFilter);
    DataModule2.Table8.Filtered := True;
    DataModule2.Table9.Filter := jahrFilterText(gJahresFilter);
    DataModule2.Table9.Filtered := True;
    DBText1.Color := $00FFFF;
  end;

  // Schleife ueber alle Datensaetze
  while not ds.Eof do
  begin
    Label18.Caption := IntToStr(Round(counter / total * 100)) + ' %';
    Label18.Refresh;

    // Spitz-Ahnen: keine Eltern gefunden
    if Pos('Spitz', gStrWert1) > 0 then
    begin
      if gModus = 'Sppr' then
        DataModule2.Table9.FindKey([ds.FieldByName('nummer').AsInteger]);
      if (DataModule2.Table9Vater.AsInteger = 0) and
         (DataModule2.Table9Mutter.AsInteger = 0) and
         (Trim(DataModule2.Table9Name.AsString) <> '') and
         (DataModule2.Table9Name.AsString <> 'NN') then
      begin
        trenner := '';
        DataModule2.Table27.Append;
        DataModule2.Table27Kn.AsString :=
          Format('%6s', [IntToStr(DataModule2.Table9Nummer.AsInteger)]);
        if DataModule2.Table18.FindKey([DataModule2.Table9Nummer.AsInteger]) then
          if Pos('Ehes', DataModule2.Table18Verbind.AsString) > 0 then
            trenner := ', oo'
          else
            trenner := ', o-o';
        if gModus = 'Sppr' then
          DataModule2.Table27Namvorn.AsString := '[' +
            FloatToStr(ds.FieldByName('kek').AsFloat) + '] ' +
            DataModule2.Table9Name.AsString + ' ' +
            DataModule2.Table9Vornamen.AsString + ' ' + trenner
        else
          DataModule2.Table27Namvorn.AsString := DataModule2.Table9Name.AsString +
            ' ' + DataModule2.Table9Vornamen.AsString + ' ' + trenner;
        DataModule2.Table27Kmt.AsString := DataModule2.Table9Lebensort.AsString;

        if (DataModule2.Table9Gebjahr.AsString <> '') or
           (DataModule2.Table9Gebort.AsString <> '') then
        begin
          datumNormalisieren(DataModule2.Table9Gebtag.AsString + '.' +
            DataModule2.Table9Gebmonat.AsString + '.' +
            DataModule2.Table9Gebjahr.AsString, datum);
          DataModule2.Table27Namvorn.AsString := DataModule2.Table27Namvorn.AsString +
            ' * ' + datum + ' ' + DataModule2.Table9Gebort.AsString;
        end
        else if (DataModule2.Table9Taufjahr.AsString <> '') or
                (DataModule2.Table9Taufort.AsString <> '') then
        begin
          datumNormalisieren(DataModule2.Table9Tauftag.AsString + '.' +
            DataModule2.Table9Taufmonat.AsString + '.' +
            DataModule2.Table9Taufjahr.AsString, datum);
          DataModule2.Table27Namvorn.AsString := DataModule2.Table27Namvorn.AsString +
            ' ~ ' + datum + ' ' + DataModule2.Table9Taufort.AsString;
        end;

        if (DataModule2.Table9Stjahr.AsString <> '') or
           (DataModule2.Table9Stort.AsString <> '') then
        begin
          datumNormalisieren(DataModule2.Table9Sttag.AsString + '.' +
            DataModule2.Table9Stmonat.AsString + '.' +
            DataModule2.Table9Stjahr.AsString, datum);
          DataModule2.Table27Namvorn.AsString := DataModule2.Table27Namvorn.AsString +
            ' + ' + datum + ' ' + DataModule2.Table9Stort.AsString;
        end
        else if (DataModule2.Table9Begjahr.AsString <> '') or
                (DataModule2.Table9Begort.AsString <> '') then
        begin
          datumNormalisieren(DataModule2.Table9Begtag.AsString + '.' +
            DataModule2.Table9Begmonat.AsString + '.' +
            DataModule2.Table9Begjahr.AsString, datum);
          DataModule2.Table27Namvorn.AsString := DataModule2.Table27Namvorn.AsString +
            ' # ' + datum + ' ' + DataModule2.Table9Begort.AsString;
        end;
        DataModule2.Table27.Post;
      end;
    end;

    // Basis-Ahnen: keine Verbindung, mindestens 50 Jahre alt
    DataModule2.Table18.IndexName := 'num';
    if (Pos('Basis', gStrWert1) > 0) and
       (DataModule2.Table9Gebjahr.AsString <> '') and
       (DataModule2.Table9Stjahr.AsString <> '') and
       (StrToInt(DataModule2.Table9Stjahr.AsString) -
        StrToInt(DataModule2.Table9Gebjahr.AsString) >= 50) and
       (DataModule2.Table9Name.AsString <> '') and
       (not DataModule2.Table18.FindKey([DataModule2.Table9Nummer.AsInteger])) then
    begin
      trenner := '';
      if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'M' then
        DataModule2.Table8.IndexName := 'vat';
      if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'W' then
        DataModule2.Table8.IndexName := 'mut';
      if DataModule2.Table8.FindKey([DataModule2.Table9Nummer.AsInteger]) then
        trenner := '(Nachfahren)';
      DataModule2.Table27.Append;
      DataModule2.Table27Kn.AsString :=
        Format('%6s', [IntToStr(DataModule2.Table9Nummer.AsInteger)]);
      DataModule2.Table27Namvorn.AsString := DataModule2.Table9Name.AsString + ' ' +
        DataModule2.Table9Vornamen.AsString + ' ' + trenner;
      DataModule2.Table27Kmt.AsString := DataModule2.Table9Lebensort.AsString;

      if (DataModule2.Table9Gebjahr.AsString <> '') or
         (DataModule2.Table9Gebort.AsString <> '') then
      begin
        datumNormalisieren(DataModule2.Table9Gebtag.AsString + '.' +
          DataModule2.Table9Gebmonat.AsString + '.' +
          DataModule2.Table9Gebjahr.AsString, datum);
        DataModule2.Table27Namvorn.AsString := DataModule2.Table27Namvorn.AsString +
          ' * ' + datum + ' ' + DataModule2.Table9Gebort.AsString;
      end
      else if (DataModule2.Table9Taufjahr.AsString <> '') or
              (DataModule2.Table9Taufort.AsString <> '') then
      begin
        datumNormalisieren(DataModule2.Table9Tauftag.AsString + '.' +
          DataModule2.Table9Taufmonat.AsString + '.' +
          DataModule2.Table9Taufjahr.AsString, datum);
        DataModule2.Table27Namvorn.AsString := DataModule2.Table27Namvorn.AsString +
          ' ~ ' + datum + ' ' + DataModule2.Table9Taufort.AsString;
      end;

      if (DataModule2.Table9Stjahr.AsString <> '') or
         (DataModule2.Table9Stort.AsString <> '') then
      begin
        datumNormalisieren(DataModule2.Table9Sttag.AsString + '.' +
          DataModule2.Table9Stmonat.AsString + '.' +
          DataModule2.Table9Stjahr.AsString, datum);
        DataModule2.Table27Namvorn.AsString := DataModule2.Table27Namvorn.AsString +
          ' + ' + datum + ' ' + DataModule2.Table9Stort.AsString;
      end
      else if (DataModule2.Table9Begjahr.AsString <> '') or
              (DataModule2.Table9Begort.AsString <> '') then
      begin
        datumNormalisieren(DataModule2.Table9Begtag.AsString + '.' +
          DataModule2.Table9Begmonat.AsString + '.' +
          DataModule2.Table9Begjahr.AsString, datum);
        DataModule2.Table27Namvorn.AsString := DataModule2.Table27Namvorn.AsString +
          ' # ' + datum + ' ' + DataModule2.Table9Begort.AsString;
      end;
      DataModule2.Table27.Post;
    end;
    Inc(counter);
    ds.Next;
  end;

  // Druck vorbereiten
  DataModule2.Table9.IndexName := '';
  DataModule2.Table8.IndexName := '';
  Label18.Visible := False;
  Label19.Visible := False;
  DataModule2.Table27.Close;
  gIntWert130 := 0;
  Form16.SpeedButton3.Visible := True;
  Form16.SpeedButton6.Visible := False;
  Form15.QRMemo1.Lines.Clear;
  Form15.QRDBText1.Alignment := taLeftJustify;
  Form15.QRDBText2.Alignment := taRightJustify;
  Form15.QuickRep1.DataSet := DataModule2.Table27;
  Form15.QRDBText1.DataSet := DataModule2.Table27;
  Form15.QRDBText2.DataSet := DataModule2.Table27;
  Form15.QRDBText1.DataField := 'namvorn';
  Form15.QRDBText2.DataField := 'kn';
  Form15.QRDBText1.AutoSize := True;
  Form15.QRDBText1.Font.Size := 8;
  Form15.QRDBText2.Font.Size := 8;
  Form15.QRDBText1.Left := 55;
  Form15.QRDBText1.Width := 700;
  Form15.QRDBText2.Left := 10;
  Form15.QRDBText2.Width := 40;
  Form15.QRLabel1.Caption := gStrWert1;
  Form15.QRBand1.Height := 32;
  Form15.QRLabel3.Caption := 'Basis-Ahnen';
  if Pos('Spitz', gStrWert1) > 0 then
    Form15.QRLabel3.Caption := 'Spitzen-Ahnen';
  if gUntertitel <> '' then
    Form15.QRLabel2.Caption := gUntertitel;
  DataModule2.Table27.Open;
  DataModule2.Table27.IndexName := 'ds';
  if gModus <> 'Sppr' then
    DataModule2.Table27.IndexName := 'Namvg';
  Form15.QuickRep1.Page.Columns := 1;
  { Form15.QuickRep1.OnPreview := showpreview } // 2AC/2A8
  Form15.QRDBText1.Font.Size := 10;
  Form15.QRDBText2.Font.Size := 10;
  gIntWert130 := 0;
  { Form15.QuickRep1.Preview; - die Vorschau ist im
    Kompatibilitaetsschicht nicht implementiert. }
end;

procedure TForm1.basahnen(ASender: TObject);
begin
  { The ancestors without a (marital) connection that are at least 50
    years old are searched. }
  speich1;
  if DataModule2.Table1.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + 'fc' + 'gbar.');
    Exit;
  end;
  if PageControl1.PageCount <> 2 then
    PageControl1.ActivePage := TabSheet2;
  gIntWert130 := 1;
  gStrWert1 := 'Basis-Ahnen (d.h. keine (eheliche) Verbindung gefunden und mindestens 50 Jahre alt)';
  gUntertitel := '';
  Label19.Caption := 'Basis-Ahnen erm.';
  lab18ein;
  Label18.Caption := '0 %';
  Label18.Refresh;
  gModus := 'basa';
  spitzbas;
end;

procedure TForm1.DBEdit44Exit(Sender: TObject);
begin
  { The year of the birth was left: the weekday is shown again and the date is checked. }
  wt33;
  datcheck(DBEdit42.Text, DBEdit43.Text, DBEdit44.Text);
end;


procedure TForm1.DBEdit52Exit(Sender: TObject);
begin
  { The year of the death was left: the weekday is shown again and the date is checked. }
  wt35;
  datcheck(DBEdit50.Text, DBEdit51.Text, DBEdit52.Text);
end;


procedure TForm1.DBEdit40Exit(Sender: TObject);
begin
  { The gender of the person must be given. }
  if DBEdit40.Text = '' then
  begin
    if DataModule2.Table1Nummer.AsInteger > 0 then
      ShowMessage('Bitte Geschlecht eingeben.');
  end
  else if Pos('mMwWxX', DBEdit40.Text) = 0 then
    ShowMessage('Geschlecht: ' + DBEdit40.Text + '  Okay ?');
end;


procedure TForm1.DBEdit7Exit(Sender: TObject);
begin
  { The gender of the person must be given. }
  if DBEdit7.Text = '' then
  begin
    if DataModule2.Table1Nummer.AsInteger > 0 then
      ShowMessage('Bitte Geschlecht eingeben.');
  end
  else if Pos('mMwWxX', DBEdit7.Text) = 0 then
    ShowMessage('Geschlecht: ' + DBEdit7.Text + '  Okay ?');
end;


procedure TForm1.Quellenliste1Click(Sender: TObject);
begin
  { The list of the sources is written into the table of the report and
    printed. }
  gModus := 'QL';
  gStrWert1 := 'Quellenliste';
  gUntertitel := '';
  Screen.Cursor := crHourGlass;
  DataModule2.Table38.Open;
  DataModule2.Table38.IndexName := 'tit';
  DataModule2.Table38.First;
  if DataModule2.Table38.RecordCount = 0 then
  begin
    ShowMessage('Keine Quellenangaben verf' + #252 + 'gbar.');
    Exit;
  end;

  { The table of the report is filled with the titles of the sources. }
  DataModule2.Table14.Open;
  DataModule2.Table14.Close;
  DataModule2.Table14.EmptyTable;
  DataModule2.Table14.Open;
  DataModule2.Table14.Append;
  DataModule2.Table14Zeile.AsString := ' ';
  DataModule2.Table14.Post;
  repeat
    DataModule2.Table14.Append;
    DataModule2.Table14Zeile.AsString := DataModule2.Table38Titel.AsString;
    DataModule2.Table14.Post;
    DataModule2.Table38.Next;
  until DataModule2.Table38.Eof;

  { The report is printed. }
  Form15.QuickRep1.Page.Columns := 1;
  druck(gStrWert1, gUntertitel);
  DataModule2.Table14.Open;
  Screen.Cursor := crDefault;
  { The original shows the preview of the report; the compatibility layer
    of QuickReport has no preview. }
end;

procedure TForm1.TabSheet1Show(Sender: TObject);
begin
  { Bewusste Abweichung vom Original (2026-12-13): der modale Dialog Form3
    entfaellt im Tab-Pfad. Die BDE-Vorbereitung bleibt an der Originalstelle;
    Felder leeren, Fokus und Grid-Refresh laufen direkt im Auswahl-Frame. }
  if gJahresFilter > 1 then
  begin
    DataModule2.Table9.Filter := jahrFilterText(gJahresFilter);
    DataModule2.Table9.Filtered := True;
    DBText1.Color := $00FFFF;
  end;
  DataModule2.Table9.IndexName := AUSWAHL_INDEX_NAME;
  DataModule2.Table1.Refresh;
  DataModule2.Table3.Refresh;
  DataModule2.Table9.Refresh;
  DataModule2.Table8.Refresh;
  DataModule2.Table17.Open;
  DataModule2.Table17.Refresh;
  AuswahlFrame.AuswahlAktivieren;
end;

procedure TForm1.VerdrahteAuswahlFrame;
begin
  { Adresskompatibler Alias: das Grid gehoert jetzt dem Frame, der Host
    behaelt den Namen DBGrid1 (//424). Die DataSource-Injektion bleibt wie
    beim Text-Frame ausdruecklich beim Host. }
  DBGrid1 := AuswahlFrame.DBGrid1;
  AuswahlFrame.SetzeAuswahlAktionen(Self);
  AuswahlFrame.BindeDaten(DataModule2.Table9);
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
    DataModule2.Table9.IndexName := '';
    DataModule2.Table9.FindKey([AAuftrag.Nummer]);
  end
  else if AAuftrag.Art = asaName then
  begin
    DataModule2.Table9.IndexName := AUSWAHL_INDEX_NAME;
    DataModule2.Table9.FindNearest([AAuftrag.Name, AAuftrag.Vorname]);
  end;
end;

procedure TForm1.PersonOeffnen(ANummer: Integer);
begin
  AuswahlPersonOeffnen(Self, ANummer);
end;

procedure TForm1.AuswahlPersonOeffnen(Sender: TObject; ANummer: Integer);
begin
  { Original DBGrid1DblClick / Enter-Zweig von DBGrid1KeyDown. }
  if DataModule2.Table1Nummer.AsInteger > 0 then
  begin
    DataModule2.Table1.IndexName := '';
    DataModule2.Table1.FindKey([ANummer]);
    PageControl1.ActivePage := TabSheet2;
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
    DataModule2.Table9.FindNearest([Chr(AKey)]);
end;

procedure TForm1.Schliessen;
begin
  AuswahlZurueck(Self);
end;

procedure TForm1.AuswahlZurueck(Sender: TObject);
begin
  PageControl1.ActivePage := TabSheet2;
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
  DataModule2.Table37.Open;

  DataModule2.Table37.First;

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
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  //0060EF7C-0060EFA9: Nummern der Startperson und ihrer beiden
  //Eltern aus Table1 (534/538/53C) merken.
  startNummer := DataModule2.Table1Nummer.AsInteger;       //[ebp-8]
  vaterNummer := DataModule2.Table1Vater.AsInteger;   //[ebp-14]
  mutterNummer := DataModule2.Table1Mutter.AsInteger; //[ebp-1C]
  vaterKette := '';                                  //0060EFAF
  mutterKette := '';                                  //0060EFB7
  textPuffer := '';                                     //0060EFBF
  //0060EFC4-0060F040: alle vorhandenen Zeilen und die ersten
  //fuenf Spalten von StringGrid5 leeren.
  for zeile := 0 to StringGrid5.RowCount - 1 do
  begin
    StringGrid5.Cells[0, zeile] := '';              //0060EFE7
    StringGrid5.Cells[1, zeile] := '';              //0060EFFB
    StringGrid5.Cells[2, zeile] := '';              //0060F00F
    StringGrid5.Cells[3, zeile] := '';              //0060F023
    StringGrid5.Cells[4, zeile] := '';              //0060F037
  end;
  StringGrid5.RowCount := 2;                      //0060F04D
  //0060F052-0060F11B: Table9 oeffnen und die Vater-/Mutter-Nummern
  //der beiden Eltern nachschlagen (878/87C).
  DataModule2.Table9.Open;                        //0060F05A
  if vaterNummer > 0 then                             //0060F063
  begin
    DataModule2.Table9.IndexName := '';           //0060F06F
    DataModule2.Table9.First;                     //0060F07C
    DataModule2.Table9.FindKey([vaterNummer]);        //0060F098
    vatersVater := DataModule2.Table9Vater.AsInteger;  //0060F0A7
    vatersMutter := DataModule2.Table9Mutter.AsInteger;//0060F0B7
  end;
  if mutterNummer > 0 then                            //0060F0C1
  begin
    DataModule2.Table9.IndexName := '';           //0060F0CD
    DataModule2.Table9.First;                     //0060F0DA
    DataModule2.Table9.FindKey([mutterNummer]);       //0060F0F6
    muttersVater := DataModule2.Table9Vater.AsInteger;  //0060F105
    muttersMutter := DataModule2.Table9Mutter.AsInteger;//0060F115
  end;
  //0060F11B-0060F267: Index 'vat' ueber vatersVater - die Eltern des
  //Vaters der Startperson. Die Nummern der Maenner kommen mit '*'
  //an vaterKette, die der Frauen an mutterKette. Die Startperson selbst
  //(vaterNummer) wird ausgelassen. HIER (wie im ersten Durchlauf von
  //Basen1Click) OHNE Pos-Duplikatpruefung.
  DataModule2.Table9.IndexName := 'vat';         //0060F128
  DataModule2.Table9.First;                      //0060F135
  if (vatersVater > 0) and DataModule2.Table9.FindKey([vatersVater]) then //0060F15B
  begin
    while DataModule2.Table9Vater.AsInteger = vatersVater do //0060F261
    begin
      if DataModule2.Table9Nummer.AsInteger <> vaterNummer then //0060F17D
      begin
        textPuffer := UpperCase(DataModule2.Table9Geschlecht.AsString); //0060F199
        if textPuffer = 'M' then
          vaterKette := vaterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*' //0060F1D5 (@LStrCatN 3)
        else if textPuffer = 'W' then
          mutterKette := mutterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0060F22E (@LStrCatN 3)
      end;
      DataModule2.Table9.Next;                   //0060F23B
      if DataModule2.Table9.Eof then
        Break;                                   //0060F24F
    end;
  end;
  //0060F267-0060F44C: Index 'mut' ueber vatersMutter - analog ueber
  //die Mutter der Startperson. Hier prueft das Original vor dem
  //Anhaengen, ob 'zahl6(Nummer)+*' schon in der Kette steht
  //(@LStrPos 0060F330/0060F3DC); asymmetrischer Quirk.
  DataModule2.Table9.IndexName := 'mut';         //0060F274
  DataModule2.Table9.First;                      //0060F281
  if (vatersMutter > 0) and DataModule2.Table9.FindKey([vatersMutter]) then //0060F2A7
  begin
    while DataModule2.Table9Mutter.AsInteger = vatersMutter do //0060F436
    begin
      if DataModule2.Table9Nummer.AsInteger <> vaterNummer then //0060F2C9
      begin
        textPuffer := UpperCase(DataModule2.Table9Geschlecht.AsString); //0060F2EB
        if textPuffer = 'M' then
        begin
          suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0060F326 (@LStrCat)
          if Pos(suchSchluessel, vaterKette) = 0 then          //0060F330 (@LStrPos)
            vaterKette := vaterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0060F36B
        end
        else if textPuffer = 'W' then
        begin
          suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0060F3CE
          if Pos(suchSchluessel, mutterKette) = 0 then          //0060F3DC
            mutterKette := mutterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0060F413
        end;
      end;
      DataModule2.Table9.Next;                   //0060F420
      if DataModule2.Table9.Eof then
        Break;                                   //0060F434
    end;
  end;
  //0060F44C-0060F637: Index 'vat' ueber muttersVater - die Eltern des
  //Vaters der Mutter der Startperson. Nummer = mutterNummer wird
  //ausgelassen, mit Pos-Duplikatpruefung wie im vorigen Durchlauf.
  DataModule2.Table9.IndexName := 'vat';         //0060F459
  DataModule2.Table9.First;                      //0060F466
  if (muttersVater > 0) and DataModule2.Table9.FindKey([muttersVater]) then //0060F48C
  begin
    while DataModule2.Table9Vater.AsInteger = muttersVater do //0060F621
    begin
      if DataModule2.Table9Nummer.AsInteger <> mutterNummer then //0060F4AE
      begin
        textPuffer := UpperCase(DataModule2.Table9Geschlecht.AsString); //0060F4D3
        if textPuffer = 'M' then
        begin
          suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0060F50D
          if Pos(suchSchluessel, vaterKette) = 0 then          //0060F51B
            vaterKette := vaterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0060F556
        end
        else if textPuffer = 'W' then
        begin
          suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0060F5B9
          if Pos(suchSchluessel, mutterKette) = 0 then          //0060F5C7
            mutterKette := mutterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0060F5FE
        end;
      end;
      DataModule2.Table9.Next;                   //0060F60B
      if DataModule2.Table9.Eof then
        Break;                                   //0060F61F
    end;
  end;
  //0060F637-0060F822: Index 'mut' ueber muttersMutter - dasselbe fuer
  //die Eltern der Mutter der Startperson.
  DataModule2.Table9.IndexName := 'mut';         //0060F644
  DataModule2.Table9.First;                      //0060F651
  if (muttersMutter > 0) and DataModule2.Table9.FindKey([muttersMutter]) then //0060F677
  begin
    while DataModule2.Table9Mutter.AsInteger = muttersMutter do //0060F80C
    begin
      if DataModule2.Table9Nummer.AsInteger <> mutterNummer then //0060F699
      begin
        textPuffer := UpperCase(DataModule2.Table9Geschlecht.AsString); //0060F6BE
        if textPuffer = 'M' then
        begin
          suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0060F6F8
          if Pos(suchSchluessel, vaterKette) = 0 then          //0060F706
            vaterKette := vaterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0060F741
        end
        else if textPuffer = 'W' then
        begin
          suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0060F7A4
          if Pos(suchSchluessel, mutterKette) = 0 then          //0060F7B2
            mutterKette := mutterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0060F7E9
        end;
      end;
      DataModule2.Table9.Next;                   //0060F7F6
      if DataModule2.Table9.Eof then
        Break;                                   //0060F80A
    end;
  end;
  //0060F822-0060F82C: Index zuruecksetzen und die Startperson
  //([ebp-8]) erneut suchen.
  DataModule2.Table9.IndexName := '';            //0060F82C
  DataModule2.Table9.FindKey([startNummer]);              //0060F848
  //0060F84D-0060F8E8: Kopfzeile 0. Nummer in Spalte 0,
  //'Vetter(n) von ' + Name + ' ' + Vorname in Spalte 1
  //(@LStrCatN 4, Pushs chronologisch).
  StringGrid5.Visible := True;                   //0060F855 (dl=1)
  StringGrid5.Cells[0, 0] :=
    IntToStr(DataModule2.Table9Nummer.AsInteger); //0060F883
  StringGrid5.Cells[1, 0] := 'Vetter(n) von ' +
    DataModule2.Table9Name.AsString + ' ' +
    DataModule2.Table9Vornamen.AsString;         //0060F8CF
  //0060F8ED-0060F9CD: Geburtsjahr als '* ', sonst Taufjahr als
  //'~ ' in Spalte 2; 0060F9CD-0060FA37: Sterbejahr als '+ ' in 3.
  if Trim(DataModule2.Table9Gebjahr.AsString) <> '' then
    StringGrid5.Cells[2, 0] := '* ' +
      DataModule2.Table9Gebjahr.AsString         //0060F957 (@LStrCat3)
  else if Trim(DataModule2.Table9Taufjahr.AsString) <> '' then
    StringGrid5.Cells[2, 0] := '~ ' +
      DataModule2.Table9Taufjahr.AsString;       //0060F9C8 (@LStrCat3)
  if Trim(DataModule2.Table9Stjahr.AsString) <> '' then
    StringGrid5.Cells[3, 0] := '+ ' +
      DataModule2.Table9Stjahr.AsString;         //0060FA37 (@LStrCat3)
  //0060FA3C-0060FA80: Leerzeile mit der Beschriftung 'Onkel:'
  //in Spalte 1; ausgabeZeile zeigt auf die naechste freie Zeile.
  StringGrid5.RowCount := StringGrid5.RowCount + 1;  //0060FA49
  StringGrid5.Cells[1, StringGrid5.RowCount - 1] := 'Onkel:'; //0060FA65
  ausgabeZeile := StringGrid5.RowCount;                    //0060FA70 (EDI)
  DataModule2.Table9.IndexName := '';                //0060FA80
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
    DataModule2.Table9.FindKey([kettenNummer]);           //0060FB2D
    //0060FB32-0060FD5B: maennliche Ketteneintraege werden als
    //eigene Zeile ausgegeben (der 'Onkel' selbst).
    if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'M' then //0060FB61
    begin
      StringGrid5.RowCount := StringGrid5.RowCount + 1; //0060FB79
      StringGrid5.Cells[0, ausgabeZeile] :=
        IntToStr(DataModule2.Table9Nummer.AsInteger); //0060FBA7
      StringGrid5.Cells[1, ausgabeZeile] :=
        DataModule2.Table9Name.AsString + ' ' +
        DataModule2.Table9Vornamen.AsString;          //0060FBEE (@LStrCatN 3)
      if Trim(DataModule2.Table9Gebjahr.AsString) <> '' then
        StringGrid5.Cells[2, ausgabeZeile] := '* ' +
          DataModule2.Table9Gebjahr.AsString           //0060FC76
      else if Trim(DataModule2.Table9Taufjahr.AsString) <> '' then
        StringGrid5.Cells[2, ausgabeZeile] := '~ ' +
          DataModule2.Table9Taufjahr.AsString;         //0060FCE7
      if Trim(DataModule2.Table9Stjahr.AsString) <> '' then
        StringGrid5.Cells[3, ausgabeZeile] := '+ ' +
          DataModule2.Table9Stjahr.AsString;           //0060FD56
      Inc(ausgabeZeile);                                    //0060FD5B
    end;
    //0060FD5C-00610065: weibliche Ketteneintraege liefern ihre
    //Ehepartner aus Table10 (Index 'num', 0A4) als weitere Zeilen.
    //Vor dem FindKey auf Table9 wird die Position des Ketteneintrags
    //gemerkt (vtbl+150) und nach jedem Table10-Satz per vtbl+1A0
    //wiederhergestellt - sonst verliese die Schleifenbedingung
    // ihren Bezugswert.
    DataModule2.Table10.IndexName := 'num';        //0060FD69
    if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'W' then //0060FD9D
    begin
      if DataModule2.Table10.FindKey([DataModule2.Table9Nummer.AsInteger]) then //0060FDC9
      begin
        buchMarke := TBookmark(PChar(DataModule2.Table9.Bookmark)); //0060FDE5
        while DataModule2.Table10Nummer.AsInteger =
              DataModule2.Table9Nummer.AsInteger do           //00610053
        begin
          DataModule2.Table9.FindKey([DataModule2.Table10Epnum.AsInteger]); //0060FE0F
          StringGrid5.RowCount := StringGrid5.RowCount + 1;  //0060FE21
          StringGrid5.Cells[0, ausgabeZeile] :=
            IntToStr(DataModule2.Table9Nummer.AsInteger);    //0060FE4F
          StringGrid5.Cells[1, ausgabeZeile] :=
            DataModule2.Table9Name.AsString + ' ' +
            DataModule2.Table9Vornamen.AsString;             //0060FE96
          if Trim(DataModule2.Table9Gebjahr.AsString) <> '' then
            StringGrid5.Cells[2, ausgabeZeile] := '* ' +
              DataModule2.Table9Gebjahr.AsString              //0060FF1E
          else if Trim(DataModule2.Table9Taufjahr.AsString) <> '' then
            StringGrid5.Cells[2, ausgabeZeile] := '~ ' +
              DataModule2.Table9Taufjahr.AsString;            //0060FF8F
          if Trim(DataModule2.Table9Stjahr.AsString) <> '' then
            StringGrid5.Cells[3, ausgabeZeile] := '+ ' +
              DataModule2.Table9Stjahr.AsString;              //0060FFFE
          Inc(ausgabeZeile);                                       //00610003
          DataModule2.Table10.Next;                          //0061000C
          if DataModule2.Table10.Eof then
            Break;                                           //00610020
          DataModule2.Table9.GotoBookmark(buchMarke);              //0061002F
        end;
      end;
    end;
  end;
  //00610065-006103B8: zweiter Kettenlauf ueber mutterKette. Anders als
  //beim vaterKette-Lauf gibt es hier KEINEN '#'-Test: jede 7-Zeichen-
  //Blocknummer wird direkt nachgeschlagen. Zu jedem Ketteneintrag
  //werden die Partner aus Table10 ('num') als Zeilen ausgegeben.
  DataModule2.Table9.IndexName := '';             //0061006F
  kettenZaehler := Round(Length(mutterKette) / 7);         //0061008E
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(mutterKette, (kettenIndex - 1) * 7 + 1, 6)); //006100C5
    DataModule2.Table9.FindKey([kettenNummer]);        //006100E4
    DataModule2.Table10.IndexName := 'num';       //006100F6
    if DataModule2.Table10.FindKey([DataModule2.Table9Nummer.AsInteger]) then //0061011C
    begin
      buchMarke := TBookmark(PChar(DataModule2.Table9.Bookmark)); //00610138
      while DataModule2.Table10Nummer.AsInteger =
            DataModule2.Table9Nummer.AsInteger do           //006103A6
      begin
        DataModule2.Table9.FindKey([DataModule2.Table10Epnum.AsInteger]); //00610162
        StringGrid5.RowCount := StringGrid5.RowCount + 1; //00610174
        StringGrid5.Cells[0, ausgabeZeile] :=
          IntToStr(DataModule2.Table9Nummer.AsInteger); //006101A2
        StringGrid5.Cells[1, ausgabeZeile] :=
          DataModule2.Table9Name.AsString + ' ' +
          DataModule2.Table9Vornamen.AsString;        //006101E9
        if Trim(DataModule2.Table9Gebjahr.AsString) <> '' then
          StringGrid5.Cells[2, ausgabeZeile] := '* ' +
            DataModule2.Table9Gebjahr.AsString         //00610271
        else if Trim(DataModule2.Table9Taufjahr.AsString) <> '' then
          StringGrid5.Cells[2, ausgabeZeile] := '~ ' +
            DataModule2.Table9Taufjahr.AsString;       //006102E2
        if Trim(DataModule2.Table9Stjahr.AsString) <> '' then
          StringGrid5.Cells[3, ausgabeZeile] := '+ ' +
            DataModule2.Table9Stjahr.AsString;         //00610351
        Inc(ausgabeZeile);                                 //00610356
        DataModule2.Table10.Next;                    //0061035F
        if DataModule2.Table10.Eof then
          Break;                                     //00610373
        DataModule2.Table9.GotoBookmark(buchMarke);        //00610382
      end;
    end;
  end;
  //006103B8-0061047C: Vettern-Kette vetternKette aufbauen. Zuerst alle
  //Saetze mit Vater = vaterNummer (Index 'vat'); die Nummer der
  //Startperson selbst wird ausgelassen (ohne Pos-Pruefung).
  DataModule2.Table9.IndexName := 'vat';        //006103C5
  DataModule2.Table9.First;                     //006103D2
  vetternKette := '';                                //006103DA
  if vaterNummer > 0 then                           //006103E3
  begin
    DataModule2.Table9.FindKey([vaterNummer]);      //00610400 (ohne Treffertest)
    while DataModule2.Table9Vater.AsInteger = vaterNummer do //0061047A
    begin
      if DataModule2.Table9Nummer.AsInteger <> startNummer then
        vetternKette := vetternKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00610447
      DataModule2.Table9.Next;                  //00610454
      if DataModule2.Table9.Eof then
        Break;                                  //00610468
    end;
  end;
  //0061047C-006105DC: die Partner des Vaters aus Table10 ('num')
  //durchlaufen und deren Kinder (Index 'mut' von Table9) mit
  //Vater = Epnum zur Vettern-Kette hinzufuegen. Epnum = mutterNummer
  //wird ausgelassen (die leibliche Mutter). Quirk: Bedingung auf
  //dem Vater-Feld 878, obwohl Index 'mut' aktiv ist (006105A2).
  DataModule2.Table10.Open;                     //00610484
  DataModule2.Table10.IndexName := 'num';       //00610496
  if DataModule2.Table10.FindKey([vaterNummer]) then //006104B2
  begin
    while DataModule2.Table10Nummer.AsInteger = vaterNummer do //006105D6
    begin
      if DataModule2.Table10Epnum.AsInteger <> mutterNummer then //006104D4
      begin
        DataModule2.Table9.IndexName := 'mut';  //006104E7
        DataModule2.Table9.First;               //006104F4
        DataModule2.Table9.FindKey([DataModule2.Table10Epnum.AsInteger]); //0061051A
        while DataModule2.Table9Vater.AsInteger =
              DataModule2.Table10Epnum.AsInteger do        //006105A2
        begin
          if DataModule2.Table9Nummer.AsInteger <> startNummer then
            vetternKette := vetternKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00610561
          DataModule2.Table9.Next;              //0061056E
          if DataModule2.Table9.Eof then
            Break;                              //00610582
        end;
      end;
      DataModule2.Table10.Next;                 //006105B0
      if DataModule2.Table10.Eof then
        Break;                                  //006105C4
    end;
  end;
  //006105DC-00610939: alle Partner der Startperson aus Table10
  //('num'). Zu jedem Partner werden dessen Vater- und
  //Mutter-Vorfahren in vetternKette gesammelt, mit Pos-Duplikatpruefung.
  DataModule2.Table10.IndexName := 'num';       //006105E9
  DataModule2.Table10.First;                    //006105F6
  if DataModule2.Table10.FindKey([startNummer]) then     //00610612
  begin
    while DataModule2.Table10Nummer.AsInteger = startNummer do //00610923
    begin
      if DataModule2.Table10Epnum.AsInteger > 0 then //00610633
      begin
        partnerNummer2 := DataModule2.Table10Epnum.AsInteger; //00610646
        DataModule2.Table9.IndexName := '';       //00610653
        DataModule2.Table9.First;                 //00610660
        DataModule2.Table9.FindKey([partnerNummer2]); //00610686
        //Vater-Seite des Partners: Index 'vat', Schleife ueber
        //Vater = Table9Vater(Partner), ohne den Partner selbst.
        //Zusaetzlich werden Saetze mit Mutter = Startperson
        //ausgelassen (006106FC - Quirk des Originals).
        if DataModule2.Table9Vater.AsInteger > 0 then //0061069A
        begin
          zeile := DataModule2.Table9Vater.AsInteger; //006106AD (EDI)
          DataModule2.Table9.IndexName := 'vat';  //006106BC
          DataModule2.Table9.First;               //006106C9
          DataModule2.Table9.FindKey([zeile]);      //006106E2
          while DataModule2.Table9Vater.AsInteger = zeile do //006107AA
          begin
            if (DataModule2.Table9Mutter.AsInteger <> startNummer) and
               (DataModule2.Table9Nummer.AsInteger <> partnerNummer2) then //006106FC/0061070E
            begin
              suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00610733
              if Pos(suchSchluessel, vetternKette) = 0 then      //00610741
                vetternKette := vetternKette + suchSchluessel;        //00610778
            end;
            DataModule2.Table9.Next;              //00610785
            if DataModule2.Table9.Eof then
              Break;                              //00610799
          end;
        end;
        //Mutter-Seite des Partners: erneut Index '' + FindKey,
        //dann Index 'mut' und Schleife ueber das Mutter-Feld
        //(006108FF). Der Partner-Ausschluss testet hier das
        //Vater-Feld 878 (00610863) - weiterer Quirk.
        DataModule2.Table9.IndexName := '';       //006107BA
        DataModule2.Table9.First;                 //006107C7
        DataModule2.Table9.FindKey([partnerNummer2]); //006107ED
        if DataModule2.Table9Mutter.AsInteger > 0 then //00610801
        begin
          zeile := DataModule2.Table9Mutter.AsInteger; //00610814
          DataModule2.Table9.IndexName := 'mut';  //00610823
          DataModule2.Table9.First;               //00610830
          DataModule2.Table9.FindKey([zeile]);      //00610849
          while DataModule2.Table9Mutter.AsInteger = zeile do //006108FF
          begin
            if DataModule2.Table9Vater.AsInteger <> startNummer then //00610863
            begin
              suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00610888
              if Pos(suchSchluessel, vetternKette) = 0 then      //00610896
                vetternKette := vetternKette + suchSchluessel;        //006108CD
            end;
            DataModule2.Table9.Next;              //006108DA
            if DataModule2.Table9.Eof then
              Break;                              //006108EE
          end;
        end;
      end;
      DataModule2.Table10.Next;                  //0061090D
      if DataModule2.Table10.Eof then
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
    DataModule2.Table9.IndexName := '';             //0061099D
    for kettenIndex := 1 to kettenZaehler do
    begin
      kettenNummer := StrToInt(Copy(vetternKette, (kettenIndex - 1) * 7 + 1, 6)); //006109CA
      DataModule2.Table9.FindKey([kettenNummer]);        //006109E3
      if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'M' then //00610A17
      begin
        DataModule2.Table9.IndexName := 'vat';      //00610A2F
        DataModule2.Table9.First;                   //00610A3C
        DataModule2.Table9.FindKey([kettenNummer]);      //00610A76
        while DataModule2.Table9Vater.AsInteger = kettenNummer do //00610B97
        begin
          if DataModule2.Table9Nummer.AsInteger <> startNummer then //00610A90
          begin
            if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'M' then //00610AC5
            begin
              suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00610AEF
              if Pos(suchSchluessel, nichtenKette) = 0 then         //00610AFD
                nichtenKette := nichtenKette + suchSchluessel;            //00610B34
            end;
          end;
          DataModule2.Table9.Next;                  //00610B41
          if DataModule2.Table9.Eof then
            Break;                                  //00610B55
        end;
      end
      else if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'W' then //00610BD1
      begin
        DataModule2.Table9.IndexName := 'mut';      //00610BE9
        DataModule2.Table9.First;                   //00610BF6
        DataModule2.Table9.FindKey([kettenNummer]);      //00610C3A
        while DataModule2.Table9Vater.AsInteger = kettenNummer do //00610D57 (878!)
        begin
          if DataModule2.Table9Nummer.AsInteger <> startNummer then //00610C54
          begin
            if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'M' then //00610C89
            begin
              suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00610CB3
              if Pos(suchSchluessel, nichtenKette) = 0 then         //00610CC1
                nichtenKette := nichtenKette + suchSchluessel;            //00610CF8
            end;
          end;
          DataModule2.Table9.Next;                  //00610D05
          if DataModule2.Table9.Eof then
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
    StringGrid5.RowCount := StringGrid5.RowCount + 1; //00610D97
    StringGrid5.Cells[1, StringGrid5.RowCount - 1] := 'Neffe(n):'; //00610DB3
  end;
  ausgabeZeile := StringGrid5.RowCount;                   //00610DBE (EDI)
  DataModule2.Table9.IndexName := '';               //00610DCE
  kettenZaehler := Round(Length(nichtenKette) / 7);            //00610DED
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(nichtenKette, (kettenIndex - 1) * 7 + 1, 6)); //00610E2A
    DataModule2.Table9.FindKey([kettenNummer]);          //00610E43
    if (DataModule2.Table9Mutter.AsInteger <> startNummer) and
       (DataModule2.Table9Vater.AsInteger <> startNummer) then //00610E58/00610E6E
    begin
      if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'M' then //00610EA3
      begin
        StringGrid5.RowCount := StringGrid5.RowCount + 1; //00610EBB
        StringGrid5.Cells[0, ausgabeZeile] :=
          IntToStr(DataModule2.Table9Nummer.AsInteger); //00610EE9
        StringGrid5.Cells[1, ausgabeZeile] :=
          DataModule2.Table9Name.AsString + ' ' +
          DataModule2.Table9Vornamen.AsString;       //00610F30
        if Trim(DataModule2.Table9Gebjahr.AsString) <> '' then
          StringGrid5.Cells[2, ausgabeZeile] := '* ' +
            DataModule2.Table9Gebjahr.AsString        //00610FB8
        else if Trim(DataModule2.Table9Taufjahr.AsString) <> '' then
          StringGrid5.Cells[2, ausgabeZeile] := '~ ' +
            DataModule2.Table9Taufjahr.AsString;      //00611029
        if Trim(DataModule2.Table9Stjahr.AsString) <> '' then
          StringGrid5.Cells[3, ausgabeZeile] := '+ ' +
            DataModule2.Table9Stjahr.AsString;        //00611098
        Inc(ausgabeZeile);                                 //0061109D
      end;
    end;
  end;
  //006110AA-0061125A: aus der Vater-Kette vaterKette (Index 'vat')
  //alle maennlichen Kinder mit Vater = Kettennummer nach cousinenKette.
  cousinenKette := '';                                    //006110AD
  DataModule2.Table9.IndexName := 'vat';            //006110BF
  DataModule2.Table9.First;                         //006110CC
  kettenZaehler := Round(Length(vaterKette) / 7);           //006110EB
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(vaterKette, (kettenIndex - 1) * 7 + 1, 6)); //00611128
    DataModule2.Table9.FindKey([kettenNummer]);          //00611141
    while DataModule2.Table9Vater.AsInteger = kettenNummer do //00611248
    begin
      if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'M' then //0061117A
      begin
        suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //006111A4
        if Pos(suchSchluessel, cousinenKette) = 0 then              //006111B2
          cousinenKette := cousinenKette + suchSchluessel;                //006111E9
      end;
      DataModule2.Table9.Next;                      //006111F6
      if DataModule2.Table9.Eof then
        Break;                                      //0061120A
    end;
  end;
  //0061125A-00611402: dasselbe aus der Mutter-Kette mutterKette
  //(Index 'mut'), hier mit dem Mutter-Feld (87C) als Bedingung.
  DataModule2.Table9.IndexName := 'mut';            //00611267
  DataModule2.Table9.First;                         //00611274
  kettenZaehler := Round(Length(mutterKette) / 7);           //00611293
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(mutterKette, (kettenIndex - 1) * 7 + 1, 6)); //006112D0
    DataModule2.Table9.FindKey([kettenNummer]);          //006112E9
    while DataModule2.Table9Mutter.AsInteger = kettenNummer do //006113F0
    begin
      if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'M' then //00611322
      begin
        suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0061134C
        if Pos(suchSchluessel, cousinenKette) = 0 then              //0061135A
          cousinenKette := cousinenKette + suchSchluessel;                //00611391
      end;
      DataModule2.Table9.Next;                      //0061139E
      if DataModule2.Table9.Eof then
        Break;                                      //006113B2
    end;
  end;
  //00611402-006116E5: 'Cousin(s):'-Kopf und die Grid-Zeilen aus
  //cousinenKette (ohne Geschlechtstest - die Kette enthaelt nur
  //maennliche Eintraege).
  if Trim(cousinenKette) <> '' then                       //0061141D
  begin
    StringGrid5.RowCount := StringGrid5.RowCount + 1; //00611432
    StringGrid5.Cells[1, StringGrid5.RowCount - 1] := 'Cousin(s):'; //00611454
  end;
  ausgabeZeile := StringGrid5.RowCount;                   //0061145F (EDI)
  DataModule2.Table9.IndexName := '';               //0061146F
  kettenZaehler := Round(Length(cousinenKette) / 7);           //0061148E
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(cousinenKette, (kettenIndex - 1) * 7 + 1, 6)); //006114CB
    DataModule2.Table9.FindKey([kettenNummer]);          //006114E4
    StringGrid5.RowCount := StringGrid5.RowCount + 1; //006114F6
    StringGrid5.Cells[0, ausgabeZeile] :=
      IntToStr(DataModule2.Table9Nummer.AsInteger); //00611524
    StringGrid5.Cells[1, ausgabeZeile] :=
      DataModule2.Table9Name.AsString + ' ' +
      DataModule2.Table9Vornamen.AsString;          //0061156B
    if Trim(DataModule2.Table9Gebjahr.AsString) <> '' then
      StringGrid5.Cells[2, ausgabeZeile] := '* ' +
        DataModule2.Table9Gebjahr.AsString           //006115F3
    else if Trim(DataModule2.Table9Taufjahr.AsString) <> '' then
      StringGrid5.Cells[2, ausgabeZeile] := '~ ' +
        DataModule2.Table9Taufjahr.AsString;         //00611664
    if Trim(DataModule2.Table9Stjahr.AsString) <> '' then
      StringGrid5.Cells[3, ausgabeZeile] := '+ ' +
        DataModule2.Table9Stjahr.AsString;           //006116D3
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
  ucase(DataModule2.Table1Name.AsString, s);
  SetzeSuchTitel(staVerwandt, s, DataModule2.Table1Vornamen.AsString,
    '', '', False);
  TabSheet7.Show;
  Form3.edtNameOderNummer.Text := '';
  gModus := 'Verw';
  Form3.ShowModal;
end;

procedure TForm1.DBEdit6Exit(Sender: TObject);
begin
  { The name of the estate is written into the list of the estates. }
  if Trim(DataModule2.Table1Hausname.AsString) <> '' then
    if not DataModule2.Table37.FindKey([DataModule2.Table1Hausname.AsString]) then
    begin
      DataModule2.Table37.Append;
      DataModule2.Table37Hofname.AsString := DataModule2.Table1Hausname.AsString;
      DataModule2.Table37.Post;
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
  personennummer := DataModule2.Table1Nummer.AsInteger;
  laufnummer := 1;
  Label18.Caption := '';
  Label18.Refresh;
  Label18.Visible := True;
  Label19.Caption := 'Ehen/Ki.ordnen';
  Label19.Visible := True;
  Label19.Refresh;

  { The table of the marriages is detached from its data source, so
    that the index can be changed and the records can be read freely.
    In Delphi 9 the property MasterSource is the data source of the
    table; the property DataSource itself cannot be written. }
  DataModule2.Table5.MasterSource := nil;
  DataModule2.Table5.IndexName := 'mh';
  DataModule2.Table5.First;
  vor := DataModule2.Table5Nummer.AsInteger;
  anzahl := 0;

  while not DataModule2.Table5.Eof do
  begin
    Label18.Caption := IntToStr(laufnummer);
    Label18.Refresh;
    Inc(laufnummer);
    if DataModule2.Table5Nummer.AsInteger = vor then
    begin
      Inc(anzahl);
      DataModule2.Table5.Edit;
      DataModule2.Table5Indm.AsString := RightStr('00' + IntToStr(anzahl), 2);
      DataModule2.Table5.Post;
    end
    else
    begin
      anzahl := 1;
      vor := DataModule2.Table5Nummer.AsInteger;
      DataModule2.Table5.Edit;
      DataModule2.Table5Indm.AsString := RightStr('00' + IntToStr(anzahl), 2);
      DataModule2.Table5.Post;
    end;
    DataModule2.Table5.Next;
  end;

  { The children are numbered per father. }
  DataModule2.Table5.MasterSource := DataModule2.DataSource1;
  DataModule2.Table1.DisableControls;
  DataModule2.Table1.IndexName := 'vato';
  DataModule2.Table1.First;
  vor := DataModule2.Table1Vater.AsInteger;
  anzahl := 0;

  while not DataModule2.Table1.Eof do
  begin
    Label18.Caption := IntToStr(laufnummer);
    Label18.Refresh;
    Inc(laufnummer);
    if DataModule2.Table1Vater.AsInteger = vor then
    begin
      Inc(anzahl);
      DataModule2.Table1.Edit;
      DataModule2.Table1Indj.AsString := DataModule2.Table1Gebjahr.AsString;
      if DataModule2.Table1Taufjahr.AsString > DataModule2.Table1Gebjahr.AsString then
        DataModule2.Table1Indj.AsString := DataModule2.Table1Taufjahr.AsString;
      DataModule2.Table1Indt.AsString := RightStr('00' + IntToStr(anzahl), 2);
      DataModule2.Table1.Post;
    end
    else
    begin
      anzahl := 1;
      vor := DataModule2.Table1Vater.AsInteger;
      DataModule2.Table1.Edit;
      DataModule2.Table1Indj.AsString := DataModule2.Table1Gebjahr.AsString;
      if DataModule2.Table1Taufjahr.AsString > DataModule2.Table1Gebjahr.AsString then
        DataModule2.Table1Indj.AsString := DataModule2.Table1Taufjahr.AsString;
      DataModule2.Table1Indt.AsString := RightStr('00' + IntToStr(anzahl), 2);
      DataModule2.Table1.Post;
    end;
    DataModule2.Table1.Next;
  end;

  { The children without a father are numbered per mother. }
  DataModule2.Table1.IndexName := 'muto';
  DataModule2.Table1.First;
  vor := DataModule2.Table1Mutter.AsInteger;
  anzahl := 0;

  while not DataModule2.Table1.Eof do
  begin
    Label18.Caption := IntToStr(laufnummer);
    Label18.Refresh;
    Inc(laufnummer);
    if DataModule2.Table1Vater.AsInteger <> 0 then
    begin
      { the child already has a father and was counted above }
    end
    else if DataModule2.Table1Mutter.AsInteger = vor then
    begin
      Inc(anzahl);
      DataModule2.Table1.Edit;
      DataModule2.Table1Indj.AsString := DataModule2.Table1Gebjahr.AsString;
      if DataModule2.Table1Taufjahr.AsString > DataModule2.Table1Gebjahr.AsString then
        DataModule2.Table1Indj.AsString := DataModule2.Table1Taufjahr.AsString;
      DataModule2.Table1Indt.AsString := RightStr('00' + IntToStr(anzahl), 2);
      DataModule2.Table1.Post;
    end
    else
    begin
      anzahl := 1;
      vor := DataModule2.Table1Mutter.AsInteger;
      DataModule2.Table1.Edit;
      DataModule2.Table1Indj.AsString := DataModule2.Table1Gebjahr.AsString;
      if DataModule2.Table1Taufjahr.AsString > DataModule2.Table1Gebjahr.AsString then
        DataModule2.Table1Indj.AsString := DataModule2.Table1Taufjahr.AsString;
      DataModule2.Table1Indt.AsString := RightStr('00' + IntToStr(anzahl), 2);
      DataModule2.Table1.Post;
    end;
    DataModule2.Table1.Next;
  end;

  DataModule2.Table1.IndexName := '';
  DataModule2.Table1.FindKey([personennummer]);
  DataModule2.Table5.EnableControls;
  DataModule2.Table1.EnableControls;
  Label18.Visible := False;
  Label19.Visible := False;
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
  if (Sender = ComboBox1) or (Sender = ComboBox2) or (Sender = ComboBox3) then
  begin
    if Sender = ComboBox1 then
      val := ComboBox1.Text;
    if Sender = ComboBox2 then
      val := ComboBox2.Text;
    if Sender = ComboBox3 then
      val := ComboBox3.Text;
  end;
  if Sender = ComboBox20 then
  begin
    val := ComboBox20.Text;
    DataModule2.Table5.Edit;
    DataModule2.Table5Hort.AsString := val;
    DataModule2.Table5.Post;
  end;
  if Sender = ComboBox21 then
  begin
    val := ComboBox21.Text;
    DataModule2.Table5.Edit;
    DataModule2.Table5Saort.AsString := val;
    DataModule2.Table5.Post;
  end;
  if Sender = ComboBox22 then
  begin
    val := ComboBox22.Text;
    DataModule2.Table5.Edit;
    DataModule2.Table5Schort.AsString := val;
    DataModule2.Table5.Post;
  end;
  if Trim(val) <> '' then
  begin
    DataModule2.Table13.Open;
    DataModule2.Table13.IndexName := 'ort_';
    DataModule2.Table13.First;
    if (Trim(val) <> '') and not DataModule2.Table13.FindKey([val]) then
    begin
      ComboBox1.Items.Add(val);
      ComboBox2.Items.Add(val);
      ComboBox3.Items.Add(val);
      ComboBox6.Items.Add(val);
      ComboBox7.Items.Add(val);
      ComboBox8.Items.Add(val);
      ComboBox9.Items.Add(val);
      ComboBox16.Items.Add(val);
      ComboBox17.Items.Add(val);
      ComboBox18.Items.Add(val);
      ComboBox19.Items.Add(val);
      ComboBox20.Items.Add(val);
      ComboBox21.Items.Add(val);
      ComboBox22.Items.Add(val);
      ComboBox26.Items.Add(val);
      DataModule2.Table13.Append;
      DataModule2.Table13Ort.AsString := val;
      DataModule2.Table13.Post;
    end;
  end;
  if gIntWert110 = 1 then
  begin
    DataModule2.Table5.Edit;
    if Sender = ComboBox20 then
      DataModule2.Table5Hort.AsString := ComboBox20.Text;
    if Sender = ComboBox21 then
      DataModule2.Table5Saort.AsString := ComboBox21.Text;
    if Sender = ComboBox22 then
      DataModule2.Table5Schort.AsString := ComboBox22.Text;
    if Sender = ComboBox23 then
      DataModule2.Table5Hqu.AsString := ComboBox23.Text;
    if Sender = ComboBox24 then
      DataModule2.Table5Saqu.AsString := ComboBox24.Text;
    if Sender = ComboBox25 then
      DataModule2.Table5Schqu.AsString := ComboBox25.Text;
    DataModule2.Table5.Post;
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
  DataModule2.Table1.Edit;
  DataModule2.Table5.Edit;
  if Sender = ComboBox11 then
  begin
    val := ComboBox11.Text;
    DataModule2.Table1Quelle.AsString := ComboBox11.Text;
  end;
  if Sender = ComboBox12 then
  begin
    val := ComboBox12.Text;
    DataModule2.Table1Quelleg.AsString := ComboBox12.Text;
  end;
  if Sender = ComboBox13 then
  begin
    val := ComboBox13.Text;
    DataModule2.Table1Quellet.AsString := ComboBox13.Text;
  end;
  if Sender = ComboBox14 then
  begin
    val := ComboBox14.Text;
    DataModule2.Table1Quelles.AsString := ComboBox14.Text;
  end;
  if Sender = ComboBox15 then
  begin
    val := ComboBox15.Text;
    DataModule2.Table1Quelleb.AsString := ComboBox15.Text;
  end;
  if Sender = ComboBox23 then
  begin
    val := ComboBox23.Text;
    DataModule2.Table5Hqu.AsString := ComboBox23.Text;
  end;
  if Sender = ComboBox24 then
  begin
    val := ComboBox24.Text;
    DataModule2.Table5Saqu.AsString := ComboBox24.Text;
  end;
  if Sender = ComboBox25 then
  begin
    val := ComboBox25.Text;
    DataModule2.Table5Schqu.AsString := ComboBox25.Text;
  end;
  DataModule2.Table1.Post;
  DataModule2.Table38.Open;
  DataModule2.Table38.IndexName := 'tit';
  val := Trim(val);
  if (val <> '') and not DataModule2.Table38.FindKey([val]) then
  begin
    ComboBox11.Items.Add(val);
    ComboBox12.Items.Add(val);
    ComboBox13.Items.Add(val);
    ComboBox14.Items.Add(val);
    ComboBox15.Items.Add(val);
    ComboBox23.Items.Add(val);
    ComboBox24.Items.Add(val);
    ComboBox25.Items.Add(val);
    DataModule2.Table38.Append;
    DataModule2.Table38Titel.AsString := val;
    DataModule2.Table38.Post;
  end;
end;

procedure TForm1.StringGrid5MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  f: TextFile;
  s: AnsiString;
  i: Integer;
begin
  //0060C3A8: Rechtsklick - Suchergebnisse der StringGrid5 in Textdatei
  //schreiben (Tabulator zwischen den Spalten).
  if Button = mbRight then
  begin
    if MessageDlg('Ergebnisse in Datei schreiben ?', mtConfirmation,
      [mbYes, mbNo], 0) = mrYes then
    begin
      SaveDialog1.DefaultExt := 'txt';
      SaveDialog1.Filter := 'Text-Dateien (*.txt)|*.txt';
      if SaveDialog1.Execute then
      begin
        if Trim(SaveDialog1.FileName) <> '' then
        begin
          AssignFile(f, SaveDialog1.FileName);
          Rewrite(f);
          if IOResult = 0 then
          begin
            for i := 0 to StringGrid5.RowCount - 1 do
              WriteLn(f, StringGrid5.Cells[0, i] + #9 +
                StringGrid5.Cells[1, i] + #9 + StringGrid5.Cells[2, i] + #9 +
                StringGrid5.Cells[3, i] + #9 + StringGrid5.Cells[4, i]);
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
  if Sender = ComboBox4 then
  begin
    name := ComboBox4.Text;
    vorname := name;
  end;
  if Sender = ComboBox10 then
  begin
    name := ComboBox10.Text;
    vorname := name;
  end;
  if Trim(name) <> '' then
  begin
    DataModule2.Table1.Edit;
    DataModule2.Table1Name.AsString := name;
    if not DataModule2.Table12.FindKey([name]) then
    begin
      ComboBox4.Items.Add(name);
      ComboBox10.Items.Add(name);
      DataModule2.Table12.Append;
      DataModule2.Table12Name.AsString := name;
      DataModule2.Table12.Post;
    end;
    schen1.Enabled := True;
  end;
  if DataModule2.Table1Name.AsString = '' then
    Exit;
  if DataModule2.Table1Vornamen.AsString = '' then
    Exit;
  if (ComboBox10.Text = DataModule2.Table1Name.AsString) and
     (ComboBox4.Text = DataModule2.Table1Name.AsString) and
     (ComboBox6.Text = DataModule2.Table1Gebort.AsString) and
     (ComboBox7.Text = DataModule2.Table1Taufort.AsString) and
     (ComboBox8.Text = DataModule2.Table1Stort.AsString) and
     (ComboBox9.Text = DataModule2.Table1Begort.AsString) and
     (ComboBox16.Text = DataModule2.Table1Gebort.AsString) and
     (ComboBox17.Text = DataModule2.Table1Taufort.AsString) and
     (ComboBox18.Text = DataModule2.Table1Stort.AsString) and
     (ComboBox19.Text = DataModule2.Table1Begort.AsString) and
     (ComboBox26.Text = DataModule2.Table1Ort.AsString) then
    Exit;
  if DataModule2.Table1Nummer.AsInteger = 0 then
  begin
    DataModule2.Table1.Edit;
    if DataModule2.Table4.RecordCount > 0 then
    begin
      DataModule2.Table4.First;
      DataModule2.Table1Nummer.AsInteger := DataModule2.Table4Num.AsInteger;
      DataModule2.Table4.Delete;
      if DataModule2.Table1Nummer.AsInteger > gIntWert120 then
        gIntWert120 := DataModule2.Table1Nummer.AsInteger;
    end
    else
    begin
      DataModule2.Table1Nummer.AsInteger := gIntWert120 + 1;
      Inc(gIntWert120);
    end;
  end
  else
    DataModule2.Table1.Edit;
  ortval := '';
  if Sender = ComboBox6 then
  begin
    DataModule2.Table1Gebort.AsString := ComboBox6.Text;
    ortval := DataModule2.Table1Gebort.AsString;
  end;
  if Sender = ComboBox7 then
  begin
    DataModule2.Table1Taufort.AsString := ComboBox7.Text;
    ortval := DataModule2.Table1Taufort.AsString;
  end;
  if Sender = ComboBox8 then
  begin
    DataModule2.Table1Stort.AsString := ComboBox8.Text;
    ortval := DataModule2.Table1Stort.AsString;
  end;
  if Sender = ComboBox9 then
  begin
    DataModule2.Table1Begort.AsString := ComboBox9.Text;
    ortval := DataModule2.Table1Begort.AsString;
  end;
  if Sender = ComboBox4 then
  begin
    DataModule2.Table1Name.AsString := ComboBox4.Text;
    ortval := DataModule2.Table1Name.AsString;
  end;
  if Sender = ComboBox10 then
  begin
    DataModule2.Table1Name.AsString := ComboBox10.Text;
    ortval := DataModule2.Table1Name.AsString;
  end;
  if Sender = ComboBox16 then
  begin
    DataModule2.Table1Gebort.AsString := ComboBox16.Text;
    ortval := DataModule2.Table1Gebort.AsString;
  end;
  if Sender = ComboBox17 then
  begin
    DataModule2.Table1Taufort.AsString := ComboBox17.Text;
    ortval := DataModule2.Table1Taufort.AsString;
  end;
  if Sender = ComboBox18 then
  begin
    DataModule2.Table1Stort.AsString := ComboBox18.Text;
    ortval := DataModule2.Table1Stort.AsString;
  end;
  if Sender = ComboBox19 then
  begin
    DataModule2.Table1Begort.AsString := ComboBox19.Text;
    ortval := DataModule2.Table1Begort.AsString;
  end;
  if Sender = ComboBox26 then
  begin
    DataModule2.Table1Ort.AsString := ComboBox26.Text;
    ortval := DataModule2.Table1Ort.AsString;
  end;
  DataModule2.Table1.Post;
  { Result fields all sync }
  ComboBox4.Text := DataModule2.Table1Name.AsString;
  ComboBox10.Text := DataModule2.Table1Name.AsString;
  ComboBox6.Text := DataModule2.Table1Gebort.AsString;
  ComboBox7.Text := DataModule2.Table1Taufort.AsString;
  ComboBox8.Text := DataModule2.Table1Stort.AsString;
  ComboBox9.Text := DataModule2.Table1Begort.AsString;
  ComboBox16.Text := DataModule2.Table1Gebort.AsString;
  ComboBox17.Text := DataModule2.Table1Taufort.AsString;
  ComboBox18.Text := DataModule2.Table1Stort.AsString;
  ComboBox19.Text := DataModule2.Table1Begort.AsString;
  ComboBox26.Text := DataModule2.Table1Ort.AsString;
  { Maintain the table with all place names. }
  DataModule2.Table13.Open;
  DataModule2.Table13.IndexName := 'ort_';
  if Trim(ortval) <> '' then
  begin
    if not DataModule2.Table13.FindKey([ortval]) then
    begin
      DataModule2.Table13.Append;
      DataModule2.Table13Ort.AsString := ortval;
      DataModule2.Table13.Post;
      ComboBox6.Items.Add(ortval);
      ComboBox7.Items.Add(ortval);
      ComboBox8.Items.Add(ortval);
      ComboBox9.Items.Add(ortval);
      ComboBox16.Items.Add(ortval);
      ComboBox17.Items.Add(ortval);
      ComboBox18.Items.Add(ortval);
      ComboBox19.Items.Add(ortval);
      ComboBox20.Items.Add(ortval);
      ComboBox21.Items.Add(ortval);
      ComboBox22.Items.Add(ortval);
      ComboBox1.Items.Add(ortval);
      ComboBox2.Items.Add(ortval);
      ComboBox3.Items.Add(ortval);
      ComboBox26.Items.Add(ortval);
    end;
  end;
  { Maintain the table with all name combinations. }
  DataModule2.Table12.Open;
  DataModule2.Table12.IndexName := '';
  DataModule2.Table12.First;
  if Trim(name) <> '' then
  begin
    if not DataModule2.Table12.FindKey([name]) then
    begin
      DataModule2.Table12.Append;
      DataModule2.Table12Name.AsString := name;
      DataModule2.Table12.Post;
    end;
  end;
  { If the record receives a new number, the number is removed from the
    idle numbers table. }
  if DataModule2.Table4.FindKey([DataModule2.Table1Nummer.AsInteger]) then
    DataModule2.Table4.Delete;
end;

procedure TForm1.DBEdit32Exit(Sender: TObject);
begin
  { The new entry is written into the list of the occupations. }
  DataModule2.Table35.IndexName := 'ber';
  if Trim(DBEdit32.Text) <> '' then
    if not DataModule2.Table35.FindKey([DBEdit32.Text]) then
    begin
      DataModule2.Table35.Append;
      DataModule2.Table35Occ.AsString := DBEdit32.Text;
      DataModule2.Table35.Post;
    end;
end;


procedure TForm1.TabSheet4Show(Sender: TObject);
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
  DataModule2.Table35.IndexName := 'ber';
  if Trim(DBEdit3.Text) <> '' then
    if not DataModule2.Table35.FindKey([DBEdit3.Text]) then
    begin
      DataModule2.Table35.Append;
      DataModule2.Table35Occ.AsString := DBEdit3.Text;
      DataModule2.Table35.Post;
    end;
end;


procedure TForm1.GebDatumTaufdatum1Click(Sender: TObject);
var
  s: AnsiString;
begin
  //006180D8: Tauforte "Arzbach" bzw. "Wackersberg" in "Bad Toelz"
  //umschreiben (Tisch der ganzen Datenbank).
  DataModule2.Table1.Open;
  DataModule2.Table1.First;
  Screen.Cursor := crHourGlass;
  DataModule2.Table1.DisableControls;
  while not DataModule2.Table1.EOF do
  begin
    if (Trim(DataModule2.Table1Taufort.AsString) = 'Arzbach') or
       (Trim(DataModule2.Table1Taufort.AsString) = 'Wackersberg') then
    begin
      DataModule2.Table1.Edit;
      DataModule2.Table1Taufort.AsString := 'T' + #$F6 + 'lz';
      DataModule2.Table1.Post;
    end;
    DataModule2.Table1.Next;
  end;
  DataModule2.Table1.EnableControls;
  Screen.Cursor := crDefault;
end;

procedure TForm1.DBComboBox1Exit(Sender: TObject);
begin
  { The kind of the relation is written into the field of the marriage. }
  if Pos('heschl', DataModule2.Table5Verbind.AsString) > 0 then
  begin
    DataModule2.Table5.Edit;
    DataModule2.Table5Verbind.AsString := 'Eheschliessung';
    DataModule2.Table5.Post;
  end;
  if Pos('dere Bez', DataModule2.Table5Verbind.AsString) > 0 then
  begin
    DataModule2.Table5.Edit;
    DataModule2.Table5Verbind.AsString := 'andere Beziehung';
    DataModule2.Table5.Post;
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
  TextFrame.BindeDaten(DataModule2.Table1);
  DBMemo1 := TextFrame.dbmKommentar; { Offset-Alias fuer Reports und Export }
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
  SucheFrame.BindeDaten(DataModule2.Table9);
  SucheFrame.SetzeSuchAktionen(Self);
  DBGrid2 := SucheFrame.grdSuchtreffer; //488 (adresskompatibler Alias)
end;

procedure TForm1.SuchtrefferAuswaehlen;
begin
  { Der BDE-Handler ignoriert Sender; den Offset-Alias weitergeben, damit
    der historische Eintrittspunkt erhalten bleibt. }
  DBGrid2DblClick(DBGrid2);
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

function TForm1.SammleEheZeilen: TEheZeilen;
var
  i, j: Integer;
begin
  { Rohzeilen des Verbindungs-Gitters, Spalten 0..5. Das VM verwirft
    Spalte 0 und meldet die Zielzeilen an den View. }
  SetLength(Result, StringGrid1.RowCount);
  for i := 0 to StringGrid1.RowCount - 1 do
    for j := 0 to 5 do
      Result[i].Spalte[j] := StringGrid1.Cells[j, i];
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
    eaOrtExit, eaHeiratsortExit: ComboBox20Exit(ComboBox20);
    eaStandesamtortExit: ComboBox20Exit(ComboBox21);
    eaScheidungsortExit: ComboBox20Exit(ComboBox22);
    eaQuelleExit, eaHeiratsquelleExit: ComboBox11Exit(ComboBox23);
    eaStandesamtsquelleExit: ComboBox11Exit(ComboBox24);
    eaScheidungsquelleExit: ComboBox11Exit(ComboBox25);
  end;
end;

procedure TForm1.VerdrahtePersonenFrames;
begin
  { Die Frames besitzen die Controls. Alte Handler (auch mit Sender-/Key-
    Auswertung) und Popup-Menues bleiben direkt am Hauptformular. }
  Label5 := BearbeitenFrame.Label5;
  Label6 := BearbeitenFrame.Label6;
  Label7 := BearbeitenFrame.Label7;
  Label8 := BearbeitenFrame.Label8;
  Label11 := BearbeitenFrame.Label11;
  Label12 := BearbeitenFrame.Label12;
  Label18 := BearbeitenFrame.Label18;
  Label19 := BearbeitenFrame.Label19;
  Label20 := BearbeitenFrame.Label20;
  Label22 := BearbeitenFrame.Label22;
  Label23 := BearbeitenFrame.Label23;
  Label24 := BearbeitenFrame.Label24;
  Label25 := BearbeitenFrame.Label25;
  Image1 := BearbeitenFrame.Image1;
  Label3 := BearbeitenFrame.Label3;
  Label10 := BearbeitenFrame.Label10;
  Label79 := BearbeitenFrame.Label79;
  DBText1 := BearbeitenFrame.DBText1;
  Label81 := BearbeitenFrame.Label81;
  Edit7 := BearbeitenFrame.Edit7;
  FileListBox2 := BearbeitenFrame.FileListBox2;
  FileListBox1 := BearbeitenFrame.FileListBox1;
  Memo1 := BearbeitenFrame.Memo1;
  DBNavigator1 := BearbeitenFrame.DBNavigator1;
  DBEdit2 := BearbeitenFrame.DBEdit2;
  DBEdit3 := BearbeitenFrame.DBEdit3;
  StringGrid1 := BearbeitenFrame.StringGrid1;
  StringGrid2 := BearbeitenFrame.StringGrid2;
  DBEdit5 := BearbeitenFrame.DBEdit5;
  Edit1 := BearbeitenFrame.Edit1;
  Edit2 := BearbeitenFrame.Edit2;
  DBEdit7 := BearbeitenFrame.DBEdit7;
  DBEdit8 := BearbeitenFrame.DBEdit8;
  DBEdit9 := BearbeitenFrame.DBEdit9;
  DBEdit10 := BearbeitenFrame.DBEdit10;
  DBEdit12 := BearbeitenFrame.DBEdit12;
  DBEdit13 := BearbeitenFrame.DBEdit13;
  DBEdit14 := BearbeitenFrame.DBEdit14;
  DBEdit16 := BearbeitenFrame.DBEdit16;
  DBEdit17 := BearbeitenFrame.DBEdit17;
  DBEdit18 := BearbeitenFrame.DBEdit18;
  DBEdit20 := BearbeitenFrame.DBEdit20;
  DBEdit21 := BearbeitenFrame.DBEdit21;
  DBEdit22 := BearbeitenFrame.DBEdit22;
  DBCheckBox1 := BearbeitenFrame.DBCheckBox1;
  UpDown1 := BearbeitenFrame.UpDown1;
  DBEdit69 := BearbeitenFrame.DBEdit69;
  DBGrid3 := BearbeitenFrame.DBGrid3;
  DBComboBox3 := BearbeitenFrame.DBComboBox3;
  ComboBox4 := BearbeitenFrame.ComboBox4;
  ComboBox6 := BearbeitenFrame.ComboBox6;
  ComboBox7 := BearbeitenFrame.ComboBox7;
  ComboBox8 := BearbeitenFrame.ComboBox8;
  ComboBox9 := BearbeitenFrame.ComboBox9;
  StringGrid5 := BearbeitenFrame.StringGrid5;
  Edit3 := BearbeitenFrame.Edit3;
  Edit11 := BearbeitenFrame.Edit11;
  Edit12 := BearbeitenFrame.Edit12;
  Edit16 := BearbeitenFrame.Edit16;
  Button1 := BearbeitenFrame.Button1;

  BearbeitenFrame.StringGrid1.PopupMenu := PopupMenu1;
  BearbeitenFrame.StringGrid2.PopupMenu := PopupMenu2;
  BearbeitenFrame.Edit1.PopupMenu := PopupMenu3;
  BearbeitenFrame.Edit2.PopupMenu := PopupMenu4;
  BearbeitenFrame.DBNavigator1.BeforeAction := DBNavigator1BeforeAction;
  BearbeitenFrame.DBNavigator1.OnClick := PersonenNavigatorKlick;
  BearbeitenFrame.DBEdit2.OnExit := DBEdit2Exit;
  BearbeitenFrame.DBEdit3.OnExit := DBEdit3Exit;
  BearbeitenFrame.StringGrid1.OnDblClick := StringGrid1DblClick;
  BearbeitenFrame.StringGrid1.OnRowMoved := StringGrid1RowMoved;
  BearbeitenFrame.StringGrid2.OnDblClick := StringGrid2DblClick;
  BearbeitenFrame.StringGrid2.OnRowMoved := StringGrid2RowMoved;
  BearbeitenFrame.DBEdit5.OnMouseDown := DBEdit5MouseDown;
  BearbeitenFrame.DBEdit6.OnExit := DBEdit6Exit;
  BearbeitenFrame.Edit1.OnDblClick := Edit1DblClick;
  BearbeitenFrame.Edit2.OnDblClick := Edit2DblClick;
  BearbeitenFrame.DBEdit7.OnExit := DBEdit7Exit;
  BearbeitenFrame.DBEdit8.OnChange := DBEdit8Change;
  BearbeitenFrame.DBEdit8.OnExit := DBEdit8Exit;
  BearbeitenFrame.DBEdit9.OnChange := DBEdit9Change;
  BearbeitenFrame.DBEdit9.OnExit := DBEdit9Exit;
  BearbeitenFrame.DBEdit10.OnChange := DBEdit10Change;
  BearbeitenFrame.DBEdit10.OnExit := DBEdit10Exit;
  BearbeitenFrame.DBEdit12.OnExit := DBEdit12Exit;
  BearbeitenFrame.DBEdit13.OnExit := DBEdit13Exit;
  BearbeitenFrame.DBEdit14.OnExit := DBEdit14Exit;
  BearbeitenFrame.DBEdit16.OnExit := DBEdit16Exit;
  BearbeitenFrame.DBEdit17.OnExit := DBEdit17Exit;
  BearbeitenFrame.DBEdit18.OnExit := DBEdit18Exit;
  BearbeitenFrame.DBEdit20.OnExit := DBEdit20Exit;
  BearbeitenFrame.DBEdit21.OnExit := DBEdit21Exit;
  BearbeitenFrame.DBEdit22.OnExit := DBEdit22Exit;
  BearbeitenFrame.DBCheckBox1.OnExit := DBCheckBox1Exit;
  BearbeitenFrame.UpDown1.OnClick := UpDown1Click;
  BearbeitenFrame.DBEdit69.OnChange := DBEdit69Change;
  BearbeitenFrame.DBGrid3.OnDblClick := DBGrid3DblClick;
  BearbeitenFrame.DBGrid3.OnExit := DBGrid3Exit;
  BearbeitenFrame.DBGrid3.OnKeyDown := DBGrid3KeyDown;
  BearbeitenFrame.DBComboBox3.OnChange := DBComboBox3Change;
  BearbeitenFrame.DBComboBox3.OnExit := DBComboBox3Exit;
  BearbeitenFrame.ComboBox4.OnDblClick := ComboBox4DblClick;
  BearbeitenFrame.ComboBox4.OnExit := ComboBox4Exit;
  BearbeitenFrame.ComboBox6.OnExit := ComboBox4Exit;
  BearbeitenFrame.ComboBox7.OnExit := ComboBox4Exit;
  BearbeitenFrame.ComboBox8.OnExit := ComboBox4Exit;
  BearbeitenFrame.ComboBox9.OnExit := ComboBox4Exit;
  BearbeitenFrame.StringGrid5.OnDblClick := StringGrid5DblClick;
  BearbeitenFrame.StringGrid5.OnKeyDown := StringGrid5KeyDown;
  BearbeitenFrame.StringGrid5.OnMouseDown := StringGrid5MouseDown;
  BearbeitenFrame.Button1.OnClick := Button1Click;

  DetailsFrame.SetzePersonenEntwurfAktionen(Self);
  Label35 := DetailsFrame.Label35;
  Label44 := DetailsFrame.Label44;
  Label45 := DetailsFrame.Label45;
  Label46 := DetailsFrame.Label46;
  Label47 := DetailsFrame.Label47;
  Label49 := DetailsFrame.Label49;
  Label48 := DetailsFrame.Label48;
  DBText2 := DetailsFrame.DBText2;
  DBEdit57 := DetailsFrame.DBEdit57;
  DBEdit56 := DetailsFrame.DBEdit56;
  DBEdit55 := DetailsFrame.DBEdit55;
  DBEdit52 := DetailsFrame.DBEdit52;
  DBEdit51 := DetailsFrame.DBEdit51;
  DBEdit50 := DetailsFrame.DBEdit50;
  DBEdit49 := DetailsFrame.DBEdit49;
  DBEdit48 := DetailsFrame.DBEdit48;
  DBEdit47 := DetailsFrame.DBEdit47;
  DBEdit44 := DetailsFrame.DBEdit44;
  DBEdit43 := DetailsFrame.DBEdit43;
  DBEdit42 := DetailsFrame.DBEdit42;
  DBEdit40 := DetailsFrame.DBEdit40;
  DBComboBox7 := DetailsFrame.DBComboBox7;
  Edit4 := DetailsFrame.Edit4;
  Edit5 := DetailsFrame.Edit5;
  Edit6 := DetailsFrame.Edit6;
  Edit30 := DetailsFrame.Edit30;
  Edit10 := DetailsFrame.Edit10;
  Edit9 := DetailsFrame.Edit9;
  Edit8 := DetailsFrame.Edit8;
  Edit31 := DetailsFrame.Edit31;
  Edit13 := DetailsFrame.Edit13;
  Edit14 := DetailsFrame.Edit14;
  Edit15 := DetailsFrame.Edit15;
  Panel1 := DetailsFrame.Panel1;
  Label64 := DetailsFrame.Label64;
  ComboBox5 := DetailsFrame.ComboBox5;
  DBEdit32 := DetailsFrame.DBEdit32;
  DBEdit33 := DetailsFrame.DBEdit33;
  ComboBox1 := DetailsFrame.ComboBox1;
  ComboBox2 := DetailsFrame.ComboBox2;
  ComboBox3 := DetailsFrame.ComboBox3;
  ComboBox10 := DetailsFrame.ComboBox10;
  ComboBox11 := DetailsFrame.ComboBox11;
  ComboBox12 := DetailsFrame.ComboBox12;
  ComboBox13 := DetailsFrame.ComboBox13;
  ComboBox14 := DetailsFrame.ComboBox14;
  ComboBox15 := DetailsFrame.ComboBox15;
  ComboBox16 := DetailsFrame.ComboBox16;
  ComboBox17 := DetailsFrame.ComboBox17;
  ComboBox18 := DetailsFrame.ComboBox18;
  ComboBox19 := DetailsFrame.ComboBox19;
  DBEdit19 := DetailsFrame.DBEdit19;

  DetailsFrame.DBEdit55.OnExit := DBEdit55Exit;
  DetailsFrame.DBEdit52.OnExit := DBEdit52Exit;
  DetailsFrame.DBEdit47.OnExit := DBEdit47Exit;
  DetailsFrame.DBEdit44.OnExit := DBEdit44Exit;
  DetailsFrame.DBEdit40.OnExit := DBEdit40Exit;
  DetailsFrame.DBComboBox7.OnExit := DBComboBox7Exit;
  DetailsFrame.Edit6.OnExit := Edit6Exit;
  DetailsFrame.Edit10.OnExit := Edit10Exit;
  DetailsFrame.Edit13.OnExit := Edit13Exit;
  DetailsFrame.ComboBox5.OnChange := ComboBox5Change;
  DetailsFrame.ComboBox5.OnExit := ComboBox5Exit;
  DetailsFrame.DBEdit32.OnExit := DBEdit32Exit;
  DetailsFrame.DBEdit33.OnExit := DBEdit33Exit;
  DetailsFrame.ComboBox1.OnExit := ComboBox20Exit;
  DetailsFrame.ComboBox1.OnKeyPress := ComboBox1KeyPress;
  DetailsFrame.ComboBox2.OnExit := ComboBox20Exit;
  DetailsFrame.ComboBox2.OnKeyPress := ComboBox2KeyPress;
  DetailsFrame.ComboBox3.OnExit := ComboBox20Exit;
  DetailsFrame.ComboBox3.OnKeyPress := ComboBox3KeyPress;
  DetailsFrame.ComboBox10.OnExit := ComboBox4Exit;
  DetailsFrame.ComboBox11.OnExit := ComboBox11Exit;
  DetailsFrame.ComboBox12.OnExit := ComboBox11Exit;
  DetailsFrame.ComboBox13.OnExit := ComboBox11Exit;
  DetailsFrame.ComboBox14.OnExit := ComboBox11Exit;
  DetailsFrame.ComboBox15.OnExit := ComboBox11Exit;
  DetailsFrame.ComboBox16.OnExit := ComboBox4Exit;
  DetailsFrame.ComboBox17.OnExit := ComboBox4Exit;
  DetailsFrame.ComboBox18.OnExit := ComboBox4Exit;
  DetailsFrame.ComboBox19.OnExit := ComboBox4Exit;
  DetailsFrame.DBEdit19.OnExit := DBEdit32Exit;

  BearbeitenFrame.BindePersonenDaten(DataModule2.Table1);
  DetailsFrame.BindePersonenDaten(DataModule2.Table1);
end;

procedure TForm1.PersonenNavigatorKlick(Sender: TObject; Button: TNavigateBtn);
begin
  { Der VCL-Navigator liefert die Taste mit; der Legacy-Handler ignoriert sie. }
  DBNavigator1Click(Sender);
end;

procedure TForm1.VerdrahteEheFrame;
begin
  { Adresskompatible Aliase fuer die verbleibenden Legacy-Handler. }
  StringGrid3 := EheFrame.grdPartner;
  Label67 := EheFrame.Label67;
  Label69 := EheFrame.Label69;
  Label70 := EheFrame.Label70;
  Label71 := EheFrame.Label71;
  DBEdit35 := EheFrame.DBEdit35;
  DBEdit36 := EheFrame.DBEdit36;
  DBEdit37 := EheFrame.DBEdit37;
  DBEdit38 := EheFrame.DBEdit38;
  DBEdit39 := EheFrame.DBEdit39;
  DBEdit41 := EheFrame.DBEdit41;
  DBEdit45 := EheFrame.DBEdit45;
  DBEdit46 := EheFrame.DBEdit46;
  DBEdit61 := EheFrame.DBEdit61;
  DBEdit62 := EheFrame.DBEdit62;
  DBEdit63 := EheFrame.DBEdit63;
  DBComboBox1 := EheFrame.DBComboBox1;
  ComboBox20 := EheFrame.ComboBox20;
  ComboBox21 := EheFrame.ComboBox21;
  ComboBox22 := EheFrame.ComboBox22;
  ComboBox23 := EheFrame.ComboBox23;
  ComboBox24 := EheFrame.ComboBox24;
  ComboBox25 := EheFrame.ComboBox25;

  VerdrahteEheSignale(Self, EheFrame);
  { Der Frame ist jetzt in TabSheet4 eingebettet und hat ein Parent-Fenster. }
  EheFrame.SetzeVerbindungsEintraege;

  EheFrame.BindeDaten(DataModule2.Table5);
end;

procedure TForm1.VerdrahteAdresseFrame;
begin
  AdresseFrame.SetzeAdresseAktionen(Self);
  AdresseFrame.BindeDaten(DataModule2.Table1);
  DBEdit1 := AdresseFrame.dbeTelefon;         //7FC (adresskompatibler Alias)
  ComboBox26 := AdresseFrame.cmbAdressort;    //8AC (adresskompatibler Alias)
end;

procedure TForm1.AdressortVerlassen;
begin
  { Der gemeinsame Legacy-Handler unterscheidet seine Felder per Sender. }
  ComboBox4Exit(ComboBox26);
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

procedure TForm1.PopupMenu2Popup(Sender: TObject);
begin
  { The entries of the menu are only enabled when a person is worked on
    and a person is marked in the list of the children. }
  PopupMenu2.Items[0].Enabled := False;
  PopupMenu2.Items[1].Enabled := False;
  if DataModule2.Table1Nummer.AsInteger > 0 then
  begin
    PopupMenu2.Items[0].Enabled := True;
    PopupMenu2.Items[1].Enabled := False;
    if Trim(StringGrid2.Cells[1, 0]) <> '' then
      PopupMenu2.Items[1].Enabled := True;
  end;
end;

procedure TForm1.DBComboBox7Exit(Sender: TObject);
begin
  { The religion is taken over into the record of the person. }
  if DBComboBox7.Text <> '' then
    DataModule2.Table1Religion.AsString := DBComboBox7.Text;
end;


procedure TForm1.ComboBox5Exit(Sender: TObject);
var
  s: AnsiString;
begin
  //006183B8: Relationsart des Textes normalisieren.
  s := ComboBox5.Text;
  if Pos('heschl', s) > 0 then
    ComboBox5.Text := 'Eheschliessung';
  s := ComboBox5.Text;
  if Pos('dere Bez', s) > 0 then
    ComboBox5.Text := 'andere Beziehung';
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

  SaveDialog1.DefaultExt := 'txt';
  SaveDialog1.Filter := 'Text-Dateien (*.txt)|*.txt';
  { The original writes the value 2 into the options; in the VCL of the
    original that was ofCreateNone, in Delphi 9 it is ofHideReadOnly. }
  SaveDialog1.Options := [ofHideReadOnly];
  SaveDialog1.FileName := art + '.txt';
  if SaveDialog1.Execute then
  begin
    AssignFile(f, SaveDialog1.FileName);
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
    Image1.Picture.LoadFromFile(AAnzeigeDatei);
    Image1.Refresh;
  end;
end;

procedure TForm1.TabSheet9Show(Sender: TObject);
begin
  { 00615FD8: der Host meldet die Rohdaten; VM und View rendern die Galerie.
    Schritt 7: keine direkte Callback-Zuweisung und kein direkter Aufruf
    mehr auf den Frame - die Verdrahtung steht in FormCreate. }
  MeldeGalerieKontext(DatenVerzeichnis,
    DataModule2.Table1Nummer.AsInteger, DataModule2.Table1Name.AsString,
    DataModule2.Table1Vornamen.AsString);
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
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  //00611874-006118A1: die Nummern der Startperson und ihrer
  //beiden Eltern aus Table1 (534/538/53C) merken.
  startNummer := DataModule2.Table1Nummer.AsInteger;      //[ebp-8]
  vaterNummer := DataModule2.Table1Vater.AsInteger;  //[ebp-14]
  mutterNummer := DataModule2.Table1Mutter.AsInteger;//[ebp-1C]
  vaterKette := '';                                  //006118A4
  mutterKette := '';                                  //006118AC
  textPuffer := '';                                     //006118B4
  //006118BC-0061193A: alle vorhandenen Zeilen und die ersten
  //fuenf Spalten von StringGrid5 leeren.
  for zeile := 0 to StringGrid5.RowCount - 1 do
  begin
    StringGrid5.Cells[0, zeile] := '';              //006118DF
    StringGrid5.Cells[1, zeile] := '';              //006118F3
    StringGrid5.Cells[2, zeile] := '';              //00611907
    StringGrid5.Cells[3, zeile] := '';              //0061191B
    StringGrid5.Cells[4, zeile] := '';              //0061192F
  end;
  StringGrid5.RowCount := 2;                      //00611945
  //0061194A-00611952: Table9 oeffnen.
  DataModule2.Table9.Open;
  //00611957-006119B2: Vater-Nummer in Table9 nachschlagen und
  //dessen eigene Eltern (878/87C) merken.
  if vaterNummer > 0 then
  begin
    DataModule2.Table9.IndexName := '';           //00611967
    DataModule2.Table9.First;                     //00611974
    DataModule2.Table9.FindKey([vaterNummer]);        //00611990
    vatersVater := DataModule2.Table9Vater.AsInteger;  //006119A2
    vatersMutter := DataModule2.Table9Mutter.AsInteger;//006119B2
  end;
  //006119B5-00611A10: dasselbe fuer die Mutter-Nummer -> [ebp-30]/[-34].
  if mutterNummer > 0 then
  begin
    DataModule2.Table9.IndexName := '';           //006119C5
    DataModule2.Table9.First;                     //006119D2
    DataModule2.Table9.FindKey([mutterNummer]);       //006119EE
    muttersVater := DataModule2.Table9Vater.AsInteger;  //00611A00
    muttersMutter := DataModule2.Table9Mutter.AsInteger;//00611A10
  end;
  //00611A13-00611B5F: Index 'vat' - alle Saetze suchen, deren
  //Vater vatersVater ist. Die Nummern der Maenner kommen mit '*' an
  //vaterKette (vaterKette = ... + zahl6(Nummer) + '*'), die der Frauen
  //an mutterKette. Die Startperson selbst (vaterNummer) wird ausgelassen.
  DataModule2.Table9.IndexName := 'vat';          //00611A20
  DataModule2.Table9.First;                       //00611A2D
  if (vatersVater > 0) and DataModule2.Table9.FindKey([vatersVater]) then //00611A53
  begin
    while DataModule2.Table9Vater.AsInteger = vatersVater do //00611B49
    begin
      if DataModule2.Table9Nummer.AsInteger <> vaterNummer then //00611A75
      begin
        textPuffer := UpperCase(DataModule2.Table9Geschlecht.AsString); //00611A91
        if textPuffer = 'M' then
          vaterKette := vaterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*' //00611ACD (@LStrCatN 3)
        else if textPuffer = 'W' then
          mutterKette := mutterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00611B26 (@LStrCatN 3)
      end;
      DataModule2.Table9.Next;                    //00611B33
      if DataModule2.Table9.Eof then
        Break;                                    //00611B47
    end;
  end;
  //00611B5F-00611D44: Index 'mut' - analog ueber die Mutter der
  //Startperson. Hier prueft das Original vor dem Anhaengen, ob
  //'zahl6(Nummer)+*' schon in der jeweiligen Kette steht
  //(@LStrPos 00611C28/00611CD4); der erste Durchlauf oben tut
  //das nicht (asymmetrischer Quirk).
  DataModule2.Table9.IndexName := 'mut';          //00611B6C
  DataModule2.Table9.First;                       //00611B79
  if (vatersMutter > 0) and DataModule2.Table9.FindKey([vatersMutter]) then //00611B9F
  begin
    while DataModule2.Table9Mutter.AsInteger = vatersMutter do //00611D2E
    begin
      if DataModule2.Table9Nummer.AsInteger <> vaterNummer then //00611BC1
      begin
        textPuffer := UpperCase(DataModule2.Table9Geschlecht.AsString); //00611BE3
        if textPuffer = 'M' then
        begin
          suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00611C1A (@LStrCat)
          if Pos(suchSchluessel, vaterKette) = 0 then             //00611C28 (@LStrPos)
            vaterKette := vaterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00611C63
        end
        else if textPuffer = 'W' then
        begin
          suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00611CC6
          if Pos(suchSchluessel, mutterKette) = 0 then             //00611CD4
            mutterKette := mutterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00611D0B
        end;
      end;
      DataModule2.Table9.Next;                    //00611D18
      if DataModule2.Table9.Eof then
        Break;                                    //00611D2C
    end;
  end;
  //00611D44-00611F2F: Index 'vat' ueber muttersVater (=[ebp-30]) -
  //die Eltern des Vaters der Startperson. Nummer = mutterNummer
  //wird ausgelassen, alle anderen Eintraege mit Pos-Duplikatpruefung.
  DataModule2.Table9.IndexName := 'vat';          //00611D51
  DataModule2.Table9.First;                       //00611D5E
  if (muttersVater > 0) and DataModule2.Table9.FindKey([muttersVater]) then //00611D84
  begin
    while DataModule2.Table9Vater.AsInteger = muttersVater do //00611F19
    begin
      if DataModule2.Table9Nummer.AsInteger <> mutterNummer then //00611DA6
      begin
        textPuffer := UpperCase(DataModule2.Table9Geschlecht.AsString); //00611DCB
        if textPuffer = 'M' then
        begin
          suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00611E05
          if Pos(suchSchluessel, vaterKette) = 0 then             //00611E13
            vaterKette := vaterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00611E4E
        end
        else if textPuffer = 'W' then
        begin
          suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00611EB1
          if Pos(suchSchluessel, mutterKette) = 0 then             //00611EBF
            mutterKette := mutterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00611EF6
        end;
      end;
      DataModule2.Table9.Next;                    //00611EF3
      if DataModule2.Table9.Eof then
        Break;                                    //00611F17
    end;
  end;
  //00611F2F-0061211A: Index 'mut' ueber muttersMutter (=[ebp-34]) -
  //dasselbe fuer die Eltern der Mutter der Startperson.
  DataModule2.Table9.IndexName := 'mut';          //00611F3C
  DataModule2.Table9.First;                       //00611F49
  if (muttersMutter > 0) and DataModule2.Table9.FindKey([muttersMutter]) then //00611F6F
  begin
    while DataModule2.Table9Mutter.AsInteger = muttersMutter do //00612104
    begin
      if DataModule2.Table9Nummer.AsInteger <> mutterNummer then //00611F91
      begin
        textPuffer := UpperCase(DataModule2.Table9Geschlecht.AsString); //00611FB6
        if textPuffer = 'M' then
        begin
          suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00611FF0
          if Pos(suchSchluessel, vaterKette) = 0 then             //00611FFE
            vaterKette := vaterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00612039
        end
        else if textPuffer = 'W' then
        begin
          suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0061209C
          if Pos(suchSchluessel, mutterKette) = 0 then             //006120AA
            mutterKette := mutterKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //006120E1
        end;
      end;
      DataModule2.Table9.Next;                    //006120EE
      if DataModule2.Table9.Eof then
        Break;                                    //00612102
    end;
  end;
  //0061211A-00612152: Index zuruecksetzen und die Startperson
  //(ihre Nummer steht noch in [ebp-8]) erneut suchen.
  DataModule2.Table9.IndexName := '';             //00612124
  DataModule2.Table9.FindKey([startNummer]);               //00612140
  StringGrid5.Visible := True;                    //00612147 (dl=1)
  //00612152-006121E0: Kopfzeile 0: Nummer, 'Base(n) von ' + Name +
  //' ' + Vorname (@LStrCatN 4).
  StringGrid5.Cells[0, 0] :=
    IntToStr(DataModule2.Table9Nummer.AsInteger); //0061217B
  StringGrid5.Cells[1, 0] := 'Base(n) von ' +
    DataModule2.Table9Name.AsString + ' ' +
    DataModule2.Table9Vornamen.AsString;          //006121E0
  //006121E5-006122C0: Geburtsjahr als '* ', sonst Taufjahr als '~ '
  //in Spalte 2.
  if Trim(DataModule2.Table9Gebjahr.AsString) <> '' then
    StringGrid5.Cells[2, 0] := '* ' +
      DataModule2.Table9Gebjahr.AsString          //0061224F (@LStrCat3)
  else if Trim(DataModule2.Table9Taufjahr.AsString) <> '' then
    StringGrid5.Cells[2, 0] := '~ ' +
      DataModule2.Table9Taufjahr.AsString;        //006122C0 (@LStrCat3)
  //006122C5-0061232F: Sterbejahr als '+ ' in Spalte 3.
  if Trim(DataModule2.Table9Stjahr.AsString) <> '' then
    StringGrid5.Cells[3, 0] := '+ ' +
      DataModule2.Table9Stjahr.AsString;          //0061232F (@LStrCat3)
  //00612334-00612378: eine Leerzeile anlegen, Beschriftung
  //'Tante(n):' in Spalte 1, ausgabeZeile zeigt auf die naechste Zeile.
  StringGrid5.RowCount := StringGrid5.RowCount + 1;  //00612341
  StringGrid5.Cells[1, StringGrid5.RowCount - 1] := 'Tante(n):'; //0061235D
  ausgabeZeile := StringGrid5.RowCount;                    //00612368 (EDI)
  DataModule2.Table9.IndexName := '';                //00612378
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
    DataModule2.Table9.FindKey([kettenNummer]);          //00612425
    //0061245E-00612653: weibliche Verwandte als eigene Zeile.
    if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'W' then
    begin
      StringGrid5.RowCount := StringGrid5.RowCount + 1; //00612471
      StringGrid5.Cells[0, ausgabeZeile] :=
        IntToStr(DataModule2.Table9Nummer.AsInteger); //0061249F
      StringGrid5.Cells[1, ausgabeZeile] :=
        DataModule2.Table9Name.AsString + ' ' +
        DataModule2.Table9Vornamen.AsString;         //006124FF
      if Trim(DataModule2.Table9Gebjahr.AsString) <> '' then
        StringGrid5.Cells[2, ausgabeZeile] := '* ' +
          DataModule2.Table9Gebjahr.AsString          //0061256E
      else if Trim(DataModule2.Table9Taufjahr.AsString) <> '' then
        StringGrid5.Cells[2, ausgabeZeile] := '~ ' +
          DataModule2.Table9Taufjahr.AsString;        //006125DF
      if Trim(DataModule2.Table9Stjahr.AsString) <> '' then
        StringGrid5.Cells[3, ausgabeZeile] := '+ ' +
          DataModule2.Table9Stjahr.AsString;          //0061264E
      Inc(ausgabeZeile);                                   //00612653
    end;
    //00612654-0061295D: ist der Ketteneintrag maennlich, werden
    //dessen Ehepartner aus Table10 (Index 'num') als weitere Zeilen
    //ausgegeben. Vor dem FindKey auf Table9 wird die Position des
    //Onkels gemerkt (vtbl+150) und nach jeder Partnerzeile wieder
    //hergestellt (vtbl+1A0 GotoBookmark) - sonst verliese die
    //Schleifenbedingung ihren Bezugswert.
    DataModule2.Table10.IndexName := 'num';       //00612661
    if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'M' then
    begin
      if DataModule2.Table10.FindKey([DataModule2.Table9Nummer.AsInteger]) then //006126C1
      begin
        buchMarke := TBookmark(PChar(DataModule2.Table9.Bookmark)); //006126DD
        while DataModule2.Table10Nummer.AsInteger =
              DataModule2.Table9Nummer.AsInteger do           //0061292D
        begin
          DataModule2.Table9.FindKey([DataModule2.Table10Epnum.AsInteger]); //00612707
          StringGrid5.RowCount := StringGrid5.RowCount + 1;  //00612719
          StringGrid5.Cells[0, ausgabeZeile] :=
            IntToStr(DataModule2.Table9Nummer.AsInteger);    //00612747
          StringGrid5.Cells[1, ausgabeZeile] :=
            DataModule2.Table9Name.AsString + ' ' +
            DataModule2.Table9Vornamen.AsString;             //006127A7
          if Trim(DataModule2.Table9Gebjahr.AsString) <> '' then
            StringGrid5.Cells[2, ausgabeZeile] := '* ' +
              DataModule2.Table9Gebjahr.AsString              //00612816
          else if Trim(DataModule2.Table9Taufjahr.AsString) <> '' then
            StringGrid5.Cells[2, ausgabeZeile] := '~ ' +
              DataModule2.Table9Taufjahr.AsString;            //00612887
          if Trim(DataModule2.Table9Stjahr.AsString) <> '' then
            StringGrid5.Cells[3, ausgabeZeile] := '+ ' +
              DataModule2.Table9Stjahr.AsString;              //006128F6
          Inc(ausgabeZeile);                                       //006128FB
          DataModule2.Table10.Next;                          //006128FC
          if DataModule2.Table10.Eof then
            Break;                                           //00612918
          DataModule2.Table9.GotoBookmark(buchMarke);              //00612927
        end;
      end;
    end;
  end;
  //0061295D-00612D74: Onkel-Kette onkelKette aufbauen. Zuerst alle
  //Saetze mit Vater = vaterNummer (Index 'vat'); die Nummer der
  //Startperson selbst wird ausgelassen.
  DataModule2.Table9.IndexName := 'vat';         //00612CBD
  DataModule2.Table9.First;                      //00612CCA
  onkelKette := '';                                  //00612CD2
  if vaterNummer > 0 then
  begin
    DataModule2.Table9.FindKey([vaterNummer]);       //00612CF8 (ohne Treffertest)
    while DataModule2.Table9Vater.AsInteger = vaterNummer do //00612D62
    begin
      if DataModule2.Table9Nummer.AsInteger <> startNummer then
        onkelKette := onkelKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00612D3F
      DataModule2.Table9.Next;                   //00612D4C
      if DataModule2.Table9.Eof then
        Break;                                   //00612D60
    end;
  end;
  //00612D74-00612ED4: die Partner des Vaters aus Table10 ('num')
  //durchlaufen und deren Kinder (Index 'mut' von Table9) mit
  //Vater = Epnum zur Onkel-Kette hinzufuegen. Epnum = mutterNummer
  //wird ausgelassen (die leibliche Mutter).
  DataModule2.Table10.Open;                      //00612D37
  DataModule2.Table10.IndexName := 'num';        //00612D8E
  if DataModule2.Table10.FindKey([vaterNummer]) then //00612DAA
  begin
    while DataModule2.Table10Nummer.AsInteger = vaterNummer do //00612EBE
    begin
      if DataModule2.Table10Epnum.AsInteger <> mutterNummer then //00612DCC
      begin
        DataModule2.Table9.IndexName := 'mut';    //00612DDF
        DataModule2.Table9.First;                 //00612DEC
        DataModule2.Table9.FindKey([DataModule2.Table10Epnum.AsInteger]); //00612E12
        while DataModule2.Table9Vater.AsInteger =
              DataModule2.Table10Epnum.AsInteger do          //00612E7C
        begin
          if DataModule2.Table9Nummer.AsInteger <> startNummer then
            onkelKette := onkelKette + zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00612E59
          DataModule2.Table9.Next;                //00612E66
          if DataModule2.Table9.Eof then
            Break;                                //00612E7A
        end;
      end;
      DataModule2.Table10.Next;                  //00612EA8
      if DataModule2.Table10.Eof then
        Break;                                    //00612EBC
    end;
  end;
  //00612ED4-0061320D: alle Partner der Startperson aus Table10
  //('num'). Zu jedem Partner werden dessen Vater- und
  //Mutter-Vorfahren in onkelKette gesammelt, mit Pos-Duplikatpruefung.
  DataModule2.Table10.IndexName := 'num';        //00612EE1
  DataModule2.Table10.First;                     //00612EEE
  if DataModule2.Table10.FindKey([startNummer]) then      //00612F0A
  begin
    while DataModule2.Table10Nummer.AsInteger = startNummer do //006131F7
    begin
      if DataModule2.Table10Epnum.AsInteger > 0 then //00612F2B
      begin
        partnerNummer2 := DataModule2.Table10Epnum.AsInteger; //00612F3E
        DataModule2.Table9.IndexName := '';        //00612F4B
        DataModule2.Table9.First;                  //00612F58
        DataModule2.Table9.FindKey([partnerNummer2]);  //00612F7E
        //Vater-Seite des Partners: Index 'vat', Schleife ueber
        //Vater = Table9Vater(Partner), ohne den Partner selbst.
        if DataModule2.Table9Vater.AsInteger > 0 then //00612F92
        begin
          zeile := DataModule2.Table9Vater.AsInteger; //00612FA5 (EDI)
          DataModule2.Table9.IndexName := 'vat';   //00612FB4
          DataModule2.Table9.First;                //00612FC1
          DataModule2.Table9.FindKey([zeile]);       //00612FDA
          while DataModule2.Table9Vater.AsInteger = zeile do //00613081
          begin
            if DataModule2.Table9Nummer.AsInteger <> partnerNummer2 then //00612FF4
            begin
              suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00613019
              if Pos(suchSchluessel, onkelKette) = 0 then         //00613027
                onkelKette := onkelKette + suchSchluessel;            //0061305E
            end;
            DataModule2.Table9.Next;               //0061306B
            if DataModule2.Table9.Eof then
              Break;                                //0061307F
          end;
        end;
        //Mutter-Seite des Partners: Index 'mut', aber die
        //Schleifenbedingung vergleicht weiterhin das Vater-Feld
        //(878) mit der gemerkten Mutter (EDI) - Quirk des
        //Originals (006131C4). Auch der Partner-Ausschluss fehlt
        //hier (nur die Pos-Pruefung).
        DataModule2.Table9.IndexName := '';        //006130A0
        DataModule2.Table9.First;                  //006130AD
        DataModule2.Table9.FindKey([partnerNummer2]);  //006130D3
        if DataModule2.Table9Mutter.AsInteger > 0 then //006130E7
        begin
          zeile := DataModule2.Table9Mutter.AsInteger; //006130FA
          DataModule2.Table9.IndexName := 'mut';   //00613109
          DataModule2.Table9.First;                //00613116
          DataModule2.Table9.FindKey([zeile]);       //0061312F
          while DataModule2.Table9Vater.AsInteger = zeile do //006131C4
          begin
            suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //0061315C
            if Pos(suchSchluessel, onkelKette) = 0 then           //0061316A
              onkelKette := onkelKette + suchSchluessel;              //006131A1
            DataModule2.Table9.Next;               //006131AE
            if DataModule2.Table9.Eof then
              Break;                                //006131C2
          end;
        end;
      end;
      DataModule2.Table10.Next;                   //006131D9
      if DataModule2.Table10.Eof then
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
    DataModule2.Table9.IndexName := '';             //00613271
    for kettenIndex := 1 to kettenZaehler do
    begin
      kettenNummer := StrToInt(Copy(onkelKette, (kettenIndex - 1) * 7 + 1, 6)); //0061329E
      DataModule2.Table9.FindKey([kettenNummer]);        //006132B7
      if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'M' then
      begin
        DataModule2.Table9.IndexName := 'vat';      //00613303
        DataModule2.Table9.First;                   //00613310
        DataModule2.Table9.FindKey([kettenNummer]);      //0061334A
        while DataModule2.Table9Vater.AsInteger = kettenNummer do //006133F5
        begin
          if DataModule2.Table9Nummer.AsInteger <> startNummer then //00613364
          begin
            suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00613389
            if Pos(suchSchluessel, nichtenKette) = 0 then           //00613397
              nichtenKette := nichtenKette + suchSchluessel;              //006133CE
          end;
          DataModule2.Table9.Next;                  //006133DB
          if DataModule2.Table9.Eof then
            Break;                                  //006133EF
        end;
      end
      else if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'W' then
      begin
        DataModule2.Table9.IndexName := 'mut';      //00613483
        DataModule2.Table9.First;                   //00613490
        DataModule2.Table9.FindKey([kettenNummer]);      //006134D4
        while DataModule2.Table9Vater.AsInteger = kettenNummer do //0061357B (878!)
        begin
          if DataModule2.Table9Nummer.AsInteger <> startNummer then //006134EE
          begin
            suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00613513
            if Pos(suchSchluessel, nichtenKette) = 0 then           //00613521
              nichtenKette := nichtenKette + suchSchluessel;              //00613558
          end;
          DataModule2.Table9.Next;                  //00613565
          if DataModule2.Table9.Eof then
            Break;                                  //00613579
        end;
      end;
    end;
  end;
  //006135C9-006138DA: 'Nichte(n):'-Kopf und weibliche Eintraege
  //aus nichtenKette - dieselbe Grid-Zeilenstruktur wie bei den Tanten.
  if Trim(nichtenKette) <> '' then
  begin
    StringGrid5.RowCount := StringGrid5.RowCount + 1;  //006135F3
    StringGrid5.Cells[1, StringGrid5.RowCount - 1] := 'Nichte(n):'; //0061360F
  end;
  ausgabeZeile := StringGrid5.RowCount;                    //0061361A
  DataModule2.Table9.IndexName := '';                //0061362A
  kettenZaehler := Round(Length(nichtenKette) / 7);             //00613649
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(nichtenKette, (kettenIndex - 1) * 7 + 1, 6)); //00613686
    DataModule2.Table9.FindKey([kettenNummer]);           //0061369F
    if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'W' then
    begin
      StringGrid5.RowCount := StringGrid5.RowCount + 1; //006136EB
      StringGrid5.Cells[0, ausgabeZeile] :=
        IntToStr(DataModule2.Table9Nummer.AsInteger); //00613719
      StringGrid5.Cells[1, ausgabeZeile] :=
        DataModule2.Table9Name.AsString + ' ' +
        DataModule2.Table9Vornamen.AsString;          //00613779
      if Trim(DataModule2.Table9Gebjahr.AsString) <> '' then
        StringGrid5.Cells[2, ausgabeZeile] := '* ' +
          DataModule2.Table9Gebjahr.AsString           //006137E8
      else if Trim(DataModule2.Table9Taufjahr.AsString) <> '' then
        StringGrid5.Cells[2, ausgabeZeile] := '~ ' +
          DataModule2.Table9Taufjahr.AsString;         //00613859
      if Trim(DataModule2.Table9Stjahr.AsString) <> '' then
        StringGrid5.Cells[3, ausgabeZeile] := '+ ' +
          DataModule2.Table9Stjahr.AsString;           //006138C8
      Inc(ausgabeZeile);                                    //006138CD
    end;
  end;
  //006138DA-00613A8A: aus der Vater-Kette vaterKette (Index 'vat')
  //alle weiblichen Kinder mit Vater = Kettennummer nach cousinenKette.
  cousinenKette := '';                                    //006138DD
  DataModule2.Table9.IndexName := 'vat';            //006138EF
  DataModule2.Table9.First;                         //006138FC
  kettenZaehler := Round(Length(vaterKette) / 7);           //0061391B
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(vaterKette, (kettenIndex - 1) * 7 + 1, 6)); //00613958
    DataModule2.Table9.FindKey([kettenNummer]);          //00613971
    while DataModule2.Table9Vater.AsInteger = kettenNummer do //00613A3C
    begin
      if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'W' then //006139AF
      begin
        suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //006139D4
        if Pos(suchSchluessel, cousinenKette) = 0 then              //006139E2
          cousinenKette := cousinenKette + suchSchluessel;                //00613A19
      end;
      DataModule2.Table9.Next;                      //00613A26
      if DataModule2.Table9.Eof then
        Break;                                      //00613A3A
    end;
  end;
  //00613A8A-00613C32: dasselbe aus der Mutter-Kette mutterKette
  //(Index 'mut'), hier mit dem Mutter-Feld (87C) als Bedingung.
  DataModule2.Table9.IndexName := 'mut';            //00613A97
  DataModule2.Table9.First;                         //00613AA4
  kettenZaehler := Round(Length(mutterKette) / 7);           //00613AC3
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(mutterKette, (kettenIndex - 1) * 7 + 1, 6)); //00613B00
    DataModule2.Table9.FindKey([kettenNummer]);          //00613B19
    while DataModule2.Table9Mutter.AsInteger = kettenNummer do //00613BE4
    begin
      if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'W' then //00613B57
      begin
        suchSchluessel := zahl6(DataModule2.Table9Nummer.AsInteger) + '*'; //00613B7C
        if Pos(suchSchluessel, cousinenKette) = 0 then              //00613B8A
          cousinenKette := cousinenKette + suchSchluessel;                //00613BC1
      end;
      DataModule2.Table9.Next;                      //00613BCE
      if DataModule2.Table9.Eof then
        Break;                                      //00613BE2
    end;
  end;
  //00613C32-00613F15: 'Cousine(n):'-Kopf und die Grid-Zeilen
  //aus cousinenKette (ohne Geschlechtstest - die Kette enthaelt nur
  //weibliche Eintraege).
  if Trim(cousinenKette) <> '' then
  begin
    StringGrid5.RowCount := StringGrid5.RowCount + 1; //00613C5C
    StringGrid5.Cells[1, StringGrid5.RowCount - 1] := 'Cousine(n):'; //00613C84
  end;
  ausgabeZeile := StringGrid5.RowCount;                    //00613C8F
  DataModule2.Table9.IndexName := '';                //00613C9F
  kettenZaehler := Round(Length(cousinenKette) / 7);            //00613CBE
  for kettenIndex := 1 to kettenZaehler do
  begin
    kettenNummer := StrToInt(Copy(cousinenKette, (kettenIndex - 1) * 7 + 1, 6)); //00613CFB
    DataModule2.Table9.FindKey([kettenNummer]);           //00613D14
    StringGrid5.RowCount := StringGrid5.RowCount + 1; //00613D26
    StringGrid5.Cells[0, ausgabeZeile] :=
      IntToStr(DataModule2.Table9Nummer.AsInteger);  //00613D54
    StringGrid5.Cells[1, ausgabeZeile] :=
      DataModule2.Table9Name.AsString + ' ' +
      DataModule2.Table9Vornamen.AsString;           //00613DB4
    if Trim(DataModule2.Table9Gebjahr.AsString) <> '' then
      StringGrid5.Cells[2, ausgabeZeile] := '* ' +
        DataModule2.Table9Gebjahr.AsString            //00613E23
    else if Trim(DataModule2.Table9Taufjahr.AsString) <> '' then
      StringGrid5.Cells[2, ausgabeZeile] := '~ ' +
        DataModule2.Table9Taufjahr.AsString;          //00613E94
    if Trim(DataModule2.Table9Stjahr.AsString) <> '' then
      StringGrid5.Cells[3, ausgabeZeile] := '+ ' +
        DataModule2.Table9Stjahr.AsString;            //00613F03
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

procedure TForm1.TabSheet2Show(Sender: TObject);
begin
  { The field for the name gets focus; a new-record path may have already
    selected another field in anzeigen. }
  DBEdit2.SetFocus;

end;

procedure TForm1.DBEdit5MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  //006180BC: leerer Koerper (MouseDown-Funktion wird nicht genutzt).
end;

procedure TForm1.DBEdit8Change(Sender: TObject);
begin
  { The method of the original has an empty body. }

end;

procedure TForm1.TabSheet9Exit(Sender: TObject);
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
  leerMarke, aktuelleNummer, doppelNummer, doppelZeilenNr: Integer; //[ebp-20]/[ebp-24]/[-28]/[-2C]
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
  try
    //00607CB0: Registerkarte 2 aktivieren.
    PageControl1.ActivePage := TabSheet2;
    //00607CC7: Nummer der Startperson merken.
    startNummer := DataModule2.Table1Nummer.AsInteger;         //[ebp-30]
    nummerKette := '';                                          //[ebp-4C]/[-58] (Frame ist null-initialisiert)
    //00607CD2-00607D31: Leerlauf-Pruefung nur im Modus 'Vorf'.
    if gModus = 'Vorf' then
    begin
      if (Trim(Edit1.Text) = '') and (Trim(Edit2.Text) = '') then //00607D03/[-25]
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
      begin
        Form19.Caption := 'Parameter f' + #252 + 'r Vorfahrenlisten'; //00607D8C
        Form19.cmbListenart.Items.Clear;
        Form19.cmbListenart.Items.Add('chronologisch');        //00607DAE
        Form19.cmbListenart.Items.Add('alphabetisch');         //00607DCD
        Form19.chkNichtehelich.Visible := False;                 //00607DDF
      end;
      //00607DE4-00607E67: Panel2/Panel3 vermessen.
      Form19.panListenoptionen.Height := 55;                          //00607DF6
      Form19.panListenoptionen.Top := 55;                             //00607E0D
      Form19.panGenerationen.Height := 73;                          //00607E3B
      //00607E69-00607EAB: Edit2/Button3/Button4 anzeigen.
      Form19.edtKekNr.Show;                                   //00607E4D
      Form19.edtKekNr.Top := 88;                              //00607E64
      Form19.btnKekWeniger.Show;                                 //00607E76
      Form19.btnKekWeniger.Top := 90;                            //00607E8D
      Form19.btnKekMehr.Show;                                 //00607E9F
      Form19.btnKekMehr.Top := 90;                            //00607EB6
      //00607EBB-00607EE1: Label3 anzeigen.
      Form19.lblKekNr.Show;                                  //00607EC8
      Form19.lblKekNr.Top := 63;                             //00607EDF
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
      potenzGrenze := DataModule2.Table1Nummer.AsInteger;     //00607FA8 [ebp-0C]
      //00607FAB-00607FCE: Edit2 (368) als Start-Koeffizient.
      eingabeText := Form19.edtKekNr.Text;                          //00607FBB [ebp-70]
      potenzBasis := StrToInt(eingabeText);                          //00607FC8 (ebx)
      kekKoeffizient := potenzBasis;                                      //[ebp-74] -> [ebp-48] (fild/fstp)
      //00607FD9-00607FF6: Edit1 (34C) als Potenz-Grenze.
      eingabeText := Form19.edtGenerationen.Text;                          //00607FE9 [ebp-78]
      potenzGrenze := StrToInt(eingabeText);                        //00607FF6 [ebp-14]
      //00607FF9-00608092: temporaere Tabellen leeren und
      //indizes setzen: Table24 (1D0), Table17 (13C),
      //Table18 (140, Index 'num').
      DataModule2.Table24.Open;                            //00608006
      DataModule2.Table24.Close;                           //00608018
      DataModule2.Table24.EmptyTable;                      //0060802A
      DataModule2.Table24.Open;                            //0060803C
      DataModule2.Table24.IndexName := '';                 //00608050
      DataModule2.Table17.Open;                            //00608062
      DataModule2.Table17.IndexName := '';                 //00608076
      DataModule2.Table18.Open;                            //00608088
      DataModule2.Table18.IndexName := 'num';              //0060809F
      //006080A4-006080C4: Startperson in Table17 suchen.
      DataModule2.Table17.FindKey([potenzGrenze]);            //006080C0 (urspruenglich [ebp-0C])
      potenzGrenze := startNummer;                                //[ebp-0C] = startNummer
      //006080C5-00608165: Startzeile in Table24 anlegen:
      //Pp/Lfdn = aktuelleGeneration(1), Nummer = Table17Nummer (944),
      //Kek = Startkoeffizient.
      DataModule2.Table24.Append;                          //006080D2
      DataModule2.Table24Pp.AsInteger := aktuelleGeneration;       //006080E8 ([ecx+0A8])
      DataModule2.Table24Lfdn.AsInteger := aktuelleGeneration;     //006080FF
      DataModule2.Table24Nummer.AsInteger := DataModule2.Table17Nummer.AsInteger; //00608128
      DataModule2.Table24Kek.AsFloat := kekKoeffizient;               //00608145 ([ecx+0A4])
      DataModule2.Table24.Post;                            //00608165 ([edx+248])
      //00608162-006081AA: nummerKette um die Startnummer ergaenzern
      //und die Laufzaehler initialisieren.
      nummerText := '';                                          //[ebp-84]
      nummerText := '*' + zahl6(DataModule2.Table17Nummer.AsInteger) + nummerKette; //006081A5 (@LStrCatN 3)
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
        if not DataModule2.Table24.FindKey([laufZaehler]) then     //006081C3
        begin
          //006081CC-00608206: kein Satz mehr - Restgeneration
          //aus ln(2)/ln(ebx/kekKoeffizient) berechnen und Schleife beenden.
          generationenAnzahl := Round(Int(ln(2) / ln(potenzBasis / kekKoeffizient))) - 1; //00608202
          Break;                                           //->00608630
        end;
        //0060820B-00608234: Nummer aus Table24, zugehoerigen
        //Satz in Table17 suchen und Kek-Koeffizient verdoppeln.
        DataModule2.Table17.FindKey([DataModule2.Table24Nummer.AsInteger]); //00608236
        kekKoeffizient := DataModule2.Table24Kek.AsFloat * 2;          //0060824D ([60C0B4]=2:Single)
        potenzWert := Exp(potenzGrenze * Ln(2));                          //Power(2, potenzGrenze)                      //00608272
        if not (Round(potenzBasis / kekKoeffizient) > potenzWert) then        //0060829D (ja -> 006082A7)
        begin
          Dec(generationenAnzahl);                                      //0060829F
          Break;                                           //->00608630
        end;
        //006082A7-006083D9: Vater (Table17Vater, 948) vorhanden?
        if DataModule2.Table17Vater.AsInteger > 0 then     //006082BB
        begin
          DataModule2.Table24.Append;                       //006082CE
          DataModule2.Table24Pp.AsInteger := aktuelleGeneration;    //006082E4
          DataModule2.Table24Lfdn.AsInteger := aktuelleGeneration;  //006082FB
          DataModule2.Table24Nummer.AsInteger := DataModule2.Table17Vater.AsInteger; //00608324
          DataModule2.Table24Kek.AsFloat := kekKoeffizient;            //00608343
          DataModule2.Table24.Post;                         //00608358
          //0060835E-006083D5: Vaternummer nur einmal in
          //nummerKette aufnehmen ('*'-getrennte 7-Zeichen-Bloecke).
          nummerText := zahl6(DataModule2.Table17Vater.AsInteger) + '*'; //00608376/@LStrCat
          if Pos(nummerText, nummerKette) = 0 then                     //0060839B
            nummerKette := nummerKette + nummerText;                        //006083D0 (@LStrCatN 3)
          Inc(aktuelleGeneration);                                  //006083D5
          Inc(vaterAnzahl);                                    //006083D6
        end;
        //006083D9-00608425: Potenzgrenze erneut pruefen;
        //ansonsten Schleife beenden.
        potenzWert := Exp(potenzGrenze * Ln(2));                          //Power(2, potenzGrenze)                      //006083EF
        if not (Round(potenzBasis / kekKoeffizient) > potenzWert) then        //0060841F (jbe -> 00608630)
          Break;
        //00608425-00608431: Koeffizient um 1 erhoehen.
        kekKoeffizient := kekKoeffizient + 1;                                     //0060842E ([60C0B8]=1:Single)
        //00608432-00608564: Mutter (Table17Mutter, 94C).
        if DataModule2.Table17Mutter.AsInteger > 0 then     //00608446
        begin
          DataModule2.Table24.Append;                       //00608459
          DataModule2.Table24Pp.AsInteger := aktuelleGeneration;    //0060846F
          DataModule2.Table24Lfdn.AsInteger := aktuelleGeneration;  //00608486
          DataModule2.Table24Nummer.AsInteger := DataModule2.Table17Mutter.AsInteger; //006084AF
          DataModule2.Table24Kek.AsFloat := kekKoeffizient;            //006084CE
          DataModule2.Table24.Post;                         //006084E3
          nummerText := zahl6(DataModule2.Table17Mutter.AsInteger) + '*'; //00608501
          if Pos(nummerText, nummerKette) = 0 then                     //00608526
            nummerKette := nummerKette + nummerText;                        //0060855B
          Inc(aktuelleGeneration);                                  //00608542
          Inc(vaterAnzahl);                                    //00608561 (Originalzaehler [ebp-34])
        end;
        //00608564-006085DE: Generationenzahl und Potenz der
        //Mutterzaehlung berechnen.
        generationenAnzahl := Round(Int(ln(2) / ln(potenzBasis / kekKoeffizient)));    //00608590 (ohne -1)
        potenzWert := Exp(mutterAnzahl * Ln(2));                           //006085AE = Power(2, mutterAnzahl)
        if Round(potenzBasis / kekKoeffizient) < potenzWert then              //006085DE (jb -> 0060862A)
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
        generationenAnzahl := Round(Int(ln(2) / ln(potenzBasis / kekKoeffizient))) - 1; //0060861C
        Break;                                             //->00608630
      end;
      //00608630-006086E1: Indizes zuruecksetzen und die
      //Zwischentabellen Table14 (0E0) und Table27 (1F8) leeren.
      DataModule2.Table17.IndexName := '';                  //0060863F
      DataModule2.Table14.Open;                             //00608651
      DataModule2.Table14.Close;                            //00608663
      DataModule2.Table14.EmptyTable;                       //00608675
      DataModule2.Table14.Open;                             //00608687
      DataModule2.Table27.Open;                             //00608699
      DataModule2.Table27.Close;                            //006086AB
      DataModule2.Table27.EmptyTable;                       //006086BD
      DataModule2.Table27.Open;                             //006086CF
      DataModule2.Table24.First;                            //006086E1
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
      mutterAnzahl := 0;                                       //[ebp-20]
      DataModule2.Table38.Open;                             //00608799
      DataModule2.Table38.IndexName := 'tit';               //006087B0
      DataModule2.Table38.First;                            //006087C2
      vaterAnzahl := 1;                                        //[ebp-1C] Zeilenzaehler
      gListenTitel := 'Vorfahren von';                     //006087D8
      //006087E2-0060B64E: Ausgabe-Schleife ueber alle Saetze in
      //Table24. Pro Satz wird - je nach CheckBox7/ComboBox1 -
      //ein Datensatz in Table27 (chronologisch) und/oder eine
      //Textzeile in Table14 (memo) erzeugt. [ebp-1C] zaehlt die
      //Zeilen, [ebp-20]/[ebp-24] sind Zwischenspeicher.
      while not DataModule2.Table24.Eof do             //0060B68D
      begin
        nummerText := '';                                    //[ebp-2C] Zeilennummer
        //006087E7-006088E6: CheckBox8 - Doppelsuche. Ist die
        //Person im Verarbeitungsstring [ebp-50] bereits enthalten,
        //wird der Kek aus dem 'dsn'-Index gelesen und der Satz
        //ueber die Pp-Nummer wiederhergestellt; sonst wird die
        //Nummer in den Verarbeitungsstring aufgenommen.
        if Form19.chkAhnenschwund.Checked then                //006087FE
        begin
          if Pos(zahl6(DataModule2.Table24Nummer.AsInteger), doppelKette) > 0 then //00608831
          begin
            aktuelleGeneration := DataModule2.Table24Pp.AsInteger; //00608849 (edi)
            doppelNummer := DataModule2.Table24Nummer.AsInteger; //0060885A ([ebp-28])
            DataModule2.Table24.IndexName := 'dsn';     //00608872
            DataModule2.Table24.FindKey([doppelNummer]);        //00608893
            doppelZeilenNr := Round(DataModule2.Table24Kek.AsFloat); //006088AF [ebp-2C]
            DataModule2.Table24.IndexName := '';         //006088C1
            DataModule2.Table24.FindKey([aktuelleGeneration]);   //006088DF
          end
          else
            doppelKette := '*' + zahl6(DataModule2.Table24Nummer.AsInteger) + doppelKette; //00608919
        end;
        //0060891E-00608949: Person in Table17 suchen.
        DataModule2.Table17.FindKey([DataModule2.Table24Nummer.AsInteger]); //00608949
        //0060894E-00608F61: Table27-Datensatz (nur wenn
        //CheckBox7 gesetzt oder Listenart=0).
        if Form19.chkAlphabetisch.Checked or (listenArt <> 1) then //00608965/0060896B
        begin
          DataModule2.Table27.Append;                   //0060897E
          DataModule2.Table27Dsn.AsInteger := DataModule2.Table24Nummer.AsInteger; //006089A6
          DataModule2.Table27Kn.AsString := FloatToStr(DataModule2.Table24Kek.AsFloat); //006089E5
          DataModule2.Table27Namvorn.AsString :=
            DataModule2.Table17Name.AsString + ' ' + DataModule2.Table17Vornamen.AsString; //00608A37 (@LStrCatN 3)
          //00608A68-00608B95: Geburtsjahr vorhanden ->
          //' * TT.MM.JJJJ.' an Namvorn und Jahr in Geb.
          if Trim(DataModule2.Table17Gebjahr.AsString) <> '' then //00608A87
          begin
            nummerText := DataModule2.Table17Gebtag.AsString + '.' +
              DataModule2.Table17Gebmonat.AsString + '.' +
              DataModule2.Table17Gebjahr.AsString;       //00608B21 (@LStrCatN 5)
            datumNormalisieren(nummerText, datumText);              //00608B32 (005D31EC)
            DataModule2.Table27Namvorn.AsString := DataModule2.Table27Namvorn.AsString +
              ' * ' + datumText + '.';                        //00608B48 (@LStrCatN 3)
            DataModule2.Table27Geb.AsString := DataModule2.Table17Gebjahr.AsString; //00608B8F
          end
          //00608B9A-00608CDC: sonst Taufjahr vorhanden ->
          //' ~ TT.MM.JJJJ.' an Namvorn und Jahr in Geb.
          else if Trim(DataModule2.Table17Taufjahr.AsString) <> '' then //00608BCA
          begin
            nummerText := DataModule2.Table17Tauftag.AsString + '.' +
              DataModule2.Table17Taufmonat.AsString + '.' +
              DataModule2.Table17Taufjahr.AsString;       //00608C62
            datumNormalisieren(nummerText, datumText);              //00608C73
            DataModule2.Table27Namvorn.AsString := DataModule2.Table27Namvorn.AsString +
              ' ~ ' + datumText + '.';                        //00608C89
            DataModule2.Table27Geb.AsString := DataModule2.Table17Taufjahr.AsString; //00608CD6
          end;
          //00608CDC-00608E1A: Sterbejahr vorhanden ->
          //' + TT.MM.JJJJ.' an Namvorn und Jahr in Sterb.
          if Trim(DataModule2.Table17Stjahr.AsString) <> '' then //00608D0C
          begin
            nummerText := DataModule2.Table17Sttag.AsString + '.' +
              DataModule2.Table17Stmonat.AsString + '.' +
              DataModule2.Table17Stjahr.AsString;        //00608DA6
            datumNormalisieren(nummerText, datumText);              //00608DB7
            DataModule2.Table27Namvorn.AsString := DataModule2.Table27Namvorn.AsString +
              ' + ' + datumText + '.';                        //00608DCD
            DataModule2.Table27Sterb.AsString := DataModule2.Table17Stjahr.AsString; //00608E14
          end
          //00608E1F-00608F61: sonst Bestattungsjahr ->
          //' + TT.MM.JJJJ.' und Jahr in Sterb.
          else if Trim(DataModule2.Table17Begjahr.AsString) <> '' then
          begin
            nummerText := DataModule2.Table17Begtag.AsString + '.' +
              DataModule2.Table17Begmonat.AsString + '.' +
              DataModule2.Table17Begjahr.AsString;
            datumNormalisieren(nummerText, datumText);
            DataModule2.Table27Namvorn.AsString := DataModule2.Table27Namvorn.AsString +
              ' + ' + datumText + '.';
            DataModule2.Table27Sterb.AsString := DataModule2.Table17Begjahr.AsString;
          end;
          DataModule2.Table27.Post;                      //00608F70
        end;
        //00608F76-00608FE5: nur im Modus 'chronologisch' und
        //wenn die ComboBox1 nicht 'alphabetisch' ist. Leerzeilen
        //und Generationsueberschriften in Table14 (0E0) erzeugen.
        if listenArt <> 1 then                           //00608F7A
        begin
          //00608F80-00608FA8: bei geradem Kek|[ebp-20]=1 eine
          //Leerzeile in Table14Zeile (1E8) schreiben.
          if (Round(DataModule2.Table24Kek.AsFloat) mod 2 = 0) or (leerMarke = 1) then //00608FA3
          begin
            DataModule2.Table14.Append;                  //00608FB7
            DataModule2.Table14Zeile.AsString := ' ';    //00608FD0
            DataModule2.Table14.Post;                    //00608FE5
          end;
          leerMarke := 0;                                 //00608FED
          aktuelleNummer := DataModule2.Table17Nummer.AsInteger; //00609002 [ebp-24]
          //00609055-0060915A: Generationsueberschrift nur wenn
          //Round(ebx/Kek) > Power(2, laufZaehler); mit der zweiten
          //Potenzgrenze wird die Schleife frueh beendet.
          if not (Round(potenzBasis / DataModule2.Table24Kek.AsFloat) > Exp(laufZaehler * Ln(2))) then //006090AD
          begin
            if not (Round(potenzBasis / DataModule2.Table24Kek.AsFloat) > Exp(potenzGrenze * Ln(2))) then //00609108
              Break;                                     //->0060B693
            DataModule2.Table14.Append;                  //0060911B
            roem(laufZaehler, textPuffer);                            //0060912B
            DataModule2.Table14Zeile.AsString := textPuffer;   //00609145
            DataModule2.Table14.Post;                    //0060915A
            Inc(laufZaehler);                                   //00609160
          end;
          //00609161-00609603: Ehen des Vorfahren aus Table18
          //(140) lesen und als 'ooS ' bzw. 'oo '-Zeilen in
          //Table14Zeile ergaenzen. CheckBox14/15 steuern die
          //Trauzeugen- und Quellenangaben.
          if (aktuelleNummer > 0) and (leerMarke <> 1) then    //00609165/0060916F
          begin
            DataModule2.Table18.FindKey([DataModule2.Table17Nummer.AsInteger]); //006091A0
            if DataModule2.Table18.FindKey([DataModule2.Table17Nummer.AsInteger]) then
            begin
              while (DataModule2.Table18Epnum.AsInteger <> aktuelleNummer) and
                    (not DataModule2.Table18.Eof) do      //006091C4/006091EC
                DataModule2.Table18.Next;                 //006091D3
              if DataModule2.Table18Epnum.AsInteger = aktuelleNummer then
              begin
                DataModule2.Table14.Edit;                 //00609225
                zeilenText := DataModule2.Table14Zeile.AsString;
                //00609242-00609603: 'Ehes' in Verbind (4F8)?
                if Pos('Ehes', DataModule2.Table18Verbind.AsString) > 0 then //00609254
                begin
                  if (Trim(DataModule2.Table18Sajahr.AsString) <> '') or
                     (Trim(DataModule2.Table18Saort.AsString) <> '') then //0060928A/006092BC
                  begin
                    nummerText := DataModule2.Table18Satag.AsString + '.' +
                      DataModule2.Table18Samonat.AsString + '.' +
                      DataModule2.Table18Sajahr.AsString; //00609359
                    datumNormalisieren(nummerText, datumText);        //0060936A
                    zeilenText := zeilenText + #13 + #10 + 'ooS ' + datumText + ' ' +
                      DataModule2.Table18Saort.AsString;  //006093A3 (@LStrCatN 6)
                    if Form19.chkHofname.Checked and
                       (Trim(DataModule2.Table18Satrauz.AsString) <> '') then //006093DA/00609410
                      zeilenText := zeilenText + ' (TZ: ' +
                        DataModule2.Table18Satrauz.AsString + ')'; //00609463
                    if Form19.chkQuellen.Checked then      //0060949A
                    begin
                      DataModule2.Table38.FindKey([Trim(DataModule2.Table18Verbind.AsString)]); //00609514
                      if Trim(DataModule2.Table18Verbind.AsString) <> letzteQuelle then
                        zeilenText := zeilenText + #13 + #10 + '[Qu: ' +
                          DataModule2.Table38Titel.AsString + ']'; //00609574 (@LStrCatN 6, 0A18)
                    end;
                  end;
                end
                //00609608-00609E5B: alle weiteren Verbindungen
                //('oo ', 'ooK ', 'oo', 'o-o ') nach demselben
                //Muster: #13#10 + Kennung + Datum + Ort, optional
                //'(TZ: ...)' und '[Qu: ...]'.
                else
                begin
                  if (Trim(DataModule2.Table18Hjahr.AsString) <> '') or
                     (Trim(DataModule2.Table18Hort.AsString) <> '') then
                  begin
                    nummerText := DataModule2.Table18Htag.AsString + '.' +
                      DataModule2.Table18Hmonat.AsString + '.' +
                      DataModule2.Table18Hjahr.AsString;
                    datumNormalisieren(nummerText, datumText);
                    if DataModule2.Table18Htag.AsString = 'HK' then
                      zeilenText := zeilenText + #13 + #10 + 'oo ' + datumText + ' ' +
                        DataModule2.Table18Hort.AsString
                    else
                      zeilenText := zeilenText + #13 + #10 + 'ooK ' + datumText + ' ' +
                        DataModule2.Table18Hort.AsString;
                    if Form19.chkHofname.Checked and
                       (Trim(DataModule2.Table18Trauz.AsString) <> '') then
                      zeilenText := zeilenText + ' (TZ: ' +
                        DataModule2.Table18Trauz.AsString + ')';
                    if Form19.chkQuellen.Checked then
                    begin
                      DataModule2.Table38.FindKey([Trim(DataModule2.Table18Verbind.AsString)]);
                      zeilenText := zeilenText + #13 + #10 + '[Qu: ' +
                        DataModule2.Table38Titel.AsString + ']';
                    end;
                  end
                  else if Pos('ander', DataModule2.Table18Verbind.AsString) > 0 then
                    zeilenText := zeilenText + #13 + #10 + 'oo';
                  if Pos('geschieden', DataModule2.Table18Verbind.AsString) > 0 then
                  begin
                    nummerText := DataModule2.Table18Schtag.AsString + '.' +
                      DataModule2.Table18Schmonat.AsString + '.' +
                      DataModule2.Table18Schjahr.AsString;
                    datumNormalisieren(nummerText, datumText);
                    zeilenText := zeilenText + #13 + #10 + 'o-o ' + datumText + ' ' +
                      DataModule2.Table18Schort.AsString;
                    if Form19.chkQuellen.Checked then
                      zeilenText := zeilenText + #13 + #10 + '[Qu: ' +
                        DataModule2.Table38Titel.AsString + ']';
                  end;
                end;
                DataModule2.Table14Zeile.AsString := zeilenText; //00609E4B (Edit-Feld)
                DataModule2.Table14.Post;
                //006095F1/00609E5B: sortierte Liste gSortierteKekZeilen
                //erhaelt die Kek-Zeile (zahl25 vom Koeffizienten).
                gSortierteKekZeilen.Add(nummerText + #15 +
                  zahl25(DataModule2.Table24Kek.AsFloat)); //006095EC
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
            DataModule2.Table14.Append;                    //0060B5BA
            DataModule2.Table14Nm.AsString := 's.Nr. ' + IntToStr(doppelZeilenNr); //0060B62E
            DataModule2.Table14Zeile.AsString := 's.Nr. ' + IntToStr(doppelZeilenNr); //[ebp-2C]
            DataModule2.Table14.Post;                      //0060B6? (Epilog)
          end
          else
          begin
            DataModule2.Table14.Append;                    //00609E8C
            //00609EAA-0060A023: rechtsbuendige Kek-Zahl (12
            //Stellen) in Nm (1EC) und Namenszeile in Zeile;
            //CheckBox17 (37C) schaltet auf Grossbuchstaben.
            textPuffer := Trim(RightStr('            ' + Trim(zahl25(DataModule2.Table24Kek.AsFloat)), 12)); //0060EFE
            DataModule2.Table14Nm.AsString := textPuffer;        //0060F18
            if Form19.chkGrossbuchstaben.Checked then
            begin
              ucase(DataModule2.Table17Name.AsString, textPuffer); //0060F62
              zeilenText := textPuffer + ' ' + DataModule2.Table17Vornamen.AsString; //0060F9B
            end
            else
              zeilenText := DataModule2.Table17Name.AsString + ' ' +
                DataModule2.Table17Vornamen.AsString;       //0060A009
            DataModule2.Table14Zeile.AsString := zeilenText;    //0060A023
            DataModule2.Table14Nm3.AsString := DataModule2.Table17Name.AsString; //0060A056
            //0060A0D7: sortierte Namensliste gSortierteNamen.
            gSortierteNamen.Add(DataModule2.Table17Name.AsString + ' ' +
              DataModule2.Table17Vornamen.AsString + #15 +
              zahl25(DataModule2.Table24Kek.AsFloat));      //0060A0EB
            //0060A0EE-0060A1A9: Religion (95C) und Beruf (960).
            if Form19.chkDatensatzNr.Checked and
               (Trim(DataModule2.Table17Religion.AsString) <> '') then
              zeilenText := zeilenText + ', ' + DataModule2.Table17Religion.AsString;
            if Form19.chkAndereSchreibweise.Checked and
               (Trim(DataModule2.Table17Beruf.AsString) <> '') then
              zeilenText := zeilenText + ', ' + DataModule2.Table17Beruf.AsString;
            //0060A264-0060A317: Hausname (9D8).
            if Form19.chkTrauzeugen.Checked and
               (Trim(DataModule2.Table17Hausname.AsString) <> '') then
              zeilenText := zeilenText + ', ' + DataModule2.Table17Hausname.AsString;
            //0060A31F-0060A3DF: [ID: ...] aus IDNR (9D0).
            if Form19.chkBeruf.Checked and
               (Trim(DataModule2.Table17IDNR.AsString) <> '') then
              zeilenText := zeilenText + ' [ID: ' + DataModule2.Table17IDNR.AsString + ']';
            //0060A3DF-0060A46A: [DS: Nummer].
            if Form19.chkBuergerorte.Checked then
              zeilenText := zeilenText + ' [DS: ' +
                IntToStr(DataModule2.Table17Nummer.AsInteger) + ']';
            //0060A46A-0060A4E8: erste Zeile fuer gUntertitel.
            if vaterAnzahl = 1 then
              gUntertitel := zeilenText + ' (' +
                DataModule2.Table17Gebjahr.AsString + '-' +
                DataModule2.Table17Stjahr.AsString + ')';
            //0060A4EF-0060A5EF: 'Quelle: ' aus Titel (0A18).
            if Form19.chkLebensorte.Checked and
               (Trim(DataModule2.Table17Quelleg.AsString) <> letzteQuelle) then
            begin
              DataModule2.Table38.FindKey([DataModule2.Table17Quelleg.AsString]);
              zeilenText := zeilenText + #13 + #10 + 'Quelle: ' +
                DataModule2.Table38Titel.AsString;
              letzteQuelle := DataModule2.Table17Quelleg.AsString;
            end;
            DataModule2.Table14Zeile.AsString := zeilenText;
            //0060A5EF-0060A7FE: Geburtszeile '* TT.MM.JJJJ Ort',
            //gefolgt von Taufzeile '~ TT.MM.JJJJ Ort' wenn
            //Taufjahr oder Taufort vorhanden.
            if (Trim(DataModule2.Table17Gebjahr.AsString) <> '') or
               (Trim(DataModule2.Table17Gebort.AsString) <> '') then
            begin
              nummerText := DataModule2.Table17Gebtag.AsString + '.' +
                DataModule2.Table17Gebmonat.AsString + '.' +
                DataModule2.Table17Gebjahr.AsString;
              datumNormalisieren(nummerText, datumText);
              zeilenText := zeilenText + #13 + #10 + '* ' + datumText + ' ' +
                DataModule2.Table17Gebort.AsString;
            end;
            if (Trim(DataModule2.Table17Taufjahr.AsString) <> '') or
               (Trim(DataModule2.Table17Taufort.AsString) <> '') then
            begin
              nummerText := DataModule2.Table17Tauftag.AsString + '.' +
                DataModule2.Table17Taufmonat.AsString + '.' +
                DataModule2.Table17Taufjahr.AsString;
              datumNormalisieren(nummerText, datumText);
              zeilenText := zeilenText + #13 + #10 + '~ ' + datumText + ' ' +
                DataModule2.Table17Taufort.AsString;
            end;
            //0060A934-0060B1D5: Sterbezeile '+ TT.MM.JJJJ Ort',
            //Bestattungszeile '# TT.MM.JJJJ Ort' und
            //'lebt(e) in ' aus Lebensort (988); Quellen in
            //'[Qu.: ...]' (0060B12A).
            if (Trim(DataModule2.Table17Stjahr.AsString) <> '') or
               (Trim(DataModule2.Table17Stort.AsString) <> '') then
            begin
              nummerText := DataModule2.Table17Sttag.AsString + '.' +
                DataModule2.Table17Stmonat.AsString + '.' +
                DataModule2.Table17Stjahr.AsString;
              datumNormalisieren(nummerText, datumText);
              zeilenText := zeilenText + #13 + #10 + '+ ' + datumText + ' ' +
                DataModule2.Table17Stort.AsString;
              if Form19.chkLebensorte.Checked then
                zeilenText := zeilenText + ' [Qu.: ' +
                  DataModule2.Table17Quellet.AsString + ']';
            end;
            if (Trim(DataModule2.Table17Begjahr.AsString) <> '') or
               (Trim(DataModule2.Table17Begort.AsString) <> '') then
            begin
              nummerText := DataModule2.Table17Begtag.AsString + '.' +
                DataModule2.Table17Begmonat.AsString + '.' +
                DataModule2.Table17Begjahr.AsString;
              datumNormalisieren(nummerText, datumText);
              zeilenText := zeilenText + #13 + #10 + '# ' + datumText + ' ' +
                DataModule2.Table17Begort.AsString;
              if Form19.chkLebensorte.Checked then
                zeilenText := zeilenText + ' [Qu.: ' +
                  DataModule2.Table17Quelleb.AsString + ']';
            end;
            if Trim(DataModule2.Table17Lebensort.AsString) <> '' then
              zeilenText := zeilenText + #13 + #10 + 'lebt(e) in ' +
                DataModule2.Table17Lebensort.AsString +
                ' [Qu.: ' + DataModule2.Table17Quelleg.AsString + ']';
            //0060B534-0060B5A2: Quellenzeile aus Quelleg (9B0).
            if Trim(DataModule2.Table17Quelleg.AsString) <> '' then
              zeilenText := zeilenText + #13 + #10 + 'Quelle: ' +
                DataModule2.Table17Quelleg.AsString;
            DataModule2.Table14Zeile.AsString := zeilenText;
            DataModule2.Table14.Post;                      //0060B5A2
          end;
        end;
        //0060B64E-0060B68D: Zeilenzaehler erhoehen und naechster Satz.
        Inc(vaterAnzahl);                                   //[ebp-1C] (Zeilenzaehler)
        DataModule2.Table24.Next;                        //0060B65E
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
      DataModule2.Table14.Append;                        //0060B711
      DataModule2.Table14Nm.AsString := ' ';             //0060B72A
      DataModule2.Table14Zeile.AsString := ' ';          //0060B744
      DataModule2.Table14.Post;                          //0060B759
      DataModule2.Table14.Append;                        //0060B76C
      DataModule2.Table14Nm.AsString := ' ';             //0060B785
      DataModule2.Table14Zeile.AsString := 'Alphabetische Liste:'; //0060B79F
      DataModule2.Table14.Post;                          //0060B7B4
      DataModule2.Table14.Append;                        //0060B7C7
      DataModule2.Table14Nm.AsString := ' ';             //0060B7E0
      DataModule2.Table14Zeile.AsString := ' ';          //0060B7FA
      DataModule2.Table14.Post;                          //0060B80F
      DataModule2.Table27.IndexName := 'namvg';          //0060B827
      DataModule2.Table27.First;                         //0060B839
      while not DataModule2.Table27.Eof do               //0060B91D
      begin
        DataModule2.Table14.Append;                      //0060B850
        DataModule2.Table14Nm.AsString := Trim(DataModule2.Table27Kn.AsString); //0060B893
        DataModule2.Table14Zeile.AsString := DataModule2.Table27Namvorn.AsString; //0060B8C6
        DataModule2.Table14.Post;                        //0060B8DB
        DataModule2.Table27.Next;                        //0060B8EE
      end;
    end;
    //0060B923-0060BB19: alphabetische Gruppierung ueber den
    //'Valf'-Index: fuer jeden neuen Nachnamen eine Kopfzeile.
    DataModule2.Table14.IndexName := '';                 //0060B932
    if listenArt = 1 then                                //0060B93B
    begin
      DataModule2.Table14.IndexName := 'Valf';           //0060B953
      DataModule2.Table14.First;                         //0060B965
      letzteQuelle := '000000';                         //0060B972 ([ebp-54])
      while not DataModule2.Table14.Eof do               //0060BAFC
      begin
        if DataModule2.Table14Nm3.AsString <> letzteQuelle then //0060B9A2
        begin
          letzteQuelle := DataModule2.Table14Nm3.AsString;
          DataModule2.Table14.Append;                    //0060B9CA
          DataModule2.Table14Nm3.AsString := letzteQuelle; //0060B9DF
          DataModule2.Table14.Post;                      //0060B9F6
          DataModule2.Table14.Append;                    //0060BA09
          ucase(letzteQuelle, textPuffer);                    //0060BA1A
          DataModule2.Table14Zeile.AsString := textPuffer;     //0060BA34
          DataModule2.Table14Nm3.AsString := letzteQuelle; //0060BA4C
          DataModule2.Table14.Post;                      //0060BA61
          DataModule2.Table14.Append;                    //0060BA68
          DataModule2.Table14Zeile.AsString := ' ';      //0060BA8D
          DataModule2.Table14Nm3.AsString := letzteQuelle; //0060BAA5
          DataModule2.Table14.Post;                      //0060BABA
        end;
        DataModule2.Table14.Next;                        //0060BAC0
      end;
      DataModule2.Table14.IndexName := 'Valf';           //0060BB14
    end;
    //0060BB19-0060BEFE: QuickRep-Vorschau vorbereiten.
    DataModule2.Table14.First;                           //0060BB08
    Form15.QuickRep1.DataSet := DataModule2.Table14;     //0060BB45 ([eax+2F0])
    QRDefault;                                           //0060BB4F
    Form15.QRLabel1.Height := 55;                        //0060BB66 ([+2F4])
    Form15.QRLabel3.Height := 20;                        //0060BB7D ([+308])
    Form15.QRBand1.Height := 24;                         //0060BB94 ([+358])
    Form15.QRDBText1.AutoStretch := True;                //0060BBA8 ([+300])
    Form15.QRDBText2.AutoStretch := True;                //0060BBBE ([+304])
    Form15.QRLabel2.Visible := True;                     //0060BBD0 ([+2FC])
    Form15.QRLabel2.AutoStretch := True;                 //0060BBE6
    Form15.QRDBText2.Visible := True;                    //0060BBF8 ([+304])
    Form15.QRLabel3.Caption := ComboBox1.Text;           //0060BC24 ([+368])
    Form15.QRLabel1.Caption := gListenTitel;            //0060BE78 ([+2F8])
    if Trim(gUntertitel) <> '' then
      Form15.QRLabel2.Caption := gUntertitel;          //0060BE27 ([+2FC])
    DataModule2.Table14.Open;                            //0060BE39
    Form16.Button5.Visible := True;                      //0060BE4D ([+35C])
    Form16.Button9.Visible := True;                      //0060BE61 ([+358])
    Form16.Button2.Visible := True;                      //0060BE75 ([+34C])
    Form16.Button1.Visible := False;                     //0060BE89 ([+350])
    Form15.QuickRep1.Page.Columns := 1;                  //0060BEA6 ([+2F0]+[+2BC])
    Form15.QRLabel3.Caption := 'Vorfahren';              //0060BEBD ([+368])
    Screen.Cursor := crDefault;                          //0060BECB
    { Form15.QuickRep1.OnPreview := showpreview und
      Form15.QuickRep1.Preview - die Vorschau ist in der
      Kompatibilitaetsschicht nicht implementiert (0060BEE9/0060BEF5). }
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
    DataModule2.Table1.Edit;
    DataModule2.Table1Stort.AsString := '';
    DataModule2.Table1.Post;
  end;
end;


procedure TForm1.DBLookupComboBox7KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the place of the burial. }
  if Key = ' ' then
  begin
    DataModule2.Table1.Edit;
    DataModule2.Table1Begort.AsString := '';
    DataModule2.Table1.Post;
  end;
end;


procedure TForm1.DBLookupComboBox4KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the place of the birth. }
  if Key = ' ' then
  begin
    DataModule2.Table1.Edit;
    DataModule2.Table1Gebort.AsString := '';
    DataModule2.Table1.Post;
  end;
end;


procedure TForm1.DBLookupComboBox5KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the place of the baptism. }
  if Key = ' ' then
  begin
    DataModule2.Table1.Edit;
    DataModule2.Table1Taufort.AsString := '';
    DataModule2.Table1.Post;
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
  gModus := 'Einz';

  Einzelpersonenmarkieren1Click(Sender);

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
  personennummer := DataModule2.Table1Nummer.AsInteger;
  DataModule2.Table14.Close;
  DataModule2.Table14.EmptyTable;
  DataModule2.Table14.Open;
  DataModule2.Table18.Open;
  DataModule2.Table18.IndexName := 'num';
  DataModule2.Table18.First;
  tabdisab;
  DataModule2.Table1.IndexName := '';
  DataModule2.Table1.First;
  paare := '';
  anzahl := 0;
  personen := '';
  StringGrid5.RowCount := 1;
  StringGrid5.Cells[1, 0] := 'nicht verkn' + #252 + 'pfte Beziehungen';

  while not DataModule2.Table1.Eof do
  begin
    if (DataModule2.Table1Vater.AsInteger > 0) and
       (DataModule2.Table1Mutter.AsInteger > 0) then
    begin
      { The marriages of the father are looked through; the relationship
        is linked when the mother is entered as the partner. }
      verknuepft := False;
      if DataModule2.Table18.FindKey([DataModule2.Table1Vater.AsInteger]) then
        while (not DataModule2.Table18.Eof) and
              (DataModule2.Table18Nummer.AsInteger = DataModule2.Table1Vater.AsInteger) do
        begin
          if DataModule2.Table18Epnum.AsInteger = DataModule2.Table1Mutter.AsInteger then
          begin
            verknuepft := True;
            break;
          end;
          DataModule2.Table18.Next;
        end;

      if not verknuepft then
      begin
        if Pos(IntToStr(DataModule2.Table1Vater.AsInteger) + ' und ' +
               IntToStr(DataModule2.Table1Mutter.AsInteger), paare) = 0 then
        begin
          { the child }
          personennummer := DataModule2.Table1Nummer.AsInteger;
          DataModule2.Table1.FindKey([DataModule2.Table1Vater.AsInteger]);
          if Pos(IntToStr(DataModule2.Table1Nummer.AsInteger), personen) = 0 then
          begin
            personen := personen + IntToStr(DataModule2.Table1Nummer.AsInteger) + '*';
            gitterZeile(DataModule2.Table1Name.AsString + ' ' + DataModule2.Table1Vornamen.AsString,
              IntToStr(DataModule2.Table1Nummer.AsInteger), anzahl);
          end;

          { the mother }
          DataModule2.Table1.FindKey([personennummer]);
          DataModule2.Table1.FindKey([DataModule2.Table1Mutter.AsInteger]);
          if Pos(IntToStr(DataModule2.Table1Nummer.AsInteger), personen) = 0 then
          begin
            personen := personen + IntToStr(DataModule2.Table1Nummer.AsInteger) + '*';
            gitterZeile(DataModule2.Table1Name.AsString + ' ' + DataModule2.Table1Vornamen.AsString,
              IntToStr(DataModule2.Table1Nummer.AsInteger), anzahl);
          end;
        end;
      end;
    end;
    DataModule2.Table1.Next;
  end;

  DataModule2.Table1.FindKey([personennummer]);
  tabenab;
  if anzahl = 0 then
    ShowMessage('Alle Beziehungen sind verkn' + #252 + 'pft.')
  else
    StringGrid5.Visible := True;
  PageControl1.ActivePage := TabSheet2;
  if FileExists(gDatenPfad + 'nvbez.HTM') then
    SysUtils.DeleteFile(gDatenPfad + 'nvbez.HTM');
  anzeigen;
end;

procedure TForm1.DoppelteEintrge1Click(Sender: TObject);
begin
  { 00607310: Doppelte Eintraege aufsucht/zeigt. Zuerst werden die
    neun Vergleichs-Globale (gIntWert140..B90) zurueckgesetzt und die
    Vergleiche von Form35 angezeigt; falls sich ein Ergebnis aufsummiert,
    werden die Einzelpersonen markiert. }
  gIntWert140 := 0;
  gIntWert141 := 0;
  gIntWert142 := 0;
  gIntWert143 := 0;
  gIntWert144 := 0;
  gIntWert145 := 0;
  gIntWert146 := 0;
  gIntWert147 := 0;
  gIntWert148 := 0;
  gIntWert149 := 0;
  gIntWert150 := 0;
  gModus := 'Dopp';
  Form35.ShowModal;
  Refresh;
  if gIntWert150 > 0 then
    Einzelpersonenmarkieren1Click(Sender);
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
    DataModule2.Table1.Edit;
    DataModule2.Table1Quelleb.AsString := '';
    DataModule2.Table1.Post;
  end;
end;


procedure TForm1.DBLookupComboBox19KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the marriage. }
  if Key = ' ' then
  begin
    DataModule2.Table5.Edit;
    DataModule2.Table5Hqu.AsString := '';
    DataModule2.Table5.Post;
  end;
end;


procedure TForm1.DBLookupComboBox13KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the baptism. }
  if Key = ' ' then
  begin
    DataModule2.Table1.Edit;
    DataModule2.Table1Quellet.AsString := '';
    DataModule2.Table1.Post;
  end;
end;


procedure TForm1.DBLookupComboBox14KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the death. }
  if Key = ' ' then
  begin
    DataModule2.Table1.Edit;
    DataModule2.Table1Quelles.AsString := '';
    DataModule2.Table1.Post;
  end;
end;


procedure TForm1.DBLookupComboBox22KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source. }
  if Key = ' ' then
  begin
    DataModule2.Table1.Edit;
    DataModule2.Table1Quelle.AsString := '';
    DataModule2.Table1.Post;
  end;
end;


procedure TForm1.bernehmen1Click(Sender: TObject);
var
  pbasis, sbasis: AnsiString;
  apfad, bjpg, astro, sbtmp: AnsiString;
  img: TImage;
  jpg: TJPEGImage;
  i, n, p: Integer;
begin
  //0060785C: Bilder eines Verzeichnisses (ueber OpenDialog) uebernehmen
  //und nach Bilder\ kopieren; BMP-Dateien zusaetzlich nach JPEG
  //konvertieren.
  pbasis := gDatenPfad + 'Bilder\';
  OpenDialog1.FilterIndex := 6;
  if not OpenDialog1.Execute then
    Exit;
  FileListBox1.ApplyFilePath(ExtractFileDir(OpenDialog1.FileName));
  n := FileListBox1.Items.Count;
  for i := 0 to n - 1 do
  begin
    sbtmp := UpperCase(Copy(ExtractFileExt(FileListBox1.Items[i]), 2, 3));
    if sbtmp = 'BMP' then
    begin
      sbasis := Copy(FileListBox1.Items[i], 1, Pos('.', FileListBox1.Items[i]) - 1);
      apfad := pbasis + sbasis + 'b' + 'a.bmp';
      CopyFile(PChar(apfad), PChar(FileListBox1.Items[i]), False);
      img := TImage.Create(Self);
      img.Picture.LoadFromFile(pbasis + sbasis + 'b' + 'a.bmp');
      jpg := TJPEGImage.Create;
      jpg.CompressionQuality := 50;
      jpg.Assign(img.Picture.Graphic);
      bjpg := pbasis + sbasis + 'b' + 'a.jpg';
      jpg.SaveToFile(bjpg);
      DeleteFile(PAnsiChar(AnsiString(pbasis + sbasis + 'b' + 'a.bmp')));
      jpg.Free;
      img.Free;
    end;
    if UpperCase(Copy(ExtractFileExt(FileListBox1.Items[i]), 2, 3)) = 'JPG' then
    begin
      sbasis := Copy(FileListBox1.Items[i], 1, Pos('.', FileListBox1.Items[i]) - 1);
      CopyFile(PChar(pbasis + sbasis + '.jpg'), PChar(FileListBox1.Items[i]), False);
    end;
  end;
  { B3.4: all picture names above are absolute; no CWD change needed. }
  anzeigen;
end;

procedure TForm1.DBLookupComboBox20KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the marriage. }
  if Key = ' ' then
  begin
    DataModule2.Table5.Edit;
    DataModule2.Table5Saqu.AsString := '';
    DataModule2.Table5.Post;
  end;
end;


procedure TForm1.DBLookupComboBox21KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the separation. }
  if Key = ' ' then
  begin
    DataModule2.Table5.Edit;
    DataModule2.Table5Schqu.AsString := '';
    DataModule2.Table5.Post;
  end;
end;


procedure TForm1.DBLookupComboBox12KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the source of the marriage. }
  if Key = ' ' then
  begin
    DataModule2.Table1.Edit;
    DataModule2.Table1Quelleg.AsString := '';
    DataModule2.Table1.Post;
  end;
end;


procedure TForm1.ComboBox3KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the place of the separation. }
  if Key = ' ' then
  begin
    DataModule2.Table5.Edit;
    DataModule2.Table5Schort.AsString := '';
    DataModule2.Table5.Post;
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

    DataModule2.Table5.Edit;

    DataModule2.Table5Hort.AsString := '';

    DataModule2.Table5.Post;

  end;

end;

procedure TForm1.ComboBox2KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the place of the marriage. }
  if Key = ' ' then
  begin
    DataModule2.Table5.Edit;
    DataModule2.Table5Saort.AsString := '';
    DataModule2.Table5.Post;
  end;
end;

procedure TForm1.DBLookupComboBox16KeyPress(Sender: TObject; var Key: Char);
begin
  { A space in the field ends the entry of the name. }
  if Key = ' ' then
  begin
    DataModule2.Table1.Edit;
    DataModule2.Table1Name.AsString := '';
    DataModule2.Table1.Post;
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
  DataModule2.Table1.Edit;
  s := '';
  altersberechnung(
    DataModule2.Table1Gebtag.AsString,
    DataModule2.Table1Gebmonat.AsString,
    DataModule2.Table1Gebjahr.AsString,
    s,
    DataModule2.Table1Stjahr.AsString,
    DataModule2.Table1Stmonat.AsString,
    DataModule2.Table1Sttag.AsString,
    DataModule2.Table1Taufjahr.AsString,
    DataModule2.Table1Taufmonat.AsString,
    DataModule2.Table1Tauftag.AsString);
  DataModule2.Table1Alter.AsString := s;
  DataModule2.Table1.Post;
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
  datcheck(DBEdit20.Text, DBEdit21.Text, DBEdit22.Text);
end;


procedure TForm1.DBEdit9Exit(Sender: TObject);
var
  s: string;
begin
  { The month of the birth was left: the age is calculated again. }
  if Trim(DBEdit9.Text) <> '' then
  begin
    DataModule2.Table1.Edit;
    DataModule2.Table1Indm.AsString := DBEdit5.Text;
  end;
  wt33;
  DataModule2.Table1.Edit;
  s := '';
  altersberechnung(
    DataModule2.Table1Gebtag.AsString,
    DataModule2.Table1Gebmonat.AsString,
    DataModule2.Table1Gebjahr.AsString,
    s,
    DataModule2.Table1Stjahr.AsString,
    DataModule2.Table1Stmonat.AsString,
    DataModule2.Table1Sttag.AsString,
    DataModule2.Table1Taufjahr.AsString,
    DataModule2.Table1Taufmonat.AsString,
    DataModule2.Table1Tauftag.AsString);
  DataModule2.Table1Alter.AsString := s;
  DataModule2.Table1.Post;
end;


procedure TForm1.DBEdit16Exit(Sender: TObject);
var
  s: string;
begin
  { The day of the death was left: the age is calculated again. }
  wt35;
  DataModule2.Table1.Edit;
  s := '';
  altersberechnung(
    DataModule2.Table1Gebtag.AsString,
    DataModule2.Table1Gebmonat.AsString,
    DataModule2.Table1Gebjahr.AsString,
    s,
    DataModule2.Table1Stjahr.AsString,
    DataModule2.Table1Stmonat.AsString,
    DataModule2.Table1Sttag.AsString,
    DataModule2.Table1Taufjahr.AsString,
    DataModule2.Table1Taufmonat.AsString,
    DataModule2.Table1Tauftag.AsString);
  DataModule2.Table1Alter.AsString := s;
  DataModule2.Table1.Post;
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
  DataModule2.Table1.Edit;
  s := '';
  altersberechnung(
    DataModule2.Table1Gebtag.AsString,
    DataModule2.Table1Gebmonat.AsString,
    DataModule2.Table1Gebjahr.AsString,
    s,
    DataModule2.Table1Stjahr.AsString,
    DataModule2.Table1Stmonat.AsString,
    DataModule2.Table1Sttag.AsString,
    DataModule2.Table1Taufjahr.AsString,
    DataModule2.Table1Taufmonat.AsString,
    DataModule2.Table1Tauftag.AsString);
  DataModule2.Table1Alter.AsString := s;
  DataModule2.Table1.Post;
end;


procedure TForm1.DBEdit18Exit(Sender: TObject);
var
  s: string;
begin
  { The year of the death was left: the age is calculated again and the date is checked. }
  wt35;
  DataModule2.Table1.Edit;
  s := '';
  altersberechnung(
    DataModule2.Table1Gebtag.AsString,
    DataModule2.Table1Gebmonat.AsString,
    DataModule2.Table1Gebjahr.AsString,
    s,
    DataModule2.Table1Stjahr.AsString,
    DataModule2.Table1Stmonat.AsString,
    DataModule2.Table1Sttag.AsString,
    DataModule2.Table1Taufjahr.AsString,
    DataModule2.Table1Taufmonat.AsString,
    DataModule2.Table1Tauftag.AsString);
  DataModule2.Table1Alter.AsString := s;
  DataModule2.Table1.Post;
  datcheck(DBEdit16.Text, DBEdit17.Text, DBEdit18.Text);
end;


procedure TForm1.wt35;
var
  s: string;
begin
  { The name of the weekday of the death is shown in Label24. }
  s := '';
  Label24.Visible := False;
  if DataModule2.Table1Stjahr.AsString <> '' then
  begin
    s := AHNHelpers.WochentagName(DataModule2.Table1Sttag.AsString + '.' +
              DataModule2.Table1Stmonat.AsString + '.' +
              DataModule2.Table1Stjahr.AsString);
    if s <> '' then
    begin
      Label24.Caption := s;
      Label24.Visible := True;
    end;
  end;
end;

procedure TForm1.wt36;
var
  s: string;
begin
  { The name of the weekday of the burial is shown in Label25. }
  s := '';
  Label25.Visible := False;
  if DataModule2.Table1Begjahr.AsString <> '' then
  begin
    s := AHNHelpers.WochentagName(DataModule2.Table1Begtag.AsString + '.' +
              DataModule2.Table1Begmonat.AsString + '.' +
              DataModule2.Table1Begjahr.AsString);
    if s <> '' then
    begin
      Label25.Caption := s;
      Label25.Visible := True;
    end;
  end;
end;

procedure TForm1.wt33;
var
  s: string;
begin
  { The name of the weekday of the birth is shown in Label22. }
  s := '';
  Label22.Visible := False;
  if DataModule2.Table1Gebjahr.AsString <> '' then
  begin
    s := AHNHelpers.WochentagName(DataModule2.Table1Gebtag.AsString + '.' +
              DataModule2.Table1Gebmonat.AsString + '.' +
              DataModule2.Table1Gebjahr.AsString);
    if s <> '' then
    begin
      Label22.Caption := s;
      Label22.Visible := True;
    end;
  end;
end;

procedure TForm1.wt34;
var
  s: string;
begin
  { The name of the weekday of the baptism is shown in Label23. }
  s := '';
  Label23.Visible := False;
  if DataModule2.Table1Taufjahr.AsString <> '' then
  begin
    s := AHNHelpers.WochentagName(DataModule2.Table1Tauftag.AsString + '.' +
              DataModule2.Table1Taufmonat.AsString + '.' +
              DataModule2.Table1Taufjahr.AsString);
    if s <> '' then
    begin
      Label23.Caption := s;
      Label23.Visible := True;
    end;
  end;
end;

procedure TForm1.wt37;
var
  s: string;
begin
  { The name of the weekday of the church wedding is shown in Label69. }
  s := '';
  Label69.Visible := False;
  if DataModule2.Table5Hjahr.AsString <> '' then
  begin
    s := AHNHelpers.WochentagName(DataModule2.Table5Htag.AsString + '.' +
              DataModule2.Table5Hmonat.AsString + '.' +
              DataModule2.Table5Hjahr.AsString);
    if s <> '' then
    begin
      Label69.Caption := s;
      Label69.Visible := True;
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
  Label70.Visible := False;
  if DataModule2.Table5Sajahr.AsString <> '' then
  begin
    s := AHNHelpers.WochentagName(DataModule2.Table5Satag.AsString + '.' +
              DataModule2.Table5Samonat.AsString + '.' +
              DataModule2.Table5Sajahr.AsString);
    if s <> '' then
    begin
      Label70.Caption := s;
      Label70.Visible := True;
    end;
  end;
end;

procedure TForm1.wt39;
var
  s: string;
begin
  { The name of the weekday of the separation is shown in Label71. }
  s := '';
  Label71.Visible := False;
  if DataModule2.Table5Schjahr.AsString <> '' then
  begin
    s := AHNHelpers.WochentagName(DataModule2.Table5Schtag.AsString + '.' +
              DataModule2.Table5Schmonat.AsString + '.' +
              DataModule2.Table5Schjahr.AsString);
    if s <> '' then
    begin
      Label71.Caption := s;
      Label71.Visible := True;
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
  DataModule2.Table1.Edit;
  s := '';
  altersberechnung(
    DataModule2.Table1Gebtag.AsString,
    DataModule2.Table1Gebmonat.AsString,
    DataModule2.Table1Gebjahr.AsString,
    s,
    DataModule2.Table1Stjahr.AsString,
    DataModule2.Table1Stmonat.AsString,
    DataModule2.Table1Sttag.AsString,
    DataModule2.Table1Taufjahr.AsString,
    DataModule2.Table1Taufmonat.AsString,
    DataModule2.Table1Tauftag.AsString);
  DataModule2.Table1Alter.AsString := s;
  DataModule2.Table1.Post;
  datcheck(DBEdit12.Text, DBEdit13.Text, DBEdit14.Text);
end;


procedure TForm1.Verbindungeinfgen1Click(Sender: TObject);
var
  geschlecht: string[1];
begin
  { A new connection (a marriage) is created for the person. }
  if DetailsFrame.PersonenEntwurfAktiv then
    DetailsFrame.VerwerfePersonenEntwurf;
  DataModule2.Table12.Open;
  gIntWert111 := 0;
  gIntWert110 := 1;
  gIntWert18 := DataModule2.Table1Nummer.AsInteger;

  if Trim(DataModule2.Table1Geschlecht.AsString) = '' then
  begin
    ShowMessage('Bitte erst Geschlecht eingeben.');
    DBEdit7.SetFocus;
    gIntWert110 := 0;
    Exit;
  end;

  geschlecht := UpperCase(DataModule2.Table1Geschlecht.AsString);

  Form4.Caption := 'Verbindung einf' + #252 + 'gen';
  Form4.ShowModal;

  { The partner is a new person. }
  if Form4.radNeu.Checked then
  begin
    PageControl1.ActivePage := TabSheet3;
    if geschlecht = 'M' then
      DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbPartnerFrau)
    else
      DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbPartnerMann);
  end;

  { The partner is a person that is already known. }
  if Form4.radAuswahl.Checked then
  begin
    SetzeSuchTitel(staVerbindung, DataModule2.Table1Name.AsString,
      DataModule2.Table1Vornamen.AsString, '', '', False);
    TabSheet7.Show;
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
  { A person that is marked in the list is taken over into a connection
    or into the parents of the person. }
  if gModus = 'Verw' then
  begin
    gIntWert14 := DataModule2.Table9Nummer.AsInteger;
    Form13.Verwandtschaft1Click(Sender);
  end;

  { The connection is written - in both directions. }
  if gIntWert110 = 1 then
  begin
    personNummer := DataModule2.Table1Nummer.AsInteger;
    partnerNummer := DataModule2.Table9Nummer.AsInteger;

    DataModule2.Table10.Open;
    DataModule2.Table10.IndexName := '';
    DataModule2.Table5.First;
    while DataModule2.Table5Nummer.AsInteger = personNummer do
    begin
      if DataModule2.Table5Epnum.AsInteger = partnerNummer then
      begin
        ShowMessage('Verkn' + #252 + 'pfung schon vorhanden.');
        Form4.Close;
        PageControl1.ActivePage := TabSheet2;
        anzeigen;
        Exit;
      end;
      DataModule2.Table5.Next;
    end;

    DataModule2.Table10.Append;
    DataModule2.Table10Nummer.AsInteger := personNummer;
    DataModule2.Table10Epnum.AsInteger := partnerNummer;
    DataModule2.Table10Verbind.AsString := 'Eheschliessung';
    DataModule2.Table10Hqu.AsString := '';
    DataModule2.Table10Saqu.AsString := '';
    DataModule2.Table10Schqu.AsString := '';
    DataModule2.Table10.Post;

    DataModule2.Table10.Append;
    DataModule2.Table10Nummer.AsInteger := partnerNummer;
    DataModule2.Table10Epnum.AsInteger := personNummer;
    DataModule2.Table10Verbind.AsString := 'Eheschliessung';
    DataModule2.Table10Hqu.AsString := '';
    DataModule2.Table10Saqu.AsString := '';
    DataModule2.Table10Schqu.AsString := '';
    DataModule2.Table10.Post;
  end;

  { The marked person is a child of the person. }
  if gIntWert110 = 2 then
  begin
    personNummer := DataModule2.Table1Nummer.AsInteger;
    partnerNummer := 0;
    if Trim(StringGrid1.Cells[1, StringGrid1.Row]) <> '' then
      partnerNummer := StrToInt(StringGrid1.Cells[1, StringGrid1.Row]);

    markiert := DataModule2.Table9Nummer.AsInteger;
    DataModule2.Table9.IndexName := '';
    DataModule2.Table9.FindKey([gIntWert18]);
    geschlecht := Copy(DataModule2.Table9Geschlecht.AsString, 1, 1);
    DataModule2.Table9.FindKey([markiert]);
    DataModule2.Table9.Edit;
    if UpperCase(geschlecht) = 'M' then
    begin
      DataModule2.Table9Vater.AsInteger := personNummer;
      DataModule2.Table9Mutter.AsInteger := partnerNummer;
    end;
    if UpperCase(geschlecht) = 'W' then
    begin
      DataModule2.Table9Vater.AsInteger := partnerNummer;
      DataModule2.Table9Mutter.AsInteger := personNummer;
    end;
    DataModule2.Table9.Post;
  end;

  { The person becomes the father or the mother of the marked person. }
  if gIntWert111 = 1 then
  begin
    DataModule2.Table1.Edit;
    if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'M' then
      DataModule2.Table1Vater.AsInteger := DataModule2.Table9Nummer.AsInteger;
    if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'W' then
      DataModule2.Table1Mutter.AsInteger := DataModule2.Table9Nummer.AsInteger;
  end;

  Form4.Close;
  PageControl1.ActivePage := TabSheet2;
  gIntWert111 := 0;
  gIntWert110 := 0;
  anzeigen;
end;

procedure TForm1.Kinderentfernen1Click(Sender: TObject);
begin
  { The child that is marked in the list is not a child of the person
    any more: its father and its mother are set to zero. }
  if MessageDlg('als Kind entfernen ?' + #10 + #13 +
                StringGrid2.Cells[2, StringGrid2.Row],
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    DataModule2.Table7.First;
    while not DataModule2.Table7.Eof do
    begin
      if StrToInt(StringGrid2.Cells[1, StringGrid2.Row]) =
         DataModule2.Table7Nummer.AsInteger then
      begin
        DataModule2.Table7.Edit;
        DataModule2.Table7Vater.AsInteger := 0;
        DataModule2.Table7Mutter.AsInteger := 0;
        DataModule2.Table7.Post;
      end;
      DataModule2.Table7.Next;
    end;
  end;
  anzeigen;
end;

procedure TForm1.Kindereinfgen1Click(Sender: TObject);
var
  geschlecht: string;
  personNummer: Integer;
  partnerNummer: Integer;
begin
  { A new child is created. The dialog of the program asks whether the
    child is the child of the person alone or of the person and of the
    person that is marked in the list. }
  if DetailsFrame.PersonenEntwurfAktiv then
    DetailsFrame.VerwerfePersonenEntwurf;
  gIntWert110 := 2;
  gIntWert18 := DataModule2.Table1Nummer.AsInteger;
  geschlecht := Trim(DataModule2.Table1Geschlecht.AsString);
  if geschlecht = '' then
  begin
    gIntWert110 := 0;
    ShowMessage('Bitte zuerst Geschlecht eingeben.');
    DBEdit7.SetFocus;
    Exit;
  end;

  personNummer := DataModule2.Table1Nummer.AsInteger;

  Form4.Caption := 'Kind einf' + #252 + 'gen';
  Form4.ShowModal;

  partnerNummer := 0;

  { The child is the child of the person and of the marked person. }
  if Form4.radNeu.Checked then
  begin
    PageControl1.ActivePage := TabSheet3;
    DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbKind);
  end;

  { The marked person is the child of the person; the page of the
    connections is shown. }
  if Form4.radAuswahl.Checked then
  begin
    elem('aus');
    DataModule2.Table8.Open;
    DataModule2.Table8.IndexName := '';
    if Trim(StringGrid1.Cells[1, StringGrid1.Row]) <> '' then
    begin
      DataModule2.Table8.FindKey([StrToInt(StringGrid1.Cells[1, StringGrid1.Row])]);
      SetzeSuchTitel(staKind, DataModule2.Table1Name.AsString,
        DataModule2.Table1Vornamen.AsString, DataModule2.Table8Name.AsString,
        DataModule2.Table8Vornamen.AsString, True);
    end
    else
      SetzeSuchTitel(staKind, DataModule2.Table1Name.AsString,
        DataModule2.Table1Vornamen.AsString, '', '', False);
    TabSheet7.Show;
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
  personNummer := DataModule2.Table1Nummer.AsInteger;

  DataModule2.Table5.IndexName := 'num';
  DataModule2.Table5.FindKey([personNummer]);
  while DataModule2.Table5Nummer.AsInteger = personNummer do
  begin
    if DataModule2.Table5Epnum.AsInteger = APartnerNummer then
    begin
      ComboBox20.Text := DataModule2.Table5Hort.AsString;
      ComboBox21.Text := DataModule2.Table5Saort.AsString;
      ComboBox22.Text := DataModule2.Table5Schort.AsString;
      ComboBox23.Text := DataModule2.Table5Hqu.AsString;
      ComboBox24.Text := DataModule2.Table5Saqu.AsString;
      ComboBox25.Text := DataModule2.Table5Schqu.AsString;
      wt37;
      wt38;
      wt39;
      Break;
    end;
    DataModule2.Table5.Next;
    if DataModule2.Table5.Eof then
      Break;
  end;
end;

procedure TForm1.TabSheet4Exit(Sender: TObject);
var
  n: Integer;
begin
  { The marriage is written into the table of the marriages. }
  if DataModule2.Table5.State in [dsEdit, dsInsert] then
  begin
    try
      DataModule2.Table5.Post;
    except
    end;
  end;

  { The marriage that is marked in the list is written into the table of
    the connections of the other person as well. }
  if DataModule2.Table1.RecordCount > 1 then
    if Trim(StringGrid3.Cells[0, 0]) <> '' then
    begin
      DataModule2.Table10.IndexName := 'nm';
      DataModule2.Table38.IndexName := 'tit';
      n := StrToInt(StringGrid3.Cells[0, StringGrid3.Row]);
      if DataModule2.Table10.FindKey([n]) then
        while StrToInt(StringGrid3.Cells[0, StringGrid3.Row]) =
              DataModule2.Table10Nummer.AsInteger do
        begin
          if DataModule2.Table10Epnum.AsInteger =
             DataModule2.Table1Nummer.AsInteger then
          begin
            DataModule2.Table10.Edit;
            DataModule2.Table10Verbind.AsString := DBComboBox1.Text;
            DataModule2.Table10Htag.AsString := DBEdit35.Text;
            DataModule2.Table10Hmonat.AsString := DBEdit36.Text;
            DataModule2.Table10Hjahr.AsString := DBEdit37.Text;
            DataModule2.Table10Trauz.AsString := DBEdit38.Text;
            DataModule2.Table10Hqu.AsString := ComboBox23.Text;
            DataModule2.Table10Hort.AsString := ComboBox20.Text;
            DataModule2.Table10Satag.AsString := DBEdit39.Text;
            DataModule2.Table10Samonat.AsString := DBEdit41.Text;
            DataModule2.Table10Sajahr.AsString := DBEdit45.Text;
            DataModule2.Table10Satrauz.AsString := DBEdit46.Text;
            DataModule2.Table10Saqu.AsString := ComboBox24.Text;
            DataModule2.Table10Saort.AsString := ComboBox21.Text;
            DataModule2.Table10Schtag.AsString := DBEdit61.Text;
            DataModule2.Table10Schmonat.AsString := DBEdit62.Text;
            DataModule2.Table10Schjahr.AsString := DBEdit63.Text;
            DataModule2.Table10Schort.AsString := ComboBox22.Text;
            DataModule2.Table10Schqu.AsString := ComboBox25.Text;
            DataModule2.Table10.Post;
            Break;
          end;
          DataModule2.Table10.Next;
          if DataModule2.Table10.Eof then
            Break;
        end;
    end;

  gIntWert110 := 0;
end;

procedure TForm1.TabSheet7MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  { The dialog for the selection of a person is opened. }

  Form3.edtNameOderNummer.Text := '';

  Form3.ShowModal;

end;

procedure TForm1.TabSheet4Enter(Sender: TObject);
begin
  { The page shows the marriages of the person. }
  { W3: der Host meldet nur Rohdaten; die Originalregel steht im VM und
    das View setzt sein Label selbst. }
  MeldeEheTitel(DataModule2.Table1Name.AsString,
    DataModule2.Table1Vornamen.AsString);
  DataModule2.Table5.First;
  wt37;
  wt38;
  wt39;
  DBEdit35.SetFocus;
  ComboBox20.Text := '';
  ComboBox23.Text := '';
  ComboBox21.Text := '';
  ComboBox22.Text := '';
  ComboBox24.Text := '';
  ComboBox25.Text := '';
  StringGrid3Click(Sender);
end;

procedure TForm1.beenden1Click(Sender: TObject);
begin
  { The data protection is removed before the program is closed. }

  Datenschutzaus1.Click;

  PageControl1.ActivePage := TabSheet2;

  Form1.Close;

end;

procedure TForm1.TabSheet1MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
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
  if MessageDlg('als (Ehe-)Partner entfernen ?' + #10 + #13 +
                StringGrid1.Cells[2, StringGrid1.Row],
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    partnerNummer := StrToInt(StringGrid1.Cells[1, StringGrid1.Row]);
    eheNummer := 0;

    { The marriages with the partner are removed. }
    DataModule2.Table5.First;
    while not DataModule2.Table5.Eof do
    begin
      if DataModule2.Table5Epnum.AsInteger = partnerNummer then
      begin
        eheNummer := DataModule2.Table5Nummer.AsInteger;
        DataModule2.Table5.Delete;
      end;
      DataModule2.Table5.Next;
    end;

    DataModule2.Table1.FindKey([partnerNummer]);

    { The marriages of the person are removed as well. }
    DataModule2.Table5.First;
    while not DataModule2.Table5.Eof do
    begin
      if DataModule2.Table5Epnum.AsInteger = eheNummer then
        DataModule2.Table5.Delete;
      DataModule2.Table5.Next;
    end;

    DataModule2.Table1.FindKey([eheNummer]);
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
  { Original StringGrid4DblClick (005E7654): die markierte Person anzeigen. }
  DataModule2.Table1.FindKey([ANummer]);
  PageControl1.ActivePage := TabSheet2;
  anzeigen;
end;

procedure TForm1.BruderEntwurfBeginnen;
begin
  if (DataModule2.Table1Vater.AsInteger <= 0) and
     (DataModule2.Table1Mutter.AsInteger <= 0) then
  begin
    MessageDlg('Fuer einen Geschwisterentwurf muss mindestens ein Elternteil bekannt sein.',
      mtInformation, [mbOK], 0);
    Exit;
  end;
  PageControl1.ActivePage := TabSheet3;
  DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbBruder);
end;

procedure TForm1.SchwesterEntwurfBeginnen;
begin
  if (DataModule2.Table1Vater.AsInteger <= 0) and
     (DataModule2.Table1Mutter.AsInteger <= 0) then
  begin
    MessageDlg('Fuer einen Geschwisterentwurf muss mindestens ein Elternteil bekannt sein.',
      mtInformation, [mbOK], 0);
    Exit;
  end;
  PageControl1.ActivePage := TabSheet3;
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
    AuswahlPersonOeffnen(Self, DBGrid1.Fields[0].AsInteger);
  if Key = 27 then
    AuswahlZurueck(Self);
end;

procedure TForm1.TabSheet5Enter(Sender: TObject);
var
  anzahl, i: Integer;
  person, vater, mutter, mutter2: Integer;
  s1, s2, s3, s4, s5: string;
  zeile: Integer;
begin
  { Die Geschwister der Person werden gesucht. }
  if DataModule2.Table1.RecordCount <= 1 then
    Exit;

  { Schritt 6: der Host meldet nur die Rohdaten. Der Doppelklick-Weg
    (OnPersonOeffnen) ist in der FormCreate verdrahtet, die Originalregel
    steht im ViewModel, den Satz setzt der View selbst. }
  MeldeGeschwisterTitel(DataModule2.Table1Name.AsString,
    DataModule2.Table1Vornamen.AsString,
    DataModule2.Table1Gebtag.AsString, DataModule2.Table1Gebmonat.AsString,
    DataModule2.Table1Gebjahr.AsString, DataModule2.Table1Tauftag.AsString,
    DataModule2.Table1Taufmonat.AsString, DataModule2.Table1Taufjahr.AsString,
    TabSheet5.Width);

  s1 := '';
  s2 := '';
  s3 := '';
  s4 := '';
  s5 := '';
  person := DataModule2.Table1Nummer.AsInteger;
  vater := DataModule2.Table1Vater.AsInteger;
  mutter := DataModule2.Table1Mutter.AsInteger;

  DataModule2.Table12.Open;
  DataModule2.Table10.Open;
  DataModule2.Table10.IndexName := 'num';

  { The children of the father: the ones of the mother and the others. }
  if vater > 0 then
    if DataModule2.Table10.FindKey([vater]) then
      repeat
        if DataModule2.Table10Nummer.AsInteger <> vater then
          Break;
        if DataModule2.Table10Epnum.AsInteger = mutter then
          s1 := AnhaengeNummerKette(
            DataModule2.Table10Epnum.AsInteger, s1)
        else
          s2 := AnhaengeNummerKette(
            DataModule2.Table10Epnum.AsInteger, s2);
        DataModule2.Table10.Next;
      until DataModule2.Table10.Eof;

  { The children of the mother. }
  if mutter > 0 then
    if DataModule2.Table10.FindKey([mutter]) then
      repeat
        if DataModule2.Table10Nummer.AsInteger <> mutter then
          Break;
        if DataModule2.Table10Epnum.AsInteger = vater then
          s3 := AnhaengeNummerKette(
            DataModule2.Table10Epnum.AsInteger, s3)
        else
          s4 := AnhaengeNummerKette(
            DataModule2.Table10Epnum.AsInteger, s4);
        DataModule2.Table10.Next;
      until DataModule2.Table10.Eof;

  { Das Gitter wird geleert: der Host meldet die Leerung, die Sicht fuehrt
    sie selbst aus. }
  MeldeGeschwisterLeeren;


  zeile := 1;

  { The siblings of the father. }
  if vater > 0 then
  begin
    DataModule2.Table8.Open;
    DataModule2.Table8.IndexName := 'vat';
    if DataModule2.Table8.FindKey([vater]) then
      geschw(person, vater, mutter, vater, 'vater', s5, s3, s4, zeile);
  end;

  { The siblings of the mother. }
  if mutter > 0 then
  begin
    DataModule2.Table8.Open;
    DataModule2.Table8.IndexName := 'mut';
    if DataModule2.Table8.FindKey([mutter]) then
      geschw(person, vater, mutter, mutter, 'mutter', s5, s3, s4, zeile);
  end;

  { The children of the father that do not have the same mother are
    half siblings. }
  if Length(s2) > 0 then
  begin
    anzahl := Length(s2) div 6;
    for i := 1 to anzahl do
    begin
      DataModule2.Table8.Open;
      DataModule2.Table8.IndexName := 'mut';
      mutter2 := StrToInt(Copy(s2, 6 * (i - 1) + 1, 6));
      if mutter2 > 0 then
        if DataModule2.Table8.FindKey([mutter2]) then
          repeat
            if DataModule2.Table8Mutter.AsInteger <> person then
            begin
              { Schritt 6: Rohdaten an die Kette; S-Zeilen bekommen ihr
                Kennungsmerkmal wie das Original als Konstante mit. }
              MeldeGeschwisterZeile(zeile, DataModule2.Table8Nummer.AsInteger,
                DataModule2.Table8Name.AsString,
                DataModule2.Table8Vornamen.AsString,
                DataModule2.Table8Gebjahr.AsString,
                DataModule2.Table8Taufjahr.AsString,
                DataModule2.Table8Stjahr.AsString,
                DataModule2.Table8Begjahr.AsString, 'S', 0, 0, 0, 'S');
              Inc(zeile);
            end;
            DataModule2.Table8.Next;
          until DataModule2.Table8Mutter.AsInteger <> mutter2;
    end;
  end;

  { The children of the mother that do not have the same father. }
  if Length(s4) > 0 then
  begin
    anzahl := Length(s4) div 6;
    for i := 1 to anzahl do
    begin
      DataModule2.Table8.Open;
      DataModule2.Table8.IndexName := 'vat';
      mutter2 := StrToInt(Copy(s4, 6 * (i - 1) + 1, 6));
      if mutter2 > 0 then
        if DataModule2.Table8.FindKey([mutter2]) then
          repeat
            if DataModule2.Table8Vater.AsInteger <> person then
            begin
              { Schritt 6: Rohdaten an die Kette; S-Zeilen bekommen ihr
                Kennungsmerkmal wie das Original als Konstante mit. }
              MeldeGeschwisterZeile(zeile, DataModule2.Table8Nummer.AsInteger,
                DataModule2.Table8Name.AsString,
                DataModule2.Table8Vornamen.AsString,
                DataModule2.Table8Gebjahr.AsString,
                DataModule2.Table8Taufjahr.AsString,
                DataModule2.Table8Stjahr.AsString,
                DataModule2.Table8Begjahr.AsString, 'S', 0, 0, 0, 'S');
              Inc(zeile);
            end;
            DataModule2.Table8.Next;
          until DataModule2.Table8Vater.AsInteger <> mutter2;
    end;
  end;

  tabenab;
  Label19.Visible := False;

  { The person that was worked on is looked for again. }
  DataModule2.Table1.Open;
  DataModule2.Table1.First;
  DataModule2.Table1.IndexName := '';
  DataModule2.Table1.FindKey([person]);
  anzeigen;
end;


procedure TForm1.geschw(ANummer, AVater: Integer; AMutter, AVater2: Integer;
  AArt, AText: string; var A1, A2: string; var A3: Integer);
begin
  { Die Geschwister der Person werden gesucht.  Die Tabelle der Verbindungen
    (Table8) steht dabei auf dem ersten Kind; sie wird hier durchlaufen.

    A1 sammelt die Nummern der Geschwister, A2 die Nummern der Eltern der
    Geschwister und A3 zaehlt die Zeilen des Gitters.

    Schritt 6: Der Host meldet nur die Zeilen-Rohdaten und die Kenngroessen
    der Originalregel. Die G/H-Regel steht im ViewModel; der Zustand AAktuell
    wird nicht mehr durchgereicht, weil die Kennung bei vater/mutter immer
    frisch gebaut wird (AText steckt hier in der unverbrauchten Kette s5).
    Die Zahlkette ist der neutrale AnhaengeNummerKette. }
  repeat
    if DataModule2.Table8.FieldByName(AArt).AsInteger <> AVater2 then
      Break;

    if DataModule2.Table8Nummer.AsInteger <> ANummer then
    begin
      A1 := AnhaengeNummerKette(
        DataModule2.Table8Nummer.AsInteger, A1);

      if AArt = 'vater' then
      begin
        if DataModule2.Table8Vater.AsInteger > 0 then
          A2 := AnhaengeNummerKette(
            DataModule2.Table8Vater.AsInteger, A2);
      end;

      if AArt = 'mutter' then
      begin
        if DataModule2.Table8Mutter.AsInteger > 0 then
          A2 := AnhaengeNummerKette(
            DataModule2.Table8Mutter.AsInteger, A2);
      end;

      { "G" steht fuer volle Geschwister, "H" fuer Halbgeschwister. Die G/H-
        Regel steht im ViewModel, die Sicht schreibt die fuenf Spalten. }
      MeldeGeschwisterZeile(A3, DataModule2.Table8Nummer.AsInteger,
        DataModule2.Table8Name.AsString,
        DataModule2.Table8Vornamen.AsString,
        DataModule2.Table8Gebjahr.AsString,
        DataModule2.Table8Taufjahr.AsString,
        DataModule2.Table8Stjahr.AsString,
        DataModule2.Table8Begjahr.AsString, AArt, AMutter,
        DataModule2.Table8Vater.AsInteger, DataModule2.Table8Mutter.AsInteger,
        AText);
      Inc(A3);
    end;

    DataModule2.Table8.Next;
  until DataModule2.Table8.Eof;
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
  anzahl, anzahlEhen, i, j, spalte, zeile: Integer;
  ehen: array[1..10] of Integer;
  geschlecht: string;
  s: string;
begin
  { The children of the person are shown in StringGrid2, their number in
    Label7. The number of the marriage of the parents is shown as a Roman
    numeral in the last column. }
  anzahl := DataModule2.Table1.RecordCount;
  if anzahl < 2 then
  begin
    for spalte := 0 to StringGrid2.ColCount do
      for zeile := 0 to StringGrid2.RowCount do
        StringGrid2.Cells[spalte, zeile] := '';
    StringGrid2.RowCount := 0;
    Label7.Caption := 'Keine Kinder';
  end
  else
  begin
    { Children that were born after the given year are not shown. }
    if gJahresFilter > 1 then
    begin
      DataModule2.Table7.Filter := jahrFilterText(gJahresFilter);
      DataModule2.Table7.Filtered := True;
      DBText1.Color := clYellow;
    end;

    { The numbers of the spouses of the marriages are collected; they are
      needed to find the marriage of the parents of a child. }
    DataModule2.Table5.First;
    i := 1;
    anzahlEhen := 0;
    while not DataModule2.Table5.Eof do
    begin
      ehen[i] := DataModule2.Table5Epnum.AsInteger;
      DataModule2.Table5.Next;
      anzahlEhen := i;
      Inc(i);
    end;

    { The children are looked for under the father or under the mother. }
    geschlecht := UpperCase(DataModule2.Table1Geschlecht.AsString);
    if geschlecht = 'M' then
      DataModule2.Table7.IndexFieldNames := 'Vater;indj'
    else if geschlecht = 'W' then
      DataModule2.Table7.IndexFieldNames := 'Mutter;indj';

    anzahl := DataModule2.Table7.RecordCount;
    if anzahl = 0 then
      Label7.Caption := 'Keine Kinder'
    else if anzahl = 1 then
      Label7.Caption := '1 Kind'
    else
      Label7.Caption := IntToStr(anzahl) + ' Kinder';

    for spalte := 0 to StringGrid2.ColCount do
      for zeile := 0 to StringGrid2.RowCount do
        StringGrid2.Cells[spalte, zeile] := '';

    DataModule2.Table7.First;
    i := 0;
    while (i < anzahl) and not DataModule2.Table7.Eof do
    begin
      StringGrid2.Cells[1, i] := Format('%6s', [IntToStr(DataModule2.Table7Nummer.AsInteger)]);
      StringGrid2.Cells[2, i] := DataModule2.Table7Name.AsString + ' ' +
                               DataModule2.Table7Vornamen.AsString;
      if Trim(DataModule2.Table7Gebjahr.AsString) <> '' then
        StringGrid2.Cells[3, i] := '* ' + DataModule2.Table7Gebjahr.AsString
      else if Trim(DataModule2.Table7Taufjahr.AsString) <> '' then
        StringGrid2.Cells[3, i] := '~ ' + DataModule2.Table7Taufjahr.AsString;
      if Trim(DataModule2.Table7Stjahr.AsString) <> '' then
        StringGrid2.Cells[4, i] := '+ ' + DataModule2.Table7Stjahr.AsString
      else if Trim(DataModule2.Table7Begjahr.AsString) <> '' then
        StringGrid2.Cells[4, i] := '# ' + DataModule2.Table7Begjahr.AsString;

      { The marriage of the parents is searched. }
      for j := 1 to anzahlEhen do
      begin
        if geschlecht = 'M' then
        begin
          if (DataModule2.Table7Mutter.AsInteger > 0) and
             (DataModule2.Table7Mutter.AsInteger = ehen[j]) then
          begin
            roem(j, s);
            StringGrid2.Cells[5, i] := '   ' + s;
            Break;
          end;
        end
        else if geschlecht = 'W' then
        begin
          if (DataModule2.Table7Vater.AsInteger > 0) and
             (DataModule2.Table7Vater.AsInteger = ehen[j]) then
          begin
            roem(j, s);
            StringGrid2.Cells[5, i] := '   ' + s;
            Break;
          end;
        end;
      end;

      Inc(i);
      DataModule2.Table7.Next;
    end;
  end;
end;

procedure TForm1.eltanz;
var
  s1, s2, s3: string;
begin
  { The parents of the person are shown: the father in Edit1, the mother
    in Edit2. The number of the person is written in front of the name,
    right aligned in six characters. }
  Edit1.Text := '';
  Edit2.Text := '';
  DataModule2.Table8.IndexName := '';

  { Model liest die Eltern, ViewModel baut die Zeile auf (Nr. rechtsbuendig). }
  if DataModule2.Table8.FindKey([DataModule2.Table1Vater.AsInteger]) then
    Edit1.Text := TAnzeigeViewModel.ElternZeile(
      DataModule2.Table8Nummer.AsInteger, DataModule2.Table8Name.AsString,
      DataModule2.Table8Vornamen.AsString);

  if DataModule2.Table8.FindKey([DataModule2.Table1Mutter.AsInteger]) then
    Edit2.Text := TAnzeigeViewModel.ElternZeile(
      DataModule2.Table8Nummer.AsInteger, DataModule2.Table8Name.AsString,
      DataModule2.Table8Vornamen.AsString);
end;

procedure TForm1.StringGrid1DblClick(Sender: TObject);
begin
  { The person that is marked in the list is shown. }
  if Trim(StringGrid1.Cells[1, StringGrid1.Row]) <> '' then
    DataModule2.Table1.FindKey([StrToInt(StringGrid1.Cells[1, StringGrid1.Row])]);
  gIntWert18 := DataModule2.Table1Nummer.AsInteger;
  anzeigen;
end;

procedure TForm1.StringGrid2DblClick(Sender: TObject);
begin
  { The person that is marked in the list is shown. }
  if Trim(StringGrid2.Cells[1, StringGrid2.Row]) <> '' then
    DataModule2.Table1.FindKey([StrToInt(StringGrid2.Cells[1, StringGrid2.Row])]);
  gIntWert18 := DataModule2.Table1Nummer.AsInteger;
  anzeigen;
end;

procedure TForm1.Edit1DblClick(Sender: TObject);
begin
  //005DCBD4: Person der Nummer in Edit1 in der Haupttabelle suchen.
  if Trim(Edit1.Text) <> '' then
    DataModule2.Table1.FindKey([StrToInt(Copy(Edit1.Text, 1, 6))]);
  anzeigen;
end;

procedure TForm1.Edit2DblClick(Sender: TObject);
begin
  { The number of the mother is entered in Edit2; on a double click the
    person is looked for and shown. }
  if Trim(Edit2.Text) <> '' then
    DataModule2.Table1.FindKey([StrToInt(Copy(Edit2.Text, 1, 6))]);
  anzeigen;
end;

procedure TForm1.DatensatzNr1Click(Sender: TObject);
var
  s: string;
begin
  { The record with the given number is looked for. }
  PageControl1.ActivePage := TabSheet2;
  if InputQuery('Datensatz suchen', 'Datensatz-Nr.: ', s) then
  begin
    try
      DataModule2.Table1.IndexName := '';
      DataModule2.Table1.FindKey([StrToInt(s)]);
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
begin
  { (005D9778) Datenpruefung: durchlaeuft alle Personen in Table1 und
    schreibt plausibilisierte Auffaelligkeiten in StringGrid5. Der
    aeussere Frame hat 128 verwaltete Slots, Handler 005DC411; der
    innere Fortschritts-Frame 005D99AD/005DC313; der Schleifen-Frame
    005D9A3C ist eine except-Klausel (005DC239). }
  try
    //005D979B-005D97A5: Modus 'DatP' merken, Table12 (0C8) oeffnen.
    gModus := 'DatP';                        //005D97A5 (@LStrAsg)
    DataModule2.Table12.Open;                       //005D97B7
    //005D97BC-005D97DC: Registerkarte 2 und 'aus1'-Menu aktivieren.
    PageControl1.ActivePage := TabSheet2;           //005D97CE
    aus1.Click;                                     //005D97DE
    //005D97E1-005D97F3: Nummer der Startperson merken und speichern.
    nr := DataModule2.Table1Nummer.AsInteger;       //005D97F3 ([ebp-8])
    speich1;                                        //005D97F9
    //005D97FE-005D9833: Abbrechen wenn keine Daten vorhanden sind.
    if (nr <= 0) or (DataModule2.Table1.RecordCount <= 0) then //005D9812/005D9827
    begin
      ShowMessage('Keine Daten verf' + #252 + 'gbar.'); //005D982E
      Exit;                                         //->005DC392
    end;
    //005D9838-005D9855: Refresh wenn das Eof-Flag (Byte 0A1) gesetzt ist.
    if DataModule2.Table1.Eof then
      Form1.Refresh;                                //005D9850
    //005D9857-005D98ED: Tabs deaktivieren und alle gebrauchten
    //Tabellen mit ihren Indizes oeffnen.
    errCnt := 0;                                    //005D985D ([ebp-14])
    tabdisab;                                       //005D985D
    DataModule2.Table10.Open;                       //005D986F
    DataModule2.Table10.IndexName := 'num';         //005D9886
    DataModule2.Table1.Open;                        //005D9895
    DataModule2.Table1.IndexName := '';             //005D98A6
    DataModule2.Table1.First;                       //005D98B5
    DataModule2.Table17.Open;                       //005D98C7
    DataModule2.Table17.IndexName := '';            //005D98DB
    DataModule2.Table17.First;                      //005D98ED
    lab18ein;                                       //005D98F7
    //005D98FC-005D9941: Fortschrittsanzeige zuruecksetzen.
    Label18.Caption := '0 %';                       //005D990C ([Form1+400])
    Label18.Refresh;                                //005D991C
    Label19.Caption := 'Datenpr' + #252 + 'fung            '; //005D9931 ([+404])
    Label19.Refresh;                                //005D9941
    total := DataModule2.Table1.RecordCount;        //005D9958 ([ebp-0C], vtbl+14C)
    doneCnt := 0;                                   //005D995D ([ebp-10])
    Label18.Caption := IntToStr(Round(doneCnt / total * 100)) + ' %'; //005D9998
    Label18.Refresh;                                //005D99A8
    try
      //005D99AD-005D9A30: Sanduhr und Kopfzeile 'Plausibilitaet'.
      Screen.Cursor := crHourGlass;                 //005D99C6 (dx=0FFF5)
      StringGrid5.RowCount := 1;                    //005D99D9
      StringGrid5.Cells[0, 0] := 'Plausibilit' + #228 + 't'; //005D99F5
      StringGrid5.Cells[1, 0] := ' ';                //005D9A11
      StringGrid5.Cells[1, 1] := ' ';                //005D9A30
      //005D9A3A-005D9A45: Schleifen-Frame mit except-Klausel
      //Handler 005DC239 -> @HandleAnyException, Resume 005DC26E.
      while True do
      begin
        try
          //005D9A48-005D9A93: Fortschritt in Prozent auf Label18.
          Inc(doneCnt);
          Label18.Caption := IntToStr(Round(doneCnt / total * 100)) + ' %'; //005D9A83
          Label18.Refresh;                              //005D9A93
          //005D9A98-005D9AAA: Nummer der aktuellen Person merken.
          curNr := DataModule2.Table1Nummer.AsInteger;  //005D9AAA ([ebp-18])
          //005D9AAD-005D9D28: Trennzeichen in den Namensfeldern.
          //@LStrPos(needle, haystack): Posicher > 0 -> Fehlerzeile.
          if Pos('/', DataModule2.Table1Name.AsString) > 0 then
            gitterZeile(IntToStr(curNr), '/ in Name', errCnt);          //005D9AF8
          if Pos(',', DataModule2.Table1Name.AsString) > 0 then
            gitterZeile(IntToStr(curNr), ', in Name', errCnt);          //005D9B48
          if Pos('/', DataModule2.Table1Vornamen.AsString) > 0 then
            gitterZeile(IntToStr(curNr), '/ in Vorname', errCnt);       //005D9B98
          if Pos(',', DataModule2.Table1Vornamen.AsString) > 0 then
            gitterZeile(IntToStr(curNr), ', in Vorname', errCnt);       //005D9BE8
          if Pos(',', DataModule2.Table1Gebort.AsString) > 0 then
            gitterZeile(IntToStr(curNr), ', in Geburtsort', errCnt);    //005D9C38
          if Pos(',', DataModule2.Table1Taufort.AsString) > 0 then
            gitterZeile(IntToStr(curNr), ', in Taufort', errCnt);       //005D9C88
          if Pos(',', DataModule2.Table1Stort.AsString) > 0 then
            gitterZeile(IntToStr(curNr), ', in Sterbeort', errCnt);     //005D9CD8
          if Pos(',', DataModule2.Table1Begort.AsString) > 0 then
            gitterZeile(IntToStr(curNr), ', in Bestattungsort', errCnt);//005D9D28
          //005D9D2D-005D9D83: Geschlecht muss einen der Buchstaben
          //M/W/X enthalten ('MWX'), sonst Fehlerzeile.
          if Pos('MWX', UpperCase(DataModule2.Table1Geschlecht.AsString)) = 0 then
            gitterZeile(IntToStr(curNr), 'Geschlecht fehlend oder falsch', errCnt); //005D9D83
          //005D9D88-005D9E2F: Rufname (600) muss im Vornamen (544)
          //enthalten sein - aber nur wenn er nicht leer ist.
          if (Trim(DataModule2.Table1Rufname.AsString) <> '') and
             (Pos(Trim(DataModule2.Table1Rufname.AsString),
                  DataModule2.Table1Vornamen.AsString) = 0) then
            gitterZeile(IntToStr(curNr), 'Rufname nicht in Vornamen enthalten', errCnt); //005D9E2F
          //005D9E34-005D9F65: Vater-Nummer (538): FindKey in Table17
          //(13C), Selbstverweis und Geschlecht des Vaters ('M').
          if DataModule2.Table1Vater.AsInteger > 0 then
          begin
            DataModule2.Table17.FindKey([DataModule2.Table1Vater.AsInteger]); //005D9E82
            if DataModule2.Table1Vater.AsInteger = curNr then               //005D9E9C
              gitterZeile(IntToStr(DataModule2.Table17Nummer.AsInteger),
                'Vater identisch mit Kind', errCnt);                       //005D9EC9
            if UpperCase(DataModule2.Table17Geschlecht.AsString) <> 'M' then //005D9F07
              gitterZeile(IntToStr(curNr),
                'Geschlecht des Vaters [ = ' +
                IntToStr(DataModule2.Table17Nummer.AsInteger) +
                '] fehlend oder falsch', errCnt);                          //005D9F65 (@LStrCatN 3)
          end;
          //005D9F6A-005DA09B: Mutter-Nummer (53C) analog mit 'W'.
          if DataModule2.Table1Mutter.AsInteger > 0 then
          begin
            DataModule2.Table17.FindKey([DataModule2.Table1Mutter.AsInteger]); //005D9FB8
            if DataModule2.Table1Mutter.AsInteger = curNr then               //005D9FD2
              gitterZeile(IntToStr(DataModule2.Table17Nummer.AsInteger),
                'Mutter identisch mit Kind', errCnt);                      //005D9FFF
            if UpperCase(DataModule2.Table17Geschlecht.AsString) <> 'W' then //005DA03D
              gitterZeile(IntToStr(curNr),
                'Geschlecht der Mutter [ = ' +
                IntToStr(DataModule2.Table17Nummer.AsInteger) +
                '] fehlend oder falsch', errCnt);                          //005DA09B
          end;
          //005DA0A0-005DA21C: Ehepartner-Pruefung ueber Table5 (80).
          //Wenn Partner vorhanden sind, wird ucase(Geschlecht) der
          //Startperson mit dem des Partners verglichen - gleich =
          //Warnung. Table5 wird ueber Index 'num' und FindKey(curNr)
          //durchlaufen, danach Table1 auf curNr zurueckgesetzt.
          if DataModule2.Table5.RecordCount > 0 then //005DA0B7
          begin
            ucase(DataModule2.Table1Geschlecht.AsString, sSex); //005DA0E1
            DataModule2.Table5.IndexName := 'num';  //005DA0F8
            DataModule2.Table5.First;               //005DA10A
            if DataModule2.Table5.FindKey([curNr]) then //005DA13B
            begin
              while True do
              begin
                epNr := DataModule2.Table5Epnum.AsInteger; //005DA175
                DataModule2.Table1.FindKey([epNr]); //005DA177
                ucase(DataModule2.Table1Geschlecht.AsString, sPartnerSex); //005DA1A3
                if sPartnerSex = sSex then          //005DA1B6
                  gitterZeile(IntToStr(curNr), 'Warnung: EP gleichgeschlechtlich', errCnt); //005DA1D4
                DataModule2.Table5.Next;            //005DA1E6
                if DataModule2.Table5.Eof then
                  Break;                            //005DA1FF
                if DataModule2.Table5Nummer.AsInteger <> curNr then //005DA216
                  Break;
              end;
            end;
          end;
          //005DA21C-005DA23E: Table1 wieder auf die Startperson setzen.
          DataModule2.Table1.FindKey([curNr]);      //005DA23E
          //005DA282-005DA331: 'lebt ?' mit Sterbe-/Begr.-Daten.
          if UpperCase(DataModule2.Table1Lebt.AsString) = 'J' then //005DA27C
          begin
            if (Trim(DataModule2.Table1Stjahr.AsString) <> '') or
               (Trim(DataModule2.Table1Stort.AsString) <> '') or
               (Trim(DataModule2.Table1Begjahr.AsString) <> '') or
               (Trim(DataModule2.Table1Begort.AsString) <> '') then //005DA304
              gitterZeile(IntToStr(curNr),
                'lebt ? ; Sterbe-/Begr.-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DA331
          end;
          //005DA336-005DA880: direkte Jahresvergleiche. Die Jahre
          //sind 4-stellige Strings; @LStrCmp ist daher numerisch
          //quivalent. Quirk: @LStrCmp(frueher, spaeter) mit jbe zum
          //Ueberspringen, d.h. Meldung bei frueher > spaeter.
          if (Trim(DataModule2.Table1Gebjahr.AsString) <> '') and
             (Trim(DataModule2.Table1Stjahr.AsString) <> '') and
             (DataModule2.Table1Gebjahr.AsString >
              DataModule2.Table1Stjahr.AsString) then
            gitterZeile(IntToStr(curNr),
              'Geburts-/Sterbedaten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DA3EC
          if (Trim(DataModule2.Table1Gebjahr.AsString) <> '') and
             (Trim(DataModule2.Table1Begjahr.AsString) <> '') and
             (DataModule2.Table1Gebjahr.AsString >
              DataModule2.Table1Begjahr.AsString) then
            gitterZeile(IntToStr(curNr),
              'Geburts-/Bestatt.-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DA4A7
          if (Trim(DataModule2.Table1Taufjahr.AsString) <> '') and
             (Trim(DataModule2.Table1Stjahr.AsString) <> '') and
             (DataModule2.Table1Taufjahr.AsString >
              DataModule2.Table1Stjahr.AsString) then
            gitterZeile(IntToStr(curNr),
              'Tauf-/Sterbedaten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DA562
          if (Trim(DataModule2.Table1Taufjahr.AsString) <> '') and
             (Trim(DataModule2.Table1Begjahr.AsString) <> '') and
             (DataModule2.Table1Taufjahr.AsString >
              DataModule2.Table1Begjahr.AsString) then
            gitterZeile(IntToStr(curNr),
              'Tauf-/Bestatt.-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DA61D
          //005DA622-005DA6E2: Alterspruefung: Sterbejahr - Geburtsjahr > 110 ($6E).
          if (Trim(DataModule2.Table1Gebjahr.AsString) <> '') and
             (Trim(DataModule2.Table1Stjahr.AsString) <> '') and
             (StrToInt(Trim(DataModule2.Table1Stjahr.AsString)) -
              StrToInt(Trim(DataModule2.Table1Gebjahr.AsString)) > 110) then //005DA6B5
            gitterZeile(IntToStr(curNr),
              'Geburts-/Sterbedaten ' + #252 + 'berpr' + #252 + 'fen (Alter)', errCnt); //005DA6E2
          //005DA6E7-005DA880: exakte Datumspruefung Sterbe-/Bestattung
          //via StrToDate('TT.MM.JJJJ'); ein Parsefehler wird im
          //lokalen try/except (005DA733/005DA88F) still verschluckt.
          if (Trim(DataModule2.Table1Stjahr.AsString) <> '') and
             (Trim(DataModule2.Table1Begjahr.AsString) <> '') then
          begin
            try
              if StrToDate(DataModule2.Table1Begtag.AsString + '.' +
                           DataModule2.Table1Begmonat.AsString + '.' +
                           DataModule2.Table1Begjahr.AsString) -
                 StrToDate(DataModule2.Table1Sttag.AsString + '.' +
                           DataModule2.Table1Stmonat.AsString + '.' +
                           DataModule2.Table1Stjahr.AsString) < 0 then //005DA853
                gitterZeile(IntToStr(curNr),
                  'Sterbe-/Bestattungsdaten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DA880
            except
              //005DA88F -> @DoneExcept: Parsefehler ignorieren.
            end;
          end;
          //005DA899-005DA8AB: Nummer der Startperson erneut merken;
          //[ebp-1C] ist die Bezugsnummer aller folgenden Pruefungen.
          nr2 := DataModule2.Table1Nummer.AsInteger;   //005DA8AB
          //005DA8AB-005DAF4B: Vater-Seite der Kind-vor-Eltern-
          //Pruefungen. Bezugsnummer ist nr2 ([ebp-1C]), die nach
          //der Wiederherstellung erneut gelesen wurde. Die
          //Vater-Saetze werden per FindKey(Table1Vater) in Table1
          //aufgesucht; die drei Monats-/Jahrespruefungen haben
          //jeweils einen eigenen stillen except (005DAB8E,
          //005DAD69, 005DAF41).
          if DataModule2.Table1Vater.AsInteger > 0 then //005DA8C2
          begin
            if Trim(DataModule2.Table1Gebjahr.AsString) <> '' then //005DA8F8
            begin
              childYear := StrToInt(Trim(DataModule2.Table1Gebjahr.AsString)); //005DA921 (ebx)
              if Trim(DataModule2.Table1Gebmonat.AsString) <> '' then //005DA953
              begin
                //005DA959-005DAA09: Geburtsjahr des Vaters.
                DataModule2.Table1.FindKey([DataModule2.Table1Vater.AsInteger]); //005DA98A
                if (Trim(DataModule2.Table1Gebjahr.AsString) <> '') and
                   (childYear <= StrToInt(Trim(DataModule2.Table1Gebjahr.AsString))) then //005DA9E6
                  gitterZeile(IntToStr(nr2), 'Kind vor Vater geboren', errCnt); //005DAA04
                //005DAA09-005DAB98: 'Vater > 9 Monate tot' auf
                //Basis von Jahr*12+Monat (shl 2; lea [ebx+ebx*2]).
                if Trim(DataModule2.Table1Stjahr.AsString) <> '' then //005DAA39
                begin
                  if Trim(DataModule2.Table1Stmonat.AsString) <> '' then //005DAA6F
                  begin
                    try
                      fatherMonths := StrToInt(Trim(DataModule2.Table1Stjahr.AsString)) * 12 +
                                      StrToInt(Trim(DataModule2.Table1Stmonat.AsString)); //005DAADE
                      DataModule2.Table1.FindKey([nr2]);                  //005DAAF5
                      childMonths := StrToInt(Trim(DataModule2.Table1Gebjahr.AsString)) * 12 +
                                     StrToInt(Trim(DataModule2.Table1Gebmonat.AsString)); //005DAB48
                      if childMonths - fatherMonths > 9 then              //005DAB4F
                        gitterZeile(IntToStr(nr2),
                          'Vater bei Geb.d.Kindes > 9 Mon.tot', errCnt);  //005DAB7C
                    except
                      //005DAB8E -> @DoneExcept.
                    end;
                  end
                  else
                  begin
                    //005DAB9D-005DAF4B: fathers Sterbemonat leer -
                    //Geburtsjahr erneut pruefen, dann '>= 1 Jahr tot'.
                    DataModule2.Table1.FindKey([nr2]);                    //005DABBF
                    DataModule2.Table1.FindKey([DataModule2.Table1Vater.AsInteger]); //005DABF5
                    if (Trim(DataModule2.Table1Gebjahr.AsString) <> '') and
                       (childYear <= StrToInt(Trim(DataModule2.Table1Gebjahr.AsString))) then //005DAC51
                      gitterZeile(IntToStr(nr2), 'Kind vor Vater geboren', errCnt); //005DAC6F
                    if Trim(DataModule2.Table1Stjahr.AsString) <> '' then //005DACA4
                    begin
                      try
                        deathYear := StrToInt(Trim(DataModule2.Table1Stjahr.AsString)); //005DACD6
                        DataModule2.Table1.FindKey([nr2]);                 //005DACFF
                        if StrToInt(Trim(DataModule2.Table1Gebjahr.AsString)) -
                           deathYear - 1 >= 0 then                        //005DAD2A
                          gitterZeile(IntToStr(nr2),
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
                DataModule2.Table1.FindKey([nr2]);                        //005DAD9A
                DataModule2.Table1.FindKey([DataModule2.Table1Vater.AsInteger]); //005DADD0
                if (Trim(DataModule2.Table1Gebjahr.AsString) <> '') and
                   (childYear <= StrToInt(Trim(DataModule2.Table1Gebjahr.AsString))) then //005DAE2C
                  gitterZeile(IntToStr(nr2), 'Kind vor Vater geboren', errCnt); //005DAE4A
                if Trim(DataModule2.Table1Stjahr.AsString) <> '' then     //005DAE7F
                begin
                  try
                    deathYear := StrToInt(Trim(DataModule2.Table1Stjahr.AsString)); //005DAEB1
                    DataModule2.Table1.FindKey([nr2]);                    //005DAEDA
                    if StrToInt(Trim(DataModule2.Table1Gebjahr.AsString)) -
                       deathYear - 1 >= 0 then                            //005DAF05
                      gitterZeile(IntToStr(nr2),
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
          DataModule2.Table1.FindKey([curNr]);                            //005DAF6D
          nr2 := DataModule2.Table1Nummer.AsInteger;                      //005DAF84
          //005DAF87-005DB5A9: Mutter-Seite, analog zur Vater-Seite.
          //Abweichung: beim Monatsvergleich genuegt bereits ein
          //positiver Wert ('Mutter bei Geb.d.Kindes tot'), waehrend
          //der Vater erst nach > 9 Monaten meldet.
          if DataModule2.Table1Mutter.AsInteger > 0 then //005DAF9B
          begin
            if Trim(DataModule2.Table1Gebjahr.AsString) <> '' then //005DAFD1
            begin
              childYear := StrToInt(Trim(DataModule2.Table1Gebjahr.AsString)); //005DAFFA
              if Trim(DataModule2.Table1Gebmonat.AsString) <> '' then //005DB02C
              begin
                DataModule2.Table1.FindKey([DataModule2.Table1Mutter.AsInteger]); //005DB063
                if (Trim(DataModule2.Table1Gebjahr.AsString) <> '') and
                   (childYear <= StrToInt(Trim(DataModule2.Table1Gebjahr.AsString))) then //005DB0BF
                  gitterZeile(IntToStr(nr2), 'Kind vor Mutter geboren', errCnt); //005DB0DD
                if Trim(DataModule2.Table1Stjahr.AsString) <> '' then //005DB112
                begin
                  if Trim(DataModule2.Table1Stmonat.AsString) <> '' then //005DB148
                  begin
                    try
                      motherMonths := StrToInt(Trim(DataModule2.Table1Stjahr.AsString)) * 12 +
                                      StrToInt(Trim(DataModule2.Table1Stmonat.AsString)); //005DB1AA
                      DataModule2.Table1.FindKey([nr2]);                  //005DB1CE
                      childMonths := StrToInt(Trim(DataModule2.Table1Gebjahr.AsString)) * 12 +
                                     StrToInt(Trim(DataModule2.Table1Gebmonat.AsString)); //005DB221
                      if childMonths - motherMonths > 0 then              //005DB227
                        gitterZeile(IntToStr(nr2),
                          'Mutter bei Geb.d.Kindes tot', errCnt);         //005DB254
                    except
                      //005DB266 -> @DoneExcept.
                    end;
                  end
                  else
                  begin
                    DataModule2.Table1.FindKey([nr2]);                    //005DB297
                    DataModule2.Table1.FindKey([DataModule2.Table1Mutter.AsInteger]); //005DB2CD
                    if (Trim(DataModule2.Table1Gebjahr.AsString) <> '') and
                       (childYear <= StrToInt(Trim(DataModule2.Table1Gebjahr.AsString))) then //005DB48A
                      gitterZeile(IntToStr(nr2), 'Kind vor Mutter geboren', errCnt); //005DB4A8
                    if Trim(DataModule2.Table1Stjahr.AsString) <> '' then //005DB4DD
                    begin
                      try
                        deathYear := StrToInt(Trim(DataModule2.Table1Stjahr.AsString)); //005DB50F
                        DataModule2.Table1.FindKey([nr2]);                 //005DB538
                        if StrToInt(Trim(DataModule2.Table1Gebjahr.AsString)) -
                           deathYear - 1 >= 0 then                        //005DB563
                          gitterZeile(IntToStr(nr2),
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
                DataModule2.Table1.FindKey([nr2]);                        //005DB3F8
                DataModule2.Table1.FindKey([DataModule2.Table1Mutter.AsInteger]); //005DB42E
                if (Trim(DataModule2.Table1Gebjahr.AsString) <> '') and
                   (childYear <= StrToInt(Trim(DataModule2.Table1Gebjahr.AsString))) then //005DB48A
                  gitterZeile(IntToStr(nr2), 'Kind vor Mutter geboren', errCnt); //005DB4A8
                if Trim(DataModule2.Table1Stjahr.AsString) <> '' then     //005DB4DD
                begin
                  try
                    deathYear := StrToInt(Trim(DataModule2.Table1Stjahr.AsString)); //005DB50F
                    DataModule2.Table1.FindKey([nr2]);                    //005DB538
                    if StrToInt(Trim(DataModule2.Table1Gebjahr.AsString)) -
                       deathYear - 1 >= 0 then                            //005DB563
                      gitterZeile(IntToStr(nr2),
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
          DataModule2.Table1.FindKey([nr2]);                              //005DB5CB
          if DataModule2.Table10.FindKey([DataModule2.Table1Nummer.AsInteger]) then //005DB604
          begin
            //005DB616-005DC212: alle Ehen der Startperson durchlaufen.
            while (not DataModule2.Table10.Eof) and
                  (DataModule2.Table10Nummer.AsInteger = curNr) do
            begin
              //005DB62E-005DB725: Kommas in den Heiratsorten.
              if Pos(',', DataModule2.Table10Hort.AsString) > 0 then
                gitterZeile(IntToStr(nr2), ', in k.Heiratsort', errCnt); //005DB66D
              if Pos(',', DataModule2.Table10Saort.AsString) > 0 then
                gitterZeile(IntToStr(nr2), ', in s.Heiratsort', errCnt); //005DB6C9
              if Pos(',', DataModule2.Table10Schort.AsString) > 0 then
                gitterZeile(IntToStr(nr2), ', in Scheidungsort', errCnt); //005DB725
              //005DB72A-005DBAC6: Geburtsjahr (55C) gegen die drei
              //Heiratsjahre (3C4/3D8/3F0). Meldung, wenn
              //Heiratsjahr - Geburtsjahr <= 11 ($0B), also sehr jung
              //geheiratet wurde.
              if (Trim(DataModule2.Table1Gebjahr.AsString) <> '') and
                 (Trim(DataModule2.Table10Hjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.Table10Hjahr.AsString)) -
                  StrToInt(Trim(DataModule2.Table1Gebjahr.AsString)) <= 11) then //005DB7DF
                gitterZeile(IntToStr(nr2),
                  'Geburts-/k.Heirats-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DB80C
              if (Trim(DataModule2.Table1Gebjahr.AsString) <> '') and
                 (Trim(DataModule2.Table10Sajahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.Table10Sajahr.AsString)) -
                  StrToInt(Trim(DataModule2.Table1Gebjahr.AsString)) <= 11) then //005DB8C6
                gitterZeile(IntToStr(nr2),
                  'Geburts-/st.Heirats-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DB8F3
              if (Trim(DataModule2.Table1Gebjahr.AsString) <> '') and
                 (Trim(DataModule2.Table10Schjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.Table10Schjahr.AsString)) -
                  StrToInt(Trim(DataModule2.Table1Gebjahr.AsString)) <= 11) then //005DB9AD
                gitterZeile(IntToStr(nr2),
                  'Geburts-/Scheidungs-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DB9DA
              //005DB9DF-005DBC8F: Taufjahr (56C) gegen dieselben
              //drei Heiratsjahre, identische 11-Jahres-Schwelle.
              if (Trim(DataModule2.Table1Taufjahr.AsString) <> '') and
                 (Trim(DataModule2.Table10Hjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.Table10Hjahr.AsString)) -
                  StrToInt(Trim(DataModule2.Table1Taufjahr.AsString)) <= 11) then //005DBA91
                gitterZeile(IntToStr(nr2),
                  'Tauf-/k.Heirats-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DBAC1
              if (Trim(DataModule2.Table1Taufjahr.AsString) <> '') and
                 (Trim(DataModule2.Table10Sajahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.Table10Sajahr.AsString)) -
                  StrToInt(Trim(DataModule2.Table1Taufjahr.AsString)) <= 11) then //005DBB78
                gitterZeile(IntToStr(nr2),
                  'Tauf-/st.Heirats-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DBBA8
              if (Trim(DataModule2.Table1Taufjahr.AsString) <> '') and
                 (Trim(DataModule2.Table10Schjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.Table10Schjahr.AsString)) -
                  StrToInt(Trim(DataModule2.Table1Taufjahr.AsString)) <= 11) then //005DBC5F
                gitterZeile(IntToStr(nr2),
                  'Tauf-/Scheidungs-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DBC8F
              //005DBCA1-005DBF3B: Heiratsjahre gegen Sterbejahr
              //(584). jns (005DBD46 u.a.) ueberspringt, d.h. Meldung
              //bei Sterbejahr < Heiratsjahr (Heirat nach dem Tod).
              if (Trim(DataModule2.Table1Stjahr.AsString) <> '') and
                 (Trim(DataModule2.Table10Hjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.Table1Stjahr.AsString)) -
                  StrToInt(Trim(DataModule2.Table10Hjahr.AsString)) < 0) then //005DBD46
                gitterZeile(IntToStr(nr2),
                  'k.Heirats-/Sterbe-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DBD73
              if (Trim(DataModule2.Table1Stjahr.AsString) <> '') and
                 (Trim(DataModule2.Table10Sajahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.Table1Stjahr.AsString)) -
                  StrToInt(Trim(DataModule2.Table10Sajahr.AsString)) < 0) then //005DBE28
                gitterZeile(IntToStr(nr2),
                  'st.Heirats-/Sterbe-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DBE57
              if (Trim(DataModule2.Table1Stjahr.AsString) <> '') and
                 (Trim(DataModule2.Table10Schjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.Table1Stjahr.AsString)) -
                  StrToInt(Trim(DataModule2.Table10Schjahr.AsString)) < 0) then //005DBF0C
                gitterZeile(IntToStr(nr2),
                  'Scheidungs-/Sterbe-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DBF3B
              //005DBF4D-005DC1E7: Heiratsjahre gegen Bestattungsjahr
              //(598), derselbe Vergleich wie bei Sterbejahr.
              if (Trim(DataModule2.Table1Begjahr.AsString) <> '') and
                 (Trim(DataModule2.Table10Hjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.Table1Begjahr.AsString)) -
                  StrToInt(Trim(DataModule2.Table10Hjahr.AsString)) < 0) then //005DBFF0
                gitterZeile(IntToStr(nr2),
                  'k.Heirats-/Bestatt.-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DC01F
              if (Trim(DataModule2.Table1Begjahr.AsString) <> '') and
                 (Trim(DataModule2.Table10Sajahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.Table1Begjahr.AsString)) -
                  StrToInt(Trim(DataModule2.Table10Sajahr.AsString)) < 0) then //005DC0D4
                gitterZeile(IntToStr(nr2),
                  'st.Heirats-/Bestatt.-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DC103
              if (Trim(DataModule2.Table1Begjahr.AsString) <> '') and
                 (Trim(DataModule2.Table10Schjahr.AsString) <> '') and
                 (StrToInt(Trim(DataModule2.Table1Begjahr.AsString)) -
                  StrToInt(Trim(DataModule2.Table10Schjahr.AsString)) < 0) then //005DC1B8
                gitterZeile(IntToStr(nr2),
                  'Scheidungs-/Bestatt.-Daten ' + #252 + 'berpr' + #252 + 'fen', errCnt); //005DC1E7
              DataModule2.Table10.Next;                                   //005DC1F9
            end;
          end;
        except
          //005DC23E-005DC26E: jeder StrToInt-Fehler in den
          //Datumspruefungen wird hier abgefangen und als Zeile
          //'Schreibfehler in Datum o.ä.' protokolliert.
          gitterZeile(IntToStr(DataModule2.Table1Nummer.AsInteger),
            'Schreibfehler in Datum o.' + #228 + '.', errCnt);             //005DC269
        end;
        //005DC273-005DC2CD: Satz wiederherstellen, weiterzaehlen und
        //die Schleife nur verlassen, wenn Table1 am Ende ist.
        DataModule2.Table1.FindKey([curNr]);                            //005DC295
        DataModule2.Table1.Next;                                        //005DC2A4
        if DataModule2.Table1.Eof then
          Break;                                                        //005DC2BA
      end;
      //005DC2D3-005DC2F2: Fortschritts-Labels ausblenden.
      Label18.Visible := False;                                         //005DC2E0
      Label19.Visible := False;                                         //005DC2F2
    finally
      //005DC304-005DC312: Cursor zuruecksetzen (echter finally-Koerper).
      Screen.Cursor := crDefault;                   //005DC30D
    end;
    //005DC31A-005DC390: Abschlussmeldung, Grid sichtbar wenn Fehler
    //vorhanden, Tabs freigeben, Startperson wieder herstellen und
    //anzeigen. Die Meldung erscheint auch bei 0 Fehlern.
    ShowMessage(IntToStr(errCnt) + ' Fehler gefunden.');                //005DC33E (@LStrCat)
    if errCnt > 0 then
      StringGrid5.Visible := True;                                      //005DC356
    tabenab;                                                            //005DC35E
    DataModule2.Table1.FindKey([nr]);                                   //005DC385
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
  if DataModule2.Table1Nummer.AsInteger > 0 then
    neu1.Enabled := True;
  anzeigen;
end;

procedure TForm1.neu1Click(Sender: TObject);
var
  spalte, zeile: Integer;
begin
  { A new person is created: the tables are put in the right order, the
    old data is saved, the fields are cleared and a new record is
    appended. }
  gModus := 'dsneu';
  DataModule2.Table1.IndexName := '';
  DataModule2.Table5.IndexName := 'num';
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  speich1;

  ComboBox4.Text := '';
  ComboBox6.Text := '';
  ComboBox7.Text := '';
  ComboBox8.Text := '';
  ComboBox9.Text := '';
  ComboBox11.Text := '';
  ComboBox12.Text := '';
  ComboBox13.Text := '';
  ComboBox14.Text := '';
  ComboBox15.Text := '';

  DataModule2.Table1.Append;
  DataModule2.Table1Lebt.AsString := 'n';
  DataModule2.Table1Quelleg.AsString := '';
  DataModule2.Table1Quellet.AsString := '';
  DataModule2.Table1Quelles.AsString := '';
  DataModule2.Table1Quelleb.AsString := '';
  DataModule2.Table1Quelle.AsString := '';
  DBCheckBox1.Checked := False;
  Edit1.Text := '';
  Edit2.Text := '';
  Label22.Caption := '';
  Label23.Caption := '';
  Label24.Caption := '';
  Label25.Caption := '';
  Label6.Caption := '';
  Label7.Caption := '';
  Image1.Picture := nil;

  for spalte := 0 to StringGrid1.ColCount do
    for zeile := 0 to StringGrid1.RowCount do
      StringGrid1.Cells[spalte, zeile] := '';
  StringGrid1.RowCount := 1;

  for spalte := 0 to StringGrid2.ColCount do
    for zeile := 0 to StringGrid2.RowCount do
      StringGrid2.Cells[spalte, zeile] := '';
  StringGrid2.RowCount := 1;

  Label20.Caption := '';
  ComboBox4.SetFocus;
end;

procedure TForm1.speich1;
begin
  { A record that was newly created and that has no name at all is
    removed again. The original only looks at the records that are in the
    state dsEdit or dsInsert (the state of the table is at offset 0x9D). }
  if DataModule2.Table1.State in [dsEdit, dsInsert] then
    if Trim(DataModule2.Table1Name.AsString) = '' then
      if Trim(DataModule2.Table1Vornamen.AsString) = '' then
      begin
        DataModule2.Table1.Post;
        DataModule2.Table1.Delete;
        Exit;
      end;

  { The number of the person has to be unique; the number is looked for
    in the table of the persons. Only a record that has just been created
    (state dsInsert) is checked. }
  if DataModule2.Table1.State = dsInsert then
    if DataModule2.Table3.FindKey([DataModule2.Table1Nummer.AsInteger]) then
    begin
      ShowMessage('Datensatz kann nicht gespeichert werden (Indexfehler: ' +
                  IntToStr(DataModule2.Table1.Recno) + ').');
      { The original compares the number of the record with the text
        '41260' here; both branches of the comparison do nothing. }
    end
    else
      DataModule2.Table1.Post;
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

  BearbeitenFrame.UpDown1.Visible := False;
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
  Memo1.Clear;
  Memo1.Lines := Printer.Printers;
  if Trim(Memo1.Lines[0]) = '' then
  begin
    ShowMessage('Bitte zuerst einen Drucker installieren.');
    Halt(0);
  end;
  Memo1.Clear;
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

  StringGrid1.DefaultRowHeight := DBEdit2.Height - 2;
  for i := 0 to 5 do
    StringGrid1.ColWidths[i] := Round(StringGrid1.ColWidths[i] * Faktor);

  StringGrid2.DefaultRowHeight := DBEdit2.Height - 2;
  for i := 0 to 5 do
    StringGrid2.ColWidths[i] := Round(StringGrid2.ColWidths[i] * Faktor);

  StringGrid3.DefaultRowHeight := DBEdit2.Height - 2;
  for i := 0 to 4 do
    StringGrid3.ColWidths[i] := Round(StringGrid3.ColWidths[i] * Faktor);

  { Schritt 6: Geometrie des Geschwister-Frames wird ueber die Kette
    gemeldet; die Sicht skaliert und setzt die Zeilenhoehe selbst. }
  MeldeGeschwisterZeilenhoehe(DBEdit2.Height - 2);
  MeldeGeschwisterSkalieren(Faktor);

  StringGrid5.DefaultRowHeight := DBEdit2.Height - 2;
  for i := 0 to 3 do
    StringGrid5.ColWidths[i] := Round(StringGrid5.ColWidths[i] * Faktor);

  { The password of the Paradox tables. It stays at the original position
    between the grids and the edit fields. }
  Session.AddPassword('hheerrii');

  { The five edit fields for the unused import are put behind. }
  Edit3.SendToBack;
  Edit7.SendToBack;
  Edit11.SendToBack;
  Edit12.SendToBack;
  Edit16.SendToBack;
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
  DataModule2.Table1.Exclusive := True;
  DataModule2.Table1.Exclusive := False;
  try
    DataModule2.Table1.Open;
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
  DataModule2.Table1.IndexName := '';
  DataModule2.Table1.Last;
  gIntWert16 := DataModule2.Table1Nummer.AsInteger + 1;
  DataModule2.Table1.First;

  DataModule2.Table2.Open;
  DataModule2.Table3.Open;
  DataModule2.Table3.IndexName := '';
  DataModule2.Table4.Open;
  DataModule2.Table4.IndexName := '';

  DataModule2.Table5.Exclusive := True;
  DataModule2.Table5.Exclusive := False;
  DataModule2.Table5.Open;
  DataModule2.Table5.IndexName := 'num';
  DataModule2.Table6.Open;
  DataModule2.Table6.IndexName := '';
  DataModule2.Table7.Open;
  DataModule2.Table7.IndexName := 'vat';
  DataModule2.Table8.Open;
  DataModule2.Table8.IndexName := '';
  DataModule2.Table9.Open;
  DataModule2.Table9.IndexName := '';
  DataModule2.Table10.Open;
  DataModule2.Table10.IndexName := '';
  DataModule2.Table11.Open;
  DataModule2.Table11.IndexName := '';
end;

procedure TForm1.FuelleAuswahllisten;
begin
  { The name list fills two of the combo boxes. }
  DataModule2.Table12.Exclusive := True;
  DataModule2.Table12.Exclusive := False;
  DataModule2.Table12.Open;
  ComboBox4.Clear;
  ComboBox10.Clear;
  DataModule2.Table12.First;
  while not DataModule2.Table12.Eof do
  begin
    ComboBox4.Items.Add(DataModule2.Table12Name.AsString);
    ComboBox10.Items.Add(DataModule2.Table12Name.AsString);
    DataModule2.Table12.Next;
  end;

  { The places fill the remaining combo boxes - but only when they are not
    filled already. }
  DataModule2.Table13.Open;
  DataModule2.Table13.First;
  if ComboBox6.Items.Count < 2 then
  begin
    ComboBox6.Clear;
    ComboBox1.Clear;
    ComboBox2.Clear;
    ComboBox3.Clear;
    ComboBox7.Clear;
    ComboBox8.Clear;
    ComboBox9.Clear;
    ComboBox16.Clear;
    ComboBox17.Clear;
    ComboBox18.Clear;
    ComboBox19.Clear;
    ComboBox20.Clear;
    ComboBox21.Clear;
    ComboBox22.Clear;
    ComboBox23.Clear;
    ComboBox24.Clear;
    ComboBox25.Clear;
    DataModule2.Table13.First;
    while not DataModule2.Table13.Eof do
    begin
      ComboBox6.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox1.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox2.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox3.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox7.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox8.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox9.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox16.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox17.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox18.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox19.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox20.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox21.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox22.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox11.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox12.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox13.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox14.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox15.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox23.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox24.Items.Add(DataModule2.Table13Ort.AsString);
      ComboBox25.Items.Add(DataModule2.Table13Ort.AsString);
      DataModule2.Table13.Next;
    end;
  end;

  { The sources of the current person are shown in the combo boxes. }
  DataModule2.Table37.Open;
  DataModule2.Table37.First;
  ComboBox12.Text := DataModule2.Table1Quellet.AsString;
  ComboBox13.Text := DataModule2.Table1Quelles.AsString;
  ComboBox14.Text := DataModule2.Table1Quelleb.AsString;
  ComboBox15.Text := DataModule2.Table1Quelle.AsString;
end;

procedure TForm1.FinalisiereOberflaeche;
begin
  { The fifth grid is only used while the calendar is shown. }
  StringGrid5.Visible := False;

  { One entry of the menu is removed. }
  MainMenu1.Items[3].Items[5].Visible := False;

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
  DataModule2.Table1.Edit;
  DataModule2.Table5.Edit;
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
begin
  { The page with the data of the person is shown again, so that the data
    are not lost when the program is closed. }
  if PageControl1.ActivePage <> TabSheet2 then
    PageControl1.ActivePage := TabSheet2;

  speich1;

  { The temporary files of the program are removed. B3.4: the list box is
    bound explicitly to the data directory; without the old CWD switch it
    would otherwise enumerate (and delete) matching files in the directory
    from which the program was started. }
  FileListBox2.Directory := gDatenPfad;
  FileListBox2.Mask := '_q*.*';
  for i := 0 to FileListBox2.Count - 1 do
    SysUtils.DeleteFile(gDatenPfad + FileListBox2.Items[i]);

  if MessageDlg('AHNENWIN 5.1 beenden ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    VerwirfAktivenPersonenEntwurf;
    if Trim(DBText1.Field.AsString) <> '' then
    begin
      if DataModule2.Table1.State in [dsEdit, dsInsert] then
      begin
        try
          DataModule2.Table1.Post;
        except
        end;
      end;

      if DataModule2.Table5.State in [dsEdit, dsInsert] then
        if (DataModule2.Table5Nummer.AsInteger > 0) or
           (DataModule2.Table5Epnum.AsInteger > 0) then
        begin
          try
            DataModule2.Table5.Post;
          except
          end;
        end;

      if DataModule2.Table1Nummer.AsInteger > 0 then
        datsich;
    end;

    DataModule2.Table1.Close;
    DataModule2.Table4.Close;
    DataModule2.Table5.Close;
    DataModule2.Table20.Close;
    DataModule2.Table35.Close;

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
begin
  { The connections of the person are shown in StringGrid1, their number
    in Label6. A marriage is marked with "o-o" in the last column, a
    marriage year with "K", a separation year with "S". }
  anzahl := DataModule2.Table5.RecordCount;
  Label6.Caption := TAnzeigeViewModel.VerbindungenText(anzahl);

  StringGrid1.RowCount := anzahl;

  { The grid is cleared. }
  for spalte := 0 to StringGrid1.ColCount do
    for zeile := 0 to StringGrid1.RowCount do
      StringGrid1.Cells[spalte, zeile] := '';

  DataModule2.Table5.First;
  for i := 0 to anzahl - 1 do
  begin
    if DataModule2.Table5Epnum.AsInteger > 0 then
    begin
      StringGrid1.Cells[1, i] := Format('%6s', [IntToStr(DataModule2.Table5Epnum.AsInteger)]);
      StringGrid1.Cells[2, i] := DataModule2.Table6Name.AsString + ' ' +
                               DataModule2.Table6Vornamen.AsString;
      StringGrid1.Cells[3, i] := TAnzeigeViewModel.GeburtsMarker(
        DataModule2.Table6Gebjahr.AsString, DataModule2.Table6Taufjahr.AsString);
      StringGrid1.Cells[4, i] := TAnzeigeViewModel.TodesMarker(
        DataModule2.Table6Sttag.AsString, DataModule2.Table6Stmonat.AsString,
        DataModule2.Table6Stjahr.AsString,
        DataModule2.Table6Begtag.AsString, DataModule2.Table6Begmonat.AsString,
        DataModule2.Table6Begjahr.AsString);
    end;

    { Das Original initialisiert die Kennung mit 'o-o' (6F2D6F03) und
      setzt sie nur bei 'Ehes' auf 'oo' - hier war sie invertiert. }
    kennung := TAnzeigeViewModel.VerbindungsKennung(
      DataModule2.Table5Verbind.AsString);
    StringGrid1.Cells[5, i] := kennung;

    if Trim(DataModule2.Table5Sajahr.AsString) <> '' then
      StringGrid1.Cells[5, i] := StringGrid1.Cells[5, i] + 'S' +
                                DataModule2.Table5Sajahr.AsString;

    if Trim(DataModule2.Table5Hjahr.AsString) <> '' then
      if kennung = 'oo' then
        StringGrid1.Cells[5, i] := StringGrid1.Cells[5, i] + 'K' +
                                  DataModule2.Table5Hjahr.AsString
      else
        StringGrid1.Cells[5, i] := StringGrid1.Cells[5, i] + ' ' +
                                  DataModule2.Table5Hjahr.AsString;

    DataModule2.Table5.Next;
  end;

  { 005D6C68..005D6D6D: der in der Rekonstruktion fehlende Block. Die
    Verbindungszeilen von StringGrid1 werden an das Ehe-ViewModel gemeldet;
    das VM verwirft die immer leere Spalte 0, das View schreibt die Zellen
    in sein Partner-Gitter. Ohne diese Kette blieben im 4. Tab die
    Ehepartner, die Orte und die Quellen leer. }
  MeldeEheZeilen(SammleEheZeilen);
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  { The listing calls Table1Nummer.GetAsInteger and discards the result.
    The value was assigned to a local variable that the compiler removed
    because it was never used. }
  DataModule2.Table1Nummer.AsInteger;

  { The factor for the scaling of the display and the number of lines
    that are calculated from it. }
  gGrafikSkala := 1.9;
  gIntWert1 := Round(gGrafikSkala * 6);

  PageControl1.ActivePage := TabSheet2;

  { Without persons in the table the entry for a new person is not
    possible. }
  if DataModule2.Table1.RecordCount < 1 then
    neu1.Enabled := False;

  { The tables of the places, of the titles and of the notes are opened
    and positioned on their first record. }
  DataModule2.Table12.Open;
  DataModule2.Table12.First;
  DataModule2.Table38.Open;
  DataModule2.Table38.IndexName := 'tit';
  DataModule2.Table38.First;
  DataModule2.Table13.Open;
  DataModule2.Table13.First;

  DBGrid3.Visible := False;
  Label81.Visible := False;

  anzeigen;
end;

procedure TForm1.schen1Click(Sender: TObject);
var
  nummer: Integer;
  geschlecht: string[1];
begin
  { The person is given away: the record is deleted, the reference in the
    children is removed and the number of the person is written into the
    table of the deleted persons. }
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  speich1;

  nummer := DataModule2.Table1Nummer.AsInteger;
  geschlecht := UpperCase(DataModule2.Table1Geschlecht.AsString);

  if MessageDlg('Datensatz l' + #246 + 'schen ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    { All the marriages of the person are removed. The link to the master
      is removed for the time, so that the deletions do not change the
      table of the persons. In Delphi 9 the property DataSource of a table
      cannot be written; MasterSource is the link to the master. }
    DataModule2.Table5.First;
    while not DataModule2.Table5.Eof do
      DataModule2.Table5.Delete;

    DataModule2.Table5.MasterSource := nil;
    DataModule2.Table5.IndexName := 'ep';
    DataModule2.Table5.First;
    if DataModule2.Table5.FindKey([nummer]) then
      while DataModule2.Table5Epnum.AsInteger = DataModule2.Table1Nummer.AsInteger do
      begin
        DataModule2.Table5.Delete;
      end;

    DataModule2.Table5.IndexName := 'num';
    DataModule2.Table5.MasterSource := DataModule2.DataSource1;

    { The reference of the person in the children is removed: as the father
      or as the mother. }
    if geschlecht = 'M' then
    begin
      DataModule2.Table1.IndexName := 'vat';
      DataModule2.Table1.First;
      if DataModule2.Table1.FindKey([nummer]) then
        while DataModule2.Table1Vater.AsInteger = nummer do
        begin
          DataModule2.Table1.Edit;
          DataModule2.Table1Vater.AsInteger := 0;
          if not DataModule2.Table1.FindKey([nummer]) then
            Break;
          if DataModule2.Table1.Eof then
            Break;
        end;
    end
    else if geschlecht = 'W' then
    begin
      DataModule2.Table1.IndexName := 'mut';
      DataModule2.Table1.First;
      if DataModule2.Table1.FindKey([nummer]) then
        while DataModule2.Table1Mutter.AsInteger = nummer do
        begin
          DataModule2.Table1.Edit;
          DataModule2.Table1Mutter.AsInteger := 0;
          if not DataModule2.Table1.FindKey([nummer]) then
            Break;
          if DataModule2.Table1.Eof then
            Break;
        end;
    end;

    DataModule2.Table1.IndexName := '';

    { The number of the person is kept in the table of the deleted persons. }
    if not DataModule2.Table4.FindKey([nummer]) then
    begin
      DataModule2.Table4.Append;
      DataModule2.Table4Num.AsInteger := nummer;
      DataModule2.Table4.Post;
    end;

    DataModule2.Table1.FindKey([nummer]);
    DataModule2.Table1.Delete;
    anzeigen;
  end;

  DataModule2.Table9.Open;
  DataModule2.Table9.Refresh;
  DataModule2.Table8.Open;
  DataModule2.Table8.Refresh;
  DataModule2.Table17.Open;
  DataModule2.Table17.Refresh;
end;

procedure TForm1.DBNavigator1BeforeAction(Sender: TObject; Button: TNavigateBtn);
begin
  { the data is saved before the navigator acts. }
  speich1;
end;


procedure TForm1.DBGrid1DblClick(Sender: TObject);
begin
  { Adresskompatibler Legacy-Wrapper (005E2C2C). }
  AuswahlPersonOeffnen(Self, DBGrid1.Fields[0].AsInteger);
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
  if TAnzeigeViewModel.IstPersonAusgewaehlt(DataModule2.Table1Nummer.AsInteger) then
  begin
    neu1.Enabled := True;
    schen1.Enabled := True;
  end;
end;

procedure TForm1.MerkePersonennummer;
begin
  { The number of the person is kept, the table is put on the last
    record to get the highest number and afterwards back to the person. }
  FAnzeigeNummer := DataModule2.Table1Nummer.AsInteger;
  DataModule2.Table1.IndexName := '';
  DataModule2.Table1.Last;
  gIntWert120 := DataModule2.Table1Nummer.AsInteger;
  DataModule2.Table1.First;
  DataModule2.Table1.FindKey([FAnzeigeNummer]);
end;

procedure TForm1.ZeigePersonenkopf;
begin
  { The data of the person is shown in the fields of the form. }
  ComboBox6.Text := DataModule2.Table1Gebort.AsString;
  ComboBox7.Text := DataModule2.Table1Taufort.AsString;
  ComboBox8.Text := DataModule2.Table1Stort.AsString;
  ComboBox9.Text := DataModule2.Table1Begort.AsString;
  ComboBox4.Text := DataModule2.Table1Name.AsString;
  ComboBox11.Text := DataModule2.Table1Quelle.AsString;
  ComboBox12.Text := DataModule2.Table1Quelleg.AsString;
  ComboBox13.Text := DataModule2.Table1Quellet.AsString;
  ComboBox14.Text := DataModule2.Table1Quelles.AsString;
  ComboBox15.Text := DataModule2.Table1Quelleb.AsString;
  ComboBox26.Text := DataModule2.Table1Ort.AsString;
end;

procedure TForm1.ZeigeFamilienbezuege;
begin
  { Model liest die Beziehungen, ViewModel bereitet die Texte auf. }
  ehenanz;
  kinderanz;
  eltanz;

  { The pictures of the person are taken from the tables of the places
    and of the titles. }
  DataModule2.Table7.Open;
  if DataModule2.Table5.RecordCount = 0 then
    PopupMenu1.Items[1].Enabled := False
  else
    PopupMenu1.Items[1].Enabled := True;
  if DataModule2.Table7.RecordCount = 0 then
    PopupMenu2.Items[1].Enabled := False
  else
    PopupMenu2.Items[1].Enabled := True;

  { A comment of the person is marked with a "T". }
  Label20.Caption := TAnzeigeViewModel.KommentarMarker(
    DataModule2.Table1Kommentar.AsString);
end;

procedure TForm1.ZeigePersonenbild;
var
  faktor: Extended;
  art: TBildArt;
  idx: Integer;
begin
  Image1.Picture.Graphic := nil;
  UpDown1.Visible := False;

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
    UpDown1.Visible := True;
    Image1.Picture.LoadFromFile(gStrWert12);
    { The picture keeps its proportions, the height of the field is
      given. }
    if Image1.Picture.Graphic is TJPEGImage then begin
      { fdivrp des Originals rechnet Image1.Height / Graphic.Height. }
      faktor := Image1.Height / Image1.Picture.Graphic.Height;
      Image1.Width := Round(Image1.Picture.Graphic.Width * faktor);
    end;
  end else if art = baBmp then begin
    Image1.Picture.LoadFromFile(gStrWert14);
    UpDown1.Visible := True;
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
  DataModule2.Table1.Edit;
  s := '';
  altersberechnung(
    DataModule2.Table1Gebtag.AsString,
    DataModule2.Table1Gebmonat.AsString,
    DataModule2.Table1Gebjahr.AsString,
    s,
    DataModule2.Table1Stjahr.AsString,
    DataModule2.Table1Stmonat.AsString,
    DataModule2.Table1Sttag.AsString,
    DataModule2.Table1Taufjahr.AsString,
    DataModule2.Table1Taufmonat.AsString,
    DataModule2.Table1Tauftag.AsString);
  DataModule2.Table1Alter.AsString := s;
  DataModule2.Table1.Post;
end;

procedure TForm1.FinalisierePersonenanzeige;
begin
  try
    if PageControl1.ActivePage = TabSheet2 then
      DBEdit2.SetFocus;
  except
  end;
  try
    if PageControl1.ActivePage = TabSheet7 then
       SucheFrame.FokussiereSuchtreffer;
  except
  end;

  if gJahresFilter > 1 then
    DBText1.Color := $00FFFF;

  DataModule2.Table35.Open;

  Edit3.Text := ComboBox4.Text;
  Edit7.Text := ComboBox6.Text;
  Edit11.Text := ComboBox7.Text;
  Edit12.Text := ComboBox8.Text;
  Edit16.Text := ComboBox9.Text;

  DataModule2.Table1.Edit;
  DataModule2.Table5.Edit;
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

procedure TForm1.FormKeyPress(Sender: TObject; var Key: Char);
begin
  { The return key is passed on to the form. }
  if Key = #13 then
  begin
    Key := #0;
    PostMessage(Handle, WM_KEYDOWN, VK_RETURN, 0);
  end;
end;

procedure TForm1.TabSheet6Enter(Sender: TObject);
begin
  { Der Frame bereitet die Rohdaten synchron fuer sein Label auf. }
  TextFrame.ZeigeTitel(DataModule2.Table1Name.AsString,
    DataModule2.Table1Vornamen.AsString, DataModule2.Table1Gebjahr.AsString,
    DataModule2.Table1Taufjahr.AsString, DataModule2.Table1Stjahr.AsString,
    DataModule2.Table1Begjahr.AsString);
end;

procedure TForm1.IDslschen1Click(Sender: TObject);
var
  i: Integer;
  nummer: Integer;
begin
  { All the IDs of the persons are removed. }
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  speich1;
  if DataModule2.Table1.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;

  if MessageDlg('Alle IDs l' + #246 + 'schen ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    i := 1;
    Label19.Caption := 'IDs l' + #246 + 'schen      ';
    lab18ein;

    nummer := DataModule2.Table1Nummer.AsInteger;
    DataModule2.Table1.IndexName := '';
    tabdisab;
    DataModule2.Table1.First;
    while not DataModule2.Table1.Eof do
    begin
      Label18.Caption := IntToStr(i);
      Label18.Refresh;
      Inc(i);
      DataModule2.Table1.Edit;
      DataModule2.Table1IDNR.AsString := '';
      try
        DataModule2.Table1.Post;
      except
      end;
      DataModule2.Table1.Next;
    end;

    Label18.Visible := False;
    Label19.Visible := False;
    DataModule2.Table1.FindKey([nummer]);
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
  DataModule2.Table1.Edit;
  s := '';
  altersberechnung(
    DataModule2.Table1Gebtag.AsString,
    DataModule2.Table1Gebmonat.AsString,
    DataModule2.Table1Gebjahr.AsString,
    s,
    DataModule2.Table1Stjahr.AsString,
    DataModule2.Table1Stmonat.AsString,
    DataModule2.Table1Sttag.AsString,
    DataModule2.Table1Taufjahr.AsString,
    DataModule2.Table1Taufmonat.AsString,
    DataModule2.Table1Tauftag.AsString);
  DataModule2.Table1Alter.AsString := s;
  DataModule2.Table1.Post;
  datcheck(DBEdit8.Text, DBEdit9.Text, DBEdit10.Text);
end;


procedure TForm1.TabSheet1Exit(Sender: TObject);
begin
  { The index of the table of the persons is removed. }
  DataModule2.Table1.IndexName := '';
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
  if DataModule2.Table1.RecordCount = 0 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;

  PageControl1.ActivePage := TabSheet2;
  aus1.Click;

  ueberschreiben := False;
  if MessageDlg('Datensatz-Nr. nach ID schreiben ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    if MessageDlg('Bisherige IDs ' + #252 + 'berschreiben ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      ueberschreiben := True;

    i := 1;
    if ueberschreiben then
      Label19.Caption := 'IDs ersetzen    '
    else
      Label19.Caption := 'IDs erg' + #228 + 'nzen    ';
    lab18ein;

    nummer := DataModule2.Table1Nummer.AsInteger;
    DataModule2.Table1.IndexName := '';
    tabdisab;
    DataModule2.Table1.First;
    while not DataModule2.Table1.Eof do
    begin
      Label18.Caption := IntToStr(i);
      Label18.Refresh;
      Inc(i);
      DataModule2.Table1.Edit;
      if ueberschreiben then
        DataModule2.Table1IDNR.AsString := IntToStr(DataModule2.Table1Nummer.AsInteger)
      else
        if Trim(DataModule2.Table1IDNR.AsString) <> '' then
          DataModule2.Table1IDNR.AsString := DataModule2.Table1IDNR.AsString +
            ' ' + IntToStr(DataModule2.Table1Nummer.AsInteger)
        else
          DataModule2.Table1IDNR.AsString := IntToStr(DataModule2.Table1Nummer.AsInteger);
      try
        DataModule2.Table1.Post;
      except
      end;
      DataModule2.Table1.Next;
    end;

    Label18.Visible := False;
    Label19.Visible := False;
    DataModule2.Table1.FindKey([nummer]);
    tabenab;
    anzeigen;
  end;
end;

procedure TForm1.Datenlschen1Click(Sender: TObject);
begin
  { All the data is removed: the tables are emptied, the lists are
    cleared and the pictures are removed. }
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  if gModus <> 'sikoein' then
    if DataModule2.Table1.RecordCount - 1 < 0 then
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
      Label18.Visible := False;
      Label19.Visible := False;
      DataModule2.Table1.Edit;
      DataModule2.Table5.Edit;
      Exit;
    end;

  try
    Screen.Cursor := crHourGlass;
    bild_entf;
    Label19.Caption := 'Daten l' + #246 + 'schen ...';
    Label19.Show;
    Label19.Refresh;
    Form14.lstOrte.Clear;
    Form28.lstNamen.Clear;
    Form29.lstQuellen.Clear;
    Form36.lstBerufe.Clear;
    Form39.lstHofnamen.Clear;

    DataModule2.Table2.Open;
    DataModule2.Table2.Close;
    DataModule2.Table3.Open;
    DataModule2.Table3.Close;
    DataModule2.Table4.Open;
    DataModule2.Table4.Close;
    DataModule2.Table4.EmptyTable;
    DataModule2.Table4.Open;
    DataModule2.Table6.Open;
    DataModule2.Table6.Close;
    DataModule2.Table7.Open;
    DataModule2.Table7.Close;
    DataModule2.Table8.Open;
    DataModule2.Table8.Close;
    DataModule2.Table9.Open;
    DataModule2.Table9.Close;
    DataModule2.Table10.Open;
    DataModule2.Table10.Close;
    DataModule2.Table13.Open;
    DataModule2.Table13.Close;
    DataModule2.Table13.EmptyTable;
    DataModule2.Table13.Open;
    DataModule2.Table20.Open;
    DataModule2.Table20.Close;
    DataModule2.Table20.EmptyTable;
    DataModule2.Table20.Open;
    DataModule2.Table29.Open;
    DataModule2.Table29.Close;
    DataModule2.Table29.EmptyTable;
    DataModule2.Table29.Open;
    DataModule2.Table31.Open;
    DataModule2.Table31.Close;
    DataModule2.Table31.EmptyTable;
    DataModule2.Table31.Open;
    DataModule2.Table32.Open;
    DataModule2.Table38.Open;
    DataModule2.Table38.Close;
    DataModule2.Table38.EmptyTable;
    DataModule2.Table38.Open;
    DataModule2.Table5.Open;
    DataModule2.Table5.Close;
    DataModule2.Table5.EmptyTable;
    DataModule2.Table5.Open;
    DataModule2.Table1.Open;
    DataModule2.Table1.Close;
    DataModule2.Table1.EmptyTable;
    DataModule2.Table1.Open;

    DataModule2.Table2.Open;
    DataModule2.Table3.Open;
    DataModule2.Table4.Open;
    DataModule2.Table6.Open;
    DataModule2.Table7.Open;
    DataModule2.Table8.Open;
    DataModule2.Table9.Open;
    DataModule2.Table10.Open;
    DataModule2.Table12.Open;
    DataModule2.Table12.Close;
    DataModule2.Table12.EmptyTable;
    DataModule2.Table12.Open;
    DataModule2.Table13.Open;
    DataModule2.Table13.Close;
    DataModule2.Table13.EmptyTable;
    DataModule2.Table13.Open;
    DataModule2.Table14.Open;
    DataModule2.Table14.Close;
    DataModule2.Table14.EmptyTable;
    DataModule2.Table14.Open;
    DataModule2.Table15.Open;
    DataModule2.Table15.Close;
    DataModule2.Table15.EmptyTable;
    DataModule2.Table15.Open;
    DataModule2.Table25.Open;
    DataModule2.Table25.Close;
    DataModule2.Table25.EmptyTable;
    DataModule2.Table25.Open;
    DataModule2.Table26.Open;
    DataModule2.Table26.Close;
    DataModule2.Table26.EmptyTable;
    DataModule2.Table26.Open;
    DataModule2.Table35.Open;
    DataModule2.Table35.Close;
    DataModule2.Table35.EmptyTable;
    DataModule2.Table35.Open;

    listen_akt;
    neu1.Enabled := False;
    schen1.Enabled := False;
    gIntWert16 := 1;
    gIntWert120 := 0;
  finally
    Screen.Cursor := crDefault;
    Label19.Visible := False;
    DataModule2.Table1.Edit;
    DataModule2.Table5.Edit;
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
  if DataModule2.Table1.RecordCount > 1 then
    Datenlschen1.Click;

  if gIntWert131 > 0 then
  begin
    zeile := '';
    DataModule2.Table1.Open;
    DataModule2.Table5.Open;
    laufNummer := 0;
    OpenDialog1.DefaultExt := 'hej';
    OpenDialog1.Filter := 'Sicherungs-Dateien (*.hej)|*.hej';

    if OpenDialog1.Execute then
    begin
      Screen.Cursor := crHourGlass;
      Label18.Caption := '';
      Label18.Refresh;
      Label18.Visible := True;
      Label19.Caption := 'Sich.einlesen';
      Label19.Visible := True;
      AssignFile(f, OpenDialog1.FileName);
      Reset(f);
      Form1.Refresh;
      DataModule2.Table1.DisableControls;
      DataModule2.Table5.DisableControls;
      alterWert := 0;

      // Personensaetze
      while zeile <> 'mrg' do
      begin
        Inc(laufNummer);
        Label18.Caption := IntToStr(laufNummer);
        Label18.Refresh;
        ReadLn(f, zeile);
        if Trim(zeile) = 'mrg' then Break;
        if laufNummer = 1 then DataModule2.Table1.Edit
        else DataModule2.Table1.Append;

        DataModule2.Table1Nummer.AsInteger := StrToInt(Copy(zeile, 1, Pos(#$0F, zeile) - 1));
        if DataModule2.Table1Nummer.AsInteger > alterWert + 1 then
          for i := alterWert + 1 to DataModule2.Table1Nummer.AsInteger - 1 do
          begin
            DataModule2.Table4.Append;
            DataModule2.Table4Num.AsInteger := i;
            DataModule2.Table4.Post;
          end;
        alterWert := DataModule2.Table1Nummer.AsInteger;
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));

        if Trim(Copy(zeile, 1, Pos(#$0F, zeile) - 1)) <> '' then
          DataModule2.Table1Vater.AsInteger := StrToInt(Copy(zeile, 1, Pos(#$0F, zeile) - 1));
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        if Trim(Copy(zeile, 1, Pos(#$0F, zeile) - 1)) <> '' then
          DataModule2.Table1Mutter.AsInteger := StrToInt(Copy(zeile, 1, Pos(#$0F, zeile) - 1));
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));

        DataModule2.Table1Name.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Vornamen.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Geschlecht.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Religion.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Beruf.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Gebtag.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Gebmonat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Gebjahr.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Gebort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Tauftag.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Taufmonat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Taufjahr.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Taufort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Taufpat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Lebensort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Sttag.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Stmonat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Stjahr.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Stort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Todesurs.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Begtag.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Begmonat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Begjahr.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Begort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Quelleg.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Quellet.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Quelles.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Quelleb.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);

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
          DataModule2.Table1Kommentar.AsString := text1 + text2;
        end;
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));

        DataModule2.Table1Lebt.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Namex.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1IDNR.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Kistat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Hausname.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Adr1.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Adr2.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1PLZ.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Ort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Adrzus.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Indj.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Indm.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Indt.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Alter.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Tel.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Ema.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table1Ur.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));

        if Pos(#$0F, zeile) > 0 then
        begin
          DataModule2.Table1Quelle.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
          zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
          DataModule2.Table1Rufname.AsString := zeile;
        end
        else
          DataModule2.Table1Quelle.AsString := zeile;
        DataModule2.Table1.Post;
      end;

      // Eheschliessungen (mrg)
      while not Eof(f) do
      begin
        Inc(laufNummer);
        Label18.Caption := IntToStr(laufNummer);
        Label18.Refresh;
        ReadLn(f, zeile);
        if Eof(f) then Break;
        if Pos('adop', zeile) > 0 then Break;
        if Pos('ortv', zeile) > 0 then Break;
        if Pos('quellv', zeile) > 0 then Break;
        DataModule2.Table5.Append;
        DataModule2.Table5Nummer.AsInteger := StrToInt(Copy(zeile, 1, Pos(#$0F, zeile) - 1));
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Epnum.AsInteger := StrToInt(Copy(zeile, 1, Pos(#$0F, zeile) - 1));
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Htag.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Hmonat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Hjahr.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Hort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Trauz.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Satag.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Samonat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Sajahr.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Saort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Satrauz.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Verbind.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Schtag.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Schmonat.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Schjahr.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Schort.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Hqu.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Saqu.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        DataModule2.Table5Schqu.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        zeile := Copy(zeile, Pos(#$0F, zeile) + 1, Length(zeile));
        // Quirk des Originals: Indj (460) wird uebersprungen, Indm
        // uebernimmt dessen Token; das letzte Token entfaellt.
        DataModule2.Table5Indm.AsString := Copy(zeile, 1, Pos(#$0F, zeile) - 1);
        DataModule2.Table5.Post;
      end;

      trennzeichen := #$0F;

      // Adoptionen (adop)
      if Trim(zeile) = 'adop' then
      begin
        DataModule2.Table31.Open;
        ReadLn(f, zeile);
        while (Trim(zeile) <> 'ortv') and (Trim(zeile) <> 'quellv') do
        begin
          Inc(laufNummer);
          Label18.Caption := IntToStr(laufNummer);
          Label18.Refresh;
          DataModule2.Table31.Append;
          DataModule2.Table31Nummer.AsInteger := StrToInt(Copy(zeile, 1, Pos(trennzeichen, zeile) - 1));
          zeile := Trim(Copy(zeile, Pos(trennzeichen, zeile) + 1, Length(zeile)));
          DataModule2.Table31Av.AsInteger := StrToInt(Copy(zeile, 1, Pos(trennzeichen, zeile) - 1));
          zeile := Trim(Copy(zeile, Pos(trennzeichen, zeile) + 1, Length(zeile)));
          DataModule2.Table31Am.AsInteger := StrToInt(zeile);
          DataModule2.Table31.Post;
          if Eof(f) then Break;
          ReadLn(f, zeile);
        end;
      end;

      // Orte (ortv)
      if Trim(zeile) = 'ortv' then
      begin
        DataModule2.Table13.Open;
        DataModule2.Table13.IndexName := 'ort_';
        ReadLn(f, zeile);
        ReadLn(f, zeile);
        while Trim(zeile) <> 'quellv' do
        begin
          Inc(laufNummer);
          Label18.Caption := IntToStr(laufNummer);
          Label18.Refresh;
          DataModule2.Table13.Append;
          pufferText := '';
          positionsIndex := 0;
          for i := 1 to Length(zeile) do
            if Copy(zeile, i, 1) = trennzeichen then
            begin
              DataModule2.Table13.Fields[positionsIndex].AsString := pufferText;
              Inc(positionsIndex);
              pufferText := '';
            end
            else
              pufferText := pufferText + Copy(zeile, i, 1);
          DataModule2.Table13.Fields[positionsIndex].AsString := pufferText;
          DataModule2.Table13.Post;
          if Eof(f) then Break;
          ReadLn(f, zeile);
        end;
      end;

      // Quellen (quellv)
      if Trim(zeile) = 'quellv' then
      begin
        DataModule2.Table38.Open;
        DataModule2.Table38.IndexName := 'tit';
        ReadLn(f, zeile);
        while True do
        begin
          Inc(laufNummer);
          Label18.Caption := IntToStr(laufNummer);
          Label18.Refresh;
          DataModule2.Table38.Append;
          pufferText := '';
          positionsIndex := 1;
          for i := 1 to Length(zeile) do
            if Copy(zeile, i, 1) = trennzeichen then
            begin
              DataModule2.Table38.Fields[positionsIndex].AsString := pufferText;
              Inc(positionsIndex);
              pufferText := '';
            end
            else
              pufferText := pufferText + Copy(zeile, i, 1);
          DataModule2.Table38.Fields[positionsIndex].AsString := pufferText;
          DataModule2.Table38.Post;
          if Eof(f) then Break;
          ReadLn(f, zeile);
        end;
      end;

      CloseFile(f);
      Label18.Visible := False;
      DataModule2.Table1.EnableControls;
      DataModule2.Table5.EnableControls;
      DataModule2.Table1.IndexName := '';
      DataModule2.Table1.First;
      Screen.Cursor := crDefault;
      listen_akt;
      Label19.Visible := False;
    end;
  end;

  if DataModule2.Table1Nummer.AsInteger > 0 then
  begin
    neu1.Enabled := True;
    schen1.Enabled := True;
  end;
end;

procedure TForm1.tabdisab;
begin
  { While the tables are changed, the controls are not updated. }
  DataModule2.Table1.DisableControls;
  DataModule2.Table5.DisableControls;
end;

procedure TForm1.lab18ein;
begin
  { The two labels that show the progress are shown. }
  Label18.Show;
  Label18.Caption := '0';
  Label18.Refresh;
  Label19.Show;
  Label19.Refresh;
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
  nummer := DataModule2.Table1Nummer.AsInteger;
  SaveDialog1.FileName := '';
  { W1: die beiden Pilot-Dialoge laufen ueber die schmale Dienstgrenze.
    Der Adapter reicht Text, Typ, Buttons, Default und die SaveDialog-
    Eigenschaften unveraendert an die VCL weiter; 005DCD54 bleibt erhalten. }
  ergebnis := SicherungsDialogAblauf(DialogDienst, SaveDialog1,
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
    DBText1.Color := $C0C0C0;
    DataModule2.Table1.Filtered := False;
    DataModule2.Table7.Filtered := False;
    DataModule2.Table8.Filtered := False;
    DataModule2.Table9.Filtered := False;
    DataModule2.Table17.Filtered := False;
    gJahresFilter := 0;
    if Pos('Datenschutz', Form1.Caption) > 0 then
      Form1.Caption := Copy(Form1.Caption, 1, Length(Form1.Caption) - 22);
    DataModule2.Table1.IndexName := '';
    DataModule2.Table1.First;
    Screen.Cursor := crHourGlass;
    try
      Label19.Caption := 'Sich. schreiben';
      lab18ein;
      laufnummer := 0;

      // Schleife ueber alle Personensaetze
      while not DataModule2.Table1.Eof do
      begin
        if DataModule2.Table1Nummer.AsInteger > 0 then
        begin
          Label18.Caption := IntToStr(laufnummer);
          Label18.Refresh;
          Write(f, IntToStr(DataModule2.Table1Nummer.AsInteger));
          Write(f, #$0F + IntToStr(DataModule2.Table1Vater.AsInteger));
          Write(f, #$0F + IntToStr(DataModule2.Table1Mutter.AsInteger));
          Write(f, #$0F + DataModule2.Table1Name.AsString);
          Write(f, #$0F + DataModule2.Table1Vornamen.AsString);
          Write(f, #$0F + DataModule2.Table1Geschlecht.AsString);
          Write(f, #$0F + DataModule2.Table1Religion.AsString);
          Write(f, #$0F + DataModule2.Table1Beruf.AsString);
          Write(f, #$0F + DataModule2.Table1Gebtag.AsString);
          Write(f, #$0F + DataModule2.Table1Gebmonat.AsString);
          Write(f, #$0F + DataModule2.Table1Gebjahr.AsString);
          Write(f, #$0F + DataModule2.Table1Gebort.AsString);
          Write(f, #$0F + DataModule2.Table1Tauftag.AsString);
          Write(f, #$0F + DataModule2.Table1Taufmonat.AsString);
          Write(f, #$0F + DataModule2.Table1Taufjahr.AsString);
          Write(f, #$0F + DataModule2.Table1Taufort.AsString);
          Write(f, #$0F + DataModule2.Table1Taufpat.AsString);
          Write(f, #$0F + DataModule2.Table1Lebensort.AsString);
          Write(f, #$0F + DataModule2.Table1Sttag.AsString);
          Write(f, #$0F + DataModule2.Table1Stmonat.AsString);
          Write(f, #$0F + DataModule2.Table1Stjahr.AsString);
          Write(f, #$0F + DataModule2.Table1Stort.AsString);
          Write(f, #$0F + DataModule2.Table1Todesurs.AsString);
          Write(f, #$0F + DataModule2.Table1Begtag.AsString);
          Write(f, #$0F + DataModule2.Table1Begmonat.AsString);
          Write(f, #$0F + DataModule2.Table1Begjahr.AsString);
          Write(f, #$0F + DataModule2.Table1Begort.AsString);
          if Trim(DataModule2.Table1Quelleg.AsString) = '' then
            Write(f, #$0F)
          else
            Write(f, #$0F + DataModule2.Table1Quelleg.AsString);
          if Trim(DataModule2.Table1Quellet.AsString) = '' then
            Write(f, #$0F)
          else
            Write(f, #$0F + DataModule2.Table1Quellet.AsString);
          if Trim(DataModule2.Table1Quelles.AsString) = '' then
            Write(f, #$0F)
          else
            Write(f, #$0F + DataModule2.Table1Quelles.AsString);
          if Trim(DataModule2.Table1Quelleb.AsString) = '' then
            Write(f, #$0F)
          else
            Write(f, #$0F + DataModule2.Table1Quelleb.AsString);
          Memo1.Width := DBMemo1.Width;
          if Trim(DataModule2.Table1Kommentar.AsString) <> '' then
          begin
            Write(f, #$0F#$10);
            Memo1.Clear;
            Memo1.Lines.Assign(DataModule2.Table1Kommentar);
            for i := 0 to Memo1.Lines.Count - 1 do
              Write(f, Memo1.Lines[i] + #$10);
          end;
          Write(f, #$0F + DataModule2.Table1Lebt.AsString);
          Write(f, #$0F + DataModule2.Table1Namex.AsString);
          Write(f, #$0F + DataModule2.Table1IDNR.AsString);
          Write(f, #$0F + DataModule2.Table1Kistat.AsString);
          Write(f, #$0F + DataModule2.Table1Hausname.AsString);
          Write(f, #$0F + DataModule2.Table1Adr1.AsString);
          Write(f, #$0F + DataModule2.Table1Adr2.AsString);
          Write(f, #$0F + DataModule2.Table1PLZ.AsString);
          Write(f, #$0F + DataModule2.Table1Ort.AsString);
          Write(f, #$0F + DataModule2.Table1Adrzus.AsString);
          Write(f, #$0F + DataModule2.Table1Indj.AsString);
          Write(f, #$0F + DataModule2.Table1Indm.AsString);
          Write(f, #$0F + DataModule2.Table1Indt.AsString);
          Write(f, #$0F + DataModule2.Table1Alter.AsString);
          Write(f, #$0F + DataModule2.Table1Tel.AsString);
          Write(f, #$0F + DataModule2.Table1Ema.AsString);
          Write(f, #$0F + DataModule2.Table1Ur.AsString);
          Write(f, #$0F + DataModule2.Table1Quelle.AsString);
          if Trim(DataModule2.Table1Rufname.AsString) = '' then
            WriteLn(f, #$0F)
          else
            WriteLn(f, #$0F + DataModule2.Table1Rufname.AsString);
        end;
        DataModule2.Table1.Next;
        Inc(laufnummer);
      end;

      // Eheschliessungen (mrg)
      DataModule2.Table18.Open;
      DataModule2.Table18.IndexName := 'num';
      DataModule2.Table18.First;
      WriteLn(f, 'mrg');
      while not DataModule2.Table18.Eof do
      begin
        Label18.Caption := IntToStr(laufnummer);
        Label18.Refresh;
        Write(f, IntToStr(DataModule2.Table18Nummer.AsInteger));
        Write(f, #$0F + IntToStr(DataModule2.Table18Epnum.AsInteger));
        Write(f, #$0F + DataModule2.Table18Htag.AsString);
        Write(f, #$0F + DataModule2.Table18Hmonat.AsString);
        Write(f, #$0F + DataModule2.Table18Hjahr.AsString);
        Write(f, #$0F + DataModule2.Table18Hort.AsString);
        Write(f, #$0F + DataModule2.Table18Trauz.AsString);
        Write(f, #$0F + DataModule2.Table18Satag.AsString);
        Write(f, #$0F + DataModule2.Table18Samonat.AsString);
        Write(f, #$0F + DataModule2.Table18Sajahr.AsString);
        Write(f, #$0F + DataModule2.Table18Saort.AsString);
        Write(f, #$0F + DataModule2.Table18Satrauz.AsString);
        if DataModule2.Table18Verbind.AsString = 'Eheschlie' + #223 + 'ung' then
          Write(f, #$0F + 'Eheschliessung')
        else
          Write(f, #$0F + DataModule2.Table18Verbind.AsString);
        Write(f, #$0F + DataModule2.Table18Schtag.AsString);
        Write(f, #$0F + DataModule2.Table18Schmonat.AsString);
        Write(f, #$0F + DataModule2.Table18Schjahr.AsString);
        Write(f, #$0F + DataModule2.Table18Schort.AsString);
        if Trim(DataModule2.Table18Hqu.AsString) = '' then
          Write(f, #$0F)
        else
          Write(f, #$0F + DataModule2.Table18Hqu.AsString);
        if Trim(DataModule2.Table18Saqu.AsString) = '' then
          Write(f, #$0F)
        else
          Write(f, #$0F + DataModule2.Table18Saqu.AsString);
        if Trim(DataModule2.Table18Schqu.AsString) = '' then
          Write(f, #$0F)
        else
          Write(f, #$0F + DataModule2.Table18Schqu.AsString);
        Write(f, #$0F + DataModule2.Table18Indj.AsString);
        WriteLn(f, #$0F + DataModule2.Table18Indm.AsString);
        DataModule2.Table18.Next;
        if DataModule2.Table18.Eof then Break;
        Inc(laufnummer);
      end;

      // Adoptionen (adop)
      DataModule2.Table31.Open;
      WriteLn(f, 'adop');
      if DataModule2.Table31.RecordCount > 0 then
      begin
        DataModule2.Table31.IndexName := '';
        DataModule2.Table31.First;
        while not DataModule2.Table31.Eof do
        begin
          Label18.Caption := IntToStr(laufnummer);
          Label18.Refresh;
          Write(f, IntToStr(DataModule2.Table31Nummer.AsInteger));
          Write(f, #$0F + IntToStr(DataModule2.Table31Av.AsInteger));
          WriteLn(f, #$0F + IntToStr(DataModule2.Table31Am.AsInteger));
          DataModule2.Table31.Next;
          Inc(laufnummer);
        end;
      end;

      // Orte (ortv)
      DataModule2.Table13.Open;
      WriteLn(f, 'ortv');
      if DataModule2.Table13.RecordCount > 0 then
      begin
        DataModule2.Table13.IndexName := '';
        DataModule2.Table13.First;
        while not DataModule2.Table13.Eof do
        begin
          Label18.Caption := IntToStr(laufnummer);
          Label18.Refresh;
          Write(f, DataModule2.Table13Ort.AsString);
          Write(f, #$0F + DataModule2.Table13PLZ.AsString);
          Write(f, #$0F + DataModule2.Table13Land.AsString);
          Write(f, #$0F + DataModule2.Table13RegBez.AsString);
          Write(f, #$0F + DataModule2.Table13Gov.AsString);
          Write(f, #$0F + DataModule2.Table13Bland.AsString);
          Write(f, #$0F + DataModule2.Table13Gde.AsString);
          Write(f, #$0F + DataModule2.Table13Pfr.AsString);
          Write(f, #$0F + DataModule2.Table13Lkr.AsString);
          Write(f, #$0F + DataModule2.Table13Abk.AsString);
          Write(f, #$0F + DataModule2.Table13Lg.AsString);
          Write(f, #$0F + DataModule2.Table13Bg.AsString);
          WriteLn(f, #$0F + DataModule2.Table13Maid.AsString);
          DataModule2.Table13.Next;
          Inc(laufnummer);
        end;
      end;

      // Quellen (quellv)
      DataModule2.Table38.Open;
      WriteLn(f, 'quellv');
      if DataModule2.Table38.RecordCount > 0 then
      begin
        DataModule2.Table38.IndexName := '';
        DataModule2.Table38.First;
        while not DataModule2.Table38.Eof do
        begin
          Label18.Caption := IntToStr(laufnummer);
          Label18.Refresh;
          Write(f, DataModule2.Table38Titel.AsString);
          Write(f, #$0F + DataModule2.Table38Abk.AsString);
          Write(f, #$0F + DataModule2.Table38Ereig.AsString);
          Write(f, #$0F + DataModule2.Table38Von.AsString);
          Write(f, #$0F + DataModule2.Table38Bis.AsString);
          Write(f, #$0F + DataModule2.Table38Standort.AsString);
          Write(f, #$0F + DataModule2.Table38Publ.AsString);
          Write(f, #$0F + DataModule2.Table38Rep.AsString);
          Write(f, #$0F + DataModule2.Table38Bem.AsString);
          Write(f, #$0F + DataModule2.Table38Bestand.AsString);
          WriteLn(f, #$0F + DataModule2.Table38Med.AsString);
          DataModule2.Table38.Next;
          Inc(laufnummer);
        end;
      end;
    finally
      Screen.Cursor := crDefault;
    end;
  end;

  CloseFile(f);
  Label18.Visible := False;
  Label19.Visible := False;
  tabenab;
  DataModule2.Table1.Open;
  DataModule2.Table1.First;
  DataModule2.Table1.IndexName := '';
  DataModule2.Table1.FindKey([nummer]);
  DataModule2.Table18.IndexName := 'num';
  anzeigen;
end;

procedure TForm1.Datensichern1Click(Sender: TObject);
begin
  PageControl1.ActivePage := TabSheet2;

  aus1.Click;

  datsich;

  DBEdit2.SetFocus;

end;

procedure TForm1.alineu(AAnsiString: AnsiString);
begin
  { The original sets the shared database alias on all tables. B3.3: the
    alias maps to the explicitly resolved data directory, set up before
    DataModule2 is created. Table34 (LOC2.db) and Table36 (lfbh.db) have
    DFM filenames but were missing from the original assignment list;
    they are bound here as well. Table23 keeps its dynamic database name
    because it is opened on user-selected import source directories. }
  DataModule2.Table1.DatabaseName := AAnsiString;
  DataModule2.Table2.DatabaseName := AAnsiString;
  DataModule2.Table3.DatabaseName := AAnsiString;
  DataModule2.Table4.DatabaseName := AAnsiString;
  DataModule2.Table5.DatabaseName := AAnsiString;
  DataModule2.Table6.DatabaseName := AAnsiString;
  DataModule2.Table7.DatabaseName := AAnsiString;
  DataModule2.Table8.DatabaseName := AAnsiString;
  DataModule2.Table9.DatabaseName := AAnsiString;
  DataModule2.Table10.DatabaseName := AAnsiString;
  DataModule2.Table11.DatabaseName := AAnsiString;
  DataModule2.Table12.DatabaseName := AAnsiString;
  DataModule2.Table13.DatabaseName := AAnsiString;
  DataModule2.Table14.DatabaseName := AAnsiString;
  DataModule2.Table15.DatabaseName := AAnsiString;
  DataModule2.Table16.DatabaseName := AAnsiString;
  DataModule2.Table17.DatabaseName := AAnsiString;
  DataModule2.Table18.DatabaseName := AAnsiString;
  DataModule2.Table19.DatabaseName := AAnsiString;
  DataModule2.Table20.DatabaseName := AAnsiString;
  DataModule2.Table21.DatabaseName := AAnsiString;
  DataModule2.Table22.DatabaseName := AAnsiString;
  DataModule2.Table24.DatabaseName := AAnsiString;
  DataModule2.Table25.DatabaseName := AAnsiString;
  DataModule2.Table26.DatabaseName := AAnsiString;
  DataModule2.Table27.DatabaseName := AAnsiString;
  DataModule2.Table28.DatabaseName := AAnsiString;
  DataModule2.Table29.DatabaseName := AAnsiString;
  DataModule2.Table30.DatabaseName := AAnsiString;
  DataModule2.Table31.DatabaseName := AAnsiString;
  DataModule2.Table32.DatabaseName := AAnsiString;
  DataModule2.Table33.DatabaseName := AAnsiString;
  DataModule2.Table34.DatabaseName := AAnsiString;  // B3.3: LOC2.db
  DataModule2.Table35.DatabaseName := AAnsiString;
  DataModule2.Table36.DatabaseName := AAnsiString;  // B3.3: lfbh.db
  DataModule2.Table37.DatabaseName := AAnsiString;
  DataModule2.Table38.DatabaseName := AAnsiString;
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
  table1SchonOffen := DataModule2.Table1.Active;
  table3SchonOffen := DataModule2.Table3.Active;
  table4SchonOffen := DataModule2.Table4.Active;
  table5SchonOffen := DataModule2.Table5.Active;
  if not table1SchonOffen then DataModule2.Table1.Open;
  if not table3SchonOffen then DataModule2.Table3.Open;
  if not table4SchonOffen then DataModule2.Table4.Open;
  if not table5SchonOffen then DataModule2.Table5.Open;
  alterTable5Index := DataModule2.Table5.IndexName;
  alterTable5MasterSource := DataModule2.Table5.MasterSource;

  { Beziehung vor dem ersten BDE-Schreibschritt vollstaendig validieren. }
  reservierteNummer := gIntWert16;
  alterNaechsteZaehler := gIntWert16;
  alterHoechstZaehler := gIntWert120;
  DataModule2.Table4.Open;
  DataModule2.Table4.IndexName := '';
  DataModule2.Table4.First;
  { Wiederverwendung einer Nummer aus der geloeschten-Personen-Reserve hat
    Vorrang vor der monotonen naechsten Nummer. }
  reservierteNummer := gIntWert16;
  while not DataModule2.Table4.Eof do
  begin
    if DataModule2.Table4Num.AsInteger > 0 then
    begin
      reservierteNummer := DataModule2.Table4Num.AsInteger;
      Break;
    end;
    DataModule2.Table4.Next;
  end;
  if DataModule2.Table4.Eof and (reservierteNummer <= gIntWert120) then
    reservierteNummer := gIntWert120 + 1;
  DataModule2.Table1.IndexName := '';
  while DataModule2.Table1.FindKey([reservierteNummer]) do
    Inc(reservierteNummer);
  plan := AAuftrag.ErzeugeBeziehungsPlan(reservierteNummer);
  for i := 0 to High(plan) do
    if (plan[i].PersonNummer <= 0) or (plan[i].Wert < 0) or
       (plan[i].PartnerNummer < 0) then
      raise Exception.Create('Der Personen-Beziehungsplan ist ungueltig.');

  { Bestehende Eingaben der aktuellen Person werden vor dem isolierten
    Personen/Beziehungs-Commit nach dem bisherigen Hostverhalten gesichert. }
  if DataModule2.Table1.State in [dsEdit, dsInsert] then
    DataModule2.Table1.Post;
  ruecksprungNummer := DataModule2.Table1Nummer.AsInteger;

  datenbank := DataModule2.Table1.OpenDatabase;
  try
    if (datenbank = nil) or (DataModule2.Table1.Database <> datenbank) or
       (DataModule2.Table3.Database <> datenbank) or
       (DataModule2.Table4.Database <> datenbank) or
       (DataModule2.Table5.Database <> datenbank) then
      raise Exception.Create('Personen- und Beziehungsdaten liegen nicht auf derselben BDE-Datenbank.');

    if datenbank.InTransaction then
      raise Exception.Create('Personenentwurf kann nicht innerhalb einer bereits laufenden BDE-Transaktion bestaetigt werden.');
    aufrufEigeneTransaktion := True;
    datenbank.TransIsolation := tiDirtyRead;
    datenbank.StartTransaction;
    try
    DataModule2.Table1.IndexName := '';
    if DataModule2.Table1.FindKey([reservierteNummer]) then
      raise Exception.Create('Die reservierte Personen-Nummer ist bereits vergeben.');
    DataModule2.Table4.IndexName := '';
    DataModule2.Table4.First;
    while not DataModule2.Table4.Eof do
    begin
      if DataModule2.Table4Num.AsInteger = reservierteNummer then
      begin
        DataModule2.Table4.Delete;
        Break;
      end;
      DataModule2.Table4.Next;
    end;
    if reservierteNummer > gIntWert120 then
      gIntWert120 := reservierteNummer;

    DataModule2.Table1.IndexName := '';
    if not DataModule2.Table1.FindKey([AAuftrag.AktuellePersonNummer]) then
      raise Exception.Create('Die Bezugsperson konnte beim Bestaetigen nicht gefunden werden.');

    if DataModule2.Table1.State in [dsEdit, dsInsert] then
      DataModule2.Table1.Post;
    DataModule2.Table1.Append;
    DataModule2.Table1Nummer.AsInteger := reservierteNummer;
    DataModule2.Table1Vater.AsInteger := StrToIntDef(AAuftrag.Feldwert('Vater'), 0);
    DataModule2.Table1Mutter.AsInteger := StrToIntDef(AAuftrag.Feldwert('Mutter'), 0);
    DataModule2.Table1Name.AsString := AAuftrag.Feldwert('Name');
    DataModule2.Table1Vornamen.AsString := AAuftrag.Feldwert('Vornamen');
    DataModule2.Table1Geschlecht.AsString := AAuftrag.Feldwert('Geschlecht');
    DataModule2.Table1Religion.AsString := AAuftrag.Feldwert('Religion');
    DataModule2.Table1Beruf.AsString := AAuftrag.Feldwert('Beruf');
    DataModule2.Table1Gebtag.AsString := AAuftrag.Feldwert('Gebtag');
    DataModule2.Table1Gebmonat.AsString := AAuftrag.Feldwert('Gebmonat');
    DataModule2.Table1Gebjahr.AsString := AAuftrag.Feldwert('Gebjahr');
    DataModule2.Table1Gebort.AsString := AAuftrag.Feldwert('Gebort');
    DataModule2.Table1Tauftag.AsString := AAuftrag.Feldwert('Tauftag');
    DataModule2.Table1Taufmonat.AsString := AAuftrag.Feldwert('Taufmonat');
    DataModule2.Table1Taufjahr.AsString := AAuftrag.Feldwert('Taufjahr');
    DataModule2.Table1Taufort.AsString := AAuftrag.Feldwert('Taufort');
    DataModule2.Table1Taufpat.AsString := AAuftrag.Feldwert('Taufpat');
    DataModule2.Table1Lebensort.AsString := AAuftrag.Feldwert('Lebensort');
    DataModule2.Table1Sttag.AsString := AAuftrag.Feldwert('Sttag');
    DataModule2.Table1Stmonat.AsString := AAuftrag.Feldwert('Stmonat');
    DataModule2.Table1Stjahr.AsString := AAuftrag.Feldwert('Stjahr');
    DataModule2.Table1Stort.AsString := AAuftrag.Feldwert('Stort');
    DataModule2.Table1Todesurs.AsString := AAuftrag.Feldwert('Todesurs');
    DataModule2.Table1Begtag.AsString := AAuftrag.Feldwert('Begtag');
    DataModule2.Table1Begmonat.AsString := AAuftrag.Feldwert('Begmonat');
    DataModule2.Table1Begjahr.AsString := AAuftrag.Feldwert('Begjahr');
    DataModule2.Table1Begort.AsString := AAuftrag.Feldwert('Begort');
    DataModule2.Table1Quelleg.AsString := AAuftrag.Feldwert('Quelleg');
    DataModule2.Table1Quellet.AsString := AAuftrag.Feldwert('Quellet');
    DataModule2.Table1Quelles.AsString := AAuftrag.Feldwert('Quelles');
    DataModule2.Table1Quelleb.AsString := AAuftrag.Feldwert('Quelleb');
    DataModule2.Table1Quelle.AsString := AAuftrag.Feldwert('Quelle');
    DataModule2.Table1Lebt.AsString := AAuftrag.Feldwert('Lebt');
    DataModule2.Table1Namex.AsString := AAuftrag.Feldwert('Namex');
    DataModule2.Table1IDNR.AsString := AAuftrag.Feldwert('IDNR');
    DataModule2.Table1Kistat.AsString := AAuftrag.Feldwert('Kistat');
    DataModule2.Table1Hausname.AsString := AAuftrag.Feldwert('Hausname');
    DataModule2.Table1Rufname.AsString := AAuftrag.Feldwert('Rufname');
    DataModule2.Table1.Post;

    for i := 0 to High(plan) do
      case plan[i].Art of
        paaElternverweis:
          begin
            if plan[i].PersonNummer = reservierteNummer then
            begin
              if plan[i].Elternfeld = pefVater then
                DataModule2.Table1Vater.AsInteger := plan[i].Wert
              else
                DataModule2.Table1Mutter.AsInteger := plan[i].Wert;
            end
            else
            begin
              if not DataModule2.Table1.FindKey([plan[i].PersonNummer]) then
                raise Exception.Create('Person fuer Elternverweis nicht gefunden.');
              DataModule2.Table1.Edit;
              if plan[i].Elternfeld = pefVater then
                DataModule2.Table1Vater.AsInteger := plan[i].Wert
              else
                DataModule2.Table1Mutter.AsInteger := plan[i].Wert;
              DataModule2.Table1.Post;
            end;
          end;
        paaPartnerverbindung:
          begin
            DataModule2.Table5.MasterSource := nil;
            DataModule2.Table5.IndexName := '';
            DataModule2.Table5.Append;
            DataModule2.Table5Nummer.AsInteger := plan[i].PersonNummer;
            DataModule2.Table5Epnum.AsInteger := plan[i].PartnerNummer;
            DataModule2.Table5Verbind.AsString := plan[i].Verbindungsart;
            DataModule2.Table5.Post;
          end;
      end;

    if aufrufEigeneTransaktion then
      datenbank.Commit;
    Result := reservierteNummer;
    gIntWert18 := ruecksprungNummer;
    gIntWert16 := reservierteNummer + 1;
    DataModule2.Table5.IndexName := 'num';
    DataModule2.Table5.MasterSource := DataModule2.DataSource1;
    DataModule2.Table1.IndexName := '';
    if DataModule2.Table1.FindKey([ruecksprungNummer]) then
      anzeigen;
  except
    if aufrufEigeneTransaktion and datenbank.InTransaction then
      datenbank.Rollback;
    gIntWert16 := alterNaechsteZaehler;
    gIntWert120 := alterHoechstZaehler;
    if DataModule2.Table1.State in [dsEdit, dsInsert] then
      DataModule2.Table1.Cancel;
    if DataModule2.Table5.State in [dsEdit, dsInsert] then
      DataModule2.Table5.Cancel;
    DataModule2.Table5.MasterSource := nil;
    DataModule2.Table5.IndexName := alterTable5Index;
    DataModule2.Table5.MasterSource := alterTable5MasterSource;
    DataModule2.Table1.IndexName := '';
    DataModule2.Table1.FindKey([ruecksprungNummer]);
      raise;
    end;
  finally
    if datenbank <> nil then
      DataModule2.Table1.CloseDatabase(datenbank);
    if not table5SchonOffen then DataModule2.Table5.Close;
    if not table4SchonOffen then DataModule2.Table4.Close;
    if not table3SchonOffen then DataModule2.Table3.Close;
    if not table1SchonOffen then DataModule2.Table1.Close;
  end;
end;

function TForm1.PersonenBezugErmitteln: TPersonenBezug;
begin
  Result.Nummer := DataModule2.Table1Nummer.AsInteger;
  Result.Geschlecht := DataModule2.Table1Geschlecht.AsString;
  Result.VaterNummer := DataModule2.Table1Vater.AsInteger;
  Result.MutterNummer := DataModule2.Table1Mutter.AsInteger;
end;

function TForm1.PersonenEntwurfBestaetigen(
  AAuftrag: TNeuePersonAuftrag): Integer;
begin
  Result := BestaetigePersonenEntwurf(AAuftrag);
end;

procedure TForm1.tabenab;
begin
  { The controls are updated again. }
  DataModule2.Table1.EnableControls;
  DataModule2.Table5.EnableControls;
end;

procedure TForm1.SicherungsDateieinlesen1Click(Sender: TObject);
begin
  { 005E1D2C: Sicherungs-Datei einlesen. Die eigentliche Einlesearbeit
    ueberlaesst die Methode an Sikoein; danach werden die Nummern-
    Globalen gesetzt, neu1 aktiviert und die Ansicht aktualisiert. }
  PageControl1.ActivePage := TabSheet2;
  Sikoein;
  DataModule2.Table1.Last;
  gIntWert16 := DataModule2.Table1Nummer.AsInteger + 1;
  gIntWert120 := DataModule2.Table1Nummer.AsInteger;
  DataModule2.Table1.First;
  if DataModule2.Table1Nummer.AsInteger > 0 then
    neu1.Enabled := True;
  anzeigen;
end;

procedure TForm1.ChristlicheNamenstage1Click(Sender: TObject);
var
  HTMLDatei: TextFile;
  txt: AnsiString;
  url: AnsiString;
  anzahl: Integer;
  drittelA: Integer;
  drittelB: Integer;
  i: Integer;
begin
  //005FA138: die Namenstage aus Table11 nach "chnt.xml" schreiben;
  //die Namen werden in drei Spalten je ein Drittel erzeugt.
  gModus := 'CHNT';
  PageControl1.ActivePage := TabSheet2;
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
    DataModule2.Table11.Open;
    DataModule2.Table11.First;
    anzahl := DataModule2.Table11.RecordCount;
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
      DataModule2.Table11.FindKey([i]);
      txt := '<tblcnt><tab>' + DataModule2.Table11FELD001.AsString + '</tab>';
      WriteLn(HTMLDatei, txt);
      WriteLn(HTMLDatei, '<tabcnt>' + DataModule2.Table11FELD002.AsString +
        '.' + DataModule2.Table11FELD003.AsString + '.</tabcnt>');
      // zweite Spalte
      DataModule2.Table11.FindKey([drittelA]);
      WriteLn(HTMLDatei, '<tab>' + DataModule2.Table11FELD001.AsString + '</tab>');
      WriteLn(HTMLDatei, '<tabcnt>' + DataModule2.Table11FELD002.AsString +
        '.' + DataModule2.Table11FELD003.AsString + '.</tabcnt>');
      // dritte Spalte
      DataModule2.Table11.FindKey([drittelB]);
      WriteLn(HTMLDatei, '<tab>' + DataModule2.Table11FELD001.AsString + '</tab>');
      WriteLn(HTMLDatei, '<tabcnt>' + DataModule2.Table11FELD002.AsString +
        '.' + DataModule2.Table11FELD003.AsString + '.</tabcnt></tblcnt>');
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
  Form10.Caption := 'Christliche Namenstage';
  Form10.edtURL.Visible := False;
  Form10.btnZurueck.Visible := False;
  Form10.btnVor.Visible := False;
  Form10.sbtZurueck.Visible := False;
  Form10.sbtVor.Visible := False;
  Form10.sbtAlle.Visible := False;
  Browser(gDatenPfad + 'chnt.xml');
end;

procedure TForm1.FamGrafik1Click(Sender: TObject);
begin
  PageControl1.ActivePage := TabSheet2;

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
    if Form17.CheckBox7.Checked and
       (Trim(DataModule2.Table9Religion.AsString) <> '') then
      infoText := ', ' + DataModule2.Table9Religion.AsString; //005F300A
    //005F300F-005F306B: CheckBox1 (300) + IDNR (900) ->
    //' (ID: <IDNR>)'.
    if Form17.CheckBox1.Checked and
       (DataModule2.Table9IDNR.AsString <> '') then
      infoText := infoText + ' (ID: ' + DataModule2.Table9IDNR.AsString + ')'; //005F3066
    Writeln(TextFile(gHtmlDatei), '<DL><DT>');       //005F307A
    //005F3084-005F319D: Namenszeile, je nach CheckBox9 (340) mit
    //oder ohne '(DS <Nummer>)'.
    ucase(DataModule2.Table9Name.AsString, textPuffer);       //005F30C1/005F3151
    if Form17.CheckBox9.Checked then
      Writeln(TextFile(gHtmlDatei), APraefix + '<b>' + textPuffer + ' ' +
        DataModule2.Table9Vornamen.AsString + ' (DS ' +
        IntToStr(DataModule2.Table9Nummer.AsInteger) + ')' +
        infoText + '</B><BR>')                            //005F3120 (@LStrCatN 10)
    else
      Writeln(TextFile(gHtmlDatei), APraefix + '<b>' + textPuffer + ' ' +
        DataModule2.Table9Vornamen.AsString + infoText +
        '</B><BR>');                                   //005F318E (@LStrCatN 7)
    Writeln(TextFile(gHtmlDatei), '</DT><DD>');               //005F31AC
    //005F31B6-005F322C: CheckBox2 (304) + Quelle (93C) ->
    //'Qu.: <Quelle><BR>'.
    if Form17.CheckBox2.Checked and
       (Trim(DataModule2.Table9Quelle.AsString) <> '') then
      Writeln(TextFile(gHtmlDatei), 'Qu.: ' +
        DataModule2.Table9Quelle.AsString + '<BR>');   //005F3222
    //005F32BD-005F32B8: CheckBox14 (32C) + Namex (8FC) ->
    //'Schreibweisen: <Namex><BR>'.
    if Form17.CheckBox14.Checked and
       (Trim(DataModule2.Table9Namex.AsString) <> '') then
      Writeln(TextFile(gHtmlDatei), 'Schreibweisen: ' +
        Trim(DataModule2.Table9Namex.AsString) + '<BR>'); //005F32A1
    //005F32C4-005F3349: CheckBox11 (320) + Beruf (890).
    if Form17.CheckBox11.Checked and
       (Trim(DataModule2.Table9Beruf.AsString) <> '') then
      Writeln(TextFile(gHtmlDatei), einrueckung +
        DataModule2.Table9Beruf.AsString + '<BR>');    //005F332F
    //005F334E-005F33D5: CheckBox13 (328) + Hausname (908).
    if Form17.CheckBox13.Checked and
       (Trim(DataModule2.Table9Hausname.AsString) <> '') then
      Writeln(TextFile(gHtmlDatei), einrueckung +
        DataModule2.Table9Hausname.AsString + '<BR>'); //005F33C0
    //005F33DF-005F35B8: Geburt - nur wenn Gebjahr (89C) oder
    //Gebort (8A0) vorhanden; Quelleg (8E0) als ' [...]' wenn
    //CheckBox2 gesetzt; Table13.IndexName := '' vor dem FindKey.
    if (DataModule2.Table9Gebjahr.AsString <> '') or
       (DataModule2.Table9Gebort.AsString <> '') then
    begin
      quellenText := '';
      if Form17.CheckBox2.Checked and
         (Trim(DataModule2.Table9Quelleg.AsString) <> '') then
        quellenText := ' [' + DataModule2.Table9Quelleg.AsString + ']'; //005F3494
      DataModule2.Table13.IndexName := '';              //005F34A3
      datumNormalisieren(DataModule2.Table9Gebtag.AsString + '.' +
        DataModule2.Table9Gebmonat.AsString + '.' +
        DataModule2.Table9Gebjahr.AsString, datumText);     //005F354C/005F355D
      Writeln(TextFile(gHtmlDatei), einrueckung + '* ' + datumText + ' ' +
        DataModule2.Table9Gebort.AsString + quellenText + '<BR>'); //005F3594
    end;
    //005F35B8-005F37BD: Taufe - analog mit Taufjahr (8AC) /
    //Taufort (8B0), FindKey in Table13 und Quellet (8E4).
    if (DataModule2.Table9Taufjahr.AsString <> '') or
       (DataModule2.Table9Taufort.AsString <> '') then
    begin
      quellenText := '';
      if Form17.CheckBox2.Checked and
         (Trim(DataModule2.Table9Quellet.AsString) <> '') then
        quellenText := ' [' + DataModule2.Table9Quellet.AsString + ']'; //005F366D
      DataModule2.Table13.FindKey([DataModule2.Table9Taufort.AsString]); //005F36E4
      datumNormalisieren(DataModule2.Table9Tauftag.AsString + '.' +
        DataModule2.Table9Taufmonat.AsString + '.' +
        DataModule2.Table9Taufjahr.AsString, datumText);     //005F3751/005F3762
      Writeln(TextFile(gHtmlDatei), einrueckung + '~ ' + datumText + ' ' +
        DataModule2.Table9Taufort.AsString + quellenText + '<BR>'); //005F3793
    end;
    //005F37BD-005F3853: CheckBox4 (30C) + Taufpat (8B4).
    if Form17.CheckBox4.Checked and
       (Trim(DataModule2.Table9Taufpat.AsString) <> '') then
      Writeln(TextFile(gHtmlDatei), einrueckung + '   Taufpate(n): ' +
        DataModule2.Table9Taufpat.AsString + '<BR>');   //005F3834
    //005F3853-005F390D: Todesursache (8CC) als ' (...)' wenn
    //CheckBox8 (31C) gesetzt ist.
    ursachenText := '';
    if Form17.CheckBox8.Checked and
       (Trim(DataModule2.Table9Todesurs.AsString) <> '') then
      ursachenText := ' (' + DataModule2.Table9Todesurs.AsString + ')'; //005F38CC
    //005F390D-005F3B0D: Sterben - Jahr (8C4) oder Ort (8C8).
    if (DataModule2.Table9Stjahr.AsString <> '') or
       (DataModule2.Table9Stort.AsString <> '') then
    begin
      //Alter (92C) und Quelles (8E8) als eigene Klammern.
      alterText := '';
      if Form17.CheckBox15.Checked and
         (DataModule2.Table9Alter.AsString <> '') then
        alterText := ' (' + DataModule2.Table9Alter.AsString + ')';   //005F3975
      quellenText := '';
      if Form17.CheckBox2.Checked and
         (Trim(DataModule2.Table9Quelles.AsString) <> '') then
        quellenText := ' [' + DataModule2.Table9Quelles.AsString + ']'; //005F39F3
      DataModule2.Table13.FindKey([DataModule2.Table9Stort.AsString]); //005F3A2E
      datumNormalisieren(DataModule2.Table9Sttag.AsString + '.' +
        DataModule2.Table9Stmonat.AsString + '.' +
        DataModule2.Table9Stjahr.AsString, datumText);      //005F3A96/005F3AA6
      Writeln(TextFile(gHtmlDatei), einrueckung + '+ ' + datumText + ' ' +
        DataModule2.Table9Stort.AsString + ursachenText + alterText +
        quellenText + '<BR>');                             //005F3AEE (@LStrCatN 9)
    end;
    //005F3B0D-005F3D12: Beginn - Jahr (8D8) oder Ort (8DC),
    //Quelleb (8EC) als ' [...]', FindKey in Table13.
    if (DataModule2.Table9Begjahr.AsString <> '') or
       (DataModule2.Table9Begort.AsString <> '') then
    begin
      quellenText := '';
      if Form17.CheckBox2.Checked and
         (Trim(DataModule2.Table9Quelleb.AsString) <> '') then
        quellenText := ' [' + DataModule2.Table9Quelleb.AsString + ']'; //005F3BC2
      DataModule2.Table13.FindKey([DataModule2.Table9Begort.AsString]); //005F3C39
      datumNormalisieren(DataModule2.Table9Begtag.AsString + '.' +
        DataModule2.Table9Begmonat.AsString + '.' +
        DataModule2.Table9Begjahr.AsString, datumText);     //005F3CA1/005F3CB1
      Writeln(TextFile(gHtmlDatei), einrueckung + '# ' + datumText + ' ' +
        DataModule2.Table9Begort.AsString + quellenText + '<BR>'); //005F3CF3
    end;
    //005F3D12-005F3D8A: Lebensort (8B8).
    if Trim(DataModule2.Table9Lebensort.AsString) <> '' then
      Writeln(TextFile(gHtmlDatei), einrueckung + 'Lebt(e) in ' +
        DataModule2.Table9Lebensort.AsString + '<BR>'); //005F3D70
    //005F3D8F-005F3E9C: CheckBox3 (308) + Kommentar (8F0) - der
    //Memo-Text wird ueber FieldByName('kommentar') in Memo1
    //kopiert und zeilenweise mit '<BR>' geschrieben.
    if Form17.CheckBox3.Checked and
       (DataModule2.Table9Kommentar.AsString <> '') then
    begin
      Memo1.Width := DBMemo1.Width;                    //005F3D36
      Memo1.Font.Size := DBMemo1.Font.Size;            //005F3DF9
      Memo1.Clear;                                     //005F3E06
      Memo1.Lines.Assign(
        DataModule2.Table9.FieldByName('kommentar'));  //005F3E2E
      for kommentarIndex := 0 to Memo1.Lines.Count - 1 do         //005F3E45/005F3E9C
        Writeln(TextFile(gHtmlDatei),
          Memo1.Lines[kommentarIndex] + '<BR>');                  //005F3E77
    end;
    //005F3E9E-005F4B1A: Ehe-Zeilen - nur wenn der Praefix einen
    //Punkt enthaelt ('1. ...' = Generationsebene) und CheckBox12
    //(324) gesetzt ist. Table18 [140] enthaelt die Ehen.
    if (Pos('. ', APraefix) > 0) and Form17.CheckBox12.Checked then
    begin
      DataModule2.Table18.IndexName := 'num';           //005F3EAB
      DataModule2.Table17.IndexName := '';              //005F3EBA
      if DataModule2.Table18.FindKey(
           [DataModule2.Table9Nummer.AsInteger]) then   //005F3F1B
      begin
        while (not DataModule2.Table18.EOF) and
              (DataModule2.Table18Nummer.AsInteger =
               DataModule2.Table9Nummer.AsInteger) do
        begin
          //005F3F2D-005F43A1: Text der Ehe-Zeile aus den
          //Ehefeldern und dem Partner in Table17.
          zeilenText := '';
          if (Trim(DataModule2.Table18Sajahr.AsString) <> '') or
             (Trim(DataModule2.Table18Saort.AsString) <> '') then
          begin
            datumNormalisieren(DataModule2.Table18Satag.AsString + '.' +
              DataModule2.Table18Samonat.AsString + '.' +
              DataModule2.Table18Sajahr.AsString, datumText);  //005F4009
            zeilenText := 'oo (S) ' + datumText + ' ' +
                     DataModule2.Table18Saort.AsString + ': '; //005F403F
          end
          else if (Trim(DataModule2.Table18Hjahr.AsString) <> '') or
                  (Trim(DataModule2.Table18Hort.AsString) <> '') then
          begin
            datumNormalisieren(DataModule2.Table18Htag.AsString + '.' +
              DataModule2.Table18Hmonat.AsString + '.' +
              DataModule2.Table18Hjahr.AsString, datumText);  //005F4171/005F4227
            if Pos('Ehes', DataModule2.Table18Verbind.AsString) > 0 then
            begin
              if DataModule2.Table18Verbind.AsString = 'HK' then
                zeilenText := 'oo (K) ' + datumText + ' ' +
                         DataModule2.Table18Hort.AsString + ' '
              else
                zeilenText := 'oo ' + datumText + ' ' +
                         DataModule2.Table18Hort.AsString + ' ';
            end
            else
              zeilenText := 'o-o ' + datumText + ' ' +
                       DataModule2.Table18Hort.AsString + ': ';
          end
          else
          begin
            if Pos('Ehes', DataModule2.Table18Verbind.AsString) > 0 then
              zeilenText := 'oo : '                         //005F434C
            else
              zeilenText := 'o-o ' + DataModule2.Table18Hjahr.AsString +
                       ' ' + DataModule2.Table18Hort.AsString + ': ';
          end;
          //005F43A1-005F448A: Partner aus Table17 [13C] anhand
          //Epnum (4CC) - Name gross, Vorname, Beruf.
          if DataModule2.Table17.FindKey(
               [DataModule2.Table18Epnum.AsInteger]) then //005F43CB
          begin
            ucase(DataModule2.Table17Name.AsString, textPuffer); //005F43F9
            zeilenText := zeilenText + textPuffer + ' ' +
                     DataModule2.Table17Vornamen.AsString;
            if Trim(DataModule2.Table17Beruf.AsString) <> '' then
              zeilenText := zeilenText + ', ' +
                       DataModule2.Table17Beruf.AsString; //005F4485
          end;
          personenNummer := DataModule2.Table17Nummer.AsInteger; //005F4497 (EDI)
          //005F44BF-005F4766: Eltern des Partners als '&lt'/'&gt'
          //(Vater 948, Mutter 94C), dazwischen jeweils FindKey zurueck.
          if (DataModule2.Table17Vater.AsInteger > 0) or
             (DataModule2.Table17Mutter.AsInteger > 0) then
          begin
            if DataModule2.Table17Vater.AsInteger > 0 then
            begin
              DataModule2.Table17.FindKey(
                [DataModule2.Table17Vater.AsInteger]);    //005F44FE
              ucase(DataModule2.Table17Name.AsString, textPuffer);
              zeilenText := zeilenText + ' &lt' + textPuffer + ' ' +
                       DataModule2.Table17Vornamen.AsString;
              if Trim(DataModule2.Table17Beruf.AsString) <> '' then
                zeilenText := zeilenText + ', ' +
                         DataModule2.Table17Beruf.AsString;
              DataModule2.Table17.FindKey([personenNummer]);    //005F4610
              zeilenText := zeilenText + '/';                       //005F45EE
            end
            else
              zeilenText := zeilenText + '/';
            if DataModule2.Table17Mutter.AsInteger > 0 then
            begin
              DataModule2.Table17.FindKey(
                [DataModule2.Table17Mutter.AsInteger]);   //005F4654
              ucase(DataModule2.Table17Name.AsString, textPuffer);
              zeilenText := zeilenText + textPuffer + ' ' +
                       Trim(DataModule2.Table17Vornamen.AsString);
              if Trim(DataModule2.Table17Beruf.AsString) <> '' then
                zeilenText := zeilenText + ', ' +
                         DataModule2.Table17Beruf.AsString;
              zeilenText := zeilenText + '&gt';                     //005F473F
            end
            else
              zeilenText := zeilenText + '&gt;';
            DataModule2.Table17.FindKey([personenNummer]);      //005F4761
          end;
          //005F4766-005F4AAB: Geburts-/Tauf-/Sterbedaten des
          //Partners aus Table17 (964..970 / 974..980 / 98C..998).
          if (Trim(DataModule2.Table17Gebjahr.AsString) <> '') or
             (Trim(DataModule2.Table17Gebort.AsString) <> '') then
          begin
            datumNormalisieren(DataModule2.Table17Gebtag.AsString + '.' +
              DataModule2.Table17Gebmonat.AsString + '.' +
              DataModule2.Table17Gebjahr.AsString, datumText); //005F483D
            zeilenText := zeilenText + ' * ' + datumText + ' ' +
                     DataModule2.Table17Gebort.AsString;
          end;
          if (Trim(DataModule2.Table17Taufjahr.AsString) <> '') or
             (Trim(DataModule2.Table17Taufort.AsString) <> '') then
          begin
            datumNormalisieren(DataModule2.Table17Tauftag.AsString + '.' +
              DataModule2.Table17Taufmonat.AsString + '.' +
              DataModule2.Table17Taufjahr.AsString, datumText); //005F494F
            zeilenText := zeilenText + ' ~ ' + datumText + ' ' +
                     DataModule2.Table17Taufort.AsString;
          end;
          if (Trim(DataModule2.Table17Stjahr.AsString) <> '') or
             (Trim(DataModule2.Table17Stort.AsString) <> '') then
          begin
            DataModule2.Table13.FindKey(
              [DataModule2.Table17Stort.AsString]);       //005F49F7
            datumNormalisieren(DataModule2.Table17Sttag.AsString + '.' +
              DataModule2.Table17Stmonat.AsString + '.' +
              DataModule2.Table17Stjahr.AsString, datumText); //005F4A75
            zeilenText := zeilenText + ' + ' + datumText + ' ' +
                     DataModule2.Table17Stort.AsString;
          end;
          Writeln(TextFile(gHtmlDatei), zeilenText + '<BR>'); //005F4ACE
          DataModule2.Table18.Next;                        //005F4AE0
          if DataModule2.Table18.EOF then Break;
        end;
      end;
    end;
    //005F4B1A-005F5079: Adoptierte Eltern/Kinder aus Table31 [2A4]
    //und der abschliessende </DD></DL>-Tag.
    DataModule2.Table13.IndexName := '';                //005F4B24
    textPuffer := '';                                        //005F4B2C (ebp-20)
    if DataModule2.Table17.FindKey(
         [DataModule2.Table9Nummer.AsInteger]) then    //005F4B77
    begin
      //005F4B7C-005F4DDD: Kistat (9D4) gesetzt -> die adoptierten
      //Eltern aus Table31 (Av 2B0 / Am 2B4) aufloesen.
      if DataModule2.Table17Kistat.AsString <> '' then
      begin
        DataModule2.Table31.Open;                      //005F4B41
        DataModule2.Table31.IndexName := '';           //005F4BB3
        if DataModule2.Table31.FindKey(
             [DataModule2.Table9Nummer.AsInteger]) then //005F4BE2
        begin
          { Original 005F4C19: nur Table17.FindKey([Table31Av]).
            Ein zusaetzliches Table31.FindKey([Av]) schlug fehl
            (Table31 enthaelt nur Nummer=2) und unterdrueckte die
            Adoptionszeile. }
          if DataModule2.Table17.FindKey(
               [DataModule2.Table31Av.AsInteger]) then   //005F4C19
          begin
            textPuffer := DataModule2.Table17Name.AsString + ' ' +
                    DataModule2.Table17Vornamen.AsString;
            if Trim(DataModule2.Table17Beruf.AsString) <> '' then
              textPuffer := textPuffer + ', ' + DataModule2.Table17Beruf.AsString;
            DataModule2.Table17.FindKey(
              [DataModule2.Table31Am.AsInteger]);      //005F4CDE
            if DataModule2.Table17.FindKey(
                 [DataModule2.Table31Am.AsInteger]) then //005F4CE5
            begin
              if Trim(textPuffer) <> '' then textPuffer := textPuffer + ' und '; //005F4CF9
              textPuffer := textPuffer + DataModule2.Table17Name.AsString +
                      ' ' + DataModule2.Table17Vornamen.AsString;
              if Trim(DataModule2.Table17Beruf.AsString) <> '' then
                textPuffer := textPuffer + ', ' +
                        DataModule2.Table17Beruf.AsString;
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
      DataModule2.Table31.Open;                        //005F4DF4
      if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'M' then
        DataModule2.Table31.IndexName := 'adopv';      //005F4E3C
      if UpperCase(DataModule2.Table9Geschlecht.AsString) = 'W' then
        DataModule2.Table31.IndexName := 'adopm';      //005F4E84
      kommentarIndex := 1;                                        //005F4E89 (ESI)
      if DataModule2.Table31.FindKey(
           [DataModule2.Table9Nummer.AsInteger]) then  //005F4EB8
      begin
        repeat
          if DataModule2.Table17.FindKey(
               [DataModule2.Table31Nummer.AsInteger]) then //005F4EF4
          begin
            if kommentarIndex > 1 then textPuffer := textPuffer + '; ';       //005F4F0E
            textPuffer := textPuffer + DataModule2.Table17Name.AsString +
                    ' ' + DataModule2.Table17Vornamen.AsString;
            if Trim(DataModule2.Table17Beruf.AsString) <> '' then
              textPuffer := textPuffer + ', ' +
                      DataModule2.Table17Beruf.AsString;
            Inc(kommentarIndex);                                  //005F4FA4
          end;
          DataModule2.Table31.Next;                    //005F4FAD
          if DataModule2.Table31.EOF then Break;
        until (DataModule2.Table31Av.AsInteger <>
               DataModule2.Table9Nummer.AsInteger) and
              (DataModule2.Table31Am.AsInteger <>
               DataModule2.Table9Nummer.AsInteger);    //005F5005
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
  PageControl1.ActivePage := TabSheet2;
  speich1;
  Form10.ShowModal;
end;

procedure TForm1.entfernen1Click(Sender: TObject);
var
  jpgName, bmpName, pfad: string;
begin
  { The picture of the person is removed; the file is kept with a new
    name, so that it is not lost. }
  PageControl1.ActivePage := TabSheet2;
  jpgName := UpperCase(SysUtils.ExtractFileName(gStrWert12));
  bmpName := UpperCase(SysUtils.ExtractFileName(gStrWert14));
  aus1.Click;
  pfad := gDatenPfad + 'bilder\';  // B3.3: Datenpfad statt EXE-Ordner

  { B4.3: Dateipruefung, Archivname und Loeschen liegen im Service. }
  if TBildService.DateiVorhanden(pfad + jpgName) then
  begin
    Image1.Picture.SaveToFile(pfad + TBildService.ArchivName(jpgName));
    TBildService.LoescheBild(pfad + jpgName);
  end;

  if TBildService.DateiVorhanden(pfad + bmpName) then
  begin
    Image1.Picture.SaveToFile(pfad + TBildService.ArchivName(bmpName));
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
  PageControl1.ActivePage := TabSheet2;
  nummer := DataModule2.Table1Nummer.AsInteger;
  aus1.Click;
  try
    Screen.Cursor := crHourGlass;
    Label19.Show;
    listen_akt;
    Label19.Visible := False;
  finally
    Screen.Cursor := crDefault;
  end;
  DataModule2.Table1.Last;
  DataModule2.Table1.First;
  DataModule2.Table1.FindKey([nummer]);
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
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  nummer := DataModule2.Table1Nummer.AsInteger;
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
      Image1.Picture.LoadFromFile(datei);
      i := TBildService.FreierBuchstabe(gDatenPfad, nummer, '.jpg');
      if i >= 0 then
        Image1.Picture.SaveToFile(pfad + 'b' + IntToStr(nummer) +
          Chr(i + 61) + '.jpg');
    end
    else if UpperCase(SysUtils.ExtractFileExt(datei)) = '.BMP' then
    begin
      Image1.Picture.LoadFromFile(datei);
      i := TBildService.FreierBuchstabe(gDatenPfad, nummer, '.bmp');
      if i >= 0 then
        Image1.Picture.SaveToFile(pfad + 'b' + IntToStr(nummer) +
          Chr(i + 61) + '.bmp');
    end;
    TBildService.LoescheBild(pfad + name);
  end;
  UpDown1.Visible := True;

  { The picture is scaled to the height of the image control. }
  if Image1.Picture.Graphic is TJPEGImage then
  begin
    verhaeltnis := Image1.Height * 1.0 / Image1.Picture.Graphic.Height;
    Image1.Width := Round(Image1.Picture.Graphic.Width * verhaeltnis);
  end;
  if Image1.Picture.Graphic is TBitmap then
  begin
    verhaeltnis := Image1.Height * 1.0 / Image1.Picture.Graphic.Height;
    Image1.Width := Round(Image1.Picture.Graphic.Width * verhaeltnis);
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
       DataModule2.Table1Nummer.AsInteger, Chr(Ord(z) + 1), '.jpg')) then
      gIntWert129 := gIntWert129 + 1;
  if Ord(AButton) = 1 then
    if gIntWert129 > Ord('a') then
      gIntWert129 := gIntWert129 - 1;

  jpgneu := TBildService.BildDatei(gDatenPfad,
    DataModule2.Table1Nummer.AsInteger, Chr(gIntWert129), '.jpg');
  bmpneu := TBildService.BildDatei(gDatenPfad,
    DataModule2.Table1Nummer.AsInteger, Chr(gIntWert129), '.bmp');
  jpgalt := TBildService.BildDatei(gDatenPfad,
    DataModule2.Table1Nummer.AsInteger, z, '.jpg');
  bmpalt := TBildService.BildDatei(gDatenPfad,
    DataModule2.Table1Nummer.AsInteger, z, '.bmp');

  if TBildService.DateiVorhanden(jpgneu) then
  begin
    Image1.Picture.LoadFromFile(jpgneu);
    gStrWert12 := jpgneu;
    if Image1.Picture.Graphic is TJPEGImage then
    begin
      { fdivrp des Originals rechnet Image1.Height / Graphic.Height. }
      faktor := Image1.Height / Image1.Picture.Graphic.Height;
      Image1.Width := Round(Image1.Picture.Graphic.Width * faktor);
    end;
  end
  else
  begin
    if TBildService.DateiVorhanden(jpgalt) then
    begin
      Image1.Picture.LoadFromFile(jpgalt);
      gStrWert12 := jpgalt;
    end
    else
    begin
      gStrWert14 := bmpalt;
    end;
  end;
  ActiveControl := ComboBox4;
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
  gespeichert := DataModule2.Table1Nummer.AsInteger;
  DataModule2.Table10.Open;
  DataModule2.Table10.IndexName := 'num';
  if not DataModule2.Table10.FindKey([ANummer]) then
    Exit;
  quell := '';
  if Form17.CheckBox2.Checked and
     (Trim(DataModule2.Table10Hqu.AsString) <> '') then
    quell := ' [' + DataModule2.Table10Hqu.AsString + ']';
  if (Trim(DataModule2.Table10Sajahr.AsString) <> '') or
     (Trim(DataModule2.Table10Saort.AsString) <> '') then
  begin
    datum := DataModule2.Table10Satag.AsString + '.' +
      DataModule2.Table10Samonat.AsString + '.' +
      DataModule2.Table10Sajahr.AsString;
    datumNormalisieren(datum, nameText);
    WriteLn(TextFile(gHtmlDatei), 'oo (S): ' + nameText + ' ' +
      DataModule2.Table10Saort.AsString + quell + '<BR>');
    if Form17.CheckBox6.Checked and
       (Trim(DataModule2.Table10Trauz.AsString) <> '') then
      WriteLn(TextFile(gHtmlDatei), 'TZ: ' + DataModule2.Table10Trauz.AsString + '<BR>');
  end;
  if (Trim(DataModule2.Table10Schjahr.AsString) <> '') or
     (Trim(DataModule2.Table10Schort.AsString) <> '') then
  begin
    datum := DataModule2.Table10Schtag.AsString + '.' +
      DataModule2.Table10Schmonat.AsString + '.' +
      DataModule2.Table10Schjahr.AsString;
    datumNormalisieren(datum, nameText);
    WriteLn(TextFile(gHtmlDatei), 'o|o ' + nameText + ' ' +
      DataModule2.Table10Schort.AsString + quell + '<BR>');
  end;
  DataModule2.Table1.FindKey([gespeichert]);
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
  verbind := DataModule2.Table5Verbind.AsString;
  //005F7B2C..005F7D2F: Trauung (S)
  quell := '';
  if Form17.CheckBox2.Checked and
     (Trim(DataModule2.Table5Saqu.AsString) <> '') then
    quell := ' [' + DataModule2.Table5Saqu.AsString + ']';
  if (Trim(DataModule2.Table5Sajahr.AsString) <> '') or
     (Trim(DataModule2.Table5Saort.AsString) <> '') then
  begin
    datum := DataModule2.Table5Satag.AsString + '.' +
      DataModule2.Table5Samonat.AsString + '.' +
      DataModule2.Table5Sajahr.AsString;
    datumNormalisieren(datum, nameText);
    WriteLn(TextFile(gHtmlDatei), 'oo (S): ' + nameText + ' ' +
      DataModule2.Table5Saort.AsString + quell + '<BR>');       //005F7BD5
    if Form17.CheckBox6.Checked and
       (Trim(DataModule2.Table5Satrauz.AsString) <> '') then
      WriteLn(TextFile(gHtmlDatei), 'TZ: ' +
        DataModule2.Table5Satrauz.AsString + '<BR>');           //005F7CEC
  end;
  //005F7D39..005F8178: Eheschliessung (H) und Trauzeugen
  quell := '';
  if Form17.CheckBox2.Checked and
     (Trim(DataModule2.Table5Hqu.AsString) <> '') then
    quell := ' [' + DataModule2.Table5Hqu.AsString + ']';
  if (Trim(DataModule2.Table5Hjahr.AsString) <> '') or
     (Trim(DataModule2.Table5Hort.AsString) <> '') then
  begin
    datum := DataModule2.Table5Htag.AsString + '.' +
      DataModule2.Table5Hmonat.AsString + '.' +
      DataModule2.Table5Hjahr.AsString;
    datumNormalisieren(datum, nameText);
    if Pos('Ehes', verbind) > 0 then
    begin
      if DataModule2.Table5Htag.AsString = 'HK' then
        WriteLn(TextFile(gHtmlDatei), 'oo (K) ' + nameText + ' ' +
          DataModule2.Table5Hort.AsString + quell + '<BR>')     //005F7EA3
      else
        WriteLn(TextFile(gHtmlDatei), 'oo ' + nameText + ' ' +
          DataModule2.Table5Hort.AsString + quell + '<BR>');   //005F7F79
    end
    else if Pos('and', verbind) > 0 then
      WriteLn(TextFile(gHtmlDatei), 'o-o ' + nameText + ' ' +
        DataModule2.Table5Hort.AsString + quell + '<BR>');     //005F8076
    if Form17.CheckBox6.Checked and
       (Trim(DataModule2.Table5Trauz.AsString) <> '') then
      WriteLn(TextFile(gHtmlDatei), 'TZ: ' +
        DataModule2.Table5Trauz.AsString + '<BR>');            //005F812A
  end;
  //005F8177..005F8313: Scheidung/Trennung (Sch)
  quell := '';
  if Form17.CheckBox2.Checked and
     (Trim(DataModule2.Table5Schqu.AsString) <> '') then
    quell := ' [' + DataModule2.Table5Schqu.AsString + ']';
  if (Trim(DataModule2.Table5Schjahr.AsString) <> '') or
     (Trim(DataModule2.Table5Schort.AsString) <> '') then
  begin
    datum := DataModule2.Table5Schtag.AsString + '.' +
      DataModule2.Table5Schmonat.AsString + '.' +
      DataModule2.Table5Schjahr.AsString;
    datumNormalisieren(datum, nameText);
    WriteLn(TextFile(gHtmlDatei), 'o|o ' + nameText + ' ' +
      DataModule2.Table5Schort.AsString + quell + '<BR>');     //005F8242
  end;
end;

procedure TForm1.FamblHTML;
var
  startNr: Integer;                            //edi
  nameText, zusatzText, dateiName, textPuffer, filterText: AnsiString; //[ebp-0C]/[-60]/[-5C]
  tuText, alterText: AnsiString;             //Todesursache/Alter-Klammern
  vaterNr, mutterNr, kindNr, kindNr2, gridZeile: Integer;
  hatKindUeberschrift: Boolean;
begin
  { (005F53E4..005F9A19) Familienblatt als HTML-Datei erzeugen:
    die Startperson und ihre Verwandten werden in eine Textdatei
    'fambl.htm' geschrieben und danach im Webbrowser angezeigt.
    Der Frame hat 212 verwaltete Slots, Handler 005F9A09; der
    finally-Koerper raeumt nur Strings -> leerer finally. }
  try
    //005F540F-005F5425: Startnummer und Table1-Index zuruecksetzen.
    startNr := DataModule2.Table1Nummer.AsInteger;   //005F5419 (edi)
    kindNr := 1;                                      //005F55EB ([ebp-24])
    DataModule2.Table1.IndexName := '';              //005F5425
    //005F542A-005F54EE: Jahresfilter, wenn gJahresFilter > 1.
    if gJahresFilter > 1 then                       //005F5431
    begin
      filterText := jahrFilterText(gJahresFilter);    //005F5469 (@LStrCatN 4)
      DataModule2.Table1.Filter := filterText;          //005F5478 ([ecx+198])
      DataModule2.Table1.Filtered := True;           //005F5487 ([ecx+190])
      DataModule2.Table9.Filter := filterText;          //005F54D1
      DataModule2.Table9.Filtered := True;           //005F54E3
      DBText1.Color := $FFFF;                       //005F54F4 (0FFFF)
    end;
    //005F54F9-005F550A: Startperson in Table1 suchen.
    DataModule2.Table1.FindKey([startNr]);           //005F550A
    //005F550F-005F553B: Titel-Tabelle (530) mit Index 'tit'.
    DataModule2.Table38.Open;                        //005F5517
    DataModule2.Table38.IndexName := 'tit';          //005F5529
    DataModule2.Table38.First;                       //005F5536
    //005F553B-005F55B1: Form10-Schaltflaechen umschalten.
    Form10.edtURL.Visible := False;                   //005F554A (31C)
    Form10.btnVor.Visible := False;                 //005F555E (324)
    Form10.btnZurueck.Visible := False;                 //005F5572 (320)
    Form10.sbtZurueck.Visible := True;             //005F5586 (308)
    Form10.sbtVor.Visible := True;             //005F559A (30C)
    Form10.sbtAlle.Visible := False;            //005F55AE (318)
    //005F55B3-005F55D5: Nummernpfad um die Startnummer ergaenzern.
    textPuffer := zahl6(DataModule2.Table1Nummer.AsInteger); //005F55C3 ([ebp-58])
    gStrTextWert114 := textPuffer + '*';                     //005F55D5 (@LStrCat3)
    //005F55DA-005F55E6: Registerkarte 2 und Ausgabe-Datei.
    PageControl1.ActivePage := TabSheet2;            //005F55E6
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
    if Form17.CheckBox1.Checked and
       (DataModule2.Table1IDNR.AsString <> '') then   //005F576E
      zusatzText := ' (ID: ' +
        DataModule2.Table1IDNR.AsString + ')';        //005F579D
    if Form17.CheckBox7.Checked and
       (Trim(DataModule2.Table1Religion.AsString) <> '') then //005F56FE
      zusatzText := ', ' + DataModule2.Table1Religion.AsString + zusatzText; //005F573C
    //005F57A0-005F579D: Beruf (550) und Hausname (5C8) optional
    //an zusatzText haengen.
    if Form17.CheckBox11.Checked and
       (Trim(DataModule2.Table1Beruf.AsString) <> '') then      //005F57B4
      zusatzText := zusatzText + ', ' + DataModule2.Table1Beruf.AsString; //005F57FA
    if Form17.CheckBox13.Checked and
       (Trim(DataModule2.Table1Hausname.AsString) <> '') then   //005F5816
      zusatzText := zusatzText + ', ' + DataModule2.Table1Hausname.AsString; //005F586E
    //005F5873-005F59A3: Lebensdaten in Klammern hinter den Namen.
    if Trim(DataModule2.Table1Gebjahr.AsString) <> '' then      //005F589E
    begin
      zusatzText := zusatzText + ' (' + DataModule2.Table1Gebjahr.AsString + ' - ';
      if Trim(DataModule2.Table1Stjahr.AsString) <> '' then
        zusatzText := zusatzText + DataModule2.Table1Stjahr.AsString + ')'
      else
        zusatzText := zusatzText + ')';
    end
    else if Trim(DataModule2.Table1Stjahr.AsString) <> '' then
      zusatzText := zusatzText + ' ( - ' + DataModule2.Table1Stjahr.AsString + ')';
    //005F59A3-005F5AEF: Namenszeile; CheckBox9 (340) schaltet
    //auf Grossbuchstaben und haengt ' (DS Nummer)' an.
    if Form17.CheckBox9.Checked then                            //005F59BA
    begin
      ucase(DataModule2.Table1Name.AsString, nameText);            //005F59E6
      textPuffer := '<small><B>' + nameText + ' ' +
        DataModule2.Table1Vornamen.AsString + ' (DS ' +
        IntToStr(startNr) + ')' + zusatzText + '</B><HR>';         //005F5A4A (@LStrCatN 9)
    end
    else
    begin
      { 005F5A94: the original calls ucase in BOTH branches; without
        CheckBox9 only the '(DS Nummer)' part is omitted. The old
        reconstruction used the raw name and an extra blank. }
      ucase(DataModule2.Table1Name.AsString, nameText);            //005F5A94
      textPuffer := '<small><B>' + nameText + ' ' +
        DataModule2.Table1Vornamen.AsString + zusatzText + '</B><HR>'; //005F5AD0 (@LStrCatN 6)
    end;
    WriteLn(TextFile(gHtmlDatei), textPuffer);
    //005F5AEF-005F5C19: Quelle (5FC) und Schreibweisen (5BC).
    if Form17.CheckBox2.Checked and
       (DataModule2.Table1Quelle.AsString <> '') then
      WriteLn(TextFile(gHtmlDatei), 'Qu.: ' + DataModule2.Table1Quelle.AsString + '<BR>'); //005F5B52
    if Form17.CheckBox14.Checked and
       (Trim(DataModule2.Table1Namex.AsString) <> '') then
      WriteLn(TextFile(gHtmlDatei), 'Schreibweisen: ' +
        Trim(DataModule2.Table1Namex.AsString) + '<BR>');       //005F5BFA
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
       (DataModule2.Table1Nummer.AsInteger = StrToInt(gStrTextWert1)) then
      gStrTextWert16 := gBildPfad;                              //005F5CDB
    //005F5C98-005F5D80: Bild existiert? dann <IMG SRC=...>.
    if FileExists(gStrTextWert16) then
      WriteLn(TextFile(gHtmlDatei), '<IMG SRC="' + gStrTextWert16 +
        '" Border=1 Align=right Height=150>');                  //005F5D26/@LStrCatN
    //005F5D95-005F5F02: Geburtszeile '* TT.MM.JJJJ Ort [Quelle]'
    //mit normalisiertem Datum (datumNormalisieren = 005D31EC).
    zusatzText := '';                                       //[ebp-14]
    if Form17.CheckBox2.Checked and
       (DataModule2.Table1Quelleg.AsString <> '') then
      zusatzText := ' [' + DataModule2.Table1Quelleg.AsString + ']';
    if (Trim(DataModule2.Table1Gebjahr.AsString) <> '') or
       (Trim(DataModule2.Table1Gebort.AsString) <> '') then //005F5DFE
    begin
      textPuffer := DataModule2.Table1Gebtag.AsString + '.' +
        DataModule2.Table1Gebmonat.AsString + '.' +
        DataModule2.Table1Gebjahr.AsString;              //005F5E96 (@LStrCatN 5)
      datumNormalisieren(textPuffer, nameText);                   //005F5EA7
      WriteLn(TextFile(gHtmlDatei), '* ' + nameText + ' ' + DataModule2.Table1Gebort.AsString +
        zusatzText + '<BR>');                               //005F5EE3
    end;
    //005F5F02-005F5F80: Quellet (5A4) als '[Quelle]' merken.
    zusatzText := '';
    if Form17.CheckBox2.Checked and
       (DataModule2.Table1Quellet.AsString <> '') then
      zusatzText := ' [' + DataModule2.Table1Quellet.AsString + ']';
    //005F5F80-005F6086: Taufzeile '~ TT.MM.JJJJ Ort [Quelle]'.
    if (Trim(DataModule2.Table1Taufjahr.AsString) <> '') or
       (Trim(DataModule2.Table1Taufort.AsString) <> '') then
    begin
      textPuffer := DataModule2.Table1Tauftag.AsString + '.' +
        DataModule2.Table1Taufmonat.AsString + '.' +
        DataModule2.Table1Taufjahr.AsString;
      datumNormalisieren(textPuffer, nameText);
      WriteLn(TextFile(gHtmlDatei), '~ ' + nameText + ' ' + DataModule2.Table1Taufort.AsString +
        zusatzText + '<BR>');                               //005F6080
    end;
    //005F60AF/005F60C6: '   Taufpate(n): ' aus Taufpat (984) nur bei
    //CheckBox4 (Taufpaten, Offset 30C).
    if Form17.CheckBox4.Checked and
       (Trim(DataModule2.Table1Taufpat.AsString) <> '') then
      WriteLn(TextFile(gHtmlDatei), '   Taufpate(n): ' + DataModule2.Table1Taufpat.AsString +
        '<BR>');                                         //005F6113
    //005F6120-005F63B1: Sterbezeile '+ TT.MM.JJJJ Ort [Quelle]'
    //mit Quelles (5A8).
    zusatzText := '';
    if Form17.CheckBox2.Checked and
       (DataModule2.Table1Quelles.AsString <> '') then
      zusatzText := ' [' + DataModule2.Table1Quelles.AsString + ']';
    if (Trim(DataModule2.Table1Stjahr.AsString) <> '') or
       (Trim(DataModule2.Table1Stort.AsString) <> '') then
    begin
      textPuffer := DataModule2.Table1Sttag.AsString + '.' +
        DataModule2.Table1Stmonat.AsString + '.' +
        DataModule2.Table1Stjahr.AsString;
      datumNormalisieren(textPuffer, nameText);
      { 005F6142/005F61C0: Todesursache (CheckBox8) und Alter
        (CheckBox15) kommen als eigene Klammern VOR der Quelle. }
      tuText := '';
      alterText := '';
      if Form17.CheckBox8.Checked and
         (Trim(DataModule2.Table1Todesurs.AsString) <> '') then
        tuText := ' (' + DataModule2.Table1Todesurs.AsString + ')';
      if Form17.CheckBox15.Checked and
         (Trim(DataModule2.Table1Alter.AsString) <> '') then
        alterText := ' (' + DataModule2.Table1Alter.AsString + ')';
      WriteLn(TextFile(gHtmlDatei), '+ ' + nameText + ' ' + DataModule2.Table1Stort.AsString +
        tuText + alterText + zusatzText + '<BR>');          //005F63B1
    end;
    //005F63B8-005F655E: Bestattungszeile '# TT.MM.JJJJ Ort
    //[Quelle]' mit Quelleb (5AC).
    zusatzText := '';
    if Form17.CheckBox2.Checked and
       (DataModule2.Table1Quelleb.AsString <> '') then
      zusatzText := ' [' + DataModule2.Table1Quelleb.AsString + ']';
    if (Trim(DataModule2.Table1Begjahr.AsString) <> '') or
       (Trim(DataModule2.Table1Begort.AsString) <> '') then
    begin
      textPuffer := DataModule2.Table1Begtag.AsString + '.' +
        DataModule2.Table1Begmonat.AsString + '.' +
        DataModule2.Table1Begjahr.AsString;
      datumNormalisieren(textPuffer, nameText);
      WriteLn(TextFile(gHtmlDatei), '# ' + nameText + ' ' + DataModule2.Table1Begort.AsString +
        zusatzText + '<BR>');                               //005F655E
    end;
    //005F6565-005F65D8: 'Lebt(e) in ' mit Adr1/PLZ/Ort
    //und Quelleg (5A0).
    if Trim(DataModule2.Table1Lebensort.AsString) <> '' then
      WriteLn(TextFile(gHtmlDatei), 'Lebt(e) in ' + DataModule2.Table1Lebensort.AsString +
        '<BR>');                                            //005F65E8
    //005F6607/005F661E: Kommentar (5B0) zeilenweise ausgeben, nur
    //bei CheckBox3 (Text(e), Offset 308).
    if Form17.CheckBox3.Checked and
       (Trim(DataModule2.Table1Kommentar.AsString) <> '') then
    begin
      textPuffer := DataModule2.Table1Kommentar.AsString;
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
    DataModule2.Table17.Open;                                  //005F6723
    DataModule2.Table17.IndexName := '';                       //005F6732
    DataModule2.Table17.FindKey([startNr]);                    //005F6758
    DataModule2.Table31.Open;                                  //005F6785
    DataModule2.Table31.IndexName := '';                       //005F6794
    if DataModule2.Table31.FindKey([startNr]) then       //005F67BA
    begin
      if DataModule2.Table31Av.AsInteger > 0 then
      begin
        DataModule2.Table17.FindKey([DataModule2.Table31Av.AsInteger]); //005F67E8
        textPuffer := DataModule2.Table17Name.AsString + ' ' +
          DataModule2.Table17Vornamen.AsString;          //005F6834
        if Trim(DataModule2.Table17Beruf.AsString) <> '' then
          textPuffer := textPuffer + ', ' + DataModule2.Table17Beruf.AsString; //005F687E
      end;
      if DataModule2.Table31Am.AsInteger > 0 then
      begin
        DataModule2.Table17.FindKey([DataModule2.Table31Am.AsInteger]); //005F68A4
        if textPuffer <> '' then
          textPuffer := textPuffer + ' und ';                        //005F68BF
        textPuffer := textPuffer + DataModule2.Table17Name.AsString + ' ' +
          DataModule2.Table17Vornamen.AsString;          //005F6906
        if Trim(DataModule2.Table17Beruf.AsString) <> '' then
          textPuffer := textPuffer + ', ' + DataModule2.Table17Beruf.AsString;
      end;
      if Trim(textPuffer) <> '' then
        WriteLn(TextFile(gHtmlDatei), 'adoptiert von ' + textPuffer + '<BR>');    //005F6984
    end;
    WriteLn(TextFile(gHtmlDatei), '<BR>');                  //005F6C14 (unbedingt)
    //005F6A07-005F6C98: Vater der Startperson aus Table9 (nicht
    //Table17!) - Referenz: Table1Vater=0, daher wird nichts ausgegeben.
    DataModule2.Table9.IndexName := '';                  //005F6A75/005F6A4A
    DataModule2.Table9.First;                            //005F6C35
    if (DataModule2.Table1Vater.AsInteger > 0) and
       DataModule2.Table9.FindKey([DataModule2.Table1Vater.AsInteger]) then //005F6C88
      famblattx_daten('    Vater : ');                   //005F6C98
    //005F6C9D-005F74E5: Eheschliessungen des Vaters aus
    //Table10 (0A4, Index 'num'); 'oo (S) ', 'oo (K) ', 'oo ',
    //'o-o ' und 'o|o ' mit Datum/Ort und Quellen in '[...]'.
    DataModule2.Table10.Open;                            //005F6C35
    DataModule2.Table10.IndexName := 'num';              //005F6CAA
    if DataModule2.Table10.FindKey([DataModule2.Table1Vater.AsInteger]) then //005F6CD0
    begin
      { Das Original vergleicht hier die Epnummer (3B8) mit der Mutter,
        nicht die Nummer - sonst wird die Ehe uebersprungen. }
      if DataModule2.Table10Epnum.AsInteger = DataModule2.Table1Mutter.AsInteger then //005F6D00
      begin
        if Pos('Ehes', DataModule2.Table10Verbind.AsString) > 0 then //005F6D24
        begin
          zusatzText := '';
          if Form17.CheckBox2.Checked and
             (Trim(DataModule2.Table10Hqu.AsString) <> '') then
            zusatzText := ' [' + DataModule2.Table10Hqu.AsString + ']';
          if Trim(DataModule2.Table10Hjahr.AsString) <> '' then
          begin
            textPuffer := DataModule2.Table10Htag.AsString + '.' +
              DataModule2.Table10Hmonat.AsString + '.' +
              DataModule2.Table10Hjahr.AsString;
            datumNormalisieren(textPuffer, nameText);
            WriteLn(TextFile(gHtmlDatei), 'oo (S) ' + nameText + ' ' +
              DataModule2.Table10Hort.AsString + zusatzText + '<BR>'); //005F6EAD
          end;
          //HK-Kennung -> 'oo (K) ', sonst 'oo '
          if DataModule2.Table10Htag.AsString = 'HK' then
            WriteLn(TextFile(gHtmlDatei), 'oo (K) ' + DataModule2.Table10Hjahr.AsString +
              ' ' + DataModule2.Table10Hort.AsString + '<BR>')   //005F7086
          else
            WriteLn(TextFile(gHtmlDatei), 'oo ' + DataModule2.Table10Hjahr.AsString +
              ' ' + DataModule2.Table10Hort.AsString + '<BR>');  //005F715C
        end
        else
          WriteLn(TextFile(gHtmlDatei), 'oo <BR>');                         //005F71A? (5F9E60)
        if Pos('geschieden', DataModule2.Table10Verbind.AsString) > 0 then
        begin
          textPuffer := DataModule2.Table10Schtag.AsString + '.' +
            DataModule2.Table10Schmonat.AsString + '.' +
            DataModule2.Table10Schjahr.AsString;
          datumNormalisieren(textPuffer, nameText);
          WriteLn(TextFile(gHtmlDatei), 'o-o ' + nameText + ' ' +
            DataModule2.Table10Schort.AsString + '<BR>'); //005F72C9
        end;
        if Pos('getrennt', DataModule2.Table10Verbind.AsString) > 0 then
        begin
          textPuffer := DataModule2.Table10Schtag.AsString + '.' +
            DataModule2.Table10Schmonat.AsString + '.' +
            DataModule2.Table10Schjahr.AsString;
          datumNormalisieren(textPuffer, nameText);
          WriteLn(TextFile(gHtmlDatei), 'o|o ' + nameText + ' ' +
            DataModule2.Table10Schort.AsString + '<BR>'); //005F7453
        end;
      end;
    end;
    //005F74C1-005F7534: Mutter der Startperson (Referenz: Table1Mutter=0)
    DataModule2.Table9.First;
    if (DataModule2.Table1Mutter.AsInteger > 0) and
       DataModule2.Table9.FindKey([DataModule2.Table1Mutter.AsInteger]) then
      famblattx_daten('    Mutter: ');                   //005F7534
    //005F7539-005F94B0: Ehen der Startperson aus Table5 (MRG.DB,
    //MasterFields 'Nummer' an Table1). Pro Ehe: <hr>, Ehezeilen,
    //Ehepartner (Referenz DS 2 UTE Comp), dessen Vater (DS 3) und
    //Mutter (DS 4), danach die ehelichen Kinder aus Table7.
    DataModule2.Table9.First;                            //005F7539
    DataModule2.Table5.Open;                             //entspr. 005F836E
    DataModule2.Table5.IndexName := 'num';
    DataModule2.Table5.First;
    if DataModule2.Table5.RecordCount > 0 then
    while not DataModule2.Table5.Eof do
    begin
      gStrTextWert114 := gStrTextWert114 + IntToStr(DataModule2.Table5Epnum.AsInteger) + '*'; //005F7570
      WriteLn(TextFile(gHtmlDatei), '<hr>');             //005F75B7
      famblEheZeilen5;                                   //005F7BD5 ff.
      //005F8313/005F8361: Ehepartner mit leerem Praefix
      DataModule2.Table9.First;
      if DataModule2.Table9.FindKey([DataModule2.Table5Epnum.AsInteger]) then
      begin
        vaterNr := DataModule2.Table9Vater.AsInteger;     //[ebp-2C]
        mutterNr := DataModule2.Table9Mutter.AsInteger;   //[ebp-30]
        famblattx_daten('');                              //005F8361
        //005F871E/005F8797: Vater des Ehepartners (DS 3)
        if vaterNr > 0 then
        begin
          DataModule2.Table9.First;
          if DataModule2.Table9.FindKey([vaterNr]) then
            famblattx_daten('    Vater : ');              //005F8797
        end;
        //005F8F7C/005F8FF5: Mutter des Ehepartners (DS 4)
        if mutterNr > 0 then
        begin
          DataModule2.Table9.First;
          if DataModule2.Table9.FindKey([mutterNr]) then
            famblattx_daten('    Mutter: ');              //005F8FF5
        end;
      end;
      //005F8FFA-005F94B0: eheliche Kinder aus Table7. Die
      //Ueberschriften erscheinen nur beim ersten Treffer (edi=1),
      //in der Referenz gibt es keine Kinder -> keine Ueberschrift.
      DataModule2.Table7.Open;                            //vor First (VCL-Bereich 004F....)
      DataModule2.Table7.First;
      hatKindUeberschrift := False;                      //edi=1 (005F9007)
      if UpperCase(DataModule2.Table1Geschlecht.AsString) = 'M' then
      begin
        while not DataModule2.Table7.Eof do
        begin
          if (DataModule2.Table7Mutter.AsInteger = DataModule2.Table5Epnum.AsInteger) and
             DataModule2.Table9.FindKey([DataModule2.Table7Nummer.AsInteger]) then
          begin
            if not hatKindUeberschrift then
            begin
              WriteLn(TextFile(gHtmlDatei), '<BR>');
              WriteLn(TextFile(gHtmlDatei), '<emp>Kind(er): </emp>');        //005F90BB
              WriteLn(TextFile(gHtmlDatei), '<BR>');
              hatKindUeberschrift := True;                 //inc edi (005F90ED)
            end;
            if Form17.CheckBox5.Checked and FileExists(gStrTextWert16) then
              WriteLn(TextFile(gHtmlDatei), '<IMG SRC="' + gStrTextWert16 +
                '" Border=1 Align=right Height=100>');    //005F9195
            famblattx_daten('          ' + IntToStr(kindNr) + '. ');         //005F91FA
            Inc(kindNr);
          end;
          DataModule2.Table7.Next;
        end;
      end
      else if UpperCase(DataModule2.Table1Geschlecht.AsString) = 'W' then
      begin
        while not DataModule2.Table7.Eof do
        begin
          if (DataModule2.Table7Vater.AsInteger = DataModule2.Table5Epnum.AsInteger) and
             DataModule2.Table9.FindKey([DataModule2.Table7Nummer.AsInteger]) then
          begin
            if not hatKindUeberschrift then
            begin
              WriteLn(TextFile(gHtmlDatei), '<BR>');
              WriteLn(TextFile(gHtmlDatei), 'Kinder: ');   //005F92ED
              WriteLn(TextFile(gHtmlDatei), '<BR>');
              hatKindUeberschrift := True;                 //inc edi (005F931F)
            end;
            if Form17.CheckBox5.Checked and FileExists(gStrTextWert16) then
              WriteLn(TextFile(gHtmlDatei), '<IMG SRC="' + gStrTextWert16 +
                '" Border=1 Align=right Height=100>');    //005F93C7
            famblattx_daten('          ' + IntToStr(kindNr) + '. ');         //005F942C
            Inc(kindNr);
          end;
          DataModule2.Table7.Next;
        end;
      end;
      WriteLn(TextFile(gHtmlDatei), ' ');                //005F9467
      DataModule2.Table5.Next;
    end;
    //005F94B0-005F9865: uneheliche Kinder aus StringGrid2. Die
    //Ueberschrift kommt nur vor, wenn eine Zeile mit leerer Spalte 5
    //existiert (Referenz: nicht der Fall).
    if Trim(StringGrid2.Cells[1, 0]) <> '' then
    begin
      hatKindUeberschrift := False;
      for gridZeile := 0 to StringGrid2.RowCount - 1 do
        if Trim(StringGrid2.Cells[5, gridZeile]) = '' then
        begin
          WriteLn(TextFile(gHtmlDatei), '<BR>');
          WriteLn(TextFile(gHtmlDatei), '---------------------------<BR>');  //005F954E
          WriteLn(TextFile(gHtmlDatei), 'Nichteheliche(s) Kind(er): ');      //005F9567
          WriteLn(TextFile(gHtmlDatei), '<BR>');
          Break;
        end;
      DataModule2.Table9.IndexName := '';
      for gridZeile := 0 to StringGrid2.RowCount - 1 do
        if Trim(StringGrid2.Cells[5, gridZeile]) = '' then
          if DataModule2.Table9.FindKey([StrToInt(StringGrid2.Cells[1, gridZeile])]) then
          begin
            if Form17.CheckBox5.Checked and FileExists(gStrTextWert16) then
              WriteLn(TextFile(gHtmlDatei), '<IMG SRC="' + gStrTextWert16 +
                '" Border=1 Align=right Height=100>');    //005F96FF
            famblattx_daten('          ' + IntToStr(kindNr) + '. ');         //005F9764
            if UpperCase(DataModule2.Table1Geschlecht.AsString) = 'M' then
            begin
              if DataModule2.Table9Mutter.AsInteger > 0 then
              begin
                kindNr2 := DataModule2.Table9Mutter.AsInteger;
                DataModule2.Table9.FindKey([kindNr2]);
                famblattx_daten('          Mutter: ');      //005F97DD
              end;
            end
            else if UpperCase(DataModule2.Table1Geschlecht.AsString) = 'W' then
            begin
              if DataModule2.Table9Vater.AsInteger > 0 then
              begin
                kindNr2 := DataModule2.Table9Vater.AsInteger;
                DataModule2.Table9.FindKey([kindNr2]);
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
  { All persons are shown; the place of the person is determined. }
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  gModus := 'NLAP';
  frbestimmtenOrt1.Click;
end;

procedure TForm1.Probandenname1Click(Sender: TObject);
var
  olname: AnsiString;
  zeile: AnsiString;
  liste: TStringList;
  i: Integer;
begin
  //005F26E0: Ortsliste fuer den markierten Namen (oder fuer alle
  //Personen, wenn OLAP): die in Frage kommenden Orte werden in einer
  //sortierten Liste gesammelt, dann wie eine Liste in Table14
  //geschrieben und ueber Form15/QuickRep in der Vorschau angezeigt.
  olname := ComboBox4.Text;
  PageControl1.ActivePage := TabSheet2;
  i := DataModule2.Table1Nummer.AsInteger;
  aus1.Click;
  speich1;
  if gModus <> 'OLAP' then
    gModus := 'OLPN';
  if DataModule2.Table1.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  DataModule2.Table1.FindKey([i]);
  gStrWert1 := 'Ortsliste f' + #252 + 'r Name: ' + olname;
  if gModus = 'OLAP' then
    gStrWert1 := 'Ortsliste (alle Personen)';
  Form5.Caption := gStrWert1;
  zeile := '';
  liste := TStringList.Create;
  liste.Sorted := True;
  liste.Duplicates := dupIgnore;
  try
    DataModule2.Table8.Open;
    DataModule2.Table8.IndexName := 'namgeb';
    DataModule2.Table8.First;
    DataModule2.Table10.Open;
    DataModule2.Table10.IndexName := 'num';
    if gModus = 'OLAP' then
    begin
      Screen.Cursor := crHourGlass;
      try
        DataModule2.Table13.IndexName := 'ort_';
        DataModule2.Table13.First;
        while not DataModule2.Table13.EOF do
        begin
          liste.Add(DataModule2.Table13Ort.AsString);
          DataModule2.Table13.Next;
        end;
      finally
        Screen.Cursor := crDefault;
      end;
    end
    else if gModus = 'OLPN' then
    begin
      Screen.Cursor := crHourGlass;
      try
        DataModule2.Table8.IndexName := 'namgeb';
        DataModule2.Table8.FindKey([olname]);
        while True do
        begin
          if DataModule2.Table8.EOF then
            Break;
          liste.Add(DataModule2.Table8Gebort.AsString);
          liste.Add(DataModule2.Table8Taufort.AsString);
          liste.Add(DataModule2.Table8Stort.AsString);
          liste.Add(DataModule2.Table8Begort.AsString);
          DataModule2.Table10.First;
          while True do
          begin
            if DataModule2.Table10.EOF then
              Break;
            if DataModule2.Table10Nummer.AsInteger =
               DataModule2.Table8Nummer.AsInteger then
            begin
              liste.Add(DataModule2.Table10Hort.AsString);
              liste.Add(DataModule2.Table10Saort.AsString);
              liste.Add(DataModule2.Table10Schort.AsString);
            end;
            DataModule2.Table10.Next;
          end;
          DataModule2.Table8.Next;
          if DataModule2.Table8.EOF then
            Break;
          if DataModule2.Table8Name.AsString <> olname then
            Break;
        end;
      finally
        Screen.Cursor := crDefault;
      end;
    end;
    Screen.Cursor := crHourGlass;
    if liste.Count > 0 then
    begin
      if Trim(liste.Strings[0]) = '' then
        liste.Delete(0);
    end;
    DataModule2.Table14.Open;
    DataModule2.Table14.Close;
    DataModule2.Table14.EmptyTable;
    DataModule2.Table14.Open;
    for i := 0 to liste.Count - 1 do
    begin
      DataModule2.Table14.Append;
      DataModule2.Table14Zeile.AsString := liste.Strings[i];
      DataModule2.Table14.Post;
    end;
    Form15.QuickRep1.Page.Columns := 2;
    druck(gStrWert1, zeile);
    DataModule2.Table14.Open;
  finally
    liste.Free;
    Screen.Cursor := crDefault;
    { Form15.QuickRep1.Preview - die Vorschau ist im
      Kompatibilitaetsschicht nicht implementiert. }
  end;
end;

procedure TForm1.StringGrid2RowMoved(Sender: TObject; FromIndex, ToIndex: Longint);
var
  anzahl, i: Integer;
  n: Integer;
begin
  { The order of the children was changed: the new order is written into
    the index fields of the table. }
  DataModule2.Table17.Open;
  DataModule2.Table17.First;
  DataModule2.Table17.IndexName := '';
  anzahl := StringGrid2.RowCount - 1;
  if anzahl >= 0 then
  begin
    Inc(anzahl);
    i := 0;
    repeat
      n := StrToInt(StringGrid2.Cells[1, i]);
      if DataModule2.Table17.FindKey([n]) then
      begin
        DataModule2.Table17.Edit;
        DataModule2.Table17Indj.AsString :=
          RightStr('0000' + IntToStr(i), 4);
        DataModule2.Table17Indm.AsString := '';
        DataModule2.Table17.Post;
      end;
      Inc(i);
      Dec(anzahl);
    until anzahl = 0;
  end;
  DataModule2.Table17.Refresh;
  DataModule2.Table1.Refresh;
  kinderanz;
end;

procedure TForm1.frbestimmtenOrt1Click(Sender: TObject);
var
  s, s2, titel: string;
  liste: TStringList;
  gefunden, ok: Boolean;
  i, anzahl: Integer;
begin
  { The names of the persons of a place are collected in a list; the list
    is written into the table of the report and printed.  In the mode
    "NLAP" the list contains all the persons. }
  if gModus <> 'NLAP' then
    gModus := 'NLBO';
  speich1;
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  if DataModule2.Table1.RecordCount - 1 <= 0 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  s := '';
  s2 := '';
  gefunden := (Pos(DataModule2.Table8Gebort.AsString, s) > 0) or
             (Pos(DataModule2.Table8Taufort.AsString, s) > 0) or
             (Pos(DataModule2.Table8Stort.AsString, s) > 0) or
             (Pos(DataModule2.Table8Begort.AsString, s) > 0) or
             (Pos(DataModule2.Table8Lebensort.AsString, s) > 0);
  titel := 'Namensliste f' + #252 + 'r den Ort';
  if gModus = 'NLAP' then
  begin
    s := '';
    titel := 'Namensliste (alle Personen)';
    Form5.Caption := titel;
    ok := True;
  end
  else
    ok := InputQuery(titel, '', s);
  if not ok then
    Exit;
  s2 := s;
  Refresh;
  if PageControl1.PageCount <> 2 then
    PageControl1.ActivePage := TabSheet2;
  gStrWert1 := titel + ' ' + s;

  liste := TStringList.Create;
  try
    liste.Sorted := True;
    liste.Duplicates := dupIgnore;
    DataModule2.Table8.Open;
    DataModule2.Table8.IndexName := 'namgeb';
    DataModule2.Table8.First;
    DataModule2.Table10.Open;
    DataModule2.Table10.IndexName := 'num';
    DataModule2.Table10.First;
    Screen.Cursor := crHourGlass;

    while not DataModule2.Table8.Eof do
    begin
      if gModus <> 'NLAP' then
      begin
        { the person is wanted when one of the places is the place that
          was given; the place of the life is only searched in the text. }
        if (DataModule2.Table8Gebort.AsString = s2) or
           (DataModule2.Table8Taufort.AsString = s2) or
           (DataModule2.Table8Stort.AsString = s2) or
           (DataModule2.Table8Begort.AsString = s2) or
           (Pos(DataModule2.Table8Lebensort.AsString, s) > 0) then
          liste.Add(DataModule2.Table8Name.AsString);
      end
      else
      begin
        if Trim(DataModule2.Table8Name.AsString) <> '' then
          liste.Add(DataModule2.Table8Name.AsString);
      end;

      { The marriages of the person are looked through as well. }
      DataModule2.Table10.First;
      if gModus <> 'NLAP' then
        if DataModule2.Table10.FindKey([DataModule2.Table8Nummer.AsInteger]) then
          while (not DataModule2.Table10.Eof) and
                (DataModule2.Table10Nummer.AsInteger = DataModule2.Table8Nummer.AsInteger) do
          begin
            if (DataModule2.Table10Hort.AsString = s2) or
               (DataModule2.Table10Saort.AsString = s2) or
               (DataModule2.Table10Schort.AsString = s2) then
              liste.Add(DataModule2.Table8Name.AsString);
            DataModule2.Table10.Next;
          end;
      DataModule2.Table8.Next;
    end;

    if liste.Count > 0 then
    begin
      { An empty first entry is removed. }
      if Trim(liste.Strings[0]) = '' then
        liste.Delete(0);

      DataModule2.Table14.Open;
      DataModule2.Table14.Close;
      DataModule2.Table14.EmptyTable;
      DataModule2.Table14.Open;
      anzahl := liste.Count;
      i := 0;
      while anzahl > 0 do
      begin
        DataModule2.Table14.Append;
        DataModule2.Table14Zeile.AsString := liste.Strings[i];
        DataModule2.Table14.Post;
        Inc(i);
        Dec(anzahl);
      end;

      Form15.QuickRep1.Page.Columns := 3;
      if Form16.Button5.Caption = 'A 4' then
        Form15.QuickRep1.Page.Columns := 4;
      druck(gStrWert1, '');
      Screen.Cursor := crDefault;
      { The original shows the preview of the report; the compatibility
        layer of QuickReport has no preview. }
    end
    else
    begin
      ShowMessage('Keine Namen f' + #252 + 'r "' + s + '" gefunden.');
    end;
    Screen.Cursor := crDefault;
  finally
    liste.Free;
  end;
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
  { All persons are shown; the name of the person is determined. }
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  gModus := 'OLAP';
  Probandenname1.Click;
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
  PageControl1.ActivePage := TabSheet2;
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
  PageControl1.ActivePage := TabSheet2;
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
  DataModule2.Table20.Open;
  PageControl1.ActivePage := TabSheet2;
  if DataModule2.Table20.RecordCount > 1 then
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
  nummer := DataModule2.Table1Nummer.AsInteger;
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  gIntWert15 := 2;
  Form3.gedein_5;
  DataModule2.Table1.FindKey([nummer]);
  if gIntWert15 <> 2 then
    listen_akt;
  DataModule2.Table1.First;
  anzeigen;
  DataModule2.Table1.Edit;
  DataModule2.Table5.Edit;
end;

procedure TForm1.GedcomDateischreiben1Click(Sender: TObject);
var
  fehler: Integer;
  nummer: Integer;
begin
  { 005FD330: GEDCOM-Datei schreiben. Vorher wird geprueft, ob in einem
    Namen oder in einem Vornamen ein "/" oder ein "," enthalten ist;
    dann wird die Ausgabe abgebrochen. }
  PageControl1.ActivePage := TabSheet2;
  Label19.Visible := True;
  Label19.Caption := 'Testen';
  nummer := DataModule2.Table1Nummer.AsInteger;
  DataModule2.Table1.DisableControls;
  DataModule2.Table1.First;
  fehler := 0;
  while not DataModule2.Table1.Eof do
  begin
    if Pos('/', DataModule2.Table1Name.AsString) > 0 then
      Inc(fehler);
    if Pos('/', DataModule2.Table1Vornamen.AsString) > 0 then
      Inc(fehler);
    if Pos(',', DataModule2.Table1Name.AsString) > 0 then
      Inc(fehler);
    if Pos(',', DataModule2.Table1Vornamen.AsString) > 0 then
      Inc(fehler);
    if fehler > 0 then
      Break;
    DataModule2.Table1.Next;
  end;
  DataModule2.Table1.FindKey([nummer]);
  DataModule2.Table1.EnableControls;
  Label19.Visible := False;
  if fehler > 0 then
  begin
    ShowMessage('Datei enth' + #228 + 'lt in Name oder Vorname ' +
      'die Zeichen "," oder "/".');
    Exit;
  end;
  Form26.ModalResult := 0;
  aus1.Click;
  DataModule2.Table1.FindKey([nummer]);
  anzeigen;
  speich1;
  if DataModule2.Table1.RecordCount < 2 then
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
  bildPfad, t, dateiName, textPuffer: AnsiString;
  i, zaehler: Integer;
  fname: TSHFOStruct;
begin
  //005FC794: Alle Bilddateien des Ordners Bilder in einen neu anzulegenden
  //Unterordner verschieben.
  FileListBox1.Clear;
  { B3.3: the picture archive lives in the data directory. The original
    used the directory of the program file; a read-only installation must
    not receive the moved pictures. }
  bildPfad := gDatenPfad;
  t := bildPfad + 'bilder\';
  FileListBox1.ApplyFilePath(t);
  FileListBox1.Update;
  if FileListBox1.Items.Count < 3 then
  begin
    if gModus = 'BiLoe' then
      ShowMessage('Keine Bilder vorhanden.');
    Exit;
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
  zaehler := FileListBox1.Items.Count;
  if zaehler - 1 <= 0 then
  begin
    anzeigen;
    Exit;
  end;
  MkDir(PChar(t));
  textPuffer := '';
  for i := 0 to zaehler - 1 do
  begin
    if Pos('[.', FileListBox1.Items[i]) = 0 then
      textPuffer := textPuffer + FileListBox1.Items[i] + #0;
  end;
  textPuffer := textPuffer + #0;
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
  PageControl1.ActivePage := TabSheet2;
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
  PageControl1.ActivePage := TabSheet2;
  if DataModule2.Table1.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  speich1;
  gStrWert1 := 'Tiny-Tafel';
  gUntertitel := '';
  gModus := 'Tiny';
  Form22.Show;
  DataModule2.Table9.IndexName := '';
end;

procedure TForm1.Familienblatt2Click(Sender: TObject);
var
  ftitel: AnsiString;
begin
  //005FB580: zwei Zeichen-Konstanten einstellen und dann Famblatt
  //aufrufen; Titel und detaillierte Zeichen werden gelaoscht.
  gModus := 'famb';
  gStrTextWert114 := '';
  gStrTextWert15 := '';
  gStrTextWert16 := '';
  gStrTextWert17 := '';
  gStrTextWert110 := '';
  gStrTextWert111 := '';
  gStrTextWert112 := '';
  aus1.Click;
  Famblatt;
end;

procedure TForm1.Famblatt;
var
  fname: AnsiString;
begin
  //005FB604: Familienblatt erzeugen. Die Auswahl in Form17 anzeigen,
  //dann das Layout auf Form15 aufbauen und die Bilder (Vater, Mutter,
  //Kind) aus pictures\b<nummer>.jpg laden.
  speich1;
  DataModule2.Table38.Open;
  DataModule2.Table38.IndexName := 'tit';
  DataModule2.Table38.First;
  if DataModule2.Table1.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  PageControl1.ActivePage := TabSheet2;
  gStrWert1 := 'Familienblatt';
  gUntertitel := '';
  Form17.ShowModal;
  if Form17.ModalResult = 2 then
    Exit;
  Form15.QRBand1.Height := 55;
  Form15.QRBand3.Height := 20;
  Form15.QRBand4.Height := 24;
  Form15.QRShape1.AutoSize := True;
  Form15.QRShape2.AutoSize := True;
  Form15.QRDBText1.AutoSize := False;
  Form15.QRDBText2.AutoSize := False;
  Form15.QRLabel1.Caption := gStrWert1;
  Form15.QRLabel1.Visible := True;
  Form15.QRLabel2.AutoSize := True;
  Form15.QRLabel2.Visible := True;
  Form15.QRLabel3.Visible := True;
  if Trim(gUntertitel) <> '' then
    Form15.QRLabel2.Caption := gUntertitel;
  Form15.QRLabel3.Caption := 'Familienblatt';
  Form15.QuickRep1.Page.Columns := 1;
  Form16.Label5.Visible := True;      // 35C
  Form16.Button9.Visible := True;     // 358
  Form16.Button5.Visible := True;     // 360
  Form16.SpeedButton3.Visible := True; // 34C
  Form16.SpeedButton6.Visible := False; // 350
  { Form15.QuickRep1.OnPreview := showpreview } // 2AC/2A8
  Form15.QRShape1.Width := Form15.QRBand1.Width - 10;
  Form15.QRShape2.Width := Form15.QRBand1.Width - 10;
  Form15.QRShape3.Width := Form15.QRBand1.Width - 10;
  Form15.QRSysData2.Left := Form15.QRShape3.Width - Form15.QRSysData2.Width;
  Form15.QRDBText1.Width := Form15.QRBand3.Width - Form15.QRDBText1.Left;
  Form15.QRMemo1.Width := Memo1.Width;
  Form15.QRImage1.Picture := nil;
  Form15.QRImage2.Picture := nil;
  Form15.QRImage3.Picture := nil;
  if not Form17.CheckBox16.Visible then
    Exit;

  // Vater
  fname := gDatenPfad + 'bilder\b' + Trim(IntToStr(DataModule2.Table1Nummer.AsInteger)) +
    AnsiChar(gIntWert129) + '.jpg';
  if FileExists(fname) then
  begin
    Form15.QRImage1.Picture.LoadFromFile(fname);
    Form15.QRImage1.Left := 673 - Form15.QRImage1.Width;
  end;

  // Mutter
  fname := gDatenPfad + 'bilder\b' + Trim(StringGrid1.Cells[1, 0]) +
    AnsiChar(gIntWert129) + '.jpg';
  if FileExists(fname) then
  begin
    Form15.QRImage2.Picture.LoadFromFile(fname);
    Form15.QRImage2.Top := Form15.QRImage1.Height * 9;
    Form15.QRImage2.Left := 673 - Form15.QRImage2.Width;
  end;

  // Kind
  fname := gDatenPfad + 'bilder\b' + Trim(StringGrid1.Cells[1, 1]) +
    AnsiChar(gIntWert129) + '.jpg';
  if FileExists(fname) then
  begin
    Form15.QRImage3.Picture.LoadFromFile(fname);
    Form15.QRImage3.Top := Form15.QRImage2.Height * 2 * 9;
    Form15.QRImage3.Left := 673 - Form15.QRImage3.Width;
  end;
  { Form15.QuickRep1.Preview - die Vorschau ist im
    Kompatibilitaetsschicht nicht implementiert. }
end;

procedure TForm1.Grafik1Click(Sender: TObject);
begin
  { The chart of the ancestors (the second one) is shown. }
  speich1;
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  if DataModule2.Table1.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  if (DataModule2.Table1Vater.AsInteger = 0) and
     (DataModule2.Table1Mutter.AsInteger = 0) then
  begin
    ShowMessage('Keine Vorfahren gefunden.');
    Exit;
  end;
  gModus := 'Vorgr2';
  gAktivesFormular := Form13;
  gIntWert121 := 0;
  Form12.Caption := 'Vorfahren-Grafik II';
  Form12.ShowModal;
  anzeigen;
end;

procedure TForm1.Grafikneu1Click(Sender: TObject);
var
  personNummer: Integer;
begin
  { The chart of the descendants (the second one) is shown. }
  speich1;
  personNummer := DataModule2.Table1Nummer.AsInteger;
  PageControl1.ActivePage := TabSheet2;
  Form13.btnSymmetrie.Visible := False;
  aus1.Click;
  if DataModule2.Table1.RecordCount < 2 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  if Trim(StringGrid2.Cells[1, 0]) = '' then
  begin
    ShowMessage('Keine Nachfahren gefunden.');
    Exit;
  end;
  gModus := 'Nachgr2';
  Form12.Caption := 'Nachfahren-Grafik II';
  Form12.ShowModal;
  DataModule2.Table1.FindKey([personNummer]);
  anzeigen;
end;

procedure TForm1.Liste1Click(Sender: TObject);
begin
  { The list of the descendants ("Nachkommen") is shown. }
  PageControl1.ActivePage := TabSheet2;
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
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  DataModule2.Table20.Open;
  if MessageDlg('Bestehende FOKO-Datei wird ' + #252 + 'berschrieben. Dennoch weiter ?',
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    DataModule2.Table19.Open;
    Form20.bbtFertigClick(Sender);
  end;
end;

procedure TForm1.showpreview(Page: Integer);
begin
  //005FBD5C: Vorschau: aktive Seite in Form16 melden und Form16 anzeigen.
  gSeitenZahl := Page;
  Form16.QRPreview1PageAvailable(Form16, Page);
  Form16.QRPreview1.PageNumber := Page;
  Form16.Show;
end;

procedure TForm1.GlobaleSuche1Click(Sender: TObject);
var
  f: TForm18;
begin
  //005FBD98: Start der globalen Suche: Register "Suche" aktivieren,
  //Auswahl aufheben, Daten speichern und das Suchformular modal zeigen.
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  speich1;
  Form16.SpeedButton6.Visible := False;
  if DataModule2.Table1.RecordCount <= 1 then
  begin
    ShowMessage('Keine Daten verf' + #252 + 'gbar.');
    Exit;
  end;
  gModus := 'Over';
    f := TForm18.Create(Self);
    Form18 := f;
    Form18.ShowModal;
  Form18.Release;
  Form16.SpeedButton6.Visible := False;
  gModus := '';
end;

procedure TForm1.StringGrid1RowMoved(Sender: TObject; FromIndex, ToIndex: Longint);
var
  anzahl, i: Integer;
  n: Integer;
begin
  { The order of the marriages was changed: the new order is written into
    the index fields of the table. }
  anzahl := StringGrid1.RowCount - 1;
  if anzahl >= 0 then
  begin
    Inc(anzahl);
    i := 0;
    while True do
    begin
      DataModule2.Table5.First;
      while not DataModule2.Table5.Eof do
      begin
        n := StrToInt(StringGrid1.Cells[1, i]);
        if n = DataModule2.Table5Epnum.AsInteger then
        begin
          DataModule2.Table5.Edit;
          DataModule2.Table5Indj.AsString :=
            RightStr('0000' + IntToStr(i), 4);
          DataModule2.Table5Indm.AsString := '';
          DataModule2.Table5.Post;
        end;
        DataModule2.Table5.Next;
      end;
      Inc(i);
      Dec(anzahl);
      if anzahl = 0 then
        Break;
    end;
  end;
  DataModule2.Table5.Refresh;
  ehenanz;
  kinderanz;
end;

procedure TForm1.PopupMenu3Popup(Sender: TObject);
begin
  { The entries of the menu are only enabled when a person is selected and
    when its name is known. }
  PopupMenu3.Items[0].Enabled := False;
  PopupMenu3.Items[1].Enabled := False;
  if DataModule2.Table1Nummer.AsInteger > 0 then
  begin
    PopupMenu3.Items[0].Enabled := True;
    PopupMenu3.Items[1].Enabled := False;
    if Trim(Edit1.Text) <> '' then
    begin
      PopupMenu3.Items[0].Enabled := False;
      PopupMenu3.Items[1].Enabled := True;
    end;
  end;
end;

procedure TForm1.PopupMenu4Popup(Sender: TObject);
begin
  { The entries of the menu are only enabled when a person is selected and
    when the number of the mother is known. }
  PopupMenu4.Items[0].Enabled := False;
  PopupMenu4.Items[1].Enabled := False;
  if DataModule2.Table1Nummer.AsInteger > 0 then
  begin
    PopupMenu4.Items[0].Enabled := True;
    PopupMenu4.Items[1].Enabled := False;
    if Trim(Edit2.Text) <> '' then
    begin
      PopupMenu4.Items[0].Enabled := False;
      PopupMenu4.Items[1].Enabled := True;
    end;
  end;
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

  Edit4.Visible := sichtbar;
  Edit5.Visible := sichtbar;
  Edit6.Visible := sichtbar;
  ComboBox1.Visible := sichtbar;
  Edit8.Visible := sichtbar;
  Edit9.Visible := sichtbar;
  Edit10.Visible := sichtbar;
  ComboBox2.Visible := sichtbar;
  Edit30.Visible := sichtbar;
  Edit31.Visible := sichtbar;
  Edit15.Visible := sichtbar;
  Edit14.Visible := sichtbar;
  Edit13.Visible := sichtbar;
  ComboBox3.Visible := sichtbar;
  Label35.Visible := sichtbar;
  Label44.Visible := sichtbar;
  Label45.Visible := sichtbar;
  Label46.Visible := sichtbar;
  Label47.Visible := sichtbar;
  Label48.Visible := sichtbar;
  Label49.Visible := sichtbar;
  Panel1.Visible := sichtbar;
  ComboBox5.Visible := sichtbar;
  Label64.Visible := sichtbar;
end;

procedure TForm1.elem_leer;
begin
  { All the fields of the marriage are cleared. }
  Edit4.Text := '';
  Edit5.Text := '';
  Edit6.Text := '';
  Edit30.Text := '';
  Edit8.Text := '';
  Edit9.Text := '';
  Edit10.Text := '';
  Edit31.Text := '';
  Edit15.Text := '';
  Edit14.Text := '';
  Edit13.Text := '';
  ComboBox5.Text := '';
  ComboBox1.Text := '';
  ComboBox2.Text := '';
  ComboBox3.Text := '';
end;

procedure TForm1.Vatereinfgen1Click(Sender: TObject);
begin
  { A new father is created for the person. }
  if DetailsFrame.PersonenEntwurfAktiv then
    DetailsFrame.VerwerfePersonenEntwurf;
  if DataModule2.Table1.State in [dsEdit, dsInsert] then
  begin
    if DataModule2.Table1Nummer.AsInteger > 0 then
      DataModule2.Table1.Post
    else
      DataModule2.Table1.Delete;
  end;

  DataModule2.Table12.Open;
  gIntWert110 := 0;
  gIntWert111 := 1;
  gIntWert18 := DataModule2.Table1Nummer.AsInteger;

  Form4.Caption := 'Vater einf' + #252 + 'gen';
  Form4.ShowModal;

  { The father is a new person. }
  if Form4.radNeu.Checked then
  begin
    PageControl1.ActivePage := TabSheet3;
    DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbVater);
  end;

  { The father is a person that is already known. }
  if Form4.radAuswahl.Checked then
  begin
    elem('aus');
    DataModule2.Table9.Open;
    DataModule2.Table9.IndexName := '';
    if DataModule2.Table9.FindKey([gIntWert18]) then
       SetzeSuchTitel(staVater, DataModule2.Table1Name.AsString,
        DataModule2.Table1Vornamen.AsString, '', '', False);
    TabSheet7.Show;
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
  if DataModule2.Table1.State in [dsEdit, dsInsert] then
  begin
    if DataModule2.Table1Nummer.AsInteger > 0 then
      DataModule2.Table1.Post
    else
      DataModule2.Table1.Delete;
  end;

  DataModule2.Table12.Open;
  gIntWert110 := 0;
  gIntWert111 := 1;
  gIntWert18 := DataModule2.Table1Nummer.AsInteger;

  Form4.Caption := 'Mutter einf' + #252 + 'gen';
  Form4.ShowModal;

  { The mother is a new person. }
  if Form4.radNeu.Checked then
  begin
    PageControl1.ActivePage := TabSheet3;
    DetailsFrame.BeginnePersonenEntwurfAusAktuellemBezug(npbMutter);
  end;

  { The mother is a person that is already known. }
  if Form4.radAuswahl.Checked then
  begin
    elem('aus');
    DataModule2.Table9.Open;
    DataModule2.Table9.IndexName := '';
    if DataModule2.Table9.FindKey([gIntWert18]) then
       SetzeSuchTitel(staMutter, DataModule2.Table1Name.AsString,
        DataModule2.Table1Vornamen.AsString, '', '', False);
    TabSheet7.Show;
    Form3.edtNameOderNummer.Text := '';
    Form3.ShowModal;
  end;

  anzeigen;
end;

procedure TForm1.Vaterentfernen1Click(Sender: TObject);
begin
  { The father of the person is not known any more. }
  if MessageDlg(Copy(Edit1.Text, 7, 32) + ' als Vater entfernen ?',
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    DataModule2.Table1.Edit;
    DataModule2.Table1Vater.AsInteger := 0;
    DataModule2.Table1.Post;
  end;
  anzeigen;
end;

procedure TForm1.Mutterentfernen1Click(Sender: TObject);
begin
  { The mother of the person is not known any more. }
  if MessageDlg(Copy(Edit2.Text, 7, 32) + ' als Mutter entfernen ?',
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    DataModule2.Table1.Edit;
    DataModule2.Table1Mutter.AsInteger := 0;
    DataModule2.Table1.Post;
  end;
  anzeigen;
end;

procedure TForm1.DBEdit2Exit(Sender: TObject);
begin
  { The number of a new person is taken from the table of the deleted
    persons, or the next free number is used. }
  if (Edit3.Text > ' ') or (DBEdit2.Text > ' ') then
    schen1.Enabled := True;

  if DataModule2.Table1Nummer.AsInteger - 1 < 0 then
    if Trim(DBEdit2.Text) <> '' then
    begin
      DataModule2.Table4.First;
      if DataModule2.Table4.RecordCount > 0 then
      begin
        if DataModule2.Table4Num.AsInteger > 0 then
        begin
          DataModule2.Table1Nummer.AsInteger := DataModule2.Table4Num.AsInteger;
          DataModule2.Table4.Delete;
          if DataModule2.Table1Nummer.AsInteger > gIntWert120 then
            gIntWert120 := DataModule2.Table1Nummer.AsInteger;
        end;
      end
      else
      begin
        DataModule2.Table1Nummer.AsInteger := gIntWert120 + 1;
        Inc(gIntWert120);
      end;
    end;

  if Trim(DBEdit2.Text) <> '' then
    neu1.Enabled := True;

  if DataModule2.Table4.FindKey([DataModule2.Table1Nummer.AsInteger]) then
    DataModule2.Table4.Delete;
end;


procedure TForm1.aus1Click(Sender: TObject);
var
  i: Integer;
begin
  { The list of the persons is cleared: the filter is removed, the menu

    entries of the printing are freed and the person is looked up again. }

  DataModule2.Table1Nummer.AsInteger;

  PageControl1.ActivePage := TabSheet2;

  ID1.Checked := False;

  Name1.Checked := False;

  Hausname1.Checked := False;

  StringGrid5.Visible := False;

  DataModule2.Table1.Filter := '';

  DataModule2.Table7.Filter := '';

  DataModule2.Table9.Filter := '';

  DataModule2.Table17.Filter := '';

  DataModule2.Table1.Filtered := False;

  DataModule2.Table7.Filtered := False;

  DataModule2.Table9.Filtered := False;

  DataModule2.Table17.Filtered := False;

  DBText1.Color := $C0C0C0;

  for i := 0 to MainMenu1.Items[10].Count - 3 do

    if Pos('drucken', MainMenu1.Items[10].Items[i].Caption) > 0 then

      MainMenu1.Items[10].Items[i].Free;

  DataModule2.Table1.FindKey([DataModule2.Table1Nummer.AsInteger]);

end;

procedure TForm1.Datenschutzein1Click(Sender: TObject);
var
  jahr: string;
begin
  { Only the persons that were born up to the given year are shown. }

  aus1.Click;

  PageControl1.ActivePage := TabSheet2;

  jahr := InputBox('Datenschutz', 'Geburtsjahr maximal', '');
  if jahr = '' then

    Exit;

  DBText1.Color := $00FFFF;

  DataModule2.Table1.Filter := 'gebjahr<=' + jahr +

                               ' and taufjahr<=' + jahr;

  DataModule2.Table1.Filtered := True;

  DataModule2.Table7.Filter := 'gebjahr<=' + jahr +

                               ' and taufjahr<=' + jahr;

  DataModule2.Table7.Filtered := True;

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
  PageControl1.ActivePage := TabSheet2;
  s := InputBox('Filter', 'ID-Nr.', '');
  if Trim(s) <> '' then
  begin
    gefunden := False;
    nummer := DataModule2.Table1Nummer.AsInteger;
    tabdisab;
    DataModule2.Table1.First;
    repeat
      if Trim(DataModule2.Table1IDNR.AsString) = Trim(s) then
      begin
        gefunden := True;
        Break;
      end;
      DataModule2.Table1.Next;
    until DataModule2.Table1.Eof;
    tabenab;
    DataModule2.Table1.FindKey([nummer]);
    if gefunden then
    begin
      aus1.Click;
      ID1.Checked := True;
      DataModule2.Table1.Filter := 'idnr=' + QuotedStr(s);
      DataModule2.Table1.Filtered := True;
      DataModule2.Table9.Filter := 'idnr=' + QuotedStr(s);
      DataModule2.Table9.Filtered := True;
      DBText1.Color := clRed;
      anzeigen;
    end
    else
    begin
      ShowMessage('Filterkriterium ID="' + s + '" nicht gefunden.');
      DataModule2.Table1.FindKey([nummer]);
    end;
  end;
end;

procedure TForm1.DBEdit33Exit(Sender: TObject);
begin
  { A person that has no number yet gets the number that is written in
    the field. If that number is already taken, the next free number is
    used. }
  if DataModule2.Table1Nummer.AsInteger - 1 < 0 then
    if Trim(DBEdit33.Text) <> '' then
    begin
      DataModule2.Table4.First;
      if DataModule2.Table4.RecordCount > 0 then
        if DataModule2.Table4Num.AsInteger > 0 then
        begin
          DataModule2.Table1Nummer.AsInteger := DataModule2.Table4Num.AsInteger;
          DataModule2.Table4.Delete;
          if DataModule2.Table1Nummer.AsInteger > gIntWert120 then
            gIntWert120 := DataModule2.Table1Nummer.AsInteger;
        end
        else
        begin
          DataModule2.Table1Nummer.AsInteger := gIntWert120 + 1;
          Inc(gIntWert120);
        end;
    end;
  DataModule2.Table1.FindKey([DataModule2.Table1Nummer.AsInteger]);
end;

procedure TForm1.TabSheet3Enter(Sender: TObject);

begin
  { The fields of the marriage are filled with the data of the person. }
  if Sender = TabSheet3 then
    ComboBox10.Text := ComboBox4.Text;

  ComboBox11.Text := DataModule2.Table1Quelle.AsString;
  ComboBox12.Text := DataModule2.Table1Quelleg.AsString;
  ComboBox13.Text := DataModule2.Table1Quellet.AsString;
  ComboBox14.Text := DataModule2.Table1Quelles.AsString;
  ComboBox15.Text := DataModule2.Table1Quelleb.AsString;
  ComboBox10.Text := DataModule2.Table1Name.AsString;
  ComboBox16.Text := DataModule2.Table1Gebort.AsString;
  ComboBox17.Text := DataModule2.Table1Taufort.AsString;
  ComboBox18.Text := DataModule2.Table1Stort.AsString;
  ComboBox19.Text := DataModule2.Table1Begort.AsString;

  { The fields of the marriage are only shown when there is more than one
    person in the database. }
  if (DataModule2.Table1.RecordCount > 1) and
     (DataModule2.Table1Nummer.AsInteger > 0) then
    elem('aus');
end;

procedure TForm1.Datenschutzaus1Click(Sender: TObject);
begin
  { The data protection is removed: the filter is removed and the note in

    the title of the form is deleted. }

  PageControl1.ActivePage := TabSheet2;

  DBText1.Color := $C0C0C0;

  DataModule2.Table1.Filter := '';

  DataModule2.Table5.Filter := '';

  DataModule2.Table7.Filter := '';

  DataModule2.Table8.Filter := '';

  DataModule2.Table9.Filter := '';

  DataModule2.Table17.Filter := '';

  DataModule2.Table1.Filtered := False;

  DataModule2.Table5.Filtered := False;

  DataModule2.Table7.Filtered := False;

  DataModule2.Table8.Filtered := False;

  DataModule2.Table9.Filtered := False;

  DataModule2.Table17.Filtered := False;

  gJahresFilter := 0;

  if Pos('Datenschutz', Form1.Caption) > 0 then

    Form1.Caption := Copy(Form1.Caption, 1,

                         Pos('(Datenschutz', Form1.Caption) - 1);

  DataModule2.Table1.FindKey([DataModule2.Table1Nummer.AsInteger]);

  anzeigen;

end;

procedure TForm1.TabSheet3Exit(Sender: TObject);
var
  personNr: Integer;
begin
  { Der explizite Entwurf gehoert dem Frame; Tabwechsel darf ihn weder
    implizit committen noch als unbenannten Live-Datensatz speichern. }
  if DetailsFrame.PersonenEntwurfAktiv then
    Exit;

  { A person without a name is not saved at all. }
  if Trim(DataModule2.Table1Name.AsString) = '' then
    if Trim(DataModule2.Table1Vornamen.AsString) = '' then
    begin
      DataModule2.Table1.Delete;
      gIntWert110 := 0;
      gIntWert111 := 0;
      speich1;
      Exit;
    end;

  if gIntWert110 = 1 then
  begin
    { The places that are used are put into the list of the places, if they
      are not in it yet. }
    if Trim(ComboBox1.Text) <> '' then
      if not DataModule2.Table13.FindKey([Copy(ComboBox1.Text, 1, 10)]) then
      begin
        DataModule2.Table13.Append;
        DataModule2.Table13Ort.AsString := ComboBox1.Text;
        DataModule2.Table13.Post;
      end;

    if Trim(ComboBox2.Text) <> '' then
      if not DataModule2.Table13.FindKey([Copy(ComboBox2.Text, 1, 10)]) then
      begin
        DataModule2.Table13.Append;
        DataModule2.Table13Ort.AsString := ComboBox2.Text;
        DataModule2.Table13.Post;
      end;

    if Trim(ComboBox3.Text) <> '' then
      if not DataModule2.Table13.FindKey([Copy(ComboBox3.Text, 1, 10)]) then
      begin
        DataModule2.Table13.Append;
        DataModule2.Table13Ort.AsString := ComboBox3.Text;
        DataModule2.Table13.Post;
      end;

    { A marriage without a number is not valid and is removed. }
    if DataModule2.Table5.RecordCount > 0 then
      if (DataModule2.Table5Nummer.AsInteger = 0) or
         (DataModule2.Table5Epnum.AsInteger = 0) then
        DataModule2.Table5.Delete;

    { The marriage is written twice: once for the person and once for the
      partner of the person. }
    if (gIntWert18 > 0) and (DataModule2.Table1Nummer.AsInteger > 0) then
    begin
      DataModule2.Table5.Append;
      DataModule2.Table5Nummer.AsInteger := gIntWert18;
      DataModule2.Table5Epnum.AsInteger := DataModule2.Table1Nummer.AsInteger;
      DataModule2.Table5Verbind.AsString := ComboBox5.Text;
      DataModule2.Table5Htag.AsString := Edit4.Text;
      DataModule2.Table5Hmonat.AsString := Edit5.Text;
      DataModule2.Table5Hjahr.AsString := Edit6.Text;
      DataModule2.Table5Hort.AsString := ComboBox1.Text;
      DataModule2.Table5Trauz.AsString := Edit30.Text;
      DataModule2.Table5Satag.AsString := Edit8.Text;
      DataModule2.Table5Samonat.AsString := Edit9.Text;
      DataModule2.Table5Sajahr.AsString := Edit10.Text;
      DataModule2.Table5Saort.AsString := ComboBox2.Text;
      DataModule2.Table5Satrauz.AsString := Edit31.Text;
      DataModule2.Table5Schtag.AsString := Edit15.Text;
      DataModule2.Table5Schmonat.AsString := Edit14.Text;
      DataModule2.Table5Schjahr.AsString := Edit13.Text;
      DataModule2.Table5Schort.AsString := ComboBox3.Text;
      DataModule2.Table5Hqu.AsString := ComboBox23.Text;
      DataModule2.Table5Saqu.AsString := ComboBox24.Text;
      DataModule2.Table5Schqu.AsString := ComboBox25.Text;
      DataModule2.Table5.Post;

      DataModule2.Table5.Append;
      DataModule2.Table5Nummer.AsInteger := DataModule2.Table1Nummer.AsInteger;
      DataModule2.Table5Epnum.AsInteger := gIntWert18;
      DataModule2.Table5Verbind.AsString := ComboBox5.Text;
      DataModule2.Table5Htag.AsString := Edit4.Text;
      DataModule2.Table5Hmonat.AsString := Edit5.Text;
      DataModule2.Table5Hjahr.AsString := Edit6.Text;
      DataModule2.Table5Hort.AsString := ComboBox1.Text;
      DataModule2.Table5Trauz.AsString := Edit30.Text;
      DataModule2.Table5Satag.AsString := Edit8.Text;
      DataModule2.Table5Samonat.AsString := Edit9.Text;
      DataModule2.Table5Sajahr.AsString := Edit10.Text;
      DataModule2.Table5Saort.AsString := ComboBox2.Text;
      DataModule2.Table5Satrauz.AsString := Edit31.Text;
      DataModule2.Table5Schtag.AsString := Edit15.Text;
      DataModule2.Table5Schmonat.AsString := Edit14.Text;
      DataModule2.Table5Schjahr.AsString := Edit13.Text;
      DataModule2.Table5Schort.AsString := ComboBox3.Text;
      DataModule2.Table5Hqu.AsString := ComboBox23.Text;
      DataModule2.Table5Saqu.AsString := ComboBox24.Text;
      DataModule2.Table5Schqu.AsString := ComboBox25.Text;
      DataModule2.Table5.Post;
    end;

    { The date for the index is taken from the year of the birth, if there
      is one, otherwise from the year of the baptism. }
    if Trim(DataModule2.Table1Gebjahr.AsString) <> '' then
    begin
      try
        DataModule2.Table1.Edit;
        DataModule2.Table1Indj.AsString := DataModule2.Table1Gebjahr.AsString;
        DataModule2.Table1Indm.AsString := DataModule2.Table1Gebmonat.AsString;
        DataModule2.Table1Indt.AsString := DataModule2.Table1Gebtag.AsString;
        DataModule2.Table1.Post;
      except
      end;
    end
    else
    begin
      try
        DataModule2.Table1.Edit;
        DataModule2.Table1Indj.AsString := DataModule2.Table1Taufjahr.AsString;
        DataModule2.Table1Indm.AsString := DataModule2.Table1Taufmonat.AsString;
        DataModule2.Table1Indt.AsString := DataModule2.Table1Tauftag.AsString;
        DataModule2.Table1.Post;
      except
      end;
    end;
  end;

  gIntWert110 := 0;

  { The father or the mother of the person is taken over. }
  if gIntWert111 = 1 then
  begin
    personNr := DBText2.Field.AsInteger;
    if DataModule2.Table1.State in [dsEdit, dsInsert] then
      DataModule2.Table1.Post;
    DataModule2.Table1.IndexName := '';
    DataModule2.Table1.FindKey([gIntWert18]);
    DataModule2.Table1.Edit;
    if Copy(Label35.Caption, 1, 3) = 'Vat' then
      DataModule2.Table1Vater.AsInteger := personNr;
    if Copy(Label35.Caption, 1, 3) = 'Mut' then
      DataModule2.Table1Mutter.AsInteger := personNr;
    DataModule2.Table1.Post;
    if DataModule2.Table1.State in [dsEdit, dsInsert] then
      DataModule2.Table1.Post;
    DataModule2.Table1.Refresh;
    DataModule2.Table3.Refresh;
    DataModule2.Table9.Refresh;
    gIntWert111 := 0;
  end;

  { The person that was worked on is looked for again. }
  if DataModule2.Table1.State in [dsEdit, dsInsert] then
    DataModule2.Table1.Post;
  DataModule2.Table1.IndexName := '';
  DataModule2.Table1.FindKey([gIntWert18]);
  gIntWert18 := 0;
  anzeigen;
end;

procedure TForm1.anzeigen1Click(Sender: TObject);
begin
  PageControl1.ActivePage := TabSheet2;

  StringGrid5.Show;

end;

procedure TForm1.GregorianischerKalender1Click(Sender: TObject);
var
  f: TForm6;
begin
  //005EF700: Dialog "Gregorianischer Kalender" zeigen.
  PageControl1.ActivePage := TabSheet2;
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
  StringGrid5.Visible := False;

end;

procedure TForm1.StringGrid5DblClick(Sender: TObject);
var
  s: string;
  n: Integer;
begin
  { The person that is marked in the list is shown. }
  s := StringGrid5.Cells[0, StringGrid5.Row];
  if Trim(s) <> '' then
  begin
    n := StrToInt(StringGrid5.Cells[0, StringGrid5.Row]);
    DataModule2.Table1.FindKey([n]);
    anzeigen;
  end;
end;


procedure TForm1.Hausname1Click(Sender: TObject);
var
  s: string;
  nummer: Integer;
  gefunden: Boolean;
begin
  { The persons with the name of the estate are filtered. }
  PageControl1.ActivePage := TabSheet2;
  s := InputBox('Filter', 'Hofname ', '');
  if Trim(s) <> '' then
  begin
    gefunden := False;
    nummer := DataModule2.Table1Nummer.AsInteger;
    tabdisab;
    DataModule2.Table1.First;
    repeat
      if Trim(DataModule2.Table1Hausname.AsString) = Trim(s) then
      begin
        gefunden := True;
        Break;
      end;
      DataModule2.Table1.Next;
    until DataModule2.Table1.Eof;
    tabenab;
    DataModule2.Table1.FindKey([nummer]);
    if gefunden then
    begin
      aus1.Click;
      Hausname1.Checked := True;
      DataModule2.Table1.Filter := 'hausname=' + QuotedStr(s);
      DataModule2.Table1.Filtered := True;
      DataModule2.Table9.Filter := 'hausname=' + QuotedStr(s);
      DataModule2.Table9.Filtered := True;
      DBText1.Color := clRed;
      anzeigen;
    end
    else
    begin
      ShowMessage('Filterkriterium Hofname = "' + s + '" nicht gefunden.');
      DataModule2.Table1.FindKey([nummer]);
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
  PageControl1.ActivePage := TabSheet2;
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
  PageControl1.ActivePage := TabSheet2;
  speich1;
  if PageControl1.PageCount <> 2 then
    PageControl1.ActivePage := TabSheet2;
  Form9.Label8.Caption := '(Ausgabe vom ' + DateToStr(gObjWert12) + ')';
  Form9.Label10.Visible := True;
  Form9.Label10.Caption := IntToStr(DataModule2.Table1.RecordCount) + ' Datens' + #228 + 'tze';
  Form9.Show;
end;

procedure TForm1.Partnersuche1Click(Sender: TObject);
var
  szelle1: AnsiString;
  szelle2: AnsiString;
  cat1: AnsiString;
  cat2: AnsiString;
  cur: Integer;
  row: Integer;
  txt: AnsiString;
begin
  //005EED2C: Partner-Suche. Es wird die Heirats-Tabelle Table15
  // queried; jede getroffene Person landet in StringGrid5.
  PageControl1.ActivePage := TabSheet2;
  aus1.Click;
  cur := DataModule2.Table1Nummer.AsInteger;
  for row := 0 to StringGrid5.RowCount - 2 do
  begin
    StringGrid5.Cells[0, row] := '';
    StringGrid5.Cells[1, row] := '';
    StringGrid5.Cells[2, row] := '';
    StringGrid5.Cells[3, row] := '';
    StringGrid5.Cells[4, row] := '';
  end;
  if not InputQuery('Partner suchen', 'Heiratsname der Frau', szelle1) then
    Exit;
  if not InputQuery('Partner suchen', 'Vorname der Frau', szelle2) then
    Exit;
  DataModule2.Table9.Open;
  DataModule2.Table9.IndexName := '';
  DataModule2.Table9.First;
  DataModule2.Table15.Open;
  DataModule2.Table15.MasterSource := DataModule2.DataSource9;  // 0A0
  DataModule2.Table15.MasterFields := 'nummer';
  DataModule2.Table15.IndexName := 'num';
  DataModule2.Table15.First;
  DataModule2.Table17.Open;
  DataModule2.Table17.IndexName := '';
  DataModule2.Table17.First;
  Refresh;
  cat1 := '"' + szelle2 + ' ' + szelle1 + '"';
  StringGrid5.Cells[1, 0] := cat1;
  StringGrid5.RowCount := 2;
  DataModule2.Table9.First;
  row := 2;
  while not DataModule2.Table9.EOF do
  begin
    if Pos(UpperCase(szelle1), UpperCase(DataModule2.Table9Name.AsString)) <= 0 then
    begin
      DataModule2.Table9.Next;
      Continue;
    end;
    if DataModule2.Table9Geschlecht.AsString <> 'M' then
    begin
      DataModule2.Table9.Next;
      Continue;
    end;
    if DataModule2.Table15.RecordCount > 0 then
    begin
      DataModule2.Table15.First;
      while not DataModule2.Table15.EOF do
      begin
        DataModule2.Table17.FindKey([DataModule2.Table15Epnum.AsInteger]);
        if Pos(UpperCase(szelle2), UpperCase(DataModule2.Table17Vornamen.AsString)) > 0 then
        begin
          StringGrid5.RowCount := row + 1;
          StringGrid5.Cells[0, row] := IntToStr(DataModule2.Table17Nummer.AsInteger);
          StringGrid5.Cells[1, row] := DataModule2.Table17Name.AsString + ' ' +
              DataModule2.Table17Vornamen.AsString;
          if Trim(DataModule2.Table17Gebjahr.AsString) <> '' then
            StringGrid5.Cells[2, row] := '* ' + DataModule2.Table17Gebjahr.AsString
          else if Trim(DataModule2.Table17Taufjahr.AsString) <> '' then
            StringGrid5.Cells[2, row] := '~ ' + DataModule2.Table17Taufjahr.AsString;
          if Trim(DataModule2.Table15Sajahr.AsString) <> '' then
            StringGrid5.Cells[3, row] := 'ooS ' + DataModule2.Table15Sajahr.AsString
          else if Pos('Ehes', DataModule2.Table15Verbind.AsString) > 0 then
            StringGrid5.Cells[3, row] := 'ooK ' + DataModule2.Table15Hjahr.AsString
          else
            StringGrid5.Cells[3, row] := 'o-o ' + DataModule2.Table15Hjahr.AsString;
          txt := StringGrid5.Cells[2, row];
          Inc(row);
        end;
        DataModule2.Table15.Next;
      end;
    end;
    DataModule2.Table9.Next;
  end;
  if (Trim(szelle1) <> '') and (Trim(szelle2) <> '') then
  begin
    StringGrid5.Show;
    { 5. Menuitem 'Partner-Suche' zeigen - im Kompatibilitaetsschicht
      kein zugreifbarer Eintrag. }
  end;
  if Trim(StringGrid5.Cells[2, 1]) = '' then
    StringGrid5.Cells[2, 1] := 'nichts gefunden';
  DataModule2.Table15.MasterSource := nil;  DataModule2.Table1.IndexName := '';
  DataModule2.Table1.First;
  DataModule2.Table1.FindKey([cur]);
  anzeigen;
end;

procedure TForm1.DBEdit45Exit(Sender: TObject);
begin
  { The year of the marriage at the registry office was left: the weekday is shown again and the date is checked. }
  wt38;
  datcheck(DBEdit39.Text, DBEdit41.Text, DBEdit45.Text);
end;


procedure TForm1.DBEdit63Exit(Sender: TObject);
begin
  { The year of the separation was left: the weekday is shown again and the date is checked. }
  wt39;
  datcheck(DBEdit61.Text, DBEdit62.Text, DBEdit63.Text);
end;


procedure TForm1.TabSheet2Enter(Sender: TObject);
begin
  { The person is shown again when the page is entered - but not while a
    new person is being entered. }
  if gModus <> 'dsneu' then
    anzeigen;
end;

procedure TForm1.DBEdit37Exit(Sender: TObject);
begin
  { The year of the marriage was left: the weekday is shown again and the date is checked. }
  wt37;
  datcheck(DBEdit35.Text, DBEdit36.Text, DBEdit37.Text);
end;


procedure TForm1.Bildschirmdrucken1Click(Sender: TObject);
begin
  //005EC6C4: Druckereinrichtung und dann den Bildschirminhalt
  //ausdrucken; dafuer werden die Druckerfelder nach vorn geholt.
  PageControl1.ActivePage := TabSheet2;
  speich1;
  if not PrinterSetupDialog1.Execute then
    Exit;
  Edit3.BringToFront;
  Edit7.BringToFront;
  Edit11.BringToFront;
  Edit12.BringToFront;
  Edit16.BringToFront;
  Print;
  Edit3.SendToBack;
  Edit7.SendToBack;
  Edit11.SendToBack;
  Edit12.SendToBack;
  Edit16.SendToBack;
  TabSheet2.Invalidate;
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
    PageControl1.ActivePage := TabSheet2;
    //005EC7AE-005EC7C0: Nummer der aktuellen Person merken (vtbl+58).
    savedNr := DataModule2.Table1Nummer.AsInteger;
    //005EC7C3-005EC7DB: Rueckfrage; nur mrYes (6) macht weiter.
    if MessageDlg('Excel-Export ?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      //005EC7E1-005EC825: SaveDialog1 (3FC) mit 'txt' und
      //'Text-Dateien (*.txt)|*.txt'; Options = 2 ([ofHideReadOnly],
      //wie die anderen Unit1-Stellen).
      SaveDialog1.DefaultExt := 'txt';                   //005EC7F2
      SaveDialog1.Filter := 'Text-Dateien (*.txt)|*.txt'; //005EC808
      SaveDialog1.Options := [ofHideReadOnly];           //005EC81B (5EEB3C=2)
      if SaveDialog1.Execute then                        //005EC822
      begin
        //005EC82D-005EC859: leeren Dateinamen abfangen (Trim, jbe
        //-> Frame-Abbau 005EEA48).
        if Trim(SaveDialog1.FileName) <> '' then
        begin
          AssignFile(F, SaveDialog1.FileName);           //005EC87F (@Assign)
          Rewrite(F);                                    //005EC88A (@RewritText)
          if IOResult <> 0 then Exit;                    //005EC896 -> 005EEA48
          Refresh;                                       //005EC8A1
          tabdisab;                                      //005EC8A9
          //005EC8AE-005EC939: Tabellen oeffnen und Indizes setzen.
          DataModule2.Table1.Open;                       //005EC8B8 ([5C])
          DataModule2.Table1.IndexName := '';            //005EC8C9
          DataModule2.Table1.First;                      //005EC8D5
          DataModule2.Table10.Open;                      //005EC916 ([0A4])
          DataModule2.Table10.IndexName := 'num';        //005EC901 (5EEB48)
          DataModule2.Table9.Open;                       //005EC925 ([9C])
          DataModule2.Table9.IndexName := '';            //005EC927
          DataModule2.Table13.Open;                      //005EC939 ([0CC])
          Screen.Cursor := crHourGlass;                  //005EC949 (dx=0FFF5)
          //005EC94E-005EC959: INNERER Exception-Frame (push 5EE999),
          //Handler 5EE999 -> @HandleFinally; der Quelltext-try
          //beginnt erst danach.
          try
            Label19.Caption := 'Export schreiben';        //005EC96A (5EEB54)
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
            while not DataModule2.Table1.EOF do         //005EE966/005EE977
            begin
              //005EC9AF-005EC9C3: der Zaehler darf die Satzzahl nicht
              //ueberschreiten (sonst -> 005EE93C = Zeilenende).
              if DataModule2.Table1Nummer.AsInteger > 0 then
              begin
                Label18.Caption := IntToStr(i);          //005EC9E5
                Label18.Refresh;                         //005EC9F3
                //005ECA15-005EDC10: 44 Felder von Table1, jedes mit
                //@Write0Bool + @Flush + @_IOTest; Tab als Trenner
                //ausser beim ersten Feld (@LStrCat3 mit 5EECF8=#9).
                Write(F, IntToStr(DataModule2.Table1Nummer.AsInteger)); Flush(F);
                Write(F, #9 + IntToStr(DataModule2.Table1Vater.AsInteger)); Flush(F);
                Write(F, #9 + IntToStr(DataModule2.Table1Mutter.AsInteger)); Flush(F);
                Write(F, #9 + DataModule2.Table1Name.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Vornamen.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Rufname.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Geschlecht.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Religion.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Beruf.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Gebtag.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Gebmonat.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Gebjahr.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Gebort.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Tauftag.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Taufmonat.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Taufjahr.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Taufort.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Taufpat.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Lebensort.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Sttag.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Stmonat.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Stjahr.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Stort.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Todesurs.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Begtag.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Begmonat.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Begjahr.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Begort.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Quelle.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Quelleg.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Quellet.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Quelles.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Quelleb.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Lebt.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Namex.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1IDNR.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Kistat.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Hausname.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Adr1.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Adr2.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1PLZ.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Ort.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Adrzus.AsString); Flush(F);
                Write(F, #9 + DataModule2.Table1Alter.AsString); Flush(F);
                //005ED634-005ED6B8: FindKey in Table10 [0A4] mit der
                //Personennummer; ohne Treffer direkt zum Zeilenende.
                if DataModule2.Table10.FindKey([DataModule2.Table1Nummer.AsInteger]) then
                begin
                  if DataModule2.Table10Nummer.AsInteger =
                     DataModule2.Table1Nummer.AsInteger then
                  begin
                    //005ED6C3-005EEA24: eine Zeile je Ehe-Eintrag.
                    while True do
                    begin
                      //005ED6C3-005ED6B1: Name des Partners aus
                      //Table9 [9C] (FindKey ueber Epnum [3B8]).
                      if DataModule2.Table10Nummer.AsInteger > 0 then
                      begin
                        Write(F, #9 + DataModule2.Table10Verbind.AsString); Flush(F);
                        if DataModule2.Table10Epnum.AsInteger > 0 then
                        begin
                          DataModule2.Table9.FindKey(
                            [DataModule2.Table10Epnum.AsInteger]);  //005ED774
                          Write(F, #9 + DataModule2.Table9Name.AsString + ' ' +
                                    DataModule2.Table9Vornamen.AsString + ' (' +
                                    IntToStr(DataModule2.Table9Nummer.AsInteger) +
                                    ')');                          //005ED808 (@LStrCatN 7)
                          Flush(F);
                        end;
                        //005ED817-005EDC10: 14 Felder von Table10.
                        Write(F, #9 + DataModule2.Table10Htag.AsString); Flush(F);
                        Write(F, #9 + DataModule2.Table10Hmonat.AsString); Flush(F);
                        Write(F, #9 + DataModule2.Table10Hjahr.AsString); Flush(F);
                        Write(F, #9 + DataModule2.Table10Hort.AsString); Flush(F);
                        Write(F, #9 + DataModule2.Table10Trauz.AsString); Flush(F);
                        Write(F, #9 + DataModule2.Table10Satag.AsString); Flush(F);
                        Write(F, #9 + DataModule2.Table10Samonat.AsString); Flush(F);
                        Write(F, #9 + DataModule2.Table10Sajahr.AsString); Flush(F);
                        Write(F, #9 + DataModule2.Table10Saort.AsString); Flush(F);
                        Write(F, #9 + DataModule2.Table10Satrauz.AsString); Flush(F);
                        Write(F, #9 + DataModule2.Table10Schtag.AsString); Flush(F);
                        Write(F, #9 + DataModule2.Table10Schmonat.AsString); Flush(F);
                        Write(F, #9 + DataModule2.Table10Schjahr.AsString); Flush(F);
                        Write(F, #9 + DataModule2.Table10Schort.AsString); Flush(F);
                      end;
                      //005EDC15-005EDC69: naechster Ehe-Eintrag; bei
                      //EOF oder wechselnder Nummer Zeilenende.
                      DataModule2.Table10.Next;                    //005EDC22
                      if DataModule2.Table10.EOF then Break;
                      if DataModule2.Table10Nummer.AsInteger <>
                         DataModule2.Table1Nummer.AsInteger then Break;
                      //005EDC6F-005EEA24: die 44 Table1-Felder werden
                      //Fuer jeden weiteren Ehe-Eintrag ERNEUT geschrieben
                      //(Original-Quirk - jede Zeile enthaelt den
                      //Personenblock noch einmal).
                      Write(F, #9 + ' '); Writeln(F);              //005EDC7F
                      Write(F, IntToStr(DataModule2.Table1Nummer.AsInteger)); Flush(F);
                      Write(F, #9 + IntToStr(DataModule2.Table1Vater.AsInteger)); Flush(F);
                      Write(F, #9 + IntToStr(DataModule2.Table1Mutter.AsInteger)); Flush(F);
                      Write(F, #9 + DataModule2.Table1Name.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Vornamen.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Rufname.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Geschlecht.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Religion.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Beruf.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Gebtag.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Gebmonat.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Gebjahr.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Gebort.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Tauftag.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Taufmonat.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Taufjahr.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Taufort.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Taufpat.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Lebensort.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Sttag.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Stmonat.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Stjahr.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Stort.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Todesurs.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Begtag.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Begmonat.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Begjahr.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Begort.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Quelle.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Quelleg.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Quellet.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Quelles.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Quelleb.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Lebt.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Namex.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1IDNR.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Kistat.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Hausname.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Adr1.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Adr2.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1PLZ.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Ort.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Adrzus.AsString); Flush(F);
                      Write(F, #9 + DataModule2.Table1Alter.AsString); Flush(F);
                    end;
                  end;
                end;
                //005EE93C-005EE951: Zeilenabschluss (#9 + ' ').
                Writeln(F, #9 + ' ');                            //005EE947
                //005EE956-005EE977: naechste Person, Zaehler hoch.
                DataModule2.Table1.Next;                         //005EE960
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
          Label18.Visible := False;                            //005EE9BB
          Label19.Visible := False;                            //005EE9CB
          tabenab;                                             //005EE9D9
          //005EE9D8-005EEA02: Ausgangszustand der Tabellen
          //(Table1 Open/First/IndexName='') und Rueckkehr zur
          //gemerkten Person (FindKey mit Variant-Temp Typbyte 0 =
          //varEmpty statt varInteger - Quirk ohne sichtbare Wirkung).
          DataModule2.Table1.Open;                             //005EE9E2
          DataModule2.Table1.First;                            //005EE9F1
          DataModule2.Table1.IndexName := '';                  //005EEA02
          DataModule2.Table1.FindKey([savedNr]);               //005EEA29
          DataModule2.Table5.Open;                             //005EEA3B ([80])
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
  PageControl1.ActivePage := TabSheet2;
  s := InputBox('Filter', 'Name ', '');
  if Trim(s) <> '' then
  begin
    gefunden := False;
    nummer := DataModule2.Table1Nummer.AsInteger;
    tabdisab;
    DataModule2.Table1.First;
    repeat
      if Trim(DataModule2.Table1Name.AsString) = Trim(s) then
      begin
        gefunden := True;
        Break;
      end;
      DataModule2.Table1.Next;
    until DataModule2.Table1.Eof;
    tabenab;
    DataModule2.Table1.FindKey([nummer]);
    if gefunden then
    begin
      aus1.Click;
      Name1.Checked := True;
      DataModule2.Table1.Filter := 'name=' + QuotedStr(s);
      DataModule2.Table1.Filtered := True;
      DataModule2.Table9.Filter := 'name=' + QuotedStr(s);
      DataModule2.Table9.Filtered := True;
      DBText1.Color := clRed;
      anzeigen;
    end
    else
    begin
      ShowMessage('Filterkriterium Name = "' + s + '" nicht gefunden.');
      DataModule2.Table1.FindKey([nummer]);
    end;
  end;
end;

procedure TForm1.Druckereinstellung1Click(Sender: TObject);
begin
  PageControl1.ActivePage := TabSheet2;

  speich1;

  PrintDialog1.Execute;

end;


end.




