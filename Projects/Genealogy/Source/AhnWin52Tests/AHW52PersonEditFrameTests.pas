unit AHW52PersonEditFrameTests;

{$mode objfpc}{$H+}

interface

uses
  AHNBearbeiten, AHW52LegacySharedState, AHNListenFortschrittVertrag,
  AHNFamilienVerknuepfungVertrag, AHNPersonenDaten, AHNSicherungVertrag,
  Classes, Controls, DB, DBGrids, DBCtrls, ComCtrls, fpcunit, testregistry;

type
  TTestAHW52PersonEditFrame = class(TTestCase)
  private
    FHostActionCount: Integer;
    FLastAction: Integer;
    FLastSender: TObject;
    procedure RecordHostAction(Sender: TObject;
      Action: TPersonEditTabHostAction);
    procedure RecordSaveRequest(Sender: TObject);
  published
    procedure TestMainFormStreamsEditFrameAndRetainsBoundControls;
    procedure TestFrameForwardsOnlyHostOwnedActions;
    procedure TestGridEscapeAndExitBehaviorStaysInsideFrame;
    procedure TestEditTabShowFocusesPrimaryField;
    procedure TestConfiguredReadOnlyHostSuppressesLegacyActions;
    procedure TestUnparentedFocusRaisesExplicitError;
    procedure TestDBCheckBoxExitRefreshesDatasetThroughInterface;
    procedure TestDBCheckBoxExitRequiresInitializedInterface;
    procedure TestDBCheckBoxExitPropagatesRefreshErrors;
    procedure TestDataModuleAdapterDelegatesTable1;
    procedure TestDataModuleAdapterRefusesAmbientTransaction;
    procedure TestDataModuleAdapterRequiresConfiguredTransaction;
    procedure TestDataModuleAdapterRejectsMissingForm;
    procedure TestDataModuleAdapterRejectsDestroyedForm;
    procedure TestDataModuleAdapterCanBeReleasedBeforeForm;
    procedure TestRetainedAdapterRejectsOldDestroyedForm;
    procedure TestTemporaryDataModuleCanBeSubstituted;
    procedure TestTemporaryDataModuleRequiresInitialization;
    procedure TestDBEdit69ChangeResetsSharedStateWithoutHostDispatch;
    procedure TestViewModelRefreshesDerivedLists;
  end;

implementation

uses
  BufDataset, Forms, AHNDatenmodul, Grids, LCLType, SQLite3Conn, SQLDB, StdCtrls,
  SysUtils, AHW52PictureGalleryContracts, AHNTextHint,
  GenealogyDataModuleAccess,
  AHNPlausibilitaetsVertrag, AHNPersonenlisteVertrag,
  AHNGlobaleSucheVertrag, AHNAdressenVertrag, AHNVerwandtschaftsPruefung,
  AHNHauptfenster, AHW52HauptfensterViewModel, AHW52BufDataset;
type
  ERefreshTestFailure = class(Exception);

  TRecordingRefreshDataSet = class(TAHW52BufDataset)
  protected
    procedure InternalRefresh; override;
  public
    RefreshCount: Integer;
    RaiseOnRefresh: Boolean;
  end;

  TFakeGenealogyDataModule = class(TInterfacedObject, IGenealogyDataModule)
  private
    FTable1: TDataSet;
    function BeginnePersonenEntwurf(ABezugspersonNummer: Integer;
      ABeziehung: TNeuePersonBeziehung; const ABezugspersonGeschlecht: string;
      AVaterNummer, AMutterNummer: Integer): IPersonenEntwurf;
    function ReadMenuContext: TAHW52MenuContext;
    procedure SelectPersonNumber(ANumber: LongInt);
    procedure TrenneFamilienbeziehung(ABezug, AZiel: LongInt;
      AArt: TFamilienMenueArt);
    procedure VerbindeFamilienperson(ABezug, AZiel: LongInt;
      AArt: TFamilienVerknuepfung);
    procedure EntferneBiologischeEltern(ANummer: LongInt);
    procedure LoeschePerson(ANummer: LongInt);
    function PruefeKonfiguriertePlausibilitaet(
      AFortschritt: TPlausibilitaetsFortschritt;
      AZeile: TPlausibilitaetszeileEmpfaenger;
      const ARegeln: TPlausibilitaetsRegeln): Integer;
    function PersonenlistenAnzahl: Integer;
    function BereitePersonenlistenScanVor: Integer;
    procedure SchliessePersonenlistenScan(APersonenNummer: Integer);
    procedure ScannePersonenliste(APersonenlistenArt: TPersonenlistenArt;
      AOptionen: TPersonenlistenOptionen;
      const AFortschritt: IPersonenlistenFortschritt;
      AOptionenFormatieren: TPersonenlistenOptionenFormatieren;
      AEinzelpersonFormatieren: TEinzelpersonenFormatieren;
      const ADuplikate: IPersonenlistenDuplikatVerarbeitung;
      out ARasterZeilen: TPersonenlistenRaster);
    function BerichtZeilenAnzahl: Integer;
    procedure LeseBerichtZeilen(AValues: TStrings);
    function OrtslistenPersonenAnzahl: Integer;
    function SammleOrtsliste(const ANameOderOrt: string;
      AAllePersonen, AOrtsliste: Boolean): TStringList;
    procedure SchreibeOrtsliste(AOrte: TStrings);
    procedure SchreibeExcelExport(const ADateiname: string;
      AFortschritt: TListenFortschritt);
    procedure SchreibeSicherung(const ADateiname: string;
      AFortschritt: TListenFortschritt);
    procedure WiederherstellenAusSicherung(const ADateiname: string;
      AFortschritt: TListenFortschritt; AStatus: TSicherungsStatus);
    function SchliesseTabellenLeerlauf: Boolean;
    function OeffneTabellenLeerlauf: Boolean;
    function TabellenLeerlaufGeschlossen: Boolean;
    function BereiteIDAktualisierungVor: LongInt;
    procedure AktualisiereIDs(AAktion: TIDNummernAktion;
      AFortschritt: TListenFortschritt; ARegel: TIDNummernRegel);
    procedure StellePersonNachIDAktualisierungWieder(ANummer: LongInt);
    procedure OrdneEhenUndKinder(AFortschritt: TListenFortschritt;
      const ARegeln: TFamiliennummerierungsRegeln);
    function SuchePersonFuerFilter(AArt: TPersonenFilterArt;
      const AWert: string): Boolean;
    procedure SetzePersonenfilter(AArt: TPersonenFilterArt;
      const AWert: string);
    procedure FilterAus;
    procedure SetzeDatenschutzfilter(AJahr: Integer);
    function AktivePersonenfilterArt: TPersonenFilterArt;
    function AktivePersonenfilterWert: string;
    function SucheHausnamen(const AName: string): Boolean;
    procedure PositionierePerson(ANummer: Integer);
    procedure SetzeHausnamenfilter(const AName: string);
    function BereiteNichtverknuepfteBeziehungenVor: Integer;
    procedure PositionierePersonenFuerBeziehungssuche;
    procedure SucheNichtverknuepfteBeziehungen(var ANummer: Integer;
      APerson: TBeziehungsPersonEmpfaenger);
    procedure StellePersonNachBeziehungssucheWieder(ANummer: Integer);
    function AktuellePersonNummer: LongInt;
    procedure BereitePartnersucheVor;
    procedure DurchlaufePartnersuche(const AName, AVorname: string;
      AEmpfaenger: TPartnersucheEmpfaenger;
      AMannPruefen: TPartnersucheMannPruefen;
      AVornamePruefen: TPartnersucheVornamePruefen);
    procedure SchliessePartnersucheAb(ANummer: Integer);
    function LeseVerwandtschaftAnzeigePerson(ANummer: Integer;
      out APerson: TVerwandtschaftAnzeigePerson): Boolean;
    function VerwandtschaftspersonenAnzahl: Integer;
    function SindBlutsverwandte(AErste, AZweite: Integer): Boolean;
    function FuehreGlobaleSucheAus(
      const AAuftrag: TGlobaleSucheAuftrag): Integer;
    function GlobaleSuchergebnisseAnzahl: Integer;
    procedure LeseGlobaleSuchergebnisse(
      out AErgebnisse: TGlobaleSucheErgebnisse);
    function GlobaleSuchergebnisseDaten: TDataSet;
    procedure OeffneGlobaleSuchergebnisse;
    procedure SchreibeGlobaleSucheExport(const ADateiname: string);
    function SchreibeAdressenExport(const ADateiname: string; AJahr: Integer;
      AFortschritt: TAdressenExportFortschritt): Integer;
    procedure RenameVorname(const OldValue, NewValue: string);
    procedure MergeVorname(const OldValue, NewValue: string);
    procedure RenameNachname(const OldValue, NewValue: string);
    procedure MergeNachname(const OldValue, NewValue: string);
    procedure RenameOrt(const OldValue, NewValue: string);
    procedure MergeOrt(const OldValue, NewValue: string);
    procedure RenameQuelle(const OldValue, NewValue: string);
    procedure MergeQuelle(const OldValue, NewValue: string);
    procedure RenameBeruf(const OldValue, NewValue: string);
    procedure MergeBeruf(const OldValue, NewValue: string);
    procedure ReadConfiguredSurnames(AValues: TStrings);
    procedure ReadConfiguredPlaces(AValues: TStrings);
    procedure ReadConfiguredHouseNames(AValues: TStrings);
    procedure RefreshConfiguredDerivedLists;
    procedure CloseApplicationDataSets;
    function ReadConfiguredPersonPictures(
      APersonNumber: LongInt): TAHW52PictureImages;
    function ReadConfiguredPersonEditPictures(
      APersonNumber: LongInt): TAHW52EditPictureImages;
    function AddConfiguredPersonPicture(APersonNumber: LongInt;
      const ASourceFileName: string): TAHW52PictureWriteResult;
    function RemoveConfiguredPersonPicture(APersonNumber: LongInt;
      ASlot: Integer): TAHW52PictureWriteResult;
    function HasConfiguredPictures: Boolean;
    function ConvertConfiguredBmpToJpeg(
      const ASourceFileName: string): TAHW52PictureWriteResult;
    function RemoveAllConfiguredPictures(
      const AArchiveFolderName: string): TAHW52PictureBatchResult;
    function ImportConfiguredPictures(
      const ASourceDirectory: string): TAHW52PictureBatchResult;
    function GetPersonenTable: TDataSet;
    function GetPersonenNummer: TField;
    function GetPersonenVater: TField;
    function GetPersonenMutter: TField;
    function GetPersonenName: TField;
    function GetPersonenVornamen: TField;
    function GetEheTable: TDataSet;
    function GetEheNumr: TField;
    function GetEheEpnum: TField;
    function GetPersonenPruefTable: TDataSet;
    function GetPersonenAuswahlTable: TDataSet;
    function GetEheAuswahlTable: TDataSet;
    function GetOrteTable: TDataSet;
    function GetOrteOrt: TField;
    procedure SetOrteIndex(const AIndexName: string);
  public
    DerivedListsRefreshCount: Integer;
    constructor Create(ATable1: TDataSet);
  end;

  TFakeTemporaryDataModule = class(TInterfacedObject, ITemporaryDataModule)
  end;

