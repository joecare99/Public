unit GenealogyDataModuleAccess;

{$mode objfpc}{$H+}

interface

uses
  Classes, DB, SysUtils, AHW52PictureGalleryContracts,
  AHNFamilienVerknuepfungVertrag, AHNPlausibilitaetsVertrag;

type
  EDataModuleInterfaceUnavailable = class(Exception);
  EUnsupportedGenealogyDataIndex = class(Exception);
  EDataModuleTransactionUnavailable = class(Exception);
  EDataModuleTransactionRollbackFailure = class(Exception);
  EDataModuleWriteUnavailable = class(Exception);
  EDataModuleWriteState = class(EDataModuleWriteUnavailable);
  EDataModuleWriteRequestInvalid = class(Exception);

  { Geschwister ersetzt die frueheren Einzelarten Bruder/Schwester. }
  TNeuePersonBeziehung = (
    npbVater,
    npbMutter,
    npbPartnerMann,
    npbPartnerFrau,
    npbKind,
    npbGeschwister,
    npbPartner,
    npbAllgemein);

  TAHW52MenuRelation = record
    ZielNummer: LongInt;
    Name, Vornamen: string;
    Art: TFamilienMenueArt;
    Verbunden: Boolean;
  end;
  TAHW52MenuRelations = array of TAHW52MenuRelation;

  TAHW52MenuContext = record
    MandantOffen, Schreibbar, PersonAktiv: Boolean;
    PersonNummer, VaterNummer, MutterNummer: LongInt;
    Name, Vornamen, Geschlecht, VaterName, MutterName: string;
    Relationen: TAHW52MenuRelations;
  end;

  { Besitzgebundener Vertrag fuer einen Personenentwurf. Post/Cancel der
    DataSource wirken nur auf das Memory-DataSet; erst Bestaetigen schreibt
    atomar in die Personentabelle und die Beziehungstabellen. Verwerfen
    verwirft den Entwurf ohne Datenbankaenderung. Der Datenmodul-Adapter
    besitzt den aktiven Entwurf und verhindert parallele Entwuerfe. }
  IPersonenEntwurf = interface(IInterface)
    ['{C7A2E3D0-6D4B-4F0A-9C6E-2B7D8F1A5E34}']
    function GetDataSource: TDataSource;
    function GetAktiv: Boolean;
    function GetBeziehung: TNeuePersonBeziehung;
    function GetBezugspersonNummer: LongInt;
    function Bestaetigen: LongInt;
    procedure Verwerfen;
    property DataSource: TDataSource read GetDataSource;
    property Aktiv: Boolean read GetAktiv;
    property Beziehung: TNeuePersonBeziehung read GetBeziehung;
    property BezugspersonNummer: LongInt read GetBezugspersonNummer;
  end;

  TMarriageDetails = record
    Htag: string;
    Hmonat: string;
    Hjahr: string;
    Hort: string;
    Trauz: string;
    Satag: string;
    Samonat: string;
    Sajahr: string;
    Saort: string;
    Satrauz: string;
    Verbind: string;
    Schtag: string;
    Schmonat: string;
    Schjahr: string;
    Schort: string;
    Hqu: string;
    Saqu: string;
    Schqu: string;
  end;

  { List operations are declared ahead of their supported write capability. }
  IGenealogyDataModule = interface(IInterface)
    ['{7A9BCA48-2170-4F96-9D98-30ED6DA9F45E}']
    { List operations use legacy string keys temporarily. Blank values are
      invalid. OldValue must identify exactly one entry for either operation.
      Rename requires NewValue not to exist, except OldValue=NewValue is a
      no-op after the unique old entry is verified. Merge requires a distinct
      NewValue identifying exactly one existing entry. The DataModule owns
      the list and all affected references as one consistent operation.
      UI validation is supplementary; these rules are authoritative here.
      String keys are transitional and will be replaced by stable identifiers. }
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
    { Bild-Schreiboperationen bleiben vollstaendig im Datenmodul; die UI
      uebergibt nur die externe Quelldatei bzw. den gewaehlten Bildplatz. }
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
    { Legt zur aktuellen Person einen unverknuepften Personenentwurf an und
      liefert den besitzgebundenen Entwurfsvertrag. Schreibgeschuetzte
      Mandanten, eine fehlende/abweichende Personenauswahl und parallele
      aktive Entwuerfe werden abgelehnt. Ein Personenwechsel verwirft den
      aktiven Entwurf. }
    function BeginnePersonenEntwurf(ABezugspersonNummer: Integer;
      ABeziehung: TNeuePersonBeziehung; const ABezugspersonGeschlecht: string;
      AVaterNummer, AMutterNummer: Integer): IPersonenEntwurf;
    { Menue-/Navigationsmodell: liest den aktuellen Personenkontext und
      fuehrt die Datenoperationen aus, die das Hauptfenster ueber sein
      ViewModel anfordert. }
    function ReadMenuContext: TAHW52MenuContext;
    procedure SelectPersonNumber(ANumber: LongInt);
    procedure TrenneFamilienbeziehung(ABezug, AZiel: LongInt;
      AArt: TFamilienMenueArt);
    procedure VerbindeFamilienperson(ABezug, AZiel: LongInt;
      AArt: TFamilienVerknuepfung);
    procedure EntferneBiologischeEltern(ANummer: LongInt);
    procedure LoeschePerson(ANummer: LongInt);
    { Datenpruefung: prueft alle Personen des geoeffneten Mandanten mit den
      uebergebenen Regeln. AFortschritt erhaelt (Bearbeitet, Gesamt),
      AZeile je Befund (Personennummer, Meldung) und liefert den 1-basierten
      Zeilenindex; der Rueckgabewert ist die Anzahl der Befunde. }
    function PruefeKonfiguriertePlausibilitaet(
      AFortschritt: TPlausibilitaetsFortschritt;
      AZeile: TPlausibilitaetszeileEmpfaenger;
      const ARegeln: TPlausibilitaetsRegeln): Integer;
    { Current person cursor. Classes ask for the person table/fields, never
      for an internal component number. }
    function GetPersonenTable: TDataSet;
    function GetPersonenNummer: TField;
    function GetPersonenVater: TField;
    function GetPersonenMutter: TField;
    function GetPersonenName: TField;
    function GetPersonenVornamen: TField;
    { Current marriage cursor. }
    function GetEheTable: TDataSet;
    function GetEheNumr: TField;
    function GetEheEpnum: TField;
    { Additional tables are read-only browse/query sources. }
    function GetPersonenPruefTable: TDataSet;
    function GetPersonenAuswahlTable: TDataSet;
    function GetEheAuswahlTable: TDataSet;
    function GetOrteTable: TDataSet;
    function GetOrteOrt: TField;
    procedure SetOrteIndex(const AIndexName: string);
    property PersonenTable: TDataSet read GetPersonenTable;
    property PersonenNummer: TField read GetPersonenNummer;
    property PersonenVater: TField read GetPersonenVater;
    property PersonenMutter: TField read GetPersonenMutter;
    property PersonenName: TField read GetPersonenName;
    property PersonenVornamen: TField read GetPersonenVornamen;
    property EheTable: TDataSet read GetEheTable;
    property EheNumr: TField read GetEheNumr;
    property EheEpnum: TField read GetEheEpnum;
    property PersonenPruefTable: TDataSet read GetPersonenPruefTable;
    property PersonenAuswahlTable: TDataSet read GetPersonenAuswahlTable;
    property EheAuswahlTable: TDataSet read GetEheAuswahlTable;
    property OrteTable: TDataSet read GetOrteTable;
    property OrteOrt: TField read GetOrteOrt;
  end;

  { Non-genealogy members are added here after their temporary status is verified. }
  ITemporaryDataModule = interface(IInterface)
    ['{2C2A992E-8787-4DE9-A7B8-59225E6EFB7C}']
  end;

