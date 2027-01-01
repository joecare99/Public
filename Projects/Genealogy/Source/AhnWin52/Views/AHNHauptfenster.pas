unit AHNHauptfenster;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  Classes, SysUtils, Graphics, Forms, Controls, Menus, StdCtrls, ComCtrls,
  Dialogs, ExtCtrls, DB, LMessages, AHNDatenmodul, ConfiguredTenantSession,
  TenantSessionContracts, AHW52PersonNameWriter,
  AHNAuswahl, AHNBearbeiten, AHNDetails,
  AHNEhe, AHNGeschwister, AHNBilderGalerie,
  AHNText, AHNAdresse, AHNFamilienVerknuepfungVertrag, AHNPersonenDaten,
  AHNPersonenlisteVertrag, AHNListenFortschrittVertrag, AHNAnzeigeVM,
  AHNOrtslisteDruckDienst,
  AHNWinModel, AHNFamilienMenueVM, AHW52HauptfensterViewModel,
  AHW52PictureGalleryContracts, AHNGlobaleSucheVertrag, ReportPdfContracts,
  AHNSuche, AHNSucheAktionen, AHNVerwandtschaftsPruefung, AHNFokoBearbeiten,
  AHNTabellenLeerlauf, AHW52GedcomExport, AHNPersonenReferenzEdit,
  AHNPersonenBezeichnung, AHNFamilienname;

type
  TAHW52MenuEintrag = class(TMenuItem)
  public
    Aktion: TFamilienMenueAktionAnzeige;
  end;

  TMenuSelectionLink = class(TDataLink)
  private
    FOnChange: TNotifyEvent;
  protected
    procedure ActiveChanged; override;
    procedure RecordChanged(Field: TField); override;
    procedure DataSetChanged; override;
    procedure DataSetScrolled(Distance: Integer); override;
  public
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  TAHNHauptfenster = class(TForm)
  private
    FActiveSession: IConfiguredTenantSession;
    FActiveModule: TDataModule2;
    FPersonNameWriter: IAHW52PersonNameWriter;
    FRelationshipDataSource: TDataSource;
    FSelectionLink: TMenuSelectionLink;
    FMenuSelectionSource: TDataSource;
    FViewModel: TAHW52HauptfensterViewModel;
    FMenuAnzeige: TAHW52HauptfensterMenuAnzeige;
    FPageControl: TPageControl;
    FTenantLabel: TLabel;
    FTabellenLeerlauf: TTabellenLeerlauf;
    FLeerlaufTimer: TTimer;
    FLeerlaufGesperrt: Boolean;
    FSwitchItem, FCloseItem, FNameListItem, FSourceListItem,
      FProfessionItem, FHouseNameItem, FOrtsDateiItem, FVetternItem,
      FBasenItem, Datensichern1, SicherungsDateieinlesen2, Ruhemodus1:
      TMenuItem;
    Listenaktualisieren1, Hilfe1, Fenstertitelndern1, Prfen1: TMenuItem;
    ExcelExport1, IDSatznr1, IDslschen1, EhenKiordnen1,
      Partnersuche1, GlobaleSuche1, LetzteSuche1, anzeigen1,
      drucken1, Druckereinstellung1, Bildschirmdrucken1,
      Adressendateischreiben1, GedcomDateischreiben1, Verwandtschaft1,
      FOKODateieditieren1: TMenuItem;
    Einzelpersonen1, DoppelteEintrge1, nichtverknpfteBeziehungen1: TMenuItem;
    Filter1, ID1, Name1, Hausname1, aus1: TMenuItem;
    Datenschutzein1, Datenschutzaus1: TMenuItem;
    allePersonen2, Probandenname1: TMenuItem;
    Einfgen1, Entfernen1: TMenuItem;
    Bmpjpg1, AlleBilderentfernen1, Bernehmen1: TMenuItem;
    Datensatz1, neu1, mniNeuAllgemein, mniNeuVater, mniNeuMutter,
      mniNeuKind, mniNeuPartner, mniNeuGeschwister: TMenuItem;
    mniVerbinden, mniVerbindenVater, mniVerbindenMutter,
      mniVerbindenKind, mniVerbindenPartner: TMenuItem;
    mniTrennen, mniGeheZu, schen1: TMenuItem;
    Grafikalt1, Grafik1, GrafikFaecher, GrafikI1, Grafikneu1: TMenuItem;
    mnuVerbindungeinf252gen, mnuKindeinf252gen,
      mnuVatereinf252gen, mnuMuttereinf252gen: TPopupMenu;
    Verbindungeinfgen1, mniPartnerWaehlen, Verbindunglschen1: TMenuItem;
    Kindereinfgen1, mniKindWaehlen, Kinderentfernen1: TMenuItem;
    Vatereinfgen1, mniVaterWaehlen, Vaterentfernen1: TMenuItem;
    Muttereinfgen1, mniMutterWaehlen, Mutterentfernen1: TMenuItem;
    FAuswahlFrame: TAuswahlFrame;
    FBearbeitenFrame: TBearbeitenFrame;
    FDetailsFrame: TDetailsFrame;
    FEheFrame: TEheFrame;
    FGeschwisterFrame: TGeschwisterFrame;
    FTextFrame: TTextFrame;
    FAdresseFrame: TAdresseFrame;
    FBilderGalerieFrame: TBilderGalerieFrame;
    FRelatedPersonSelectionTab: TTabSheet;
    FRelatedPersonSelectionFrame: TSucheFrame;
    FSearchActions: ISucheAktionen;
    FSearchDialogStarter: ISucheDialogStarter;
    FPersonenReferenzEdit: TPersonenReferenzEdit;
    FPersonenReferenzBasis: LongInt;
    FPersonenReferenzRueckkehrTab: TTabSheet;
    FPersonenReferenzNeuanlage: Boolean;
    FTabs: array[0..7] of TTabSheet;
    FTabCount: Integer;
    procedure RefreshMenu;
    procedure DatensatzMenuClick(Sender: TObject);
    procedure PopupMenuPopup(Sender: TObject);
    procedure NeueFamilienpersonClick(Sender: TObject);
    procedure FamilienpersonWaehlenClick(Sender: TObject);
    procedure FamilienaktionClick(Sender: TObject);
    procedure GrafikClick(Sender: TObject);
    procedure Vaterentfernen1Click(Sender: TObject);
    procedure Mutterentfernen1Click(Sender: TObject);
    procedure Kinderentfernen1Click(Sender: TObject);
    procedure Verbindunglschen1Click(Sender: TObject);
    procedure LoeschenClick(Sender: TObject);
    procedure DatensatzNrClick(Sender: TObject);
    procedure ListenAktualisierenClick(Sender: TObject);
    procedure ZeigeListenfortschritt(AWert: Integer);
    procedure IDSatznr1Click(Sender: TObject);
    procedure IDslschen1Click(Sender: TObject);
    procedure EhenKiordnen1Click(Sender: TObject);
    procedure Prfen1Click(Sender: TObject);
    procedure Einzelpersonen1Click(Sender: TObject);
    procedure DoppelteEintrge1Click(Sender: TObject);
    procedure NichtverknpfteBeziehungen1Click(Sender: TObject);
    procedure ID1Click(Sender: TObject);
    procedure Name1Click(Sender: TObject);
    procedure Hausname1Click(Sender: TObject);
    procedure aus1Click(Sender: TObject);
    procedure Datenschutzein1Click(Sender: TObject);
    procedure Datenschutzaus1Click(Sender: TObject);
    procedure allePersonen2Click(Sender: TObject);
    procedure Probandenname1Click(Sender: TObject);
    procedure OrtslistenDrucken(AArt: TOrtslistenArt;
      const AName: string);
    procedure EntferneDatenschutzMarker;
    procedure FilterAusFuehren;
    procedure ResetFilterAnzeige;
    function ZeigeBeziehungsPerson(ANummer: Integer;
      const AName, AVornamen: string): Integer;
    procedure PersonenlisteAusfuehren(AArt: TPersonenlistenArt;
      AOptionen: TPersonenlistenOptionen; const ADuplikatFilter: string);
    procedure ZeigePersonenlistenfortschritt(ANummer: Integer);
    procedure ZeigeExcelFortschritt(ANummer: Integer);
    procedure ExcelExport1Click(Sender: TObject);
    procedure Datensichern1Click(Sender: TObject);
    procedure SicherungsDateieinlesen1Click(Sender: TObject);
    procedure Ruhemodus1Click(Sender: TObject);
    procedure SicherungsStatusAnzeigen(const AText: string);
    procedure TabellenLeerlaufStarten(AAuchOhneAutomatik: Boolean = False);
    procedure TabellenLeerlaufBeenden;
    procedure TabellenLeerlaufOeffnen;
    procedure LeerlaufTimerTick(Sender: TObject);
    procedure AnwendungsBenutzereingabe(Sender: TObject; Msg: Cardinal);
    procedure HauptfensterShow(Sender: TObject);
    procedure OeffneTabellenFallsNoetig;
    procedure ZeigePlausibilitaetsfortschritt(ABearbeitet, AGesamt: Integer);
    function ZeigePlausibilitaetszeile(ANummer: Integer;
      const AText: string): Integer;
    procedure Einfgen1Click(Sender: TObject);
    procedure Entfernen1Click(Sender: TObject);
    procedure Bmpjpg1Click(Sender: TObject);
    procedure AlleBilderentfernen1Click(Sender: TObject);
    procedure Bernehmen1Click(Sender: TObject);
    procedure HilfeClick(Sender: TObject);
    procedure FensterTitelAendernClick(Sender: TObject);
    procedure ProgrammInfoClick(Sender: TObject);
    procedure PersonenEntwurfBeendet(Sender: TObject);
    procedure SelectionChanged(Sender: TObject);
    procedure AuswahlPersonOeffnen(ANumber: LongInt);
    procedure PersonenReferenzAktion(Sender: TObject;
      AAktion: TPersonenReferenzAktion; ANummer: LongInt);
    procedure PersonenReferenzSeiteGeaendert(Sender: TObject);
    procedure PersonenReferenzAbbrechen;
    procedure PersonenReferenzUebernehmen(ANummer: LongInt;
      const AAnzeige: string);
    function PersonenReferenzAnzeige(ANummer: LongInt): string;
    function AddMenu(AParent: TMenuItem; const AName, ACaption: string):
      TMenuItem;
    function AddItem(AParent: TMenuItem; const AName, ACaption: string;
      AOnClick: TNotifyEvent = nil; AEnabled: Boolean = True): TMenuItem;
    procedure AddSeparator(AParent: TMenuItem; const AName: string = '');
    procedure BuildMenu(MainMenuControl: TMainMenu);
    procedure BuildInterface;
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure FormShortCut(var Msg: TLMKey; var Handled: Boolean);
    function TabForDigit(AKey: Word): TTabSheet;
    procedure ActivateTab(ATab: TTabSheet);
    procedure SwitchTenantClick(Sender: TObject);
    procedure CloseTenantClick(Sender: TObject);
    procedure NameListClick(Sender: TObject);
    procedure SourceListClick(Sender: TObject);
    procedure ProfessionListClick(Sender: TObject);
    procedure HouseNameListClick(Sender: TObject);
    procedure OrtsDatei1Click(Sender: TObject);
    procedure OrtsAenderungGespeichert(Sender: TObject);
    procedure OrtsAbbruch(Sender: TObject);
    procedure VetternClick(Sender: TObject);
    procedure BasenClick(Sender: TObject);
    procedure Verwandtschaft1Click(Sender: TObject);
    procedure FOKODateieditieren1Click(Sender: TObject);
    procedure SuchtrefferAuswaehlen;
    procedure SucheAbbrechen;
    procedure SuchfilterOeffnen;
    procedure SuchdialogOeffnen;
    procedure Partnersuche1Click(Sender: TObject);
    procedure ZeigePartnerSuchtreffer(const ADaten: TPartnersucheDaten);
    procedure GlobaleSuche1Click(Sender: TObject);
    procedure GlobaleSucheAbgeschlossen(Sender: TObject;
      const AOrtFilter: string);
    procedure ZeigeGlobaleSucheErgebnisse(const AOrtFilter: string);
    procedure Anzeigen1Click(Sender: TObject);
    procedure Drucken1Click(Sender: TObject);
    procedure GlobaleSucheDrucken;
    procedure Druckereinstellung1Click(Sender: TObject);
    procedure Bildschirmdrucken1Click(Sender: TObject);
    procedure Adressendateischreiben1Click(Sender: TObject);
    procedure GedcomDateischreiben1Click(Sender: TObject);
    procedure ZeigeAdressenfortschritt(ANummer: Integer);
    procedure GregorianischerKalender1Click(Sender: TObject);
    procedure FrzRevolutionskalender1Click(Sender: TObject);
    procedure Osterberechnung1Click(Sender: TObject);
    procedure ChristlicheNamenstage1Click(Sender: TObject);
    procedure ExitClick(Sender: TObject);
    function AddTab(const ACaption, AName: string): TTabSheet;
    procedure BindFrames(ASource: TDataSource; AModule: TDataModule2);
    procedure UnbindFrames;
    procedure DetachTenant;
    procedure UpdateTenantDisplay;
    procedure ApplyWindowTitle(const ATitle: string);
    procedure EditSelectedPersonName(Sender: TObject);
  protected
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
    function FrageDruckereinstellung: Boolean; virtual;
    procedure DruckeBildschirmSeiten(const APages: IReportPageSource); virtual;
    procedure OeffneSuchdialog; virtual;
    procedure ZeigeFokoBearbeiten(AForm: TForm21); virtual;
    procedure ZeigeFokoHinweis(const AText: string); virtual;
    procedure ZeigeVerwandtschaftsMeldung(const AText: string); virtual;
    function TabellenLeerlaufDarfSchliessen: Boolean; virtual;
    procedure ZeigeRuhemodusHinweis(const AText: string); virtual;
    procedure MinimiereAnwendung; virtual;
    function SperreFensterFuerLeerlauf: Boolean; virtual;
    procedure EntsperreFensterFuerLeerlauf; virtual;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SwitchTenant(const Directory: string);
    procedure CloseTenant;
    procedure SaveSelectedPersonName(ANumber: LongInt;
      const AExpectedName, AExpectedGiven, AName, AGiven: string);
    procedure DatenschutzEin(const AJahr: Integer);
    procedure ExcelExportieren(const ADateiname: string);
    procedure SicherungSchreiben(const AZielDatei: string);
    procedure SicherungEinlesen(const ADateiname: string);
    function GedcomExportieren(const ADatei: string;
      const AOptionen: TAHW52GedcomExportOptionen;
      out AFehler: string): Boolean;
    procedure TabellenLeerlaufAktivitaet;
    procedure RuhemodusAusfuehren;
    procedure IDAktualisieren(AAktion: TIDNummernAktion);
    procedure EhenKinderOrdnen;
    procedure PartnersucheAusfuehren(const AName, AVorname: string);
    function VerwandtschaftPruefen(ANummer: Integer): Boolean;
    function GlobaleSucheAusfuehren(const AAuftrag: TGlobaleSucheAuftrag;
      const AOrtFilter: string): Integer;
    function ErzeugeBildschirmScreenshot: TBitmap;
    function AdressendateiSchreiben(const ADateiname: string;
      AJahr: Integer = -1): Integer;
    function BildHinzufuegen(
      const ADatei: string): TAHW52PictureWriteResult;
    function BildEntfernen: TAHW52PictureWriteResult;
    function BildKonvertieren(
      const ADatei: string): TAHW52PictureWriteResult;
    function AlleBilderEntfernen(
      const AArchivOrdner: string): TAHW52PictureBatchResult;
    function BilderUebernehmen(
      const AQuellOrdner: string): TAHW52PictureBatchResult;
    function ActiveDirectory: string;
    function GetTab(AIndex: Integer): TTabSheet;
    property Tabs[Index: Integer]: TTabSheet read GetTab;
    property PageControl: TPageControl read FPageControl;
    property AuswahlFrame: TAuswahlFrame read FAuswahlFrame;
    property BearbeitenFrame: TBearbeitenFrame read FBearbeitenFrame;
    property DetailsFrame: TDetailsFrame read FDetailsFrame;
    property EheFrame: TEheFrame read FEheFrame;
    property GeschwisterFrame: TGeschwisterFrame read FGeschwisterFrame;
    property TextFrame: TTextFrame read FTextFrame;
    property AdresseFrame: TAdresseFrame read FAdresseFrame;
    property BilderGalerieFrame: TBilderGalerieFrame read FBilderGalerieFrame;
    property RelatedPersonSelectionFrame: TSucheFrame
      read FRelatedPersonSelectionFrame;
    property RelatedPersonSelectionTab: TTabSheet
      read FRelatedPersonSelectionTab;
  end;

var
  Hauptfenster: TAHNHauptfenster;

implementation

uses
  AHW52PicturesViewModel, AHW52ConfiguredRelationshipsRepository,
  AHNNamensliste, AHW52NameListViewModel,
  AHW52ConfiguredNameListRepository,
  AHNOrtsliste, AHW52OrtslisteViewModel,
  AHW52ConfiguredOrtslisteRepository,
  AHNQuellenliste, AHW52SourceListViewModel,
  AHW52ConfiguredSourceListRepository,
  AHW52DerivedListForm, AHW52DerivedListContracts,
  AHW52ConfiguredDerivedListRepository,
  GenealogyDataModuleAccess, AHW52TenantCaption,
  AHNGregorianischerKalender, AHNRevolutionskalender, GregorianCalendarViewModel,
  AHW52NameDaysForm, AHW52NameDaySource, AHNBrowserOstern, AHNUeber,
  AHNGrafikoptionen, AHNVerwandtschaftsgrafik,
  AHW52ConfiguredGraphicSources, AHW52HauptfensterModel,
  AHNPersonenlisteDruckVM, AHNFokoVergleichParameter, AHNDruckvorschau,
  FpPdfReportWriter, AHW52ReportPrinter, AHW52ListenVorschauSeiten,
  PrintersDlgs, AHW52ScreenshotSeiten, AHNImportExportUIStrings,
  PrivacyModeBehavior, PrivacyModeState, AHNOrtslisteDruckVM, AHW52Profil,
  AHNGlobaleSuche, AHW52GlobaleSucheViewModel, AHNGlobaleSucheDruckDienst,
  AHNGlobaleSucheDruckVM, AHNGlobaleSucheVorschauSeiten,
  AHNImportExport, AHNHelpers, AHW52FokoEditorRepository, AHNKonfiguration,
  AHNGedcomSchreiben, AHNGedcomParameter, LCLType;
{$WARN 5024 OFF}

{$IFDEF MSWINDOWS}
function LockWindowUpdate(hWndLock: THandle): LongBool; stdcall;
  external 'user32.dll' name 'LockWindowUpdate';
{$ENDIF}

type
  TAHW52SucheAktionen = class(TInterfacedObject, ISucheAktionen,
    ISucheDialogStarter)
  private
    FHost: TAHNHauptfenster;
  public
    constructor Create(AHost: TAHNHauptfenster);
    procedure SuchtrefferAuswaehlen;
    procedure SucheAbbrechen;
    procedure SuchfilterOeffnen;
    procedure SuchdialogOeffnen;
  end;

constructor TAHW52SucheAktionen.Create(AHost: TAHNHauptfenster);
begin
  inherited Create;
  FHost := AHost;
end;

procedure TAHW52SucheAktionen.SuchtrefferAuswaehlen;
begin
  if FHost <> nil then FHost.SuchtrefferAuswaehlen;
end;

procedure TAHW52SucheAktionen.SucheAbbrechen;
begin
  if FHost <> nil then FHost.SucheAbbrechen;
end;

procedure TAHW52SucheAktionen.SuchfilterOeffnen;
begin
  if FHost <> nil then FHost.SuchfilterOeffnen;
end;

procedure TAHW52SucheAktionen.SuchdialogOeffnen;
begin
  if FHost <> nil then FHost.SuchdialogOeffnen;
end;

type
  TPersonenlistenFortschrittAdapter = class(TInterfacedObject,
    IPersonenlistenFortschritt)
  private
    FHost: TAHNHauptfenster;
  public
    constructor Create(AHost: TAHNHauptfenster);
    procedure Fortschritt(ANummer: Integer);
  end;

constructor TPersonenlistenFortschrittAdapter.Create(AHost: TAHNHauptfenster);
begin
  inherited Create;
  FHost := AHost;
end;

procedure TPersonenlistenFortschrittAdapter.Fortschritt(ANummer: Integer);
begin
  if FHost <> nil then FHost.ZeigePersonenlistenfortschritt(ANummer);
end;

type
  TAHW52GlobaleSucheDruckPort = class(TInterfacedObject,
    IGlobaleSucheDruckPort)
  private
    FHost: TAHNHauptfenster;
    FTitle, FSubtitle: string;
  public
    constructor Create(AHost: TAHNHauptfenster);
    procedure SetzeDruckmodus;
    function Trefferzahl: Integer;
    procedure ZeigeMeldung(const AText: string);
    function FrageBerichtstitel(const ATitel, APrompt: string;
      var AWert: string): Boolean;
    procedure MerkeBerichtstitel(const ATitel, AUntertitel: string);
    function Druckdaten: TDataSet;
    procedure OeffneDruckdaten;
    procedure BereiteVorschauVor(ADataSet: TDataSet;
      const ATitel, AUntertitel: string);
  end;

constructor TAHW52GlobaleSucheDruckPort.Create(AHost: TAHNHauptfenster);
begin
  inherited Create;
  FHost := AHost;
end;

procedure TAHW52GlobaleSucheDruckPort.SetzeDruckmodus;
begin
  gModus := 'Over';
end;

function TAHW52GlobaleSucheDruckPort.Trefferzahl: Integer;
begin
  if (FHost = nil) or (FHost.FViewModel = nil) then Exit(0);
  Result := FHost.FViewModel.GlobaleSuchergebnisseAnzahl;
end;

procedure TAHW52GlobaleSucheDruckPort.ZeigeMeldung(const AText: string);
begin
  ShowMessage(AText);
end;

function TAHW52GlobaleSucheDruckPort.FrageBerichtstitel(const ATitel,
  APrompt: string; var AWert: string): Boolean;
begin
  Result := InputQuery(ATitel, APrompt, AWert);
end;

procedure TAHW52GlobaleSucheDruckPort.MerkeBerichtstitel(const ATitel,
  AUntertitel: string);
begin
  FTitle := ATitel;
  FSubtitle := AUntertitel;
end;

function TAHW52GlobaleSucheDruckPort.Druckdaten: TDataSet;
begin
  if (FHost = nil) or (FHost.FViewModel = nil) then Exit(nil);
  Result := FHost.FViewModel.GlobaleSuchergebnisseDaten;
end;