procedure TRecordingRefreshDataSet.InternalRefresh;
begin
  Inc(RefreshCount);
  if RaiseOnRefresh then
    raise ERefreshTestFailure.Create('Synthetic refresh failure.');
end;

constructor TFakeGenealogyDataModule.Create(ATable1: TDataSet);
begin
  inherited Create;
  FTable1 := ATable1;
end;

function TFakeGenealogyDataModule.GetPersonenTable: TDataSet;
begin
  Result := FTable1;
end;

function TFakeGenealogyDataModule.BeginnePersonenEntwurf(
  ABezugspersonNummer: Integer; ABeziehung: TNeuePersonBeziehung;
  const ABezugspersonGeschlecht: string; AVaterNummer,
  AMutterNummer: Integer): IPersonenEntwurf;
begin
  if (ABezugspersonNummer = 0) and (AVaterNummer = 0) and
     (AMutterNummer = 0) and (ABezugspersonGeschlecht = '') and
     (Ord(ABeziehung) = 0) then ;
  Result := nil;
  raise EDataModuleWriteUnavailable.Create(
    'The synthetic module does not provide person drafts.');
end;

function TFakeGenealogyDataModule.ReadMenuContext: TAHW52MenuContext;
begin
  Result := Default(TAHW52MenuContext);
end;

procedure TFakeGenealogyDataModule.SelectPersonNumber(ANumber: LongInt);
begin
  if ANumber = ANumber then ;
  raise EDataModuleInterfaceUnavailable.Create(
    'The synthetic module has no configured person selection.');
end;

procedure TFakeGenealogyDataModule.TrenneFamilienbeziehung(ABezug,
  AZiel: LongInt; AArt: TFamilienMenueArt);
begin
  if (ABezug = 0) and (AZiel = 0) and (Ord(AArt) = 0) then ;
  raise EDataModuleWriteUnavailable.Create(
    'The synthetic module does not provide family writes.');
end;

procedure TFakeGenealogyDataModule.VerbindeFamilienperson(ABezug, AZiel: LongInt;
  AArt: TFamilienVerknuepfung);
begin
  if (ABezug = 0) and (AZiel = 0) and (Ord(AArt) = 0) then ;
  raise EDataModuleWriteUnavailable.Create(
    'The synthetic module does not provide family writes.');
end;

procedure TFakeGenealogyDataModule.EntferneBiologischeEltern(
  ANummer: LongInt);
begin
  if ANummer = ANummer then ;
  raise EDataModuleWriteUnavailable.Create(
    'The synthetic module does not provide family writes.');
end;

procedure TFakeGenealogyDataModule.LoeschePerson(ANummer: LongInt);
begin
  if ANummer = ANummer then ;
  raise EDataModuleWriteUnavailable.Create(
    'The synthetic module does not provide person deletion.');
end;

function TFakeGenealogyDataModule.PruefeKonfiguriertePlausibilitaet(
  AFortschritt: TPlausibilitaetsFortschritt;
  AZeile: TPlausibilitaetszeileEmpfaenger;
  const ARegeln: TPlausibilitaetsRegeln): Integer;
begin
  if (AFortschritt = nil) and (AZeile = nil) and
     not Assigned(ARegeln.Grunddaten) then ;
  Result := 0;
end;

function TFakeGenealogyDataModule.PersonenlistenAnzahl: Integer;
begin
  Result := 0;
end;

function TFakeGenealogyDataModule.BereitePersonenlistenScanVor: Integer;
begin
  Result := 0;
end;

procedure TFakeGenealogyDataModule.SchliessePersonenlistenScan(
  APersonenNummer: Integer);
begin
  if APersonenNummer = APersonenNummer then ;
end;

procedure TFakeGenealogyDataModule.ScannePersonenliste(
  APersonenlistenArt: TPersonenlistenArt; AOptionen: TPersonenlistenOptionen;
  const AFortschritt: IPersonenlistenFortschritt;
  AOptionenFormatieren: TPersonenlistenOptionenFormatieren;
  AEinzelpersonFormatieren: TEinzelpersonenFormatieren;
  const ADuplikate: IPersonenlistenDuplikatVerarbeitung;
  out ARasterZeilen: TPersonenlistenRaster);
begin
  ARasterZeilen := nil;
  if (APersonenlistenArt = plaEinzelpersonen) and (AOptionen = []) and
     (AFortschritt = nil) and not Assigned(AOptionenFormatieren) and
     not Assigned(AEinzelpersonFormatieren) and (ADuplikate = nil) then ;
end;

