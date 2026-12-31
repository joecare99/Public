unit AHW52HauptfensterModel;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, DB, GenealogyDataModuleAccess, AHNFamilienVerknuepfungVertrag,
  AHNPlausibilitaetsVertrag, AHNPersonenlisteVertrag, AHNPersonenDaten,
  AHNListenFortschrittVertrag, AHNWinModel, PrivacyModeState,
  AHW52PictureGalleryContracts, AHNGlobaleSucheVertrag, AHNAdressenVertrag,
  AHNVerwandtschaftsPruefung, AHNSicherungVertrag;

type
  TAHW52GrafikArt = (gaVorfahrenHorizontal, gaVorfahrenVertikal,
    gaNachfahrenHorizontal, gaNachfahrenVertikal, gaFaecher);

  TAHW52GrafikPruefung = record
    Moeglich: Boolean;
    Hinweis: string;
  end;

  TAHW52BilderPruefung = record
    MandantOffen, Schreibbar, PersonAktiv, BildVorhanden,
    OrdnerBildVorhanden: Boolean;
  end;

  { Modell des Hauptfensters: liest den Menuekontext ueber das
    Datenmodul-Interface und fuehrt die Datenoperationen aus. Die View
    spricht ausschliesslich mit dem ViewModel, nie mit diesem Modell. }
  TAHW52HauptfensterModel = class
  private
    FData: IGenealogyDataModule;
  public
    procedure SetDataModule(const AData: IGenealogyDataModule);
    function ReadContext: TAHW52MenuContext;
    procedure BuildActions(const AContext: TAHW52MenuContext;
      AActions: TFamilienAktionenModel);
    function BeginneEntwurf(ABezugspersonNummer: Integer;
      ABeziehung: TNeuePersonBeziehung;
      const ABezugspersonGeschlecht: string;
      AVaterNummer, AMutterNummer: Integer): IPersonenEntwurf;
    procedure SelectPerson(ANumber: LongInt);
    procedure TrenneBeziehung(ABezug, AZiel: LongInt;
      AArt: TFamilienMenueArt);
    procedure VerbindeBeziehung(ABezug, AZiel: LongInt;
      AArt: TFamilienVerknuepfung);
    procedure EntferneBiologischeEltern(ANummer: LongInt);
    procedure LoeschePerson(ANummer: LongInt);
    procedure AktualisiereListen;
    function PruefePlausibilitaet(
      AFortschritt: TPlausibilitaetsFortschritt;
      AZeile: TPlausibilitaetszeileEmpfaenger): Integer;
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
      AFortschritt: TListenFortschritt);
    procedure StellePersonNachIDAktualisierungWieder(ANummer: LongInt);
    procedure OrdneEhenUndKinder(AFortschritt: TListenFortschritt);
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
    function SuchePersonFuerFilter(AArt: TPersonenFilterArt;
      const AWert: string): Boolean;
    procedure SetzePersonenfilter(AArt: TPersonenFilterArt;
      const AWert: string);
    procedure FilterAus;
    procedure SetzeDatenschutz(AJahr: Integer);
    procedure DatenschutzAus;
    function AktivePersonenfilterArt: TPersonenFilterArt;
    function AktivePersonenfilterWert: string;
    function BereiteNichtverknuepfteBeziehungenVor: Integer;
    procedure PositionierePersonenFuerBeziehungssuche;
    procedure SucheNichtverknuepfteBeziehungen(var ANummer: Integer;
      APerson: TBeziehungsPersonEmpfaenger);
    procedure StellePersonNachBeziehungssucheWieder(ANummer: Integer);
    function PruefeBilder: TAHW52BilderPruefung;
    function FuegeBildHinzu(
      const AQuelle: string): TAHW52PictureWriteResult;
    function EntferneBild(ASlot: Integer): TAHW52PictureWriteResult;
    function KonvertiereBild(
      const AQuelle: string): TAHW52PictureWriteResult;
    function EntferneAlleBilder(
      const AArchivOrdner: string): TAHW52PictureBatchResult;
    function UebernehmeBilder(
      const AQuellOrdner: string): TAHW52PictureBatchResult;
    class function PruefeGrafikKontext(const AContext: TAHW52MenuContext;
      AModus: TAHW52GrafikArt): TAHW52GrafikPruefung; static;
    function PruefeGrafik(AModus: TAHW52GrafikArt): TAHW52GrafikPruefung;
  end;