procedure TAHW52GlobaleSucheDruckPort.OeffneDruckdaten;
begin
  if (FHost <> nil) and (FHost.FViewModel <> nil) then
    FHost.FViewModel.OeffneGlobaleSuchergebnisse;
end;

procedure TAHW52GlobaleSucheDruckPort.BereiteVorschauVor(ADataSet: TDataSet;
  const ATitel, AUntertitel: string);
var
  Seiten: IReportPageSource;
  Preview: TDruckvorschauForm;
begin
  if FHost = nil then Exit;
  Seiten := ErzeugeGlobaleSucheVorschauSeiten(ADataSet, ATitel, AUntertitel);
  Preview := TDruckvorschauForm.CreatePreview(FHost, ATitel, Seiten,
    TFpPdfReportWriter.Create, CreateAHW52ReportPrinter);
  try
    Preview.ShowModal;
  finally
    Preview.Free;
  end;
end;

type
  IAHW52OrtslistenDruckPort = interface(IOrtslistenDruckPort)
    ['{6E6D4D3C-6B0A-4F9A-BB6D-2A5F2F4F61D1}']
    function GetTitle: string;
    function GetLines: TStrings;
    property Title: string read GetTitle;
    property Lines: TStrings read GetLines;
  end;

  TAHW52OrtslistenDruckPort = class(TInterfacedObject,
    IOrtslistenDruckPort, IAHW52OrtslistenDruckPort)
  private
    FHost: TAHNHauptfenster;
    FTitle, FSubtitle: string;
    FLines: TStringList;
    FColumns: Integer;
    FMode: TOrtslistenModus;
  public
    constructor Create(AHost: TAHNHauptfenster);
    destructor Destroy; override;
    function GetTitle: string;
    function GetLines: TStrings;
    procedure BereiteAllePersonenMenuebefehlVor(AArt: TOrtslistenArt);
    procedure BereiteOrtsabfrageVor(AArt: TOrtslistenArt;
      var AName: string; out APersonNummer: Integer);
    procedure SetzeDruckmodus(AModus: TOrtslistenModus);
    function PersonenAnzahl: Integer;
    procedure ZeigeKeinePersonenMeldung;
    procedure StelleBezugspersonWiederHer(APersonNummer: Integer);
    function FrageOrt(const ATitel: string; var AOrt: string): Boolean;
    procedure AktualisiereHostNachAbfrage;
    procedure SetzeDruckkontext(AModus: TOrtslistenModus; const ATitel: string);
    procedure SetzeUntertitel(const AUntertitel: string);
    function SammleOrtsOderNamensliste(const ANameOderOrt: string;
      AAllePersonen, AOrtsliste: Boolean): TStringList;
    procedure SetzeSanduhr;
    procedure SchreibeBerichtsdaten(AZeilen: TStrings);
    procedure SetzeBerichtsspalten(ASpalten: Integer);
    function NamenslistenSpalten: Integer;
    procedure BereiteVorschauVor(const ATitel: string);
    procedure OeffneListenberichtDaten;
    procedure ZeigeKeineNamenMeldung(const AOrt: string);
    procedure SetzeStandardCursor;
  end;

constructor TAHW52OrtslistenDruckPort.Create(AHost: TAHNHauptfenster);
begin
  inherited Create;
  FHost := AHost;
  FLines := TStringList.Create;
  FColumns := 2;
  FMode := olmOrteFuerName;
end;

destructor TAHW52OrtslistenDruckPort.Destroy;
begin
  FLines.Free;
  inherited Destroy;
end;

function TAHW52OrtslistenDruckPort.GetTitle: string;
begin
  Result := FTitle;
end;

function TAHW52OrtslistenDruckPort.GetLines: TStrings;
begin
  Result := FLines;
end;

procedure TAHW52OrtslistenDruckPort.BereiteAllePersonenMenuebefehlVor(
  AArt: TOrtslistenArt);
begin
  if (FHost = nil) or not (AArt in [olaOrteFuerAllePersonen,
    olaNamenFuerAllePersonen]) then Exit;
  if (FHost.FPageControl <> nil) and FHost.FPageControl.Visible then
    FHost.ActivateTab(FHost.FTabs[1]);
  FHost.FilterAusFuehren;
end;

procedure TAHW52OrtslistenDruckPort.BereiteOrtsabfrageVor(
  AArt: TOrtslistenArt; var AName: string; out APersonNummer: Integer);
begin
  APersonNummer := 0;
  if FHost = nil then Exit;
  if AArt in [olaOrteFuerName, olaOrteFuerAllePersonen] then
  begin
    if (FHost.FPageControl <> nil) and FHost.FPageControl.Visible then
      FHost.ActivateTab(FHost.FTabs[1]);
    APersonNummer := FHost.FMenuAnzeige.PersonNummer;
    FHost.FilterAusFuehren;
    if AArt = olaOrteFuerAllePersonen then
      AName := ''
    else if FHost.FViewModel <> nil then
      AName := FHost.FViewModel.LetzterKontext.Name;
  end
  else
  begin
    if AArt = olaNamenFuerAllePersonen then
      AName := 'Namensliste (alle Personen)'
    else
    begin
      AName := 'Namensliste für den Ort';
      if (FHost.FPageControl <> nil) and FHost.FPageControl.Visible then
        FHost.ActivateTab(FHost.FTabs[1]);
      FHost.FilterAusFuehren;
    end;
  end;
end;

procedure TAHW52OrtslistenDruckPort.SetzeDruckmodus(AModus: TOrtslistenModus);
begin
  FMode := AModus;
end;

function TAHW52OrtslistenDruckPort.PersonenAnzahl: Integer;
begin
  if (FHost = nil) or (FHost.FViewModel = nil) then Exit(0);
  Result := FHost.FViewModel.OrtslistenPersonenAnzahl;
end;

procedure TAHW52OrtslistenDruckPort.ZeigeKeinePersonenMeldung;
begin
  ShowMessage('Keine Daten verfügbar.');
end;

procedure TAHW52OrtslistenDruckPort.StelleBezugspersonWiederHer(
  APersonNummer: Integer);
begin
  if (FHost <> nil) and (FHost.FViewModel <> nil) and (APersonNummer > 0) then
    FHost.FViewModel.GeheZu(0, APersonNummer);
end;

function TAHW52OrtslistenDruckPort.FrageOrt(const ATitel: string;
  var AOrt: string): Boolean;
begin
  Result := InputQuery(ATitel, '', AOrt);
end;

procedure TAHW52OrtslistenDruckPort.AktualisiereHostNachAbfrage;
begin
  if FHost <> nil then FHost.Refresh;
end;

procedure TAHW52OrtslistenDruckPort.SetzeDruckkontext(
  AModus: TOrtslistenModus; const ATitel: string);
begin
  FMode := AModus;
  FTitle := ATitel;
end;

procedure TAHW52OrtslistenDruckPort.SetzeUntertitel(
  const AUntertitel: string);
begin
  FSubtitle := AUntertitel;
end;

function TAHW52OrtslistenDruckPort.SammleOrtsOderNamensliste(
  const ANameOderOrt: string; AAllePersonen, AOrtsliste: Boolean): TStringList;
begin
  if (FHost = nil) or (FHost.FViewModel = nil) then
    raise EInvalidOperation.Create('Die Ortsliste ist nicht verfügbar.');
  Result := FHost.FViewModel.SammleOrtsliste(ANameOderOrt, AAllePersonen,
    AOrtsliste);
end;

procedure TAHW52OrtslistenDruckPort.SetzeSanduhr;
begin
  Screen.Cursor := crHourGlass;
end;

procedure TAHW52OrtslistenDruckPort.SchreibeBerichtsdaten(AZeilen: TStrings);
begin
  if (FHost = nil) or (FHost.FViewModel = nil) then
    raise EInvalidOperation.Create('Die Ortsliste ist nicht verfügbar.');
  FHost.FViewModel.SchreibeOrtsliste(AZeilen);
  FLines.Assign(AZeilen);
end;

procedure TAHW52OrtslistenDruckPort.SetzeBerichtsspalten(ASpalten: Integer);
begin
  FColumns := ASpalten;
end;

function TAHW52OrtslistenDruckPort.NamenslistenSpalten: Integer;
begin
  Result := 3;
end;

procedure TAHW52OrtslistenDruckPort.BereiteVorschauVor(const ATitel: string);
begin
  FTitle := ATitel;
end;

procedure TAHW52OrtslistenDruckPort.OeffneListenberichtDaten;
begin
end;

procedure TAHW52OrtslistenDruckPort.ZeigeKeineNamenMeldung(const AOrt: string);
begin
  ShowMessage(string('Keine Namen für "') + AOrt + '" gefunden.');
end;

procedure TAHW52OrtslistenDruckPort.SetzeStandardCursor;
begin
  Screen.Cursor := crDefault;
end;

function TAHNHauptfenster.AddTab(const ACaption, AName: string): TTabSheet;
begin
  Result := TTabSheet.Create(Self);
  Result.Name := AName;
  Result.Caption := ACaption;
  Result.PageControl := FPageControl;
  if FTabCount <= High(FTabs) then
  begin
    FTabs[FTabCount] := Result;
    Inc(FTabCount);
  end;
end;

procedure TAHNHauptfenster.AddSeparator(AParent: TMenuItem;
  const AName: string);
var
  Item: TMenuItem;
begin
  Item := TMenuItem.Create(Self);
  if AName <> '' then Item.Name := AName;
  Item.Caption := '-';
  AParent.Add(Item);
end;

function TAHNHauptfenster.AddMenu(AParent: TMenuItem;
  const AName, ACaption: string): TMenuItem;
begin
  Result := TMenuItem.Create(Self);
  Result.Name := AName;
  Result.Caption := ACaption;
  AParent.Add(Result);
end;

function TAHNHauptfenster.AddItem(AParent: TMenuItem;
  const AName, ACaption: string; AOnClick: TNotifyEvent;
  AEnabled: Boolean): TMenuItem;
begin
  Result := TMenuItem.Create(Self);
  Result.Name := AName;
  Result.Caption := ACaption;
  Result.Enabled := AEnabled;
  if Assigned(AOnClick) then Result.OnClick := AOnClick;
  AParent.Add(Result);
end;

procedure TAHNHauptfenster.BuildMenu(MainMenuControl: TMainMenu);
var
  FileMenu, ExchangeMenu, DatensatzMenu, SearchMenu, ListenMenu,
    AncestorsMenu, DescendantsMenu, CalendarMenu, PicturesMenu,
    CheckMenu, InfoMenu, BackupMenu, SubMenu: TMenuItem;

  function TopMenu(const AName, ACaption: string): TMenuItem;
  begin
    Result := TMenuItem.Create(Self);
    Result.Name := AName;
    Result.Caption := ACaption;
    MainMenuControl.Items.Add(Result);
  end;

begin
  FileMenu := TopMenu('Datei1', 'Datei');
  FSwitchItem := AddItem(FileMenu, 'MandantOeffnenWechseln',
    'Mandant öffnen/wechseln', @SwitchTenantClick);
  FCloseItem := AddItem(FileMenu, 'MandantSchliessen',
    'Mandant schließen', @CloseTenantClick, False);
  AddSeparator(FileMenu, 'N3');
  AddItem(FileMenu, 'GebDatumTaufdatum1', 'Geb.-Datum -> Taufdatum', nil,
    False).Visible := False;
  AddItem(FileMenu, 'Datenlschen1', 'alle Daten löschen', nil, False);
  IDSatznr1 := AddItem(FileMenu, 'IDSatznr1', 'ID = Satznr.',
    @IDSatznr1Click, False);
  IDslschen1 := AddItem(FileMenu, 'IDslschen1', 'IDs löschen',
    @IDslschen1Click, False);
  AddSeparator(FileMenu, 'N4');
  Datenschutzein1 := AddItem(FileMenu, 'Datenschutzein1',
    'Datenschutz ein', @Datenschutzein1Click, False);
  Datenschutzaus1 := AddItem(FileMenu, 'Datenschutzaus1',
    'Datenschutz aus', @Datenschutzaus1Click, False);
  AddSeparator(FileMenu, 'N5');
  Druckereinstellung1 := AddItem(FileMenu, 'Druckereinstellung1',
    'Druckereinstellung', @Druckereinstellung1Click);
  Bildschirmdrucken1 := AddItem(FileMenu, 'Bildschirmdrucken1',
    'Bildschirm drucken', @Bildschirmdrucken1Click, False);
  Bildschirmdrucken1.ShortCut := 32848;
  AddSeparator(FileMenu, 'N7');
  ExcelExport1 := AddItem(FileMenu, 'ExcelExport1', 'Excel-Export',
    @ExcelExport1Click, False);
  AddSeparator(FileMenu, 'N6');
  EhenKiordnen1 := AddItem(FileMenu, 'EhenKiordnen1', 'Ehen/Kinder ordnen',
    @EhenKiordnen1Click, False);
  AddSeparator(FileMenu, 'N28');
  Ruhemodus1 := AddItem(FileMenu, 'Ruhemodus1', 'Ruhemodus',
    @Ruhemodus1Click);
  AddItem(FileMenu, 'beenden1', 'beenden', @ExitClick);

  ExchangeMenu := TopMenu('Datenaustausch1', 'Datenaustausch');
  AddItem(ExchangeMenu, 'AHNENDOSeinlesen1', 'AHNEN DOS einlesen', nil,
    False).Visible := False;
  AddItem(ExchangeMenu, 'OSBeinlesen1', 'OSB einlesen', nil, False).Visible := False;
  GedcomDateischreiben1 := AddItem(ExchangeMenu, 'GedcomDateischreiben1',
    'Gedcom-Datei schreiben', @GedcomDateischreiben1Click, False);
  AddItem(ExchangeMenu, 'GedcomDateieinlesen1', 'Gedcom-Datei einlesen', nil,
    False);
  AddSeparator(ExchangeMenu, 'N18');
  AddItem(ExchangeMenu, 'FOKODateierstellen1', 'FOKO-Datei erstellen', nil,
    False);
  FOKODateieditieren1 := AddItem(ExchangeMenu, 'FOKODateieditieren1',
    'FOKO-Datei editieren', @FOKODateieditieren1Click, False);
  AddSeparator(ExchangeMenu, 'N14');
  AddItem(ExchangeMenu, 'inyTafelerstellen1', 'Tiny-Tafel erstellen', nil,
    False);
  AddSeparator(ExchangeMenu, 'N13');
  Adressendateischreiben1 := AddItem(ExchangeMenu,
    'Adressendateischreiben1', 'Adressendatei schreiben',
    @Adressendateischreiben1Click, False);

  DatensatzMenu := TopMenu('Datensatz1', '&Datensatz');
  Datensatz1 := DatensatzMenu;
  DatensatzMenu.OnClick := @DatensatzMenuClick;
  neu1 := AddMenu(DatensatzMenu, 'neu1', '&Neu');
  mniNeuAllgemein := AddItem(neu1, 'mniNeuAllgemein', '&Allgemein',
    @NeueFamilienpersonClick, False);
  mniNeuVater := AddItem(neu1, 'mniNeuVater', '&Vater',
    @NeueFamilienpersonClick, False);
  mniNeuMutter := AddItem(neu1, 'mniNeuMutter', '&Mutter',
    @NeueFamilienpersonClick, False);
  mniNeuKind := AddItem(neu1, 'mniNeuKind', '&Kind',
    @NeueFamilienpersonClick, False);
  mniNeuPartner := AddItem(neu1, 'mniNeuPartner', '&Partner',
    @NeueFamilienpersonClick, False);
  mniNeuGeschwister := AddItem(neu1, 'mniNeuGeschwister', '&Geschwisterteil',
    @NeueFamilienpersonClick, False);

  mniVerbinden := AddMenu(DatensatzMenu, 'mniVerbinden', '&Verbinden');
  mniVerbindenVater := AddItem(mniVerbinden, 'mniVerbindenVater', '&Vater',
    @FamilienpersonWaehlenClick, False);
  mniVerbindenMutter := AddItem(mniVerbinden, 'mniVerbindenMutter', '&Mutter',
    @FamilienpersonWaehlenClick, False);
  mniVerbindenKind := AddItem(mniVerbinden, 'mniVerbindenKind', '&Kind',
    @FamilienpersonWaehlenClick, False);
  mniVerbindenPartner := AddItem(mniVerbinden, 'mniVerbindenPartner',
    '&Partner', @FamilienpersonWaehlenClick, False);

  mniTrennen := AddMenu(DatensatzMenu, 'mniTrennen', '&Trennen');
  mniTrennen.Enabled := False;
  mniGeheZu := AddMenu(DatensatzMenu, 'mniGeheZu', '&Gehe zu');
  mniGeheZu.Enabled := False;
  AddSeparator(DatensatzMenu, 'N1');
  schen1 := AddItem(DatensatzMenu, 'schen1', 'löschen', @LoeschenClick,
    False);

  SearchMenu := TopMenu('Suchen1', 'Suchen');
  AddItem(SearchMenu, 'DatensatzNr1', 'Datensatz-Nr.', @DatensatzNrClick);
  AddSeparator(SearchMenu, 'N8');
  GlobaleSuche1 := AddItem(SearchMenu, 'GlobaleSuche1', 'Globale Suche',
    @GlobaleSuche1Click, False);
  AddSeparator(SearchMenu, 'N27');
  Partnersuche1 := AddItem(SearchMenu, 'Partnersuche1', 'Partnersuche',
    @Partnersuche1Click, False);
  LetzteSuche1 := AddMenu(SearchMenu, 'LetzteSuche1', 'Letzte Suche');
  anzeigen1 := AddItem(LetzteSuche1, 'anzeigen1', 'anzeigen',
    @Anzeigen1Click, False);
  drucken1 := AddItem(LetzteSuche1, 'drucken1', 'drucken',
    @Drucken1Click, False);
  AddSeparator(SearchMenu, 'N20');
  Verwandtschaft1 := AddItem(SearchMenu, 'Verwandtschaft1', 'Verwandtschaft',
    @Verwandtschaft1Click, False);
  FVetternItem := AddItem(SearchMenu, 'Vettern1', 'Vettern', @VetternClick,
    False);
  FBasenItem := AddItem(SearchMenu, 'Basen1', 'Basen', @BasenClick, False);

  ListenMenu := TopMenu('Listen1', 'Listen');
  AddItem(ListenMenu, 'Familienblatt2', 'Familienblatt', nil, False);
  AddItem(ListenMenu, 'FamilienblattHTML1', 'Familienblatt HTML', nil, False);
  AddItem(ListenMenu, 'FamGrafik1', 'Familien-Grafik', nil, False);
  AddSeparator(ListenMenu, 'N15');
  AddItem(ListenMenu, 'OFBDruck1', 'OFB-Druck', nil, False);
  AddSeparator(ListenMenu, 'N11');
  FNameListItem := AddItem(ListenMenu, 'Namensliste1', 'Namensliste',
    @NameListClick, False);
  SubMenu := AddMenu(ListenMenu, 'Ortsliste1', 'Ortsliste');
  allePersonen2 := AddItem(SubMenu, 'allePersonen2', 'alle Personen',
    @allePersonen2Click, False);
  Probandenname1 := AddItem(SubMenu, 'Probandenname1', 'Probandenname',
    @Probandenname1Click, False);
  FSourceListItem := AddItem(ListenMenu, 'Quellenliste1', 'Quellenliste',
    @SourceListClick, False);
  AddSeparator(ListenMenu, 'N12');
  AddItem(ListenMenu, 'NamensListeeditieren1', 'Namens-Verwaltung',
    @NameListClick, False);
  FOrtsDateiItem := AddItem(ListenMenu, 'OrtsDatei1', 'Orts-Verwaltung',
    @OrtsDatei1Click, False);
  FProfessionItem := AddItem(ListenMenu, 'BerufeVerwaltung1',
    'Berufe-Verwaltung', @ProfessionListClick, False);
  AddItem(ListenMenu, 'QuellenListeeditieren1', 'Quellen-Verwaltung',
    @SourceListClick, False);
  FHouseNameItem := AddItem(ListenMenu, 'HofnamenVerwaltung1',
    'Hofnamen-Verwaltung', @HouseNameListClick, False);
  AddSeparator(ListenMenu, 'N26');
  Listenaktualisieren1 := AddItem(ListenMenu, 'Listenaktualisieren1',
    'Listen aktualisieren', @ListenAktualisierenClick, False);

  AncestorsMenu := TopMenu('Vorfahren1', 'Vorfahren');
  AddItem(AncestorsMenu, 'Listen2', 'Listen', nil, False);
  AddSeparator(AncestorsMenu, 'N21');
  AddItem(AncestorsMenu, 'Proband1', 'Proband', nil, False);
  AddItem(AncestorsMenu, 'allePersonen3', 'alle Personen', nil, False);
  AddItem(AncestorsMenu, 'Basisahnen1', 'Basisahnen', nil, False);
  Grafikalt1 := AddItem(AncestorsMenu, 'Grafikalt1', 'Grafik horiz.',
    @GrafikClick, False);
  Grafik1 := AddItem(AncestorsMenu, 'Grafik1', 'Grafik vert.',
    @GrafikClick, False);
  GrafikFaecher := AddItem(AncestorsMenu, 'GrafikFaecher',
    'Fächerdiagramm', @GrafikClick, False);

  DescendantsMenu := TopMenu('Nachfahren1', 'Nachfahren');
  AddItem(DescendantsMenu, 'Liste1', 'Listen', nil, False);
  AddItem(DescendantsMenu, 'geschachtelt1', 'geschachtelt', nil, False);
  AddSeparator(DescendantsMenu, 'N24');
  GrafikI1 := AddItem(DescendantsMenu, 'GrafikI1', 'Grafik horiz.',
    @GrafikClick, False);
  Grafikneu1 := AddItem(DescendantsMenu, 'Grafikneu1', 'Grafik vert.',
    @GrafikClick, False);

  CalendarMenu := TopMenu('Kalender1', 'Kalender');
  AddItem(CalendarMenu, 'GregorianischerKalender1',
    'Gregorianischer Kalender', @GregorianischerKalender1Click);
  AddItem(CalendarMenu, 'FrzRevolutionskalender1',
    'Frz.Revolutionskalender', @FrzRevolutionskalender1Click);
  AddItem(CalendarMenu, 'Osterberechnung1', 'Osterberechnung',
    @Osterberechnung1Click);
  AddItem(CalendarMenu, 'ChristlicheNamenstage1', 'Christliche Namenstage',
    @ChristlicheNamenstage1Click);

  PicturesMenu := TopMenu('Bilder1', 'Bilder');
  Einfgen1 := AddItem(PicturesMenu, 'einfgen1', 'einfügen',
    @Einfgen1Click, False);
  Entfernen1 := AddItem(PicturesMenu, 'entfernen1', 'entfernen',
    @Entfernen1Click, False);
  AddSeparator(PicturesMenu, 'N17');
  Bmpjpg1 := AddItem(PicturesMenu, 'bmpjpg1', 'bmp -> jpg',
    @Bmpjpg1Click, False);
  AddSeparator(PicturesMenu, 'N16');
  AlleBilderentfernen1 := AddItem(PicturesMenu, 'alleBilderentfernen1',
    'alle Bilder entfernen', @AlleBilderentfernen1Click, False);
  Bernehmen1 := AddItem(PicturesMenu, 'bernehmen1', 'übernehmen',
    @Bernehmen1Click, False);

  CheckMenu := TopMenu('Datenprfung1', 'Datenprüfung');
  Prfen1 := AddItem(CheckMenu, 'Prfen1', 'Plausibilitäts-Prüfung',
    @Prfen1Click, False);
  AddSeparator(CheckMenu, 'N29');
  Einzelpersonen1 := AddItem(CheckMenu, 'Einzelpersonen1',
    'Einzelpersonen ', @Einzelpersonen1Click, False);
  DoppelteEintrge1 := AddItem(CheckMenu, 'DoppelteEintrge1',
    'Mehrfach-Einträge', @DoppelteEintrge1Click, False);
  AddSeparator(CheckMenu, 'N30');
  nichtverknpfteBeziehungen1 := AddItem(CheckMenu,
    'nichtverknpfteBeziehungen1', 'nicht verknüpfte Beziehungen',
    @NichtverknpfteBeziehungen1Click, False);

  Filter1 := TopMenu('Filter1', 'Filter');
  ID1 := AddItem(Filter1, 'ID1', 'ID', @ID1Click, False);
  Name1 := AddItem(Filter1, 'Name1', 'Name', @Name1Click, False);
  Hausname1 := AddItem(Filter1, 'Hausname1', 'Hofname', @Hausname1Click,
    False);
  AddSeparator(Filter1, 'N2');
  aus1 := AddItem(Filter1, 'aus1', 'aus', @aus1Click, False);

  InfoMenu := TopMenu('Info1', 'Info');
  Hilfe1 := AddItem(InfoMenu, 'Hilfe1', 'Hilfe', @HilfeClick);
  AddSeparator(InfoMenu, 'N10');
  AddItem(InfoMenu, 'mnuProgrammInfo', 'Über AHNENWIN',
    @ProgrammInfoClick);
  AddSeparator(InfoMenu, 'N31');
  Fenstertitelndern1 := AddItem(InfoMenu, 'Fenstertitelndern1',
    'Fenstertitel ändern', @FensterTitelAendernClick);

  BackupMenu := TopMenu('Datensicherung1', 'Sicherung');
  Datensichern1 := AddItem(BackupMenu, 'Datensichern1', 'Daten sichern',
    @Datensichern1Click, False);
  SicherungsDateieinlesen2 := AddItem(BackupMenu,
    'SicherungsDateieinlesen2', 'Sicherungs-Datei einlesen',
    @SicherungsDateieinlesen1Click, False);

  { Kontextmenues der Bearbeiten-Ansicht (Referenznamen). }
  mnuVerbindungeinf252gen := TPopupMenu.Create(Self);
  mnuVerbindungeinf252gen.Name := 'mnuVerbindungeinf252gen';
  mnuVerbindungeinf252gen.OnPopup := @PopupMenuPopup;
  Verbindungeinfgen1 := AddItem(mnuVerbindungeinf252gen.Items,
    'Verbindungeinfgen1', 'Neuer Partner', @NeueFamilienpersonClick, False);
  mniPartnerWaehlen := AddItem(mnuVerbindungeinf252gen.Items,
    'mniPartnerWaehlen', 'Partner w��hlen', @FamilienpersonWaehlenClick, False);
  Verbindunglschen1 := AddItem(mnuVerbindungeinf252gen.Items,
    'Verbindunglschen1', 'Verbindung entfernen', @Verbindunglschen1Click,
    False);

  mnuKindeinf252gen := TPopupMenu.Create(Self);
  mnuKindeinf252gen.Name := 'mnuKindeinf252gen';
  mnuKindeinf252gen.OnPopup := @PopupMenuPopup;
  Kindereinfgen1 := AddItem(mnuKindeinf252gen.Items, 'Kindereinfgen1',
    'Neues Kind', @NeueFamilienpersonClick, False);
  mniKindWaehlen := AddItem(mnuKindeinf252gen.Items, 'mniKindWaehlen',
    'Kind w��hlen', @FamilienpersonWaehlenClick, False);
  Kinderentfernen1 := AddItem(mnuKindeinf252gen.Items, 'Kinderentfernen1',
    'Kind entfernen', @Kinderentfernen1Click, False);

  mnuVatereinf252gen := TPopupMenu.Create(Self);
  mnuVatereinf252gen.Name := 'mnuVatereinf252gen';
  mnuVatereinf252gen.OnPopup := @PopupMenuPopup;
  Vatereinfgen1 := AddItem(mnuVatereinf252gen.Items, 'Vatereinfgen1',
    'Neuer Vater', @NeueFamilienpersonClick, False);
  mniVaterWaehlen := AddItem(mnuVatereinf252gen.Items, 'mniVaterWaehlen',
    'Vater w��hlen', @FamilienpersonWaehlenClick, False);
  Vaterentfernen1 := AddItem(mnuVatereinf252gen.Items, 'Vaterentfernen1',
    'Vater entfernen', @Vaterentfernen1Click, False);

  mnuMuttereinf252gen := TPopupMenu.Create(Self);
  mnuMuttereinf252gen.Name := 'mnuMuttereinf252gen';
  mnuMuttereinf252gen.OnPopup := @PopupMenuPopup;
  Muttereinfgen1 := AddItem(mnuMuttereinf252gen.Items, 'Muttereinfgen1',
    'Neue Mutter', @NeueFamilienpersonClick, False);
  mniMutterWaehlen := AddItem(mnuMuttereinf252gen.Items, 'mniMutterWaehlen',
    'Mutter w��hlen', @FamilienpersonWaehlenClick, False);
  Mutterentfernen1 := AddItem(mnuMuttereinf252gen.Items, 'Mutterentfernen1',
    'Mutter entfernen', @Mutterentfernen1Click, False);