function TFakeGenealogyDataModule.BerichtZeilenAnzahl: Integer;
begin
  Result := 0;
end;

procedure TFakeGenealogyDataModule.LeseBerichtZeilen(AValues: TStrings);
begin
  if AValues <> nil then AValues.Clear;
end;

function TFakeGenealogyDataModule.OrtslistenPersonenAnzahl: Integer;
begin
  Result := 0;
end;

function TFakeGenealogyDataModule.SammleOrtsliste(
  const ANameOderOrt: string; AAllePersonen,
  AOrtsliste: Boolean): TStringList;
begin
  if (ANameOderOrt = ANameOderOrt) and (AAllePersonen = AAllePersonen) and
     (AOrtsliste = AOrtsliste) then ;
  Result := TStringList.Create;
end;

procedure TFakeGenealogyDataModule.SchreibeOrtsliste(AOrte: TStrings);
begin
  if AOrte = AOrte then ;
end;

procedure TFakeGenealogyDataModule.SchreibeExcelExport(
  const ADateiname: string; AFortschritt: TListenFortschritt);
begin
  if ADateiname = '' then Exit;
  if Assigned(AFortschritt) then ;
end;

procedure TFakeGenealogyDataModule.SchreibeSicherung(
  const ADateiname: string; AFortschritt: TListenFortschritt);
begin
  if (ADateiname = '') and (AFortschritt = nil) then ;
  raise EDataModuleWriteUnavailable.Create(
    'Synthetic backup unavailable.');
end;

procedure TFakeGenealogyDataModule.WiederherstellenAusSicherung(
  const ADateiname: string; AFortschritt: TListenFortschritt;
  AStatus: TSicherungsStatus);
begin
  if (ADateiname = '') and (AFortschritt = nil) and (AStatus = nil) then ;
  raise EDataModuleWriteUnavailable.Create(
    'Synthetic restore unavailable.');
end;

function TFakeGenealogyDataModule.SchliesseTabellenLeerlauf: Boolean;
begin
  Result := False;
end;

function TFakeGenealogyDataModule.OeffneTabellenLeerlauf: Boolean;
begin
  Result := False;
end;

function TFakeGenealogyDataModule.TabellenLeerlaufGeschlossen: Boolean;
begin
  Result := False;
end;

function TFakeGenealogyDataModule.BereiteIDAktualisierungVor: LongInt;
begin
  Result := 0;
end;

procedure TFakeGenealogyDataModule.AktualisiereIDs(
  AAktion: TIDNummernAktion; AFortschritt: TListenFortschritt;
  ARegel: TIDNummernRegel);
begin
  if (AAktion = inaLoeschen) and Assigned(AFortschritt) and
     Assigned(ARegel) then ;
end;

procedure TFakeGenealogyDataModule.StellePersonNachIDAktualisierungWieder(
  ANummer: LongInt);
begin
  if ANummer = ANummer then ;
end;

procedure TFakeGenealogyDataModule.OrdneEhenUndKinder(
  AFortschritt: TListenFortschritt;
  const ARegeln: TFamiliennummerierungsRegeln);
begin
  if Assigned(AFortschritt) and Assigned(ARegeln.Beginne) and
     Assigned(ARegeln.NaechsteNummer) and Assigned(ARegeln.Indexjahr) then ;
end;

function TFakeGenealogyDataModule.SuchePersonFuerFilter(
  AArt: TPersonenFilterArt; const AWert: string): Boolean;
begin
  if (AArt = pfaKein) and (AWert = AWert) then ;
  Result := False;
end;

procedure TFakeGenealogyDataModule.SetzePersonenfilter(
  AArt: TPersonenFilterArt; const AWert: string);
begin
  if (AArt = pfaKein) and (AWert = AWert) then ;
  raise EDataModuleWriteUnavailable.Create(
    'The synthetic module does not provide person filters.');
end;

procedure TFakeGenealogyDataModule.FilterAus;
begin
  raise EDataModuleWriteUnavailable.Create(
    'The synthetic module does not provide person filters.');
end;

procedure TFakeGenealogyDataModule.SetzeDatenschutzfilter(AJahr: Integer);
begin
  if AJahr = AJahr then ;
  raise EDataModuleWriteUnavailable.Create(
    'The synthetic module does not provide person filters.');
end;

function TFakeGenealogyDataModule.AktivePersonenfilterArt:
  TPersonenFilterArt;
begin
  Result := pfaKein;
end;

function TFakeGenealogyDataModule.AktivePersonenfilterWert: string;
begin
  Result := '';
end;

function TFakeGenealogyDataModule.SucheHausnamen(
  const AName: string): Boolean;
begin
  if AName = AName then ;
  Result := False;
end;

procedure TFakeGenealogyDataModule.PositionierePerson(ANummer: Integer);
begin
  if ANummer = ANummer then ;
  raise EDataModuleWriteUnavailable.Create(
    'The synthetic module does not provide person filters.');
end;

procedure TFakeGenealogyDataModule.SetzeHausnamenfilter(
  const AName: string);
begin
  if AName = AName then ;
  raise EDataModuleWriteUnavailable.Create(
    'The synthetic module does not provide person filters.');
end;

function TFakeGenealogyDataModule.BereiteNichtverknuepfteBeziehungenVor:
  Integer;
begin
  Result := 0;
end;

procedure TFakeGenealogyDataModule.PositionierePersonenFuerBeziehungssuche;
begin
end;

procedure TFakeGenealogyDataModule.SucheNichtverknuepfteBeziehungen(
  var ANummer: Integer; APerson: TBeziehungsPersonEmpfaenger);
begin
  if (ANummer = ANummer) and (APerson = nil) then ;
end;

procedure TFakeGenealogyDataModule.StellePersonNachBeziehungssucheWieder(
  ANummer: Integer);
begin
  if ANummer = ANummer then ;
end;

function TFakeGenealogyDataModule.AktuellePersonNummer: LongInt;
begin
  Result := 0;
end;

procedure TFakeGenealogyDataModule.BereitePartnersucheVor;
begin
end;

procedure TFakeGenealogyDataModule.DurchlaufePartnersuche(
  const AName, AVorname: string; AEmpfaenger: TPartnersucheEmpfaenger;
  AMannPruefen: TPartnersucheMannPruefen;
  AVornamePruefen: TPartnersucheVornamePruefen);
begin
  if (AName = AName) and (AVorname = AVorname) and (AEmpfaenger = nil) and
     Assigned(AMannPruefen) and Assigned(AVornamePruefen) then ;
end;

procedure TFakeGenealogyDataModule.SchliessePartnersucheAb(ANummer: Integer);
begin
  if ANummer = ANummer then ;
end;

function TFakeGenealogyDataModule.LeseVerwandtschaftAnzeigePerson(
  ANummer: Integer; out APerson: TVerwandtschaftAnzeigePerson): Boolean;
begin
  APerson := Default(TVerwandtschaftAnzeigePerson);
  if ANummer = ANummer then ;
  Result := False;
end;

function TFakeGenealogyDataModule.VerwandtschaftspersonenAnzahl: Integer;
begin
  Result := 0;
end;

function TFakeGenealogyDataModule.SindBlutsverwandte(
  AErste, AZweite: Integer): Boolean;
begin
  if (AErste = AErste) and (AZweite = AZweite) then ;
  Result := False;
end;

function TFakeGenealogyDataModule.FuehreGlobaleSucheAus(
  const AAuftrag: TGlobaleSucheAuftrag): Integer;
begin
  if AAuftrag.OrtFilter = AAuftrag.OrtFilter then ;
  Result := 0;
end;

function TFakeGenealogyDataModule.GlobaleSuchergebnisseAnzahl: Integer;
begin
  Result := 0;
end;

procedure TFakeGenealogyDataModule.LeseGlobaleSuchergebnisse(
  out AErgebnisse: TGlobaleSucheErgebnisse);
begin
  AErgebnisse := nil;
end;

