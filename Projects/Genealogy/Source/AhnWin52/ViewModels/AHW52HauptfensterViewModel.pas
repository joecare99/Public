unit AHW52HauptfensterViewModel;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, DB, GenealogyDataModuleAccess, AHNFamilienVerknuepfungVertrag,
  AHNPlausibilitaetsVertrag, AHNPersonenlisteVertrag, AHNPersonenDaten,
  AHNListenFortschrittVertrag, AHNWinModel, AHNFamilienMenueVM,
  AHW52HauptfensterModel, AHW52PictureGalleryContracts,
  AHNGlobaleSucheVertrag, AHNAdressenVertrag, AHNVerwandtschaftsPruefung,
  AHNSicherungVertrag;

type
  TAHW52HauptfensterMenuAnzeige = record
    Familien: TFamilienMenueAnzeige;
    Aktionen: array of TFamilienMenueAktionAnzeige;
    MandantOffen, Schreibbar, PersonAktiv: Boolean;
    PersonNummer: LongInt;
  end;

  { ViewModel des Hauptfensters. Es uebersetzt den Modellkontext in
    Menuezustaende und -eintraege und ruft fuer Aktionen das Modell auf. }
  TAHW52HauptfensterViewModel = class
  private
    FModel: TAHW52HauptfensterModel;
    FLetzterKontext: TAHW52MenuContext;
  public
    constructor Create;
    destructor Destroy; override;
    procedure SetDataModule(const AData: IGenealogyDataModule);
    function AktualisiereMenue(AEntwurfAktiv: Boolean;
      AKindSprungziel: Boolean = False;
      AVerbindungsSprungziel: Boolean = False):
      TAHW52HauptfensterMenuAnzeige;
    function StarteNeuenDatensatz(ABeziehung: TNeuePersonBeziehung):
      IPersonenEntwurf;
    procedure GeheZu(ABezug, AZiel: LongInt);
    procedure Trenne(ABezug, AZiel: LongInt; AArt: TFamilienMenueArt);
    procedure Verbinde(ABezug, AZiel: LongInt; AArt: TFamilienVerknuepfung);
    procedure EntferneBiologischeEltern(ANummer: LongInt);
    procedure LoescheAktuellePerson;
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
    function PruefeGrafik(AModus: TAHW52GrafikArt): TAHW52GrafikPruefung;
    property LetzterKontext: TAHW52MenuContext read FLetzterKontext;
  end;

implementation

constructor TAHW52HauptfensterViewModel.Create;
begin
  inherited Create;
  FModel := TAHW52HauptfensterModel.Create;
end;

destructor TAHW52HauptfensterViewModel.Destroy;
begin
  FModel.Free;
  inherited Destroy;
end;

procedure TAHW52HauptfensterViewModel.SetDataModule(
  const AData: IGenealogyDataModule);
begin
  FModel.SetDataModule(AData);
  FLetzterKontext := Default(TAHW52MenuContext);
end;

function TAHW52HauptfensterViewModel.AktualisiereMenue(
  AEntwurfAktiv: Boolean; AKindSprungziel: Boolean;
  AVerbindungsSprungziel: Boolean): TAHW52HauptfensterMenuAnzeige;
var
  Context: TAHW52MenuContext;
  Eingabe: TFamilienMenueEingabe;
  Aktionen: TFamilienAktionenModel;
  I: Integer;
  Anzeige: TFamilienMenueAktionAnzeige;