end;

procedure TAHNHauptfenster.BuildInterface;
var
  MainMenuControl: TMainMenu;
  Tab: TTabSheet;
begin
  Caption := AHW52DefaultCaption;
  Width := 1257;
  Height := 867;
  BorderStyle := bsSingle;
  Position := poScreenCenter;
  KeyPreview := True;
  OnKeyDown := @FormKeyDown;
  OnShortCut := @FormShortCut;

  MainMenuControl := TMainMenu.Create(Self);
  MainMenuControl.Name := 'mnuDatei';
  Menu := MainMenuControl;
  BuildMenu(MainMenuControl);

  FTenantLabel := TLabel.Create(Self);
  FTenantLabel.Name := 'MandantStatus';
  FTenantLabel.Parent := Self;
  FTenantLabel.Align := alTop;
  FTenantLabel.AutoSize := False;
  FTenantLabel.Height := 20;
  FTenantLabel.Layout := tlCenter;
  FTenantLabel.Caption := 'Kein Mandant geöffnet.';
  FTenantLabel.Visible := True;

  FPageControl := TPageControl.Create(Self);
  FPageControl.Name := 'pagWert1';
  FPageControl.Parent := Self;
  FPageControl.Align := alClient;
  FPageControl.OnChange := @PersonenReferenzSeiteGeaendert;
  FPageControl.Font.Name := 'Arial';
  FPageControl.Font.Height := -16;
  FPageControl.Font.Style := [fsBold];
  FPageControl.ParentFont := False;
  FPageControl.Visible := False;

  Tab := AddTab('Auswahl', 'tabAuswahl');
  Tab.ImageIndex := 0;
  FAuswahlFrame := TAuswahlFrame.Create(Self);
  FAuswahlFrame.Name := 'AuswahlFrame';
  FAuswahlFrame.Parent := Tab;
  FAuswahlFrame.Align := alClient;
  Tab.OnExit := @FAuswahlFrame.SelectionTabExit;
  Tab.OnMouseDown := @FAuswahlFrame.SelectionTabMouseDown;
  Tab.OnShow := @FAuswahlFrame.SelectionTabShow;

  Tab := AddTab('Bearbeiten', 'tabBearbeiten');
  Tab.ImageIndex := 1;
  FBearbeitenFrame := TBearbeitenFrame.Create(Self);
  FBearbeitenFrame.Name := 'BearbeitenFrame';
  FBearbeitenFrame.Parent := Tab;
  FBearbeitenFrame.Align := alClient;
  FBearbeitenFrame.dbgPersonen.Visible := False;
  FBearbeitenFrame.lblWert81.Visible := False;
  Tab.OnEnter := @FBearbeitenFrame.TabSheet2Enter;
  Tab.OnExit := @FBearbeitenFrame.TabSheet2Exit;
  Tab.OnShow := @FBearbeitenFrame.TabSheet2Show;

  Tab := AddTab('Details', 'tabDetails');
  Tab.ImageIndex := 2;
  FDetailsFrame := TDetailsFrame.Create(Self);
  FDetailsFrame.Name := 'DetailsFrame';
  FDetailsFrame.Parent := Tab;
  FDetailsFrame.Align := alClient;
  FDetailsFrame.dbeTaufpat.OnPersonenReferenzAktion :=
    @PersonenReferenzAktion;
  FDetailsFrame.dbeTaufpat.PersonenReferenzAufloesen :=
    @PersonenReferenzAnzeige;
  FDetailsFrame.OnPersonenEntwurfBeendet := @PersonenEntwurfBeendet;
  Tab.OnEnter := @FDetailsFrame.TabSheet3Enter;
  Tab.OnExit := @FDetailsFrame.TabSheet3Exit;

  Tab := AddTab('Ehen u.a.', 'tabEhenua');
  Tab.ImageIndex := 3;
  FEheFrame := TEheFrame.Create(Self);
  FEheFrame.Name := 'EheFrame';
  FEheFrame.Parent := Tab;
  FEheFrame.Align := alClient;
  FEheFrame.dbeTrauz.OnPersonenReferenzAktion := @PersonenReferenzAktion;
  FEheFrame.dbeSatrauz.OnPersonenReferenzAktion := @PersonenReferenzAktion;
  FEheFrame.dbeTrauz.PersonenReferenzAufloesen := @PersonenReferenzAnzeige;
  FEheFrame.dbeSatrauz.PersonenReferenzAufloesen := @PersonenReferenzAnzeige;
  Tab.OnEnter := @FEheFrame.TabSheet4Enter;
  Tab.OnExit := @FEheFrame.TabSheet4Exit;
  Tab.OnShow := @FEheFrame.TabSheet4Show;

  Tab := AddTab('Geschwister', 'tabGeschwister');
  Tab.ImageIndex := 4;
  FGeschwisterFrame := TGeschwisterFrame.Create(Self);
  FGeschwisterFrame.Name := 'GeschwisterFrame';
  FGeschwisterFrame.Parent := Tab;
  FGeschwisterFrame.Align := alClient;
  Tab.OnEnter := @FGeschwisterFrame.TabSheet5Enter;

  Tab := AddTab('Text', 'tabText');
  Tab.ImageIndex := 5;
  FTextFrame := TTextFrame.Create(Self);
  FTextFrame.Name := 'TextFrame';
  FTextFrame.Parent := Tab;
  FTextFrame.Align := alClient;

  Tab := AddTab('Adresse', 'tabAdresse');
  Tab.ImageIndex := 7;
  FAdresseFrame := TAdresseFrame.Create(Self);
  FAdresseFrame.Name := 'AdresseFrame';
  FAdresseFrame.Parent := Tab;
  FAdresseFrame.Align := alClient;
  Tab.OnEnter := @FAdresseFrame.TabSheet8Enter;

  Tab := AddTab('Bilder', 'tabBilder');
  Tab.ImageIndex := 8;
  FBilderGalerieFrame := TBilderGalerieFrame.Create(Self);
  FBilderGalerieFrame.Name := 'BilderGalerieFrame';
  FBilderGalerieFrame.Parent := Tab;
  FBilderGalerieFrame.Align := alClient;
  Tab.OnShow := @FBilderGalerieFrame.TabSheet9Show;
  Tab.OnExit := @FBilderGalerieFrame.TabSheet9Exit;

  FRelatedPersonSelectionTab := TTabSheet.Create(Self);
  FRelatedPersonSelectionTab.Name := 'TabSheet7';
  FRelatedPersonSelectionTab.Caption := '';
  FRelatedPersonSelectionTab.PageControl := FPageControl;
  FRelatedPersonSelectionTab.ImageIndex := 6;
  FRelatedPersonSelectionTab.TabVisible := False;
  FRelatedPersonSelectionFrame := TSucheFrame.Create(Self);
  FRelatedPersonSelectionFrame.Name := 'SucheFrame';
  FRelatedPersonSelectionFrame.Parent := FRelatedPersonSelectionTab;
  FRelatedPersonSelectionFrame.Left := 0;
  FRelatedPersonSelectionFrame.Top := 0;
  FRelatedPersonSelectionTab.OnEnter :=
    @FRelatedPersonSelectionFrame.TabSheet7Enter;
  FRelatedPersonSelectionTab.OnMouseDown :=
    @FRelatedPersonSelectionFrame.TabSheet7MouseDown;
  FSearchActions := TAHW52SucheAktionen.Create(Self);
  FSearchDialogStarter := FSearchActions as ISucheDialogStarter;
  FRelatedPersonSelectionFrame.SetzeSuchAktionen(FSearchActions);
  FRelatedPersonSelectionFrame.SetzeDialogStarter(FSearchDialogStarter);
end;

procedure TMenuSelectionLink.ActiveChanged;
begin
  inherited ActiveChanged;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TMenuSelectionLink.RecordChanged(Field: TField);
begin
  inherited RecordChanged(Field);
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TMenuSelectionLink.DataSetChanged;
begin
  inherited DataSetChanged;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TMenuSelectionLink.DataSetScrolled(Distance: Integer);
begin
  inherited DataSetScrolled(Distance);
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TAHNHauptfenster.RefreshMenu;
var
  Anzeige: TAHW52HauptfensterMenuAnzeige;
  Zustand: TFamilienMenueZustand;
  KindSprungziel, VerbindungsSprungziel: Boolean;
  DummyNumber: LongInt;
  Bilder: TAHW52BilderPruefung;

  procedure FillActionMenu(AItem: TMenuItem; ATrennen: Boolean);
  var
    I: Integer;
    Entry: TAHW52MenuEintrag;
  begin
    while AItem.Count > 0 do
      AItem.Items[0].Free;
    for I := 0 to High(Anzeige.Aktionen) do
      if Anzeige.Aktionen[I].Trennen = ATrennen then
      begin
        Entry := TAHW52MenuEintrag.Create(Self);
        Entry.Name := AItem.Name + 'Eintrag' + IntToStr(AItem.Count);
        Entry.Aktion := Anzeige.Aktionen[I];
        Entry.Caption := Anzeige.Aktionen[I].Caption;
        Entry.OnClick := @FamilienaktionClick;
        AItem.Add(Entry);
      end;
    AItem.Enabled := AItem.Count > 0;
  end;

begin
  if (FViewModel = nil) or (Datensatz1 = nil) then Exit;
  KindSprungziel := (FBearbeitenFrame <> nil) and
    FBearbeitenFrame.SelectedChildNumber(DummyNumber);
  VerbindungsSprungziel := (FBearbeitenFrame <> nil) and
    FBearbeitenFrame.SelectedPartnershipNumber(DummyNumber);
  Anzeige := FViewModel.AktualisiereMenue(
    (FDetailsFrame <> nil) and FDetailsFrame.PersonenEntwurfAktiv,
    KindSprungziel, VerbindungsSprungziel);
  FMenuAnzeige := Anzeige;
  Zustand := Anzeige.Familien.Zustand;
  Datensatz1.Enabled := Anzeige.MandantOffen;
  mniNeuAllgemein.Enabled := Zustand.NeuAllgemein;
  mniNeuVater.Enabled := Zustand.NeuVater;
  mniNeuMutter.Enabled := Zustand.NeuMutter;
  mniNeuKind.Enabled := Zustand.NeuKind;
  mniNeuPartner.Enabled := Zustand.NeuPartner;
  mniNeuGeschwister.Enabled := Zustand.NeuGeschwister;
  neu1.Enabled := Zustand.NeuAllgemein or Zustand.NeuVater or
    Zustand.NeuMutter or Zustand.NeuKind or Zustand.NeuPartner or
    Zustand.NeuGeschwister;
  mniVerbinden.Enabled := Zustand.Verbinden;
  mniVerbindenVater.Enabled := Zustand.VerbindenVater;
  mniVerbindenMutter.Enabled := Zustand.VerbindenMutter;
  mniVerbindenKind.Enabled := Zustand.VerbindenKind;
  mniVerbindenPartner.Enabled := Zustand.VerbindenPartner;
  if Vatereinfgen1 <> nil then
  begin
    Vatereinfgen1.Enabled := Zustand.NeuVater;
    mniVaterWaehlen.Enabled := Zustand.VerbindenVater;
    Vaterentfernen1.Enabled := Zustand.VaterEntfernen;
    Vatereinfgen1.Caption := Anzeige.Familien.VaterNeu;
    mniVaterWaehlen.Caption := Anzeige.Familien.VaterWaehlen;
    Vaterentfernen1.Caption := Anzeige.Familien.VaterEntfernen;
  end;
  if Muttereinfgen1 <> nil then
  begin
    Muttereinfgen1.Enabled := Zustand.NeuMutter;
    mniMutterWaehlen.Enabled := Zustand.VerbindenMutter;
    Mutterentfernen1.Enabled := Zustand.MutterEntfernen;
    Muttereinfgen1.Caption := Anzeige.Familien.MutterNeu;
    mniMutterWaehlen.Caption := Anzeige.Familien.MutterWaehlen;
    Mutterentfernen1.Caption := Anzeige.Familien.MutterEntfernen;
  end;
  if Kindereinfgen1 <> nil then
  begin
    Kindereinfgen1.Enabled := Zustand.NeuKind;
    mniKindWaehlen.Enabled := Zustand.VerbindenKind;
    Kinderentfernen1.Enabled := Zustand.KindEntfernen;
  end;
  if Verbindungeinfgen1 <> nil then
  begin
    Verbindungeinfgen1.Enabled := Zustand.NeuPartner;
    mniPartnerWaehlen.Enabled := Zustand.VerbindenPartner;
    Verbindunglschen1.Enabled := Zustand.PartnerEntfernen;
  end;
  FillActionMenu(mniTrennen, True);
  FillActionMenu(mniGeheZu, False);
  schen1.Enabled := Anzeige.MandantOffen and Anzeige.PersonAktiv and
    Anzeige.Schreibbar;
  if Prfen1 <> nil then
    Prfen1.Enabled := Anzeige.MandantOffen and Anzeige.PersonAktiv;
  if Einzelpersonen1 <> nil then
    Einzelpersonen1.Enabled := Anzeige.MandantOffen;
  if DoppelteEintrge1 <> nil then
    DoppelteEintrge1.Enabled := Anzeige.MandantOffen;
  if nichtverknpfteBeziehungen1 <> nil then
    nichtverknpfteBeziehungen1.Enabled := Anzeige.MandantOffen;
  if Filter1 <> nil then
    Filter1.Enabled := Anzeige.MandantOffen;
  if Datenschutzein1 <> nil then
    Datenschutzein1.Enabled := Anzeige.MandantOffen;
  if Datenschutzaus1 <> nil then
    Datenschutzaus1.Enabled := Anzeige.MandantOffen;
  if allePersonen2 <> nil then
    allePersonen2.Enabled := Anzeige.MandantOffen;
  if Probandenname1 <> nil then
    Probandenname1.Enabled := Anzeige.MandantOffen;
  if ExcelExport1 <> nil then
    ExcelExport1.Enabled := Anzeige.MandantOffen;
  if Datensichern1 <> nil then
    Datensichern1.Enabled := Anzeige.MandantOffen;
  if SicherungsDateieinlesen2 <> nil then
    SicherungsDateieinlesen2.Enabled := Anzeige.MandantOffen and
      Anzeige.Schreibbar;
  if Ruhemodus1 <> nil then
    Ruhemodus1.Enabled := True;
  if IDSatznr1 <> nil then
    IDSatznr1.Enabled := Anzeige.MandantOffen and Anzeige.Schreibbar and
      Anzeige.PersonAktiv;
  if IDslschen1 <> nil then
    IDslschen1.Enabled := Anzeige.MandantOffen and Anzeige.Schreibbar and
      Anzeige.PersonAktiv;
  if EhenKiordnen1 <> nil then
    EhenKiordnen1.Enabled := Anzeige.MandantOffen and Anzeige.Schreibbar;
  if Partnersuche1 <> nil then
    Partnersuche1.Enabled := Anzeige.MandantOffen;
  if Verwandtschaft1 <> nil then
    Verwandtschaft1.Enabled := Anzeige.MandantOffen;
  if GlobaleSuche1 <> nil then
    GlobaleSuche1.Enabled := Anzeige.MandantOffen;
  if LetzteSuche1 <> nil then
    LetzteSuche1.Enabled := Anzeige.MandantOffen;
  if anzeigen1 <> nil then
    anzeigen1.Enabled := Anzeige.MandantOffen;
  if drucken1 <> nil then
    drucken1.Enabled := Anzeige.MandantOffen;
  if Druckereinstellung1 <> nil then
    Druckereinstellung1.Enabled := True;
  if Bildschirmdrucken1 <> nil then
    Bildschirmdrucken1.Enabled := Anzeige.MandantOffen;
  if Adressendateischreiben1 <> nil then
    Adressendateischreiben1.Enabled := Anzeige.MandantOffen;
  if FOKODateieditieren1 <> nil then
    FOKODateieditieren1.Enabled := Anzeige.MandantOffen;
  Bilder := FViewModel.PruefeBilder;
  if Einfgen1 <> nil then
    Einfgen1.Enabled := Bilder.MandantOffen and Bilder.Schreibbar and
      Anzeige.PersonAktiv;
  if Entfernen1 <> nil then
    Entfernen1.Enabled := Bilder.MandantOffen and Bilder.Schreibbar and
      Anzeige.PersonAktiv and Bilder.BildVorhanden;
  if Bmpjpg1 <> nil then
    Bmpjpg1.Enabled := Bilder.MandantOffen and Bilder.Schreibbar;
  if AlleBilderentfernen1 <> nil then
    AlleBilderentfernen1.Enabled := Bilder.MandantOffen and
      Bilder.Schreibbar;
  if Bernehmen1 <> nil then
    Bernehmen1.Enabled := Bilder.MandantOffen and Bilder.Schreibbar;