function TFakeGenealogyDataModule.GlobaleSuchergebnisseDaten: TDataSet;
begin
  Result := nil;
end;

procedure TFakeGenealogyDataModule.OeffneGlobaleSuchergebnisse;
begin
end;

procedure TFakeGenealogyDataModule.SchreibeGlobaleSucheExport(
  const ADateiname: string);
begin
  if ADateiname = ADateiname then ;
  raise EDataModuleWriteUnavailable.Create(
    'Synthetic global-search export unavailable.');
end;

function TFakeGenealogyDataModule.SchreibeAdressenExport(
  const ADateiname: string; AJahr: Integer;
  AFortschritt: TAdressenExportFortschritt): Integer;
begin
  if (ADateiname = ADateiname) and (AJahr = AJahr) and
     (AFortschritt = nil) then ;
  Result := 0;
  raise EDataModuleWriteUnavailable.Create(
    'Synthetic address export unavailable.');
end;

procedure TFakeGenealogyDataModule.RenameVorname(const OldValue, NewValue: string);
begin if (OldValue = OldValue) and (NewValue = NewValue) then ; raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.MergeVorname(const OldValue, NewValue: string);
begin if (OldValue = OldValue) and (NewValue = NewValue) then ; raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.RenameNachname(const OldValue, NewValue: string);
begin if (OldValue = OldValue) and (NewValue = NewValue) then ; raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.MergeNachname(const OldValue, NewValue: string);
begin if (OldValue = OldValue) and (NewValue = NewValue) then ; raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.RenameOrt(const OldValue, NewValue: string);
begin if (OldValue = OldValue) and (NewValue = NewValue) then ; raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.MergeOrt(const OldValue, NewValue: string);
begin if (OldValue = OldValue) and (NewValue = NewValue) then ; raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.RenameQuelle(const OldValue, NewValue: string);
begin if (OldValue = OldValue) and (NewValue = NewValue) then ; raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.MergeQuelle(const OldValue, NewValue: string);
begin if (OldValue = OldValue) and (NewValue = NewValue) then ; raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.RenameBeruf(const OldValue, NewValue: string);
begin if (OldValue = OldValue) and (NewValue = NewValue) then ; raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;
procedure TFakeGenealogyDataModule.MergeBeruf(const OldValue, NewValue: string);
begin if (OldValue = OldValue) and (NewValue = NewValue) then ; raise EDataModuleWriteUnavailable.Create('Synthetic list writes unavailable.'); end;

procedure TFakeGenealogyDataModule.ReadConfiguredSurnames(AValues: TStrings);
begin
  if AValues = AValues then ;
  raise EInvalidOperation.Create('The synthetic module has no surname list.');
end;

procedure TFakeGenealogyDataModule.ReadConfiguredPlaces(AValues: TStrings);
begin
  if AValues = AValues then ;
  raise EInvalidOperation.Create('The synthetic module has no place list.');
end;

procedure TFakeGenealogyDataModule.ReadConfiguredHouseNames(AValues: TStrings);
begin
  if AValues = AValues then ;
  raise EInvalidOperation.Create('The synthetic module has no house-name list.');
end;

procedure TFakeGenealogyDataModule.RefreshConfiguredDerivedLists;
begin
  Inc(DerivedListsRefreshCount);
end;

procedure TFakeGenealogyDataModule.CloseApplicationDataSets;
begin
end;

function TFakeGenealogyDataModule.ReadConfiguredPersonPictures(
  APersonNumber: LongInt): TAHW52PictureImages;
begin
  if APersonNumber = APersonNumber then ;
  Result := nil;
end;

function TFakeGenealogyDataModule.ReadConfiguredPersonEditPictures(
  APersonNumber: LongInt): TAHW52EditPictureImages;
begin
  if APersonNumber = APersonNumber then ;
  Result := nil;
end;

function TFakeGenealogyDataModule.AddConfiguredPersonPicture(
  APersonNumber: LongInt;
  const ASourceFileName: string): TAHW52PictureWriteResult;
begin
  if (APersonNumber = APersonNumber) and (ASourceFileName = ASourceFileName) then ;
  Result := Default(TAHW52PictureWriteResult);
  Result.Message := 'Synthetic picture writes are unavailable.';
end;

function TFakeGenealogyDataModule.RemoveConfiguredPersonPicture(
  APersonNumber: LongInt; ASlot: Integer): TAHW52PictureWriteResult;
begin
  if (APersonNumber = APersonNumber) and (ASlot = ASlot) then ;
  Result := Default(TAHW52PictureWriteResult);
  Result.Message := 'Synthetic picture writes are unavailable.';
end;

function TFakeGenealogyDataModule.HasConfiguredPictures: Boolean;
begin
  Result := False;
end;

function TFakeGenealogyDataModule.ConvertConfiguredBmpToJpeg(
  const ASourceFileName: string): TAHW52PictureWriteResult;
begin
  if ASourceFileName = ASourceFileName then ;
  Result := Default(TAHW52PictureWriteResult);
  Result.Message := 'Synthetic picture writes are unavailable.';
end;

function TFakeGenealogyDataModule.RemoveAllConfiguredPictures(
  const AArchiveFolderName: string): TAHW52PictureBatchResult;
begin
  if AArchiveFolderName = AArchiveFolderName then ;
  Result := Default(TAHW52PictureBatchResult);
  Result.Message := 'Synthetic picture writes are unavailable.';
end;

function TFakeGenealogyDataModule.ImportConfiguredPictures(
  const ASourceDirectory: string): TAHW52PictureBatchResult;
begin
  if ASourceDirectory = ASourceDirectory then ;
  Result := Default(TAHW52PictureBatchResult);
  Result.Message := 'Synthetic picture writes are unavailable.';
end;

function TFakeGenealogyDataModule.GetPersonenNummer: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no PersonenNummer.');
end;

function TFakeGenealogyDataModule.GetPersonenVater: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no PersonenVater.');
end;

function TFakeGenealogyDataModule.GetPersonenMutter: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no PersonenMutter.');
end;

function TFakeGenealogyDataModule.GetPersonenName: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no PersonenName.');
end;

function TFakeGenealogyDataModule.GetPersonenVornamen: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no PersonenVornamen.');
end;

function TFakeGenealogyDataModule.GetEheTable: TDataSet;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no EheTable.');
end;

function TFakeGenealogyDataModule.GetEheNumr: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no EheNumr.');
end;

function TFakeGenealogyDataModule.GetEheEpnum: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no EheEpnum.');
end;

function TFakeGenealogyDataModule.GetPersonenPruefTable: TDataSet;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no PersonenPruefTable.');
end;

function TFakeGenealogyDataModule.GetPersonenAuswahlTable: TDataSet;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no PersonenAuswahlTable.');
end;

function TFakeGenealogyDataModule.GetEheAuswahlTable: TDataSet;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no EheAuswahlTable.');
end;

function TFakeGenealogyDataModule.GetOrteTable: TDataSet;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no OrteTable.');
end;

function TFakeGenealogyDataModule.GetOrteOrt: TField;
begin
  Result := nil;
  raise EInvalidOperation.Create('The synthetic module has no OrteOrt.');
end;

procedure TFakeGenealogyDataModule.SetOrteIndex(const AIndexName: string);
begin
  if AIndexName = AIndexName then ;
  raise EInvalidOperation.Create(
    'The synthetic module does not provide places index operations.');
end;

procedure TTestAHW52PersonEditFrame.
  TestDBCheckBoxExitRefreshesDatasetThroughInterface;
var
  editFrame: TBearbeitenFrame;
  dataSet: TRecordingRefreshDataSet;
  fakeDataModule: IGenealogyDataModule;
  previousDataModule: IGenealogyDataModule;