type
  TGenealogyDataModulePictureRepository = class(TInterfacedObject,
    IAHW52PictureGalleryRepository)
  private
    FDataModule: IGenealogyDataModule;
  public
    constructor Create(const ADataModule: IGenealogyDataModule);
    function ReadPersonPictures(APersonNumber: LongInt): TAHW52PictureImages;
  end;

var
  AHNDatenmodul: IGenealogyDataModule;
  TemporaryDataModule: ITemporaryDataModule;

function RequireGenealogyDataModule: IGenealogyDataModule;
function RequireTemporaryDataModule: ITemporaryDataModule;
function CreatePictureRepositoryFromDataModule(
  const ADataModule: IGenealogyDataModule): IAHW52PictureGalleryRepository;

implementation

constructor TGenealogyDataModulePictureRepository.Create(
  const ADataModule: IGenealogyDataModule);
begin
  inherited Create;
  if ADataModule = nil then
    raise EArgumentNilException.Create('ADataModule');
  FDataModule := ADataModule;
end;

function TGenealogyDataModulePictureRepository.ReadPersonPictures(
  APersonNumber: LongInt): TAHW52PictureImages;
begin
  Result := FDataModule.ReadConfiguredPersonPictures(APersonNumber);
end;

function CreatePictureRepositoryFromDataModule(
  const ADataModule: IGenealogyDataModule): IAHW52PictureGalleryRepository;
begin
  Result := TGenealogyDataModulePictureRepository.Create(ADataModule);
end;

function RequireGenealogyDataModule: IGenealogyDataModule;
begin
  Result := AHNDatenmodul;
  if Result = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'The genealogy data module interface has not been initialized.');
end;

function RequireTemporaryDataModule: ITemporaryDataModule;
begin
  Result := TemporaryDataModule;
  if Result = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'The temporary data module interface has not been initialized.');
end;

end.