implementation

uses AHNPersonenNummern;

procedure TAHW52HauptfensterModel.SetDataModule(
  const AData: IGenealogyDataModule);
begin
  FData := AData;
end;

function TAHW52HauptfensterModel.ReadContext: TAHW52MenuContext;
begin
  Result := Default(TAHW52MenuContext);
  if FData = nil then Exit;
  Result := FData.ReadMenuContext;
end;

function RelationCaption(const ARelation: TAHW52MenuRelation): string;
begin
  Result := Trim(ARelation.Name + ' ' + ARelation.Vornamen);
  if Result = '' then
    Result := 'unbekannt';
end;

procedure TAHW52HauptfensterModel.BuildActions(
  const AContext: TAHW52MenuContext; AActions: TFamilienAktionenModel);
var
  I: Integer;
  Relation: TAHW52MenuRelation;
  Caption: string;
begin
  if AActions = nil then Exit;
  AActions.Leeren;
  if not AContext.PersonAktiv or (AContext.PersonNummer <= 0) then Exit;

  if AContext.VaterNummer > 0 then
  begin
    Caption := Trim(AContext.VaterName);
    if Caption = '' then Caption := 'unbekannt';
    AActions.Paar(AContext.PersonNummer, AContext.VaterNummer, fmVater,
      'V', Caption, True);
  end;
  if AContext.MutterNummer > 0 then
  begin
    Caption := Trim(AContext.MutterName);
    if Caption = '' then Caption := 'unbekannt';
    AActions.Paar(AContext.PersonNummer, AContext.MutterNummer, fmMutter,
      'M', Caption, True);
  end;
  for I := 0 to High(AContext.Relationen) do
  begin
    Relation := AContext.Relationen[I];
    if Relation.ZielNummer <= 0 then Continue;
    Caption := RelationCaption(Relation);
    case Relation.Art of
      fmPartner:
        AActions.Paar(AContext.PersonNummer, Relation.ZielNummer, fmPartner,
          'P', Caption, Relation.Verbunden);
      fmKindBiologisch:
        AActions.Paar(AContext.PersonNummer, Relation.ZielNummer,
          fmKindBiologisch, 'K', Caption, True);
    end;
  end;
end;

function TAHW52HauptfensterModel.BeginneEntwurf(
  ABezugspersonNummer: Integer; ABeziehung: TNeuePersonBeziehung;
  const ABezugspersonGeschlecht: string;
  AVaterNummer, AMutterNummer: Integer): IPersonenEntwurf;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.BeginnePersonenEntwurf(ABezugspersonNummer, ABeziehung,
    ABezugspersonGeschlecht, AVaterNummer, AMutterNummer);
end;

procedure TAHW52HauptfensterModel.SelectPerson(ANumber: LongInt);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.SelectPersonNumber(ANumber);
end;

procedure TAHW52HauptfensterModel.TrenneBeziehung(ABezug, AZiel: LongInt;
  AArt: TFamilienMenueArt);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.TrenneFamilienbeziehung(ABezug, AZiel, AArt);
end;

procedure TAHW52HauptfensterModel.VerbindeBeziehung(ABezug, AZiel: LongInt;
  AArt: TFamilienVerknuepfung);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.VerbindeFamilienperson(ABezug, AZiel, AArt);
end;