begin
  Application.Initialize;
  previousDataModule := GenealogyDataModuleAccess.AHNDatenmodul;
  editFrame := TBearbeitenFrame.Create(nil);
  dataSet := TRecordingRefreshDataSet.Create(nil);
  dataSet.FieldDefs.Add('VALUE', ftString, 1);
  dataSet.CreateDataset;
  fakeDataModule := TFakeGenealogyDataModule.Create(dataSet);
  try
    editFrame.SetGenealogyDataModule(fakeDataModule);

    editFrame.LebensstatusVerlassen(editFrame.dbcLebt);

    AssertEquals('One checkbox exit should refresh the active dataset once.',
      1, dataSet.RefreshCount);
  finally
    GenealogyDataModuleAccess.AHNDatenmodul := previousDataModule;
    fakeDataModule := nil;
    dataSet.Free;
    editFrame.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestDBCheckBoxExitRequiresInitializedInterface;
var
  editFrame: TBearbeitenFrame;
  previousDataModule: IGenealogyDataModule;
  raisedExpectedError: Boolean;
begin
  Application.Initialize;
  previousDataModule := GenealogyDataModuleAccess.AHNDatenmodul;
  editFrame := TBearbeitenFrame.Create(nil);
  try
    GenealogyDataModuleAccess.AHNDatenmodul := nil;
    raisedExpectedError := False;
    try
      editFrame.LebensstatusVerlassen(editFrame.dbcLebt);
    except
      on EDataModuleInterfaceUnavailable do
        raisedExpectedError := True;
    end;
    AssertTrue('A missing data-module interface must fail explicitly.',
      raisedExpectedError);
  finally
    GenealogyDataModuleAccess.AHNDatenmodul := previousDataModule;
    editFrame.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestDBCheckBoxExitPropagatesRefreshErrors;
var
  editFrame: TBearbeitenFrame;
  dataSet: TRecordingRefreshDataSet;
  fakeDataModule: IGenealogyDataModule;
  previousDataModule: IGenealogyDataModule;
  raisedExpectedError: Boolean;
begin
  Application.Initialize;
  previousDataModule := GenealogyDataModuleAccess.AHNDatenmodul;
  editFrame := TBearbeitenFrame.Create(nil);
  dataSet := TRecordingRefreshDataSet.Create(nil);
  dataSet.FieldDefs.Add('VALUE', ftString, 1);
  dataSet.CreateDataset;
  dataSet.RaiseOnRefresh := True;
  fakeDataModule := TFakeGenealogyDataModule.Create(dataSet);
  try
    editFrame.SetGenealogyDataModule(fakeDataModule);
    raisedExpectedError := False;
    try
      editFrame.LebensstatusVerlassen(editFrame.dbcLebt);
    except
      on ERefreshTestFailure do
        raisedExpectedError := True;
    end;

    AssertTrue('The checkbox handler must propagate refresh failures.',
      raisedExpectedError);
    AssertEquals('The failing refresh should still be dispatched once.',
      1, dataSet.RefreshCount);
  finally
    GenealogyDataModuleAccess.AHNDatenmodul := previousDataModule;
    fakeDataModule := nil;
    dataSet.Free;
    editFrame.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestDataModuleAdapterDelegatesTable1;
var
  dataModule: TDataModule2;
  adapter: IGenealogyDataModule;
  temporaryAdapter: ITemporaryDataModule;
  raisedExpectedError: Boolean;
begin
  Application.Initialize;
  dataModule := TDataModule2.Create(nil);
  try
    if dataModule.Table1Nummer = nil then
      dataModule.Table1Nummer := TIntegerField.Create(dataModule);
    if dataModule.Table1Vater = nil then
      dataModule.Table1Vater := TIntegerField.Create(dataModule);
    if dataModule.Table1Mutter = nil then
      dataModule.Table1Mutter := TIntegerField.Create(dataModule);
    adapter := CreateGenealogyDataModuleAdapter(dataModule);
    if adapter = nil then ;
    temporaryAdapter := CreateTemporaryDataModuleAdapter(dataModule);
    if temporaryAdapter = nil then ;
    AssertTrue('The adapter should expose the current person table.',
      adapter.PersonenTable = dataModule.Table1);
    AssertTrue('The adapter should expose the person number field.',
      adapter.PersonenNummer = dataModule.Table1Nummer);
    AssertTrue('The adapter should expose the person father field.',
      adapter.PersonenVater = dataModule.Table1Vater);
    AssertTrue('The adapter should expose the person mother field.',
      adapter.PersonenMutter = dataModule.Table1Mutter);
    AssertTrue('The adapter should expose the person name field.',
      adapter.PersonenName = dataModule.Table1Name);
    AssertTrue('The adapter should expose the person given-name field.',
      adapter.PersonenVornamen = dataModule.Table1Vornamen);
    AssertTrue('The adapter should expose the current marriage table.',
      adapter.EheTable = dataModule.Table5);
    AssertTrue('The adapter should expose the marriage Numr field.',
      adapter.EheNumr = dataModule.Table5Numr);
    AssertTrue('The adapter should expose the marriage Epnum field.',
      adapter.EheEpnum = dataModule.Table5Epnum);
    AssertTrue('The adapter should expose the read-only person check table.',
      adapter.PersonenPruefTable = dataModule.Table3);
    AssertTrue('The adapter should expose the read-only person browse table.',
      adapter.PersonenAuswahlTable = dataModule.Table17);
    AssertTrue('The adapter should expose the read-only marriage browse table.',
      adapter.EheAuswahlTable = dataModule.Table18);
    AssertTrue('The adapter should expose the read-only places table.',
      adapter.OrteTable = dataModule.Table13);
    AssertTrue('The adapter should expose the places Ort field.',
      adapter.OrteOrt = dataModule.Table13Ort);
    AssertFalse('The places index mapping must not open its dataset.',
      dataModule.Table13.Active);
    adapter.SetOrteIndex('ort_');
    AssertEquals('Ort', dataModule.Table13.IndexFieldNames);
    AssertFalse('Setting the places index must not open its dataset.',
      dataModule.Table13.Active);
    raisedExpectedError := False;
    try
      adapter.SetOrteIndex('unsupported');
    except
      on EUnsupportedGenealogyDataIndex do
        raisedExpectedError := True;
    end;
    AssertTrue('Unknown places indexes must fail explicitly.',
      raisedExpectedError);
    AssertTrue('The form adapter should implement the temporary-data contract.',
      temporaryAdapter <> nil);
  finally
    temporaryAdapter := nil;
    adapter := nil;
    dataModule.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestDataModuleAdapterRefusesAmbientTransaction;
var
  adapter: IGenealogyDataModule;
  connection: TSQLite3Connection;
  dataModule: TDataModule2;
  transaction: TSQLTransaction;
  details: TMarriageDetails;
  rejected: Boolean;
begin
  Application.Initialize;
  dataModule := TDataModule2.Create(nil);
  connection := TSQLite3Connection.Create(nil);
  transaction := TSQLTransaction.Create(nil);
  try
    connection.DatabaseName := ':memory:';
    connection.OpenFlags := [sofReadWrite, sofCreate, sofMemory];
    connection.Transaction := transaction;
    transaction.Database := connection;
    connection.Connected := True;
    dataModule.Table5.Transaction := transaction;
    dataModule.Table5.Database := connection;
    dataModule.Table5.ReadOnly := False;
    adapter := CreateGenealogyDataModuleAdapter(dataModule);
    if adapter = nil then ;

    transaction.StartTransaction;
    details := Default(TMarriageDetails);
    rejected := False;
    try
      dataModule.WriteMarriagePair(1, 2, details);
    except
      on EDataModuleTransactionUnavailable do
        rejected := True;
    end;
    AssertTrue('A pre-existing transaction must not be commandeered.',
      rejected);
    AssertTrue('The pre-existing transaction must remain active.',
      transaction.Active);
  finally
    adapter := nil;
    if Assigned(dataModule.Table5) then
    begin
      dataModule.Table5.Transaction := nil;
      dataModule.Table5.Database := nil;
    end;
    dataModule.Free;
    if transaction.Active then
      transaction.Rollback;
    connection.Close;
    transaction.Free;
    connection.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestDataModuleAdapterRequiresConfiguredTransaction;