begin
  Result := Default(TAHW52HauptfensterMenuAnzeige);
  Context := FModel.ReadContext;
  FLetzterKontext := Context;
  Result.MandantOffen := Context.MandantOffen;
  Result.Schreibbar := Context.Schreibbar;
  Result.PersonAktiv := Context.PersonAktiv and not AEntwurfAktiv;
  Result.PersonNummer := Context.PersonNummer;

  Eingabe := Default(TFamilienMenueEingabe);
  Eingabe.DatensatzAktiv := Context.MandantOffen and Context.PersonAktiv;
  Eingabe.PersonenEntwurfAktiv := AEntwurfAktiv;
  Eingabe.PersonNummer := Context.PersonNummer;
  Eingabe.VaterNummer := Context.VaterNummer;
  Eingabe.MutterNummer := Context.MutterNummer;
  Eingabe.Geschlecht := Context.Geschlecht;
  Eingabe.KindSprungziel := AKindSprungziel;
  Eingabe.KindAdoptiert := False;
  Eingabe.VerbindungsSprungziel := AVerbindungsSprungziel;
  Result.Familien := TFamilienMenueViewModel.BereiteVor(Eingabe);
  if (not Context.MandantOffen) or (not Context.Schreibbar) then
  begin
    Result.Familien.Zustand.NeuAllgemein := False;
    Result.Familien.Zustand.NeuVater := False;
    Result.Familien.Zustand.NeuMutter := False;
    Result.Familien.Zustand.NeuKind := False;
    Result.Familien.Zustand.NeuPartner := False;
    Result.Familien.Zustand.NeuGeschwister := False;
    Result.Familien.Zustand.Verbinden := False;
    Result.Familien.Zustand.VerbindenVater := False;
    Result.Familien.Zustand.VerbindenMutter := False;
    Result.Familien.Zustand.VerbindenKind := False;
    Result.Familien.Zustand.VerbindenPartner := False;
    Result.Familien.Zustand.VaterEntfernen := False;
    Result.Familien.Zustand.MutterEntfernen := False;
    Result.Familien.Zustand.KindEntfernen := False;
    Result.Familien.Zustand.PartnerEntfernen := False;
  end;

  Aktionen := TFamilienAktionenModel.Create;
  try
    if not AEntwurfAktiv then
      FModel.BuildActions(Context, Aktionen);
    SetLength(Result.Aktionen, 0);
    for I := 0 to Aktionen.Anzahl - 1 do
    begin
      if Aktionen.Aktion(I).Trennen and
        ((not Context.MandantOffen) or (not Context.Schreibbar)) then
        Continue;
      Anzeige := TFamilienMenueViewModel.BereiteAktionVor(
        Aktionen.Aktion(I));
      SetLength(Result.Aktionen, Length(Result.Aktionen) + 1);
      Result.Aktionen[High(Result.Aktionen)] := Anzeige;
    end;
  finally
    Aktionen.Free;
  end;
end;

function TAHW52HauptfensterViewModel.StarteNeuenDatensatz(
  ABeziehung: TNeuePersonBeziehung): IPersonenEntwurf;
var
  Context: TAHW52MenuContext;
  Bezug: Integer;
  Geschlecht: string;
  Vater, Mutter: Integer;
begin
  Context := FModel.ReadContext;
  FLetzterKontext := Context;
  if ABeziehung = npbAllgemein then
    Exit(FModel.BeginneEntwurf(0, npbAllgemein, '', 0, 0));
  if not Context.PersonAktiv then
    raise EDataModuleWriteRequestInvalid.Create(
      'Für diesen Entwurf muss eine Person ausgewählt sein.');
  Bezug := Context.PersonNummer;
  Geschlecht := Context.Geschlecht;
  Vater := Context.VaterNummer;
  Mutter := Context.MutterNummer;
  if ABeziehung = npbPartner then
  begin
    if UpperCase(Trim(Geschlecht)) = 'M' then
      ABeziehung := npbPartnerFrau
    else if UpperCase(Trim(Geschlecht)) = 'W' then
      ABeziehung := npbPartnerMann;
  end;
  Result := FModel.BeginneEntwurf(Bezug, ABeziehung, Geschlecht, Vater,
    Mutter);
end;

procedure TAHW52HauptfensterViewModel.GeheZu(ABezug, AZiel: LongInt);
begin
  if ABezug = ABezug then ;
  FModel.SelectPerson(AZiel);
end;

procedure TAHW52HauptfensterViewModel.Trenne(ABezug, AZiel: LongInt;
  AArt: TFamilienMenueArt);
begin
  FModel.TrenneBeziehung(ABezug, AZiel, AArt);
end;

procedure TAHW52HauptfensterViewModel.Verbinde(ABezug, AZiel: LongInt;
  AArt: TFamilienVerknuepfung);