procedure TAHW52HauptfensterModel.EntferneBiologischeEltern(ANummer: LongInt);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant ge��ffnet.');
  FData.EntferneBiologischeEltern(ANummer);
end;

procedure TAHW52HauptfensterModel.LoeschePerson(ANummer: LongInt);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.LoeschePerson(ANummer);
end;

procedure TAHW52HauptfensterModel.AktualisiereListen;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.RefreshConfiguredDerivedLists;
end;

function TAHW52HauptfensterModel.PruefePlausibilitaet(
  AFortschritt: TPlausibilitaetsFortschritt;
  AZeile: TPlausibilitaetszeileEmpfaenger): Integer;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.PruefeKonfiguriertePlausibilitaet(AFortschritt, AZeile,
    StandardPlausibilitaetsRegeln);
end;

function TAHW52HauptfensterModel.PersonenlistenAnzahl: Integer;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.PersonenlistenAnzahl;
end;

function TAHW52HauptfensterModel.BereitePersonenlistenScanVor: Integer;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.BereitePersonenlistenScanVor;
end;

procedure TAHW52HauptfensterModel.SchliessePersonenlistenScan(
  APersonenNummer: Integer);
begin
  if FData = nil then Exit;
  FData.SchliessePersonenlistenScan(APersonenNummer);
end;

procedure TAHW52HauptfensterModel.ScannePersonenliste(
  APersonenlistenArt: TPersonenlistenArt; AOptionen: TPersonenlistenOptionen;
  const AFortschritt: IPersonenlistenFortschritt;
  AOptionenFormatieren: TPersonenlistenOptionenFormatieren;
  AEinzelpersonFormatieren: TEinzelpersonenFormatieren;
  const ADuplikate: IPersonenlistenDuplikatVerarbeitung;
  out ARasterZeilen: TPersonenlistenRaster);
begin
  ARasterZeilen := nil;
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.ScannePersonenliste(APersonenlistenArt, AOptionen, AFortschritt,
    AOptionenFormatieren, AEinzelpersonFormatieren, ADuplikate,
    ARasterZeilen);
end;

function TAHW52HauptfensterModel.BerichtZeilenAnzahl: Integer;
begin
  if FData = nil then Exit(0);
  Result := FData.BerichtZeilenAnzahl;
end;

procedure TAHW52HauptfensterModel.LeseBerichtZeilen(AValues: TStrings);
begin
  if AValues = nil then raise EArgumentNilException.Create('AValues');
  if FData = nil then
  begin
    AValues.Clear;
    Exit;
  end;
  FData.LeseBerichtZeilen(AValues);
end;

function TAHW52HauptfensterModel.OrtslistenPersonenAnzahl: Integer;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.OrtslistenPersonenAnzahl;
end;

function TAHW52HauptfensterModel.SammleOrtsliste(
  const ANameOderOrt: string; AAllePersonen,
  AOrtsliste: Boolean): TStringList;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.SammleOrtsliste(ANameOderOrt, AAllePersonen, AOrtsliste);
end;

procedure TAHW52HauptfensterModel.SchreibeOrtsliste(AOrte: TStrings);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.SchreibeOrtsliste(AOrte);
end;

procedure TAHW52HauptfensterModel.SchreibeExcelExport(
  const ADateiname: string; AFortschritt: TListenFortschritt);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.SchreibeExcelExport(ADateiname, AFortschritt);
end;

procedure TAHW52HauptfensterModel.SchreibeSicherung(
  const ADateiname: string; AFortschritt: TListenFortschritt);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant ge�ffnet.');
  FData.SchreibeSicherung(ADateiname, AFortschritt);
end;

procedure TAHW52HauptfensterModel.WiederherstellenAusSicherung(
  const ADateiname: string; AFortschritt: TListenFortschritt;
  AStatus: TSicherungsStatus);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant ge�ffnet.');
  FData.WiederherstellenAusSicherung(ADateiname, AFortschritt, AStatus);
end;