var
  adapter: IGenealogyDataModule;
  dataModule: TDataModule2;
  raisedExpectedError: Boolean;
begin
  Application.Initialize;
  dataModule := TDataModule2.Create(nil);
  try
    dataModule.Table5.ReadOnly := False;
    adapter := CreateGenealogyDataModuleAdapter(dataModule);
    if adapter = nil then ;
    raisedExpectedError := False;
    try
      dataModule.WriteMarriagePair(1, 2, Default(TMarriageDetails));
    except
      on EDataModuleTransactionUnavailable do
        raisedExpectedError := True;
    end;
    AssertTrue('A missing Table5 transaction must fail explicitly.',
      raisedExpectedError);
  finally
    adapter := nil;
    dataModule.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestDataModuleAdapterRejectsMissingForm;
var
  raisedExpectedError: Boolean;
  adapter: IGenealogyDataModule;
  temporaryAdapter: ITemporaryDataModule;
begin
  raisedExpectedError := False;
  try
    adapter := CreateGenealogyDataModuleAdapter(nil);
    if adapter = nil then ;
  except
    on EDataModuleInterfaceUnavailable do
      raisedExpectedError := True;
  end;
  adapter := nil;
  AssertTrue('The adapter factory must reject an absent backing form.',
    raisedExpectedError);

  raisedExpectedError := False;
  try
    temporaryAdapter := CreateTemporaryDataModuleAdapter(nil);
    if temporaryAdapter = nil then ;
  except
    on EDataModuleInterfaceUnavailable do
      raisedExpectedError := True;
  end;
  temporaryAdapter := nil;
  AssertTrue('The temporary adapter factory must reject an absent form.',
    raisedExpectedError);
end;

procedure TTestAHW52PersonEditFrame.TestDataModuleAdapterRejectsDestroyedForm;
var
  adapter: IGenealogyDataModule;
  temporaryAdapter: ITemporaryDataModule;
  dataModule: TDataModule2;
  index: Integer;
  rejected: Boolean;
begin
  Application.Initialize;
  dataModule := TDataModule2.Create(nil);
  adapter := nil;
  temporaryAdapter := nil;
  try
    adapter := CreateGenealogyDataModuleAdapter(dataModule);
    if adapter = nil then ;
    temporaryAdapter := CreateTemporaryDataModuleAdapter(dataModule);
    if temporaryAdapter = nil then ;
    FreeAndNil(dataModule);
    for index := 0 to 15 do
    begin
      rejected := False;
      try
        case index of
          0: adapter.BeginnePersonenEntwurf(1, npbVater, 'M', 0, 0);
          1: adapter.PersonenTable;
          2: adapter.PersonenNummer;
          3: adapter.PersonenVater;
          4: adapter.PersonenMutter;
          5: adapter.PersonenName;
          6: adapter.PersonenVornamen;
          7: adapter.EheTable;
          8: adapter.EheNumr;
          9: adapter.EheEpnum;
          10: adapter.PersonenPruefTable;
          11: adapter.PersonenAuswahlTable;
          12: adapter.EheAuswahlTable;
          13: adapter.OrteTable;
          14: adapter.OrteOrt;
          15: adapter.SetOrteIndex('ort_');
        end;
      except
        on EDataModuleInterfaceUnavailable do
          rejected := True;
      end;
      AssertTrue('Adapter operation ' + IntToStr(index) +
        ' must reject the destroyed module.', rejected);
    end;
  finally
    temporaryAdapter := nil;
    adapter := nil;
    dataModule.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.TestDataModuleAdapterCanBeReleasedBeforeForm;
var
  adapter: IGenealogyDataModule;
  temporaryAdapter: ITemporaryDataModule;
  dataModule: TDataModule2;
begin
  Application.Initialize;
  dataModule := TDataModule2.Create(nil);
  try
    adapter := CreateGenealogyDataModuleAdapter(dataModule);
    if adapter = nil then ;
    temporaryAdapter := CreateTemporaryDataModuleAdapter(dataModule);
    if temporaryAdapter = nil then ;
    AssertTrue(adapter.PersonenTable = dataModule.Table1);
    adapter := nil;
    temporaryAdapter := nil;
    AssertTrue('Releasing adapters must leave the module usable.',
      dataModule.Table1 <> nil);
  finally
    dataModule.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.TestRetainedAdapterRejectsOldDestroyedForm;
var
  oldModule, newModule: TDataModule2;
  previousAdapter, oldAdapter: IGenealogyDataModule;
  rejected: Boolean;
begin
  Application.Initialize;
  oldModule := nil;
  newModule := nil;
  previousAdapter := GenealogyDataModuleAccess.AHNDatenmodul;
  try
    oldModule := TDataModule2.Create(nil);
    newModule := TDataModule2.Create(nil);
    oldAdapter := CreateGenealogyDataModuleAdapter(oldModule);
    GenealogyDataModuleAccess.AHNDatenmodul := oldAdapter;
    GenealogyDataModuleAccess.AHNDatenmodul :=
      CreateGenealogyDataModuleAdapter(newModule);
    FreeAndNil(oldModule);
    rejected := False;
    try
      oldAdapter.PersonenTable;
    except
      on EDataModuleInterfaceUnavailable do
        rejected := True;
    end;
    AssertTrue('A retained old adapter must reject its destroyed module.',
      rejected);
    AssertTrue('The replacement adapter still resolves its own module.',
      RequireGenealogyDataModule.PersonenTable = newModule.Table1);
  finally
    GenealogyDataModuleAccess.AHNDatenmodul := previousAdapter;
    oldAdapter := nil;
    oldModule.Free;
    newModule.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestTemporaryDataModuleCanBeSubstituted;
var
  fakeDataModule: ITemporaryDataModule;
  previousDataModule: ITemporaryDataModule;
begin
  previousDataModule := GenealogyDataModuleAccess.TemporaryDataModule;
  fakeDataModule := TFakeTemporaryDataModule.Create;
  try
    GenealogyDataModuleAccess.TemporaryDataModule := fakeDataModule;
    AssertTrue('The temporary-data interface should be independently replaceable.',
      RequireTemporaryDataModule = fakeDataModule);
  finally
    GenealogyDataModuleAccess.TemporaryDataModule := previousDataModule;
    fakeDataModule := nil;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestTemporaryDataModuleRequiresInitialization;
var
  previousDataModule: ITemporaryDataModule;
  raisedExpectedError: Boolean;
begin
  previousDataModule := GenealogyDataModuleAccess.TemporaryDataModule;
  try
    GenealogyDataModuleAccess.TemporaryDataModule := nil;
    raisedExpectedError := False;
    try
      RequireTemporaryDataModule;
    except
      on EDataModuleInterfaceUnavailable do
        raisedExpectedError := True;
    end;
    AssertTrue('An unset temporary-data contract must fail explicitly.',
      raisedExpectedError);
  finally
    GenealogyDataModuleAccess.TemporaryDataModule := previousDataModule;
  end;
end;

procedure TTestAHW52PersonEditFrame.RecordHostAction(Sender: TObject;
  Action: TPersonEditTabHostAction);
begin
  Inc(FHostActionCount);
  FLastAction := Ord(Action);
  FLastSender := Sender;
end;

procedure TTestAHW52PersonEditFrame.RecordSaveRequest(Sender: TObject);
begin
  FLastSender := Sender;
end;

procedure TTestAHW52PersonEditFrame.
  TestMainFormStreamsEditFrameAndRetainsBoundControls;
var
  mainForm: TAHNHauptfenster;