end;

procedure TAHNHauptfenster.DatensatzMenuClick(Sender: TObject);
begin
  RefreshMenu;
end;

procedure TAHNHauptfenster.PopupMenuPopup(Sender: TObject);
begin
  RefreshMenu;
end;

procedure TAHNHauptfenster.SelectionChanged(Sender: TObject);
begin
  if (FPageControl <> nil) and FPageControl.Visible then
    RefreshMenu;
end;

procedure TAHNHauptfenster.PersonenEntwurfBeendet(Sender: TObject);
var
  Nummer: LongInt;
  Anzeige: string;
begin
  if FPersonenReferenzNeuanlage and (FPersonenReferenzEdit <> nil) then
  begin
    Nummer := FViewModel.AktuellePersonNummer;
    Anzeige := PersonenReferenzAnzeige(Nummer);
    if (Nummer > 0) and (Nummer <> FPersonenReferenzBasis) then
    begin
      try
        PersonenReferenzUebernehmen(Nummer, Anzeige);
      except
        on E: Exception do
        begin
          PersonenReferenzAbbrechen;
          MessageDlg(E.Message, mtError, [mbOK], 0);
        end;
      end;
    end
    else
      PersonenReferenzAbbrechen;
  end;
  RefreshMenu;
end;

procedure TAHNHauptfenster.AuswahlPersonOeffnen(ANumber: LongInt);
var
  Anzeige: string;
begin
  try
    if (FPersonenReferenzEdit <> nil) and
      not FPersonenReferenzNeuanlage then
    begin
      Anzeige := PersonenReferenzAnzeige(ANumber);
      PersonenReferenzUebernehmen(ANumber, Anzeige);
      Exit;
    end;
    FViewModel.GeheZu(0, ANumber);
    ActivateTab(FTabs[1]);
    RefreshMenu;
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

function TAHNHauptfenster.PersonenReferenzAnzeige(
  ANummer: LongInt): string;
var
  DataSet: TDataSet;
  function FieldText(AField: TField): string;
  begin
    if AField = nil then Result := ''
    else Result := AField.AsString;
  end;
  function AnzeigeAus(Daten: TDataSet; ASuche: Boolean): string;
  var
    Nummer, Nachname, Vornamen, Familienname, Namex, Geburtsjahr,
      Taufjahr, Sterbejahr, Begjahr, Beruf, Lebensort, Todesort,
      Geburtsort: TField;
    Bookmark: TBookmark;
    HatBookmark: Boolean;
    NameText, FamiliennameText, JahrGeburt, JahrSterben, BerufText,
      OrtText: string;
    NamexTeile: TNamexTeile;
  begin
    Result := '';
    if (Daten = nil) or not Daten.Active or Daten.IsEmpty then Exit;
    Bookmark := nil;
    HatBookmark := False;
    try
      if ASuche then
      begin
        Bookmark := Daten.GetBookmark;
        HatBookmark := Bookmark <> nil;
        if not Daten.Locate('Nummer', ANummer, []) then Exit;
      end;
      Nummer := Daten.FindField('Nummer');
      if (Nummer = nil) or (Nummer.AsInteger <> ANummer) then Exit;
      Nachname := Daten.FindField('Name');
      Vornamen := Daten.FindField('Vornamen');
      Familienname := Daten.FindField('Familienname');
      Namex := Daten.FindField('Namex');
      Geburtsjahr := Daten.FindField('Gebjahr');
      Taufjahr := Daten.FindField('Taufjahr');
      Sterbejahr := Daten.FindField('Stjahr');
      Begjahr := Daten.FindField('Begjahr');
      Beruf := Daten.FindField('Beruf');
      Lebensort := Daten.FindField('Lebensort');
      Todesort := Daten.FindField('Stort');
      Geburtsort := Daten.FindField('Gebort');
      if (FieldText(Familienname) = '') and (Namex <> nil) then
      begin
        ZerlegeNamex(Namex.AsString, NamexTeile);
        FamiliennameText := NamexTeile.Familienname;
      end
      else
        FamiliennameText := FieldText(Familienname);
      ErzeugePersonenKursbezeichnung(FieldText(Nachname),
        FieldText(Vornamen), FamiliennameText, FieldText(Geburtsjahr),
        FieldText(Taufjahr), FieldText(Sterbejahr), FieldText(Begjahr),
        FieldText(Beruf), FieldText(Lebensort), FieldText(Todesort),
        FieldText(Geburtsort), NameText, JahrGeburt, JahrSterben, BerufText,
        OrtText);
      Result := NameText +
        PersonenKursZusatz(JahrGeburt, JahrSterben, BerufText, OrtText);
    finally
      if HatBookmark then
      begin
        try
          if Daten.BookmarkValid(Bookmark) then Daten.GotoBookmark(Bookmark);
        finally
          Daten.FreeBookmark(Bookmark);
        end;
      end;
    end;
  end;
begin
  Result := '';
  if ANummer <= 0 then Exit;
  DataSet := nil;
  if FMenuSelectionSource <> nil then
    DataSet := FMenuSelectionSource.DataSet;
  Result := AnzeigeAus(DataSet, False);
  if Result <> '' then Exit;
  if (FAuswahlFrame <> nil) and
    (FAuswahlFrame.dbgPersonen.DataSource <> nil) then
    Result := AnzeigeAus(FAuswahlFrame.dbgPersonen.DataSource.DataSet, True);
end;

procedure TAHNHauptfenster.PersonenReferenzUebernehmen(ANummer: LongInt;
  const AAnzeige: string);
  var
    Editor: TPersonenReferenzEdit;
    RueckkehrTab: TTabSheet;
    Basis: LongInt;
  begin
    Editor := FPersonenReferenzEdit;
    RueckkehrTab := FPersonenReferenzRueckkehrTab;
    Basis := FPersonenReferenzBasis;
    FPersonenReferenzEdit := nil;
    FPersonenReferenzRueckkehrTab := nil;
    FPersonenReferenzBasis := 0;
    FPersonenReferenzNeuanlage := False;
    try
      if (Basis > 0) and (FViewModel <> nil) and
         (FViewModel.AktuellePersonNummer <> Basis) then
        FViewModel.GeheZu(0, Basis);
      if RueckkehrTab <> nil then ActivateTab(RueckkehrTab);
      if (Editor <> nil) and (ANummer > 0) then
        Editor.PersonHinzufuegen(ANummer, AAnzeige);
    finally
      if (RueckkehrTab <> nil) and (FPageControl.ActivePage <> RueckkehrTab) then
        ActivateTab(RueckkehrTab);
      RefreshMenu;
    end;
  end;

procedure TAHNHauptfenster.PersonenReferenzAbbrechen;
var
 Basis: LongInt;
 RueckkehrTab: TTabSheet;
begin
 Basis := FPersonenReferenzBasis;
 RueckkehrTab := FPersonenReferenzRueckkehrTab;
 FPersonenReferenzEdit := nil;
 FPersonenReferenzBasis := 0;
 FPersonenReferenzRueckkehrTab := nil;
 FPersonenReferenzNeuanlage := False;
 try
   if (Basis > 0) and (FViewModel <> nil) and
      (FViewModel.AktuellePersonNummer <> Basis) then
     FViewModel.GeheZu(0, Basis);
 finally
   if RueckkehrTab <> nil then ActivateTab(RueckkehrTab);
   RefreshMenu;
 end;
end;

procedure TAHNHauptfenster.PersonenReferenzSeiteGeaendert(Sender: TObject);
begin
 if (FPersonenReferenzEdit <> nil) and
   not FPersonenReferenzNeuanlage and
   (FPageControl.ActivePage <> FTabs[0]) then
   PersonenReferenzAbbrechen;
end;

procedure TAHNHauptfenster.PersonenReferenzAktion(Sender: TObject;
 AAktion: TPersonenReferenzAktion; ANummer: LongInt);
var
 Draft: IPersonenEntwurf;
begin
 if FViewModel = nil then Exit;
 if AAktion = praSpringen then
 begin
   try
     FViewModel.GeheZu(0, ANummer);
     ActivateTab(FTabs[1]);
     RefreshMenu;
   except
     on E: Exception do MessageDlg(E.Message, mtError, [mbOK], 0);
   end;
   Exit;
 end;
 if FPersonenReferenzEdit <> nil then
 begin
   MessageDlg('Eine Personenreferenzauswahl ist bereits aktiv.',
     mtInformation, [mbOK], 0);
   Exit;
 end;
 if FDetailsFrame.PersonenEntwurfAktiv then
 begin
   MessageDlg('Ein Personenentwurf ist bereits aktiv.',
     mtInformation, [mbOK], 0);
   Exit;
 end;
 FPersonenReferenzEdit := TPersonenReferenzEdit(Sender);
 FPersonenReferenzBasis := FViewModel.AktuellePersonNummer;
 FPersonenReferenzRueckkehrTab := FPageControl.ActivePage;
 FPersonenReferenzNeuanlage := AAktion = praNeuanlegen;
 if FPersonenReferenzBasis <= 0 then
 begin
   PersonenReferenzAbbrechen;
   MessageDlg('Es ist keine Bezugsperson ausgewählt.',
     mtInformation, [mbOK], 0);
   Exit;
 end;
 if AAktion = praAuswaehlen then
 begin
   ActivateTab(FTabs[0]);
   FAuswahlFrame.dbgPersonen.SetFocus;
   Exit;
 end;
 Draft := nil;
 try
   Draft := FViewModel.StarteNeuenDatensatz(npbAllgemein);
   FDetailsFrame.BindePersonenEntwurf(Draft);
   Draft := nil;
   ActivateTab(FTabs[2]);
   FDetailsFrame.FocusPrimaryField;
 except
   on E: Exception do
   begin
     FPersonenReferenzNeuanlage := False;
     PersonenReferenzAbbrechen;
     MessageDlg(E.Message, mtError, [mbOK], 0);
   end;
 end;
end;

procedure TAHNHauptfenster.NeueFamilienpersonClick(Sender: TObject);
var
  Beziehung: TNeuePersonBeziehung;
  Draft: IPersonenEntwurf;
begin
  if Sender = mniNeuAllgemein then
    Beziehung := npbAllgemein
  else if (Sender = mniNeuVater) or (Sender = Vatereinfgen1) then
    Beziehung := npbVater
  else if (Sender = mniNeuMutter) or (Sender = Muttereinfgen1) then
    Beziehung := npbMutter
  else if (Sender = mniNeuKind) or (Sender = Kindereinfgen1) then
    Beziehung := npbKind
  else if (Sender = mniNeuPartner) or (Sender = Verbindungeinfgen1) then
    Beziehung := npbPartner
  else if Sender = mniNeuGeschwister then
    Beziehung := npbGeschwister
  else
    Exit;
  Draft := nil;
  try
    Draft := FViewModel.StarteNeuenDatensatz(Beziehung);
    FDetailsFrame.BindePersonenEntwurf(Draft);
    Draft := nil;
    ActivateTab(FTabs[2]);
    FDetailsFrame.FocusPrimaryField;
    RefreshMenu;
  except
    on E: Exception do
    begin
      Draft := nil;
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.FamilienpersonWaehlenClick(Sender: TObject);
var
  Art: TFamilienVerknuepfung;
  Value: string;
  ZielNummer: LongInt;
begin
  if (Sender = mniVerbindenVater) or (Sender = mniVaterWaehlen) then
    Art := fvVater
  else if (Sender = mniVerbindenMutter) or (Sender = mniMutterWaehlen) then
    Art := fvMutter
  else if (Sender = mniVerbindenKind) or (Sender = mniKindWaehlen) then
    Art := fvKind
  else if (Sender = mniVerbindenPartner) or (Sender = mniPartnerWaehlen) then
    Art := fvPartner
  else
    Exit;
  if not FMenuAnzeige.Schreibbar or not FMenuAnzeige.PersonAktiv then Exit;
  Value := '';
  if not InputQuery('Person auswählen', 'Personennummer der Zielperson:',
    Value) then Exit;
  ZielNummer := StrToIntDef(Trim(Value), 0);
  if (ZielNummer <= 0) or (ZielNummer = FMenuAnzeige.PersonNummer) then
  begin
    ShowMessage('Bitte eine andere vorhandene Person auswählen.');
    Exit;
  end;
  try
    FViewModel.Verbinde(FMenuAnzeige.PersonNummer, ZielNummer, Art);
    RefreshMenu;
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.FamilienaktionClick(Sender: TObject);
var
  Entry: TAHW52MenuEintrag;