function TAHW52HauptfensterModel.SchliesseTabellenLeerlauf: Boolean;
begin
  if FData = nil then Exit(False);
  Result := FData.SchliesseTabellenLeerlauf;
end;

function TAHW52HauptfensterModel.OeffneTabellenLeerlauf: Boolean;
begin
  if FData = nil then Exit(False);
  Result := FData.OeffneTabellenLeerlauf;
end;

function TAHW52HauptfensterModel.TabellenLeerlaufGeschlossen: Boolean;
begin
  if FData = nil then Exit(False);
  Result := FData.TabellenLeerlaufGeschlossen;
end;

function TAHW52HauptfensterModel.BereiteIDAktualisierungVor: LongInt;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.BereiteIDAktualisierungVor;
end;

procedure TAHW52HauptfensterModel.AktualisiereIDs(
  AAktion: TIDNummernAktion; AFortschritt: TListenFortschritt);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.AktualisiereIDs(AAktion, AFortschritt, @BerechneAktualisierteID);
end;

procedure TAHW52HauptfensterModel.StellePersonNachIDAktualisierungWieder(
  ANummer: LongInt);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.StellePersonNachIDAktualisierungWieder(ANummer);
end;

procedure TAHW52HauptfensterModel.OrdneEhenUndKinder(
  AFortschritt: TListenFortschritt);
var
  Nummerierung: TFamilienNummerierung;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Nummerierung := TFamilienNummerierung.Create;
  try
    FData.OrdneEhenUndKinder(AFortschritt,
      ErzeugeFamiliennummerierungsRegeln(Nummerierung));
  finally
    Nummerierung.Free;
  end;
end;

function TAHW52HauptfensterModel.AktuellePersonNummer: LongInt;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.AktuellePersonNummer;
end;

procedure TAHW52HauptfensterModel.BereitePartnersucheVor;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.BereitePartnersucheVor;
end;

procedure TAHW52HauptfensterModel.DurchlaufePartnersuche(
  const AName, AVorname: string; AEmpfaenger: TPartnersucheEmpfaenger;
  AMannPruefen: TPartnersucheMannPruefen;
  AVornamePruefen: TPartnersucheVornamePruefen);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.DurchlaufePartnersuche(AName, AVorname, AEmpfaenger, AMannPruefen,
    AVornamePruefen);
end;

procedure TAHW52HauptfensterModel.SchliessePartnersucheAb(ANummer: Integer);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.SchliessePartnersucheAb(ANummer);
end;

function TAHW52HauptfensterModel.LeseVerwandtschaftAnzeigePerson(
  ANummer: Integer; out APerson: TVerwandtschaftAnzeigePerson): Boolean;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.LeseVerwandtschaftAnzeigePerson(ANummer, APerson);
end;

function TAHW52HauptfensterModel.VerwandtschaftspersonenAnzahl: Integer;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.VerwandtschaftspersonenAnzahl;
end;

function TAHW52HauptfensterModel.SindBlutsverwandte(
  AErste, AZweite: Integer): Boolean;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.SindBlutsverwandte(AErste, AZweite);
end;

function TAHW52HauptfensterModel.FuehreGlobaleSucheAus(
  const AAuftrag: TGlobaleSucheAuftrag): Integer;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.FuehreGlobaleSucheAus(AAuftrag);
end;

function TAHW52HauptfensterModel.GlobaleSuchergebnisseAnzahl: Integer;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.GlobaleSuchergebnisseAnzahl;
end;

procedure TAHW52HauptfensterModel.LeseGlobaleSuchergebnisse(
  out AErgebnisse: TGlobaleSucheErgebnisse);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.LeseGlobaleSuchergebnisse(AErgebnisse);
end;

function TAHW52HauptfensterModel.GlobaleSuchergebnisseDaten: TDataSet;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.GlobaleSuchergebnisseDaten;
end;