begin
  FModel.VerbindeBeziehung(ABezug, AZiel, AArt);
end;

procedure TAHW52HauptfensterViewModel.EntferneBiologischeEltern(
  ANummer: LongInt);
begin
  FModel.EntferneBiologischeEltern(ANummer);
end;

procedure TAHW52HauptfensterViewModel.LoescheAktuellePerson;
var
  Context: TAHW52MenuContext;
begin
  Context := FModel.ReadContext;
  if not Context.PersonAktiv then
    raise EDataModuleWriteRequestInvalid.Create(
      'Keine Person ausgewählt.');
  FModel.LoeschePerson(Context.PersonNummer);
end;

procedure TAHW52HauptfensterViewModel.AktualisiereListen;
begin
  FModel.AktualisiereListen;
end;

function TAHW52HauptfensterViewModel.PruefePlausibilitaet(
  AFortschritt: TPlausibilitaetsFortschritt;
  AZeile: TPlausibilitaetszeileEmpfaenger): Integer;
begin
  Result := FModel.PruefePlausibilitaet(AFortschritt, AZeile);
end;

function TAHW52HauptfensterViewModel.PersonenlistenAnzahl: Integer;
begin
  Result := FModel.PersonenlistenAnzahl;
end;

function TAHW52HauptfensterViewModel.BereitePersonenlistenScanVor: Integer;
begin
  Result := FModel.BereitePersonenlistenScanVor;
end;

procedure TAHW52HauptfensterViewModel.SchliessePersonenlistenScan(
  APersonenNummer: Integer);
begin
  FModel.SchliessePersonenlistenScan(APersonenNummer);
end;

procedure TAHW52HauptfensterViewModel.ScannePersonenliste(
  APersonenlistenArt: TPersonenlistenArt; AOptionen: TPersonenlistenOptionen;
  const AFortschritt: IPersonenlistenFortschritt;
  AOptionenFormatieren: TPersonenlistenOptionenFormatieren;
  AEinzelpersonFormatieren: TEinzelpersonenFormatieren;
  const ADuplikate: IPersonenlistenDuplikatVerarbeitung;
  out ARasterZeilen: TPersonenlistenRaster);
begin
  FModel.ScannePersonenliste(APersonenlistenArt, AOptionen, AFortschritt,
    AOptionenFormatieren, AEinzelpersonFormatieren, ADuplikate,
    ARasterZeilen);
end;

function TAHW52HauptfensterViewModel.BerichtZeilenAnzahl: Integer;
begin
  Result := FModel.BerichtZeilenAnzahl;
end;

procedure TAHW52HauptfensterViewModel.LeseBerichtZeilen(AValues: TStrings);
begin
  FModel.LeseBerichtZeilen(AValues);
end;

function TAHW52HauptfensterViewModel.OrtslistenPersonenAnzahl: Integer;
begin
  Result := FModel.OrtslistenPersonenAnzahl;
end;

function TAHW52HauptfensterViewModel.SammleOrtsliste(
  const ANameOderOrt: string; AAllePersonen,
  AOrtsliste: Boolean): TStringList;
begin
  Result := FModel.SammleOrtsliste(ANameOderOrt, AAllePersonen, AOrtsliste);
end;

procedure TAHW52HauptfensterViewModel.SchreibeOrtsliste(AOrte: TStrings);
begin
  FModel.SchreibeOrtsliste(AOrte);
end;

procedure TAHW52HauptfensterViewModel.SchreibeExcelExport(
  const ADateiname: string; AFortschritt: TListenFortschritt);
begin
  FModel.SchreibeExcelExport(ADateiname, AFortschritt);
end;

procedure TAHW52HauptfensterViewModel.SchreibeSicherung(
  const ADateiname: string; AFortschritt: TListenFortschritt);
begin
  FModel.SchreibeSicherung(ADateiname, AFortschritt);
end;

procedure TAHW52HauptfensterViewModel.WiederherstellenAusSicherung(
  const ADateiname: string; AFortschritt: TListenFortschritt;
  AStatus: TSicherungsStatus);