begin
  if not (Sender is TAHW52MenuEintrag) then Exit;
  Entry := TAHW52MenuEintrag(Sender);
  try
    if Entry.Aktion.Trennen then
    begin
      if MessageDlg('Beziehung zu ' + Entry.Caption + ' trennen?',
        mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
      FViewModel.Trenne(Entry.Aktion.Bezug, Entry.Aktion.Ziel,
        Entry.Aktion.Art);
    end
    else
    begin
      FViewModel.GeheZu(Entry.Aktion.Bezug, Entry.Aktion.Ziel);
      ActivateTab(FTabs[1]);
    end;
    RefreshMenu;
  except
    on E: Exception do
      MessageDlg(E.Message, mtError, [mbOK], 0);
  end;
end;

function MenuRelationName(const AContext: TAHW52MenuContext;
  ANumber: LongInt; AArt: TFamilienMenueArt): string;
var
  I: Integer;
begin
  Result := IntToStr(ANumber);
  for I := 0 to High(AContext.Relationen) do
    if (AContext.Relationen[I].ZielNummer = ANumber) and
       (AContext.Relationen[I].Art = AArt) then
    begin
      Result := Trim(AContext.Relationen[I].Name + ' ' +
        AContext.Relationen[I].Vornamen);
      if Result = '' then Result := IntToStr(ANumber);
      Exit;
    end;
end;

procedure TAHNHauptfenster.Vaterentfernen1Click(Sender: TObject);
var
  Context: TAHW52MenuContext;
  PersonName: string;
begin
  RefreshMenu;
  if not FMenuAnzeige.Schreibbar or not FMenuAnzeige.PersonAktiv then Exit;
  Context := FViewModel.LetzterKontext;
  if Context.VaterNummer <= 0 then Exit;
  PersonName := Trim(Context.VaterName);
  if PersonName = '' then PersonName := 'unbekannt';
  if MessageDlg(PersonName + ' als Vater entfernen ?',
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  try
    FViewModel.Trenne(Context.PersonNummer, Context.VaterNummer, fmVater);
    RefreshMenu;
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.Mutterentfernen1Click(Sender: TObject);
var
  Context: TAHW52MenuContext;
  PersonName: string;
begin
  RefreshMenu;
  if not FMenuAnzeige.Schreibbar or not FMenuAnzeige.PersonAktiv then Exit;
  Context := FViewModel.LetzterKontext;
  if Context.MutterNummer <= 0 then Exit;
  PersonName := Trim(Context.MutterName);
  if PersonName = '' then PersonName := 'unbekannt';
  if MessageDlg(PersonName + ' als Mutter entfernen ?',
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  try
    FViewModel.Trenne(Context.PersonNummer, Context.MutterNummer, fmMutter);
    RefreshMenu;
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.Kinderentfernen1Click(Sender: TObject);
var
  Context: TAHW52MenuContext;
  ChildNumber: LongInt;
  PersonName: string;
begin
  RefreshMenu;
  if not FMenuAnzeige.Schreibbar or not FMenuAnzeige.PersonAktiv then Exit;
  if (FBearbeitenFrame = nil) or
     not FBearbeitenFrame.SelectedChildNumber(ChildNumber) then Exit;
  Context := FViewModel.LetzterKontext;
  PersonName := MenuRelationName(Context, ChildNumber, fmKindBiologisch);
  if MessageDlg('als Kind entfernen ?'#13#10 + PersonName,
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  try
    FViewModel.EntferneBiologischeEltern(ChildNumber);
    RefreshMenu;
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.Verbindunglschen1Click(Sender: TObject);
var
  Context: TAHW52MenuContext;
  PartnerNumber: LongInt;
  PersonName: string;
begin
  RefreshMenu;
  if not FMenuAnzeige.Schreibbar or not FMenuAnzeige.PersonAktiv then Exit;
  if (FBearbeitenFrame = nil) or
     not FBearbeitenFrame.SelectedPartnershipNumber(PartnerNumber) then Exit;
  Context := FViewModel.LetzterKontext;
  PersonName := MenuRelationName(Context, PartnerNumber, fmPartner);
  if MessageDlg('als (Ehe-)Partner entfernen ?'#13#10 + PersonName,
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  try
    FViewModel.Trenne(Context.PersonNummer, PartnerNumber, fmPartner);
    RefreshMenu;
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.GrafikClick(Sender: TObject);
var
  Modus: TGrafikmodus;
  Art: TAHW52GrafikArt;
  Pruefung: TAHW52GrafikPruefung;
  OptionsForm: TForm12;
  Chart: TForm13;
  Sources: TAHW52ConfiguredGraphicSources;
  Optionen: TGrafikoptionen;
begin
  if Sender = Grafikalt1 then
  begin
    Modus := gmVorfahrenHorizontal;
    Art := gaVorfahrenHorizontal;
  end
  else if Sender = Grafik1 then
  begin
    Modus := gmVorfahrenVertikal;
    Art := gaVorfahrenVertikal;
  end
  else if Sender = GrafikFaecher then
  begin
    Modus := gmFaecher;
    Art := gaFaecher;
  end
  else if Sender = GrafikI1 then
  begin
    Modus := gmNachfahrenHorizontal;
    Art := gaNachfahrenHorizontal;
  end
  else if Sender = Grafikneu1 then
  begin
    Modus := gmNachfahrenVertikal;
    Art := gaNachfahrenVertikal;
  end
  else
    Exit;

  try
    Pruefung := FViewModel.PruefeGrafik(Art);
    if not Pruefung.Moeglich then
    begin
      MessageDlg(Pruefung.Hinweis, mtInformation, [mbOK], 0);
      Exit;
    end;
    if (FActiveModule = nil) or (FMenuSelectionSource = nil) then
      Exit;
    OptionsForm := TForm12.Create(Self);
    try
      OptionsForm.Konfigurieren(Modus);
      if OptionsForm.ShowModal <> mrOk then Exit;
      Optionen := OptionsForm.Ergebnis;
    finally
      OptionsForm.Free;
    end;
    Sources := TAHW52ConfiguredGraphicSources.Create(FActiveModule,
      FMenuSelectionSource);
    try
      Chart := TForm13.CreateChart(Self, Sources, Optionen);
    except
      Sources.Free;
      raise;
    end;
    try
      case Modus of
        gmVorfahrenHorizontal: Chart.Caption := 'Vorfahren-Grafik horiz.';
        gmVorfahrenVertikal: Chart.Caption := 'Vorfahren-Grafik vert.';
        gmNachfahrenHorizontal: Chart.Caption := 'Nachfahren-Grafik horiz.';
        gmNachfahrenVertikal: Chart.Caption := 'Nachfahren-Grafik vert.';
        gmFaecher: Chart.Caption := 'Vorfahren-Fächerdiagramm';
      end;
      Chart.ShowModal;
    finally
      Chart.Free;
    end;
  except
    on E: Exception do
      MessageDlg(E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TAHNHauptfenster.LoeschenClick(Sender: TObject);
begin
  try
    if not FMenuAnzeige.PersonAktiv then Exit;
    if MessageDlg('Datensatz löschen ?', mtConfirmation, [mbYes, mbNo],
      0) <> mrYes then Exit;
    FViewModel.LoescheAktuellePerson;
    RefreshMenu;
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.DatensatzNrClick(Sender: TObject);
var
  Value: string;
  Number: LongInt;
begin
  Value := '';
  if not InputQuery('Datensatz suchen', 'Datensatz-Nr.: ', Value) then Exit;
  Number := StrToIntDef(Trim(Value), 0);
  if Number <= 0 then
  begin
    ShowMessage('Bitte Zahlenwert eingeben.');
    Exit;
  end;
  try
    FViewModel.GeheZu(0, Number);
    ActivateTab(FTabs[1]);
    RefreshMenu;
  except
    on E: Exception do
      MessageDlg(E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TAHNHauptfenster.ListenAktualisierenClick(Sender: TObject);
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  try
    FViewModel.AktualisiereListen;
    RefreshMenu;
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.ZeigeListenfortschritt(AWert: Integer);
begin
  if FBearbeitenFrame <> nil then
    FBearbeitenFrame.SetzeFortschrittswert(IntToStr(AWert));
end;

procedure TAHNHauptfenster.IDAktualisieren(AAktion: TIDNummernAktion);
var
  Number: LongInt;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  Number := FViewModel.BereiteIDAktualisierungVor;
  if FBearbeitenFrame <> nil then
  begin
    FBearbeitenFrame.ZeigeFortschritt;
    case AAktion of
      inaLoeschen: FBearbeitenFrame.lblWert19.Caption := 'IDs löschen      ';
      inaErsetzen: FBearbeitenFrame.lblWert19.Caption := 'IDs ersetzen    ';
      inaErgaenzen: FBearbeitenFrame.lblWert19.Caption := 'IDs ergänzen    ';
    end;
    FBearbeitenFrame.lblWert19.Refresh;
  end;
  Screen.Cursor := crHourGlass;
  try
    FViewModel.AktualisiereIDs(AAktion, @ZeigeListenfortschritt);
  finally
    Screen.Cursor := crDefault;
    if FBearbeitenFrame <> nil then
      FBearbeitenFrame.VerbergeFortschritt;
  end;
  FViewModel.StellePersonNachIDAktualisierungWieder(Number);
  RefreshMenu;
end;

procedure TAHNHauptfenster.IDSatznr1Click(Sender: TObject);
var
  Ueberschreiben: Boolean;
  Aktion: TIDNummernAktion;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  try
    if FViewModel.PersonenlistenAnzahl = 0 then
    begin
      MessageDlg('Keine Daten verfügbar.', mtInformation, [mbOK], 0);
      Exit;
    end;
    FilterAusFuehren;
    if MessageDlg('Datensatz-Nr. nach ID schreiben ?', mtConfirmation,
      [mbYes, mbNo], 0) <> mrYes then Exit;
    Ueberschreiben := MessageDlg('Bisherige IDs überschreiben ?',
      mtConfirmation, [mbYes, mbNo], 0) = mrYes;
    if Ueberschreiben then
      Aktion := inaErsetzen
    else
      Aktion := inaErgaenzen;
    IDAktualisieren(Aktion);
  except
    on E: Exception do
    begin
      Screen.Cursor := crDefault;
      if FBearbeitenFrame <> nil then
        FBearbeitenFrame.VerbergeFortschritt;
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.IDslschen1Click(Sender: TObject);
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  try
    if FViewModel.PersonenlistenAnzahl < 2 then
    begin
      MessageDlg('Keine Daten verfügbar.', mtInformation, [mbOK], 0);
      Exit;
    end;
    FilterAusFuehren;
    if MessageDlg('Alle IDs löschen ?', mtConfirmation,
      [mbYes, mbNo], 0) = mrYes then
      IDAktualisieren(inaLoeschen);
  except
    on E: Exception do
    begin
      Screen.Cursor := crDefault;
      if FBearbeitenFrame <> nil then
        FBearbeitenFrame.VerbergeFortschritt;
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.EhenKinderOrdnen;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  if FBearbeitenFrame <> nil then
  begin
    FBearbeitenFrame.ZeigeFortschritt;
    FBearbeitenFrame.lblWert19.Caption := 'Ehen/Ki.ordnen';
    FBearbeitenFrame.lblWert19.Refresh;
  end;
  Screen.Cursor := crHourGlass;
  try
    FViewModel.OrdneEhenUndKinder(@ZeigeListenfortschritt);
  finally
    Screen.Cursor := crDefault;
    if FBearbeitenFrame <> nil then
      FBearbeitenFrame.VerbergeFortschritt;
  end;
  RefreshMenu;
end;

procedure TAHNHauptfenster.EhenKiordnen1Click(Sender: TObject);
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  if MessageDlg('Wenn Sie fortfahren, werden alle Ehen und Kinder nach ' +
    'Heirats- bzw.Geburtsdatum sortiert!', mtWarning,
    [mbYes, mbNo], 0) <> mrYes then Exit;
  try
    EhenKinderOrdnen;
  except
    on E: Exception do
    begin
      Screen.Cursor := crDefault;
      if FBearbeitenFrame <> nil then
        FBearbeitenFrame.VerbergeFortschritt;
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.ZeigePlausibilitaetsfortschritt(ABearbeitet,
  AGesamt: Integer);
var
  Prozent: Integer;
begin
  if (FBearbeitenFrame = nil) or (FBearbeitenFrame.lblWert18 = nil) then Exit;
  if AGesamt <= 0 then
    Prozent := 0
  else
    Prozent := Round(ABearbeitet / AGesamt * 100);
  FBearbeitenFrame.lblWert18.Caption := IntToStr(Prozent) + ' %';
  FBearbeitenFrame.lblWert18.Refresh;
end;

function TAHNHauptfenster.ZeigePlausibilitaetszeile(ANummer: Integer;
  const AText: string): Integer;
begin
  if FBearbeitenFrame = nil then Exit(0);
  Result := FBearbeitenFrame.FuegePlausibilitaetszeileHinzu(ANummer, AText);
end;

procedure TAHNHauptfenster.Prfen1Click(Sender: TObject);
var
  CurrentNumber: LongInt;
  Anzahl: Integer;
begin
  if (FViewModel = nil) or (FBearbeitenFrame = nil) then Exit;
  if (not FMenuAnzeige.MandantOffen) or (not FMenuAnzeige.PersonAktiv) or
     (FMenuAnzeige.PersonNummer <= 0) then
  begin
    MessageDlg('Keine Daten verfügbar.', mtInformation, [mbOK], 0);
    Exit;
  end;
  CurrentNumber := FMenuAnzeige.PersonNummer;
  ActivateTab(FTabs[1]);
  FBearbeitenFrame.VerwerfeListenSprungdaten;
  FBearbeitenFrame.grdListe.RowCount := 1;
  FBearbeitenFrame.grdListe.Cells[0, 0] := 'Plausibilität';
  FBearbeitenFrame.grdListe.Cells[1, 0] := ' ';
  FBearbeitenFrame.ZeigeFortschritt;
  FBearbeitenFrame.lblWert19.Caption := 'Datenprüfung            ';
  FBearbeitenFrame.lblWert19.Refresh;
  Anzahl := 0;
  Screen.Cursor := crHourGlass;
  try
    try
      Anzahl := FViewModel.PruefePlausibilitaet(
        @ZeigePlausibilitaetsfortschritt, @ZeigePlausibilitaetszeile);
    finally
      Screen.Cursor := crDefault;
      FBearbeitenFrame.lblWert18.Visible := False;
      FBearbeitenFrame.lblWert19.Visible := False;
    end;
    MessageDlg(IntToStr(Anzahl) + ' Fehler gefunden.', mtInformation,
      [mbOK], 0);
    if Anzahl > 0 then
      FBearbeitenFrame.grdListe.Visible := True;
    if CurrentNumber > 0 then
      FViewModel.GeheZu(0, CurrentNumber);
    RefreshMenu;
  except
    on E: Exception do
    begin
      FBearbeitenFrame.lblWert18.Visible := False;
      FBearbeitenFrame.lblWert19.Visible := False;
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.ZeigePersonenlistenfortschritt(ANummer: Integer);
begin
  if FBearbeitenFrame <> nil then
    FBearbeitenFrame.SetzeFortschrittswert(IntToStr(ANummer));
end;

procedure TAHNHauptfenster.ZeigeExcelFortschritt(ANummer: Integer);
begin
  if FBearbeitenFrame <> nil then
    FBearbeitenFrame.SetzeFortschrittswert(IntToStr(ANummer));
end;

procedure TAHNHauptfenster.ExcelExportieren(const ADateiname: string);
begin
  if (FViewModel = nil) or (FActiveModule = nil) or
     (Trim(ADateiname) = '') then Exit;
  if FBearbeitenFrame <> nil then
  begin
    FBearbeitenFrame.ZeigeFortschritt;
    FBearbeitenFrame.lblWert19.Caption := 'Export schreiben';
    FBearbeitenFrame.lblWert19.Refresh;
  end;
  Screen.Cursor := crHourGlass;
  try
    FViewModel.SchreibeExcelExport(ADateiname, @ZeigeExcelFortschritt);
  finally
    Screen.Cursor := crDefault;
    if FBearbeitenFrame <> nil then
    begin
      FBearbeitenFrame.lblWert18.Visible := False;
      FBearbeitenFrame.lblWert19.Visible := False;
    end;
  end;
end;

procedure TAHNHauptfenster.ExcelExport1Click(Sender: TObject);
var
  Dialog: TSaveDialog;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  if MessageDlg('Excel-Export ?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  Dialog := TSaveDialog.Create(Self);
  try
    Dialog.DefaultExt := 'txt';
    Dialog.Filter := 'Text-Dateien (*.txt)|*.txt';
    Dialog.Options := [ofHideReadOnly];
    if not Dialog.Execute then Exit;
    if Trim(Dialog.FileName) = '' then Exit;
    try
      ExcelExportieren(Dialog.FileName);
    except
      on E: Exception do
        MessageDlg(E.Message, mtError, [mbOK], 0);
    end;
  finally
    Dialog.Free;
  end;
end;

procedure TAHNHauptfenster.OeffneTabellenFallsNoetig;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  if FViewModel.TabellenLeerlaufGeschlossen then
  begin
    if FViewModel.OeffneTabellenLeerlauf then
    begin
      if FTabellenLeerlauf <> nil then
        FTabellenLeerlauf.AlsOffenMarkieren;
      EntsperreFensterFuerLeerlauf;
    end;
  end;
end;

procedure TAHNHauptfenster.SicherungsStatusAnzeigen(const AText: string);
begin
  if AText <> '' then
  begin
    if FBearbeitenFrame <> nil then
    begin
      FBearbeitenFrame.lblWert19.Caption := AText;
      FBearbeitenFrame.lblWert19.Refresh;
    end;
  end;
  Application.ProcessMessages;
end;

procedure TAHNHauptfenster.SicherungSchreiben(const AZielDatei: string);
var
  Nummer: LongInt;
begin
  if (FViewModel = nil) or (FActiveModule = nil) or
     (Trim(AZielDatei) = '') then Exit;
  ActivateTab(FTabs[1]);
  OeffneTabellenFallsNoetig;
  Nummer := FViewModel.AktuellePersonNummer;
  BeginneProgrammarbeit;
  try
    FilterAusFuehren;
    if FBearbeitenFrame <> nil then
    begin
      FBearbeitenFrame.ZeigeFortschritt;
      FBearbeitenFrame.lblWert19.Caption := 'Sich. schreiben';
      FBearbeitenFrame.lblWert19.Refresh;
    end;
    Screen.Cursor := crHourGlass;
    try
      FViewModel.SchreibeSicherung(AZielDatei, @ZeigeListenfortschritt);
    finally
      Screen.Cursor := crDefault;
      if FBearbeitenFrame <> nil then
        FBearbeitenFrame.VerbergeFortschritt;
    end;
  finally
    if Nummer > 0 then
    try
      FViewModel.GeheZu(0, Nummer);
    except
    end;
    RefreshMenu;
    BeendeProgrammarbeit;
  end;
end;

procedure TAHNHauptfenster.SicherungEinlesen(const ADateiname: string);
begin
  if (FViewModel = nil) or (FActiveModule = nil) or
     (Trim(ADateiname) = '') then Exit;
  ActivateTab(FTabs[1]);
  OeffneTabellenFallsNoetig;
  BeginneProgrammarbeit;
  try
    if FBearbeitenFrame <> nil then
    begin
      FBearbeitenFrame.ZeigeFortschritt;
      FBearbeitenFrame.lblWert18.Caption := '';
      FBearbeitenFrame.lblWert18.Refresh;
      FBearbeitenFrame.lblWert19.Caption := 'Sich.einlesen';
      FBearbeitenFrame.lblWert19.Refresh;
    end;
    Screen.Cursor := crHourGlass;
    try
      FViewModel.WiederherstellenAusSicherung(ADateiname,
        @ZeigeListenfortschritt, @SicherungsStatusAnzeigen);
    finally
      Screen.Cursor := crDefault;
      if FBearbeitenFrame <> nil then
        FBearbeitenFrame.VerbergeFortschritt;
    end;
    try
      FViewModel.AktualisiereListen;
    except
    end;
    RefreshMenu;
  finally
    BeendeProgrammarbeit;
  end;
end;

procedure TAHNHauptfenster.Datensichern1Click(Sender: TObject);
var
  Dialog: TSaveDialog;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  if MessageDlg('Datensicherung ?', mtCustom, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  Dialog := TSaveDialog.Create(Self);
  try
    Dialog.FileName := '';
    Dialog.DefaultExt := 'hej';
    Dialog.Filter := 'Sicherungs-Dateien (*.hej)|*.hej';
    Dialog.Options := [ofHideReadOnly];
    if not Dialog.Execute then Exit;
    if Trim(Dialog.FileName) <= '.hej' then Exit;
    try
      SicherungSchreiben(Dialog.FileName);
    except
      on E: Exception do
        MessageDlg(E.Message, mtError, [mbOK], 0);
    end;
  finally
    Dialog.Free;
  end;
end;

procedure TAHNHauptfenster.SicherungsDateieinlesen1Click(Sender: TObject);
var
  Dialog: TOpenDialog;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  Dialog := TOpenDialog.Create(Self);
  try
    Dialog.DefaultExt := 'hej';
    Dialog.Filter := 'Sicherungs-Dateien (*.hej)|*.hej';
    if not Dialog.Execute then Exit;
    if Trim(Dialog.FileName) = '' then Exit;
    try
      SicherungEinlesen(Dialog.FileName);
    except
      on E: Exception do
        MessageDlg(E.Message, mtError, [mbOK], 0);
    end;
  finally
    Dialog.Free;
  end;
end;

procedure TAHNHauptfenster.PersonenlisteAusfuehren(AArt: TPersonenlistenArt;
  AOptionen: TPersonenlistenOptionen; const ADuplikatFilter: string);
var
  Anzahl, StartNummer: Integer;
  Raster: TPersonenlistenRaster;
  Fortschritt: IPersonenlistenFortschritt;
  Duplikate: IPersonenlistenDuplikatVerarbeitung;
  Lines: TStringList;
  Preview: TDruckvorschauForm;
  Titel, Untertitel: string;
begin
  if (FViewModel = nil) or (FBearbeitenFrame = nil) then Exit;
  ActivateTab(FTabs[1]);
  FBearbeitenFrame.VerwerfeListenSprungdaten;
  FBearbeitenFrame.grdListe.Visible := False;
  try
    Anzahl := FViewModel.PersonenlistenAnzahl;
    if Anzahl < 2 then
    begin
      MessageDlg('Keine Daten verfügbar.', mtInformation, [mbOK], 0);
      Exit;
    end;
    StartNummer := FViewModel.BereitePersonenlistenScanVor;
    try
      try
        if AArt = plaEinzelpersonen then
          FBearbeitenFrame.lblWert19.Caption := 'Einzelpers.ermitt. '
        else
          FBearbeitenFrame.lblWert19.Caption := 'Mehrfach-Eintr.ermitt. ';
        FBearbeitenFrame.ZeigeFortschritt;
        FBearbeitenFrame.BereitePersonenlistenRasterVor;
        Fortschritt := TPersonenlistenFortschrittAdapter.Create(Self);
        if AArt = plaMehrfachEintraege then
          Duplikate := TPersonenlistenDuplikatVerarbeitung.Create
        else
          Duplikate := nil;
        FViewModel.ScannePersonenliste(AArt, AOptionen, Fortschritt,
          @PersonenlistenOptionenText, @EinzelpersonenText, Duplikate, Raster);
      finally
        FBearbeitenFrame.VerbergeFortschritt;
      end;
    finally
      FViewModel.SchliessePersonenlistenScan(StartNummer);
    end;
    if AArt = plaEinzelpersonen then
    begin
      FBearbeitenFrame.ZeigeEinzelpersonen(Raster);
      RefreshMenu;
      Exit;
    end;
    if FViewModel.BerichtZeilenAnzahl <= 0 then
    begin
      MessageDlg('Keine Treffer gefunden.', mtInformation, [mbOK], 0);
      Exit;
    end;
    Titel := 'Doppel-/Mehrfach-Einträge';
    Untertitel := '(Name, Vorname' + ADuplikatFilter + ' gleich.)';
    Lines := TStringList.Create;
    try
      FViewModel.LeseBerichtZeilen(Lines);
      if Lines.Count = 0 then Lines.Add('Keine Eintraege.');
      Preview := TDruckvorschauForm.CreatePreview(Self, Titel,
        CreateAHW52ListenVorschauSeiten(Titel, Untertitel, Lines),
        TFpPdfReportWriter.Create, CreateAHW52ReportPrinter);
      try
        Preview.ShowModal;
      finally
        Preview.Free;
      end;
    finally
      Lines.Free;
    end;
  except
    on E: Exception do
    begin
      FBearbeitenFrame.VerbergeFortschritt;
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.Einzelpersonen1Click(Sender: TObject);
begin
  PersonenlisteAusfuehren(plaEinzelpersonen, [], '');
end;

procedure TAHNHauptfenster.DoppelteEintrge1Click(Sender: TObject);
var
  Dialog: TForm35;
  Optionen: TPersonenlistenOptionen;
  Filter: string;
begin
  if (FViewModel = nil) or (FBearbeitenFrame = nil) then Exit;
  ActivateTab(FTabs[1]);
  GlobalVar_02535B68 := 0;
  GlobalVar_02535B6C := 0;
  GlobalVar_02535B70 := 0;
  GlobalVar_02535B74 := 0;
  GlobalVar_02535B78 := 0;
  GlobalVar_02535B7C := 0;
  GlobalVar_02535B80 := 0;
  GlobalVar_02535B84 := 0;
  GlobalVar_02535B88 := 0;
  GlobalVar_02535B8C := 0;
  GlobalVar_02535B90 := 0;
  GlobalVar_02535B98 := '';
  Dialog := TForm35.Create(Self);
  try
    Dialog.ShowModal;
  finally
    Dialog.Free;
  end;
  if GlobalVar_02535B90 <= 0 then Exit;
  Optionen := [];
  if GlobalVar_02535B68 = 1 then Include(Optionen, ploGeburtsjahr);
  if GlobalVar_02535B6C = 1 then Include(Optionen, ploGeburtsort);
  if GlobalVar_02535B70 = 1 then Include(Optionen, ploTaufjahr);
  if GlobalVar_02535B74 = 1 then Include(Optionen, ploTaufort);
  if GlobalVar_02535B78 = 1 then Include(Optionen, ploSterbejahr);
  if GlobalVar_02535B7C = 1 then Include(Optionen, ploSterbeort);
  if GlobalVar_02535B80 = 1 then Include(Optionen, ploBestattungsjahr);
  if GlobalVar_02535B84 = 1 then Include(Optionen, ploBestattungsort);
  if GlobalVar_02535B88 = 1 then Include(Optionen, ploBeruf);
  if GlobalVar_02535B8C = 1 then Include(Optionen, ploIDNR);
  Filter := GlobalVar_02535B98;
  PersonenlisteAusfuehren(plaMehrfachEintraege, Optionen, Filter);
end;

procedure TAHNHauptfenster.EntferneDatenschutzMarker;
var
  MarkerPosition: Integer;
begin
  if Pos(PrivacyCaptionMarker, Caption) = 0 then Exit;
  MarkerPosition := Pos(PrivacyCaptionSuffixMarker, Caption);
  if MarkerPosition > 0 then
    Caption := Copy(Caption, 1, MarkerPosition - 1)
  else
    Caption := '';
end;

procedure TAHNHauptfenster.ResetFilterAnzeige;
begin
  if ID1 <> nil then ID1.Checked := False;
  if Name1 <> nil then Name1.Checked := False;
  if Hausname1 <> nil then Hausname1.Checked := False;
  EntferneDatenschutzMarker;
  PrivacyModeState.SetPrivacyBirthYearLimit(0);
  if FBearbeitenFrame <> nil then
  begin
    if FBearbeitenFrame.dbtNummer <> nil then
      FBearbeitenFrame.dbtNummer.Color := clSilver;
    if FBearbeitenFrame.grdListe <> nil then
      FBearbeitenFrame.grdListe.Visible := False;
  end;
end;

procedure TAHNHauptfenster.FilterAusFuehren;
begin
  if FViewModel = nil then Exit;
  if (FPageControl <> nil) and FPageControl.Visible then
    ActivateTab(FTabs[1]);
  ResetFilterAnzeige;
  FViewModel.FilterAus;
  { Die Referenz entfernt hier dynamische Druckeintraege aus dem Datei-Menue;
    solche dynamischen Eintraege gibt es im Port nicht. }
  RefreshMenu;
end;

procedure TAHNHauptfenster.aus1Click(Sender: TObject);
begin
  FilterAusFuehren;
end;

procedure TAHNHauptfenster.DatenschutzEin(const AJahr: Integer);
begin
  if (FViewModel = nil) or (AJahr <= 0) then Exit;
  FViewModel.SetzeDatenschutz(AJahr);
  if FBearbeitenFrame <> nil then
  begin
    if FBearbeitenFrame.dbtNummer <> nil then
      FBearbeitenFrame.dbtNummer.Color := clYellow;
  end;
  if Pos(PrivacyCaptionMarker, Caption) = 0 then
    Caption := Caption + PrivacyCaptionPrefix + IntToStr(AJahr) +
      PrivacyCaptionSuffix;
  RefreshMenu;
end;

procedure TAHNHauptfenster.Datenschutzein1Click(Sender: TObject);
var
  JahrText: string;
  Jahr: Integer;
begin
  if (FViewModel = nil) or not FMenuAnzeige.MandantOffen then Exit;
  FilterAusFuehren;
  ActivateTab(FTabs[1]);
  JahrText := InputBox('Datenschutz', 'Geburtsjahr maximal', '');
  if Trim(JahrText) = '' then Exit;
  Jahr := StrToIntDef(Trim(JahrText), 0);
  if Jahr <= 0 then Exit;
  try
    DatenschutzEin(Jahr);
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.Datenschutzaus1Click(Sender: TObject);
begin
  if FViewModel = nil then Exit;
  FilterAusFuehren;
end;

procedure TAHNHauptfenster.OrtslistenDrucken(AArt: TOrtslistenArt;
  const AName: string);
var
  Port: IAHW52OrtslistenDruckPort;
  Dienst: TOrtslistenDruckDienst;
  DruckVM: TOrtslistenDruckViewModel;
  Ergebnis: TOrtslistenDruckErgebnis;
  Preview: TDruckvorschauForm;
  Lines: TStringList;
begin
  if (FViewModel = nil) or not FMenuAnzeige.MandantOffen then Exit;
  Port := TAHW52OrtslistenDruckPort.Create(Self);
  Dienst := nil;
  DruckVM := nil;
  try
    try
      Dienst := TOrtslistenDruckDienst.Create(Port);
      DruckVM := TOrtslistenDruckViewModel.Create(Dienst);
      Ergebnis := DruckVM.Druckbefehl(AArt, AName);
      if Ergebnis = oldeVorschauVorbereitet then
      begin
        Lines := TStringList.Create;
        try
          Lines.Assign(Port.Lines);
          if Lines.Count = 0 then Lines.Add('Keine Einträge.');
          Preview := TDruckvorschauForm.CreatePreview(Self, Port.Title,
            CreateAHW52ListenVorschauSeiten(Port.Title, '', Lines),
            TFpPdfReportWriter.Create, CreateAHW52ReportPrinter);
          try
            Preview.ShowModal;
          finally
            Preview.Free;
          end;
        finally
          Lines.Free;
        end;
      end;
      RefreshMenu;
    except
      on E: Exception do
      begin
        MessageDlg(E.Message, mtError, [mbOK], 0);
        RefreshMenu;
      end;
    end;
  finally
    DruckVM.Free;
    Dienst.Free;
    Port := nil;
  end;
end;

procedure TAHNHauptfenster.allePersonen2Click(Sender: TObject);
begin
  OrtslistenDrucken(olaOrteFuerAllePersonen, '');
end;

procedure TAHNHauptfenster.Probandenname1Click(Sender: TObject);
var
  PersonName: string;
begin
  PersonName := '';
  if FViewModel <> nil then PersonName := FViewModel.LetzterKontext.Name;
  OrtslistenDrucken(olaOrteFuerName, PersonName);
end;

procedure TAHNHauptfenster.ID1Click(Sender: TObject);
var
  s: string;
  gefunden: Boolean;
begin
  if (FViewModel = nil) or not FMenuAnzeige.MandantOffen then Exit;
  ActivateTab(FTabs[1]);
  s := InputBox('Filter', 'ID-Nr.', '');
  if Trim(s) = '' then Exit;
  try
    gefunden := FViewModel.SuchePersonFuerFilter(pfaID, s);
    if not gefunden then
    begin
      ShowMessage('Filterkriterium ID="' + s + '" nicht gefunden.');
      Exit;
    end;
    FilterAusFuehren;
    ID1.Checked := True;
    FViewModel.SetzePersonenfilter(pfaID, s);
    if FBearbeitenFrame <> nil then
      FBearbeitenFrame.dbtNummer.Color := clRed;
    RefreshMenu;
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.Name1Click(Sender: TObject);
var
  s: string;
  gefunden: Boolean;
begin
  if (FViewModel = nil) or not FMenuAnzeige.MandantOffen then Exit;
  ActivateTab(FTabs[1]);
  s := InputBox('Filter', 'Name ', '');
  if Trim(s) = '' then Exit;
  try
    gefunden := FViewModel.SuchePersonFuerFilter(pfaName, s);
    if not gefunden then
    begin
      ShowMessage('Filterkriterium Name = "' + s + '" nicht gefunden.');
      Exit;
    end;
    FilterAusFuehren;
    Name1.Checked := True;
    FViewModel.SetzePersonenfilter(pfaName, s);
    if FBearbeitenFrame <> nil then
      FBearbeitenFrame.dbtNummer.Color := clRed;
    RefreshMenu;
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.Hausname1Click(Sender: TObject);
var
  s: string;
  gefunden: Boolean;
begin
  if (FViewModel = nil) or not FMenuAnzeige.MandantOffen then Exit;
  ActivateTab(FTabs[1]);
  s := InputBox('Filter', 'Hofname ', '');
  if Trim(s) = '' then Exit;
  try
    gefunden := FViewModel.SuchePersonFuerFilter(pfaHausname, s);
    if not gefunden then
    begin
      ShowMessage('Filterkriterium Hofname = "' + s + '" nicht gefunden.');
      Exit;
    end;
    FilterAusFuehren;
    Hausname1.Checked := True;
    FViewModel.SetzePersonenfilter(pfaHausname, s);
    if FBearbeitenFrame <> nil then
      FBearbeitenFrame.dbtNummer.Color := clRed;
    RefreshMenu;
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

function TAHNHauptfenster.ZeigeBeziehungsPerson(ANummer: Integer;
  const AName, AVornamen: string): Integer;
begin
  if FBearbeitenFrame = nil then Exit(0);
  Result := FBearbeitenFrame.FuegeBeziehungszeileHinzu(ANummer, AName,
    AVornamen);
end;

procedure TAHNHauptfenster.NichtverknpfteBeziehungen1Click(Sender: TObject);
var
  personennummer, anzahl: Integer;
  Liste: TBeziehungsListeViewModel;
begin
  if (FViewModel = nil) or (FBearbeitenFrame = nil) or
     not FMenuAnzeige.MandantOffen then Exit;
  FilterAusFuehren;
  try
    personennummer := FViewModel.BereiteNichtverknuepfteBeziehungenVor;
    FViewModel.PositionierePersonenFuerBeziehungssuche;
    FBearbeitenFrame.VerwerfeListenSprungdaten;
    FBearbeitenFrame.grdListe.RowCount := 1;
    FBearbeitenFrame.grdListe.Cells[1, 0] := 'nicht verknüpfte Beziehungen';
    Liste := TBeziehungsListeViewModel.Create(@ZeigeBeziehungsPerson);
    try
      FViewModel.SucheNichtverknuepfteBeziehungen(personennummer,
        @Liste.EmpfangePerson);
      anzahl := Liste.Anzahl;
    finally
      Liste.Free;
    end;
    FViewModel.StellePersonNachBeziehungssucheWieder(personennummer);
    if anzahl = 0 then
      ShowMessage('Alle Beziehungen sind verknüpft.')
    else
      FBearbeitenFrame.grdListe.Visible := True;
    ActivateTab(FTabs[1]);
    RefreshMenu;
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

function TAHNHauptfenster.BildHinzufuegen(
  const ADatei: string): TAHW52PictureWriteResult;
begin
  Result := Default(TAHW52PictureWriteResult);
  if (FViewModel = nil) or (FActiveModule = nil) then
  begin
    Result.Message := 'Es ist kein Mandant geöffnet.';
    Exit;
  end;
  try
    Result := FViewModel.FuegeBildHinzu(ADatei);
    if Result.Success then
    begin
      if FBearbeitenFrame <> nil then FBearbeitenFrame.RefreshPersonPicture;
      if FBilderGalerieFrame <> nil then
        FBilderGalerieFrame.RefreshPersonPictures;
    end;
  finally
    RefreshMenu;
  end;
end;

function TAHNHauptfenster.BildEntfernen: TAHW52PictureWriteResult;
var
  Slot: Integer;
begin
  Result := Default(TAHW52PictureWriteResult);
  if (FViewModel = nil) or (FActiveModule = nil) then
  begin
    Result.Message := 'Es ist kein Mandant geöffnet.';
    Exit;
  end;
  if FBearbeitenFrame = nil then
  begin
    Result.Message := 'Die Bildansicht ist nicht verfügbar.';
    Exit;
  end;
  Slot := FBearbeitenFrame.SelectedPictureSlot;
  if Slot <= 0 then
  begin
    Result.Message := 'Kein Bild ausgewählt.';
    Exit;
  end;
  try
    Result := FViewModel.EntferneBild(Slot);
    if Result.Success then
    begin
      FBearbeitenFrame.RefreshPersonPicture;
      if FBilderGalerieFrame <> nil then
        FBilderGalerieFrame.RefreshPersonPictures;
    end;
  finally
    RefreshMenu;
  end;
end;

procedure TAHNHauptfenster.Einfgen1Click(Sender: TObject);
var
  Dialog: TOpenDialog;
  Result: TAHW52PictureWriteResult;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  Dialog := TOpenDialog.Create(Self);
  try
    Dialog.Title := 'Bild auswählen';
    Dialog.Filter := 'Bilder (*.jpg, *.jpeg, *.bmp)|*.jpg;*.jpeg;*.bmp|' +
      'JPEG (*.jpg, *.jpeg)|*.jpg;*.jpeg|Bitmap (*.bmp)|*.bmp';
    Dialog.Options := [ofFileMustExist, ofEnableSizing];
    if not Dialog.Execute then Exit;
    try
      Result := BildHinzufuegen(Dialog.FileName);
    except
      on E: Exception do
      begin
        MessageDlg(E.Message, mtError, [mbOK], 0);
        Exit;
      end;
    end;
    if not Result.Success then
      MessageDlg(Result.Message, mtError, [mbOK], 0);
  finally
    Dialog.Free;
  end;
end;

procedure TAHNHauptfenster.Entfernen1Click(Sender: TObject);
var
  Result: TAHW52PictureWriteResult;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  try
    Result := BildEntfernen;
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      Exit;
    end;
  end;
  if not Result.Success then
    MessageDlg(Result.Message, mtError, [mbOK], 0);
end;

function TAHNHauptfenster.BildKonvertieren(
  const ADatei: string): TAHW52PictureWriteResult;
begin
  Result := Default(TAHW52PictureWriteResult);
  if (FViewModel = nil) or (FActiveModule = nil) then
  begin
    Result.Message := 'Es ist kein Mandant geöffnet.';
    Exit;
  end;
  try
    Result := FViewModel.KonvertiereBild(ADatei);
    if Result.Success then
    begin
      if FBearbeitenFrame <> nil then FBearbeitenFrame.RefreshPersonPicture;
      if FBilderGalerieFrame <> nil then
        FBilderGalerieFrame.RefreshPersonPictures;
    end;
  finally
    RefreshMenu;
  end;
end;

function TAHNHauptfenster.AlleBilderEntfernen(
  const AArchivOrdner: string): TAHW52PictureBatchResult;
begin
  Result := Default(TAHW52PictureBatchResult);
  if (FViewModel = nil) or (FActiveModule = nil) then
  begin
    Result.Message := 'Es ist kein Mandant geöffnet.';
    Exit;
  end;
  try
    Result := FViewModel.EntferneAlleBilder(AArchivOrdner);
    if Result.ProcessedCount > 0 then
    begin
      if FBearbeitenFrame <> nil then FBearbeitenFrame.RefreshPersonPicture;
      if FBilderGalerieFrame <> nil then
        FBilderGalerieFrame.RefreshPersonPictures;
    end;
  finally
    RefreshMenu;
  end;
end;

function TAHNHauptfenster.BilderUebernehmen(
  const AQuellOrdner: string): TAHW52PictureBatchResult;
begin
  Result := Default(TAHW52PictureBatchResult);
  if (FViewModel = nil) or (FActiveModule = nil) then
  begin
    Result.Message := 'Es ist kein Mandant geöffnet.';
    Exit;
  end;
  try
    Result := FViewModel.UebernehmeBilder(AQuellOrdner);
    if Result.ProcessedCount > 0 then
    begin
      if FBearbeitenFrame <> nil then FBearbeitenFrame.RefreshPersonPicture;
      if FBilderGalerieFrame <> nil then
        FBilderGalerieFrame.RefreshPersonPictures;
    end;
  finally
    RefreshMenu;
  end;
end;

procedure TAHNHauptfenster.Bmpjpg1Click(Sender: TObject);
var
  Dialog: TOpenDialog;
  Ergebnis: TAHW52PictureWriteResult;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  Dialog := TOpenDialog.Create(Self);
  try
    Dialog.Title := 'BMP in JPEG umwandeln';
    Dialog.Filter := 'Bitmap (*.bmp)|*.bmp';
    Dialog.Options := [ofFileMustExist, ofEnableSizing];
    if not Dialog.Execute then Exit;
    try
      Ergebnis := BildKonvertieren(Dialog.FileName);
    except
      on E: Exception do
      begin
        MessageDlg(E.Message, mtError, [mbOK], 0);
        Exit;
      end;
    end;
    if not Ergebnis.Success then
      MessageDlg(Ergebnis.Message, mtError, [mbOK], 0);
  finally
    Dialog.Free;
  end;
end;

procedure TAHNHauptfenster.AlleBilderentfernen1Click(Sender: TObject);
var
  Pruefung: TAHW52BilderPruefung;
  Ordnername: string;
  Ergebnis: TAHW52PictureBatchResult;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  Pruefung := FViewModel.PruefeBilder;
  if not Pruefung.OrdnerBildVorhanden then
  begin
    MessageDlg('Keine Bilder vorhanden.', mtInformation, [mbOK], 0);
    Exit;
  end;
  Ordnername := 'Neuer Ordner für bisherige Bilder';
  if not InputQuery('', 'Ordner-Name', Ordnername) then Exit;
  Ordnername := Trim(Ordnername);
  if Ordnername = '' then Exit;
  if MessageDlg('Alle Bilder wirklich in den Ordner "' + Ordnername +
    '" verschieben?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  try
    Ergebnis := AlleBilderEntfernen(Ordnername);
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      Exit;
    end;
  end;
  if Ergebnis.Message <> '' then
  begin
    if Ergebnis.Success then
      MessageDlg(Ergebnis.Message, mtInformation, [mbOK], 0)
    else
      MessageDlg(Ergebnis.Message, mtError, [mbOK], 0);
  end;
end;

procedure TAHNHauptfenster.Bernehmen1Click(Sender: TObject);
var
  Dialog: TOpenDialog;
  Quellordner: string;
  Ergebnis: TAHW52PictureBatchResult;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  Dialog := TOpenDialog.Create(Self);
  try
    Dialog.Title := 'Bilder übernehmen';
    Dialog.Filter := 'Bilder übernehmen|*.bmp;*.jpg';
    Dialog.Options := [ofFileMustExist, ofEnableSizing];
    if not Dialog.Execute then Exit;
    Quellordner := ExtractFileDir(Dialog.FileName);
    if MessageDlg(string('Bilder aus "') + Quellordner + string('" übernehmen?'),
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
    try
      Ergebnis := BilderUebernehmen(Quellordner);
    except
      on E: Exception do
      begin
        MessageDlg(E.Message, mtError, [mbOK], 0);
        Exit;
      end;
    end;
    if Ergebnis.Message <> '' then
    begin
      if Ergebnis.Success then
        MessageDlg(Ergebnis.Message, mtInformation, [mbOK], 0)
      else
        MessageDlg(Ergebnis.Message, mtError, [mbOK], 0);
    end;
  finally
    Dialog.Free;
  end;
end;

procedure TAHNHauptfenster.HilfeClick(Sender: TObject);
begin
  MessageDlg('Bitte die beiliegende Datei "Handbuch.pdf" benutzen',
    mtInformation, [mbOK], 0);
end;

procedure TAHNHauptfenster.FensterTitelAendernClick(Sender: TObject);
const
  MaxFenstertitelLaenge = 50;
var
  Value: string;
begin
  Value := Copy(Caption, 1, MaxFenstertitelLaenge);
  if not InputQuery('Fenstertitel', 'Neuer Fenstertitel: ', Value) then Exit;
  ApplyWindowTitle(Copy(Value, 1, MaxFenstertitelLaenge));
end;

procedure TAHNHauptfenster.ProgrammInfoClick(Sender: TObject);
var
  Dialog: TForm9;
begin
  Dialog := TForm9.Create(Self);
  try
    Dialog.DatabaseDirectory := ActiveDirectory;
    Dialog.ShowModal;
  finally
    Dialog.Free;
  end;
end;

constructor TAHNHauptfenster.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  FViewModel := TAHW52HauptfensterViewModel.Create;
  FSelectionLink := TMenuSelectionLink.Create;
  BuildInterface;
  OnShow := @HauptfensterShow;
  UpdateTenantDisplay;
end;

destructor TAHNHauptfenster.Destroy;
begin
  AHW52ProfilLog('Hauptfenster.Destroy start');
  TabellenLeerlaufBeenden;
  CloseTenant;
  AHW52ProfilLog('Hauptfenster.Destroy after CloseTenant');
  FreeAndNil(FSelectionLink);
  FreeAndNil(FViewModel);
  AHW52ProfilLog('Hauptfenster.Destroy before inherited');
  inherited Destroy;
  AHW52ProfilLog('Hauptfenster.Destroy done');
end;

function TAHNHauptfenster.GetTab(AIndex: Integer): TTabSheet;
begin
  if (AIndex >= 0) and (AIndex < FTabCount) then
    Result := FTabs[AIndex]
  else
    Result := nil;
end;

function TAHNHauptfenster.TabForDigit(AKey: Word): TTabSheet;
begin
  case AKey of
    Ord('1'): Result := FTabs[0];
    Ord('2'): Result := FTabs[1];
    Ord('3'): Result := FTabs[2];
    Ord('4'): Result := FTabs[3];
    Ord('5'): Result := FTabs[4];
    Ord('6'): Result := FTabs[5];
    Ord('7'): Result := FTabs[6];
    Ord('8'): Result := FTabs[7];
  else
    Result := nil;
  end;
end;

procedure TAHNHauptfenster.ActivateTab(ATab: TTabSheet);
begin
  if (ATab = nil) or (FPageControl = nil) or not FPageControl.Visible or
    not FPageControl.Enabled or not ATab.Enabled or not ATab.TabVisible or
    (ATab.PageControl <> FPageControl) or
    (FPageControl.ActivePage = ATab) then
    Exit;
  FPageControl.ActivePage := ATab;
end;

procedure TAHNHauptfenster.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  Tab: TTabSheet;
begin
  if (Key = VK_ESCAPE) and (FPersonenReferenzEdit <> nil) and
     not FPersonenReferenzNeuanlage then
  begin
    Key := 0;
    PersonenReferenzAbbrechen;
    Exit;
  end;
  if Shift <> [ssAlt] then Exit;
  Tab := TabForDigit(Key);
  if Tab = nil then Exit;
  Key := 0;
  ActivateTab(Tab);
end;

procedure TAHNHauptfenster.FormShortCut(var Msg: TLMKey;
  var Handled: Boolean);
var
  Key: Word;
begin
  if Handled or (Msg.CharCode = 0) then Exit;
  Key := Msg.CharCode;
  FormKeyDown(Self, Key, KeyDataToShiftState(Msg.KeyData));
  if Key = 0 then
  begin
    Msg.CharCode := 0;
    Handled := True;
  end;
end;

procedure TAHNHauptfenster.NameListClick(Sender: TObject);
var
  Form: TForm28;
begin
  if (FActiveSession = nil) or (FActiveModule = nil) then Exit;
  Form := TForm28.Create(Self);
  try
    Form.SetViewModel(CreateAHW52NameListViewModel(
      CreateAHW52ConfiguredNameListRepository(FActiveSession)));
    Form.ShowModal;
  finally
    Form.Free;
  end;
end;

procedure TAHNHauptfenster.SourceListClick(Sender: TObject);
var
  Form: TForm29;
begin
  if (FActiveSession = nil) or (FActiveModule = nil) then Exit;
  Form := TForm29.Create(Self);
  try
    Form.SetViewModel(CreateAHW52SourceListViewModel(
      CreateAHW52ConfiguredSourceListRepository(FActiveSession)));
    Form.ShowModal;
  finally
    Form.Free;
  end;
end;

procedure TAHNHauptfenster.ProfessionListClick(Sender: TObject);
var
  Form: TAHW52DerivedListForm;
begin
  if (FActiveSession = nil) or (FActiveModule = nil) then Exit;
  Form := TAHW52DerivedListForm.Create(Self);
  try
    Form.Caption := 'Berufsliste';
    Form.SetViewModel(CreateAHW52DerivedListViewModel(
      CreateAHW52ConfiguredDerivedListRepository(FActiveSession,
        dlProfession)));
    Form.ShowModal;
  finally
    Form.Free;
  end;
end;

procedure TAHNHauptfenster.HouseNameListClick(Sender: TObject);
var
  Form: TAHW52DerivedListForm;
begin
  if (FActiveSession = nil) or (FActiveModule = nil) then Exit;
  Form := TAHW52DerivedListForm.Create(Self);
  try
    Form.Caption := 'Hofnamenliste';
    Form.SetViewModel(CreateAHW52DerivedListViewModel(
      CreateAHW52ConfiguredDerivedListRepository(FActiveSession,
        dlHouseName)));
    Form.ShowModal;
  finally
    Form.Free;
  end;
end;

procedure TAHNHauptfenster.OrtsAenderungGespeichert(Sender: TObject);
var
  Module: TDataModule2;
  Source: TDataSource;
  Number: LongInt;
begin
  Module := FActiveModule;
  if (Module = nil) or (FActiveSession = nil) then Exit;
  try
    Source := Module.OpenConfiguredPersonSelection;
    if (Source = nil) or not Module.IsConfiguredPersonSelection(Source) then
      Exit;
    Number := 0;
    if (Source.DataSet <> nil) and Source.DataSet.Active and
       not Source.DataSet.IsEmpty and
       (Source.DataSet.FindField('Nummer') <> nil) then
      Number := Source.DataSet.FieldByName('Nummer').AsInteger;
    if Number > 0 then
      Module.RefreshConfiguredPersonSelection(Source, Number)
    else
      Module.ReloadConfiguredPersonSelection(Source);
    RefreshMenu;
  except
    on E: Exception do ;
  end;
end;

procedure TAHNHauptfenster.OrtsAbbruch(Sender: TObject);
begin
  if FPageControl <> nil then ActivateTab(FTabs[1]);
end;

procedure TAHNHauptfenster.OrtsDatei1Click(Sender: TObject);
var
  Form: TForm14;
begin
  if (FActiveSession = nil) or (FActiveModule = nil) then Exit;
  Form := TForm14.Create(Self);
  try
    Form.SetViewModel(CreateAHW52OrtslisteViewModel(
      CreateAHW52ConfiguredOrtslisteRepository(FActiveSession),
      FMenuAnzeige.PersonNummer));
    Form.OnGespeichert := @OrtsAenderungGespeichert;
    Form.OnAbbruch := @OrtsAbbruch;
    Form.ShowModal;
  finally
    Form.Free;
  end;
end;

procedure TAHNHauptfenster.VetternClick(Sender: TObject);
begin
  if (FActiveModule = nil) or (FBearbeitenFrame = nil) then Exit;
  ActivateTab(FTabs[1]);
  FBearbeitenFrame.ShowRelativesList(True);
end;

procedure TAHNHauptfenster.BasenClick(Sender: TObject);
begin
  if (FActiveModule = nil) or (FBearbeitenFrame = nil) then Exit;
  ActivateTab(FTabs[1]);
  FBearbeitenFrame.ShowRelativesList(False);
end;

procedure TAHNHauptfenster.Verwandtschaft1Click(Sender: TObject);
var
  Current: LongInt;
  Person: TVerwandtschaftAnzeigePerson;
begin
  if (FViewModel = nil) or (FActiveModule = nil) or
     (FRelatedPersonSelectionFrame = nil) or
     (FRelatedPersonSelectionTab = nil) then Exit;
  Current := FViewModel.AktuellePersonNummer;
  if not FViewModel.LeseVerwandtschaftAnzeigePerson(Current, Person) then Exit;
  FRelatedPersonSelectionFrame.SetzeTitel(staVerwandt,
    UmlautObercase(Person.Name), Person.Vornamen, '', '', False);
  FRelatedPersonSelectionTab.TabVisible := True;
  if FPageControl <> nil then
    FPageControl.ActivePage := FRelatedPersonSelectionTab;
  AHNGrafikoptionen.gModus := 'Verw';
  FRelatedPersonSelectionFrame.FokussiereSuchtreffer;
  SuchdialogOeffnen;
end;

procedure TAHNHauptfenster.SuchdialogOeffnen;
begin
  OeffneSuchdialog;
  if FRelatedPersonSelectionFrame <> nil then
    FRelatedPersonSelectionFrame.FokussiereSuchtreffer;
end;

procedure TAHNHauptfenster.OeffneSuchdialog;
var
  Form: TForm3;
begin
  if FActiveModule = nil then Exit;
  Form := TForm3.Create(Self);
  try
    Form.BindeDaten(FActiveModule);
    Form.ShowModal;
  finally
    Form.Free;
  end;
end;

procedure TAHNHauptfenster.SuchfilterOeffnen;
begin
  SuchdialogOeffnen;
end;

procedure TAHNHauptfenster.SucheAbbrechen;
begin
  if AHNGrafikoptionen.gModus = 'Verw' then
    AHNGrafikoptionen.gModus := '';
  if FRelatedPersonSelectionTab <> nil then
    FRelatedPersonSelectionTab.TabVisible := False;
  if (FPageControl <> nil) and FPageControl.Visible and
     (FTabs[1] <> nil) then
    FPageControl.ActivePage := FTabs[1];
  RefreshMenu;
end;

procedure TAHNHauptfenster.SuchtrefferAuswaehlen;
var
  Number: LongInt;
  DataSet: TDataSet;
  Field: TField;
begin
  if (FRelatedPersonSelectionFrame = nil) or
     (FRelatedPersonSelectionFrame.dscSuche = nil) then Exit;
  if AHNGrafikoptionen.gModus = 'Verw' then
  begin
    DataSet := FRelatedPersonSelectionFrame.dscSuche.DataSet;
    if (DataSet = nil) or not DataSet.Active or DataSet.IsEmpty then Exit;
    Field := DataSet.FindField('Nummer');
    if (Field = nil) or Field.IsNull then Exit;
    Number := Field.AsLargeInt;
    if Number > 0 then
      VerwandtschaftPruefen(Number);
  end;
end;

function TAHNHauptfenster.VerwandtschaftPruefen(
  ANummer: Integer): Boolean;
var
  Current: LongInt;
  Person, ZielPerson: TVerwandtschaftAnzeigePerson;
  s, s2: string;
begin
  Result := False;
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  FilterAusFuehren;
  if FRelatedPersonSelectionTab <> nil then
    FRelatedPersonSelectionTab.TabVisible := False;
  AHNGrafikoptionen.gModus := '';
  Current := FViewModel.AktuellePersonNummer;
  if not FViewModel.LeseVerwandtschaftAnzeigePerson(Current, Person) then Exit;
  s := FormatiereVerwandtschaftsperson(Person);
  if ANummer = 0 then Exit;
  if not FViewModel.LeseVerwandtschaftAnzeigePerson(ANummer, ZielPerson) then
  begin
    ZeigeVerwandtschaftsMeldung('Datensatz-Nummer nicht vorhanden');
    Exit;
  end;
  if ANummer = Current then
  begin
    ZeigeVerwandtschaftsMeldung('Die beiden Personen sind identisch.');
    Exit;
  end;
  if FViewModel.VerwandtschaftspersonenAnzahl >= 2 then
  begin
    Screen.Cursor := crHourGlass;
    try
      Result := FViewModel.SindBlutsverwandte(Current, ANummer);
    finally
      Screen.Cursor := crDefault;
    end;
  end
  else
    ZeigeVerwandtschaftsMeldung('Keine Daten verfügbar.');
  s2 := FormatiereVerwandtschaftsperson(ZielPerson);
  if Result then
    ZeigeVerwandtschaftsMeldung(s + ' und ' + #13#10 + s2 + #13#10 +
      'sind blutsverwandt.')
  else
    ZeigeVerwandtschaftsMeldung(s + ' und ' + #13#10 + s2 + #13#10 +
      'sind nicht blutsverwandt.');
end;

procedure TAHNHauptfenster.ZeigeVerwandtschaftsMeldung(const AText: string);
begin
  ShowMessage(AText);
end;

procedure TAHNHauptfenster.FOKODateieditieren1Click(Sender: TObject);
var
  Form: TForm21;
  Repository: IAHW52FokoEditorRepository;
begin
  if (FActiveSession = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  try
    Repository := CreateAHW52ConfiguredFokoEditorRepository(FActiveSession);
    Form := TForm21.Create(Self);
    try
      Form.SetRepository(Repository);
      if Form.EintraegeAnzahl > 1 then
        ZeigeFokoBearbeiten(Form)
      else
        ZeigeFokoHinweis('Nichts zum Editieren gefunden.');
    finally
      Form.Free;
    end;
  except
    on E: Exception do
      MessageDlg(E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TAHNHauptfenster.ZeigeFokoBearbeiten(AForm: TForm21);
begin
  AForm.ShowModal;
end;

procedure TAHNHauptfenster.ZeigeFokoHinweis(const AText: string);
begin
  ShowMessage(AText);
end;

procedure TAHNHauptfenster.PartnersucheAusfuehren(const AName,
  AVorname: string);
var
  Current: LongInt;
  Row, Col: Integer;
begin
  if (FViewModel = nil) or (FActiveModule = nil) or
     (FBearbeitenFrame = nil) then Exit;
  ActivateTab(FTabs[1]);
  Current := FViewModel.AktuellePersonNummer;
  FBearbeitenFrame.VerwerfeListenSprungdaten;
  for Row := 0 to FBearbeitenFrame.grdListe.RowCount - 1 do
    for Col := 0 to FBearbeitenFrame.grdListe.ColCount - 1 do
      FBearbeitenFrame.grdListe.Cells[Col, Row] := '';
  FBearbeitenFrame.grdListe.RowCount := 1;
  FViewModel.BereitePartnersucheVor;
  FBearbeitenFrame.grdListe.Cells[1, 0] :=
    '"' + AVorname + ' ' + AName + '"';
  FBearbeitenFrame.grdListe.RowCount := 2;
  FViewModel.DurchlaufePartnersuche(AName, AVorname,
    @ZeigePartnerSuchtreffer, @PartnersucheMann, @PartnersucheVorname);
  if (Trim(AName) <> '') and (Trim(AVorname) <> '') then
    FBearbeitenFrame.grdListe.Show;
  if Trim(FBearbeitenFrame.grdListe.Cells[2, 1]) = '' then
    FBearbeitenFrame.grdListe.Cells[2, 1] := 'nichts gefunden';
  FViewModel.SchliessePartnersucheAb(Current);
  RefreshMenu;
end;

procedure TAHNHauptfenster.Partnersuche1Click(Sender: TObject);
var
  SuchName, Vorname: string;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  SuchName := '';
  Vorname := '';
  if not InputQuery('Partner suchen', 'Heiratsname der Frau', SuchName) then Exit;
  if not InputQuery('Partner suchen', 'Vorname der Frau', Vorname) then Exit;
  try
    PartnersucheAusfuehren(SuchName, Vorname);
  except
    on E: Exception do
    begin
      MessageDlg(E.Message, mtError, [mbOK], 0);
      RefreshMenu;
    end;
  end;
end;

procedure TAHNHauptfenster.ZeigePartnerSuchtreffer(
  const ADaten: TPartnersucheDaten);
var
  Zeile: TVerwandtenRasterzeile;
  Reihe: Integer;
begin
  if FBearbeitenFrame = nil then Exit;
  Zeile := TAnzeigeViewModel.PartnersucheZeile(ADaten);
  Reihe := FBearbeitenFrame.grdListe.RowCount;
  FBearbeitenFrame.grdListe.RowCount := Reihe + 1;
  FBearbeitenFrame.grdListe.Cells[0, Reihe] := Zeile.Spalte[0];
  FBearbeitenFrame.SetzeListenSprungnummer(Reihe, Zeile.Nummer);
  FBearbeitenFrame.grdListe.Cells[1, Reihe] := Zeile.Spalte[1];
  if Zeile.Spalte[2] <> '' then
    FBearbeitenFrame.grdListe.Cells[2, Reihe] := Zeile.Spalte[2];
  FBearbeitenFrame.grdListe.Cells[3, Reihe] := Zeile.Spalte[3];
end;

procedure TAHNHauptfenster.ZeigeGlobaleSucheErgebnisse(
  const AOrtFilter: string);
var
  Ergebnisse: TGlobaleSucheErgebnisse;
  I, Row, Col, Zeile: Integer;
begin
  if (FViewModel = nil) or (FActiveModule = nil) or
     (FBearbeitenFrame = nil) then Exit;
  FViewModel.LeseGlobaleSuchergebnisse(Ergebnisse);
  if Length(Ergebnisse) = 0 then Exit;
  FBearbeitenFrame.VerwerfeListenSprungdaten;
  for Row := 0 to FBearbeitenFrame.grdListe.RowCount - 1 do
    for Col := 0 to FBearbeitenFrame.grdListe.ColCount - 1 do
      FBearbeitenFrame.grdListe.Cells[Col, Row] := '';
  Zeile := 2;
  FBearbeitenFrame.grdListe.RowCount := Zeile + 1;
  if Trim(AOrtFilter) <> '' then
    FBearbeitenFrame.grdListe.Cells[1, 0] := 'Ort = ' + AOrtFilter
  else
    FBearbeitenFrame.grdListe.Cells[1, 0] := 'Globale Suche';
  for I := 0 to High(Ergebnisse) do
    if Ergebnisse[I].Nummer > 0 then
    begin
      FBearbeitenFrame.grdListe.Cells[0, Zeile] :=
        IntToStr(Ergebnisse[I].Nummer);
      FBearbeitenFrame.SetzeListenSprungnummer(Zeile,
        Ergebnisse[I].Nummer);
      FBearbeitenFrame.grdListe.Cells[1, Zeile] := Ergebnisse[I].Name;
      if Trim(Ergebnisse[I].Gebjahr) <> '' then
      begin
        if Pos('*', Ergebnisse[I].Gebtag) > 0 then
          FBearbeitenFrame.grdListe.Cells[2, Zeile] :=
            '* ' + Ergebnisse[I].Gebjahr
        else if Pos('~', Ergebnisse[I].Gebtag) > 0 then
          FBearbeitenFrame.grdListe.Cells[2, Zeile] :=
            '~ ' + Ergebnisse[I].Gebjahr;
      end;
      if Trim(Ergebnisse[I].Hjahr) <> '' then
        FBearbeitenFrame.grdListe.Cells[3, Zeile] :=
          Trim(Copy(Ergebnisse[I].Htag, 1, 3)) + Ergebnisse[I].Hjahr
      else if Trim(Ergebnisse[I].Stjahr) <> '' then
      begin
        if Pos('+', Ergebnisse[I].Sttag) > 0 then
          FBearbeitenFrame.grdListe.Cells[3, Zeile] :=
            '+ ' + Ergebnisse[I].Stjahr
        else if Pos('#', Ergebnisse[I].Sttag) > 0 then
          FBearbeitenFrame.grdListe.Cells[3, Zeile] :=
            '# ' + Ergebnisse[I].Stjahr;
      end;
      Inc(Zeile);
      FBearbeitenFrame.grdListe.RowCount := Zeile + 1;
    end;
  FBearbeitenFrame.grdListe.Visible := True;
  FBearbeitenFrame.grdListe.HelpContext := 22;
  RefreshMenu;
end;

function TAHNHauptfenster.GlobaleSucheAusfuehren(
  const AAuftrag: TGlobaleSucheAuftrag;
  const AOrtFilter: string): Integer;
begin
  Result := 0;
  if (FViewModel = nil) or (FActiveModule = nil) or
     (FBearbeitenFrame = nil) then Exit;
  ActivateTab(FTabs[1]);
  Result := FViewModel.FuehreGlobaleSucheAus(AAuftrag);
  if Result > 0 then
    ZeigeGlobaleSucheErgebnisse(AOrtFilter);
end;

procedure TAHNHauptfenster.GlobaleSucheAbgeschlossen(Sender: TObject;
  const AOrtFilter: string);
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  if FViewModel.GlobaleSuchergebnisseAnzahl > 0 then
    ZeigeGlobaleSucheErgebnisse(AOrtFilter);
end;

procedure TAHNHauptfenster.GlobaleSuche1Click(Sender: TObject);
var
  Form: TForm18;
  VM: IAHW52GlobaleSucheViewModel;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  FilterAusFuehren;
  if FViewModel.PersonenlistenAnzahl <= 1 then
  begin
    MessageDlg('Keine Daten verfügbar.', mtInformation, [mbOK], 0);
    Exit;
  end;
  Form := TForm18.Create(Self);
  VM := nil;
  try
    VM := TAHW52GlobaleSucheViewModel.Create(FViewModel);
    Form.SetViewModel(VM);
    Form.OnSucheAbgeschlossen := @GlobaleSucheAbgeschlossen;
    Form.ShowModal;
  except
    on E: Exception do
      MessageDlg(E.Message, mtError, [mbOK], 0);
  end;
  Form.Free;
  VM := nil;
  RefreshMenu;
end;

procedure TAHNHauptfenster.Anzeigen1Click(Sender: TObject);
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  if FBearbeitenFrame <> nil then
    FBearbeitenFrame.grdListe.Show;
end;

procedure TAHNHauptfenster.GlobaleSucheDrucken;
var
  Port: IGlobaleSucheDruckPort;
  Dienst: TGlobaleSucheDruckDienst;
  DruckVM: TGlobaleSucheDruckViewModel;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  Port := TAHW52GlobaleSucheDruckPort.Create(Self);
  Dienst := nil;
  DruckVM := nil;
  try
    try
      Dienst := TGlobaleSucheDruckDienst.Create(Port);
      DruckVM := TGlobaleSucheDruckViewModel.Create(Dienst);
      DruckVM.Druckbefehl;
    except
      on E: Exception do
        MessageDlg(E.Message, mtError, [mbOK], 0);
    end;
  finally
    DruckVM.Free;
    Dienst.Free;
    Port := nil;
  end;
end;

procedure TAHNHauptfenster.Drucken1Click(Sender: TObject);
begin
  GlobaleSucheDrucken;
end;

function TAHNHauptfenster.FrageDruckereinstellung: Boolean;
var
  Dialog: TPrinterSetupDialog;
begin
  Dialog := TPrinterSetupDialog.Create(Self);
  try
    Result := Dialog.Execute;
  finally
    Dialog.Free;
  end;
end;

function TAHNHauptfenster.ErzeugeBildschirmScreenshot: TBitmap;
var
  Breite, Hoehe: Integer;
begin
  Breite := ClientWidth;
  Hoehe := ClientHeight;
  if Breite < 1 then Breite := 1;
  if Hoehe < 1 then Hoehe := 1;
  Result := TBitmap.Create;
  try
    Result.SetSize(Breite, Hoehe);
    Result.Canvas.Brush.Color := Color;
    Result.Canvas.FillRect(Rect(0, 0, Breite, Hoehe));
    PaintTo(Result.Canvas, 0, 0);
  except
    Result.Free;
    raise;
  end;
end;

procedure TAHNHauptfenster.DruckeBildschirmSeiten(
  const APages: IReportPageSource);
begin
  PrintReportPagesDirect('Bildschirm drucken', APages);
end;

procedure TAHNHauptfenster.Druckereinstellung1Click(Sender: TObject);
begin
  if (FPageControl <> nil) and FPageControl.Visible then
    ActivateTab(FTabs[1]);
  FrageDruckereinstellung;
end;

procedure TAHNHauptfenster.Bildschirmdrucken1Click(Sender: TObject);
var
  Bitmap: TBitmap;
  Seiten: IReportPageSource;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  if (FPageControl <> nil) and FPageControl.Visible then
    ActivateTab(FTabs[1]);
  if not FrageDruckereinstellung then Exit;
  Bitmap := ErzeugeBildschirmScreenshot;
  try
    Seiten := CreateAHW52ScreenshotSeiten('Bildschirm drucken', Bitmap);
    try
      try
        DruckeBildschirmSeiten(Seiten);
      except
        on E: Exception do
          MessageDlg(E.Message, mtError, [mbOK], 0);
      end;
    finally
      Seiten := nil;
    end;
  finally
    Bitmap.Free;
  end;
end;

procedure TAHNHauptfenster.ZeigeAdressenfortschritt(ANummer: Integer);
begin
  if FBearbeitenFrame <> nil then
  begin
    FBearbeitenFrame.lblWert18.Caption := IntToStr(ANummer);
    FBearbeitenFrame.lblWert18.Refresh;
  end;
end;

function TAHNHauptfenster.AdressendateiSchreiben(const ADateiname: string;
  AJahr: Integer): Integer;
var
  Jahr: Integer;
begin
  Result := 0;
  if (FViewModel = nil) or (FActiveModule = nil) or
     (Trim(ADateiname) = '') then Exit;
  if AJahr < 0 then
    Jahr := PrivacyModeState.GetPrivacyBirthYearLimit
  else
    Jahr := AJahr;
  if FBearbeitenFrame <> nil then
  begin
    if (Jahr > 1) and (FBearbeitenFrame.dbtNummer <> nil) then
      FBearbeitenFrame.dbtNummer.Color := clYellow;
    FBearbeitenFrame.ZeigeFortschritt;
    FBearbeitenFrame.lblWert19.Caption := IEAdressenSchreiben;
    FBearbeitenFrame.lblWert19.Refresh;
  end;
  Screen.Cursor := crHourGlass;
  try
    Result := FViewModel.SchreibeAdressenExport(ADateiname, Jahr,
      @ZeigeAdressenfortschritt);
  finally
    Screen.Cursor := crDefault;
    if FBearbeitenFrame <> nil then
    begin
      FBearbeitenFrame.lblWert18.Visible := False;
      FBearbeitenFrame.lblWert19.Visible := False;
    end;
  end;
end;

procedure TAHNHauptfenster.Adressendateischreiben1Click(Sender: TObject);
var
  Dialog: TSaveDialog;
  Dateiname: string;
  Jahr, Anzahl: Integer;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  ActivateTab(FTabs[1]);
  if FViewModel.PersonenlistenAnzahl < 2 then
  begin
    MessageDlg('Keine Daten verfügbar.', mtInformation, [mbOK], 0);
    Exit;
  end;
  Jahr := PrivacyModeState.GetPrivacyBirthYearLimit;
  FilterAusFuehren;
  Dialog := TSaveDialog.Create(Self);
  try
    Dialog.DefaultExt := 'txt';
    Dialog.Filter := IETextDateifilter;
    if not Dialog.Execute then Exit;
    Dateiname := Dialog.FileName;
    if Dateiname = '' then Exit;
    if Pos('.txt', Dateiname) = 0 then
      Dateiname := Dateiname + '.txt';
    try
      Anzahl := AdressendateiSchreiben(Dateiname, Jahr);
      ShowMessage(IntToStr(Anzahl) + IEAdressenGeschrieben + #13#10 +
        IEAdressenNurLebende);
    except
      on E: Exception do
        MessageDlg(E.Message, mtError, [mbOK], 0);
    end;
  finally
    Dialog.Free;
    RefreshMenu;
  end;
end;

function TAHNHauptfenster.GedcomExportieren(const ADatei: string;
  const AOptionen: TAHW52GedcomExportOptionen;
  out AFehler: string): Boolean;
begin
  AFehler := '';
  if (FActiveModule = nil) or not FMenuAnzeige.MandantOffen then
  begin
    AFehler := 'Es ist kein Mandant geoeffnet.';
    Exit(False);
  end;
  Result := SchreibeKonfigurierteGedcomDatei(FActiveModule, ADatei,
    AOptionen, AFehler);
end;

procedure TAHNHauptfenster.GedcomDateischreiben1Click(Sender: TObject);
var
  Hinweis, Eingabe, Dateiname, Fehler: string;
  UmfangForm: TForm26;
  ParameterForm: TOKBottomDlg1;
  Dialog: TSaveDialog;
  Optionen: TAHW52GedcomExportOptionen;
  Generationen: Integer;
begin
  if (FActiveModule = nil) or not FMenuAnzeige.MandantOffen then Exit;
  try
    ActivateTab(FTabs[1]);
    Hinweis := FActiveModule.GedcomNamensHinweis('/');
    if Hinweis <> '' then
      ShowMessage(Hinweis);
    Optionen := Default(TAHW52GedcomExportOptionen);
    UmfangForm := TForm26.Create(Self);
    try
      if UmfangForm.ShowModal <> mrOk then Exit;
      Optionen.Umfang := UmfangForm.Umfang;
    finally
      UmfangForm.Free;
    end;
    if Optionen.Umfang in [gguVorfahren, gguNachfahren] then
    begin
      Optionen.Proband := FActiveModule.AktuellePersonNummer;
      if Optionen.Proband <= 0 then
      begin
        MessageDlg('Keine Person ausgewaehlt.', mtInformation, [mbOK], 0);
        Exit;
      end;
      Eingabe := '1';
      if not InputQuery('Gedcom schreiben', 'Wieviele Generationen ? ',
        Eingabe) then Exit;
      Generationen := StrToIntDef(Trim(Eingabe), 0);
      if Generationen <= 0 then Exit;
      Optionen.Generationen := Generationen;
    end;
    Dialog := TSaveDialog.Create(Self);
    try
      Dialog.DefaultExt := 'ged';
      Dialog.Filter := 'Gedcom-Dateien (*.ged)|*.ged';
      Dialog.Options := Dialog.Options + [ofOverwritePrompt];
      if not Dialog.Execute then Exit;
      Dateiname := Dialog.FileName;
      if Trim(Dateiname) = '' then Exit;
    finally
      Dialog.Free;
    end;
    ParameterForm := TOKBottomDlg1.Create(Self);
    try
      if ParameterForm.ShowModal <> mrOk then Exit;
      Optionen.Absender := ParameterForm.Absender;
      Optionen.Utf8 := ParameterForm.Utf8;
      Optionen.TexteAusschliessen := ParameterForm.TexteAusschliessen;
    finally
      ParameterForm.Free;
    end;
    if GedcomExportieren(Dateiname, Optionen, Fehler) then
      ShowMessage('Gedcom-Datei geschrieben.')
    else
      MessageDlg(Fehler, mtError, [mbOK], 0);
  except
    on E: Exception do
      MessageDlg(E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TAHNHauptfenster.GregorianischerKalender1Click(Sender: TObject);
var
  Kalender: TForm6;
begin
  Kalender := TForm6.Create(Self);
  try
    Kalender.ViewModel := TGregorianCalendarViewModel.Create;
    Kalender.ShowModal;
  finally
    Kalender.Free;
  end;
end;

procedure TAHNHauptfenster.FrzRevolutionskalender1Click(Sender: TObject);
var
  Kalender: TForm7;
begin
  Kalender := TForm7.Create(Self);
  try
    Kalender.ShowModal;
  finally
    Kalender.Free;
  end;
end;

procedure TAHNHauptfenster.Osterberechnung1Click(Sender: TObject);
var
  Dialog: TForm10;
begin
  Dialog := TForm10.Create(Self);
  try
    Dialog.ShowModal;
  finally
    Dialog.Free;
  end;
end;

procedure TAHNHauptfenster.ChristlicheNamenstage1Click(Sender: TObject);
var
  Dialog: TAHW52NameDaysForm;
begin
  Dialog := TAHW52NameDaysForm.Create(Self);
  try
    Dialog.SetSource(CreateAHW52NameDaySource);
    Dialog.ShowModal;
  finally
    Dialog.Free;
  end;
end;

procedure TAHNHauptfenster.ExitClick(Sender: TObject);
begin
  Close;
end;

procedure TAHNHauptfenster.BindFrames(ASource: TDataSource;
  AModule: TDataModule2);
var
  Data: IGenealogyDataModule;
  ListSource: TDataSource;
  T: QWord;
begin
  T := GetTickCount64;
  AHW52ProfilLog('    BindFrames start');
  Data := CreateGenealogyDataModuleAdapter(AModule);
  ListSource := AModule.OpenConfiguredPersonList;
  AHW52ProfilMark('    BindFrames: OpenConfiguredPersonList', T);
  FAuswahlFrame.BindIndependentSelection(ListSource, @AuswahlPersonOeffnen);
  if FRelatedPersonSelectionFrame <> nil then
    FRelatedPersonSelectionFrame.BindeDaten(ListSource.DataSet);
  AHW52ProfilMark('    BindFrames: Auswahl.BindIndependentSelection', T);
  FDetailsFrame.BindReadOnlySelection(ASource);
  AHW52ProfilMark('    BindFrames: Details.BindReadOnlySelection', T);
  FBearbeitenFrame.BindReadOnlyChildren(ASource, AModule);
  AHW52ProfilMark('    BindFrames: Bearbeiten.BindReadOnlyChildren', T);
  FBearbeitenFrame.SetContextMenus(mnuVerbindungeinf252gen,
    mnuKindeinf252gen, mnuVatereinf252gen, mnuMuttereinf252gen);
  FTextFrame.BindReadOnlySelection(ASource, AModule);
  FAdresseFrame.BindReadOnlySelection(ASource, AModule);
  FAuswahlFrame.BindPersonNumberSearch(AModule);
  FDetailsFrame.BindParentNavigation(AModule);
  AHW52ProfilMark('    BindFrames: Text/Adresse/Suche/Navigation', T);
  FBilderGalerieFrame.BindReadOnlySelection(ASource, AModule);
  FBilderGalerieFrame.SetPicturesViewModel(CreateAHW52PicturesViewModel(
    CreatePictureRepositoryFromDataModule(Data)));
  AHW52ProfilMark('    BindFrames: BilderGalerie', T);
  FGeschwisterFrame.BindReadOnlySelection(ASource, AModule);
  AHW52ProfilMark('    BindFrames: Geschwister', T);
  FEheFrame.BindSelection(ASource, FRelationshipDataSource,
    CreateAHW52ConfiguredRelationshipsViewModel(ASource, AModule,
      FRelationshipDataSource));
  AHW52ProfilMark('    BindFrames: Ehe', T);
  FDetailsFrame.SetGenealogyDataModule(Data);
  FBearbeitenFrame.SetGenealogyDataModule(Data);
  FDetailsFrame.SetEditNameAction(@EditSelectedPersonName);
  FAuswahlFrame.IndicateReadOnlyDetailsConnected;
  AHW52ProfilMark('    BindFrames: Details/Bearbeiten DataModule', T);
  FViewModel.SetDataModule(Data);
  AHW52ProfilMark('    BindFrames: ViewModel.SetDataModule', T);
  FMenuSelectionSource := ASource;
  FSelectionLink.OnChange := @SelectionChanged;
  FSelectionLink.DataSource := ASource;
  ResetFilterAnzeige;
  RefreshMenu;
  AHW52ProfilMark('    BindFrames: SelectionLink/RefreshMenu', T);
end;

procedure TAHNHauptfenster.UnbindFrames;
begin
  AHW52ProfilLog('UnbindFrames start');
  FPersonenReferenzEdit := nil;
  FPersonenReferenzBasis := 0;
  FPersonenReferenzRueckkehrTab := nil;
  FPersonenReferenzNeuanlage := False;
  if FSelectionLink <> nil then
  begin
    FSelectionLink.OnChange := nil;
    FSelectionLink.DataSource := nil;
  end;
  FMenuSelectionSource := nil;
  if FRelatedPersonSelectionFrame <> nil then
    FRelatedPersonSelectionFrame.BindeDaten(nil);
  if FRelatedPersonSelectionTab <> nil then
  begin
    FRelatedPersonSelectionTab.TabVisible := False;
    if (FPageControl <> nil) and
       (FPageControl.ActivePage = FRelatedPersonSelectionTab) then
      FPageControl.ActivePage := FTabs[1];
  end;
  if AHNGrafikoptionen.gModus = 'Verw' then
    AHNGrafikoptionen.gModus := '';
  if (FDetailsFrame <> nil) and FDetailsFrame.PersonenEntwurfAktiv then
    FDetailsFrame.BeendePersonenEntwurf(False);
  if FAuswahlFrame <> nil then FAuswahlFrame.UnbindReadOnlySelection;
  if FDetailsFrame <> nil then
  begin
    FDetailsFrame.SetEditNameAction(nil);
    FDetailsFrame.SetGenealogyDataModule(nil);
    FDetailsFrame.BindReadOnlySelection(nil);
  end;
  if FBearbeitenFrame <> nil then
  begin
    FBearbeitenFrame.SetContextMenus(nil, nil, nil, nil);
    FBearbeitenFrame.SetGenealogyDataModule(nil);
    FBearbeitenFrame.BindReadOnlyChildren(nil, nil);
  end;
  if FTextFrame <> nil then FTextFrame.BindReadOnlySelection(nil, nil);
  if FAdresseFrame <> nil then FAdresseFrame.BindReadOnlySelection(nil, nil);
  if FBilderGalerieFrame <> nil then
  begin
    FBilderGalerieFrame.BindReadOnlySelection(nil, nil);
    FBilderGalerieFrame.SetPicturesViewModel(nil);
  end;
  if FGeschwisterFrame <> nil then
    FGeschwisterFrame.BindReadOnlySelection(nil, nil);
  if FEheFrame <> nil then FEheFrame.BindSelection(nil, nil, nil);
  FRelationshipDataSource := nil;
  ResetFilterAnzeige;
  if FViewModel <> nil then
    FViewModel.SetDataModule(nil);
  RefreshMenu;
  AHW52ProfilLog('UnbindFrames done');
end;

procedure TAHNHauptfenster.ApplyWindowTitle(const ATitle: string);
begin
  Caption := ATitle;
  Application.Title := ATitle;
end;

procedure TAHNHauptfenster.UpdateTenantDisplay;
begin
  if FActiveModule = nil then
  begin
    ApplyWindowTitle(AHW52DefaultCaption);
    FTenantLabel.Caption := 'Kein Mandant geöffnet.';
    FPageControl.Visible := False;
    FCloseItem.Enabled := False;
    FNameListItem.Enabled := False;
    FSourceListItem.Enabled := False;
    FProfessionItem.Enabled := False;
    FHouseNameItem.Enabled := False;
    if FOrtsDateiItem <> nil then FOrtsDateiItem.Enabled := False;
    if FVetternItem <> nil then FVetternItem.Enabled := False;
    if FBasenItem <> nil then FBasenItem.Enabled := False;
    if Grafikalt1 <> nil then Grafikalt1.Enabled := False;
    if Grafik1 <> nil then Grafik1.Enabled := False;
    if GrafikFaecher <> nil then GrafikFaecher.Enabled := False;
    if GrafikI1 <> nil then GrafikI1.Enabled := False;
    if Grafikneu1 <> nil then Grafikneu1.Enabled := False;
    if GedcomDateischreiben1 <> nil then
      GedcomDateischreiben1.Enabled := False;
    if Listenaktualisieren1 <> nil then
      Listenaktualisieren1.Enabled := False;
  end
  else
  begin
    ApplyWindowTitle(ReadTenantCaption(ActiveDirectory, AHW52DefaultCaption));
    if FActiveModule.IsConfiguredTenantWritable then
      FTenantLabel.Caption := 'Mandant: ' + ActiveDirectory + ' (bearbeitbar)'
    else
      FTenantLabel.Caption := 'Mandant: ' + ActiveDirectory + ' (nur Lesen)';
    FPageControl.Visible := True;
    FCloseItem.Enabled := True;
    FNameListItem.Enabled := True;
    FSourceListItem.Enabled := True;
    FProfessionItem.Enabled := True;
    FHouseNameItem.Enabled := True;
    if FOrtsDateiItem <> nil then FOrtsDateiItem.Enabled := True;
    if FVetternItem <> nil then FVetternItem.Enabled := True;
    if FBasenItem <> nil then FBasenItem.Enabled := True;
    if Grafikalt1 <> nil then Grafikalt1.Enabled := True;
    if Grafik1 <> nil then Grafik1.Enabled := True;
    if GrafikFaecher <> nil then GrafikFaecher.Enabled := True;
    if GrafikI1 <> nil then GrafikI1.Enabled := True;
    if Grafikneu1 <> nil then Grafikneu1.Enabled := True;
    if GedcomDateischreiben1 <> nil then
      GedcomDateischreiben1.Enabled := True;
    if Listenaktualisieren1 <> nil then
      Listenaktualisieren1.Enabled := True;
  end;
  RefreshMenu;
end;

function TAHNHauptfenster.ActiveDirectory: string;
begin
  if (FActiveSession = nil) or (FActiveModule = nil) or
    (FActiveSession.ActiveModule <> FActiveModule) then
    Exit('');
  Result := FActiveSession.ActiveDirectory;
end;

procedure TAHNHauptfenster.SwitchTenant(const Directory: string);
var
  CandidateSession, OldSession: IConfiguredTenantSession;
  CandidateModule, OldModule: TDataModule2;
  CandidateWriter, OldWriter: IAHW52PersonNameWriter;
  Source: TDataSource;
  T: QWord;
begin
  T := GetTickCount64;
  AHW52ProfilLog('SwitchTenant start');
  if Trim(Directory) = '' then
    raise EInvalidOperation.Create(
      'Für den Mandantenwechsel ist ein Verzeichnis erforderlich.');
  CandidateSession := PrepareConfiguredTenantSession(Application, Directory);
  AHW52ProfilMark('SwitchTenant: PrepareConfiguredTenantSession', T);
  CandidateModule := CandidateSession.ActiveModule;
  CandidateWriter := CreatePersonNameWriter(CandidateSession);
  OldSession := nil;
  OldModule := nil;
  OldWriter := nil;
  try
    if (FActiveModule <> nil) and (FActiveModule <> CandidateModule) then
    begin
      OldSession := FActiveSession;
      OldModule := FActiveModule;
      OldWriter := FPersonNameWriter;
      DetachTenant;
    end;
    Source := CandidateModule.OpenConfiguredPersonSelection;
    AHW52ProfilMark('SwitchTenant: OpenConfiguredPersonSelection', T);
    try
      BindFrames(Source, CandidateModule);
      AHW52ProfilMark('SwitchTenant: BindFrames', T);
    except
      UnbindFrames;
      if OldSession <> nil then
      begin
        Source := OldModule.OpenConfiguredPersonSelection;
        BindFrames(Source, OldModule);
        FActiveSession := OldSession;
        FActiveModule := OldModule;
        if FActiveModule <> nil then FActiveModule.FreeNotification(Self);
        FPersonNameWriter := OldWriter;
        OldWriter := nil;
        OldSession := nil;
        OldModule := nil;
        UpdateTenantDisplay;
      end;
      CandidateWriter := nil;
      CandidateSession := nil;
      if CandidateModule <> nil then FreeAndNil(CandidateModule);
      raise;
    end;
    FActiveSession := CandidateSession;
    FActiveModule := CandidateModule;
    if FActiveModule <> nil then FActiveModule.FreeNotification(Self);
    FPersonNameWriter := CandidateWriter;
    CandidateWriter := nil;
    CandidateSession := nil;
    CandidateModule := nil;
    OldWriter := nil;
    OldSession := nil;
    if OldModule <> nil then FreeAndNil(OldModule);
    UpdateTenantDisplay;
    AHW52ProfilMark('SwitchTenant: UpdateTenantDisplay', T);
  except
    CandidateWriter := nil;
    CandidateSession := nil;
    if (CandidateModule <> nil) and (CandidateModule <> FActiveModule) then
      FreeAndNil(CandidateModule);
    raise;
  end;
  if OldModule <> nil then
    FreeAndNil(OldModule);
end;

procedure TAHNHauptfenster.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FActiveModule) then
    FActiveModule := nil;
end;

procedure TAHNHauptfenster.DetachTenant;
begin
  AHW52ProfilLog('DetachTenant start');
  UnbindFrames;
  AHW52ProfilLog('DetachTenant after UnbindFrames');
  FPersonNameWriter := nil;
  if FActiveModule <> nil then FActiveModule.RemoveFreeNotification(Self);
  FActiveModule := nil;
  FActiveSession := nil;
  UpdateTenantDisplay;
  AHW52ProfilLog('DetachTenant done');
end;

procedure TAHNHauptfenster.CloseTenant;
var
  OldModule: TDataModule2;
begin
  AHW52ProfilLog('CloseTenant start');
  if (FActiveModule = nil) and (FActiveSession = nil) then Exit;
  OldModule := FActiveModule;
  DetachTenant;
  if OldModule <> nil then FreeAndNil(OldModule);
  AHW52ProfilLog('CloseTenant done');
end;

function ConfiguredPersonText(AField: TField): string;
var
  I: SizeInt;
begin
  if not (AField is TStringField) then
    raise EPersonNameWrite.Create('Das Personenfeld ist kein Textfeld.');
  if AField.IsNull then Exit('');
  if TStringField(AField).CodePage = CP_UTF8 then
    Exit(AField.AsUTF8String);
  Result := AField.AsString;
  for I := 1 to Length(Result) do
    if Ord(Result[I]) > 127 then
      raise EPersonNameWrite.Create('Die Zeichenkodierung ist nicht verfügbar.');
end;

procedure TAHNHauptfenster.SaveSelectedPersonName(ANumber: LongInt;
  const AExpectedName, AExpectedGiven, AName, AGiven: string);
var
  Module: TDataModule2;
  Source: TDataSource;
begin
  Module := FActiveModule;
  if (FActiveSession = nil) or (Module = nil) then
    raise EPersonNameWrite.Create('Der Mandant ist nicht mehr verfügbar.');
  Source := Module.OpenConfiguredPersonSelection;
  if (Source = nil) or not Module.IsConfiguredPersonSelection(Source) or
    Source.DataSet.IsEmpty or
    (Source.DataSet.FieldByName('Nummer').AsInteger <> ANumber) then
    raise EPersonNameWrite.Create('Die Personenauswahl ist nicht mehr verfügbar.');
  if not Module.CanWriteConfiguredPerson then
    raise EPersonNameWrite.Create('Der Mandant ist schreibgeschützt.');
  if FPersonNameWriter = nil then
    raise EPersonNameWrite.Create('Die Namensänderung ist nicht verfügbar.');
  FPersonNameWriter.Save(ANumber, AExpectedName, AExpectedGiven, AName, AGiven);
  try
    Module.RefreshConfiguredPersonSelection(Source, ANumber);
  except
    on E: Exception do
      raise EPersonNameWrite.CreateFmt(
        'Der Name wurde gespeichert, aber die Anzeige konnte nicht aktualisiert werden: %s',
        [E.Message]);
  end;
end;

procedure TAHNHauptfenster.EditSelectedPersonName(Sender: TObject);
var
  Module: TDataModule2;
  Data: TDataSet;
  Number: LongInt;
  OriginalName, OriginalGiven, NewName, NewGiven: string;
begin
  try
    Module := FActiveModule;
    if Module = nil then
      raise EPersonNameWrite.Create('Kein Mandant geöffnet.');
    Data := Module.OpenConfiguredPersonSelection.DataSet;
    if (Data = nil) or not Data.Active or Data.IsEmpty then
      raise EPersonNameWrite.Create('Keine Person ausgewählt.');
    Number := Data.FieldByName('Nummer').AsInteger;
    OriginalName := ConfiguredPersonText(Data.FieldByName('Name'));
    OriginalGiven := ConfiguredPersonText(Data.FieldByName('Vornamen'));
    NewName := OriginalName;
    NewGiven := OriginalGiven;
    if not InputQuery('Namen ändern', 'Name:', NewName) then Exit;
    if not InputQuery('Namen ändern', 'Vornamen:', NewGiven) then Exit;
    if (NewName = OriginalName) and (NewGiven = OriginalGiven) then Exit;
    SaveSelectedPersonName(Number, OriginalName, OriginalGiven, NewName, NewGiven);
  except
    on E: Exception do
      MessageDlg(string('Namensänderung: ') + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TAHNHauptfenster.HauptfensterShow(Sender: TObject);
begin
  TabellenLeerlaufStarten;
end;

procedure TAHNHauptfenster.TabellenLeerlaufStarten(
  AAuchOhneAutomatik: Boolean = False);
begin
  if FTabellenLeerlauf <> nil then Exit;
  if not TabellenLeerlaufAktiv and not AAuchOhneAutomatik then Exit;
  FTabellenLeerlauf := TTabellenLeerlauf.Create(
    TabellenLeerlaufZeitMs, TabellenLeerlaufMinimiertMs);
  FTabellenLeerlauf.Starte(Cardinal(GetTickCount64));
  if Application <> nil then
    Application.AddOnUserInputHandler(@AnwendungsBenutzereingabe);
  if not TabellenLeerlaufAktiv then Exit;
  FLeerlaufTimer := TTimer.Create(Self);
  FLeerlaufTimer.Interval := 1000;
  FLeerlaufTimer.OnTimer := @LeerlaufTimerTick;
  FLeerlaufTimer.Enabled := True;
end;

procedure TAHNHauptfenster.TabellenLeerlaufBeenden;
begin
  if FLeerlaufTimer <> nil then
  begin
    FLeerlaufTimer.Enabled := False;
    FLeerlaufTimer.OnTimer := nil;
    FreeAndNil(FLeerlaufTimer);
  end;
  if FTabellenLeerlauf <> nil then
  begin
    if Application <> nil then
      Application.RemoveOnUserInputHandler(@AnwendungsBenutzereingabe);
    FreeAndNil(FTabellenLeerlauf);
  end;
  EntsperreFensterFuerLeerlauf;
end;

procedure TAHNHauptfenster.TabellenLeerlaufAktivitaet;
begin
  if FTabellenLeerlauf = nil then Exit;
  FTabellenLeerlauf.BenutzerAktivitaet(Cardinal(GetTickCount64));
  if FTabellenLeerlauf.Geschlossen then
    TabellenLeerlaufOeffnen;
end;

function TAHNHauptfenster.TabellenLeerlaufDarfSchliessen: Boolean;
var
  I: Integer;
begin
  Result := False;
  if (Application = nil) or (FViewModel = nil) or (FActiveModule = nil) or
     (Screen = nil) then Exit;
  if not Visible then Exit;
  if Application.ModalLevel > 0 then Exit;
  if Screen.Cursor <> crDefault then Exit;
  for I := 0 to Screen.FormCount - 1 do
    if (Screen.Forms[I] <> Self) and Screen.Forms[I].Visible then Exit;
  Result := True;
end;

procedure TAHNHauptfenster.TabellenLeerlaufOeffnen;
begin
  if (FTabellenLeerlauf = nil) or not FTabellenLeerlauf.Geschlossen then Exit;
  try
    if (FViewModel = nil) or FViewModel.OeffneTabellenLeerlauf then
      FTabellenLeerlauf.AlsOffenMarkieren;
  finally
    EntsperreFensterFuerLeerlauf;
  end;
end;

procedure TAHNHauptfenster.LeerlaufTimerTick(Sender: TObject);
var
  Jetzt: Cardinal;
  Beschaeftigt: Boolean;
begin
  if (FTabellenLeerlauf = nil) or FTabellenLeerlauf.Geschlossen then Exit;
  if not Visible then Exit;
  Jetzt := Cardinal(GetTickCount64);
  Beschaeftigt := ProgrammarbeitAktiv or (Screen.Cursor <> crDefault);
  if not FTabellenLeerlauf.SollSchliessen(Jetzt, WindowState = wsMinimized,
    Beschaeftigt, LetzteProgrammarbeit) then Exit;
  if not TabellenLeerlaufDarfSchliessen then Exit;
  if not SperreFensterFuerLeerlauf then Exit;
  FLeerlaufGesperrt := True;
  if (FViewModel <> nil) and FViewModel.SchliesseTabellenLeerlauf then
    FTabellenLeerlauf.AlsGeschlossenMarkieren
  else
    EntsperreFensterFuerLeerlauf;
end;

procedure TAHNHauptfenster.AnwendungsBenutzereingabe(Sender: TObject;
  Msg: Cardinal);
begin
  if Sender = nil then ;
  if Msg = 0 then ;
  TabellenLeerlaufAktivitaet;
end;

function TAHNHauptfenster.SperreFensterFuerLeerlauf: Boolean;
begin
  Result := False;
  if Handle = 0 then Exit;
  {$IFDEF MSWINDOWS}
  Result := LockWindowUpdate(Handle);
  {$ELSE}
  Result := True;
  {$ENDIF}
end;

procedure TAHNHauptfenster.EntsperreFensterFuerLeerlauf;
begin
  if not FLeerlaufGesperrt then Exit;
  {$IFDEF MSWINDOWS}
  LockWindowUpdate(0);
  {$ENDIF}
  FLeerlaufGesperrt := False;
end;

procedure TAHNHauptfenster.ZeigeRuhemodusHinweis(const AText: string);
begin
  ShowMessage(AText);
end;

procedure TAHNHauptfenster.MinimiereAnwendung;
begin
  if Application <> nil then
    Application.Minimize;
end;

procedure TAHNHauptfenster.RuhemodusAusfuehren;
begin
  if (FViewModel = nil) or (FActiveModule = nil) then Exit;
  if FTabellenLeerlauf = nil then
    TabellenLeerlaufStarten(True);
  if FViewModel.TabellenLeerlaufGeschlossen then
  begin
    if FTabellenLeerlauf <> nil then
      FTabellenLeerlauf.AlsGeschlossenMarkieren;
    MinimiereAnwendung;
    Exit;
  end;
  if not TabellenLeerlaufDarfSchliessen then
  begin
    ZeigeRuhemodusHinweis('Ruhemodus ist zurzeit nicht möglich.');
    Exit;
  end;
  if not SperreFensterFuerLeerlauf then
  begin
    ZeigeRuhemodusHinweis('Ruhemodus konnte nicht gestartet werden.');
    Exit;
  end;
  FLeerlaufGesperrt := True;
  if not FViewModel.SchliesseTabellenLeerlauf then
  begin
    EntsperreFensterFuerLeerlauf;
    ZeigeRuhemodusHinweis('Ruhemodus nicht möglich: Bitte zuerst Eingaben ' +
      'speichern und geöffnete Dialoge schließen.');
    Exit;
  end;
  if FTabellenLeerlauf <> nil then
    FTabellenLeerlauf.AlsGeschlossenMarkieren;
  MinimiereAnwendung;
end;

procedure TAHNHauptfenster.Ruhemodus1Click(Sender: TObject);
begin
  RuhemodusAusfuehren;
end;

procedure TAHNHauptfenster.SwitchTenantClick(Sender: TObject);
var
  Dialog: TSelectDirectoryDialog;
begin
  Dialog := TSelectDirectoryDialog.Create(Self);
  try
    Dialog.Title := 'Mandant auswählen';
    if not Dialog.Execute then Exit;
    try
      SwitchTenant(Dialog.FileName);
    except
      on E: Exception do
        MessageDlg(string('Der Mandant konnte nicht geöffnet werden: ') +
          E.Message, mtError, [mbOK], 0);
    end;
  finally
    Dialog.Free;
  end;
end;

procedure TAHNHauptfenster.CloseTenantClick(Sender: TObject);
begin
  try
    CloseTenant;
  except
    on E: Exception do
      MessageDlg('Der Mandant konnte nicht geschlossen werden: ' + E.Message,
        mtError, [mbOK], 0);
  end;
end;

end.