procedure TAHW52HauptfensterModel.OeffneGlobaleSuchergebnisse;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.OeffneGlobaleSuchergebnisse;
end;

procedure TAHW52HauptfensterModel.SchreibeGlobaleSucheExport(
  const ADateiname: string);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.SchreibeGlobaleSucheExport(ADateiname);
end;

function TAHW52HauptfensterModel.SchreibeAdressenExport(
  const ADateiname: string; AJahr: Integer;
  AFortschritt: TAdressenExportFortschritt): Integer;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.SchreibeAdressenExport(ADateiname, AJahr, AFortschritt);
end;

function TAHW52HauptfensterModel.SuchePersonFuerFilter(
  AArt: TPersonenFilterArt; const AWert: string): Boolean;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.SuchePersonFuerFilter(AArt, AWert);
end;

procedure TAHW52HauptfensterModel.SetzePersonenfilter(
  AArt: TPersonenFilterArt; const AWert: string);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.SetzePersonenfilter(AArt, AWert);
  if AArt <> pfaDatenschutz then
    PrivacyModeState.SetPrivacyBirthYearLimit(0);
end;

procedure TAHW52HauptfensterModel.FilterAus;
begin
  if FData <> nil then FData.FilterAus;
  PrivacyModeState.SetPrivacyBirthYearLimit(0);
end;

procedure TAHW52HauptfensterModel.SetzeDatenschutz(AJahr: Integer);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  if AJahr <= 0 then
  begin
    DatenschutzAus;
    Exit;
  end;
  FData.SetzeDatenschutzfilter(AJahr);
  PrivacyModeState.SetPrivacyBirthYearLimit(AJahr);
end;

procedure TAHW52HauptfensterModel.DatenschutzAus;
begin
  if FData <> nil then FData.FilterAus;
  PrivacyModeState.SetPrivacyBirthYearLimit(0);
end;

function TAHW52HauptfensterModel.AktivePersonenfilterArt:
  TPersonenFilterArt;
begin
  if FData = nil then Exit(pfaKein);
  Result := FData.AktivePersonenfilterArt;
end;

function TAHW52HauptfensterModel.AktivePersonenfilterWert: string;
begin
  if FData = nil then Exit('');
  Result := FData.AktivePersonenfilterWert;
end;

function TAHW52HauptfensterModel.BereiteNichtverknuepfteBeziehungenVor:
  Integer;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.BereiteNichtverknuepfteBeziehungenVor;
end;

procedure TAHW52HauptfensterModel.PositionierePersonenFuerBeziehungssuche;
begin
  if FData = nil then Exit;
  FData.PositionierePersonenFuerBeziehungssuche;
end;

procedure TAHW52HauptfensterModel.SucheNichtverknuepfteBeziehungen(
  var ANummer: Integer; APerson: TBeziehungsPersonEmpfaenger);
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  FData.SucheNichtverknuepfteBeziehungen(ANummer, APerson);
end;

procedure TAHW52HauptfensterModel.StellePersonNachBeziehungssucheWieder(
  ANummer: Integer);
begin
  if FData = nil then Exit;
  FData.StellePersonNachBeziehungssucheWieder(ANummer);
end;

function TAHW52HauptfensterModel.PruefeBilder: TAHW52BilderPruefung;
var
  Context: TAHW52MenuContext;
  Images: TAHW52EditPictureImages;
  I: Integer;
begin
  Result := Default(TAHW52BilderPruefung);
  Context := ReadContext;
  Result.MandantOffen := Context.MandantOffen;
  Result.Schreibbar := Context.Schreibbar;
  Result.PersonAktiv := Context.PersonAktiv;
  if (FData = nil) or not Context.MandantOffen then Exit;
  try
    Result.OrdnerBildVorhanden := FData.HasConfiguredPictures;
  except
    Result.OrdnerBildVorhanden := False;
  end;
  if not Context.PersonAktiv or (Context.PersonNummer <= 0) then Exit;
  try
    Images := FData.ReadConfiguredPersonEditPictures(Context.PersonNummer);
  except
    Exit;
  end;
  for I := 0 to High(Images) do
    if (Images[I].ErrorMessage = '') and
       (Length(Images[I].Content) > 0) then
    begin
      Result.BildVorhanden := True;
      Break;
    end;