begin
  FModel.WiederherstellenAusSicherung(ADateiname, AFortschritt, AStatus);
end;

function TAHW52HauptfensterViewModel.SchliesseTabellenLeerlauf: Boolean;
begin
  Result := FModel.SchliesseTabellenLeerlauf;
end;

function TAHW52HauptfensterViewModel.OeffneTabellenLeerlauf: Boolean;
begin
  Result := FModel.OeffneTabellenLeerlauf;
end;

function TAHW52HauptfensterViewModel.TabellenLeerlaufGeschlossen: Boolean;
begin
  Result := FModel.TabellenLeerlaufGeschlossen;
end;

function TAHW52HauptfensterViewModel.BereiteIDAktualisierungVor: LongInt;
begin
  Result := FModel.BereiteIDAktualisierungVor;
end;

procedure TAHW52HauptfensterViewModel.AktualisiereIDs(
  AAktion: TIDNummernAktion; AFortschritt: TListenFortschritt);
begin
  FModel.AktualisiereIDs(AAktion, AFortschritt);
end;

procedure TAHW52HauptfensterViewModel.StellePersonNachIDAktualisierungWieder(
  ANummer: LongInt);
begin
  FModel.StellePersonNachIDAktualisierungWieder(ANummer);
end;

procedure TAHW52HauptfensterViewModel.OrdneEhenUndKinder(
  AFortschritt: TListenFortschritt);
begin
  FModel.OrdneEhenUndKinder(AFortschritt);
end;

function TAHW52HauptfensterViewModel.AktuellePersonNummer: LongInt;
begin
  Result := FModel.AktuellePersonNummer;
end;

procedure TAHW52HauptfensterViewModel.BereitePartnersucheVor;
begin
  FModel.BereitePartnersucheVor;
end;

procedure TAHW52HauptfensterViewModel.DurchlaufePartnersuche(
  const AName, AVorname: string; AEmpfaenger: TPartnersucheEmpfaenger;
  AMannPruefen: TPartnersucheMannPruefen;
  AVornamePruefen: TPartnersucheVornamePruefen);
begin
  FModel.DurchlaufePartnersuche(AName, AVorname, AEmpfaenger, AMannPruefen,
    AVornamePruefen);
end;

procedure TAHW52HauptfensterViewModel.SchliessePartnersucheAb(
  ANummer: Integer);
begin
  FModel.SchliessePartnersucheAb(ANummer);
end;

function TAHW52HauptfensterViewModel.LeseVerwandtschaftAnzeigePerson(
  ANummer: Integer; out APerson: TVerwandtschaftAnzeigePerson): Boolean;
begin
  Result := FModel.LeseVerwandtschaftAnzeigePerson(ANummer, APerson);
end;

function TAHW52HauptfensterViewModel.VerwandtschaftspersonenAnzahl: Integer;
begin
  Result := FModel.VerwandtschaftspersonenAnzahl;
end;

function TAHW52HauptfensterViewModel.SindBlutsverwandte(
  AErste, AZweite: Integer): Boolean;
begin
  Result := FModel.SindBlutsverwandte(AErste, AZweite);
end;

function TAHW52HauptfensterViewModel.FuehreGlobaleSucheAus(
  const AAuftrag: TGlobaleSucheAuftrag): Integer;
begin
  Result := FModel.FuehreGlobaleSucheAus(AAuftrag);
end;

function TAHW52HauptfensterViewModel.GlobaleSuchergebnisseAnzahl: Integer;
begin
  Result := FModel.GlobaleSuchergebnisseAnzahl;
end;

procedure TAHW52HauptfensterViewModel.LeseGlobaleSuchergebnisse(
  out AErgebnisse: TGlobaleSucheErgebnisse);
begin
  FModel.LeseGlobaleSuchergebnisse(AErgebnisse);
end;

function TAHW52HauptfensterViewModel.GlobaleSuchergebnisseDaten: TDataSet;
begin
  Result := FModel.GlobaleSuchergebnisseDaten;
end;

procedure TAHW52HauptfensterViewModel.OeffneGlobaleSuchergebnisse;
begin
  FModel.OeffneGlobaleSuchergebnisse;