begin
  Application.Initialize;
  mainForm := TAHNHauptfenster.Create(nil);
  try
    AssertTrue('TabSheet2 should stream its production edit frame.',
      Assigned(mainForm.BearbeitenFrame));
    AssertTrue('The edit frame should be parented by TabSheet2.',
      mainForm.BearbeitenFrame.Parent = mainForm.Tabs[1]);
    AssertEquals('The edit tab caption should remain unchanged.',
      'Bearbeiten', mainForm.Tabs[1].Caption);
    AssertEquals('The edit frame includes the virtual family-name editor and warning shape.',
      71, mainForm.BearbeitenFrame.ComponentCount);
    AssertTrue('The unused developer-path file browsers must not be streamed.',
      (mainForm.BearbeitenFrame.FindComponent('FileListBox1') = nil) and
      (mainForm.BearbeitenFrame.FindComponent('FileListBox2') = nil));
    AssertEquals('dbeVornamen should retain its original data field.',
      'Vornamen', mainForm.BearbeitenFrame.dbeVornamen.DataField);
    AssertEquals('dbcKistat should retain its original data field.',
      'Kistat', mainForm.BearbeitenFrame.dbcKistat.DataField);
    AssertTrue('dbeNummer should retain its frame-owned reset binding.',
      mainForm.BearbeitenFrame.dbeNummer.OnChange =
        @mainForm.BearbeitenFrame.NummerAenderung);
    AssertTrue('dbcLebt should retain its frame-owned refresh binding.',
      mainForm.BearbeitenFrame.dbcLebt.OnExit =
        @mainForm.BearbeitenFrame.LebensstatusVerlassen);
    AssertTrue('dbgPersonen should retain its double-click binding.',
      Assigned(mainForm.BearbeitenFrame.dbgPersonen.OnDblClick));
    AssertFalse('The transient lookup grid is hidden at startup.',
      mainForm.BearbeitenFrame.dbgPersonen.Visible);
    AssertFalse('The transient lookup label is hidden at startup.',
      mainForm.BearbeitenFrame.lblWert81.Visible);
    AssertTrue('dbgPersonen should retain its key-down binding.',
      Assigned(mainForm.BearbeitenFrame.dbgPersonen.OnKeyDown));
    AssertTrue('The grid should retain its lifecycle event bindings.',
      Assigned(mainForm.BearbeitenFrame.dbgPersonen.OnExit));
    AssertTrue('The navigator should retain its before-action binding.',
      mainForm.BearbeitenFrame.dbnPersonen.BeforeAction =
        @mainForm.BearbeitenFrame.dbnPersonenBeforeAction);
    AssertTrue('Tab enter should dispatch through the frame.',
      mainForm.Tabs[1].OnEnter = @mainForm.BearbeitenFrame.TabSheet2Enter);
    AssertTrue('Tab exit should dispatch through the frame.',
      mainForm.Tabs[1].OnExit = @mainForm.BearbeitenFrame.TabSheet2Exit);
    AssertTrue('Tab show should dispatch through the frame.',
      mainForm.Tabs[1].OnShow = @mainForm.BearbeitenFrame.TabSheet2Show);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.TestFrameForwardsOnlyHostOwnedActions;
var
  editFrame: TBearbeitenFrame;
begin
  Application.Initialize;
  editFrame := TBearbeitenFrame.Create(nil);
  try
    FHostActionCount := 0;
    FLastAction := -1;
    FLastSender := nil;
    editFrame.OnHostAction := @RecordHostAction;
    editFrame.OnSaveRequested := @RecordSaveRequest;

    editFrame.TabSheet2Enter(editFrame);
    AssertEquals(1, FHostActionCount);
    AssertEquals(Ord(peaTabSheet2Enter), FLastAction);
    AssertTrue('Tab entry should preserve its original sender.',
      FLastSender = editFrame);

    GlobalVar_0061E0A0 := 'first synthetic value';
    GlobalVar_0061E0A4 := 'second synthetic value';
    GlobalVar_02535B58 := 'third synthetic value';
    editFrame.dbeNummer.OnChange(editFrame.dbeNummer);
    AssertEquals('The reset must not dispatch another host action.',
      Ord(peaTabSheet2Enter), FLastAction);
    AssertEquals(1, FHostActionCount);
    AssertTrue('The reset must not replace the active host sender.',
      FLastSender = editFrame);
    AssertEquals('', GlobalVar_0061E0A0);
    AssertEquals('', GlobalVar_0061E0A4);
    AssertEquals('', GlobalVar_02535B58);

    editFrame.DatumVerlassen(editFrame.dbeTauftag);
    editFrame.DatumVerlassen(editFrame.dbeTaufmonat);
    editFrame.DatumVerlassen(editFrame.dbeBegtag);
    editFrame.DatumVerlassen(editFrame.dbeBegmonat);
    AssertEquals('Listing-only field exits should not dispatch to the host.',
      Ord(peaTabSheet2Enter), FLastAction);
    AssertEquals(1, FHostActionCount);
    AssertTrue('Inert exits should not replace the active host sender.',
      FLastSender = editFrame);

    editFrame.dbnPersonen.BeforeAction(editFrame.dbnPersonen, nbPost);
    AssertTrue('Navigator save request should preserve the navigator sender.',
      FLastSender = editFrame.dbnPersonen);
    AssertEquals('Navigator save should not dispatch through the tab host.',
      Ord(peaTabSheet2Enter), FLastAction);
    AssertEquals('Navigator save should not invoke the tab host action.',
      1, FHostActionCount);
  finally
    GlobalVar_0061E0A0 := '';
    GlobalVar_0061E0A4 := '';
    GlobalVar_02535B58 := '';
    editFrame.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestDBEdit69ChangeResetsSharedStateWithoutHostDispatch;
var
  editFrame: TBearbeitenFrame;
begin
  Application.Initialize;
  editFrame := TBearbeitenFrame.Create(nil);
  try
    FLastAction := -1;
    FLastSender := nil;
    editFrame.OnHostAction := @RecordHostAction;
    GlobalVar_0061E0A0 := 'search state one';
    GlobalVar_0061E0A4 := 'search state two';
    GlobalVar_02535B58 := 'shared image state';

    editFrame.NummerAenderung(editFrame.dbeNummer);

    AssertEquals('NummerAenderung should not call the host dispatcher.',
      -1, FLastAction);
    AssertEquals('', GlobalVar_0061E0A0);
    AssertEquals('', GlobalVar_0061E0A4);
    AssertEquals('', GlobalVar_02535B58);
  finally
    GlobalVar_0061E0A0 := '';
    GlobalVar_0061E0A4 := '';
    GlobalVar_02535B58 := '';
    editFrame.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestGridEscapeAndExitBehaviorStaysInsideFrame;
var
  mainForm: TAHNHauptfenster;
  editFrame: TBearbeitenFrame;
  key: Word;
begin
  Application.Initialize;
  mainForm := TAHNHauptfenster.Create(nil);
  try
    mainForm.Show;
    mainForm.PageControl.Visible := True;
    mainForm.PageControl.ActivePage := mainForm.Tabs[1];
    Application.ProcessMessages;
    editFrame := mainForm.BearbeitenFrame;

    editFrame.dbgPersonen.Visible := True;
    editFrame.lblWert81.Visible := True;
    editFrame.dbgPersonenExit(editFrame.dbgPersonen);
    AssertFalse(editFrame.dbgPersonen.Visible);
    AssertFalse(editFrame.lblWert81.Visible);
    AssertTrue('Leaving the grid should focus dbcKistat on the form.',
      mainForm.ActiveControl = editFrame.dbcKistat);

    editFrame.dbgPersonen.Visible := True;
    editFrame.lblWert81.Visible := True;
    editFrame.dbcKistat.Text := 'synthetic value';
    key := VK_ESCAPE;
    editFrame.dbgPersonenKeyDown(editFrame.dbgPersonen, key, []);
    AssertEquals('', editFrame.dbcKistat.Text);
    AssertFalse(editFrame.dbgPersonen.Visible);
    AssertFalse(editFrame.lblWert81.Visible);
    AssertTrue('Escape should focus dbcKistat on the form.',
      mainForm.ActiveControl = editFrame.dbcKistat);
    AssertEquals('The frame should not consume the Escape key.',
      VK_ESCAPE, key);

    editFrame.grdListe.Visible := True;
    key := VK_ESCAPE;
    editFrame.ListenTastendruck(editFrame.grdListe, key, []);
    AssertFalse(editFrame.grdListe.Visible);
    AssertEquals('The string grid handler should not consume Escape.',
      VK_ESCAPE, key);

    editFrame.grdListe.Visible := True;
    key := Ord('A');
    editFrame.ListenTastendruck(editFrame.grdListe, key, []);
    AssertTrue('Ordinary keys should leave the string grid visible.',
      editFrame.grdListe.Visible);
    AssertEquals(Ord('A'), key);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.
  TestEditTabShowFocusesPrimaryField;