end;

function TAHW52HauptfensterModel.FuegeBildHinzu(
  const AQuelle: string): TAHW52PictureWriteResult;
var
  Context: TAHW52MenuContext;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Context := ReadContext;
  if not Context.PersonAktiv or (Context.PersonNummer <= 0) then
    raise EDataModuleWriteRequestInvalid.Create(
      'Für ein Bild muss eine Person ausgewählt sein.');
  Result := FData.AddConfiguredPersonPicture(Context.PersonNummer, AQuelle);
end;

function TAHW52HauptfensterModel.EntferneBild(
  ASlot: Integer): TAHW52PictureWriteResult;
var
  Context: TAHW52MenuContext;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Context := ReadContext;
  if not Context.PersonAktiv or (Context.PersonNummer <= 0) then
    raise EDataModuleWriteRequestInvalid.Create(
      'Für ein Bild muss eine Person ausgewählt sein.');
  Result := FData.RemoveConfiguredPersonPicture(Context.PersonNummer, ASlot);
end;

function TAHW52HauptfensterModel.KonvertiereBild(
  const AQuelle: string): TAHW52PictureWriteResult;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.ConvertConfiguredBmpToJpeg(AQuelle);
end;

function TAHW52HauptfensterModel.EntferneAlleBilder(
  const AArchivOrdner: string): TAHW52PictureBatchResult;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.RemoveAllConfiguredPictures(AArchivOrdner);
end;

function TAHW52HauptfensterModel.UebernehmeBilder(
  const AQuellOrdner: string): TAHW52PictureBatchResult;
begin
  if FData = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'Es ist kein Mandant geöffnet.');
  Result := FData.ImportConfiguredPictures(AQuellOrdner);
end;

class function TAHW52HauptfensterModel.PruefeGrafikKontext(
  const AContext: TAHW52MenuContext;
  AModus: TAHW52GrafikArt): TAHW52GrafikPruefung;
var
  I: Integer;
  HasChild: Boolean;
begin
  Result := Default(TAHW52GrafikPruefung);
  if not AContext.MandantOffen or not AContext.PersonAktiv or
     (AContext.PersonNummer <= 0) then
  begin
    Result.Hinweis := 'Keine Daten verfügbar.';
    Exit;
  end;
  case AModus of
    gaVorfahrenHorizontal, gaVorfahrenVertikal:
      if (AContext.VaterNummer <= 0) and
         (AContext.MutterNummer <= 0) then
      begin
        Result.Hinweis := 'Keine Vorfahren gefunden.';
        Exit;
      end;
    gaNachfahrenHorizontal, gaNachfahrenVertikal:
      begin
        HasChild := False;
        for I := 0 to High(AContext.Relationen) do
          if (AContext.Relationen[I].Art = fmKindBiologisch) and
             (AContext.Relationen[I].ZielNummer > 0) then
          begin
            HasChild := True;
            Break;
          end;
        if not HasChild then
        begin
          Result.Hinweis := 'Keine Nachfahren gefunden.';
          Exit;
        end;
      end;
    gaFaecher: ;
  end;
  Result.Moeglich := True;
end;

function TAHW52HauptfensterModel.PruefeGrafik(
  AModus: TAHW52GrafikArt): TAHW52GrafikPruefung;
begin
  if FData = nil then
  begin
    Result := Default(TAHW52GrafikPruefung);
    Result.Hinweis := 'Keine Daten verfügbar.';
    Exit;
  end;
  Result := PruefeGrafikKontext(FData.ReadMenuContext, AModus);
end;

end.