end;

procedure TAHW52HauptfensterViewModel.SchreibeGlobaleSucheExport(
  const ADateiname: string);
begin
  FModel.SchreibeGlobaleSucheExport(ADateiname);
end;

function TAHW52HauptfensterViewModel.SchreibeAdressenExport(
  const ADateiname: string; AJahr: Integer;
  AFortschritt: TAdressenExportFortschritt): Integer;
begin
  Result := FModel.SchreibeAdressenExport(ADateiname, AJahr, AFortschritt);
end;

function TAHW52HauptfensterViewModel.SuchePersonFuerFilter(
  AArt: TPersonenFilterArt; const AWert: string): Boolean;
begin
  Result := FModel.SuchePersonFuerFilter(AArt, AWert);
end;

procedure TAHW52HauptfensterViewModel.SetzePersonenfilter(
  AArt: TPersonenFilterArt; const AWert: string);
begin
  FModel.SetzePersonenfilter(AArt, AWert);
end;

procedure TAHW52HauptfensterViewModel.FilterAus;
begin
  FModel.FilterAus;
end;

procedure TAHW52HauptfensterViewModel.SetzeDatenschutz(AJahr: Integer);
begin
  FModel.SetzeDatenschutz(AJahr);
end;

procedure TAHW52HauptfensterViewModel.DatenschutzAus;
begin
  FModel.DatenschutzAus;
end;

function TAHW52HauptfensterViewModel.AktivePersonenfilterArt:
  TPersonenFilterArt;
begin
  Result := FModel.AktivePersonenfilterArt;
end;

function TAHW52HauptfensterViewModel.AktivePersonenfilterWert: string;
begin
  Result := FModel.AktivePersonenfilterWert;
end;

function TAHW52HauptfensterViewModel.BereiteNichtverknuepfteBeziehungenVor:
  Integer;
begin
  Result := FModel.BereiteNichtverknuepfteBeziehungenVor;
end;

procedure TAHW52HauptfensterViewModel.PositionierePersonenFuerBeziehungssuche;
begin
  FModel.PositionierePersonenFuerBeziehungssuche;
end;

procedure TAHW52HauptfensterViewModel.SucheNichtverknuepfteBeziehungen(
  var ANummer: Integer; APerson: TBeziehungsPersonEmpfaenger);
begin
  FModel.SucheNichtverknuepfteBeziehungen(ANummer, APerson);
end;

procedure TAHW52HauptfensterViewModel.StellePersonNachBeziehungssucheWieder(
  ANummer: Integer);
begin
  FModel.StellePersonNachBeziehungssucheWieder(ANummer);
end;

function TAHW52HauptfensterViewModel.PruefeBilder: TAHW52BilderPruefung;
begin
  Result := FModel.PruefeBilder;
end;

function TAHW52HauptfensterViewModel.FuegeBildHinzu(
  const AQuelle: string): TAHW52PictureWriteResult;
begin
  Result := FModel.FuegeBildHinzu(AQuelle);
end;

function TAHW52HauptfensterViewModel.EntferneBild(
  ASlot: Integer): TAHW52PictureWriteResult;
begin
  Result := FModel.EntferneBild(ASlot);
end;

function TAHW52HauptfensterViewModel.KonvertiereBild(
  const AQuelle: string): TAHW52PictureWriteResult;
begin
  Result := FModel.KonvertiereBild(AQuelle);
end;

function TAHW52HauptfensterViewModel.EntferneAlleBilder(
  const AArchivOrdner: string): TAHW52PictureBatchResult;
begin
  Result := FModel.EntferneAlleBilder(AArchivOrdner);
end;

function TAHW52HauptfensterViewModel.UebernehmeBilder(
  const AQuellOrdner: string): TAHW52PictureBatchResult;
begin
  Result := FModel.UebernehmeBilder(AQuellOrdner);
end;

function TAHW52HauptfensterViewModel.PruefeGrafik(
  AModus: TAHW52GrafikArt): TAHW52GrafikPruefung;
begin
  Result := FModel.PruefeGrafik(AModus);
end;

end.