var
  mainForm: TAHNHauptfenster;
begin
  Application.Initialize;
  mainForm := TAHNHauptfenster.Create(nil);
  try
    mainForm.Show;
    mainForm.PageControl.Visible := True;
    mainForm.PageControl.ActivePage := mainForm.Tabs[1];
    Application.ProcessMessages;
    mainForm.ActiveControl := nil;
    mainForm.Tabs[1].OnShow(mainForm.Tabs[1]);
    AssertTrue('Showing the edit tab should focus its primary field locally.',
      mainForm.ActiveControl = mainForm.BearbeitenFrame.dbeVornamen);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.TestConfiguredReadOnlyHostSuppressesLegacyActions;
var
  MainForm: TAHNHauptfenster;
  EditFrame: TBearbeitenFrame;
  Context: TMemo;
  PreviousControl: TWinControl;
  Key: Word;
begin
  Application.Initialize;
  MainForm := TAHNHauptfenster.Create(nil);
  try
    EditFrame := MainForm.BearbeitenFrame;
    FHostActionCount := 0;
    FLastSender := nil;
    EditFrame.OnHostAction := @RecordHostAction;
    EditFrame.OnSaveRequested := @RecordSaveRequest;
    MainForm.Show;
    MainForm.PageControl.Visible := True;
    MainForm.PageControl.ActivePage := MainForm.Tabs[1];
    Application.ProcessMessages;
    MainForm.ActiveControl := EditFrame.dbcLebt;
    AssertTrue(MainForm.ActiveControl = EditFrame.dbcLebt);
    FHostActionCount := 0;
    FLastSender := nil;
    EditFrame.BindReadOnlyChildren(nil, nil);
    Context := EditFrame.FindComponent('ReadOnlyPersonContext') as TMemo;
    AssertNotNull(Context);
    AssertTrue(Context.ReadOnly);
    AssertFalse('The compatibility memo is hidden behind the visual layout.',
      Context.Visible);
    AssertFalse('The compatibility child grid is hidden behind the visual grid.',
      EditFrame.grdKinder.Visible);
    AssertTrue('The visual name field is shown read-only.',
      (EditFrame.FindComponent('ReadOnlyNameEdit') as TEdit).Visible);
    AssertTrue((EditFrame.FindComponent('ReadOnlyNameEdit') as TEdit).ReadOnly);
    AssertTrue(EditFrame.dbeVornamen.Visible and EditFrame.dbeVornamen.ReadOnly);
    AssertEquals('Vornamen eingeben', EditFrame.dbeVornamen.TextHint);
    AssertEquals('Geburtsort eingeben', EditFrame.cmbWert6.TextHint);
    AssertTrue('Place combos stream as reference text-hint combos.',
      EditFrame.cmbWert6 is TTextHintDBComboBox);
    AssertEquals('Name eingeben',
      (EditFrame.FindComponent('ReadOnlyNameEdit') as TEdit).TextHint);
    AssertTrue(EditFrame.grdVerbindungen.Visible);
    AssertTrue((EditFrame.FindComponent('ReadOnlyChildGrid') as TStringGrid).Visible);
    AssertTrue((EditFrame.FindComponent('ReadOnlyChildGrid') as TStringGrid).ShowHint);
    AssertTrue(Pos('A = adoptiert',
      (EditFrame.FindComponent('ReadOnlyChildGrid') as TStringGrid).Hint) = 1);
    AssertFalse(EditFrame.dbgPersonen.Visible);
    AssertTrue('The person image area stays visible like the reference.',
      EditFrame.imgPersonenbild.Visible);
    AssertFalse('The image switch stays hidden without an image.',
      EditFrame.updWert1.Visible);
    AssertFalse(EditFrame.dbeNummer.Visible);
    AssertFalse(EditFrame.memKommentar.Visible);
    EditFrame.TabSheet2Enter(EditFrame);
    EditFrame.dbnPersonenBeforeAction(EditFrame.dbnPersonen, nbPost);
    AssertEquals(0, FHostActionCount);
    AssertTrue(FLastSender = nil);
    EditFrame.LebensstatusVerlassen(EditFrame.dbcLebt);
    GlobalVar_0061E0A0 := 'read-only sentinel';
    EditFrame.NummerAenderung(EditFrame.dbeNummer);
    AssertEquals('read-only sentinel', GlobalVar_0061E0A0);
    EditFrame.ShowSearchGrid;
    EditFrame.ShowProgress;
    AssertFalse(EditFrame.grdListe.Visible);
    AssertFalse(EditFrame.lblWert18.Visible);
    AssertFalse(EditFrame.lblWert19.Visible);
    Key := VK_ESCAPE;
    EditFrame.dbgPersonenKeyDown(EditFrame.dbgPersonen, Key, []);
    EditFrame.dbgPersonenExit(EditFrame.dbgPersonen);
    AssertEquals(VK_ESCAPE, Key);
    Application.ProcessMessages;
    AssertTrue('The read-only name field should be focusable.',
      (EditFrame.FindComponent('ReadOnlyNameEdit') as TEdit).CanFocus);
    EditFrame.FocusPrimaryField;
    AssertTrue(MainForm.ActiveControl =
      (EditFrame.FindComponent('ReadOnlyNameEdit') as TEdit));
    MainForm.PageControl.ActivePage := MainForm.Tabs[0];
    Application.ProcessMessages;
    MainForm.ActiveControl := MainForm.AuswahlFrame.dbgPersonen;
    PreviousControl := MainForm.ActiveControl;
    EditFrame.FocusPrimaryField;
    AssertTrue('Activating another tab must not steal focus.',
      MainForm.ActiveControl = PreviousControl);
    MainForm.Hide;
  finally
    GlobalVar_0061E0A0 := '';
    MainForm.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.TestUnparentedFocusRaisesExplicitError;
var
  editFrame: TBearbeitenFrame;
  raisedExpectedError: Boolean;
begin
  Application.Initialize;
  editFrame := TBearbeitenFrame.Create(nil);
  try
    raisedExpectedError := False;
    try
      editFrame.FocusPrimaryField;
    except
      on EInvalidOperation do
        raisedExpectedError := True;
    end;
    AssertTrue('Focus requests without a containing form must fail explicitly.',
      raisedExpectedError);
  finally
    editFrame.Free;
  end;
end;

procedure TTestAHW52PersonEditFrame.TestViewModelRefreshesDerivedLists;
var
  FakeObject: TFakeGenealogyDataModule;
  Fake: IGenealogyDataModule;
  ViewModel: TAHW52HauptfensterViewModel;
begin
  FakeObject := TFakeGenealogyDataModule.Create(nil);
  Fake := FakeObject;
  ViewModel := TAHW52HauptfensterViewModel.Create;
  try
    ViewModel.SetDataModule(Fake);
    ViewModel.AktualisiereListen;
    AssertEquals(1, FakeObject.DerivedListsRefreshCount);
    ViewModel.AktualisiereListen;
    AssertEquals(2, FakeObject.DerivedListsRefreshCount);
  finally
    ViewModel.Free;
    Fake := nil;
  end;
end;

initialization
  RegisterTest(TTestAHW52PersonEditFrame);

end.
